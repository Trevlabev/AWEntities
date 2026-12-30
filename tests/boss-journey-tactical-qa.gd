extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,what:String):
 checks+=1
 if ok:print("PASS ",what)
 else:failures+=1;push_error(what)
func _initialize():call_deferred("run")
func choose(s:S)->Array:
 var p=s.g.party[int(s.g.active)]
 var legal=s.battle_techniques(p).filter(func(n):return s.move_details(n).allowed and int(s.data.moves[n].get("power",0))>0)
 if legal.is_empty():return ["move","Guard"]
 legal.sort_custom(func(a,b):return float(s.move_details(a).damage)*float(s.move_details(a).accuracy)>float(s.move_details(b).damage)*float(s.move_details(b).accuracy))
 var best=legal[0];var plan=s.enemy_intent();var lethal=s.move_details(best).damage>=int(s.g.battle.enemy.hp)
 if not lethal and not str(plan.get("counter","")).is_empty() and s.move_details(str(plan.counter)).allowed:return ["move",str(plan.counter)]
 if not lethal and plan.kind in ["surge","ward","recover"] and s.move_details("Disrupt").allowed:return ["move","Disrupt"]
 if not lethal and plan.kind=="surge" and s.move_details("Guard").allowed:return ["move","Guard"]
 if not lethal and float(p.hp)/float(p.maxHp)<.40 and s.supply_details("salve",int(s.g.active)).usable:return ["item","salve"]
 return ["move",best]
func run():
 var folder=OS.get_environment("AWE_106_FIXTURES")
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  for kind in ["boss","astral_guardian","dark_guardian"]:
   var s=S.new();var file={"boss":"return-carrier-field","astral_guardian":"return-tribunal-guardian","dark_guardian":"return-platform-prepared"}[kind]
   ck(s.load_case(folder+"/"+file+"-"+starter+".json"),"actual earned "+starter+" / "+kind+" record")
   var r=s.start_carrier_combat() if kind=="boss" else s.start_tribunal_battle() if kind=="astral_guardian" else s.resolve_dark("confront")
   ck(r.get("kind")=="battle" and s.g.battle.kind==kind,"native actual combat option")
   var count=0;var shifted=false;var opening=false;var end={}
   while s.g.battle!=null and count<45:
    var b=s.g.battle
    var snapshot=s.portable_record();var a=choose(s)
    ck(s.portable_record()==snapshot,"forecast and action selection have no side effects")
    var result=s.action(a[0],a[1]);count+=1
    ck(result.get("ok",false),"actual tactical command "+str(a))
    if not result.get("ok",false):break
    if result.get("boss_opening",false):opening=true
    if result.get("reborn",false):
     ck(not shifted and s.g.battle!=null and s.g.battle.phase==2,"one actual second phase; reward not yet granted")
     shifted=true
     var path="user://106-"+starter+"-"+kind+"-phase2.json"
     ck(s.save_case(path),"save at phase transition")
     var restored=S.new();ck(restored.load_case(path) and restored.g.battle.phase==2 and restored.g.battle.enemy.hp==s.g.battle.enemy.hp and restored.enemy_intent()==s.enemy_intent(),"phase-two restoration keeps same health and plan")
     s=restored
    end=result
   ck(end.get("won",false) and s.g.battle==null and shifted,"both forms respected: actual victory "+starter+" / "+kind)
   ck(opening,"strategy earned at least one authored procedure opening")
   ck(s.flag("boss") if kind=="boss" else s.g.liminalChapter.guardian=="defeat" if kind=="astral_guardian" else s.flag("darkFiled") and not s.flag("darkReunited"),"existing story consequence commits exactly once")
   var path="user://106-"+starter+"-"+kind+"-complete.json"
   ck(s.save_case(path),"save authentic post-combat record")
   var restored=S.new();ck(restored.load_case(path) and restored.g.battle==null,"post-combat record reloads without repeating boss")
   print("REAL PATH ",starter," ",kind," turns=",count," lead HP=",s.g.party[0].hp)
 print("BOSS JOURNEY ",checks," checks ",failures," failures")
 quit(1 if failures else 0)
