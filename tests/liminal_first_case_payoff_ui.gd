extends SceneTree
var failures=0
func ck(ok:bool,desc:String):
 if ok:print("PASS "+desc)
 else:failures+=1;push_error("FAIL "+desc)
func _initialize():call_deferred("run")
func click_label(m,text):
 var nodes=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text==text)
 if nodes.size()!=1:ck(false,"visible button "+text);return
 nodes[0].pressed.emit()
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.state.g.x=7;m.state.g.y=6;m.state.register_recruit("Case tester")
 m.state.g.x=13;m.state.g.y=7;m.state.interact("story-punchclock")
 m.state.g.x=2;m.state.g.y=5;m.state.interact("story-quality-misdirected-mail")
 m.state.visit("orientation");m.state.g.x=10;m.state.g.y=5;m.load_map();await process_frame
 m.handle(m.state.interact("briefing"));m.close_panel();await process_frame
 var field=m.world.get_node("Objects/AttendanceCaseField")
 field.set_reduced(true);field.refresh();ck(field.aperture==1.0 and field.rhea.visible,"reduced scene still shows the real threat and Rhea")
 m.state.g.x=14;m.state.g.y=5;m.handle(m.state.interact("call"));await process_frame
 click_label(m,"TRACE THE VOICE");await process_frame
 m.state.g.x=16;m.state.g.y=6
 # use the actual authored point, not a new coordinate
 var p=m.state.map_data().points.filter(func(v):return v.id==m.state.prologue_response_target())[0]
 m.state.g.x=p.x-1;m.state.g.y=p.y;m.handle(m.state.interact(p.id));await process_frame
 ck(field.stage=="ready" and field.aperture==0.0,"reduced-motion door closes on canonical observation")
 m.close_panel();m.state.g.x=10;m.state.g.y=5;m.handle(m.state.interact("briefing"));await process_frame
 for i in range(8):
  if m.layer.name=="AttendanceCase":break
  m.advance_page()
 ck(m.layer.name=="AttendanceCase","player reaches actual case choice panel")
 click_label(m,"SHARE THE WITNESS RECORD");await process_frame
 for i in range(8):
  if m.layer==null:break
  m.advance_page()
 m.close_panel();await process_frame
 ck(field.filed and not field.rhea.visible,"filed room has persistent board and Rhea has moved to lab")
 m.show_journal();await process_frame
 var rescue=m.layer.find_child("JuneRescue",true,false);var closed=m.layer.find_child("AttendanceFile",true,false)
 ck(rescue!=null and closed!=null and rescue.get_index()==0,"open search appears immediately, distinct from completed briefing")
 var all=""
 for l in m.layer.find_children("*","Label",true,false):all+=l.text+"\n"
 ck(all.contains("MISSING RECRUIT / JUNE") and all.contains("BRIEFING INCIDENT") and all.contains("June is still missing"),"dossier explains what changed and what is still unresolved")
 m.close_panel();await process_frame;m.queue_free();await process_frame;quit(1 if failures else 0)
