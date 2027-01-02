extends SceneTree
var passes=0
var failures=0
func ck(ok:bool,s:String):
 if ok:passes+=1;print("PASS ",s)
 else:failures+=1;printerr("FAIL ",s)
func _initialize():call_deferred("run")
func pause():await create_timer(.18).timeout
func press(c):
 if not c is BaseButton:return false
 c.pressed.emit();return true
func by_text(panel:Node,caption:String):
 for n in panel.find_children("*","Button",true,false):
  if n.text==caption:return n
 return null
func run():
 var a=OS.get_cmdline_user_args()
 ck(a.size()==1 or ProjectSettings.load_resource_pack(a[1],true),"candidate source mounted")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await pause()
 ck(m.state.load_case(a[0]+"/exemplar-alder-posted.json"),"earned survey loaded")
 m.reduced_scene_motion=true;m.start_case();await pause();m.close_panel()
 m.show_menu();await pause()
 ck(m.layer.name=="FieldTerminal","actual field terminal")
 ck(press(by_text(m.layer,"MAP / TRANSIT")),"map/transport visible command");await pause()
 ck(m.layer.name=="FieldMapTerminal" and press(m.layer.get_node_or_null("OpenFieldTransit")),"local survey transit button");await pause()
 ck(m.layer.name=="FieldTransit","actual transit panel")
 ck(m.layer.get_node_or_null("Transit_operations") is Button and m.layer.get_node_or_null("Transit_broadcast_ridge")==null,"available destinations shown and unvisited hidden")
 ck(press(m.layer.get_node_or_null("Transit_operations")),"select visited HQ");await pause()
 ck(by_text(m.layer,"CANCEL")!=null and by_text(m.layer,"TRAVEL")!=null,"confirmation and cancellation offered")
 var snapshot=m.state.g.duplicate(true)
 ck(press(by_text(m.layer,"CANCEL")),"cancel confirmation");await pause()
 ck(m.layer.name=="FieldTransit" and m.state.g==snapshot,"cancel leaves original native record")
 press(m.layer.get_node_or_null("Transit_operations"));await pause()
 ck(press(by_text(m.layer,"TRAVEL")),"confirm transfer");await pause()
 ck(m.state.g.map=="operations" and m.shown_map=="operations" and not m.modal and not m.busy,"actual scene and native destination match")
 ck(m.state.load_case() and m.state.g.map=="operations","native automatic save reload matches")
 m.start_case();await pause();m.close_panel();m.show_menu();await pause();press(by_text(m.layer,"MAP / TRANSIT"));await pause();press(m.layer.get_node_or_null("OpenFieldTransit"));await pause()
 ck(m.layer.get_node_or_null("Transit_alder_town") is Button,"return route persists after reload")
 print("FAST TRAVEL UI ",passes," passed / ",failures," failed")
 quit(int(failures>0))
