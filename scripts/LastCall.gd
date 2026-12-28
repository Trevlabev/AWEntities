extends RefCounted
# A complete, branching authored field incident. State owns all commits; this
# module defines scene topology, prerequisites and deterministic encounter grammar.
const Cadence=preload("res://scripts/EncounterCadence.gd")
static var _definition:Dictionary={}
static func definition()->Dictionary:
 if _definition.is_empty():_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/last-call.json"))
 return _definition
const GORGE="listening_gorge"
const VAULT="listening_vault"
const CELL_ROUTES={"ground":[Vector2i(8,9),Vector2i(8,10),Vector2i(8,11)],"echo":[Vector2i(21,9),Vector2i(21,10),Vector2i(21,11)]}
const POINTS=["lastcall-merrin","lastcall-wire","lastcall-log","lastcall-ground","lastcall-echo","lastcall-memory","lastcall-console","lastcall-carrier","lastcall-record"]
static func fresh()->Dictionary:
 return {"accepted":false,"wire":false,"log":false,"route":null,"memory":false,"console":false,"outcome":null,"choice":null,"reported":false}
static func is_map(id:String)->bool:return id in [GORGE,VAULT]
static func route_cells(record:Dictionary)->Array:return CELL_ROUTES.get(record.get("route"),[])
static func extra_cell(c:Dictionary,map_id:String,pos:Vector2i)->bool:
 return map_id==GORGE and route_cells(c.get("lastCall",fresh())).has(pos)
static func valid(c:Dictionary)->bool:
 var r=c.get("lastCall")
 if not r is Dictionary or r.size()!=fresh().size():return false
 for k in ["accepted","wire","log","memory","console","reported"]:
  if not r.get(k) is bool:return false
 if r.route!=null and r.route not in ["ground","echo"]:return false
 if r.outcome!=null and r.outcome not in ["release","overpower"]:return false
 if r.choice!=null and r.choice not in ["keep","erase"]:return false
 if not c.get("visited") is Array or not c.get("observations") is Array:return false
 if r.accepted and (not c.flags.get("deployed",false) or not c.visited.has("relay") or c.party.is_empty()):return false
 for k in ["wire","log","memory","console"]:
  if c.observations.count("lastcall-"+k)!=(1 if r[k] else 0):return false
 if (r.wire or r.log) and (not r.accepted or not c.visited.has(GORGE)):return false
 if r.route!=null and not (r.wire and r.log):return false
 if (r.memory or r.console) and (r.route==null or not c.visited.has(VAULT)):return false
 if r.outcome!=null and not (r.memory and r.console):return false
 if (r.choice!=null or r.reported) and (r.outcome==null or r.choice==null or not r.reported):return false
 if c.visited.has(GORGE) and not r.accepted:return false
 if c.visited.has(VAULT) and r.route==null:return false
 var b=c.get("battle")
 if b is Dictionary and b.get("kind")=="last_call":
  if c.map!=VAULT or r.outcome!=null or not r.memory or not r.console or not b.get("trainer",false) or not b.get("enemy") is Dictionary or b.enemy.get("id")!="AWE-039":return false
  var p=b.get("last_call")
  if not p is Dictionary or p.size()!=2:return false
  for key in ["cycles","chain"]:
   var v=p.get(key)
   if not (v is int or v is float) or int(v)!=v or v<0 or v>2:return false
  if p.cycles>int(int(b.turn)/3.0) or p.chain>int(b.turn)%3:return false
 elif b is Dictionary and b.has("last_call"):return false
 return true
static func available(c:Dictionary,id:String)->bool:
 var r=c.lastCall
 if id=="lastcall-merrin":return c.flags.get("deployed",false)
 if id=="lastcall-carrier":return r.outcome==null
 if id=="lastcall-record":return r.outcome!=null
 return r.accepted
static func objective(c:Dictionary)->String:
 var r=c.lastCall
 if not r.accepted:return "Speak to Merrin at Relay 06."
 if r.reported:return "The last call is resolved. Merrin has made a choice."
 if r.outcome!=null:return "Return to Merrin at Relay 06."
 if not r.wire or not r.log:return "Compare the severed line and the watch log in the gorge."
 if r.route==null:return "Choose: ground the signal or follow its echo."
 if not r.memory or not r.console:return "Examine the memory tape and the receiver in the vault."
 return "Approach the carrier. Listen, withstand and reconcile the signal."
static func objectives(c:Dictionary,map_id:String)->Array:
 var r=c.lastCall
 match map_id:
  "relay":return ["lastcall-merrin"] if not r.accepted or (r.outcome!=null and not r.reported) else []
  GORGE:
   if r.outcome!=null:return []
   var ids=[]
   if not r.wire:ids.append("lastcall-wire")
   if not r.log:ids.append("lastcall-log")
   if r.wire and r.log and r.route==null:ids.append_array(["lastcall-ground","lastcall-echo"])
   return ids
  VAULT:
   if r.outcome!=null:return ["lastcall-record"]
   var ids=[]
   if not r.memory:ids.append("lastcall-memory")
   if not r.console:ids.append("lastcall-console")
   if r.memory and r.console:ids.append("lastcall-carrier")
   return ids
 return []
# The carrier's three-phase cadence telegraphs different tactical operations.
# Two correctly executed complete cycles give a nonviolent release opportunity.
static func battle_fresh()->Dictionary:return Cadence.fresh()
static func expected(b:Dictionary)->String:return Cadence.expected(definition().encounter.cadence,b,b.last_call)
static func advance(b:Dictionary,move:String):Cadence.advance(definition().encounter.cadence,b,b.last_call,move)
static func plan(b:Dictionary)->Dictionary:return Cadence.plan(definition().encounter.cadence,b,b.last_call)
static func damage_factor(b:Dictionary,route:String)->float:
 return definition().encounter.vulnerability if int(b.turn)%3==2 else definition().routes[route].damage_during_pulse
