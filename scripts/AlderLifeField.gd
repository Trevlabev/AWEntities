extends RefCounted
## Native actor display follows State's current projected cell. Local
## animation has no authority to file records, walk through a wall or move
## an interaction target independently of State.
const Life=preload("res://scripts/AlderLife.gd")
const Walk=preload("res://scripts/AlderResidentWalk.gdshader")
static func foot(p:Dictionary)->Vector2:return Vector2(float(p.x)*24.0+12.0,float(p.y)*24.0+24.0)
static func portrait(role:String)->Texture2D:return Life.role_texture(role,true)
static func actor_art(app,p:Dictionary)->Texture2D:
 var role=str(p.asset).trim_prefix("map-")
 var original=Life.role_texture(role)
 return original if original!=null else app.texture(str(p.asset))
static func place_prop(app,objects:Node,p:Dictionary):
 var id=str(p.id);var n=objects.get_node_or_null("Point_"+id) as Sprite2D
 if n==null:
  n=Sprite2D.new();n.name="Point_"+id;n.texture=app.texture("alder-receipt-crate");n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  n.scale=Vector2.ONE*minf(22.0/n.texture.get_width(),17.0/n.texture.get_height())
  n.offset=Vector2(0,-n.texture.get_height()*.5);n.position=foot(p);n.set_meta("local_delivery_prop",true)
  objects.add_child(n)
  # The store ledger sits on the top of a real crate beside the entrance,
  # rather than floating on the sidewalk or behind the storefront.
  if id==Life.LEDGER:
   var ledger=Sprite2D.new();ledger.name="LedgerOnCrate";ledger.texture=app.texture("routework-ledger");ledger.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
   ledger.scale=Vector2.ONE*minf(14.0/(n.scale.x*ledger.texture.get_width()),10.0/(n.scale.y*ledger.texture.get_height()))
   ledger.position=Vector2(0,-n.texture.get_height()*.88);n.add_child(ledger)
 n.set_meta("point",p);n.visible=true
 # Recovered originals stay physically here; no duplicated collector marker.
 var marker=objects.get_node_or_null("Marker_"+id)
 if marker!=null:marker.hide()
static func project(app,objects:Node,points:Array,reduced:bool):
 for p in points:
  var id=str(p.id)
  if id in [Life.POST,Life.LEDGER]:
   place_prop(app,objects,p);continue
  if not p.get("local_actor",false):continue
  var n=objects.get_node_or_null("Point_"+id) as Sprite2D
  var target=foot(p);var fresh=n==null or not n.has_meta("alder_actor")
  if n==null:
   n=Sprite2D.new();n.name="Point_"+id;n.position=target;objects.add_child(n)
  if fresh:
   var tex=actor_art(app,p)
   if tex==null:continue
   n.texture=tex;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
   n.scale=Vector2.ONE*minf(float(p.get("width",24))/tex.get_width(),float(p.get("height",34))/tex.get_height())
   n.offset=Vector2(0,-tex.get_height()*.5)
   var mat=ShaderMaterial.new();mat.shader=Walk;n.material=mat
   n.set_meta("alder_actor",true);n.set_meta("alder_target",target);n.set_meta("alder_walking",false)
   n.position=target
  n.set_meta("point",p)
  n.visible=app.state.position()!=Vector2i(int(p.x),int(p.y))
  var marker=objects.get_node_or_null("Marker_"+id)
  if marker!=null and (id in Life.PEOPLE or (id=="alder-square-theo" and app.state.g.observations.has("alder_square_commit")) or (id=="alder-resident" and app.state.g.alderBasin.phase=="closed") or (id=="alder-theo" and app.state.g.alderBasin.phase in ["surveying","resolved","closed"]) or (id=="alder-square-lena" and app.state.g.deadAirChapter.phase!="idle")):marker.hide()
  var mat=n.material as ShaderMaterial
  if n.get_meta("alder_target",Vector2.INF)==target:
   if reduced and n.get_meta("alder_walking",false):finish(n,target)
   continue
  n.set_meta("alder_target",target)
  var old=n.get_meta("alder_tween",null) if n.has_meta("alder_tween") else null
  if old is Tween and old.is_valid():old.kill()
  var travel=target-n.position
  if absf(travel.x)>.5:n.flip_h=travel.x<0
  if marker!=null:marker.position=target+Vector2(0,-36)
  if reduced or travel.length()>25:
   finish(n,target)
  else:
   mat.set_shader_parameter("travel_axis",1.0 if absf(travel.x)>.5 else .45)
   mat.set_shader_parameter("stride",1.0);n.set_meta("alder_walking",true);n.set_meta("alder_elapsed",0.0)
   var tween=n.create_tween();n.set_meta("alder_tween",tween)
   tween.tween_property(n,"position",target,.48)
   tween.tween_callback(finish.bind(n,target))
static func finish(n:Sprite2D,target:Vector2):
 if not is_instance_valid(n):return
 var prior=n.get_meta("alder_tween",null) if n.has_meta("alder_tween") else null
 if prior is Tween and prior.is_valid() and n.get_meta("alder_walking",false):prior.kill()
 n.position=target;n.set_meta("alder_walking",false)
 if n.material is ShaderMaterial:
  n.material.set_shader_parameter("stride",0.0);n.material.set_shader_parameter("phase",0.0)
static func animate(objects:Node,delta:float,reduced:bool):
 for n in objects.get_children():
  if not n is Sprite2D or not n.get_meta("alder_actor",false) or not n.get_meta("alder_walking",false):continue
  if reduced:finish(n,n.get_meta("alder_target",n.position));continue
  var elapsed=float(n.get_meta("alder_elapsed",0.0))+delta;n.set_meta("alder_elapsed",elapsed)
  if n.material is ShaderMaterial:n.material.set_shader_parameter("phase",elapsed*3.4)
