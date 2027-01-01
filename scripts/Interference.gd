extends RefCounted
## Native presentation projection adapted from user-provided INTERFERENCE
## reducer. No separate ledger, case flags or sidecar saves.
const PATH="res://data/interference-events.json"
static var _events:Array=[]
static func events()->Array:
 if _events.is_empty():
  var src=JSON.parse_string(FileAccess.get_file_as_string(PATH))
  if src is Array:_events=src
 return _events
static func by_id(id:String)->Dictionary:
 for e in events():
  if e.id==id:return e
 return {}
static func fresh()->Dictionary:return {"version":1,"committed":{},"witnessed":{},"pending":[]}
static func gate(g:Dictionary,event:Dictionary)->bool:
 for required in event.get("requires_committed",[]):
  if not g.get("interference",{}).get("committed",{}).has(required):return false
 for path in event.gate:
  var value:Variant=g
  for key in path.split("."):
   if not value is Dictionary:return false
   value=value.get(key)
  if value!=true:return false
 return true
static func valid(g:Dictionary)->bool:
 var raw=g.get("interference")
 if not raw is Dictionary or raw.size()!=4 or raw.get("version")!=1:return false
 if not raw.get("committed") is Dictionary or not raw.get("witnessed") is Dictionary or not raw.get("pending") is Array or raw.pending.size()>1:return false
 for id in raw.committed:
  var e=by_id(str(id));var c=raw.committed[id]
  if e.is_empty() or not c is Dictionary or c.size()!=3 or c.get("map")!=e.map or c.get("domain")!=e.domain or not c.get("first") is bool:return false
  if not gate(g,e) or not g.get("visited",[]).has(e.map) or not raw.witnessed.has(e.domain):return false
  if c.first!=(raw.witnessed[e.domain]==id):return false
 for domain in raw.witnessed:
  var id=raw.witnessed[domain]
  if not id is String or not raw.committed.has(id) or raw.committed[id].domain!=domain or not raw.committed[id].first:return false
 for id in raw.pending:
  if not id is String or not raw.committed.has(id):return false
 return true
static func center(event:Dictionary)->Vector2i:return Vector2i(int(event.cell[0]),int(event.cell[1]))
static func distance(a:Vector2i,b:Vector2i)->int:return absi(a.x-b.x)+absi(a.y-b.y)
static func accessible(state,event:Dictionary)->bool:
 var pos=center(event);var map=state.map_data()
 if not state.valid_cell(pos,map) or not state.door_at(pos).is_empty():return false
 # Keep actual occupied point/portal cells and active roaming entities clear.
 # Shallow residues never become points or alter the collision mask.
 for p in state.field_points():
  if state.point_available(str(p.id)) and Vector2i(p.x,p.y)==pos:return false
  if p.get("kind","") in ["npc","wild"] and distance(Vector2i(p.x,p.y),pos)<=1:return false
 # Require an unobstructed Manhattan approach, not proximity through a wall.
 var from=state.position()
 if distance(from,pos)>int(event.radius_cells):return false
 var frontier=[from];var seen={from:true}
 while not frontier.is_empty():
  var cell:Vector2i=frontier.pop_front()
  if cell==pos:return true
  for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var next=cell+d
   if seen.has(next) or distance(from,next)>int(event.radius_cells) or not state.valid_cell(next,map) or not state.door_at(next).is_empty() or not state.point_at(next).is_empty():continue
   seen[next]=true;frontier.append(next)
 return false
static func choose(state)->Dictionary:
 var r=state.g.interference
 if not r.pending.is_empty():return {}
 var best:Dictionary={};var shortest=999
 for e in events():
  if state.g.map!=e.map or r.committed.has(e.id) or not gate(state.g,e) or not accessible(state,e):continue
  # An unstarted sequel has an explicit credits admission, not an accidental step trigger.
  if e.id=="INT-10" and state.g.ordinaryHours.phase=="idle":continue
  var dist=distance(state.position(),center(e))
  if dist<shortest or (dist==shortest and (best.is_empty() or e.id<best.id)):best=e;shortest=dist
 return best
static func commit(old:Dictionary,event:Dictionary)->Dictionary:
 if event.is_empty() or old.committed.has(event.id) or not old.pending.is_empty():return {}
 var next=old.duplicate(true);var first=not next.witnessed.has(event.domain)
 next.committed[event.id]={"map":event.map,"domain":event.domain,"first":first}
 if first:next.witnessed[event.domain]=event.id
 next.pending.append(event.id)
 return next
static func acknowledge(old:Dictionary,id:String)->Dictionary:
 if not old.pending.has(id):return {}
 var next=old.duplicate(true);next.pending.erase(id);return next
