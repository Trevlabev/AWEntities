extends SceneTree
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,desc:String):
 checks+=1
 if ok:print("PASS ",desc)
 else:failures+=1;push_error(desc)
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.reduced_scene_motion=true;m.start_case();m.set_process(false);await process_frame
 m.guide_active=true;m.refresh_hud(false)
 var targets=m.state.field_objectives()
 var expected=m.state.objective_guide(false,targets).get("steps",[])
 ck(not expected.is_empty() and m.wayfinding.guide_steps==expected,"live guide without click route shows all native steps")
 var target=targets.filter(func(t):return not t.optional)[0]
 var route=m.state.route(target.target)
 ck(route.steps.size()>1,"native click route exists")
 m.queue=route.steps.duplicate();m.wanted_point=route.point;m.refresh_hud(false)
 ck(m.wayfinding.path==m.queue and m.wayfinding.guide_steps.is_empty(),"active click route drawn; hidden guide BFS omitted")
 ck(m.wayfinding.guide_targets==targets,"objective markers retained while walking")
 var old=m.state.g.duplicate(true)
 for i in range(5):m.refresh_hud(false)
 ck(m.state.g==old,"presentation optimization does not mutate state")
 var direction=m.queue.pop_front();ck(m.state.step(direction.x,direction.y),"ordinary route step committed")
 m.refresh_hud(false)
 ck(m.wayfinding.path==m.queue and m.wayfinding.guide_steps.is_empty(),"committed route maintains priority after a step")
 m.queue.clear();m.wanted_point={};m.refresh_hud(false)
 expected=m.state.objective_guide(false,m.state.field_objectives()).get("steps",[])
 ck(m.wayfinding.path.is_empty() and m.wayfinding.guide_steps==expected,"cancel/route end refreshes exact current guide")
 m.guide_active=false;m.refresh_hud(false)
 ck(m.wayfinding.guide_targets.is_empty() and m.wayfinding.guide_steps.is_empty(),"guide off still respected")
 for p in m.find_children("*","AudioStreamPlayer",true,false):p.stop()
 m.queue_free();await process_frame
 print("GUIDE ROUTE REUSE ",checks," checks / ",failures," failures");quit(int(failures>0))
