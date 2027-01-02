extends RefCounted
## Actual cable-reel obstacle preserves footprint and all native collision.
## The mandatory Chapter II comparison owns phase. Existing saves project
## the stable aftermath without replaying or falsely filing a new witness.
const ALTERED="res://assets/world/dressing/ridge-cable-reel-divergent.png"
const ORIGINAL="res://assets/world/dressing/forest-cable-reel.png"
const PATCH="res://assets/materialis-iii/residues/astral_fracture_patch.webp"
const SHADER=preload("res://scripts/RidgeMaterialSeam.gdshader")
static var cached:Texture2D
static func ready(g:Dictionary)->bool:
 return g.get("map","")=="broadcast_ridge" and g.get("deadAirChapter",{}).get("phase","idle") in ["verified","manifested","resolved","closed"]
static func altered()->Texture2D:
 if cached!=null:return cached
 if ResourceLoader.exists(ALTERED):cached=load(ALTERED)
 elif FileAccess.file_exists(ALTERED):
  var im=Image.new()
  if im.load_png_from_buffer(FileAccess.get_file_as_bytes(ALTERED))==OK:cached=ImageTexture.create_from_image(im)
 return cached
static func reel(world:Node)->Sprite2D:
 return world.get_node_or_null("Objects/Obstacle_13") as Sprite2D
static func residue(world:Node,n:Sprite2D)->Sprite2D:
 var parent=world.get_node("FloorDetails")
 var patch=parent.get_node_or_null("RidgeCableMineralSeam") as Sprite2D
 if patch==null:
  var tex=load(PATCH) as Texture2D
  if tex==null:return null
  patch=Sprite2D.new();patch.name="RidgeCableMineralSeam";patch.texture=tex;patch.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  patch.position=n.position+Vector2(6,5);patch.scale=Vector2(49,34)/tex.get_size();parent.add_child(patch)
  patch.set_meta("phase_authority","deadAirChapter.verified")
 return patch
static func restore(world:Node,state)->void:
 if not ready(state.g):return
 var n=reel(world);var tex=altered()
 if n==null or tex==null:return
 if n.get_meta("ridge_witness_animating",false):return
 if not n.has_meta("ridge_original"):
  n.set_meta("ridge_original",n.texture);n.set_meta("ridge_original_material",n.material)
 n.texture=tex
 n.set_meta("ridge_material_state","divergent")
 var patch=residue(world,n)
 if patch:patch.modulate.a=.88
static func finish(n:Sprite2D,tex:Texture2D):
 if not is_instance_valid(n):return
 n.texture=tex;n.material=n.get_meta("ridge_original_material") if n.has_meta("ridge_original_material") else null;n.set_meta("ridge_witness_animating",false);n.set_meta("ridge_material_state","divergent")
static func unfold(world:Node,state,reduced:bool)->bool:
 if not ready(state.g):return false
 var n=reel(world);var tex=altered()
 if n==null or tex==null:return false
 restore(world,state)
 if reduced:return true
 var source=n.get_meta("ridge_original") as Texture2D
 if source==null:source=load(ORIGINAL)
 if source.get_size()!=tex.get_size():finish(n,tex);return true
 n.texture=source;var mat=ShaderMaterial.new();mat.shader=SHADER;mat.set_shader_parameter("changed",tex);mat.set_shader_parameter("progress",0.0);n.material=mat
 n.set_meta("ridge_witness_animating",true)
 var t=world.create_tween().set_parallel(true)
 t.tween_method(func(v):if is_instance_valid(n) and n.material==mat:mat.set_shader_parameter("progress",v),0.0,1.0,1.45)
 var patch=residue(world,n)
 if patch:
  patch.modulate.a=0.0;t.tween_property(patch,"modulate:a",.88,1.25).set_delay(.2)
 t.chain().tween_callback(finish.bind(n,tex))
 return true
