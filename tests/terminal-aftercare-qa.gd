extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failed=0
func _initialize():call_deferred("run")
func check(ok:bool,n:String):
 checks+=1
 if ok:print("PASS ",n)
 else:failed+=1;printerr("FAIL ",n)
func run():
 var s=S.new()
 assert(s.load_case("user://scene-witness-protect.json") and s.flag("resolved") and s.flag("boss") and s.g.map=="thirteen")
 var prior=s.g.duplicate(true)
 var q=s.main_assignment()
 print("ACTUAL PROTECT ASSIGNMENT ",q)
 check(int(q.done)>=4 and int(q.done)<int(q.total),"Settled guest rescue preserves completed investigation milestones while aftercare pending")
 check(str(q.description).contains("optional"),"Terminal explanation identifies guest requests as optional")
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.reduced_scene_motion=true;a.start_case();a.set_process(false);await process_frame
 a.show_menu();await process_frame;await process_frame
 var body=a.layer.find_child("CaseObjectiveText",true,false) as Label
 var scroll=a.layer.find_child("CaseObjectiveScroll",true,false) as ScrollContainer
 check(body!=null and scroll!=null and body.text==q.description and not body.clip_text,"Actual terminal objective renders full text in bounded scroll area")
 check(a.layer.find_children("*","Label",true,false).any(func(l):return str(q.done)+"/"+str(q.total)+" MILESTONES" in l.text),"Actual terminal counter follows authoritative assignment")
 check(s.g==prior,"Terminal projection does not change authentic gameplay record")
 for p in a.find_children("*","AudioStreamPlayer",true,false):p.stop()
 a.queue_free();await process_frame
 print("AFTERCARE TERMINAL ",checks-failed," pass / ",failed," fail");quit(1 if failed else 0)
