extends RefCounted
## A read-only projection of the existing completed Episode Zero state.
## There is no new story ledger, date source, ending flag, unlock, or reward.
const ROOT="res://assets/world/dressing/"
static func ready(state)->bool:
 return state.causal_return() and state.flag("resolved") and state.flag("darkReunited") and bool(state.g.returnSpine.dark_exit) and bool(state.g.liminalChapter.debrief) and bool(state.g.returnSpine.future)
static func record(state)->Dictionary:
 if not ready(state):return {}
 return {"subject":str(state.g.name),"date":"TOMORROW","location":"FIELD OPERATIONS","title":"EPISODE ZERO / THE RIGHT OF RETURN","body":"The origin of the signal remains unknown."}
static func pages(state)->Array:
 if not ready(state):return []
 var saw_clock=state.g.observations.has("story-punchclock")
 var saw_mail=state.g.observations.has("story-quality-misdirected-mail")
 var callback="June's punch card and envelope were dated tomorrow. Now this one has my name." if saw_clock and saw_mail else ("June's punch card was dated tomorrow, too." if saw_clock else "It's a return record. I haven't gone anywhere.")
 var rows=[
  {"speaker":"RHEA","role":"rhea","expression":"concern","manifestationBeat":"worried","pose":"concern","sceneAction":"rhea_closing","text":"Hang on. That's your name. And that says tomorrow. It literally says tomorrow."},
  {"speaker":"RECRUIT","role":"recruit","expression":"concern","text":callback},
  {"speaker":"FIELD RECORD","role":"","text":"Printed today. Date field: Tomorrow. Original preserved.","crisis_sequence":"time","music_cue":"vestigia_tomorrow"},
  {"speaker":"VALE / COMMS","role":"vale","expression":"focused","vitalityBeat":"realization","pose":"talk","text":"I watched the printer feed it out. Two destinations for one door; two dates for one return. Oh. It's a record, not a prediction we can verify. Nobody treats it as an order."},
  {"speaker":"ANIKA RAO / MERIDIAN COMMS","role":"rao","vitalityBeat":"conviction","expression":"focused","illustration":"meridian-rao","text":"Our schedule says the trial went ahead after my stop order. You have a return slip from tomorrow? I need the timestamp and whoever it names."},
  {"speaker":"ADRIAN MERCER","role":"officer","expression":"focused","manifestationBeat":"protective_concern","text":"Time and printer, not the name. The original slip stays here. We're not sending someone out just because a slip says they came back."},
  {"speaker":"ANIKA RAO / MERIDIAN COMMS","role":"rao","vitalityBeat":"disagreement","expression":"skeptical","illustration":"meridian-rao","text":"Then I want an independent review of both originals. File it as a personnel dispute and I'll bring the discrepancy to your oversight board myself."},
  {"speaker":"JUNE","role":"june","expression":"relieved","manifestationBeat":"recognition","pose":"talk","sceneAction":"episode_june","music_cue":"leitmotif_june","text":"I spent so long watching a departure board. I can't watch another one. Can we go somewhere with the sky? I want to talk about anything else."},
  {"speaker":"RHEA","role":"rhea","expression":"relieved","manifestationBeat":"relieved","pose":"talk","sceneAction":"rhea_closing","text":"Absolutely. Let's find a bench outside. The paperwork can wait. We'll come back together."},
  {"speaker":"FIELD RECORD","role":"","text":"EPISODE ZERO / THE RIGHT OF RETURN. June is home. The emergency is over; the wider phenomenon is not."}]

 state.consequentia_insert(rows,3,"CQ-02")
 for p in rows:
  p.humanityScene="EPISODE_ZERO_CONCLUSION"
  if state.g.map!="operations":p.erase("sceneAction")
 return rows
static func project(objects:Node,state):
 project_witnesses(objects,state)
 # A newly printed physical slip belongs to the existing case board only after
 # the actual debrief. Its subject/date become readable only when investigated.
 if state.g.map!="operations":return
 var board=objects.get_node_or_null("Point_story-caseboard") as Sprite2D
 if board==null:return
 var slip=objects.get_node_or_null("EpisodeReturnSlip") as Sprite2D
 var show_record=state.causal_return() and state.flag("darkReunited") and state.g.liminalChapter.debrief
 if not show_record:
  if slip!=null:slip.hide()
  return
 if slip==null:
  var tex=load(ROOT+"future-return-slip-world.png") as Texture2D
  if tex==null:return
  slip=Sprite2D.new();slip.name="EpisodeReturnSlip";slip.texture=tex
  slip.position=board.position+Vector2(7,-22)
  slip.scale=Vector2.ONE*15.0/tex.get_width()
  slip.rotation=-.10;slip.z_index=2
  slip.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  slip.set_meta("source_point","story-caseboard")
  objects.add_child(slip)
 slip.show()

