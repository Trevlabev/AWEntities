extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(v:bool,m:String):
 if v:print("PASS "+m)
 else:failures+=1;push_error("FAIL "+m)
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 ck(s.has_method("recruit_appearance"),"state owns recruit appearance")
 if not s.has_method("recruit_appearance"):quit(1);return
 var original=s.g.duplicate(true)
 var draft={"base":3,"skin":6,"hair":4,"eyes":5,"jacket":2,"shirt":3,"accessory":2}
 ck(not s.set_recruit_appearance({"base":999}) and s.g==original,"invalid draft cannot change any state")
 ck(s.set_recruit_appearance(draft),"valid independent feature configuration")
 ck(s.recruit_appearance()==draft,"one canonical profile")
 var path="user://recruit-creator-record.json";ck(s.save_case(path),"appearance save")
 var restored=State.new();ck(restored.load_case(path) and restored.recruit_appearance()==draft,"appearance survives reload")
 var staged=restored.stage_portable_record(restored.portable_record());ck(staged.ok and staged.case.recruitAppearance==draft,"portable record preserves complete profile")
 var old=restored.g.duplicate(true);old.erase("recruitAppearance")
 ck(restored.stage_portable_record(JSON.stringify({"native_version":1,"case":old}).to_utf8_buffer()).ok,"prior saves safely admitted")
 var tampered=restored.g.duplicate(true);tampered.recruitAppearance.base=99
 ck(not restored.stage_portable_record(JSON.stringify({"native_version":1,"case":tampered}).to_utf8_buffer()).ok,"malformed appearance cannot enter record")
 var before=restored.g.duplicate(true);restored.set_recruit_appearance({"base":0,"skin":0,"hair":0,"eyes":0,"jacket":0,"shirt":0,"accessory":0})
 before.erase("recruitAppearance");var after=restored.g.duplicate(true);after.erase("recruitAppearance");ck(before==after,"cosmetics never alter progress or mechanics")
 print("RECRUIT CREATOR FAILURES ",failures);quit(1 if failures else 0)
