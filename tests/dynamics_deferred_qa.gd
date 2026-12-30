extends SceneTree
const State=preload("res://scripts/State.gd")
const R=preload("res://scripts/BattleRules.gd")
var checks=0;var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func fixture(two=false):
 var s=State.new()
 ck(s.load_case(OS.get_environment("EXACT")),"load actual prior journey")
 s.set_ecology_enabled(false)
 var p=s.owned_unit("AWE-049",8)
 s.g.party=[p];s.learn(p.id,1,true);s.g.active=0
 ck(p.moves.has("Deferred Impact") and p.moves.has("Chronal Shelter"),"Temporal growth learnset")
 p.equipped_moves=["Deferred Impact","Chronal Shelter","Late Arrival"]
 if two:
  var other=s.owned_unit("AWE-004",8)
  s.g.party.append(other);s.learn(other.id,1,true)
 ck(s.begin_battle("AWE-038","wild","Standard Environment",false),"ordinary controlled encounter")
 return s
func run():
 ck(R.deferred_schedule({},12,0)=={"hp":12,"due":1},"pure next-round event")
 ck(R.deferred_schedule({"hp":12,"due":1},99,0).is_empty(),"cannot stack or refresh")
 ck(not R.deferred_ready({"hp":12,"due":1},0) and R.deferred_ready({"hp":12,"due":1},1),"only due at next round")
 ck(R.deferred_valid({"hp":12,"due":1},0) and not R.deferred_valid({"hp":12,"due":20},1),"validate bounded persisted event")
 var s=fixture();var b=s.g.battle;var p=s.g.party[0];var initial=int(b.enemy.hp)
 var expected=int(s.move_details("Deferred Impact").damage)
 var event=s.action("move","Deferred Impact")
 ck(event.ok and event.player_damage==0 and int(b.enemy.hp)==initial and p.pp["Deferred Impact"]==6,"schedule actual future hit, no immediate HP change, spend PP")
 ck(s.encounter_deferred().enemy=={"hp":expected,"due":1},"exact predicted damage persisted")
 ck(s.save_case("user://deferred-active.json"),"save pending temporal event")
 var t=State.new();ck(t.load_case("user://deferred-active.json"),"restore valid pending event")
 if t.g.battle==null:quit(1);return
 s=t;b=s.g.battle
 ck(int(s.encounter_deferred().enemy.hp)==expected and int(s.encounter_deferred().enemy.due)==1,"event due round unchanged after save")
 event=s.action("move","Guard")
 ck(event.ok and int(event.get("enemy_deferred_damage",0))==mini(initial,expected),"exact delayed damage at next active round end")
 ck(s.g.battle==null or s.encounter_deferred().enemy.is_empty(),"resolved event removed exactly once")
 s=fixture();b=s.g.battle;p=s.g.party[0]
 s.action("move","Deferred Impact")
 var first=s.encounter_deferred().enemy.duplicate(true)
 event=s.action("move","Deferred Impact")
 ck(event.ok and event.player_damage==0 and int(event.get("enemy_deferred_damage",0))==mini(int(first.hp),int(b.enemy.maxHp)) and p.pp["Deferred Impact"]==5,"repeat does not stack; old event resolves, committed PP paid")
 ck(s.g.battle==null or s.encounter_deferred().enemy.is_empty(),"no repeated event left")
 s=fixture(true);b=s.g.battle;p=s.g.party[0]
 ck(s.defer_impact(b,p,false,5,0)=={"hp":5,"due":1},"controlled player temporal event")
 event=s.action("switch","1")
 ck(event.ok and s.g.active==1 and s.deferred_get(b,p,false).hp==5,"switch holds the assigned event on its original target")
 event=s.action("move","Guard")
 ck(event.ok and int(event.get("player_deferred_damage",0))==0 and s.deferred_get(b,p,false).hp==5,"bench not invisibly hit")
 event=s.action("switch","0")
 ck(event.ok and int(event.get("player_deferred_damage",0))==5 and s.deferred_get(b,p,false).is_empty(),"returning target resolves held event")
 s=fixture();b=s.g.battle;p=s.g.party[0]
 s.defer_impact(b,p,false,19,int(b.turn))
 s.action("move","Guard")
 event=s.action("move","Chronal Shelter")
 ck(event.ok and int(event.get("player_deferred_damage",0))==0 and s.deferred_get(b,p,false).is_empty() and p.pp["Chronal Shelter"]==5,"Chronal Shelter cancels due damage and spends PP")
 s=fixture();b=s.g.battle;p=s.g.party[0]
 b.enemy=s.unit("AWE-049",8);b.enemy.combat_id="opponent0";b.enemy.moves=["Deferred Impact"];b.enemy.pp={}
 var scheduled=false
 for i in range(4):
  var prior=int(p.hp)
  event=s.action("move","Guard")
  if event.get("enemy_action","")=="defer":
   ck(event.enemy_damage==0 and int(p.hp)==prior and b.enemy.pp["Deferred Impact"]==6,"actual enemy defer instead of instant attack")
   ck(not s.deferred_get(b,p,false).is_empty(),"opponent schedules through same target authority")
   scheduled=true;break
 ck(scheduled,"opponent uses licensed learned Temporal action")
 if scheduled:
  var pending=s.deferred_get(b,p,false).duplicate(true)
  event=s.action("move","Guard")
  ck(event.ok and int(event.get("player_deferred_damage",0))==mini(int(pending.hp),int(p.maxHp)),"enemy event resolves on actual next round")
 s=fixture();b=s.g.battle
 s.action("move","Deferred Impact");b.enemy.hp=1
 event=s.action("move","Guard")
 ck(event.ok and event.get("won",false) and s.g.battle==null,"delayed KO uses existing victory once")
 print("TEMPORAL 081 ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
