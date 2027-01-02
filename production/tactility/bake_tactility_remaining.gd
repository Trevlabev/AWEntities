extends SceneTree
func _initialize():
 for s in ["room08","radio","chorus"]:
  var source="res://assets/ritual-live/tactility-"+s+"-live.glb"
  var d=GLTFDocument.new();var st=GLTFState.new()
  assert(d.append_from_file(ProjectSettings.globalize_path(source),st)==OK)
  var n=d.generate_scene(st)
  for a in n.find_children("*","AnimationPlayer",true,false):a.stop()
  var p=PackedScene.new();assert(p.pack(n)==OK)
  var o=source.trim_suffix(".glb")+".scn";assert(ResourceSaver.save(p,o)==OK)
  print(s," ",n.find_children("*","MeshInstance3D",true,false).size()," meshes baked ",FileAccess.get_file_as_bytes(o).size())
  n.free()
 quit()
