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
 ck(m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("floor-expedition.webp"),"dedicated hub renders")
 m.handle(m.state.interact("realm-astral"));await process_frame
 ck(m.layer.find_children("*","Button",true,false).any(func(n):return n.text=="ENTER ASTRAL PLANE"),"intentional Astral launch UI")
 var briefing=m.layer.get_node("RealmLaunchBriefing");ck(briefing.size.x<=456 and briefing.size.y<=49 and briefing.get_line_count()>=2,"actual launch briefing wraps within the cinematic")
 press(m,"ENTER ASTRAL PLANE");await process_frame
 ck(m.state.g.map=="astral_approach" and m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("floor-astral-approach.webp"),"actual launch loads new playable zone")
 ck(m.world.has_node("AstralArchitecture") and m.world.has_node("Objects/Point_astral-guide"),"suspended structures and original recruit visible")
 m.close_panel()
 m.state.visit("archive");m.state.g.x=8;m.state.g.y=3;m.load_map();await process_frame
 ck(not m.world.has_node("Objects/Door_astral"),"obsolete archive door absent in rendered scene")
 m.state.visit("expedition");m.state.g.x=18;m.state.g.y=6;m.load_map();await process_frame
 m.handle(m.state.interact("realm-dark"));await process_frame
 press(m,"ENTER DARK PLACE");await process_frame
 ck(m.state.g.map=="dark_street" and m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("floor-dark-street.webp"),"actual Dark Place launch UI")
 ck(m.world.has_node("RealmAtmosphere"),"nighttime environment is animated")
 m.close_panel()
 for id in ["dark_station","dark_platform","astral_vault"]:
  m.state.visit(id);m.state.g.x=15;m.state.g.y=15;m.load_map();await process_frame
  ck(m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("floor-"+id.replace("_","-")+".webp"),id+" actual map renders")
 m.queue_free();await process_frame;quit(1 if fails else 0)
