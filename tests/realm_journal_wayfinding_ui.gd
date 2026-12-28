extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func texts(m)->String:
 var out=""
 for n in m.layer.find_children("*","Label",true,false):out+=n.text+"\n"
 return out
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case()
 m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.visit("operations");m.state.g.x=2;m.state.g.y=6;m.load_map()
 m.show_journal();await process_frame
 var t=texts(m)
 ck(t.contains("MISSING RECRUIT") and t.contains("north of Field Operations"),"case file exposes the rescue before launch")
 m.close_panel();m.state.g.flags.astralFiled=true;m.show_journal();await process_frame
 t=texts(m);ck(t.contains("11:17") and t.contains("east array"),"case file preserves ticket and next destination before Dark Place launch")
 m.close_panel();m.state.g.flags.darkFiled=true;m.state.g.flags.darkReunited=true;m.show_journal();await process_frame
 t=texts(m);ck(t.contains("June is safe"),"case file records actual reunion")
 m.close_panel();m.state.g.flags.darkFiled=false;m.state.g.flags.darkReunited=false;m.state.visit("expedition");m.load_map();m.show_journal();await process_frame
 var row=m.layer.find_child("JuneRescue",true,false)
 ck(row!=null and row.get_index()==0,"active expedition rescue is topmost assignment")

 m.queue_free();await process_frame;quit(1 if fails else 0)
