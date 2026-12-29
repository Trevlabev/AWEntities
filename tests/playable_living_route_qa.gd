extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(v:bool,msg:String):
 if v:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func look(s,id:String)->Dictionary:
 for p in s.map_data().points:
  if p.id==id and go(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();var s=m.state;s.set_ecology_enabled(false);s.choose("AWE-004");s.g.flags.deployed=true;s.visit("road");s.g.x=2;s.g.y=6
 m.load_map();await process_frame
 var obj=m.world.get_node("Objects")
 ck(obj.has_node("Point_field-wagon") and obj.get_node("Point_field-wagon").get_meta("point").id=="field-wagon","visible original wagon is the actual interaction")
 var wagon=obj.get_node("Point_field-wagon")
 ck(m.field_pick_cell(wagon.to_global(wagon.get_rect().get_center()))==Vector2i(6,5),"clicking recovery wagon routes to its authoritative cell")
 for id in ["mile-zero","mile-receiver","mile-culvert"]:
  ck(obj.get_node("Point_"+id).has_meta("routework_asset"),id+" distinct original physical prop")
 ck(m.world.get_node("OutdoorTerrain").texture.resource_path.ends_with("county-layout-road.webp"),"composed road ground loaded")
 var old=s.g.duplicate(true);var weather=m.world.get_node("OutdoorWeather");weather.set_reduced(true)
 ck(weather.trees.all(func(n):return n.material.get_shader_parameter("amplitude")==0.0) and not weather.is_processing() and old==s.g,"reduce motion stops existing tree shader without altering gameplay")
 weather.set_reduced(false)
 ck(weather.trees.all(func(n):return n.material.get_shader_parameter("amplitude")>0.0),"motion returns immediately")
 s.g.party[0].hp=1;s.g.anchors.Standard=0
 ck(look(s,"field-wagon").message.contains("recover") and s.g.party[0].hp==s.g.party[0].maxHp and s.g.anchors.Standard==5,"actual field recovery uses single existing authority")
 var credits=s.g.credits
 ck(look(s,"rhea-field").pages.size()==3,"Rhea offers real personal search")
 ck(not s.field_objectives().any(func(p):return p.id=="rhea-form"),"paper is not a remote objective before partner trace")
 ck(look(s,"mile-zero").message.contains("Mile One") and s.flag("mileAccepted"),"read actual survey log")
 ck(look(s,"mile-receiver").message.contains("disconnected") and s.flag("mileReceiver"),"physical receiver reading")
 ck(s.advance_receiver_trace().ok,"actual partner reads physical receiver")
 for at in [Vector2i(28,7),Vector2i(29,8)]:
  ck(go(s,at) and s.advance_receiver_trace().ok,"follow actual revealed echo")
 ck(s.field_objectives().any(func(p):return p.id=="rhea-form"),"only earned clue exposes paper objective")
 ck(look(s,"rhea-form").message.contains("E. Ward") and s.g.rheaCase.found,"retrieve paper, not just read a lore label")
 ck(look(s,"rhea-field").kind=="rheaCaseChoice" and not s.resolve_rhea_case("private").is_empty(),"return original with consent")
 ck(look(s,"traversal-eastern-span").kind=="traversal" and s.establish_traversal("eastern-span","partner",0),"real optional bridge")
 m.load_map();await process_frame
 ck(m.world.get_node("FloorDetails/ResonantCrossings/EasternSpanDeck").modulate==Color.WHITE,"bridge material follows committed traversal")
 ck(go(s,Vector2i(25,16)) and s.position()==Vector2i(25,16),"walk across established bridge")
 ck(look(s,"mile-culvert").message.contains("MILE 00") and s.flag("mileCulvert"),"original monument produces independent evidence")
 ck(go(s,Vector2i(10,2)) and s.g.map=="clearing","actual forest transition")
 m.load_map();await process_frame
 ck(m.world.get_node("Objects/Point_mile-survey").has_meta("routework_asset"),"forestry station has a real material survey cache")
 ck(look(s,"mile-survey").message.contains("Two maps") and s.flag("mileSurvey"),"compare real survey records")
 ck(go(s,Vector2i(10,18)) and s.g.map=="road","walk back to county road")
 ck(look(s,"mile-zero").message.contains("erased") and s.flag("mileFiled") and s.g.credits==credits+30,"complete survey and exact one-time reward")
 look(s,"mile-zero");ck(s.g.credits==credits+30,"no duplicate field reward")
 var file="user://living-route.json";ck(s.save_case(file),"save")
 var restored=State.new();ck(restored.load_case(file) and restored.flag("mileFiled") and restored.g.rheaCase.choice=="private" and restored.traversal_details("eastern-span").active,"all earned route facts restore")
 m.queue_free();await process_frame;quit(1 if failures else 0)
