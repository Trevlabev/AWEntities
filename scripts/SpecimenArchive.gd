extends RefCounted
## Authored research presentation. Registration remains State.research[id].bound.
## Unavailable records stay source material, never a new encounter or capture authority.
static func definition()->Dictionary:
 var d=JSON.parse_string(FileAccess.get_file_as_string("res://data/specimen-dossiers.json"))
 return d if d is Dictionary else {}
static func packet_ids(d:Dictionary)->Array:
 var ids=[]
 for p in d.get("packets",[]):
  for id in p.specimens:
   if not id in ids:ids.append(id)
 return ids
static func valid_history(value,d:Dictionary)->bool:
 if not value is Array:return false
 var known=packet_ids(d)
 if value.size()>known.size():return false
 var seen={}
 for id in value:
  if not id is String or not id in known or seen.has(id):return false
  seen[id]=true
 return true
static func registered(state,id:String)->bool:
 # Room Thirteen is documented by the actual case disposition, never
 # represented as a bound party entity. Existing saves need no migration.
 if id=="AWE-129":return state.flag("resolved") and state.g.get("decision",null) in ["protect","monitor","secure"]
 # Existing saved research marks committed by actual starter/binding/evolution.
 return bool(state.g.research.get(id,{}).get("bound",false))
# These are physical collection surfaces, not specimen identities or unlock rules.
# Region names are canonical map IDs. The packet coordinate, contents and receipts remain authoritative.
static func packet_presentation(map_id:String)->Dictionary:
 var region="directorate"
 if map_id.begins_with("astral") or map_id=="interstice":region="astral"
 elif map_id.begins_with("dark_"):region="dark"
 elif map_id in ["motel","hall","office","service","archive","annex","thirteen"] or map_id.begins_with("guest"):region="motel"
 elif map_id in ["road","clearing","relay","reservoir","listening_gorge","listening_vault","broadcast_ridge","switchback_village","alder_square","alder_town","alder_trail","alder_habitat","relay_woods","relay_archive","relay_assembly","relay_approach"]:region="road"
 return {"asset":"archive-folio-"+region,"label":{"directorate":"RESEARCH DOSSIER","road":"FIELD FOLIO","motel":"CASE FOLIO","astral":"ARCHIVE SLATE","dark":"STATION FOLIO"}[region]}
static func points(state,d:Dictionary)->Array:
 var result=[]
 var map=state.map_data()
 for packet in d.get("packets",[]):
  if packet.map!=state.g.map or packet.specimens.all(func(id):return id in state.g.dossierRecovered):continue
  if packet.get("requires_relay_closed",false) and state.g.deadAirChapter.relay.phase!="closed":continue
  if packet.get("requires_room_access",false) and not state.flag("roomAccess"):continue
  var pos=Vector2i(int(packet.x),int(packet.y))
  if not state.valid_cell(pos,map) or not state.door_at(pos).is_empty():continue
  if map.points.any(func(p):return Vector2i(p.x,p.y)==pos):continue
  if state.DirectorateStaff.points(state).any(func(p):return Vector2i(p.x,p.y)==pos):continue
  var presentation=packet_presentation(str(packet.map))
  result.append(state.DirectorateContinuity.packet({"id":packet.id,"x":pos.x,"y":pos.y,"kind":"story","label":presentation.label,"asset":presentation.asset,"research_packet":true}))
 return result
static func packet_at(state,d:Dictionary,id:String)->Dictionary:
 if not points(state,d).any(func(p):return p.id==id):return {}
 for packet in d.get("packets",[]):
  if packet.id==id:return packet
 return {}
