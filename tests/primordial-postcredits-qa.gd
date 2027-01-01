extends SceneTree
const State=preload("res://scripts/State.gd")
const Interference=preload("res://scripts/Interference.gd")
var checks=0;var failures=0
func ck(ok:bool,why:String):
 checks+=1
 if ok:print("PASS ",why)
 else:failures+=1;push_error(why)
func _initialize():call_deferred("run")
func run():
 var s=State.new();ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"actual Episode Zero complete save")
 ck(s.g.map=="operations" and s.next_chapter_available("ordinary"),"continuation through original credits admission")
 var event=s.interference_postcredits("user://152-postcredits.json")
 ck(event.get("id","")=="INT-10","native crisis event committed")
 var pages=Interference.pages(s,event)
 var glimpse=pages.filter(func(p):return p.get("crisis_sequence","")=="primordial_hint")
 ck(glimpse.size()==1,"mandatory post-credit witness contains a single optical trace")
 if glimpse.size()!=1:quit(1);return
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.state=s;m.start_case();m.reduced_scene_motion=true
 var before=s.g.duplicate(true)
 m.show_crisis_page(glimpse[0]);await process_frame
 var c=m.layer.find_child("CosmologicalCrisisSequence",true,false)
 ck(c!=null and c.stage=="primordial_hint" and c.finished,"actual reduced-motion crisis becomes fully visible")
 ck(c.primordial_reveal.texture!=null and c.primordial_reveal.texture.get_width()==1280 and c.primordial_reveal.modulate.a==1.0 and c.primordial_film==null,"new painterly independent optical still fully revealed in reduced motion")
 ck(s.g==before,"presentation has no additional durable or registration authority")
 ck(s.interference_acknowledge("INT-10","user://152-postcredits.json"),"original acknowledged case transition survives")
 ck(not s.g.interference.pending.has("INT-10"),"no new gates after viewing")
 print("POST-CREDITS OPTICAL WITNESS ",checks," checks / ",failures," failures")
 quit(int(failures>0))
