extends SceneTree
const State=preload("res://scripts/State.gd")
const Props=preload("res://scripts/PhysicalProps.gd")
var checks=0
var rows=[]
func _initialize():call_deferred("run")
func ck(v,msg):
 checks+=1
 if not v:push_error(msg);quit(1);assert(v,msg)
func sprite_frame(n):
 var ext=n.texture.get_size()*n.scale.abs()
 var center=n.offset*n.scale
 if not n.centered:center+=ext*.5
 return {"extent":ext,"center_x":center.x,"bottom":center.y+ext.y*.5}
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.start_case()
 var initial=OS.get_environment("OPENING")
 var resolved=OS.get_environment("RESOLVED")
 for phase in ["opening","resolved"]:
  var input=initial if phase=="opening" else resolved
  ck(app.state.load_case(input),"controlled source fixture loads")
  var before=app.state.g.duplicate(true)
  for map_id in Props.POINTS:
   app.state.g=before.duplicate(true)
   app.state.visit(map_id)
   app.load_map();await process_frame
   var objects=app.world.get_node("Objects")
   for point in Props.POINTS[map_id]:
    var n=objects.get_node_or_null("Point_"+point) as Sprite2D
    if not is_instance_valid(n) or not n.is_visible_in_tree():continue
    if not n.has_meta("foundry_physical_prop"):continue
    var frame=n.get_meta("foundry_original_frame");var actual=sprite_frame(n)
    ck(actual.extent.x<=frame.extent.x+.01 and actual.extent.y<=frame.extent.y+.01,"fits authored dimensions: "+point)
    ck(is_equal_approx(actual.center_x,frame.center_x) and is_equal_approx(actual.bottom,frame.bottom),"retains visual foot: "+point)
    ck(n.get_meta("point",{}).get("id","")==point,"point metadata unchanged: "+point)
    ck(n.texture.get_image().get_used_rect().size.x>0,"actual native texture nonempty: "+point)
    var state=JSON.stringify(app.state.g)
    var first=n.texture.resource_path
    Props.project(objects,app.state)
    ck(state==JSON.stringify(app.state.g),"pure state projection: "+point)
    ck(first==n.texture.resource_path,"idempotent refresh "+point)
    if point=="dark-loop-marker" and int(app.state.g.liminalChapter.loop)>=2:ck(first.ends_with("witness-marked.png"),"committed chalk mark variant")
    if point=="dark-signal" and app.state.flag("darkFiled"):ck(first.ends_with("relay-silent.png"),"committed silence variant")
    rows.append({"phase":phase,"map":map_id,"point":point,"texture":first,"position":[n.position.x,n.position.y],"actual_extent":[actual.extent.x,actual.extent.y],"base_extent":[frame.extent.x,frame.extent.y]})
 # Controlled state-only visual regression for chalk before and after the existing loop transition.
 ck(app.state.load_case(resolved),"load resolved fixture for projection transition")
 app.state.visit("dark_street");app.state.g.liminalChapter.loop=1
 app.load_map();await process_frame
 var marker=app.world.get_node("Objects/Point_dark-loop-marker") as Sprite2D
 ck(is_instance_valid(marker) and marker.texture.resource_path.ends_with("witness-marker.png"),"unmarked street witness asset")
 var anchor=marker.position;var old_meta=marker.get_meta("point",{})
 app.state.g.liminalChapter.loop=2
 var state_before=JSON.stringify(app.state.g)
 Props.project(app.world.get_node("Objects"),app.state)
 ck(marker.texture.resource_path.ends_with("witness-marked.png") and marker.position==anchor and old_meta==marker.get_meta("point",{}),"marked variant same anchor and point")
 ck(state_before==JSON.stringify(app.state.g),"chalk projection does not commit loop state")
 # The real platform mid-state can have committed intervention before filing.
 var mid=OS.get_environment("MID_PLATFORM")
 if not mid.is_empty():
  ck(app.state.load_case(mid),"mid-platform legacy-compatible case fixture")
  ck(not app.state.flag("darkFiled") and Props.announcement_silent(app.state),"pre-filing canonical intervention silences horn")
  app.load_map();await process_frame
  var relay=app.world.get_node("Objects/Point_dark-signal") as Sprite2D
  ck(is_instance_valid(relay) and relay.texture.resource_path.ends_with("relay-silent.png"),"pre-filing relay visually silent")
 var f=FileAccess.open(OS.get_environment("OUTPUT"),FileAccess.WRITE);f.store_string(JSON.stringify(rows,"  "));f.close()
 # Candidate uses the same canonical gameplay and inspection state.
 print("FOUNDRY ACTUAL PROJECTION CHECKS ",checks," / ",rows.size()," visible prop placements")
 ck(rows.size()>=10,"expected actual runtime coverage")
 app.queue_free();await process_frame;quit()
