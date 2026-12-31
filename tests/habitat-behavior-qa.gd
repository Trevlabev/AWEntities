extends SceneTree
const Ecology=preload("res://scripts/HabitatEcology.gd")
var total=0
var failures=0
func check(ok:bool,name:String):
 total+=1
 if not ok:
  failures+=1
  print("FAIL ",name)
func setup(species:String,seed:int,read:bool=false,at:Vector2i=Vector2i(4,4))->Dictionary:
 var out=Ecology.fresh(seed)
 var r=Ecology.region()
 out.serial=1
 r.spawn={"species":species,"x":at.x,"y":at.y,"serial":1,"read":read}
 if read:r.observed=[species]
 out.regions.road=r
 return out
func loc(record:Dictionary)->Vector2i:
 var p=record.regions.road.spawn
 return Vector2i(p.x,p.y)
func dist(a:Vector2i,b:Vector2i)->int:
 return absi(a.x-b.x)+absi(a.y-b.y)
func _initialize():
 var map={"width":9,"height":9,"walk":[],"points":[],"doors":[]}
 map.walk.resize(81);map.walk.fill(true)
 var player=Vector2i(4,2)
 var themes=JSON.parse_string(FileAccess.get_file_as_string("res://data/field-phenomena.json"))
 var habitats=JSON.parse_string(FileAccess.get_file_as_string("res://data/habitat-ecology.json")).habitats
 var pause_roots=0
 var retreat_shade=0
 var approach_signal=0
 for seed in range(1,65):
  for id in ["AWE-013","AWE-028","AWE-037","AWE-010"]:
   var original=setup(id,seed)
   var profile=themes[id]
   var after=Ecology.roam(original,"road",map,[],player,profile.visual)
   var second=Ecology.roam(original,"road",map,[],player,profile.visual)
   var a=loc(after);var before=loc(original)
   check(after==second,"deterministic")
   check(dist(a,before)<=1 and before==Vector2i(4,4),"adjacent and input unchanged")
   check(after.serial==1 and after.regions.road.spawn.serial==1 and after.regions.road.spawn.species==id,"preserve identity")
   if id=="AWE-013" and a==before:pause_roots+=1
   if id=="AWE-028" and dist(a,player)>2:retreat_shade+=1
   if id=="AWE-037" and dist(a,player)<2:approach_signal+=1
  var calm=setup("AWE-028",seed,true,Vector2i(4,3))
  check(Ecology.roam(calm,"road",map,[],player,"shade")==calm,"recorded adjacent resident holds without RNG change")
  var blocked=setup("AWE-037",seed)
  var out=Ecology.roam(blocked,"road",map,[Vector2i(4,3),Vector2i(5,4),Vector2i(4,5),Vector2i(3,4)],player,"signal")
  check(out==blocked,"no illegal motion when blocked")
  var idle=setup("AWE-037",seed,false,Vector2i(4,3))
  check(loc(Ecology.roam(idle,"road",map,[player],player,"signal"))!=player,"no forced idle contact")

 # A placement with an actual authored native blocker and a blocked candidate.
 var narrow=map.duplicate(true);narrow.walk[3*9+4]=false
 for seed in range(1,65):
  var st=setup("AWE-037",seed)
  var out=Ecology.roam(st,"road",narrow,[Vector2i(3,4),Vector2i(5,4)],player,"signal")
  check(loc(out) in [Vector2i(4,4),Vector2i(4,5)],"blocked native tile and dynamic point respected")
 check(pause_roots>=32,"rooted movement visibly pauses")
 check(retreat_shade>=32,"shy movement prefers retreat")
 check(approach_signal>=16,"signal movement approaches when legal")
 # Every eligible species retains a resolvable profile and valid state.
 for zone in habitats:
  for entry in habitats[zone].entries:
   if entry.status!="eligible":continue
   check(themes.has(entry.species),"realized profile "+entry.species)
   var p=setup(entry.species,17)
   var r=p.regions.road;p.regions={zone:r}
   var after=Ecology.roam(p,zone,map,[player],player,themes[entry.species].visual)
   check(Ecology.valid(after,habitats,{zone:map}),"normalized valid "+entry.species)
 print("HABITAT BEHAVIOR ", total-failures,"/",total," roots=",pause_roots," retreat=",retreat_shade," approach=",approach_signal)
 quit(0 if failures==0 else 1)
