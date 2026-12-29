extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 if not s.load_case("user://four-affinity-field-AWE-049.json"):push_error("earned field fixture missing");quit(1);return
 var first=s.g.party[0];var alternate=s.g.party[1]
 first.hp=0
 var p=s.habitat_point();var details=s.field_phenomenon_details(p.id)
 if details.get("partner_index",-1)!=1:push_error("conscious reserve in active party must be able to observe");quit(1);return
 var first_xp=first.xp;var alternate_total=(int(alternate.level)-5)*14+int(alternate.xp)
 var result=s.read_field_phenomenon(p.id)
 var after_total=(int(alternate.level)-5)*14+int(alternate.xp)
 if not result.get("ok",false) or first.xp!=first_xp or after_total!=alternate_total+2 or s.g.party[0].specimen_id!=first.specimen_id:
  push_error("field reading must reward actual conscious observer and preserve chosen lead");quit(1);return
 if not s.save_case("user://four-affinity-conscious-observer.json"):push_error("save failed");quit(1);return
 var r=State.new()
 if not r.load_case("user://four-affinity-conscious-observer.json") or not r.g.research[p.entity].proof.field_observation:push_error("restored real evidence missing");quit(1);return
 print("PASS conscious companion observes, receives exact XP, persisted field proof; incapacitated chosen lead remains selected");quit(0)
