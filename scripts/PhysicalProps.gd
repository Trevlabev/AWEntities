extends RefCounted
## Visual-only upgrade of audited active point sprites. Existing map, point,
## visibility, collision, interaction and durable campaign state remain authoritative.
const ROOT="res://assets/world/dressing/"
const POINTS={
 "hall":{"key-staff-hatch":["key-staff-plate.svg","foundry-staff-latch-plate"]},
 "archive":{"astral-entry":["astral-transcript.svg","foundry-astral-training-transcript"]},
 "astral":{
  "astral-arrival":["astral-transcript.svg","foundry-astral-training-transcript"],
  "astral-terminus":["astral-monolith.svg","astral-threshold-painterly"]},
 "astral_vault":{"astral-fragment":["realm-ticket.svg","foundry-astral-punched-ticket"]},
 "dark_street":{"dark-loop-marker":["realm-signal.svg","dark-shopfront-unmarked"]},
 "dark_platform":{"dark-signal":["realm-signal.svg","dark-platform-relay-active"]},
 "dark_lost_property":{"dark-lost-bag":["lost-property-bag.svg","dark-june-satchel-tape"]},
 "dark_underpass":{"underpass-lamp":["underpass-service-lamp.png","dark-underpass-lamp-painterly"]},
 "dark_signal_house":{
  "signal-dispatch-record":["realm-ticket.svg","foundry-station-dispatch-record"],
  "signal-patchboard":["dark-switchgear-bank.png","dark-signal-test-active"]
 }
}
static func announcement_silent(state)->bool:
 # Match Main.draw_dark_topology_field: a committed intervention already
 # silences the announcement, before the later chapter filing flag.
 return state.flag("darkFiled") or (state.dark_expanded() and not state.g.darkTopology.get("intervention",[]).is_empty())
static func project_shopfront_landmark(objects:Node,n:Sprite2D,state):
 # A visible repeated landmark is not the same thing as an admitted
 # interaction. Before the loop, show the same physical window as scenery.
 var landmark=objects.get_node_or_null("UnmarkedShopfrontLandmark") as Sprite2D
 if landmark==null:
  landmark=Sprite2D.new();landmark.name="UnmarkedShopfrontLandmark";landmark.set_meta("decorative_only",true);objects.add_child(landmark)
 landmark.texture=n.texture;landmark.position=n.position;landmark.scale=n.scale;landmark.offset=n.offset;landmark.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 landmark.visible=not state.point_available("dark-loop-marker")
