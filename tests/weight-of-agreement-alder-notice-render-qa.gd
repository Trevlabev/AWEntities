extends SceneTree
const S=preload("res://scripts/State.gd")
const F=preload("res://scripts/MeridianEscalationField.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func snap(k):
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+k+".png")
func app(s,reduced=false):
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.reduced_scene_motion=reduced;a.start_case();a.cancel_cast_intro();await process_frame
 return a
func go(s,id):
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func mouse(p,pressed):
 var e=InputEventMouseButton.new();e.position=p;e.global_position=p;e.button_index=MOUSE_BUTTON_LEFT;e.pressed=pressed;return e
func drag(tool,key,dst):
 var a=tool.part_point(key);var b=tool.drop_point(dst,key)
 tool._gui_input(mouse(a,true))
 var m=InputEventMouseMotion.new();m.position=b;m.global_position=b;m.relative=b-a;m.button_mask=MOUSE_BUTTON_MASK_LEFT
 tool._gui_input(m);tool._gui_input(mouse(b,false))
 await process_frame
func run():
 var s=S.new();ck(s.load_case("user://alder-before-notice.json"),"actual original Alder comparison fixture")
 var a=await app(s);var mail=F.mailbox(a.world)
 ck(mail!=null and mail.texture.resource_path.ends_with("alder-address-mailbox.png"),"existing physical mailbox before trial")
 if mail==null:quit(2);return
 var prev=mail.texture;var pos=mail.position;var scale=mail.scale;var zoom=a.camera.zoom
 await snap("01-before")
 a.interact_world("alder-theo");await process_frame
 var tool=a.layer.get_node_or_null("LiveFieldEvidence")
 ck(tool!=null and tool.ready_model,"actual physical Theo evidence instrument")
 if tool==null or not tool.ready_model:quit(2);return
 await snap("01b-physical-evidence")
 await drag(tool,"FA_Card1",0);await drag(tool,"FA_Card0",1);await drag(tool,"FA_Card2",2)
 ck(tool.ready() and not s.g.observations.has(F.NOTICE),"actual 3D card placement nonmutating before record")
 var contact=tool.part_point("FA_Record");tool._gui_input(mouse(contact,true));tool._gui_input(mouse(contact,false))
 var close_seen=false;var deadline=Time.get_ticks_msec()+12000
 while Time.get_ticks_msec()<deadline:
  await process_frame
  if a.camera.zoom.x>zoom.x*2.2 and mail.get_meta("county_notice_state","")=="posted" and not close_seen:
   close_seen=true;await snap("02-posted-notice-close")
  if close_seen and not a.busy:break
 ck(close_seen and s.g.observations.has(F.NOTICE),"actual held notice and camera observation")
 ck(mail.texture!=prev and mail.position==pos and mail.scale==scale and a.camera.zoom==zoom,"actual mailbox same footprint, notice applied and camera restored")
 ck(not s.g.observations.has(F.WITHDRAWN),"no premature restoration")
 a.queue_free();await process_frame;await process_frame
 var restored=S.new();ck(restored.load_case() and restored.g.observations.has(F.NOTICE),"native default case persisted hold")
 ck(go(restored,"alder-current-address"),"ordinary mailbox reached after compare")
 a=await app(restored,true);mail=F.mailbox(a.world)
 ck(mail.get_meta("county_notice_state","")=="posted","reloaded notice is still physically present")
 a.interact_world("alder-current-address");await process_frame
 var review=a.layer.find_child("AlderAction_county_notice_review",true,false)
 ck(review!=null and not review.disabled,"actual optional mailbox review option")
 var actual_art=false
 for node in a.layer.find_children("*","TextureRect",true,false):
  if node.texture==F.notice_texture():actual_art=true
 ck(actual_art,"review text uses the actual posted-notice art")
 await snap("03-mailbox-review")
 review.pressed.emit();await process_frame
 ck(a.layer.name=="InstitutionalRecord" or a.layer.name.begins_with("Institutional"),"actual mailbox review opens original institutional document")
 await snap("03b-original-notice-document")
 a.close_panel();a.show_institutional_archive("Meridian");await process_frame;await snap("04-archive")
 a.queue_free();await process_frame;await process_frame
 var final=S.new();ck(final.load_case("user://alder-closed-notice.json") and final.g.observations.has(F.WITHDRAWN),"genuinely earned completed case")
 ck(go(final,"alder-current-address"),"real restored mailbox reachable")
 a=await app(final,true);mail=F.mailbox(a.world)
 ck(mail!=null and mail.texture.resource_path.ends_with("alder-address-mailbox.png") and not final.institutional_record(F.NOTICE).is_empty() and not final.institutional_record(F.WITHDRAWN).is_empty(),"physical notice removed, original and withdrawal preserved")
 await snap("05-restored-mailbox")
 a.queue_free();await process_frame
 print("ALDER NOTICE VISUAL ",n," checks ",f," failures")
 quit(0 if f==0 else 1)
