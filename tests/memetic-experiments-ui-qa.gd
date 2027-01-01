extends SceneTree
const State=preload("res://scripts/State.gd")
const Domain=preload("res://scripts/MemeticDomain.gd")
var failures=0
var checks=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func reach(s:State,id:String)->bool:
 for p in s.field_points():
  if p.id==id:
   var route=s.route(Vector2i(p.x,p.y))
   for d in route.steps:
    if not s.step(d.x,d.y):return false
   return s.nearby(id)
 return false
func drag(n:Control,a:Vector2,b:Vector2):
 var t=n.get_global_transform_with_canvas()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=t*a;root.push_input(e,true);await process_frame
 var mm=InputEventMouseMotion.new();mm.button_mask=MOUSE_BUTTON_MASK_LEFT;mm.position=t*b;root.push_input(mm,true);await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=t*b;root.push_input(e,true);await process_frame
func choose(app,id:String,action:String):
 ck(reach(app.state,id),"actual world reach "+id)
 app.load_map();await process_frame
 app.interact_world(id);await process_frame
 var workbench=app.layer.get_node_or_null("LiveDeadAirWorkbench")
 if action in ["memetic_repeat_prediction","memetic_speak_dark","memetic_seal_tape","memetic_isolate_receiver"] or (action in ["memetic_commit","memetic_verify_transcript"] and workbench!=null):
  ck(workbench!=null,"actual physical workbench "+action)
  if workbench==null:return
  match action:
   "memetic_repeat_prediction":await drag(workbench,workbench.part_point("MA_Phrase0"),workbench.drop_point())
   "memetic_speak_dark":await drag(workbench,workbench.part_point("MA_Phrase1"),workbench.drop_point())
   "memetic_seal_tape":await drag(workbench,workbench.part_point("MA_Reel"),workbench.drop_point())
   "memetic_isolate_receiver":await drag(workbench,workbench.part_point("MA_Plug"),workbench.drop_point())
   "memetic_verify_transcript":
    ck(workbench.phase=="verify","independent original and changed transcript physical witness")
    await drag(workbench,workbench.part_point("MA_Record"),workbench.part_point("MA_Record"))
   "memetic_commit":
    if workbench.kind!="woods":
     ck(workbench.phase=="attest","final independent physical attestation")
     await drag(workbench,workbench.part_point("MA_Record"),workbench.part_point("MA_Record"))
     await process_frame;await process_frame;return
    var before=app.state.g.duplicate(true)
    await drag(workbench,workbench.drop_point(1),workbench.drop_point(2))
    ck(workbench.order==[0,1,2] and app.state.g==before,"actual visual echo reorder previews without lasting commitment")
    await drag(workbench,workbench.part_point("MA_Compare"),workbench.part_point("MA_Compare"))
  await process_frame;await process_frame;return
 var b=app.layer.get_node_or_null("Chapter2Action_"+action)
 ck(b!=null,"actual attestation "+action)
 if action=="memetic_verify_transcript":ck(app.layer.get_node_or_null("IndependentTranscript")!=null,"actual independent record displayed as separate document")
 if b!=null:b.pressed.emit();await process_frame;await process_frame
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://memetic-woods-before.json"),"earned grove fixture")
 app.reduced_scene_motion=true;app.start_case();await process_frame
 var grove=Domain.spec_for_map(app.state.g.map)
 await choose(app,grove.points[2],"memetic_commit")
 ck(Domain.completed(app.state.g,grove),"actual waveform comparison settles grove")
 app.close_panel()
 for sample in [["studio",[[2,"memetic_speak_dark"],[1,"memetic_verify_transcript"]]],["archive",[[0,"memetic_seal_tape"],[1,"memetic_seal_tape"]]],["chamber",[[1,"memetic_isolate_receiver"],[0,"memetic_isolate_receiver"]]]]:
  ck(app.state.load_case("user://memetic-"+sample[0]+"-before.json"),"actual prior native record "+sample[0])
  app.reduced_scene_motion=true;app.start_case();await process_frame
  var row=Domain.spec_for_map(app.state.g.map)
  if row.is_empty():quit(1);return
  ck(reach(app.state,row.points[2]),"reach test")
  app.interact_world(row.points[2]);await process_frame
  ck(app.layer.get_node_or_null("Chapter2Action_memetic_commit")==null,"premature shortcut not rendered")
  app.close_panel()
  if sample[0]=="studio":
   var mic=app.world.get_node_or_null("Objects/Point_chapter2-voice-studio-test")
   ck(mic!=null and mic.texture is AtlasTexture and mic.texture.get_width()==280,"actual map removes stray adjacent sheet fragment")
   ck(app.texture("vox-microphone").get_width()==280,"inspection uses same intact microphone")
   var before=app.state.g.duplicate(true)
   await choose(app,row.points[2],"memetic_repeat_prediction")
   ck(app.state.g.observations==before.observations,"matching predicted phrase gives no independent proof")
   app.close_panel()
  for pair in sample[1]:
   await choose(app,row.points[pair[0]],pair[1])
   var marks=Domain.trial_keys(row).filter(func(k):return app.state.g.observations.has(k))
   ck(marks.size()==sample[1].find(pair)+1,"actual click changes authoritative trial record")
   app.close_panel()
  await choose(app,row.points[2],"memetic_commit")
  ck(Domain.completed(app.state.g,row),"actual UI commits only after operations")
  app.close_panel()
 print("MEMETIC EXPERIMENT UI ",checks-failures,"/",checks);quit(int(failures>0))
