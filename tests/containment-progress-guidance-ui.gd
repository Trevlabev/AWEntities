extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func choose(m,caption:String):
 var bs=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text==caption)
 if not bs.is_empty():bs[0].pressed.emit()
func run():
 var s=State.new()
 ck(s.load_case(OS.get_environment("FIELD111")) and s.g.map=="road","genuinely played and exported 0.109 road case")
 # Traverse legal cells towards the live mobile specimen, without mutating state directly.
 for i in range(80):
  if s.nearby("wild37"):break
  var points=s.field_points().filter(func(p):return p.id=="wild37")
  if points.is_empty():break
  var p=points[0];var r=s.route(Vector2i(int(p.x),int(p.y)))
  if r.is_empty() or r.steps.is_empty():break
  var d=r.steps[0];if not s.step(d.x,d.y):break
 ck(s.nearby("wild37") and s.g.battle==null,"ordinary route reaches Staticub")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.state=s;m.start_case();m.set_process(false);m.reduced_scene_motion=true;await process_frame
 m.interact_world("wild37");await process_frame
 ck(is_instance_valid(m.layer) and m.layer.name=="FieldPhenomenon","real first-contact panel")
 if not is_instance_valid(m.layer):quit(1);return
 choose(m,"OBSERVE WITH PARTNER");await process_frame;choose(m,"APPROACH");await process_frame;await process_frame
 ck(s.g.battle!=null and s.g.battle.observed,"earned study supplies observed flag")
 if s.g.battle==null:quit(1);return
 var status=m.battle_layer.get_node_or_null("PhenomenonState")
 ck(status!=null and status.text=="PREP 1/2","readiness counter displays actual earned step")
 m.render_battle_controls("protocol");await process_frame
 var tip=m.battle_controls.get_node_or_null("PhenomenonGuidance")
 ck(tip!=null and tip.text.contains("Disrupt") and not tip.text.contains("Observe"),"native inspector suggests only missing action")
 var outcome=s.action("move","Disrupt")
 ck(outcome.ok and s.protocol_ready() and s.g.battle.status.suppression>0,"one legitimate turn completes actual requirements")
 m.show_battle();await process_frame
 status=m.battle_layer.get_node_or_null("PhenomenonState")
 ck(status!=null and status.text=="BINDING OPEN","live state changes to ready")
 ck(s.bind_chance("Isolation")==1.0,"native anchor guarantee unchanged")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame
 print("CONTAINMENT GUIDANCE UI ",checks," checks / ",failures," failures");quit(1 if failures else 0)
