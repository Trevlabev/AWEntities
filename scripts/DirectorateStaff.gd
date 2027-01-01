extends RefCounted
## Native field-point definitions for the four already authored HUMANITY III
## ambient exchanges. The optional staff walk along authored work circuits.
## State owns their current transient positions, and all interaction uses those
## positions. Case facts remain the sole durable authority.
const Poses=preload("res://scripts/ActorPoseLibrary.gd")
const Appearance=preload("res://scripts/RecruitAppearance.gd")
const PAIRS=[
 {"id":"personnel","names":["Nadia Bell","Eli Carver"],"map":"reception","title":"Personnel staff","topic":"ambient_personnel","one":[2,8],"two":[4,8],"a":[1,3,3,1,5,1,1],"b":[3,6,1,3,1,6,0]},
 {"id":"research","names":["Saskia Chen","Theo Marsh"],"map":"lab","title":"Research staff","topic":"ambient_research","one":[2,5],"two":[3,5],"a":[4,2,7,4,6,6,2],"b":[5,4,2,5,5,1,1]},
 {"id":"maintenance","names":["Milo Reyes","Ada Kline"],"map":"lab","title":"Maintenance staff","topic":"ambient_maintenance","one":[17,9],"two":[18,9],"a":[6,5,3,1,2,3,3],"b":[0,4,2,3,3,2,0]},
 {"id":"operations","names":["Faye Voss","Ben Ortiz"],"map":"operations","title":"Operations staff","topic":"ambient_operations","one":[3,8],"two":[5,7],"a":[7,7,1,1,3,5,3],"b":[2,2,8,4,7,4,0]},
]
# Short, non-overlapping walk circuits. Every entry is adjacent to the next.
# The two researchers use the actual return-instrument work area on return.
const ROUTINES={
 # Keep the mandatory mail shelf and approach unobstructed.
 "personnel-staff-one":[[2,8],[2,7],[2,6]],
 "personnel-staff-two":[[4,8],[4,7],[4,6],[4,5]],
 "research-staff-one":[[2,5],[2,4],[3,4]],
 "research-staff-two":[[3,5],[4,5],[4,4]],
 "maintenance-staff-one":[[17,9],[17,8],[16,8]],
 # The laboratory east portal is immediately north at (18,6).
 "maintenance-staff-two":[[18,9],[18,8]],
 "operations-staff-one":[[3,8],[3,7],[3,6]],
 "operations-staff-two":[[5,7],[5,6],[5,5]]
}
const RETURN_ROUTINES={
 "research-staff-one":[[11,8],[11,9]],
 "research-staff-two":[[12,8],[12,9]]
}
const DUTIES={
 "personnel-staff-one":["MAIL","Sorting incoming mail"],
 "personnel-staff-two":["INTAKE","Reviewing intake files"],
 "research-staff-one":["READINGS","Checking the partner trials"],
 "research-staff-two":["MODELS","Comparing research records"],
 "maintenance-staff-one":["CABLING","Inspecting the instrument wiring"],
 "maintenance-staff-two":["EQUIPMENT","Checking the independent equipment"],
 "operations-staff-one":["CASEFILES","Sorting field reports"],
 "operations-staff-two":["SUPPLIES","Checking the duty handover"]
}
static func runtime_route(state,role:String)->Array:
 if state.g.get("returnSpine",{}).get("returned",false) and RETURN_ROUTINES.has(role):return RETURN_ROUTINES[role]
 return ROUTINES.get(role,[])
static func home_at_station(state,role:String)->bool:
 if role.begins_with("personnel"):return state.flag("register")
 if role.begins_with("research") or role.begins_with("maintenance"):return state.flag("training") or state.g.get("returnSpine",{}).get("returned",false)
 return state.flag("deployed")
static func cell(v:Array)->Vector2i:
 return Vector2i(int(v[0]),int(v[1]))
# Reserve every authored point, door, and packet location, including those
# which are not yet visible. A staff member must never conceal a collectible.
static func legal_cell(state,pos:Vector2i)->bool:
 if not state.valid_cell(pos,state.map_data()) or not state.door_at(pos).is_empty():return false
 if state.map_data().points.any(func(p):return Vector2i(p.x,p.y)==pos):return false
 for p in state.VESTIGIA_PACKETS:
  if p.map==state.g.map and Vector2i(p.x,p.y)==pos:return false
 for p in state.dossier_definition.get("packets",[]):
  if p.map==state.g.map and Vector2i(p.x,p.y)==pos:return false
 for p in state.EpisodeConclusion.WITNESSES:
  if p.map==state.g.map and Vector2i(p.x,p.y)==pos:return false
 return true
