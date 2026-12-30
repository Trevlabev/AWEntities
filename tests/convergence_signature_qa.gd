extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(v:bool,msg:String):
 if v:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
# Qualified prior player journey plus controlled specimen/HP fixtures; actual
# damage, PP, conditions, deferred resolution, and save/load run through State.
func fresh(id:String, technique:String):
 var s=State.new()
 ck(s.load_case(OS.get_environment("EXACT")),"restore prior played case")
 s.set_ecology_enabled(false);s.g.battle=null
 var p=s.owned_unit(id,16);s.learn(id,1,true);s.g.party=[p];s.g.active=0
 ck(p.moves.has(technique),"legitimate learned signature "+technique)
 p.equipped_moves=[technique]
 ck(s.begin_battle("AWE-038","wild","Standard Environment",false,9),"ordinary wild encounter")
 return s
func run():
 var s=fresh("AWE-034","Drowsing Pollen")
 var b=s.g.battle;var p=s.g.party[0];var pp=int(p.pp.get("Drowsing Pollen",s.data.moves["Drowsing Pollen"].pp))
 b.enemy.hp=90;b.enemy.maxHp=90
 ck(s.move_details("Drowsing Pollen").effect=="drowse","forecast shows genuine drowsing")
 var r=s.action("move","Drowsing Pollen")
 ck(r.ok and int(r.player_damage)>0 and int(p.pp["Drowsing Pollen"])==pp-1,"damaging pollen uses exactly one PP")
 ck(r.get("enemy_action","")=="drowsing" or s.encounter_conditions().enemy.get("kind","")=="drowsing","ordinary target actually drowses")
 # Prior suspended wild battles do not get silently changed effects.
 b.erase("convergence_signatures")
 ck(s.move_details("Drowsing Pollen").effect=="fear","legacy suspended encounter retains fear")
 s=fresh("AWE-036","Lucid Bloom");b=s.g.battle;p=s.g.party[0]
 b.enemy.hp=100;b.enemy.maxHp=100;p.hp-=int(p.maxHp/2)
 ck(s.apply_major(b,p,false,"disorient").begins_with("DISORIENTED"),"opponent-induced interference fixture")
 ck(s.move_details("Lucid Bloom").effect=="lucid_restore","forecast identifies restorative signature")
 # Deterministic favorable hit; actual State still handles accuracy/PP and action.
 for seed_id in range(100):
  b.accuracy_seed=seed_id
  if State.Rules.attack_hits(b,s.data.moves["Lucid Bloom"],s.condition_get(b,p,false),false):break
 r=s.action("move","Lucid Bloom")
 ck(r.ok and int(r.player_damage)>0 and int(r.player_healed)>0,"successful Bloom deals damage and restores health")
 ck(s.condition_get(b,p,false).get("kind","")!="disoriented","successful Bloom removes own disorientation")
 s=fresh("AWE-051","Interval Fracture");b=s.g.battle;p=s.g.party[0]
 var original=int(b.enemy.hp)
 var f=s.move_details("Interval Fracture")
 ck(f.timing=="deferred" and f.effect=="deferred_hit","timing forecast identifies delayed strike")
 r=s.action("move","Interval Fracture")
 ck(r.ok and int(r.player_damage)==0 and int(b.enemy.hp)==original,"no immediate damage")
 ck(not s.encounter_deferred().enemy.is_empty(),"committed deferred event")
 ck(not s.move_details("Interval Fracture").allowed,"cannot waste PP or stack duplicate fracture")
 ck(s.save_case("user://convergence-signature-pending.json"),"pending signature serializes")
 var loaded=State.new()
 ck(loaded.load_case("user://convergence-signature-pending.json"),"pending signature restores")
 if loaded.g.battle!=null:
  ck(loaded.g.battle.convergence_signatures and loaded.encounter_deferred().enemy.hp==s.encounter_deferred().enemy.hp,"identical pending signature after reload")
  r=loaded.action("move","Guard")
  ck(r.ok and int(r.get("enemy_deferred_damage",0))>0,"following action settles fracture exactly once")
 print("CONVERGENCE SIG ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
