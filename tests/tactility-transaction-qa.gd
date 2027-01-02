extends SceneTree
const D=preload("res://scripts/MemeticDomain.gd")
var checks=0
var fails=0
var guard=""
func ck(ok:bool,s:String):
 checks+=1
 if ok:print("PASS ",s)
 else:fails+=1;printerr("FAIL ",s)
func _initialize():call_deferred("run")
func pause(t=.2):await create_timer(t).timeout
func block(on:bool):
 if on:ck(DirAccess.make_dir_absolute(guard)==OK,"isolated QA temporary-save path replaced by directory")
 else:ck(DirAccess.remove_absolute(guard)==OK,"isolated QA write path restored")
func click(w,p:Vector2):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=true;w._gui_input(e)
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=false;w._gui_input(e)
func drag(w,a:Vector2,b:Vector2):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=a;e.pressed=true;w._gui_input(e)
 var ev=InputEventMouseMotion.new();ev.position=b;w._gui_input(ev)
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=b;e.pressed=false;w._gui_input(e)
func load_fixture(m,name:String):
 m.close_panel();ck(m.state.load_case("user://"+name+".json"),"earned "+name)
 m.reduced_scene_motion=true;m.start_case();await pause()
func run():
 guard=ProjectSettings.globalize_path("user://native-case-v1.json.tmp")
 ck(not FileAccess.file_exists(guard) and not DirAccess.dir_exists_absolute(guard),"new isolated scratch save path")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await pause()
 await load_fixture(m,"return-switch-offer")
 ck(m.state.start_direct_exposure("lab:return-switch").get("ok",false),"native exposure admitted")
 m.start_case();await pause()
 var w=m.layer.get_node_or_null("LiveReturnSwitch");var before=m.state.g.duplicate(true);block(true)
 drag(w,w.point_for(0),w.drag_target(0));await pause()
 ck(m.state.g==before and not m.state.direct_exposure_details().relations.has("inscribe"),"failed Switch atomically restores draft")
 block(false);w=m.layer.get_node_or_null("LiveReturnSwitch");drag(w,w.point_for(0),w.drag_target(0));await pause()
 ck(m.state.direct_exposure_details().relations.has("inscribe"),"Switch retries after write recovery")
 await load_fixture(m,"181-room08-ready");m.interact_world("story-guest-eight-screen");await pause()
 w=m.layer.get_node_or_null("PhysicalGuestReceiver");before=m.state.g.duplicate(true);block(true)
 click(w,w.part_point(1));await pause()
 ck(m.state.g==before and m.state.recording_status()=="unseen","failed CRT receipt does not expose waveform or record")
 block(false)
 m.close_panel();m.interact_world("story-guest-eight-screen");await pause();w=m.layer.get_node_or_null("PhysicalGuestReceiver");click(w,w.part_point(1));await pause(.8)
 ck(m.state.recording_status()=="armed","CRT retries and commits")
 await load_fixture(m,"tactility-radio-ready");m.interact_world("return-radio");await pause()
 w=m.layer.get_node_or_null("PhysicalReturnRadio");before=m.state.g.duplicate(true);block(true)
 click(w,w.point_for());await pause()
 ck(m.state.g==before and not m.state.flag("certification"),"failed radio receipt does not certify")
 block(false)
 m.close_panel();m.interact_world("return-radio");await pause();w=m.layer.get_node_or_null("PhysicalReturnRadio");click(w,w.point_for());await pause()
 ck(m.state.flag("certification"),"radio retries and certifies")
 await load_fixture(m,"155-intervention-assembly");m.effects_volume_db=-80.
 var row=D.spec_for_map(m.state.g.map);m.interact_world(row.points[2]);await pause()
 w=m.layer.get_node_or_null("LiveMemeticIntervention");click(w,w.part_point("MA_Play"));await pause()
 ck(not w.chorus_player.playing and not w.witness_player.playing and w.base_gain<=-80,"muted chorus audition preserves mute")
 drag(w,w.part_point("MA_Fader"),w.fader_point(0).lerp(w.fader_point(1),.2));await pause()
 before=m.state.g.duplicate(true);block(true);click(w,w.part_point("MA_Record"));await pause()
 ck(m.state.g==before and not D.completed(m.state.g,row),"failed chorus save preserves uncommitted state")
 block(false)
 m.close_panel();m.interact_world(row.points[2]);await pause();w=m.layer.get_node_or_null("LiveMemeticIntervention")
 drag(w,w.part_point("MA_Fader"),w.fader_point(0).lerp(w.fader_point(1),.2));await pause();click(w,w.part_point("MA_Record"));await pause()
 ck(D.completed(m.state.g,row),"chorus retries and commits once")
 print("TACTILITY TRANSACTIONS ",checks-fails,"/",checks);quit(int(fails>0))