# Supplemental observations are a read-only projection of committed native
# research. Document recovery, identity registration and individual studies
# remain independent. Never put an unearned response in the UI dictionary.
static func study_addendum(state,id:String)->Dictionary:
 if not registered(state,id):return {}
 var proof:Dictionary=state.g.research.get(id,{}).get("proof",{})
 var out={"filed":false}
 var field:Dictionary=state.field_phenomena.get(id,{})
 if not field.is_empty() or proof.get("field_observation",false):
  var observed=bool(proof.get("field_observation",false))
  out.field={"filed":observed,"finding":str(field.get("reading","A field observation was recorded.")) if observed else ""}
  if observed:
   out.filed=true
   var regional=[]
   for map_id in field.get("regional_readings",{}):
    var local_region=state.g.ecology.regions.get(map_id,{})
    var local_wild=local_region.get("observed",[]).has(id)
    var local_fixed=state.g.fieldReadings.keys().any(func(k):return str(k).begins_with(str(map_id)+":") and state.g.fieldReadings[k].entity==id)
    if local_wild or local_fixed:
     regional.append({"location":str(state.data.maps[map_id].name),"finding":str(field.regional_readings[map_id])})
   if not regional.is_empty():out.field.regions=regional
 var experiment:Dictionary=state.Interstice.experiment(state.data,id)
 if not experiment.is_empty():
  var record=str(experiment.id)
  var completed=bool(proof.get("ics_"+record,false))
  var specimens=[]
  var owned=false;var conscious=false
  for unit in state.g.party+state.g.reserve:
   var current=str(unit.id)
   if current==id:
    owned=true
    if int(unit.hp)>0:conscious=true
   if completed and state.data.entities[current].family==state.data.entities[id].family and record in unit.get("ics",{}).get("discoveries",[]):
    specimens.append({"id":str(unit.specimen_id),"current_form":str(state.data.entities[current].name)})
  specimens.sort_custom(func(a,b):return a.id<b.id)
  if completed:out.filed=true
  # Narrative classification of an object is not ownership of an individual.
  # Historical results survive evolution; an unheld form cannot offer a test.
  out.interstice={"filed":completed,"owned":owned,"conscious":conscious,"method":str(experiment.action) if completed or owned else "","zone":str(state.Interstice.ZONES.get(str(experiment.zone),{}).get("name","INTERSTICE")) if completed or owned else "","finding":str(experiment.response) if completed else "","specimens":specimens}
 var rituals=[]
 if proof.get("direct_ritual",false):
  for site in state.g.directExposure.get("resolved",{}):
   var profile:Dictionary=state.DirectExposure.SITES.get(site,{})
   if str(profile.get("species",""))!=id:continue
   var map=str(site).get_slice(":",0)
   rituals.append({"location":str(state.data.maps.get(map,{}).get("name",map)),"specimen":str(state.g.directExposure.resolved[site])})
  if not rituals.is_empty():out.rituals=rituals;out.filed=true
 return out if out.size()>1 else {}
# Read-only individual evidence receipt. Native specimen identity survives
# evolution and roster transfers. Species observations never masquerade as
# this individual's completed study. No additional save field or currency.
static func individual_receipt(state,sid:String)->Dictionary:
 var index=-1
 var reserve=false
 var unit={}
 for slot in [state.g.party,state.g.reserve]:
  for i in range(slot.size()):
   if str(slot[i].get("specimen_id",""))==sid and not sid.is_empty():
    index=i;unit=slot[i];break
  if index>=0:break
  reserve=true
 if unit.is_empty():return {}
 var id=str(unit.id)
 var entity:Dictionary=state.data.entities.get(id,{})
 if entity.is_empty() or not registered(state,id):return {}
 var studies=[]
 for observed_id in state.data.get("interstice_experiments",{}):
  var other:Dictionary=state.data.entities.get(observed_id,{})
  if other.get("family")!=entity.get("family"):continue
  var profile:Dictionary=state.Interstice.experiment(state.data,observed_id)
  if not str(profile.get("id","")) in unit.get("ics",{}).get("discoveries",[]):continue
  if not state.g.research.get(observed_id,{}).get("proof",{}).get("ics_"+str(profile.id),false):continue
  studies.append({"form":str(other.name),"method":str(profile.action),"finding":str(profile.response)})
 var rituals=[]
 for site in state.g.directExposure.get("resolved",{}):
  if str(state.g.directExposure.resolved[site])!=sid:continue
  var map=str(site).get_slice(":",0)
  rituals.append(str(state.data.maps.get(map,{}).get("name",map)))
 var available:Dictionary=state.Interstice.experiment(state.data,id)
 var pending={}
 if not available.is_empty() and not str(available.id) in unit.get("ics",{}).get("discoveries",[]):
  pending={"zone":str(state.Interstice.ZONES.get(str(available.zone),{}).get("name","INTERSTICE")),"method":str(available.action),"conscious":int(unit.hp)>0}
 return {"specimen":sid,"id":id,"name":str(entity.name),"reserve":reserve,"index":index,
  "bond":int(unit.get("ics",{}).get("bond",0)),"studies":studies,"rituals":rituals,"pending":pending,
  "dossier_recovered":id in state.g.dossierRecovered,"manifestation":state.manifestation_details(index,reserve)}
