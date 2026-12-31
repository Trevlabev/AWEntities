extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func setup(starter:String,mode:String)->State:
 var s=State.new();s.choose(starter);s.set_difficulty(mode);s.visit("lab");s.g.x=10;s.g.y=8
 var lesson=s.interact("training");ck(lesson.kind=="battle" and lesson.pages.size()==3 and lesson.pages[0].role=="vale" and s.g.battle.enemy.id==s.g.valePartner,"actual Vale lesson against assigned partner, with pre-battle dialogue")
 return s
func run():
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  for mode in ["Narrative","Standard","Operational","Critical"]:
   var s=setup(starter,mode)
   ck(s.training_details().stage==0 and not s.training_details().ready,"actual lesson starts uncompleted")
   ck(not s.action("calibrate","complete").get("ok",false),"unearned completion rejected")
   var health=s.g.battle.enemy.hp;var xp=s.g.party[0].xp;var credits=s.g.credits
   s.action("move","Observe")
   ck(s.training_details().stage==1 and s.g.battle.observed,"Observe really reads entity")
   var path="user://practice-"+starter+"-"+mode+".json";ck(s.save_case(path),"mid-lesson save")
   var restored=State.new();ck(restored.load_case(path) and restored.training_details().stage==1,"ordered practice restores")
   s=restored;s.action("move","Reconcile")
   ck(s.training_details().stage==2 and s.g.battle.synced,"Reconcile actually aligns")
   s.action("move","Guard")
   ck(s.training_details().ready and s.g.battle.enemy.hp==health and s.g.battle.guard,"Guard opens nonviolent ending")
   var r=s.action("calibrate","complete")
   ck(r.get("training_calibrated",false) and s.g.battle==null and s.flag("training") and s.flag("trainingCalibrated"),"actual lesson unlocks next evaluation without harming Vale’s partner")
   ck(s.g.party.size()==1 and not s.g.research[s.g.valePartner].bound and s.g.credits==credits+10 and s.g.party[0].xp>=xp,"same award, no unearned bind")
   ck(not s.action("calibrate","complete").get("ok",false),"no duplicate completion")
 var q=setup("AWE-004","Standard");q.action("move","Guard");ck(q.training_details().stage==0,"out-of-order procedure isn't counted")
 q.action("move","Observe");q.action("move","Reconcile")
 var bad=q.g.duplicate(true);bad.battle.calibration_step=3;bad.battle.guard=false
 ck(not q.stage_portable_record(JSON.stringify({"native_version":1,"case":bad}).to_utf8_buffer()).ok,"forged stage without guard rejected")
 q.g.battle=null;q.begin_battle("AWE-010","training","Harmonic Chamber",true)
 ck(q.training_details().is_empty() and not q.action("calibrate","complete").get("ok",false),"legacy/direct battle keeps old contract")
 print("CALIBRATION FAILURES ",failures);quit(1 if failures else 0)
