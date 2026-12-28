extends SceneTree
var fails=0
func ck(ok:bool,title:String):
 if ok:print("PASS "+title)
 else:fails+=1;push_error("FAIL "+title)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.state.g.x=7;m.state.g.y=6;m.state.register_recruit("Avery")
 m.state.g.x=13;m.state.g.y=7;m.state.interact("story-punchclock");m.state.choose_reception_clock("compare")
 m.state.g.x=2;m.state.g.y=5;m.state.interact("story-quality-misdirected-mail");m.refresh_hud()
 m.show_journal();await process_frame
 ck(m.layer.find_child("AttendanceFile",true,false)!=null,"case is immediately visible in journal")
 m.close_panel();m.state.visit("orientation");m.state.g.x=10;m.state.g.y=5;m.load_map();await process_frame
 m.handle(m.state.interact("briefing"));m.close_panel();await process_frame
 var field=m.world.get_node_or_null("Objects/AttendanceCaseField")
 ck(field!=null and field.stage=="breach" and field.rhea.visible,"actual persistent Rhea and apparition field stage")
 m.state.g.x=14;m.state.g.y=5;m.handle(m.state.interact("call"));await process_frame
 var buttons=m.layer.find_children("*","Button",true,false).filter(func(x):return x.text=="COUNT THE ROOM")
 ck(buttons.size()==1,"actual response control");buttons[0].pressed.emit();await process_frame
 m.state.g.x=4;m.state.g.y=5;m.handle(m.state.interact("story-notice"));m.close_panel();await process_frame
 ck(field.stage=="ready" and field.rhea.visible,"false doorway settles while Rhea remains")
 m.state.g.x=10;m.state.g.y=5;m.handle(m.state.interact("briefing"));await process_frame
 for i in range(6):
  if m.layer.name=="AttendanceCase":break
  m.advance_page()
 ck(m.layer.name=="AttendanceCase","resolution dialogue opens filing directly")
 var choice=m.layer.find_children("*","Button",true,false).filter(func(x):return x.text=="SHARE THE WITNESS RECORD")
 ck(choice.size()==1,"witness choice accessible");choice[0].pressed.emit();m.close_panel();await process_frame
 ck(field.filed and m.state.g.orientationDebrief=="witness","file sheet persists in world after case completes")
 m.queue_free();await process_frame;quit(1 if fails else 0)