# VESTIGIA: four small physical anchors for optional witness scenes. Placement
# is an existing field point, never a new quest, reward or cosmological fact.
const WITNESSES=[
 {"id":"vestigia-witness-held","map":"orientation","x":16,"y":4,"label":"JUNE’S WORKSTATION","asset":"res://assets/world/waiting-bench.png","width":38.0,"height":32.0},
 {"id":"vestigia-witness-home","map":"operations","x":13,"y":4,"label":"A PLACE TO REST","asset":"res://assets/world/waiting-bench.png","width":38.0,"height":32.0},
 {"id":"vestigia-witness-motel","map":"motel","x":6,"y":4,"label":"MARA'S TEA TABLE","asset":"res://assets/world/motel-mugs.png","width":34.0,"height":36.0},
 {"id":"vestigia-witness-archive","map":"astral_archive","x":10,"y":13,"label":"TWO ADDRESSES","asset":"res://assets/world/dressing/foundry-astral-training-transcript.png","width":34.0,"height":36.0}
]
static func witness_active(state,id:String)->bool:
 match id:
  "vestigia-witness-held":return state.g.map=="orientation" and state.flag("register") and not state.flag("darkReunited")
  "vestigia-witness-home":return state.g.map=="operations" and state.causal_return() and state.flag("darkReunited") and state.g.liminalChapter.debrief
  "vestigia-witness-motel":return state.g.map=="motel" and state.flag("resolved") and state.g.liminalChapter.mara
  "vestigia-witness-archive":return state.g.map=="astral_archive" and state.astral_expanded() and state.g.astralTopology.archive=="substituted"
 return false
static func witness_points(state,occupied:Array)->Array:
 var result=[]
 for row in WITNESSES:
  if not witness_active(state,row.id):continue
  var pos=Vector2i(row.x,row.y)
  if not state.valid_cell(pos,state.map_data()) or not state.door_at(pos).is_empty():continue
  if occupied.any(func(p):return Vector2i(p.x,p.y)==pos):continue
  var point=row.duplicate(true);point.kind="story";point.vestigia_witness=true
  result.append(point)
 return result
static func witness_interaction(state,id:String)->Dictionary:
 if not witness_active(state,id) or not state.coherence_at(id):return {}
 var offers=state.personhood_topics(id)
 if offers.size()!=1:
  var repeat={
   "vestigia-witness-held":"The place is still empty. Nothing here tells you where June went.",
   "vestigia-witness-home":"An ordinary place to rest. June is home; the questions can wait.",
   "vestigia-witness-motel":"The tea has gone cold. The guests can decide whether or when to return.",
   "vestigia-witness-archive":"J-00: one departure, two destinations. The cause remains unknown."
  }.get(id,"")
  return {"kind":"dialogue","message":repeat,"pages":[]}
 var source=offers[0]
 return {"kind":"vestigiaWitness","point":id,"id":source.id,"token":source.token,"pages":source.pages.duplicate(true),"message":source.label}
static func project_witnesses(objects:Node,state):
 var seen={}
 for point in state.field_points():
  if not point.get("vestigia_witness",false):continue
  var id=str(point.id);seen[id]=true
  var node=objects.get_node_or_null("Point_"+id) as Sprite2D
  if node==null:
   var tex=load(str(point.asset)) as Texture2D
   if tex==null or tex.get_width()<=0 or tex.get_height()<=0:continue
   node=Sprite2D.new();node.name="Point_"+id;node.texture=tex
   node.position=Vector2(float(point.x)*24+12,float(point.y)*24+24)
   node.scale=Vector2.ONE*minf(float(point.width)/tex.get_width(),float(point.height)/tex.get_height())
   node.offset=Vector2(0,-tex.get_height()*.5);node.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
   node.set_meta("point",point);node.set_meta("vestigia_witness",true)
   objects.add_child(node)
  node.visible=state.position()!=Vector2i(point.x,point.y) and id!="vestigia-witness-held"
 for node in objects.get_children():
  if node.has_meta("vestigia_witness") and not seen.has(str(node.name).trim_prefix("Point_")):
   objects.remove_child(node);node.queue_free()
