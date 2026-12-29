extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func press(m,label:String):
 for n in m.layer.find_children("*","Button",true,false):
  if n.text==label:n.pressed.emit();return
 ck(false,"control exists "+label)
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case()
 m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.visit("expedition");m.state.g.x=6;m.state.g.y=6;m.load_map();await process_frame
 ck(m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("finish-expedition.webp"),"dedicated hub renders")
 m.handle(m.state.interact("realm-astral"));await process_frame
 ck(m.layer.find_children("*","Button",true,false).any(func(n):return n.text=="ENTER ASTRAL PLANE"),"intentional Astral launch UI")
 var briefing=m.layer.get_node("RealmLaunchBriefing");ck(briefing.size.x<=456 and briefing.size.y<=49 and briefing.get_line_count()>=2,"actual launch briefing wraps within the cinematic")
 press(m,"ENTER ASTRAL PLANE");await process_frame
 ck(m.state.g.map=="astral_approach" and m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("finish-astral-approach.webp"),"actual launch loads new playable zone")
 ck(m.world.has_node("AstralArchitecture") and m.world.has_node("Objects/Point_astral-guide"),"suspended structures and original recruit visible")
 m.close_panel()
 m.state.visit("archive");m.state.g.x=8;m.state.g.y=3;m.load_map();await process_frame
 ck(not m.world.has_node("Objects/Door_astral"),"obsolete archive door absent in rendered scene")
 m.state.visit("expedition");m.state.g.x=18;m.state.g.y=6;m.load_map();await process_frame
 m.handle(m.state.interact("realm-dark"));await process_frame
 press(m,"ENTER DARK PLACE");await process_frame
 ck(m.state.g.map=="dark_street" and m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("finish-dark-street.webp"),"actual Dark Place launch UI")
 ck(m.world.has_node("RealmAtmosphere"),"nighttime environment is animated")
 ck(m.world.get_node("FloorDetails/ArtDirection/Dressing_00").texture.resource_path.ends_with("expedition-brick-shop.png"),"textured street architecture rendered")
 ck(m.world.get_node("Objects/Point_dark-ticket").texture.resource_path.ends_with("station-ticket-booth.png"),"ticket clue is a physical kiosk")
 m.close_panel();m.reduced_scene_motion=false;m.toggle_field_motion()
 ck(not m.world.get_node("RealmAtmosphere").is_processing() and not m.world.get_node("LivingAtmosphere").is_processing(),"reduced motion stops existing atmospheric animations")
 m.toggle_field_motion()
 ck(m.world.get_node("RealmAtmosphere").is_processing() and m.world.get_node("LivingAtmosphere").is_processing(),"standard motion restores atmospheric animations")
 m.close_panel()
 for id in ["dark_station","dark_platform","astral_vault"]:
  m.state.visit(id);m.state.g.x=15;m.state.g.y=15;m.load_map();await process_frame
  ck(m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("finish-"+id.replace("_","-")+".webp"),id+" actual map renders")
 m.state.visit("dark_station");m.state.g.flags.darkFiled=true;m.load_map();await process_frame
 ck(not m.world.get_node("Objects/Point_dark-june").visible,"rescued June is absent from old station")
 ck(not m.world.get_node("Objects/Marker_dark-june").visible,"old station interaction marker removed")
 m.state.visit("astral_vault");m.state.g.x=15;m.state.g.y=17;m.load_map();await process_frame
 ck(m.action_button.visible and m.action_button.text.contains("CROSSING"),"return tether is accessible by explicit touch action above HUD")
 m.action_button.pressed.emit();await process_frame
 ck(m.state.g.map=="astral","touch return uses canonical door transition")
 m.queue_free();await process_frame;quit(1 if fails else 0)
