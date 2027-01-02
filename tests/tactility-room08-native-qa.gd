extends SceneTree
var checks=0
var failed=0
func ck(v:bool,m:String):
 checks+=1
 if v:print("PASS ",m)
 else:failed+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func pause(t:float):await create_timer(t).timeout
func click(w,i:int):
 var p=w.part_point(i)
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=true;w._gui_input(e)
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=false;w._gui_input(e)
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await pause(.3)
 ck(m.state.load_case("user://181-room08-ready.json"),"actual earned fixture")
 m.reduced_scene_motion=false;m.start_case();await pause(.2)
 m.interact_world("story-guest-eight-screen");await pause(.2)
 var w=m.layer.get_node_or_null("PhysicalGuestReceiver")
 ck(w!=null and w.ready_model and w.tactility_receiver,"new 3D unplugged CRT/watch/microphone in actual game")
 if w==null or not w.ready_model:quit(1);return
 ck(w.trace_bars.size()==37 and w.trace_fraction==0.0,"all actual bars initially flat, no premature proof")
 var before=m.state.g.duplicate(true);click(w,0);await pause(.4)
 ck(m.layer.name=="RecordingSilence" and m.state.recording_status()=="unseen","physical stopwatch starts guarded timer")
 await pause(9.3)
 ck(m.state.recording_status()=="unseen","near-end observation not yet committed")
 m.close_panel();await pause(.4)
 ck(m.state.recording_status()=="unseen" and m.state.g==before,"cancel just before completion preserves state")
 m.interact_world("story-guest-eight-screen");await pause(.2);w=m.layer.get_node_or_null("PhysicalGuestReceiver")
 click(w,1);await pause(.30)
 ck(m.state.recording_status()=="armed","microphone physically submits once with real native receipt")
 var trace=w.trace_fraction if is_instance_valid(w) else -1.
 ck(trace>0.0,"visible waveform emerges only after accepted receipt")
 await pause(.6)
 ck(not m.modal,"accepted signal returns to actual field")
 var status=m.state.recording_status()
 m.interact_world("story-guest-eight-screen");await pause(.2)
 ck(m.state.recording_status()=="observed","inspect screen again reveals original testimony")
 m.close_panel()
 ck(m.state.load_case("user://181-room08-ready.json"),"fixture reload")
 m.start_case();await pause(.2);m.interact_world("story-guest-eight-screen");await pause(.2)
 w=m.layer.get_node_or_null("PhysicalGuestReceiver");click(w,0);await pause(.4)
 await pause(10.4)
 ck(m.state.recording_status()=="armed" and not m.modal,"actual ten seconds of silence commits once and returns")
 ck(m.state.save_case("user://tactility-room08-silence.json"),"accepted silence persists")
 var st=load("res://scripts/State.gd").new();ck(st.load_case("user://tactility-room08-silence.json") and st.recording_status()=="armed","reload native silence receipt")
 print("TACTILITY ROOM08 ",checks-failed,"/",checks);quit(int(failed>0))