# Each current specimen file belongs to one native packet. Only recovered
# records disclose their physical collection source; no future map leaks.
static func recovered_source(state,d:Dictionary,id:String)->String:
 if not id in state.g.dossierRecovered:return ""
 for packet in d.get("packets",[]):
  if id in packet.specimens:return str(state.data.maps.get(packet.map,{}).get("name",""))
 return ""
# Offer an honest recovery lead only for a registered identity in an area
# already visited. This is not a hidden-file reveal or automatic recovery.
static func recovery_lead(state,d:Dictionary,id:String)->Dictionary:
 if id in state.g.dossierRecovered or not registered(state,id):return {}
 for packet in d.get("packets",[]):
  if not id in packet.specimens or not packet.map in state.g.visited:continue
  if packet.get("requires_relay_closed",false) and state.g.deadAirChapter.relay.phase!="closed":continue
  if packet.get("requires_room_access",false) and not state.flag("roomAccess"):continue
  var map:Dictionary=state.data.maps.get(str(packet.map),{})
  if map.is_empty():continue
  var label=packet_presentation(str(packet.map)).label.capitalize()
  var anchor=map.get("points",[]).filter(func(p):return p.id==str(packet.get("source_anchor","")))
  var context=""
  if str(packet.id)=="research-packet-office-room-thirteen":context="Check the office staff ledger."
  elif not anchor.is_empty() and anchor[0].kind not in ["wild","boss"]:context="Look near "+str(anchor[0].get("label","the recorded fixture"))+"."
  return {"map":str(map.name),"kind":label,"context":context}
 return {}
static func projected(state,d:Dictionary,id:String)->Dictionary:
 var all=d.get("records",{})
 if not all.has(id):return {}
 var found=id in state.g.dossierRecovered
 var bound=registered(state,id)
 if not found and not bound:return {}
 var record=all[id];var passages=[]
 if found:
  for p in record.passages:
   var visible=p.unlock=="recovered" or (p.unlock=="registered" and bound)
   # Do not pass hidden text, hidden accessibility names, or search indexes to UI.
   passages.append({"heading":str(p.heading) if visible else "RESTRICTED PASSAGE","text":str(p.text) if visible else "████████████████  ████████████\n████████████████████████\nRegistration required for declassification.","redacted":not visible})
 return {"id":id,"classification_only":id=="AWE-129","name":str(record.name),"affinities":record.affinities.duplicate(),"recovered":found,"registered":bound,"classification":str(record.classification) if found or bound else "Withheld","art":str(record.art_path) if bound and record.art_path!=null else "","passages":passages,"file_source":recovered_source(state,d,id),"recovery_lead":recovery_lead(state,d,id),"study":study_addendum(state,id) if bound else {}}
static func rows(state,d:Dictionary,filter:String="recovered",query:String="",affinity:String="")->Array:
 var out=[];var q=query.strip_edges().to_lower()
 for id in d.get("records",{}):
  # Exclude undisclosed identities before any search or detailed projection.
  var found=id in state.g.dossierRecovered
  var bound=registered(state,id)
  if not found and not bound:continue
  if filter=="recovered" and not found:continue
  if filter in ["registered","studied"] and not bound:continue
  if filter=="awaiting" and (not bound or found):continue
  var record=d.records[id]
  if not affinity.is_empty() and not affinity in record.affinities:continue
  if not q.is_empty() and not q in (id+" "+str(record.name)+" "+" ".join(record.affinities)).to_lower():continue
  var rec=projected(state,d,id)
  if filter=="studied" and not rec.study.get("filed",false):continue
  out.append(rec)
 out.sort_custom(func(a,b):return a.id<b.id)
 return out
static func counts(state,d:Dictionary)->Dictionary:
 var eligible=packet_ids(d);var complete=0;var recovered=0
 for id in eligible:
  if id in state.g.dossierRecovered:
   recovered+=1
   if registered(state,id):complete+=1
 return {"recovered":recovered,"total":eligible.size(),"declassified":complete}
