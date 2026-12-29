extends SceneTree
func _initialize():
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/kinesis-iii-anima.json"))
 var checked=0;var samples=0;var alpha_errors=0;var rgb_total=0.0;var opaque=0
 for id in manifest.species:
  for side in manifest.species[id].views:
   for action in manifest.species[id].views[side].actions:
    var r=manifest.species[id].views[side].actions[action]
    var source=Image.load_from_file(r.path)
    var t=ResourceLoader.load(r.path,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
    if source==null or t==null:push_error("Missing "+r.path);quit(1);return
    var derived=t.get_image()
    if derived.get_size()!=source.get_size():push_error("Size mismatch "+r.path);quit(1);return
    source.convert(Image.FORMAT_RGBA8);derived.convert(Image.FORMAT_RGBA8)
    var a=source.get_data();var b=derived.get_data()
    for i in range(0,a.size(),4*17):
     samples+=1
     if a[i+3]!=b[i+3]:alpha_errors+=1
     if a[i+3]>128:
      opaque+=1;rgb_total+=abs(int(a[i])-int(b[i]))+abs(int(a[i+1])-int(b[i+1]))+abs(int(a[i+2])-int(b[i+2]))
    checked+=1
 var rgb_error=rgb_total/maxf(1.0,float(opaque*3))
 print("ANIMA exact dimensions ",checked," sampled alpha pixels ",samples," mismatches ",alpha_errors," opaque RGB mean absolute error ",rgb_error)
 quit(0 if checked==252 and alpha_errors==0 and rgb_error<=3.0 else 1)
