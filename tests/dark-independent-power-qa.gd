extends SceneTree
const S=preload("res://scripts/State.gd")
var pass_count=0
var fail_count=0
func ck(ok:bool,message:String):
 if ok:pass_count+=1;print("PASS ",message)
 else:fail_count+=1;push_error(message)
func _initialize():call_deferred("run")
func fixture(name:String)->String:return OS.get_environment("AWE_DARK_POWER_FIXTURES").path_join(name+".json")
func walk(s,id:String)->bool:
 var p=s.map_data().points.filter(func(q):return q.id==id)[0]
 var route=s.route(Vector2i(p.x,p.y))
 if route.is_empty():return false
 for d in route.steps:
  if not s.step(d.x,d.y):return false
 return true
func create_app(s):
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame;await process_frame
 return app
func run():
 var s=S.new();ck(s.load_case(fixture("return-underpass-before")) and s.g.darkTopology.light==null,"actual unlit Underpass fixture")
 var app=await create_app(s)
 var lamp=app.world.get_node("Objects/Point_underpass-lamp") as Sprite2D
 ck(lamp.texture.resource_path.ends_with("dark-underpass-lamp-painterly.png"),"underpass has visibly separate battery and lamp")
 ck(walk(s,"underpass-lamp") and s.interact("underpass-lamp").kind=="darkPuzzle","actual lamp procedure available")
 app.show_dark_puzzle("lamp");await process_frame
 var lamp_art=app.layer.get_node_or_null("IndependentWorkLamp") as TextureRect
 ck(lamp_art!=null and lamp_art.texture.resource_path.ends_with("dark-underpass-lamp-painterly.png"),"puzzle shows actual portable battery lamp")
 ck(not s.dark_puzzle_action("lamp","platform").ok and s.g.darkTopology.light==null,"wrong route does not energize independent lamp")
 var outcome=s.dark_puzzle_action("lamp","aim")
 ck(outcome.ok and s.g.darkTopology.light=="lamp","actual lamp alignment enables route")
 app.refresh_field_objects();await process_frame
 ck(lamp.texture.resource_path.ends_with("dark-underpass-lamp-lit.png"),"only committed lamp operation powers the lens")
 var projection=app.world.get_node_or_null("FloorDetails/DarkFieldProjection")
 ck(projection!=null and projection.has_node("IndependentLampGlow"),"actual committed lamp renders a soft physical walkway pool")
 for q in S.DarkTopology.BRIDGE:ck(s.valid_cell(q,s.map_data()),"same actual bridge cell admitted "+str(q))
 ck(s.save_case("user://104-underpass-lamp.json"),"actual lamp route persists")
 app.queue_free();await process_frame
 var switch=S.new();ck(switch.load_case(fixture("return-underpass-bridge")) and switch.g.darkTopology.light=="switch","actual alternative switch route fixture")
 app=await create_app(switch);lamp=app.world.get_node("Objects/Point_underpass-lamp") as Sprite2D
 ck(lamp.texture.resource_path.ends_with("dark-underpass-lamp-painterly.png"),"Switch alignment does not pretend to power battery lamp")
 app.queue_free();await process_frame
 var circuit=S.new();ck(circuit.load_case(fixture("return-signal-before")) and circuit.g.darkTopology.circuit.is_empty(),"actual separate circuit test fixture")
 app=await create_app(circuit)
 var board=app.world.get_node("Objects/Point_signal-patchboard") as Sprite2D
 var anchor=board.position
 ck(board.texture.resource_path.ends_with("dark-signal-test-active.png"),"signal house has distinct rendered test bench")
 app.show_dark_puzzle("circuit");await process_frame
 var art=app.layer.get_node_or_null("IndependentCircuitPatchboard") as TextureRect
 ck(art!=null and art.texture.resource_path.ends_with("dark-signal-test-active.png"),"actual procedure uses rendered test bench")
 var r=circuit.dark_puzzle_action("circuit","isolate")
 ck(r.ok and circuit.g.darkTopology.circuit==["isolate"],"actual isolated announcement test")
 app.refresh_field_objects();app.show_dark_puzzle("circuit",r.message);await process_frame
 art=app.layer.get_node_or_null("IndependentCircuitPatchboard") as TextureRect
 ck(board.texture.resource_path.ends_with("dark-signal-test-isolated.png") and board.position==anchor,"bench changes actual state without moving")
 ck(art!=null and art.texture.resource_path.ends_with("dark-signal-test-isolated.png"),"puzzle shows separate white feed unchanged")
 ck(app.layer.get_node("ExitIndicator").text=="EXIT: LIT / INDEPENDENT","white exit remains clearly indicated")
 ck(circuit.dark_puzzle_action("circuit","verify").ok and S.DarkTopology.verified(circuit.g),"actual separate exit verification")
 app.queue_free();await process_frame
 print("DARK INDEPENDENT POWER QA ",pass_count," checks / ",fail_count," failures");quit(1 if fail_count else 0)
