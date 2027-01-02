extends SceneTree
var checks=0
var fails=0
func ck(ok:bool,m:String):
 checks+=1
 if ok:print("PASS ",m)
 else:fails+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func pause(t=.15):await create_timer(t).timeout
func point(w,n:String)->Vector2:return w.part_point(n)
func input(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=down;w._gui_input(e)
func drag(w,a:Vector2,b:Vector2):
 input(w,a,true);var e=InputEventMouseMotion.new();e.position=b;w._gui_input(e);input(w,b,false)
func run():
 var args=OS.get_cmdline_user_args();ck(ProjectSettings.get_setting("application/config/version")=="0.203.0-alpha","exact candidate pack mounted")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await pause()
 var s=m.state
 ck(s.load_case("user://exemplar-meridian-pause-ready.json"),"native read-only label earned")
 m.reduced_scene_motion=true;m.start_case();await pause()
 var kit=m.world.get_node_or_null("Objects/Point_alder-meridian-case")
 var lamp=kit.get_node_or_null("MeridianStatusLamp") if is_instance_valid(kit) else null
 ck(is_instance_valid(lamp) and kit.get_meta("meridian_status")=="PASSIVE MONITORING" and lamp.color==Color("#82cdbb"),"actual field kit initially active")
 var snapshot=s.g.duplicate(true);m.interact_world("alder-meridian-case");await pause()
 var button=m.layer.get_node_or_null("AlderAction_meridian_pause") as Button
 ck(is_instance_valid(button) and s.g==snapshot,"pause is available as native resident-consent request, no early change")
 if button==null:quit(1);return
 button.pressed.emit();await pause()
 ck(s.g.observations.has("vestigia-meridian-alder-pause"),"actual native pause committed")
 ck(kit.get_meta("meridian_status")=="PAUSED" and lamp.color==Color("#353b3d"),"reduced-motion actual lamp dark, not just a menu")
 ck(s.save_case("user://exemplar-meridian-paused.json"),"pause receipt saved")
 m.close_panel();ck(s.load_case("user://exemplar-meridian-paused.json"),"legacy path reload retains native pause")
 m.start_case();await pause();kit=m.world.get_node_or_null("Objects/Point_alder-meridian-case");lamp=kit.get_node_or_null("MeridianStatusLamp")
 ck(lamp.color==Color("#353b3d") and s.g.observations.count("vestigia-meridian-alder-pause")==1,"paused lamp persistent and single receipt")
 m.close_panel();ck(s.load_case("user://exemplar-alder-compare-ready.json"),"native independent records earned")
 m.start_case();await pause();m.interact_world("alder-theo");await pause()
 var w=m.layer.get_node_or_null("LiveFieldEvidence")
 ck(w!=null and w.ready_model,"actual three-card comparison UI")
 if w==null:quit(1);return
 var before=s.g.duplicate(true)
 for i in range(3):
  var k="FA_Card"+str([1,0,2][i]);drag(w,point(w,k),w.drop_point(i,k));await pause(.1)
 ck(w.ready() and s.g==before,"physical records placed without native receipt")
 input(w,point(w,"FA_Record"),true);input(w,point(w,"FA_Record"),false);await pause()
 ck(s.g.observations.has("meridian-alder-service-hold"),"native record posts actual county service hold")
 var mailbox=m.world.get_node_or_null("Objects/Point_alder-current-address")
 var resident=m.world.get_node_or_null("Objects/Point_alder-resident")
 ck(is_instance_valid(mailbox) and mailbox.get_meta("county_notice_state")=="posted" and is_instance_valid(resident) and resident.visible,"actual posted mailbox and resident share native map")
 ck(s.save_case("user://exemplar-alder-posted.json"),"native hold persisted")
 m.close_panel();ck(s.load_case("user://exemplar-alder-posted.json"),"reload independent hold");m.start_case();await pause()
 mailbox=m.world.get_node_or_null("Objects/Point_alder-current-address")
 ck(mailbox.get_meta("county_notice_state")=="posted","reload preserves real posted notice without duplicate receipt")
 print("MERIDIAN NATIVE ",checks-fails,"/",checks);quit(int(fails>0))
