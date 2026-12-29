extends SceneTree
const State=preload("res://scripts/State.gd")
var checks:=0
var failures:=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func button(root_node:Node,txt:String)->Button:
 for b in root_node.find_children("*","Button",true,false):
  if b.text==txt:return b
 return null
func _initialize():call_deferred("run")
func run():
 var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g);await process_frame
 g.start_case()
 ck(g.state.load_case(OS.get_environment("FIXTURE")),"load earned pre-exit save")
 g.reduced_scene_motion=true;g.load_map();g.refresh_hud();await process_frame
 ck(g.action_button.text.contains("RETURN / REAL EXIT LIGHT"),"actual contextual button identifies the real exit")
 var base=g.state.g.duplicate(true)
 g.use_near();await process_frame
 var proceed=button(g.layer,"LET JUNE GO FIRST");ck(proceed!=null,"real exit choice available")
 if proceed==null:quit(1);return
 proceed.pressed.emit();await process_frame
 ck(g.state.g==base,"pre-exit optional scene does not mutate case")
 var skip=g.layer.get_node_or_null("SkipHumanityScene")
 ck(skip is Button,"actual optional scene skip button")
 if skip==null:quit(1);return
 skip.pressed.emit();await process_frame
 ck(g.state.g.map=="operations" and g.state.g.returnSpine.dark_exit,"skip executes already chosen canonical exit")
 var restored=State.new();ck(restored.load_case("user://native-case-v1.json") and restored.g.map=="operations" and restored.g.returnSpine.dark_exit,"actual saved exit reload")
 await create_timer(1).timeout
 var next=button(g.layer,"CONTINUE")
 if next!=null:next.pressed.emit();await process_frame
 ck(g.layer.find_children("SkipHumanityScene","Button",true,false).is_empty(),"original committed transition pages not skippable")
 print("FINAL EXIT UI ",checks," checks, ",failures," failures")
 g.queue_free();await process_frame;quit(1 if failures else 0)
