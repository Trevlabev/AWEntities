extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(v:bool,msg:String):
 checks+=1
 if v:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app)
 await process_frame
 app.reduced_scene_motion=true
 var s=S.new()
 ck(s.load_case("user://morrowcall-qa-ended.json"),"earned Relay 06 delivery")
 app.state=s
 app.start_case()
 await process_frame
 ck(s.nearby("chapter2-relay-return"),"actual return microphone is near")
 app.interact_world("chapter2-relay-return")
 await process_frame
 var button=app.layer.get_node_or_null("Chapter2Action_relay_return") if is_instance_valid(app.layer) else null
 ck(button!=null,"ordinary UI exposes return action")
 if button==null:quit(1);return
 button.pressed.emit()
 await process_frame
 ck(s.g.map=="operations" and app.shown_map=="operations" and app.world.name=="Map_operations","actual destination map loaded before manifestation")
 ck(app.interference_active_id=="INT-13" and s.g.interference.pending==["INT-13"],"native witness opens immediately")
 var n=app.world.get_node("Objects/Obstacle_3")
 ck(n.get_meta("crisis_prop_state","")=="memetic" and n.texture.resource_path.ends_with("vox-receiver-rack.png"),"actual original receiver replaces fourth terminal at intact footprint")
 ck(n.has_meta("crisis_base_texture") and n.get_meta("crisis_base_texture")!=n.texture,"original intact terminal resource preserved")
 ck(s.valid_cell(Vector2i(12,8),s.map_data()) and s.door_at(Vector2i(12,8)).is_empty(),"physical event has valid aisle anchor")
 var event=S.Interference.by_id("INT-13")
 var pages=S.Interference.pages(s,event)
 ck(pages.size()==9 and pages.any(func(p):return p.get("crisis_sequence","")=="relay_return") and pages.any(func(p):return p.role=="rao") and pages.any(func(p):return p.role=="june"),"Meridian disagreement and June reaction shown in actual incident pages")
 ck(s.save_case("user://relay13-warning-pending.json"),"earned pending witness fixture")
 app.finish_interference(event)
 await process_frame
 ck(s.g.interference.pending.is_empty() and s.g.interference.committed.has("INT-13"),"actual UI acknowledgment")
 ck(s.save_case("user://relay13-warning-settled.json"),"earned settled witness fixture")
 app.load_map();await process_frame
 n=app.world.get_node("Objects/Obstacle_3")
 ck(n.get_meta("crisis_prop_state","")=="memetic" and n.texture.resource_path.ends_with("vox-receiver-rack.png"),"settled receiver restored upon reentry")
 ck(s.g.deadAirChapter.relay.route=="preserve" and s.g.deadAirChapter.relay.delivered,"warning disposition unchanged")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("COSMOLOGICAL CONTINUITY UI ",checks-failures,"/",checks)
 quit(int(failures>0))
