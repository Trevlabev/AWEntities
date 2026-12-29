extends RefCounted
const Anomaly=preload("res://coherence/PARADOX/runtime/AnomalyRules.gd")
const Capability=preload("res://coherence/PASSAGE/runtime/CapabilityRules.gd")
const Conversation=preload("res://coherence/CONSEQUENCE/runtime/ConsequenceRules.gd")
const Relation=preload("res://coherence/SYMBIOSIS/runtime/RelationshipRules.gd")
var puzzles:Array=[]
var sites:Array=[]
var cases:Array=[]
var relationships:Dictionary={}
func read(path:String):
 return JSON.parse_string(FileAccess.get_file_as_string("res://coherence/"+path))
func configure():
 puzzles=read("PARADOX/runtime/puzzles.json");sites=read("PASSAGE/runtime/sites.json");cases=read("CONSEQUENCE/runtime/cases.json");relationships=read("SYMBIOSIS/runtime/interactions.json")
static func empty()->Dictionary:return {"findings":{},"conversations":{},"relationships":{}}
func offers(ledger:Dictionary,map_id:String,point:String,flags:Dictionary,known:Array,party:Array,entities:Dictionary,near_and_available:bool,busy:bool)->Array:
 if not near_and_available or busy:return []
 var out=[]
 for p in puzzles:
  if not ledger.findings.has(p.id) and Anomaly.available(p,map_id,point,flags,known):out.append({"kind":"puzzle","id":p.id,"title":p.title})
 for s in sites:
  if not ledger.findings.has(s.id) and Capability.can_survey(s,map_id,point,flags,party,entities,busy):out.append({"kind":"survey","id":s.id,"title":s.title})
 for c in cases:
  if not Conversation.offer(c,ledger.conversations,map_id,point,flags,known).is_empty():out.append({"kind":"conversation","id":c.id,"title":c.title})
 return out
func file_puzzle(ledger:Dictionary,id:String,inputs:Array,map_id:String,point:String,flags:Dictionary,known:Array,eligible:bool)->Dictionary:
 if not eligible or inputs.size()>256 or ledger.findings.has(id):return {}
 var defs=puzzles.filter(func(p):return p.id==id)
 if defs.size()!=1:return {}
 var p=defs[0]
 if not Anomaly.available(p,map_id,point,flags,known):return {}
 var state=Anomaly.start(p)
 for i in inputs:
  if state.solved or not (i is int or i is float) or int(i)!=i or i<0 or i>=p.actions.size():return {}
  state=Anomaly.act(p,state,int(i))
 if not state.solved:return {}
 var out=ledger.duplicate(true);out.findings[id]={"kind":"puzzle","inputs":inputs.map(func(i):return int(i))}
 return out
func file_survey(ledger:Dictionary,id:String,index:int,map_id:String,point:String,flags:Dictionary,party:Array,entities:Dictionary,eligible:bool)->Dictionary:
 if not eligible or ledger.findings.has(id):return {}
 var defs=sites.filter(func(p):return p.id==id)
 if defs.size()!=1:return {}
 var r=Capability.survey(defs[0],map_id,point,flags,party,entities,false,index)
 if r.is_empty():return {}
 var out=ledger.duplicate(true);out.findings[id]={"kind":"survey","species":r.species}
 return out
func valid(ledger:Variant,units:Array,entities:Dictionary)->bool:
 if not ledger is Dictionary or ledger.size()!=3:return false
 for k in ["findings","conversations","relationships"]:
  if not ledger.get(k) is Dictionary:return false
 if not Conversation.valid(ledger.conversations,cases):return false
 # Validate stored finding by replay, not by a claimed solved boolean.
 for id in ledger.findings:
  var r=ledger.findings[id]
  if not id is String or not r is Dictionary or r.size()!=2:return false
  if r.get("kind")=="puzzle":
   var defs=puzzles.filter(func(p):return p.id==id)
   if defs.size()!=1 or not r.get("inputs") is Array or r.inputs.size()>256:return false
   var p=defs[0];var s=Anomaly.start(p)
   for i in r.inputs:
    if s.solved or not (i is int or i is float) or int(i)!=i or i<0 or i>=p.actions.size():return false
    s=Anomaly.act(p,s,int(i))
   if not s.solved:return false
  elif r.get("kind")=="survey":
   var defs=sites.filter(func(p):return p.id==id)
   if defs.size()!=1 or not entities.has(r.get("species","")):return false
   if not entities[r.species].affinities.any(func(a):return defs[0].affinities.has(a)):return false
  else:return false
 for sid in ledger.relationships:
  var entry=ledger.relationships[sid]
  if not sid is String or not entry is Dictionary or entry.size()!=2 or not entry.get("actions") is Array or not entry.get("peers") is Array:return false
 if not Relation.valid(ledger.relationships,units,relationships):return false
 # A specimen may evolve after an observation. Validate against its immutable
 # family rather than revoking legitimate earlier interactions on evolution.
 var roster=Relation.roster(units)
 for sid in ledger.relationships:
  var current=roster[sid]
  if not entities.has(current):return false
  var family=entities[current].family
  var compatible=relationships.species.keys().filter(func(id):return entities.has(id) and entities[id].family==family)
  for action in ledger.relationships[sid].actions:
   if not compatible.any(func(id):return relationships.species[id].likes.has(action)):return false
  for peer in ledger.relationships[sid].peers:
   var other=roster[peer]
   if not entities.has(other):return false
   var peer_family=entities[other].family
   if not relationships.pairs.any(func(pair):return (compatible.has(pair[0]) and entities[pair[1]].family==peer_family) or (compatible.has(pair[1]) and entities[pair[0]].family==peer_family)):return false
 return true
