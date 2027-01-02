extends RefCounted
## Existing painterly MATERIALIS residue and actual field kit. The native
## comparison receipt admits the physical change; no new collision or object
## interaction is created in presentation. The original folio remains.
const Evidence=preload("res://scripts/MeridianEvidence.gd")
const PATCH="res://assets/materialis-iii/residues/astral_fracture_patch.webp"
const BRASS="res://assets/materialis-iii/residues/brass_0.webp"
static func art(key:String)->Texture2D:
 return load(key) as Texture2D if ResourceLoader.exists(key) else null
static func attach(parent:Node2D,name_in:String,texture:Texture2D,at:Vector2,max_size:Vector2)->Sprite2D:
 if texture==null:return null
 var n=parent.get_node_or_null(name_in) as Sprite2D
 if n==null:
  n=Sprite2D.new();n.name=name_in;n.texture=texture;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  n.scale=Vector2.ONE*minf(max_size.x/texture.get_width(),max_size.y/texture.get_height());n.position=at
  parent.add_child(n)
 return n
static func restore(world:Node,state)->Array:
 if not state.g.observations.has(Evidence.COMP):return []
 var objects=world.get_node("Objects")
 var floor=world.get_node("FloorDetails")
 var visible_nodes=[]
 if state.g.map=="broadcast_ridge":
  var kit=objects.get_node_or_null("Point_"+Evidence.RIDGE_POINT) as Sprite2D
  if kit==null or not kit.visible:return []
  # A real mineral seam persists at the base of the same sealed recorder.
  # Use the existing authored ground material (not a floating geometric HUD).
  var patch=attach(floor,"MeridianIndependentTrace",art(PATCH),kit.position+Vector2(1,-3),Vector2(58,43))
  if patch:
   patch.modulate.a=.96;patch.set_meta("native_receipt",Evidence.COMP);visible_nodes.append(patch)
  var metal=attach(floor,"MeridianTraceMetal",art(BRASS),kit.position+Vector2(17,2),Vector2(8,6))
  if metal:metal.modulate.a=.86;visible_nodes.append(metal)
  var status=kit.get_node_or_null("MeridianStatusLamp") as Polygon2D
  var choice=Evidence.choice(state.g)
  if status:status.color=Color("#82cdbb") if choice=="shared" else Color("#e1bf80") if choice=="held" else Color("#c9d8c5")
  var sleeve=attach(kit,"MeridianIndependentSleeve",art("res://assets/world/dressing/archive-folio-road.png"),Vector2(207,-65),Vector2(150,150))
  if sleeve:
   sleeve.rotation=-.115;sleeve.set_meta("native_receipt",Evidence.COMP)
  var copy=attach(kit,"MeridianCalibrationReceipt",art("res://assets/world/dressing/decor-folded-form.svg"),Vector2(207,-122),Vector2(85,72)) if choice=="shared" else kit.get_node_or_null("MeridianCalibrationReceipt") as Sprite2D
  if copy:copy.visible=choice=="shared";copy.set_meta("native_receipt",Evidence.SHARED)
  kit.set_meta("meridian_status",Evidence.status(state.g))
  kit.set_meta("meridian_independent_receipt",true)
 elif state.g.map=="operations" and state.g.interference.committed.has("INT-13") and not Evidence.choice(state.g).is_empty():
  var receiver=objects.get_node_or_null("Obstacle_3") as Sprite2D
  if receiver==null:return []
  # An independent archive sleeve belongs beside the returned receiver, not
  # on the walkable aisle. A second receipt appears only with the real copy.
  var sleeve=attach(objects,"MeridianComparisonAtReturn",art("res://assets/world/dressing/archive-folio-directorate.png"),receiver.position+Vector2(18,-12),Vector2(16,14))
  if sleeve:sleeve.set_meta("native_receipt",Evidence.COMP);visible_nodes.append(sleeve)
  var copy=attach(objects,"MeridianCopyReceiptAtReturn",art("res://assets/world/dressing/decor-folded-form.svg"),receiver.position+Vector2(21,-16),Vector2(10,8)) if Evidence.choice(state.g)=="shared" else objects.get_node_or_null("MeridianCopyReceiptAtReturn") as Sprite2D
  if copy:copy.visible=Evidence.choice(state.g)=="shared";copy.set_meta("native_receipt",Evidence.SHARED)
 return visible_nodes
static func manifest(world:Node,state,reduced:bool):
 var nodes=restore(world,state)
 if reduced or nodes.is_empty():return
 var tween=world.create_tween().set_parallel(true)
 for n in nodes:
  if not is_instance_valid(n):continue
  var opacity=n.modulate.a;var scale=n.scale
  n.modulate.a=0.0;n.scale=scale*.62
  tween.tween_property(n,"modulate:a",opacity,.78).set_trans(Tween.TRANS_SINE)
  tween.tween_property(n,"scale",scale,.88).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
