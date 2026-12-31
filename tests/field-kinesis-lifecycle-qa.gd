extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(real:bool,description:String):
 checks+=1
 if real:print("PASS ",description)
 else:failures+=1;push_error(description)
func capture(name:String):
 if DisplayServer.get_name()=="headless" or OS.get_environment("EVIDENCE").is_empty():return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+name+".png")
func overlay(actor)->Sprite2D:
 return actor.get_node_or_null("FieldKinesisPerformance") as Sprite2D
func motion(actor,id:String,side:String,action:String)->bool:
 var n=overlay(actor)
 return n!=null and n.visible and n.texture is AtlasTexture and str(n.get_meta("field_species",""))==id and str(n.get_meta("field_side",""))==side and str(n.get_meta("field_action",""))==action
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=app.state
 ck(s.load_case("user://legacy-late-case.json"),"authentic earned Broadcast Ridge case with evolved team")
 s.set_ecology_enabled(false);app.start_case();app.audio_suspended=false;app.reduced_scene_motion=false
 await process_frame
 for id in ["AWE-099","AWE-100","AWE-082"]:
  var index=s.g.party.find_custom(func(p):return p.id==id)
  ck(index>=0 and s.set_field_lead(index),"native field lead selected "+id)
  s.g.dir="down";app.set_partner();await process_frame;await process_frame
  ck(app.wayfinding.remain<=0.0 or app.wayfinding.notice.begins_with(str(s.data.entities[id].name).to_upper()),id+" previous companion notice cannot linger through lead change")
  var pos=app.partner.position;var a=overlay(app.partner)
  ck(motion(app.partner,id,"front","idle"),id+" real existing front motion atlas in field")
  var frame:Rect2=Rect2() if a==null or not a.texture is AtlasTexture else a.texture.region
  await create_timer(.24).timeout
  a=overlay(app.partner)
  ck(a!=null and a.texture is AtlasTexture and a.texture.region!=frame,id+" animated authored frames, not bobbing a static image")
  ck(app.partner.position==pos,id+" field presentation preserves navigation root")
  await capture(id+"-front")
  s.g.dir="up";app.set_partner();await process_frame;await process_frame
  ck(motion(app.partner,id,"back","idle"),id+" real rear atlas when moving away")
  await capture(id+"-rear")
  s.g.dir="down";app.set_partner();await process_frame
  var before=s.g.duplicate(true)
  app.partner_action();await process_frame
  ck(motion(app.partner,id,"front","recognize"),id+" recognition reaction follows real check-in")
  ck(s.g==before and app.partner.position==pos,id+" recognition cannot mutate species or gameplay state")
  app.reduced_scene_motion=true;await process_frame
  a=overlay(app.partner)
  ck((a==null or not a.visible) and app.partner.self_modulate.a==1.0,id+" reduced motion restores original native sprite")
  app.reduced_scene_motion=false;await process_frame
 # Use the same genuine native ecology path as the prior dossier test, ending
 # before contact so the actual field specimen has a presentation witness.
 ck(s.set_ecology_enabled(true),"native ecology enabled")
 var profile=s.active_habitat_profile(s.g.map)
 var found=false
 for seed in range(1,500):
  var trial=s.g.ecology.duplicate(true);trial.seed=seed
  for i in range(120):
   trial=S.Ecology.step(trial,s.g.map,profile,s.habitat_candidates(),s.position())
   if trial.regions.get(s.g.map,{}).get("spawn")!=null:break
  var record=trial.regions.get(s.g.map,{}).get("spawn")
  if record!=null and record.species=="AWE-081":s.g.ecology.seed=seed;found=true;break
 ck(found,"valid deterministic native Echolet ecology seed")
 var step=Vector2i.ZERO
 for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
  if s.valid_cell(s.position()+d,s.map_data()) and s.point_at(s.position()+d).is_empty() and s.door_at(s.position()+d).is_empty():step=d;break
 for i in range(250):
  if not s.habitat_point().is_empty() or s.g.battle!=null:break
  if not s.step(step.x,step.y):break
  step=-step
 var p=s.habitat_point()
 ck(not p.is_empty() and p.entity=="AWE-081","actual native roaming Echolet manifested")
 if not p.is_empty():
  app.refresh_field_objects();await process_frame;await process_frame
  var actor=app.world.get_node_or_null("Objects/HabitatManifestation")
  var wild_overlay=overlay(actor) if actor!=null else null
  ck(wild_overlay!=null and wild_overlay.visible and wild_overlay.texture is AtlasTexture and wild_overlay.get_meta("field_species")=="AWE-081" and wild_overlay.get_meta("field_action") in ["idle","inspect"],"wild Echolet uses native motion field overlay")
  var position=actor.position if actor!=null else Vector2.ZERO
  ck(actor!=null and actor.get_meta("point").id==p.id,"overlay retains actual ecology identity")
  await capture("wild-echolet")
  app.reduced_scene_motion=true
  app.refresh_field_objects();await process_frame;await process_frame
  var native=s.habitat_point()
  ck(actor!=null and not native.is_empty() and actor.position==app.foot(Vector2i(native.x,native.y)) and actor.self_modulate.a==1.0,"wild reduced motion snaps to authoritative moving specimen root and restores image")
 app.reduced_scene_motion=false
 ck(s.load_case("user://echolet-nearby-unread.json"),"actual earned unread nearby habitat fixture")
 app.start_case();await process_frame
 p=s.habitat_point()
 ck(not p.is_empty() and p.entity=="AWE-081" and s.nearby(str(p.id)),"actual adjacent native field encounter")
 if not p.is_empty() and s.nearby(str(p.id)):
  app.show_field_reading(str(p.id));await process_frame
  var record=app.layer.find_child("FieldObserve",true,false)
  ck(record!=null and not record.disabled,"native observation button available")
  if record!=null and not record.disabled:
   record.pressed.emit();await process_frame;await process_frame
   var visible=app.layer.find_children("*","TextureRect",true,false).filter(func(n):return n.get_meta("FieldKinesisObservation","")=="AWE-081")
   ck(visible.size()==1 and visible[0].texture is AtlasTexture,"committed field read displays existing authored focus animation")
   ck(s.field_phenomenon_details(str(p.id)).recorded,"native observation receipt independently committed")
   await capture("echolet-observation")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("FIELD KINESIS ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
