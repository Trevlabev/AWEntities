extends RefCounted
## Native field-point definitions for the four already authored HUMANITY III
## ambient exchanges. All points are static, optional, and use State's existing
## validated adjacency/movement/interaction procedures. No durable facts.
const Poses=preload("res://scripts/ActorPoseLibrary.gd")
const Appearance=preload("res://scripts/RecruitAppearance.gd")
const PAIRS=[
 {"id":"personnel","names":["Nadia Bell","Eli Carver"],"map":"reception","title":"Personnel staff","topic":"ambient_personnel","one":[2,8],"two":[4,8],"a":[1,3,3,1,5,1,1],"b":[3,6,1,3,1,6,0]},
 {"id":"research","names":["Saskia Chen","Theo Marsh"],"map":"lab","title":"Research staff","topic":"ambient_research","one":[2,5],"two":[3,5],"a":[4,2,7,4,6,6,2],"b":[5,4,2,5,5,1,1]},
 {"id":"maintenance","names":["Milo Reyes","Ada Kline"],"map":"lab","title":"Maintenance staff","topic":"ambient_maintenance","one":[17,9],"two":[18,9],"a":[6,5,3,1,2,3,3],"b":[0,4,2,3,3,2,0]},
 {"id":"operations","names":["Faye Voss","Ben Ortiz"],"map":"operations","title":"Operations staff","topic":"ambient_operations","one":[3,8],"two":[5,7],"a":[7,7,1,1,3,5,3],"b":[2,2,8,4,7,4,0]},
]
static func pair_for(role:String)->Dictionary:
 for p in PAIRS:
  if role in [p.id+"-staff-one",p.id+"-staff-two"]:return p
 return {}
static func is_staff(role:String)->bool:return not pair_for(role).is_empty()
static func profile(role:String)->Dictionary:
 var row=pair_for(role)
 if row.is_empty():return {}
 var v=row.a if role.ends_with("-one") else row.b
 var result={}
 for i in Appearance.IDS.size():result[Appearance.IDS[i]]=int(v[i])
 return result
static func points(state)->Array:
 var result=[]
 for row in PAIRS:
  if row.map!=state.g.map:continue
  for tail in ["one","two"]:
   var at=row[tail];var pos=Vector2i(at[0],at[1])
   # Definitions may never overwrite a door, canonical point or blocked cell.
   if not state.valid_cell(pos,state.map_data()) or not state.door_at(pos).is_empty():continue
   if state.map_data().points.any(func(p):return Vector2i(p.x,p.y)==pos):continue
   result.append({"id":row.id+"-staff-"+tail,"kind":"npc","x":at[0],"y":at[1],"asset":"map-officer","label":str(row.names[0] if tail=="one" else row.names[1]).to_upper(),"staff":true})
 return result
static func available(state,role:String)->bool:
 return points(state).any(func(p):return p.id==role)
