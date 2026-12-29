extends SceneTree
const State=preload("res://scripts/State.gd")
var passes=0;var fails=0
func ck(v:bool,m:String):
 if v:passes+=1;print("PASS ",m)
 else:fails+=1;push_error(m)
func _initialize():call_deferred("run")
func fresh()->Object:
 var s=State.new()
 assert(s.load_case(OS.get_environment("MOTIF")))
 s.set_ecology_enabled(false)
 return s
func fixture(s,id:String,level:int,eq:Array):
 var u=s.owned_unit(id,level);u.equipped_moves=eq
 s.g.party=[u];s.g.reserve=[];s.g.active=0
 return u
func run():
 var s=fresh()
 var p=fixture(s,"AWE-031",8,["Force Arrest","Vector Impact","Strike"])
 ck(p.moves.has("Force Arrest") and p.moves.has("Vector Impact"),"actual owned Telekinetic level unlock")
 ck(s.begin_battle("AWE-038","wild","Standard Environment",false),"controlled opponent admitted")
 var b=s.g.battle;b.charging=true
 var boosted=s.move_details("Vector Impact").damage
 b.charging=false
 var normal=s.move_details("Vector Impact").damage
 ck(boosted>=floori(float(normal)*1.4),"Vector Impact charge-specific bonus")
 b.charging=true
 var old=int(p.hp);var r=s.action("move","Force Arrest")
 ck(r.ok and r.get("enemy_action","")=="interrupted" and not b.charging and p.hp==old and p.pp["Force Arrest"]==7,"Force Arrest interrupts actual charged action, no counterattack")
 s=fresh();p=fixture(s,"AWE-019",8,["Terminal Dissolution","Strike"])
 ck(p.moves.has("Terminal Dissolution"),"actual owned Entropy unlock")
 ck(s.begin_battle("AWE-038","wild","Standard Environment",false),"guarded controlled opponent")
 b=s.g.battle;b.status.enemy_guard=1
 var bypass=s.move_details("Terminal Dissolution").damage
 b.status.enemy_guard=0
 ck(bypass==s.move_details("Terminal Dissolution").damage,"ward breaker unaffected by active guard")
 var strike=s.move_details("Strike").damage;b.status.enemy_guard=1
 ck(s.move_details("Strike").damage<strike,"ordinary damage still reduced by ward")
 r=s.action("move","Terminal Dissolution")
 ck(r.ok and r.player_damage==mini(bypass,int(b.enemy.maxHp)) and State.Rules.timer(b,"enemy_guard")==0,"actual ward break damages and clears guard")
 s=fresh();p=fixture(s,"AWE-055",8,["Fault in Logic","Strike"])
 ck(p.moves.has("Fault in Logic"),"actual Paradox ward breaker")
 s=fresh();p=fixture(s,"AWE-085",8,["Exposure","Radiant Fracture","Strike"])
 ck(p.moves.has("Exposure") and p.moves.has("Radiant Fracture"),"actual Light setup and consumer")
 ck(s.begin_battle("AWE-038","wild","Standard Environment",false),"light battle admitted")
 b=s.g.battle;normal=s.move_details("Radiant Fracture").damage
 r=s.action("move","Exposure")
 ck(r.ok and r.player_damage==0 and b.status.mark==1 and p.pp.Exposure==7,"light exposes without damage")
 boosted=s.move_details("Radiant Fracture").damage
 ck(boosted>=floori(float(normal)*1.4),"light marked payoff")
 r=s.action("move","Radiant Fracture")
 ck(r.ok and b.status.mark==0,"light payoff consumes mark")
 s=fresh();p=s.g.party[0]
 ck(s.begin_battle("AWE-004","rival_rematch","Standard Environment",true),"controlled trained opponent admitted")
 b=s.g.battle;b.enemy=s.unit("AWE-004",8);b.modern=true;b.charging=false
 var plan=s.enemy_intent()
 ck(plan.kind=="support" and plan.move=="Index Target","trained enemy forecasts legal mark setup")
 var pre=int(p.hp)
 r=s.action("move","Observe")
 ck(r.ok and r.enemy_action=="support" and r.enemy_damage==0 and int(p.hp)==pre and b.status.player_mark==1 and b.enemy.pp["Index Target"]==7,"enemy setup commits actual PP and mark without damage")
 # Ensure AI has the marked consumer available and does not repeatedly setup.
 ck(s.enemy_intent().kind!="support","mark present prevents redundant setup")
 # Direct controlled choice with legal consumer and a forecast; shared calculation
 # verifies exact effect instead of requiring AI to choose it over a stronger move.
 b.enemy.pp["Tessellate"]=0;b.enemy.pp["Strike"]=0;b.enemy.pp["Disrupt"]=0;b.enemy.pp["Pattern Lock"]=0;b.enemy.pp["Resonant Lattice"]=0
 b.turn=1;b.charging=false
 var forecast=s.enemy_intent()
 if forecast.kind=="charge":b.charging=true;forecast=s.enemy_intent()
 ck(forecast.move=="Recursive Strike","trained enemy can select remaining marked consumer")
 if forecast.move=="Recursive Strike":
  var outcome=s.action("move","Observe")
  ck(outcome.ok and outcome.get("enemy_move","")=="Recursive Strike" and b.enemy.pp["Recursive Strike"]==7 and b.status.player_mark==0,"enemy consumer spends PP and clears mark")
 print("EFFECTS ",passes," passed / ",fails," failures")
 quit(1 if fails else 0)
