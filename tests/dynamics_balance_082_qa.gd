extends SceneTree
const State=preload("res://scripts/State.gd")
const R=preload("res://scripts/BattleRules.gd")
# Controlled equal-level combat telemetry, not a human playtest.
# 100 independent persisted seeds per archetype, actual State.action.
func _initialize():call_deferred("run")
func choose(s)->String:
 var b=s.g.battle;var p=s.g.party[int(s.g.active)]
 var moves=s.battle_techniques(p).filter(func(n):return s.move_details(n).allowed and int(s.data.moves[n].get("power",0))>0)
 if moves.is_empty():return "Guard"
 moves.sort_custom(func(a,z):return float(s.move_details(a).damage)*float(s.move_details(a).accuracy)>float(s.move_details(z).damage)*float(s.move_details(z).accuracy))
 return moves[0]
func run():
 var pairs=[["Patterned mark","AWE-004","AWE-025",["Index Target","Recursive Strike"]],["Mold attrition","AWE-013","AWE-022",["Spore Bloom","Symbiotic Growth"]],["Dream control","AWE-034","AWE-004",["Drowsing Whisper"]],["Entropy dissolution","AWE-046","AWE-031",["Corrosion","Terminal Dissolution"]],["Darkness interference","AWE-028","AWE-037",["Blind Interval"]],["Astral defense","AWE-007","AWE-010",["Higher Projection"]]]
 var report=[]
 for row in pairs:
  var s=State.new();assert(s.load_case(OS.get_environment("EXACT")))
  var snapshot=s.g.duplicate(true);var wins=0;var losses=0;var unfinished=0;var rounds=[];var usage={};var misses=0;var net_error=0;var enemy_first=0;var cancelled=0
  for seed in range(100):
   s.g=snapshot.duplicate(true);s.g.battle=null;s.set_ecology_enabled(false)
   var p=s.owned_unit(row[1],8);s.g.party=[p];s.g.active=0;s.learn(p.id,1,true)
   var equipped=row[3].duplicate()
   for name in p.moves:
    if int(s.data.moves[name].get("power",0))>0 and not equipped.has(name) and equipped.size()<4:equipped.append(name)
   p.equipped_moves=equipped
   assert(s.begin_battle(row[2],"wild","Standard Environment",false))
   var b=s.g.battle;b.enemy=s.unit(row[2],8);b.enemy.combat_id="opponent0";b.accuracy_seed=seed
   var actions=0;var result={}
   while s.g.battle!=null and actions<24:
    var move=choose(s);var c=s.encounter_conditions()
    if actions==0:
     for n in row[3]:
      if s.move_details(n).allowed:move=n;break
    elif row[0]=="Mold attrition" and c.enemy.get("kind","")=="colonized" and float(p.hp)/p.maxHp<.6 and s.move_details("Symbiotic Growth").allowed:move="Symbiotic Growth"
    elif row[0]=="Patterned mark" and R.timer(b,"mark")>0 and s.move_details("Recursive Strike").allowed:move="Recursive Strike"
    usage[move]=int(usage.get(move,0))+1
    result=s.action("move",move);actions+=1
    if not result.ok:net_error+=1;break
    if result.get("player_missed",false):misses+=1
    if result.get("enemy_first",false):enemy_first+=1
    if result.get("player_action_cancelled",false):cancelled+=1
   if result.get("won",false):wins+=1
   elif result.get("lost",false):losses+=1
   else:unfinished+=1
   rounds.append(actions)
  rounds.sort()
  report.append({"archetype":row[0],"player":row[1],"enemy":row[2],"seeds":100,"wins":wins,"losses":losses,"unfinished":unfinished,"errors":net_error,"median_actions":rounds[49],"min":rounds[0],"max":rounds[-1],"moves":usage,"misses":misses,"enemy_first":enemy_first,"cancelled":cancelled})
 print(JSON.stringify(report,"  "))
 quit(0 if report.all(func(x):return x.errors==0 and x.unfinished==0) else 1)
