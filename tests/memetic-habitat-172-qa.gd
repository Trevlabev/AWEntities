extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var bad=0
func ck(ok:bool,label:String):
 checks+=1
 if ok:print("PASS ",label)
 else:bad+=1;push_error(label)
func _initialize():call_deferred("run")
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to!=to or not s.door_open(d):continue
  var route=s.route(Vector2i(d.x,d.y))
  if route.is_empty():return false
  for step in route.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==to
 return false
func go(s,id:String)->bool:
 for i in range(100):
  var matches=s.field_points().filter(func(p):return p.id==id)
  if matches.is_empty():return false
  if s.nearby(id):return true
  var p=matches[0];var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty() or route.steps.is_empty():return false
  var step=route.steps[0]
  if not s.step(step.x,step.y):return false
 return false
func run():
 var s=S.new()
 var local=["AWE-081","AWE-082","AWE-089","AWE-090","AWE-099","AWE-100","AWE-130"]
 for region in ["broadcast_ridge","relay_approach","relay_woods","relay_archive","relay_assembly"]:
  var active=s.active_habitat_profile(region).get("entries",[]).filter(func(e):return e.status=="eligible")
  ck(active.size()>=2 and active.all(func(e):return e.species in local),"distinct ecology "+region)
  ck(not active.any(func(e):return e.species in ["AWE-099","AWE-100"]),"pre-closure withholding "+region)
 for id in ["AWE-089","AWE-090","AWE-130"]:
  ck(ResourceLoader.exists("res://assets/sprites/"+id+"-front.png") and ResourceLoader.exists("res://assets/sprites/"+id+"-back.png"),"qualified art "+id)
  ck(s.field_phenomena.has(id),"field observation "+id)
  ck(not S.Progression.signature(s.data,id).is_empty(),"native tactical signature "+id)
  ck(ResourceLoader.exists("res://assets/sfx/vox/"+id+"-encounter.ogg"),"vocal source "+id)
 ck(s.load_case("user://locus-earned.json"),"genuine connected campaign record")
 s.set_ecology_enabled(false)
 for m in ["relay_interior","relay06_threshold","relay_assembly"]:
  ck(door(s,m),"earned return traversal "+m)
 ck(go(s,"wild-memetic-applause"),"reachable optional native specimen")
 if not s.nearby("wild-memetic-applause"):print("MEMETIC 172 ",checks-bad,"/",checks);quit(1);return
 ck(s.read_field_phenomenon("wild-memetic-applause").get("ok",false),"record actual independent audience observation")
 var r=s.interact("wild-memetic-applause")
 ck(r.kind=="battle" and s.g.battle.enemy.id=="AWE-130","native encounter")
 if s.g.battle==null:quit(1);return
 ck(s.action("bind","Standard",0.0).get("bound",false),"ordinary native binding")
 ck(not s.field_points().any(func(p):return p.id=="wild-memetic-applause"),"resolved specimen removed")
 ck(go(s,"research-packet-memetic-audience"),"reachable audience folio")
 var recovered=s.recover_dossier_packet("research-packet-memetic-audience","user://locus-new.json")
 ck(recovered.get("ids",[]).has("AWE-130") and s.dossier_record("AWE-130").registered,"binding-before-document order")
 for m in ["relay_chamber","relay_archive","relay_studio","relay_woods"]:
  ck(door(s,m),"earned return traversal "+m)
 ck(go(s,"wild-memetic-pagelet"),"reachable Pagelet")
 if not s.nearby("wild-memetic-pagelet"):quit(1);return
 ck(s.read_field_phenomenon("wild-memetic-pagelet").get("ok",false),"observe Pagelet")
 ck(s.interact("wild-memetic-pagelet").kind=="battle","Pagelet encounter")
 ck(s.action("bind","Standard",0.0).get("bound",false),"native Pagelet binding")
 var index=s.g.party.find_custom(func(u):return u.id=="AWE-089")
 var reserve=false
 if index<0:index=s.g.reserve.find_custom(func(u):return u.id=="AWE-089");reserve=true
 ck(index>=0,"collected Pagelet")
 if index<0:quit(1);return
 var u=(s.g.reserve if reserve else s.g.party)[index]
 var sid=u.specimen_id
 while int(u.level)<14:u.merge(S.Progression.award(s.data,u,14).unit,true)
 ck(s.manifestation_details(index,reserve).get("ready",false),"evolution at 14")
 var evolved=s.manifest_partner(index,reserve)
 ck(evolved.ok and u.id=="AWE-090" and u.specimen_id==sid and u.moves.has("Delete the Caption"),"identity-preserving native evolution")
 ck(s.save_case("user://locus-new.json"),"save new family")
 var restored=S.new()
 ck(restored.load_case("user://locus-new.json") and restored.g.research["AWE-090"].bound,"save reload")
 print("MEMETIC 172 ",checks-bad,"/",checks);quit(int(bad>0))
