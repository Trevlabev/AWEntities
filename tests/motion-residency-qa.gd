extends SceneTree
const Bank=preload("res://scripts/KinesisMotionBank.gd")
var failures=0
var checks=0
func _initialize():call_deferred("run")
func check(ok:bool,name:String):
 checks+=1
 if not ok:failures+=1;print("FAIL ",name)
func run():
 var b=Bank.new()
 var x=b.frame("AWE-001","front","idle",0.0)
 var y=b.frame("AWE-001","front","idle",0.0)
 var changed=b.frame("AWE-001","front","idle",0.3)
 check(x!=null and y==x,"same atlas and crop reuses immutable frame view")
 check(changed!=null and x.region!=changed.region,"distinct crop retains distinct frame view")
 b.reset()
 var roots:Array[Sprite2D]=[]
 var expected:Array[Texture2D]=[]
 var pairs:Array=[]
 # Keep more distinct canonical front/rear sheets in live views than the LRU
 # owns. Idle actors and a returning battle view can overlap across lifecycle.
 for id in ["AWE-001","AWE-004","AWE-007","AWE-081","AWE-082","AWE-099"]:
  for side in ["front","back"]:
   var n=Sprite2D.new();root.add_child(n);roots.append(n)
   var f=b.frame(id,side,"idle",0.0)
   check(f!=null,"real canonical atlas "+id+side)
   if f==null:quit(2);return
   n.texture=f;expected.append(f.atlas);pairs.append([id,side])
 check(b.cached_sheets()==8,"exact eight owned atlas slots")
 var started=Time.get_ticks_usec()
 var new_instances=0
 var iterations=8
 for t in range(iterations):
  for z in range(pairs.size()):
   var p=pairs[z];var n=roots[z];var old=n.texture as AtlasTexture
   var elapsed=(t+1)*.083
   var f=b.frame(p[0],p[1],"idle",elapsed)
   check(f!=null,"existing action remains renderable")
   if f==null:continue
   if f.atlas!=expected[z]:new_instances+=1
   check(f.atlas==expected[z],"resident sheet preserved")
   check(f.region.size==old.region.size and f.atlas.resource_path==expected[z].resource_path,"exact canonical crop and source")
   n.texture=f
   check(b.cached_sheets()<=8 and b.frame_views.size()<=8,"bounded LRU and crop ownership")
 var usec=Time.get_ticks_usec()-started
 for n in roots:n.queue_free()
 await process_frame
 b.reset();expected.clear()
 check(b.cached_sheets()==0 and b.frame_views.is_empty(),"reset releases owned sheets and frame views")
 var row=b.profiles["AWE-001"].views.front.actions.idle
 var real_path=row.path;row.path="res://nonexistent-motion-sheet.webp"
 check(b.has_motion("AWE-001","front","idle"),"missing primary still resolves supplied prior action")
 row.path=real_path
 check(b.action_record("AWE-001","front","idle").path==real_path,"restored original resolves without stale negative or fallback cache")
 print("MOTION_RESIDENCY ",{"clock_usec":usec,"frames":pairs.size()*iterations,"duplicate_atlas_instances":new_instances,"checks":checks,"failure":failures})
 quit(1 if failures else 0)