static func initial(state)->Dictionary:
 var actors={}
 for pair in PAIRS:
  if pair.map!=state.g.map:continue
  for tail in ["one","two"]:
   var role=pair.id+"-staff-"+tail
   var route=runtime_route(state,role)
   # Fallback remains the original position if the designed circuit is not
   # admitted by this map build. Do not jump over a newly blocked cell.
   if route.is_empty() or not route.all(func(v):return legal_cell(state,cell(v))):
    route=[pair[tail]]
   var at_end=home_at_station(state,role) and route.size()>1
   actors[role]={"route":route,"index":route.size()-1 if at_end else 0,"direction":-1 if at_end else 1,"pause":0}
 return {"map":str(state.g.map),"actors":actors}
static func current(state)->Dictionary:
 var runtime=state.staff_runtime
 return runtime if runtime.get("map","")==state.g.map else initial(state)
static func duty(state,role:String)->Array:
 if role.begins_with("personnel") and state.g.ordinaryHours.phase=="closed":
  if state.OrdinaryHours.maren_returned(state.g) and bool(state.g.deadAirChapter.relay.delivered):return ["INDEPENDENT DATE","Separating received notices from confirmed duties"] if role.ends_with("one") else ["ACTIVE ROSTER","Verifying assignments with staff"]
  if state.OrdinaryHours.maren_returned(state.g):return ["TRANSFER ARCHIVE","Retaining the original office assignment"] if role.ends_with("one") else ["PERSONNEL","Updating the active desk roster with Maren"]
  return ["PERSONNEL","Retaining Maren’s original transfer while she is on leave"]
 if state.g.deadAirChapter.phase!="idle":
  if role.begins_with("operations"):return ["RELAY 06","Preserving both independent warning records"]
  if role.begins_with("research"):return ["CONDITIONAL TRACE","Comparing independent timestamps"]
  if role.begins_with("maintenance"):return ["ISOLATION","Checking that the receivers have separate feeds"]
 if state.g.alderBasin.phase!="idle":
  if role.begins_with("operations"):return ["COUNTY SURVEY","Comparing the original and displaced property records"]
  if role.begins_with("research"):return ["BOUNDARY STUDY","Measuring the displaced address without intervention"]
 if role.begins_with("research") and state.g.get("returnSpine",{}).get("returned",false):
  return ["RETURN DATA","Comparing the independent return readings"] if role.ends_with("one") else ["TRACE","Retaining both measured addresses"]
 if role.begins_with("maintenance") and state.g.get("returnSpine",{}).get("returned",false):
  return ["RETURN TETHER","Checking the physical return apparatus"] if role.ends_with("one") else ["LAMP TEST","Keeping the independent lamp isolated"]
 if state.flag("darkReunited"):
  if role.begins_with("personnel"):return ["JUNE'S FILE","Updating June's return record"] if role.ends_with("one") else ["PERSONNEL","Returning the held mail to June"]
  if role.begins_with("operations"):return ["JUNE'S RETURN","Keeping June's path clear"] if role.ends_with("one") else ["HANDOVER","Keeping June's rest undisturbed"]
 if role.begins_with("operations") and state.flag("certification"):
  return ["GUEST RECORDS","Separating the guests' records from the incident file"] if role.ends_with("one") else ["HANDOVER","Reviewing the recovered field reports"]
 return DUTIES.get(role,["DUTY","Working at the station"])
