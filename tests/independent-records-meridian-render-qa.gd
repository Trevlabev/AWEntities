extends SceneTree
const State=preload("res://scripts/State.gd")
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func snap(k:String):
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+k+".png")
func point(s,id):
 for p in s.field_points():
  if p.id==id:return p
 return {}
func go(s,id):
 for i in range(120):
  if s.nearby(id):return true
  var p=point(s,id)
  if p.is_empty():return false
  var r=s.route(Vector2i(p.x,p.y))
  if r.get("steps",[]).is_empty():return false
  var d=r.steps[0]
  if not s.step(d.x,d.y):return false
 return false
func place(s,map,x,y):
 s.visit(map);s.g.x=x;s.g.y=y
func make_app(s):
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.reduced_scene_motion=false;app.start_case();app.cancel_cast_intro();await process_frame
 return app
func find_button(a,caption):
 if not is_instance_valid(a.layer):return null
 for b in a.layer.find_children("*","Button",true,false):
  if b.text.begins_with(caption) and not b.disabled:return b
 return null
func mb(p:Vector2,pressed:bool):
 var e=InputEventMouseButton.new();e.position=p;e.global_position=p;e.button_index=MOUSE_BUTTON_LEFT;e.pressed=pressed;return e
func drag_part(tool,dst:int):
 var start=tool.part_point("AR_Head")
 var stop=tool.drop_point(dst)
 tool._gui_input(mb(start,true))
 var m=InputEventMouseMotion.new();m.position=stop;m.global_position=stop;m.relative=stop-start;m.button_mask=MOUSE_BUTTON_MASK_LEFT
 tool._gui_input(m);tool._gui_input(mb(stop,false))
 await process_frame
func click_record(tool):
 var p=tool.part_point("AR_Record");tool._gui_input(mb(p,true));tool._gui_input(mb(p,false))
 await process_frame
func until_case(a):
 for i in range(100):
  if is_instance_valid(a.cast_intro_layer):
   var intro=a.cast_intro_layer.get_node_or_null("ContinueCastIntro")
   if intro:intro.pressed.emit()
   await process_frame;continue
  if not a.modal:return
  if is_instance_valid(a.layer) and a.layer.name in ["AlderCase","DeadAirChapterCase"]:return
  var b=find_button(a,"REVEAL TEXT")
  if b==null:b=find_button(a,"READ MORE")
  if b==null:b=find_button(a,"CONTINUE")
  if b==null:a.advance_page()
  else:b.pressed.emit()
  await process_frame
