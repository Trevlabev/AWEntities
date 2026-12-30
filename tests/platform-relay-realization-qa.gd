extends SceneTree
const S=preload("res://scripts/State.gd")
var pass_count=0
var fail_count=0
func ck(ok:bool,message:String):
 if ok:pass_count+=1;print("PASS ",message)
 else:fail_count+=1;push_error(message)
func _initialize():call_deferred("run")
func run():
 var s=S.new()
 ck(s.load_case(OS.get_environment("AWE_PLATFORM_FIXTURE")) and s.g.map=="dark_platform","actual prepared platform record")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame;await process_frame
 var relay=app.world.get_node("Objects/Point_dark-signal") as Sprite2D
 var anchor=relay.position
 var exit_lamp=app.world.find_child("ActualExitLight",true,false) as Sprite2D
 ck(exit_lamp!=null and exit_lamp.texture.resource_path.ends_with("dark-platform-exit-lamp.png") and exit_lamp.get_meta("powered",false),"fixed independent exit light is distinct from portable battery lamp")
 ck(relay.texture.resource_path.ends_with("dark-platform-relay-active.png"),"platform uses rendered independent dual-feed instrument")
 app.show_dark_puzzle("intervention");await process_frame
 var art=app.layer.get_node_or_null("IndependentPlatformRelay") as TextureRect
 ck(art!=null and art.texture.resource_path.ends_with("dark-platform-relay-active.png"),"prepared intervention shows actual active dual-feed device")
 var old=JSON.stringify(s.g)
 ck(not s.dark_puzzle_action("intervention","exit").ok and JSON.stringify(s.g)==old,"wrong action cannot change either feed")
 var result=s.dark_puzzle_action("intervention","disconnect")
 ck(result.ok and not s.flag("darkFiled") and s.g.darkTopology.intervention==["disconnect"],"actual first operation stops only announcement")
 app.refresh_field_objects();app.show_dark_puzzle("intervention",result.message);await process_frame
 art=app.layer.get_node_or_null("IndependentPlatformRelay") as TextureRect
 ck(relay.texture.resource_path.ends_with("dark-platform-relay-silent.png") and relay.position==anchor,"world relay uses silent variant without moving")
 ck(art!=null and art.texture.resource_path.ends_with("dark-platform-relay-silent.png"),"puzzle visually matches actual silenced relay")
 ck(app.layer.get_node("AnnounceIndicator").text=="ANNOUNCE: ISOLATED" and app.layer.get_node("ExitIndicator").text=="EXIT: LIT / INDEPENDENT","actual indicators say announcement isolated; independent exit lit")
 ck(S.DarkTopology.verified(s.g),"independent route stays verified")
 ck(s.save_case("user://platform-relay-isolated.json"),"actual partial intervention saves")
 var restored=S.new();ck(restored.load_case("user://platform-relay-isolated.json") and restored.g.darkTopology.intervention==["disconnect"],"partial intervention survives reload")
 app.state=restored;app.start_case();await process_frame;await process_frame
 relay=app.world.get_node("Objects/Point_dark-signal") as Sprite2D
 ck(relay.texture.resource_path.ends_with("dark-platform-relay-silent.png"),"reload projects true silent state")
 ck(restored.dark_puzzle_action("intervention","keep_exit").ok and restored.flag("darkFiled"),"actual second operation allows June to choose")
 app.queue_free();await process_frame
 print("PLATFORM RELAY QA ",pass_count," checks / ",fail_count," failures");quit(1 if fail_count else 0)