# Only called while field input is idle. Current position is authoritative,
# not a cosmetic offset. No durable case mutation or random timer state.
static func patrol(state)->Dictionary:
 var runtime=current(state).duplicate(true)
 var result={"runtime":runtime,"moved":false}
 if runtime.actors.is_empty():return result
 var occupied={}
 for p in state.field_points():occupied[Vector2i(p.x,p.y)]=true
 var recruit=state.position()
 for id in runtime.actors:
  var actor=runtime.actors[id]
  var route=actor.route
  var from=cell(route[int(actor.index)])
  if route.size()<2 or abs(recruit.x-from.x)+abs(recruit.y-from.y)<=2:continue
  if int(actor.pause)>0:actor.pause=int(actor.pause)-1;continue
  var next=int(actor.index)+int(actor.direction)
  if next<0 or next>=route.size():
   actor.direction=-int(actor.direction)
   next=int(actor.index)+int(actor.direction)
  if next<0 or next>=route.size():continue
  var to=cell(route[next])
  if abs(from.x-to.x)+abs(from.y-to.y)!=1 or occupied.has(to) or abs(to.x-recruit.x)+abs(to.y-recruit.y)<=1 or not legal_cell(state,to):continue
  occupied.erase(from);occupied[to]=true
  actor.index=next
  if next==0 or next==route.size()-1:
   actor.direction=-int(actor.direction);actor.pause=8 if next==route.size()-1 else 4
  result.moved=true
 return result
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
 var runtime=current(state)
 for row in PAIRS:
  if row.map!=state.g.map:continue
  for tail in ["one","two"]:
   var role=row.id+"-staff-"+tail
   var actor=runtime.actors.get(role,{})
   var route=actor.get("route",[row[tail]])
   var index=clampi(int(actor.get("index",0)),0,route.size()-1)
   var at=route[index];var pos=cell(at)
   # The whole itinerary was reserved/validated at admission and again
   # on every committed move. Avoid rescanning all packet records on every
   # projected point in native route finding.
   if not state.valid_cell(pos,state.map_data()) or not state.door_at(pos).is_empty() or state.map_data().points.any(func(p):return Vector2i(p.x,p.y)==pos) or result.any(func(p):return Vector2i(p.x,p.y)==pos):continue
   var work=duty(state,role)
   result.append({"id":role,"kind":"npc","x":pos.x,"y":pos.y,"asset":"map-officer","label":str(row.names[0] if tail=="one" else row.names[1]).to_upper(),"staff":true,"duty_title":work[0],"duty":work[1],"at_station":index==route.size()-1 and route.size()>1})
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
 if unlocked and state.g.deadAirChapter.phase!="idle" and pair.id in ["operations","research","maintenance"]:
  var one="Lena kept both recordings. Make sure the county gets a warning, not a person's private testimony." if pair.id=="operations" else "The receivers agree on the voice and disagree on when it will speak. Keep them on separate channels."
  var two="The original stays intact. We only need the technical comparison."
  pages=[{"speaker":name1,"role":pair.id+"-staff-one","text":one,"pose":"talk"},{"speaker":name2,"role":pair.id+"-staff-two","text":two,"pose":"talk"}]
 elif unlocked and state.g.alderBasin.phase!="idle" and pair.id in ["operations","research"]:
  pages=[{"speaker":name1,"role":pair.id+"-staff-one","text":"The old parcel plan has the same address in a different place. We're keeping the resident's account with both copies.","pose":"talk"},{"speaker":name2,"role":pair.id+"-staff-two","text":"Don't mark the newer version as automatically right. The county can tell us which house she actually lives in.","pose":"talk"}]
 # Workstation conversations add a brief, personal detail only when the
 # corresponding duty is visibly active. No implied new evidence/quest.
 var point=points(state).filter(func(p):return str(p.id)==role)
 if not point.is_empty() and point[0].at_station:
  var line=workstation_line(state,role)
  if not line.is_empty():
   pages.append({"speaker":name1 if role.ends_with("-one") else name2,"role":role,"text":line,"pose":"talk"})
 return {"kind":"dialogue","pages":pages}
static func workstation_line(state,role:String)->String:
 if role.begins_with("personnel") and state.g.ordinaryHours.phase=="closed":
  if state.OrdinaryHours.maren_returned(state.g) and bool(state.g.deadAirChapter.relay.delivered):return "I’ve left the original date on the file. The appointment hasn’t been confirmed." if role.ends_with("one") else "The revised roster tells us where people actually are, not where a notice expects them to be."
  if state.OrdinaryHours.maren_returned(state.g):return "The old transfer is no longer an active instruction. It’s an original, and it stays in the case." if role.ends_with("one") else "That is Maren at the terminal by the far wall. She asked for a workstation she could see the exit from."
  return "Maren’s taking paid time away. Her temporary assignment will be ready when she comes back."
 if state.g.deadAirChapter.phase!="idle" or state.g.alderBasin.phase!="idle":return ""
 if state.flag("darkReunited"):
  match role:
   "personnel-staff-one":return "I'm filing June as returned. The strange dates stay in the case; her name goes back on the roster."
   "personnel-staff-two":return "The envelope can wait until she's ready to open it. No need to make her first day back another interview."
   "operations-staff-one":return "I can finish the paperwork from this side of the room. Let June have a little quiet."
   "operations-staff-two":return "No one needs to crowd the doorway. We can catch up with her later."
 if state.g.get("returnSpine",{}).get("returned",false):
  match role:
   "research-staff-one":return "I'm keeping both return readings on the workbench. If one instrument was wrong, we still need to know why."
   "research-staff-two":return "Two different addresses, and you came back to one of them. I want the original readings, not a tidier version."
   "maintenance-staff-one":return "I don't want someone replacing a component in the middle of the test. Leave the apparatus as Vale found it."
   "maintenance-staff-two":return "We need the lamp separate from the switch. If it stays dark, that matters as much as if it lights."
 if state.flag("register") and role=="personnel-staff-one" and state.g.observations.has("story-quality-misdirected-mail"):
  return "I'm keeping June's envelope here, not with the outgoing post. If she walks in, I want it where she left it."
 if state.flag("training") and role=="research-staff-one":
  return "Keep the unsuccessful trial sheets. Your partner's response told us something, even when the procedure didn't work."
 if state.flag("certification") and role=="operations-staff-one":
  return "I'm keeping the guest names on a separate page from the incident. They aren't specimens."
 return ""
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
static func look(role:String,direction:String,frame:int=0)->AtlasTexture:
 var p=profile(role)
 return Appearance.sprite_texture(p,direction,frame) if not p.is_empty() else null
