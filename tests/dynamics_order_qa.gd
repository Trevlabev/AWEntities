extends SceneTree
const S=preload("res://scripts/State.gd")
const R=preload("res://scripts/BattleRules.gd")
var checks=0;var fails=0
func ck(value:bool,name:String):
 if value:checks+=1;print("PASS ",name)
 else:fails+=1;push_error(name)
func _initialize():call_deferred("run")
func fixture(id="AWE-004",level=5,backup=false):
 var s=S.new()
 ck(s.load_case(OS.get_environment("EXACT")),"load real archive baseline")
 s.g.ecology.enabled=false
 if s.g.battle!=null:s.action("retreat")
 var p=s.owned_unit(id,level)
 s.g.party=[p];s.learn(p.id,1,true)
 if backup:
  var reserve=s.owned_unit("AWE-007",5)
  s.learn(reserve.id,1,true);s.g.party.append(reserve)
 s.g.active=0
 ck(s.begin_battle("AWE-109","wild","Standard Environment",false),"normal controlled battle admission")
 s.g.battle.enemy.moves=["Strike"]
 s.g.battle.enemy.pp={}
 s.g.battle.accuracy_seed=341
 return s
func run():
 ck(R.initiative_order(1,0,4,99,5,0)=="player","priority precedes raw speed")
 ck(R.initiative_order(0,0,4,99,5,0)=="enemy","speed orders equal priority")
 var sides=[]
 for i in range(100):
  var a=R.initiative_order(0,0,9,9,i,0)
  ck(a==R.initiative_order(0,0,9,9,i,0),"seeded tie replays "+str(i))
  sides.append(a)
 ck(sides.has("player") and sides.has("enemy"),"ties can favor either side")
 var s=fixture()
 var b=s.g.battle;var p=s.g.party[0];var e=b.enemy
 ck(s.move_details("Strike").allowed and s.attack_order(b,"Strike",s.enemy_intent())=="enemy","slower ordinary partner has enemy-first commitment")
 var ally=int(p.hp);var foe=int(e.hp);var initial_pp=int(p.pp.get("Strike",s.data.moves.Strike.pp))
 var result=s.action("move","Strike")
 ck(result.ok and result.get("enemy_first",false),"enemy first executed mechanically")
 ck(int(b.turn)==1 and int(e.pp.Strike)==14 and int(p.pp.Strike)==initial_pp-1,"one round and both PP spent exactly once")
 ck(int(result.ally_hp_after_enemy)<ally and int(result.player_damage)>0 and int(e.hp)<foe,"ordered hit snapshots match both actors")
 ck(s.save_case("user://order-save.json"),"save round order authority")
 var t=S.new()
 ck(t.load_case("user://order-save.json") and t.g.battle.initiative and int(t.g.battle.turn)==1,"initiated battle restores exact clock")
 s=fixture("AWE-004",5,true);b=s.g.battle;p=s.g.party[0];e=b.enemy
 p.hp=1;initial_pp=int(p.pp.get("Strike",s.data.moves.Strike.pp))
 result=s.action("move","Strike")
 ck(result.ok and result.get("enemy_first",false) and result.get("player_action_cancelled",false),"faster enemy faint cancels queued action")
 ck(p.hp==0 and s.g.active==1 and int(b.turn)==1,"backup enters exactly once")
 ck(int(p.pp.get("Strike",s.data.moves.Strike.pp))==initial_pp and int(e.hp)==int(e.maxHp),"cancel spends no PP and replacement does not attack")
 ck(int(e.pp.Strike)==14,"one enemy action")
 s=fixture("AWE-049",8);b=s.g.battle;p=s.g.party[0]
 ck(s.attack_order(b,"Late Arrival",s.enemy_intent())=="player","fast partner has first action")
 result=s.action("move","Late Arrival")
 ck(result.ok and not result.get("enemy_first",false) and int(b.turn)==1,"fast action uses ordered existing path")
 s=fixture();b=s.g.battle;p=s.g.party[0]
 b.erase("initiative")
 ck(s.attack_order(b,"Strike",s.enemy_intent())=="procedure","legacy active save retains existing player-first procedure")
 result=s.action("move","Strike")
 ck(result.ok and not result.get("enemy_first",false),"legacy encounter unchanged")
 s=fixture();b=s.g.battle;p=s.g.party[0]
 ck(s.attack_order(b,"Guard",s.enemy_intent())=="procedure","guard is not delayed by speed")
 result=s.action("move","Guard")
 ck(result.ok and not result.get("enemy_first",false),"guard still applies before incoming attack")
 print("INITIATIVE 082 ",checks," passed ",fails," failed")
 quit(1 if fails else 0)
