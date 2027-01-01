extends SceneTree
var checks=0;var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():
 call_deferred("run")
func run():
 var s=load("res://scripts/State.gd").new();ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"earned Episode Zero after June")
 var event=s.interference_postcredits("user://crisis-painterly-qa.json")
 ck(event.get("id","")=="INT-10","existing canonical crisis admission")
 var pages=load("res://scripts/Interference.gd").pages(s,event)
 var hint=pages.filter(func(p):return p.get("crisis_sequence","")=="primordial_hint")
 ck(hint.size()==1,"single existing unclassified witness")
 if hint.is_empty():quit(1);return
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.start_case();app.reduced_scene_motion=false
 var before=s.g.duplicate(true)
 app.show_crisis_page(hint[0]);await process_frame
 var c=app.layer.find_child("CosmologicalSequence",true,false)
 if c==null:
  for node in app.layer.find_children("*","Control",true,false):
   if node.get_script()!=null and node.get_script().resource_path.ends_with("CrisisSequence.gd"):c=node;break
 ck(c!=null and c.stage=="primordial_hint","actual native crisis presentation")
 if c==null:quit(1);return
 var f=c.primordial_film
 ck(f is VideoStreamPlayer and f.stream.resource_path.ends_with("crisis-reveal.ogv"),"actual runtime Theora video selected")
 await create_timer(.5).timeout
 ck(f.is_playing() and f.volume_db<=-79.9,"actual new silent video plays alongside native director")
 ck(c.primordial_reveal.texture!=null and c.primordial_reveal.texture.get_width()==960,"new painterly reduced-motion fallback loaded")
 ck(s.g==before,"cinematic does not mutate native state")
 c.finish_now();ck(c.finished and not f.is_playing(),"skip cleanly stops new film")
 app.reduced_scene_motion=true;app.show_crisis_page(hint[0]);await process_frame
 c=null
 for node in app.layer.find_children("*","Control",true,false):
  if node.get_script()!=null and node.get_script().resource_path.ends_with("CrisisSequence.gd"):c=node;break
 ck(c!=null and c.finished and c.primordial_film==null,"reduced-motion actual still only")
 ck(s.g==before,"reduced presentation no state mutation")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await create_timer(.7).timeout
 print("PAINTERLY CRISIS NATIVE ",checks-fails,"/",checks);quit(int(fails>0))
