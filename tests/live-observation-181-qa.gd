extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func pause(t:float):await create_timer(t).timeout
func _initialize():call_deferred("run")
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id==id:
   var r=s.route(Vector2i(p.x,p.y))
   if r.is_empty():return false
   for z in r.steps:
    if not s.step(z.x,z.y):return false
   return s.nearby(id)
 return false
func press(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=p;w._gui_input(e)
func drag(w,i:int,end:Vector2):
 var p=w.part_point(i);press(w,p,true);var e=InputEventMouseMotion.new();e.position=end;w._gui_input(e);press(w,end,false)
func tap(w,i:int):
 var p=w.part_point(i);press(w,p,true);press(w,p,false)
func key(w,action:String):
 var e=InputEventAction.new();e.action=action;e.pressed=true;w._gui_input(e)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await pause(.2);app.reduced_scene_motion=true
 var s=app.state
 ck(s.load_case("user://181-ordinary-locked.json"),"earned unverified reader fixture")
 app.start_case();await pause(.25);app.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-panel"));await pause(.2)
 var panel=app.layer.get_node_or_null("PhysicalOrdinary")
 ck(panel!=null and panel.ready_model,"real reader available for inspection before consent")
 if panel!=null:ck(panel.power_surfaces.size()>=3,"actual CRT and power material surfaces available for stateful lighting")
 if panel==null:quit(1);return
 var lock_before=s.g.duplicate(true);tap(panel,1);await pause(.2);ck(s.g==lock_before,"physical power contact refuses before independent consent and return")
 app.close_panel()
 ck(s.load_case("user://181-ordinary-ready.json"),"earned verified reader fixture")
 app.start_case();await pause(.25);app.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-panel"));await pause(.2)
 panel=app.layer.get_node_or_null("PhysicalOrdinary");tap(panel,1);await pause(.4)
 ck(s.g.ordinaryHours.phase=="manifested","physical power contact runs actual admitted designation test")
 app.close_panel()
 ck(s.load_case("user://ordinary-174-manifested.json"),"earned Ordinary Hours manifested case")
 ck(go(s,"ordinary-employee"),"approach actual consenting employee")
 app.start_case();await pause(.3);app.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-employee"));await pause(.25)
 var w=app.layer.get_node_or_null("PhysicalOrdinary")
 ck(w!=null and w.ready_model,"live 3D badge and independent tray")
 if w==null or not w.ready_model:quit(1);return
 ck(app.layer.get_node_or_null("OrdinaryBadgeCommit")==null,"no legacy menu commit button")
 var before=s.g.duplicate(true)
 tap(w,1);await pause(.15);ck(s.g==before,"cannot record without physical placement")
 drag(w,0,w.part_point(0).lerp(w.target_point(0),.3));ck(s.g==before and not w.placed,"incomplete placement is restored")
 drag(w,0,w.target_point(0));ck(w.placed and s.g==before,"physical card seated locally")
 key(w,"ui_cancel");await pause(.3);ck(s.g==before,"leave before recording preserves original evidence")
 app.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-employee"));await pause(.2);w=app.layer.get_node_or_null("PhysicalOrdinary")
 drag(w,0,w.target_point(0));tap(w,1);await pause(.5)
 ck(s.g.ordinaryHours.badge_removed and not s.g.ordinaryHours.response_observed,"physical witness press commits native consent")
 ck(s.save_case("user://181-ordinary-badge-seated.json"),"earned case for independent lens examination")
 app.close_panel();app.refresh_field_objects();ck(go(s,"ordinary-manifestation"),"approach actual responding entity")
 app.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-manifestation"));await pause(.2);w=app.layer.get_node_or_null("PhysicalOrdinary")
 ck(w!=null and w.ready_model and app.layer.get_node_or_null("OrdinaryWitnessLens")==null,"real movable lens replaces UI slider")
 if w==null or not w.ready_model:quit(1);return
 ck(app.layer.has_node("OrdinaryBadgeBattle"),"supervised encounter remains available")
 tap(w,1);ck(not s.g.ordinaryHours.response_observed,"no receipt without both observations")
 drag(w,0,w.lens_point(0));ck(w.seen.size()==1 and not s.g.ordinaryHours.response_observed,"first witness alone insufficient")
 drag(w,0,w.lens_point(1));ck(w.seen.size()==2 and not s.g.ordinaryHours.response_observed,"actual lens visits both witnesses")
 tap(w,1);await pause(.5);ck(s.g.ordinaryHours.response_observed,"native observation recorded")
 ck(s.save_case("user://181-ordinary-observed.json"),"preserve actual observation before alternate outcomes")
 app.close_panel();app.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-manifestation"));await pause(.2);w=app.layer.get_node_or_null("PhysicalOrdinary")
 ck(w!=null and w.ready_model and w.mode=="resolve","actual observed case offers independent physical isolation")
 if w==null:quit(1);return
 drag(w,0,w.target_point(0));await pause(.5);ck(s.g.ordinaryHours.phase=="resolved" and s.g.ordinaryHours.resolution=="separation","physical connector resolves native case without battle")
 ck(s.load_case("user://181-ordinary-observed.json"),"restore earned alternate path checkpoint")
 app.close_panel();ck(go(s,"ordinary-panel"),"reach actual designation panel")
 app.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-panel"));await pause(.2);w=app.layer.get_node_or_null("PhysicalOrdinary")
 ck(w!=null and w.ready_model,"live physical power control")
 if w==null:quit(1);return
 tap(w,1);await pause(.5);ck(s.g.ordinaryHours.phase=="controlled" and not s.g.ordinaryHours.response_observed,"physical power control disconnects, native return rules reset")
 app.close_panel()
 ck(s.load_case("user://181-room08-ready.json"),"earned Room 08 recording fixture")
 app.start_case();await pause(.3);var offer=s.interact("story-guest-eight-screen")
 app.show_recording_trial(offer);await pause(.2)
 var tv=app.layer.get_node_or_null("PhysicalGuestReceiver")
 ck(tv!=null and tv.ready_model,"live 3D unpowered receiver and evidence tools")
 if tv==null or not tv.ready_model:quit(1);return
 tap(tv,0);await pause(.25);ck(app.layer.name=="RecordingSilence" and s.recording_status()=="unseen","stopwatch starts real silence timer, no premature receipt")
 app.close_panel();await pause(.3);ck(s.recording_status()=="unseen","cancel silence does not arm trial")
 app.show_recording_trial(offer);await pause(.2);tv=app.layer.get_node_or_null("PhysicalGuestReceiver")
 tap(tv,1);await pause(.3);ck(s.recording_status()=="armed" and s.g.recordingTrial.stimulus=="phrase","physical microphone commits alternate stimulus")
 ck(s.load_case("user://181-room08-ready.json"),"reload before silence")
 app.close_panel();app.start_case();await pause(.3);app.show_recording_trial(s.interact("story-guest-eight-screen"));await pause(.2);tv=app.layer.get_node_or_null("PhysicalGuestReceiver");tap(tv,0);await pause(10.4)
 ck(s.recording_status()=="armed" and s.g.recordingTrial.stimulus=="silence","completed real 10s stopwatch commits silence")
 print("LIVE OBSERVATION ",checks-failures,"/",checks);quit(int(failures>0))
