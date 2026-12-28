extends RefCounted
# First contact is observation, never a prerequisite or a forced acquisition.
const PROFILES={
 "AWE-001":{"title":"Whisplet","affinity":"Memetic","prompt":"Two tiny voices overlap in the chamber. What happens if you give one room to answer?","options":{"listen":{"label":"STAY QUIET","text":"The smaller voice waits. When you stay quiet, it finishes a breath in its own rhythm. Whisplet can distinguish silence from refusal."},"echo":{"label":"ECHO ITS TAP","text":"You echo the three taps on the rail. Whisplet answers with a new rhythm. It is starting a conversation rather than copying a command."}}},
 "AWE-004":{"title":"Motif","affinity":"Patterned","prompt":"Its shell turns when your reflection moves. Try changing the pattern, or let it settle.","options":{"wait":{"label":"HOLD STILL","text":"Motif stops mirroring you. A new ring appears on its own shell, slowly turning the other way. It makes a pattern of its own."},"trace":{"label":"TRACE A SPIRAL","text":"You trace a spiral on the glass. Motif unfolds a tiny mirrored spiral of light, then folds it into its shell. It can transform a repeated pattern."}}},
 "AWE-007":{"title":"Facet","affinity":"Astral","prompt":"One corner of the enclosure reflects a shape that isn't inside it. Can you find a common angle?","options":{"reflect":{"label":"MOVE THE REFLECTOR","text":"Facet aligns with the reflected corner. For one breath both shapes occupy the same angle. A shared reference can open a path."},"angle":{"label":"CHANGE YOUR ANGLE","text":"You step to the side. Facet stays visible in both places, then turns toward you. It is choosing a position, not teleporting at random."}}}
}
static func record_id(id:String,choice:String)->String:return "starter-contact-"+id+"-"+choice
static func choice(c:Dictionary,id:String)->String:
 if not PROFILES.has(id):return ""
 for key in PROFILES[id].options:
  if c.observations.has(record_id(id,key)):return key
 return ""
static func register_records(data:Dictionary):
 for id in PROFILES:
  for key in PROFILES[id].options:
   var r=PROFILES[id].options[key]
   var x=5 if id=="AWE-001" else 10 if id=="AWE-004" else 15
   var k=record_id(id,key);data.environmentStories[k]={"id":k,"map":"lab","x":x,"y":4,"title":PROFILES[id].title+" / first contact","text":r.text,"asset":id+"-front"}
static func valid(c:Dictionary)->bool:
 for id in PROFILES:
  var hits=0
  for choice_id in PROFILES[id].options:
   var n=c.observations.count(record_id(id,choice_id));hits+=n
   if n>0 and (not c.visited.has("lab") or not c.research.has(id) or int(c.research[id].get("level",0))<1):return false
  if hits>1:return false
 return true