static func project(objects:Node, state, reduced:bool=false):
 var map_id=str(state.g.map)
 for point_id in POINTS.get(map_id,{}):
  var row=POINTS[map_id][point_id]
  var n=objects.get_node_or_null("Point_"+str(point_id)) as Sprite2D
  if not is_instance_valid(n) or n.texture==null:continue
  # Don't override stronger authored artwork or unrelated semantic aliases.
  if not n.has_meta("foundry_original_frame") and n.texture.resource_path != ROOT+str(row[0]):continue
  var key=str(row[1])
  if point_id=="dark-loop-marker" and int(state.g.liminalChapter.get("loop",0))>=2:key="dark-shopfront-marked"
  if point_id=="dark-signal" and announcement_silent(state):key="dark-platform-relay-silent"
  if point_id=="dark-lost-bag":key="dark-june-satchel-reclaimed" if state.g.liminalChapter.get("lost",false) else "dark-june-satchel-tape"
  if point_id=="underpass-lamp":key="dark-underpass-lamp-lit" if state.g.darkTopology.get("light")== "lamp" else "dark-underpass-lamp-painterly"
  if point_id=="signal-patchboard":key="dark-signal-test-isolated" if not state.g.darkTopology.get("circuit",[]).is_empty() else "dark-signal-test-active"
  var path=ROOT+key+".png"
  if not ResourceLoader.exists(path):continue
  var tex=load(path) as Texture2D
  if tex==null or tex.get_width()<=0 or tex.get_height()<=0:continue
  if not n.has_meta("foundry_original_frame"):
   if n.region_enabled or n.flip_h or n.flip_v:continue
   var size=n.texture.get_size()
   var extent=size*n.scale.abs()
   var center=n.offset*n.scale
   if not n.centered:center+=extent*.5
   n.set_meta("foundry_original_frame",{"extent":extent,"center_x":center.x,"bottom":center.y+extent.y*.5})
  if n.texture!=tex:
   var frame:Dictionary=n.get_meta("foundry_original_frame")
   var extent:Vector2=frame.extent
   if point_id=="dark-loop-marker":extent=Vector2(maxf(extent.x,44.0),maxf(extent.y,64.0))
   if point_id=="dark-signal":extent=Vector2(maxf(extent.x,36.0),maxf(extent.y,50.0))
   if point_id=="underpass-lamp":extent=Vector2(maxf(extent.x,49.0),maxf(extent.y,39.0))
   if point_id=="signal-patchboard":extent=Vector2(maxf(extent.x,63.0),maxf(extent.y,42.0))
   var previous=n.texture
   var previous_key=str(n.get_meta("foundry_physical_prop",""))
   var old_scale=n.scale
   var old_offset=n.offset
   var fit=minf(extent.x/tex.get_width(),extent.y/tex.get_height())
   if fit<=0.0:continue
   n.texture=tex
   n.scale=Vector2.ONE*fit
   n.centered=true
   n.offset=Vector2(float(frame.center_x)/fit,float(frame.bottom)/fit-tex.get_height()*.5)
   n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
   n.set_meta("foundry_physical_prop",key)
   # Fade between the two matched authored states only when the actual
   # committed choice changes. Loading an existing record never replays it.
   if not reduced and point_id in ["dark-loop-marker","dark-lost-bag","dark-signal","signal-patchboard","underpass-lamp"] and previous_key.begins_with("dark-") and previous_key!=key and previous!=null:
    var echo=Sprite2D.new();echo.name="PhysicalWitnessTransition";echo.texture=previous;echo.offset=old_offset;echo.scale=old_scale/n.scale;echo.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;echo.z_index=1;n.add_child(echo)
    var change=echo.create_tween();change.tween_property(echo,"modulate:a",0.0,.55);change.tween_callback(func():if is_instance_valid(echo):echo.queue_free())
  if point_id=="dark-loop-marker":
   project_shopfront_landmark(objects,n,state)
   var point_marker=objects.get_node_or_null("Marker_"+str(point_id)) as Node2D
   if point_marker!=null:point_marker.position=n.position+Vector2(0,n.offset.y*n.scale.y-n.texture.get_height()*n.scale.y*.5-5.0)
static func inspection_texture(key:String,state)->Texture2D:
 var replacement=""
 match key:
  "key-staff-plate":replacement="foundry-staff-latch-plate"
  "astral-transcript":replacement="foundry-astral-training-transcript"
  "astral-monolith":replacement="astral-threshold-painterly"
  "realm-ticket":replacement="foundry-station-dispatch-record" if state.g.map=="dark_signal_house" else "foundry-astral-punched-ticket"
  "realm-signal":
   if state.g.map=="dark_platform":replacement="dark-platform-relay-silent" if announcement_silent(state) else "dark-platform-relay-active"
   elif state.g.map=="dark_street":replacement="dark-shopfront-marked" if int(state.g.liminalChapter.get("loop",0))>=2 else "dark-shopfront-unmarked"
  "lost-property-bag":replacement="dark-june-satchel-reclaimed" if state.g.liminalChapter.get("lost",false) else "dark-june-satchel-tape"
  "underpass-service-lamp":
   if state.g.map=="dark_underpass":replacement="dark-underpass-lamp-lit" if state.g.darkTopology.get("light")=="lamp" else "dark-underpass-lamp-painterly"
  "signal-house-patchboard":
   if state.g.map=="dark_signal_house":replacement="dark-signal-test-isolated" if not state.g.darkTopology.get("circuit",[]).is_empty() else "dark-signal-test-active"
 if replacement.is_empty():return null
 var path=ROOT+replacement+".png"
 return load(path) as Texture2D if ResourceLoader.exists(path) else null
