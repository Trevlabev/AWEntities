extends SceneTree
const S=preload("res://scripts/State.gd")
var passed=0
var failed=0
func ck(ok:bool,label:String):
 if ok:passed+=1;print("PASS ",label)
 else:failed+=1;printerr("FAIL ",label)
func _initialize():call_deferred("run")
func run():
 var s=S.new()
 ck(s.has_method("cast_intro_available") and s.has_method("acknowledge_cast_intro"),"native single-use presentation receipts available")
 if failed>0:quit(1);return
 for role in ["officer","vale","june","rao","mara","lena","soren"]:
  ck(s.cast_intro_available(role),"fresh case admits "+role)
 ck(not s.cast_intro_available("unknown") and not s.cast_intro_available("rhea"),"unknown roles and existing Rhea film excluded")
 var original=s.g.duplicate(true)
 ck(s.acknowledge_cast_intro("officer",false),"acknowledge first appearance")
 ck(not s.cast_intro_available("officer") and original.flags==s.g.flags and original.party==s.g.party,"presentation receipt does not change gameplay")
 ck(s.save_case("user://cast-intro-fresh.json"),"first appearance saved")
 var reload=S.new();ck(reload.load_case("user://cast-intro-fresh.json") and not reload.cast_intro_available("officer") and reload.cast_intro_available("vale"),"no repeat after reload")
 var raw=JSON.parse_string(FileAccess.get_file_as_string("user://episode-zero-qualified-AWE-004.json"))
 raw.case.erase("castIntroductions")
 var legacy=FileAccess.open("user://162-legacy-cast-test.json",FileAccess.WRITE);legacy.store_string(JSON.stringify(raw));legacy.close()
 var old=S.new();ck(old.load_case("user://162-legacy-cast-test.json"),"legacy completed Episode Zero loads")
 ck(not old.cast_intro_available("officer") and not old.cast_intro_available("vale") and not old.cast_intro_available("rao"),"legacy introduced roles do not reappear during late dialogue")
 var pages=s.vestigia_return_pages()
 var intro=-1
 for i in range(pages.size()):
  if pages[i].get("role","")=="rao":intro=i;break
 ck(intro>=2 and pages.slice(0,intro).any(func(p):return p.get("role","")=="officer" and p.text.contains("Meridian")),"Mercer establishes external counterpart before her first appearance")
 ck(pages[intro].text.contains("Anika Rao") and pages[intro].text.contains("Meridian"),"Rao names herself and organization")
 ck(pages.any(func(p):return p.get("role","")=="rao" and p.text.contains("build its own threshold")),"Rao makes a concrete independent threat")
 print("CAST INTRODUCTIONS ",passed,"/",passed+failed);quit(int(failed>0))
