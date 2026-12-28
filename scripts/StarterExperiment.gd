extends RefCounted
# Transient physical first-contact procedures. No research or party writes here.
# Input order, angle, and actual elapsed stillness determine completion.
const SEQUENCES={"echo":["tap_right","tap_left","tap_right"],"trace":["node_0","node_1","node_2","node_3","node_4"]}
const STILL_SECONDS=2.4
static func fresh(id:String,choice:String)->Dictionary:
 return {"id":id,"choice":choice,"progress":0,"index":0,"elapsed":0.0,"complete":false,"feedback":""}
static func action(t:Dictionary,input:String)->bool:
 if t.is_empty() or t.complete:return false
 var choice=str(t.choice)
 if SEQUENCES.has(choice):
  var seq=SEQUENCES[choice]
  if not seq.has(input):return false
  if input==seq[int(t.progress)]:
   t.progress+=1;t.feedback="A response. Keep going.";t.complete=t.progress==seq.size()
  else:
   t.progress=1 if input==seq[0] else 0;t.feedback="The pattern slipped. Try the first mark again."
  return true
 if choice=="reflect":
  match input:
   "rotate_left":t.index=posmod(int(t.index)-1,8);t.feedback=""
   "rotate_right":t.index=posmod(int(t.index)+1,8);t.feedback=""
   "align":
    t.complete=int(t.index)==2
    t.feedback="The corners agree." if t.complete else "Not quite. Rotate until the two edges coincide."
   _:return false
  return true
 if choice=="angle":
  match input:
   "step_left":t.index=maxi(0,int(t.index)-1);t.feedback=""
   "step_right":t.index=mini(2,int(t.index)+1);t.feedback=""
   "inspect":
    t.complete=int(t.index)==2
    t.feedback="Both silhouettes hold." if t.complete else "One silhouette is still missing. Move farther right."
   _:return false
  return true
 return false
static func tick(t:Dictionary,dt:float)->bool:
 if t.is_empty() or t.complete or not t.choice in ["listen","wait"] or not is_finite(dt) or dt<=0:return false
 t.elapsed=minf(STILL_SECONDS,float(t.elapsed)+minf(dt,.15));t.complete=float(t.elapsed)>=STILL_SECONDS
 return true
