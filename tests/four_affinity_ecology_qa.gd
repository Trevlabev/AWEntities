extends SceneTree
const State=preload("res://scripts/State.gd")
const Phenomena=preload("res://scripts/EncounterPhenomena.gd")
const Growth=preload("res://scripts/EntityProgression.gd")
const Eco=preload("res://scripts/HabitatEcology.gd")
var checks=0
var failures=0
func ck(ok:bool,label:String):
 checks+=1
 if not ok:failures+=1;push_error(label)
 else:print("PASS "+label)
func _initialize():call_deferred("run")
const ROWS=[
 ["AWE-031","reservoir","Mass Shift","Telekinetic","scan",["Guard"],"Standard"],
 ["AWE-043","listening_gorge","Cryptid Rush","Paranatural","observe",["Guard"],"Standard"],
 ["AWE-049","astral_archive","Late Arrival","Temporal","observe",["Reconcile","Reconcile"],"Standard"],
 ["AWE-055","dark_signal_house","Contradict","Paradox","scan",["Reconcile","Disrupt"],"Standard"]
]
func run():
 var s=State.new()
 ck(s.data.entities.size()==151,"preserve canonical registry")
 for row in ROWS:
  var id:String=row[0];var map:String=row[1];var signature:String=row[2]
  ck(s.data.entities[id].affinities==[row[3]],id+" canonical affinity")
  ck(Growth.signature(s.data,id)==signature,id+" unique signature")
  ck(s.data.units[id].moves.has(signature) and s.data.moves[signature].type==row[3],id+" native learnset")
  ck(s.data.entities[id].classification!="TBD",id+" classified phenomenon")
  ck(s.field_phenomena.get(id,{}).get("prep","")==row[4],id+" field observation")
  ck(Eco.eligible(s.habitats.get(map,{}),id),id+" native habitat admitted")
  for pose in ["front","back","icon"]:ck(ResourceLoader.exists("res://assets/sprites/"+id+"-"+pose+".png"),id+" art "+pose)
  ck(ResourceLoader.exists("res://assets/sprites/action/"+id+"-front-action.png"),id+" authored combat action pose")
  ck(Phenomena.SITES.get(map+":habitat-"+id,"")==id,id+" canonical field rules")
  if not Eco.eligible(s.habitats.get(map,{}),id):continue
  var h=s.habitats[map].duplicate(true);h.entries=h.entries.filter(func(e):return not e.has("recovery_case"));var m=s.data.maps[map];var cells=[]
  for y in range(int(m.height)):
   for x in range(int(m.width)):
    if m.walk[y*int(m.width)+x] and not m.points.any(func(p):return p.x==x and p.y==y) and not m.doors.any(func(p):return p.x==x and p.y==y):cells.append(Vector2i(x,y))
  ck(not cells.is_empty(),map+" traversable ecology")
  if cells.is_empty():continue
  var eco=Eco.fresh(381)
  for i in range(100):
   eco=Eco.step(eco,map,h,cells,cells[0])
   if eco.regions[map].spawn!=null:break
  ck(eco.regions[map].spawn!=null and eco.regions[map].spawn.species==id and Eco.valid(eco,s.habitats,s.data.maps),id+" native spatial specimen")
  if s.g.party.is_empty():s.choose("AWE-004")
  s.g.map=map
  s.g.battle=null;s.recover()
  ck(s.begin_battle(id,"wild","Standard Environment",false),id+" native encounter")
  s.g.battle.field_site=map+":habitat-"+id;s.g.battle.field_rules=2
  ck(not Phenomena.ready(s.g.battle) and s.bind_chance(row[6])<1.0,id+" not immediately guaranteed")
  s.g.battle.scanned=row[4]=="scan";s.g.battle.observed=row[4]=="observe"
  for procedure in row[5]:
   ck(s.action("move",procedure).get("ok",false),id+" committed "+procedure)
   if s.g.battle==null:break
  ck(s.g.battle!=null and Phenomena.ready(s.g.battle) and s.bind_chance(row[6])==1.0,id+" informed binding")
  if s.g.battle!=null:
   var result=s.action("bind",row[6],.999)
   ck(result.get("bound",false) and result.get("bound_signature","")==signature,id+" actual ownership")
 print("FOUR AFFINITIES ",checks," checks; ",failures," failures");quit(1 if failures else 0)
