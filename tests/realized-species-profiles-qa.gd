extends SceneTree
const S=preload("res://scripts/State.gd")
const R=preload("res://scripts/BattleRules.gd")
const G=preload("res://scripts/EntityProgression.gd")
const STATS=["atk","def","sp","res","spd"]
const OLD={"AWE-099":[11,11,12,11,10],"AWE-100":[14,14,15,14,12],"AWE-109":[11,11,12,11,10],"AWE-110":[14,14,15,14,12]}
const CURRENT={"AWE-099":[8,10,14,15,8],"AWE-100":[10,14,19,17,9],"AWE-109":[8,9,15,10,13],"AWE-110":[10,11,20,13,15]}
var checks=0
var fails=0
func ck(v:bool,why:String):
 checks+=1
 if v:print("PASS ",why)
 else:fails+=1;push_error(why)
func _initialize():call_deferred("run")
func values(d:Dictionary)->Array:return STATS.map(func(k):return int(d[k]))
func base_with_level(s,u,legacy:bool):
 var f=G.family(s.data,u.id);var initial=OLD[u.id] if legacy else CURRENT[u.id];var out=[]
 for i in range(5):out.append(initial[i]+maxi(0,int(u.level)-5)*int(f.get("growth",{}).get(STATS[i],1)))
 return out
func run():
 var s=S.new()
 for id in CURRENT:
  var u=s.unit(id,5)
  ck(values(s.partner_stats(u))==CURRENT[id],"realized canonical new tactical profile "+id)
  ck(u.maxHp==s.data.entities[id].hp,"original HP remains unchanged "+id)
  ck(CURRENT[id].reduce(func(a,b):return a+b,0)==OLD[id].reduce(func(a,b):return a+b,0),"same point budget "+id)
 ck(s.load_case("user://legacy-ordinary-fight.json") and s.g.battle.enemy.id=="AWE-100","genuine older suspended fight loads")
 var prior=s.g.duplicate(true)
 ck(not s.g.battle.has("species_stats_revision"),"older saved fight does not infer a new rules revision")
 ck(values(R.staged_stats(s.data,s.g.battle.enemy,s.g.battle))==base_with_level(s,s.g.battle.enemy,true),"legacy enemy retains original exact stats")
 var ant=s.g.party.filter(func(p):return p.id=="AWE-099")[0]
 ck(values(s.partner_stats(ant))==base_with_level(s,ant,true),"old fight partner inspector matches legacy resolution")
 ck(s.g==prior,"stat reads do not change durable state")
 var b=s.g.battle;var p=s.g.party[int(s.g.active)];var d=s.data.duplicate(true)
 for id in OLD:
  for j in range(5):d.entities[id][STATS[j]]=OLD[id][j]
 var move=s.data.moves["Disrupt"]
 ck(R.damage(s.data,p,b.enemy,move,b.field,false,b).amount==R.damage(d,p,b.enemy,move,b.field,false,b).amount,"older forecast identical to archived base profile")
 ck(s.action("retreat").ok and s.g.battle==null,"native retreat from older encounter")
 s.recover()
 ck(s.begin_battle("AWE-099","wild","Broadcast Interference",false,10),"new actual ordinary encounter")
 ck(s.g.battle.get("species_stats_revision",0)==1,"only new encounters admit the profile revision")
 ck(values(R.staged_stats(s.data,s.g.battle.enemy,s.g.battle))==base_with_level(s,s.g.battle.enemy,false),"new wild specimen uses role-specific numbers")
 ck(values(s.partner_stats(ant))==base_with_level(s,ant,false),"new fight partner stats match new canonical profile")
 ck(s.save_case("user://realized-profile-new.json"),"new revision serializes")
 var restored=S.new()
 ck(restored.load_case("user://realized-profile-new.json") and restored.g.battle.get("species_stats_revision",0)==1,"new profile survives save and load")
 var tampered=restored.g.duplicate(true);tampered.battle.species_stats_revision=99
 ck(not restored.stage_portable_record(JSON.stringify({"native_version":1,"case":tampered}).to_utf8_buffer()).ok,"unknown revision rejected")
 # Same species occurs as an authored boss; its already balanced enemy profile
 # must remain the old profile even though an owned/wild form is refined.
 s.action("retreat");s.recover()
 ck(s.begin_battle("AWE-110","astral_guardian","Astral Interference",true),"authored Phantaxis encounter still admitted")
 ck(values(R.staged_stats(s.data,s.g.battle.enemy,s.g.battle))==base_with_level(s,s.g.battle.enemy,true),"boss enemy preserves its authored calibration")
 ck(s.g.battle.enemy.maxHp==60,"authored boss health and phase unchanged")
 print("REALIZED STAT PROFILES ",checks," checks / ",fails," failures");quit(1 if fails else 0)
