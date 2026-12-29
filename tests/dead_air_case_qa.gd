extends SceneTree
const State=preload("res://scripts/State.gd")
var n=0
var fail=0
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS "+msg)
 else:fail+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func look(s,id:String)->Dictionary:
 var p=s.map_data().points.filter(func(v):return v.id==id)[0]
 var r=s.route(Vector2i(p.x,p.y))
 ck(not r.is_empty(),"reachable "+id)
 for direction in r.get("steps",[]):ck(s.step(direction.x,direction.y),"actual step")
 return s.interact(id)
func run():
 var filename=OS.get_environment("DEAD_AIR_FIXTURE")
 for choice in ["grounded","sealed"]:
  var s=State.new()
  ck(s.load_case(filename),"actual captured Staticub field save")
  s.set_ecology_enabled(false)
  ck(s.quest_status("deadAir")=="unassigned","prior research not automatic completion")
  ck(s.choose_dead_air(choice).is_empty(),"cannot remotely close")
  ck(look(s,"quest-deadAir").pages.size()==3,"human stakes introduced")
  ck(s.quest_status("deadAir")=="active","actual research alone not enough")
  ck(look(s,"deadair-radio").observation.first,"physical battery evidence")
  ck(s.quest_status("deadAir")=="active","one observation not sufficient")
  ck(s.save_case("user://dead-air-mid.json"),"save at halfway point")
  var restored=State.new();ck(restored.load_case("user://dead-air-mid.json"),"halfway save resumes")
  restored.set_ecology_enabled(false)
  ck(look(restored,"deadair-log").observation.first,"independent shift log evidence")
  ck(restored.quest_status("deadAir")=="ready","actual two marks and physical evidence")
  ck(restored.choose_dead_air(choice).is_empty(),"remote choice rejected")
  ck(look(restored,"quest-deadAir").kind=="deadAirChoice","return conversation offers real choice")
  var cr=restored.g.credits;var anchors=restored.g.anchors.Isolation
  ck(restored.choose_dead_air(choice).pages.size()==2,"authored conclusion")
  ck(restored.g.credits==cr+15 and restored.g.anchors.Isolation==anchors+2,"one reward")
  ck(restored.g.observations.has("deadair-"+choice),"persisted disposition")
  ck(restored.choose_dead_air(choice).is_empty(),"duplicate reward rejected")
  ck(look(restored,"deadair-radio").message.contains("quiet"),"changed physical aftermath")
  ck(restored.save_case("user://dead-air-"+choice+".json"),"save resolution")
  var after=State.new();ck(after.load_case("user://dead-air-"+choice+".json") and after.quest_status("deadAir")=="complete","restored resolution")
  ck(after.g.observations.has("deadair-"+choice),"specific choice persists")
  var bad=after.g.duplicate(true);bad.observations.append("deadair-"+("sealed" if choice=="grounded" else "grounded"))
  var f=FileAccess.open("user://dead-air-bad.json",FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":bad}));f.close()
  ck(not after.load_case("user://dead-air-bad.json"),"contradictory outcomes rejected")
 print("DEAD AIR ",n," checks ",fail," failures")
 quit(1 if fail else 0)
