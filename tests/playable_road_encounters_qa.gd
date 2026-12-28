extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func setup(starter:String,point:String,reading=false,mode="Standard")->State:
 var s=State.new();s.choose(starter);s.set_difficulty(mode);s.g.flags.deployed=true;s.visit("road")
 var p=s.map_data().points.filter(func(q):return q.id==point)[0]
 for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  var c=Vector2i(p.x,p.y)+d
  if s.valid_cell(c,s.map_data()) and s.point_at(c).is_empty() and s.door_at(c).is_empty():s.g.x=c.x;s.g.y=c.y;break
 if reading:ck(s.read_field_phenomenon(point).get("ok",false),"partner observes "+point)
 ck(s.interact(point).get("kind")=="battle","actual field approach "+point)
 return s
func run():
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  var s=setup(starter,"wild10")
  var original=s.move_details("Strike").damage
  var prior=s.g.battle.duplicate(true);s.enemy_intent();s.move_details("Strike");ck(prior==s.g.battle,"forecast is read-only")
  s.action("move","Observe")
  ck(s.move_details("Strike").damage>original,"Scribbit's moving outline yields to observation")
  s.action("move","Reconcile")
  ck(s.protocol_ready() and s.bind_chance("Material")==1.0,"Scribbit accepts nonviolent compatible anchor")
  var count=s.g.anchors.Material;var r=s.action("bind","Material",.999)
  ck(r.get("bound",false) and s.g.anchors.Material==count-1 and s.g.party.size()==2,"Scribbit joins exactly once")
  s=setup(starter,"wild13")
  original=s.move_details("Strike").damage
  s.action("move","Scan Field")
  ck(s.move_details("Strike").damage>original and s.protocol_ready(),"Sporelet scan breaks network defense")
  ck(s.bind_chance("Material")==1.0,"mapped network accepts compatible anchor")
  s=setup(starter,"wild37",true)
  ck(s.bind_chance("Isolation")==0.0,"Staticub cannot bind before suppressing live carrier")
  s.action("move","Disrupt")
  ck(s.protocol_ready() and s.bind_chance("Isolation")==1.0,"field observation plus live suppression gives stable carrier")
  var path="user://road-protocol-"+starter+".json";ck(s.save_case(path),"active tactical field saved")
  var t=State.new();ck(t.load_case(path) and t.bind_chance("Isolation")==1.0 and t.enemy_intent()==s.enemy_intent(),"resume exact field authority and forecast")
  s.action("move","Guard")
  ck(not s.protocol_ready() and s.bind_chance("Isolation")==0.0,"expired suppression closes stable carrier window")
  s=setup(starter,"wild28",true)
  ck(s.protocol_ready() and s.bind_chance("Standard")==1.0,"Wispup calm approach permits nonviolent bond")
  s.action("move","Strike")
  ck(not s.protocol_ready() and s.bind_chance("Standard")<1.0,"aggression loses calm opening")
  s.action("move","Guard")
  ck(s.protocol_ready() and s.bind_chance("Standard")==1.0,"guard restores Wispup trust")
 # Validate real regeneration counterplay and rejection of forged placement.
 var q=setup("AWE-004","wild13");q.action("move","Strike")
 ck(q.enemy_intent().kind=="recover","unmapped, wounded colony telegraphs reconstruction")
 var hp=q.g.battle.enemy.hp
 var r=q.action("move","Scan Field")
 ck(r.get("enemy_healed",-1)==0 and q.g.battle.enemy.hp==hp,"scan cancels announced network recovery")
 var invalid=q.g.duplicate(true);invalid.battle.field_site="road:wild37"
 ck(not q.stage_portable_record(JSON.stringify({"native_version":1,"case":invalid}).to_utf8_buffer()).ok,"forged field identity rejected")
 quit(1 if failures else 0)
