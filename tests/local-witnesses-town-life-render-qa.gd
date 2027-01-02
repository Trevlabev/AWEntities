extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func shot(key:String):
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+key+".png")
func point(s,id:String)->Dictionary:
 for p in s.field_points():
  if p.id==id:return p
 return {}
func app_at(s,area:String,at:Vector2i):
 s.visit(area);s.g.x=at.x;s.g.y=at.y
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.reduced_scene_motion=false;a.start_case();a.cancel_cast_intro();await process_frame
 return a
func actor(a,id:String)->Sprite2D:return a.world.get_node_or_null("Objects/Point_"+id) as Sprite2D
func move_to(a,id:String)->bool:
 var s=a.state
 for i in range(100):
  if s.nearby(id):return true
  var p=point(s,id)
  if p.is_empty():return false
  var r=s.route(Vector2i(int(p.x),int(p.y)))
  if r.get("steps",[]).is_empty():return false
  a.do_step(r.steps[0])
  var until=Time.get_ticks_msec()+3000
  while (a.walk_active or a.busy) and Time.get_ticks_msec()<until:await process_frame
  if a.modal or s.g.battle!=null:return false
 return false
func button(a,caption:String)->Button:
 for b in a.layer.find_children("*","Button",true,false):
  if b.text.begins_with(caption) and not b.disabled:return b
 return null
func finish_pages(a):
 for i in range(60):
  if is_instance_valid(a.cast_intro_layer):
   var intro=a.cast_intro_layer.get_node_or_null("ContinueCastIntro")
   if intro:intro.pressed.emit()
   await process_frame;continue
  if not a.modal:return
  var b=button(a,"REVEAL TEXT")
  if b==null:b=button(a,"READ MORE")
  if b==null:b=button(a,"CONTINUE")
  if b==null:
   a.advance_page()
  else:b.pressed.emit()
  await process_frame
func run():
 var s=S.new()
 ck(s.load_case("user://188-relay.json"),"actual prior earned campaign")
 s.set_ecology_enabled(false)
 var a=await app_at(s,"alder_square",Vector2i(11,10))
 var nell=actor(a,"alder-postmaster");var jonah=actor(a,"alder-shopkeeper")
 ck(nell!=null and jonah!=null and nell.visible and jonah.visible,"two original illustrated NPCs actually rendered")
 if nell==null or jonah==null:quit(2);return
 ck(nell.texture!=null and jonah.texture!=null and nell.texture!=jonah.texture,"distinct resident artwork, no generic fallback")
 ck(nell.material is ShaderMaterial and jonah.material is ShaderMaterial,"real leg/arm rig on native sprites")
 var postal=actor(a,"alder-delivery-postmark");var ledger=actor(a,"alder-delivery-ledger")
 ck(postal!=null and ledger!=null and ledger.get_node_or_null("LedgerOnCrate")!=null,"two physical evidence properties at their storefronts")
 await shot("01-square-west")
 # Let the actual game clock, not a test-only interpolation, move an actor.
 var base=nell.position;var seen=false
 var limit=Time.get_ticks_msec()+6000
 while Time.get_ticks_msec()<limit:
  await process_frame
  if nell.get_meta("alder_walking",false) and absf(nell.position.distance_to(base))>1.0 and float(nell.material.get_shader_parameter("stride"))>.9:
   seen=true;await shot("02-nell-mid-stride");break
 ck(seen,"actual world process produced foot-planted local walk")
 ck(await move_to(a,"alder-delivery-postmark"),"ordinary movement controls reach post office crate")
 a.interact_world("alder-delivery-postmark");await process_frame
 ck(a.layer.name=="AlderCase","physical postal crate opens current native inspection")
 await shot("03-postal-crate")
 var read=button(a,"RETAIN THE REDACTED COPY")
 ck(read!=null,"actual recover control")
 if read:read.pressed.emit()
 await process_frame
 ck(a.layer.name=="InstitutionalRecord" and not s.institutional_record("alder-delivery-postmark").is_empty(),"actual recovery opens archive document")
 await shot("04-postal-original")
 await finish_pages(a)
 ck(not a.modal,"dialogue/record returns to active world")
 ck(await move_to(a,"alder-delivery-ledger"),"ordinary movement reaches store ledger")
 a.interact_world("alder-delivery-ledger");await process_frame
 await shot("05-ledger-inspection")
 read=button(a,"RETAIN THE REDACTED COPY")
 ck(read!=null,"second independent source accessible")
 if read:read.pressed.emit()
 await process_frame
 ck(not s.institutional_record("alder-delivery-ledger").is_empty(),"second source committed through real control")
 await finish_pages(a)
 ck(await move_to(a,"alder-shopkeeper"),"native route reaches actual shopkeeper")
 a.interact_world("alder-shopkeeper");await process_frame
 ck(a.layer.name=="AlderCase","shopkeeper contact uses native dialog")
 await shot("06-jonah-portrait-context")
 a.close_panel();await process_frame
 ck(await move_to(a,"alder-postmaster"),"native route reaches postal clerk for comparison")
 a.interact_world("alder-postmaster");await process_frame
 ck(button(a,"COMPARE THE ORIGINAL COPIES")!=null,"comparison is now offered by actual witness")
 await shot("07-nell-portrait-context")
 var reward=int(s.g.credits);var compare=button(a,"COMPARE THE ORIGINAL COPIES")
 if compare:compare.pressed.emit()
 await process_frame
 ck(s.g.observations.has("alder-delivery-compared") and int(s.g.credits)==reward+8,"native witness interaction grants single actual reward")
 await shot("08-nell-reconciliation")
 await finish_pages(a)
 ck(not a.modal and not is_instance_valid(a.cast_intro_layer),"all actual comparison pages dismissed before archive")
 a.show_institutional_archive("Alder Basin")
 await process_frame;await shot("09-archive")
 ck(a.layer.name=="InstitutionalArchiveIndex","recovered optional records available in actual archive")
 a.close_panel();a.reduced_scene_motion=true
 var old=nell.position
 for i in range(20):a.advance_idle_patrol(.65)
 ck(nell.material.get_shader_parameter("stride")==0.0,"reduced-motion setting disables stride shader")
 a.queue_free();await process_frame;await process_frame
 a=await app_at(s,"alder_town",Vector2i(15,12))
 var elsie=actor(a,"alder-resident");var theo=actor(a,"alder-theo")
 ck(elsie!=null and theo!=null and elsie.material is ShaderMaterial and theo.material is ShaderMaterial,"canonical Elsie and Theo use local articulated walk")
 await shot("10-orchard-lane")
 var limit2=Time.get_ticks_msec()+4500;var town_walk=false
 while Time.get_ticks_msec()<limit2:
  await process_frame
  if elsie.get_meta("alder_walking",false) or theo.get_meta("alder_walking",false):
   town_walk=true;await shot("11-orchard-work-routine");break
 ck(town_walk,"actual closed-case resident walks to normal daily activity")
 a.queue_free();await process_frame
 print("ALDER TOWN RENDER ",n," checks ",fail," failures")
 quit(0 if fail==0 else 1)
