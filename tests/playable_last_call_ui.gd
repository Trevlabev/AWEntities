extends SceneTree
var failures=0
func ck(v:bool,msg:String):
 if v:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func look(s,id:String)->Dictionary:
 for p in s.map_data().points:
  if p.id==id and go(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to==to:return go(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.reduced_scene_motion=true;m.start_case();var s=m.state;s.set_ecology_enabled(false);s.choose("AWE-004");s.g.flags.deployed=true;s.visit("relay");s.g.x=7;s.g.y=4;m.load_map();await process_frame
 m.handle(s.interact("lastcall-merrin"));await process_frame
 ck(s.g.lastCall.accepted and m.layer.get_node_or_null("ConversationPortrait")!=null,"named Merrin sprite portrait and actual case activation")
 m.close_panel();ck(door(s,"listening_gorge"),"relay real gate");m.load_map();await process_frame
 ck(m.world.get_node("OutdoorTerrain").texture.resource_path.ends_with("lastcall-gorge.webp"),"distinct gorge terrain")
 var vis=m.world.get_node("LastCallField")
 ck(vis.bridge_nodes.ground.modulate.a<.5 and vis.bridge_nodes.echo.modulate.a<.5,"both unresolved bridges visibly ethereal")
 look(s,"lastcall-wire");look(s,"lastcall-log");m.handle(look(s,"lastcall-ground"));await process_frame
 var buttons=m.layer.get_children().filter(func(n):return n is Button and n.text=="GROUND THE LINE");ck(buttons.size()==1,"route decision accessible")
 if buttons.size()==1:buttons[0].pressed.emit()
 await process_frame;await process_frame
 ck(s.g.lastCall.route=="ground" and vis.bridge_nodes.ground.modulate==Color.WHITE and vis.bridge_nodes.echo.modulate.a<.5,"actual route commits only one visible physical bridge")
 var disabled=0
 for box in m.world.get_node("CollisionFromReference").get_children():
  if box is CollisionShape2D and box.disabled:disabled+=1
 ck(disabled==3,"exact native bridge collision removed")
 m.close_panel();ck(door(s,"listening_vault"),"actual vault access");m.load_map();await process_frame
 ck(m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("floor-listening-vault.webp"),"unique listening chamber floor")
 look(s,"lastcall-memory");look(s,"lastcall-console");var battle=look(s,"lastcall-carrier")
 ck(battle.kind=="battle","actual special carrier");m.show_battle();await process_frame
 ck(m.battle_layer.get_node("LocationBattlefield").texture.resource_path.ends_with("battle-lastcall.webp"),"new industrial battle arena")
 ck(m.battle_layer.has_node("LastCallCadence") and m.battle_controls.get_node("LastCallRelease").disabled,"real cadence and disabled release")
 for move in ["Observe","Guard","Reconcile","Scan Field","Guard","Reconcile"]:
  ck(s.action("move",move).ok,"actual procedure "+move)
  m.build_battle();await process_frame
 ck(not m.battle_controls.get_node("LastCallRelease").disabled,"correctly enabled release after two cycles")
 m.battle_controls.get_node("LastCallRelease").pressed.emit()
 await create_timer(2.0).timeout
 ck(s.g.lastCall.outcome=="release" and s.g.battle==null,"actual release control commits result")
 m.close_panel();await process_frame
 ck(not m.world.get_node("Objects/Point_lastcall-carrier").visible and m.world.get_node("Objects/Point_lastcall-record").visible,"scene responds to actual release")
 for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
 m.queue_free();await process_frame;print("LAST CALL UI FAILURES ",failures);quit(1 if failures else 0)
