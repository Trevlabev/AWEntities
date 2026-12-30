extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func btn(m,caption:String)->Button:
 for b in m.layer.find_children("*","Button",true,false):
  if b.text==caption:return b
 return null
func approach(s):
 for i in range(60):
  if s.nearby("wild22"):return true
  var points=s.field_points().filter(func(p):return p.id=="wild22")
  if points.is_empty():break
  var p=points[0];var r=s.route(Vector2i(int(p.x),int(p.y)))
  if r.is_empty() or r.steps.is_empty():break
  var delta=r.steps[0]
  if not s.step(delta.x,delta.y):break
 return s.nearby("wild22")
func run():
 var s=State.new()
 ck(s.load_case(OS.get_environment("FIELD110")) and s.g.map=="hall","load earned case near Twelve Pines")
 ck(approach(s),"ordinary legal movement reaches roaming Knocket")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.state=s;m.start_case();m.set_process(false);m.reduced_scene_motion=true;await process_frame
 var p=s.field_points().filter(func(point):return point.id=="wild22")[0]
 var facing=Vector2i(int(p.x),int(p.y))-s.position()
 s.g.dir="right" if facing.x>0 else "left" if facing.x<0 else "down" if facing.y>0 else "up"
 m.refresh_hud();ck(m.action_button.text.contains("STUDY"),"deliberate field action is advertised before contact")
 var before=JSON.stringify(s.g);var xp=s.g.party[0].xp
 m.interact_world("wild22");await process_frame
 ck(is_instance_valid(m.layer) and m.layer.name=="FieldPhenomenon" and s.g.battle==null,"first deliberate encounter opens observation choice, not battle")
 if not is_instance_valid(m.layer) or m.layer.name!="FieldPhenomenon":quit(1);return
 ck(JSON.stringify(s.g)==before,"opening choice does not register, reward or mutate")
 ck(is_instance_valid(m.layer.get_node_or_null("ReadingPhenomenonVisual")),"field presentation uses species phenomenon")
 btn(m,"LEAVE").pressed.emit();await process_frame
 ck(s.g.battle==null and JSON.stringify(s.g)==before and not m.modal,"leaving is safe and non-mutating")
 m.interact_world("wild22");await process_frame
 btn(m,"OBSERVE WITH PARTNER").pressed.emit();await process_frame
 ck(s.g.battle==null and s.g.fieldReadings.has("hall:wild22") and s.g.party[0].xp==xp+2,"explicit field study files record and rewards growth once")
 ck(btn(m,"OBSERVE WITH PARTNER").disabled,"no repeat reward")
 btn(m,"APPROACH").pressed.emit();await process_frame
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-022" and s.g.battle.observed and s.protocol_ready(),"real first battle carries actual field preparation")
 ck(s.g.fieldReadings["hall:wild22"].used,"preparation consumed once")
 ck(s.save_case("user://110-earned-prepared-knocket.json"),"prepared actual battle save retrievable")
 var raw=State.new();ck(raw.load_case(OS.get_environment("FIELD110")) and approach(raw),"fresh unstudied comparison")
 m.clear(m.battle_layer);await process_frame;m.state=raw;m.start_case();await process_frame;m.interact_world("wild22");await process_frame
 if is_instance_valid(m.layer) and m.layer.name=="FieldPhenomenon":btn(m,"APPROACH").pressed.emit();await process_frame
 ck(raw.g.battle!=null and not raw.g.battle.observed and not raw.g.fieldReadings.has("hall:wild22"),"approach without study is legitimate, unprepared battle")
 var collision=State.new();ck(collision.load_case(OS.get_environment("FIELD110")) and collision.set_ecology_enabled(true) and approach(collision),"same encounter can be reached by walking")
 var target=collision.field_points().filter(func(point):return point.id=="wild22")[0]
 var delta=Vector2i(int(target.x),int(target.y))-collision.position()
 ck(collision.step(delta.x,delta.y) and collision.g.battle!=null and not collision.g.battle.observed,"walking into a roaming entity starts ordinary unprepared combat")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame
 print("FIELD CONTACT ",checks," checks / ",failures," failures");quit(1 if failures else 0)
