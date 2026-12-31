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
 # Existing saved research marks committed by actual starter/binding/evolution.
 return bool(state.g.research.get(id,{}).get("bound",false))
# These are physical collection surfaces, not specimen identities or unlock rules.
# Region names are canonical map IDs. The packet coordinate, contents and receipts remain authoritative.
static func packet_presentation(map_id:String)->Dictionary:
 var region="directorate"
 if map_id.begins_with("astral") or map_id=="interstice":region="astral"
 elif map_id.begins_with("dark_"):region="dark"
 elif map_id in ["motel","hall","office","service","archive","annex","thirteen"] or map_id.begins_with("guest"):region="motel"
 elif map_id in ["road","clearing","relay","reservoir","listening_gorge","listening_vault","broadcast_ridge","switchback_village"]:region="road"
 return {"asset":"archive-folio-"+region,"label":{"directorate":"RESEARCH DOSSIER","road":"FIELD FOLIO","motel":"CASE FOLIO","astral":"ARCHIVE SLATE","dark":"STATION FOLIO"}[region]}
static func points(state,d:Dictionary)->Array:
 var result=[]
 var map=state.map_data()
 for packet in d.get("packets",[]):
  if packet.map!=state.g.map or packet.specimens.all(func(id):return id in state.g.dossierRecovered):continue
  if packet.get("requires_relay_closed",false) and state.g.deadAirChapter.relay.phase!="closed":continue
  var pos=Vector2i(int(packet.x),int(packet.y))
  if not state.valid_cell(pos,map) or not state.door_at(pos).is_empty():continue
  if map.points.any(func(p):return Vector2i(p.x,p.y)==pos):continue
  if state.DirectorateStaff.points(state).any(func(p):return Vector2i(p.x,p.y)==pos):continue
  var presentation=packet_presentation(str(packet.map))
  result.append({"id":packet.id,"x":pos.x,"y":pos.y,"kind":"story","label":presentation.label,"asset":presentation.asset,"research_packet":true})
 return result
static func packet_at(state,d:Dictionary,id:String)->Dictionary:
 if not points(state,d).any(func(p):return p.id==id):return {}
 for packet in d.get("packets",[]):
  if packet.id==id:return packet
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
 return {"id":id,"name":str(record.name),"affinities":record.affinities.duplicate(),"recovered":found,"registered":bound,"classification":str(record.classification) if found or bound else "Withheld","art":str(record.art_path) if bound and record.art_path!=null else "","passages":passages}
static func rows(state,d:Dictionary,filter:String="recovered",query:String="",affinity:String="")->Array:
 var out=[];var q=query.strip_edges().to_lower()
 for id in d.get("records",{}):
  var rec=projected(state,d,id)
  if rec.is_empty():continue
  if filter=="recovered" and not rec.recovered:continue
  if filter=="registered" and not rec.registered:continue
  if filter=="awaiting" and (not rec.registered or rec.recovered):continue
  if not affinity.is_empty() and not affinity in rec.affinities:continue
  if not q.is_empty() and not q in (rec.id+" "+rec.name+" "+" ".join(rec.affinities)).to_lower():continue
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
