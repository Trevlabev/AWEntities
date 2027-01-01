extends SceneTree
const M=preload("res://scripts/MorrowcallVisual.gd")
const K=preload("res://scripts/KinesisMotionBank.gd")
var pass_count=0
var fail_count=0
func ck(ok:bool,label:String):
 if ok:pass_count+=1;print("PASS ",label)
 else:fail_count+=1;printerr("FAIL ",label)
func _initialize():call_deferred("run")
func run():
 var visual=M.new()
 var previous:Texture2D=null
 var max_sheets=0
 for p in [1,2,3]:
  for action in ["idle","anticipation","attack","hit","recovery","collapse"]:
   var first=visual.frame(p,action,0.0)
   var last=visual.frame(p,action,.99)
   ck(first!=null and last!=null and first!=last,"actual "+str(p)+" "+action+" authored terminal pose")
   max_sheets=maxi(max_sheets,visual.sheets.size())
  if p==1:previous=visual.frame(p,"idle",0.0)
  ck(visual.sheets.size()<=6,"retains at most current form's six actual atlases")
 ck(previous!=null and previous.get_size().x>0,"previous view remains valid during authored transition")
 ck(visual.has_method("reset"),"explicit battle teardown releases boss banks")
 var k=K.new()
 ck(k.has_method("progress_seconds"),"authored clip duration mapped from normalized phase")
 if k.has_method("progress_seconds"):
  for id in ["AWE-001","AWE-099","AWE-100"]:
   for side in ["front","back"]:
    for action in ["anticipation","attack","recovery"]:
     var record=k.action_record(id,side,action)
     var mid=k.progress_seconds(id,side,action,.5)
     var end=k.progress_seconds(id,side,action,.999)
     ck(k.frame_index(id,side,action,mid)==int(record.frames)/2 and k.frame_index(id,side,action,end)==int(record.frames)-1,"complete stage timing "+id+" / "+side+" / "+action)
 if visual.has_method("reset"):
  visual.reset();ck(visual.sheets.is_empty() and visual.frames.is_empty(),"teardown releases owned caches")
 print("MAX SHEETS ",max_sheets)
 print("BOSS MOTION BUDGET ",pass_count,"/",pass_count+fail_count);quit(int(fail_count>0))
