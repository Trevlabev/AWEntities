extends SceneTree
var checks=0
var failed=0
func ck(v:bool,m:String):
 checks+=1
 if v:print("PASS ",m)
 else:failed+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func pause(t:float):await create_timer(t).timeout
func click(w):
 var p=w.point_for()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=true;w._gui_input(e)
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=false;w._gui_input(e)
func key(w,a:String):
 var e=InputEventAction.new();e.action=a;e.pressed=true;w._gui_input(e)
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await pause(.3)
 ck(m.state.load_case("user://tactility-radio-ready.json"),"actual earned radio fixture")
 m.reduced_scene_motion=true;m.start_case();await pause(.1)
 var before=m.state.g.duplicate(true);m.interact_world("return-radio");await pause(.1)
 var w=m.layer.get_node_or_null("PhysicalReturnRadio")
 ck(w!=null and w.ready_model,"new 3D radio stage with physical knob")
 if w==null or not w.ready_model:quit(1);return
 ck(m.state.g==before and not m.state.flag("certification"),"opening hardware does not certify case")
 key(w,"ui_cancel");await pause(.1)
 ck(m.state.g==before and not m.modal,"cancel safe before receive")
 m.interact_world("return-radio");await pause(.1);w=m.layer.get_node_or_null("PhysicalReturnRadio")
 click(w);await pause(.2)
 ck(m.state.flag("certification") and m.state.g.completed,"physical receive commits native case certification")
 var certified=m.state.g.duplicate(true)
 m.close_panel();m.interact_world("return-radio");await pause(.1);w=m.layer.get_node_or_null("PhysicalReturnRadio")
 key(w,"ui_accept");await pause(.2)
 ck(m.state.flag("certification") and m.state.g.closingChoice==null,"second receive offers original Rhea closing choice")
 m.close_panel()
 var result=m.state.resolve_closing("figured")
 ck(result.ok and m.state.g.closingChoice=="figured","original player choice valid")
 ck(m.state.save_case(),"closing receipt saved")
 m.interact_world("return-radio");await pause(.1);w=m.layer.get_node_or_null("PhysicalReturnRadio")
 ck(w!=null and w.ready_model,"third native visit opens physical receiver")
 key(w,"ui_accept");await pause(.2)
 ck(m.state.g.map=="motel" and not m.state.g.liminalChapter.hook,"hook dialogue precedes actual transition")
 # Native acknowledgement follows existing original pages; no fabricated action.
 for i in range(70):
  if m.state.g.liminalChapter.hook:break
  if not m.page_queue.is_empty() or m.panel_done.is_valid():m.advance_page()
  await process_frame
 ck(m.state.g.liminalChapter.hook and m.state.g.map=="astral_approach","native dialogue completion causes actual one-shot rupture")
 ck(not m.state.point_available("return-radio"),"no radio retrigger after committed hook")
 print("TACTILITY RADIO ",checks-failed,"/",checks);quit(int(failed>0))
