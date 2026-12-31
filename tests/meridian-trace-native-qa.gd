extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 ck(s.load_case("user://vox-old-dead-air.json") and s.g.liminalChapter.astral_return,"earned prior return state")
 var original=s.g.duplicate(true)
 var pages=s.vestigia_return_pages()
 var admitted=pages.filter(func(p):return p.get("meridian_trace",false))
 ck(admitted.size()==1 and admitted[0].role=="rao" and admitted[0].text.contains("aren't connected"),"actual narrative authorizes independent trace only once")
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.start_case();await process_frame
 a.reduced_scene_motion=false
 a.show_pages(admitted,a.close_panel);await process_frame
 var trace=a.layer.get_node_or_null("MeridianIndependentTrace")
 ck(trace!=null and trace.texture is AtlasTexture,"actual native authored dialogue uses donor-derived plate")
 if trace!=null:
  ck(trace.texture.atlas.get_size()==Vector2(1536,1098),"36 frames in native 6x6 atlas")
  await create_timer(.8).timeout
  ck(int(trace.get_meta("trace_frame",0))>0 and int(trace.get_meta("trace_frame",36))<35,"actual comparison evolves during dialogue")
  a.close_panel();await process_frame
  ck(not is_instance_valid(trace),"closing the dialogue frees the finite overlay")
 a.reduced_scene_motion=true
 a.show_pages(admitted,a.close_panel);await process_frame
 trace=a.layer.get_node_or_null("MeridianIndependentTrace")
 ck(trace!=null and int(trace.get_meta("trace_frame",0))==35,"reduced motion displays settled pair immediately")
 ck(s.g==original,"presentation has no gameplay mutation")
 a.close_panel();await process_frame
 var unrelated=pages.filter(func(p):return p.role=="rao" and not p.get("meridian_trace",false))[0]
 a.show_pages([unrelated],a.close_panel);await process_frame
 ck(a.layer.get_node_or_null("MeridianIndependentTrace")==null,"unrelated remote page not cluttered")
 a.close_panel();await process_frame;a.queue_free();await process_frame
 print("MERIDIAN TRACE ",checks," checks / ",fails," failures")
 quit(int(fails>0))
