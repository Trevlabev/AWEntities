extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(v:bool,m:String):
 if v:checks+=1;print("PASS ",m)
 else:fails+=1;push_error(m)
func _initialize():call_deferred("run")
func go(s,pos:Vector2i)->bool:
 var r=s.route(pos)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func run():
 var s=S.new();ck(s.load_case(OS.get_environment("EXACT")) and s.flag("darkReunited"),"actual completed three-chapter journey")
 var pages=s.personal_partner_scene()
 ck(pages.size()==5 and pages[1].entity_id=="AWE-010" and s.field_companion().id=="AWE-010","unconscious starter not substituted for real conscious companion and field follower")
 ck(not str(pages[0].text).contains("orientation"),"no false original-partner assertion")
 var actual=s.g.duplicate(true)
 for row in [["AWE-001","repeats"],["AWE-004","structure"],["AWE-007","reorients"],["AWE-002","repeats"],["AWE-005","structure"],["AWE-008","reorients"]]:
  s.g=actual.duplicate(true)
  var p=s.owned_unit(row[0],8)
  p.specimen_id="ICS-00000001";s.g.party=[p];s.g.active=0
  pages=s.personal_partner_scene()
  ck(pages.size()==5 and pages[1].entity_id==row[0],"actual species identity "+row[0])
  ck(str(pages[1].text).contains(row[1]),"family-specific observation "+row[0])
  if row[0] not in s.data.starters:ck(str(pages[0].text).contains(s.data.entities[row[0]].name),"evolved original identified by current name "+row[0])
 s.g=actual.duplicate(true)
 for p in s.g.party:p.hp=0
 ck(s.personal_partner_scene().is_empty() and s.field_companion().is_empty(),"no imaginary active creature when no conscious party")
 s.g=actual.duplicate(true)
 var points=s.field_points().filter(func(x):return x.id in ["return-june","realm-june-return"])
 ck(not points.is_empty(),"actual post-reunion June contact")
 if points.is_empty():quit(1);return
 var point=points[0];ck(go(s,Vector2i(point.x,point.y)) and s.coherence_at(point.id),"walk through real Operations map to June")
 var topics=s.personhood_topics(point.id).filter(func(x):return x.id=="june_reunited")
 ck(topics.size()==1 and topics[0].pages.size()==5 and topics[0].pages[1].entity_id=="AWE-010","actual accessible June topic shows visible companion")
 ck(s.save_case("user://personhood084-browser.json"),"actual accessible topic fixture")
 if not topics.is_empty():
  var original=s.g.personhood.duplicate(true)
  ck(s.personhood_complete(point.id,topics[0].id,topics[0].token,"user://personhood084-complete.json"),"normal repeatable topic completes through canonical authority")
  ck(s.g.personhood==original,"repeatable conversation adds no gameplay mutation")
 print("PARTNER 084 ",checks," passed ",fails," failed")
 quit(1 if fails else 0)
