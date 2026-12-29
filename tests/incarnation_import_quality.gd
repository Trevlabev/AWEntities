extends SceneTree
func _initialize():
 var dirs=["res://assets/synthesis/persona/expressions","res://assets/incarnation/ritual","res://coherence/ADVERSARY/assets"]
 var checked=0;var samples=0;var alpha_errors=0;var opaque=0;var rgb_total=0.0;var max_mean=0.0
 for dir in dirs:
  for file in DirAccess.get_files_at(dir):
   if not file.ends_with(".webp"):continue
   var path=dir+"/"+file
   var source=Image.load_from_file(path)
   var t=ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
   if source==null or t==null:push_error("Missing "+path);quit(1);return
   var imported=t.get_image()
   if imported.get_size()!=source.get_size():push_error("Size mismatch "+path);quit(1);return
   source.convert(Image.FORMAT_RGBA8);imported.convert(Image.FORMAT_RGBA8)
   var a=source.get_data();var b=imported.get_data();var n=0;var err=0.0
   for i in range(0,a.size(),4*37):
    samples+=1
    if a[i+3]!=b[i+3]:alpha_errors+=1
    if a[i+3]>128:
     n+=1;err+=abs(int(a[i])-int(b[i]))+abs(int(a[i+1])-int(b[i+1]))+abs(int(a[i+2])-int(b[i+2]))
   var mean=err/maxf(1.0,float(n*3))
   if mean>3.0:print("COLOR REVIEW ",path," ",mean)
   max_mean=maxf(max_mean,mean);opaque+=n;rgb_total+=err;checked+=1
 print("INCARNATION IMPORT QUALITY ",checked," textures, ",samples," alpha samples, ",alpha_errors," alpha errors, mean opaque RGB error ",rgb_total/maxf(1.0,float(opaque*3))," maximum per-sheet ",max_mean)
 quit(0 if checked==58 and alpha_errors==0 and max_mean<=3.0 else 1)
