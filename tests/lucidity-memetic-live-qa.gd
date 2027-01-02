extends SceneTree
var Tool
var n=0
var failures=0
var events=[]
var stage:Control
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:failures+=1;printerr("FAIL ",msg)
func frame():
 await process_frame;await RenderingServer.frame_post_draw
func snap(k):
 await frame();root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+k+".png")
func mouse_at(t,pos,pressed):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=pressed;e.position=t.get_global_transform_with_canvas()*pos;e.global_position=e.position;root.push_input(e,true);await process_frame
func drag(t,a,b):
 await mouse_at(t,a,true)
 for i in range(1,7):
  var e=InputEventMouseMotion.new();e.position=t.get_global_transform_with_canvas()*a.lerp(b,i/6.);e.button_mask=MOUSE_BUTTON_MASK_LEFT;e.global_position=e.position;root.push_input(e,true);await process_frame
 await mouse_at(t,b,false);await frame()
func find_tool(a):
 if not is_instance_valid(a.layer):return null
 for name in ["LiveMemeticIntervention","LiveDeadAirWorkbench"]:
  var t=a.layer.find_child(name,true,false)
  if t!=null:return t
 return null
func record(t,name):
 var pt=t.part_point(name);await mouse_at(t,pt,true);await mouse_at(t,pt,false);await frame()
func settle_dialogue(a):
 for i in range(40):
  if is_instance_valid(a.cast_intro_layer):a.finish_cast_intro();await process_frame;continue
  if not a.modal:break
  a.advance_page();await process_frame
func run():
 if not ProjectSettings.load_resource_pack(OS.get_environment("AWE_LUCIDITY_OVERLAY"),true):quit(1);return
 var State=load("res://scripts/State.gd");var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 while a.puzzle_pipeline_preparing:await process_frame
 for mode in ["approach","woods","studio","archive","chamber","assembly","threshold","interior"]:
  var action="memetic_speak_dark" if mode=="studio" else "memetic_seal_tape" if mode=="archive" else "memetic_isolate_receiver" if mode=="chamber" else "memetic_commit"
  var index=0 if mode in ["archive","chamber"] else 2
  var s=State.new();var file="user://lucidity-%s-%s-%d.json"%[mode,action,index]
  ck(s.load_case(file),mode+" earned campaign fixture")
  a.state=s;a.start_case();a.cancel_cast_intro();a.reduced_scene_motion=true;await frame()
  var row=State.DeadAirChapter.Domain.spec_for_map(s.g.map);var id=row.points[index];var before=s.g.duplicate(true)
  a.interact_world(id);await frame();var t=find_tool(a);ck(t!=null and t.ready_model,mode+" real field interaction opens physical model")
  if t==null:continue
  await snap("live-"+mode+"-before")
  if mode=="woods":
   await record(t,"MA_Compare");await frame();t=find_tool(a)
   ck(t!=null and s.g==before,"wrong Woods order reopens physical board, no save mutation")
   if t==null:continue
   await snap("live-woods-wrong-retry")
   await drag(t,t.part_point("MA_Echo2"),t.drop_point(1));await record(t,"MA_Compare")
  elif mode=="studio":
   ck(t.nodes.has("MA_DarkWitnessLamp"),"actual reused dark lamp is present")
   await drag(t,t.part_point("MA_Phrase0"),t.drop_point());await frame();t=find_tool(a)
   ck(t!=null and s.g==before,"prediction repeats, physical microphone retries without mutation")
   if t==null:continue
   await snap("live-studio-wrong-retry")
   await drag(t,t.part_point("MA_Phrase1"),t.drop_point())
  elif mode=="archive":await drag(t,t.part_point("MA_Reel"),t.drop_point())
  elif mode=="chamber":await drag(t,t.part_point("MA_Plug"),t.drop_point())
  elif mode=="approach":
   await drag(t,t.part_point("MA_Overlay"),t.overlay_point());await drag(t,t.part_point("MA_Pin"),t.drop_point(0));await record(t,"MA_Record")
  elif mode=="assembly":await drag(t,t.part_point("MA_Fader"),t.fader_point(0));await record(t,"MA_Record")
  elif mode=="threshold":await drag(t,t.part_point("MA_Probe"),t.drop_point(1));await record(t,"MA_Record")
  elif mode=="interior":await drag(t,t.part_point("MA_Pin"),t.drop_point(1));await record(t,"MA_Record")
  await frame();await frame()
  var receipt=row.receipts[2] if action=="memetic_commit" else State.DeadAirChapter.Domain.trial_receipt(row,index,action)
  ck(s.g.observations.has(receipt),mode+" actual field UI saved native receipt "+str(receipt))
  var reload=State.new();ck(reload.load_case() and reload.g.observations.has(receipt),mode+" ordinary reload retains new evidence")
  await snap("live-"+mode+"-after");await settle_dialogue(a);a.close_panel();await process_frame
 print("LUCIDITY FIELD RENDER ",n," checks ",failures," failures");quit(int(failures>0))
