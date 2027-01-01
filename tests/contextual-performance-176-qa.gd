extends SceneTree
var checks=0
var fails=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func pause(sec:float):await create_timer(sec).timeout
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  if s.nearby(id):return true
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,to:String)->bool:
 if s.g.map==to:return true
 for d in s.map_data().doors:
  if d.to!=to:continue
  var r=s.route(Vector2i(d.x,d.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==to
 return false
func snap(name:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("QA_OUT")+"/"+name+".png")
func find_button(n:Node,t:String)->Button:
 if n is Button and n.text==t:return n
 for c in n.get_children():
  var result=find_button(c,t)
  if result!=null:return result
 return null
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await pause(.3)
 var s=main.state
 for route in ["preserve","quiet"]:
  ck(s.load_case("user://173-warning-"+route+".json"),"earned "+route+" case")
  s.set_ecology_enabled(false)
  ck(go(s,"deploy"),"walk actual path to Mercer")
  main.start_case();await pause(.3)
  main.interact_world("deploy");await pause(.25)
  ck(main.layer.name=="PersonhoodTopics","optional topic list at actual Mercer interaction")
  var button=find_button(main.layer,"THE UPPER WARNING" if route=="preserve" else "THE LOWER CROSSING")
  ck(button!=null,"correct outcome button visible, not fabricated")
  if button==null:quit(1);return
  button.pressed.emit();await pause(.3)
  # First cast introduction may precede the first page in old saves. Resume the existing intro.
  for i in range(10):
   if main.layer.has_node("ConversationPortrait"):break
   main.advance_conversation();await pause(.2)
  ck(main.layer.has_node("ConversationPortrait"),"Mercer rendered with existing portrait")
  await snap("mercer-"+route)
  main.close_panel();await pause(.15)
  ck(door(s,"lab"),"walk real Operations to lab doorway")
  ck(go(s,"training"),"walk to Vale")
  main.start_case();await pause(.3)
  main.interact_world("training");await pause(.3)
  ck(main.layer.name=="PersonhoodTopics","Vale's actual contact offers optional conversation")
  button=find_button(main.layer,"TOMORROW IS CONDITIONAL")
  ck(button!=null,"conditional warning topic appears")
  if button==null:quit(1);return
  button.pressed.emit();await pause(.3)
  for i in range(10):
   if main.layer.has_node("ConversationPortrait"):break
   main.advance_conversation();await pause(.2)
  var face=main.layer.get_node_or_null("ConversationPortrait") as TextureRect
  ck(face!=null and face.texture!=null,"rendered Vale portrait")
  if face!=null and face.texture!=null:ck(face.texture.resource_path.ends_with("vale-delight.webp"),"authored excited VITALITY portrait selected")
  await snap("vale-"+route)
  # Actual completion via dialogue continuation; old save migrated without touching progress.
  for i in range(24):
   if main.layer.name=="PersonhoodTopics":break
   main.advance_conversation();await pause(.08)
  ck(s.g.personhood.seen.has("later_vale_warning"),"actual sequence completion committed once")
  ck(find_button(main.layer,"TOMORROW IS CONDITIONAL")==null,"finished topic removed from menu")
  main.close_panel()
 print("CONTEXTUAL PERFORMANCE ",checks-fails,"/",checks);quit(int(fails>0))
