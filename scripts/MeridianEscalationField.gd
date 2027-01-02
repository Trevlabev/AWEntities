extends RefCounted
## The actual Switchback survey cabin becomes a material receiver after the
## county trial. Preserve position, collision, base art and existing map.
const ORIGINAL="res://assets/world/survey-cabin.png"
const ALTERED="res://assets/world/dressing/switchback-cabin-divergent.png"
const SHADER=preload("res://scripts/RidgeMaterialSeam.gdshader")
const RECORD="meridian-switchback-trial"
const PATCH="res://assets/materialis-iii/residues/station_damp_patch.webp"
static var cached:Texture2D
static func ready(g:Dictionary)->bool:
 return g.get("map","")=="switchback_village" and g.get("observations",[]).has(RECORD)
static func cabin(world:Node)->Sprite2D:
 return world.get_node_or_null("Objects/Obstacle_1") as Sprite2D
static func altered()->Texture2D:
 if cached!=null:return cached
 if ResourceLoader.exists(ALTERED):cached=load(ALTERED)
 elif FileAccess.file_exists(ALTERED):
  var im=Image.new()
  if im.load_png_from_buffer(FileAccess.get_file_as_bytes(ALTERED))==OK:cached=ImageTexture.create_from_image(im)
 return cached
static func residue(world:Node,n:Sprite2D)->Sprite2D:
 var parent=world.get_node("FloorDetails")
 var patch=parent.get_node_or_null("MeridianCabinWetStep") as Sprite2D
 if patch==null:
  var tex=load(PATCH) as Texture2D
  if tex==null:return null
  patch=Sprite2D.new();patch.name="MeridianCabinWetStep";patch.texture=tex;patch.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  patch.position=n.position+Vector2(8,2);patch.scale=Vector2(54,27)/tex.get_size();parent.add_child(patch)
 return patch
static func restore(world:Node,state):
 if not ready(state.g):return
 var n=cabin(world);var tex=altered()
 if n==null or tex==null or n.get_meta("meridian_cabin_animating",false) or n.get_meta("meridian_cabin_pending",false):return
 if not n.has_meta("meridian_cabin_original"):
  n.set_meta("meridian_cabin_original",n.texture)
  n.set_meta("meridian_cabin_material",n.material)
 n.texture=tex;n.set_meta("meridian_cabin_state","substituted")
 var patch=residue(world,n)
 if patch:patch.modulate.a=.82
static func finish(n:Sprite2D,tex:Texture2D):
 if not is_instance_valid(n):return
 n.texture=tex;n.material=n.get_meta("meridian_cabin_material") if n.has_meta("meridian_cabin_material") else null
 n.set_meta("meridian_cabin_animating",false);n.set_meta("meridian_cabin_state","substituted")
static func unfold(world:Node,state,reduced:bool)->bool:
 if not ready(state.g):return false
 var pending=cabin(world)
 if pending!=null:pending.set_meta("meridian_cabin_pending",false)
 restore(world,state)
 var n=cabin(world);var tex=altered()
 if n==null or tex==null:return false
 if reduced:return true
 var source=n.get_meta("meridian_cabin_original") as Texture2D
 if source==null:source=load(ORIGINAL)
 if source==null or source.get_size()!=tex.get_size():finish(n,tex);return false
 n.texture=source
 var mat=ShaderMaterial.new();mat.shader=SHADER;mat.set_shader_parameter("changed",tex);mat.set_shader_parameter("progress",0.0);n.material=mat
 n.set_meta("meridian_cabin_animating",true)
 var t=world.create_tween().set_parallel(true)
 t.tween_method(func(v):if is_instance_valid(n) and n.material==mat:mat.set_shader_parameter("progress",v),0.0,1.0,2.2)
 var patch=residue(world,n)
 if patch:
  patch.modulate.a=0.0;t.tween_property(patch,"modulate:a",.82,1.4).set_delay(.5)
 t.chain().tween_callback(finish.bind(n,tex))
 return true

# Institutional consequences are not supernatural effects: the actual
# resident's mailbox carries a physical county notice until it is withdrawn.
const NOTICE_PATH="res://assets/world/dressing/alder-address-mailbox-notice.png"
const NOTICE="meridian-alder-service-hold"
const WITHDRAWN="meridian-alder-service-restored"
static var notice_cache:Texture2D
static func notice_texture()->Texture2D:
 if notice_cache!=null:return notice_cache
 if ResourceLoader.exists(NOTICE_PATH):notice_cache=load(NOTICE_PATH)
 elif FileAccess.file_exists(NOTICE_PATH):
  var im=Image.new()
  if im.load_png_from_buffer(FileAccess.get_file_as_bytes(NOTICE_PATH))==OK:notice_cache=ImageTexture.create_from_image(im)
 return notice_cache
static func mailbox(world:Node)->Sprite2D:
 return world.get_node_or_null("Objects/Point_alder-current-address") as Sprite2D
static func restore_notice(world:Node,state):
 if state.g.map!="alder_town":return
 var n=mailbox(world)
 if n==null:return
 var visible=state.g.observations.has(NOTICE) and not state.g.observations.has(WITHDRAWN)
 if visible:
  var tex=notice_texture()
  if tex==null:return
  if not n.has_meta("county_notice_base"):n.set_meta("county_notice_base",n.texture)
  n.texture=tex;n.set_meta("county_notice_state","posted")
 elif n.has_meta("county_notice_base"):
  n.texture=n.get_meta("county_notice_base");n.set_meta("county_notice_state","withdrawn")
