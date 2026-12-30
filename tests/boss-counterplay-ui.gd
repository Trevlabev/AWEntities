extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,what:String):
 checks+=1
 if ok:print("PASS ",what)
 else:failures+=1;push_error(what)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var folder=OS.get_environment("AWE_106_FIXTURES")
 var s=S.new();ck(s.load_case(folder+"/return-carrier-field-AWE-004.json"),"genuine earned pre-carrier case")
 m.state=s;m.start_case();await process_frame
 m.text_speed="Instant";m.reduced_scene_motion=true
 ck(s.start_carrier_combat().kind=="battle","actual authored encounter")
 m.show_battle();await process_frame;await process_frame
 var cue=m.battle_layer.get_node_or_null("BossTacticalCue") as Label
 var shortcut=m.battle_controls.get_node_or_null("BossCounterAction") as Button
 ck(cue!=null and cue.text.contains("Scan Field"),"always-visible first-phase actual counter prompt")
 ck(shortcut!=null and not shortcut.disabled and shortcut.text.contains("SCAN FIELD"),"one available labelled shortcut; no disabled withdraw")
 if shortcut!=null and not shortcut.disabled:
  shortcut.pressed.emit()
  for i in range(100):
   await create_timer(.05).timeout
   if not m.battle_animating:break
  await process_frame
  ck(s.g.battle.get("boss_opening",false) and s.g.battle.scanned,"actual UI commits Scan Field and exposes the carrier")
  cue=m.battle_layer.get_node_or_null("BossTacticalCue")
  ck(cue!=null and cue.text.contains("+65%"),"persistent cue clearly explains earned opening")
  var d=s.move_details("Recursive Strike")
  ck(m.move_hint(d).contains("+65%"),"focused damage inspector retains actual opening effect")
 else:
  ck(false,"actual UI shortcut commitment");ck(false,"earned opening persistent cue");ck(false,"focused forecast")
 for p in m.find_children("*","AudioStreamPlayer",true,false):p.stop()
 m.queue_free();await process_frame
 print("BOSS COUNTERPLAY UI ",checks," checks ",failures," failures");quit(1 if failures else 0)
