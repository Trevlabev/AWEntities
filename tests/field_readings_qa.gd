extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func near(s,id):
 var p=s.map_data().points.filter(func(q):return q.id==id)[0]
 for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP]:
  var c=Vector2i(p.x,p.y)+d
  if s.valid_cell(c,s.map_data()) and s.point_at(c).is_empty() and s.door_at(c).is_empty():s.g.x=c.x;s.g.y=c.y;return
func run():
 var s=State.new();s.choose("AWE-001");s.g.flags.deployed=true;s.visit("road");s.g.x=2;s.g.y=6
 ck(s.read_field_phenomenon("wild13").is_empty(),"cannot read distant phenomenon")
 near(s,"wild13");var xp=s.g.party[0].xp;var anchors=s.g.anchors.duplicate(true);var credits=s.g.credits
 var info=s.field_phenomenon_details("wild13");ck(info.entity=="AWE-013" and info.preparation=="scan","Mold offers genuine environmental preparation")
 var r=s.read_field_phenomenon("wild13")
 ck(r.get("ok",false) and s.g.battle==null and s.g.fieldReadings.has("road:wild13"),"record without combat")
 ck(s.g.party[0].xp==xp+2 and s.g.research["AWE-013"].level==1 and s.g.anchors==anchors and s.g.credits==credits,"meaningful noncombat progress once, no anchor spend")
 ck(s.read_field_phenomenon("wild13").is_empty(),"no observation farming")
 var path="user://field-reading-held.json";ck(s.save_case(path),"save preparation")
 var x=State.new();ck(x.load_case(path) and not x.g.fieldReadings["road:wild13"].used,"restore pending preparation")
 r=x.interact("wild13");ck(r.kind=="battle" and x.g.battle.scanned and x.g.fieldReadings["road:wild13"].used and x.protocol_ready(),"actual first battle carries recorded scan")
 ck(x.action("retreat").ok,"withdraw cleanly")
 x.interact("wild13");ck(not x.g.battle.scanned,"cannot reuse spent preparation across encounters")
 x.action("retreat");x.visit("hall");near(x,"wild22")
 ck(x.read_field_phenomenon("wild22").get("ok",false),"door phenomenon can be read")
 x.interact("wild22");ck(x.g.battle.observed and x.protocol_ready(),"independent observation genuinely prepares door entity")
 x.action("retreat");x.visit("road");near(x,"wild37");x.read_field_phenomenon("wild37");x.interact("wild37")
 ck(not x.g.battle.suppressed and x.bind_chance("Isolation")==0.0,"memetic reading doesn't bypass suppression")
 x.action("retreat");x.visit("road");near(x,"wild28");x.read_field_phenomenon("wild28");x.interact("wild28")
 ck(x.g.battle.guard and x.protocol_ready(),"calm approach primes actual guard")
 x.action("retreat")
 var invalid=x.g.duplicate(true);invalid.fieldReadings["road:wild28"].entity="AWE-013"
 ck(not x.stage_portable_record(JSON.stringify({"native_version":1,"case":invalid}).to_utf8_buffer()).ok,"forged entity correspondence rejected")
 quit(1 if fails else 0)
