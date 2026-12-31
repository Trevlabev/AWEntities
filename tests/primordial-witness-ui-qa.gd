extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(v:bool,why:String):
 checks+=1
 if v:print("PASS ",why)
 else:fails+=1;push_error(why)
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 ck(s.load_case("user://ordinary-panel-before.json"),"earned post-June control, consent, return marker fixture")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.state=s;m.start_case();m.reduced_scene_motion=true;await process_frame
 m.interact_world("ordinary-panel");await process_frame
 var control=m.layer.find_child("OrdinaryAction_test",true,false)
 ck(control is Button and not control.disabled,"native disputed designation interaction admitted")
 if not control is Button:quit(1);return
 control.pressed.emit();await process_frame
 ck(s.g.ordinaryHours.phase=="manifested","controlled test remains authoritative")
 var saved=s.g.duplicate(true);var reached=false
 for i in range(10):
  var seq=m.layer.find_child("CosmologicalCrisisSequence",true,false)
  if is_instance_valid(seq) and seq.stage=="primordial":
   reached=true
   ck(seq.primordial_reveal!=null and seq.primordial_reveal.texture!=null,"actual partial manifestation art loaded")
   ck(seq.finished and seq.primordial_reveal.modulate.a==1.0,"reduced motion receives settled image")
   ck(s.g==saved,"visual reveal adds no gameplay mutations")
   break
  m.advance_page();await process_frame
 ck(reached,"mandatory sequence reached after actual office manifestation")
 if not reached:quit(1);return
 m.reduced_scene_motion=false
 var result_page={"crisis_sequence":"primordial"}
 m.show_crisis_page(result_page);await process_frame
 var seq=m.layer.find_child("CosmologicalCrisisSequence",true,false)
 ck(is_instance_valid(seq) and seq.primordial_reveal.modulate.a<1.0,"animated reveal begins concealed")
 seq.set_phase(.45);ck(seq.primordial_reveal.modulate.a>0.0 and seq.primordial_reveal.modulate.a<1.0,"animation interpolates observation")
 m.layer.get_node("CrisisContinue").pressed.emit()
 ck(seq.finished and seq.primordial_reveal.modulate.a==1.0,"skip settles real authored reveal")
 ck(s.g==saved and not s.g.party.any(func(p):return p.id in ["AWE-144","AWE-147"]),"unwitnessed identity and registration remain locked")
 print("PRIMORDIAL WITNESS UI ",checks," checks / ",fails," failures")
 quit(int(fails>0))
