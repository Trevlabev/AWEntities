extends RefCounted
# Deterministic, disposable puzzle state. Only host may file a successful finding.
static func start(p:Dictionary)->Dictionary:
 return {"step":0,"mask":int(p.get("initial",0)),"seen":[],"log":[],"solved":false,"tries":0}
static func available(p:Dictionary,map_id:String,point:String,flags:Dictionary,known:Array)->bool:
 return p.map==map_id and p.point==point and p.flags.all(func(f):return flags.get(f,false)) and p.get("records",[]).all(func(r):return known.has(r))
static func act(p:Dictionary,s:Dictionary,i:int)->Dictionary:
 var n=s.duplicate(true)
 if n.solved or i<0 or i>=p.actions.size():return n
 n.tries+=1
 n.log.append(i)
 var mode=str(p.mode)
 match mode:
  "sequence","route","echo":
   var expected:Array=p.solution
   if i==int(expected[n.step]):n.step+=1
   else:n.step=1 if i==int(expected[0]) else 0
   n.solved=n.step==expected.size()
  "toggle","mirror","balance":
   n.mask=n.mask ^ int(p.effects[i])
   n.solved=n.mask==int(p.target)
  "observe":
   if not n.seen.has(i):n.seen.append(i)
   n.solved=p.solution.all(func(k):return n.seen.has(int(k)))
  "compare":
   if i==int(p.solution[0]):n.solved=true
 return n
static func readout(p:Dictionary,s:Dictionary)->String:
 if s.solved:return str(p.result)
 if p.mode in ["toggle","mirror","balance"]:
  var bits=[]
  for j in range(int(p.get("width",4))):bits.append("●" if (s.mask & (1<<j))!=0 else "○")
  return "  ".join(bits)+"   / target "+str(p.target_display)
 if p.mode=="observe":return "Readings collected: "+str(s.seen.size())+" / "+str(p.solution.size())
 if p.mode=="compare":return "Compare the claims against the observed evidence."
 return "Confirmed steps: "+str(s.step)+" / "+str(p.solution.size())
