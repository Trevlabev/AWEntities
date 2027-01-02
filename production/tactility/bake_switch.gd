extends SceneTree
func _initialize():
 var source="res://assets/ritual-live/tactility-return-switch-live.glb"
 var d=GLTFDocument.new()
 var s=GLTFState.new()
 assert(d.append_from_file(ProjectSettings.globalize_path(source),s)==OK)
 var n=d.generate_scene(s)
 for p in n.find_children("*","Node3D",true,false):
  if str(p.name).begins_with("Reflection") or str(p.name).begins_with("RIT_"):print("NODE ",p.name," ",p.position)
 for a in n.find_children("*","AnimationPlayer",true,false):a.stop()
 var mirror=n.find_child("Mirror",true,false) as Node3D
 assert(mirror!=null)
 var image=Image.load_from_file("res://assets/ritual-live/tactility-platform-reflection.png")
 assert(image!=null and not image.is_empty())
 var reveal=MeshInstance3D.new();reveal.name="PlatformInReflection"
 var panel=PlaneMesh.new();panel.size=Vector2(1.55,.63);reveal.mesh=panel
 var surface=StandardMaterial3D.new();surface.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 surface.albedo_texture=ImageTexture.create_from_image(image);surface.albedo_color=Color(.83,.91,.93)
 reveal.material_override=surface
 mirror.add_child(reveal);reveal.owner=n;reveal.position=Vector3(0,.103,0);reveal.visible=false
 var p=PackedScene.new();assert(p.pack(n)==OK)
 var o=source.trim_suffix(".glb")+".scn";assert(ResourceSaver.save(p,o)==OK)
 print("BAKED ",o," ",FileAccess.get_file_as_bytes(o).size())
 n.free();quit()
