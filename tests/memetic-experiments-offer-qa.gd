extends SceneTree
const D=preload("res://scripts/MemeticDomain.gd")
var failures=0
var checks=0
func ck(ok:bool, message:String):
 checks+=1
 if ok:print("PASS ",message)
 else:failures+=1;printerr("FAIL ",message)
func has_action(g:Dictionary,id:String,action:String)->bool:
 return D.offer(g,id).get("options",[]).any(func(option):return option[1]==action)
func context(row:Dictionary)->Dictionary:
 return {"map":row.map,"visited":[row.map],"observations":[row.receipts[0],row.receipts[1]],"deadAirChapter":{"phase":"closed","relay":{"phase":"verified"}}}
func _initialize():
 for row in D.content().stages:
  if not row.id in ["studio","archive","chamber"]:continue
  var g=context(row)
  ck(not has_action(g,row.points[2],"memetic_commit"),row.id+" cannot open merely by reading both sources")
  if row.id=="studio":
   ck(has_action(g,row.points[2],"memetic_speak_dark"),"studio gives concrete counterprediction at microphone")
   ck(not has_action(g,row.points[1],"memetic_verify_transcript"),"independent transcript cannot be verified before utterance")
   g.observations.append("memetic_trial_studio_spoken")
   ck(has_action(g,row.points[1],"memetic_verify_transcript"),"record actual changed transcript at independent station")
   g.observations.append("memetic_trial_studio_verified")
  else:
   var act="memetic_seal_tape" if row.id=="archive" else "memetic_isolate_receiver"
   for i in range(2):
    ck(has_action(g,row.points[i],act),row.id+" source "+str(i)+" has specific physical operation")
    g.observations.append("memetic_trial_"+row.id+"_"+str(i))
    ck(not has_action(g,row.points[i],act),"completed physical operation cannot repeat")
    if i==0:ck(not has_action(g,row.points[2],"memetic_commit"),"one channel unsafe")
  ck(has_action(g,row.points[2],"memetic_commit"),row.id+" verified trial allows native commit")
  g.observations=[row.receipts[0],row.receipts[1],row.receipts[2]]
  ck(D.valid(g) and not has_action(g,row.points[2],"memetic_commit"),row.id+" legacy committed save remains valid")
 print("MEMETIC EXPERIMENT OFFERS ",checks-failures,"/",checks)
 quit(int(failures>0))
