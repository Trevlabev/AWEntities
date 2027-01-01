extends SceneTree
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error(msg)
func snap(name):
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("QA_OUT")+"/"+name+".png")
func art_path(tex)->String:return tex.atlas.resource_path if tex is AtlasTexture else tex.resource_path
func pause(s:float):await create_timer(s).timeout
func run():
 var main=load("res://scenes/Main.tscn").instantiate()
 root.add_child(main)
 await pause(.3)
 var s=main.state;ck(s.load_case("user://alder-guardian-ready.json"),"native main loaded genuine 0.170 save")
 if s.g.map!="alder_habitat":quit(1);return
 main.start_case()
 await pause(.55)
 var scene=main.world.get_node("Objects")
 for id in ["wild-alder-umbrellit","wild-alder-keyling"]:
  var node=scene.get_node_or_null("Point_"+id)
  ck(is_instance_valid(node) and node.visible and node.texture!=null,"actual world actor "+id)
 for id in ["wild-alder-knocket","wild-alder-sporelet"]:
  var old=scene.get_node_or_null("Point_"+id)
  ck(not is_instance_valid(old) or not old.visible,"old actor not projected "+id)
 var boss=scene.get_node("Point_alder-guardian")
 ck(art_path(boss.texture).contains("occupant/phase-1"),"actual field boss art")
 await snap("01-orchard")
 var p=s.field_points().filter(func(q):return q.id=="alder-guardian")[0]
 var route=s.route(Vector2i(p.x,p.y))
 for d in route.steps:s.step(d.x,d.y)
 main.load_map()
 await pause(.8)
 await snap("02-occupant-field")
 main.show_alder_case(s.alder_offer("alder-guardian"))
 await pause(.3)
 await snap("03-choice")
 var c=main.layer.find_child("AlderAction_battle",true,false)
 ck(c!=null and not c.disabled,"native combat choice button")
 if c==null:quit(1);return
 c.pressed.emit()
 await pause(2.9)
 ck(is_instance_valid(main.boss_reveal),"layered manifestation reveal actually plays")
 await snap("04-occupant-reveal")
 await pause(3.8)
 ck(s.g.battle!=null and s.g.battle.enemy.id=="unique-occupant" and art_path(main.enemy_view.texture).contains("occupant/phase-1"),"actual battle UI and native first form")
 await snap("05-shelter")
 var phase=1;var count=0
 while s.g.battle!=null and count<60:
  while main.battle_animating:await pause(.12)
  count+=1
  var u=s.g.party[int(s.g.active)]
  var moves=s.battle_techniques(u).filter(func(n):return s.move_details(n).get("allowed",false) and int(s.data.moves[n].power)>0)
  if moves.is_empty():break
  moves.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
  # Use actual quick-technique button; simulation owns no separate combat.
  var q=main.battle_layer.find_child("Quick_"+str(moves[0]).validate_node_name(),true,false)
  if q==null:q=main.battle_layer.find_child("Quick_Strain",true,false)
  if q==null or q.disabled:ck(false,"visible technique button");break
  q.pressed.emit()
  await pause(.15)
  var waited=0.0
  while main.battle_animating and waited<12:
   await pause(.1);waited+=.1
  await pause(.2)
  if s.g.battle!=null and int(s.g.battle.phase)!=phase:
   phase=int(s.g.battle.phase)
   ck(art_path(main.enemy_view.texture).contains("occupant/phase-"+str(phase)),"actual phase sprite updated "+str(phase))
   await snap("0"+str(phase+4)+"-phase-"+str(phase))
 ck(phase==3 and s.g.battle==null and s.g.alderBasin.phase=="resolved","actual UI route resolved full boss")
 await snap("08-victory")
 quit(1 if failures else 0)
