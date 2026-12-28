extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func lab(id:String)->State:
 var s=State.new();s.visit("lab");s.g.x={"AWE-001":5,"AWE-004":10,"AWE-007":15}[id];s.g.y=5;return s
func run():
 var first=lab("AWE-004")
 ck(first.has_method("begin_starter_experiment"),"canonical interactive experiment")
 if not first.has_method("begin_starter_experiment"):quit(1);return
 ck(not first.meet_starter("AWE-004","trace").ok,"one button cannot fake a completed gesture")
 for row in [["AWE-001","echo",["tap_right","tap_left","tap_right"]],["AWE-004","trace",["node_0","node_1","node_2","node_3","node_4"]],["AWE-007","reflect",["rotate_right","rotate_right","align"]],["AWE-007","angle",["step_right","step_right","inspect"]]]:
  var s=lab(row[0]);var starting=s.g.duplicate(true)
  ck(s.begin_starter_experiment(row[0],row[1]).ok,"start "+row[1])
  ck(s.g==starting,"starting does not fabricate observation")
  ck(not s.meet_starter(row[0],row[1]).ok,"incomplete experiment cannot commit")
  if row[1] in ["echo","trace"]:
   var bad="tap_left" if row[1]=="echo" else "node_3"
   var wrong=s.starter_experiment_input(bad)
   ck(wrong.ok and not wrong.complete and s.g==starting,"incorrect gesture recoverable without rewards")
  else:
   var wrong=s.starter_experiment_input(row[2][-1])
   ck(wrong.ok and not wrong.complete and s.g==starting,"incorrect angle cannot establish contact")
  for action in row[2]:
   var r=s.starter_experiment_input(action)
   ck(r.ok,"physical input "+action)
  ck(s.g.observations.has(State.StarterContact.record_id(row[0],row[1])) and s.g.party.is_empty() and s.g.research[row[0]].level==1,"successful manipulation earns exactly one observation")
  ck(not s.begin_starter_experiment(row[0],row[1]).ok,"cannot farm observation")
  ck(s.choose(row[0]),"binding remains voluntary")
  var path="user://starter-experiment-"+row[1]+".json"
  ck(s.save_case(path),"save manipulation")
  var t=State.new();ck(t.load_case(path) and t.g.party[0].id==row[0] and t.g.observations==s.g.observations,"restore same choice and voluntary relation")
 for row in [["AWE-001","listen"],["AWE-004","wait"]]:
  var s=lab(row[0]);ck(s.begin_starter_experiment(row[0],row[1]).ok,"start stillness")
  ck(not s.starter_experiment_input("finish").ok,"cannot skip temporal observation")
  ck(not s.starter_experiment_tick(.1).complete,"stillness does not immediately complete")
  for i in range(35):
   if s.starter_trial.is_empty():break
   s.starter_experiment_tick(.1)
  ck(s.g.observations.has(State.StarterContact.record_id(row[0],row[1])),"actual waiting completes without precision timing")
 var s=lab("AWE-004");s.begin_starter_experiment("AWE-004","trace");s.starter_experiment_input("node_0");s.cancel_starter_experiment()
 ck(not s.starter_experiment_input("node_1").ok and not s.g.research.has("AWE-004"),"cancelling clears partial progress")
 s.begin_starter_experiment("AWE-004","trace");s.visit("road")
 ck(not s.starter_experiment_input("node_0").ok,"leaving chamber invalidates pending manipulation")
 s=lab("AWE-004");s.begin_starter_experiment("AWE-004","trace");s.new_case();ck(s.starter_trial.is_empty(),"new investigation clears transient experiment")
 quit(1 if failures else 0)
