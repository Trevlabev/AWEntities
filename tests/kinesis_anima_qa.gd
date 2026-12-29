extends SceneTree
var checks=0
var fails=0
func ck(v:bool,msg:String):
 checks+=1
 if not v:fails+=1;push_error(msg)
 else:print("PASS "+msg)
func _initialize():call_deferred("run")
func run():
 if not ck_bank():quit(1);return
 print("KINESIS ANIMA ",checks," checks; ",fails," failures");quit(1 if fails else 0)
func ck_bank()->bool:
 if not ResourceLoader.exists("res://scripts/KinesisMotionBank.gd"):
  ck(false,"missing original motion bank integration");return false
 var bank=load("res://scripts/KinesisMotionBank.gd").new()
 for i in range(1,10):
  var id="AWE-%03d"%i
  for side in ["front","back"]:
   var expected_size:Vector2=Vector2.ZERO
   for action in ["idle","anticipation","attack","hit","recovery","manifestation","charge","guard","bind_reaction","victory","collapse","prior_idle","prior_attack","prior_hit"]:
    ck(bank.has_motion(id,side,action),id+" "+side+" "+action)
    var t=bank.frame(id,side,action,0.0,false)
    if t==null:ck(false,"missing frame "+id);continue
    if expected_size==Vector2.ZERO:expected_size=t.get_size()
    ck(t.get_size()==expected_size,"stable action crop "+id+" "+side)
    var last=bank.frame(id,side,action,.99,false)
    ck(last!=null and t.region!=last.region,"distinct action frames "+action)
    var record=bank.action_record(id,side,action)
    var n=int(record.frames)
    var loop=bool(record.loop)
    ck(bank.frame_index(id,side,action,1.02,false)==(0 if loop else n-1),"bounded repeat "+action)
    ck(bank.frame_index(id,side,action,.6,true)==0,"reduced motion stable "+action)
    ck(bank.cached_sheets()<=8,"bounded active sheet cache")
 ck(bank.frame("AWE-151","front","idle",0.0,false)==null,"unknown species falls back")
 return true
