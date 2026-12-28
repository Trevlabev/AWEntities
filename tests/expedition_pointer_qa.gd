extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case()
 m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.visit("astral");m.state.g.x=14;m.state.g.y=15;m.load_map();await process_frame
 var node=m.world.get_node("Objects/Point_astral-west") as Sprite2D
 # The authored field sprite is deliberately replaced in this test only by a
 # tall, mostly transparent texture. The cell behind it should be traversable.
 var art=Image.create(24,72,false,Image.FORMAT_RGBA8);art.fill(Color(0,0,0,0))
 art.fill_rect(Rect2i(9,36,6,34),Color.WHITE)
 node.texture=ImageTexture.create_from_image(art);node.scale=Vector2.ONE;node.offset=Vector2(0,-36)
 var empty=node.to_global(Vector2(10,-49))
 var intended=Vector2i(floori(empty.x/24.0),floori(empty.y/24.0))
 ck(intended!=Vector2i(4,7),"blank upper sprite lies above interaction cell")
 ck(m.field_pick_cell(empty)==intended,"transparent overhang does not steal movement click")
 var solid=node.to_global(Vector2(0,-25))
 ck(m.field_pick_cell(solid)==Vector2i(4,7),"opaque visible sprite resolves authoritative point")
 m.queue_free();await process_frame;quit(1 if fails else 0)
