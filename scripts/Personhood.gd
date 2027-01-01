extends RefCounted
## Presentation-only conversation history. State owns and saves this bounded record.
## No affinity, evidence, quest, reward, relationship or world mutation.
const MAX_SEEN=256
const MAX_INCIDENTS=10000
const GREETING_ROLES=["vale","officer","june"]
static func fresh()->Dictionary:
 return {"seen":[],"greetings":{},"blackouts":0}
static func integer(v)->bool:
 return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v))
static func valid_history(h,definition:Dictionary,data:Dictionary)->bool:
 if not h is Dictionary or h.size()!=3:return false
 if not h.get("seen") is Array or not h.get("greetings") is Dictionary or not integer(h.get("blackouts")):return false
 if h.seen.size()>MAX_SEEN or h.blackouts<0 or h.blackouts>MAX_INCIDENTS:return false
 for k in h.greetings:
  var v=h.greetings[k]
  if k not in GREETING_ROLES or not integer(v) or v<0 or v>1000000:return false
 var known={}
 for row in definition.get("topics",[]):known[row.id]=row.policy
 var unique={}
 for token in h.seen:
  if not token is String or token.length()>100 or unique.has(token):return false
  unique[token]=true
  var parts=token.split(":",false,1);var id=parts[0]
  if not known.has(id):return false
  match known[id]:
   "once":
    if parts.size()!=1:return false
   "evolution":
    if parts.size()!=2 or not data.entities.has(parts[1]):return false
   "blackout":
    if parts.size()!=2 or not parts[1].is_valid_int() or int(parts[1])<1 or int(parts[1])>int(h.blackouts):return false
   _:return false
 return true
static func gate(state,guard:String,role:String)->bool:
 var g=state.g;var before_motel=not g.visited.has("motel")
 var returned=bool(g.returnSpine.get("returned",false))
 var stage=str(g.returnSpine.get("artifact",""))
 var examined=stage in ["examined","socketed","bound"]
 var reunited=state.flag("darkReunited")
 var certified=state.flag("certification")
 match guard:
  "always":return true
  "orientation_predeploy":return state.flag("orientation") and g.orientationDebrief!=null and not state.flag("deployed")
  "base_whisplet","base_motif","base_facet":
   var info=state.personhood_starter()
   return not state.flag("deployed") and not info.is_empty() and info.base=={"base_whisplet":"AWE-001","base_motif":"AWE-004","base_facet":"AWE-007"}[guard]
  "starter_evolved":
   var info=state.personhood_starter()
   return not info.is_empty() and info.base!=info.current
  "astral_return":return returned and not reunited and (role!="vale" or stage=="recovered")
  "switch_examined":return returned and examined and not reunited and not g.visited.has("dark_street")
  "reunited":return reunited
  "debriefed":return reunited and g.liminalChapter.debrief
  "before_motel":return before_motel and (state.flag("deployed") if role=="officer" else state.flag("rival"))
  "blackout":return int(g.personhood.blackouts)>0
  "certified":return certified
  "resolved":return state.flag("resolved")
  "guests_missing":return state.flag("deployed") and not state.flag("resolved")
  "protected":return state.flag("resolved") and g.decision=="protect"
  "joint_lab":return g.map=="lab" and returned and stage=="examined" and not g.visited.has("dark_street")
  # New VESTIGIA topics are grounded in actual recovered records or decisions,
  # not elapsed time, unseen lore, speculative cosmology, or inferred origin.
  "appointment_record":return g.observations.has("vestigia-vst-r01")
  "fabula_mail_observed":return g.map=="reception" and state.flag("register") and not state.flag("deployed") and not reunited and g.observations.has("story-quality-misdirected-mail")
  "meridian_review":return returned and g.liminalChapter.astral_return
  "astral_archive_record":return returned and g.observations.has("vestigia-vst-r19")
  "after_protect":return state.flag("resolved") and g.decision=="protect"
  "after_monitor":return state.flag("resolved") and g.decision=="monitor"
  "after_secure":return state.flag("resolved") and g.decision=="secure"
  "key_relation":return state.flag("resolved") and bool(g.rituals.get("key",{}).get("bound",false))
  "station_recovery":return reunited and g.liminalChapter.debrief and g.liminalChapter.lost
  "future_return":return reunited and g.liminalChapter.debrief and bool(g.returnSpine.get("future",false))
  "witness_held":return state.EpisodeConclusion.witness_active(state,"vestigia-witness-held")
  "witness_home":return state.EpisodeConclusion.witness_active(state,"vestigia-witness-home")
  "witness_motel_protect":return state.EpisodeConclusion.witness_active(state,"vestigia-witness-motel") and g.decision=="protect"
  "witness_motel_monitor":return state.EpisodeConclusion.witness_active(state,"vestigia-witness-motel") and g.decision=="monitor"
  "witness_motel_secure":return state.EpisodeConclusion.witness_active(state,"vestigia-witness-motel") and g.decision=="secure"
  "witness_archive":return state.EpisodeConclusion.witness_active(state,"vestigia-witness-archive")
  # FABULA: dialogue availability is a projection of actual committed facts.
  "fabula_orientation_trained":return state.flag("orientation") and g.orientationDebrief!=null and state.flag("training")
  "fabula_interstice_cleared":return state.Interstice.cleared(g)
  "fabula_correspondence":return g.observations.has("vestigia-vst-r06")
  "fabula_recovered_envelope":return reunited and g.liminalChapter.debrief and g.observations.has("vestigia-vst-r23")
  "fabula_guest_report":return bool(g.witnessCase.reported)
  "fabula_inez_aftercare":return state.aftercare_status("inez")==3
  "fabula_cal_aftercare":return state.aftercare_status("cal")==3
  "fabula_noor_aftercare":return state.aftercare_status("noor")==3
  "fabula_astral_returned":return returned and bool(g.liminalChapter.astral_return)
  "fabula_switch_ready":return returned and stage=="ready"
  "fabula_switch_examined":return returned and examined
  "fabula_reunion_pending":return reunited and not g.liminalChapter.debrief
  "fabula_certified_before_reunion":return certified and not reunited
  "fabula_field_open":return state.flag("deployed") and not certified
  # Later chapter callbacks derive only from committed receipts, not presumed progress.
  "later_ordinary_closed":return g.ordinaryHours.phase=="closed"
  "aftermath_maren_working":return state.OrdinaryHours.maren_returned(g)
  "aftermath_maren_warning":return state.OrdinaryHours.maren_returned(g) and bool(g.deadAirChapter.relay.delivered)
  "aftermath_alder_closed":return g.alderBasin.phase=="closed"
  "aftermath_lena_closed":return g.deadAirChapter.phase=="closed"
  "aftermath_lena_delivered":return g.deadAirChapter.phase=="closed" and bool(g.deadAirChapter.relay.delivered)
  "later_alder_relocated":return g.alderBasin.phase=="closed" and g.alderBasin.disposition=="relocated"
  "later_alder_fight":return g.alderBasin.phase=="closed" and g.alderBasin.disposition in ["stabilized","contained"]
  "later_relay_preserve":return bool(g.deadAirChapter.relay.delivered) and g.deadAirChapter.relay.route=="preserve"
  "later_relay_quiet":return bool(g.deadAirChapter.relay.delivered) and g.deadAirChapter.relay.route=="quiet"
  "later_relay_delivered":return bool(g.deadAirChapter.relay.delivered)
  "later_warning_compared":return bool(g.deadAirChapter.relay.delivered) and g.observations.has("relay-independent-warning")
  "ambient_reception":return state.flag("register")
  "ambient_lab":return state.flag("training")
  "ambient_operations":return state.flag("deployed")
 return false
