extends SceneTree
var n=0
var failures=0
func ck(ok:bool,msg:String):
 n+=1
 if not ok:failures+=1;push_error(msg)
 else:print("PASS ",msg)
func _initialize():call_deferred("run")
func run():
 var expected=OS.get_environment("EXPECT")=="1"
 var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g)
 await process_frame
 g.start_case();g.state.choose("AWE-004");g.state.g.flags.deployed=true
 var out={}
 var ids={"reception":[["Obstacle_1","terminals"]],"motel":[["Obstacle_0","desk"],["Point_registerClue","register"]],"interstice":[]}
 for id in ids:
  g.state.visit(id);var before=g.state.map_data().duplicate(true);g.load_map();await process_frame
  var world=g.world
  ck(before==g.state.map_data(),id+" map data unchanged")
  var anchors={}
  var collision=[]
  for a in world.get_node("Objects").get_children():
   if a is Node2D:anchors[str(a.name)]=[a.position.x,a.position.y]
  for c in world.get_node("CollisionFromReference").get_children():
   collision.append([c.position.x,c.position.y,c.shape.size.x,c.shape.size.y])
  out[id]={"anchors":anchors,"collision":collision}
  ck(world.has_meta("materialis_curated")==expected,id+" actual hook")
  for row in ids[id]:
   var item=world.get_node("Objects/"+row[0])
   ck(item.texture.resource_path.ends_with("/materialis/"+row[1]+".png")==expected,id+" "+row[0]+" installed by normal load_map")
  ck(world.find_children("Materialis_collar*","Sprite2D",true,false).size()==(6 if expected and id=="interstice" else 0),id+" exact collar count")
  if id=="interstice":
   var motion=world.find_children("*","Sprite2D",true,false).filter(func(x):return x.texture!=null and x.texture.resource_path.get_file()=="ics-column.png")
   ck(motion.size()==6,"Original 6 column texture sprites preserved")
  if id=="motel":
   var props=world.get_node("Objects").get_children().filter(func(x):return x is Sprite2D and x.texture!=null and ("key" in x.texture.resource_path.to_lower() or "tray" in x.texture.resource_path.to_lower()))
   ck(props.size()>=1,"Original key objects present")
  g.load_map();await process_frame
  ck(g.world.has_meta("materialis_curated")==expected,id+" reload hook")
  if expected and id=="interstice":ck(g.world.find_children("Materialis_collar*","Sprite2D",true,false).size()==6,"Reload no duplicate collars")
 var f=FileAccess.open(OS.get_environment("REPORT"),FileAccess.WRITE)
 f.store_string(JSON.stringify(out));f.close()
 print("RESULT ",n," checks, ",failures," failures")
 g.queue_free();await process_frame;quit(1 if failures else 0)