static func dialogue(state,definition:Dictionary,role:String)->Dictionary:
 if not available(state,role) or not state.coherence_at(role):return {}
 var pair=pair_for(role);var pages=[]
 # The supplied actual text remains verbatim; assign speaker roles to its
 # physical individuals. No invented status, undisclosed information or rewards.
 var original=definition.get("topics",[]).filter(func(t):return t.id==pair.topic)
 if original.size()!=1:return {}
 var authored=original[0]
 var unlocked=state.Personhood.gate(state,str(authored.guard),"ambient")
 var source_one=str(authored.pages[0].speaker)
 var name1=str(pair.names[0]).to_upper();var name2=str(pair.names[1]).to_upper()
 if unlocked:
  for p in authored.pages:
   var page=p.duplicate(true)
   var first=p.speaker==source_one
   page.role=pair.id+"-staff-"+("one" if first else "two");page.speaker=name1 if first else name2
   pages.append(page)
 else:
  var reminder=""
  match str(pair.id):
   "personnel":reminder="New recruit? Start at the personnel desk up front."
   "research":reminder="Vale can introduce you to your partner. Ask her before you touch the equipment."
   "maintenance":reminder="Please leave the passage between the stations clear."
   "operations":reminder="Mercer is at the briefing station. He'll tell you where you're needed."
  var speaker_name=name1 if role.ends_with("-one") else name2
  if role.ends_with("-two"):
   match str(pair.id):
    "personnel":reminder="Mercer does intake. You want the desk near the entrance. Don't worry about the clock, it's been doing that all morning."
    "research":reminder="Vale is at the workstations. She likes questions, especially the ones we haven't answered yet."
    "maintenance":reminder="Watch your step by the cables. We just replaced those."
    "operations":reminder="Mercer has the field case. Bring him your kit questions before you leave."
  pages.append({"speaker":speaker_name,"role":role,"text":reminder,"pose":"talk"})
 # FABULA uses authored context rows; physical actors and old fallback remain.
 # New lines cannot unlock, complete or modify any gameplay event.
 if unlocked:
  var contextual=context_pages(state,definition,pair,role)
  if not contextual.is_empty():pages=contextual
 # A later visit reflects only facts actually committed in the connected arc.
 if unlocked and state.flag("darkReunited") and state.g.liminalChapter.debrief and pair.id=="operations":
  pages=[{"speaker":name1,"role":pair.id+"-staff-one","text":"June's back. I'm glad. I don't think I knew what to say if she wasn't.","pose":"talk"},{"speaker":name2,"role":pair.id+"-staff-two","text":"Maybe just say welcome home. That's enough.","pose":"talk"}]
 return {"kind":"dialogue","pages":pages}
static func context_pages(state,definition:Dictionary,pair:Dictionary,role:String)->Array:
 for row in definition.get("staff_contexts",[]):
  if row.pair!=pair.id or (not str(row.only).is_empty() and row.only!=role):continue
  if not state.Personhood.gate(state,str(row.guard),"ambient"):continue
  var pages=[]
  for source in row.pages:
   var index=int(source.index)
   if index not in [0,1]:return []
   pages.append({"speaker":str(pair.names[index]).to_upper(),"role":str(pair.id)+"-staff-"+("one" if index==0 else "two"),"text":str(source.text),"pose":"talk"})
  return pages
 return []
static func look(role:String,direction:String)->AtlasTexture:
 var p=profile(role)
 return Appearance.sprite_texture(p,direction,0) if not p.is_empty() else null
static func project(objects:Node,state):
 for point in points(state):
  var id=str(point.id);var actor=objects.get_node_or_null("Point_"+id) as Sprite2D
  if actor==null:
   actor=Sprite2D.new();actor.name="Point_"+id
   actor.position=Vector2(float(point.x)*24+12,float(point.y)*24+24)
   actor.set_meta("point",point)
   actor.texture=look(id,"right" if id.ends_with("-one") else "left")
   if actor.texture==null:continue
   actor.material=Appearance.material(profile(id),false)
   actor.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
   Poses.fit_static_world(actor,36.0)
   actor.set_meta("staff_look","right" if id.ends_with("-one") else "left")
   objects.add_child(actor)
  # A legacy save may restore directly on an added point. Never cover the
  # recruit or make leaving the cell impossible.
  actor.visible=state.position()!=Vector2i(point.x,point.y)
static func animate(objects:Node,state,elapsed:float,reduced:bool):
 for point in points(state):
  var id=str(point.id);var actor=objects.get_node_or_null("Point_"+id) as Sprite2D
  if not is_instance_valid(actor) or not actor.visible:continue
  var pair=pair_for(id);var dir="right" if id.ends_with("-one") else "left"
  if not reduced:
   # Unobtrusive periodic glances; no fake movement across authoritative cells.
   var slot=posmod(floori(elapsed*0.4)+int(point.x),6)
   if slot==0:dir="up"
   elif slot==1:dir="down"
  if actor.get_meta("staff_look","")==dir:continue
  var tex=look(id,dir)
  if tex!=null:actor.texture=tex;Poses.fit_static_world(actor,36.0);actor.set_meta("staff_look",dir)
