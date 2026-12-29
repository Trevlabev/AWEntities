extends SceneTree
const Eco=preload("res://scripts/HabitatEcology.gd")
var checks=0
var fails=0
func check(ok:bool,msg:String):
 if not ok:fails+=1;push_error(msg);return
 checks+=1
func _initialize():call_deferred("run")
func run():
 var reg=JSON.parse_string(FileAccess.get_file_as_string("res://data/habitat-ecology.json")).habitats
 var maps=JSON.parse_string(FileAccess.get_file_as_string("res://data/reference.json")).maps
 for key in reg:
  var h=reg[key];var m=maps[key];var cells=[]
  for y in range(int(m.height)):
   for x in range(int(m.width)):
    if m.walk[y*int(m.width)+x] and not m.points.any(func(p):return p.x==x and p.y==y) and not m.doors.any(func(p):return p.x==x and p.y==y):cells.append(Vector2i(x,y))
  check(cells.size()>0,key+" native legal cells")
  var distinct={}
  for seed in range(200,360):
   var a=Eco.fresh(seed);var b=Eco.fresh(seed)
   var player=Vector2i(cells[0])
   for step in range(100):
    a=Eco.step(a,key,h,cells,player);b=Eco.step(b,key,h,cells,player)
    check(a==b,"deterministic equivalent inputs")
    if step<int(h.min_steps)-1:check(a.regions[key].spawn==null,"authored region minimum steps respected")
    if a.regions[key].spawn!=null:break
   check(Eco.valid(a,reg,maps),"actual native spawn state valid")
   check(a.regions[key].spawn!=null,"eligible manifestation eventually occurs")
   var spawn=a.regions[key].spawn
   distinct[spawn.species+":"+str(spawn.x)+":"+str(spawn.y)]=true
   check(Eco.eligible(h,spawn.species),"only actually qualified native assets enter habitat")
   var restored=Eco.normalized(JSON.parse_string(JSON.stringify(a)),reg,maps)
   check(not restored.is_empty() and restored.regions[key].spawn==spawn,"serialize exact persisted manifestation")
   var seen=Eco.read(a,key);check(seen.first and seen.ok,"first species field reading")
   var repeated=Eco.read(seen.state,key);check(not repeated.ok and not repeated.first,"repeated reading cannot reward again")
   var spent=Eco.consume(seen.state,key,h)
   for i in range(int(h.cooldown_steps)):spent=Eco.step(spent,key,h,cells,player);check(spent.regions[key].spawn==null,"real cooldown")
   var off=Eco.fresh(seed);off.enabled=false
   check(Eco.step(off,key,h,cells,player)==off,"opt-out leaves prior untouched")
  check(distinct.size()>10,key+" variable actual species and/or positions")
  print("PASS "+key+" generated "+str(distinct.size())+" distinct manifestations across 160 seeds")
 print("HABITAT POLICY CHECKS "+str(checks)+" FAILURES "+str(fails));quit(1 if fails>0 else 0)
