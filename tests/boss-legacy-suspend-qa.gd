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
 var folder=OS.get_environment("AWE_105_ACTIVE_BOSSES")
 for kind in ["boss","astral_guardian","dark_guardian"]:
  var path=folder+"/105-active-"+kind+".json"
  var record=JSON.parse_string(FileAccess.get_file_as_string(path)).case
  var s=S.new();ck(s.load_case(path),"actual 0.105 active "+kind+" restores")
  var b=s.g.battle
  ck(b!=null and b.kind==kind and not b.has("boss_tactics") and not b.has("boss_opening"),"in-progress encounter retains legacy rules")
  ck(b.enemy.hp==record.battle.enemy.hp and b.phase==record.battle.phase and b.turn==record.battle.turn and s.g.party[int(s.g.active)].hp==record.party[int(record.active)].hp,"legacy health, phase, turn are not replaced")
  ck(s.boss_guidance().is_empty(),"no unearned revised tactical shortcuts on legacy fight")
  ck(s.action("move","Guard").ok,"legacy suspended boss remains playable")
  ck(s.save_case("user://106-legacy-"+kind+".json"),"old active case can be rewritten")
  var next=S.new();ck(next.load_case("user://106-legacy-"+kind+".json") and next.g.battle!=null and next.g.battle.kind==kind,"round-trip without migrating to new mechanics")
 print("BOSS LEGACY ",checks," checks ",failures," failures");quit(1 if failures else 0)
