extends SceneTree
const S=preload("res://scripts/State.gd")
const R=preload("res://scripts/BattleRules.gd")
var passed=0;var failed=0
func ck(v:bool,m:String):
 if v:passed+=1;print("PASS ",m)
 else:failed+=1;push_error(m)
func _initialize():call_deferred("run")
func fixture(id:String,level:int,tech:Array,foe="AWE-109",backup=false):
 var s=S.new()
 ck(s.load_case(OS.get_environment("EXACT")),"actual campaign base")
 s.g.battle=null;s.set_ecology_enabled(false)
 var p=s.owned_unit(id,level)
 s.g.party=[p];s.g.active=0;s.learn(id,1,true)
 for n in tech:ck(p.moves.has(n),"legitimate learned "+n)
 p.equipped_moves=tech.duplicate()
 if backup:
  var other=s.owned_unit("AWE-004",8)
  s.g.party.append(other);s.learn(other.id,1,true)
 ck(s.begin_battle(foe,"wild","Standard Environment",false),"controlled normal battle admission")
 var b=s.g.battle;b.enemy.moves=["Strike"];b.enemy.pp={};b.accuracy_seed=1
 return s
func run():
 ck(R.stage_transform({},"raise_def")=={"def":1},"defense increases exactly one")
 ck(R.stage_transform({"def":3},"raise_def")=={"def":3},"positive clamp")
 ck(R.stage_transform({"def":-3},"lower_def")=={"def":-3},"negative clamp")
 ck(R.stage_transform({"def":-1,"atk":-2,"res":1},"invert_negative")=={"def":1,"atk":2,"res":1},"only negative stages invert")
 ck(R.stage_transform({"def":1,"atk":-1},"reverse")=={"def":-1,"atk":1},"reverse both signs")
 ck(R.stage_transform({"def":2,"atk":-1},"clear_boosts")=={"atk":-1},"clear positive only")
 ck(R.stage_factor(1)==1.5 and is_equal_approx(R.stage_factor(-1),2.0/3.0),"canonical stage multipliers")
 ck(R.stage_record_valid({"def":-3,"spd":2}) and not R.stage_record_valid({"def":4}) and not R.stage_record_valid({"bad":1}),"validate bounded records")
 var s=fixture("AWE-061",9,["Object Shift","Property Discharge","Strike"],"AWE-109",true)
 var b=s.g.battle;var p=s.g.party[0];var e=b.enemy
 var raw=R.damage(s.data,p,e,s.data.moves["Property Discharge"],b.field,false,b).amount
 var result=s.action("move","Object Shift")
 ck(result.ok and result.get("stage_feedback","")=="DEFENSE +1","actual Object Shift retains signature and raises defense")
 ck(int(s.encounter_stages().player.def)==1,"individual allied stage persisted")
 var higher=R.damage(s.data,p,e,s.data.moves["Property Discharge"],b.field,false,b).amount
 ck(higher>raw,"Property Discharge shared damage depends on actual defense stage")
 ck(s.save_case("user://stage-save.json"),"save actual stage")
 var t=S.new()
 ck(t.load_case("user://stage-save.json") and int(t.encounter_stages().player.def)==1,"restore exact stage state")
 result=s.action("switch","1")
 ck(result.ok and s.encounter_stages().player.is_empty() and R.stage_record(b,p).is_empty(),"voluntary switch clears volatile stages")
 s=fixture("AWE-061",9,["Object Shift","Property Discharge","Strike"]);b=s.g.battle;p=s.g.party[0]
 b.erase("stages");result=s.action("move","Object Shift")
 ck(result.ok and result.get("stage_feedback","").is_empty() and s.encounter_stages().player.is_empty(),"prior active battle remains legacy")
 s=fixture("AWE-061",9,["Object Shift","Property Discharge","Strike"],"AWE-061");b=s.g.battle;p=s.g.party[0];e=b.enemy
 e.moves=["Object Shift"];e.pp={}
 result=s.action("move","Guard")
 ck(result.ok and result.get("enemy_stage_feedback","")=="DEFENSE +1" and result.get("enemy_stage_target","")=="enemy","same stage effect for enemy action")
 ck(int(s.encounter_stages().enemy.def)==1,"enemy defense stage belongs to enemy")
 var a=R.damage(s.data,p,e,s.data.moves.Strike,b.field,false,b).amount
 var pure=R.damage(s.data,p,e,s.data.moves.Strike,b.field,false,{}).amount
 ck(a<pure,"raised defense changes damage exactly through shared rule")
 s=fixture("AWE-046",8,["Terminal Dissolution","Corrosion"]);b=s.g.battle;e=b.enemy
 b.stages[R.stage_key(e)]={"def":2,"atk":-1}
 result=s.action("move","Terminal Dissolution")
 ck(result.ok and result.get("stage_feedback","")=="FORTIFICATION CLEARED" and int(R.stage_record(b,e).get("atk",0))==-1 and int(R.stage_record(b,e).get("def",0))==0,"actual wardbreaker clears positive boosts only")
 s=fixture("AWE-007",8,["Higher Projection","Fold"]);b=s.g.battle;e=b.enemy;p=s.g.party[0]
 b.stages[R.stage_key(e)]={"def":2}
 var unboosted=R.damage(s.data,p,e,s.data.moves["Impossible Angle"],b.field,false,{}).amount
 var ignored=R.damage(s.data,p,e,s.data.moves["Impossible Angle"],b.field,false,b).amount
 ck(unboosted==ignored,"Impossible Angle ignores target defense-stage change")
 s=fixture("AWE-010",8,["Recomposition","Ink Lash"]);b=s.g.battle;p=s.g.party[0]
 b.stages[R.stage_key(p)]={"def":-2,"res":1}
 result=s.action("move","Recomposition")
 ck(result.ok and result.get("stage_feedback","")=="NEGATIVE STAGES INVERTED" and int(R.stage_record(b,p).def)==2 and int(R.stage_record(b,p).res)==1,"actual Recomposition inversion")
 s=fixture("AWE-057",14,["Ontic Exception"]);b=s.g.battle;e=b.enemy;p=s.g.party[0]
 e.hp=100;e.maxHp=100;b.stages[R.stage_key(e)]={"def":1,"res":-1}
 result=s.action("move","Ontic Exception")
 ck(result.ok and result.get("stage_feedback","")=="STAT STAGES REVERSED" and int(R.stage_record(b,e).def)==-1 and int(R.stage_record(b,e).res)==1,"actual Ontic Exception reverses target stages")
 s=fixture("AWE-125",8,["Quiet Ruin","Strike"]);b=s.g.battle;e=b.enemy
 e.hp=100;e.maxHp=100
 result=s.action("move","Quiet Ruin")
 ck(result.ok and result.get("stage_feedback","")=="DEFENSE −1" and int(R.stage_record(b,e).def)==-1,"actual Quiet Ruin lowers target defense")
 print("STAT STAGES 083 ",passed," passed ",failed," failed")
 quit(1 if failed else 0)
