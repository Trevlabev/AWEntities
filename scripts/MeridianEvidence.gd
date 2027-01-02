extends RefCounted
## Independently retained technical readings, not a new timeline authority.
## The player reads both original traces and chooses custody of the redacted
## calibration copy. Existing native State owns all saves and admissions.
const ALDER_LABEL="vestigia-meridian-alder-label"
const RIDGE_LABEL="vestigia-meridian-ridge-label"
const PAUSE="vestigia-meridian-alder-pause"
const COMP="meridian-independent-clocks"
const RIDGE_MATERIAL="ridge-material-witness"
const COUNTY_TRIAL="meridian-switchback-trial"
const ALDER_NOTICE="meridian-alder-service-hold"
const ALDER_WITHDRAWN="meridian-alder-service-restored"
const SHARED="meridian-calibration-shared"
const HELD="meridian-calibration-held"
const RIDGE_POINT="chapter2-meridian-case"
const ACTION_SHARED="meridian_share"
const ACTION_HELD="meridian_hold"
const RECORDS={
 ALDER_NOTICE:{"id":ALDER_NOTICE,"title":"Alder Basin: provisional county service hold","department":"County services / independent survey","map":"alder_town","asset":"alder-address-mailbox-notice","text":"County dispatch adopted the provisional Meridian boundary reading and suspended ordinary deliveries to the occupied house pending review. The old parcel was not an approved destination.","public_body":"A weatherproof provisional service hold was posted at the actual occupied address. County dispatch independently confirms it accepted a Meridian boundary reading that identifies the former parcel; it did not confirm a safe physical route. Until the hold is lifted, ordinary deliveries are to be collected at the county depot. This is not proof that the resident moved, lost the property or consented to any threshold test. Preserve the original transfer, dispatch notice and independent survey marker. No personal address or identifying details are copied into the shared technical record."},
 ALDER_WITHDRAWN:{"id":ALDER_WITHDRAWN,"title":"Alder Basin: service hold withdrawn","department":"County services / independent survey","map":"alder_town","asset":"alder-address-mailbox","text":"Alder Basin's county service hold was withdrawn after the independent marker and resident testimony established the occupied address. Both original maps remain on file.","public_body":"Theo and the resident retained the separately witnessed fixed boundary. The county removed its provisional service hold and restored the existing occupied address to delivery routes. Meridian's original reading remains an independently held record, not a directive to relocate the household. The restoration is local; wider cross-domain discrepancy remains unresolved."},

 COUNTY_TRIAL:{"id":COUNTY_TRIAL,"title":"Switchback: county warning trial interrupted","department":"Field incident / Meridian authorization","map":"switchback_village","asset":"switchback-cabin-divergent","text":"A Meridian-authorized common-clock trial coincided with physical alteration of the occupied village's survey cabin. The shared reference was halted; the local gauge remained independent.","public_body":"The provisional county warning demonstration linked two remote test receivers to the same reference. During the demonstration the survey cabin's intact doorway and wall became part of a bronze broadcast receiver. No physical connection to the cabin was present. The county operator was outside before the event and no person was confirmed missing. Rao confirmed authorizing the trial and suspended the linked demonstration. She retained independent original logs, including any pre-pause readings; no household recording or private trace was transmitted. The cabin is no longer suitable for use as shelter. Preserve the local independent water gauge and manual warning service. The temporal association is not proof that Meridian generated the anomaly; repeat testing in the inhabited village was refused."},

 RIDGE_MATERIAL:{"id":RIDGE_MATERIAL,"title":"Broadcast Ridge: disconnected cable material change","department":"Field observations / cross-domain escalation","map":"broadcast_ridge","asset":"forest-cable-reel","text":"The disconnected cable reel physically changed material while the independent warning receiver remained unpowered.","public_body":"Following the comparison of the original programme, work schedule and independent recording, a section of the unused cable reel on Broadcast Ridge became dark mineral matter with metallic seams. No relay power connection was made. The independently powered reference remained separate and unenergized. The material resemblance to earlier cross-domain disturbances is observational, not a finding that the reel caused the broadcast. Preserve the original route and carry out the receiver isolation before any intervention."},
 COMP:{"id":COMP,"title":"Meridian: independent clock traces","department":"Cross-domain comparison / county survey","map":"broadcast_ridge","asset":"archive-folio-road","text":"Two independent, separated receivers retain 11:17 against a future-dated index. No common warning time is established.","public_body":"AB-04: retained boundary recorder trace from Alder Basin. BR-02: independent passive receiver trace from Broadcast Ridge. Both were examined through their external read-only logs; neither instrument was opened or energized by the recruit. Both print 11:17 beside a future-dated index, also present in the station evidence. This establishes repetition across physically distinct sites; it does not identify an event scheduled for 11:17 or prove the forecast is unavoidable. The separate original records remain in their custodians' control. No names or identifying recordings were copied."},
 SHARED:{"id":SHARED,"title":"Meridian calibration: restricted comparison copy","department":"Cross-domain comparison / transmission receipt","map":"broadcast_ridge","asset":"archive-folio-road","text":"Redacted technical clock values shared only for independent calibration. Not a public warning, destination, or instruction.","public_body":"The recruit authorized a copy of the two non-identifying clock readings for independent Meridian calibration. The recorded future timestamp is not a verified forecast. Original record ownership and witness identity remain protected; no link between the receiver clocks was authorized. Rao acknowledged receipt as a conditional comparison, not a certified public warning."},
 HELD:{"id":HELD,"title":"Meridian calibration: independent custody retained","department":"Cross-domain comparison / custody decision","map":"broadcast_ridge","asset":"archive-folio-road","text":"No Directorate comparison copy transmitted. Meridian's own original observations remain independent.","public_body":"The recruit retained the redacted comparison locally. No synchronization or outward transmission of the comparison was authorized. Meridian retains its own original observations and may record a separate calibration without the Directorate's copies. The underlying anomaly remains unresolved. This decision does not remove local warning services or withhold emergency instructions from residents."}
}
static func admitted(g:Dictionary)->bool:
 var o=g.get("observations",[]);var c=g.get("deadAirChapter",{})
 return o.has(ALDER_LABEL) and o.has(RIDGE_LABEL) and c.get("consent",false) and c.get("phase","idle") not in ["idle","accepted"] and g.get("visited",[]).has("alder_town") and g.get("visited",[]).has("broadcast_ridge")