func run():
 var s=State.new()
 ck(s.load_case("user://188-warning-return-before.json"),"authentic earned warning return checkpoint")
 s.set_ecology_enabled(false)
 var path="user://meridian-visual-setup.json"
 place(s,"alder_town",3,10);ck(go(s,"alder-meridian-case"),"walk to actual Alder instrument")
 ck(s.meridian_case_action("alder-meridian-case","meridian_read",path).get("ok",false),"native optional Alder label")
 place(s,"broadcast_ridge",3,17);ck(go(s,"chapter2-meridian-case"),"walk to actual Ridge instrument")
 ck(s.meridian_case_action("chapter2-meridian-case","meridian_read",path).get("ok",false),"native optional Ridge label")
 var a=await make_app(s)
 ck(a.world.get_node_or_null("FloorDetails/MeridianIndependentTrace")==null,"no invented physical trace before real read")
 a.interact_world("chapter2-meridian-case");await process_frame
 ck(find_button(a,"COMPARE THE CLOCK TRACES")!=null,"native field interaction offers physical clock comparison")
 await snap("01-kit-before")
 var open=find_button(a,"COMPARE THE CLOCK TRACES")
 if open==null:quit(2);return
 open.pressed.emit();await process_frame
 var tool=a.layer.get_node_or_null("LiveMeridianClockReader")
 ck(tool!=null and tool.ready_model and tool.vp!=null and tool.rig!=null,"actual GLB read-only instrument assembled and rendered")
 if tool==null or not tool.ready_model:quit(2);return
 ck(tool.rig.find_child("PairLegend0",true,false)!=null and tool.rig.find_child("PairTime0",true,false)!=null and tool.rig.find_child("AR_Head",true,false)!=null,"two labeled render stops and physical sliding head")
 await snap("02-read-head")
 var before=s.g.duplicate(true)
 await click_record(tool)
 ck(s.g==before and not tool.can_file(),"record contact rejects unexamined sources")
 await drag_part(tool,0)
 ck(tool.seen==[0] and not tool.can_file() and s.g==before,"real pointer drag to AB-04 reads only one source")
 await snap("03-alder-trace")
 var second_stop=tool.drop_point(1)
 tool._gui_input(mb(second_stop,true));tool._gui_input(mb(second_stop,false));await process_frame
 ck(tool.seen.size()==2 and tool.can_file() and s.g==before,"actual physical stop tap to BR-02 admits comparison without durable mutation")
 await snap("04-ridge-trace")
 await click_record(tool)
 var limit=Time.get_ticks_msec()+5000
 while Time.get_ticks_msec()<limit and not s.g.observations.has("meridian-independent-clocks"):await process_frame
 ck(s.g.observations.has("meridian-independent-clocks"),"actual physical record contact commits native comparison")
 await create_timer(.35).timeout
 ck(a.world.get_node_or_null("FloorDetails/MeridianIndependentTrace")!=null,"persistent authored mineral trace in field after commit")
 await snap("05-convergence-after")
 await create_timer(.9).timeout
 await until_case(a);await process_frame
 ck(is_instance_valid(a.layer) and (a.layer.name=="DeadAirChapterCase" or a.layer.name=="AlderCase"),"actual witness sequence returns to custody choice")
 await snap("06-custody-choice")
 var share=find_button(a,"SHARE TECHNICAL COPY")
 ck(share!=null and find_button(a,"KEEP COPY INDEPENDENT")!=null,"actual meaningful two-option custody decision")
 if share==null:quit(2);return
 share.pressed.emit();await process_frame
 ck(s.g.observations.has("meridian-calibration-shared") and not s.g.observations.has("meridian-calibration-held"),"actual shared calibration choice committed")
 await until_case(a)
 a.close_panel();await process_frame
 var kit=a.world.get_node("Objects/Point_chapter2-meridian-case")
 ck(kit.get_meta("meridian_status","")=="CALIBRATION COPY RECEIVED" and kit.get_node_or_null("MeridianCalibrationReceipt")!=null and kit.get_node("MeridianCalibrationReceipt").visible,"native choice changes physical kit and indicator")
 await snap("07-kit-after")
 a.show_institutional_archive("Meridian")
 await process_frame;await snap("08-archive")
 a.close_panel();a.queue_free();await process_frame;await process_frame
 # Load exact player's committed case rather than inventing comparison flags.
 ck(s.save_case("user://meridian-visual-result.json"),"new case saved")
 var restored=State.new();ck(restored.load_case("user://meridian-visual-result.json"),"reopen actual new event and choice")
 place(restored,"operations",11,8)
 if not restored.g.interference.committed.has("INT-13"):
  var event=restored.interference_step("user://meridian-visual-result.json")
  if event.get("id","")=="INT-13":restored.interference_acknowledge("INT-13","user://meridian-visual-result.json")
 ck(restored.g.interference.committed.has("INT-13"),"genuine return incident acknowledged")
 a=await make_app(restored)
 ck(a.world.get_node_or_null("Objects/MeridianComparisonAtReturn")!=null and a.world.get_node_or_null("Objects/MeridianCopyReceiptAtReturn")!=null,"physical return receiver carries actual retained comparison and shared copy receipt")
 await snap("09-return-original")
 a.queue_free();await process_frame
 print("MERIDIAN RENDER ",n," checks ",fail," failures")
 quit(0 if fail==0 else 1)
