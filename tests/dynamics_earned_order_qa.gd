extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(v:bool,m:String):
 if v:checks+=1;print("PASS ",m)
 else:fails+=1;push_error(m)
func _initialize():call_deferred("run")
func go(s,pos:Vector2i)->bool:
 var r=s.route(pos)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func run():
 var s=S.new()
 ck(s.load_case(OS.get_environment("EXACT")),"actual previously earned Sporelet in clearing")
 if s.g.battle!=null:ck(s.action("retreat").ok,"withdraw from existing encounter without losing specimen")
 var doors=s.map_data().doors.filter(func(d):return d.to=="relay")
 ck(not doors.is_empty() and go(s,Vector2i(doors[0].x,doors[0].y)) and s.g.map=="relay","walk normal route to Relay")
 var points=s.field_points().filter(func(p):return p.id=="wild38")
 ck(points.size()==1,"unresolved ordinary carrier wildlife at relay")
 if points.is_empty():quit(1);return
 var goal=Vector2i(points[0].x,points[0].y)
 ck(go(s,goal) and s.nearby("wild38"),"walk to actual carrier")
 var r=s.interact("wild38")
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-038","new actual wild encounter")
 if s.g.battle==null:quit(1);return
 var b=s.g.battle;var p=s.g.party[int(s.g.active)]
 ck(p.id=="AWE-013" and int(p.level)==6 and p.moves.has("Spore Bloom"),"same previously earned specimen and learnset")
 # The carrier opens by gathering resonance. Guard through this authored
 # opening rather than treating charge frames as speed-ordered attacks.
 for n in range(4):
  if s.attack_order(b,"Strike",s.enemy_intent())=="enemy":break
  var g=s.action("move","Guard")
  ck(g.ok and s.g.battle!=null and s.g.party[int(s.g.active)].specimen_id==p.specimen_id,"actual guard through charge opening")
  if s.g.battle==null:quit(1);return
 print("ACTUAL INTENT ",s.enemy_intent()," ORDER ",s.attack_order(b,"Strike",s.enemy_intent()))
 ck(s.attack_order(b,"Strike",s.enemy_intent())=="enemy","fast carrier outruns actual Sporelet")
 ck(s.save_case("user://initiative-browser.json"),"preserve actual earned encounter fixture")
 var ally=int(p.hp);var foe=int(b.enemy.hp);var round_before=int(b.turn)
 r=s.action("move","Strike")
 ck(r.ok and r.get("enemy_first",false) and r.get("player_damage",0)>0 and int(b.turn)==round_before+1,"actual faster opponent acts before queued attack")
 ck(int(r.get("ally_hp_after_enemy",ally))<ally and int(b.enemy.hp)<foe,"both committed HP outcomes in sequence")
 print("EARNED INITIATIVE ",checks," passed ",fails," failed")
 quit(1 if fails else 0)
