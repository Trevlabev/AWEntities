extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func road()->State:
 var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("road");s.g.x=5;s.g.y=7
 return s
func get_point(s,id:String)->Dictionary:
 var rows=s.field_points().filter(func(p):return p.id==id)
 return rows[0] if not rows.is_empty() else {}
func run():
 var s=road();var p=get_point(s,"wild10");var original=Vector2i(p.x,p.y)
 var changed=false
 for i in range(15):
  var step=Vector2i.LEFT if i%2==0 else Vector2i.RIGHT
  if s.valid_cell(s.position()+step,s.map_data()) and s.point_at(s.position()+step).is_empty():s.step(step.x,step.y)
  if s.g.battle!=null:break
  p=get_point(s,"wild10")
  if Vector2i(p.x,p.y)!=original:changed=true;break
 ck(changed,"authored creature physically patrols on committed walking")
 ck(s.save_case("user://roaming-population.json"),"native position stored")
 var restored=State.new();ck(restored.load_case("user://roaming-population.json") and get_point(restored,"wild10")==p,"exact roaming cell survives reload")
 var s2=road();var current=get_point(s2,"wild10");s2.g.x=current.x;s2.g.y=current.y-1
 ck(s2.step(0,1) and s2.g.battle!=null and s2.g.battle.enemy.id=="AWE-010","running into native mobile entity commits actual battle")
 if s2.g.battle==null:quit(1);return
 ck(s2.g.battle.field_origin=="road:wild10","encounter keeps individual source")
 s2.g.battle.enemy.hp=1
 var outcome=s2.action("move","Strike")
 ck(outcome.get("won",false) and get_point(s2,"wild10").is_empty() and s2.point_at(original).is_empty(),"defeated individual leaves map and frees actual cell")
 ck(s2.save_case("user://resolved-population.json") and restored.load_case("user://resolved-population.json") and get_point(restored,"wild10").is_empty(),"resolved individual stays absent after reload")
 ck(s2.interact("wild10").is_empty(),"cannot farm removed specimen")
 var b=road();b.g.x=5;b.g.y=8
 ck(b.step(0,1) and b.g.battle!=null,"second record can encounter individual")
 if b.g.battle!=null:
  b.action("move","Observe");b.action("move","Reconcile")
  var result=b.action("bind","Material",0.0)
  ck(result.get("bound",false) and get_point(b,"wild10").is_empty(),"contained individual leaves map")
 # Native roaming habitat moves only into adjacent legal cells and preserves id.
 var m=road();m.g.ecology=State.Ecology.fresh(441)
 for attempt in range(80):
  if not m.habitat_point().is_empty():break
  for v in ([Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN] if attempt%2==0 else [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]):
   if m.valid_cell(m.position()+v,m.map_data()) and m.point_at(m.position()+v).is_empty() and m.door_at(m.position()+v).is_empty():
    m.step(v.x,v.y);break
 var h=m.habitat_point();ck(not h.is_empty(),"ordinary committed movement creates a regional creature")
 if not h.is_empty():
  for n in range(16):
   if m.g.battle!=null:break
   for v in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
    if m.valid_cell(m.position()+v,m.map_data()) and m.point_at(m.position()+v).is_empty() and m.door_at(m.position()+v).is_empty():m.step(v.x,v.y);break
   if not m.habitat_point().is_empty() and Vector2i(m.habitat_point().x,m.habitat_point().y)!=Vector2i(h.x,h.y):
    ck(m.habitat_point().id==h.id,"same regional specimen physically moved");break
  ck(m.g.battle!=null or m.habitat_point().id==h.id,"no duplicate spawn on walking")
 print("ROAMING POPULATION ",checks," checks ",failures," failures");quit(1 if failures else 0)