static func urgent(state,point:String)->bool:
 var g=state.g
 match point:
  "register":return not state.flag("register")
  "briefing":return not state.flag("orientation") or g.orientationDebrief==null
  "training":return not state.flag("training")
  "rival":return not state.flag("rival") or g.rheaMotivation==null
  "deploy":return not state.flag("deployed")
  "rhea-field":return not g.rheaCase.offered or (g.rheaCase.found and g.rheaCase.choice==null)
  "rhea-midpoint":return g.midpointChoice==null
  "rhea-closing":return g.closingChoice==null or not g.liminalChapter.hook or (state.flag("darkReunited") and not g.liminalChapter.debrief)
  "return-june","realm-june-return":return not state.flag("darkReunited") or not g.liminalChapter.debrief
  "clerk":return not g.evidence.has("clerk") or (g.witnessCase.choice!=null and not g.witnessCase.reported) or (state.flag("resolved") and state.aftercare_status("noor")==2)
  "ordinary-employee":return g.ordinaryHours.phase!="closed"
  "alder-resident","alder-theo":return g.alderBasin.phase!="closed"
  "chapter2-compare","chapter2-custody":return g.deadAirChapter.phase!="closed"
  "occupant":return not state.flag("spoke") or (state.witness_status().eligible and g.evidence.has("clerk") and g.witnessCase.choice==null) or (state.flag("resolved") and state.aftercare_status("noor")==0)
  "inez","cal":return not state.flag("resolved") or state.aftercare_status(point) in [0,2]
 return false
static func offered(state,definition:Dictionary,point:String)->Array:
 if not state.coherence_at(point) or urgent(state,point):return []
 var g=state.g
 var first=[];var chosen=[];var greeting_groups={}
 for source in definition.get("topics",[]):
  if source.role=="ambient":continue # Now spoken by the actual personnel on the map.
  if point not in source.points or not gate(state,source.guard,source.role):continue
  var row=source.duplicate(true);var token=str(row.id)
  match str(row.policy):
   "evolution":
    var info=state.personhood_starter()
    if info.is_empty():continue
    token+=":"+str(info.current)
   "blackout":token+=":"+str(int(g.personhood.blackouts))
   "greeting":
    if not greeting_groups.has(row.role):greeting_groups[row.role]=[]
    greeting_groups[row.role].append(row);continue
  row.token=token
  if row.policy in ["once","evolution","blackout"]:
   if token not in g.personhood.seen and g.personhood.seen.size()<MAX_SEEN:first.append(row)
  else:chosen.append(row)
 for k in greeting_groups:
  var options:Array=greeting_groups[k];var current:int=int(g.personhood.greetings.get(k,0))%options.size()
  var row=options[current];row.token=String(row.id);chosen.append(row)
 first.append_array(chosen)
 return first
static func completion(state,definition:Dictionary,point:String,id:String,token:String)->Dictionary:
 for row in offered(state,definition,point):
  if row.id!=id or row.token!=token:continue
  var result=state.g.personhood.duplicate(true)
  if row.policy in ["once","evolution","blackout"]:
   if result.seen.size()>=MAX_SEEN or token in result.seen:return {}
   result.seen.append(token)
  elif row.policy=="greeting":
   result.greetings[row.role]=(int(result.greetings.get(row.role,0))+1)%1000000
  return result
 return {}
