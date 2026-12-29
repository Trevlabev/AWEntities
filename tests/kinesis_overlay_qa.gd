extends SceneTree
var failures=0
var checks=0
func ck(ok:bool,msg:String):
 checks+=1
 if not ok:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 if not ResourceLoader.exists("res://scripts/KinesisOverlay.gd"):
  ck(false,"motion overlay mapper missing");quit(1);return
 var s=load("res://scripts/KinesisOverlay.gd")
 var d=JSON.parse_string(FileAccess.get_file_as_string("res://data/kinesis-iii-overlays.json"))
 for group in ["moves","exposure","experiments","projection","props","incarnation_ritual"]:
  for key in d[group]:
   var n=s.new();root.add_child(n)
   ck(n.configure(group,key,false,120.0),"actual imported overlay "+key)
   ck(n.texture!=null and n.texture is AtlasTexture,"exact atlas frame "+key)
   if n.texture!=null:
    var first=n.texture.region;n.elapsed=.5;n.update_frame()
    ck(n.texture.region!=first,"real frame progression "+key)
   n.queue_free()
   var fixed=s.new();root.add_child(fixed)
   ck(fixed.configure(group,key,true,120.0),"static reduced variant "+key)
   if fixed.texture!=null:
    var before=fixed.texture.region;fixed.elapsed=.3;fixed.update_frame();ck(fixed.texture.region==before,"reduced stays fixed")
   fixed.queue_free()
 var missing=s.new();ck(missing.configure("moves","missing",false,120.0)==false,"missing art does not block gameplay");missing.free()
 print("KINESIS OVERLAY ",checks," checks; ",failures," failures");quit(1 if failures else 0)