static func valid(g:Dictionary)->bool:
 var o=g.get("observations",[])
 if o.has(ALDER_NOTICE) or o.has(ALDER_WITHDRAWN):
  var alder=g.get("alderBasin",{})
  if not o.has(ALDER_NOTICE) or o.count(ALDER_NOTICE)!=1 or o.count(ALDER_WITHDRAWN)>1:return false
  if not alder.get("theo",false) or not alder.get("consent",false) or alder.get("records",[]).size()!=3 or not g.get("visited",[]).has("alder_town"):return false
  if alder.get("phase","idle") not in ["surveying","resolved","closed"] or (alder.get("phase","idle")=="closed")!=o.has(ALDER_WITHDRAWN):return false
 if o.has(COUNTY_TRIAL):
  var relay=g.get("deadAirChapter",{}).get("relay",{})
  if o.count(COUNTY_TRIAL)!=1 or not relay.get("consent",false) or relay.get("phase","idle") not in ["collecting","verified","resolved","closed"] or not g.get("visited",[]).has("switchback_village"):return false
 if o.has(RIDGE_MATERIAL):
  var c=g.get("deadAirChapter",{})
  if o.count(RIDGE_MATERIAL)!=1 or not g.get("visited",[]).has("broadcast_ridge") or c.get("phase","idle") not in ["verified","manifested","resolved","closed"] or c.get("records",[]).size()!=3:return false
 if not o.has(COMP) and not o.has(SHARED) and not o.has(HELD):return true
 if not admitted(g) or not o.has(COMP) or (o.has(SHARED) and o.has(HELD)):return false
 for key in RECORDS:
  if o.count(key)>1:return false
 return true
static func status(g:Dictionary)->String:
 var o=g.get("observations",[])
 if o.has(SHARED):return "CALIBRATION COPY RECEIVED"
 if o.has(HELD):return "INDEPENDENT COPY HELD"
 if o.has(COMP):return "TWO TRACES PRESERVED"
 return "PASSIVE MONITORING"
static func choice(g:Dictionary)->String:
 return "shared" if g.get("observations",[]).has(SHARED) else "held" if g.get("observations",[]).has(HELD) else ""
static func record(g:Dictionary,id:String)->Dictionary:
 if not RECORDS.has(id) or not g.get("observations",[]).has(id) or not valid(g):return {}
 var result=RECORDS[id].duplicate(true)
 if id==ALDER_NOTICE:
  result.public_body+="\n\nThe hold was subsequently withdrawn; retain this original as evidence." if g.observations.has(ALDER_WITHDRAWN) else "\n\nStatus: provisional hold still in force. The resident has not consented to any address change."
  if g.observations.has(PAUSE):result.public_body+=" The county used a reading from before the requested acquisition pause. No restart of AB-04 is established."
 if id==COMP:
  result.public_body+="\n\nAB-04's retained trace predates the requested pause. The paused status is intact; there is no evidence that recording resumed." if g.observations.has(PAUSE) else "\n\nAB-04's exterior lamp indicated passive monitoring at inspection. No conclusion about control of the anomaly follows from the lamp."
 return result
static func readings(g:Dictionary)->Array:
 return [
  "ALDER / AB-04: 11:17 • NEXT DAY. Last trace retained before the pause. Original clock kept apart." if g.observations.has(PAUSE) else "ALDER / AB-04: 11:17 • NEXT DAY. Passive boundary trace. Separate reference clock.",
  "RIDGE / BR-02: 11:17 • NEXT DAY. Passive broadcast trace. Separate reference clock."
 ]
