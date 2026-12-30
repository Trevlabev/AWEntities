extends SceneTree
const S=preload("res://scripts/State.gd")
var passes=0
var fails=0
func ck(ok:bool,n:String):
 if ok:passes+=1;print("PASS ",n)
 else:fails+=1;push_error(n)
func _initialize():call_deferred("run")
func reach(s:S,id:String)->bool:
 for k in range(100):
  if s.nearby(id):return true
  var p=s.field_points().filter(func(q):return q.id==id)
  if p.is_empty():return false
  var r=s.route(Vector2i(p[0].x,p[0].y))
  if r.is_empty() or r.steps.is_empty():return false
  var d=r.steps[0];if not s.step(d.x,d.y):return false
 return false
func doorway(s:S,to:String)->bool:
 var d=s.map_data().doors.filter(func(q):return q.to==to and s.door_open(q))
 if d.is_empty():return false
 var r=s.route(Vector2i(d[0].x,d[0].y))
 if r.is_empty():return false
 for v in r.steps:if not s.step(v.x,v.y):return false
 return s.g.map==to
func check_encounter(s:S,id:String,expected:int):
 ck(reach(s,id),"ordinary route to "+id)
 var p=s.field_points().filter(func(q):return q.id==id)
 if p.is_empty():return
 var old=s.g.duplicate(true)
 if s.has_method("field_encounter_level"):
  ck(s.field_encounter_level(p[0])==expected and s.g==old,"read-only visible level forecast "+id)
 else:ck(false,"read-only visible level forecast "+id)
 var r=s.interact(id)
 ck(r.get("kind","")=="battle" and s.g.battle!=null,"actual wild field encounter "+id)
 if s.g.battle==null:return
 var b=s.g.battle
 ck(int(b.enemy.level)==expected,"regional level "+id+" expected "+str(expected)+" actual "+str(b.enemy.level))
 ck(b.enemy.hp==b.enemy.maxHp,"full health on fresh engagement "+id)
 if expected>=6:
  ck(b.enemy.maxHp>=int(s.data.units[b.enemy.id].maxHp)+2*(expected-5),"regional HP reflects actual level "+id)
  ck(S.Progression.stats(s.data,b.enemy).spd>=s.data.entities[b.enemy.id].spd+(expected-5),"regional speed reflects actual level "+id)
 var filename="user://curve-"+id+".json"
 ck(s.save_case(filename),"exact active encounter saves "+id)
 var re=S.new();ck(re.load_case(filename) and int(re.g.battle.enemy.level)==int(b.enemy.level) and int(re.g.battle.enemy.hp)==int(b.enemy.hp) and int(re.g.battle.enemy.maxHp)==int(b.enemy.maxHp) and re.g.battle.enemy.moves==b.enemy.moves and re.g.battle.enemy.pp==b.enemy.pp,"active level, health, PP restored "+id)
func run():
 var dir=OS.get_environment("AWE_105_FIXTURES")
 var s=S.new();ck(s.load_case(dir+"/return-before-rupture.json"),"actual motel checkpoint")
 s.set_ecology_enabled(false);ck(doorway(s,"road"),"actual road doorway")
 check_encounter(s,"wild13",4)
 s=S.new();ck(s.load_case(dir+"/return-after-fold.json"),"actual Astral crossing checkpoint")
 s.set_ecology_enabled(false)
 check_encounter(s,"wild109",8)
 s=S.new();ck(s.load_case(dir+"/return-gallery-bridge.json"),"actual Astral gallery record")
 s.set_ecology_enabled(false)
 check_encounter(s,"gallery-wild24",10)
 s=S.new();ck(s.load_case(dir+"/092-before-dark-loop.json"),"actual Last Street checkpoint")
 s.set_ecology_enabled(false)
 check_encounter(s,"wild28dark",9)
 if s.g.battle!=null:
  var outcome=s.action("bind","Standard",0.0)
  ck(outcome.get("bound",false) and outcome.get("xp",0)==7,"late field capture earns modest regional XP bonus")
  var bound=s.g.party.filter(func(u):return u.id=="AWE-028")
  ck(not bound.is_empty() and int(bound[-1].level)==9 and int(bound[-1].maxHp)==int(s.data.units["AWE-028"].maxHp)+8,"captured creature retains level and matching native growth")
 # A genuine older pending habitat specimen keeps its explicit authored level.
 var legacy=OS.get_environment("AWE_105_HABITAT_FIXTURES")
 if not legacy.is_empty():
  s=S.new();ck(s.load_case(legacy+"/actual-habitat-dark_underpass-AWE-084.json"),"authored rare habitat record")
  var p=s.habitat_point()
  if not p.is_empty():check_encounter(s,p.id,12)
 # No changes to the maximum/minimum, boss, or training/legacy admission.
 s=S.new();s.choose("AWE-004")
 ck(s.begin_battle("AWE-010","training","Harmonic Chamber",true) and s.g.battle.enemy.level==4,"training level unchanged")
 print("REGION ENCOUNTER CURVE QA ",passes," checks / ",fails," failures");quit(1 if fails else 0)
