extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fail=0
func ck(ok:bool,what:String):
 checks+=1
 if ok:print("PASS ",what)
 else:fail+=1;push_error(what)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var plan=s.route(target)
 if plan.is_empty():return false
 for dir in plan.steps:
  if not s.step(dir.x,dir.y):return false
 return true
func door(s,target:String)->bool:
 for d in s.map_data().doors:
  if d.to==target:return go(s,Vector2i(d.x,d.y)) and s.g.map==target
 return false
func look(s,id:String)->Dictionary:
 for p in s.field_points():
  if p.id==id and go(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func exists_at(s,id:String)->bool:
 return s.field_points().any(func(p):return p.id==id and s.point_available(id))
func run():
 var base=OS.get_environment("BASE_106")
 for choice in ["protect","monitor","secure"]:
  var s=State.new()
  ck(s.load_case(base+"/return-carrier-field-AWE-004.json"),"genuine prepared carrier case / "+choice)
  s.set_ecology_enabled(false)
  ck(exists_at(s,"occupant"),"Noor in Room XIII before resolution")
  ck(not look(s,"benediction").is_empty(),"carrier field entrance")
  for w in ["letter","recording","refuge"]:ck(s.carrier_field_action(w).ok,"actual peaceful carrier "+w)
  look(s,"resolve");ck(s.resolve(choice),"actual disposition "+choice)
  ck(exists_at(s,"occupant"),"Noor still in Room XIII pending aftercare")
  look(s,"occupant");ck(s.aftercare_status("noor")==1,"Noor's actual request")
  ck(door(s,"hall") and door(s,"guest12"),"ordinary route to folded bird")
  look(s,"story-guest-twelve-bird");ck(s.aftercare_status("noor")==2,"Noor's actual bird retrieved by request")
  ck(door(s,"hall") and door(s,"motel"),"ordinary return to Mara")
  ck(not exists_at(s,"occupant"),"Noor not prematurely placed in lobby")
  look(s,"clerk")
  ck(s.aftercare_status("noor")==3 and s.g.witnessCase.reported,"bird and authorized message delivered")
  ck(s.acknowledge_liminal("mara"),"Mara report actually acknowledged")
  look(s,"return-radio");ck(s.flag("certification"),"field certification actual")
  look(s,"return-radio");ck(s.resolve_closing("figured").ok,"actual Rhea closing testimony")
  var expected=choice!="secure"
  ck(exists_at(s,"occupant")==expected,"guest physical location reflects own choice and actual disposition")
  if expected and exists_at(s,"occupant"):
   var p=s.field_points().filter(func(row):return row.id=="occupant")[0]
   ck(p.label=="NOOR" and p.x==6 and p.y==5 and s.point_at(Vector2i(6,5)).id=="occupant","actual canonical Noor point beside Mara's tea")
   var before=s.g.duplicate(true);var reply=look(s,"occupant")
   ck(reply.get("pages",[]).any(func(page):return page.speaker=="NOOR" and "tea" in str(page.text).to_lower()),"meaningful physical reunion conversation")
   ck(s.g.credits==before.credits and s.g.flags==before.flags,"visit has no invented award or progression")
   ck(s.save_case("user://107-motel-"+choice+".json"),"save returned guest scene")
   var restored=State.new();ck(restored.load_case("user://107-motel-"+choice+".json") and exists_at(restored,"occupant"),"returned guest scene survives reload from real facts")
  else:ck(s.save_case("user://107-motel-secure.json"),"secure disposition record remains valid")
  ck(door(s,"hall") and door(s,"thirteen"),"ordinary revisit of the refuge")
  ck(exists_at(s,"occupant")!=expected,"no duplicate Noor contact or contradictory secure relocation")
  ck(exists_at(s,"inez") and exists_at(s,"cal"),"other guest conversations remain reachable")
 print("TWELVE PINES TEA ",checks," checks / ",fail," failures");quit(0 if fail==0 else 1)
