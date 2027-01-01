extends SceneTree
var fails=0
var checks=0
func ck(ok:bool,why:String):
 checks+=1
 if ok:print("PASS ",why)
 else:fails+=1;printerr("FAIL ",why)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.set_controller_mode("Standard",false);m.show_title();await process_frame
 var prior=m.state.g.duplicate(true)
 var focus=root.gui_get_focus_owner()
 if focus!=null:focus.release_focus()
 m.controller_connection_changed(0,true);await process_frame
 ck(is_instance_valid(root.gui_get_focus_owner()) and m.title_layer.is_ancestor_of(root.gui_get_focus_owner()),"standard controller connected on existing title receives focus")
 ck(m.controller_profile=="Standard" and m.state.g==prior,"hotplug does not change selected profile or save")
 m.set_controller_mode("Automatic",false);m.show_title();await process_frame
 var focus2=root.gui_get_focus_owner()
 if focus2!=null:focus2.release_focus()
 m.controller_connection_changed(0,true);await process_frame
 ck(is_instance_valid(root.gui_get_focus_owner()) and m.title_layer.is_ancestor_of(root.gui_get_focus_owner()),"automatic standard-profile hotplug receives focus")
 m.queue_free();await process_frame
 print("CONTROLLER HOTPLUG ",checks-fails,"/",checks);quit(int(fails>0))
