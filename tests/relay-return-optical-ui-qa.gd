extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,m:String):
 checks+=1
 if ok:print("PASS ",m)
 else:fails+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var state=S.new();ck(state.load_case("user://145-relay-return-before-AWE-004.json"),"earned real Morrowcall victory and preserve route")
 app.state=state;app.reduced_scene_motion=true;app.start_case();await process_frame
 ck(state.nearby("chapter2-relay-return"),"native physical return is reachable")
 app.interact_world("chapter2-relay-return");await process_frame
 var b=app.layer.get_node_or_null("Chapter2Action_relay_return")
 ck(b!=null,"native return command")
 if b==null:quit(1);return
 b.pressed.emit();await process_frame
 ck(state.g.map=="operations" and state.g.interference.pending.has("INT-13"),"native warning commits and transports")
 var before=state.g.duplicate(true)
 var pages=S.Interference.pages(state,S.Interference.by_id("INT-13"))
 ck(pages.size()==9 and pages.any(func(p):return p.get("crisis_sequence","")=="relay_return"),"earned optical witness added to real scene")
 var loops=0
 while app.layer.name!="CrisisWitness" and loops<15:
  app.advance_page();await process_frame;loops+=1
 ck(app.layer.name=="CrisisWitness","actual UI advances to optical sequence")
 if app.layer.name!="CrisisWitness":quit(1);return
 var film=app.layer.get_node_or_null("CosmologicalCrisisSequence")
 ck(film!=null and film.stage=="relay_return" and film.finished,"reduced motion renders actual settled witness")
 var plate=film.get_node_or_null("RelayReturnOpticalPlate")
 ck(plate!=null and plate.texture.resource_path.ends_with("crisis-relay-return.webp") and plate.texture.get_size()==Vector2(1280,720),"new original art directly used in live native UI")
 ck(plate.material is ShaderMaterial and plate.material.get_shader_parameter("reduced"),"localized animation has static reduced-motion option")
 ck(app.layer.get_node("CrisisContinue").text=="CONTINUE","reduced motion can immediately continue")
 ck(state.g==before,"cinematic stage does not mutate case or fabricate identity")
 app.layer.get_node("CrisisContinue").pressed.emit();await process_frame
 ck(app.page_queue.any(func(p):return p.get("role","")=="june"),"June's response and original aftermath preserved")
 while app.interference_active_id=="INT-13" and loops<25:
  app.advance_page();await process_frame;loops+=1
 ck(state.g.interference.pending.is_empty() and state.g.interference.committed.has("INT-13"),"native acknowledgment preserved")
 ck(state.g.deadAirChapter.relay.route=="preserve" and state.g.deadAirChapter.relay.delivered,"player disposition not changed")
 state.save_case("user://155-relay-return-settled.json")
 var moving=preload("res://scripts/CrisisSequence.gd").new();root.add_child(moving);moving.configure("relay_return","TEST",false)
 moving.set_phase(.52)
 ck(not moving.finished and absf(float(moving.shader_material.get_shader_parameter("progress"))-.52)<.001,"finite localized shader advances with the actual cinematic clock")
 moving.finish_now()
 ck(moving.finished and is_equal_approx(moving.bridge.scale.x,1.) and moving.shader_material.get_shader_parameter("progress")==1.0,"skip settles camera and material")
 moving.queue_free();app.queue_free();await process_frame
 print("RELAY RETURN OPTICAL ",checks-fails,"/",checks);quit(int(fails>0))
