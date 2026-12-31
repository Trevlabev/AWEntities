extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func distance(a:Vector2i,b:Vector2i)->int:return absi(a.x-b.x)+absi(a.y-b.y)
func cell(p:Dictionary)->Vector2i:return Vector2i(int(p.x),int(p.y))
func candidate(s,dirs:Array)->Vector2i:
 for d in dirs:
  var p=s.position()+d
  if s.valid_cell(p,s.map_data()) and s.door_at(p).is_empty() and s.point_at(p).is_empty():return d
 return Vector2i.ZERO
func run():
 var s=State.new()
 ck(s.load_case(OS.get_environment("AWE_EARNED_FIXTURE")),"actual earlier earned Broadcast Ridge save")
 if s.g.map!="broadcast_ridge" or s.g.battle!=null:quit(1);return
 var prior_party=s.g.party.duplicate(true)
 var prior_serial=int(s.g.ecology.serial)
 var steps=0
 for i in range(140):
  if not s.habitat_point().is_empty():break
  var d=candidate(s,[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP] if i%2==0 else [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN])
  if d==Vector2i.ZERO:break
  if s.step(d.x,d.y):steps+=1
 var p=s.habitat_point()
 ck(not p.is_empty() and steps>=int(s.habitats.broadcast_ridge.cooldown_steps),"actual steps produce new regional resident after cooldown")
 if p.is_empty():quit(1);return
 ck(int(s.g.ecology.serial)==prior_serial+1,"new individual, exact native serial")
 ck(s.g.party==prior_party and s.g.battle==null,"ordinary movement leaves party unchanged, no forced encounter at spawn")
 ck(s.save_case("user://regional-before-approach.json"),"earned new individual save")
 print("ACTUAL RESIDENT ",p.entity," @ ",cell(p)," / ",s.field_phenomena[p.entity].visual)
 var moved=0
 var stayed=0
 for i in range(24):
  var old=s.habitat_point()
  if old.is_empty():break
  var old_pos=s.position()
  var steps_before=s.g.steps
  var serial=s.g.ecology.serial
  s.patrol_idle(i)
  var next=s.habitat_point()
  ck(not next.is_empty() and next.entity==old.entity and next.id==old.id,"idle patrol retains same actual individual")
  ck(s.position()==old_pos and s.g.steps==steps_before and s.g.ecology.serial==serial and s.g.battle==null,"idle patrol never moves recruit, spawns or starts battle")
  if cell(next)!=cell(old):moved+=1
  else:stayed+=1
  ck(distance(cell(old),cell(next))<=1 and cell(next)!=s.position(),"idle movement legal and never intersects recruit")
 print("ACTUAL IDLE PATROL moves=",moved," stays=",stayed)
 ck(moved>0,"resident moves through actual native State")
 # Follow only current authoritative positions, never the spawn's stale position.
 for i in range(80):
  var now=s.habitat_point()
  if now.is_empty() or s.nearby(now.id) or s.g.battle!=null:break
  var route=s.route(cell(now))
  if route.is_empty() or route.steps.is_empty():break
  var d=route.steps[0]
  if not s.point_at(s.position()+d).is_empty():break
  if not s.step(d.x,d.y):break
 p=s.habitat_point()
 ck(not p.is_empty() and s.g.battle==null and s.nearby(p.id),"walk to current moving resident without compulsory combat")
 if p.is_empty() or s.g.battle!=null or not s.nearby(p.id):quit(1);return
 var reading=s.read_field_phenomenon(p.id)
 ck(reading.get("ok",false) and s.g.research[p.entity].proof.field_observation,"actual field observation commits evidence")
 var saved=s.g.ecology.duplicate(true)
 var old_pos=s.position()
 for i in range(8):s.patrol_idle(i)
 ck(s.g.ecology==saved and s.position()==old_pos,"observed adjacent resident stays available; no RNG churn from idle")
 ck(s.save_case("user://regional-observed.json"),"save observed resident")
 var restored=State.new()
 ck(restored.load_case("user://regional-observed.json") and restored.g.ecology==saved,"actual reload preserves individual and observation")
 var response=restored.interact(p.id)
 ck(response.get("kind","")=="battle" and restored.g.battle.enemy.id==p.entity,"native deliberate approach still commits encounter")
 ck(restored.g.battle.habitat_spawn==saved.regions.broadcast_ridge.spawn and restored.habitat_point().is_empty(),"one exact individual consumed, receipt preserved")
 ck(restored.save_case("user://regional-committed-encounter.json"),"persist actual committed encounter")
 print("REGIONAL BEHAVIOR NATIVE ",checks," passed, ",fails," failed")
 quit(1 if fails>0 else 0)
