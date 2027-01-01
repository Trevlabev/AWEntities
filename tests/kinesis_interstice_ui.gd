extends SceneTree
var failures=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func wait_projection(m):
 for i in range(160):
  if not m.field_transitioning:break
  await create_timer(.03).timeout
 await process_frame
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("user://"+name+".png")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.reduced_scene_motion=false
 m.state.choose("AWE-004");m.state.g.flags.training=true;m.state.g.flags.rival=true;m.state.g.flags.deployed=true;m.state.visit("motel");m.state.g.x=5;m.state.g.y=8
 m.state.g.reserve.append(m.state.owned_unit("AWE-001"));m.state.learn("AWE-001",1,true)
 m.state.g.reserve.append(m.state.owned_unit("AWE-061"));m.state.learn("AWE-061",1,true)
 m.state.g.reserve.append(m.state.owned_unit("AWE-022"));m.state.learn("AWE-022",1,true)
 m.state.g.reserve.append(m.state.owned_unit("AWE-001"));var sid=m.state.g.reserve[0].specimen_id
 m.load_map();m.show_party();await process_frame
 var control=m.layer.get_node_or_null("PartyProjection")
 ck(control is Button,"actual accessible party projection control")
 if control==null:quit(1);return
 control.pressed.emit();await wait_projection(m)
 ck(m.state.g.map=="interstice" and m.world.name=="Map_interstice" and not m.modal,"actual projection opens navigable native map")
 if m.state.g.map!="interstice":quit(1);return
 var overlays=m.world.find_children("KinesisMotion_ics_*","Sprite2D",true,false)
 var keys={}
 for overlay in overlays:keys[overlay.name]=true
 ck(keys.size()==9 and overlays.size()>=9,"all nine canonical props actually animate in the native walkable scene")
 var record=m.state.portable_record()
 await create_timer(.1).timeout
 ck(record==m.state.portable_record(),"world prop motion does not mutate campaign")
 m.reduced_scene_motion=true
 for overlay in overlays:overlay.reduced=true;overlay.update_frame()
 var first=overlays[0].texture.region if not overlays.is_empty() else Rect2()
 await create_timer(.15).timeout
 ck(not overlays.is_empty() and overlays[0].texture.region==first,"reduced world props freeze")
 m.reduced_scene_motion=false
 for overlay in overlays:overlay.reduced=false;overlay.update_frame()
 ck(m.world.has_node("ContinuousFloor") and m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("floor-interstice.webp"),"original rendered floor in actual scene")
 var occupants=m.world.get_node_or_null("Objects/IntersticeOccupants")
 ck(occupants!=null and occupants.get_node_or_null("Specimen_"+sid)!=null and m.interstice_occupants.size()==4,"real reserve specimens visibly projected")
 ck(m.projection_button.visible and m.projection_button.text.contains("RETURN"),"return to anchor accessible on HUD")
 await create_timer(.60).timeout
 var exact=load("res://assets/music/interstice.ogg")
 ck(m.music_key=="interstice" and m.music.playing and m.music.stream.packet_sequence==exact.packet_sequence and not m.spare_music.playing,"actual new Continuum soundtrack")
 var sanctuary=m.music
 await create_timer(1.4).timeout
 await capture("interstice-arrival")
 var p=m.state.map_data().points.filter(func(q):return q.id=="interstice-autonomous")[0]
 var r=m.state.route(Vector2i(p.x,p.y))
 ck(not r.is_empty(),"real navigable route to habitat")
 for d in r.steps:await m.do_step(d)
 await capture("interstice-autonomous-world")
 m.use_near();await process_frame
 ck(m.layer!=null and m.layer.name=="IntersticeHabitat","actual habitat point opens roster")
 if m.layer==null or m.layer.name!="IntersticeHabitat":quit(1);return
 await capture("interstice-habitat")
 var inspect=m.layer.find_children("Inspect_"+sid,"Button",true,false)
 ck(inspect.size()==1,"stable identity visible in habitat")
 inspect[0].pressed.emit();await process_frame
 ck(m.layer.name=="IntersticeSpecimen" and m.layer.has_node("LiveSpecimenStimulus") and not m.layer.has_node("PerformExperiment"),"individual specimen and stimulus UI")
 await capture("interstice-specimen")
 if not m.layer.has_node("LiveSpecimenStimulus"):quit(1);return
 var stimulus=m.layer.get_node("LiveSpecimenStimulus")
 var p0=stimulus.part_point(stimulus.steps[0].part)
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p0;e.pressed=true;stimulus._gui_input(e);e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p0;e.pressed=false;stimulus._gui_input(e)
 await create_timer(2.6).timeout;await process_frame
 ck(m.layer.find_children("KinesisMotion_AWE_001_observe_relation","Sprite2D",true,false).size()==1,"committed observation shows species-specific motion")
 ck(m.state.g.reserve[0].ics.bond==4 and m.layer.has_node("SpecimenObservationRecorded") and not m.layer.has_node("PerformExperiment"),"one-time observation visibly recorded")
 ck(m.music==sanctuary and m.music_key=="interstice","observation does not restart sanctuary score")
 var exchange=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="MOVE TO PARTY")
 ck(exchange.size()==1,"existing party exchange available")
 exchange[0].pressed.emit();await process_frame
 var add=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="ADD TO EMPTY SLOT")
 ck(add.size()==1,"existing slot choice")
 add[0].pressed.emit();await process_frame
 ck(m.state.g.party[-1].specimen_id==sid and m.state.g.party[-1].ics.bond==4 and m.state.g.reserve.size()==3,"real exchange retains specimen")
 m.close_panel();await process_frame
 ck(m.world.get_node("Objects/IntersticeOccupants").get_node_or_null("Specimen_"+sid)==null,"exchanged specimen disappears from habitat")
 m.show_partner_details(1,false);await process_frame
 var deposit=m.layer.get_node_or_null("DepositSpecimen");ck(deposit is Button,"actual return-to-habitat control")
 if deposit:deposit.pressed.emit();await process_frame
 ck(m.state.g.party.size()==1 and m.state.g.reserve[-1].specimen_id==sid and m.state.g.reserve[-1].ics.bond==4,"deposit preserves bond and identity")
 m.close_panel();await process_frame
 m.projection_button.pressed.emit();await wait_projection(m)
 ck(m.state.g.map=="motel" and m.state.position()==Vector2i(5,8),"actual return button restores physical origin")
 await create_timer(.60).timeout
 ck(m.music_key=="restricted" and not m.spare_music.playing,"material-world soundtrack restored")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame;print("VESTIBULE UI FAILURES ",failures);quit(1 if failures else 0)
