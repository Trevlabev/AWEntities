extends SceneTree
const State=preload("res://scripts/State.gd")
var passes=0;var failures=0
func ck(v:bool,m:String):
 if v:passes+=1;print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
# Qualified prior journey save. The owned build and HP adjustments below
# are controlled edge fixtures. All status changes are through State.action.
func fresh(id:String,tech:Array)->RefCounted:
 var s=State.new()
 ck(s.load_case(OS.get_environment("EXACT")),"load genuine completed journey")
 s.set_ecology_enabled(false);s.g.battle=null
 var p=s.owned_unit(id,8)
 s.g.party=[p];s.g.active=0
 for name in tech:
  ck(p.moves.has(name),"learnset includes "+name)
 p.equipped_moves=tech.duplicate()
 var hit=p.moves.filter(func(n):return int(s.data.moves[n].get("power",0))>0)
 if not tech.any(func(n):return int(s.data.moves[n].get("power",0))>0):p.equipped_moves.append(hit[0])
 s.learn(id,1,true)
 return s
func fight(s,id="AWE-038"):
 ck(s.begin_battle(id,"wild","Standard Environment",false),"admit ordinary encounter")
 var b=s.g.battle
 b.enemy.hp=80;b.enemy.maxHp=80
 # Extra player HP is unnecessary; Guard halves damage.
 return b
func run():
 var s=fresh("AWE-013",["Spore Bloom","Symbiotic Growth"])
 var b=fight(s);var p=s.g.party[0]
 var r=s.action("move","Spore Bloom")
 ck(r.ok and int(r.player_damage)==0 and int(b.enemy.hp)==80 and p.pp["Spore Bloom"]==6,"colonization applies without damage; uses PP")
 ck(s.encounter_conditions().enemy.kind=="colonized" and s.encounter_conditions().enemy.remaining==3,"condition persists without application-round tick")
 p.hp=mini(int(p.hp),int(p.maxHp)-8)
 var hp=int(p.hp)
 r=s.action("move","Symbiotic Growth")
 ck(r.ok and int(r.get("player_healed",0))>0 and b.enemy.hp==70,"restoration action and 1/8 max-HP colonization tick")
 ck(s.encounter_conditions().enemy.remaining==2,"remaining timer decrements once")
 r=s.action("move","Spore Bloom")
 ck(r.ok and b.enemy.hp==60 and s.encounter_conditions().enemy.remaining==1,"repeat cannot refresh colonization")
 r=s.action("move","Guard")
 ck(r.ok and b.enemy.hp==50 and s.encounter_conditions().enemy.is_empty(),"expires after exactly three subsequent rounds")
 if s.g.battle!=null:s.action("retreat")
 s=fresh("AWE-034",["Drowsing Whisper"])
 b=fight(s);p=s.g.party[0]
 r=s.action("move","Drowsing Whisper")
 ck(r.ok and r.enemy_action=="drowsing" and int(r.enemy_damage)==0 and p.pp["Drowsing Whisper"]==5,"opponent loses action, user pays PP")
 r=s.action("move","Drowsing Whisper")
 ck(r.ok and r.enemy_action!="drowsing" and s.encounter_conditions().enemy.is_empty(),"cooldown prevents indefinite drowsing")
 # controlled opposing effect, actual player action is skipped before PP
 var strike=p.equipped_moves.filter(func(n):return int(s.data.moves[n].get("power",0))>0)[0]
 var pp=int(p.pp.get(strike,s.data.moves[strike].pp))
 ck(s.apply_major(b,p,false,"drowse").begins_with("DROWSING"),"controlled enemy sleep admitted")
 r=s.action("move",strike)
 ck(r.ok and r.player_action_skipped and int(p.pp.get(strike,s.data.moves[strike].pp))==pp and int(r.player_damage)==0,"drowsing ally attack skips before spend")
 if s.g.battle!=null:s.action("retreat")
 s=fresh("AWE-025",["Fracture Seal"])
 b=fight(s);p=s.g.party[0]
 var dmg=int(s.move_details("Fracture Seal").damage)
 r=s.action("move","Fracture Seal")
 ck(r.ok and int(r.player_damage)==dmg and s.encounter_conditions().enemy.kind=="fractured","fracture-causing hit uses unfractured forecast")
 var bonus=int(s.move_details("Fracture Seal").damage)
 ck(bonus==roundi(float(dmg)*1.25) or abs(bonus-roundi(float(dmg)*1.25))<=1,"fracture boosts shown damage by 25%")
 r=s.action("move","Fracture Seal")
 ck(r.ok and int(r.player_damage)==bonus and s.encounter_conditions().enemy.remaining==1,"fracture forecast agrees with committed hit; no timer refresh")
 r=s.action("move","Guard")
 ck(r.ok and s.encounter_conditions().enemy.is_empty(),"fracture expires after two later rounds")
 if s.g.battle!=null:s.action("retreat")
 # Valid save with canonical unmodified encounter HP and per-specimen state.
 s=fresh("AWE-013",["Spore Bloom","Symbiotic Growth"])
 var other=s.owned_unit("AWE-004",8);s.learn(other.id,1,true);s.g.party.append(other)
 ck(s.begin_battle("AWE-038","wild","Standard Environment",false),"ordinary canonical save fixture")
 b=s.g.battle;p=s.g.party[0]
 r=s.action("move","Spore Bloom")
 ck(s.save_case("user://conditions-save.json"),"new condition battle serializes")
 var t=State.new()
 ck(t.load_case("user://conditions-save.json"),"new condition battle restores")
 if t.g.battle!=null:
  s=t;b=s.g.battle;p=s.g.party[0]
  ck(s.encounter_conditions().enemy.kind=="colonized","same condition after reload")
  ck(s.apply_major(b,p,false,"fracture").begins_with("FRACTURED"),"controlled ally status")
  r=s.action("switch","1")
  ck(r.ok and s.g.active==1 and s.encounter_conditions().player.is_empty(),"new ally does not inherit previous condition")
  ck(s.condition_get(b,p,false).get("kind","")=="fractured","bench retains original individual status")
  r=s.action("switch","0")
  ck(r.ok and s.g.active==0 and s.encounter_conditions().player.get("kind","")=="fractured","returning partner retains status")
 if s.g.battle!=null:s.action("retreat")
 # Damage-over-time must settle through the existing victory resolution.
 s=fresh("AWE-013",["Spore Bloom","Symbiotic Growth"])
 b=fight(s);r=s.action("move","Spore Bloom");b.enemy.hp=1
 r=s.action("move","Guard")
 ck(r.ok and r.get("won",false) and s.g.battle==null,"colonization KO completes ordinary encounter once")
 print("CONDITIONS ",passes," checks / ",failures," failures")
 quit(1 if failures else 0)
