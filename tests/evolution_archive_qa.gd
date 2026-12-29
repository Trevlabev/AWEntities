extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 if not ok:failures+=1;push_error(msg);return
 checks+=1;print("PASS ",msg)
func run():
 var s=State.new();ck(s.load_case(OS.get_environment("COMPLETE_CASE")),"actual completed 067 case loaded")
 ck(s.g.party[0].id=="AWE-007" and int(s.g.party[0].level)>=8,"earned level 8 Facet")
 for d in s.map_data().doors:
  if d.to=="lab":
   var route=s.route(Vector2i(d.x,d.y))
   for step in route.steps:s.step(step.x,step.y)
   break
 ck(s.g.map=="lab","actual route back to lab")
 for p in s.field_points():
  if p.id=="heal":
   var recover_route=s.route(Vector2i(p.x,p.y))
   for step in recover_route.steps:s.step(step.x,step.y)
   break
 s.interact("heal")
 ck(s.manifestation_details(0).ready,"actual recovery restores manifestation eligibility")
 var id="research-packet-lab-fam-003"
 for p in s.field_points():
  if p.id==id:
   var route=s.route(Vector2i(p.x,p.y))
   for step in route.steps:s.step(step.x,step.y)
   break
 ck(s.nearby(id),"actual dossier point reached")
 ck(s.interact(id).kind=="researchPacket","actual Astral family report recovered")
 ck(s.dossier_record("AWE-008").recovered and not s.dossier_record("AWE-008").registered,"evolution report restricted")
 var m=s.manifest_partner(0)
 ck(m.ok and s.g.party[0].id=="AWE-008","native evolution committed")
 ck(s.dossier_record("AWE-008").registered and s.dossier_record("AWE-008").passages.all(func(t):return not t.redacted),"evolved specimen declassified")
 ck(s.dossier_record("AWE-007").registered,"registration of preceding form retained")
 ck(s.save_case("user://specimens-after-evolution.json"),"actual save")
 var restored=State.new()
 ck(restored.load_case("user://specimens-after-evolution.json") and restored.dossier_record("AWE-008").registered and restored.dossier_record("AWE-008").recovered,"evolved document persists")
 print("EVOLUTION ARCHIVE ",checks," checks ",failures," failures");quit(1 if failures else 0)
