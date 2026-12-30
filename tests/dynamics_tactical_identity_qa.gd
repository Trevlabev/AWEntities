extends SceneTree
const State=preload("res://scripts/State.gd")
const R=preload("res://scripts/BattleRules.gd")
var checks=0;var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func fresh(id:String,tech:Array)->RefCounted:
 var s=State.new()
 ck(s.load_case(OS.get_environment("EXACT")),"actual prior journey save")
 s.set_ecology_enabled(false);s.g.battle=null
 var p=s.owned_unit(id,8);s.g.party=[p];s.g.active=0
 s.learn(id,1,true)
 for n in tech:ck(p.moves.has(n),"growth grants "+n)
 p.equipped_moves=tech.duplicate()
 if not tech.any(func(m):return int(s.data.moves[m].get("power",0))>0):
  p.equipped_moves.append(p.moves.filter(func(m):return int(s.data.moves[m].get("power",0))>0)[0])
 return s
func make_fight(s,foe="AWE-038"):
 ck(s.begin_battle(foe,"wild","Standard Environment",false),"new encounter")
 return s.g.battle
func run():
 var counts=[0,0]
 for seed in range(1000):
  if R.accuracy_roll(seed,1,false)<80:counts[0]+=1
  if R.accuracy_roll(seed,1,true)<80:counts[1]+=1
 ck(counts.all(func(n):return n>=740 and n<=860),"seeded roll distribution "+str(counts))
 ck(R.attack_accuracy({"power":10,"accuracy":90},{"kind":"disoriented"})==72,"accuracy forecast combines move and condition")
 ck(R.attack_accuracy({"power":7,"effect":"strain"},{"kind":"disoriented"})==100,"emergency action remains reliable")
 ck(R.attack_hits({"turn":0},{"power":10,"accuracy":0},{},false),"old active battle retains prior certainty")
 var s=fresh("AWE-046",["Corrosion"])
 var b=make_fight(s);var p=s.g.party[0]
 var good=0;var miss=0
 for seed in range(1000):
  if R.accuracy_roll(seed,0,false)<90:good=seed
  else:miss=seed
  if good!=0 and miss!=0:break
 b.accuracy_seed=miss
 ck(s.move_details("Corrosion").accuracy==90,"precommit Corrosion accuracy")
 var initial=int(b.enemy.hp)
 var r=s.action("move","Corrosion")
 ck(r.ok and r.player_missed and r.player_damage==0 and p.pp["Corrosion"]==7 and b.enemy.hp==initial,"miss spends PP without applying damage or status")
 if s.g.battle!=null:s.action("retreat")
 b=make_fight(s);b.accuracy_seed=good;p=s.g.party[0]
 var expected=int(s.move_details("Corrosion").damage)
 r=s.action("move","Corrosion")
 ck(r.ok and r.player_damage==expected and s.encounter_conditions().enemy.get("kind","")=="dissolving","landed attack applies dissolution")
 if s.g.battle!=null:
  r=s.action("move","Guard");ck(r.ok and r.get("enemy_condition_kind","")=="dissolving" and r.get("enemy_condition_damage",0)>0,"distinct dissolution DOT")
 if s.g.battle!=null:s.action("retreat")
 s=fresh("AWE-028",["Blind Interval"])
 b=make_fight(s);p=s.g.party[0]
 r=s.action("move","Blind Interval")
 ck(r.ok and s.encounter_conditions().enemy.get("kind","")=="disoriented","actual disorientation")
 ck(R.attack_accuracy({"power":10},s.encounter_conditions().enemy)==80,"opponent's forecast uses shared condition")
 ck(s.save_case("user://accuracy-active.json"),"save seeded new battle")
 var t=State.new();ck(t.load_case("user://accuracy-active.json"),"restore seeded new battle")
 if t.g.battle!=null:ck(int(t.g.battle.accuracy_seed)==int(b.accuracy_seed) and R.accuracy_roll(int(t.g.battle.accuracy_seed),int(t.g.battle.turn),true)==R.accuracy_roll(int(b.accuracy_seed),int(b.turn),true),"saved accuracy roll does not reroll")
 s=fresh("AWE-022",["Anchoring Field"]);s.g.party.append(s.owned_unit("AWE-004",8));s.learn("AWE-004",1,true)
 b=make_fight(s);p=s.g.party[0]
 ck(s.apply_major(b,p,false,"anchor").begins_with("ANCHORED"),"controlled active ally anchoring")
 var turn=int(b.turn);r=s.action("switch","1")
 ck(not r.ok and s.g.active==0 and b.turn==turn,"blocked voluntary switch spends no turn")
 s.action("move","Guard");s.action("move","Guard");s.action("move","Guard")
 if s.g.battle!=null:ck(s.action("switch","1").ok,"swap admitted again after duration")
 s=fresh("AWE-010",["Recomposition"]);b=make_fight(s);p=s.g.party[0]
 ck(s.apply_major(b,p,false,"fracture").begins_with("FRACTURED"),"controlled adverse condition")
 b.status.player_fear=1
 r=s.action("move","Recomposition")
 ck(r.ok and s.encounter_conditions().player.is_empty() and b.status.player_fear==0 and p.pp["Recomposition"]==5,"cleanse through actual action")
 s=fresh("AWE-007",["Higher Projection"]);b=make_fight(s);p=s.g.party[0]
 ck(s.apply_major(b,p,false,"fracture").begins_with("FRACTURED"),"controlled Astral adverse condition")
 r=s.action("move","Higher Projection")
 ck(r.ok and s.encounter_conditions().player.is_empty() and p.pp["Higher Projection"]==5,"Astral brace clears major condition")
 s=fresh("AWE-001",["False Signal"]);b=make_fight(s);p=s.g.party[0]
 var plan=s.enemy_intent()
 if plan.kind not in ["attack","surge","test","pounce"]:
  s.action("move","Guard");plan=s.enemy_intent()
 if plan.kind in ["attack","surge","test","pounce"]:
  b.enemy_last_move=plan.move;var pp=int(b.enemy.pp.get(plan.move,s.data.moves[plan.move].pp))
  r=s.action("move","False Signal")
  ck(r.ok and r.get("enemy_action","")=="interrupted" and r.get("enemy_tactical_feedback","")=="REPEATED SIGNAL INTERRUPTED" and int(b.enemy.pp.get(plan.move,s.data.moves[plan.move].pp))==pp,"repeat interruption before enemy PP spend")
 else:ck(false,"could not establish controlled repeat")
 s=fresh("AWE-043",["Resonance Pulse"]);b=make_fight(s);p=s.g.party[0]
 var standard=s.move_details("Resonance Pulse").damage;b.field="Broadcast Interference"
 var boosted=s.move_details("Resonance Pulse").damage
 ck(boosted>standard and abs(boosted-roundi(float(standard)*1.3))<=1,"Paranatural anomalous field forecast")
 b.accuracy_seed=good
 r=s.action("move","Resonance Pulse")
 ck(r.ok and r.player_damage==boosted,"field forecast matches actual committed damage")
 s=fresh("AWE-028",["Blind Interval"]);b=make_fight(s);p=s.g.party[0]
 var eplan=s.enemy_intent()
 if eplan.kind not in ["attack","surge","test","pounce"]:
  s.action("move","Guard");eplan=s.enemy_intent()
 if eplan.kind in ["attack","surge","test","pounce"]:
  ck(s.apply_major(b,b.enemy,true,"disorient").begins_with("DISORIENTED"),"controlled opponent disorientation")
  for seed in range(1000):
   if R.accuracy_roll(seed,int(b.turn),true)>=80:b.accuracy_seed=seed;break
  eplan=s.enemy_intent()
  var before_pp=int(b.enemy.pp.get(eplan.move,s.data.moves[eplan.move].pp))
  r=s.action("move","Guard")
  ck(r.ok and r.get("enemy_missed",false) and int(r.enemy_damage)==0 and int(b.enemy.pp.get(eplan.move,s.data.moves[eplan.move].pp))==before_pp-1,"enemy miss uses identical accuracy and PP authority")
 else:ck(false,"no controlled opposition attack")
 print("TACTICAL 079 ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