static func pages(state,event:Dictionary)->Array:
 if not state.g.interference.committed.has(event.id):return []
 var rows=event.first if event.id in ["INT-10","INT-13"] or state.g.interference.committed[event.id].first else event.later
 var output=[]
 for line in rows:
  var who=str(line.speaker);var role=who.to_lower()
  if role=="mercer":role="officer"
  if who=="Dr. Soren":role="soren"
  var candidates={"vale":["training","briefing"],"officer":["deploy","register"],"rhea":["rival","rhea-closing","rhea-field","alder-rhea","rhea-thirteen"],"rao":[],"june":["return-june","dark-june-platform"]}.get(role,[])
  var present=state.field_points().any(func(p):return p.id in candidates and state.point_available(str(p.id)))
  # No personal disclosure; Rao speaks as a technical follow-up on a
  # previously established authenticated in-world contact.
  var speaker=who.to_upper()+("" if present else " / COMMS")
  var expression="concern" if str(line.portrait) in ["startled","alert"] else "focused" if str(line.portrait) in ["analytical","focused","resolved"] else "neutral"
  if role=="soren":expression={"analytical":"skeptical","focused":"focused","concern":"concern","resolved":"resolved","relieved":"relieved"}.get(str(line.portrait),"neutral")
  var beats={"vale":{"delighted":"delight","animated":"speculation","startled":"realization","focused":"command","analytical":"speculation","concern":"concern"},"rao":{"analytical":"skepticism","focused":"conviction","resolved":"conviction"},"rhea":{"startled":"concern","alert":"preparation","focused":"resolve","concern":"concern","resolved":"resolve"},"officer":{"alert":"vigilance","focused":"protection","resolved":"reassurance","concern":"protection"}}
  var beat=str(line.get("vitalityBeat",beats.get(role,{}).get(str(line.portrait),"")))
  var text=str(line.text)
  if event.id=="INT-13":
   if who=="Mercer" and text.begins_with("Wait."):
    text="You disconnected Relay 06 and sent the people a separate advisory. This bank was intact when you left. So why is the same receiver standing in our Operations room?" if state.g.deadAirChapter.relay.route=="quiet" else "We kept the upper warning circuit under observation. This bank was intact when you left; nothing was connected to it. The receiver has followed you back into the building."
   if who=="Rao" and state.g.observations.has("vestigia-meridian-alder-pause"):
    text="We honored your pause request in Alder Basin. Our independent clock recorded the containment alarm anyway. I'm not shutting that clock down. The original observation belongs to more than one institution."
  output.append({"speaker":speaker,"role":role,"expression":expression,"vitalityBeat":beat,"manifestationBeat":str(line.get("manifestationBeat","")),"pose":"talk","text":text,"humanityScene":"INTERFERENCE_"+event.id})
  if event.id=="INT-13" and who=="Vale" and text.begins_with("That is the receiver"):
   output.append({"speaker":"FIELD RECORD","role":"","text":"The receiver stands unplugged in the Operations hall. Beyond the glass, a plated outline resolves inside the rain.","crisis_sequence":"relay_return","music_cue":"vestigia_crisis"})
   output.append({"speaker":"VALE","role":"vale","expression":"concern","vitalityBeat":"realization","text":"There! That outline again. In the first recording it was on the other side of the window. Now the whole station is standing behind our desks. Mercer, we've got to stop assuming a closed door keeps us safe."})
   output.append({"speaker":"FIELD RECORD","role":"","text":"The reconstructed receiver trace contains three different outlines: a ring of figures, an empty silhouette, and a pair suspended over a threshold. The recording does not establish their identities.","crisis_sequence":"choral_trace","music_cue":"vestigia_crisis"})
  if event.id=="INT-10" and who=="June":
   output.append({"speaker":"FIELD RECORD","role":"","text":"The same fault appears on county cameras and in the Directorate. Then the emergency relay registers an immense moving form behind both buildings.","crisis_sequence":"primordial_hint","music_cue":"vestigia_crisis"})
   output.append({"speaker":"VALE","role":"vale","expression":"concern","vitalityBeat":"realization","text":"That was on both cameras! Did you see the plates turn? The buildings moved when it moved. Oh, this is awful. I need the original recordings, not the terminal reconstruction. Mercer, keep everyone away from that glass."})
   output.append({"speaker":"FIELD RECORD","role":"","text":"The independent recording resolves a fixed foreground and two distant architectural boundaries folding toward agreement. Their scale cannot be established.","crisis_sequence":"archival_alignment","music_cue":"wv6_architecture_existence"})

 return output
static func inspect_event(state)->Dictionary:
 var best:Dictionary={};var minimum=99
 for e in events():
  if e.map!=state.g.map or not state.g.interference.committed.has(e.id):continue
  var d=distance(state.position(),center(e))
  if d<=1 and d<minimum:minimum=d;best=e
 return best