static func face(role:String)->String:
 return "right" if role.ends_with("-one") else "left"
static func apply_frame(actor:Sprite2D,role:String,dir:String,frame:int):
 var key=dir+":"+str(frame)
 if actor.get_meta("staff_frame","")==key:return
 var tex=look(role,dir,frame)
 if tex==null:return
 actor.texture=tex
 # Keep scale calibrated once to the identity's neutral artwork; each
 # walking frame only adjusts the planted sole anchor, not actor height.
 var scale_value=float(actor.get_meta("staff_calibrated_scale",0.0))
 if scale_value<=0.0:
  var neutral=look(role,"down",0)
  var box=Poses.visible_bounds(neutral)
  scale_value=36.0/maxf(box.size.y,1.0)
  actor.set_meta("staff_calibrated_scale",scale_value)
 var bounds=Poses.visible_bounds(tex)
 actor.scale=Vector2.ONE*scale_value
 actor.offset=tex.get_size()*.5-Vector2(bounds.get_center().x,bounds.end.y)
 actor.set_meta("staff_frame",key)
static func project(objects:Node,state,reduced:bool=false):
 var active={}
 for point in points(state):
  var id=str(point.id);active[id]=true
  var actor=objects.get_node_or_null("Point_"+id) as Sprite2D
  var target=Vector2(float(point.x)*24+12,float(point.y)*24+24)
  if actor==null:
   actor=Sprite2D.new();actor.name="Point_"+id
   actor.position=target
   actor.texture=look(id,face(id))
   if actor.texture==null:actor.free();continue
   actor.material=Appearance.material(profile(id),false)
   actor.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
   apply_frame(actor,id,face(id),0)
   actor.set_meta("staff_actor",true)
   actor.set_meta("staff_target",target)
   objects.add_child(actor)
  actor.set_meta("point",point)
  # A legacy save may restore directly on an added point. Never cover the
  # recruit or make leaving the cell impossible.
  actor.visible=state.position()!=Vector2i(point.x,point.y)
  if actor.get_meta("staff_target",Vector2.INF)==target:continue
  actor.set_meta("staff_target",target)
  var prior=actor.get_meta("staff_tween") if actor.has_meta("staff_tween") else null
  if prior is Tween and prior.is_valid():prior.kill()
  var travel=target-actor.position
  if reduced or travel.length()>25.0:
   actor.position=target;actor.set_meta("staff_walking",false);apply_frame(actor,id,"up" if point.at_station else face(id),0)
  else:
   var dir="right" if travel.x>0 else "left" if travel.x<0 else "down" if travel.y>0 else "up"
   actor.set_meta("staff_walking",true);actor.set_meta("staff_direction",dir);apply_frame(actor,id,dir,1)
   var tween=actor.create_tween();actor.set_meta("staff_tween",tween)
   tween.tween_property(actor,"position",target,.48)
   tween.tween_callback(finish_walk.bind(actor,id))
 for actor in objects.get_children():
  if actor is Sprite2D and actor.get_meta("staff_actor",false) and not active.has(str(actor.get_meta("point",{}).get("id",""))):
   actor.hide();actor.queue_free()
static func finish_walk(actor:Sprite2D,id:String):
 if not is_instance_valid(actor):return
 actor.set_meta("staff_walking",false)
 apply_frame(actor,id,"up" if actor.get_meta("point",{}).get("at_station",false) else face(id),0)
static func animate(objects:Node,state,elapsed:float,reduced:bool):
 # Actors already hold the latest projected native point from project().
 # Do not reconstruct admissions/packet checks for every animation frame.
 for actor in objects.get_children():
  if not actor is Sprite2D or not actor.get_meta("staff_actor",false) or not actor.visible:continue
  var point:Dictionary=actor.get_meta("point",{})
  if point.is_empty():continue
  var id=str(point.id)
  if actor.get_meta("staff_walking",false):
   if reduced:
    var tween=actor.get_meta("staff_tween") if actor.has_meta("staff_tween") else null
    if tween is Tween and tween.is_valid():tween.kill()
    actor.position=actor.get_meta("staff_target",actor.position)
    finish_walk(actor,id)
   else:
    var frame=[1,2,3,2][posmod(floori(elapsed*10.0),4)]
    apply_frame(actor,id,str(actor.get_meta("staff_direction",face(id))),frame)
   continue
  var dir="up" if point.at_station else face(id)
  if not reduced and not point.at_station:
   var slot=posmod(floori(elapsed*0.4)+int(point.x),6)
   if slot==0:dir="up"
   elif slot==1:dir="down"
  apply_frame(actor,id,dir,0)
