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
 "dark_street":{"dark-loop-marker":["realm-signal.svg","foundry-dark-street-witness-marker"]},
 "dark_platform":{"dark-signal":["realm-signal.svg","foundry-platform-announcement-relay"]},
 "dark_lost_property":{"dark-lost-bag":["lost-property-bag.svg","foundry-june-satchel"]},
 "dark_signal_house":{"signal-dispatch-record":["realm-ticket.svg","foundry-station-dispatch-record"]}
}
static func announcement_silent(state)->bool:
 # Match Main.draw_dark_topology_field: a committed intervention already
 # silences the announcement, before the later chapter filing flag.
 return state.flag("darkFiled") or (state.dark_expanded() and not state.g.darkTopology.get("intervention",[]).is_empty())
static func project(objects:Node, state):
 var map_id=str(state.g.map)
 for point_id in POINTS.get(map_id,{}):
  var row=POINTS[map_id][point_id]
  var n=objects.get_node_or_null("Point_"+str(point_id)) as Sprite2D
  if not is_instance_valid(n) or n.texture==null:continue
  # Don't override stronger authored artwork or unrelated semantic aliases.
  if not n.has_meta("foundry_original_frame") and n.texture.resource_path != ROOT+str(row[0]):continue
  var key=str(row[1])
  if point_id=="dark-loop-marker" and int(state.g.liminalChapter.get("loop",0))>=2:key="foundry-dark-street-witness-marked"
  if point_id=="dark-signal" and announcement_silent(state):key="foundry-platform-announcement-relay-silent"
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
  if n.texture==tex:continue
  var frame:Dictionary=n.get_meta("foundry_original_frame")
  var extent:Vector2=frame.extent
  var fit=minf(extent.x/tex.get_width(),extent.y/tex.get_height())
  if fit<=0.0:continue
  n.texture=tex
  n.scale=Vector2.ONE*fit
  n.centered=true
  n.offset=Vector2(float(frame.center_x)/fit,float(frame.bottom)/fit-tex.get_height()*.5)
  n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  n.set_meta("foundry_physical_prop",key)
static func inspection_texture(key:String,state)->Texture2D:
 var replacement=""
 match key:
  "key-staff-plate":replacement="foundry-staff-latch-plate"
  "astral-transcript":replacement="foundry-astral-training-transcript"
  "astral-monolith":replacement="astral-threshold-painterly"
  "realm-ticket":replacement="foundry-station-dispatch-record" if state.g.map=="dark_signal_house" else "foundry-astral-punched-ticket"
  "realm-signal":
   if state.g.map=="dark_platform":replacement="foundry-platform-announcement-relay-silent" if announcement_silent(state) else "foundry-platform-announcement-relay"
   elif state.g.map=="dark_street":replacement="foundry-dark-street-witness-marked" if int(state.g.liminalChapter.get("loop",0))>=2 else "foundry-dark-street-witness-marker"
  "lost-property-bag":replacement="foundry-june-satchel"
 if replacement.is_empty():return null
 var path=ROOT+replacement+".png"
 return load(path) as Texture2D if ResourceLoader.exists(path) else null
