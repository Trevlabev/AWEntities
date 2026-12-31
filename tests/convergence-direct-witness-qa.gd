extends SceneTree
const D=preload("res://scripts/DirectExposure.gd")
var passed=0
var failed=0
func ck(ok:bool,why:String):
 if ok:passed+=1;print("PASS ",why)
 else:failed+=1;push_error(why)
func _initialize():call_deferred("run")
func run():
 for item in [
  ["office:wild62","inscribe:cadence","inscribe:voice",["ground","anchor","attune","seal"]],
  ["astral_gallery:gallery-wild24","inscribe:origin","inscribe:appearance",["ground","anchor","attune","seal"]]]:
  var site:String=item[0]
  var active={"site":site,"actions":D.new_actions(site)}
  var initial=D.replay(active)
  ck(not initial.is_empty() and initial.get("mode","")=="relation:v4","native witness route admitted "+site)
  if initial.is_empty():continue
  active.actions.append(item[1]);var uninformed=D.replay(active)
  ck(not uninformed.is_empty() and uninformed.get("step",-1)==0,"unobserved guess does not establish a fact "+site)
  active.actions.append("observe");var observed=D.replay(active)
  ck(not observed.is_empty() and observed.get("evidence",false) and observed.step==0,"observation costs exposure but not free progress "+site)
  active.actions.append(item[2]);var wrong=D.replay(active)
  ck(not wrong.is_empty() and wrong.step==0,"wrong interpretation remains unresolved "+site)
  active={"site":site,"actions":D.new_actions(site)}
  active.actions.append("observe");active.actions.append(item[1])
  var fact=D.replay(active)
  ck(not fact.is_empty() and fact.get("relations",[]).has("inscribe"),"evidence-supported choice establishes independent fact "+site)
  if fact.is_empty():continue
  for action in item[3]:active.actions.append(action)
  var complete=D.replay(active)
  ck(not complete.is_empty() and complete.status=="bound" and complete.step==5,"valid independent evidence and seal complete "+site)
  var replay=D.replay(active)
  ck(replay==complete,"receipt deterministically replays "+site)
 var old={"site":"motel:wild61","actions":["relation:v2","ground","attune","anchor","seal"]}
 ck(D.replay(old).get("status")=="bound","existing Ringring receipt preserved")
 var hinge={"site":"astral_archive:wild101","actions":["relation:v3","observe","inscribe:archive","ground","attune","anchor","seal"]}
 ck(D.replay(hinge).get("status")=="bound","existing Hingelet receipt preserved")
 print("DIRECT WITNESS ",passed," passed / ",failed," failures")
 quit(1 if failed else 0)
