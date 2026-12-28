extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 for id in ["AWE-001","AWE-004","AWE-007"]:
  var s=State.new();s.choose(id);s.g.flags.deployed=true;s.visit("road");s.g.x=3;s.g.y=7
  check(s.receiver_trace_details().is_empty(),"trace unavailable before invitation")
  s.interact("rhea-field")
  check(not s.receiver_trace_details().is_empty() and not s.receiver_trace_details().can_act,"invitation reveals localized investigation, not remote action")
  s.g.x=26;s.g.y=6
  check(s.receiver_trace_details().can_act and s.advance_receiver_trace().ok,"partner reads the receiver")
  check(not s.advance_receiver_trace().get("ok",false),"cannot repeat or remotely resolve")
  var path="user://receiver-"+id+".json"
  check(s.save_case(path),"partial trace saved")
  var loaded=State.new();check(loaded.load_case(path) and loaded.receiver_trace_details().stage==1,"partial trace restored")
  s=loaded
  for at in [Vector2i(28,7),Vector2i(29,8)]:
   var route=s.route(at)
   check(not route.is_empty(),"actual path to next trace mark")
   for delta in route.steps:check(s.step(delta.x,delta.y),"committed movement")
   check(s.position()==at and s.receiver_trace_details().can_act,"partner at correct physical mark")
   check(s.advance_receiver_trace().get("ok",false),"partner reconstructs next trace")
  check(s.receiver_trace_details().stage==3 and s.g.observations.has("receiver-trace-found") and not s.g.rheaCase.found,"trace complete does not fabricate possession")
  check(not s.advance_receiver_trace().get("ok",false),"no duplicate reward")
  var r=s.interact("rhea-form");check(r.message.contains("E. Ward") and s.g.rheaCase.found,"physically retrieve original")
  s.g.x=3;s.g.y=7;r=s.interact("rhea-field");check(r.kind=="rheaCaseChoice" and r.message.contains("trace"),"Rhea reacts to exact partner discovery")
  r=s.resolve_rhea_case("private");check(r.pages.size()==3 and s.g.rheaCase.choice=="private","new narrative response plus consent")
  check(s.save_case(path),"completed trace saved")
  var final=State.new();check(final.load_case(path) and final.g.observations.has("receiver-trace-found"),"completed trace restored")
  final.g.observations.erase("receiver-trace-start");var bad=FileAccess.open("user://receiver-invalid.json",FileAccess.WRITE);bad.store_string(JSON.stringify({"native_version":1,"case":final.g}));bad.close();check(not State.new().load_case("user://receiver-invalid.json"),"invalid sequence rejected")
 print("RECEIVER TRACE FAILURES ",failures);quit(1 if failures else 0)
