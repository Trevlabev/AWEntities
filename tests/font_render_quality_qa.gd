extends SceneTree
func _initialize():
 var ok=true
 for face in ["BarlowCondensed-Bold","DMMono-Regular","DMSans-Regular"]:
  var f=load("res://assets/ui/fonts/"+face+".ttf")
  var msdf=f is FontFile and f.multichannel_signed_distance_field
  if msdf:print("PASS "+face+" imported as scalable distance field")
  else:push_error("FAIL "+face+" imported without scalable distance field");ok=false
 quit(0 if ok else 1)
