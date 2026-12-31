extends SceneTree
const State=preload("res://scripts/State.gd")
const Shore=preload("res://scripts/ShorelineFinish.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 var s=State.new()
 ck(s.load_case("user://vox-evolved.json"),"earned latest record for live map renderer")
 a.state=s
 var d=JSON.parse_string(FileAccess.get_file_as_string("res://data/shoreline-art.json"))
 for id in d.maps:
  if id!=s.g.map:s.visit(id) # controlled actual scene surface, not a claim of earned travel
  var data=s.map_data().duplicate(true);var g=s.g.duplicate(true)
  a.start_case();await process_frame
  var original=a.world.get_node_or_null("OutdoorTerrain") as Sprite2D
  var overlay=original.get_node_or_null("ShorelineFinish") as Sprite2D if original!=null else null
  ck(original!=null and overlay!=null and original.texture!=overlay.texture and original.texture.get_size()==overlay.texture.get_size(),"native original floor plus exact overlay "+id)
  var props=a.world.get_node("Objects").get_children().filter(func(n):return n.has_meta("shoreline_cell"))
  ck(props.size()==d.maps[id].placements.size(),"all prescribed props actual scene "+id)
  var ok=true
  for p in props:
   var cell=p.get_meta("shoreline_cell")
   ok=ok and p is Sprite2D and p.texture!=null and bool(p.get_meta("decorative_only")) and not s.valid_cell(cell,data) and not p.has_meta("point")
  ck(ok,"all feet remain blocked, no interaction, no counterfeit collision "+id)
  ck(data==s.map_data() and s.g==g,"presentation doesn't mutate state or geometry "+id)
  var weather=a.world.get_node_or_null("OutdoorWeather")
  ck(weather!=null and weather.water.size()>0,"native water movement enabled "+id)
  var reeds=props.filter(func(p):return str(p.name).begins_with("Tree_Shoreline"))
  ck(not reeds.is_empty() and reeds.all(func(p):return p.material is ShaderMaterial),"authored reeds receive actual restrained wind "+id)
  weather.set_reduced(true)
  ck(not weather.is_processing() and reeds.all(func(p):return float(p.material.get_shader_parameter("amplitude"))==0.0),"reduced motion freezes reeds and ripples "+id)
  if DisplayServer.get_name()!="headless":
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/shoreline-"+id+".png")
 a.queue_free();await process_frame
 print("SHORELINE ",checks," checks / ",failures," failures")
 quit(int(failures>0))
