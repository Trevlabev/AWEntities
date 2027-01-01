extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(v:bool,txt:String):
 checks+=1
 if v:print("PASS ",txt)
 else:failures+=1;printerr("FAIL ",txt)
func _initialize():call_deferred("run")
func wait(t=.08):await create_timer(t).timeout
func pointer(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=down;w._gui_input(e)
func motion(w,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=p;w._gui_input(e)
func key(w,a:String):
 var e=InputEventAction.new();e.action=a;e.pressed=true;w._gui_input(e)
func execute(w,step:Dictionary,keyboard:bool=false):
 var k=str(step.part);var p=w.part_point(k);var kind=str(step.kind)
 if keyboard:
  w.selected=w.controls.find(k);key(w,"ui_accept")
  if kind=="drag":
   for i in range(4):key(w,"ui_right")
  if kind!="trace":key(w,"ui_accept")
 else:
  pointer(w,p,true)
  if kind=="drag":
   var t=w.target_point(k);motion(w,p.lerp(t,.4));motion(w,t);pointer(w,t,false)
  else:pointer(w,p,false)
 if kind=="hold":await wait(float(step.duration)+.22)
 else:await process_frame
func route_zone(m,zone:String)->bool:
 var s=m.state;var pts=s.map_data().points.filter(func(p):return p.id==S.Interstice.ZONES[zone].point)
 if pts.size()!=1:return false
 var p=pts[0];var path=s.route(Vector2i(p.x,p.y))
 if path.is_empty():return false
 for delta in path.steps:
  if not s.step(delta.x,delta.y):return false
 return s.nearby(p.id)
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await wait(.25)
 m.start_case();m.reduced_scene_motion=true
 m.state.choose("AWE-004");m.state.g.flags.training=true;m.state.g.flags.rival=true;m.state.g.flags.deployed=true;m.state.visit("motel");m.state.g.x=5;m.state.g.y=8
 var profiles=m.state.data.interstice_experiments
 ck(profiles.size()==63,"all canonical native profiles")
 var mapping=load("res://scripts/LiveSpecimenStimulus.gd").all_profiles();ck(mapping.size()==profiles.size() and mapping.keys().all(func(k):return profiles.has(k) and profiles[k].id==mapping[k].profile),"every authored profile maps exact native ID")
 var ids=mapping.keys();ids.sort();var specimens={}
 for id in ids:
  var unit=m.state.owned_unit(id);m.state.g.reserve.append(unit);m.state.learn(id,1,true);specimens[id]=str(unit.specimen_id)
 ck(m.state.project_to_interstice().ok,"native projection in isolated all-species fixture")
 if m.state.g.map!="interstice":quit(1);return
 m.load_map();await wait(.1)
 var tested={}
 for zone in ["autonomous","object","spatial"]:
  ck(route_zone(m,zone),"actual walkable habitat "+zone)
  for id in ids:
   var profile=profiles[id]
   if profile.zone!=zone:continue
   var sid=specimens[id];m.show_interstice_specimen(zone,sid);await wait(.05)
   var w=m.layer.get_node_or_null("LiveSpecimenStimulus")
   ck(w!=null and w.ready_model and not m.layer.has_node("PerformExperiment"),id+" physical model and no legacy action")
   if w==null or not w.ready_model:continue
   var state_before=m.state.g.duplicate(true);var family=str(w.family);var keyboard=not tested.has(family);var first=w.steps[0]
   # Cancel incomplete movement or elapsed observation. Every physical family is checked at an actual UI fixture.
   if keyboard:
    var p=w.part_point(str(first.part));pointer(w,p,true)
    if str(first.kind)=="trace":
     # Trace advances on actual contact; cancel by leaving and re-open before receipt.
     if is_instance_valid(w) and not w.finished:m.show_interstice_specimen(zone,sid)
    elif str(first.kind)=="hold":
     pointer(w,p,false);await wait(.12);key(w,"ui_cancel")
    elif str(first.kind)=="drag":
     motion(w,p.lerp(w.target_point(str(first.part)),.2));key(w,"ui_cancel")
    else:key(w,"ui_cancel")
    await process_frame
    ck(m.state.g==state_before,"incomplete/cancelled physical "+family+" leaves native record unchanged")
    w=m.layer.get_node_or_null("LiveSpecimenStimulus")
   if w==null:continue
   var local_steps=w.steps.duplicate(true)
   for i in range(local_steps.size()):
    if not is_instance_valid(w):break
    var step=local_steps[i];await execute(w,step,keyboard)
    if i<local_steps.size()-1:
     ck(is_instance_valid(w) and w.progress==i+1 and m.state.g==state_before,id+" partial stimulus never commits "+str(i))
   await wait(.08)
   var index=m.state.interstice_reserve_index(sid);var unit=m.state.g.reserve[index]
   ck(unit.ics.discoveries.has(profile.id) and int(unit.ics.bond)==int(profile.gain) and m.state.g.research[id].proof.get("ics_"+str(profile.id),false),id+" actual native receipt, bond and research")
   ck(m.layer.has_node("SpecimenObservationRecorded") and not m.layer.has_node("LiveSpecimenStimulus"),id+" completed observation read-only, no repeat action")
   var after=m.state.g.duplicate(true);ck(not m.state.interstice_experiment(sid,str(profile.id)).get("ok",false) and m.state.g==after,id+" repeat rejected by existing state authority")
   tested[family]=true;m.close_panel();await process_frame
 ck(tested.size()==8,"all eight physical apparatus families operated")
 ck(m.state.save_case("user://185-all-physical-specimen-fixture.json"),"all actual native isolated fixture receipts persist")
 var restored=S.new();ck(restored.load_case("user://185-all-physical-specimen-fixture.json") and restored.g.reserve.size()==63,"saved specimen identity and observations reload")
 print("PHYSICAL SPECIMEN STIMULI ",checks-failures,"/",checks," failures ",failures);quit(int(failures>0))
