extends RefCounted
## Match the established warm, aged illustrated world with material-specific
## matte finishes and subtle physical surface detail on imported 3D meshes.
## No extra runtime packages, no new gameplay state.
const ROOT="res://assets/ritual-live/surface-"
# Offline-baked scenes preserve meshes, component hierarchy and materials.
# Load a private scene resource for each modal; this avoids sharing mutable
# material RIDs or keeping inactive geometry resident. Surface maps alone
# are cached because they are immutable and only six small textures.
static var surface_textures:Dictionary={}
static func load_model(path:String)->Node3D:
 var packed:PackedScene=null
 var baked=path.trim_suffix(".glb")+".scn"
 if ResourceLoader.exists(baked,"PackedScene"):
  packed=ResourceLoader.load(baked,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
 if packed!=null:return packed.instantiate() as Node3D
 if ResourceLoader.exists(path,"PackedScene"):
  packed=ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
  if packed!=null:return packed.instantiate() as Node3D
 if FileAccess.file_exists(path):
  var doc=GLTFDocument.new();var gltf=GLTFState.new()
  if doc.append_from_buffer(FileAccess.get_file_as_bytes(path),"",gltf)==OK:
   return doc.generate_scene(gltf) as Node3D
 return null
static func apply(rig:Node3D):
 var textures=surface_textures
 var finished:Dictionary={}
 for node in rig.find_children("*","MeshInstance3D",true,false):
  var mesh=node as MeshInstance3D
  for i in range(mesh.mesh.get_surface_count()):
   var src=mesh.get_active_material(i)
   if not src is StandardMaterial3D:continue
   var name=src.resource_name.to_lower()
   var finish=""
   if "wood" in name or "mahogany" in name:finish="wood"
   elif "bakelite" in name or "phenolic" in name:finish="bakelite"
   elif "basalt" in name or "mineral" in name:finish="basalt"
   elif "upholstery" in name or "felt" in name:finish="fabric"
   elif "brass" in name or "steel" in name or "gunmetal" in name or "conductor" in name:finish="metal"
   elif "paper" in name or "ticket" in name and not "ink" in name:finish="paper"
   if finish.is_empty():continue
   var k=src.get_instance_id()
   if not finished.has(k):
    var mat=src.duplicate() as StandardMaterial3D
    mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    if not textures.has(finish):
     var path=ROOT+finish+".webp"
     if FileAccess.file_exists(path):
      var image=Image.new()
      if image.load_webp_from_buffer(FileAccess.get_file_as_bytes(path))==OK:
       image.generate_mipmaps();textures[finish]=ImageTexture.create_from_image(image)
     elif ResourceLoader.exists(path):
      var imported=load(path)
      if imported is Texture2D:textures[finish]=imported
    if textures.has(finish):
     mat.albedo_texture=textures[finish]
     mat.uv1_triplanar=true;mat.uv1_world_triplanar=false
     mat.uv1_scale=Vector3.ONE*(.8 if finish=="wood" else 1.8 if finish=="fabric" else 1.2)
     mat.uv1_triplanar_sharpness=3.0
    if finish=="bakelite":
     mat.albedo_color=mat.albedo_color.lerp(Color("#262827"),.80);mat.roughness=.64;mat.metallic=.04;mat.metallic_specular=.31
    elif finish=="wood":
     mat.albedo_color=mat.albedo_color.lerp(Color("#51443a"),.28);mat.roughness=.76;mat.metallic=.0;mat.metallic_specular=.23
    elif finish=="metal":mat.roughness=.58;mat.metallic_specular=.34
    elif finish=="basalt":mat.roughness=.72;mat.metallic_specular=.23
    finished[k]=mat
   mesh.set_surface_override_material(i,finished[k])
