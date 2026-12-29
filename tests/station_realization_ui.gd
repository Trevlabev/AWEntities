extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var base=OS.get_environment("CHAPTER_FIXTURES")
 for sample in [
  ["return-street-upgrade",{"Point_dark-ticket":"station-ticket-booth","Point_dark-side-alley":"finish-dark-alley-door"}],
  ["chapter-lost-property",{"Obstacle_0":"station-lost-shelves","Obstacle_1":"station-lost-shelves"}],
  ["chapter-station",{"Point_dark-board":"station-departures","Point_dark-ticket-window":"station-ticket-booth"}],
  ["return-platform-prepared",{"Point_dark-speaker":"station-speaker-active"}],
  ["return-dark-exit",{"Point_dark-speaker":"station-speaker-silent"}]]:
  var s=State.new();ck(s.load_case(base+"/"+sample[0]+".json"),"actual authored scene fixture "+sample[0])
  m.state=s;m.start_case();await process_frame
  var before=s.g.duplicate(true);var cells=s.map_data().walk.duplicate()
  m.refresh_field_objects()
  for id in sample[1]:
   var n=m.world.get_node_or_null("Objects/"+id) as Sprite2D
   ck(n!=null and n.texture.resource_path.ends_with(sample[1][id]+".png"),"active original physical replacement "+id+" "+sample[1][id])
   if n!=null:ck(n.texture.get_image().get_format()==Image.FORMAT_RGBA8 or n.texture.get_image().get_format()>=Image.FORMAT_DXT5,"alpha surface loaded")
  ck(s.g==before and s.map_data().walk==cells,"visual patch preserves state and topology")
  if DisplayServer.get_name()!="headless":
   await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png("user://station-"+sample[0]+".png")
 # Actual two distinct runtime assets, explicit semantic state selector.
 ck(m.texture("realm-platform-speaker").resource_path.ends_with("station-speaker-silent.png"),"resolved speaker uses silent physical state")
 ck(m.texture("realm-departures").resource_path.ends_with("station-departures-cancelled.png"),"resolved board uses cancelled state")
 print("STATION REALIZATION ",checks," checks; ",fails," failures");quit(1 if fails else 0)
