extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(v:bool,m:String):
 if v:print("PASS "+m)
 else:fails+=1;push_error("FAIL "+m)
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 ck(s.has_method("meet_starter"),"starter encounter is a canonical procedure")
 if not s.has_method("meet_starter"):quit(1);return
 for row in [["AWE-001",5,"listen"],["AWE-004",10,"wait"],["AWE-007",15,"reflect"]]:
  var a=State.new();ck(not a.meet_starter(row[0],row[2]).get("ok",false),"cannot remotely meet a starter")
  a.visit("lab");a.g.x=row[1];a.g.y=5
  var r=a.begin_starter_experiment(row[0],row[2])
  if row[2] in ["listen","wait"]:
   for i in range(30):
    r=a.starter_experiment_tick(.1)
    if r.complete:break
  else:
   for v in ["rotate_right","rotate_right","align"]:r=a.starter_experiment_input(v)
  ck(r.ok and not r.message.is_empty(),"distinct response from "+row[0])
  ck(a.g.party.is_empty() and a.g.research[row[0]].level==1,"observing does not bind or earn currency")
  ck(not a.meet_starter(row[0],row[2]).ok,"same observation cannot farm research")
  ck(a.choose(row[0]) and a.g.party[0].id==row[0],"binding remains a separate voluntary act")
  ck(a.save_case("user://m1-starter-"+row[0]+".json"),"save actual meeting")
  var b=State.new();ck(b.load_case("user://m1-starter-"+row[0]+".json") and b.g.observations==a.g.observations,"reopen retains first encounter and bond")
 quit(1 if fails else 0)
