extends RefCounted
# Reusable deterministic scripted encounter cadence. Configuration supplies
# read/defend/release cues; State commits turns, damage, PP and rewards.
static func fresh()->Dictionary:return {"cycles":0,"chain":0}
static func count(cadence:Array)->int:return cadence.size()
static func current(cadence:Array,b:Dictionary,record:Dictionary)->Dictionary:
 var cycle=mini(int(record.cycles),cadence.size()-1)
 var phase=int(b.turn)%cadence[cycle].size()
 return cadence[cycle][phase]
static func expected(cadence:Array,b:Dictionary,record:Dictionary)->String:
 return "RELEASE" if int(record.cycles)>=cadence.size() else str(current(cadence,b,record).action)
static func advance(cadence:Array,b:Dictionary,record:Dictionary,move:String):
 if int(record.cycles)>=cadence.size():return
 var cycle=cadence[int(record.cycles)]
 var phase=int(b.turn)%cycle.size()
 var step=cycle[phase];var valid_move=move==step.action or move in step.get("alternatives",[])
 if valid_move and int(record.chain)==phase:
  record.chain+=1
  if int(record.chain)==cycle.size():record.cycles+=1;record.chain=0
 else:record.chain=0
static func plan(cadence:Array,b:Dictionary,record:Dictionary)->Dictionary:
 var step=current(cadence,b,record)
 return {"kind":step.intent,"move":step.get("move",""),"caption":step.caption,"factor":0.8 if step.intent=="attack" else 0.0}
