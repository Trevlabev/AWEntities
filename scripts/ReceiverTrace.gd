extends RefCounted
# A physical optional investigation of an already-authored personal record.
# These observations do not grant the object, case evidence or clearance.
const RECORDS=["receiver-trace-start","receiver-trace-echo","receiver-trace-found"]
const TARGETS=[Vector2i(27,6),Vector2i(28,7),Vector2i(29,8)]
const TITLES=["A carrier without power","An interrupted signature","The location of the original"]
const TEXTS=[
 "The unplugged receiver repeats an outgoing signal. Its origin is somewhere off the road, not in the receiver.",
 "The trace under the gravel leads away from the receiver. It repeats an interrupted signature rather than a complete call.",
 "The last trace ends beside a folded carbon copy. The original can be recovered without retransmitting the call."
]
const FAMILY={
 "Memetic":["isolates one pulse from the background","answers the interrupted cadence without copying the voice","lets the final echo fade against the paper"],
 "Patterned":["separates the repeated waveform from the rain","follows the broken repetition in the gravel","completes the pattern at the edge of the paper"],
 "Astral":["aligns the receiver with its displaced reflection","holds two overlapping positions together","brings the displaced edge of the paper into alignment"]
}
static func stage(c:Dictionary)->int:
 var n=0
 for id in RECORDS:
  if not c.observations.has(id):break
  n+=1
 return n
static func register_records(data:Dictionary):
 for i in range(RECORDS.size()):
  var key=RECORDS[i];var p=TARGETS[i]
  data.environmentStories[key]={"id":key,"map":"road","x":p.x,"y":p.y,"title":TITLES[i],"text":TEXTS[i],"asset":"decor-folded-form" if i==2 else "map-console"}
static func valid(c:Dictionary)->bool:
 var n=stage(c)
 for i in range(RECORDS.size()):
  if c.observations.count(RECORDS[i])!=(1 if i<n else 0):return false
 return n==0 or (c.flags.get("deployed",false) and c.visited.has("road") and c.get("rheaCase",{}).get("offered",false) and not c.party.is_empty())
