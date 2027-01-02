extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func snap(k:String):
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+k+".png")
func mouse(p:Vector2,pressed:bool):
 var e=InputEventMouseButton.new();e.position=p;e.global_position=p;e.button_index=MOUSE_BUTTON_LEFT;e.pressed=pressed;return e
func drag(tool,dst:int):
 var a=tool.part_point("AR_Head");var b=tool.drop_point(dst)
 tool._gui_input(mouse(a,true))
 var m=InputEventMouseMotion.new();m.position=b;m.global_position=b;m.relative=b-a;m.button_mask=MOUSE_BUTTON_MASK_LEFT
 tool._gui_input(m);tool._gui_input(mouse(b,false))
 await process_frame
func run():
 var s=S.new();ck(s.load_case("user://visitor-before-filing.json"),"actual earned visitor fixture")
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.reduced_scene_motion=true;a.start_case();a.cancel_cast_intro();await process_frame
 var paper=a.world.get_node_or_null("Objects/MeridianVisitorReceipt")
 ck(paper!=null and paper.visible and paper.texture!=null,"physical folio rendered at exchange terminal")
 if paper==null:quit(1);return
 ck(a.field_context_action().point.id=="meridian-visitor-tray","real action context identifies receipt, not exchange")
 await snap("01-receipt-at-exchange")
 a.use_near();await process_frame
 var tool=a.layer.get_node_or_null("LiveArchiveInstrument")
 ck(tool!=null and tool.ready_model,"actual rendered archive reader")
 if tool==null or not tool.ready_model:quit(1);return
 ck(tool.pair_captions==["ACCESS / REFUSED","VISITOR / 11:17"],"custom engraved labels")
 await snap("02-reader")
 await drag(tool,0)
 ck(tool.seen.size()==1 and not tool.can_file() and not s.g.observations.has(S.MERIDIAN_VISITOR_ID),"first physical drag reads original only")
 await snap("03-original-denial")
 # Second physical stop can be reached by direct pointer tap.
 var stop=tool.drop_point(1);tool._gui_input(mouse(stop,true));tool._gui_input(mouse(stop,false));await process_frame
 ck(tool.seen.size()==2 and tool.can_file(),"direct pointer touch to second physical stop")
 await snap("04-unissued-receipt")
 var record=tool.part_point("AR_Record");tool._gui_input(mouse(record,true));tool._gui_input(mouse(record,false));await process_frame
 ck(s.g.observations.has(S.MERIDIAN_VISITOR_ID),"physical record contact commits native case")
 ck(paper.get_meta("visitor_receipt_filed",false),"actual paper settled on desk")
 await snap("05-committed-dialogue")
 a.close_panel();await process_frame
 ck(a.field_context_action().point.id=="interstice-exchange","normal exchange interaction restored after filing")
 a.show_institutional_record(S.MERIDIAN_VISITOR_ID,a.close_panel,"RETURN TO INTERSTICE");await process_frame
 await snap("06-archived-originals")
 a.close_panel();a.queue_free();await process_frame
 var restored=S.new();ck(restored.load_case() and restored.g.observations.has(S.MERIDIAN_VISITOR_ID),"actual default case saved")
 print("MERIDIAN VISITOR RENDER ",n," checks / ",f," failures")
 quit(0 if f==0 else 1)
