extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func near(s,id:String)->bool:
 var a=s.field_points().filter(func(p):return p.id==id)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y))
func look(s,id:String)->Dictionary:
 return s.interact(id) if near(s,id) else {}
func run():
 for choice in ["monitor","secure"]:
  var s=State.new();ck(s.load_case(OS.get_environment("CARRIER")),"actual prepared carrier "+choice)
  s.set_ecology_enabled(false)
  for x in ["letter","recording","refuge"]:ck(s.carrier_field_action(x).ok,"actual evidence separation "+x)
  look(s,"resolve");ck(s.resolve(choice),"actual disposition "+choice)
  look(s,"occupant")
  ck(near(s,"rhea-thirteen"),"actual room conversation")
  var id="vestigia_rhea_"+choice
  var list=s.personhood_topics("rhea-thirteen")
  var found=list.filter(func(x):return x.id==id)
  ck(found.size()==1 and list.all(func(x):return not x.id.begins_with("vestigia_rhea_") or x.id==id),"only chosen followup is offered")
  if found.is_empty():continue
  var before=s.g.decision
  ck(s.personhood_complete("rhea-thirteen",id,found[0].token,"user://"+choice+"-conversation.json") and s.g.decision==before,"actual alternate dialogue does not change resolution")
  var t=State.new();ck(t.load_case("user://"+choice+"-conversation.json") and t.g.decision==choice and t.g.personhood.seen.has(id),"actual alternate durable")
 print("ALTERNATE TOPICS ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
