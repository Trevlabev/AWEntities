extends SceneTree
const State=preload("res://scripts/State.gd")
var total=0
var failures=0
func ck(ok:bool,msg:String):
 total+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func pos(p:Dictionary)->Vector2i:return Vector2i(p.x,p.y)
func run():
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 var fixture=OS.get_environment("AWE_REGIONAL_FIXTURES")
 ck(app.state.load_case(fixture+"/regional-before-approach.json"),"load earned actual spawned resident")
 app.start_case();await process_frame;app.reduced_scene_motion=true
 var first=app.state.habitat_point()
 ck(first.entity=="AWE-037","actual Staticub from earlier earned journey")
 var actor=app.world.get_node("Objects").get_node_or_null("HabitatManifestation") as Sprite2D
 ck(is_instance_valid(actor) and actor.visible and actor.get_meta("point").id==first.id,"native actor renders matching individual")
 for i in range(16):
  var old=app.state.habitat_point()
  app.advance_idle_patrol(1.66);await process_frame
  var next=app.state.habitat_point()
  ck(next.id==first.id and actor.get_meta("point").id==next.id,"same actor for native move/stay")
  ck(actor.position.distance_to(app.foot(pos(next)))<.1,"reduced motion aligns actor to native cell")
 ck(app.state.g.battle==null,"idle field never forces encounter")
 ck(app.state.load_case(fixture+"/regional-observed.json"),"load actual observed resident")
 app.start_case();await process_frame;app.reduced_scene_motion=true
 var obs=app.state.habitat_point()
 ck(app.state.nearby(obs.id),"actual approach saved adjacent")
 app.partner_action();await process_frame
 ck(app.layer.name=="FieldPhenomenon","actual player opens observation panel")
 var record=app.layer.get_node_or_null("FieldObserve")
 ck(record!=null and record.disabled,"already recorded choice cannot duplicate evidence")
 var approach=app.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="APPROACH")
 ck(approach.size()==1,"actual deliberate approach remains available")
 if approach.size()==1:
  approach[0].pressed.emit();await process_frame
  ck(app.state.g.battle!=null and app.state.g.battle.enemy.id==obs.entity,"actual UI approach commits correct creature")
  ck(app.state.habitat_point().is_empty(),"battle consumes exact resident")
 print("REGIONAL UI ",total-failures,"/",total)
 app.queue_free();await process_frame
 quit(1 if failures else 0)
