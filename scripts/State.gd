extends RefCounted
const CastIntroductions=preload("res://scripts/CastIntroductions.gd")
const TrainerCircuit=preload("res://scripts/TrainerCircuit.gd")
const Personhood=preload("res://scripts/Personhood.gd")
const DirectorateStaff=preload("res://scripts/DirectorateStaff.gd")
const AlderLife=preload("res://scripts/AlderLife.gd")
const MeridianEvidence=preload("res://scripts/MeridianEvidence.gd")
const SwitchbackRefuge=preload("res://scripts/SwitchbackRefuge.gd")
const SpecimenArchive=preload("res://scripts/SpecimenArchive.gd")
var dossier_definition:Dictionary={}
const EpisodeConclusion=preload("res://scripts/EpisodeConclusion.gd")
const OrdinaryHours=preload("res://scripts/OrdinaryHours.gd")
const AlderBasin=preload("res://scripts/AlderBasin.gd")
var personhood_definition:Dictionary={}
const CoherenceLedger=preload("res://coherence/COHERENCE_HANDOFF/runtime/CoherenceLedger.gd")
var coherence=CoherenceLedger.new()
const Ecology=preload("res://scripts/HabitatEcology.gd")
const Population=preload("res://scripts/FieldPopulation.gd")
const ReturnSpine=preload("res://scripts/ReturnSpine.gd")
const AstralTopology=preload("res://scripts/AstralTopology.gd")
const DarkTopology=preload("res://scripts/DarkTopology.gd")
const Interstice=preload("res://scripts/IntersticeRules.gd")
const DirectExposure=preload("res://scripts/DirectExposure.gd")
const Specimens=preload("res://scripts/SpecimenIdentity.gd")
const Conduit=preload("res://scripts/ConduitTelemetry.gd")
# Only the actual native Main scene attaches a publisher. Review/test State
# instances remain silent unless explicitly configured with a disposable feed.
var conduit:Conduit
var conduit_save_path:String="user://native-case-v1.json"
const RecruitAppearance=preload("res://scripts/RecruitAppearance.gd")
const Liminal=preload("res://scripts/LiminalChapter.gd")
# Native state authority. All presentation consumes committed state.
const LastCall=preload("res://scripts/LastCall.gd")
const Interference=preload("res://scripts/Interference.gd")

const DeadAirChapter=preload("res://scripts/DeadAirChapter.gd")
const Relay06=preload("res://scripts/Relay06.gd")
const Morrow=preload("res://scripts/Morrowcall.gd")
const Occupant=preload("res://scripts/Occupant.gd")
const ReceiverTrace=preload("res://scripts/ReceiverTrace.gd")
const StarterExperiment=preload("res://scripts/StarterExperiment.gd")
const StarterContact=preload("res://scripts/StarterContact.gd")
const Reception=preload("res://scripts/ReceptionClock.gd")
const Aftercare=preload("res://scripts/TwelvePinesAftercare.gd")
const ElevatorTransit=preload("res://scripts/ElevatorTransit.gd")
const RecordingTrial=preload("res://scripts/RecordingTrial.gd")
const AttachmentTrial=preload("res://scripts/AttachmentTrial.gd")
const InteractivePrologue=preload("res://scripts/InteractivePrologue.gd")
const Difficulty=preload("res://scripts/DifficultyRules.gd")
const Orientation=preload("res://scripts/OrientationRules.gd")
const Traversal=preload("res://scripts/TraversalRules.gd")
const Cases=preload("res://scripts/CaseRules.gd")
const Artifacts=preload("res://scripts/ArtifactRituals.gd")
const Phenomena=preload("res://scripts/EncounterPhenomena.gd")
const Rules=preload("res://scripts/BattleRules.gd")
const Bosses=preload("res://scripts/BossEscalation.gd")
const Progression=preload("res://scripts/EntityProgression.gd")
var data: Dictionary
var case_definitions:Dictionary
var encounter_profiles:Dictionary
var traversal_definitions:Dictionary
var rhea_definition:Dictionary
var rhea_personal_definition:Dictionary
var orientation_definition:Dictionary
var interactive_prologue_definition:Dictionary
var attachment_definition:Dictionary
var recording_definition:Dictionary
var climax_definition:Dictionary
var antechamber_definition:Dictionary
var assignment_definition:Dictionary
var elevator_definition:Dictionary
var midpoint_definition:Dictionary
var witness_interviews:Dictionary
var field_phenomena:Dictionary
var habitats:Dictionary
var realm_story:Dictionary
var aftercare_definition:Dictionary
var liminal_story:Dictionary
var humanity_definition:Dictionary={}
var g: Dictionary
var starter_trial:Dictionary={}
# Optional staff positions are runtime field authority, never saved case facts.
var staff_runtime:Dictionary={}
var last_message = ""
const SAVE_PATH = "user://native-case-v1.json"
const WITNESS_RECORDS=["story-guest-four-card","story-guest-eight-tape","story-guest-twelve-bird"]
const CORRELATION_TERMINAL="story-quality-retention-box"
const CORRELATION_SOURCES={
	"instrument":"story-quality-flooded-equipment",
	"signal":"story-quality-carrier-memo",
	"record":"story-drawer"
}
const CORRELATION_QUESTIONS={
	"instrument":"Physical trace inside a sealed object",
	"signal":"An outgoing signal without a sender",
	"record":"A surviving reference without its record"
}
const CORRELATION_HINTS={
	"instrument":"Abandoned Pump House",
	"signal":"Relay Station 6",
	"record":"Unwritten Archive"
}
# Cosmetic assets mirror this finite, state-owned field equipment catalog.
const SUPPLIES={
	"salve":{"name":"Stabilizing Salve","cost":8,"description":"Restore up to 12 HP to a conscious partner.","asset":"supply-salve"},
	"cell":{"name":"Resonance Cell","cost":12,"description":"Restore up to 5 PP to each depleted technique.","asset":"supply-cell"},
	"buffer":{"name":"Damping Patch","cost":10,"description":"Brace for the next enemy response. Battle only.","asset":"supply-buffer"}
}
const INITIAL_SUPPLIES={"salve":2,"cell":1,"buffer":1}
const ANCHOR_AFFINITY = {"Standard":[],"Harmonic":["Patterned"],"Isolation":["Memetic"],"Dimensional":["Astral","Threshold"],"Material":["Art","Mold","Altered"]}
const CRISIS_COMPARISON_ID="crisis-independent-banks"
const RELAY_WARNING_ID="relay-independent-warning"
const MERIDIAN_VISITOR_ID="meridian-unissued-visitor-receipt"
const MERIDIAN_ANCHOR_ID="meridian-divided-return-anchor"
const MERIDIAN_OVERSIGHT_ID="meridian-emergency-hearing"
const MERIDIAN_OVERSIGHT_POINT="meridian-oversight-visit"
const MERIDIAN_OVERSIGHT_RECORD={"id":MERIDIAN_OVERSIGHT_ID,"title":"Meridian oversight petition","text":"Anika Rao presented her unresolved emergency oversight petition at Operations. The Directorate acknowledged receipt without granting threshold access. Both original records remain separate; any external survey remains subject to local consent.","map":"operations","asset":"archive-folio-directorate","department":"Operations / external oversight","public_body":"MERIDIAN APPLIED SYSTEMS — Emergency petition.\n\nRequested relief: an independent observer at the next threshold comparison, with access to the original measurements of the visitor receipt and divided return anchor. A review of delayed missing-person cases is requested.\n\nDIRECTORATE RESPONSE: Receipt acknowledged. No threshold access granted. Originals remain under separate custody. Public-land surveys require the consent of affected residents. No witness identities, specimen custody or traversal authorization were transferred. The county hearing has not occurred."}
const MERIDIAN_ANCHOR_RECORD={"id":MERIDIAN_ANCHOR_ID,"title":"The anchor with two orientations","text":"Following the disputed Meridian visitor receipt, the Interstice return anchor acquired an intersecting mineral arc. The original physical projection remained attached to the recruit's own departure position.","map":"interstice","asset":"ics-anchor","department":"Containment / physical return","public_body":"A second solid mineral arc crosses the return mechanism without a new anchor relation. The original brass ring and three supports are intact. The predicted visitor record has not been accepted. No destination was supplied or altered. Preserve the original physical relation; a contradictory geometry is not a verified alternative exit. Meridian announces a county emergency oversight petition. The Directorate has not granted access, and no order has been received."}
const MERIDIAN_VISITOR_RECORD={"id":MERIDIAN_VISITOR_ID,"title":"The visitor who has not arrived","text":"A future-dated Meridian visitor receipt appeared in the Interstice exchange terminal despite the Directorate having refused access. The original denial and the anomalous receipt have both been retained. No visitor clearance was issued.","map":"interstice","asset":"archive-folio-directorate","department":"Containment / independent custody","public_body":"ORIGINAL ACCESS LOG: Meridian technical comparison only. No entry to the Interstice, no specimen transfer, no visitor credential.\n\nLOCAL EXCHANGE RECEIPT: Meridian Applied Systems / visitor admitted / custody inspection completed / tomorrow, 11:17. The receipt is present in the exchange terminal despite the access refusal. No physical admission has been verified.\n\nDISPOSITION: retain both originals as disputed, without issuing a visitor credential or modifying the specimen ledger. Rao confirms that her oversight request remains outstanding. Mercer accepts a separately witnessed review; no Meridian access is granted."}
const RELAY_WARNING_RECORD={"id":RELAY_WARNING_ID,"title":"The borrowed warning / independent comparison","text":"The Relay 06 source and the newly manifested Operations receiver retain two independent readings. The warning names Interstice containment and tomorrow, not an established incident or transit route.","map":"operations","asset":"decor-folded-form","department":"Operations / warning comparison","public_body":"SOURCE READING: original warning from the disconnected Relay 06 environment; preserved by Lena Ortiz. The warning was conditional, and the residents retained authority over their response.\n\nLOCAL READING: the physical receiver appeared in the Operations bank after the warning was delivered. Its recorded destination is Interstice containment, and its date is tomorrow. The current recording is a retained trace, not a live verified event.\n\nCONCLUSION: preserve the two original records. Do not replay the signal or follow its claimed route. Confirm the actual condition of each occupied cell independently; a warning is not a command. The original testimony custody and village advisory remain unchanged."}
const CRISIS_COMPARISON_RECORD={"id":"crisis-independent-banks","title":"Three independent terminal banks","text":"The west bank folded into mineral ribs. The centre bank retained water; the east cabinet fractured. All were linked to the same circuit before the incident. A shared initial condition did not produce a shared outcome.","map":"operations","asset":"decor-folded-form","department":"Research /  independent comparison","public_body":"The original photographs remain separate: West bank — coherent mineral folding; Centre bank — retained standing water; East bank — fractured terminal cabinet.\n\nAll three belonged to the same Operations circuit immediately before the incident. Do not infer a common mechanism from a shared circuit. Keep each observation distinct; compare physical geometry, acceptance of a credential and authorization independently. No personnel information or original artifact has been transferred."}
const VESTIGIA_RECORDS={"vestigia-vst-r01":{"id":"vestigia-vst-r01","title":"Appointment review","text":"Identity verification is pending manual reconciliation. Appointment remains valid.","map":"reception","gate":"registered","asset":"decor-folded-form","department":"Personnel / intake","public_body":"Identity verification is pending manual reconciliation. Appointment remains valid.\n\nAppointment remains actionable during manual reconciliation of identity fields. Do not substitute a missing field with a best-fit record. Where an identifier agrees but another field does not, retain both versions and note the source of each. A recruit may request the original review and correction of clerical errors. No determination of historical origin is made by this notice."},"vestigia-vst-r02":{"id":"vestigia-vst-r02","title":"Memorial register","text":"Missing, deceased and return-unverified are distinct administrative statuses.","map":"reception","gate":"public","asset":"decor-folded-form","department":"Records / welfare","public_body":"Missing, deceased and return-unverified are distinct administrative statuses.\n\nA missing-person status records an unresolved absence; a deceased status requires independent evidence; return-unverified indicates a report requiring confirmation. These may not be substituted for one another for statistical closure. Preserve prior attendance, assigned storage and contact records pending reconciliation. Ask the person directly upon verified return, where appropriate."},"vestigia-vst-r03":{"id":"vestigia-vst-r03","title":"Regional survey","text":"Stillwater County incidents are assigned by access and civilian risk.","map":"reception","gate":"public","asset":"decor-folded-form","department":"Field Operations / survey","public_body":"Stillwater County incidents are assigned by access and civilian risk.\n\nAssignments in Stillwater County are prioritized by immediate civilian risk, practical access and reliable follow-up. Reports from isolated premises may be incomplete; obtain an independent witness or physical observation where possible. A reported cluster is not a confirmed common source. No out-of-area travel is authorized by this circular."},"vestigia-vst-r04":{"id":"vestigia-vst-r04","title":"Phenomena primer","text":"Entities may sustain their own manifestations; altered items depend on a material substrate in the working model.","map":"lab","gate":"orientation","asset":"decor-folded-form","department":"Research / working classifications","public_body":"Entities may sustain their own manifestations; altered items depend on a material substrate in the working model.\n\nEntity designation describes a manifestation capable of maintaining an identifiable pattern of response under observed conditions. An altered item is a response tied to a material substrate in the current classification. Neither term establishes intelligence, moral standing or safe handling conditions. Some cases remain disputed. Record behavior before assigning a definitive category."},"vestigia-vst-r05":{"id":"vestigia-vst-r05","title":"Binding principles","text":"Binding establishes persistent contact and operational responsibility.","map":"lab","gate":"orientation","asset":"decor-folded-form","department":"Compatibility / supervision","public_body":"Binding establishes persistent contact and operational responsibility.\n\nA stable bond permits continued interaction under known conditions and places responsibility for care with the custodian. Stability, cooperative behavior and consent are not interchangeable. If a response changes, reassess the conditions before making further intervention. A successful containment event does not alone settle the question of long-term welfare."},"vestigia-vst-r06":{"id":"vestigia-vst-r06","title":"Persistent correspondence","text":"Relationships may remain observable after their original physical conditions cease.","map":"lab","gate":"orientation","asset":"decor-folded-form","department":"Research / methods","public_body":"Relationships may remain observable after their original physical conditions cease.\n\nCorrespondence is the working description of a repeatable connection between a thing and a place, name, route or other relation. Persistence after an original condition ceases does not establish the location or identity of an originating subject. Record the observed condition, response and independent comparison. Meaning without a demonstrable effect is insufficient evidence."},"vestigia-vst-r07":{"id":"vestigia-vst-r07","title":"Compatibility review","text":"Multi-affinity responses require repeated observation before classification.","map":"lab","gate":"orientation","asset":"decor-folded-form","department":"Compatibility / review","public_body":"Multi-affinity responses require repeated observation before classification.\n\nAffinity is an operational description of response, not a complete account of a specimen. Similar effects can arise by different mechanisms; repeat the observation under an independently changed condition. Preserve the individual's prior observations through a change in manifestation. Revise a classification rather than discard inconsistent data."},"vestigia-vst-r08":{"id":"vestigia-vst-r08","title":"External correspondence","text":"Meridian seeks supervised access to the threshold apparatus and original technical observations.","map":"lab","gate":"meridian","asset":"decor-folded-form","department":"External correspondence / Meridian","public_body":"Meridian seeks supervised access to the threshold apparatus and original technical observations.\n\nMeridian Applied Systems objects to exclusive Directorate custody of the recovered switch. Its representative requests supervised access to the apparatus and original measurements from the independent trial. The Directorate has authorized technical comparison only. Identifying personnel information, the artifact and unverified routes are excluded. The physical apparatus remains in Directorate custody; further access has not been approved."},"vestigia-vst-r20":{"id":"vestigia-vst-r20","title":"Return Switch","text":"The recovered switch affects a doorway under compatible conditions.","map":"lab","gate":"switch","asset":"decor-folded-form","department":"Artifact observation / Return Switch","public_body":"The recovered switch affects a doorway under compatible conditions.\n\nThe recovered switch affects a doorway under compatible observed conditions. This limited result does not establish a valid address, safe passage or independent return. Record the physical response and preserve the original artifact. Changes to configuration require further observation."},"vestigia-vst-r21":{"id":"vestigia-vst-r21","title":"Independent tether","text":"A return route must be verified separately from an outbound route.","map":"lab","gate":"tether","asset":"decor-folded-form","department":"Threshold safety","public_body":"A return route must be verified separately from an outbound route.\n\nThe verification of a departure condition does not establish the return condition. Both must be observed independently before operational use. Report any disagreement; do not label a passage ready on the basis of the outbound response alone. Preserve the attested receipt for repeat comparison."},"vestigia-vst-r09":{"id":"vestigia-vst-r09","title":"Qualification standards","text":"Field personnel must demonstrate safe intervention and partner care.","map":"operations","gate":"training","asset":"decor-folded-form","department":"Operations / qualification","public_body":"Field personnel must demonstrate safe intervention and partner care.\n\nTraining establishes the recruit's ability to recognize unsafe conditions, monitor partner integrity, communicate evidence and discontinue an unsuccessful approach. Evaluation results must be recorded accurately. A supervised defeat is not equivalent to an unauthorized intervention and need not invalidate orientation. Review actual behavior before recommending independent assignment."},"vestigia-vst-r10":{"id":"vestigia-vst-r10","title":"Incident 00-13","text":"Twelve Pines reports missing guests and contradictory occupancy evidence.","map":"operations","gate":"deployed","asset":"decor-folded-form","department":"Operations / 00-13","public_body":"Twelve Pines reports missing guests and contradictory occupancy evidence.\n\nThree guests are reported absent from Twelve Pines; their ordinary rooms remain associated with their belongings. Key count and room count have been reported inconsistent, and a radio response requires verification. Local staff are the primary witness. Immediate purpose is recovery and hazard assessment; classification is secondary."},"vestigia-vst-r11":{"id":"vestigia-vst-r11","title":"Missing attendance","text":"A recruit is absent following a test; records disagree with observed presence.","map":"operations","gate":"orientation","asset":"decor-folded-form","department":"Welfare / attendance","public_body":"A recruit is absent following a test; records disagree with observed presence.\n\nFollowing a test, the recruit June was reported absent from the apparatus while the instrument retained an occupancy indication. Treat the discrepancy as unresolved. A recording attributed to the missing person is a lead, not independently verified location. Keep the search open until direct return or other reliable evidence is established."},"vestigia-vst-r12":{"id":"vestigia-vst-r12","title":"Regional circular","text":"Several regional observations require follow-up; no shared cause established.","map":"operations","gate":"deployed","asset":"decor-folded-form","department":"Regional monitoring","public_body":"Several regional observations require follow-up; no shared cause established.\n\nMultiple observations from separate locations require follow-up: reported disagreement in access, persistence of signals, and inconsistent record fields. At publication no common cause is established. Retain raw measurements and avoid conflating instruments that share a source. Escalate when disagreement affects safe access or human welfare."},"vestigia-vst-r24":{"id":"vestigia-vst-r24","title":"Return entry","text":"A return entry bears the recruit’s identifier and a future date.","map":"operations","gate":"future","asset":"decor-folded-form","department":"Records / future entry","public_body":"A return entry bears the recruit’s identifier and a future date.\n\nA return entry bearing the recruit's identifier is dated later than the current record. Record the disagreement without normalizing the date. This does not establish that the stated event will occur. Compare with an independently maintained source before drawing any conclusion."},"vestigia-vst-r13":{"id":"vestigia-vst-r13","title":"Previous motel contact","text":"Civilian reports should receive a clear follow-up contact.","map":"motel","gate":"motel","asset":"decor-folded-form","department":"Civilian liaison / prior contact","public_body":"Civilian reports should receive a clear follow-up contact.\n\nReports received from civilian premises should include a named callback contact and an agreed method for updates. A request for further evidence does not close a welfare concern. Where classification remains pending, acknowledge receipt and specify the next observable step. Preserve the witness's original account separately from the administrative summary."},"vestigia-vst-r14":{"id":"vestigia-vst-r14","title":"Site survey","text":"Key count and room count disagree.","map":"motel","gate":"occupancy","asset":"decor-folded-form","department":"Site survey / Twelve Pines","public_body":"Key count and room count disagree.\n\nRecord the ordinary room count separately from the presented keys. Do not create a room entry merely to reconcile inconsistent numbering. Compare occupancy records, physical doors and the reported anomalous key. A room may be accessible under conditions not represented in the original floor plan."},"vestigia-vst-r16":{"id":"vestigia-vst-r16","title":"Signal persistence","text":"Information can be observed without a functioning conventional transmitter.","map":"motel","gate":"signal","asset":"decor-folded-form","department":"Research / carrier persistence","public_body":"Information can be observed without a functioning conventional transmitter.\n\nA received response can remain after the apparent local transmitter ceases to operate. Record the audible or measurable signal, receiver condition and the result of interrupting the apparent transmission. A persistent carrier is not proof that an original speaker remains at the transmitting site."},"vestigia-vst-r15":{"id":"vestigia-vst-r15","title":"Key XIII","text":"The key participates in a relationship involving occupancy and return.","map":"motel","gate":"key","asset":"decor-folded-form","department":"Relational object / Key XIII","public_body":"The key participates in a relationship involving occupancy and return.\n\nThe recorded intervention establishes a reproducible relation between the key, departure and return. This does not identify the manufacturer or original event responsible. Preserve the exact attested observations and distinguish a verified route from assumptions about the occupants. Access changes require a separate safety assessment."},"vestigia-vst-r17":{"id":"vestigia-vst-r17","title":"Astral survey","text":"Accessible surfaces may depend on relational orientation.","map":"astral","gate":"astral","asset":"decor-folded-form","department":"Astral survey / entry","public_body":"Accessible surfaces may depend on relational orientation.\n\nConventional maps describe measured surfaces but may not describe available adjacency. Establish a stable reference, verify a reachable return route when possible, and record changes after controlled intervention. Do not infer that a visible surface is safe to traverse. The survey is provisional."},"vestigia-vst-r18":{"id":"vestigia-vst-r18","title":"Relational geometry","text":"Distance and adjacency are not interchangeable in this domain.","map":"astral","gate":"fold","asset":"decor-folded-form","department":"Research / relational geometry","public_body":"Distance and adjacency are not interchangeable in this domain.\n\nThe observed configuration permits a relation between surfaces to change without an equivalent conventional change in separation. Preserve the observed orientation and result as separate fields. A matching departure identifier across readings need not establish a matching destination."},"vestigia-vst-r19":{"id":"vestigia-vst-r19","title":"Survey fragment","text":"An obsolete survey mark is present; its provenance is uncertain.","map":"astral_archive","gate":"archive","asset":"decor-folded-form","department":"Archives / survey fragment","public_body":"An obsolete survey mark is present; its provenance is uncertain.\n\nThe mark is compatible with an older survey convention, but author, date and custody are not established. Retain the image and its location. Compare with records of known provenance before assigning it to an earlier expedition. Similarity is a lead rather than proof."},"vestigia-vst-r22":{"id":"vestigia-vst-r22","title":"Station survey","text":"Repeated announcements do not independently establish a valid exit.","map":"dark_station","gate":"station","asset":"decor-folded-form","department":"Station survey","public_body":"Repeated announcements do not independently establish a valid exit.\n\nRepeated announcements and displayed destinations form part of the observed environment. They do not independently locate a person or establish a valid exit. Compare a route against a stable observation and distinguish signaling from actual passage. A person may choose whether to follow a verified departure."},"vestigia-vst-r23":{"id":"vestigia-vst-r23","title":"Disputed appointment","text":"An envelope bears the recruit’s personnel number and an inconsistent date. There is no way to verify its provenance here.","map":"dark_lost_property","gate":"lost_property","asset":"decor-folded-form","department":"Records / disputed appointment","public_body":"An envelope bears the recruit’s personnel number and an inconsistent date. There is no way to verify its provenance here.\n\nAn envelope in Lost Property bears an identifier consistent with the recruit and a date inconsistent with the available record. The original should remain unaltered. No issuing office or chain of custody established. Matching identifier does not establish the date, authorship, or circumstances of delivery."},"vestigia-meridian-alder-label":{"id":"vestigia-meridian-alder-label","title":"Meridian field survey / Alder Basin","text":"Meridian has placed a passive boundary-survey recorder on the public verge, outside Elsie’s property.","map":"alder_town","gate":"meridian_alder","asset":"meridian-equipment-case","department":"External correspondence / field notice","public_body":"MERIDIAN APPLIED SYSTEMS — FIELD KIT AB-04. Public verge. Passive monitoring of boundary displacement, no physical intervention. Independent operator: Meridian. This equipment is not part of the Directorate survey. Theo reports he refused a proposal to retest the old residential threshold without the resident’s authorization. The label does not establish Meridian as the source of the anomaly."},"vestigia-meridian-alder-pause":{"id":"vestigia-meridian-alder-pause","title":"Meridian survey suspension","text":"At Theo’s request, Rao confirmed that the Alder Basin unit has stopped acquiring measurements. Its case remains in place.","map":"alder_town","gate":"meridian_alder_pause","asset":"meridian-equipment-case","department":"Field operations / comparative study","public_body":"Kit AB-04 — ACQUISITION PAUSED. The resident did not authorize external testing of her property. The operator confirmed suspension for the current field survey; the status lamp is extinguished and no equipment was seized. This is not an agreement to remove Meridian from future research or grant the Directorate exclusive jurisdiction."},"vestigia-meridian-ridge-label":{"id":"vestigia-meridian-ridge-label","title":"Meridian receiver survey / Broadcast Ridge","text":"Meridian placed a separate passive receiver on the ridge. It seeks a reference signal, not the source recording or the identity of its speaker.","map":"broadcast_ridge","gate":"meridian_ridge","asset":"meridian-equipment-case","department":"External correspondence / field notice","public_body":"MERIDIAN APPLIED SYSTEMS — FIELD KIT BR-06. Public ridge trail. Passive receiver and independent clock. No recording of private testimony is authorized. The station’s main relay has not been connected by this kit. Retain the label and compare technical readings with consent; a survey device at the ridge does not prove the source of the warning."}}
const VESTIGIA_PACKETS=[{"id":"vestigia-packet-appointments","map":"reception","x":6,"y":5,"records":["vestigia-vst-r01"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-memorial","map":"reception","x":13,"y":4,"records":["vestigia-vst-r02"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-region","map":"reception","x":5,"y":4,"records":["vestigia-vst-r03"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-primer","map":"lab","x":8,"y":4,"records":["vestigia-vst-r04","vestigia-vst-r05"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-correspondence","map":"lab","x":16,"y":5,"records":["vestigia-vst-r06","vestigia-vst-r07","vestigia-vst-r08"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-return-instruments","map":"lab","x":13,"y":9,"records":["vestigia-vst-r20","vestigia-vst-r21"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-qualification","map":"operations","x":9,"y":4,"records":["vestigia-vst-r09","vestigia-vst-r10","vestigia-vst-r11"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-regional-circular","map":"operations","x":16,"y":9,"records":["vestigia-vst-r12"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-return-record","map":"operations","x":3,"y":5,"records":["vestigia-vst-r24"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-site-survey","map":"motel","x":12,"y":5,"records":["vestigia-vst-r13","vestigia-vst-r14"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-carrier","map":"motel","x":9,"y":5,"records":["vestigia-vst-r16"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-key-record","map":"motel","x":15,"y":6,"records":["vestigia-vst-r15"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-astral-survey","map":"astral","x":13,"y":15,"records":["vestigia-vst-r17"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-geometry","map":"astral","x":13,"y":5,"records":["vestigia-vst-r18"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-survey-fragment","map":"astral_archive","x":9,"y":13,"records":["vestigia-vst-r19"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-station-survey","map":"dark_station","x":10,"y":7,"records":["vestigia-vst-r22"],"label":"ARCHIVE RECORD"},{"id":"vestigia-packet-appointment-envelope","map":"dark_lost_property","x":10,"y":5,"records":["vestigia-vst-r23"],"label":"ARCHIVE RECORD"}]
func _init():
	dossier_definition=SpecimenArchive.definition()
	coherence.configure()
	var personhood_data=JSON.parse_string(FileAccess.get_file_as_string("res://data/personhood-dialogue.json"))
	if personhood_data is Dictionary:personhood_definition=personhood_data
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/reference.json"))
	AlderLife.install(data.maps)
	for name in Morrow.MOVES:
		assert(not data.moves.has(name));data.moves[name]=Morrow.MOVES[name].duplicate(true)
	for name in Occupant.MOVES:
		assert(not data.moves.has(name));data.moves[name]=Occupant.MOVES[name].duplicate(true)
	# ARSENAL last-resort action: never learned, equipped or stored in PP.
	data.moves["Strain"]={"type":"Neutral","kind":"physical","power":7,"pp":0,"effect":"strain"}
	# Translate proposed techniques to the existing small-number balance model.
	# Existing named moves are left untouched; no replacing canonical effects.
	var tactical_moves={
		"Mimetic Pulse":{"type":"Memetic","kind":"special","power":9,"pp":8,"effect":"mark"},
		"Borrowed Syllable":{"type":"Memetic","kind":"special","power":12,"pp":7,"effect":"consume_mark"},
		"Harmonic Shelter":{"type":"Patterned","kind":"support","power":0,"pp":6,"effect":"guard"},
		"Dissonant Resolution":{"type":"Patterned","kind":"special","power":14,"pp":5,"effect":"guard_break","stage_effect":"clear_boosts"},
		"Index Target":{"type":"Patterned","kind":"support","power":0,"pp":8,"effect":"mark"},
		"Recursive Strike":{"type":"Patterned","kind":"special","power":12,"pp":8,"effect":"consume_mark"},
		"Exposure":{"type":"Light","kind":"support","power":0,"pp":8,"effect":"mark"},
		"Radiant Fracture":{"type":"Light","kind":"special","power":13,"pp":7,"effect":"consume_mark"},
		"Force Arrest":{"type":"Telekinetic","kind":"special","power":8,"pp":8,"effect":"interrupt_charge"},
		"Vector Impact":{"type":"Telekinetic","kind":"physical","power":13,"pp":7,"effect":"bonus_charge"},
		"Terminal Dissolution":{"type":"Entropy","kind":"special","power":14,"pp":6,"effect":"guard_break"},
		"Fault in Logic":{"type":"Paradox","kind":"physical","power":14,"pp":6,"effect":"guard_break"},
		"Spore Bloom":{"type":"Mold","kind":"support","power":0,"pp":7,"effect":"colonize"},
		"Symbiotic Growth":{"type":"Mold","kind":"support","power":0,"pp":6,"effect":"symbiosis"},
		"Drowsing Whisper":{"type":"Dream","kind":"support","power":0,"pp":6,"effect":"drowse"},
		"Fracture Seal":{"type":"Altered","kind":"physical","power":9,"pp":7,"effect":"fracture"},
		"Corrosion":{"type":"Entropy","kind":"special","power":11,"pp":8,"accuracy":90,"effect":"dissolve"},
		"Blind Interval":{"type":"Darkness","kind":"support","power":0,"pp":6,"effect":"disorient"},
		"Anchoring Field":{"type":"Threshold","kind":"support","power":0,"pp":6,"effect":"anchor"},
		"Recomposition":{"type":"Art","kind":"support","power":0,"pp":6,"effect":"cleanse"},
		"False Signal":{"type":"Memetic","kind":"support","power":0,"pp":6,"effect":"false_signal"},
		"Resonance Pulse":{"type":"Paranatural","kind":"special","power":12,"pp":8,"accuracy":95,"effect":"resonance_field"},
		"Higher Projection":{"type":"Astral","kind":"support","power":0,"pp":6,"effect":"projection"},
		"Deferred Impact":{"type":"Temporal","kind":"special","power":15,"pp":7,"effect":"deferred_hit"},
		"Chronal Shelter":{"type":"Temporal","kind":"support","power":0,"pp":6,"effect":"chronal_shelter"},
		"Property Discharge":{"type":"Altered","kind":"physical","power":12,"pp":7,"effect":"property_discharge"},
		"Living Stroke":{"type":"Art","kind":"special","power":14,"pp":7,"effect":"living_stroke","alternate_category":true},
		"Field Stabilization":{"type":"Paranatural","kind":"support","power":0,"pp":6,"effect":"field_stabilization"}
	}
	for name in tactical_moves:
		assert(not data.moves.has(name))
		data.moves[name]=tactical_moves[name]
	# The existing temporal strike resolves a fraction of a second earlier.
	data.moves["Second Before"]["priority"]=1
	# Retain signature effects and add the requested stage identities on
	# new encounters. Existing saves did not have stat stages.
	for key in {"Object Shift":"raise_def","Quiet Ruin":"lower_def","Recomposition":"invert_negative","Ontic Exception":"reverse","Terminal Dissolution":"clear_boosts"}:
		data.moves[key]["stage_effect"]={"Object Shift":"raise_def","Quiet Ruin":"lower_def","Recomposition":"invert_negative","Ontic Exception":"reverse","Terminal Dissolution":"clear_boosts"}[key]
	data.moves["Impossible Angle"]["ignore_defense_stage"]=true

	data.family_progression=JSON.parse_string(FileAccess.get_file_as_string("res://data/family-progression.json")).families
	for key in VESTIGIA_RECORDS:
		data.environmentStories[key]=VESTIGIA_RECORDS[key].duplicate(true)
	for key in AlderLife.RECORDS:
		data.environmentStories[key]=AlderLife.RECORDS[key].duplicate(true)
	for key in MeridianEvidence.RECORDS:
		data.environmentStories[key]=MeridianEvidence.RECORDS[key].duplicate(true)
	data.environmentStories[CRISIS_COMPARISON_ID]=CRISIS_COMPARISON_RECORD.duplicate(true)
	data.environmentStories[RELAY_WARNING_ID]=RELAY_WARNING_RECORD.duplicate(true)
	data.environmentStories[MERIDIAN_VISITOR_ID]=MERIDIAN_VISITOR_RECORD.duplicate(true)
	data.environmentStories[MERIDIAN_ANCHOR_ID]=MERIDIAN_ANCHOR_RECORD.duplicate(true)
	data.environmentStories[MERIDIAN_OVERSIGHT_ID]=MERIDIAN_OVERSIGHT_RECORD.duplicate(true)
	data.environmentStories[SwitchbackRefuge.SUPPLIES]={"id":SwitchbackRefuge.SUPPLIES,"title":"Dry blankets collected","map":SwitchbackRefuge.MAP,"asset":"alder-recovery-bag","text":"Lena authorized the transfer of dry supplies to the neighboring porch."}
	data.environmentStories[SwitchbackRefuge.OPENED]=SwitchbackRefuge.RECORD.duplicate(true)
	data.environmentStories[OrdinaryHours.MAREN_RETURNED]={"id":OrdinaryHours.MAREN_RETURNED,"title":"Maren’s new assignment","map":"reception","asset":"archive-folio-directorate","text":"Maren has returned to Personnel at the north workstation. Her original transfer is preserved separately from her active desk assignment."}
	data.interstice_experiments=JSON.parse_string(FileAccess.get_file_as_string("res://data/interstice-experiments.json")).experiments
	case_definitions=JSON.parse_string(FileAccess.get_file_as_string("res://data/case-definitions.json"))
	encounter_profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/encounter-profiles.json"))
	traversal_definitions=JSON.parse_string(FileAccess.get_file_as_string("res://data/traversal.json"))
	rhea_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/field-case-rhea.json"))
	rhea_personal_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/rhea-personal.json"))
	orientation_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/orientation-case.json"))
	interactive_prologue_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/orientation-prologue.json"))
	attachment_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/attachment-trial.json"))
	antechamber_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/antechamber.json"))
	climax_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/climax-convergence.json"))
	recording_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/recording-trial.json"))
	assignment_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/assignment-briefing.json"))
	elevator_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/elevator-transit.json"))
	midpoint_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/rhea-midpoint.json"))
	witness_interviews=JSON.parse_string(FileAccess.get_file_as_string("res://data/witness-interviews.json"))
	field_phenomena=JSON.parse_string(FileAccess.get_file_as_string("res://data/field-phenomena.json"))
	habitats=JSON.parse_string(FileAccess.get_file_as_string("res://data/habitat-ecology.json")).habitats
	realm_story=JSON.parse_string(FileAccess.get_file_as_string("res://data/realm-story.json"))
	aftercare_definition=JSON.parse_string(FileAccess.get_file_as_string("res://data/twelve-pines-aftercare.json"))
	liminal_story=JSON.parse_string(FileAccess.get_file_as_string("res://data/liminal-story.json"))
	var humanity=JSON.parse_string(FileAccess.get_file_as_string("res://data/humanity-scenes.json"))
	if humanity is Dictionary:humanity_definition=humanity
	Aftercare.register_records(data,aftercare_definition)
	Reception.register_records(data)
	StarterContact.register_records(data)
	ReceiverTrace.register_records(data)
	new_case()
func new_case():
	if conduit!=null:conduit.pause()
	cancel_starter_experiment()
	g = data.initial.duplicate(true)
	g.castIntroductions=[]
	g.coherence=CoherenceLedger.empty()
	g.ordinaryHours=OrdinaryHours.fresh()
	g.alderBasin=AlderBasin.fresh()
	g.interference=Interference.fresh()

	g.deadAirChapter=DeadAirChapter.fresh()
	g.personhood=Personhood.fresh()
	g.dossierRecovered=[]
	g.vestibule=Specimens.fresh()
	g.conduit=Conduit.fresh_case()
	g.directExposure=DirectExposure.fresh()
	g.xpShare=true
	g.ecology=Ecology.fresh(1+posmod(Time.get_ticks_usec(),Ecology.MOD-1))
	g.fieldPopulation=Population.fresh()
	g.supplies=INITIAL_SUPPLIES.duplicate(true)
	g.liminalChapter=Liminal.fresh()
	g.returnSpine=ReturnSpine.fresh()
	g.astralTopology=AstralTopology.fresh()
	g.darkTopology=DarkTopology.fresh()
	g.progressionSchema=2
	g.worldLayoutSchema=1
	g.countyLayoutSchema=1
	g.lastCall=LastCall.fresh()
	g.battleSchema=1
	g.encounterSchema=1
	g.rituals={}
	g.fieldReadings={}
	g.realmChoices={"astral":null,"dark":null}
	g.caseTheories={}
	g.traversal={}
	g.rheaCase={"offered":false,"found":false,"choice":null}
	g.rheaEvaluation=null
	g.rheaMotivation=null
	g.orientationDebrief=null
	g.orientationEvent=InteractivePrologue.fresh()
	g.attachmentTrial="unseen"
	g.recordingTrial=RecordingTrial.fresh()
	g.antechamber="unseen"
	g.elevatorEvent=ElevatorTransit.fresh()
	g.labIntro="unseen"
	g.midpointChoice=null
	g.closingChoice=null
	g.fieldCorrelation={"links":{},"filed":false}
	g.witnessCase={"offered":false,"choice":null,"reported":false}
	staff_runtime=AlderLife.initial(self) if g.map in AlderLife.MAPS else DirectorateStaff.initial(self)
	last_message = "Report to Personnel & Training."
func set_difficulty(mode:String)->bool:
	if direct_exposure_active() or g.battle!=null or not Difficulty.MODES.has(mode):return false
	g.difficulty=mode;return true
func set_xp_share(enabled:bool)->bool:
	if direct_exposure_active() or g.battle!=null:return false
	g.xpShare=enabled;return true
func note(text: String) -> Dictionary:
	last_message = text
	g.log.append(text)
	while g.log.size()>12: g.log.pop_front()
	return {"kind":"dialogue","message":text,"pages":[]}
func flag(k: String) -> bool:
	if k.begins_with("memetic_commit_") or k in ["alder_square_commit","alder_trail_commit"]:return g.observations.has(k)
	if k=="deadAirRelayAccepted":return Relay06.admitted(g)
	if k=="deadAirRelayVerified":return Relay06.verified(g)
	if k=="deadAirRelayQuiet":return g.deadAirChapter.get("relay",{}).get("route","")=="quiet"
	if k=="deadAirChapterVerified":return DeadAirChapter.gate(g) and g.deadAirChapter.marker
	if k=="alderHabitatOpen":return AlderBasin.admitted(g) and g.alderBasin.phase in ["surveying","resolved","closed"]
	if k=="lastCallAccepted":return g.lastCall.accepted
	if k=="lastCallAccess":return g.lastCall.route!=null
	if k=="keyPassage":return g.rituals.get("key",{}).get("traced",false) and g.traversal.has("staff-passage")
	if k=="astralArchiveOpen":return AstralTopology.archive_open(g)
	if k=="astralArchiveFiled":return AstralTopology.gallery_open(g)
	if k=="astralGalleryWitness":return AstralTopology.tribunal_open(g)
	if k=="astralTribunalReturn":return astral_expanded() and g.liminalChapter.guardian!=null
	if k=="astralApproach":return g.traversal.has("astral-approach-span")
	if k=="astralCrown":return g.flags.get("astralWest",false) and g.flags.get("astralEast",false) and (not liminal_strict() or g.liminalChapter.guardian!=null)
	if k=="darkUnderpassCrossed":return DarkTopology.crossed(g)
	if k=="darkSignalVerified":return DarkTopology.verified(g)
	if k=="liminalLostAccess":return liminal_strict() and g.liminalChapter.loop==3
	if k=="darkStreetCleared":return g.flags.get("darkPhone",false) and g.flags.get("darkTicket",false) and (not liminal_strict() or (g.liminalChapter.loop==3 and g.liminalChapter.lost))
	if k=="darkStationCleared":return g.flags.get("darkBoard",false) and g.flags.get("darkJune",false) and (not liminal_strict() or g.liminalChapter.lost)
	return g.flags.get(k,false)
func map_data() -> Dictionary: return data.maps[g.map]
func position() -> Vector2i: return Vector2i(int(g.x),int(g.y))
func valid_cell(pos: Vector2i, m: Dictionary) -> bool:
	if m.has("memetic_bridge_cells") and not flag("memetic_commit_interior") and m.memetic_bridge_cells.any(func(x):return Vector2i(int(x[0]),int(x[1]))==pos):return false
	if (m.get("memetic_locus",false) or str(m.get("name",""))=="Relay 06 — Resonant Interior") and g.get("deadAirChapter",{}).get("relay",{}).get("route","")=="quiet" and pos.x>=25 and pos.x<=30 and pos.y<=5:return false
	return pos.x>=0 and pos.y>=0 and pos.x<int(m.width) and pos.y<int(m.height) and (m.walk[pos.y*int(m.width)+pos.x] or (g.map=="guest12" and str(m.get("name"))==str(map_data().name) and g.antechamber in ["open","filed"] and pos in [Vector2i(14,3),Vector2i(15,3)]) or (str(m.get("name"))==str(map_data().name) and (Traversal.extra_cell(traversal_definitions,g.traversal,str(g.map),pos) or LastCall.extra_cell(g,str(g.map),pos) or AstralTopology.extra_cell(g,str(g.map),pos) or DarkTopology.extra_cell(g,str(g.map),pos)))) and not (g.map=="annex" and pos==Vector2i(9,6) and not flag("annexSolved"))
func causal_return()->bool:return ReturnSpine.causal(g)
func astral_expanded()->bool:return AstralTopology.active(g)
func dark_expanded()->bool:return DarkTopology.active(g)
func door_visible(d:Dictionary)->bool:return AstralTopology.visible_door(g,str(g.map),d) and DarkTopology.visible_door(g,str(g.map),d)
func first_astral_rupture()->bool:return causal_return() and g.returnSpine.ruptured and not g.returnSpine.returned
func return_blocks_door(d:Dictionary)->bool:
	return causal_return() and g.returnSpine.ruptured and d.to=="expedition" and (str(g.map).begins_with("astral") and not g.returnSpine.returned or str(g.map).begins_with("dark_") and flag("darkFiled") and not g.returnSpine.dark_exit)
func vestigia_gate(record:Dictionary,c:Dictionary)->bool:
	var f=c.get("flags",{});var spine=c.get("returnSpine",{});var lim=c.get("liminalChapter",{})
	match str(record.gate):
		"public":return true
		"registered":return f.get("register",false)
		"orientation":return f.get("orientation",false)
		"meridian":return lim.get("astral_return",false)
		"meridian_alder":return lim.get("astral_return",false) and c.get("alderBasin",{}).get("phase","idle") in ["investigating","surveying","resolved","closed"]
		"meridian_alder_pause":return vestigia_gate(VESTIGIA_RECORDS["vestigia-meridian-alder-label"],c) and c.get("observations",[]).has("vestigia-meridian-alder-label")
		"meridian_ridge":return lim.get("astral_return",false) and c.get("deadAirChapter",{}).get("consent",false) and c.get("deadAirChapter",{}).get("phase","idle") not in ["idle","accepted"]
		"training":return f.get("training",false)
		"deployed":return f.get("deployed",false)
		"motel":return c.get("visited",[]).has("motel")
		"occupancy":return "register" in c.get("evidence",[]) and c.get("visited",[]).has("motel")
		"key":return c.get("rituals",{}).get("key",{}).get("traced",false) and c.get("traversal",{}).has("staff-passage")
		"signal":return lim.get("hook",false)
		"astral":return f.get("astralAccess",false)
		"fold":return c.get("traversal",{}).has("astral-fold") or lim.get("lens",false)
		"archive":return c.get("visited",[]).has("astral_archive")
		"switch":return spine.get("returned",false) and spine.get("artifact","none") in ["examined","socketed","ready"]
		"tether":return spine.get("artifact","none")=="ready"
		"station":return f.get("darkBoard",false)
		"lost_property":return c.get("visited",[]).has("dark_lost_property")
		"future":return spine.get("future",false)
	return false
# The public document projection uses the existing discovery receipt and the original gate.
func institutional_record(id:String)->Dictionary:
	if MeridianEvidence.RECORDS.has(id):return MeridianEvidence.record(g,id)
	if id==SwitchbackRefuge.OPENED:return SwitchbackRefuge.RECORD.duplicate(true) if SwitchbackRefuge.opened(g) else {}
	if AlderLife.RECORDS.has(id):return AlderLife.record(g,id)
	if id==MERIDIAN_OVERSIGHT_ID:
		return MERIDIAN_OVERSIGHT_RECORD.duplicate(true) if g.observations.has(id) and meridian_oversight_history_valid(g) else {}
	if id==MERIDIAN_ANCHOR_ID:
		return MERIDIAN_ANCHOR_RECORD.duplicate(true) if g.observations.has(id) and meridian_anchor_history_valid(g) else {}
	if id==MERIDIAN_VISITOR_ID:
		return MERIDIAN_VISITOR_RECORD.duplicate(true) if g.observations.has(id) and meridian_visitor_history_valid(g) else {}
	if id==RELAY_WARNING_ID:
		return RELAY_WARNING_RECORD.duplicate(true) if g.observations.has(id) and relay_warning_history_valid(g) else {}
	if id==CRISIS_COMPARISON_ID:
		return CRISIS_COMPARISON_RECORD.duplicate(true) if g.observations.has(id) and crisis_comparison_history_valid(g) else {}
	if not VESTIGIA_RECORDS.has(id) or not g.observations.has(id):return {}
	var record=VESTIGIA_RECORDS[id]
	if not vestigia_gate(record,g):return {}
	return record.duplicate(true)
func vestigia_eligible(packet:Dictionary,c:Dictionary)->Array:
	return packet.records.filter(func(id):return not c.get("observations",[]).has(id) and vestigia_gate(VESTIGIA_RECORDS[id],c))
func vestigia_points()->Array:
	var result=[]
	for packet in VESTIGIA_PACKETS:
		if packet.map!=g.map or vestigia_eligible(packet,g).is_empty():continue
		var pos=Vector2i(packet.x,packet.y)
		if not valid_cell(pos,map_data()) or not door_at(pos).is_empty():continue
		if map_data().points.any(func(p):return Vector2i(p.x,p.y)==pos):continue
		if DirectorateStaff.points(self).any(func(p):return Vector2i(p.x,p.y)==pos):continue
		if SpecimenArchive.points(self,dossier_definition).any(func(p):return Vector2i(p.x,p.y)==pos):continue
		var names={"vestigia-packet-appointments":"APPOINTMENT REVIEW","vestigia-packet-memorial":"MEMORIAL REGISTER","vestigia-packet-region":"REGIONAL SURVEY","vestigia-packet-primer":"FIELD PRIMER","vestigia-packet-correspondence":"WORKING MODELS","vestigia-packet-return-instruments":"RETURN INSTRUMENT RECORDS","vestigia-packet-qualification":"FIELD QUALIFICATION FILE","vestigia-packet-regional-circular":"REGIONAL CIRCULAR","vestigia-packet-return-record":"RETURN ENTRY COPY","vestigia-packet-site-survey":"MOTEL SITE FILE","vestigia-packet-carrier":"SIGNAL OBSERVATION","vestigia-packet-key-record":"KEY XIII RECORD","vestigia-packet-astral-survey":"ASTRAL SURVEY","vestigia-packet-geometry":"RELATION NOTES","vestigia-packet-survey-fragment":"SURVEY FRAGMENT","vestigia-packet-station-survey":"STATION SURVEY","vestigia-packet-appointment-envelope":"MISFILED ENVELOPE"}
		var ink={"vestigia-packet-return-record":"future-return-slip-world","vestigia-packet-station-survey":"foundry-station-dispatch-record"}
		result.append(DirectorateContinuity.packet({"id":packet.id,"x":pos.x,"y":pos.y,"kind":"story","label":names.get(packet.id,packet.label),"asset":ink.get(packet.id,SpecimenArchive.packet_presentation(str(packet.map)).asset),"research_packet":true,"vestigia":true}))
	return result
func recover_vestigia_packet(id:String,path=SAVE_PATH)->Dictionary:
	if g.battle!=null or direct_exposure_active():return {}
	var found=vestigia_points().filter(func(p):return p.id==id)
	if found.size()!=1 or abs(int(found[0].x)-int(g.x))+abs(int(found[0].y)-int(g.y))>1:return {}
	var packet=VESTIGIA_PACKETS.filter(func(p):return p.id==id)[0]
	var ids=vestigia_eligible(packet,g)
	if ids.is_empty():return {}
	for record in ids:g.observations.append(record)
	if not save_case(path):
		for record in ids:g.observations.erase(record)
		return note("Archive recovery was not saved. Please inspect the record again.")
	var pages=[]
	for record in ids:
		var content=VESTIGIA_RECORDS[record]
		pages.append({"speaker":"ARCHIVE / "+content.title.to_upper(),"role":"","text":content.text,"record_id":record,"music_cue":"vestigia_memorial" if record=="vestigia-vst-r02" else ""})
	return {"kind":"dialogue","pages":pages,"message":"Filed "+str(ids.size())+" institutional record"+("s" if ids.size()>1 else "")+" in Observations."}
# Noor is an existing canonical witness, not a new character. Rhea's closing
# account places Noor downstairs for tea. Only a completed voluntary bird
# return and an unrestricted disposition allow that optional physical visit.
func motel_noor_at_tea()->bool:
	return flag("resolved") and flag("certification") and g.closingChoice!=null and g.decision in ["protect","monitor"] and bool(g.liminalChapter.mara) and bool(g.witnessCase.reported) and aftercare_status("noor")==3
func motel_noor_point()->Dictionary:
	if g.map!="motel" or not motel_noor_at_tea():return {}
	var pos=Vector2i(6,5)
	if not valid_cell(pos,map_data()) or not door_at(pos).is_empty() or map_data().points.any(func(p):return Vector2i(p.x,p.y)==pos):return {}
	return {"id":"occupant","label":"NOOR","kind":"npc","asset":"map-occupant","x":pos.x,"y":pos.y,"tea_visitor":true}
const DirectorateContinuity=preload("res://scripts/DirectorateContinuity.gd")
func directorate_handoff(door:Dictionary)->Array:return DirectorateContinuity.handoff(self,door)
func point_available(id:String)->bool:
	if id in [SwitchbackRefuge.KIT_POINT,SwitchbackRefuge.PORCH_POINT]:return SwitchbackRefuge.available(g,id)
	if id==MERIDIAN_OVERSIGHT_POINT:return meridian_oversight_pending()
	if g.map=="alder_habitat" and id in ["wild-alder-sporelet","wild-alder-knocket"]:return false
	if g.map in DirectorateContinuity.MAPS and id in ["register","briefing","rival","rhea-closing"]:return DirectorateContinuity.admitted(self,id)
	if id.begins_with("chapter2-"):return DeadAirChapter.available(self,id)
	if AlderLife.is_new(id):return AlderLife.available(g,id) and AlderBasin.gate(g)
	if id.begins_with("alder-"):return AlderBasin.available(self,id)
	if id.begins_with("ordinary-"):return OrdinaryHours.available(self,id)
	if id=="occupant" and motel_noor_at_tea():return g.map=="motel" and not motel_noor_point().is_empty()
	if id.begins_with("vestigia-witness-"):return EpisodeConclusion.witness_active(self,id)
	if id.begins_with("vestigia-packet-"):return vestigia_points().any(func(p):return p.id==id)
	if id.begins_with("research-packet-"):return not SpecimenArchive.packet_at(self,dossier_definition,id).is_empty()
	if DirectorateStaff.is_staff(id):return DirectorateStaff.available(self,id)
	if g.map=="expedition" and causal_return() and id in ["realm-astral","realm-dark","realm-return-desk","realm-june-return"]:return false
	if g.fieldPopulation.resolved.has(str(g.map)+":"+id):return false
	if id=="wild101" and g.directExposure.resolved.has(str(g.map)+":"+id):return false
	if DarkTopology.MAPS.has(g.map):
		if not dark_expanded():return false
		if id=="underpass-chalk":return g.darkTopology.light!=null
		if id in DarkTopology.CIRCUIT_READINGS or id=="signal-patchboard":return g.observations.has("signal-june")
		if flag("darkFiled") and id in ["underpass-june","signal-june"]:return false
	if AstralTopology.MAPS.has(g.map):
		if not astral_expanded():return false
		if id=="gallery-echo" or id=="gallery-extra" or id=="gallery-wild24":return g.astralTopology.gallery!=null
		if id in AstralTopology.TRIBUNAL_READINGS and id!="tribunal-voice":return g.observations.has("tribunal-voice")
		if id=="tribunal-guardian":return AstralTopology.guardian_open(g) and g.liminalChapter.guardian==null
	if astral_expanded() and g.map=="astral" and id=="astral-terminus":return false
	if astral_expanded() and g.map=="astral" and id=="wild110":return g.liminalChapter.guardian!=null
	if id=="return-radio":return causal_return() and flag("resolved") and g.liminalChapter.mara and not g.liminalChapter.hook
	if id=="return-switch":return causal_return() and g.returnSpine.returned
	if id=="return-june":return causal_return() and g.returnSpine.dark_exit
	if id in LastCall.POINTS:return LastCall.available(g,id)
	if id=="field-wagon":return flag("deployed")
	if id==Reception.CONTACT:return not g.visited.has("orientation")
	if id in ["inez","cal"]:return flag("roomAccess") and flag("spoke")
	if id=="key-staff-ledger":return flag("keyPassage")
	if id=="rhea-closing":return flag("certification")
	if id=="rhea-thirteen":return flag("boss")
	if id=="realm-june-return":return flag("darkFiled")
	if id=="dark-june-platform" and causal_return() and g.returnSpine.ruptured:return not g.returnSpine.dark_exit
	if id in ["dark-june-platform","dark-june-street","dark-june","astral-guide","astral-june"]:return not flag("darkFiled")
	if id=="astral-fold-console":return liminal_strict() and flag("astralApproach")
	if id=="astral-witness-lens":return liminal_strict() and g.traversal.has("astral-fold")
	if id=="dark-loop-marker":return liminal_strict() and g.liminalChapter.loop in [1,2,3]
	if id=="dark-side-alley":return liminal_strict() and g.liminalChapter.loop>=2
	if id=="traversal-astral-fold":return flag("astralWest") and not liminal_strict()
	if id=="traversal-astral-approach":return flag("astralLamps")
	if id==antechamber_definition.memory:return g.antechamber in ["open","filed"]
	if id==midpoint_definition.point:return flag("deployed") and flag("roomAccess")
	return id!=rhea_definition.object or not bool(g.rheaCase.found)
# A manifestation is an optional, non-blocking native field point. Static
# authored points and exits retain priority. No mutation of the map registry.
func habitat_point()->Dictionary:
	if not g.ecology.enabled or not habitats.has(g.map) or not flag("deployed"):return {}
	var spawn=g.ecology.regions.get(g.map,{}).get("spawn")
	if spawn==null or not Ecology.eligible(habitats[g.map],str(spawn.species)):return {}
	return {"id":"wild-habitat-"+str(spawn.serial),"x":spawn.x,"y":spawn.y,"kind":"wild","entity":spawn.species,"asset":spawn.species+"-front","label":data.entities[spawn.species].name+" · WILD","habitat":true}
func field_points()->Array:
	var points=[]
	for p in map_data().points:
		if p.get("alder_legacy",false):continue
		if str(p.id).begins_with("chapter2-") and not DeadAirChapter.available(self,str(p.id)):continue
		if str(p.id).begins_with("alder-") and not point_available(str(p.id)):continue
		if p.id=="occupant" and g.map=="thirteen" and motel_noor_at_tea():continue
		if g.fieldPopulation.resolved.has(Population.site(str(g.map),p)) or (p.id=="wild101" and g.directExposure.resolved.has(Population.site(str(g.map),p))):continue
		var projected=Population.projected(g.fieldPopulation,str(g.map),p)
		if g.map in AlderLife.MAPS:projected=AlderLife.projected(self,projected)
		if g.map in DirectorateContinuity.MAPS:
			if not DirectorateContinuity.admitted(self,str(p.id)):continue
			projected=DirectorateContinuity.point(self,projected)
		if p.id=="alder-meridian-case" and g.observations.has("vestigia-meridian-alder-pause"):
			projected=projected.duplicate(true);projected.label="MERIDIAN / PAUSED"
		if causal_return() and g.map=="dark_platform" and p.id=="dark-exit-note" and flag("darkFiled") and not g.returnSpine.dark_exit:
			projected=projected.duplicate()
			projected.label="REAL EXIT LIGHT"
		points.append(projected)
	var spawn=habitat_point()
	if not spawn.is_empty():points.append(spawn)
	var tea=motel_noor_point()
	if not tea.is_empty():points.append(tea)
	points.append_array(DirectorateStaff.points(self))
	points.append_array(SpecimenArchive.points(self,dossier_definition))
	points.append_array(vestigia_points())
	points.append_array(EpisodeConclusion.witness_points(self,points))
	points.append_array(OrdinaryHours.points(self,points))
	points.append_array(AlderBasin.points(self,points))
	points.append_array(DeadAirChapter.points(self,points))
	points.append_array(SwitchbackRefuge.points(self,points))
	var visitor=meridian_oversight_point(points)
	if not visitor.is_empty():points.append(visitor)
	return points
func set_ecology_enabled(enabled:bool)->bool:
	if g.battle!=null or direct_exposure_active():return false
	g.ecology.enabled=enabled;return true
func habitat_candidates()->Array:
	var m=map_data();var origin=position()
	var reached={origin:0};var queue=[origin];var cursor=0;var candidates=[]
	var blocked={}
	for p in m.points:blocked[Vector2i(p.x,p.y)]=true
	for p in field_points():blocked[Vector2i(p.x,p.y)]=true
	for d in m.doors:blocked[Vector2i(d.x,d.y)]=true
	while cursor<queue.size():
		var pos:Vector2i=queue[cursor];cursor+=1
		var distance:int=reached[pos]
		if distance>=6:continue
		for v in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
			var cell=pos+v
			if reached.has(cell) or blocked.has(cell) or not valid_cell(cell,m):continue
			reached[cell]=distance+1;queue.append(cell)
			if distance<1 or not m.walk[cell.y*int(m.width)+cell.x]:continue
			# Keep the recruit, doors, objective interactions and narrow passages clear.
			var open_sides=0;var near_point=false
			for direction in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
				var next=cell+direction
				if blocked.has(next):near_point=true
				elif valid_cell(next,m):open_sides+=1
			if not near_point and open_sides>=3:candidates.append(cell)
	return candidates
func active_habitat_profile(map_id:String)->Dictionary:
	var h=habitats.get(map_id,{})
	if h.is_empty():return {}
	var profile=h.duplicate(true)
	var eligible=[]
	var recovery=[]
	for e in profile.entries:
		if e.get("status","")!="eligible":continue
		if e.get("requires_relay_closed",false) and g.deadAirChapter.relay.phase!="closed":continue
		var case_id=str(e.get("recovery_case",""))
		if case_id.is_empty():eligible.append(e);continue
		if quest_status(case_id)=="active" and g.fieldPopulation.resolved.has(str(e.get("lost_site",""))):recovery.append(e)
	# Active recovery cases retain priority over ordinary roaming specimens.
	profile.entries=recovery if not recovery.is_empty() else eligible
	return profile
# The chosen field lead remains in slot zero; if incapacitated, a conscious
# companion can still make observations and regional ecology remains active.
func conscious_field_partner()->int:
	return g.party.find_custom(func(u):return u.hp>0)
# Native idle patrol moves already-existing individuals only. It neither
# advances the player's step counter nor rolls encounter spawning/cooldown.
# A standing recruit cannot be forced into combat by an idle patrol.
func population_blocked_points()->Array:
	var blocked=[]
	for p in field_points():
		if p.kind!="wild":blocked.append(Vector2i(p.x,p.y))
	return blocked
# Staff do not depend on wild ecology, partner health, or deployment. The
# caller invokes only when the field is idle and no navigation/input is queued.
func patrol_staff_idle(_tick:int)->bool:
	if coherence_busy() or g.map not in ["reception","lab","operations"]+AlderLife.MAPS:return false
	var result=AlderLife.patrol(self) if g.map in AlderLife.MAPS else DirectorateStaff.patrol(self)
	staff_runtime=result.runtime
	return bool(result.moved)
func patrol_idle(tick:int)->bool:
	if not g.ecology.enabled or not flag("deployed") or g.battle!=null or direct_exposure_active() or elevator_in_transit() or lab_intro_pending() or conscious_field_partner()<0:return false
	if not data.maps.has(g.map):return false
	var prior_positions=g.fieldPopulation
	var prior_ecology=g.ecology
	var spawn=habitat_point()
	var native_map=map_data()
	var pos=position()
	# Persist only the existing authoritative positions. The timing cadence is
	# a non-durable presentation clock; the actual positions remain save state.
	var step=3*(int(g.steps/3)+1+posmod(tick,4))
	g.fieldPopulation=Population.patrol(g.fieldPopulation,str(g.map),native_map,step,pos,spawn,population_blocked_points(),field_phenomena)
	# A visible habitat resident can patrol while the recruit pauses. Do not
	# generate a new resident here, and avoid the recruit's cell altogether.
	if not spawn.is_empty():
		var at=Vector2i(spawn.x,spawn.y)
		var distance=abs(at.x-pos.x)+abs(at.y-pos.y)
		if distance>1 and distance<=9:
			var blocked=[pos]
			for p in field_points():
				if not p.get("habitat",false):blocked.append(Vector2i(p.x,p.y))
			for p in native_map.points:blocked.append(Vector2i(p.x,p.y))
			for d in native_map.doors:blocked.append(Vector2i(d.x,d.y))
			g.ecology=Ecology.roam(g.ecology,str(g.map),native_map,blocked,pos,str(field_phenomena.get(spawn.entity,{}).get("visual","")),Ecology.regional_behavior(field_phenomena,str(spawn.entity),str(g.map)))
	return g.fieldPopulation!=prior_positions or g.ecology!=prior_ecology
func advance_ecology():
	if not g.ecology.enabled or not habitats.has(g.map) or not flag("deployed") or conscious_field_partner()<0:return
	var spawn=habitat_point()
	if spawn.is_empty():
		var profile=active_habitat_profile(g.map)
		if not profile.get("entries",[]).is_empty():g.ecology=Ecology.step(g.ecology,g.map,profile,habitat_candidates(),position(),map_data(),field_phenomena)
	elif (int(g.steps)+1)%2==0:
		var blocked=[]
		for p in field_points():
			if not p.get("habitat",false):blocked.append(Vector2i(p.x,p.y))
		for p in map_data().points:
			blocked.append(Vector2i(p.x,p.y))
		for d in map_data().doors:blocked.append(Vector2i(d.x,d.y))
		g.ecology=Ecology.roam(g.ecology,str(g.map),map_data(),blocked,position(),str(field_phenomena.get(spawn.entity,{}).get("visual","")),Ecology.regional_behavior(field_phenomena,str(spawn.entity),str(g.map)))
		var moved=habitat_point()
		if not moved.is_empty() and Vector2i(moved.x,moved.y)==position():interact(str(moved.id))
func point_at(pos: Vector2i) -> Dictionary:
	for p in field_points():
		if Vector2i(p.x,p.y)==pos and point_available(str(p.id)):return p
	return {}
# Read-only snapshot for one synchronous navigation calculation. Rebuild on
# each request: moving staff, habitat encounters, discoveries, and state changes
# can alter admission between requests. Keep the first available native point.
func navigation_point_index()->Dictionary:
	var occupied={}
	for p in field_points():
		var at=Vector2i(p.x,p.y)
		if not occupied.has(at) and point_available(str(p.id)):occupied[at]=p
	return occupied
func door_open(d:Dictionary)->bool:
	if d.is_empty() or not door_visible(d):return false
	if return_blocks_door(d):return false
	if causal_return() and g.map=="operations" and d.to=="expedition":return false
	if d.has("gate") and not flag(d.gate):
		if g.map=="dark_street" and d.to=="dark_station" and liminal_strict() and g.liminalChapter.loop==0 and flag("darkPhone") and flag("darkTicket"):return true
		return false
	# Already trained/legacy saves remain compatible; a fresh recruit must close the first file.
	return not (g.map=="orientation" and d.to=="lab" and g.orientationEvent.stage=="resolved" and not g.visited.has("lab") and g.orientationDebrief==null)
func door_at(pos: Vector2i) -> Dictionary:
	for d in map_data().doors:
		if Vector2i(d.x,d.y)==pos: return d
	return {}
func visit(map_id: String):
	# A filed transfer is not an instruction to appear at work immediately.
	# Only a later actual return to Personnel admits Maren to the new terminal.
	if g.map!=map_id and map_id=="reception" and g.get("ordinaryHours",{}).get("phase","")=="closed" and g.get("alderBasin",{}).get("phase","")=="closed" and not g.observations.has(OrdinaryHours.MAREN_RETURNED):
		g.observations.append(OrdinaryHours.MAREN_RETURNED)
	if g.map=="orientation" and map_id!="orientation" and g.get("ordinaryHours",{}).get("phase","") in ["controlled","manifested"]:
		OrdinaryHours.retreat(g.ordinaryHours)
	g.attachmentTrial=AttachmentTrial.moved(g.attachmentTrial,str(g.map),map_id,attachment_definition)
	cancel_starter_experiment();g.map=map_id;staff_runtime=AlderLife.initial(self) if g.map in AlderLife.MAPS else DirectorateStaff.initial(self)
	if not g.visited.has(map_id):g.visited.append(map_id)
# Directorate surface transit: an earned visited hub, not a traversal or quest
# unlock. The native visit/save transaction remains the only world authority.
const TRANSIT_HUBS=[
	["reception",17,6,"Directorate / Reception","HEADQUARTERS"],
	["lab",17,6,"Compatibility Lab","HEADQUARTERS"],
	["operations",13,6,"Field Operations","HEADQUARTERS"],
	["road",2,6,"Stillwater Access Road","STILLWATER"],
	["motel",2,6,"Twelve Pines Motel","STILLWATER"],
	["alder_square",3,11,"Alder Basin / Village Center","ALDER BASIN"],
	["alder_town",3,10,"Orchard Lane","ALDER BASIN"],
	["broadcast_ridge",3,17,"Broadcast Ridge","DEAD AIR"],
	["switchback_village",2,12,"Switchback Village","DEAD AIR"]
]
func _transit_hub(id:String)->Array:
	for entry in TRANSIT_HUBS:
		if entry[0]==id:return entry
	return []
func _transit_hub_open(id:String)->bool:
	if _transit_hub(id).is_empty() or not data.maps.has(id) or not g.visited.has(id):return false
	match id:
		"alder_square","alder_town":return AlderBasin.admitted(g) and g.alderBasin.phase in ["surveying","resolved","closed"]
		"broadcast_ridge":return DeadAirChapter.gate(g) and g.deadAirChapter.phase in ["verified","resolved","closed"]
		"switchback_village":return Relay06.verified(g) and Relay06.admitted(g)
	return true
func fast_travel_status()->Dictionary:
	var reason=""
	if coherence_busy() or g.vestibule.projection!=null or SwitchbackRefuge.carrying(g):reason="Finish the current interaction or return to your body before requesting transit."
	elif not flag("deployed") or not g.visited.has("motel"):reason="Transit opens after your first deployment and arrival at Twelve Pines."
	elif not g.interference.pending.is_empty():reason="An active anomaly needs your attention. Finish witnessing it first."
	elif causal_return() and g.returnSpine.ruptured and not g.returnSpine.dark_exit:reason="Your return route is unstable. Follow the investigation back to reality."
	elif EpisodeConclusion.ready(self) and not g.interference.committed.has("INT-10"):reason="Attend the Directorate briefing before leaving."
	elif g.ordinaryHours.phase not in ["idle","closed"]:reason="Finish the current Personnel investigation before using the transit network."
	elif str(g.map)=="orientation" and not flag("rival"):reason="Finish your field qualification first."
	elif str(g.map)!="orientation" and not _transit_hub_open(str(g.map)):reason="Reach a cleared surface transit hub first. Anomalous spaces cannot be crossed by transit."
	return {"ok":reason.is_empty(),"message":reason if not reason.is_empty() else "Return to a previously visited, cleared surface hub. Travel does not advance your investigation or recover your party."}
func fast_travel_destinations()->Array:
	if not fast_travel_status().ok:return []
	var options=[]
	for entry in TRANSIT_HUBS:
		var id=str(entry[0])
		if id==str(g.map) or not _transit_hub_open(id):continue
		options.append({"id":id,"name":entry[3],"region":entry[4]})
	return options
func commit_fast_travel(id:String,path=SAVE_PATH)->Dictionary:
	var status=fast_travel_status()
	if not status.ok:return status
	if id==str(g.map) or not _transit_hub_open(id):return {"ok":false,"message":"That destination is not a cleared, previously visited stop."}
	var previous=g.duplicate(true);var prior_staff=staff_runtime.duplicate(true);var prior_message=last_message
	var hub=_transit_hub(id)
	visit(id)
	var anchor=Vector2i(int(hub[1]),int(hub[2]))
	g.x=anchor.x;g.y=anchor.y;g.dir="down"
	# Do not arrive on a door, encounter, dynamic actor or evidence point.
	var landing=Vector2i(-1,-1)
	for offset in [Vector2i.ZERO,Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1),Vector2i(2,0),Vector2i(-2,0),Vector2i(0,2),Vector2i(0,-2)]:
		var cell=anchor+offset
		if valid_cell(cell,map_data()) and door_at(cell).is_empty() and point_at(cell).is_empty():
			landing=cell;break
	if landing.x<0:
		g=previous;staff_runtime=prior_staff;last_message=prior_message
		return {"ok":false,"message":"The arrival area is obstructed. Travel has not been recorded."}
	g.x=landing.x;g.y=landing.y
	if not save_case(path):
		g=previous;staff_runtime=prior_staff;last_message=prior_message
		return {"ok":false,"message":"Transit could not be saved. Your original location is intact."}
	note("Transit complete / "+str(hub[3]))
	return {"ok":true,"message":last_message,"destination":id}
func step(dx: int,dy: int) -> bool:
	if direct_exposure_active() or g.battle!=null or elevator_in_transit() or lab_intro_pending() or abs(dx)+abs(dy)!=1:return false
	var previous=position()
	var p=previous+Vector2i(dx,dy)
	g.dir="right" if dx>0 else "left" if dx<0 else "down" if dy>0 else "up"
	if not valid_cell(p,map_data()):
		if g.map=="annex" and p==Vector2i(9,6) and not flag("annexSolved"):note("The shutter holds. Align the three seals first.")
		return false
	if g.map==Interstice.MAP:
		if not point_at(p).is_empty():return false
		g.x=p.x;g.y=p.y;return true
	var door=door_at(p)
	if not door.is_empty():
		if not door_visible(door):return false
		if return_blocks_door(door):
			note("The route is not stable. Follow the current investigation to the real exit.");return false
		if causal_return() and g.map=="operations" and door.to=="expedition":
			note("The old test chamber is decommissioned. Follow the Twelve Pines case and Vale’s investigation instead.");return false
		if causal_return() and g.map=="dark_street" and door.to=="expedition" and (not flag("darkFiled") or g.returnSpine.dark_exit):
			visit("lab");g.x=12;g.y=7;g.dir="right";g.steps+=1;note("The independent tether brings you back to the Compatibility Lab. The switch remains attuned.");return true
		if g.map=="dark_street" and door.to=="dark_station" and liminal_strict() and g.liminalChapter.loop==0 and flag("darkPhone") and flag("darkTicket"):
			g.liminalChapter.loop=1;g.x=8;g.y=12;g.dir="up";g.steps+=1
			note("The street repeats. You are back beside the phone. Mark the west shopfront, then take the side alley.")
			return true
		if not door_open(door) and door.to=="lab" and flag("orientation"):
			note(attendance_objective());return false
		if door.has("gate") and not flag(door.gate):
			note("Speak to Merrin at Relay 06 before entering the gorge." if door.gate=="lastCallAccepted" else "Compare the watch log and severed line, then choose a crossing." if door.gate=="lastCallAccess" else "The staff latch has not aligned. Investigate Key XIII at reception." if door.gate=="keyPassage" else "Align both beacons and ask your partner to bridge the gap." if door.gate=="astralApproach" else "Light both plinths first." if door.gate=="astralCrown" else "Break the loop, then investigate Lost Property." if door.gate=="darkStreetCleared" and liminal_strict() else "Find the ringing phone and ticket window." if door.gate=="darkStreetCleared" else "Read the departures board and talk to June." if door.gate=="darkStationCleared" else "This passage is not yet cleared. Complete your current assignment.")
			return false
		var boarded=g.map=="reception" and door.to=="orientation" and flag("register") and not flag("orientation") and g.elevatorEvent.stage=="unseen"
		var lab_entry=g.map=="orientation" and door.to=="lab" and flag("orientation") and g.party.is_empty() and g.labIntro=="unseen"
		visit(door.to);g.x=int(door.tx);g.y=int(door.ty)
		if lab_entry:g.labIntro="pending"
		if boarded:g.elevatorEvent.stage="transit"
		note("Entered "+data.maps[g.map].name)
	else:
		var obstacle=point_at(p)
		var contact=not obstacle.is_empty() and (obstacle.get("habitat",false) or obstacle.get("roaming",false)) and g.ecology.enabled and flag("deployed") and g.party.any(func(u):return u.hp>0)
		if not obstacle.is_empty() and not contact and not obstacle.get("research_packet",false):return false
		if contact:
			# Contact is admitted from the edge of a living manifestation's cell.
			# The recruit never occupies the creature's physical space.
			var outcome=interact(str(obstacle.id))
			if outcome.get("kind","")!="battle":return false
		else:
			g.x=p.x;g.y=p.y;step_annex_plate(p)
			if g.ecology.enabled and flag("deployed"):g.fieldPopulation=Population.patrol(g.fieldPopulation,str(g.map),map_data(),int(g.steps)+1,position(),habitat_point(),population_blocked_points(),field_phenomena)
			advance_ecology()
	g.steps+=1
	return true
func property_phase()->int:
	if flag("resolved"):return 4
	if flag("boss") or (g.battle!=null and g.battle.kind=="boss"):return 3
	if flag("roomAccess"):return 2
	if not g.evidence.is_empty() or g.observations.any(func(id):return str(id).begins_with("story-guest-")):return 1
	return 0
# Wayfinding presents only explicit current-case objectives. It never unlocks
# a door, reads a clue, starts an encounter, or changes a committed selection.
func local_case_focus()->Dictionary:
	if g.map not in ["office","service","reservoir","archive","relay"]:return {}
	for p in map_data().points:
		var key=str(p.id)
		if not key.begins_with("quest-"):continue
		var id=key.trim_prefix("quest-");var status=quest_status(id)
		if status=="ready":return {"id":key,"text":"Optional · "+str(data.cases[id].name)+": return to "+str(p.label).capitalize()+" with your findings."}
		if status!="active":continue
		for live in field_points():
			if live.get("entity","")==data.cases[id].entity and point_available(live.id):return {"id":live.id,"text":"Optional · "+str(data.cases[id].name)+": "+str(data.cases[id].brief)}
		var recovery=str(quest_details(id).get("recovery",""))
		if not recovery.is_empty():return {"id":"","text":recovery}
	return {}
func field_objectives(holding_postcard:bool=false)->Array:
	if g.battle!=null or elevator_in_transit() or lab_intro_pending():return []
	# An automatic, committed but unwitnessed local manifestation owns the
	# next action. Do not route toward a later assignment under its dialogue.
	if not g.interference.pending.is_empty():
		var pending=Interference.by_id(str(g.interference.pending[0]))
		if not pending.is_empty() and pending.map==g.map:return []
	# Picking up supplies is an explicit optional undertaking; guide its actual
	# destination while held, then return to the mandatory chapter objective.
	if g.map==SwitchbackRefuge.MAP and SwitchbackRefuge.carrying(g):
		for p in field_points():
			if p.id==SwitchbackRefuge.PORCH_POINT:return [{"id":p.id,"target":Vector2i(p.x,p.y),"label":p.label,"kind":"point","optional":false}]
	if AlderBasin.active(g) or g.map in AlderBasin.MAPS:return AlderBasin.guide(self)
	if OrdinaryHours.earlier_optional(g) and (DeadAirChapter.active(g) or (DeadAirChapter.gate(g) and g.deadAirChapter.phase=="idle" and g.map=="operations")):return DeadAirChapter.guide(self)
	if OrdinaryHours.gate(g) and g.ordinaryHours.phase!="closed" and g.map in ["reception","orientation","lab","operations"]:
		var ordinary=OrdinaryHours.guide(self)
		if OrdinaryHours.earlier_optional(g) and g.ordinaryHours.phase=="idle":
			for target in ordinary:target.optional=true
		if g.map=="operations" and AlderBasin.gate(g):
			for p in field_points():
				if p.id==AlderBasin.START.id:ordinary.append({"id":p.id,"target":Vector2i(p.x,p.y),"label":p.label,"kind":"point","optional":true})
		return ordinary
	if DeadAirChapter.active(g) or (DeadAirChapter.gate(g) and g.deadAirChapter.phase=="idle" and g.map=="operations"):return DeadAirChapter.guide(self)
	if AlderBasin.gate(g) and g.alderBasin.phase=="idle" and g.map in ["reception","orientation","lab","operations"]:return AlderBasin.guide(self)
	var ids=[];var exits=[];var optional=[];var optional_exits=[]
	match str(g.map):
		"interstice":
			ids=["interstice-return"];optional=["interstice-exchange","interstice-autonomous","interstice-object","interstice-spatial","interstice-resonance"]
		"reception":
			if not flag("register"):ids=["register"]
			elif g.orientationDebrief==null and not g.visited.has("lab") and not g.observations.has(Reception.CLOCK):ids=[Reception.CLOCK]
			elif g.orientationDebrief==null and not g.visited.has("lab") and not g.observations.has(Reception.MAIL):ids=[Reception.MAIL]
			else:exits=["orientation"]
			if not g.visited.has("orientation"):optional=[Reception.CONTACT]
		"orientation":
			if flag("orientation"):
				if g.orientationDebrief==null and not g.visited.has("lab"):
					if Orientation.ready(orientation_definition,g.observations):ids=["briefing"]
					else:exits=["reception"]
				else:exits=["lab"]
			else:
				match str(g.orientationEvent.stage):
					"breach","choice":ids=["call"]
					"responding":ids=[prologue_response_target()]
					_:ids=["briefing"]
		"lab":
			if g.party.is_empty():ids=["starter1","starter4","starter7"]
			elif not flag("training"):ids=["training"]
			elif not flag("rival"):
				ids=["rival"]
				if g.party[0].hp<g.party[0].maxHp:optional=["heal"]
			else:
				exits=["operations"]
				if g.rheaMotivation==null and not flag("deployed"):optional=["rival"]
		"operations":
			if flag("resolved") and not flag("certification"):
				if liminal_strict() and not g.liminalChapter.mara:exits=["road"]
				else:ids=["certify"]
			elif flag("certification") and (g.closingChoice==null or not g.liminalChapter.hook or (flag("darkReunited") and not g.liminalChapter.debrief)):ids=["rhea-closing"]
			elif not flag("deployed"):ids=["deploy"]
			elif liminal_strict() and not g.liminalChapter.hook:exits=["road"]
			elif liminal_strict() and not flag("darkReunited"):exits=["expedition"];optional_exits=["road"]
			else:exits=["road","expedition"]
		"road":
			if flag("resolved"):exits=["motel"] if liminal_strict() and not g.liminalChapter.mara else ["operations"]
			else:
				exits=["motel"]
				if not g.rheaCase.offered or (g.rheaCase.found and g.rheaCase.choice==null):optional=["rhea-field"]
				elif g.rheaCase.choice==null and not g.rheaCase.found:optional=["mile-receiver"] if ReceiverTrace.stage(g)<3 else ["rhea-form"]
				if g.party.any(func(p):return p.hp<p.maxHp):optional.append("field-wagon")
				if flag("mileAccepted") and not flag("mileFiled"):
					if not flag("mileReceiver") and not optional.has("mile-receiver"):optional.append("mile-receiver")
					if not flag("mileCulvert"):optional.append("mile-culvert")
					if flag("mileReceiver") and flag("mileCulvert") and flag("mileSurvey"):optional.append("mile-zero")
				else:
					if not flag("mileFiled"):optional.append("mile-zero")
		"clearing":
			if flag("mileAccepted") and not flag("mileSurvey"):optional=["mile-survey"]
			optional.append("quest-deadAir")
			if flag("deadAirAccepted") and not flag("deadAirComplete"):
				for clue in ["deadair-radio","deadair-log"]:
					if not g.observations.has(clue):optional.append(clue)
			exits=["road"]
			optional_exits=["relay"]
		"office","service","reservoir","archive","relay","annex":
			var back={"office":"motel","service":"hall","reservoir":"office","archive":"service","relay":"clearing","annex":"archive"}
			exits=[back[g.map]]
			for p in map_data().points:
				if str(p.id).begins_with("quest-") and quest_status(str(p.id).trim_prefix("quest-"))!="complete":optional.append(p.id)
			for d in map_data().doors:
				if d.to!=back[g.map]:optional_exits.append(d.to)
			if g.map=="archive" and not flag("annexAccess"):optional.append("annexScanner")
			if g.map=="annex":
				if not flag("annexInscription"):ids=["annexInscription"];optional_exits=exits;exits=[]
				elif flag("annexSolved") and not flag("annexRecorded"):ids=["annexRecord" if flag("annexWitness") else "annexWitness"];optional_exits=exits;exits=[]
			if g.map=="relay" and g.relayArray!=null and not g.relayArray.claimed:
				optional.append_array(["relay-calibration"] if g.relayArray.solved else RELAY_IDS)
		"motel":
			if flag("resolved"):
				if (liminal_strict() and not g.liminalChapter.mara) or aftercare_status("noor")==2 or (g.witnessCase.choice!=null and not g.witnessCase.reported):ids=["clerk"]
				else:exits=["road"]
				if Aftercare.ORDER.any(func(who):return aftercare_status(who) in [1,2] and who!="noor" or aftercare_status(who)==1):optional_exits=["hall"]
			elif not g.evidence.has("clerk"):ids=["clerk"]
			elif not g.evidence.has("register"):ids=["registerClue"]
			else:exits=["hall"]
		"hall":
			if flag("resolved"):
				if liminal_strict() and not g.liminalChapter.mara:exits=["motel"]
				for who in Aftercare.ORDER:
					if aftercare_status(who)==1:
						if liminal_strict() and not g.liminalChapter.mara:optional_exits.append(aftercare_definition[who].room)
						else:exits.append(aftercare_definition[who].room)
				if exits.is_empty() and (aftercare_status("inez")==2 or aftercare_status("cal")==2):exits=["thirteen"]
				if exits.is_empty():exits=["motel"]
				if not exits.has("motel"):optional_exits=["motel"]
			elif not g.evidence.has("broadcast"):ids=["broadcastClue"]
			elif flag("roomAccess"):
				# The actual missing people are in Room XIII. Optional trials improve
				# the evidence without presenting a contradictory mandatory route.
				exits=["thirteen"]
				if attachment_status()!="filed":optional_exits.append("guest04")
				if recording_status()!="filed":optional_exits.append("guest08")
				if g.antechamber!="filed":optional_exits.append("guest12")
				if g.midpointChoice==null:optional=["rhea-midpoint"]
			elif not g.evidence.has("clerk") or not g.evidence.has("register"):exits=["motel"]
			else:ids=["doorClue"]
		"guest04":
			if flag("resolved"):
				if aftercare_status("inez")==1:ids=[attachment_definition.object]
				else:exits=["hall"]
			else:
				match attachment_status():
					"placed","filed":exits=["hall"]
					"returned":ids=[attachment_definition.object]
					_:ids=[attachment_definition.destination if holding_postcard else attachment_definition.object]
		"guest08":
			if flag("resolved"):
				if aftercare_status("cal")==1:ids=[recording_definition.tape]
				else:exits=["hall"]
			else:
				match recording_status():
					"filed":exits=["hall"]
					"armed":ids=[recording_definition.screen]
					"observed":ids=[recording_definition.tape]
					_:ids=[recording_definition.screen if g.observations.has(recording_definition.tape) else recording_definition.tape]
		"guest12":
			if flag("resolved"):
				if aftercare_status("noor")==1:ids=[antechamber_definition.bird]
				else:exits=["hall"]
			else:
				match g.antechamber:
					"filed":exits=["hall"]
					"open":ids=[antechamber_definition.memory]
					_:ids=[antechamber_definition.bird if g.observations.has(antechamber_definition.meal) else antechamber_definition.meal]
		"thirteen":
			if flag("resolved"):
				if aftercare_status("inez")==2:ids.append("inez")
				if aftercare_status("cal")==2:ids.append("cal")
				if liminal_strict() and not g.liminalChapter.mara:
					optional.append_array(ids);ids=[];exits=["hall"]
				elif ids.is_empty():exits=["hall"]
				if aftercare_status("inez")==0:optional.append("inez")
				if aftercare_status("cal")==0:optional.append("cal")
				if aftercare_status("noor")==0 or (witness_status().eligible and g.witnessCase.choice==null):optional.append("occupant")
				optional.append("rhea-thirteen")
			elif not flag("spoke"):ids=["occupant"]
			elif not flag("boss"):
				var w=liminal_witnesses()
				if liminal_strict() and (not w.inez or not w.cal):
					if not w.inez:ids.append("inez")
					if not w.cal:ids.append("cal")
				else:ids=["benediction"];optional=["inez","cal"]
			else:ids=["resolve"];optional=["rhea-thirteen"]
		"expedition":
			if flag("darkFiled"):
				if not flag("darkReunited"):ids=["realm-june-return"]
				else:exits=["operations"]
			elif flag("astralFiled"):
				if Liminal.realm_allowed(g,"dark"):ids=["realm-dark"]
				else:ids=["realm-return-desk"]
			elif Liminal.realm_allowed(g,"astral"):
				ids=["realm-astral"];optional=["realm-guide"]
				if Liminal.realm_allowed(g,"dark"):optional.append("realm-dark")
			else:exits=["operations"];optional=["realm-guide"]
		"astral_approach":
			if flag("astralApproach"):exits=["astral"]
			elif flag("astralLamps"):ids=["traversal-astral-approach"]
			else:
				if not flag("astralLampWest"):ids.append("astral-approach-west")
				if not flag("astralLampEast"):ids.append("astral-approach-east")
		"astral":
			if flag("astralFiled"):exits=["expedition"]
			elif flag("astralCrown"):exits=["astral_vault"]
			elif liminal_strict() and not g.traversal.has("astral-fold"):ids=["astral-fold-console"]
			elif liminal_strict() and not g.liminalChapter.lens:ids=["astral-witness-lens"]
			elif liminal_strict() and flag("astralWest") and flag("astralEast"):ids=["astral-terminus"]
			else:
				if not flag("astralWest"):ids.append("astral-west")
				if not flag("astralEast"):ids.append("astral-east")
		"astral_vault":
			if flag("astralFiled"):exits=["astral"]
			else:ids=["astral-heart"]
		"dark_street":
			if flag("darkFiled"):exits=["expedition"]
			elif flag("darkStreetCleared"):exits=["dark_station"]
			elif liminal_strict() and g.liminalChapter.loop==3:exits=["dark_lost_property"]
			elif liminal_strict() and flag("darkPhone") and flag("darkTicket"):
				if g.liminalChapter.loop==0:exits=["dark_station"]
				elif g.liminalChapter.loop==1:ids=["dark-loop-marker"]
				else:ids=["dark-side-alley"]
			else:
				if not flag("darkPhone"):ids.append("dark-phone")
				if not flag("darkTicket"):ids.append("dark-ticket")
		"dark_lost_property":
			if g.liminalChapter.lost:exits=["dark_street"]
			else:ids=["dark-lost-bag"];optional=["dark-lost-june","dark-lost-clock"]
		"dark_station":
			if flag("darkFiled"):exits=["dark_street"]
			elif flag("darkStationCleared"):exits=["dark_platform"]
			elif liminal_strict() and not g.liminalChapter.lost:exits=["dark_street"]
			else:
				if not flag("darkBoard"):ids.append("dark-board")
				if not flag("darkJune"):ids.append("dark-june")
		"dark_platform":
			if flag("darkFiled"):exits=["dark_station"]
			elif flag("darkSignal"):ids=["dark-speaker"]
			else:ids=["dark-signal"];optional=["dark-speaker"]
	if g.map=="relay":
		optional.append_array(LastCall.objectives(g,"relay"))
		optional_exits.append("listening_gorge")
	elif g.map=="listening_gorge":
		ids=LastCall.objectives(g,g.map)
		if g.lastCall.route!=null and g.lastCall.outcome==null:exits=["listening_vault"]
		if g.lastCall.outcome!=null:exits=["relay"]
		else:optional_exits=["relay"]
	elif g.map=="listening_vault":
		ids=LastCall.objectives(g,g.map)
		if g.lastCall.outcome!=null:exits=["listening_gorge"]
		else:optional_exits=["listening_gorge"]
	if causal_return():
		if g.map=="motel" and flag("resolved") and g.liminalChapter.mara and not g.liminalChapter.hook:
			ids=["return-radio"];exits=[];optional_exits=["hall","road"]
		elif g.map=="road" and flag("resolved") and not g.liminalChapter.hook:exits=["motel"]
		elif g.map=="operations" and flag("resolved") and not g.liminalChapter.hook:ids=[];exits=["road"]
		elif g.map=="expedition" and not flag("darkReunited"):ids=[];exits=["operations"]
		elif g.map=="astral_vault" and first_astral_rupture():ids=["astral-heart"];exits=[]
		elif g.map=="lab" and g.returnSpine.returned and not g.returnSpine.dark_exit:ids=["return-switch"];exits=[];optional=["heal"];optional_exits=["operations"]
		elif g.map=="dark_platform" and flag("darkFiled") and not g.returnSpine.dark_exit:ids=["dark-exit-note"];exits=[];optional=["dark-june-platform"]
		elif g.map=="dark_street" and flag("darkFiled") and not g.returnSpine.dark_exit:ids=[];exits=["dark_station"]
		elif g.map=="dark_station" and flag("darkFiled") and not g.returnSpine.dark_exit:ids=[];exits=["dark_platform"]
		elif g.map=="operations" and g.returnSpine.dark_exit:
			if not flag("darkReunited"):ids=["return-june"];exits=[]
			elif not g.liminalChapter.debrief:ids=["rhea-closing"];exits=[]
			elif not g.returnSpine.future:ids=["story-caseboard"];exits=[]
		elif g.map=="operations" and g.returnSpine.returned and not g.returnSpine.dark_exit:ids=[];exits=["lab"]
	var astral_goals=AstralTopology.objectives(g)
	if not astral_goals.is_empty():ids=astral_goals.ids;exits=astral_goals.exits;optional=astral_goals.optional;optional_exits=astral_goals.optional_exits
	var dark_goals=DarkTopology.objectives(g)
	if not dark_goals.is_empty():ids=dark_goals.ids;exits=dark_goals.exits;optional=dark_goals.optional;optional_exits=dark_goals.optional_exits
	var result=[]
	var focus=local_case_focus()
	if not focus.is_empty() and not (g.map=="relay" and g.lastCall.accepted and not g.lastCall.reported):
		if not str(focus.id).is_empty():
			if not ids.has(focus.id):ids.append(focus.id)
			optional.erase(focus.id)
		optional_exits.append_array(exits);exits=[]
	for p in field_points():
		if (p.id in ids or p.id in optional) and point_available(str(p.id)):
			result.append({"id":str(p.id),"target":Vector2i(p.x,p.y),"label":str(p.label),"kind":"point","optional":p.id in optional})
	for dest in exits+optional_exits:
		for d in map_data().doors:
			if d.to==dest and door_open(d):
				result.append({"id":str(dest),"target":Vector2i(d.x,d.y),"label":str(d.get("label",data.maps[dest].name)),"kind":"exit","optional":dest in optional_exits or (dest=="expedition" and g.map=="operations" and not flag("resolved"))})
	return result
func objective_guide(holding_postcard:bool=false,targets:Variant=null)->Dictionary:
	var chosen={}
	for row in field_objectives(holding_postcard) if targets==null else targets:
		if row.optional:continue
		var r=route(row.target)
		if r.is_empty():continue
		if chosen.is_empty() or r.steps.size()<chosen.steps.size():chosen={"target":row.target,"steps":r.steps,"label":row.label}
	return chosen
func local_map_details(holding_postcard:bool=false)->Dictionary:
	var m=map_data()
	var cells=[];var exits=[];var points=[];var objectives=field_objectives(holding_postcard)
	for y in range(int(m.height)):
		for x in range(int(m.width)):cells.append(valid_cell(Vector2i(x,y),m))
	for d in m.doors:
		if not door_visible(d):continue
		var is_open=door_open(d)
		# Unverified anomalous doors remain absent until found through play.
		if d.has("gate") and not is_open and (d.to in ["thirteen","astral","annex"] or (d.gate=="keyPassage" and not g.observations.has("key-staff-hatch"))):continue
		var destination=str(d.get("label",data.maps[d.to].name))
		var known_exit=g.visited.has(d.to) or not str(d.to) in ["thirteen","astral","annex"] or is_open
		exits.append({"target":Vector2i(d.x,d.y),"open":is_open,"label":destination if known_exit else "Unsurveyed exit"})
	for p in field_points():
		var id=str(p.id)
		if not point_available(id):continue
		var known=p.get("habitat",false) or objectives.any(func(o):return o.kind=="point" and o.id==id) or g.observations.has(id) or nearby(id) or (id=="clerk" and g.evidence.has("clerk")) or (id=="registerClue" and g.evidence.has("register")) or (id=="broadcastClue" and g.evidence.has("broadcast")) or (id=="occupant" and flag("spoke"))
		if known:points.append({"id":id,"target":Vector2i(p.x,p.y),"label":p.label})
	return {"id":g.map,"name":m.name,"position":position(),"width":int(m.width),"height":int(m.height),"cells":cells,"terrain":m.tiles.duplicate(),"exits":exits,"points":points,"objectives":objectives}
func map_route(target:Vector2i,holding_postcard:bool=false)->Dictionary:
	if g.battle!=null or elevator_in_transit() or lab_intro_pending():return {}
	var d=local_map_details(holding_postcard)
	var q=point_at(target)
	if not q.is_empty() and not d.points.any(func(p):return p.id==q.id):return {}
	var gate=door_at(target)
	if not gate.is_empty() and not d.exits.any(func(e):return e.target==target and e.open):return {}
	var result=route(target)
	# Map waypoints never silently perform a point interaction.
	if not result.is_empty():result.point={}
	return result
func adjacent_point() -> Dictionary:
	var d=Vector2i.RIGHT if g.dir=="right" else Vector2i.LEFT if g.dir=="left" else Vector2i.UP if g.dir=="up" else Vector2i.DOWN
	var here=position();var exact_at=here+d
	var fallback={}
	for p in field_points():
		var at=Vector2i(p.x,p.y)
		if at==exact_at and point_available(str(p.id)):return p
		if fallback.is_empty() and abs(at.x-here.x)+abs(at.y-here.y)<=1 and at!=exact_at and point_available(str(p.id)):fallback=p
	return fallback
func route(target: Vector2i) -> Dictionary:
	var m=map_data()
	if not valid_cell(target,m):return {}
	var occupied=navigation_point_index()
	var target_point:Dictionary=occupied.get(target,{})
	var doors={}
	for door in m.doors:
		var at=Vector2i(door.x,door.y)
		if not doors.has(at):doors[at]=door
	var d:Dictionary=doors.get(target,{})
	if not d.is_empty() and not door_open(d):return {}
	var q=[position()]
	var seen={position():Vector2i.ZERO}
	var goal=Vector2i(-1,-1)
	var k=0
	while k<q.size():
		var pos:Vector2i=q[k];k+=1
		if (target_point.is_empty() and pos==target) or (not target_point.is_empty() and (pos==Vector2i(14,3) if target_point.id==antechamber_definition.memory else (abs(pos.x-target.x)+abs(pos.y-target.y)==1 or ((target_point.get("habitat",false) or target_point.get("research_packet",false)) and pos==target)))):
			goal=pos;break
		for v in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
			var nxt:Vector2i=pos+v
			if seen.has(nxt) or not valid_cell(nxt,m):continue
			var point:Dictionary=occupied.get(nxt,{})
			if (not point.is_empty() and not point.get("habitat",false) and not point.get("research_packet",false)) or (doors.has(nxt) and nxt!=target):continue
			if g.map=="annex" and not flag("annexSolved") and nxt!=target and annex_plate_index(nxt)>=0:continue
			seen[nxt]=v;q.append(nxt)
	if goal.x<0:return {}
	var steps:Array=[]
	while goal!=position():
		var v:Vector2i=seen[goal];steps.push_front(v);goal-=v
	return {"steps":steps,"point":target_point}
# One read-only regional field level for encounter admission and preview.
# No scaling against player levels, no changed records for suspended fights.
func field_encounter_level(point:Dictionary)->int:
	if point.get("kind","")!="wild" or str(point.get("id",""))=="lastcall-carrier" or not data.entities.has(point.get("entity","")):return 0
	var site=str(g.map)+":"+str(point.id)
	if DirectExposure.SITES.has(site) and not DirectExposure.optional_site(site):return 0
	var id=str(point.entity)
	if point.get("habitat",false):
		for entry in habitats.get(g.map,{}).get("entries",[]):
			if entry.species==id and entry.has("level"):return clampi(int(entry.level),1,Progression.MAX_LEVEL)
	if point.get("created_with","")=="memetic-native":return 12 if id=="AWE-089" else 15
	var policy=encounter_profiles.get("wild_levels",{})
	var base=int(policy.get("region",{}).get(g.map,4))
	return clampi(base+int(data.entities[id].stage)*int(policy.get("stage_bonus",0)),1,Progression.MAX_LEVEL)
func unit(id: String,level=5) -> Dictionary:
	if id==Morrow.ID:return Morrow.unit()
	if id==Occupant.ID:return Occupant.unit()
	var u=data.units[id].duplicate(true);u.level=level
	# Newly encountered/bound units use the same +2 HP growth as earned levels.
	# Existing saved maxHp is never recomputed; chapter boss HP remains authored.
	u.maxHp+=maxi(0,int(level)-5)*2;u.hp=u.maxHp
	Progression.reconcile(data,u);Progression.reconcile_tactics(data,u)
	return u
# Owned-unit construction is only for an actual starter/capture commit.
# Enemy and preview construction uses unit() and never consumes an identity.
func owned_unit(id:String,level=5)->Dictionary:
	if Morrow.unique(id):return {}
	var u=unit(id,level)
	if not Specimens.assign(g,u):return {}
	Progression.reconcile_equipped(data,u)
	# Only newly acquired nonstarter specimens receive the contextual default.
	var family=Progression.family(data,id)
	if int(level)>=7 and not family.get("starter",false):
		var suggested=Progression.recommended_equipped(data,u)
		var prior=u.equipped_moves;u.equipped_moves=suggested
		if not Progression.valid_equipped(data,u):u.equipped_moves=prior
	return u
func partner_stats(u:Dictionary)->Dictionary:
	return Rules.combat_stats(data,u,g.battle) if g.battle!=null else Progression.stats(data,u)
func manifestation_details(index:int,in_reserve=false)->Dictionary:
	var roster=g.reserve if in_reserve else g.party
	if index<0 or index>=roster.size():return {"ready":false,"next":"","minimum":0}
	var u=roster[index];var d=Progression.manifestation(data,u,g)
	var unavailable=g.battle!=null or direct_exposure_active()
	d.ready=d.ready and not unavailable
	if not d.next.is_empty():
		if unavailable:d["reason"]="Finish the encounter or ritual first."
		elif int(u.level)<int(d.minimum):d["reason"]="Reach level "+str(d.minimum)+"."
		elif not d.evidence_ready:d["reason"]=str(d.requirement)
		else:d["reason"]="Ready to manifest. The choice is yours."
	return d
func manifest_partner(index:int,in_reserve=false)->Dictionary:
	if direct_exposure_active():return {"ok":false}
	if not manifestation_details(index,in_reserve).ready:return {"ok":false}
	var roster=g.reserve if in_reserve else g.party;var p=roster[index]
	var m=Progression.manifested(data,p,g)
	if m.is_empty():return {"ok":false}
	p.merge(m.unit,true);learn(p.id,1,true)
	note(data.entities[m.from].name+" manifested as "+data.entities[m.to].name+".")
	return {"ok":true,"from":m.from,"to":m.to,"learned":m.learned}
# Loadout edits are ordinary State transactions; no PP, XP, inventory
# or learned technique mutation. Existing active fights keep their old
# command set until the encounter ends.
func equipped_techniques(u:Dictionary)->Array:
	return Progression.prepared(data,u,g.battle!=null and not g.battle.get("arsenal",false))
func strain_available(u:Dictionary)->bool:
	if g.battle==null or int(u.hp)<=0:return false
	for name in equipped_techniques(u):
		var m=data.moves[name]
		if int(m.get("power",0))>0 and int(u.pp.get(name,m.get("pp",0)))>0:return false
	return true
func battle_techniques(u:Dictionary)->Array:
	var names=equipped_techniques(u)
	if strain_available(u):
		# Show this emergency action in place of exhausted damaging techniques.
		var supported=names.filter(func(n):return int(data.moves[n].get("power",0))==0 and int(u.pp.get(n,data.moves[n].get("pp",0)))>0)
		return ["Strain"]+supported.slice(0,3)
	return names
func equip_technique(index:int,in_reserve:bool,name:String,replace_name:String="",path=SAVE_PATH)->Dictionary:
	if g.battle!=null or direct_exposure_active():return {"ok":false,"reason":"Finish the current encounter or ritual."}
	var roster=g.reserve if in_reserve else g.party
	if index<0 or index>=roster.size():return {"ok":false,"reason":"No partner selected."}
	var u=roster[index]
	if not u.moves.has(name) or name in Progression.PROCEDURES:return {"ok":false,"reason":"This technique is not learned."}
	var current=equipped_techniques(u);var next=current.duplicate()
	if next.has(name):return {"ok":true,"unchanged":true}
	if replace_name.is_empty() and next.size()<4:next.append(name)
	elif next.has(replace_name):next[next.find(replace_name)]=name
	else:return {"ok":false,"reason":"Choose which of the four equipped techniques to replace."}
	var before=u.get("equipped_moves",current).duplicate()
	u.equipped_moves=next
	if not Progression.valid_equipped(data,u):u.equipped_moves=before;return {"ok":false,"reason":"Keep at least one damaging technique."}
	if not save_case(path):u.equipped_moves=before;return {"ok":false,"reason":"The loadout was not saved."}
	return {"ok":true,"equipped":next.duplicate()}
# Explicit player-confirmed recommendation transaction, not an automatic
# migration. Learned library, PP, health and progression remain intact.
func apply_recommended_loadout(index:int,in_reserve:bool,path=SAVE_PATH)->Dictionary:
	if g.battle!=null or direct_exposure_active():return {"ok":false,"reason":"Finish the current encounter or ritual."}
	var roster=g.reserve if in_reserve else g.party
	if index<0 or index>=roster.size():return {"ok":false,"reason":"No partner selected."}
	var u=roster[index];var before=equipped_techniques(u);var suggestion=Progression.recommended_equipped(data,u)
	u.equipped_moves=suggestion
	if not Progression.valid_equipped(data,u) or not save_case(path):
		u.equipped_moves=before;return {"ok":false,"reason":"The recommendation could not be saved."}
	return {"ok":true,"equipped":suggestion.duplicate()}

func registry_details(id:String)->Dictionary:
	if Morrow.unique(id) and g.get("battle") is Dictionary and g.battle.enemy.id==id:
		var e=Morrow.definition(data,id);return {"id":id,"known":true,"bound":false,"level":0,"name":e.name,"concept":e.concept,"affinities":e.affinities,"protocol":e.protocol,"hint":e.hint,"proof":{}}
	if not data.entities.has(id):return {}
	var rec=g.research.get(id,{})
	var known=bool(rec.get("seen",false))
	if not known:return {"id":id,"known":false,"bound":false,"level":0}
	var e=data.entities[id]
	return {"id":id,"known":true,"bound":bool(rec.get("bound",false)),"level":int(rec.get("level",0)),"name":e.name,"concept":e.concept,"affinities":e.affinities.duplicate(),"protocol":e.protocol,"hint":e.hint,"proof":rec.get("proof",{}).duplicate(true)}
func registry_entries(filter:String="observed",query:String="")->Array:
	var results=[]
	var term=query.strip_edges().to_lower()
	var ids=data.entities.keys();ids.sort()
	for id in ids:
		var d=registry_details(id)
		if filter=="observed" and not d.known:continue
		if filter=="bound" and not d.bound:continue
		if filter=="unknown" and d.known:continue
		if not term.is_empty() and not str(id).to_lower().contains(term) and not (d.known and (str(d.name).to_lower().contains(term) or d.affinities.any(func(a):return str(a).to_lower()==term))):continue
		results.append(d)
	return results
func learn(id: String,amount=0,bound=false):
	if Morrow.unique(id):return
	var r=g.research.get(id,{"seen":true,"bound":false,"level":0,"proof":{}})
	r.seen=true;r.bound=r.bound or bound;r.level=clampi(int(r.level)+amount,0,5);g.research[id]=r
func record_battle_proof(id:String,proof:String)->void:
	if Morrow.unique(id):return
	learn(id)
	var record=g.research[id]
	record.proof[proof]=true
	if not g.battle.get("episteme",false):return
	# Existing filed case goals may ask for a particular form of research.
	# Those are deliberate experiments, not routine attack or failure XP.
	for case_id in data.cases:
		var q=data.cases[case_id]
		if q.entity!=id or not flag(case_id+"Accepted") or flag(case_id+"Complete") or q.get("bound",false):continue
		var required=case_proof(case_id)
		if proof not in ["observe","field",required] and not (case_id=="deadAir" and proof=="suppress"):continue
		var receipt="case-study:"+case_id+":"+proof
		if record.proof.get(receipt,false):continue
		record.proof[receipt]=true;learn(id,1)
func starter_contact_details(id:String)->Dictionary:
	if not StarterContact.PROFILES.has(id):return {}
	var p=StarterContact.PROFILES[id].duplicate(true);p.choice=StarterContact.choice(g,id);return p
func can_meet_starter(id:String,choice:String)->bool:
	if g.map!="lab" or g.battle!=null or lab_intro_pending() or not g.party.is_empty() or not StarterContact.PROFILES.has(id) or not StarterContact.PROFILES[id].options.has(choice) or not StarterContact.choice(g,id).is_empty():return false
	for p in map_data().points:
		if p.get("entity","")==id and p.kind=="pod":return nearby(str(p.id))
	return false
func begin_starter_experiment(id:String,choice:String)->Dictionary:
	if not can_meet_starter(id,choice):return {"ok":false}
	starter_trial=StarterExperiment.fresh(id,choice)
	return {"ok":true,"complete":false}
func cancel_starter_experiment():
	starter_trial={}
func starter_trial_details()->Dictionary:return starter_trial.duplicate(true)
func starter_experiment_input(action_id:String)->Dictionary:
	if starter_trial.is_empty() or not can_meet_starter(starter_trial.id,starter_trial.choice):
		cancel_starter_experiment();return {"ok":false,"complete":false}
	if not StarterExperiment.action(starter_trial,action_id):return {"ok":false,"complete":false}
	if starter_trial.complete:return meet_starter(starter_trial.id,starter_trial.choice)
	return {"ok":true,"complete":false}
func starter_experiment_tick(delta:float)->Dictionary:
	if starter_trial.is_empty() or not can_meet_starter(starter_trial.id,starter_trial.choice):
		cancel_starter_experiment();return {"ok":false,"complete":false}
	if not StarterExperiment.tick(starter_trial,delta):return {"ok":false,"complete":false}
	if starter_trial.complete:return meet_starter(starter_trial.id,starter_trial.choice)
	return {"ok":true,"complete":false}
func meet_starter(id:String,choice:String)->Dictionary:
	if not can_meet_starter(id,choice) or starter_trial.is_empty() or starter_trial.id!=id or starter_trial.choice!=choice or not starter_trial.complete:return {"ok":false,"complete":false}
	var r=StarterContact.PROFILES[id].options[choice]
	cancel_starter_experiment()
	g.observations.append(StarterContact.record_id(id,choice));learn(id,1)
	var result=note(r.text);result.ok=true;result.complete=true;return result
func choose(id: String) -> bool:
	if lab_intro_pending():return false
	if not g.party.is_empty() or not data.starters.has(id):return false
	var u=owned_unit(id)
	if u.is_empty():return false
	cancel_starter_experiment();g.party.append(u);learn(id,1,true);g.flags.starter=true;g.starterPartner=id
	var assigned=TrainerCircuit.assignment(g,data);g.rivalPartner=assigned.rhea;g.valePartner=assigned.vale
	note(data.entities[id].name+" is now your partner.");return true
# Field order is a native durable operation. Move, rather than exchange
# identities; all learned techniques, injuries, bond and study histories stay
# on the same individual. No second roster or speculative CONDUIT update.
func commit_party_order(from_index:int,to_index:int,path=SAVE_PATH)->Dictionary:
	if coherence_busy() or from_index<0 or to_index<0 or from_index>=g.party.size() or to_index>=g.party.size():return {"ok":false,"message":"The field party cannot be reordered now."}
	if from_index==to_index:return {"ok":true,"changed":false,"message":"Field order unchanged."}
	var ordered=g.party.duplicate()
	var moved=ordered.pop_at(from_index);ordered.insert(to_index,moved)
	if ordered[0].specimen_id!=g.party[0].specimen_id and int(ordered[0].hp)<=0:return {"ok":false,"message":"Choose a conscious partner for the field lead."}
	var before=g.duplicate(true);var previous_message=last_message
	var selected_id=str(g.party[clampi(int(g.active),0,g.party.size()-1)].specimen_id)
	g.party=ordered
	if from_index==0 or to_index==0:g.active=0
	else:g.active=maxi(0,g.party.find_custom(func(p):return str(p.specimen_id)==selected_id))
	var caption=data.entities[moved.id].name+" moved to slot "+str(to_index+1)+"."
	if from_index==0 or to_index==0:caption=data.entities[g.party[0].id].name+" is now your field lead."
	note(caption)
	if not save_case(path):
		g=before;last_message=previous_message
		return {"ok":false,"message":"The field order was not saved. Your previous party is intact."}
	return {"ok":true,"changed":true,"index":to_index,"message":caption}
func commit_field_lead(index:int,path=SAVE_PATH)->Dictionary:
	return commit_party_order(index,0,path)
func set_field_lead(index:int)->bool:
	if direct_exposure_active() or g.battle!=null or index<0 or index>=g.party.size() or g.party[index].hp<=0:return false
	if index==0:return true
	var selected=g.party.pop_at(index);g.party.push_front(selected);g.active=0
	note(data.entities[selected.id].name+" is now your field lead.")
	return true
func exchange_partner(reserve_index:int,party_index:int)->bool:
	if direct_exposure_active() or g.battle!=null or reserve_index<0 or reserve_index>=g.reserve.size():return false
	if party_index<0 or party_index>g.party.size() or party_index>=6:return false
	var chosen=g.reserve[reserve_index]
	if party_index==g.party.size():
		if g.party.size()>=6:return false
		g.party.append(g.reserve.pop_at(reserve_index))
	else:
		# Do not strand the active field lead or leave a party unable to fight.
		if party_index==0 and chosen.hp<=0:return false
		var old=g.party[party_index];g.party[party_index]=chosen;g.reserve[reserve_index]=old
	note(data.entities[chosen.id].name+" joined the active party.")
	return true
func deposit_partner(index:int)->bool:
	# Physical containment workflow, not destruction or a second roster.
	if g.map!=Interstice.MAP or g.vestibule.projection==null or direct_exposure_active() or g.battle!=null or g.party.size()<=1 or index<0 or index>=g.party.size():return false
	var remaining=g.party.duplicate()
	var moved=remaining.pop_at(index)
	if remaining[0].hp<=0:
		var substitute=-1
		for i in range(remaining.size()):
			if remaining[i].hp>0:substitute=i;break
		if substitute<0:return false
		remaining.push_front(remaining.pop_at(substitute))
	g.party=remaining;g.reserve.append(moved);g.active=0
	note(data.entities[moved.id].name+" has returned to its Interstice habitat.")
	return true

func recover():
	if g.map==Interstice.MAP or direct_exposure_active():return
	for p in g.party+g.reserve:p.hp=p.maxHp;p.pp={}
	for k in g.anchors:g.anchors[k]=maxi(int(g.anchors[k]),5 if k=="Standard" else 1)
func supply_details(id:String,index:int)->Dictionary:
	if not SUPPLIES.has(id):return {}
	var d=SUPPLIES[id].duplicate(true)
	d.id=id;d.quantity=int(g.supplies.get(id,0));d.usable=false;d.reason="No partner selected."
	if index<0 or index>=g.party.size():return d
	var p=g.party[index]
	if d.quantity<=0:d.reason="Out of stock.";return d
	if g.battle!=null and index!=int(g.active):d.reason="Only the active partner may use an item during an encounter.";return d
	if p.hp<=0:d.reason="Requires a conscious partner.";return d
	match id:
		"salve":d.usable=p.hp<p.maxHp;d.reason="At full health." if not d.usable else ""
		"cell":
			for name in p.moves:
				var maximum=int(data.moves[name].get("pp",99))
				if int(p.pp.get(name,maximum))<maximum:d.usable=true
			d.reason="Techniques are fully charged." if not d.usable else ""
		"buffer":
			d.usable=g.battle!=null and not g.battle.get("item_brace",false)
			d.reason="Already braced." if g.battle!=null else "Available only in an encounter."
	return d
func consume_supply(id:String,index:int)->Dictionary:
	var d=supply_details(id,index)
	if d.is_empty() or not d.usable:return {"ok":false}
	var p=g.party[index];var healed=0
	match id:
		"salve":
			healed=mini(12,int(p.maxHp-p.hp));p.hp+=healed
		"cell":
			for name in p.moves:
				var maximum=int(data.moves[name].get("pp",99));var current=int(p.pp.get(name,maximum))
				if current<maximum:p.pp[name]=mini(maximum,current+5)
		"buffer":g.battle.item_brace=true
	g.supplies[id]-=1
	return {"ok":true,"name":d.name,"healed":healed}
func use_supply(id:String,index:int)->Dictionary:
	if direct_exposure_active() or g.battle!=null:return {"ok":false}
	var r=consume_supply(id,index)
	if r.ok:note(r.name+" used on "+data.entities[g.party[index].id].name+".")
	return r
func can_requisition()->bool:
	return g.battle==null and flag("orientation") and g.map in ["operations","lab","motel","relay"] and nearby("heal")
func requisition(id:String)->bool:
	if not SUPPLIES.has(id) or not can_requisition():return false
	var d=SUPPLIES[id]
	if g.credits<d.cost or int(g.supplies[id])>=99:return false
	g.credits-=d.cost;g.supplies[id]+=1;note(d.name+" requisitioned.")
	return true
func main_assignment()->Dictionary:
	if DeadAirChapter.gate(g) and g.deadAirChapter.phase=="closed":
		var relay=g.deadAirChapter.relay;var location="Switchback Village" if relay.phase in ["idle","accepted","collecting"] else "Relay 06 / Listening Gorge"
		return {"title":"DEAD AIR / THE LAST CALLER","location":location,"description":Relay06.objective(g),"done":Relay06.PHASES.find(relay.phase),"total":5}
	if DeadAirChapter.active(g) or (DeadAirChapter.gate(g) and g.deadAirChapter.phase=="idle"):
		return {"title":"DEAD AIR","location":"Broadcast Ridge","description":DeadAirChapter.objective(g),"done":DeadAirChapter.PHASES.find(g.deadAirChapter.phase),"total":6}
	if AlderBasin.active(g) or (AlderBasin.gate(g) and g.ordinaryHours.phase=="closed" and g.alderBasin.phase=="idle"):
		return {"title":"ORDINARY THINGS","location":"Alder Basin","description":AlderBasin.objective(g),"done":AlderBasin.PHASES.find(g.alderBasin.phase),"total":5}
	if OrdinaryHours.gate(g) and g.ordinaryHours.phase!="closed":
		return {"title":"ORDINARY HOURS","location":"Central Directorate","description":OrdinaryHours.objective(g),"done":OrdinaryHours.PHASES.find(g.ordinaryHours.phase),"total":6}
	var result=Cases.main_assignment(case_definitions,g.flags)
	# The field terminal follows the active chapter after the first certification.
	# This projection never creates a separate progression authority.
	if causal_return() and flag("resolved") and not g.returnSpine.ruptured:
		var title="THE MISSING ROOM" if not flag("certification") else "THE SURVIVING SIGNAL"
		# Keep the completed rescue milestones visible until the case is filed.
		# The surviving signal has its own explicit follow-up milestones only
		# once certification actually changes the case title.
		var progress=[flag("roomAccess"),flag("spoke"),flag("boss"),flag("resolved"),g.liminalChapter.mara,flag("certification")] if not flag("certification") else [flag("certification"),g.closingChoice!=null,g.liminalChapter.hook]
		var goal="Twelve Pines Motel"
		var desc=room_objective()
		if g.map not in ["motel","hall","thirteen","road","operations"]:desc="Return to Twelve Pines reception and check in with Mara and Rhea."
		return {"title":title,"location":goal,"description":desc,"done":progress.count(true),"total":progress.size(),"status":"RESOLVED / AFTERCARE" if not flag("certification") else "FOLLOW-UP / ACTIVE CASE"}
	if causal_return() and g.returnSpine.ruptured:
		var location=str(map_data().name).get_slice(" / ",1) if str(map_data().name).contains(" / ") else str(map_data().name)
		var title="GEOMETRY WITHOUT MATTER";var progress:Array=[]
		if not g.returnSpine.returned:
			progress=[flag("astralApproach"),g.liminalChapter.lens]
			if astral_expanded():progress.append_array([g.astralTopology.archive!=null,g.astralTopology.gallery!=null,g.astralTopology.tribunal!=null])
			progress.append_array([g.liminalChapter.guardian!=null,flag("astralFiled")])
		elif not flag("darkAccess"):
			title="THE RETURN SWITCH";location="Compatibility Lab"
			var stage=ReturnSpine.STAGES.find(str(g.returnSpine.artifact))
			progress=[g.liminalChapter.astral_return,stage>=2,stage>=3,stage>=4,stage>=5]
		else:
			title="THE LAST DEPARTURE";progress=[g.liminalChapter.lost,flag("darkFiled"),g.returnSpine.dark_exit,flag("darkReunited"),g.liminalChapter.debrief,g.returnSpine.future]
			if dark_expanded():progress=[g.darkTopology.light!=null,DarkTopology.crossed(g),g.liminalChapter.lost,DarkTopology.verified(g),DarkTopology.ready(g),flag("darkFiled"),g.returnSpine.dark_exit,flag("darkReunited"),g.liminalChapter.debrief,g.returnSpine.future]
			if g.liminalChapter.debrief:title="EPISODE ZERO / COMPLETE" if g.returnSpine.future else "EPISODE ZERO / DEBRIEF"
		return {"title":title,"location":location,"description":liminal_chapter_details().body if g.liminalChapter.debrief else room_objective(),"done":progress.count(true),"total":progress.size()}
	if flag("register") and g.orientationDebrief==null and g.map in ["reception","orientation"] and not g.visited.has("lab"):
		result.title="The Missing Attendance";result.location="Reception and Briefing";result.description=attendance_objective()
		# Orientation incident and the attendance report are separate steps;
		# the dossier must not show Compatibility before the report is filed.
		result.done=1
	elif g.map in ["lab","operations"] and not flag("resolved"):
		result.description=room_objective()
	elif flag("deployed") and g.map in ["road","motel","hall","guest04","guest08","guest12","thirteen"] and not flag("certification"):
		result.location=str(map_data().name).get_slice(" / ",1)
		# The filed case and field guidance share the real scene and committed evidence.
		result.description=room_objective()
	return result
# Read-only narrative progression. No new flags or second evidence ledger.
func liminal_strict()->bool:return Liminal.strict(g)
func liminal_chapter_details()->Dictionary:
	if not liminal_strict():return {}
	var r=g.liminalChapter
	if causal_return() and g.returnSpine.ruptured:
		if r.debrief:return {"title":"EPISODE ZERO / THE RIGHT OF RETURN","asset":"liminal-complete","body":"June is home. "+("An impossible future return entry awaits at the case board." if not g.returnSpine.future else "June is safe. Review the return record to continue when ready.")}
		if g.returnSpine.ruptured and not g.returnSpine.returned:return {"title":"EPISODE ZERO / GEOMETRY WITHOUT MATTER","asset":"liminal-fold","body":room_objective()}
		if not flag("darkAccess"):return {"title":"EPISODE ZERO / THE RETURN SWITCH","asset":"return-switch","body":room_objective() if g.map=="lab" else "Return to the Compatibility Lab and examine the recovered switch with Vale."}
		return {"title":"EPISODE ZERO / THE LAST DEPARTURE","asset":"liminal-loop","body":room_objective()}
	if r.debrief:return {"title":"EPISODE ZERO / COMPLETE","asset":"liminal-complete","body":"June is home, the Twelve Pines guests are safe. The surviving signal remains an open question."}
	if r.astral_return:return {"title":"EPISODE ZERO / THE LAST DEPARTURE","asset":"liminal-loop","body":room_objective() if str(g.map).begins_with("dark_") or g.map=="expedition" else "Return to Bureau Expeditions. Use the Dark Place array to find June." if not flag("darkReunited") else "Return to Rhea in Field Operations for the joint debrief."}
	if r.hook:return {"title":"EPISODE ZERO / GEOMETRY WITHOUT MATTER","asset":"liminal-fold","body":room_objective() if str(g.map).begins_with("astral") or g.map=="expedition" else "Go north to Bureau Expeditions. Follow the surviving pulse."}
	if flag("deployed"):return {"title":"EPISODE ZERO / THE MISSING ROOM","asset":"liminal-carrier","body":missing_room_progress().next}
	return {"title":"PROLOGUE / THE MISSING ATTENDANCE","asset":"liminal-evidence","body":room_objective()}
func humanity_pages(id:String)->Array:
	return humanity_definition.get("scenes",{}).get(id,[]).duplicate(true)
func liminal_pages(id:String)->Array:return liminal_story.pages.get(id,[]).duplicate(true)
func liminal_scene(id:String,kind:String="dialogue")->Dictionary:
	var pages=liminal_pages(id)
	var message=str(pages[-1].text) if not pages.is_empty() else ""
	if causal_return():
		if id=="d.epilogue":
			# Consolidate the report and the welfare conversation into one real debrief.
			var disposition={"protect":"We left the shelter protected.","monitor":"The guests can decide whether to accept follow-up.","secure":"The shelter is subject to a safety review."}.get(g.decision,"The guests are safe.")
			pages=[
				{"speaker":"ADRIAN MERCER","role":"officer","expression":"focused","pose":"talk","text":"Three guests safe. June home. Personnel's asked how long she was absent before they correct the record."},
				{"speaker":"JUNE","role":"june","expression":"concern","pose":"talk","sceneAction":"episode_june","text":"Can they leave the duration blank? I wasn't counting days. There wasn't even a proper night."},
				{"speaker":"VALE","role":"vale","expression":"relieved","text":"Yes! We can establish the arrival independently, not the elapsed experience. Leave the duration blank. No guessing for the form."},
				{"speaker":"ADRIAN MERCER","role":"officer","expression":"focused","text":"Use the instrument log. June, go off duty. If you ever want to give a statement, I'll make sure somebody actually listens to it."},
				{"speaker":"RHEA","role":"rhea","expression":"focused","sceneAction":"rhea_closing","text":disposition+" Three incidents, the same pulse. What connects them?"},
				{"speaker":"VALE","role":"vale","expression":"focused","illustration":"cross-domain-divergence","text":"That pulse preceded both incidents. I want to know whether it was a warning or something that changed the route itself. We need a third observation before I can even begin to choose a model."},
				{"speaker":"RHEA","role":"rhea","expression":"relieved","sceneAction":"rhea_closing","text":"First, tea. Then the case board when you're ready. June gets to have an ordinary afternoon."}
			]
			message=str(pages[-1].text)
		else:
			var scene_id={"m.mara":"A003","d.lost":"A008"}.get(id,"")
			if not scene_id.is_empty():pages.append_array(humanity_pages(scene_id))
	note(message)
	return {"kind":kind,"pages":pages,"message":message}
func liminal_witnesses()->Dictionary:return Liminal.witnesses(g)
func acknowledge_liminal(event:String)->bool:
	if g.battle!=null or not g.liminalChapter.has(event) or g.liminalChapter[event]:return false
	match event:
		"lost":
			if g.map!="dark_lost_property" or not nearby("dark-lost-bag") or g.liminalChapter.loop!=3 or (dark_expanded() and not DarkTopology.crossed(g)):return false
		"lens":
			if g.map!="astral" or not nearby("astral-witness-lens") or not g.traversal.has("astral-fold"):return false
		"mara":
			if g.map!="motel" or not nearby("clerk") or not flag("resolved"):return false
		"hook":
			if not flag("certification") or g.closingChoice==null:return false
			if causal_return():
				if g.map!="motel" or not nearby("return-radio") or not g.liminalChapter.mara or g.returnSpine.ruptured:return false
			elif g.map!="operations" or not nearby("rhea-closing"):return false
		"astral_return":
			if not flag("astralFiled"):return false
			if causal_return():
				if g.map!="lab" or not nearby("return-switch") or not g.returnSpine.returned:return false
			elif g.map!="expedition" or not nearby("realm-return-desk"):return false
		"debrief":
			if g.map!="operations" or not nearby("rhea-closing") or not flag("certification") or not flag("darkReunited") or not g.liminalChapter.hook:return false
		_:return false
	g.liminalChapter[event]=true
	if causal_return() and event=="hook":
		g.flags.astralAccess=true;g.returnSpine.ruptured=true;visit("astral_approach");g.x=16;g.y=20;g.dir="up"
		note("The receiver shatters into white light. You and your partner land on a surface that has no horizon.");return true
	if causal_return() and event=="astral_return":note("Vale sets the switch in the examination tray. Compare the doorway and test lamp.");return true
	if causal_return() and event=="mara":note("All three guests accounted for. When you are ready, use Rhea’s radio beside the desk to file the case.");return true
	note({"lost":"Inventory corrected. Return through the side alley and enter the station.","lens":"The observation trace shows a station sign. Activate both plinths.","mara":"Mara knows the guests are safe. Return to Field Operations.","hook":"Chapter I complete. Follow the surviving pulse to Bureau Expeditions.","astral_return":"Chapter II complete. The Dark Place array has the station address.","debrief":"June is home. The prologue arc is complete, but the source remains unknown."}[event])
	return true
func missing_room_progress()->Dictionary:
	var stage="locate";var title="Find the missing guests";var next="Travel east along the county road to Twelve Pines. Speak with Mara at reception."
	if not flag("deployed"):
		stage="unassigned";title="Not yet assigned";next="Complete field evaluation and speak with the case officer."
	elif flag("certification"):
		stage="closed";title="Case filed";next="The radio is silent and the guests are safe. Your report records their choice."
		if not g.liminalChapter.hook:next+=((" Discuss the case with Rhea at the motel radio." if g.closingChoice==null else " Use the motel radio again to follow June’s surviving signal.") if causal_return() else " Speak to Rhea in Operations about the signal that survived.")
		else:next+=(" The receiver opened a passage into the Astral Plane." if causal_return() else " Follow the surviving pulse to Bureau Expeditions.")
	elif flag("resolved"):
		stage="report";title="The guests are safe";next="Return to Mara and tell her all three are safe. Respect their private testimony." if liminal_strict() and not g.liminalChapter.mara else "When ready, use Rhea’s radio in motel reception and file the report." if causal_return() else "You stopped the transmission. Return west to Field Operations and speak to Certification."
	elif flag("boss"):
		stage="decision";title="The radio is quiet";next="Ask how to keep the guests safe at the Room Anchor in Room XIII. Do not leave before choosing a resolution."
	elif flag("spoke"):
		stage="carrier";title="The room is sheltering them";next="Ask Inez and Cal about what they want now. Then approach Benediction; stop the signal, not the shelter." if liminal_strict() and not liminal_witnesses().values().all(func(v):return v) else "Approach Benediction. The carrier is repeating their voices; stop that signal, not the shelter."
	elif flag("roomAccess"):
		stage="threshold";title="The missing doorway is real";next="Enter Room XIII at the east end and talk to Noor. Optional: investigate former Rooms 04, 08 and 12 first to learn a non-destructive way to separate the signal."
	elif g.evidence.has("clerk"):
		stage="records";title="Find the missing doorway";next="Go through the east door into the guest corridor. Inspect the radio." if g.evidence.has("register") else "Read the register beside Mara’s desk. Then follow the radio into the guest corridor."
	return {"stage":stage,"title":title,"next":next,"records":g.evidence.size(),"findings":case_findings().filter(func(f):return f.filed).size()}
# Both the HUD and case file project the same existing evidence ledger.
func attendance_objective()->String:
	if flag("darkReunited"):
		if not g.liminalChapter.debrief:return "June is home. Meet Rhea in Field Operations for the debrief."
		if causal_return() and not g.returnSpine.future:return "June is home. Read the new return entry on the Field Operations case board."
		return "June is safe. Revisit the Directorate's optional records and artifact relations."
	if flag("deployed"):return "Field clearance is active. Go east toward the lab and Field Operations."
	if flag("rival"):return "Evaluation complete. Go east through the lab to Field Operations."
	if g.orientationDebrief!=null:
		if g.map=="reception":return "June’s search is open. Go east through Briefing to the lab."
		return "Briefing secured. June is missing. Go east to the lab."
	if not flag("register"):return "Sign in with Adrian Mercer at the north desk. Rhea needs help finding June."
	if g.map=="reception":
		if not g.observations.has(Reception.CLOCK):return "June is missing. Inspect her punch clock (east side)."
		if not g.observations.has(Reception.MAIL):return "Inspect June’s misdirected mail (west shelf)."
		return "Both records found. Go east to Vale in Briefing."
	if not flag("orientation"):return prologue_objective()
	if not g.observations.has(Reception.CLOCK) or not g.observations.has(Reception.MAIL):return "Return west to Reception for June’s missing clock/mail records."
	return "Briefing safe. Speak to Vale to open June’s search."
# One live projection, from the existing committed case and expedition flags.
# A stabilized room or a filed witness record is not a recovered person.
func june_search_details()->Dictionary:
	var available=g.orientationDebrief!=null or flag("deployed")
	var row={"available":available,"stage":"unopened","title":"","body":""}
	if not available:return row
	if causal_return() and not g.returnSpine.ruptured:
		row.title="MISSING RECRUIT / JUNE — OPEN"
		if not flag("deployed"):
			row.stage="preparation"
			row.body="Finish partner training and Rhea’s evaluation, then speak to the officer in Field Operations."
		else:
			row.stage="awaiting_route"
			row.body=missing_room_progress().next
		return row
	if causal_return() and g.returnSpine.ruptured:
		row.stage="reunited" if flag("darkReunited") else "return" if flag("darkFiled") else "station" if flag("astralFiled") else "astral"
		row.title="JUNE / RESCUED" if flag("darkReunited") else "MISSING RECRUIT / JUNE — OPEN"
		row.body="June is safe in Field Operations." if flag("darkReunited") else room_objective()
		return row
	row.title="MISSING RECRUIT / JUNE — OPEN"
	if flag("darkFiled"):
		row.stage="reunited" if flag("darkReunited") else "return"
		row.title="JUNE / RESCUED"
		row.body="June is safe at the Bureau." if flag("darkReunited") else "June returned through the tether. Meet her next to the return desk in Bureau Expeditions."
	elif flag("astralFiled"):
		row.stage="station";row.title="MISSING RECRUIT / THE LAST TRAIN"
		row.body="The ticket reads Platform Three, 11:17. The east array in Bureau Expeditions reaches the Dark Place. Follow the telephone and ticket to the station."
		if liminal_strict() and not g.liminalChapter.astral_return:row.stage="return_report";row.body="Return to the expedition desk with the 11:17 ticket before launching the station rescue."
	elif flag("darkAccess"):
		row.stage="dark";row.body="Follow the telephone and ticket through the Dark Place to find June. Return south via the tether whenever you need."
	elif flag("deployed"):
		row.stage="search";row.body="June disappeared during the Astral test. Visit Bureau Expeditions, north of Field Operations, and speak to the technician. Start with the west array."
		if liminal_strict() and not g.liminalChapter.hook:
			row.stage="awaiting_route";row.body="The test array is unsafe. First resolve Twelve Pines and file your report; Vale is working on June’s return tether."
		elif liminal_strict() and str(g.map).begins_with("astral"):
			row.stage="astral";row.body=room_objective()
		elif liminal_strict() and str(g.map).begins_with("dark_"):
			row.stage="dark";row.body=room_objective()
		elif liminal_strict() and flag("astralFiled") and not g.liminalChapter.astral_return:
			row.stage="return_report";row.body="Bring the ticket to the return desk in Bureau Expeditions. The technician can then open the station route."
	else:
		row.stage="preparation"
		row.body="The station call is our lead. Finish partner training, then get field clearance to follow it."
		if g.party.is_empty():row.body="The station call is our lead. Meet a partner in the lab so you can follow it safely."
		elif flag("rival"):row.body="Your partner is ready. Speak to the officer in Field Operations, then go north to Bureau Expeditions."
	return row
func reception_clock_stage()->String:return Reception.stage(g)
func reception_objective()->String:return Reception.objective(g)
func choose_reception_clock(choice:String)->Dictionary:
	if g.battle!=null or g.map!="reception" or flag("orientation") or not g.party.is_empty() or not nearby(Reception.CLOCK) or not g.observations.has(Reception.CLOCK) or Reception.stage(g)!="unseen" or choice not in ["listen","compare"]:return {"ok":false}
	var key=Reception.LISTEN if choice=="listen" else Reception.SEEK
	g.observations.append(key)
	var r=note(Reception.RECORDS[key].text);r.ok=true;r.observation={"id":key,"title":Reception.RECORDS[key].title,"asset":"bureau-clock","first":true};return r
func reception_rhea()->Dictionary:
	var result=Reception.result(g)
	if result.is_empty():
		var talk=witness_pages("RHEA","rhea",["June was going to be my training partner. She never came back from the test.","She said she'd save me a seat, which was ridiculous. We always sat in the same place.","She was better at the written tests. I was better at pretending I hadn't studied. We had a system.","She always asked whether an entity knew who was standing in front of it. Vale wanted a bigger sample, which was Vale for probably.","Anyway. Could you look at those cards? I can't keep looking at them by myself. Her clock is east; her mail is on the west shelf."],"concern")
		talk.pages[0].leitmotif_cue="leitmotif_june_absence"
		talk.pages.insert(2,{"speaker":"RECRUIT","role":"recruit","text":"You were in her intake?","pose":"talk"})
		return talk
	if not g.observations.has(Reception.TOLD):g.observations.append(Reception.TOLD)
	return witness_pages("RHEA","rhea",["Two stamps in ten ticks. June's card is still here, so let's check whether her mail has the same date." if result=="listen" else "June signed both cards. One is dated tomorrow. That's a lead, not proof she's safe.","Take both records to Vale in Briefing. I'll meet you there. I want somebody to actually look for her."])
# Presentation receipts are additive and never gate a narrative or quest.
func cast_intro_available(role:String)->bool:
	return CastIntroductions.PROFILES.has(role) and not g.get("castIntroductions",[]).has(role)
func acknowledge_cast_intro(role:String,persist:bool=true,path=SAVE_PATH)->bool:
	if not cast_intro_available(role):return false
	g.castIntroductions.append(role)
	if persist and not save_case(path):g.castIntroductions.erase(role);return false
	return true
func recruit_appearance()->Dictionary:
	return RecruitAppearance.normalize(g.recruitAppearance) if RecruitAppearance.valid(g.get("recruitAppearance")) else RecruitAppearance.default()
func set_recruit_appearance(profile:Variant)->bool:
	if direct_exposure_active() or g.battle!=null or not RecruitAppearance.valid(profile):return false
	g.recruitAppearance=RecruitAppearance.normalize(profile);return true
func register_recruit(name_in:String,profile:Variant=null)->Dictionary:
	if flag("register") or g.battle!=null or g.map!="reception" or not nearby("register"):return {"ok":false}
	var cleaned=name_in.strip_edges()
	if cleaned.is_empty() or cleaned.length()>20:return {"ok":false}
	for i in range(cleaned.length()):
		var code=cleaned.unicode_at(i)
		if code<32 or code==127:return {"ok":false}
	if profile!=null and not RecruitAppearance.valid(profile):return {"ok":false}
	if profile!=null:g.recruitAppearance=RecruitAppearance.normalize(profile)
	g.name=cleaned;g.flags.register=true
	var result=witness_pages("ADRIAN MERCER","officer",["Good to meet you, "+cleaned+". Adrian Mercer. Normally I'd point you toward the coffee and leave you to Vale. Today's a little less normal. June, another recruit, didn't come back from yesterday's test.","Rhea has been staring at June's attendance records all morning. Give her a second set of eyes. Clock on the east side, mail on the west shelf. Take both to Vale in Briefing."]);result.ok=true;result.pages[0].leitmotif_cue="leitmotif_mercer"
	result.pages.insert(1,{"speaker":"ADRIAN MERCER","role":"officer","text":"There. You're on the roster. The identity check is still open. That's a problem with the record, not with you. Your appointment's valid. I'll ask Personnel to compare the original."})
	if RecruitAppearance.valid(g.get("recruitAppearance")):result.pages.insert(1,{"speaker":cleaned,"role":"recruit","pose":"talk","text":"June? I'll check where she last signed in."})
	for page in result.pages:
		if page.role=="officer":
			page.sceneAction="officer_paperwork" if "identity check" in str(page.text) else "officer_registration"
			page.pose="paperwork" if page.sceneAction=="officer_paperwork" else "talk"
	note("Personnel registration recorded for "+cleaned+".");return result
func lab_intro_pages()->Array:
	var pages=JSON.parse_string(FileAccess.get_file_as_string("res://data/lab-reveal.json"))
	if g.orientationDebrief==null:pages[0].text="This is my favorite room in the building. These three sense things we miss. Meet them individually. None of them is being ordered to go with you."
	pages[0].text+=" A bond is a relationship, not ownership. Choose when you're ready."
	pages[0].leitmotif_cue="rv_hypothesis"
	# Explain systems at the moment of use: the existing calibration and
	# field manual cover research, technique resources, and actual growth.
	# Do not interrupt the first meeting with six paragraphs of future mechanics.
	return pages
func prologue_objective()->String:
	return InteractivePrologue.objective(g.orientationEvent,interactive_prologue_definition)
func prologue_response_target()->String:
	var r=g.orientationEvent
	return str(interactive_prologue_definition.choices[r.choice].target) if r.stage=="responding" else ""
func choose_orientation_response(choice:String)->Dictionary:
	if g.battle!=null or g.map!="orientation" or not nearby("call") or g.orientationEvent.stage!="choice" or not interactive_prologue_definition.choices.has(choice):return {"ok":false}
	g.orientationEvent.choice=choice;g.orientationEvent.stage="responding"
	return {"ok":true,"message":note(prologue_objective()).message}
func orientation_incident()->Dictionary:
	var r=g.orientationEvent
	match str(r.stage):
		"unseen":
			r.stage="breach";note("The telephone rang during briefing. Establish one reliable observation.")
			var pages=interactive_prologue_definition.opening.duplicate(true)
			if not Reception.result(g).is_empty():pages[0].text="I'm Vale. Rhea showed me your clock reading. I have a rather alarming number of questions about that date. But first, this is June, yesterday, before the test."
			elif g.elevatorEvent.observations.has("reflection"):pages[0].text="Your reflection lagged behind you? June reported exactly that. Oh, that's important. Watch the training record from yesterday."
			elif g.elevatorEvent.observations.has("phone"):pages[0].text="You heard the call BEFORE you lifted the receiver? June noticed something like that. Look, this is the last recording before the test."
			return {"kind":"dialogue","pages":pages,"message":last_message}
		"breach","choice","responding":return witness_pages("INSTRUCTOR VALE","vale",[prologue_objective(),"One observation at a time. I know you want answers. So do I. First, get yourself and Rhea out of this room safely."])
		"ready":
			r.stage="resolved";g.flags.orientation=true
			var resolution=interactive_prologue_definition.choices[r.choice].resolution
			note("The incident is stabilized. "+attendance_objective());return {"kind":"dialogue","pages":resolution.duplicate(true),"message":last_message,"attendance_followup":true}
		_:return dialogue("briefing")

func case_theory_details(id:String)->Dictionary:
	if not case_definitions.cases.has(id):return {}
	var d=Cases.project(case_definitions.cases[id],g.evidence,g.caseTheories.get(id,{}))
	d.can_submit=d.ready and g.battle==null and not flag("resolved")
	if id=="00-13":d.findings=case_findings()
	return d
func submit_case_theory(id:String,conclusion:String)->bool:
	var d=case_theory_details(id)
	if d.is_empty() or not d.can_submit or not d.conclusions.any(func(c):return c.id==conclusion):return false
	var existing=g.caseTheories.get(id,{})
	if existing.get("conclusion","")==conclusion:return true
	g.caseTheories[id]={"conclusion":conclusion,"revision":mini(9999,int(existing.get("revision",0))+1)}
	note("Provisional understanding filed: "+d.conclusions.filter(func(c):return c.id==conclusion)[0].label+".")
	return true
func quest_details(id:String)->Dictionary:
	if not data.cases.has(id):return {}
	var q=data.cases[id];var status=quest_status(id);var location=""
	for map_id in g.visited:
		var m=data.maps[map_id]
		if m.points.any(func(v):return v.id=="quest-"+id):location=str(m.name);break
	var r=g.research.get(q.entity,{})
	var requirements=[]
	if q.get("bound",false):requirements.append("Binding: "+("established" if r.get("bound",false) else "pending"))
	else:requirements.append("Research: %s/%s"%[mini(int(r.get("level",0)),int(q.get("level",0))),int(q.get("level",0))])
	if id=="deadAir":
		requirements.append("Signal trace: "+("recorded" if r.get("proof",{}).get("field_observation",false) or r.get("proof",{}).get("suppress",false) else "observe or disrupt Staticub"))
		for clue in ["deadair-radio","deadair-log"]:requirements.append(str(data.environmentStories[clue].title).capitalize()+": "+("recorded" if g.observations.has(clue) else "pending"))
	var proof=case_proof(id)
	if not proof.is_empty():requirements.append(proof.capitalize()+": "+("recorded" if case_proof_recorded(id,r) else "pending"))
	var recovery=""
	if status=="active":
		for map_id in habitats:
			for entry in habitats[map_id].entries:
				if entry.get("recovery_case","")==id and g.fieldPopulation.resolved.has(str(entry.get("lost_site",""))):
					recovery="The original manifestation has withdrawn. Walk the "+str(data.maps[map_id].name).get_slice(" / ",1)+" to encounter another individual."
					if not g.ecology.enabled:recovery+=" Enable Roaming Entities in Display settings to search again."
					requirements.append(recovery)
	if status=="complete" and id=="deadAir" and not g.observations.has("deadair-grounded") and not g.observations.has("deadair-sealed"):requirements=["Previous case resolution retained."]
	return {"status":status,"location":location,"requirements":requirements,"reward":q.reward,"anchor":q.anchor,"recovery":recovery}
func dialogue(id: String) -> Dictionary:
	var r=data.dialogue.get(g.map+":"+id,{}).duplicate(true)
	if r.is_empty():return note("No irregularity detected.")
	if not str(r.get("message","")).is_empty():note(r.message)
	return {"kind":"dialogue","message":r.get("message",""),"pages":r.get("pages",[])}
func evidence(id: String):
	if not g.evidence.has(id):g.evidence.append(id)
	if Cases.ready(case_definitions.cases["00-13"],g.evidence):g.flags.roomAccess=true
func artifact_details(id:String)->Dictionary:
	if not Artifacts.ITEMS.has(id):return {}
	var d=Artifacts.ITEMS[id].duplicate(true);var record=g.rituals.get(id,Artifacts.fresh())
	d.record=record.duplicate(true)
	d.discovered=g.observations.has(d.point)
	d.can_ritual=g.battle==null and flag("training") and g.map==d.map and nearby(d.point) and d.discovered and not record.bound and (not d.get("requires_orientation_debrief",false) or g.get("orientationDebrief")!=null)
	d.can_use=g.battle==null and flag("deployed") and record.bound and not record.traced and g.map==d.target_map and nearby(d.target_point) and flag(d.target_flag)
	if id=="key":
		var prerequisites=g.evidence.has("clerk") and g.evidence.has("register") and flag("deployed")
		d.can_ritual=d.can_ritual and prerequisites
		d.can_use=g.battle==null and prerequisites and record.bound and not record.traced and g.map==d.target_map and nearby(d.target_point) and g.observations.has(d.target_point)
		d.next_action=["place","observe","attest","align"][mini(int(record.step),3)] if not record.traced else "filed"
		d.progress_text=["Place the key in the dish at reception.","Inspect the staff latch in the guest corridor.","Return to the rack; confirm the key’s return.","Align the staff latch with the recorded relation."][mini(int(record.step),3)] if not record.traced else "Staff passage is stable. Inspect the departure ledger in the night office."
	return d
func key_ritual_action(action:String,departure:String="",arrival:String="")->Dictionary:
	var d=artifact_details("key")
	if d.is_empty() or not d.can_ritual or d.record.bound or action!=d.next_action or action not in ["place","attest"]:return {"ok":false}
	var r=d.record
	if action=="attest" and (not g.observations.has("key-staff-hatch") or not g.visited.has("hall")):return {"ok":false}
	if action=="attest" and g.credits>99999990:return {"ok":false}
	if action=="attest" and (departure!="staff" or arrival!="staff"):
		return {"ok":true,"advanced":false,"bound":false,"message":"The selected boundaries do not describe the same observed return. Compare the register and the empty staff latch."}
	r.step=int(r.step)+1
	if action=="attest":
		r.bound=true;g.credits+=10
		if not g.observations.has("key-return-relation"):g.observations.append("key-return-relation")
	g.rituals.key=r
	var feedback=str(d.steps[r.step-1].feedback)
	if action=="attest":feedback+=" The key still relates to the same place, although the physical arrangement changed. That surviving relationship is correspondence."
	note(feedback)
	return {"ok":true,"advanced":true,"bound":r.bound,"message":feedback}
func key_staff_inspection(r:Dictionary)->Dictionary:
	var record=g.rituals.get("key",{})
	if record.get("step",0)==1 and g.battle==null and flag("deployed"):
		record.step=2
		r.message="The latch carries a fresh brass impression. No key is in it. The impression matches XIII, but you left the key in Mara’s dish. Return to the rack for a second reading."
		note(r.message)
	elif artifact_details("key").can_use:r.artifact_use="key"
	elif flag("keyPassage"):r.message="The staff passage is open. The old route to the office remains available."
	return r
# RITUALIS: existing artifact relation schema and grants are preserved.
# Draft controls are presentation-only. State validates the entire proposed
# relation before atomically committing the original bound record.
func ritual_choice(_id:String,_choice:int)->Dictionary:
	return {"ok":false,"message":"Use the artifact’s evidence-based relation procedure."}
func ritual_submit_key(action:String,departure:String="",arrival:String="",path=SAVE_PATH)->Dictionary:
	var prior=g.duplicate(true);var result=key_ritual_action(action,departure,arrival)
	if result.get("advanced",false) and not save_case(path):
		g=prior;return {"ok":false,"message":"The relation could not be saved. No state was committed."}
	return result
func relation_puzzle_details(id:String)->Dictionary:
	var d=artifact_details(id)
	if d.is_empty() or not d.can_ritual:return {}
	match id:
		"phone":
			return {"id":id,"title":"UNLISTED EXTENSION / CARRIER ANALYSIS","asset":d.asset,"clues":["RECORD A: I am [1 tick] here [3 ticks] listen [2 ticks] now.","RECORD B: Door [1 tick] closed [3 ticks] wait [2 ticks] there.","RECORD C: Please [1 tick] stay [3 ticks] hear [2 ticks] me."],"prompt":"Different words, same silence. Set three pause intervals and submit the relation."}
		"clock":
			return {"id":id,"title":"CHRONAL INDEX / PARALLEL HISTORIES","asset":d.asset,"clues":["CARD A  /  BELL 2 · KNOCK 5","CARD B  /  BELL 7 · KNOCK 10"],"prompt":"Align both events using independent offsets, then record the interval that survives."}
		"key":
			if int(d.record.step)!=2:return {}
			return {"id":id,"title":"KEY XIII / RETURN RELATION","asset":d.asset,"clues":["REGISTER: Staff passage used for departure.","LATCH: A fresh XIII impression despite the key remaining in the dish.","Guest corridor signage describes a destination, not a return boundary."],"prompt":"Identify both boundaries of the returning relationship. Submit only when the observations agree."}
	return {}
func submit_relation_puzzle(id:String,submission:Array,path=SAVE_PATH)->Dictionary:
	var details=relation_puzzle_details(id)
	if details.is_empty():return {"ok":false,"message":"The artifact or required observations are unavailable."}
	if submission.size()!=3 and id!="key" or submission.size()!=2 and id=="key":return {"ok":false,"message":"Complete each control before attesting."}
	if id=="key":
		if not submission.all(func(x):return x is String and x in ["lobby","staff","corridor"]):return {"ok":false,"message":"Choose two known boundaries."}
		return ritual_submit_key("attest",submission[0],submission[1],path)
	if not submission.all(func(x):return x is int or (x is float and x==int(x))):return {"ok":false,"message":"The instruments require whole ticks."}
	var valid=false;var feedback=""
	if id=="phone":
		if not submission.all(func(v):return int(v)>=1 and int(v)<=3):return {"ok":false,"message":"Pause dials accept one, two, or three ticks."}
		var matches=0;var expected=[1,3,2]
		for i in range(3):
			if int(submission[i])==expected[i]:matches+=1
		valid=matches==3;feedback=str(matches)+"/3 intervals agree. Replay the records and compare silence, not words."
	elif id=="clock":
		var a=int(submission[0]);var b=int(submission[1]);var interval=int(submission[2])
		if a<-8 or a>8 or b<-8 or b>8 or interval<1 or interval>6:return {"ok":false,"message":"Use the available offset and interval ranges."}
		var bells=2+a==7+b;var knocks=5+a==10+b
		valid=bells and knocks and interval==3
		feedback=("Bell and knock align." if bells and knocks else "The bell and knock are still out of phase.")+" "+("The invariant interval agrees." if interval==3 else "The chosen interval does not match either record.")
	else:return {"ok":false}
	if not valid:return {"ok":true,"advanced":false,"bound":false,"message":feedback}
	if g.credits>99999990:return {"ok":false,"message":"Unable to commit the relation reward."}
	var d=artifact_details(id);var before=g.duplicate(true)
	g.rituals[id]={"step":d.steps.size(),"bound":true,"traced":false}
	g.credits+=10
	if not save_case(path):g=before;return {"ok":false,"message":"The relation was not saved. Nothing was committed."}
	var result="The pauses agree; the borrowed voice is not an identity. The handset remains in place." if id=="phone" else "Both histories align without erasing either original record. Their three-tick interval persists."
	note(result)
	return {"ok":true,"advanced":true,"bound":true,"message":result}
func use_artifact(id:String)->Dictionary:
	var d=artifact_details(id)
	if d.is_empty() or not d.can_use or g.credits>99999992:return {"ok":false}
	var r=g.rituals[id]
	r.traced=true
	if id=="key":g.traversal["staff-passage"]={"method":"artifact","partner":""}
	g.credits+=8
	var research_id=str(d.research_entity);learn(research_id,1)
	g.research[research_id].proof[str(d.research_proof)]=true
	note(d.trace)
	return {"ok":true,"message":d.trace}
# Field investigations grant measured growth once, at their existing canonical
# completed transitions, so meaningful progress need not be battle grinding.
func award_field_growth(amount:int,partner_index:int=-1)->String:
	if partner_index<0:partner_index=conscious_field_partner()
	if amount<=0 or partner_index<0 or partner_index>=g.party.size() or g.party[partner_index].hp<=0:return ""
	var partner=g.party[partner_index]
	var growth=Progression.award(data,partner,amount);partner.merge(growth.unit,true)
	var text=str(data.entities[partner.id].name)+" +"+str(amount)+" field XP."
	if growth.level_after>growth.level_before:text+=" Lv. "+str(growth.level_after)+"."
	var shared=0;var half=floori(amount/2.0)
	if g.xpShare and half>0:
		for i in range(g.party.size()):
			if i==partner_index or g.party[i].hp<=0:continue
			var bench=g.party[i];var award=Progression.award(data,bench,half);bench.merge(award.unit,true);shared+=1
		if shared>0:text+=" "+str(shared)+" other partner"+("s" if shared>1 else "")+" +"+str(half)+" XP each."
	if not growth.learned.is_empty():text+=" New techniques learned."
	if g.party.any(func(u):return Progression.manifestation(data,u,g).ready):text+=" Evolution ready in Party."
	return text
func traversal_details(id:String)->Dictionary:
	if not traversal_definitions.has(id):return {}
	var d=traversal_definitions[id].duplicate(true)
	d.active=g.traversal.has(id)
	d.compatible=Traversal.compatible(data,d,g.party)
	d.artifact_ready=g.rituals.get(d.artifact,{}).get("traced",false)
	d.can_activate=(id!="astral-fold" or flag("astralWest")) and id!="staff-passage" and not d.active and flag("deployed") and g.battle==null and g.map==d.map and nearby(d.point) and (not d.has("required_flag") or flag(d.required_flag))
	return d
func establish_traversal(id:String,method:String,partner_index:int=-1)->bool:
	var d=traversal_details(id)
	if id=="staff-passage" or d.is_empty() or not d.can_activate:return false
	if id=="astral-fold" and liminal_strict():return false
	if method=="artifact":
		if not d.artifact_ready:return false
		g.traversal[id]={"method":"artifact","partner":""}
	elif method=="partner":
		var eligible=d.compatible.filter(func(u):return u.index==partner_index)
		if eligible.is_empty():return false
		g.traversal[id]={"method":"partner","partner":eligible[0].id}
	else:return false
	var message=str(d.get("success","The eastern reflection becomes a solid crossing. Both banks remain accessible."))
	if method=="partner" and d.has("familyText"):
		var bound=str(g.traversal[id].partner);var species=data.entities[bound];var family=str(species.affinities[0])
		var family_text=str(d.familyText.get(family,"Your partner establishes a stable relationship between the two states."))
		message=str(species.name)+" — "+family_text+"\n"+message
	if method=="partner":
		var growth=award_field_growth(4,partner_index)
		if not growth.is_empty():message+="\n"+growth
	note(message)
	return true
func align_liminal_fold(orientation:int)->Dictionary:
	if not liminal_strict() or g.map!="astral" or not nearby("astral-fold-console") or g.battle!=null or g.traversal.has("astral-fold") or not flag("astralApproach"):return {"ok":false}
	if orientation!=1:return {"ok":false,"message":"The gold marks point away from one another. Try another orientation."}
	var compatible=Traversal.compatible(data,traversal_definitions["astral-fold"],g.party)
	if compatible.is_empty():return {"ok":false,"message":"Recover a conscious partner at the Bureau."}
	# Preserve the existing traversal schema and add its same physical bridge cells.
	g.traversal["astral-fold"]={"method":"partner","partner":compatible[0].id}
	var r=liminal_scene("a.fold");r.ok=true
	if not r.pages.is_empty():r.pages[0].text="The gold marks line up. Look at the gap; there is a route between them now."
	r.pages.append({"speaker":"FIELD RECORD","role":"","text":"Accessible route changed. Measured distance did not."})
	return r
func astral_puzzle_details(kind:String)->Dictionary:
	if not astral_expanded() or g.battle!=null or direct_exposure_active():return {}
	match kind:
		"archive":
			if g.map!="astral_archive" or not nearby("archive-correlator") or not AstralTopology.observed(g,AstralTopology.ARCHIVE_READINGS):return {}
		"gallery":
			if g.map!="astral_gallery" or not nearby("gallery-alignment") or not AstralTopology.observed(g,AstralTopology.GALLERY_READINGS):return {}
		"tribunal":
			if g.map!="astral_tribunal" or not nearby("tribunal-choice") or not AstralTopology.observed(g,AstralTopology.TRIBUNAL_READINGS):return {}
		"guardian":
			if g.map!="astral_tribunal" or not nearby("tribunal-guardian") or not AstralTopology.guardian_open(g) or g.liminalChapter.guardian!=null:return {}
		_:return {}
	return AstralTopology.puzzle(g,kind)
func astral_puzzle_action(kind:String,choice:String)->Dictionary:
	var d=astral_puzzle_details(kind)
	if d.is_empty():return {"ok":false,"message":{"archive":"Read both addresses: the original lab record and the substituted station record.","gallery":"Inspect the near and far lens readings.","tribunal":"Inspect the origin and destination markers on opposite terraces.","guardian":"Inspect the guardian and retain both route records."}.get(kind,"Inspect the required records before submitting an answer.")}
	var expected={"archive":"substituted","gallery":"convergent","tribunal":"both","guardian":AstralTopology.WITNESS_STEPS[mini(1,g.astralTopology.guardian_steps.size())]}.get(kind,"")
	if choice!=expected:return {"ok":false,"message":{"archive":"The departure number matches, but the destinations differ. Compare the two addresses.","gallery":"The span hasn't changed. The near and far views mark different edges of the same gap.","tribunal":"Both markers describe one departure. The geometry hasn't changed; keep the evidence in view.","guardian":"The guardian remains. Use what you observed at the lens and the two route markers."}.get(kind,"That choice doesn't match the readings. The geometry hasn't changed.")}
	match kind:
		"archive":
			g.astralTopology.archive=choice
			return {"ok":true,"complete":true,"kind":"dialogue","pages":[{"speaker":"FIELD RECORD","role":"","text":"Departure J–00: expected lab, observed station. Both readings retained.","crisis_sequence":"route","music_cue":"vestigia_crisis"},{"speaker":"VALE / COMMS","role":"vale","expression":"focused","vitalityBeat":"realization","text":"The lab. The station. Neither reports a fault. Look at the departure number: it's the same. Maybe June left along a valid route and came out somewhere else."},{"speaker":"RECRUIT","role":"recruit","text":"So the route was valid. The destination was wrong."},{"speaker":"THE UNCOUNTED","role":"","text":"<ONE ROUTE / ONE RETURN. DISCARD THE OTHER.>"}],"message":"The Archive gateway now leads to the Observation Gallery."}
		"gallery":
			g.astralTopology.gallery=choice
			return {"ok":true,"complete":true,"kind":"dialogue","pages":[{"speaker":"RECRUIT","role":"","text":"The stones are moving. I can see the far side now. The two images finally line up."},{"speaker":"RHEA / COMMS","role":"rhea","text":"I can see it too. One step at a time. I'm not losing both of you."}],"message":"The near and far observations reveal the physical bridge.","bridge":true}
		"tribunal":
			g.astralTopology.tribunal=choice
			return {"ok":true,"complete":true,"kind":"dialogue","pages":[{"speaker":"RECRUIT","role":"","text":"Both describe the same departure. If we erase either, we lose the route. Keep both."},{"speaker":"THE UNCOUNTED","role":"","text":"<TWO ADDRESSES CANNOT STAND. THE WITNESS WILL DECIDE.>"},{"speaker":"RHEA / COMMS","role":"rhea","text":"Look north. Something just moved between us and the Heart. Stay close to your partner."}],"message":"Both positions are preserved. Phantaxis is revealed."}
		"guardian":
			g.astralTopology.guardian_steps.append(choice)
			if g.astralTopology.guardian_steps.size()==1:
				note("The false image separates from the actual guardian, just as the two gallery observations did.")
				return {"ok":true,"complete":false,"message":last_message}
			g.liminalChapter.guardian="stabilize";g.credits+=10;learn("AWE-110",1)
			var growth=award_field_growth(12)
			return {"ok":true,"complete":true,"kind":"dialogue","pages":[{"speaker":"FIELD RECORD","role":"","text":"Phantaxis folds inward and withdraws. Both position marks remain, and the path north opens."},{"speaker":"THE UNCOUNTED","role":"","text":"<TWO PLACES / ONE WITNESS. YOU MAY PASS.>"},{"speaker":"VALE / COMMS","role":"vale","expression":"excited","vitalityBeat":"delight","text":"Both marks are still there! We didn't have to delete either position to open a path. June's actual destination could be in the Heart. Go north, and keep both measurements."},{"speaker":"PARTNER RECORD","role":"","text":growth if not growth.is_empty() else "The Heart is open."}],"message":"Phantaxis withdraws; the Heart opens. "+growth,"music_cue":"intelligence"}
	return {"ok":false}
func start_tribunal_battle()->Dictionary:
	if not astral_expanded() or g.map!="astral_tribunal" or not nearby("tribunal-guardian") or not AstralTopology.guardian_open(g) or g.battle!=null or g.liminalChapter.guardian!=null:return {}
	if not begin_battle("AWE-110","astral_guardian","Astral Interference",true):return note("Recover a conscious partner before approaching Phantaxis.")
	g.astralTopology.guardian_steps=[]
	return {"kind":"battle","pages":[{"speaker":"THE UNCOUNTED","role":"","text":"<THE WITNESS / THE ANGLE. MAKE YOUR CLAIM.>"},{"speaker":"RHEA / COMMS","role":"rhea","text":"Remember the lens? Its shadow can lie about where it is. Watch the body. When a mirror ward starts forming, Observe the real angle to expose it."}],"message":"Phantaxis manifests.","music_cue":"astral_guardian"}
func guardian_ready()->bool:
	var b=g.battle
	return b!=null and b.kind=="astral_guardian" and b.observed and b.scanned and b.synced
func orientation_details()->Dictionary:
	var d=orientation_definition.duplicate(true)
	d.found=0
	for id in d.required:
		if g.observations.has(id):d.found+=1
	d.choice=g.orientationDebrief
	d.ready=flag("orientation") and Orientation.ready(d,g.observations)
	d.can_file=d.ready and d.choice==null and g.battle==null and g.map=="orientation" and nearby("briefing")
	return d
func resolve_orientation_debrief(choice:String)->Dictionary:
	var d=orientation_details()
	if not d.can_file or not d.choices.has(choice):return {"ok":false}
	g.orientationDebrief=choice
	var result=witness_pages("INSTRUCTOR VALE","vale",d.choices[choice].response);result.ok=true
	for page in result.pages:page.sceneAction="vale_relief"
	result.pages.append({"speaker":"AGENT RHEA","role":"rhea","pose":"concern","expression":"concern","sceneAction":"rhea_concern","text":"She saved me a seat. I thought if I heard her voice I would run straight to her. I almost did. You kept me here."})
	result.pages.append({"speaker":"AGENT RHEA","role":"rhea","pose":"talk","expression":"relieved","sceneAction":"rhea_depart","text":"We have somewhere to start now. I want to bring her home. Come on; I’ll meet you in the lab."})
	note("FILE 00-00 COMPLETE — Briefing secured. June is still missing; her search is open.")
	return result
func rhea_personal_scene()->Dictionary:
	var lines=rhea_personal_definition.opening.duplicate()
	lines[0]=str(rhea_personal_definition.get(str(g.rheaEvaluation),rhea_personal_definition.legacy))
	var r=witness_pages("AGENT RHEA","rhea",lines);r.kind="rheaPersonal";r.music_cue="rival_theme"
	for page in r.pages:
		page.sceneAction="rhea_closing" if g.map=="operations" else "lab_rhea";page.pose="concern"
		if "E. Ward taught me" in str(page.text):page.illustration="ward-personnel-photo"
	return r
func resolve_rhea_motivation(choice:String)->Dictionary:
	if g.battle!=null or not ((g.map=="lab" and nearby("rival")) or (g.map=="operations" and not g.visited.has("road") and nearby("rhea-closing"))) or not flag("training") or not flag("rival") or g.rheaMotivation!=null or not rhea_personal_definition.choices.has(choice):return {"ok":false}
	g.rheaMotivation=choice
	var r=witness_pages("AGENT RHEA","rhea",[rhea_personal_definition.choices[choice].reply,"Let's hear Mercer's briefing. I'll see you out there." if g.map=="operations" else "Field Operations is through the east door. I'll see you out there."])
	for page in r.pages:page.sceneAction="rhea_closing" if g.map=="operations" else "lab_rhea";page.pose="talk"
	r.ok=true;r.music_cue="rival_theme";return r
func receiver_trace_details()->Dictionary:
	if g.map!="road" or g.battle!=null or not flag("deployed") or not g.rheaCase.offered or g.party.is_empty():return {}
	var stage=ReceiverTrace.stage(g)
	if g.rheaCase.found and stage<3:return {}
	var target=ReceiverTrace.TARGETS[mini(stage,2)]
	var can_act=stage<3 and g.party[0].hp>0 and (nearby("mile-receiver") if stage==0 else position()==target)
	var hint=["Unpowered receiver: ask your partner to listen (Q).","Follow the lit mark across the gravel. Stand on it, then Q.","Follow the last echo. Stand on the lit mark, then Q.","The trail ends at the folded form. Inspect it (E)."][stage]
	return {"stage":stage,"target":target,"can_act":can_act,"hint":hint}
func advance_receiver_trace()->Dictionary:
	var d=receiver_trace_details()
	if d.is_empty() or not d.can_act:return {}
	var stage=int(d.stage);var species=data.entities[g.party[0].id]
	var family=str(species.affinities[0]);var act=ReceiverTrace.FAMILY.get(family,["detects a distinct pulse","tracks the displaced mark","steadies the last echo"])[stage]
	g.observations.append(ReceiverTrace.RECORDS[stage])
	var msg=str(species.name)+" "+act+". "+ReceiverTrace.TEXTS[stage]
	if stage==2:
		var growth=award_field_growth(4)
		if not growth.is_empty():msg+=" "+growth
	var r=note(msg);r.ok=true;r.stage=stage+1;return r
func rhea_case_details()->Dictionary:
	var r=g.rheaCase
	var status="unassigned" if not r.offered else "search" if not r.found else "return" if r.choice==null else "resolved"
	var objective="Speak to Agent Rhea on the Access Road." if status=="unassigned" else ("Follow the receiver trace with your partner." if ReceiverTrace.stage(g) in [1,2] else "Recover the folded form at the receiver turnout.") if status=="search" else "Return the form to Rhea at the western Access Road." if status=="return" else "Rhea's original is preserved; a sealed copy was authorized." if r.choice=="sealed" else "Rhea retained the original privately."
	return {"status":status,"objective":objective,"found":r.found,"choice":r.choice}
func rhea_field_interaction(id:String)->Dictionary:
	if not flag("deployed") or g.map!=rhea_definition.map or not nearby(id):return {}
	var r=g.rheaCase
	if id==rhea_definition.object:
		if r.found:return {}
		r.found=true
		var result=note(rhea_definition.objectText+(" Your partner traced the interrupted call to this original, not a copy." if ReceiverTrace.stage(g)==3 else ""));result.artifact_visual="decor-folded-form";return result
	if r.choice!=null:
		return witness_pages("AGENT RHEA","rhea",[rhea_definition.responses[r.choice][-1]])
	if not r.offered:
		r.offered=true
		var result=witness_pages("AGENT RHEA","rhea",rhea_definition.offer)
		for page in result.pages:page.sceneAction="rhea_field";page.pose="concern"
		result.music_cue="rival_theme";return result
	if not r.found:
		return witness_pages("AGENT RHEA","rhea",[rhea_definition.waiting])
	return {"kind":"rheaCaseChoice","message":("You followed her trace. " if ReceiverTrace.stage(g)==3 else "")+rhea_definition.decisionPrompt,"music_cue":"rival_theme"}
func resolve_rhea_case(choice:String)->Dictionary:
	if g.battle!=null or g.map!=rhea_definition.map or not nearby(rhea_definition.contact) or not g.rheaCase.offered or not g.rheaCase.found or g.rheaCase.choice!=null or not rhea_definition.responses.has(choice):return {}
	g.rheaCase.choice=choice
	var lines=rhea_definition.responses[choice].duplicate()
	if ReceiverTrace.stage(g)==3:lines.append("Ward taught me to find a voice without making it speak again. You and your partner just did that. I wish she could have seen it.")
	var result=witness_pages("AGENT RHEA","rhea",lines)
	for page in result.pages:page.sceneAction="rhea_field";page.pose="talk"
	result.music_cue="rival_theme";return result
func resolve_rhea_midpoint(choice:String)->Dictionary:
	if g.battle!=null or g.map!=midpoint_definition.map or not point_available(midpoint_definition.point) or not nearby(midpoint_definition.point) or g.midpointChoice!=null or not midpoint_definition.choices.has(choice):return {"ok":false}
	g.midpointChoice=choice
	var r=witness_pages("AGENT RHEA","rhea",midpoint_definition.choices[choice].reply);r.ok=true
	for p in r.pages:p.sceneAction="rhea_midpoint";p.pose="concern"
	r.music_cue="rival_theme";return r
func rhea_midpoint_interaction()->Dictionary:
	if g.midpointChoice!=null:
		var r=witness_pages("AGENT RHEA","rhea",[midpoint_definition.choices[g.midpointChoice].reply[-1]])
		r.pages[0].sceneAction="rhea_midpoint";return r
	var opening=midpoint_definition.opening.duplicate()
	if g.attachmentTrial=="filed":opening[0]="That letter came back to the desk. The rest of Inez’s things stayed put. I think this room is holding on to something she wasn’t ready to lose."
	if g.rheaMotivation!=null:opening[1]=str(rhea_personal_definition.choices[g.rheaMotivation].midpoint)
	if g.observations.has("key-staff-ledger"):opening[0]+=" Mara never marked them as checked out. She’s still waiting."
	if g.lastCall.reported:opening.append(LastCall.definition().rhea_midpoint[g.lastCall.outcome])
	var r=witness_pages("AGENT RHEA","rhea",opening);r.kind="rheaMidpoint"
	for p in r.pages:p.sceneAction="rhea_midpoint";p.pose="concern"
	r.music_cue="rival_theme";return r
func lab_intro_pending()->bool:return g.labIntro=="pending"
func complete_lab_intro()->bool:
	if not lab_intro_pending() or g.map!="lab":return false
	g.labIntro="seen";return true
func elevator_in_transit()->bool:return g.elevatorEvent.stage=="transit"
func inspect_elevator(id:String)->Dictionary:
	if not elevator_in_transit() or not elevator_definition.has(id):return {"ok":false}
	if not g.elevatorEvent.observations.has(id):g.elevatorEvent.observations.append(id)
	var result=elevator_definition[id].duplicate(true);result.ok=true;note(result.text);return result
func complete_elevator()->bool:
	if not elevator_in_transit():return false
	g.elevatorEvent.stage="arrived";note("Personnel & Training. The floor indicator has returned to an ordinary number.");return true
func attachment_status()->String:return str(g.attachmentTrial)
func place_attachment_card()->bool:
	if flag("resolved") or g.battle!=null or g.map!=attachment_definition.map or not nearby(attachment_definition.destination) or g.attachmentTrial!="unseen":return false
	if not g.observations.has(attachment_definition.object) or not g.observations.has(attachment_definition.destination):return false
	g.attachmentTrial="placed";note(attachment_definition.placed);return true
func attachment_interaction(id:String,r:Dictionary)->Dictionary:
	if flag("resolved") or g.map!=attachment_definition.map:return r
	if id==attachment_definition.destination and g.attachmentTrial=="unseen" and g.observations.has(attachment_definition.object):
		r.kind="attachmentTrial";r.message=attachment_definition.prompt
	elif id==attachment_definition.object and g.attachmentTrial=="placed":r.message=attachment_definition.empty
	elif id==attachment_definition.object and g.attachmentTrial=="returned":
		g.attachmentTrial="filed";r.message=attachment_definition.returned;r.pages=attachment_definition.pages.duplicate(true);note(r.message)
		var growth=award_field_growth(4)
		if not growth.is_empty():r.pages.append({"speaker":"PARTNER RECORD","role":"","text":growth});note(growth)
	return r
func recording_status()->String:return str(g.recordingTrial.stage)
func start_recording_trial(stimulus:String)->bool:
	if flag("resolved") or g.battle!=null or not flag("deployed") or g.map!=recording_definition.map or not nearby(recording_definition.screen) or recording_status()!="unseen":return false
	if not recording_definition.stimuli.has(stimulus) or not g.observations.has(recording_definition.tape) or not g.observations.has(recording_definition.screen):return false
	g.recordingTrial={"stage":"armed","stimulus":stimulus}
	note("Stimulus recorded. Inspect the unpowered screen for an independent reading.");return true
func open_antechamber(choice:String)->bool:
	var d=antechamber_definition
	if flag("resolved") or g.battle!=null or g.map!=d.map or g.party.is_empty() or not flag("deployed") or not nearby(d.bird) or g.antechamber!="unseen" or not g.observations.has(d.bird) or not g.observations.has(d.meal):return false
	if choice!="share":return false
	g.antechamber="open";note(d.open);return true
func antechamber_interaction(id:String,r:Dictionary)->Dictionary:
	var d=antechamber_definition
	if flag("resolved") or g.map!=d.map or not flag("deployed"):return r
	if id==d.bird and g.antechamber=="unseen" and g.observations.has(d.meal):
		r.kind="antechamberChoice";r.message=d.prompt
	return r
func enter_realm(id:String)->Dictionary:
	if id not in ["astral","dark"] or g.battle!=null or direct_exposure_active() or not flag("deployed") or g.party.is_empty():return {"ok":false}
	if causal_return():
		if id!="dark" or g.map!="lab" or not nearby("return-switch") or g.returnSpine.artifact!="ready" or not g.liminalChapter.astral_return:return {"ok":false}
	else:
		if g.map!="expedition" or not nearby("realm-"+id) or not Liminal.realm_allowed(g,id):return {"ok":false}
	var first_dark=id=="dark" and not g.visited.has("dark_street")
	g.flags["astralAccess" if id=="astral" else "darkAccess"]=true
	visit("astral_approach" if id=="astral" else "dark_street")
	g.x=16;g.y=20 if id=="astral" else 19;g.dir="up"
	if flag("darkFiled"):
		var lines=["The return tether holds. June is safely back at the Bureau. The old lights are still here; you can investigate what happened without looking for her."] if id=="astral" else ["The street is quiet. June is back at the Bureau. The train no longer calls her name."]
		var recap=realm_page("RECRUIT","",lines);recap.ok=true;return recap
	var r=liminal_scene("a.enter" if id=="astral" else "d.enter") if liminal_strict() else realm_page("JUNE","june",realm_story[id].arrival);r.pages[0].speaker="ARRIVAL";r.pages[0].role="";r.pages[0].erase("sceneAction");r.ok=true
	if causal_return() and first_dark:r.pages.append_array(humanity_pages("A007"))
	return r
func realm_page(speaker:String,role:String,lines:Array,expression:String="neutral")->Dictionary:
	var r=witness_pages(speaker,role,lines,expression)
	for p in r.pages:
		p.pose="talk"
		if role=="june":p.sceneAction="june_realm"
	return r
func realm_observe(id:String,key:String)->Dictionary:
	if not g.observations.has(id):g.observations.append(id)
	g.flags[key]=true
	return note(str(data.environmentStories[id].text))
func complete_astral(choice:String)->Dictionary:
	if (astral_expanded() and not AstralTopology.guardian_open(g)) or choice not in ["listen","return"] or g.battle!=null or g.map!="astral_vault" or not nearby("astral-heart") or not flag("astralCrown") or not flag("astralAccess") or flag("astralFiled"):return {"ok":false}
	if g.credits>99999960 or g.anchors.Dimensional>9998:return {"ok":false}
	g.flags.astralFiled=true;g.realmChoices.astral=choice;g.credits+=40;g.anchors.Dimensional+=2
	var growth=award_field_growth(8)
	if first_astral_rupture():g.returnSpine.artifact="recovered";return {"ok":true,"kind":"dialogue","pages":[{"speaker":"RECRUIT","role":"","text":"The folded ticket reads Platform Three, 11:17. Beside it, an old switch is warm to the touch."},{"speaker":"UNKNOWN VOICE","role":"","text":"<ORIGIN RETAINED / DESTINATION RETAINED. TAKE THE SWITCH.>"},{"speaker":"FIELD RECORD","role":"","asset":"return-switch","text":"Return Switch recovered. The doorway at the Heart is now stable. Touch the Heart again to cross home."},{"speaker":"PARTNER RECORD","role":"","text":growth if not growth.is_empty() else "The Heart is stable."}],"message":"Return Switch recovered","music_cue":"intelligence"}
	var r=realm_page("RECRUIT","",["The ticket still carries the station time, 11:17. June made it home, and now we have a record of where she was held."]) if flag("darkFiled") else liminal_scene("a.ticket") if liminal_strict() else realm_page("JUNE","june",realm_story.astral[choice]);r.ok=true;r.pages.append({"speaker":"FIELD RECORD","role":"","asset":"astral-transcript","text":"Astral expedition complete. +40 CR, two Dimensional Anchors. Return through the crossing to the expedition chamber."})
	if not growth.is_empty():r.pages.append({"speaker":"PARTNER RECORD","role":"","text":growth})
	r.music_cue="intelligence";return r
func dark_puzzle_details(kind:String)->Dictionary:
	if not dark_expanded() or g.battle!=null or direct_exposure_active():return {}
	match kind:
		"switch","lamp":
			var id="underpass-switch" if kind=="switch" else "underpass-lamp"
			if g.map!="dark_underpass" or not nearby(id) or not DarkTopology.observed(g,["underpass-june",id]):return {}
			if kind=="switch" and g.returnSpine.artifact!="ready":return {}
		"circuit":
			if g.map!="dark_signal_house" or not nearby("signal-patchboard") or not DarkTopology.observed(g,DarkTopology.CIRCUIT_READINGS+["signal-june"]):return {}
		"intervention":
			if g.map!="dark_platform" or not nearby("dark-speaker") or not DarkTopology.ready(g) or flag("darkFiled"):return {}
		_:return {}
	return DarkTopology.puzzle(g,kind)
func dark_puzzle_action(kind:String,choice:String)->Dictionary:
	var task=dark_puzzle_details(kind)
	if task.is_empty():return {"ok":false,"message":"The required physical observation is not available here."}
	var expected={"switch":"align","lamp":"aim","circuit":DarkTopology.CIRCUIT_STEPS[mini(1,g.darkTopology.circuit.size())],"intervention":DarkTopology.INTERVENTION_STEPS[mini(1,g.darkTopology.intervention.size())]}.get(kind,"")
	if choice!=expected:return {"ok":false,"message":"That choice contradicts the evidence. The walkway or circuit is unchanged."}
	match kind:
		"switch","lamp":
			g.darkTopology.light=kind
			var pages=[{"speaker":"JUNE","role":"june","text":"That's the first new thing I've seen in hours."},{"speaker":"RECRUIT","role":"","text":"The boards are holding. Cross slowly; let's check your mark at the far end."}]
			if kind=="switch":pages.push_front({"speaker":"FIELD RECORD","role":"","text":"The near and far railings meet. The Switch aligns the doorway relation; the station horn continues."})
			else:pages.push_front({"speaker":"FIELD RECORD","role":"","text":"The independent lamp illuminates the steel walkway. The narrow boards remain in view."})
			return {"ok":true,"complete":true,"kind":"dialogue","pages":pages,"message":"Actual walkway revealed.","bridge":true}
		"circuit":
			g.darkTopology.circuit.append(choice)
			if g.darkTopology.circuit.size()==1:
				return {"ok":true,"complete":false,"message":"Amber ANNOUNCE is isolated at the test relay. White EXIT remains lit. Observe that separate result."}
			return {"ok":true,"complete":true,"kind":"dialogue","pages":[{"speaker":"JUNE","role":"june","text":"It's still lit. The speaker's off, but the exit light is still lit."},{"speaker":"RECRUIT","role":"","text":"Then we don't have to listen to it. Come on. We've got a way out."}],"message":"Independent exit verified. Platform Three doorway is stable."}
		"intervention":
			g.darkTopology.intervention.append(choice)
			if g.darkTopology.intervention.size()==1:return {"ok":true,"complete":false,"message":"The horn has gone quiet. The white exit light is still powered. June is watching the door."}
			var r=resolve_dark("silence")
			if not r.get("ok",false):g.darkTopology.intervention.pop_back();return {"ok":false,"message":"The final relation was not committed."}
			r.complete=true;return r
	return {"ok":false}
func dark_field_interaction(id:String)->Dictionary:
	if not dark_expanded() or not DarkTopology.MAPS.has(g.map):return {}
	# A temporary roaming specimen is not a canonical chapter observation.
	# Admit only authored Underpass and Signal House records before mutation.
	if not id in DarkTopology.UNDER_READINGS+DarkTopology.CIRCUIT_READINGS+["signal-june","signal-patchboard","signal-dispatch-record"]:return {}
	if not g.observations.has(id):g.observations.append(id)
	match id:
		"underpass-june":return realm_page("JUNE","june",["I remember those steps. I came down them twice, and both times I ended up back at the telephone. But this time there's a way across.","See that work lamp? It has a battery. We don't need the station to turn it on. Or try your switch against the railing."])
		"underpass-switch","underpass-lamp":
			if g.darkTopology.light!=null:return note("The walkway holds. Follow it to the far side.")
			if not g.observations.has("underpass-june"):return note("Ask June beside the service stairs first. She knows what happens here.")
			return {"kind":"darkPuzzle","task":"switch" if id=="underpass-switch" else "lamp"}
		"underpass-chalk":
			return realm_page("JUNE","june",["That's my handwriting. I only made this one a minute ago. We haven't been sent back!","There's a claims office upstairs. My bag might be there. I know it sounds stupid, but I want it back."])
		"signal-june":return realm_page("JUNE","june",["Every time that voice says the train is leaving, I feel like I have to move. Even when I don't want to. Look at those two lights. They're not connected.","If we stop the voice, can we still leave? Please make sure before we go back out there."])
		"signal-speaker-circuit":return note("The amber ANNOUNCE relay feeds the horn. Its cable does not lead to the exit lamp.")
		"signal-exit-circuit":return note("The white EXIT breaker has a separate battery. No connection to the horn's amber relay.")
		"signal-patchboard":
			if DarkTopology.verified(g):return note("The EXIT indicator remains independently powered.")
			return {"kind":"darkPuzzle","task":"circuit"} if not dark_puzzle_details("circuit").is_empty() else note("Inspect both separately marked feeds first.")
		"signal-dispatch-record":return note("11:17. June's name reappears, but no departure is acknowledged.")
	return {}
func resolve_dark(choice:String)->Dictionary:
	if choice not in ["silence","confront"] or g.battle!=null or g.map!="dark_platform" or not nearby("dark-speaker") or not flag("darkAccess") or not flag("darkStationCleared") or flag("darkFiled"):return {"ok":false}
	if dark_expanded() and (not DarkTopology.ready(g) or (choice=="silence" and g.darkTopology.intervention!=DarkTopology.INTERVENTION_STEPS)):return {"ok":false}
	if choice=="confront":
		if not begin_battle("AWE-039","dark_guardian","Broadcast Interference",true):return {"ok":false}
		if dark_expanded():g.darkTopology.intervention=[]
		var r=realm_page("JUNE","june",["There. It's curled around the loudspeaker. I hate that sound. Please don't let it get between us and the door. When it announces a false departure, Observe where it really comes from."])
		r.kind="battle";r.ok=true;return r
	if not flag("darkSignal") or g.credits>99999965:return {"ok":false}
	g.flags.darkFiled=true;g.realmChoices.dark="silence";g.credits+=35
	var r=realm_page("JUNE","june",["The silence is strange. It feels like the first real minute I've had here.","The exit light is still on. I want to leave, not wait for another announcement."] if dark_expanded() else realm_story.dark.silence,"relieved")
	var growth=award_field_growth(15)
	r.pages.append({"speaker":"FIELD RECORD","role":"","asset":"realm-signal","text":"The Dark Place expedition is complete. +35 CR. "+growth});r.ok=true;return r
func return_from_heart()->Dictionary:
	if not first_astral_rupture() or g.battle!=null or g.map!="astral_vault" or not nearby("astral-heart") or not flag("astralFiled") or g.returnSpine.artifact!="recovered":return {"ok":false}
	g.returnSpine.returned=true;visit("lab");g.x=12;g.y=7;g.dir="right";recover()
	return {"ok":true,"kind":"dialogue","pages":[{"speaker":"RHEA","role":"rhea","expression":"relieved","text":"Oh, thank God. Don't do that to me again. Please."},{"speaker":"VALE","role":"vale","vitalityBeat":"realization","text":"You came back into the LAB? Not the expedition chamber! That's an entirely different exit. And the switch came with you. Put it on the tray—slowly. I need you clear of it."}]+humanity_pages("A005"),"message":"Returned to Compatibility Lab","music_cue":"return"}
# VESTIGIA S09 is part of the native Astral return acknowledgement.
# No separate quest flag, disclosure of future lore, or gate on the rescue.
func vestigia_return_pages()->Array:
	return [
		{"speaker":"VALE","role":"vale","expression":"concern","vitalityBeat":"realization","music_cue":"vestigia_crisis","illustration":"meridian-vale-mercer","text":"Look at the test window! That’s the station. And the lab, in the same frame. Oh, we haven't even wired the switch in! Wait. Hands off the bench."},
		{"speaker":"FIELD RECORD","role":"","text":"The same doorway gives two incompatible destinations. The independent measurements both remain valid.","crisis_sequence":"independent","music_cue":"vestigia_crisis"},
		{"speaker":"ADRIAN MERCER","role":"officer","expression":"focused","manifestationBeat":"command","illustration":"meridian-vale-mercer","text":"Back from the bench. Vale, cut the feed. Nobody goes near that doorway."},
		{"speaker":"VALE","role":"vale","expression":"focused","vitalityBeat":"speculation","text":"Power's off. Both images persist. Two independent instruments, neither reporting a fault. I want a third control so badly. First get everyone clear."},
		{"speaker":"ADRIAN MERCER","role":"officer","expression":"focused","text":"Meridian Applied Systems is calling. Independent threshold research, not part of this office. They've been after the Switch. We can hear their readings; nobody gets to operate it."},
		{"speaker":"VALE","role":"vale","expression":"focused","vitalityBeat":"speculation","text":"If their doorway changed before our bench came on, we can rule out this particular test as the trigger. Put her through, please."},
		{"speaker":"ANIKA RAO / MERIDIAN COMMS","role":"rao","vitalityBeat":"conviction","expression":"focused","music_cue":"vestigia_meridian","illustration":"meridian-rao","text":"Anika Rao, Meridian. Your office rejected our proposal to compare the Switch with our threshold equipment. Before you do that again, look at what our camera caught."},
		{"speaker":"ANIKA RAO / MERIDIAN COMMS","role":"rao","vitalityBeat":"discomfort","expression":"concern","meridian_trace":true,"text":"Our instruments aren't connected to your array. A service doorway changed with a technician halfway through. I signed the stop order. He's back, but we still can't locate the far side of that door."},
		{"speaker":"ADRIAN MERCER","role":"officer","expression":"skeptical","manifestationBeat":"protective_concern","text":"Send the instrument data. I'll send ours. June's record and the recruit's stay private. We're still trying to get somebody home."},
		{"speaker":"ANIKA RAO / MERIDIAN COMMS","role":"rao","vitalityBeat":"skepticism","expression":"focused","text":"Agreed on the names. Send me a copy with the independent timestamp your system can’t revise. And after the rescue, the Switch: I want access to it for a separate trial."},
		{"speaker":"ANIKA RAO / MERIDIAN COMMS","role":"rao","vitalityBeat":"conviction","expression":"skeptical","text":"I'm taking calls from families whose doors never opened the right way again. I can tell them we have a laboratory, staff, instruments. Some are patients we cannot help. I cannot tell their families why only your institution is allowed to try bringing someone back."},
		{"speaker":"VALE","role":"vale","expression":"focused","vitalityBeat":"delight","text":"Independent apparatus, matching effect! We could change the receiver, leave the door alone, then do the reverse; that would tell us where the fault actually sits. No crossing required!"},
		{"speaker":"VALE","role":"vale","expression":"focused","vitalityBeat":"command","text":"But June is at the station now. First we verify her return from this end. Nobody crosses on a hypothesis."},
		{"speaker":"ANIKA RAO / MERIDIAN COMMS","role":"rao","vitalityBeat":"disagreement","expression":"skeptical","text":"And after June? You shut down the trial and put the Switch in containment? A repeatable passage is what those families need. I want the next experiment on the calendar."},
		{"speaker":"ADRIAN MERCER","role":"officer","expression":"focused","text":"June isn't your proof of concept. You have our technical reading. The switch stays here while we're bringing her home."},
		{"speaker":"ANIKA RAO / MERIDIAN COMMS","role":"rao","vitalityBeat":"conviction","expression":"focused","text":"Put my objection to exclusive custody on the record. I'll submit a joint-trial proposal. If you refuse, Meridian will build its own threshold. I intend to offer those families more than condolences."},
		{"speaker":"RHEA","role":"rhea","expression":"concern","manifestationBeat":"worried","text":"Platform Three. We know where to start. Vale, please. While we've got her line."}
	]
func return_switch_action(action:String)->Dictionary:
	if not causal_return() or not g.returnSpine.returned or not g.liminalChapter.astral_return or g.battle!=null or direct_exposure_active() or g.map!="lab" or not nearby("return-switch"):return {"ok":false}
	match action:
		"test":
			if g.returnSpine.artifact!="recovered":return {"ok":false}
			g.returnSpine.artifact="examined";return {"ok":true,"kind":"dialogue","pages":[{"speaker":"VALE","role":"vale","asset":"return-switch","manifestation":"switch-examine","leitmotif_cue":"rv_hypothesis","vitalityBeat":"delight","text":"The lamp is off! But the doorway in the reflection moved. Oh, that's wonderful—it isn't controlling the lamp at all. It's changing which place the doorway relates to."},{"speaker":"RHEA","role":"rhea","illustration":"meridian-return-switch","text":"The switch doesn't turn on the light. It changes where the doorway opens."}],"message":"The switch changes the doorway, not the lamp."}
		"socket":
			if g.returnSpine.artifact!="examined":return {"ok":false}
			g.returnSpine.artifact="socketed";return {"ok":true,"kind":"dialogue","pages":[{"speaker":"VALE","role":"vale","manifestation":"switch-socket","vitalityBeat":"speculation","text":"Platform Three, 11:17. Enter that address. Keep the Switch in the socket; that's our fixed lab end. We're testing where it leads, not opening it yet."}],"message":"The switch is anchored in the examination socket."}
		"prepare":
			if g.returnSpine.artifact!="bound":return {"ok":false}
			g.returnSpine.artifact="ready";return {"ok":true,"kind":"dialogue","pages":[{"speaker":"VALE","role":"vale","manifestation":"switch-ready","vitalityBeat":"command","text":"Both ends verified separately. Brilliant. Now listen carefully: the exit light runs independently of the station. Follow the light. Whatever the speaker says, follow the light."},{"speaker":"RHEA","role":"rhea","text":"Check your supplies and your partners. I'll be on this side of the line when you're ready. Both of you, come back."}]+humanity_pages("A006"),"message":"Independent return tether verified."}
	return {"ok":false}
func leave_dark_with_june()->Dictionary:
	if not causal_return() or not g.returnSpine.ruptured or g.returnSpine.dark_exit or not flag("darkFiled") or g.battle!=null or g.map!="dark_platform" or not nearby("dark-exit-note"):return {"ok":false}
	g.returnSpine.dark_exit=true;visit("operations");g.x=11;g.y=6;g.dir="up"
	if not valid_cell(position(),map_data()):g.y=7
	return {"ok":true,"kind":"dialogue","pages":[{"speaker":"JUNE","role":"june","expression":"relieved","music_cue":"vestigia_june","text":"That's Operations. That's really... Rhea! Rhea, over here!"}],"message":"June chose the exit and returned to the Directorate.","music_cue":"return"}
func realm_interaction(id:String)->Dictionary:
	match id:
		"astral-fold-console":
			return note("The gold marks face one another; the passage holds.") if g.traversal.has("astral-fold") else {"kind":"liminalFold","message":"Two gold marks: point them toward each other. The suspended planes between them will meet."}
		"astral-witness-lens":
			if not g.traversal.has("astral-fold"):return note("Align the relation console first.")
			return note("The repeated trace remains distinct from June.") if g.liminalChapter.lens else liminal_scene("a.witness","liminalLens")
		"dark-loop-marker":
			if g.liminalChapter.loop==1:g.liminalChapter.loop=2
			return liminal_scene("d.loop_mark")
		"dark-side-alley":
			if g.liminalChapter.loop!=2:return note("Mark the shopfront first." if g.liminalChapter.loop<2 else "The side alley remains stable.")
			g.liminalChapter.loop=3;return liminal_scene("d.loop_exit")
		"dark-lost-bag":
			if liminal_strict() and not g.liminalChapter.lost:
				if dark_expanded() and not DarkTopology.crossed(g):return note("Cross the Underpass and inspect the far chalk mark first.")
				if g.liminalChapter.loop!=3:return note("Find the side alley before approaching the station.")
				return liminal_scene("d.lost","liminalLost")
			var corrected=note("The jacket is still inside. The strip of tape is gone. June took only what was hers.");corrected.artifact_visual="lost-property-bag";return corrected
		"dark-lost-june":
			return realm_page("JUNE","june",["I remember leaving my jacket in the locker. That isn't the bag I packed."] if not g.liminalChapter.lost else ["The things in here don’t tell us who I am now. Let's get back to the station."],"concern")
		"realm-guide":
			if causal_return():return realm_page("FIELD TECHNICIAN","",["These test arrays have been shut down since June disappeared. Go south to Field Operations. Vale is investigating what happened in the Compatibility Lab." if not flag("darkReunited") else "June is home. Vale is keeping the old arrays offline while the incident is reviewed. The exit is south."])
			if flag("darkFiled"):return realm_page("FIELD TECHNICIAN","",["June is safe. Vale has been helping her settle in. We can still investigate either realm without asking her to return."])
			if flag("astralFiled"):return liminal_scene("d.brief") if Liminal.realm_allowed(g,"dark") else note("Bring the 11:17 ticket to the return desk first.")
			return liminal_scene("a.brief") if liminal_strict() else realm_page("FIELD TECHNICIAN","",[str(realm_story.hub[0]),str(realm_story.hub[1]),str(realm_story.hub[2])])
		"realm-astral","realm-dark":
			var key="astral" if id=="realm-astral" else "dark"
			if causal_return():return note("The expedition apparatus is not a destination selector. Follow the current case and the Return Switch.")
			if not Liminal.realm_allowed(g,key):
				return realm_page("FIELD TECHNICIAN","",["Vale cannot open the return tether yet. Finish the Twelve Pines case and speak to Rhea in Operations." if key=="astral" or not g.liminalChapter.hook else "The station needs an address. Find June’s trace in the Astral Plane and bring the ticket back to this desk."])
			var briefing=str(realm_story[key].description)
			if flag("darkFiled"):briefing="June is safe. Return to the landing to inspect the remaining traces of her training test." if key=="astral" else "June is home. Visit the empty street and silent station to inspect the aftermath."
			elif key=="dark" and flag("astralFiled"):briefing="June's ticket says Platform Three, 11:17. Follow the ringing telephone to the ticket window and reach the station. Bring her home."
			return {"kind":"realmLaunch","realm":key,"message":briefing} if flag("deployed") else note("Speak with the case officer first.")
		"realm-june-return":
			if not flag("darkFiled"):return {}
			if flag("darkReunited"):return realm_page("JUNE","june",["I'm here. It’s good to hear the Bureau’s ventilation instead of that announcement."],"relieved")
			g.flags.darkReunited=true
			var reunion=realm_page("JUNE","june",realm_story.dark.reunion[str(g.realmChoices.dark)],"relieved")
			reunion.pages.append_array(liminal_pages("d.reunion"))
			return reunion
		"dark-june-platform":
			if dark_expanded() and not flag("darkFiled"):
				if not flag("darkSignal"):return note("Verify the independent light at the eastern signal panel first.")
				if not g.observations.has(id):g.observations.append(id)
				return realm_page("JUNE","june",["I don't want to catch the train. I want to go home.","We know the exit has its own power now. If we cut the announcement, or stop the thing making it, I'll choose the door myself."],"concern")
			return liminal_scene("d.platform") if liminal_strict() else realm_page("JUNE","june",realm_story.dark.platform_june,"concern")
		"realm-return-desk":
			if flag("darkFiled"):return realm_page("FIELD TECHNICIAN","",["June came through! Vale has been sitting with her. She's over by the return desk.", "Go talk to her. She asked me to thank you."])
			if flag("astralFiled"):
				if not g.liminalChapter.astral_return:return liminal_scene("a.report","liminalAstralReturn")
				return realm_page("FIELD TECHNICIAN","",["You brought back a ticket from the Astral Plane? Platform three, 11:17. The dark array has the station address. Go when you're ready."])
			return realm_page("FIELD TECHNICIAN","",["The return tether will bring you here. If your partner needs rest, the recovery case is in Field Operations."])
		"astral-guide":return realm_page("JUNE","june",realm_story.astral.guide,"concern")
		"astral-approach-west","astral-approach-east":
			var west=id.ends_with("west")
			var key="astralLampWest" if west else "astralLampEast"
			var already=flag(key)
			if not g.observations.has(id):g.observations.append(id)
			g.flags[key]=true
			if flag("astralLampWest") and flag("astralLampEast"):
				g.flags.astralLamps=true
				return note("Both beacons remain lit. Ask your partner to cross at the broken span." if already else "A second light reaches the opposite ledge. Both beacons are lit. Ask your partner to cross at the broken span.")
			return note(("The west beacon holds steady. Light the east beacon to establish the crossing." if west else "The east beacon holds steady. Light the west beacon to establish the crossing."))
		"astral-june":return liminal_scene("a.heart") if liminal_strict() else realm_page("JUNE","june",realm_story.astral.june)
		"astral-heart":
			if first_astral_rupture() and flag("astralFiled"):return {"kind":"returnHeartExit","message":"The recovered switch is warm. The doorway now shows the Compatibility Lab."}
			if first_astral_rupture():return {"kind":"astralHeart","message":"Beyond Phantaxis lies a small switch and a ticket stamped 11:17. Take the object and record the destination."}
			if flag("darkFiled"):
				if flag("astralFiled"):return realm_page("RECRUIT","",["The gate is open. June is safely back at the Bureau. The ticket is only a trace now."])
				return {"kind":"astralHeart","message":"June made it home. The ticket remains beside the gate: Platform Three, 11:17. Record the trace and return to the Bureau."}
			if flag("astralFiled"):return realm_page("JUNE","june",["The gate back is still open. The ticket says 11:17. See if you can find the station."])
			return {"kind":"astralHeart","message":"June’s retained outline reaches toward a ticket stamped 11:17. You can call to the echo or quietly record the destination. Neither action traps you here." if liminal_strict() else realm_story.astral.heart}
		"dark-phone":
			if flag("darkFiled"):return realm_page("RECRUIT","",["The receiver is silent. June is already on her way back. The tether is at the south end of the street."])
			realm_observe(id,"darkPhone");return liminal_scene("d.phone") if liminal_strict() else realm_page("JUNE / TELEPHONE","june",realm_story.dark.phone)
		"dark-ticket":
			if flag("darkFiled"):return realm_page("RECRUIT","",["The ticket is still stamped 11:17. The paper has dried, even in the rain."])
			realm_observe(id,"darkTicket");return liminal_scene("d.ticket") if liminal_strict() else realm_page("JUNE","june",realm_story.dark.ticket)
		"dark-june-street":return realm_page("JUNE","june",realm_story.dark.street_june,"concern")
		"dark-board":
			if flag("darkFiled"):return realm_page("RECRUIT","",["Every departure now reads CANCELLED. The last train is finally gone."])
			if liminal_strict() and not g.liminalChapter.lost:return note("Look at the lost property desk first.")
			realm_observe(id,"darkBoard");return liminal_scene("d.board") if liminal_strict() else realm_page("JUNE","june",realm_story.dark.board)
		"dark-june":
			if liminal_strict() and not g.liminalChapter.lost:return note("June is looking at the bag by Lost Property.")
			g.flags.darkJune=true;return liminal_scene("d.june") if liminal_strict() else realm_page("JUNE","june",realm_story.dark.june)
		"dark-signal":
			if flag("darkFiled"):return realm_page("RECRUIT","",["The signal is quiet. The exit light is still on."])
			if dark_expanded() and not DarkTopology.verified(g):return note("Test the independent feeds in the Signal House first.")
			realm_observe(id,"darkSignal")
			if dark_expanded():return note("The white exit indicator is powered independently. Ask June what she wants before confronting the loudspeaker.")
			return liminal_scene("d.circuit") if liminal_strict() else realm_page("JUNE","june",realm_story.dark.signal,"focused")
		"dark-speaker":
			if flag("darkFiled"):return realm_page("RECRUIT","",["The speaker is silent. The platform is empty. Follow the stairs south to the waiting room."])
			if dark_expanded() and not DarkTopology.ready(g):return note("Verify the real exit light and speak with June first.")
			return {"kind":"darkResolution","message":"June has chosen to leave. The two feeds are separate; you can stop the voice without cutting the exit light, or confront Broadcastor." if dark_expanded() else realm_story.dark.resolution,"can_silence":flag("darkSignal"),"prepared":dark_expanded()}
	return {}
func room_objective()->String:
	if g.map in ["operations","reception","orientation","lab"] and DeadAirChapter.gate(g) and g.deadAirChapter.phase=="closed" and g.ordinaryHours.phase in ["idle","closed"]:
		return DeadAirChapter.objective(g)
	if g.map in DeadAirChapter.MAPS or DeadAirChapter.active(g) or (DeadAirChapter.gate(g) and g.deadAirChapter.phase=="idle" and g.map=="operations"):return DeadAirChapter.objective(g)
	if g.map in AlderBasin.MAPS or AlderBasin.active(g) or (AlderBasin.gate(g) and g.ordinaryHours.phase=="closed" and g.alderBasin.phase=="idle"):return AlderBasin.objective(g)
	if g.map in ["operations","reception","orientation","lab"] and OrdinaryHours.gate(g):
		var next=OrdinaryHours.objective(g)
		if not next.is_empty():return next
	var astral_goals=AstralTopology.objectives(g)
	if not astral_goals.is_empty():return astral_goals.text
	var dark_goals=DarkTopology.objectives(g)
	if not dark_goals.is_empty():return dark_goals.text
	if causal_return():
		if g.map=="motel" and flag("resolved") and g.liminalChapter.mara and not g.liminalChapter.hook:
			if not flag("certification"):return "File the Twelve Pines case at Rhea’s radio beside Mara’s desk."
			if g.closingChoice==null:return "Use Rhea’s radio again to discuss the case with her."
			return "Use the radio once more. Vale has new information about June’s signal."
		if g.map in ["operations","road"] and flag("resolved") and not g.liminalChapter.hook:return "Return to Twelve Pines and file the case through Rhea’s radio."
		if g.map=="lab" and g.returnSpine.returned and not g.returnSpine.dark_exit:
			if not g.liminalChapter.astral_return:return "Speak to Vale at the Return Switch examination bench."
			return {"recovered":"Test the recovered switch and the independent lamp.","examined":"Place the switch in the socket and select the ticket address.","socketed":"Establish a safe relation with the Switch; bind it yourself.","bound":"Verify the independent exit-light circuit.","ready":"Prepare your party. Operate the Return Switch to enter the Dark Place."}.get(g.returnSpine.artifact,"Speak with Vale.")
		if g.map=="astral_vault" and first_astral_rupture():return "Cross the doorway at the Heart to return to the Directorate." if flag("astralFiled") else "Recover the Return Switch and ticket at the Heart."
		if g.map=="dark_platform" and flag("darkFiled") and not g.returnSpine.dark_exit:return "Approach the exit light. Let June choose to go home."
		if g.map=="dark_street" and flag("darkFiled") and not g.returnSpine.dark_exit:return "Return to the station and find June at the real exit."
		if g.map=="dark_station" and flag("darkFiled") and not g.returnSpine.dark_exit:return "Return to Platform Three and the real exit light."
		if g.map=="operations" and g.returnSpine.dark_exit:
			if not flag("darkReunited"):return "Speak with June beside Rhea."
			if not g.liminalChapter.debrief:return "Speak with Rhea for the joint debrief."
			if not g.returnSpine.future:return "The printer has produced another return entry. Read it at the case board."
			if EpisodeConclusion.ready(self):return "June is safe. Review the return record to continue the story, or take time to explore."
		if g.map=="operations" and g.returnSpine.returned and not g.returnSpine.dark_exit:return "Return west to the Compatibility Lab."
	if g.map==Interstice.MAP:return "Meet reserve specimens, exchange your party, or return through the anchor."
	if LastCall.is_map(str(g.map)):return LastCall.objective(g)
	if g.map=="relay" and g.lastCall.accepted and not g.lastCall.reported:return LastCall.objective(g)
	var local_focus=local_case_focus()
	if not local_focus.is_empty():return str(local_focus.text)
	if liminal_strict() and flag("resolved") and not g.liminalChapter.mara:
		match g.map:
			"thirteen":return "All three guests are safe. Speak to Mara in reception; personal requests are optional."
			"hall":return "Return west to Mara. You can revisit any guest's room if you promised to help."
			"motel":return "Tell Mara all three guests are safe. Respect their private testimony."
	var aftermath=Aftercare.objective(g,aftercare_definition)
	if not aftermath.is_empty():return aftermath
	if g.map=="expedition":
		if causal_return():return "The old test chamber is decommissioned. Leave south for Field Operations."
		if not Liminal.realm_allowed(g,"astral"):return "Finish the Twelve Pines report and speak to Rhea first."
		if flag("darkFiled"):return "June is safe. Return south to Field Operations." if flag("darkReunited") else "June is back. Speak with her by the return desk."
		if flag("astralFiled"):return "Report the 11:17 ticket to the expedition desk." if not Liminal.realm_allowed(g,"dark") else "11:17 • Platform Three. Enter the Dark Place (east array)."
		return "Find June. Speak to the technician; start at the west array."
	if g.map=="astral_approach":return "Walk north across the bridge." if flag("astralApproach") else "Ask your partner to bridge the gap." if flag("astralLamps") else "Light both beacons ("+str(int(flag("astralLampWest"))+int(flag("astralLampEast")))+"/2)."
	if g.map=="astral":
		if flag("astralFiled"):return "Continue to the Heart; use the recovered switch to return to the lab." if causal_return() and not g.returnSpine.returned else "The Heart is recorded." if causal_return() else "2/2 plinths. Return south to Bureau Expeditions."
		if liminal_strict():
			if not g.traversal.has("astral-fold"):return "Align the gold marks at the relation console on the west platform."
			if not g.liminalChapter.lens:return "Cross the Fold and inspect the observation lens."
			if flag("astralWest") and flag("astralEast") and g.liminalChapter.guardian==null:return "Two locks open. Approach Phantaxis at the Heart gate."
		if flag("astralCrown"):return "2/2 plinths. North gate open; record the ticket." if flag("darkFiled") else "2/2 plinths. North gate open; find June at the heart."
		return "Light the west and east plinths ("+str(int(flag("astralWest"))+int(flag("astralEast")))+"/2)."
	if g.map=="astral_vault":return "Return south through the crossing." if flag("astralFiled") else "Record the ticket at the heart." if flag("darkFiled") else "Speak with June. Approach the heart."
	if g.map=="dark_street" and liminal_strict() and flag("darkPhone") and flag("darkTicket") and g.liminalChapter.loop<3:
		return ["Walk to the lit station entrance.","Mark the west shopfront; the street returned you to the phone.","Take the side alley at the western end."][int(g.liminalChapter.loop)]
	if g.map=="dark_lost_property":return "Return to the street. The station entrance is stable." if g.liminalChapter.lost else "Inspect June’s bag tag and verify the inventory with her."
	if g.map=="dark_street" and liminal_strict() and g.liminalChapter.loop==3 and not g.liminalChapter.lost:return "Enter Lost Property at the west end of the side alley."
	if g.map=="dark_station" and liminal_strict() and not g.liminalChapter.lost:return "Return to Last Street; visit Lost Property first."
	if g.map=="dark_street":
		if flag("darkFiled"):return "June is safe. Return south through the tether."
		if flag("darkStreetCleared"):return "The station entrance is north."
		if not flag("darkPhone"):return "Find the ringing telephone."
		if not flag("darkTicket"):return "Find the ticket window; record the departure time."
		return "Find the station entrance."
	if g.map=="dark_station":return "Return south to Last Street." if flag("darkFiled") else "Platform three is north." if flag("darkStationCleared") else "Read the departures board and talk to June."
	if g.map=="dark_platform":return "Return south when ready." if flag("darkFiled") else "Find the signal switch and the loudspeaker."

	if g.map=="lab":
		if g.party.is_empty():return "Meet a partner at one of the three chambers."
		if not flag("training"):return "Speak to Vale at the middle station for training."
		if not flag("rival"):return "Recover at the left station if needed; Rhea’s evaluation is on the right." if g.party[0].hp<g.party[0].maxHp else "Meet Rhea at the right station for evaluation."
		if g.rheaMotivation==null and not flag("deployed"):return "Talk to Rhea, or go east to Field Operations."
		return "Field Operations is east."
	if g.map=="operations":
		if flag("resolved"):
			if not flag("certification"):return "Return to Mara first." if liminal_strict() and not g.liminalChapter.mara else "File your report at Certification."
			if g.closingChoice==null or not g.liminalChapter.hook:return "Speak with Rhea about the report and the signal."
			if flag("darkReunited") and not g.liminalChapter.debrief:return "Speak with Rhea for the joint debrief."
			if liminal_strict() and not flag("darkReunited"):return "Go north to Bureau Expeditions. Follow the surviving signal."
			return "The case is filed. Continue investigating."
		if not flag("deployed"):return "Speak to the case officer for field clearance."
		if flag("darkFiled"):return "East: Twelve Pines. June is safe." if flag("darkReunited") else "East: Twelve Pines. North: meet June at Expeditions."
		return "East: Twelve Pines. Vale is preparing June’s return route." if liminal_strict() and not g.liminalChapter.hook else "Choose an investigation — east: Twelve Pines; north: June."
	if g.map=="road":
		if flag("resolved"):return "Return east to Mara and tell her the guests are safe." if liminal_strict() and not g.liminalChapter.mara else "Return west to Field Operations for certification."
		if g.rheaCase.offered and g.rheaCase.found and g.rheaCase.choice==null:return "Return the form to Rhea, or travel east to Twelve Pines."
		if not g.visited.has("motel"):return "Twelve Pines is east. Rhea waits by the recovery wagon."
		return "Twelve Pines is east. The marked forest and survey trails are optional."
	if g.map=="clearing" and flag("deadAirAccepted") and not flag("deadAirComplete"):
		if not g.observations.has("deadair-radio"):return "Optional · Dead Air: inspect the disconnected radio beside Lena."
		if not g.observations.has("deadair-log"):return "Optional · Dead Air: compare the shift log east of the clearing."
		if quest_status("deadAir")=="ready":return "Optional · Dead Air: return to Lena with what you've learned."
		return "Optional · Dead Air: observe the site and study or disrupt Staticub to document the interference."
	if g.map=="motel":
		if flag("resolved") and liminal_strict() and g.liminalChapter.mara:return "Leave west for the road and Field Operations. You can return for personal requests."
		if flag("resolved") and liminal_strict() and not g.liminalChapter.mara:return "Speak with Mara. Tell her all three guests are safe."
		if not g.evidence.has("clerk"):return "Speak with Mara at the reception desk."
		if not g.evidence.has("register"):return "Inspect the room register beside the desk."
		return "Enter the guest corridor. Rooms 04, 08 and 12 hold independent traces."
	if g.map=="hall":
		if not g.evidence.has("broadcast"):return "Investigate the radio recording."
		if flag("roomAccess"):return "Room XIII is east. Rooms 04, 08 and 12 are optional." if case_findings().any(func(f):return not f.filed) else "Three findings filed. Room XIII is at the eastern end."
		return "Inspect the room-number discrepancy and return to Mara if needed."
	if g.map=="thirteen" and not flag("spoke"):return "Speak to Noor before approaching the carrier."
	if g.map=="thirteen" and not flag("boss"):
		if liminal_strict() and not liminal_witnesses().values().all(func(v):return v):return "Ask Inez and Cal about both topics; then approach the carrier."
		return "Approach Benediction. Stop the carrier, not the room."
	if g.map=="thirteen" and flag("boss") and not flag("resolved"):return "The carrier is quiet. Choose a resolution at the Room Anchor."
	if g.map=="guest04":
		match attachment_status():
			"placed":return "Leave Room 04. Return to compare the arrangement."
			"returned":return "Inspect the restored postcard."
			"filed":return "Selective restoration documented. Return to the corridor."
		return "Carry Inez's postcard to the suitcase to test the room (optional)."
	if g.map==recording_definition.map:
		match recording_status():
			"armed":return "Read the disconnected screen."
			"observed":return "Return to Cal's tape to compare the voice."
			"filed":return "Cal's retained message documented."
		if g.observations.has(recording_definition.tape):return "Inspect the unpowered television."
	if g.map==antechamber_definition.map:
		if g.antechamber=="open":return "Enter the revealed alcove and read the table for three."
		if g.antechamber=="filed":return "The guests intended to leave together. Finding documented."
		if g.observations.has(antechamber_definition.meal):return "Compare the paper bird with the three places."
	return str(map_data().objective)
func recording_interaction(id:String,r:Dictionary)->Dictionary:
	if flag("resolved") or g.map!=recording_definition.map or not flag("deployed"):return r
	var d=recording_definition
	if id==d.screen:
		if recording_status()=="unseen" and g.observations.has(d.tape):
			r.kind="recordingTrial";r.message=d.prompt
		elif recording_status()=="armed":
			g.recordingTrial.stage="observed"
			r.message=d.stimuli[g.recordingTrial.stimulus].reply
			r.pages=[{"speaker":"UNPOWERED RECEIVER","role":"","asset":"motel-television","text":r.message}]+d.pages.duplicate(true)
			note(r.message)
		elif recording_status() in ["observed","filed"]:
			r.message=d.stimuli[g.recordingTrial.stimulus].reply
	elif id==d.tape and recording_status()=="observed":
		g.recordingTrial.stage="filed";r.pages=d.filed.duplicate(true);r.message="Independent tape comparison establishes a retained intention.";note(r.message)
		var growth=award_field_growth(4)
		if not growth.is_empty():r.pages.append({"speaker":"PARTNER RECORD","role":"","text":growth});note(growth)
	return r
func field_phenomenon_details(id:String)->Dictionary:
	if direct_exposure_active() or g.battle!=null or not flag("deployed") or conscious_field_partner()<0 or not nearby(id):return {}
	var points=field_points().filter(func(p):return p.id==id and p.kind=="wild")
	if points.is_empty() or not field_phenomena.has(points[0].entity):return {}
	var entity=str(points[0].entity);var d=field_phenomena[entity].duplicate(true);var key=str(g.map)+":"+id
	d.entity=entity;d.id=id;d.key=key;d.name=data.entities[entity].name;d.partner_index=conscious_field_partner();d.preparation=d.prep;d.recorded=g.fieldReadings.has(key);d.used=g.fieldReadings.get(key,{}).get("used",false)
	if points[0].get("habitat",false):
		d.habitat=true;d.recorded=g.ecology.regions[g.map].spawn.read;d.used=false
		d.regional_new=not g.ecology.regions[g.map].observed.has(entity)
	if d.get("regional_readings",{}).has(g.map):
		d.reading=str(d.regional_readings[g.map]);d.regional=true
		d.hint=str(d.regional_tactics_hint)
	if DirectExposure.SITES.has(key):
		if g.directExposure.resolved.has(key):return {}
		if DirectExposure.optional_site(key):
			d.direct_ritual=d.recorded
			d.hint="Your reading supports a direct ritual. Compare independent evidence yourself, or enter ordinary partner combat."
		else:d.hint="This is direct exposure, not partner combat. Read the object’s evidence, establish independent relational facts, protect yourself from the announced hazard, and seal only when the relationship is supported."
	return d
func read_field_phenomenon(id:String)->Dictionary:
	var d=field_phenomenon_details(id)
	if d.is_empty() or d.recorded:return {}
	if d.get("habitat",false):
		var observed=Ecology.read(g.ecology,g.map)
		if not observed.ok:return {}
		g.ecology=observed.state
		if observed.first:
			learn(d.entity,1);g.research[d.entity].proof.field_observation=true
		var award=award_field_growth(2,int(d.partner_index)) if observed.first else ""
		var reading=note(d.reading+(" "+award if not award.is_empty() else "")+(" Already documented in this habitat." if not observed.first else ""));reading.ok=true;reading.profile=d
		return reading
	g.fieldReadings[d.key]={"entity":d.entity,"partner":str(g.party[int(d.partner_index)].id),"used":false}
	learn(d.entity,1)
	g.research[d.entity].proof.field_observation=true
	var growth=award_field_growth(2,int(d.partner_index))
	var result=note(d.reading+(" "+growth if not growth.is_empty() else ""));result.ok=true;result.profile=d
	return result
func prepare_field_encounter(id:String):
	var key=str(g.map)+":"+id
	if g.battle==null or g.battle.kind!="wild" or not g.fieldReadings.has(key):return
	var r=g.fieldReadings[key]
	if r.used or r.entity!=g.battle.enemy.id:return
	r.used=true
	var d=field_phenomena[r.entity]
	match str(d.prep):
		"scan":g.battle.scanned=true
		"observe":g.battle.observed=true
		"guard":g.battle.guard=true;g.battle.status.guard=1
		_:pass
	note("Field reading carried into the encounter. "+str(d.hint))
func valid_field_readings(c:Dictionary)->bool:
	if not c.fieldReadings is Dictionary or not c.get("research") is Dictionary:return false
	for key in c.fieldReadings:
		if not key is String or key.count(":")!=1:return false
		var parts=key.split(":")
		if not c.flags.get("deployed",false) or not c.visited.has(parts[0]) or not data.maps.has(parts[0]):return false
		var points=data.maps[parts[0]].points.filter(func(p):return p.id==parts[1] and p.kind=="wild")
		var r=c.fieldReadings[key]
		if points.size()!=1 or not r is Dictionary or r.size()!=3 or r.get("entity")!=points[0].entity or not field_phenomena.has(r.entity) or not r.get("used") is bool or not data.entities.has(r.get("partner")):return false
		var evidence_record=c.research.get(r.entity,{})
		var bound_record=c.research.get(r.partner,{})
		if not evidence_record is Dictionary or not bound_record is Dictionary or not evidence_record.get("proof",{}) is Dictionary:return false
		if not evidence_record.get("seen",false) or not evidence_record.get("proof",{}).get("field_observation",false) or not bound_record.get("bound",false):return false
	return true
func aftercare_status(id:String)->int:
	return Aftercare.stage(g,id) if aftercare_definition.has(id) else 0
func aftercare_tasks()->Array:
	return Aftercare.active(g,aftercare_definition)
func aftercare_action_label(id:String)->String:
	if not flag("resolved"):return ""
	for who in Aftercare.ORDER:
		var d=aftercare_definition[who]
		if d.point==id and g.map==d.room and aftercare_status(who)==1:return "REWIND" if who=="cal" else "TAKE"
	return ""
func aftercare_interaction(id:String)->Dictionary:
	if not flag("resolved") or not flag("spoke"):return {}
	for who in Aftercare.ORDER:
		var d=aftercare_definition[who];var n=aftercare_status(who)
		if id==d.point and g.map==d.room:
			if n==0:
				# An original observation remains readable after the crisis,
				# but an owner has not requested any physical change yet.
				if not g.observations.has(id):g.observations.append(id)
				return note(str(data.environmentStories[id].text)+" "+d.unasked)
			if n==1:
				g.observations.append(Aftercare.key(who,"action"))
				var r=note(d.action);r.observation={"id":Aftercare.key(who,"action"),"title":d.label,"asset":d.asset,"first":true};return r
			return note("The cassette is closed and silent." if who=="cal" else "The item is no longer here. "+(d.return_objective if n==2 else "It has been returned."))
		if id==d.recipient and g.map==d.recipient_map and n==2:
			g.observations.append(Aftercare.key(who,"close"))
			var handover=witness_pages("MARA" if who=="noor" else d.speaker,"mara" if who=="noor" else d.role,d.return)
			# A separate, explicitly consented message may also be pending.
			# Deliver both during this conversation, without changing either
			# permission or paying the one-time witness award twice.
			if who=="noor" and g.witnessCase.choice!=null and not g.witnessCase.reported:
				var report=mara_witness_dialogue()
				if not report.get("pages",[]).is_empty():
					handover.pages.append_array(report.pages)
				elif not str(report.get("message","")).is_empty():
					handover.pages.append({"speaker":"MARA","role":"mara","text":report.message})
				handover.message=report.get("message",handover.message)
			return handover
		if id==d.witness and g.map=="thirteen":
			# Preserve Noor's existing consent-led message procedure.
			if who=="noor" and witness_status().eligible and g.evidence.has("clerk") and g.witnessCase.choice==null:return {}
			if n==0:
				g.observations.append(Aftercare.key(who,"request"))
				var lines=d.request.duplicate()
				if who=="noor":
					var option=climax_definition.options.filter(func(o):return o.id==g.decision)
					if not option.is_empty():lines.push_front(option[0].witness)
				return witness_pages(d.speaker,d.role,lines)
			if n==1:return witness_pages(d.speaker,d.role,[d.awaiting])
			if n==2 and who=="noor":return witness_pages(d.speaker,d.role,["Mara will recognize it. You don't have to tell her where we are."])
			if n==3:return witness_pages(d.speaker,d.role,[d.done if who!="noor" else "She got it? I'm glad. I can fold another one before we leave."])
	if id=="clerk" and g.map=="motel" and aftercare_status("noor")==3 and g.witnessCase.choice==null:
		return witness_pages("MARA","mara",[aftercare_definition.noor.done])
	return {}
# Return-board copy is a read-only interpretation of the same case, never a
# second journal or authority. Witness names and private testimony stay off it.
func field_board_message()->String:
	var text="Three photographs of the same motel, taken on different dates. The board has buildings, not people. The case officer at the center desk has your assignment."
	if flag("deployed") and not flag("resolved"):
		text="Twelve Pines is the motel east along the county road. Start with Mara at the desk; find out whether anyone is in danger."
		if g.evidence.has("register"):text="The register puts the same guests in rooms on different dates. Their names matter more than the dates."
		if g.evidence.has("broadcast"):text+=" The broadcast repeats something someone cannot let go of. Compare it with the guests' belongings before deciding what to do."
	if flag("resolved"):
		text="You chose to "+("secure the unstable room" if g.decision=="secure" else "monitor the room while it settles" if g.decision=="monitor" else "protect the guests and the room")+". The rooms have changed; the people still get to decide what happens to their belongings."
		if flag("certification"):text="Your report is filed. "+text
		if Aftercare.ORDER.all(func(who):return aftercare_status(who)==3):text+=" Three small things were returned where their owners asked. None were taken for research."
	if flag("darkFiled"):text+=" June is back from the station. Her return belongs to a separate investigation."
	return text

func interact(id: String) -> Dictionary:
	if direct_exposure_active():return {}
	if elevator_in_transit() or lab_intro_pending():return {}
	if g.battle!=null or not point_available(id):return {}
	var p:Dictionary={}
	for candidate in field_points():
		if candidate.id==id:p=candidate;break
	if p.is_empty() or abs(int(p.x)-int(g.x))+abs(int(p.y)-int(g.y))>1:return {}
	if id==MERIDIAN_OVERSIGHT_POINT:return meridian_oversight_offer()
	if id in [SwitchbackRefuge.KIT_POINT,SwitchbackRefuge.PORCH_POINT]:return switchback_refuge_action(id)
	if id.begins_with("chapter2-"):return chapter2_offer(id)
	if id.begins_with("ordinary-"):return ordinary_hours_offer(id)
	if id.begins_with("alder-"):return alder_offer(id)
	if DirectorateStaff.is_staff(id):return DirectorateStaff.dialogue(self,personhood_definition,id)
	if id=="occupant" and g.map=="motel" and motel_noor_at_tea():
		var line="Mara made tea. I kept waiting for the cup to turn up back in Room Thirteen. It hasn't. I think I can sit here a while."
		var reply="You can go upstairs whenever you like. I'll leave the kettle on." if g.decision=="protect" else "The next check-in can wait until you've finished your tea. We'll ask before anyone comes up."
		return {"kind":"dialogue","pages":[{"speaker":"NOOR","role":"occupant","pose":"talk","text":line},{"speaker":"MARA","role":"mara","pose":"talk","expression":"relieved","text":reply}],"message":"Noor is downstairs with Mara. The refuge is still available."}

	if g.map in DirectorateContinuity.MAPS:
		var current=DirectorateContinuity.context(self,id)
		if not current.is_empty():return current
	if id.begins_with("research-packet-"):return recover_dossier_packet(id)
	if id.begins_with("vestigia-packet-"):return recover_vestigia_packet(id)
	if id.begins_with("vestigia-witness-"):return EpisodeConclusion.witness_interaction(self,id)
	if dark_expanded() and DarkTopology.MAPS.has(g.map):
		var result=dark_field_interaction(id)
		if not result.is_empty():return result
	if astral_expanded() and AstralTopology.MAPS.has(g.map):
		var kinds={"archive-correlator":"archive","gallery-alignment":"gallery","tribunal-choice":"tribunal"}
		if kinds.has(id):
			var kind=kinds[id];var task=astral_puzzle_details(kind)
			if task.is_empty():return note("This relation is already stable." if g.astralTopology.get(kind)!=null else "Inspect the independent marked readings first.")
			return {"kind":"astralPuzzle","task":kind}
		if id=="tribunal-guardian":
			if g.liminalChapter.guardian!=null:return note("The guardian has withdrawn; the Heart remains open.")
			return {"kind":"tribunalGuardianOffer","message":"The guardian is holding two angles at once. You may use the independent evidence to preserve the relation, or challenge its manifestation directly."}
		if id=="tribunal-voice":
			if not g.observations.has(id):g.observations.append(id)
			return {"kind":"dialogue","pages":[{"speaker":"THE UNCOUNTED","role":"","text":"One departure. One arrival. The excess record must be surrendered."},{"speaker":"VALE / COMMS","role":"vale","text":"It's asking you to destroy a record. Hold off a moment. Look at the origin and destination markers on the opposite terraces."}],"message":"Compare the origin and destination marks."}
		if id=="gallery-echo":
			if not g.observations.has(id):g.observations.append(id)
			return {"kind":"dialogue","pages":[{"speaker":"FIELD RECORD","role":"","crisis_sequence":"retained","music_cue":"vestigia_crisis","text":"A retained image of the same moment appears in incompatible positions."},{"speaker":"JUNE / RETAINED IMAGE","role":"june","text":"Can you hear—"},{"speaker":"JUNE / RETAINED IMAGE","role":"june","text":"Can you hear—"},{"speaker":"VALE / COMMS","role":"vale","text":"Wait. That was exactly the same moment. She hasn’t heard us. Try comparing both readings before you follow either one. The recording might tell us where she is."}],"message":"Actual image observed beyond the bridge."}
	if id=="return-radio":
		if not flag("certification"):return certify_case()
		if g.closingChoice==null:return {"kind":"closingChoice","pages":climax_definition.closing.duplicate(true),"message":"Rhea has the radio open.","music_cue":"rival_theme"}
		return {"kind":"liminalHook","message":"The signal returns.","pages":[{"speaker":"VALE / COMMS","role":"vale","text":"Hang on. The motel transmitter's disconnected, isn't it? The test array is receiving the same pulse. Keep the original recording; don't assume we know where the signal started."},{"speaker":"JUNE / COMMS","role":"june","text":"Is someone there? I can see the training room. I can't get to it."},{"speaker":"RHEA","role":"rhea","text":"That's June. Stay with me. Don't follow the voice."}]}
	if id=="return-switch":
		if not g.liminalChapter.astral_return:return {"kind":"liminalAstralReturn","pages":vestigia_return_pages(),"message":"Examine the artifact."}
		match g.returnSpine.artifact:
			"recovered":return {"kind":"returnSwitch","stage":"test","message":"The switch has two positions. Test it against an independent lamp."}
			"examined":return {"kind":"returnSwitch","stage":"socket","message":"The bulb did not light. The doorway changed. Select the address recorded on the ticket."}
			"socketed":return {"kind":"directExposureOffer","site":"lab:return-switch","message":DirectExposure.SITES["lab:return-switch"].intro}
			"bound":return {"kind":"returnSwitch","stage":"prepare","message":"The switch is attuned. Verify an independent return tether before going through."}
			"ready":return {"kind":"realmLaunch","realm":"dark","message":"The Return Switch opens a rain-lit doorway to Platform Three, 11:17. You can rest or change partners before crossing."}
	if id=="return-june":
		if flag("darkReunited"):return witness_pages("JUNE","june",["I’m here. For now, that’s enough."],"relieved")
		g.flags.darkReunited=true
		var reunion_pages=[
			{"speaker":"JUNE","role":"june","expression":"relieved","sceneAction":"return_june_approach","text":"I keep thinking the ventilation is going to say my name. It's just air, isn't it? Chairs upstairs. Somebody working."},
			{"speaker":"RHEA","role":"rhea","expression":"concern","sceneAction":"return_june_hold","text":"I washed your mug every morning. I kept thinking you'd come in and be cross that I'd put it away wrong. I couldn't think what else to do."},
			{"speaker":"JUNE","role":"june","expression":"relieved","pose":"talk","text":"You washed my mug? Rhea. You hate washing up. I missed lunch, didn't I?"},
			{"speaker":"RHEA","role":"rhea","expression":"concern","text":"I thought I'd never get to tell you how much I hate it again."},
			{"speaker":"JUNE","role":"june","expression":"concern","text":"I don't know what day it is. Could we just sit here? I don't want to go anywhere for a minute."},
			{"speaker":"RHEA","role":"rhea","expression":"relieved","sceneAction":"return_june_relief","text":"Yeah. Of course. You're not on the clock anymore. I've got nowhere else I need to be."},
			{"speaker":"ADRIAN MERCER","role":"officer","pose":"safety","sceneAction":"officer_safety","text":"Medical first, June, when you're ready. Reports can wait. Recruit, come back for the debrief once you've caught your breath."}
		]
		consequentia_insert(reunion_pages,reunion_pages.size()-1,"CQ-01")
		return {"kind":"dialogue","pages":reunion_pages,"message":"June is safe in the Directorate."}
	if id=="dark-exit-note" and causal_return() and flag("darkFiled") and not g.returnSpine.dark_exit:return {"kind":"returnDarkExit","message":"The real exit light remains on. June has stopped listening to the announcements. Walk home together."}
	if id=="story-caseboard" and causal_return() and g.liminalChapter.debrief and not g.returnSpine.future:
		g.returnSpine.future=true;return {"kind":"episodeConclusion","pages":EpisodeConclusion.pages(self),"message":"A future-dated return entry remains unresolved.","music_cue":"ending"}
	if g.map==Interstice.MAP:
		match id:
			"interstice-exchange":return {"kind":"intersticeExchange"}
			"interstice-return":return {"kind":"intersticeReturn"}
			"interstice-resonance":return note("The instruments hold a quiet interval. Your body remains at the anchored world position; your partners are not healed simply because you are here.")
		for zone in Interstice.ZONES:
			if id==Interstice.ZONES[zone].point:return {"kind":"intersticeHabitat","zone":zone}
		return {}
	if id in LastCall.POINTS:return last_call_interaction(id)
	if id=="rhea-thirteen":
		var lines=["Listen. It’s quiet. I’d almost forgotten what a quiet room sounds like."]
		if not flag("resolved"):lines.append("Let’s ask the guests before we decide what happens to the shelter. I’ll wait by the door.")
		else:
			lines.append({"protect":"Noor asked if she could bring the lamp down to the lobby tomorrow. It sounds small. It isn’t.","monitor":"They said yes to visits. That means we still have to ask next time.","secure":"They agreed to a safety review. They’re worried; I’ll make sure they know when they can come back."}.get(g.decision,"Give them a minute."))
			if flag("carrierSeparated"):lines.append("You found a way to stop it without destroying it. I wish Ward had been here to see that.")
			else:lines.append("We stopped the signal. Next time, I want to know what we’re protecting before we fight.")
		var reply=witness_pages("AGENT RHEA","rhea",lines)
		for page in reply.pages:page.sceneAction="rhea_refuge";page.pose="concern"
		return reply
	if id=="field-wagon":
		if g.party.is_empty():return note("The recovery wagon is stocked for field partners.")
		recover()
		return note("You rest beside the wagon while your partners drink and recover. Health, techniques and minimum field anchors replenished. The road is open to Twelve Pines.")
	if id==Reception.CONTACT:return reception_rhea()
	var aftercare=aftercare_interaction(id)
	if id=="clerk" and g.map=="motel" and flag("resolved") and liminal_strict() and not g.liminalChapter.mara:
		var report=liminal_scene("m.after.mara","liminalMaraReport")
		# FABULA F17/F18: the actual disposition has consequences. Generic
		# consent wording is false for a secure order; never speak for a guest.
		if g.decision in ["protect","monitor","secure"] and report.pages.size()>=4:
			var separation="We interrupted the part that was keeping them here. Their refuge remains." if flag("carrierSeparated") else "The manifestation withdrew. We still don't know if its source is gone."
			report.pages[1].text="All three. They're safe. "+separation
			match str(g.decision):
				"protect":
					report.pages[2].text="They can decide when to leave. I'll make sure the ordinary doors work, and if something changes I'll call you."
					report.pages.insert(3,{"speaker":"RHEA","role":"rhea","pose":"talk","sceneAction":"rhea_motel","text":"A safe refuge still needs an exit. We'll keep that in the report."})
				"monitor":
					report.pages[2].expression="concern";report.pages[2].pose="resolve";report.pages[2].sceneAction="mara_resolve"
					report.pages[2].text="Who checks on it? I don't want to find out by hearing the radio again."
					report.pages.insert(3,{"speaker":"RHEA","role":"rhea","pose":"concern","sceneAction":"rhea_motel","text":"We need someone assigned to the follow-up. I'll ask Operations. I won't say they've agreed until they do."})
				"secure":
					report.pages[2].expression="concern";report.pages[2].pose="resolve";report.pages[2].sceneAction="mara_resolve"
					report.pages[2].text="I understand the hazard. But I can't tell them it was their choice if it wasn't."
					report.pages.insert(3,{"speaker":"RHEA","role":"rhea","pose":"concern","sceneAction":"rhea_motel","text":"No. Record the restriction as ours, not theirs."})
		if g.decision in ["protect","monitor","secure"] and report.pages.size()>2:report.pages[2].disposition_visual=str(g.decision)
		if not aftercare.is_empty():report.pages.append_array(aftercare.get("pages",[]))
		elif g.witnessCase.choice!=null and not g.witnessCase.reported:
			var private_report=mara_witness_dialogue();report.pages.append_array(private_report.get("pages",[]))
		return report
	if not aftercare.is_empty():return aftercare
	if id in [rhea_definition.contact,rhea_definition.object]:return rhea_field_interaction(id)
	var realm=realm_interaction(id)
	if not realm.is_empty():return realm
	if id in ["inez","cal"]:
		if flag("resolved"):
			var aftermath={"secure":{"inez":"They say we'll be moved while the shelter is examined. I'm scared, but the letter comes with me.","cal":"I know there will be a report. Please don't let an old tape be the only thing it says about me."},"monitor":{"inez":"If we're being watched, please leave us a chance to decide when to go.","cal":"A schedule should not become another version of the room. I want to choose when the next conversation happens."},"protect":{"inez":"I'll ask Mara for a fresh envelope. I might not send it today, but it's mine to decide.","cal":"I put the tape away. I'd like to speak without it for a while."}}
			return witness_pages(witness_interviews[id].name.to_upper(),id,[str(aftermath.get(str(g.decision),aftermath.protect)[id])])
		return interview_details(id)
	for key in traversal_definitions:
		var t=traversal_details(key)
		if key!="staff-passage" and t.point==id:return note("The aligned passage remains stable.") if t.active else {"kind":"traversal","id":key,"message":t.description}
	if id in ["deadair-radio","deadair-log"] and not flag("deadAirAccepted"):return note("An old radio still crackles. Lena, the forestry technician beside the trail, might know why." if id=="deadair-radio" else "The shift log is marked with a name. Ask Lena before inspecting her records.")
	if data.environmentStories.has(id):
		var first=not g.observations.has(id)
		if first:g.observations.append(id)
		var o=data.environmentStories[id]
		if id=="deadair-radio" and flag("deadAirComplete"):
			return {"kind":"dialogue","message":"The disconnected radio is quiet. Lena no longer waits for a reply.","pages":[]}
		var r=note(field_board_message() if id=="story-caseboard" else o.text);r.observation={"id":id,"title":o.title,"asset":o.get("asset",""),"first":first}
		if id=="story-caseboard" and EpisodeConclusion.ready(self):r.episode_review=true
		if g.map=="reception" and not flag("orientation") and g.party.is_empty():
			if id==Reception.CLOCK and Reception.stage(g)=="unseen":
				r.kind="receptionClock";r.message="June’s punch cards bear the same signature, but one is dated tomorrow. The clock ticks without moving. Check the time mechanism or compare the dates with her mail."
			elif id==Reception.MAIL and Reception.stage(g)=="seeking":
				g.observations.append(Reception.COMPARE);r=note(Reception.RECORDS[Reception.COMPARE].text);r.observation={"id":Reception.COMPARE,"title":Reception.RECORDS[Reception.COMPARE].title,"asset":o.asset,"first":true}
		if g.map=="orientation" and not flag("orientation"):
			if id=="call" and g.orientationEvent.stage in ["breach","choice"]:
				g.orientationEvent.stage="choice";r.kind="orientationResponse";r.message="The voice is caught between the station and this room. Close the unstable doorway without crossing it. Count the people who are here, or trace where the voice is coming from."
			elif id==prologue_response_target():
				g.orientationEvent.stage="ready";r.message=interactive_prologue_definition.choices[g.orientationEvent.choice].found;note(r.message)
				var chosen=interactive_prologue_definition.choices[g.orientationEvent.choice]
				r.pages=[{"speaker":"RECRUIT","role":"recruit","text":str(chosen.recruit)},{"speaker":"AGENT RHEA","role":"rhea","pose":"concern","expression":"concern","sceneAction":"rhea_concern","text":str(chosen.reaction)}]
				r.music_cue="stability"
		r=antechamber_interaction(id,recording_interaction(id,attachment_interaction(id,r)))
		if id=="key-staff-hatch":return key_staff_inspection(r)
		if id=="key-staff-ledger" and first:
			var gained=award_field_growth(4);r.message=o.text+(" "+gained if not gained.is_empty() else "");note(r.message)
		if id==CORRELATION_TERMINAL:r.correlation=true;r.music_cue="revelation"
		for artifact_id in Artifacts.ITEMS:
			var info=artifact_details(artifact_id)
			if info.point==id and info.can_ritual:r.artifact=artifact_id
		return r
	match id:
		"guest12-memory":
			if position()!=Vector2i(14,3):return note("Step into the revealed alcove before recording the note.")
			if g.antechamber=="filed":return note("The table remains set for three. The guests intended to leave when they were ready.")
			g.antechamber="filed";note("The guests expected to leave together. The room's preservation outlasted their original intention.")
			var growth=award_field_growth(4)
			if not growth.is_empty():note(growth)
			return {"kind":"dialogue","pages":antechamber_definition.memoryPages.duplicate(true),"message":last_message}
		"rhea-closing":
			if g.closingChoice!=null:
				if not g.liminalChapter.hook:
					if flag("darkReunited"):
						return {"kind":"liminalHook","message":"Review the original trace.","pages":[{"speaker":"AGENT RHEA","role":"rhea","text":"We brought June back. I asked Vale to compare the records: the motel transmitter repeated a pulse the test array had received earlier."},{"speaker":"INSTRUCTOR VALE","role":"vale","text":"The same pulse, before either incident. I can't explain that yet. I want to sit with the recordings a little longer. For now, we have June back; that's what matters."}]}
					return liminal_scene("m.hook","liminalHook")
				if flag("darkReunited") and not g.liminalChapter.debrief:return liminal_scene("d.epilogue","liminalDebrief")
				return witness_pages("AGENT RHEA","rhea",["June is home. Let's let that matter." if flag("darkReunited") else "Head north to the expedition chamber. Vale is waiting."])
			var pages=climax_definition.closing.duplicate(true)
			if g.rheaMotivation!=null:pages.append({"speaker":"AGENT RHEA","role":"rhea","pose":"concern","sceneAction":"rhea_closing","text":rhea_personal_definition.choices[g.rheaMotivation].closing})
			if g.observations.has("key-staff-ledger"):pages.append({"speaker":"AGENT RHEA","role":"rhea","pose":"talk","sceneAction":"rhea_closing","text":"The blank lines in Mara’s ledger weren't missing data. They were room for a decision. I put that in my report."})
			return {"kind":"closingChoice","pages":pages,"message":"Rhea waits beside the case officer.","music_cue":"rival_theme"}
		"rhea-midpoint":return rhea_midpoint_interaction()
		"astral-entry":
			if not flag("deployed"):return note("The note is filed in Field Operations.")
			return note("The Astral test platform is back at the Bureau's expedition chamber. This archive only contains the record of June's disappearance.")
		"astral-west","astral-east":
			if not flag("astralAccess"):return note("The gate is not connected to the Bureau.")
			if liminal_strict() and not g.liminalChapter.lens:return note("Align the Fold and inspect the lens first.")
			var key="astralWest" if id=="astral-west" else "astralEast"
			g.flags[key]=true
			var r=note(realm_story.astral.cross_west if id=="astral-west" else realm_story.astral.cross_east)
			if id=="astral-west":r.music_cue="unobservable"
			return r
		"astral-terminus":
			if liminal_strict() and g.liminalChapter.guardian==null:
				if not g.liminalChapter.lens or not flag("astralWest") or not flag("astralEast"):return note("Inspect the lens and activate both plinths.")
				if not begin_battle("AWE-110","astral_guardian","Astral Interference",true):return note("Recover your partner before approaching the manifestation.")
				return liminal_scene("a.guard","battle")
			if not flag("astralCrown"):return note("Two locks are still on the gate. Visit both plinths.")
			return note(realm_story.astral.gate)
		"register":
			if flag("register"):return dialogue(id)
			return {"kind":"registration","message":"Complete your personnel record."}
		"briefing":
			if not flag("register"):return note("Registration is required. Return to reception.")
			if not flag("orientation"):return orientation_incident()
			var d=orientation_details()
			if d.choice!=null:return witness_pages("INSTRUCTOR VALE","vale",[d.choices[d.choice].response[-1]])
			if d.can_file:return {"kind":"orientationDebrief","message":d.prompt}
			return witness_pages("INSTRUCTOR VALE","vale",[d.waiting])
		"training":
			if g.party.is_empty():return note("Select a compatibility partner first.")
			if flag("training"):
				var lesson=witness_pages("INSTRUCTOR VALE","vale",["You noticed what changed, adjusted, and stopped when it was safe. That matters much more to me than how hard you can hit.", "Rhea is waiting at the evaluation station. Open your partner profile to see what it can do, then try a real match. If something feels wrong, tell me."]);lesson.pages[0].leitmotif_cue="rv_hypothesis";lesson.pages[0].vitalityBeat="delight";return lesson
			var assignment=TrainerCircuit.assignment(g,data)
			if assignment.is_empty():return note("Select a compatibility partner first.")
			g.starterPartner=assignment.player;g.rivalPartner=assignment.rhea;g.valePartner=assignment.vale
			if not begin_battle(g.valePartner,"training","Harmonic Chamber",true):return note("Recover your partner before practicing.")
			g.battle.calibration_step=0
			var lesson=witness_pages("INSTRUCTOR VALE","vale",["Oh! You’re already listening to each other. Look, this is "+data.entities[g.valePartner].name+". I had a whole plan for choosing a partner, and then it looked right at me and I completely forgot the plan.","Now, I have a very small, entirely testable hypothesis. What if you can understand a partner’s response without having to hurt it? We’ll try it together. My partner and I will demonstrate.","Observe first. Then Reconcile. Guard if we send a response your way. You can finish the calibration without dealing any damage. Ready?"])
			lesson.pages[0].vitalityBeat="delight";lesson.pages[0].leitmotif_cue="rv_hypothesis";lesson.pages[1].vitalityBeat="speculation";lesson.pages[2].expression="focused"
			lesson.kind="battle";lesson.music_cue="rv_hypothesis";return lesson
		"rival":
			if not flag("training"):return note("RHEA: Training first.")
			if flag("rival"):
				if flag("certification") and not flag("rivalRematch"):
					var personal=" You gave me back a name I thought I had lost." if g.rheaCase.choice!=null else ""
					return {"kind":"rivalRematch","message":"RHEA: You came back. I heard what happened at Twelve Pines."+personal+" I’d like another evaluation, this time with both my partners. You can decline; it won’t change your certification."}
				if flag("rivalRematch"):
					return witness_pages("AGENT RHEA","rhea",["When I asked whether you'd come back, I wasn't talking about the evaluation. I'm glad that you're still here."])
				if g.rheaMotivation==null:return rhea_personal_scene()
				var r=witness_pages("AGENT RHEA","rhea",["They keep score because it makes the uncertainty look smaller. We finished the exercise, but the real field has no judges.","Field Operations is through the east door. If the official explanation stops making sense, trust what you actually see."])
				r.music_cue="rival_theme";return r
			var assignment=TrainerCircuit.assignment(g,data)
			if assignment.is_empty():return note("No compatible evaluation partner is assigned.")
			g.starterPartner=assignment.player;g.rivalPartner=assignment.rhea;g.valePartner=assignment.vale
			prepare_evaluation_partner()
			begin_battle(g.rivalPartner,"rival","Standard Environment",true)
			var opening="I've been watching the compatibility tests. They measure how closely a thing responds to commands, not why it responds."
			if g.orientationEvent.stage=="resolved":opening=interactive_prologue_definition.choices[g.orientationEvent.choice].rival
			if g.observations.has(Reception.TOLD):opening="Remember the clock? Pressing harder would never have told us what was wrong. Try bringing that same curiosity into our match."
			var challenge="Vale says you finished her trial without forcing a knockout. Good. Let's see what your partner can do when I'm not holding still." if flag("trainingCalibrated") else "Let's try something different. Don't just tell your partner to win. Find out what it can do."
			var lesson=evaluation_guidance()
			var r=witness_pages("AGENT RHEA","rhea",[opening,"My "+data.entities[g.rivalPartner].name+" has been waiting for this. Vale took "+data.entities[g.valePartner].name+"; she’s barely stopped asking it questions.",challenge,"Read the intent strip. A 2× affinity hit is stronger; ½× is resisted. Techniques spend PP; Guard is always available.",lesson])
			r.pages[2].manifestationBeat="competitive";r.kind="battle";r.music_cue="rival_theme";return r
		"deploy":
			var first=not flag("deployed")
			g.flags.deployed=true;recover()
			if Interstice.cleared(g):g.vestibule.unlocked=true
			var r=dialogue(id)
			if first:
				r.pages=assignment_definition.pages.duplicate(true)
				r.pages[2].text="Talk to Mara first. Check the register and radio. If you spot something unfamiliar, let your partner study it before you approach. Find the people before you try to contain anything."
				if liminal_strict():
					r.pages[0].text="Three guests went missing at Twelve Pines last night. Vale's working on June's call. Until we have a safe way to reach her, we've got three other people to find."
					r.pages[-1].text="East road. Meet Rhea on the way. When the guests are safe, tell Mara. Then call me on Rhea's radio at reception. I'll let you know what Vale's found." if causal_return() else "First, take the east road to Twelve Pines. When you come back, we'll review what Vale found and prepare the expedition north."
					for page in r.pages:
						if page.get("role","")=="rhea":page.text="I'll meet you on the road. Mara's been on her own all night. We can help the people we can reach."
				if g.orientationDebrief!=null:r.pages.insert(3,{"speaker":"ADRIAN MERCER","role":"officer","text":orientation_definition.choices[g.orientationDebrief].dispatch})
				if causal_return():r.pages.append_array(humanity_pages("A002"))
				r.pages.push_front({"speaker":"ADRIAN MERCER","role":"officer","text":"You made it through Vale’s tests. Good. Rhea tells me you did all right. We have three more people to find."})
			elif g.orientationDebrief!=null:r.pages[1].text=orientation_definition.choices[g.orientationDebrief].dispatch+" Your field kit is replenished."
			for page in r.pages:
				if page.get("role","")=="officer" and not page.has("sceneAction"):
					page.sceneAction="officer_dispatch";page.pose="talk"
			return r
		"heal","annexRecovery":
			recover();var r=note("Recovery complete. Anchors replenished to field minimum.")
			r.music_cue="stability";return r
		"clerk":
			var known=g.evidence.has("clerk")
			evidence("clerk")
			if not known:
				var first_dialogue=liminal_scene("m.mara") if liminal_strict() else dialogue(id)
				if first_dialogue.get("pages") is Array:
					first_dialogue.pages.append({"speaker":"MARA","role":"mara","pose":"concern","text":"I called before I called you. They told me to submit an incident. None of those little boxes fit what I saw."})
				return first_dialogue
			return mara_witness_dialogue()
		"registerClue":
			evidence("register");return liminal_scene("m.register") if liminal_strict() else dialogue(id)
		"broadcastClue":
			var already_open=flag("roomAccess")
			evidence("broadcast");var r=dialogue(id)
			if flag("roomAccess"):
				r.theory="00-13";r.threshold_revealed=not already_open
				if not already_open and liminal_strict():r.kind="liminalRadio";r.pages=liminal_pages("m.radio")
			if artifact_details("phone").can_use:r.artifact_use="phone"
			return r
		"doorClue":
			var r=note("The doorway resolves into a genuine threshold." if flag("roomAccess") else "An unnumbered doorway flickers. Three evidence records are needed to stabilize it.")
			if flag("roomAccess"):r.theory="00-13"
			return r
		"occupant":
			if flag("resolved") and not (witness_status().eligible and g.evidence.has("clerk") and g.witnessCase.choice==null):
				var option=climax_definition.options.filter(func(o):return o.id==g.decision)
				if not option.is_empty():
					var aftermath=witness_pages("NOOR","occupant",[option[0].witness,"I thought if I could keep everything exactly where it was, nothing else would disappear. I think I stopped noticing what was still here."])
					for page in aftermath.pages:page.sceneAction="noor_concern";page.pose="concern"
					return aftermath
			var known=flag("spoke")
			g.flags.spoke=true
			if not known:
				var r=liminal_scene("m.enter") if liminal_strict() else dialogue(id)
				r.pages.append({"speaker":"NOOR","role":"occupant","pose":"talk","sceneAction":"noor_first","text":"Inez and Cal are here. Whenever you are ready, ask them what they want. I can speak about what happened to me, not for everyone else."})
				var theory=g.caseTheories.get("00-13",{}).get("conclusion","")
				if theory=="protective":r.pages[0].text="You think this room might be protecting us? Thank you for asking first. "+r.pages[0].text
				elif theory=="hostile":r.pages[0].text="You came looking for something dangerous. I understand. Please listen before you make that decision. "+r.pages[0].text
				elif theory=="uncertain":r.pages[0].text="I'm glad you came with questions instead of orders. "+r.pages[0].text
				return r
			if witness_status().eligible and g.evidence.has("clerk"):
				if g.witnessCase.choice!=null:
					return witness_pages("NOOR","occupant",["Mara has our thanks. You carried our words without taking away our choice."])
				g.witnessCase.offered=true
				return {"kind":"witnessChoice","message":"NOOR: You found our rooms. Inez and Cal are resting here. Mara helped all three of us, and she must be worried. We want her to know we’re safe. Please give her a private message or leave a note without our names. Which would you prefer?"}
			return dialogue(id)
		"benediction":
			if not flag("spoke"):return note("Speak to Noor first.")
			if liminal_strict() and not flag("boss"):
				var w=liminal_witnesses()
				if not w.inez or not w.cal:
					return witness_pages("AGENT RHEA","rhea",["Before we stop the signal, we need to know what the people actually want. Ask "+("Inez about her letter and her plans" if not w.inez else "Cal about his recording and a moment of silence")+(" and Cal about both topics." if not w.inez and not w.cal else ".")])
			if flag("boss"):return note("Their transmitter is quiet. BENEDICTION: If you protect the room, perhaps we misjudged you.")
			if causal_return() and carrier_field_ready():return {"kind":"carrierFieldOffer","message":"The three readings agree. You can isolate the repeating transmission without sending your partner into combat, or face the carrier directly."}
			return start_carrier_combat()
		"resolve":
			if not flag("boss"):return note("The interfering transmitter prevents stable contact.")
			if flag("resolved"):
				if g.decision=="protect":recover()
				return note("The sanctuary is stable. Tell Mara the guests are safe, then use Rhea’s radio beside her desk." if causal_return() and not g.liminalChapter.hook else "The sanctuary is stable. Your chosen protection remains in place.")
			return {"kind":"resolve","message":"The carrier is quiet. Choose how to preserve the guests’ safety and freedom to leave.","options":climax_definition.options.duplicate(true),"pages":liminal_pages("m.resolve") if liminal_strict() else []}
		"certify":
			if causal_return() and not g.liminalChapter.hook:return note("File this case through Rhea’s radio at Twelve Pines, when Mara knows the guests are safe.")
			return certify_case()
		"mile-zero":
			if flag("mileFiled"):return note("Mile Zero remains filed.")
			if not flag("mileAccepted"):g.flags.mileAccepted=true;return note("The survey log lists a road that never reached Mile One. The old receiver east still answers, a stone marker is across the river, and the forestry station kept a second map. Find all three, then compare them here.")
			if flag("mileReceiver") and flag("mileCulvert") and flag("mileSurvey"):
				g.flags.mileFiled=true;g.credits+=30;g.anchors.Isolation+=1;return note("All three records agree: the mile was erased from the map after someone had already walked it. The signal hasn’t made a new place; it remembers an old one. You file the discrepancy. +30 CR and one Isolation Anchor.")
			var pending=[]
			if not flag("mileReceiver"):pending.append("the old receiver east")
			if not flag("mileCulvert"):pending.append("the stone across the river")
			if not flag("mileSurvey"):pending.append("the forestry station's map")
			return note("The log still needs "+", ".join(pending)+". Return here once you've compared them.")
		"mile-receiver","mile-culvert","mile-survey":
			if not flag("mileAccepted"):
				return note({"mile-receiver":"A detached cable hangs beneath the receiver. Its meter jumps anyway. The survey log near the wagon might explain where the signal comes from.","mile-culvert":"The stone's original engraving reads MILE 00. The log near the wagon might explain why it was left here.","mile-survey":"A weathered survey case contains a second map. The log near the wagon will tell you what to compare."}[id])
			var key={"mile-receiver":"mileReceiver","mile-culvert":"mileCulvert","mile-survey":"mileSurvey"}[id]
			g.flags[key]=true;var r=note({"mile-receiver":"The receiver is disconnected. Its paper strip repeats the coordinates of Station 06, dated three days before the station was built. Somebody was transmitting from a place that did not yet exist.","mile-culvert":"You brush the moss from the stone. MILE 00 is carved below the newer number. The original road must have extended across this river before it vanished.","mile-survey":"Two maps lie folded together. On the older one, a road goes beyond the river. Someone crossed it out on the newer map, but the survey coordinates are identical."}[id])
			if id=="mile-receiver" and artifact_details("clock").can_use:r.artifact_use="clock"
			return r
	if id.begins_with("starter"):
		if not g.party.is_empty():return note("Your compatibility assignment is already established.")
		return {"kind":"starter","entity":p.entity,"message":data.entities[p.entity].concept}
	if p.kind=="wild" and id!="lastcall-carrier":
		var exposure_site=str(g.map)+":"+id
		if DirectExposure.SITES.has(exposure_site) and not DirectExposure.optional_site(exposure_site):
			if g.directExposure.resolved.has(exposure_site):return note(str(DirectExposure.SITES[exposure_site].get("resolved","The payphone is quiet. Your partner has left the repeating call behind.")))
			if not flag("deployed") or g.party.is_empty():return note("Complete deployment before approaching the receiver.")
			return {"kind":"directExposureOffer","site":exposure_site,"message":DirectExposure.SITES[exposure_site].intro}
		if g.party.is_empty():return note("You need a partner before entering containment.")
		var a=data.entities[p.entity].affinities
		var field="Astral Plane" if str(g.map).begins_with("astral") else "Encroaching Darkness" if str(g.map).begins_with("dark_") else "Threshold Intersection" if g.map=="thirteen" or a.has("Threshold") else "Broadcast Interference" if a.has("Memetic") else "Mycelial Network" if a.has("Mold") else "Encroaching Darkness" if a.has("Darkness") else "Standard Environment"
		if not begin_battle(p.entity,"wild",field,false,field_encounter_level(p)):return note("Recover your partner before approaching.")
		var site=str(g.map)+":"+id
		if not p.get("habitat",false):g.battle.field_origin=site
		if p.get("habitat",false):
			var spawn=g.ecology.regions[g.map].spawn
			g.battle.habitat_spawn=spawn.duplicate(true)
			var phenotype=str(g.map)+":habitat-"+str(p.entity)
			if Phenomena.SITES.get(phenotype,"")==p.entity:
				g.battle.field_site=phenotype;g.battle.field_rules=2
			if spawn.read:
				match str(field_phenomena[p.entity].prep):
					"scan":g.battle.scanned=true
					"observe":g.battle.observed=true
					"guard":g.battle.guard=true;g.battle.status.guard=1
			g.ecology=Ecology.consume(g.ecology,g.map,habitats[g.map])
			return {"kind":"battle"}
		if Phenomena.SITES.get(site,"")==p.entity:
			g.battle.field_site=site;g.battle.field_rules=2
		prepare_field_encounter(id);return {"kind":"battle"}
	if id.begins_with("quest-"):return quest_interaction(id.trim_prefix("quest-"))
	if id.begins_with("relay-"):return relay_interaction(id)
	if id.begins_with("annex"):return annex_interaction(id)
	return dialogue(id)
# Native side investigations: the verified browser core's exact case
# conditions, research proof and one-time reward authority.
func case_proof(id:String)->String:
	if not data.cases.has(id):return ""
	return data.cases[id].get("proof",{"audience":"suppress","unfinished":"observe","goodIntentions":"guard"}.get(id,""))
func case_proof_recorded(id:String,record:Dictionary)->bool:
	var proof=case_proof(id)
	if proof.is_empty():return true
	var evidence=record.get("proof",{})
	if not evidence is Dictionary:return false
	if evidence.get(proof,false):return true
	if not evidence.get("field_observation",false):return false
	var prep=str(field_phenomena.get(data.cases[id].entity,{}).get("prep",""))
	return (proof=="field" and prep=="scan") or (proof=="observe" and prep=="observe") or (proof=="guard" and prep=="guard")
func quest_status(id:String)->String:
	if not data.cases.has(id):return "unknown"
	if flag(id+"Complete"):return "complete"
	if not flag(id+"Accepted"):return "unassigned"
	var q=data.cases[id];var r=g.research.get(q.entity,{})
	var ready=bool(r.get("bound",false)) if q.get("bound",false) else int(r.get("level",0))>=int(q.get("level",0))
	if id=="deadAir":ready=ready and ["deadair-radio","deadair-log"].all(func(clue):return g.observations.has(clue)) and (r.get("proof",{}).get("field_observation",false) or r.get("proof",{}).get("suppress",false))
	var proof=case_proof(id)
	return "ready" if ready and case_proof_recorded(id,r) else "active"
const CASE_VOICE={
	"deadAir":["FORESTRY TECH","That radio has no battery. Every evening it calls my name using somebody else's voice.","The signal is recorded. I can finally stop writing down the names."],
	"tomorrow":["NIGHT MANAGER","Every time it rings, someone apologizes for a mistake they haven't made.","The calls can remain unanswered now. Thank you for listening."],
	"goodIntentions":["MISSING LOG","Night shift, Twelve Pines: One of the guests asked for an extra chair. There were already enough. She said it wasn’t for someone arriving; she was afraid there wouldn’t be anywhere left to go. By morning, the chair was gone. The empty place was still there.","Report accepted. The entity responded to protection rather than force."],
	"unfinished":["MAINTENANCE","I kept trying to repair the hinge. Then I noticed it was breathing.","I'll stop trying to force it closed."],
	"audience":["SERVICE TECH","Every channel shows the same empty chair. The applause makes it worse.","The audience is quiet. I think we can turn the television off."],
	"carrier":["RELAY TECH","I inherited a transmitter with no message and a duty to keep it running.","Eleven years of silence, and finally a record that explains it."],
	"waterline":["PUMP LOG","The colonies respond to footsteps above the water. I am no longer certain the pumps are broken.","Record the movement as behavior, not contamination."],
	"unwritten":["ARCHIVIST","Some doors are missing from the plans. This one has three contradictory destinations.","A geometry record is enough. We don't need to bring the door back."]
}
func quest_interaction(id:String)->Dictionary:
	if not data.cases.has(id):return note("Unknown field file.")
	var q=data.cases[id];var status=quest_status(id)
	if id=="deadAir":return dead_air_contact(status)
	if status=="complete":
		if id=="goodIntentions":
			return note("MISSING LOG: A place is to be kept open for anyone who needs it. Do not assign a room number to the absence. Case closed.")
		return note(q.name+" remains closed. Thank you, Agent.")
	if status=="ready":
		if g.credits>100000000-int(q.reward) or g.anchors[q.anchor]>9998:return note("Make room for the requisition before filing this case.")
		g.flags[id+"Complete"]=true;g.credits+=int(q.reward);g.anchors[q.anchor]+=2
		var voice=CASE_VOICE.get(id,["FIELD OFFICER","","Documentation accepted."])
		var closing=str(voice[2])
		if id=="goodIntentions" and g.directExposure.resolved.has("thirteen:wild125"):
			closing="Supplement: the creature approached of its own accord. No chair, guest or belonging was removed. Leave a place open, not for the entity, but for whoever might need it next."
		return note(str(voice[0])+": "+closing+" CASE CLOSED / +"+str(int(q.reward))+" CR / 2 "+q.anchor+" Anchors.")
	var accepted=flag(id+"Accepted")
	g.flags[id+"Accepted"]=true
	var recovery=str(quest_details(id).get("recovery",""))
	if not recovery.is_empty():return note(recovery)
	var voice=CASE_VOICE.get(id,["FIELD OFFICER","",""])
	return note(str(voice[0])+": "+(str(voice[1])+" " if not accepted else "")+q.brief)
# Dead Air is an optional human-scale incident. Existing quest flags own completion;
# observations establish physical evidence and the specific durable disposition.
func dead_air_contact(status:String)->Dictionary:
	if status=="complete":
		var line="I still miss him. But I can leave the radio here now."
		if g.observations.has("deadair-sealed"):line="I have the recording. Just one. If I want to hear him, I can decide when."
		return {"kind":"dialogue","pages":[{"speaker":"LENA","role":"lena","expression":"relieved","pose":"talk","text":line}],"message":"Dead Air remains closed."}
	if status=="unassigned":
		g.flags.deadAirAccepted=true
		return {"kind":"dialogue","pages":[{"speaker":"LENA","role":"lena","expression":"concern","pose":"talk","text":"Sorry. I thought you were somebody else. My brother and I worked this cut together."},{"speaker":"LENA","role":"lena","expression":"concern","pose":"talk","text":"He never came back from his last shift. Three nights ago this old radio started calling me. I took the batteries out. It won't stop."},{"speaker":"LENA","role":"lena","expression":"concern","pose":"talk","text":"Can you check the radio and his shift log? Something out in the trees seems to answer it. I don't want to hear a stranger pretending to be him."}],"message":"Dead Air accepted. Inspect the radio and shift log.","music_cue":"research"}
	if status=="ready":
		return {"kind":"deadAirChoice","music_cue":"revelation","message":"It's just the same four seconds, isn't it? Not him waiting for me. I don't know if I want to hear it again. Could you stop the loop? I can keep one private copy, or leave the recording behind."}
	if not g.observations.has("deadair-radio"):return note("LENA: The radio is behind me, by the north clearing. Its batteries are out.")
	if not g.observations.has("deadair-log"):return note("LENA: The shift log is farther east, on the old survey table.")
	return note("LENA: You've found both records. Observe Staticub in the clearing or on the road, or disrupt its repeating signal. Two research marks are enough; you don't have to bind it.")
func choose_dead_air(choice:String)->Dictionary:
	if g.map!="clearing" or g.battle!=null or not nearby("quest-deadAir") or quest_status("deadAir")!="ready" or choice not in ["grounded","sealed"]:return {}
	var q=data.cases.deadAir
	if g.credits>100000000-int(q.reward) or g.anchors[q.anchor]>9998:return note("Make room for the requisition before filing this case.")
	g.observations.append("deadair-"+choice);g.flags.deadAirComplete=true;g.credits+=int(q.reward);g.anchors[q.anchor]+=2
	var line="Thank you. I don't have to wait for him anymore." if choice=="grounded" else "One recording is enough. I'll listen when I choose to, not every time it wants me to."
	var reward="Dead Air closed. +"+str(int(q.reward))+" CR / 2 "+q.anchor+" anchors."
	note(reward)
	return {"kind":"dialogue","pages":[{"speaker":"LENA","role":"lena","expression":"relieved","pose":"talk","text":line},{"speaker":"LENA","role":"lena","expression":"relieved","pose":"talk","text":"I'm going to call my sister. I haven't spoken to her in weeks."}],"message":reward,"music_cue":"stability"}
const RELAY_IDS=["relay-tuner-a","relay-tuner-b","relay-tuner-c"]
func relay_assist()->String:
	if g.party.is_empty() or g.party[0].hp<=0:return ""
	var e=data.entities[g.party[0].id]
	return e.name if e.affinities.has("Memetic") or e.affinities.has("Patterned") else ""
func relay_status()->Dictionary:
	var a=g.relayArray;var phases=(data.relayInitial if a==null else a.phases).duplicate()
	var matched=0
	for i in range(3):
		if int(phases[i])==int(data.relayTarget[i]):matched+=1
	return {"state":"unread" if a==null else "complete" if a.claimed else "aligned" if a.solved else "active","phases":phases,"target":data.relayTarget,"matched":matched,"assist":relay_assist()}
func nearby(id:String)->bool:
	for p in field_points():
		if p.id==id:return abs(int(p.x)-int(g.x))+abs(int(p.y)-int(g.y))<=1
	return false
func phase_text()->String:
	var d=relay_status()
	return "%d · %d · %d / target %d · %d · %d"%[d.phases[0],d.phases[1],d.phases[2],d.target[0],d.target[1],d.target[2]]
func tune_relay(id:String,assist=false)->bool:
	var i=RELAY_IDS.find(id)
	if i<0 or g.map!="relay" or g.battle!=null or not nearby(id) or g.relayArray==null or g.relayArray.solved or (assist and relay_assist().is_empty()):return false
	var a=g.relayArray
	a.phases[i]=(int(a.phases[i])+1)%3
	if not assist:a.phases[(i+1)%3]=(int(a.phases[(i+1)%3])+1)%3
	a.solved=relay_status().matched==3
	note("All three phases agree. Return to the array console." if a.solved else "Signal "+phase_text()+".")
	return true
func relay_interaction(id:String)->Dictionary:
	if g.map!="relay":return {}
	if id=="relay-calibration":
		if g.relayArray==null:
			g.relayArray={"phases":data.relayInitial.duplicate(),"solved":false,"claimed":false}
			return note("ARRAY 06 / Restore the witness carrier. Target A 2, B 1, C 0. Each dial advances itself and the next clockwise. A healthy Memetic or Patterned field lead can isolate one dial.")
		if g.relayArray.claimed:return note("ARRAY 06 / Stable. Witness carrier logged.")
		if not g.relayArray.solved:return note("ARRAY 06 / "+phase_text()+". Turn the dials; each advances the next clockwise.")
		if g.credits>99999975 or g.anchors.Isolation>=10000:return note("Make room in the requisition inventory first.")
		g.relayArray.claimed=true;g.credits+=25;g.anchors.Isolation+=1
		return note("Witness carrier recovered without coercion. +25 CR, one Isolation Anchor.")
	if RELAY_IDS.has(id):
		if g.relayArray==null:return note("Phase tuner locked. Read the central array console first.")
		if g.relayArray.solved:return note("Phase locked. The array is stable.")
		return {"kind":"relayTune","id":id,"message":"PHASE "+str(RELAY_IDS.find(id)+1)+" / "+phase_text()+". Turn this and the next phase, or isolate with an eligible partner."}
	return {}
func annex_plate_index(pos:Vector2i)->int:
	for i in range(data.annexPlates.size()):
		var p=data.annexPlates[i]
		if pos==Vector2i(p.x,p.y):return i
	return -1
func step_annex_plate(pos:Vector2i):
	if g.map!="annex" or flag("annexSolved"):return
	var i=annex_plate_index(pos)
	if i<0:return
	if not flag("annexInscription"):note("The seal resonates faintly. Read the inscription first.");return
	if i==int(g.annexProgress):
		g.annexProgress+=1
		if int(g.annexProgress)==3:g.flags.annexSolved=true;note("All three seals agree. The central shutter retracts.")
		else:note(data.annexPlates[i].label+" aligned. "+str(int(g.annexProgress))+"/3 — proceed to "+data.annexPlates[int(g.annexProgress)].label+".")
	else:
		g.annexProgress=1 if i==0 else 0
		note("WITNESS aligned; sequence restarted." if i==0 else "The seals disagree. Sequence reset. Return to WITNESS.")
func annex_source()->String:
	if flag("annexAccess"):return "open"
	for p in g.party:
		if p.hp>0:
			var e=data.entities[p.id]
			if e.affinities.has("Astral") or e.affinities.has("Threshold"):return e.name
	var r=g.research.get("AWE-024",{})
	if flag("unwrittenComplete") or (int(r.get("level",0))>=2 and r.get("proof",{}).get("observe",false)):return "documented threshold signature"
	return ""
func annex_objective()->String:
	if flag("annexRecorded"):return "Unfiled Room closed. Return through the archive."
	if flag("annexSolved"):return "File or protect the witness record." if flag("annexWitness") else "Speak to the archive custodian."
	return "WITNESS → REMEMBER → RETURN ("+str(int(g.annexProgress))+"/3)" if flag("annexInscription") else "Read the inscription before activating the seals."
func annex_interaction(id:String)->Dictionary:
	match id:
		"annexScanner":
			var source=annex_source()
			if source.is_empty():return note("A latent threshold. A healthy Astral/Threshold partner or documented Portallax signature can stabilize it.")
			if flag("annexAccess"):return note("The unregistered threshold is stable. The open passage is east.")
			g.flags.annexAccess=true;return note(source+" recognizes a forgotten threshold. The eastern doorway resolves.")
		"annexInscription":
			g.flags.annexInscription=true;return note("Witness what is present. Remember what is missing. Return what was taken. Walk WITNESS → REMEMBER → RETURN.")
		"annexWitness":
			if not flag("annexSolved"):return note("A voice comes from behind the shutter.")
			g.flags.annexWitness=true
			if flag("annexRecorded"):return note("Thank you for preserving the witness’s choice.")
			return dialogue(id)
		"annexRecord":
			if not flag("annexSolved") or not flag("annexWitness"):return note("Speak to the custodian first.")
			if flag("annexRecorded"):return note("RECORD FILED" if g.annexChoice=="file" else "RECORD SEALED")
			return {"kind":"annexChoice","message":"The record contradicts the Directorate’s timeline. File anonymously or leave the statement sealed for the named witnesses."}
	return {}
func resolve_annex(choice:String)->bool:
	if not data.annexReward.has(choice) or g.battle!=null or g.map!="annex" or not nearby("annexRecord") or not flag("annexSolved") or not flag("annexWitness") or flag("annexRecorded"):return false
	var r=data.annexReward[choice]
	if g.credits>100000000-int(r.credits) or g.anchors[r.anchor]>9998:return false
	g.annexChoice=choice;g.flags.annexRecorded=true;g.credits+=int(r.credits);g.anchors[r.anchor]+=2
	note("Discrepancy filed; witness anonymous. +40 CR, two Dimensional Anchors." if choice=="file" else "Statement sealed for voluntary disclosure. +40 CR, two Material Anchors.")
	return true
# Optional evidence board: observations are the only source of evidence.
# The archive is the filing authority; incorrect hypotheses never mutate rewards.
func witness_status()->Dictionary:
	var found=0
	for id in WITNESS_RECORDS:
		if g.observations.has(id):found+=1
	return {"found":found,"eligible":found==3 or (flag("resolved") and Aftercare.ORDER.all(func(id):return aftercare_status(id)==3)),"offered":g.witnessCase.offered,"choice":g.witnessCase.choice,"reported":g.witnessCase.reported}
func witness_pages(speaker:String,role:String,lines:Array,expression:String="neutral")->Dictionary:
	var pages=[]
	for line in lines:pages.append({"speaker":speaker,"role":role,"text":line,"expression":expression})
	note(speaker+": "+str(lines[-1]))
	return {"kind":"dialogue","message":str(lines[-1]),"pages":pages}
func choose_witness(choice:String)->bool:
	if g.battle!=null or g.map!="thirteen" or not nearby("occupant") or not flag("roomAccess") or not flag("spoke") or not g.witnessCase.offered or g.witnessCase.choice!=null or not ["private","anonymous"].has(choice) or not witness_status().eligible:return false
	g.witnessCase.choice=choice
	note("NOOR: Tell Mara privately that all three of us are safe. No names on the radio." if choice=="private" else "NOOR: Please leave the note. No names, only the words 'all three are safe.'")
	return true
func mara_witness_dialogue()->Dictionary:
	var status=witness_status()
	if status.reported:
		return witness_pages("MARA","mara",["I left the radio unplugged. The guests can return whenever they want, or not at all.","Their rooms will stay as they left them until I hear otherwise. Thank you."],"relieved")
	if status.choice!=null:
		if g.credits>99999965 or int(g.anchors.Material)>=10000:return note("Make room for the field requisition before handing in the witness record.")
		g.witnessCase.reported=true;g.credits+=35;g.anchors.Material+=1
		if status.choice=="private":
			return witness_pages("MARA","mara",["All three? Thank goodness. I kept checking the parking lot. I won't ask where they are.","Inez's sister’s name, Cal's broken radio, Noor's little bird... I understand why none of them came back. I'll keep the front desk quiet.","You can file the case without names. Take these supplies. Please come back if they need anything. +35 CR / one Material Anchor."],"relieved")
		return witness_pages("MARA","mara",["A note. 'All three are safe.' That's all it says. That's enough.","I don't need the room number. I’ll put it under the desk where nobody can read it but me.","Take these supplies. And thank you for not making their story public. +35 CR / one Material Anchor."],"relieved")
	if status.eligible:
		return witness_pages("MARA","mara",["Inez, Cal and Noor. They all came down in the same minute, each carrying something different.","If you find them, ask what they want me to know. Please don't announce their names over the radio."],"focused")
	if flag("resolved"):
		return witness_pages("MARA","mara",["The radio stopped. I was so used to hearing it that the quiet startled me.","You don't have to tell me where the guests are, or what they said. Just knowing they have somewhere safe is enough.","I'll leave their cups here. When they're ready, they know where to find me. Thank you for coming back."],"relieved")
	return interview_details("clerk")
func interview_details(id:String)->Dictionary:
	if not witness_interviews.has(id) or not nearby(id) or not point_available(id) or g.battle!=null:return {}
	if id=="clerk" and not g.evidence.has("clerk"):return {}
	var d=witness_interviews[id].duplicate(true);d.kind="witnessInterview";d.id=id
	for key in d.topics:d.topics[key].recorded=g.observations.has("interview-"+id+"-"+str(key))
	return d
func commit_witness_interview(id:String,topic:String)->Dictionary:
	var d=interview_details(id)
	if d.is_empty() or not d.topics.has(topic):return {}
	var record="interview-"+id+"-"+topic
	if not g.observations.has(record):g.observations.append(record)
	var r=witness_pages(str(d.name).to_upper(),str(d.role),d.topics[topic].lines)
	for page in r.pages:
		page.pose="concern" if d.role!="mara" else "talk"
		page.sceneAction="mara_desk" if id=="clerk" else id+"_interview"
	r.interviewRecorded=record;return r
func valid_witness(c:Dictionary)->bool:
	var w=c.get("witnessCase")
	if not w is Dictionary or not w.get("offered") is bool or not w.get("reported") is bool or not w.has("choice"):return false
	if w.choice!=null and not ["private","anonymous"].has(w.choice):return false
	if w.choice!=null and not w.offered:return false
	if w.reported and w.choice==null:return false
	if w.offered:
		if not c.flags.get("spoke",false) or not c.flags.get("roomAccess",false) or not c.evidence.has("clerk"):return false
		if not (WITNESS_RECORDS.all(func(id):return c.observations.has(id)) or (c.flags.get("resolved",false) and Aftercare.ORDER.all(func(id):return Aftercare.stage(c,id)==3))):return false
	return true
func correlation_status()->Dictionary:
	var found=0
	for id in CORRELATION_SOURCES.values():
		if g.observations.has(id):found+=1
	return {"found":found,"links":g.fieldCorrelation.links.duplicate(),"filed":g.fieldCorrelation.filed,"started":g.observations.has(CORRELATION_TERMINAL)}
func can_correlate()->bool:
	return g.battle==null and g.map=="archive" and nearby(CORRELATION_TERMINAL) and g.observations.has(CORRELATION_TERMINAL) and not g.fieldCorrelation.filed
func link_correlation(claim:String,id:String)->bool:
	if not can_correlate() or not CORRELATION_SOURCES.has(claim) or not CORRELATION_SOURCES.values().has(id) or not g.observations.has(id):return false
	var links=g.fieldCorrelation.links
	for key in links.keys():
		if links[key]==id:links.erase(key)
	links[claim]=id
	return true
func clear_correlation()->bool:
	if not can_correlate():return false
	g.fieldCorrelation.links.clear()
	return true
func file_correlation()->bool:
	if not can_correlate():return false
	if g.fieldCorrelation.links!=CORRELATION_SOURCES:
		note("The records do not yet support all three findings. Reexamine the evidence.")
		return false
	if g.credits>99999970 or int(g.anchors.Isolation)>=10000:
		note("Make room in requisitions before filing.")
		return false
	g.fieldCorrelation.filed=true;g.credits+=30;g.anchors.Isolation+=1
	note("CASE 00-09 / ABSENCE IS NOT REMOVAL. Three independent traces corroborate an unresolved absence. No entity or person is presumed responsible. +30 CR / one Isolation Anchor.")
	return true
func valid_correlation(c:Dictionary)->bool:
	var a=c.get("fieldCorrelation")
	if not a is Dictionary or not a.get("links") is Dictionary or not a.get("filed") is bool:return false
	if (not a.links.is_empty() or a.filed) and not c.observations.has(CORRELATION_TERMINAL):return false
	var used=[]
	for key in a.links:
		var id=a.links[key]
		if not CORRELATION_SOURCES.has(key) or not CORRELATION_SOURCES.values().has(id) or not c.observations.has(id) or used.has(id):return false
		used.append(id)
	if a.filed and a.links!=CORRELATION_SOURCES:return false
	return true
func case_findings()->Array:
	var results=climax_definition.findings.duplicate(true)
	for f in results:
		f.filed=(attachment_status()=="filed" if f.id=="attachment" else recording_status()=="filed" if f.id=="recording" else g.antechamber=="filed")
	return results
func carrier_field_ready()->bool:
	return causal_return() and g.map=="thirteen" and nearby("benediction") and flag("spoke") and not flag("boss") and g.battle==null and not direct_exposure_active() and case_findings().filter(func(f):return f.filed).size()==3 and liminal_witnesses().values().all(func(v):return v)
func carrier_field_details()->Dictionary:
	if not carrier_field_ready():return {}
	var stage=g.returnSpine.carrier_steps.size()
	if stage>=3:return {}
	return {"stage":stage,"cue":["Inez’s postcard returned to the desk; her luggage remained behind. What belongs to Inez?","Cal’s television repeated an apology after the power was disconnected. What is intruding?","The three guests set a table together. What must remain when the carrier stops?"][stage],"choices":[[["letter","Her choice to read or put away the letter"],["remove","Remove every trace of her belongings"]],[["erase","Erase Cal’s actual testimony"],["recording","Separate the repeating recording from Cal"]],[["refuge","Preserve their refuge and freedom to leave"],["collapse","Collapse the whole room"]]][stage]}
func carrier_field_action(choice:String)->Dictionary:
	if not carrier_field_ready():return {"ok":false}
	var d=carrier_field_details()
	if d.is_empty():return {"ok":false}
	var expected=["letter","recording","refuge"][int(d.stage)]
	if choice!=expected:return {"ok":false,"message":["The first voice still repeats. Inez's postcard came back before she chose to send it.","Cal's recording still overlaps his real voice. The disconnected TV repeated his old words, not what he just said.","The carrier still repeats. The shared room protects the guests; their refuge isn't the source of the transmission."][int(d.stage)]}
	g.returnSpine.carrier_steps.append(choice)
	if g.returnSpine.carrier_steps.size()<3:
		note(["Inez takes the letter into her own hands. The first voice drops out of the repeated carrier.","Cal speaks once. His recording continues, but the two signals are now distinct."][d.stage]);return {"ok":true,"complete":false,"message":last_message}
	g.flags.carrierSeparated=true;g.flags.boss=true;g.credits+=10;learn("AWE-064",1)
	var growth=award_field_growth(12)
	note("The carrier falls silent. The refuge stays open. "+growth)
	return {"ok":true,"complete":true,"kind":"dialogue","pages":[{"speaker":"FIELD RECORD","role":"","text":"The radio falls silent. Every doorway remains open."},{"speaker":"NOOR","role":"occupant","pose":"talk","text":"It stopped. I can hear Cal breathing, not the recording."},{"speaker":"RHEA","role":"rhea","expression":"relieved","text":"We protected their room. Ask them what they want to do next."},{"speaker":"PARTNER RECORD","role":"","text":growth if not growth.is_empty() else "The carrier is quiet."}],"message":last_message,"music_cue":"stability"}
func start_carrier_combat()->Dictionary:
	if g.map!="thirteen" or not nearby("benediction") or not flag("spoke") or flag("boss") or g.battle!=null or direct_exposure_active():return {}
	if liminal_strict() and not liminal_witnesses().values().all(func(v):return v):return {}
	if not begin_battle("AWE-064","boss","Broadcast Interference",true):return note("Recover your partners before approaching the carrier.")
	g.returnSpine.carrier_steps=[]
	var r=dialogue("benediction");r.kind="battle";r.pages=liminal_pages("m.confront") if liminal_strict() else climax_definition.opening.duplicate(true)+r.pages
	if carrier_protocol().count==3:r.pages.append({"speaker":"AGENT RHEA","role":"rhea","sceneAction":"rhea_carrier","pose":"talk","text":"Your three experiments tell us which signal belongs to the room. Observe, Scan Field and Reconcile to separate it without attacking. If you choose combat, Scan Field breaks its ward or reconstruction and exposes a weak point."})
	if g.antechamber=="filed":r.pages.push_front({"speaker":"NOOR","role":"occupant","pose":"concern","sceneAction":"noor_concern","text":"You found the note? We meant to leave. I can hear our old promises playing back in the walls. Please make it possible for us to choose again."})
	if g.midpointChoice!=null:r.pages.push_front({"speaker":"FIELD TRANSCRIPT","role":"rhea","pose":"concern","text":midpoint_definition.choices[g.midpointChoice].boss})
	if g.observations.has("interview-inez-future") and g.observations.has("interview-cal-silence"):
		r.pages.push_front({"speaker":"AGENT RHEA","role":"rhea","pose":"concern","sceneAction":"rhea_carrier","text":"Cal needs a chance to speak, not an endless recording. Inez deserves the choice to hear him. We can do this without taking their home apart."})
	r.pages.push_front({"speaker":"AGENT RHEA","role":"rhea","pose":"concern","sceneAction":"rhea_arrives","text":"I heard the radio again from the corridor. I’m here. Nobody is coming in behind us." if g.midpointChoice!=null else "I caught up with you. The corridor is clear. I’m not leaving you to handle this alone."})
	return r
func carrier_protocol()->Dictionary:
	var n=case_findings().filter(func(f):return f.filed).size()
	var b=g.battle
	var ready=b!=null and b.kind=="boss" and int(b.phase)==2 and n==3 and b.observed and b.synced
	var isolate_ready=b!=null and b.kind=="boss" and int(b.phase)==1 and n==3 and b.observed and b.scanned and b.synced
	var reason="File the Room 04, 08 and 12 findings." if n<3 else "Observe and Reconcile against the carrier in phase two." if not ready else "All three room findings support separation. Your partner is ready to isolate the carrier."
	var isolate_hint="Three independent room findings required." if n<3 else "Observe the carrier, Scan Field to locate the signal, then Reconcile." if not isolate_ready else "Your partner can isolate the carrier without attacking it."
	return {"ready":ready,"count":n,"reason":reason,"isolate_ready":isolate_ready,"isolate_hint":isolate_hint}
func certify_case()->Dictionary:
	if direct_exposure_active() or g.battle!=null or (causal_return() and (g.map!="motel" or not nearby("return-radio"))) or (not causal_return() and (g.map!="operations" or not nearby("certify"))):return {}
	if not flag("resolved"):return note("Certification pending field resolution.")
	if liminal_strict() and not g.liminalChapter.mara and not flag("certification"):return note("You found the guests. Before filing the report, return to Mara at Twelve Pines and let her know they’re safe.")
	if flag("certification"):return note("CERTIFICATION 01 • JUNIOR FIELD AGENT. Your record remains on file.")
	g.completed=true;g.flags.certification=true
	var growth=award_field_growth(8)
	var options=climax_definition.options.filter(func(o):return o.id==g.decision)
	var decision_line=options[0].report if not options.is_empty() else "The initial report is on file."
	var initial_theory=g.caseTheories.get("00-13",{}).get("conclusion","")
	var opening="I was expecting a containment report. Sounds like that room was keeping those people safe. Good thing you took a closer look."
	match initial_theory:
		"protective":opening="You checked the threshold before going in, then listened to the guests. That's good fieldwork."
		"hostile":opening="You thought the room was hostile, then the witnesses changed your mind. Good. Better to change your mind than lose somebody."
		"uncertain":opening="You didn't guess when you didn't know. I appreciate that in a report."
	var pages=[opening]
	if g.attachmentTrial=="filed":pages.append("The postcard came back, the luggage didn't. Make sure Research gets that distinction.")
	if recording_status()=="filed":pages.append("Same apology with the power disconnected. Let's leave Cal to decide what he wants to say now.")
	if g.antechamber=="filed":pages.append("So they wanted somewhere to sit together. Not a cell. That matters.")
	if g.observations.has("key-staff-ledger"):pages.append("Mara kept their names in the register. Remind me to thank her.")
	pages.append(decision_line)
	if g.witnessCase.reported:pages.append("Mara knows they're safe. Your private witness statement stays sealed.")
	else:pages.append("Their names stay out of the public report. I'll see to it.")
	if g.observations.any(func(x):return str(x).begins_with("interview-inez-")) and g.observations.any(func(x):return str(x).begins_with("interview-cal-")):pages.append("Inez and Cal told you what they need. We'll stick to that.")
	pages.append("Three people found, carrier quiet, refuge stable. Nice work. I'm signing off your junior field certification.")
	pages.append("Vale's been comparing the signal with June's call. I'll put her on."+("Use the radio again when ready." if causal_return() else "Rhea is waiting by the desk. Go talk to her."))
	var r=witness_pages("MERCER / RADIO" if causal_return() else "ADRIAN MERCER","officer",pages)
	if not growth.is_empty():r.pages.append({"speaker":"PARTNER RECORD","role":"","text":growth})
	r.music_cue="ending";return r
func resolve_closing(choice:String)->Dictionary:
	if not flag("certification") or g.closingChoice!=null or not climax_definition.responses.has(choice):return {"ok":false}
	if causal_return():
		if g.map!="motel" or not nearby("return-radio"):return {"ok":false}
	elif g.map!="operations" or not nearby("rhea-closing"):return {"ok":false}
	g.closingChoice=choice
	var r=witness_pages("AGENT RHEA","rhea",[climax_definition.responses[choice].reply,"Next time, I'm getting there first.","Rhea pauses, briefly smiling. Then she places a copy of your report in her satchel."])
	for page in r.pages:page.sceneAction="rhea_closing";page.pose="talk"
	if causal_return():r.pages.append_array(humanity_pages("A004"))
	r.ok=true;r.music_cue="rival_theme";return r
func resolve(choice: String) -> bool:
	if not flag("boss") or flag("resolved") or g.battle!=null or not climax_definition.options.any(func(o):return o.id==choice):return false
	g.flags.resolved=true;g.decision=choice
	learn("AWE-129",5 if choice=="monitor" else 3,choice!="secure")
	if choice=="protect":g.flags.sanctuaryRecovery=true
	elif choice=="monitor":g.flags.monitoredSanctuary=true;g.anchors.Dimensional+=2
	else:g.flags.securedSanctuary=true
	var option=climax_definition.options.filter(func(o):return o.id==choice)[0]
	note(option.outcome)
	return true
func projection_available()->bool:
	return Interstice.available(g,data,traversal_definitions)
func project_to_interstice()->Dictionary:
	if not projection_available():return {"ok":false,"message":"Projection is unavailable during an encounter, active experiment or unsafe position."}
	var first=not g.vestibule.first_visit
	g.vestibule.unlocked=true
	g.vestibule.projection={"map":str(g.map),"x":int(g.x),"y":int(g.y),"dir":str(g.dir)}
	g.vestibule.first_visit=true;g.map=Interstice.MAP;g.x=Interstice.ARRIVAL.x;g.y=Interstice.ARRIVAL.y;g.dir="up"
	note("Physical relation anchored. Welcome to the Interstice." if first else "Physical relation anchored.")
	return {"ok":true,"first":first}
func return_from_interstice()->Dictionary:
	if g.map!=Interstice.MAP or g.vestibule.projection==null or not Interstice.valid(g,data,traversal_definitions):return {"ok":false,"message":"The physical anchor cannot be verified. Your record is preserved."}
	var a=g.vestibule.projection
	g.map=a.map;g.x=int(a.x);g.y=int(a.y);g.dir=a.dir;g.vestibule.projection=null
	note("Physical relation restored.")
	return {"ok":true}
func interstice_specimens(zone:String)->Array:
	if not Interstice.ZONES.has(zone):return []
	var rows=[]
	for u in g.reserve:
		if Interstice.zone(data,str(u.id))!=zone:continue
		var d=Interstice.experiment(data,u.id)
		rows.append({"specimen_id":u.specimen_id,"species":u.id,"name":data.entities[u.id].name,"bond":u.ics.bond,"discoveries":u.ics.discoveries.duplicate(),"profile":d.duplicate(true)})
	rows.sort_custom(func(a,b):return a.specimen_id<b.specimen_id)
	return rows
func interstice_reserve_index(sid:String)->int:
	for index in range(g.reserve.size()):
		if g.reserve[index].specimen_id==sid:return index
	return -1
func interstice_experiment(sid:String,record:String)->Dictionary:
	if g.map!=Interstice.MAP or g.vestibule.projection==null or g.battle!=null:return {"ok":false}
	var index=interstice_reserve_index(sid)
	if index<0:return {"ok":false}
	var u=g.reserve[index];var d=Interstice.experiment(data,u.id)
	if d.is_empty() or d.id!=record or not nearby(Interstice.ZONES[d.zone].point) or u.ics.discoveries.has(record):return {"ok":false}
	var proof="ics_"+record;var prior=bool(g.research.get(u.id,{}).get("proof",{}).get(proof,false))
	u.ics.discoveries.append(record);u.ics.bond=mini(100,int(u.ics.bond)+int(d.gain))
	learn(u.id,0 if prior else 1,true);g.research[u.id].proof[proof]=true
	var message=str(d.response)
	if u.hp>0:
		var growth=Progression.award(data,u,4);u.merge(growth.unit,true)
		message+=" "+str(data.entities[u.id].name)+" +4 observation XP."
		if growth.level_after>growth.level_before:message+=" Lv. "+str(growth.level_after)+"."
		if Progression.manifestation(data,u,g).ready:message+=" Evolution is ready in its profile."
	note(message)
	return {"ok":true,"message":message,"bond":u.ics.bond,"species_research":not prior}

func direct_exposure_active()->bool:return g.get("directExposure",{}).get("active")!=null
func start_direct_exposure(site:String)->Dictionary:
	if direct_exposure_active() or g.battle!=null or not DirectExposure.SITES.has(site) or g.directExposure.resolved.has(site) or not flag("deployed") or g.party.is_empty() or elevator_in_transit() or lab_intro_pending():return {}
	var profile=DirectExposure.SITES[site]
	if profile.get("artifact",false) and (not causal_return() or not g.returnSpine.returned or not g.liminalChapter.astral_return or g.returnSpine.artifact!="socketed"):return {}
	var parts=site.split(":")
	if parts[0]!=g.map or not nearby(parts[1]) or not point_available(parts[1]):return {}
	if DirectExposure.optional_site(site) and (not g.fieldReadings.has(site) or g.fieldPopulation.resolved.has(site)):return {}
	var p=field_points().filter(func(q):return q.id==parts[1])
	if p.size()!=1 or abs(int(p[0].x)-int(g.x))+abs(int(p[0].y)-int(g.y))!=1:return {}
	var candidate={"site":site,"actions":DirectExposure.new_actions(site)}
	g.directExposure.active=candidate
	if not profile.get("artifact",false):learn(profile.species)
	return {"ok":true,"kind":"directExposure"}
func direct_exposure_details()->Dictionary:
	if not direct_exposure_active():return {}
	var a=g.directExposure.active
	var p=DirectExposure.SITES[a.site]
	var n=DirectExposure.replay(a)
	if n.is_empty() or n.status!="active":return {}
	var hazard=p.hazards[int(n.turn)%p.hazards.size()]
	n.site=a.site;n.name=p.name;n.species=p.get("species","");n.artifact=p.get("artifact",false);n.visual=p.get("visual","telephone");n.inscribe=p.sequence.has("inscribe");n.next="" if DirectExposure.uses_relation(str(n.get("mode",""))) else p.sequence[int(n.step)];n.clue=DirectExposure.relation_clue(a.site,n) if DirectExposure.uses_relation(str(n.get("mode",""))) else p.clues[int(n.step)];n.hazard=hazard[0];n.damage=hazard[1];n.total=p.sequence.size()
	return n
func direct_exposure_action(action_id:String)->Dictionary:
	if not direct_exposure_active() or not DirectExposure.valid(g,data):return {"ok":false}
	var a=g.directExposure.active
	var s=DirectExposure.replay(a);var p=DirectExposure.SITES[a.site];var n=DirectExposure.turn(s,p,action_id)
	if n.is_empty():return {"ok":false}
	if n.status=="active":
		a.actions.append(action_id)
		return {"ok":true,"status":"active","message":n.feedback}
	if n.status=="bound":
		if p.get("artifact",false):
			g.returnSpine.ritual_receipt=a.actions.duplicate();g.returnSpine.ritual_receipt.append(action_id);g.returnSpine.artifact="bound";g.directExposure.active=null;note("The Return Switch is attuned to the independent doorway. No entity was recruited.");return {"ok":true,"status":"bound","artifact":true,"message":last_message}
		var u=owned_unit(p.species,int(p.get("level",4)))
		if u.is_empty():return {"ok":false}
		var destination="party" if g.party.size()<6 else "reserve"
		if destination=="party":g.party.append(u)
		else:g.reserve.append(u)
		learn(p.species,2,true)
		g.research[p.species].proof.direct_ritual=true
		g.directExposure.resolved[a.site]=u.specimen_id
		if DirectExposure.optional_site(str(a.site)):
			g.fieldPopulation.resolved[a.site]="contained"
			g.fieldPopulation.positions.erase(a.site)
		g.directExposure.active=null
		note(str(p.get("success","Ringring accepts the anchor. The repeating call falls quiet."))+" Bound partner sent to "+destination+".")
		return {"ok":true,"status":"bound","destination":destination,"specimen":u.specimen_id,"species":p.species,"message":last_message}
	g.directExposure.active=null
	if n.status=="blackout":
		g.personhood.blackouts=mini(Personhood.MAX_INCIDENTS,int(g.personhood.blackouts)+1)
		var safe=Vector2i(p.safe[0],p.safe[1])
		if valid_cell(safe,map_data()) and point_at(safe).is_empty() and door_at(safe).is_empty():g.x=safe.x;g.y=safe.y;g.dir="right"
		note("Vale helps you away from the examination bench. The switch is still anchored. No partner was harmed." if p.get("artifact",false) else str(p.get("blackout","Mara helps you back to the lobby. The call is still repeating. Your partners and investigation are untouched.")))
	else:note("You step back from the examination bench. Nothing was bound." if p.get("artifact",false) else str(p.get("withdraw","You step back from the receiver. Nothing was bound.")))
	return {"ok":true,"status":n.status,"message":last_message,"artifact":p.get("artifact",false),"species":p.get("species","")}

# The evaluation teaches existing ordinary combat techniques through a real
# acquired repertoire, not a parallel temporary combat state.
const EVALUATION_REPERTOIRE={
 "AWE-001":["False Signal"],
 "AWE-004":["Index Target","Recursive Strike"],
 "AWE-007":["Higher Projection"]
}
func prepare_evaluation_partner():
	if g.party.is_empty() or flag("rival") or not flag("training"):return
	var p=g.party[0];var family=Progression.family(data,str(p.id))
	var origin=str(p.id) if family.is_empty() else str(family.forms[0])
	var names=EVALUATION_REPERTOIRE.get(origin,[])
	if names.is_empty():return
	var previous=Progression.prepared(data,p);var default=Progression.default_equipped(data,p)
	for name in names:
		if not p.moves.has(name):p.moves.append(name)
	if previous==default and not names.all(func(n):return previous.has(n)):
		var combined=previous.duplicate()
		if origin=="AWE-004" and combined.has("Tessellate"):combined.erase("Tessellate")
		for name in names:
			if not combined.has(name) and combined.size()<4:combined.append(name)
		p.equipped_moves=combined
		if not Progression.valid_equipped(data,p):p.equipped_moves=previous
func evaluation_guidance()->String:
	if g.battle==null or g.battle.kind!="rival" or not g.battle.get("modern",false):return ""
	var p=g.party[int(g.active)];var family=Progression.family(data,str(p.id));var origin=str(p.id) if family.is_empty() else str(family.forms[0])
	var plan=enemy_intent()
	if plan.kind=="surge":return "Surge incoming. Disrupt interrupts; Guard braces." if move_details_legal(p,"Disrupt") else "Surge incoming. Guard reduces the impact."
	if plan.kind=="ward":return "Ward incoming. Disrupt prevents it." if move_details_legal(p,"Disrupt") else "Ward incoming. Attack before it forms."
	if origin=="AWE-001" and str(g.battle.get("enemy_last_move",""))==str(plan.move) and not str(plan.move).is_empty() and move_details_legal(p,"False Signal"):return "Repeated signal: False Signal interrupts the attack."
	if origin=="AWE-004" and Rules.timer(g.battle,"mark")>0 and move_details_legal(p,"Recursive Strike"):return "Marked target: Recursive Strike deals 50% more damage."
	if plan.kind=="charge":return "Charge: attack now; Guard or Disrupt the next surge." if move_details_legal(p,"Disrupt") else "Charge: attack now; Guard against the next surge."
	if origin=="AWE-004" and move_details_legal(p,"Index Target"):return "Index Target marks. Follow with Recursive Strike." if move_details_legal(p,"Recursive Strike") else "Index Target marks. Follow with a damaging technique."
	if origin=="AWE-007" and move_details_legal(p,"Higher Projection"):return "Higher Projection braces and clears a major condition."
	return "Read the intent. Choose a technique or Guard."
func move_details_legal(p:Dictionary,name:String)->bool:
	return equipped_techniques(p).has(name) and int(p.pp.get(name,data.moves[name].get("pp",0)))>0
func evaluation_enemy_intent(b:Dictionary)->Dictionary:
	var enemy=b.enemy;var turn=int(b.turn);var id=str(enemy.id)
	var signature=Progression.signature(data,id)
	var signature_legal=not signature.is_empty() and data.moves.has(signature) and enemy.moves.has(signature) and int(enemy.pp.get(signature,data.moves[signature].get("pp",0)))>0
	var elemental=str(data.primary.get(data.entities[id].affinities[0],"Strike"))
	var move=signature if signature_legal else elemental
	if b.charging:return {"kind":"surge","move":move,"caption":"CHARGED SURGE / "+move.to_upper()+" · Guard or Disrupt"}
	if id=="AWE-004":
		if turn%4==0:return {"kind":"ward","move":"","counter":"Disrupt","caption":"LATTICE WARD · Disrupt before it forms"}
		if turn%4==3:return {"kind":"charge","move":"","caption":"LATTICE BUILD · prepare for surge"}
		return {"kind":"test" if turn%4==1 else "attack","move":move,"caption":"REPEATING PATTERN / "+move.to_upper()}
	if id=="AWE-007":
		# This is a supervised evaluation, not a competitive ambush. Let the
		# recruit execute the marked follow-through we just taught. Facet
		# still wards against unprepared or repeated actions.
		var has_mark=Rules.timer(b,"mark")>0
		if turn%4==2 and b.recent_repeat and not has_mark:return {"kind":"ward","move":"","counter":"Disrupt","caption":"FACET REFRACTS REPEATED ATTACK · Disrupt"}
		if turn%4==0:return {"kind":"charge","move":"","caption":"ASTRAL ALIGNMENT · prepare for surge"}
		if turn%4==3 and not has_mark:return {"kind":"ward","move":"","counter":"Disrupt","caption":"FACET WARD · Disrupt before it forms"}
		return {"kind":"test","move":move,"caption":"FACET TEST / "+move.to_upper()}
	if turn%4==2:return {"kind":"charge","move":"","caption":"SIGNAL AMPLIFIES · prepare for surge"}
	return {"kind":"test" if turn%4==0 else "attack","move":move,"caption":"REPEATING SIGNAL / "+move.to_upper()}
func begin_battle(id: String,kind: String,field: String,trainer: bool,regional_level:int=0) -> bool:
	if g.map==Interstice.MAP:return false
	if id==Morrow.ID and (kind!="morrowcall" or trainer or g.map!="relay_gorge" or g.deadAirChapter.relay.phase!="verified"):return false
	if kind=="morrowcall" and id!=Morrow.ID:return false
	if id==Occupant.ID and (kind!=Occupant.KIND or trainer or g.map!="alder_habitat" or g.alderBasin.phase!="surveying" or not g.alderBasin.rhea):return false
	if kind==Occupant.KIND and id!=Occupant.ID:return false
	if direct_exposure_active() or g.battle!=null:return false
	var active=-1
	for i in range(g.party.size()):
		if g.party[i].hp>0:active=i;break
	if active<0:return false
	g.active=active;learn(id)
	var profile=Bosses.PROFILES.get(kind,{})
	var chapter_boss=not profile.is_empty() and profile.id==id
	var e=unit(id,int(profile.level) if chapter_boss else 5 if kind=="rival" else clampi(regional_level,1,Progression.MAX_LEVEL) if kind=="wild" and regional_level>0 else 4)
	if chapter_boss:e.hp=int(profile.hp);e.maxHp=int(profile.hp)
	elif kind=="rival":
		# Native species HP and a genuine, telegraphed signature repertoire.
		var signature=Progression.signature(data,id)
		if data.moves.has(signature) and not e.moves.has(signature):e.moves.append(signature)
	g.battle={"enemy":e,"trainer":trainer,"kind":kind,"field":field,"turn":0,"observed":false,"synced":false,"suppressed":false,"guard":false,"scanned":false,"repeat":false,"last":"","marked":false,"feared":false,"charging":false,"status":Rules.STATUSES.duplicate(true),"difficulty":g.difficulty,"recent_repeat":false, "first_hits":[],"enemy_queue":[],"opponent_count":1,"opponent_index":0,"defeated":[],"phase":1,"phase_cap":2 if chapter_boss else 1,"modern":chapter_boss and kind!="boss"}
	if chapter_boss:
		g.battle.escalation=true;g.battle.boss_tactics=true;g.battle.boss_opening=false
	g.battle.xp_members=g.party.map(func(u):return str(u.specimen_id))
	g.battle.xp_participants=[str(g.party[active].specimen_id)]
	g.battle.xp_share=g.xpShare
	for partner in g.party:Progression.reconcile_equipped(data,partner)
	g.battle.arsenal=true
	g.battle.episteme=true
	g.battle.adversary=true
	if kind=="wild":g.battle.convergence_signatures=true;g.battle.convergence_signature_revision=2;g.battle.family_signature_revision=1
	if kind=="wild" and not trainer:
		g.battle.field_traits_revision=2
		if Phenomena.regional_species(str(g.map),id):g.battle.regional_tactics_revision=1
	g.battle.species_stats_revision=1
	g.battle.conditions={"major":{},"drowse_until":{}};g.battle.enemy.combat_id="opponent0"
	g.battle.accuracy_seed=randi_range(0,2147483647);g.battle.enemy_last_move="";g.battle.deferred={};g.battle.initiative=true;g.battle.field_until=0
	if kind in ["wild","rival_rematch","rival"]:g.battle.stages={}
	if kind=="rival":g.battle.modern=true
	if kind=="morrowcall":
		g.battle.phase_cap=3;g.battle.modern=true;g.battle.morrowcall=Morrow.fresh()
	if kind==Occupant.KIND:
		g.battle.phase_cap=3;g.battle.modern=true;g.battle.occupant=Occupant.fresh();g.battle.alder_guardian=true
	note("Encounter: "+Morrow.definition(data,id).name)
	return true
func begin_rival_rematch()->bool:
	if g.battle!=null or not flag("certification") or not flag("rival") or flag("rivalRematch") or g.map!="lab" or not nearby("rival"):return false
	var first=str(g.get("rivalPartner",data.starters[0]))
	if not data.starters.has(first):first=data.starters[0]
	var family=Progression.family(data,first)
	if not family.is_empty():first=family.forms[1]
	var profile=encounter_profiles.rival_rematch
	if not begin_battle(first,"rival_rematch","Standard Environment",true):return false
	var e=unit(first,int(profile.level));e.hp=int(profile.hp);e.maxHp=int(profile.hp)
	var second=unit(str(profile.second),int(profile.level));second.hp=int(profile.hp);second.maxHp=int(profile.hp)
	var b=g.battle;b.enemy=e;b.enemy_queue=[second];b.opponent_count=2;b.opponent_index=0;b.modern=true;b.tactical_switch=true
	b.enemy.combat_id="opponent0";b.enemy_queue[0].combat_id="opponent1"
	return true
func trainer_offer(point:String)->Dictionary:return TrainerCircuit.offer(self,point)
func begin_trainer_trial(point:String,id:String)->bool:
	var offered=trainer_offer(point)
	if offered.is_empty() or offered.id!=id:return false
	var roster=TrainerCircuit.roster(self,offered)
	if roster.is_empty():return false
	if not begin_battle(str(roster[0][0]),"rival_rematch","Standard Environment",true):return false
	var b=g.battle;b.trainer_trial=id;b.enemy_queue=[];b.opponent_count=roster.size();b.opponent_index=0;b.modern=true
	if roster.size()>1:b.tactical_switch=true
	for i in range(roster.size()):
		var u=unit(str(roster[i][0]),int(roster[i][1]));u.combat_id="opponent"+str(i)
		if i==0:b.enemy=u
		else:b.enemy_queue.append(u)
	return true
func advance_opponent(b:Dictionary)->Dictionary:
	if b.enemy_queue.is_empty():return victory(false)
	var prior=str(b.enemy.id);b.defeated.append(prior)
	clear_enemy_condition(b,b.enemy)
	b.enemy=b.enemy_queue.pop_front();b.opponent_index+=1;b.turn+=1
	if b.has("enemy_last_move"):b.enemy_last_move=""
	for k in ["observed","synced","suppressed","guard","scanned","repeat","marked","feared","charging"]:b[k]=false
	for k in ["guard","suppression","fear","mark","enemy_guard"]:b.status[k]=0
	b.last="";b.recent_repeat=false;learn(str(b.enemy.id))
	note(TrainerCircuit.owner(b)+" withdraws "+data.entities[prior].name+" and sends "+data.entities[b.enemy.id].name+".")
	return {"ok":true,"opponent_changed":true,"enemy_action":"switch","previous":prior,"next":b.enemy.id}
# Old suspended fights keep their original half-health phase trigger.
func carrier_phase_threshold(b:Dictionary)->bool:
	return b.kind=="boss" and int(b.phase)==1 and not b.get("boss_tactics",false) and float(b.enemy.hp)<=float(b.enemy.maxHp)*float(encounter_profiles.boss.phaseAt)
func shift_boss_phase(b:Dictionary,reconstitute=false)->Dictionary:
	var profile=Bosses.profile(b)
	b.phase=2;b.charging=true;b.modern=true;b.turn+=1
	if b.has("boss_opening"):b.boss_opening=false
	if b.has("enemy_last_move"):b.enemy_last_move=""
	if reconstitute and b.get("escalation",false) and not profile.is_empty():
		var previous_combat_id=str(b.enemy.get("combat_id","opponent0"));clear_enemy_condition(b,b.enemy)
		b.enemy=unit(str(profile.id),int(profile.reborn_level))
		if b.has("conditions"):b.enemy.combat_id=previous_combat_id
		b.enemy.hp=int(profile.reborn_hp);b.enemy.maxHp=int(profile.reborn_hp)
		b.status.enemy_guard=0;b.status.suppression=0;b.suppressed=false
		b.observed=false;b.scanned=false;b.synced=false;b.recent_repeat=false;b.last=""
		note(profile.line)
		return {"ok":true,"phase_shift":true,"enemy_action":"phase_shift","phase":2,"reborn":true,"phase_label":profile.second,"phase_affinity":profile.cue,"phase_hp":b.enemy.hp,"phase_max_hp":b.enemy.maxHp}
	note("The signal separates; now expose the intrusion. Disrupt the announced surge.")
	return {"ok":true,"phase_shift":true,"enemy_action":"phase_shift","phase":2,"phase_label":"CARRIER INVERSION","phase_affinity":"Memetic"}
func effectiveness(ty:String,ids:Array)->float:return Rules.effectiveness(data,ty,ids)
func effect(p:Dictionary)->String:return Rules.effect(data,p)
func field_effect(field:String,ty:String)->float:return Rules.field_effect(field,ty)
func damage(att:Dictionary,def:Dictionary,m:Dictionary,field:String)->Dictionary:
	return Rules.damage(data,att,def,m,field,g.battle!=null and g.battle.kind=="training",g.battle if g.battle!=null else {})
func combatant_key(u:Dictionary,enemy_side:bool)->String:
	return ("enemy:"+str(u.get("combat_id",""))) if enemy_side else ("player:"+str(u.get("specimen_id","")))
func stage_clear(b:Dictionary,u:Dictionary):
	if b.has("stages"):b.stages.erase(Rules.stage_key(u))
func apply_stage_effect(b:Dictionary,name:String,acting:Dictionary,target:Dictionary)->String:
	if not b.has("stages"):return ""
	var op=str(data.moves.get(name,{}).get("stage_effect",""))
	if op.is_empty():return ""
	var u=acting if op in ["raise_def","invert_negative"] else target
	if int(u.hp)<=0:return ""
	var prev=Rules.stage_record(b,u)
	var next=Rules.stage_transform(prev,op)
	if prev==next:return "STAGES UNCHANGED"
	var key=Rules.stage_key(u)
	if next.is_empty():b.stages.erase(key)
	else:b.stages[key]=next
	return {"raise_def":"DEFENSE +1","lower_def":"DEFENSE −1","invert_negative":"NEGATIVE STAGES INVERTED","reverse":"STAT STAGES REVERSED","clear_boosts":"FORTIFICATION CLEARED"}.get(op,"STAGES CHANGED")
func encounter_stages()->Dictionary:
	if g.battle==null:return {}
	return {"player":Rules.stage_record(g.battle,g.party[int(g.active)]),"enemy":Rules.stage_record(g.battle,g.battle.enemy)}
func condition_get(b:Dictionary,u:Dictionary,enemy_side:bool)->Dictionary:
	return b.get("conditions",{}).get("major",{}).get(combatant_key(u,enemy_side),{})
func condition_clear(b:Dictionary,key:String):
	if b.has("conditions"):b.conditions.major.erase(key);b.conditions.drowse_until.erase(key)
	if b.has("deferred"):b.deferred.erase(key)
func clear_enemy_condition(b:Dictionary,u:Dictionary):
	stage_clear(b,u);condition_clear(b,combatant_key(u,true))
func condition_set(b:Dictionary,key:String,record:Dictionary):
	if record.is_empty():b.conditions.major.erase(key)
	else:b.conditions.major[key]=record
func apply_major(b:Dictionary,u:Dictionary,enemy_side:bool,ef:String,applied_round=-1)->String:
	if not b.has("conditions"):return "Condition unavailable in an earlier encounter."
	var key=combatant_key(u,enemy_side)
	var kind={"colonize":"colonized","drowse":"drowsing","fracture":"fractured","dissolve":"dissolving","disorient":"disoriented","anchor":"anchored"}.get(ef,"")
	var resistant=enemy_side and b.kind in ["boss","astral_guardian","dark_guardian","last_call"]
	var round_id=int(b.turn) if applied_round<0 else int(applied_round)
	var result=Rules.condition_apply(condition_get(b,u,enemy_side),int(b.conditions.drowse_until.get(key,0)),kind,round_id,resistant)
	if not result.ok:return str(result.reason)
	condition_set(b,key,result.record)
	return str(kind).to_upper()+" · "+str(result.record.remaining)+" rounds" if kind!="drowsing" else "DROWSING · next action"
func condition_skip(b:Dictionary,u:Dictionary,enemy_side:bool)->bool:
	if not b.has("conditions"):return false
	var key=combatant_key(u,enemy_side)
	var result=Rules.condition_before_action(condition_get(b,u,enemy_side),int(b.turn))
	if not result.skip:return false
	condition_set(b,key,result.record)
	b.conditions.drowse_until[key]=result.cooldown
	return true
func condition_round_tick(b:Dictionary,u:Dictionary,enemy_side:bool,round_id:int)->int:
	var key=combatant_key(u,enemy_side)
	var result=Rules.condition_tick(condition_get(b,u,enemy_side),round_id,int(u.hp),int(u.maxHp))
	condition_set(b,key,result.record)
	u.hp=maxi(0,int(u.hp)-int(result.damage))
	return int(result.damage)
func try_recomposition(b:Dictionary,u:Dictionary,enemy_side:bool)->String:
	if not b.has("accuracy_seed"):return "Unavailable in an earlier encounter."
	var key=combatant_key(u,enemy_side);var count=0
	if not condition_get(b,u,enemy_side).is_empty():
		condition_set(b,key,{});count+=1
	for status in (["suppression","fear","mark"] if enemy_side else ["player_suppression","player_fear","player_mark"]):
		if int(b.status.get(status,0))>0:
			b.status[status]=0;count+=1
			if enemy_side:b[{"suppression":"suppressed","fear":"feared","mark":"marked"}[status]]=false
	return "RECOMPOSED · adverse effects cleared" if count>0 else "No adverse effects to recompose"
# Lucid Bloom restores only after a real damaging hit and clears only the
# disorientation it is designed to remedy. Same rule for either combatant.
func restore_lucid(b:Dictionary,u:Dictionary,enemy_side:bool,damage_dealt:int)->Dictionary:
	if damage_dealt<=0 or int(u.hp)<=0:return {"healed":0,"cleared":false}
	var restored=mini(int(u.maxHp-u.hp),maxi(1,ceili(float(u.maxHp)/5.0)))
	u.hp+=restored
	var cleared=condition_get(b,u,enemy_side).get("kind","")=="disoriented"
	if cleared:condition_set(b,combatant_key(u,enemy_side),{})
	return {"healed":restored,"cleared":cleared}
func anchored(b:Dictionary,u:Dictionary,enemy_side:bool)->bool:
	return condition_get(b,u,enemy_side).get("kind","")=="anchored"
func deferred_get(b:Dictionary,u:Dictionary,enemy_side:bool)->Dictionary:
	return b.get("deferred",{}).get(combatant_key(u,enemy_side),{})
func defer_impact(b:Dictionary,u:Dictionary,enemy_side:bool,amount:int,round_id:int)->Dictionary:
	if not b.has("deferred"):return {}
	var key=combatant_key(u,enemy_side)
	var pending=Rules.deferred_schedule(deferred_get(b,u,enemy_side),amount,round_id)
	if not pending.is_empty():b.deferred[key]=pending
	return pending
func cancel_deferred(b:Dictionary,u:Dictionary,enemy_side:bool)->bool:
	if not b.has("deferred"):return false
	return b.deferred.erase(combatant_key(u,enemy_side))
func deferred_tick(b:Dictionary,u:Dictionary,enemy_side:bool,round_id:int)->int:
	var pending=deferred_get(b,u,enemy_side)
	if not Rules.deferred_ready(pending,round_id):return 0
	cancel_deferred(b,u,enemy_side)
	var hit=mini(int(u.hp),int(pending.hp))
	u.hp=maxi(0,int(u.hp)-hit)
	return hit
func encounter_deferred()->Dictionary:
	if g.battle==null:return {}
	var b=g.battle
	return {"player":deferred_get(b,g.party[int(g.active)],false).duplicate(true),"enemy":deferred_get(b,b.enemy,true).duplicate(true),"round":int(b.turn)}
func encounter_conditions()->Dictionary:
	var b=g.battle
	if b==null or not b.has("conditions"):return {}
	return {"player":condition_get(b,g.party[int(g.active)],false).duplicate(true),"enemy":condition_get(b,b.enemy,true).duplicate(true)}
func encounter_status()->Dictionary:
	return {} if g.battle==null else g.battle.get("status",{}).duplicate(true)
func prepare_turn(b:Dictionary,power:int=0):
	if not Rules.modern(b):
		if b.get("adversary",false) and power>0 and Rules.timer(b,"mark")>0:
			b.status.mark=0;b.marked=false
		return
	for k in ["player_suppression","player_fear"]:b.status[k]=maxi(0,int(b.status[k])-1)
	if power>0:
		b.status.mark=0;b.status.enemy_guard=0
		if b.has("boss_opening"):b.boss_opening=false
func age_enemy_status(b:Dictionary,damage_dealt=false):
	if not Rules.modern(b):
		if b.get("adversary",false) and damage_dealt:b.status.player_mark=0
		return
	for k in ["suppression","fear"]:b.status[k]=maxi(0,int(b.status[k])-1)
	if damage_dealt:b.status.guard=0;b.status.player_mark=0
func commit_enemy_effect(b:Dictionary,name:String,amount:int)->int:
	if not Rules.modern(b):return 0
	var ef=Rules.technique_effect(b,name,data.moves[name])
	match ef:
		"mark":b.status.player_mark=1
		"fear":b.status.player_fear=2
		"suppress":b.status.player_suppression=2
		"guard":b.status.enemy_guard=1
		"drain":
			var restored=mini(int(b.enemy.maxHp-b.enemy.hp),maxi(1,roundi(amount*.4)))
			b.enemy.hp+=restored;return restored
		"lucid_restore":return restore_lucid(b,b.enemy,true,amount).healed
	return 0
func protocol_ready()->bool:
	var b=g.battle
	if b.kind in ["morrowcall",Occupant.KIND]:return false
	if not Phenomena.id(b).is_empty():return Phenomena.ready(b)
	if b.get("episteme",false) and Morrow.definition(data,str(b.enemy.id)).protocol!="Narrative":
		return int(b.enemy.hp)*2<=int(b.enemy.maxHp) or Rules.timer(b,"suppression")>0 or Rules.timer(b,"fear")>0
	match Morrow.definition(data,str(b.enemy.id)).protocol:
		"Synchronization":return b.synced or b.repeat
		"Suppression":return b.suppressed
		"Observation":return b.observed
		"Appeasement":return b.guard
		"Environmental":return b.scanned
		"Recursion":return b.repeat
		"Narrative":return g.evidence.size()>=3
		_:return b.enemy.hp*2<=b.enemy.maxHp
func bind_chance(anchor:String)->float:
	var b=g.battle
	if b==null or b.trainer or b.kind in ["morrowcall",Occupant.KIND] or not ANCHOR_AFFINITY.has(anchor):return 0.0
	var e=Morrow.definition(data,str(b.enemy.id));var ready=protocol_ready()
	if ["Suppression","Narrative"].has(e.protocol) and not ready and (not b.get("episteme",false) or not Phenomena.id(b).is_empty() or e.protocol=="Narrative"):return 0.0
	if Phenomena.guaranteed_anchor(b)==anchor:return 1.0
	if not Phenomena.id(b).is_empty() and not ready:return minf(.25,.26*(1.0+.1*int(g.research.get(e.id,{}).get("level",0))))
	var match_aff=false
	for a in e.affinities:match_aff=match_aff or ANCHOR_AFFINITY[anchor].has(a)
	var ratio=float(b.enemy.hp)/b.enemy.maxHp
	var h=1+.3*ratio if e.protocol=="Appeasement" else 1+1.5*(1-ratio)
	if b.get("episteme",false) and Phenomena.id(b).is_empty() and e.protocol!="Narrative":
		var injury=1.0-clampf(ratio,0.0,1.0)
		var pressure=1.2 if Rules.timer(b,"suppression")>0 or Rules.timer(b,"fear")>0 or not condition_get(b,b.enemy,true).is_empty() else 1.0
		return clampf((.20+.56*injury)*(1.28 if match_aff else 1.0)*pressure,.05,.98)
	return clampf((.18 if int(e.index)==125 else .26)*h*(1.3 if (Rules.timer(b,"suppression")>0 if Rules.modern(b) else b.suppressed) else 1.0)*(2.0 if ready else 1.25)*(1.5 if match_aff else 1.0)*(1+.1*int(g.research.get(e.id,{}).get("level",0))),0,.98)
# Read-only presentation contracts; action() remains the only turn authority.
func field_stabilization(b:Dictionary)->String:
	if not b.has("field_until") or b.field=="Standard Environment":return "NO ANOMALOUS FIELD"
	if Rules.dampened(b):return "FIELD ALREADY STABILIZED"
	b.field_until=int(b.turn)+3
	return "FIELD STABILIZED · 3 ROUNDS"
func encounter_field()->Dictionary:
	if g.battle==null:return {}
	var b=g.battle
	return {"name":str(b.field),"dampened":Rules.dampened(b),"remaining":maxi(0,int(b.get("field_until",0))-int(b.turn))}
func initiative_pair(b:Dictionary,name:String,plan:Dictionary)->bool:
	if not b.get("initiative",false) or b.kind!="wild" or b.trainer or b.charging or not Phenomena.id(b).is_empty():return false
	if plan.get("kind","") not in ["attack","surge","test","pounce"] or name=="Strain" or str(plan.get("move",""))=="Strain":return false
	return int(data.moves.get(name,{}).get("power",0))>0 and int(data.moves.get(str(plan.get("move","")),{}).get("power",0))>0
func attack_order_hint(b:Dictionary,name:String,plan:Dictionary)->String:
	if not initiative_pair(b,name,plan):return ""
	var a=int(data.moves[name].get("priority",0));var z=int(data.moves[plan.move].get("priority",0))
	var p=int(Rules.staged_stats(data,g.party[int(g.active)],b).spd);var e=int(Rules.staged_stats(data,b.enemy,b).spd)
	if a==z and p==e:return "Speed tie"
	return "Acts first" if a>z or (a==z and p>e) else "Enemy acts first"
func attack_order(b:Dictionary,name:String,plan:Dictionary)->String:
	if not initiative_pair(b,name,plan):return "procedure"
	var p=g.party[int(g.active)]
	return Rules.initiative_order(int(data.moves[name].get("priority",0)),int(data.moves[plan.move].get("priority",0)),int(Rules.staged_stats(data,p,b).spd),int(Rules.staged_stats(data,b.enemy,b).spd),int(b.accuracy_seed),int(b.turn))
func move_details(name:String)->Dictionary:
	if g.battle==null or not data.moves.has(name):return {}
	var b=g.battle;var p=g.party[int(g.active)];var m=Rules.move_for_round(b,data.moves[name])
	var is_utility=name in ["Observe","Reconcile","Scan Field"]
	var pp=int(p.pp.get(name,m.get("pp",99)))
	var allowed=(equipped_techniques(p).has(name) or name in Progression.PROCEDURES) and (pp>0 or is_utility)
	if name=="Strain":allowed=strain_available(p);is_utility=true
	var reason=""
	if m.get("effect","")=="field_stabilization":
		if not b.has("field_until") or b.field=="Standard Environment":allowed=false;reason="No anomalous field to stabilize"
		elif Rules.dampened(b):allowed=false;reason="Field already stabilized"
	var hit={"amount":0,"mult":1.0}
	if int(m.get("power",0))>0:hit=damage(p,b.enemy,m,b.field)
	var amount=0
	if int(m.get("power",0))>0:
		amount=maxi(1,roundi(hit.amount*Rules.player_multiplier(data,p,b,name,m)*(LastCall.damage_factor(b,g.lastCall.route) if b.kind=="last_call" else 1.0)*Rules.condition_damage_scale(condition_get(b,b.enemy,true))))
	if b.kind=="morrowcall" and amount>0:
		var preview=Morrow.commit(b.morrowcall.duplicate(true),"move:"+name,str(m.get("type","")),int(b.phase),str(enemy_intent().get("prediction","")),true)
		amount=maxi(1,roundi(amount*float(preview.repeat_multiplier)*float(preview.exposure)))
	if b.kind==Occupant.KIND and amount>0:amount=maxi(1,roundi(amount*Occupant.damage_factor(b)))
	var accuracy=Rules.attack_accuracy(m,condition_get(b,p,false)) if b.has("accuracy_seed") else 100
	var technique_effect=Rules.technique_effect(b,name,m)
	if name in ["Interval Fracture","Unfinished Sentence"] and technique_effect=="deferred_hit" and not deferred_get(b,b.enemy,true).is_empty():allowed=false;reason="Target already carries a deferred impact"
	var timing="deferred" if technique_effect=="deferred_hit" else "immediate"
	return {"reason":reason,"timing":timing,"priority":int(m.get("priority",0)),"order":attack_order(b,name,enemy_intent()),"order_hint":attack_order_hint(b,name,enemy_intent()),"accuracy":accuracy,"name":name,"type":str(m.get("type","Procedure")),"kind":str(m.get("kind","support")),"power":int(m.get("power",0)),"pp":pp,"max_pp":int(m.get("pp",99)),"utility":is_utility,"allowed":allowed,"effect":technique_effect,"damage":amount,"effectiveness":float(hit.mult),"trait_caption":str(hit.get("trait_caption",""))}
func bind_details(anchor:String)->Dictionary:
	if g.battle==null or not ANCHOR_AFFINITY.has(anchor):return {}
	var b=g.battle;var e=Morrow.definition(data,str(b.enemy.id));var match_aff=false
	for a in e.affinities:match_aff=match_aff or ANCHOR_AFFINITY[anchor].has(a)
	var chance=bind_chance(anchor);var quantity=int(g.anchors.get(anchor,0))
	return {"anchor":anchor,"quantity":quantity,"chance":chance,"can_attempt":not b.trainer and chance>0.0 and quantity>0,"compatible":match_aff,"ready":protocol_ready(),"protocol":"Ordinary containment" if b.get("episteme",false) and Phenomena.id(b).is_empty() and e.protocol!="Narrative" else Phenomena.protocol_label(b,str(e.protocol)),"hint":Phenomena.hint(b) if not Phenomena.id(b).is_empty() else "Weaken the manifestation; match an anchor to its affinities. Suppression, fear or an active condition can help. Field research is optional." if b.get("episteme",false) and e.protocol!="Narrative" else e.hint,"research":int(g.research.get(e.id,{}).get("level",0)),"hard_block":chance<=0.0 and not b.trainer,"trainer":b.trainer}
# Forecasts and execution use one deterministic plan from committed state.
# Scripted phases retain named attacks; ordinary opponents may only use learned
# damaging techniques with PP remaining. Existing suspended encounters retain
# the previous intent contract.
func enemy_legal_damaging(b:Dictionary)->Array:
	var u=b.enemy;var legal=[]
	for name in u.moves:
		if data.moves.has(name) and int(data.moves[name].get("power",0))>0 and int(u.pp.get(name,data.moves[name].get("pp",0)))>0:
			legal.append(name)
	return legal
# A trained rematch may preserve a weakened partner or respond to a
# previously observed technique. Never inspect the player's uncommitted input.
func opponent_switch_intent(b:Dictionary)->Dictionary:
	if not b.get("tactical_switch",false) or b.kind!="rival_rematch" or b.enemy_queue.is_empty() or b.charging or anchored(b,b.enemy,true):return {}
	if int(b.turn)-int(b.get("last_switch_turn",-10))<3:return {}
	var active=b.enemy
	var ratio=float(active.hp)/maxf(1.0,float(active.maxHp))
	var last=String(b.last)
	var observed=str(data.moves[last].get("type","")) if data.moves.has(last) and int(data.moves[last].get("power",0))>0 else ""
	var current=Rules.effectiveness(data,observed,data.entities[active.id].affinities) if not observed.is_empty() else 1.0
	var exhausted=enemy_legal_damaging(b).is_empty()
	var best=-1;var score=-1.0
	for i in range(b.enemy_queue.size()):
		var next=b.enemy_queue[i];var health=float(next.hp)/maxf(1.0,float(next.maxHp))
		if health<=.45 or not next.moves.any(func(n):return data.moves.has(n) and int(data.moves[n].get("power",0))>0 and int(next.pp.get(n,data.moves[n].get("pp",0)))>0):continue
		var prospective=Rules.effectiveness(data,observed,data.entities[next.id].affinities) if not observed.is_empty() else 1.0
		var safe_reposition=ratio<=.32 and health>=.60
		var observed_counter=not observed.is_empty() and current>=2.0 and prospective<=current*.5 and health>=.65 and ratio<=.65
		if not (safe_reposition or observed_counter or exhausted):continue
		var value=health+(current-prospective)*.5
		if value>score:score=value;best=i
	if best<0:return {}
	return {"kind":"switch","move":"","target_index":best,"caption":"WITHDRAWAL / "+str(data.entities[b.enemy_queue[best].id].name).to_upper()+" INCOMING"}
func morrowcall_legal(b:Dictionary)->Array:
	var p=g.party[int(g.active)];var legal=[]
	for name in equipped_techniques(p)+["Guard"]:
		if data.moves.has(name) and int(p.pp.get(name,data.moves[name].get("pp",99)))>0 and not legal.has("move:"+name):
			if name in ["Interval Fracture","Unfinished Sentence"] and not deferred_get(b,b.enemy,true).is_empty():continue
			if name=="Field Stabilization" and (b.field=="Standard Environment" or Rules.dampened(b)):continue
			legal.append("move:"+name)
	if strain_available(p):legal.append("move:Strain")
	if not anchored(b,p,false) and g.party.any(func(u):return u.specimen_id!=p.specimen_id and int(u.hp)>0):legal.append("switch")
	if SUPPLIES.keys().any(func(k):return supply_details(k,int(g.active)).get("usable",false)):legal.append("item")
	return legal
func morrowcall_plan(b:Dictionary)->Dictionary:
	var name="First Utterance" if int(b.phase)==1 else "Counterpoint" if int(b.phase)==2 else "As Foretold"
	if int(b.enemy.pp.get(name,0))<=0:name="Strain"
	var legal=morrowcall_legal(b)
	var prediction=Morrow.predict(b.morrowcall,legal) if int(b.phase)==3 and legal.size()>1 else ""
	var caption="FAMILIAR AFFINITY / ROTATE TECHNIQUES" if int(b.phase)==1 else "ECHO / DELAYED RESPONSE" if int(b.phase)==2 else "PREDICTED: "+prediction.trim_prefix("move:").to_upper() if not prediction.is_empty() else "FORECAST UNAVAILABLE"
	return {"kind":"attack","move":name,"caption":caption,"prediction":prediction}
func morrowcall_commit(b:Dictionary,token:String,affinity:String,plan:Dictionary):
	if b.kind!="morrowcall":return
	var prediction=str(plan.get("prediction",""))
	var report=Morrow.commit(b.morrowcall,token,affinity,int(b.phase),prediction,true)
	plan.morrowcall_fulfilled=report.fulfilled
	plan.morrowcall_contradicted=not prediction.is_empty() and not report.fulfilled
func morrowcall_shift(b:Dictionary)->Dictionary:
	b.phase=int(b.phase)+1;b.turn+=1;b.charging=false
	Morrow.shift(b.morrowcall)
	clear_enemy_condition(b,b.enemy)
	for k in b.deferred.keys():
		if str(k).begins_with("player:"):b.deferred.erase(k)
	for k in ["enemy_guard","suppression","fear","mark"]:b.status[k]=0
	b.last="";b.recent_repeat=false;b.enemy_last_move=""
	note("The voice breaks apart and reassembles. "+Morrow.PHASE_NAMES[int(b.phase)-1])
	return {"ok":true,"phase_shift":true,"reborn":true,"enemy_action":"phase_shift","phase":b.phase,"phase_label":Morrow.PHASE_NAMES[int(b.phase)-1],"phase_affinity":"Memetic","phase_hp":b.enemy.hp,"phase_max_hp":b.enemy.maxHp}
func enemy_intent()->Dictionary:
	if g.battle is Dictionary and g.battle.kind==Occupant.KIND:return Occupant.intent(g.battle)
	if g.battle is Dictionary and g.battle.kind=="morrowcall":return morrowcall_plan(g.battle)
	if g.battle is Dictionary and g.battle.get("regional_tactics_revision",0)==1:
		var regional=Phenomena.regional_plan(data,g.battle,g.party[int(g.active)],g.party.filter(func(u):return int(u.hp)>0).size())
		if not regional.is_empty():return regional
	var plan=_authored_enemy_intent()
	if g.battle==null or not g.battle.get("adversary",false):return plan
	var b=g.battle;var reposition=opponent_switch_intent(b)
	if not reposition.is_empty():return reposition
	var legal=enemy_legal_damaging(b);var name=str(plan.get("move",""))
	var scripted=b.kind in ["training","boss","astral_guardian","dark_guardian","last_call"] or (b.kind=="rival" and b.get("modern",false)) or not Phenomena.id(b).is_empty()
	var attack=not name.is_empty()
	var authored_legal=scripted and attack and data.moves.has(name) and int(data.moves[name].get("power",0))>0 and int(b.enemy.pp.get(name,data.moves[name].get("pp",0)))>0
	if authored_legal:return plan
	if legal.is_empty():
		# Non-damaging authored phase mechanics still retain their identity;
		# a normal exhausted enemy cannot charge forever or use a depleted Strike.
		if not attack and scripted and plan.kind in ["settle","ward","reframe","reconnect","recover"]:return plan
		return {"kind":"attack","move":"Strain","caption":"EXHAUSTED / STRAIN · recoil"}
	if not attack:return plan
	if scripted:
		if name in legal:return plan
		return {"kind":str(plan.kind),"move":str(legal[0]),"caption":"REVISED / "+str(legal[0]).to_upper()}
	var target=g.party[int(g.active)]
	if b.has("conditions") and not scripted and not b.charging and (b.trainer or int(b.turn)%3==0):
		for action in b.enemy.moves:
			if not data.moves.has(action) or int(data.moves[action].get("power",0))!=0 or int(b.enemy.pp.get(action,data.moves[action].get("pp",0)))<=0:continue
			var ef=str(data.moves[action].get("effect",""))
			var existing=condition_get(b,target,false)
			var sleep_available=int(b.turn)>=int(b.conditions.drowse_until.get(combatant_key(target,false),0))
			if (ef=="colonize" and existing.is_empty()) or (ef=="drowse" and existing.is_empty() and sleep_available) or (ef=="symbiosis" and existing.get("kind","")=="colonized" and float(b.enemy.hp)/b.enemy.maxHp<.65) or (b.has("accuracy_seed") and ((ef=="disorient" and existing.is_empty()) or (ef=="anchor" and existing.is_empty() and g.party.size()>1) or (ef in ["cleanse","projection"] and not condition_get(b,b.enemy,true).is_empty()) or (ef=="chronal_shelter" and not deferred_get(b,b.enemy,true).is_empty()) or (ef=="field_stabilization" and b.has("field_until") and not Rules.dampened(b) and b.field!="Standard Environment" and data.entities[target.id].affinities.any(func(a):return Rules.field_effect(b.field,a)>1.0)))):
				return {"kind":"support","move":action,"caption":"SETUP / "+str(action).to_upper()}
	if b.get("adversary",false) and b.trainer and not scripted and not b.charging and Rules.timer(b,"player_mark")==0 and int(target.hp)>int(target.maxHp)*.45:
		if legal.any(func(x):return data.moves[x].get("effect","")=="consume_mark"):
			for action in b.enemy.moves:
				if data.moves.has(action) and int(data.moves[action].get("power",0))==0 and data.moves[action].get("effect","")=="mark" and int(b.enemy.pp.get(action,data.moves[action].get("pp",0)))>0:
					return {"kind":"support","move":action,"caption":"SETUP / "+str(action).to_upper()}
	var options=[]
	for m in legal:
		var effect_name=Rules.technique_effect(b,m,data.moves[m])
		var incoming=Rules.enemy_damage(data,b,target,int(g.active),m,str(plan.kind))
		var acc=float(Rules.attack_accuracy(data.moves[m],condition_get(b,b.enemy,true)))/100.0 if b.has("accuracy_seed") else 1.0
		var delayed=Rules.technique_effect(b,m,data.moves[m])=="deferred_hit"
		var score=float(incoming.amount)*acc*(.72 if delayed and b.has("deferred") and deferred_get(b,target,false).is_empty() else 0.0 if delayed else 1.0)
		if not delayed and int(incoming.amount)>=int(target.hp):score+=12.0*acc
		if effect_name=="drain":score+=minf(float(b.enemy.maxHp-b.enemy.hp),float(incoming.amount)*.4)*.6
		if effect_name=="lucid_restore":score+=minf(float(b.enemy.maxHp-b.enemy.hp),ceilf(float(b.enemy.maxHp)/5.0))*.6+(4.0 if condition_get(b,b.enemy,true).get("kind","")=="disoriented" else 0.0)
		if effect_name=="drowse" and condition_get(b,target,false).is_empty() and int(b.turn)>=int(b.conditions.drowse_until.get(combatant_key(target,false),0)):score+=4.0
		if effect_name in ["mark","fear","suppress"] and Rules.timer(b,"player_"+("suppression" if effect_name=="suppress" else effect_name))==0:score+=3.0
		var stage_effect=str(data.moves[m].get("stage_effect",""))
		if b.has("stages"):
			var own_stages=Rules.stage_record(b,b.enemy);var target_stages=Rules.stage_record(b,target)
			if stage_effect=="raise_def" and int(own_stages.get("def",0))<2 and float(b.enemy.hp)/b.enemy.maxHp>.5:score+=3.0
			elif stage_effect=="lower_def" and int(target_stages.get("def",0))>-2:score+=2.0
			elif stage_effect in ["reverse","clear_boosts"]:
				for k in target_stages:
					if int(target_stages[k])>0:score+=2.5*int(target_stages[k])
					elif stage_effect=="reverse":score+=2.5*int(target_stages[k])
		var pp=int(b.enemy.pp.get(m,data.moves[m].get("pp",0)))
		if pp==1:score-=1.5
		# Wild opponents vary within a reasonable margin, trained ones prefer
		# lethal pressure, sustain and un-applied conditions.
		if not b.trainer:score+=float(posmod(int(b.turn)*3+legal.find(m)*5+int(data.entities[b.enemy.id].index),7))
		options.append({"move":m,"score":score})
	options.sort_custom(func(a,z):return a.score>z.score)
	var selected=str(options[0].move)
	return {"kind":str(plan.kind),"move":selected,"caption":str(plan.kind).to_upper()+" / "+selected.to_upper()}
func _authored_enemy_intent()->Dictionary:
	if g.battle==null:return {}
	var b=g.battle
	if b.kind=="rival" and b.get("modern",false):return evaluation_enemy_intent(b)
	if b.kind=="astral_guardian" and b.observed and b.scanned and b.synced:return {"kind":"settle","move":"","caption":"STABLE ANGLE · resolve"}
	var escalation=Bosses.intent(data,b)
	if not escalation.is_empty():return escalation
	if b.kind=="astral_guardian":
		if int(b.turn)%3==0:return {"kind":"charge","move":"","caption":"NEAR IMAGE / FAR SHADOW · observe" if g.map=="astral_tribunal" else "UNSEEN ANGLE · observe the reflection"}
		if b.charging:return {"kind":"test","move":"Fold","caption":"FOLD · brace or trace"}
		return {"kind":"test","move":"Strike","caption":"REFRACTION · establish resonance"}
	return LastCall.plan(b) if b.kind=="last_call" else Rules.intent(data,b)
func forecast()->String:
	var plan=enemy_intent();var b=g.battle
	if b==null:return ""
	var name=str(plan.get("move",""));var text=str(plan.get("caption",""))
	if b.has("accuracy_seed") and data.moves.has(name) and int(data.moves[name].get("power",0))>0:
		var accuracy=Rules.attack_accuracy(data.moves[name],condition_get(b,b.enemy,true))
		if accuracy<100:text+=" · "+str(accuracy)+"% HIT"
		if Rules.technique_effect(b,name,data.moves[name])=="deferred_hit":text+=" · DELAYED"
	return text
# A read-only award receipt references the exact committed specimen. This
# payload is for presentation, not a second save or progression authority.
func growth_receipt(member:Dictionary,award:Dictionary,amount:int,role:String)->Dictionary:
	return {"specimen_id":str(member.specimen_id),"species":str(member.id),"name":str(data.entities[member.id].name),"role":role,"xp":amount,"xp_applied":int(award.xp_applied),"xp_before":int(award.xp_before),"xp_after":int(award.xp_after),"level_before":int(award.level_before),"level_after":int(award.level_after),"xp_step":Progression.XP_STEP,"max_level":Progression.MAX_LEVEL,"learned":award.learned.duplicate(),"manifestation_ready":Progression.manifestation(data,member,g).ready}
func victory(bound=false)->Dictionary:
	var b=g.battle;var p=g.party[int(g.active)]
	if b.get("ordinary_hours",false):
		g.ordinaryHours.phase="resolved";g.ordinaryHours.resolution="encounter"
	if b.get("dead_air_chapter",false):
		g.deadAirChapter.phase="resolved";g.deadAirChapter.disposition="contained" if bound else "stabilized"
	if b.kind=="morrowcall":g.deadAirChapter.relay.phase="resolved"
	if b.get("alder_guardian",false):
		g.alderBasin.phase="resolved";g.alderBasin.disposition="contained" if bound else "stabilized"
	if b.has("field_origin"):
		g.fieldPopulation.resolved[b.field_origin]="contained" if bound else "defeated"
		g.fieldPopulation.positions.erase(b.field_origin)
	if b.kind=="last_call" and g.lastCall.outcome==null:g.lastCall.outcome="overpower"
	if b.kind=="astral_guardian" and g.liminalChapter.guardian==null:g.liminalChapter.guardian="defeat"
	var additional=mini(5,int(b.get("opponent_index",0)))
	var experience=(5 if bound else 8)+additional*4
	if b.kind=="wild" and (b.has("field_origin") or b.has("habitat_spawn")):
		var curve=encounter_profiles.get("wild_levels",{})
		experience+=mini(int(curve.get("xp_bonus_cap",0)),floori(float(maxi(0,int(b.enemy.level)-int(curve.get("xp_bonus_start",4))))/maxf(1,float(curve.get("xp_bonus_divisor",2)))))
	var credit_reward=(5 if bound else 10)+additional*5
	# The unique three-phase Relay 06 encounter closes its native boss gate.
	# Reward the longer earned climax once, through the ordinary growth owner.
	if b.kind=="morrowcall":experience+=12;credit_reward+=15
	if b.kind==Occupant.KIND:experience+=10;credit_reward+=12
	if b.get("escalation",false) and int(b.phase)==2 and int(b.enemy.level)==int(Bosses.profile(b).get("reborn_level",-1)):experience+=7;credit_reward+=8
	var growth=Progression.award(data,p,experience);p.merge(growth.unit,true)
	var team_awards=[]
	var growth_records=[growth_receipt(p,growth,experience,"finisher")]
	var conscious=g.party.filter(func(u):return int(u.hp)>0).map(func(u):return str(u.specimen_id))
	var amounts=Progression.xp_awards(experience,str(p.specimen_id),b.get("xp_members",[]),conscious,b.get("xp_participants",[]),b.get("xp_share",false))
	for member in g.party:
		var sid=str(member.specimen_id)
		var amount=int(amounts.get(sid,0))
		if sid==p.specimen_id or amount<=0:continue
		var award=Progression.award(data,member,amount);member.merge(award.unit,true)
		team_awards.append({"specimen_id":sid,"name":data.entities[member.id].name,"xp":amount,"level_before":award.level_before,"level_after":award.level_after,"learned":award.learned})
		growth_records.append(growth_receipt(member,award,amount,"participant" if b.get("xp_participants",[]).has(sid) else "shared"))
	var level_before=int(growth.level_before)
	if ["training","rival","boss"].has(b.kind):g.flags[b.kind]=true
	if b.kind=="rival":g.rheaEvaluation="won"
	if b.kind=="rival_rematch":
		if b.has("trainer_trial"):g.flags["trainer_"+str(b.trainer_trial)]=true
		else:g.flags.rivalRematch=true
	if b.kind=="dark_guardian" and not flag("darkFiled"):
		g.flags.darkFiled=true;g.realmChoices.dark="confront";credit_reward+=35
	g.credits+=credit_reward;g.battle=null
	if not bound and not Morrow.unique(str(b.enemy.id)) and not b.has("trainer_trial"):Conduit.mark_victory(g,str(b.enemy.id))
	note(TrainerCircuit.owner(b)+" recalls the team. The supervised challenge is complete." if b.has("trainer_trial") else "The feedback breaks. The recording remains, but the voice is no longer calling." if b.kind=="last_call" else "The chorus falls silent. The original warning remains intact. Decide how the village will receive its warning." if b.kind=="morrowcall" else "The loudspeaker falls quiet. June points toward the station stairs." if b.kind=="dark_guardian" else "The impossible rooms separate; the old foundation is still intact." if b.kind==Occupant.KIND else "Rhea recalls her partner. The supervised evaluation is complete." if b.kind=="rival" else "Relationship recorded. Containment resolved." if bound else "The anomaly withdraws. The field is quiet again.")
	return {"ok":true,"won":true,"evaluation_completed":b.kind=="rival","trainer_trial_completed":str(b.get("trainer_trial","")),"bound":bound,"xp":experience,"team_xp":team_awards,"growth_records":growth_records,"credits":credit_reward,"level_before":level_before,"level_after":int(p.level),"learned":growth.learned,"manifestation_ready":Progression.manifestation(data,p,g).ready}
func mark_battle_participant(b:Dictionary,index:int):
	var sid=str(g.party[index].specimen_id)
	if b.get("xp_members",[]).has(sid) and not b.xp_participants.has(sid):b.xp_participants.append(sid)
func restore_habitat_after_escape(b:Dictionary):
	if not b.has("habitat_spawn") or not habitats.has(g.map) or not Ecology.eligible(habitats[g.map],str(b.habitat_spawn.species)):return
	var record=g.ecology.regions.get(g.map,{})
	if record.is_empty() or record.spawn!=null:return
	# Recovery-only manifestations may leave after the requested evidence is
	# obtained. Otherwise retreat preserves the exact individual and serial.
	for entry in habitats[g.map].entries:
		var case_id=str(entry.get("recovery_case",""))
		if entry.species==b.habitat_spawn.species and not case_id.is_empty() and quest_status(case_id) in ["ready","complete"]:return
	record.spawn=b.habitat_spawn.duplicate(true);record.cooldown=0;record.steps=0
# A pre-boundary save can contain an active collision encounter at the same
# cell as a live creature. Retreat from that legacy encounter to a legal
# neighboring cell; manual approaches and ordinary saves are unchanged.
func recover_contact_boundary():
	var origin=position();var p=point_at(origin)
	if p.is_empty() or p.kind!="wild" or not (p.get("roaming",false) or p.get("habitat",false)):return
	var facing=Vector2i.RIGHT if g.dir=="right" else Vector2i.LEFT if g.dir=="left" else Vector2i.UP if g.dir=="up" else Vector2i.DOWN
	for delta in [-facing,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		var dest=origin+delta
		if valid_cell(dest,map_data()) and point_at(dest).is_empty() and door_at(dest).is_empty():
			g.x=dest.x;g.y=dest.y;return
func break_technique_chain(b:Dictionary):
	if b.kind=="last_call":b.last_call.chain=0
	# This is consecutive active-partner history, not accumulated research.
	# A different entity or an intervening non-technique action ends the chain.
	b.last="";b.recent_repeat=false
func enemy_turn(msg:String,interrupted=false,committed_plan:Dictionary={})->Dictionary:
	var b=g.battle
	if b==null or not b.has("conditions"):return _enemy_turn(msg,interrupted,committed_plan)
	var round_id=int(b.turn);var initial_phase=int(b.phase);var p=g.party[int(g.active)];var e=b.enemy
	var plan=committed_plan if not committed_plan.is_empty() else enemy_intent()
	var result=execute_enemy_action(b,p,e,msg,interrupted,plan)
	return finish_round(b,round_id,initial_phase,p,e,result)
func execute_enemy_action(b:Dictionary,p:Dictionary,e:Dictionary,msg:String,interrupted:bool,plan:Dictionary,first=false)->Dictionary:
	var result:Dictionary
	if plan.kind in ["attack","surge","test","pounce","support","charge"] and condition_skip(b,e,true):
		b.turn+=1;b.charging=false;age_enemy_status(b);note(msg+" · Opponent drowses.")
		result={"ok":true,"enemy_action":"drowsing","enemy_damage":0}
	else:result=_enemy_turn(msg,interrupted,plan,first)
	return result
func finish_round(b:Dictionary,round_id:int,initial_phase:int,p:Dictionary,e:Dictionary,result:Dictionary)->Dictionary:
	if not result.get("ok",false) or g.battle==null or g.battle!=b or int(b.turn)<=round_id:return result
	# Only the actors who actually remained active take end-round effects.
	var player_kind=str(condition_get(b,p,false).get("kind",""));var enemy_kind=str(condition_get(b,e,true).get("kind",""))
	var player_damage=condition_round_tick(b,p,false,round_id) if g.party[int(g.active)].specimen_id==p.specimen_id and int(p.hp)>0 else 0
	var enemy_damage=condition_round_tick(b,e,true,round_id) if int(b.phase)==initial_phase and combatant_key(b.enemy,true)==combatant_key(e,true) and int(e.hp)>0 else 0
	if player_damage>0:result.player_condition_damage=player_damage;result.player_condition_kind=player_kind
	if enemy_damage>0:result.enemy_condition_damage=enemy_damage;result.enemy_condition_kind=enemy_kind
	if player_damage>0 or enemy_damage>0:note(last_message+" · Ongoing condition "+str(player_damage)+" ally / "+str(enemy_damage)+" enemy HP.")
	# A due event follows its actual target. Benched partners are not hit by an
	# invisible effect; it resolves at the end of their next active round.
	var pd=deferred_tick(b,p,false,round_id) if g.party[int(g.active)].specimen_id==p.specimen_id and int(p.hp)>0 else 0
	var ed=deferred_tick(b,e,true,round_id) if int(b.phase)==initial_phase and combatant_key(b.enemy,true)==combatant_key(e,true) and int(e.hp)>0 else 0
	if pd>0:result.player_deferred_damage=pd
	if ed>0:result.enemy_deferred_damage=ed
	if pd>0 or ed>0:note(last_message+" · Deferred impact "+str(pd)+" ally / "+str(ed)+" enemy HP.")
	if pd>0 or ed>0 or player_damage>0 or enemy_damage>0:
		result.player_hp_after_round=int(p.hp);result.enemy_hp_after_round=int(e.hp)
	if int(g.party[int(g.active)].hp)==0:
		result=resolve_active_faint(b,result)
		if result.get("lost",false):return result
	if b.kind==Occupant.KIND and int(b.phase)<3 and int(b.enemy.hp)<=Occupant.floor_hp(int(b.phase)):
		var floor=Occupant.floor_hp(int(b.phase));b.occupant.credit=mini(9999,int(b.occupant.credit)+maxi(0,floor-int(b.enemy.hp)));b.enemy.hp=floor
		result.merge(occupant_shift(b),true);return result
	if b.kind=="morrowcall" and int(b.phase)<3 and int(b.enemy.hp)<=ceili(float(b.enemy.maxHp)*float(Morrow.FLOOR_PERCENT[int(b.phase)-1])/100.0):
		var floor_hp=ceili(float(b.enemy.maxHp)*float(Morrow.FLOOR_PERCENT[int(b.phase)-1])/100.0)
		b.morrowcall.credit=int(b.morrowcall.credit)+maxi(0,floor_hp-int(b.enemy.hp));b.enemy.hp=floor_hp
		result.merge(morrowcall_shift(b),true);return result
	if int(b.enemy.hp)==0 or (b.get("escalation",false) and carrier_phase_threshold(b)):
		var end:Dictionary
		if int(b.get("phase",1))==1 and b.get("escalation",false) and not Bosses.profile(b).is_empty():end=shift_boss_phase(b,true)
		else:
			learn(str(b.enemy.id),0 if b.get("episteme",false) else 1);end=advance_opponent(b)
		result.merge(end,true)
	return result
func boss_counter_read(b:Dictionary,plan:Dictionary)->bool:
	return b.get("boss_tactics",false) and plan.get("opening",false) and not str(plan.get("counter","")).is_empty() and b.last==str(plan.counter)
func occupant_shift(b:Dictionary)->Dictionary:
	b.phase=int(b.phase)+1;b.turn+=1;b.charging=false;b.occupant.open_until=0
	clear_enemy_condition(b,b.enemy)
	for k in ["enemy_guard","suppression","fear","mark"]:b.status[k]=0
	b.last="";b.recent_repeat=false;b.enemy_last_move=""
	note("The impossible house changes form. "+Occupant.PHASE_NAMES[int(b.phase)-1])
	return {"ok":true,"phase_shift":true,"reborn":true,"enemy_action":"phase_shift","phase":b.phase,"phase_label":Occupant.PHASE_NAMES[int(b.phase)-1],"phase_affinity":"Threshold","phase_hp":b.enemy.hp,"phase_max_hp":b.enemy.maxHp}
func boss_guidance()->String:
	var b=g.battle
	if b!=null and b.kind==Occupant.KIND:return ["Scan the sealed shelter; strike when it opens.","Rooms assemble. Guard or Disrupt the collapse.","Scan Field exposes the living heart for two rounds."][int(b.phase)-1]
	if b!=null and b.kind=="morrowcall":
		return ["Change attacking affinity; familiar calls resist.","Read the pending echo before your next choice.","Contradict the printed prediction to expose the voice."][int(b.phase)-1]
	if b==null or not b.get("boss_tactics",false):return ""
	var plan=enemy_intent()
	var counter=str(plan.get("counter",""))
	if b.get("boss_opening",false):return "Opening exposed: next damaging hit +65%."
	if not counter.is_empty():
		if plan.kind=="recover":return "Scan Field prevents healing and exposes the carrier."
		if plan.kind=="ward":return counter+" prevents the ward and exposes an opening."
		if plan.kind=="reframe":return "Observe the real signal; don't follow the false departure."
	if plan.kind=="surge":return "Surge incoming. Disrupt interrupts; Guard braces." if move_details_legal(g.party[int(g.active)],"Disrupt") else "Surge incoming. Guard braces."
	if plan.kind=="charge":return "Charging now. Attack or prepare to Guard."
	if plan.kind=="settle":return "Resonance established. You can resolve peacefully."
	return "Read the intent; pick a technique or Guard."
func _enemy_turn(msg:String,interrupted=false,committed_plan:Dictionary={},first=false)->Dictionary:
	var b=g.battle;var p=g.party[int(g.active)];var enemy=b.enemy;var en=Morrow.definition(data,str(enemy.id))
	if b.kind=="rival":
		if int(b.turn)==0 and b.observed:msg+=" · RHEA: Good. That's a reading, not a guess."
		elif int(b.turn)==2:msg+=" · RHEA: Let's see whether that works twice." if b.recent_repeat else " · RHEA: Interesting. I didn't expect that reaction."
	var plan=committed_plan if not committed_plan.is_empty() else enemy_intent();var intent=plan.kind;var name=plan.move
	if b.kind=="morrowcall" and int(b.phase)==3:
		if plan.get("morrowcall_contradicted",false):
			b.turn+=1;age_enemy_status(b);note(msg+" · The prediction fails. The filament slackens.")
			return {"ok":true,"enemy_action":"settle","enemy_damage":0,"enemy_tactical_feedback":"PREDICTION BROKEN"}
		if not plan.get("morrowcall_fulfilled",false):
			name="Counterpoint" if int(b.enemy.pp.get("Counterpoint",0))>0 else "Strain"
	if intent=="switch":
		var slot=int(plan.get("target_index",-1))
		if not b.get("tactical_switch",false) or slot<0 or slot>=b.enemy_queue.size() or int(b.enemy_queue[slot].hp)<=0:return {"ok":false}
		var prior=b.enemy
		stage_clear(b,prior)
		b.enemy=b.enemy_queue[slot];b.enemy_queue[slot]=prior
		b.turn+=1;b.last_switch_turn=b.turn;b.charging=false
		if b.has("enemy_last_move"):b.enemy_last_move=""
		for key in ["suppression","fear","mark","enemy_guard"]:b.status[key]=0
		for key in ["observed","synced","suppressed","scanned","repeat","marked","feared"]:b[key]=false
		learn(str(b.enemy.id));note(msg+" · "+TrainerCircuit.owner(b)+" recalls "+data.entities[prior.id].name+" and sends "+data.entities[b.enemy.id].name+".")
		return {"ok":true,"opponent_changed":true,"enemy_action":"switch","voluntary_switch":true,"previous":prior.id,"next":b.enemy.id}

	if not first and b.has("accuracy_seed") and b.last=="False Signal" and intent in ["attack","surge","test","pounce"] and not name.is_empty() and name==b.enemy_last_move:
		b.turn+=1;b.charging=false;age_enemy_status(b);note(msg+" · Repeated signal interrupted.")
		return {"ok":true,"enemy_action":"interrupted","enemy_tactical_feedback":"REPEATED SIGNAL INTERRUPTED"}
	if interrupted and (b.charging or (intent=="charge" and b.last=="Force Arrest")):
		b.charging=false;b.turn+=1;age_enemy_status(b);note(msg+" · Carrier surge interrupted!");return {"ok":true,"enemy_action":"interrupted"}
	if intent=="settle":
		b.charging=false;b.turn+=1;age_enemy_status(b)
		note(msg+" · Your field observation holds "+en.name+" steady for a moment." if plan.get("regional_observed",false) else msg+" · "+en.name+" responds to the established protocol without attacking.")
		return {"ok":true,"enemy_action":"settle","enemy_response":str(plan.caption)}
	if intent=="ward":
		var blocked=Rules.timer(b,"suppression")>0 or (not str(plan.get("counter","")).is_empty() and b.last==plan.counter)
		var opening=boss_counter_read(b,plan)
		if opening:b.boss_opening=true;b.status.enemy_guard=0
		if not blocked:b.status.enemy_guard=1
		b.charging=false;b.turn+=1;age_enemy_status(b)
		note(msg+(" · Ward prevented; opening exposed." if opening else " · The ward cannot form." if blocked else " · Opposition establishes a ward."))
		return {"ok":true,"enemy_action":"ward_blocked" if blocked else "ward","boss_opening":opening}
	if intent in ["reframe","reconnect"]:
		var counter="Observe" if intent=="reframe" else "Scan Field"
		var blocked=Rules.timer(b,"suppression")>0 or b.last==str(plan.get("counter",counter))
		var opening=boss_counter_read(b,plan)
		if opening:b.boss_opening=true
		if not blocked:
			if plan.get("fear",false):b.status.player_fear=2
			if intent=="reframe":b.observed=false;b.synced=false
			else:b.scanned=false
		b.charging=false;b.turn+=1;age_enemy_status(b)
		note(msg+(" · False signal identified; opening exposed." if opening else " · "+counter+" protects the established reading." if blocked else " · False departure causes fear; damage reduced." if plan.get("fear",false) else " · The outline shifts; observe again." if intent=="reframe" else " · Roots reconnect; scan again."))
		return {"ok":true,"enemy_action":intent+("_blocked" if blocked else ""),"boss_opening":opening,"false_departure":plan.get("fear",false) and not blocked}
	if intent=="recover":
		var mapped=Phenomena.id(b)=="AWE-013" and b.scanned
		var opening=boss_counter_read(b,plan)
		if opening:b.boss_opening=true
		var capacity=5
		if Phenomena.id(b)=="AWE-013":capacity=(12 if b.difficulty=="Critical" else 10 if b.difficulty=="Operational" else 8) if Phenomena.revised(b) else 8
		if plan.has("restore"):capacity=int(plan.restore)
		var restored=0 if Rules.timer(b,"suppression")>0 or mapped or opening else mini(capacity,int(b.enemy.maxHp-b.enemy.hp))
		b.enemy.hp+=restored;b.charging=false;b.turn+=1;age_enemy_status(b)
		note(msg+(" · Reconstruction prevented; opening exposed." if opening else " · Network restoration +"+str(restored)+" HP." if restored>0 else " · Mapped roots cannot regenerate." if mapped else " · Suppression prevents reconstruction."))
		return {"ok":true,"enemy_action":"recover","recovery_attempt":true,"enemy_healed":restored,"boss_opening":opening}
	if intent=="charge":
		if Phenomena.revised(b) and Phenomena.id(b)=="AWE-037" and Rules.timer(b,"suppression")>0:
			b.charging=false;b.turn+=1;age_enemy_status(b);note(msg+" · The carrier cannot tune under suppression.");return {"ok":true,"enemy_action":"interrupted"}
		b.charging=true;b.turn+=1;age_enemy_status(b);note(msg+" · "+en.name+" gathers resonance.");return {"ok":true,"enemy_action":"charge"}
	if intent=="support":
		if not data.moves.has(name) or int(data.moves[name].get("power",0))!=0 or int(enemy.pp.get(name,data.moves[name].get("pp",0)))<=0:return {"ok":false}
		enemy.pp[name]=int(enemy.pp.get(name,data.moves[name].pp))-1
		var regional_suppressed=Rules.timer(b,"suppression")>0
		b.turn+=1;b.charging=false;age_enemy_status(b)
		var ef=str(data.moves[name].get("effect",""));var feedback="MARKED";var restored=0
		if ef=="mark":b.status.player_mark=1
		elif b.get("regional_tactics_revision",0)==1 and ef=="guard":
			if regional_suppressed:feedback="SHELTER INTERRUPTED"
			else:b.status.enemy_guard=1;feedback="SHELTER / WARD"
		elif b.get("regional_tactics_revision",0)==1 and ef=="false_signal" and plan.has("echo_word"):
			if not regional_suppressed and str(b.last)==str(plan.echo_word):
				b.status.player_suppression=2;feedback="REPEATED PHRASE / SUPPRESSED"
			else:feedback="INDEPENDENT RESPONSE / ECHO FAILED"
		elif ef in ["colonize","drowse","fracture","dissolve","disorient","anchor"]:feedback=apply_major(b,p,false,ef,int(b.turn)-1)
		elif ef=="cleanse":feedback=try_recomposition(b,enemy,true)
		elif ef=="chronal_shelter":
			var sheltered=cancel_deferred(b,enemy,true);b.status.enemy_guard=1;feedback="TIMELINE CLOSED · WARD" if sheltered else "CHRONAL SHELTER · WARD"
		elif ef=="field_stabilization":feedback=field_stabilization(b)
		elif ef=="projection":
			b.status.enemy_guard=1
			if b.has("conditions"):condition_set(b,combatant_key(enemy,true),{})
			feedback="PROJECTION / CONDITION CLEARED"
		elif ef=="symbiosis":
			if condition_get(b,p,false).get("kind","")=="colonized":
				restored=mini(int(enemy.maxHp-enemy.hp),maxi(1,ceili(float(enemy.maxHp)/4.0)));enemy.hp+=restored;feedback="SYMBIOSIS"
			else:feedback="No colonized target"
		var stage_feedback=apply_stage_effect(b,name,enemy,p)
		note(msg+" · "+en.name+" uses "+name+". "+feedback)
		return {"ok":true,"enemy_action":"support","enemy_move":name,"enemy_type":str(data.moves[name].get("type","Neutral")),"enemy_damage":0,"enemy_healed":restored,"enemy_tactical_feedback":feedback,"enemy_stage_feedback":stage_feedback,"enemy_stage_target":"enemy" if str(data.moves[name].get("stage_effect","")) in ["raise_def","invert_negative"] else "ally"}
	if b.has("enemy_last_move"):b.enemy_last_move=name
	if not Rules.attack_hits(b,data.moves[name],condition_get(b,enemy,true),true):
		b.turn+=1;b.charging=false;age_enemy_status(b)
		if name!="Strain":enemy.pp[name]=maxi(0,int(enemy.pp.get(name,data.moves[name].get("pp",0)))-1)
		note(msg+" · "+en.name+" misses with "+name+".")
		return {"ok":true,"enemy_action":"miss","enemy_move":name,"enemy_type":str(data.moves[name].get("type","Neutral")),"enemy_damage":0,"enemy_missed":true}
	var h=Rules.enemy_damage(data,b,p,int(g.active),name,intent)
	var amount=int(h.amount)
	if b.kind=="last_call":amount=maxi(1,roundi(amount*float(LastCall.definition().routes[g.lastCall.route].incoming_scale)))
	var committed_effect=Rules.technique_effect(b,name,data.moves[name])
	if committed_effect=="deferred_hit":
		var scheduled=defer_impact(b,p,false,amount,int(b.turn))
		if not scheduled.is_empty() and not b.first_hits.has(int(g.active)):b.first_hits.append(int(g.active))
		b.charging=false;b.turn+=1
		enemy.pp[name]=maxi(0,int(enemy.pp.get(name,data.moves[name].get("pp",99)))-1)
		age_enemy_status(b,true)
		if b.get("item_brace",false):b.item_brace=false
		var feedback="DEFERRED IMPACT · "+str(scheduled.hp)+" HP" if not scheduled.is_empty() else "No additional pending event"
		if h.has("trait_caption"):feedback+=" · "+str(h.trait_caption)
		note(msg+" · "+en.name+" uses "+name+". "+feedback)
		return {"ok":true,"enemy_action":"defer","enemy_move":name,"enemy_type":str(data.moves[name].get("type","Temporal")),"enemy_damage":0,"enemy_tactical_feedback":feedback}
	var before=int(p.hp);p.hp=maxi(0,before-amount);b.charging=false;b.turn+=1
	if not b.first_hits.has(int(g.active)):b.first_hits.append(int(g.active))
	if (Rules.modern(b) or b.get("adversary",false)) and name!="Strain":
		if enemy.pp.has(name) or data.moves[name].has("pp"):enemy.pp[name]=maxi(0,int(enemy.pp.get(name,data.moves[name].get("pp",99)))-1)
	if Rules.modern(b) or b.get("adversary",false):age_enemy_status(b,true)
	if b.get("item_brace",false):b.item_brace=false
	var actual=before-int(p.hp);var healed=commit_enemy_effect(b,name,actual)
	var enemy_feedback=""
	if int(p.hp)>0 and committed_effect in ["colonize","drowse","fracture","dissolve","disorient","anchor"]:enemy_feedback=apply_major(b,p,false,committed_effect,int(b.turn)-1)
	var stage_feedback=apply_stage_effect(b,name,enemy,p)
	var trait_caption=str(h.get("trait_caption",""))
	if not trait_caption.is_empty():enemy_feedback+=(" · " if not enemy_feedback.is_empty() else "")+trait_caption
	if p.hp>0 and effect(p)=="regen":p.hp=mini(int(p.maxHp),int(p.hp)+1)
	note(msg+" · "+en.name+" uses "+name+" for "+str(actual)+" damage."+((" Restored "+str(healed)+" HP.") if healed>0 else ""))
	var present={"ok":true,"enemy_action":"attack","enemy_move":name,"enemy_type":str(data.moves[name].get("type","Neutral")),"enemy_damage":actual,"enemy_healed":healed}
	if not enemy_feedback.is_empty():present.enemy_tactical_feedback=enemy_feedback
	if not stage_feedback.is_empty():
		present.enemy_stage_feedback=stage_feedback
		present.enemy_stage_target="enemy" if str(data.moves[name].get("stage_effect","")) in ["raise_def","invert_negative"] else "ally"
	if name=="Strain" and b.get("adversary",false):
		var recoil=mini(int(enemy.hp),maxi(1,ceili(float(enemy.maxHp)/8.0)))
		enemy.hp-=recoil;present.enemy_recoil=recoil
		note(last_message+" · "+en.name+" suffers "+str(recoil)+" recoil.")
		if int(p.hp)==0:
			present=resolve_active_faint(b,present)
			if present.get("lost",false):return present
		if int(enemy.hp)==0:
			var outcome=shift_boss_phase(b,true) if int(b.get("phase",1))==1 and b.get("escalation",false) and not Bosses.profile(b).is_empty() else advance_opponent(b)
			present.merge(outcome,true)
			return present
	return resolve_active_faint(b,present)
func resolve_active_faint(b:Dictionary,present:Dictionary)->Dictionary:
	if int(g.party[int(g.active)].hp)==0:
		cancel_deferred(b,g.party[int(g.active)],false)
		stage_clear(b,g.party[int(g.active)])
		for i in range(g.party.size()):
			if g.party[i].hp>0:
				g.active=i;mark_battle_participant(b,i);b.status.guard=0;b.guard=false;b.observed=false;break_technique_chain(b)
				if b.has("calibration_step"):b.calibration_step=0
				return present
		restore_habitat_after_escape(b);g.battle=null
		if b.get("ordinary_hours",false):OrdinaryHours.retreat(g.ordinaryHours)
		if b.kind=="rival" and g.map=="lab" and flag("training"):
			g.flags.rival=true;g.rheaEvaluation="lost";recover()
			note("Rhea ends the exercise and calls for recovery. The supervised evaluation is complete; Field Operations is cleared.")
			present.evaluation_completed=true
		elif b.has("trainer_trial"):
			recover();note(TrainerCircuit.owner(b)+" ends the exercise. Rest your partners, then ask for another attempt.");present.trainer_trial_lost=true
		elif b.get("dead_air_chapter",false):
			visit("broadcast_ridge");g.x=3;g.y=17;recover();note("Lena helps you back to the field vehicle. The evidence is safe. Recover your partners, then return to the isolated relay.")
		elif b.get("alder_guardian",false):
			visit("alder_town");g.x=4;g.y=10;recover();note("Theo leads you back to the lane. All evidence remains; rest and retry at the orchard.")
		elif b.kind=="last_call":
			visit("relay");g.x=17;g.y=4;recover();note("Merrin helps you back to Relay 06. Rest, then return to the listening house.")
		elif str(g.map).begins_with("dark_") or str(g.map).begins_with("astral"):
			if first_astral_rupture():visit("astral_approach");g.x=16;g.y=20;recover();note("The local Astral anchor holds. Your partners recover at the landing; try the crossing again.")
			elif causal_return():visit("lab");g.x=12;g.y=7;recover();note("The independent return tether brings you to Vale. Recover, then operate the switch again.")
			else:visit("expedition");g.x=12;g.y=12;recover();note("Your return tether pulls you back to the expedition chamber. Rest, then try again.")
		else:
			visit("lab");g.x=5;g.y=8;recover();note("Field recovery: returned to laboratory.")
		present.lost=true;return present
	return present
# New physical training interactions offer a voluntary non-damage lesson.
# The existing damage-based exercise and in-progress historical battles remain valid.
func training_details()->Dictionary:
	var b=g.battle
	if b==null or b.kind!="training" or not b.has("calibration_step"):return {}
	var stage=int(b.calibration_step)
	var prompts=["Observe a response (practice, not research).","Reconcile: establish resonance before acting.","Guard: reduce the incoming hit.","Finish the lesson. No damage needed."]
	return {"stage":stage,"ready":stage==3 and b.observed and b.synced and b.guard,"prompt":prompts[stage],"next":["Observe","Reconcile","Guard",""][stage]}
func advance_training(b:Dictionary,arg:String):
	if b.kind!="training" or not b.has("calibration_step"):return
	var step=int(b.calibration_step)
	if step<3 and arg==["Observe","Reconcile","Guard"][step]:b.calibration_step=step+1
# A single normal turn commits against the previously announced opponent
# intent. Only ordinary damaging pairs use initiative; authored procedures
# retain their existing order. A faint before execution spends no player PP.
func action(kind:String,arg:String="",roll=-1.0)->Dictionary:
	var b=g.battle
	if b==null:return {"ok":false}
	var plan=enemy_intent()
	if kind!="move" or not data.moves.has(arg) or not move_details(arg).get("allowed",false) or attack_order(b,arg,plan)!="enemy":
		return player_action(kind,arg,roll,plan)
	var p=g.party[int(g.active)];var e=b.enemy;var round_id=int(b.turn);var phase=int(b.phase)
	var result=execute_enemy_action(b,p,e,"Opponent acts first",false,plan,true)
	var enemy_note=last_message
	result.enemy_first=true;result.ally_hp_after_enemy=0 if result.get("lost",false) else int(p.hp);result.enemy_hp_after_enemy=int(e.hp)
	if not result.get("ok",false):return result
	if g.battle==null or g.battle!=b or int(p.hp)<=0 or g.party[int(g.active)].specimen_id!=p.specimen_id or b.enemy!=e:
		result.player_action_cancelled=true;result.player_damage=0;result.enemy_hp_after_player=int(e.hp)
		return finish_round(b,round_id,phase,p,e,result)
	# The opponent's action already advanced the clock. Evaluate the queued
	# move with the original round's seed and timestamp, then close once.
	b.turn=round_id
	var pre={"result":result,"round":round_id,"phase":phase,"p":p,"e":e,"note":enemy_note}
	var response=player_action(kind,arg,roll,plan,pre)
	if not response.get("enemy_first",false):
		# A player KO may have ended the encounter before a normal round close.
		response.merge(result,false)
		response.enemy_first=true;response.ally_hp_after_enemy=int(result.ally_hp_after_enemy);response.enemy_hp_after_enemy=int(result.enemy_hp_after_enemy)
	return response
func finish_attack_turn(b:Dictionary,msg:String,interrupted:bool,announced:Dictionary,pre:Dictionary)->Dictionary:
	if pre.is_empty():return enemy_turn(msg,interrupted,announced)
	b.turn=int(pre.round)+1
	note(str(pre.note)+" · "+msg)
	return finish_round(b,int(pre.round),int(pre.phase),pre.p,pre.e,pre.result)
func player_action(kind:String,arg:String,roll:float,announced:Dictionary,pre:Dictionary={})->Dictionary:
	var b=g.battle
	if b==null:return {"ok":false}
	var p=g.party[int(g.active)];var e=Morrow.definition(data,str(b.enemy.id))
	if kind=="last_call":
		if b.kind!="last_call" or arg!="release" or int(b.last_call.cycles)!=2:return {"ok":false}
		g.lastCall.outcome="release";learn(e.id,1)
		var result=victory(false);result.last_call_release=true;note("The two cycles agree. The voice releases the carrier without another attack.");return result
	if kind=="guardian":
		if arg!="stabilize" or not guardian_ready():return {"ok":false}
		g.liminalChapter.guardian="stabilize"
		var result=victory(false);result.guardian_stabilized=true
		note("The reflection holds without forcing Phantaxis to remain visible. It withdraws; the gate is stable.")
		return result
	if kind=="calibrate":
		if arg!="complete" or not training_details().get("ready",false):return {"ok":false}
		var opponent_name=str(e.get("name","my partner"))
		var unharmed=b.enemy.hp==b.enemy.maxHp
		var result=victory(false);g.flags.trainingCalibrated=true;result.training_calibrated=true
		note(("Vale: Exactly! You observed, aligned and guarded, and "+opponent_name+" is unharmed. A complete experiment without a fight. Knowing when to stop matters." if unharmed else "Vale: You observed, aligned and guarded. "+opponent_name+" is still with us. You stopped before forcing a knockout. Knowing when to stop matters."))
		return result
	if kind=="carrier":
		if arg=="isolate":
			if not carrier_protocol().isolate_ready:return {"ok":false}
			b.observed=false;b.synced=false;b.scanned=false
			var shifted=shift_boss_phase(b);shifted.isolated=true
			note("The three experiments identify the intruding signal. Your partner isolates it. The carrier inverts; observe the exposed signal and reconcile again.")
			return shifted
		if arg!="separate" or not carrier_protocol().ready:return {"ok":false}
		g.flags.carrierSeparated=true
		learn(e.id,1)
		var result=victory(false);result.evidence_resolution=true
		note("The carrier separates from the shelter; the witnesses' voices fall silent. No additional damage was necessary.")
		return result
	if kind=="retreat":
		if b.trainer:return {"ok":false}
		restore_habitat_after_escape(b);g.battle=null
		if b.get("ordinary_hours",false):OrdinaryHours.retreat(g.ordinaryHours)
		recover_contact_boundary();note("Withdrew safely.");return {"ok":true}
	if kind=="switch":
		var i=int(arg)
		if i<0 or i>=g.party.size() or i==g.active or g.party[i].hp<=0:return {"ok":false}
		if anchored(b,p,false):note("The active partner is anchored; voluntary switching is blocked.");return {"ok":false}
		morrowcall_commit(b,"switch","",announced)
		prepare_turn(b);stage_clear(b,p);g.active=i;mark_battle_participant(b,i);b.guard=false;b.status.guard=0;b.observed=false;break_technique_chain(b)
		if b.has("calibration_step"):b.calibration_step=0
		return enemy_turn("Partner switched",false,announced)
	if kind=="item":
		var r=consume_supply(arg,int(g.active))
		if not r.ok:return r
		morrowcall_commit(b,"item","",announced)
		var healed=int(r.healed);prepare_turn(b);break_technique_chain(b)
		var response=enemy_turn(r.name+" used"+(" · +%s HP"%healed if healed>0 else ""),false,announced)
		response.item_name=r.name;response.item_healed=healed
		return response
	if kind=="bind":
		var chance=bind_chance(arg);var aligned=protocol_ready()
		if b.trainer or int(g.anchors.get(arg,0))<=0 or chance<=0:note("Protocol blocked: "+e.hint);return {"ok":false}
		g.anchors[arg]-=1
		if (randf() if roll<0 else roll)<chance:
			var u=owned_unit(e.id,b.enemy.level)
			if u.is_empty():
				g.anchors[arg]+=1;return {"ok":false}
			u.hp=maxi(1,int(b.enemy.hp))
			var destination="party" if g.party.size()<6 else "reserve"
			if destination=="party":g.party.append(u)
			else:g.reserve.append(u)
			learn(e.id,0 if b.get("episteme",false) and g.research.get(e.id,{}).get("bound",false) else 1,true);var result=victory(true);result.bound_destination=destination
			var signature=Progression.signature(data,str(u.id))
			result.bound_signature=signature if u.moves.has(signature) else ""
			result.bound_specimen_id=u.specimen_id
			result.binding_chance=chance;result.binding_aligned=aligned;return result
		learn(e.id,0 if b.get("episteme",false) else 1);prepare_turn(b);break_technique_chain(b);var rejection=enemy_turn("Anchor rejected. Change your approach." if b.get("episteme",false) else "Anchor rejected. Research advanced",false,announced);rejection.binding_chance=chance;rejection.binding_aligned=aligned;return rejection
	if kind!="move" or not data.moves.has(arg) or not move_details(arg).get("allowed",false):return {"ok":false}
	if condition_skip(b,p,false):
		if b.get("boss_tactics",false):break_technique_chain(b)
		var before_enemy=int(b.enemy.hp)
		var skipped=finish_attack_turn(b,"Your partner drowses.",false,announced,pre)
		skipped.player_action_skipped=true;skipped.player_damage=0;skipped.enemy_hp_after_player=before_enemy;return skipped
	var strain=arg=="Strain"
	var m=data.moves[arg];var utility=strain or ["Observe","Reconcile","Scan Field"].has(arg)
	if not utility:
		p.pp[arg]=int(p.pp.get(arg,m.pp))
		if p.pp[arg]<=0:note("Technique exhausted.");return {"ok":false}
		p.pp[arg]-=1
	var planned_amount=int(move_details(arg).damage) if b.kind in ["morrowcall",Occupant.KIND] else -1
	morrowcall_commit(b,"move:"+arg,str(m.get("type","")) if int(m.get("power",0))>0 else "",announced)
	if not Rules.attack_hits(b,m,condition_get(b,p,false),false):
		prepare_turn(b);break_technique_chain(b)
		var before_enemy=int(b.enemy.hp);var missed=finish_attack_turn(b,arg+" missed.",false,announced,pre)
		missed.player_missed=true;missed.player_damage=0;missed.enemy_hp_after_player=before_enemy;return missed
	var repeated=b.last==arg;b.recent_repeat=repeated;var ef=Rules.technique_effect(b,arg,m)
	var tactical_feedback=""
	if ef=="consume_mark" and Rules.timer(b,"mark")>0:tactical_feedback="MARK CONSUMED · +50%"
	elif ef=="guard_break" and Rules.timer(b,"enemy_guard")>0:tactical_feedback="WARD BROKEN"
	elif ef=="bonus_charge" and b.charging:tactical_feedback="CHARGE EXPLOITED · +50%"
	elif ef=="bonus_guarded" and Rules.timer(b,"enemy_guard")>0:tactical_feedback="FALSE PREMISE · +50% AGAINST WARD"
	var selected_detail=move_details(arg)
	var amount=planned_amount if b.kind in ["morrowcall",Occupant.KIND] else int(selected_detail.damage)
	var trait_caption=str(selected_detail.get("trait_caption",""))
	if Phenomena.id(b) in ["AWE-034","AWE-028","AWE-125","AWE-085","AWE-093","AWE-043","AWE-031"] and int(m.get("power",0))>0:
		b.guard=false;b.status.guard=0
		if Phenomena.id(b) in ["AWE-125","AWE-034"]:b.synced=false
	prepare_turn(b,int(m.get("power",0)))
	if repeated:b.repeat=true;record_battle_proof(e.id,"repeat")
	b.last=arg
	match ef:
		"observe":b.observed=true;learn(e.id,0 if b.get("episteme",false) else 1)
		"sync":b.synced=true
		"suppress":b.suppressed=true;b.status.suppression=2
		"guard":b.guard=true;b.status.guard=1
		"field":
			b.scanned=true;learn(e.id,0 if b.get("episteme",false) else 1)
			if b.kind==Occupant.KIND and int(b.phase)==3:b.occupant.open_until=int(b.turn)+3
		"mark":b.marked=true;b.status.mark=1
		"fear":b.feared=true;b.status.fear=2
		"repeat":b.repeat=true
	if ef in ["observe","sync","suppress","guard","field","repeat","mark","fear"]:record_battle_proof(e.id,ef)
	advance_training(b,arg)
	if b.kind=="last_call":LastCall.advance(b,arg)
	if ef in ["colonize","fracture","drowse","dissolve","disorient","anchor"]:tactical_feedback=apply_major(b,b.enemy,true,ef)
	if ef=="cleanse":tactical_feedback=try_recomposition(b,p,false)
	if ef=="field_stabilization":tactical_feedback=field_stabilization(b)
	if ef=="chronal_shelter":
		var sheltered=cancel_deferred(b,p,false);b.guard=true;b.status.guard=1
		tactical_feedback="TIMELINE CLOSED · BRACED" if sheltered else "CHRONAL SHELTER · BRACED"
	if ef=="deferred_hit":
		var scheduled=defer_impact(b,b.enemy,true,amount,int(b.turn))
		tactical_feedback="DEFERRED IMPACT · "+str(scheduled.hp)+" HP" if not scheduled.is_empty() else "No additional pending event"
		amount=0
	if ef=="projection":
		b.guard=true;b.status.guard=1
		if b.has("conditions"):condition_set(b,combatant_key(p,false),{})
		tactical_feedback="HIGHER PROJECTION · BRACED AND CLEARED"
	if ef=="false_signal":tactical_feedback="REPEAT READ / disruption primed" if str(b.get("enemy_last_move",""))==str(announced.get("move","")) and not str(announced.get("move","")).is_empty() else "No repeated signal to interrupt"
	var before=int(b.enemy.hp);var shifted=false
	if b.kind=="morrowcall":
		var hit=Morrow.limit_hit(b.morrowcall,before,int(b.enemy.maxHp),amount,int(b.phase),true);b.enemy.hp=hit.hp;shifted=hit.shift
		if int(b.phase)==2 and amount>0 and not shifted:
			var echo=defer_impact(b,p,false,clampi(roundi(float(before-b.enemy.hp)*.35),1,8),int(b.turn))
			if not echo.is_empty():tactical_feedback="VOX ECHO · "+str(echo.hp)+" HP NEXT ROUND"
		if announced.get("morrowcall_contradicted",false):tactical_feedback="PREDICTION BROKEN · +50% DAMAGE"
	elif b.kind==Occupant.KIND:
		var occupied=Occupant.limit_hit(b.occupant,before,amount,int(b.phase),true);b.enemy.hp=occupied.hp;shifted=occupied.shift
	else:b.enemy.hp=maxi(0,before-amount)
	var healed=0
	if ef=="drain":
		var prior_hp=int(p.hp)
		p.hp=mini(int(p.maxHp),prior_hp+maxi(1,roundi((before-b.enemy.hp)*.4)))
		healed=int(p.hp)-prior_hp
	if ef=="lucid_restore":
		var lucid=restore_lucid(b,p,false,before-int(b.enemy.hp));healed=int(lucid.healed)
		tactical_feedback="LUCID RESTORATION · +"+str(healed)+" HP"+(" · DISORIENTATION CLEARED" if lucid.cleared else "")
	if ef=="symbiosis":
		if condition_get(b,b.enemy,true).get("kind","")=="colonized":
			healed=mini(int(p.maxHp-p.hp),maxi(1,ceili(float(p.maxHp)/4.0)));p.hp+=healed;tactical_feedback="SYMBIOSIS · RESTORATION"
		else:tactical_feedback="No colonized target; restoration unavailable"
	var recoil=0
	if strain:
		recoil=mini(int(p.hp),maxi(1,ceili(float(p.maxHp)/8.0)))
		p.hp-=recoil
	var hp_after_player=int(p.hp)
	var stage_feedback=apply_stage_effect(b,arg,p,b.enemy)
	var after=int(b.enemy.hp);var response:Dictionary
	if strain and p.hp==0:
		stage_clear(b,p);cancel_deferred(b,p,false)
		# No opponent attack after its target faints. If nobody remains, use
		# the same retreat/recovery path as other failures, including Rhea.
		var backup=g.party.find_custom(func(u):return int(u.hp)>0)
		if backup<0:
			response=resolve_active_faint(b,{"ok":true,"enemy_action":"none","enemy_damage":0})
			response.merge({"player_damage":before-after,"enemy_hp_after_player":after,"player_recoil":recoil,"player_hp_after_player":0},true)
			return response
		# A conscious partner carries the encounter forward; no XP or free
		# healing for the exhausted partner, even on a simultaneous KO.
		g.active=backup;mark_battle_participant(b,backup);b.status.guard=0;b.guard=false;b.observed=false;break_technique_chain(b)
		if b.has("calibration_step"):b.calibration_step=0
	if shifted:response=occupant_shift(b) if b.kind==Occupant.KIND else morrowcall_shift(b)
	elif int(b.get("phase",1))==1 and b.get("escalation",false) and not Bosses.profile(b).is_empty() and (b.enemy.hp==0 or carrier_phase_threshold(b)):
		response=shift_boss_phase(b,true)
	elif b.enemy.hp==0:learn(e.id,0 if b.get("episteme",false) else 1);response=advance_opponent(b)
	elif carrier_phase_threshold(b):response=shift_boss_phase(b)
	elif strain and p.hp==0:
		b.turn+=1;age_enemy_status(b);note("Strain exhausted the active partner. A conscious partner steps forward.")
		response={"ok":true,"enemy_action":"none","enemy_damage":0}
	else:response=finish_attack_turn(b,arg+(" · "+str(before-after)+" damage" if amount>0 else ""),ef in ["suppress","interrupt_charge"] or (b.kind=="boss" and ef=="observe" and carrier_protocol().count==3),announced,pre)
	response.player_damage=before-after;response.enemy_hp_after_player=after;response.player_healed=healed;response.player_hp_after_player=hp_after_player;response.player_recoil=recoil
	if not trait_caption.is_empty():tactical_feedback+=(" · " if not tactical_feedback.is_empty() else "")+trait_caption
	if not tactical_feedback.is_empty():response.tactical_feedback=tactical_feedback
	if not stage_feedback.is_empty():
		response.stage_feedback=stage_feedback
		response.stage_target="ally" if str(m.get("stage_effect","")) in ["raise_def","invert_negative"] else "enemy"
	return response
func portable_record()->PackedByteArray:
	return JSON.stringify({"native_version":1,"case":g}).to_utf8_buffer()
func stage_portable_record(bytes:PackedByteArray)->Dictionary:
	if bytes.is_empty() or bytes.size()>2*1024*1024:return {"ok":false,"reason":"Record is empty or exceeds the 2 MiB case limit."}
	var path="user://review-record-"+str(Time.get_ticks_usec())+".json"
	var f=FileAccess.open(path,FileAccess.WRITE)
	if f==null:return {"ok":false,"reason":"Unable to review this record."}
	f.store_buffer(bytes);f.close()
	var imported=get_script().new()
	var ok=imported.load_case(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if not ok:return {"ok":false,"reason":"Invalid or unsupported case record."}
	return {"ok":true,"case":imported.g.duplicate(true),"summary":str(imported.g.name)+" / "+str(imported.map_data().name)+" / "+str(imported.g.party.size())+" partner(s)"}
func commit_portable_record(staged:Dictionary,path=SAVE_PATH)->bool:
	if not staged.get("ok",false) or not staged.get("case") is Dictionary:return false
	var checked=stage_portable_record(JSON.stringify({"native_version":1,"case":staged.case}).to_utf8_buffer())
	if not checked.ok:return false
	var previous=g
	if FileAccess.file_exists(path):
		var backup=path+".pre-portable-import"
		if FileAccess.file_exists(backup):backup+="-"+str(Time.get_ticks_usec())
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path(backup))!=OK:return false
	g=checked.case
	if not save_case(path,true):g=previous;return false
	staff_runtime=AlderLife.initial(self) if g.map in AlderLife.MAPS else DirectorateStaff.initial(self)
	note("Portable record restored.");return true
func valid_ecology_record(c:Dictionary)->bool:
	if not Ecology.valid(c.ecology,habitats,data.maps) or not Population.valid(c.get("fieldPopulation"),data.maps,c.visited):return false
	# Relay follow-up species must not leak into old/pre-closure records.
	if str(c.get("deadAirChapter",{}).get("relay",{}).get("phase","idle"))!="closed":
		for region in c.ecology.regions.values():
			if region.observed.any(func(id):return id in ["AWE-099","AWE-100"]):return false
			if region.spawn is Dictionary and str(region.spawn.species) in ["AWE-099","AWE-100"]:return false
		if c.get("battle") is Dictionary and c.battle.get("habitat_spawn") is Dictionary and str(c.battle.habitat_spawn.species) in ["AWE-099","AWE-100"]:return false
		if c.get("dossierRecovered",[]).any(func(id):return id in ["AWE-099","AWE-100"]):return false
	if c.battle is Dictionary and c.battle.has("field_origin"):
		var k=c.battle.field_origin
		if not k is String or not k.begins_with(str(c.map)+":") or c.fieldPopulation.resolved.has(k):return false
		var p=Population.lookup(data.maps,k)
		if p.is_empty() or p.entity!=c.battle.enemy.id or c.battle.kind!="wild":return false
	for region in c.ecology.regions:
		if not c.flags.get("deployed",false) or not c.visited.has(region):return false
		for species in c.ecology.regions[region].observed:
			var record=c.research.get(species,{})
			if not record is Dictionary or not record.get("proof",{}) is Dictionary or not record.get("proof",{}).get("field_observation",false):return false
	if c.battle is Dictionary and c.battle.has("habitat_spawn"):
		if not habitats.has(c.map) or not c.ecology.regions.has(c.map) or c.battle.kind!="wild":return false
		var receipt=c.battle.habitat_spawn
		if not receipt is Dictionary or receipt.get("species")!=c.battle.enemy.id:return false
		var staged=c.ecology.duplicate(true);staged.regions[c.map].spawn=receipt;staged.regions[c.map].cooldown=0;staged.regions[c.map].steps=0
		if not Ecology.valid(staged,habitats,data.maps):return false
	if c.battle is Dictionary and str(c.battle.get("field_site","")).contains(":habitat-"):
		var b=c.battle;var region=c.ecology.regions.get(c.map,{})
		if not c.ecology.enabled or not habitats.has(c.map) or not Ecology.recordable(habitats[c.map],b.enemy.id) or region.get("spawn")!=null or int(region.get("cooldown",-1))!=int(habitats[c.map].cooldown_steps):return false
	return true
func valid_dead_air_record(c:Dictionary)->bool:
	if not c.get("observations") is Array or not c.get("flags") is Dictionary or not c.get("visited") is Array:return false
	var obs=c.observations
	for key in ["deadair-radio","deadair-log","deadair-grounded","deadair-sealed"]:
		if obs.count(key)>1:return false
	var outcomes=int(obs.has("deadair-grounded"))+int(obs.has("deadair-sealed"))
	if outcomes>1:return false
	var have_clue=obs.has("deadair-radio") or obs.has("deadair-log")
	if have_clue and (not c.flags.get("deadAirAccepted",false) or not c.visited.has("clearing")):return false
	if outcomes==0:return true
	if not c.get("research") is Dictionary:return false
	var research=c.research.get("AWE-037",{})
	if not research is Dictionary or not research.get("proof",{}) is Dictionary or not (research.get("level",0) is int or research.get("level",0) is float):return false
	return c.flags.get("deadAirAccepted",false) and c.flags.get("deadAirComplete",false) and c.visited.has("clearing") and obs.has("deadair-radio") and obs.has("deadair-log") and int(research.get("level",0))>=2 and (research.get("proof",{}).get("field_observation",false) or research.get("proof",{}).get("suppress",false))
func has_expanded_case_record(c:Dictionary)->bool:
	var obs=c.get("observations",[])
	if obs is Array and obs.any(func(id):return str(id).begins_with("deadair-")):return true
	var ecology=c.get("ecology",{})
	if not ecology is Dictionary or not ecology.get("regions",{}) is Dictionary:return false
	for map_id in ecology.get("regions",{}):
		if map_id in ["office","service","reservoir","archive","relay"]:return true
	return false
func save_case(path=SAVE_PATH,silent_conduit:bool=false)->bool:
	# Prepare optional receipts inside the save transaction, but never publish
	# until the authoritative native record's atomic rename succeeds.
	var old_metadata=g.get("conduit")
	var original=old_metadata.duplicate(true) if old_metadata is Dictionary else old_metadata
	if not Conduit.migrate_case(g,data):return false
	var pending:Dictionary={}
	if conduit!=null and path==conduit_save_path:
		pending=conduit.stage(g,data,silent_conduit)
		if not pending.is_empty() and not pending.get("invalid",false):
			if int(g.conduit.revision)<Conduit.MAX_COUNTER:g.conduit.revision=int(g.conduit.revision)+1
			if not pending.envelope.events.is_empty():g.conduit.lastEvents=pending.envelope.events.duplicate(true)
	if not _save_native(path):
		if original==null:g.erase("conduit")
		else:g.conduit=original
		return false
	if conduit!=null and path==conduit_save_path:conduit.accept(pending)
	return true

func _save_native(path)->bool:
	if not CastIntroductions.valid(g.get("castIntroductions")):return false
	if not Rules.field_traits_valid(g.get("battle")):return false
	if g.battle!=null and not Phenomena.regional_valid(g.battle,str(g.map)):return false
	if not OrdinaryHours.valid(g) or not AlderBasin.valid(g) or not AlderLife.valid(g) or not MeridianEvidence.valid(g) or not SwitchbackRefuge.valid(g) or not Interference.valid(g) or not DeadAirChapter.valid(g) or not crisis_comparison_history_valid(g) or not relay_warning_history_valid(g) or not meridian_visitor_history_valid(g) or not meridian_anchor_history_valid(g) or not meridian_oversight_history_valid(g):return false
	if not Personhood.valid_history(g.get("personhood"),personhood_definition,data):return false
	if not coherence_valid(g):return false
	if not valid_dead_air_record(g) or not valid_ecology_record(g) or not Specimens.valid(g) or not DirectExposure.valid(g,data) or not Interstice.valid(g,data,traversal_definitions) or not ReturnSpine.valid(g) or not AstralTopology.valid(g) or not DarkTopology.valid(g):return false
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if f==null:return false
	f.store_string(JSON.stringify({"native_version":1,"case":g}));f.flush();var write_result=f.get_error();f.close()
	if write_result!=OK:return false
	var from=ProjectSettings.globalize_path(path+".tmp");var to=ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		# New guest-room IDs are additive but old runtimes do not know them.
		# Keep the pre-expansion save byte-for-byte before its first upgrade.
		var existing=JSON.parse_string(FileAccess.get_file_as_string(path))
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("interference") and not FileAccess.file_exists(path+".pre-interference"):
			if DirAccess.copy_absolute(to,to+".pre-interference")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("conduit") and not FileAccess.file_exists(path+".pre-conduit"):
			if DirAccess.copy_absolute(to,to+".pre-conduit")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and has_expanded_case_record(g) and not has_expanded_case_record(existing.case) and not FileAccess.file_exists(path+".pre-case-recovery"):
			if DirAccess.copy_absolute(to,to+".pre-case-recovery")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("coherence") and not FileAccess.file_exists(path+".pre-field-studies"):
			if DirAccess.copy_absolute(to,to+".pre-field-studies")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("ecology") and not FileAccess.file_exists(path+".pre-habitat-ecology"):
			if DirAccess.copy_absolute(to,to+".pre-habitat-ecology")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("returnSpine") and not FileAccess.file_exists(path+".pre-return-spine"):
			if DirAccess.copy_absolute(to,to+".pre-return-spine")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("vestibule") and not FileAccess.file_exists(path+".pre-vestibule"):
			if DirAccess.copy_absolute(to,to+".pre-vestibule")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("liminalChapter") and not FileAccess.file_exists(path+".pre-liminal-chapters"):
			if DirAccess.copy_absolute(to,to+".pre-liminal-chapters")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("realmChoices") and not FileAccess.file_exists(path+".pre-realm-levels"):
			if DirAccess.copy_absolute(to,to+".pre-realm-levels")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("rheaMotivation") and not FileAccess.file_exists(path+".pre-return-relation"):
			if DirAccess.copy_absolute(to,to+".pre-return-relation")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("lastCall") and not FileAccess.file_exists(path+".pre-last-call"):
			if DirAccess.copy_absolute(to,to+".pre-last-call")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("countyLayoutSchema") and not FileAccess.file_exists(path+".pre-county-layout"):
			if DirAccess.copy_absolute(to,to+".pre-county-layout")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("worldLayoutSchema") and not FileAccess.file_exists(path+".pre-world-layout"):
			if DirAccess.copy_absolute(to,to+".pre-world-layout")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("witnessCase") and not FileAccess.file_exists(path+".pre-guest-rooms"):
			if DirAccess.copy_absolute(to,to+".pre-guest-rooms")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("closingChoice") and not FileAccess.file_exists(path+".pre-convergence-climax"):
			if DirAccess.copy_absolute(to,to+".pre-convergence-climax")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("antechamber") and not FileAccess.file_exists(path+".pre-antechamber"):
			if DirAccess.copy_absolute(to,to+".pre-antechamber")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("recordingTrial") and not FileAccess.file_exists(path+".pre-recording-trial"):
			if DirAccess.copy_absolute(to,to+".pre-recording-trial")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("midpointChoice") and not FileAccess.file_exists(path+".pre-midpoint"):
			if DirAccess.copy_absolute(to,to+".pre-midpoint")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("labIntro") and not FileAccess.file_exists(path+".pre-lab-intro"):
			if DirAccess.copy_absolute(to,to+".pre-lab-intro")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("elevatorEvent") and not FileAccess.file_exists(path+".pre-elevator"):
			if DirAccess.copy_absolute(to,to+".pre-elevator")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("attachmentTrial") and not FileAccess.file_exists(path+".pre-attachment-trial"):
			if DirAccess.copy_absolute(to,to+".pre-attachment-trial")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("orientationEvent") and not FileAccess.file_exists(path+".pre-interactive-prologue"):
			if DirAccess.copy_absolute(to,to+".pre-interactive-prologue")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("rheaCase") and not FileAccess.file_exists(path+".pre-rhea-case"):
			if DirAccess.copy_absolute(to,to+".pre-rhea-case")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("traversal") and not FileAccess.file_exists(path+".pre-traversal"):
			if DirAccess.copy_absolute(to,to+".pre-traversal")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("encounterSchema") and not FileAccess.file_exists(path+".pre-encounter-parties"):
			if DirAccess.copy_absolute(to,to+".pre-encounter-parties")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("caseTheories") and not FileAccess.file_exists(path+".pre-case-theories"):
			if DirAccess.copy_absolute(to,to+".pre-case-theories")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("rituals") and not FileAccess.file_exists(path+".pre-artifacts"):
			if DirAccess.copy_absolute(to,to+".pre-artifacts")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("battleSchema") and not FileAccess.file_exists(path+".pre-battle-rules"):
			if DirAccess.copy_absolute(to,to+".pre-battle-rules")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("progressionSchema") and not FileAccess.file_exists(path+".pre-resonance"):
			if DirAccess.copy_absolute(to,to+".pre-resonance")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and int(existing.case.get("progressionSchema",0))<2 and not FileAccess.file_exists(path+".pre-partner-signatures"):
			if DirAccess.copy_absolute(to,to+".pre-partner-signatures")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and not existing.case.has("supplies") and not FileAccess.file_exists(path+".pre-field-kit"):
			if DirAccess.copy_absolute(to,to+".pre-field-kit")!=OK:return false
		if existing is Dictionary and existing.get("case") is Dictionary and existing.case.get("flags") is Dictionary and not existing.case.flags.get("astralAccess",false) and flag("astralAccess") and not FileAccess.file_exists(path+".pre-astral"):
			if DirAccess.copy_absolute(to,to+".pre-astral")!=OK:return false
		DirAccess.copy_absolute(to,to+".previous")
	return DirAccess.rename_absolute(from,to)==OK
func load_case(path=SAVE_PATH)->bool:
	if not FileAccess.file_exists(path):return false
	var decoder=JSON.new()
	if decoder.parse(FileAccess.get_file_as_string(path))!=OK:return false
	var v=decoder.data
	if not v is Dictionary or v.get("native_version")!=1 or not v.get("case") is Dictionary:return false
	var c=v.case
	# Older records omit appearance and keep the original sprite until a
	# player explicitly opens the creator. Malformed optional data is rejected.
	if c.has("recruitAppearance"):
		if not RecruitAppearance.valid(c.recruitAppearance):return false
		c.recruitAppearance=RecruitAppearance.normalize(c.recruitAppearance)
	if not c.has("difficulty"):c.difficulty="Standard"
	if not c.difficulty is String or not Difficulty.MODES.has(c.difficulty):return false
	if not c.has("supplies"):c.supplies=INITIAL_SUPPLIES.duplicate(true)
	if not c.supplies is Dictionary or c.supplies.size()!=SUPPLIES.size():return false
	for id in SUPPLIES:
		var quantity=c.supplies.get(id)
		if not (quantity is int or quantity is float) or quantity<0 or quantity>99 or quantity!=int(quantity):return false
		c.supplies[id]=int(quantity)
	if not c.has("annexProgress"):c.annexProgress=0
	if not c.has("annexChoice"):c.annexChoice=null
	if not c.has("relayArray"):c.relayArray=null
	if not c.has("fieldCorrelation"):c.fieldCorrelation={"links":{},"filed":false}
	if not c.has("witnessCase"):c.witnessCase={"offered":false,"choice":null,"reported":false}
	if not data.maps.has(c.get("map")) or not c.get("party") is Array or not c.get("flags") is Dictionary:return false
	# Migration is additive, with a stable seed for old records and no inferred observations.
	if not c.has("ecology"):c.ecology=Ecology.fresh(1+posmod(str(c.get("name","Recruit")).hash()+str(c.get("steps",0)).hash(),Ecology.MOD-1))
	var ecology=Ecology.normalized(c.ecology,habitats,data.maps)
	if not ecology.is_empty():
		for region in ecology.regions:
			var sight=ecology.regions[region].spawn
			if sight is Dictionary and not Ecology.eligible(habitats[region],str(sight.species)):
				ecology.regions[region].spawn=null;ecology.regions[region].steps=0;ecology.regions[region].cooldown=0
	if ecology.is_empty():return false
	c.ecology=ecology
	if not c.has("fieldPopulation"):c.fieldPopulation=Population.fresh()
	if not c.has("astralTopology"):c.astralTopology=AstralTopology.fresh(not c.flags.get("astralAccess",false))
	if not c.has("darkTopology"):
		# A save on Last Street has not yet committed the old chapter topology.
		# Migrate it forward; retain established routes only once the old claims room
		# or station was visited, so no player needs to repeat already earned events.
		var prior_dark=c.get("visited",[])
		var route_started=prior_dark is Array and prior_dark.any(func(id):return id in ["dark_lost_property","dark_station","dark_platform"])
		c.darkTopology=DarkTopology.fresh(not c.flags.get("darkAccess",false) or (not route_started and not c.flags.get("darkFiled",false)))
	if not c.has("traversal"):c.traversal={}
	if not c.get("rituals",{}) is Dictionary or not Traversal.valid(traversal_definitions,c.traversal,data,c.get("rituals",{}),c.flags):return false
	if not c.has("antechamber"):c.antechamber="unseen"
	if not c.antechamber is String or not c.antechamber in ["unseen","open","filed"]:return false
	if not c.has("lastCall"):c.lastCall=LastCall.fresh()
	if not LastCall.valid(c):return false
	var m=data.maps[c.map];var pos=Vector2i(int(c.get("x",-1)),int(c.get("y",-1)))
	if m.has("memetic_bridge_cells") and not c.get("observations",[]).has("memetic_commit_interior") and m.memetic_bridge_cells.any(func(cell):return Vector2i(int(cell[0]),int(cell[1]))==pos):return false
	# Old positions can land on a newly constructed partition. A migration is
	# permitted only at exactly one of those authored former walkable cells;
	# arbitrary invalid legacy coordinates and unknown schemas are still rejected.
	var old_layout=not c.has("worldLayoutSchema")
	if not old_layout and (not c.worldLayoutSchema in [1,1.0]):return false
	if old_layout and m.get("reconstruction",[]).any(func(row):return row.cells.any(func(cell):return Vector2i(int(cell[0]),int(cell[1]))==pos)):
		var legal:Vector2i=Vector2i(-1,-1);var best=9999
		for y in range(int(m.height)):
			for x in range(int(m.width)):
				if not m.walk[y*int(m.width)+x] or m.points.any(func(p):return int(p.x)==x and int(p.y)==y) or m.doors.any(func(p):return int(p.x)==x and int(p.y)==y):continue
				var distance=absi(x-pos.x)+absi(y-pos.y)
				if distance<best:best=distance;legal=Vector2i(x,y)
		if legal.x<0:return false
		pos=legal;c.x=pos.x;c.y=pos.y
	c.worldLayoutSchema=1
	# Only exact former walkable cells/now-physical entrances of the verified
	# older topology migrate. Unknown schemas and arbitrary invalid cells fail.
	var old_county=not c.has("countyLayoutSchema")
	if not old_county and c.countyLayoutSchema not in [1,1.0]:return false
	if old_county and m.has("countyLayout"):
		var county=m.countyLayout
		var newly_blocked=county.formerWalkable.any(func(cell):return Vector2i(int(cell[0]),int(cell[1]))==pos)
		var newly_door=m.doors.any(func(row):return Vector2i(int(row.x),int(row.y))==pos)
		if newly_blocked or newly_door:
			var nearest=Vector2i(-1,-1);var distance=9999
			for y in range(int(m.height)):
				for x in range(int(m.width)):
					if not m.walk[y*int(m.width)+x] or m.points.any(func(q):return int(q.x)==x and int(q.y)==y) or m.doors.any(func(q):return int(q.x)==x and int(q.y)==y):continue
					var k=absi(x-pos.x)+absi(y-pos.y)
					if k<distance:distance=k;nearest=Vector2i(x,y)
			if nearest.x<0:return false
			pos=nearest;c.x=pos.x;c.y=pos.y
	c.countyLayoutSchema=1
	if pos.x<0 or pos.y<0 or pos.x>=m.width or pos.y>=m.height or (not m.walk[pos.y*int(m.width)+pos.x] and not Traversal.extra_cell(traversal_definitions,c.traversal,str(c.map),pos) and not LastCall.extra_cell(c,str(c.map),pos) and not AstralTopology.extra_cell(c,str(c.map),pos) and not DarkTopology.extra_cell(c,str(c.map),pos) and not (c.map=="guest12" and c.antechamber in ["open","filed"] and pos==Vector2i(14,3))):return false
	if not c.get("observations") is Array or not c.get("evidence") is Array or not c.get("visited") is Array:return false
	if c.antechamber!="unseen" and (not c.flags.get("deployed",false) or c.party.is_empty() or not c.observations.has(antechamber_definition.meal) or not c.observations.has(antechamber_definition.bird)):return false
	if not c.has("recordingTrial"):c.recordingTrial=RecordingTrial.fresh()
	if not RecordingTrial.valid(c.recordingTrial,c.observations,recording_definition) or (c.recordingTrial.stage!="unseen" and not c.flags.get("deployed",false)):return false
	if c.get("decision")!=null and not climax_definition.options.any(func(o):return o.id==c.decision):return false
	if c.flags.get("securedSanctuary",false) and (not c.flags.get("resolved",false) or c.get("decision")!="secure"):return false
	if not c.has("closingChoice"):c.closingChoice=null
	if c.closingChoice!=null and (not c.closingChoice is String or not climax_definition.responses.has(c.closingChoice) or not c.flags.get("certification",false)):return false
	if not c.has("liminalChapter"):c.liminalChapter=Liminal.legacy()
	if not Liminal.valid(c):return false
	if not c.has("returnSpine"):c.returnSpine=ReturnSpine.fresh(not c.flags.get("certification",false) and not c.flags.get("astralAccess",false))
	if not ReturnSpine.valid(c) or not AstralTopology.valid(c) or not DarkTopology.valid(c):return false
	if not c.has("midpointChoice"):c.midpointChoice=null
	if c.midpointChoice!=null and (not c.midpointChoice is String or not midpoint_definition.choices.has(c.midpointChoice) or not c.flags.get("deployed",false) or not c.flags.get("roomAccess",false)):return false
	if not c.has("labIntro"):c.labIntro="legacy" if not c.party.is_empty() or c.flags.get("training",false) else "unseen"
	if not c.labIntro is String or not c.labIntro in ["unseen","pending","seen","legacy"] or (c.labIntro=="pending" and (c.map!="lab" or not c.party.is_empty() or not c.flags.get("orientation",false))):return false
	if not c.has("elevatorEvent"):c.elevatorEvent={"stage":"legacy" if c.map!="reception" or c.flags.get("orientation",false) else "unseen","observations":[]}
	if not ElevatorTransit.valid(c.elevatorEvent,elevator_definition,str(c.map),c.flags):return false
	if not c.has("attachmentTrial"):c.attachmentTrial="unseen"
	if not AttachmentTrial.valid(c.attachmentTrial,c.observations,attachment_definition,str(c.map)):return false
	if c.flags.get("carrierSeparated",false) and (not c.flags.get("boss",false) or c.attachmentTrial!="filed" or c.recordingTrial.stage!="filed" or c.antechamber!="filed"):return false
	for id in c.observations:
		if not data.environmentStories.has(id):return false
		if VESTIGIA_RECORDS.has(id) and not vestigia_gate(VESTIGIA_RECORDS[id],c):return false
	if not valid_dead_air_record(c) or not crisis_comparison_history_valid(c) or not relay_warning_history_valid(c) or not meridian_visitor_history_valid(c) or not meridian_anchor_history_valid(c) or not meridian_oversight_history_valid(c):return false
	if not valid_correlation(c) or not valid_witness(c) or not Aftercare.valid(c,aftercare_definition) or not Reception.valid(c) or not StarterContact.valid(c):return false
	if not c.has("realmChoices"):c.realmChoices={"astral":"legacy" if c.flags.get("astralFiled",false) else null,"dark":null}
	if not c.realmChoices is Dictionary or c.realmChoices.size()!=2 or not c.realmChoices.has("astral") or not c.realmChoices.has("dark"):return false
	if c.realmChoices.astral not in [null,"legacy","listen","return"] or c.realmChoices.dark not in [null,"silence","confront"]:return false
	if (str(c.map).begins_with("astral") or c.visited.any(func(v):return str(v).begins_with("astral")) or c.flags.get("astralWest",false) or c.flags.get("astralEast",false)) and not c.flags.get("astralAccess",false):return false
	if (str(c.map).begins_with("dark_") or c.visited.any(func(v):return str(v).begins_with("dark_"))) and not c.flags.get("darkAccess",false):return false
	if c.flags.get("darkAccess",false) and not c.flags.get("deployed",false):return false
	if bool(c.flags.get("astralLamps",false))!=(bool(c.flags.get("astralLampWest",false)) and bool(c.flags.get("astralLampEast",false))):return false
	for row in [["astralLampWest","astral-approach-west","astral_approach"],["astralLampEast","astral-approach-east","astral_approach"],["darkPhone","dark-phone","dark_street"],["darkTicket","dark-ticket","dark_street"],["darkBoard","dark-board","dark_station"],["darkSignal","dark-signal","dark_platform"]]:
		if c.flags.get(row[0],false) and (not c.observations.has(row[1]) or not c.visited.has(row[2])):return false
	if c.flags.get("darkJune",false) and not c.visited.has("dark_station"):return false
	if c.flags.get("astralFiled",false) and c.realmChoices.astral==null:c.realmChoices.astral="legacy"
	if (c.realmChoices.astral!=null)!=bool(c.flags.get("astralFiled",false)) or (c.realmChoices.dark!=null)!=bool(c.flags.get("darkFiled",false)):return false
	if c.realmChoices.astral not in [null,"legacy"] and not c.visited.has("astral_vault"):return false
	if c.flags.get("darkFiled",false) and (not c.visited.has("dark_platform") or not c.flags.get("darkBoard",false) or not c.flags.get("darkJune",false)):return false
	if c.realmChoices.dark=="silence" and not c.flags.get("darkSignal",false):return false
	if c.flags.get("darkReunited",false) and (not c.flags.get("darkFiled",false) or (not c.returnSpine.dark_exit and not c.visited.has("expedition"))):return false
	if c.flags.get("astralAccess",false) and not c.flags.get("deployed",false):return false
	if c.flags.get("astralFiled",false) and (not c.flags.get("astralWest",false) or not c.flags.get("astralEast",false)):return false
	var flags=c.flags;var progress=int(c.annexProgress)
	if progress<0 or progress>3 or bool(flags.get("annexSolved",false))!=(progress==3) or (progress>0 and not flags.get("annexInscription",false)) or (flags.get("annexInscription",false) and not flags.get("annexAccess",false)) or (flags.get("annexWitness",false) and not flags.get("annexSolved",false)) or (flags.get("annexRecorded",false) and not ["file","protect"].has(c.annexChoice)):return false
	if c.relayArray!=null:
		var a=c.relayArray
		if not a is Dictionary or not a.get("phases") is Array or a.phases.size()!=3 or not a.get("solved") is bool or not a.get("claimed") is bool:return false
		var match_count=0
		for i in range(3):
			if float(a.phases[i])!=int(a.phases[i]) or int(a.phases[i])<0 or int(a.phases[i])>2:return false
			if int(a.phases[i])==int(data.relayTarget[i]):match_count+=1
		if a.solved!=(match_count==3) or (a.claimed and not a.solved):return false
	if not c.get("reserve") is Array:return false
	for u in c.party+c.reserve:
		if not u is Dictionary or not data.units.has(u.get("id")) or not u.get("moves") is Array or not u.get("pp") is Dictionary:return false
		for k in ["level","hp","maxHp","xp"]:
			var value=u.get(k)
			if not (value is int or value is float) or value!=int(value) or value<0:return false
			u[k]=int(value)
		if u.level<1 or u.level>Progression.MAX_LEVEL or u.maxHp<1 or u.hp>u.maxHp:return false
		for name in u.moves:
			if not data.moves.has(name) or name=="Strain":return false
		for name in u.pp:
			var value=u.pp[name]
			if not data.moves.has(name) or name=="Strain" or not (value is int or value is float) or value!=int(value) or value<0 or value>int(data.moves[name].get("pp",99)):return false
			u.pp[name]=int(value)
		Progression.reconcile(data,u)
		Progression.reconcile_equipped(data,u)
		if not Progression.valid_equipped(data,u):return false
	if not Specimens.migrate(c):return false
	var assigned=TrainerCircuit.assignment(c,data)
	if not assigned.is_empty():
		for k in ["starterPartner","valePartner"]:
			if c.has(k) and c[k] not in data.starters:return false
		if c.has("starterPartner") and c.starterPartner!=assigned.player:return false
		if c.has("valePartner") and c.valePartner!=assigned.vale:return false
		c.starterPartner=assigned.player;c.rivalPartner=assigned.rhea;c.valePartner=assigned.vale

	if not c.has("directExposure"):c.directExposure=DirectExposure.fresh()
	if not DirectExposure.valid(c,data):return false
	if not Interstice.valid(c,data,traversal_definitions):return false
	# Older deployed records unlock the existing relation without replaying training.
	if Interstice.cleared(c):c.vestibule.unlocked=true
	var legacy_share=not c.has("xpShare")
	if legacy_share:c.xpShare=false
	if not c.xpShare is bool:return false
	c.progressionSchema=2
	if c.battle!=null:
		var b=c.battle
		if not b is Dictionary or not b.get("enemy") is Dictionary or not (data.entities.has(b.enemy.get("id")) or Morrow.unique(str(b.enemy.get("id","")))):return false
		if not Morrow.encounter_valid(b) or not Occupant.valid(b):return false
		if b.has("arsenal") and not b.arsenal is bool:return false
		if b.has("episteme") and not b.episteme is bool:return false
		if b.has("tactical_switch") and (not b.tactical_switch is bool or not b.tactical_switch or b.kind!="rival_rematch"):return false
		if b.has("last_switch_turn"):
			var turn_value=b.last_switch_turn
			if not b.get("tactical_switch",false) or not (turn_value is int or turn_value is float) or turn_value!=int(turn_value) or turn_value<0 or turn_value>int(b.turn):return false
			b.last_switch_turn=int(turn_value)

		if b.has("adversary") and not b.adversary is bool:return false
		if b.has("convergence_signatures") and (not b.convergence_signatures is bool or not b.convergence_signatures or b.kind!="wild" or not b.has("conditions")):return false
		if b.has("convergence_signature_revision"):
			var revision=b.convergence_signature_revision
			if not (revision is int or revision is float) or revision!=2 or not b.get("convergence_signatures",false) or b.kind!="wild":return false
			b.convergence_signature_revision=2
		if b.has("family_signature_revision"):
			var family_revision=b.family_signature_revision
			if not (family_revision is int or family_revision is float) or family_revision!=1 or b.kind!="wild" or not b.has("conditions") or not b.get("convergence_signatures",false):return false
			b.family_signature_revision=1
		if not Rules.field_traits_valid(b):return false
		if b.has("field_traits_revision"):b.field_traits_revision=int(b.field_traits_revision)
		if b.has("species_stats_revision"):
			var profile_revision=b.species_stats_revision
			if not (profile_revision is int or profile_revision is float) or profile_revision!=1:return false
			b.species_stats_revision=1
		if b.has("field_until"):
			var until=b.field_until
			if not b.has("initiative") or not (until is int or until is float) or until!=int(until) or until<0 or until>int(b.turn)+3:return false
			b.field_until=int(until)
		if b.has("initiative") and (not b.initiative is bool or not b.initiative or not b.has("accuracy_seed")):return false
		if b.has("accuracy_seed"):
			var seed=b.accuracy_seed
			if not (seed is int or seed is float) or seed!=int(seed) or seed<0 or seed>2147483647 or not b.has("conditions"):return false
			if not b.get("enemy_last_move") is String or (not str(b.enemy_last_move).is_empty() and not data.moves.has(b.enemy_last_move)):return false
			b.accuracy_seed=int(seed)
		elif b.has("enemy_last_move"):return false
		if b.has("conditions"):
			var cond=b.conditions
			if not cond is Dictionary or cond.size()!=2 or not cond.get("major") is Dictionary or not cond.get("drowse_until") is Dictionary:return false
			var allowed_keys=[]
			for partner in c.party:allowed_keys.append("player:"+str(partner.specimen_id))
			if not b.get("enemy_queue",[]) is Array:return false
			for opponent in [b.enemy]+b.get("enemy_queue",[]):
				if not opponent is Dictionary:return false
				var cid=opponent.get("combat_id","")
				if not cid is String or not cid.begins_with("opponent") or cid.length()>20 or allowed_keys.has("enemy:"+cid):return false
				allowed_keys.append("enemy:"+cid)
			for key in cond.major:
				if key not in allowed_keys or not Rules.condition_valid(cond.major[key],int(b.turn)):return false
			for key in cond.drowse_until:
				var value=cond.drowse_until[key]
				if key not in allowed_keys or not (value is int or value is float) or value!=int(value) or value<0 or value>int(b.turn)+3:return false
			if b.has("stages"):
				if not b.has("initiative") or not b.kind in ["wild","rival_rematch","rival"] or not b.stages is Dictionary:return false
				for key in b.stages:
					if key not in allowed_keys or not Rules.stage_record_valid(b.stages[key]):return false
			if b.has("deferred"):
				if not b.has("accuracy_seed") or not b.deferred is Dictionary:return false
				for key in b.deferred:
					if key not in allowed_keys or not Rules.deferred_valid(b.deferred[key],int(b.turn)):return false
		elif b.has("deferred") or b.has("stages"):return false
		if not Phenomena.valid(b,str(c.map)) or not Phenomena.regional_valid(b,str(c.map)):return false
		if b.has("regional_tactics_revision"):b.regional_tactics_revision=1
		var member_ids=c.party.map(func(u):return str(u.specimen_id))
		if legacy_share and not b.has("xp_members") and not b.has("xp_participants") and not b.has("xp_share"):
			b.xp_members=member_ids.duplicate();b.xp_participants=[];b.xp_share=false
		if not b.get("xp_members") is Array or b.xp_members!=member_ids or not b.get("xp_participants") is Array or not b.get("xp_share") is bool or b.xp_share!=c.xpShare:return false
		var seen_participants=[]
		for sid in b.xp_participants:
			if not sid is String or not member_ids.has(sid) or seen_participants.has(sid):return false
			seen_participants.append(sid)
		var guardian_place_ok=(c.map=="astral_tribunal" and AstralTopology.guardian_open(c)) if AstralTopology.active(c) else c.map=="astral"
		if b.kind=="astral_guardian" and (not guardian_place_ok or b.enemy.id!="AWE-110" or not b.get("trainer",false) or not c.liminalChapter.lens or c.liminalChapter.guardian!=null or not c.flags.get("astralWest",false) or not c.flags.get("astralEast",false)):return false
		if b.kind=="dark_guardian" and DarkTopology.active(c) and (c.map!="dark_platform" or not DarkTopology.ready(c) or not c.darkTopology.intervention.is_empty() or b.enemy.id!="AWE-039" or not b.get("trainer",false) or c.flags.get("darkFiled",false)):return false
		if b.has("calibration_step"):
			var stage=b.calibration_step
			if b.kind!="training" or c.map!="lab" or not b.get("trainer",false) or b.enemy.id not in ["AWE-010",str(c.get("valePartner",""))] or c.flags.get("training",false):return false
			if not (stage is int or stage is float) or stage!=int(stage) or stage<0 or stage>3 or int(b.get("turn",0))<int(stage):return false
			if (stage>=1 and not b.get("observed",false)) or (stage>=2 and not b.get("synced",false)) or (stage>=3 and not b.get("guard",false)):return false
			b.calibration_step=int(stage)
		if not b.has("difficulty"):b.difficulty=c.difficulty
		if b.difficulty!=c.difficulty:return false
		if not b.has("recent_repeat"):b.recent_repeat=false
		if not b.recent_repeat is bool:return false
		if not b.has("status"):
			b.status=Rules.STATUSES.duplicate(true)
			b.status.guard=1 if b.get("guard",false) else 0
			b.status.suppression=1 if b.get("suppressed",false) else 0
			b.status.fear=1 if b.get("feared",false) else 0
			b.status.mark=1 if b.get("marked",false) else 0
		if not b.status is Dictionary or b.status.size()!=Rules.STATUSES.size():return false
		for k in Rules.STATUSES:
			var value=b.status.get(k)
			if not (value is int or value is float) or value!=int(value) or value<0 or value>2:return false
			b.status[k]=int(value)
		if not b.has("first_hits"):b.first_hits=[int(c.active)] if int(b.get("turn",0))>0 else []
		if not b.first_hits is Array:return false
		if not b.has("enemy_queue"):b.enemy_queue=[];b.opponent_count=1;b.opponent_index=0;b.defeated=[]
		if not b.get("enemy_queue") is Array or not b.get("defeated") is Array:return false
		var count=b.get("opponent_count");var index=b.get("opponent_index")
		if not (count is int or count is float) or not (index is int or index is float) or count!=int(count) or index!=int(index) or count<1 or count>6 or index<0 or index>=count:return false
		if b.enemy_queue.size()+int(index)+1!=int(count) or b.defeated.size()!=int(index):return false
		for u in b.enemy_queue:
			if not u is Dictionary or not data.units.has(u.get("id")) or not u.get("moves") is Array or not u.get("pp") is Dictionary:return false
			if not (u.get("hp") is int or u.get("hp") is float) or not (u.get("maxHp") is int or u.get("maxHp") is float) or u.hp<=0 or u.hp>u.maxHp:return false
		for id in b.defeated:
			if not data.units.has(id):return false
		b.opponent_count=int(count);b.opponent_index=int(index)
		if not b.has("phase"):b.phase=1;b.phase_cap=2 if b.kind=="boss" else 1
		if not (b.phase is int or b.phase is float) or not (b.phase_cap is int or b.phase_cap is float) or b.phase!=int(b.phase) or b.phase_cap!=int(b.phase_cap):return false
		if b.has("escalation") and (not b.escalation is bool or not b.escalation or Bosses.profile(b).is_empty()):return false
		if b.has("boss_tactics") and (not b.boss_tactics is bool or not b.boss_tactics or not b.get("escalation",false) or not b.get("boss_opening") is bool):return false
		if b.has("boss_opening") and not b.get("boss_tactics",false):return false
		var expected_cap=3 if b.kind in ["morrowcall",Occupant.KIND] else 2 if b.kind=="boss" or b.get("escalation",false) else 1
		if int(b.phase)<1 or int(b.phase)>int(b.phase_cap) or int(b.phase_cap)!=expected_cap:return false
		b.phase=int(b.phase);b.phase_cap=int(b.phase_cap)
		# Modern supervised evaluations were admitted with native initiative
		# and the tactical controller. Restore that mode, including cases
		# already re-saved by the earlier normalizer that dropped the flag.
		# Historical pre-initiative rival records retain their original mode.
		var modern_evaluation=b.kind=="rival" and (b.get("modern",false)==true or b.get("initiative",false)==true)
		b.modern=modern_evaluation or b.kind in ["rival_rematch","morrowcall",Occupant.KIND] or (b.kind=="boss" and b.phase==2) or (b.get("escalation",false) and b.kind!="boss")
	c.battleSchema=1;c.encounterSchema=1
	if not c.has("rituals"):c.rituals={}
	if not c.rituals is Dictionary:return false
	for id in c.rituals:
		if not Artifacts.ITEMS.has(id):return false
		var d=Artifacts.ITEMS[id];var record=c.rituals[id]
		if not Artifacts.valid(record,d) or not c.flags.get("training",false) or not c.observations.has(d.point) or (d.get("requires_orientation_debrief",false) and c.get("orientationDebrief")==null):return false
		if id=="key":
			if not c.flags.get("deployed",false) or not c.evidence.has("clerk") or not c.evidence.has("register") or int(record.step)<1:return false
			if int(record.step)>=2 and (not c.observations.has("key-staff-hatch") or not c.visited.has("hall")):return false
			if record.bound!=c.observations.has("key-return-relation") or record.traced!=c.traversal.has("staff-passage"):return false
			if c.observations.has("key-staff-ledger") and not record.traced:return false
			if record.traced:
				var proof=c.research.get("AWE-022",{})
				if not proof is Dictionary or not proof.get("proof",{}) is Dictionary or not proof.get("proof",{}).get("return_relation",false):return false
		elif record.traced and (not c.flags.get("deployed",false) or not c.flags.get(d.target_flag,false)):return false
		record.step=int(record.step)
	if not c.rituals.has("key") and (c.observations.has("key-return-relation") or c.observations.has("key-staff-ledger")):return false
	if not c.has("caseTheories"):c.caseTheories={}
	if not c.caseTheories is Dictionary:return false
	for id in c.caseTheories:
		if not case_definitions.cases.has(id) or not Cases.valid_record(case_definitions.cases[id],c.caseTheories[id],c.evidence):return false
		c.caseTheories[id].revision=int(c.caseTheories[id].revision)
	if not c.has("ordinaryHours"):c.ordinaryHours=OrdinaryHours.fresh()
	if not c.has("alderBasin"):c.alderBasin=AlderBasin.fresh()
	if not c.has("interference"):c.interference=Interference.fresh()
	if not c.has("deadAirChapter"):c.deadAirChapter=DeadAirChapter.fresh()
	if c.deadAirChapter is Dictionary and not c.deadAirChapter.has("relay"):c.deadAirChapter.relay=Relay06.fresh()
	if not OrdinaryHours.valid(c) or not AlderBasin.valid(c) or not AlderLife.valid(c) or not MeridianEvidence.valid(c) or not SwitchbackRefuge.valid(c) or not Interference.valid(c) or not DeadAirChapter.valid(c):return false
	for trial in TrainerCircuit.TRIALS:
		var key="trainer_"+str(trial.id)
		if c.flags.has(key) and (not c.flags[key] is bool or (c.flags[key] and not TrainerCircuit.gate(c,trial.id))):return false
	if c.battle!=null and c.battle.has("trainer_trial"):
		var challenge=TrainerCircuit.profile(str(c.battle.trainer_trial))
		if challenge.is_empty() or c.battle.kind!="rival_rematch" or not c.battle.trainer or c.map!=challenge.map or not TrainerCircuit.gate(c,challenge.id) or c.flags.get("trainer_"+challenge.id,false) or int(c.battle.opponent_count)!=challenge.partners.size()+1:return false
		var expected=TrainerCircuit.roster_for(c,data,challenge)
		var remaining=expected.duplicate(true)
		for defeated_id in c.battle.defeated:
			var found=remaining.filter(func(row):return row[0]==defeated_id)
			if found.size()!=1:return false
			remaining.erase(found[0])
		for opponent in [c.battle.enemy]+c.battle.enemy_queue:
			var item=[str(opponent.id),int(opponent.level)]
			if not remaining.has(item):return false
			remaining.erase(item)
		if not remaining.is_empty():return false


	if not c.has("fieldReadings"):c.fieldReadings={}
	if not valid_field_readings(c) or not valid_ecology_record(c):return false
	if c.flags.has("trainingCalibrated") and (not c.flags.trainingCalibrated is bool or (c.flags.trainingCalibrated and not c.flags.get("training",false))):return false
	if not c.has("rheaEvaluation"):c.rheaEvaluation="legacy" if c.flags.get("rival",false) else null
	if not c.has("rheaMotivation"):c.rheaMotivation=null
	if c.rheaEvaluation!=null and (not c.rheaEvaluation is String or c.rheaEvaluation not in ["legacy","won","lost"] or not c.flags.get("rival",false)):return false
	if c.rheaMotivation!=null and (not c.rheaMotivation is String or not rhea_personal_definition.choices.has(c.rheaMotivation) or not c.flags.get("rival",false) or not c.flags.get("training",false)):return false
	if not c.has("rheaCase"):c.rheaCase={"offered":false,"found":false,"choice":null}
	var r=c.rheaCase
	if not r is Dictionary or r.size()!=3 or not r.get("offered") is bool or not r.get("found") is bool or not r.has("choice"):return false
	if (r.offered or r.found) and not c.flags.get("deployed",false):return false
	if r.choice!=null and (not r.offered or not r.found or not rhea_definition.responses.has(r.choice)):return false
	if not ReceiverTrace.valid(c):return false
	if not c.has("orientationDebrief"):c.orientationDebrief=null
	if not Orientation.valid(orientation_definition,c.orientationDebrief,c.flags,c.observations):return false
	if not c.has("orientationEvent"):c.orientationEvent=InteractivePrologue.legacy() if c.flags.get("orientation",false) else InteractivePrologue.fresh()
	# An old fixture or imported case with established clearance is not forced to replay orientation.
	if c.flags.get("orientation",false) and c.orientationEvent is Dictionary and c.orientationEvent.get("stage")=="unseen":c.orientationEvent=InteractivePrologue.legacy()
	if not InteractivePrologue.valid(c.orientationEvent,interactive_prologue_definition,c.flags,c.observations):return false
	if not c.has("dossierRecovered"):c.dossierRecovered=[]
	if not SpecimenArchive.valid_history(c.dossierRecovered,dossier_definition):return false
	if not c.has("personhood"):c.personhood=Personhood.fresh()
	if not Personhood.valid_history(c.personhood,personhood_definition,data):return false
	if not c.has("coherence"):c.coherence=CoherenceLedger.empty()
	if not coherence_valid(c):return false
	for finding in c.coherence.findings.values():
		if finding.kind=="puzzle":finding.inputs=finding.inputs.map(func(i):return int(i))
	if not c.has("castIntroductions"):c.castIntroductions=CastIntroductions.migrated(c)
	if not CastIntroductions.valid(c.castIntroductions):return false
	if not Conduit.migrate_case(c,data):return false
	if conduit!=null:conduit.pause()
	cancel_starter_experiment();g=c;staff_runtime=AlderLife.initial(self) if g.map in AlderLife.MAPS else DirectorateStaff.initial(self);last_message="Case restored.";return true

func last_call_interaction(id:String)->Dictionary:
	var r=g.lastCall;var spec=LastCall.definition()
	if id=="lastcall-merrin":
		if g.map!="relay":return {}
		if r.reported:
			return witness_pages("MERRIN","merrin",spec.contact_dialogue.reported)
		if r.outcome!=null:
			return {"kind":"lastCallChoice","message":spec.contact_dialogue[r.outcome]}
		if not r.accepted:
			r.accepted=true
			var opening=spec.contact_dialogue.opening.duplicate()
			if g.rheaCase.choice!=null:opening.insert(1,spec.contact_dialogue.ward_connection)
			if g.witnessCase.reported:opening.append(spec.contact_dialogue.motel_connection)
			return witness_pages("MERRIN","merrin",opening)
		return witness_pages("MERRIN","merrin",spec.contact_dialogue.waiting)
	if not r.accepted:return {}
	match id:
		"lastcall-wire","lastcall-log","lastcall-memory","lastcall-console":
			var record=data.environmentStories[id];var key=id.trim_prefix("lastcall-")
			if key in ["wire","log"] and g.map!=LastCall.GORGE or key in ["memory","console"] and (g.map!=LastCall.VAULT or r.route==null):return {}
			if not r[key]:r[key]=true;g.observations.append(id)
			var response=note(record.text);response.observation={"id":id,"title":record.title,"asset":record.asset,"first":true};return response
		"lastcall-ground","lastcall-echo":
			if g.map!=LastCall.GORGE:return {}
			if r.route!=null:return note("The "+r.route+" crossing is stable. Follow the bridge north.")
			if not r.wire or not r.log:return note("The cable and watch log disagree with the live signal. Examine both before you commit a route.")
			var mode=id.trim_prefix("lastcall-")
			return {"kind":"lastCallRoute","mode":mode,"message":spec.routes[mode].prompt}
		"lastcall-carrier":
			if g.map!=LastCall.VAULT or r.route==null:return {}
			if not r.memory or not r.console:return note("The returned voice is unstable. Read the original tape and inspect the receiver before approaching.")
			if r.outcome!=null:return note("The receiver is quiet.")
			if not begin_battle(str(spec.encounter.entity),"last_call","Broadcast Interference",true):return note("Your partners need recovery at Relay 06.")
			var b=g.battle;b.enemy.hp=int(spec.encounter.hp);b.enemy.maxHp=int(spec.encounter.hp);b.modern=true;b.last_call=LastCall.battle_fresh()
			var result=witness_pages("THE RETURNED VOICE","tech",spec.encounter.opening);result.kind="battle";return result
		"lastcall-record":
			if r.outcome!=null:return note("The original recording can be returned to Merrin. The receiver is no longer repeating it.")
	return {}
func choose_last_call_route(mode:String)->Dictionary:
	var r=g.lastCall
	if g.battle!=null or g.map!=LastCall.GORGE or not r.wire or not r.log or r.route!=null or mode not in ["ground","echo"] or not nearby("lastcall-"+mode):return {"ok":false}
	r.route=mode
	var result=note(LastCall.definition().routes[mode].result)
	result.ok=true;return result
func finish_last_call(choice:String)->Dictionary:
	var r=g.lastCall
	if g.battle!=null or g.map!="relay" or not nearby("lastcall-merrin") or r.outcome==null or r.reported or choice not in ["keep","erase"] or g.credits>99999965 or g.anchors.Isolation>=10000:return {"ok":false}
	var spec=LastCall.definition();r.choice=choice;r.reported=true;g.credits+=int(spec.reward.credits);g.anchors[spec.reward.anchor]+=int(spec.reward.quantity)
	var line=spec.contact_dialogue[choice]
	var result=witness_pages("MERRIN","merrin",[line,spec.contact_dialogue.ending]);result.ok=true
	note("The Last Call resolved. +35 CR and one Isolation Anchor.");return result
func last_call_combat()->Dictionary:
	if g.battle==null or g.battle.kind!="last_call":return {}
	var b=g.battle;var expected=LastCall.expected(b)
	return {"cycles":int(b.last_call.cycles),"chain":int(b.last_call.chain),"expected":expected,"ready":expected=="RELEASE","hint":"Two complete cycles: sample, withstand, reconcile. NEXT: "+expected.to_upper()+(" / DISRUPT" if expected=="Guard" else "")}

# Supplemental field studies are historical observations, never new case or combat authority.
func coherence_known(c:Dictionary)->Array:
	return c.observations+c.evidence
func coherence_valid(c:Dictionary)->bool:
	if not coherence.valid(c.get("coherence"),c.party+c.reserve,data.entities):return false
	var l=c.coherence;var known=coherence_known(c)
	for p in coherence.puzzles:
		if l.findings.has(p.id) and not CoherenceLedger.Anomaly.available(p,p.map,p.point,c.flags,known):return false
	for site in coherence.sites:
		if l.findings.has(site.id) and (not c.flags.get("deployed",false) or not site.flags.all(func(f):return c.flags.get(f,false)) or not coherence_site_observed(c,site.point)):return false
	for case_def in coherence.cases:
		var choices=l.conversations.get(case_def.id,[])
		for i in range(choices.size()):
			var step=case_def.steps[i]
			if not step.flags.all(func(f):return c.flags.get(f,false)) or not step.records.all(func(r):return known.has(r)):return false
	return true
func coherence_busy()->bool:
	return direct_exposure_active() or g.battle!=null or elevator_in_transit() or lab_intro_pending() or not starter_trial.is_empty() or g.attachmentTrial=="placed" or g.recordingTrial.stage=="armed"
func coherence_at(point:String)->bool:
	return not coherence_busy() and point_available(point) and nearby(point)
func coherence_site_observed(c:Dictionary,point:String)->bool:
	return c.observations.has(point) or (point=="dark-lost-bag" and c.liminalChapter.lost and c.flags.get("darkFiled",false))
func coherence_offers(point:String)->Array:
	var offers=coherence.offers(g.coherence,g.map,point,g.flags,coherence_known(g),g.party,data.entities,coherence_at(point),coherence_busy())
	return offers.filter(func(r):return r.kind!="survey" or coherence_site_observed(g,point))
func coherence_commit(next:Dictionary,path=SAVE_PATH)->bool:
	if next.is_empty():return false
	var previous=g.coherence
	g.coherence=next
	if not save_case(path):g.coherence=previous;return false
	return true
func coherence_file_puzzle(id:String,point:String,inputs:Array,path=SAVE_PATH)->bool:
	return coherence_commit(coherence.file_puzzle(g.coherence,id,inputs,g.map,point,g.flags,coherence_known(g),coherence_at(point)),path)
func coherence_file_survey(id:String,point:String,index:int,path=SAVE_PATH)->bool:
	return coherence_commit(coherence.file_survey(g.coherence,id,index,g.map,point,g.flags,g.party,data.entities,coherence_at(point) and coherence_site_observed(g,point)),path)
func coherence_conversation(id:String,point:String)->Dictionary:
	if not coherence_at(point):return {}
	for c in coherence.cases:
		if c.id==id:return CoherenceLedger.Conversation.offer(c,g.coherence.conversations,g.map,point,g.flags,coherence_known(g))
	return {}
func coherence_choose(id:String,point:String,choice:String,path=SAVE_PATH)->Dictionary:
	if not coherence_at(point):return {}
	for c in coherence.cases:
		if c.id!=id:continue
		var r=CoherenceLedger.Conversation.choose(c,g.coherence.conversations,g.map,point,g.flags,coherence_known(g),choice)
		if r.is_empty():return {}
		var next=g.coherence.duplicate(true);next.conversations=r.record
		if coherence_commit(next,path):return {"ok":true,"reply":r.reply,"done":r.done}
	return {}
func coherence_specimen_allowed(zone:String,sid:String)->bool:
	if coherence_busy() or g.map!=Interstice.MAP or g.vestibule.projection==null or not Interstice.ZONES.has(zone) or not nearby(Interstice.ZONES[zone].point):return false
	var i=interstice_reserve_index(sid)
	return i>=0 and int(g.reserve[i].hp)>0 and Interstice.zone(data,str(g.reserve[i].id))==zone
func coherence_specimen_interact(zone:String,sid:String,action:String,path=SAVE_PATH)->Dictionary:
	if not coherence_specimen_allowed(zone,sid):return {}
	var r=CoherenceLedger.Relation.interact(g.coherence.relationships,g.party+g.reserve,coherence.relationships,sid,action,true)
	if r.is_empty() or not r.accepted:return r
	if r.novel:
		var next=g.coherence.duplicate(true);next.relationships=r.book
		if not coherence_commit(next,path):return {}
	return r
func coherence_specimen_pair(zone:String,a:String,b:String,path=SAVE_PATH)->bool:
	if not coherence_specimen_allowed(zone,a) or not coherence_specimen_allowed(zone,b):return false
	var result=CoherenceLedger.Relation.pair(g.coherence.relationships,g.party+g.reserve,coherence.relationships,a,b,true)
	if result.is_empty():return false
	var next=g.coherence.duplicate(true);next.relationships=result
	return coherence_commit(next,path)

# The existing resonance gallery can compare two occupied habitats without relocating them.
func coherence_gallery_pairs()->Array:
	var rows=[]
	if coherence_busy() or g.map!=Interstice.MAP or g.vestibule.projection==null or not nearby("interstice-resonance"):return rows
	for a in g.reserve:
		if int(a.hp)<=0:continue
		for b in g.reserve:
			if int(b.hp)<=0 or str(a.specimen_id)>=str(b.specimen_id):continue
			if Interstice.zone(data,str(a.id))==Interstice.zone(data,str(b.id)):continue
			if coherence.relationships.pairs.any(func(p):return (p[0]==a.id and p[1]==b.id) or (p[1]==a.id and p[0]==b.id)):
				rows.append({"a":a.specimen_id,"b":b.specimen_id,"name":data.entities[a.id].name+" / "+data.entities[b.id].name})
	return rows
func coherence_gallery_pair(a:String,b:String,path=SAVE_PATH)->bool:
	if not coherence_gallery_pairs().any(func(p):return p.a==a and p.b==b):return false
	var result=CoherenceLedger.Relation.pair(g.coherence.relationships,g.party+g.reserve,coherence.relationships,a,b,true)
	if result.is_empty():return false
	var next=g.coherence.duplicate(true);next.relationships=result
	return coherence_commit(next,path)

# HUMANITY III contextual conversation presentation, saved by the native State.
func personhood_starter()->Dictionary:
	for unit in g.party:
		if str(unit.get("specimen_id",""))!="ICS-00000001":continue
		var family=Progression.family(data,str(unit.id))
		var base=str(unit.id) if family.is_empty() else str(family.forms[0])
		if base in data.starters:return {"base":base,"current":str(unit.id)}
	return {}
# Partner recognition derives from the currently present field lead. It is
# not a new history flag and does not imply the original specimen is present.
func field_companion()->Dictionary:
	for unit in g.party:
		if int(unit.hp)>0:return unit
	return {}
func personal_partner_scene()->Array:
	var lead=field_companion()
	if lead.is_empty():return []
	var id=str(lead.id);var e=data.entities[id];var family=Progression.family(data,id)
	var base=id if family.is_empty() else str(family.forms[0])
	var is_original=str(lead.specimen_id)=="ICS-00000001" and base in data.starters
	var name=str(e.name)
	var first="Can I meet "+name+" properly? I feel like I owe you both a thank-you."
	if is_original and id!=base:first="Is that the partner you chose in orientation? "+name+". You've both changed since then."
	var response="Your partner waits beside you, close enough to meet June's offered hand."
	var june="It's strange. I kept hearing my name in the station, but I couldn't be sure anybody was looking for me."
	match base:
		"AWE-001":
			response=name+" repeats the soft rhythm of June's greeting, then falls quiet."
			june="Not the words. Just the way I said them. I like that. At the station every voice sounded like it knew me, but none of them waited for an answer."
		"AWE-004":
			response=name+" turns toward June. Its repeating structure settles into a slower, steady pattern."
			june="That rhythm is almost ordinary. The announcements never changed, no matter what I said. This time something heard me."
		"AWE-007":
			response=name+" reorients until a clear gap opens toward June, leaving space between them."
			june="A doorway that isn't asking me to go anywhere. Thank you. I think I'll stay on this side for a while."
	return [
		{"speaker":"JUNE","role":"june","expression":"relieved","vitalityBeat":"tentative","pose":"talk","music_cue":"june_partner_tea","text":first},
		{"speaker":name,"role":"entity","entity_id":id,"text":response},
		{"speaker":"JUNE","role":"june","expression":"concern","pose":"talk","text":june},
		{"speaker":"RECRUIT","role":"recruit","pose":"talk","text":"You're here now. No one needs you to explain it today."},
		{"speaker":"JUNE","role":"june","expression":"relieved","pose":"talk","text":"Thank you. Both of you. That means more than you know."}
	]
func personhood_topics(point:String)->Array:
	if point=="rival" and DirectorateContinuity.rematch_terminal(self):return []
	var offers=Personhood.offered(self,personhood_definition,point)
	for row in offers:
		if str(row.id).begins_with("cq_t"):
			var projected=consequentia_pages("CQ-T"+str(row.id).trim_prefix("cq_t"))
			if not projected.is_empty():row.pages=projected
		elif row.id=="june_reunited":
			var pages=personal_partner_scene()
			if not pages.is_empty():row.pages=pages
		elif row.id=="rhea_debriefed":
			var extra="I keep expecting the phone to ring. It's strange how long it takes to stop waiting for bad news."
			var reflection="Remember our evaluation? I was trying not to think about the empty seat. I don't think I fooled either of us."
			if g.get("rheaEvaluation","")=="lost":reflection="I remember ending your evaluation. You got back up, worked with your partner and came back. That's what I needed to see."
			elif g.get("rheaEvaluation","")=="won":reflection="You beat me in orientation. I spent the rest of the afternoon pretending I was studying your technique. Really, I was worried we'd send you out before you were ready."
			row.pages=[{"speaker":"AGENT RHEA","role":"rhea","expression":"concern","pose":"talk","leitmotif_cue":"leitmotif_rhea","text":extra},{"speaker":"AGENT RHEA","role":"rhea","pose":"talk","text":reflection},{"speaker":"AGENT RHEA","role":"rhea","expression":"relieved","pose":"talk","text":"June is back. I don't want the next person who walks through those doors to have to earn their right to come home."}]
			var remembered={"curiosity":"I still want to know what happened to Ward. But I know a little more about when to stop looking at a person and start asking them.","help":"You did what you said you wanted to do. I think we both need to remember that helping includes stopping when somebody asks.","experience":"I remember you said there was a reason you came. You still don't owe me the details.","ambition":"Responsibility felt different out there. Nobody handed us a perfect instruction. Next time, I want to be better prepared for that.","uncertain":"I still don't know if we're in the right job. I know we did something that mattered."}
			if g.rheaMotivation!=null and remembered.has(g.rheaMotivation):row.pages.insert(2,{"speaker":"AGENT RHEA","role":"rhea","pose":"talk","text":remembered[g.rheaMotivation]})
	return offers
func personhood_complete(point:String,id:String,token:String,path=SAVE_PATH)->bool:
	var next=Personhood.completion(self,personhood_definition,point,id,token)
	if next.is_empty():return false
	if next==g.personhood:return true
	var previous=g.personhood
	g.personhood=next
	if not save_case(path):g.personhood=previous;return false
	return true


# SPECIMENS: recovery is independent of binding; save through canonical State only.
func recover_dossier_packet(point:String,path=SAVE_PATH)->Dictionary:
	if coherence_busy() or not nearby(point):return {}
	var packet=SpecimenArchive.packet_at(self,dossier_definition,point)
	if packet.is_empty():return {}
	var old=g.dossierRecovered.duplicate();var found=[]
	for id in packet.specimens:
		if not id in g.dossierRecovered:
			g.dossierRecovered.append(id);found.append(id)
	if found.is_empty():return {}
	if not SpecimenArchive.valid_history(g.dossierRecovered,dossier_definition) or not save_case(path):
		g.dossierRecovered=old
		return note("Research file not saved. It remains available for recovery.")
	return {"kind":"researchPacket","point":point,"ids":found,"message":str(found.size())+" Directorate research document"+("s" if found.size()!=1 else "")+" recovered."}
func dossier_rows(filter:String="recovered",query:String="",affinity:String="")->Array:
	return SpecimenArchive.rows(self,dossier_definition,filter,query,affinity)
func dossier_record(id:String)->Dictionary:
	return SpecimenArchive.projected(self,dossier_definition,id)
func dossier_counts()->Dictionary:
	return SpecimenArchive.counts(self,dossier_definition)

# INTERSTITIUM: Ordinary Hours.	All actions recheck the actual nearby native
# point, chapter gate, phase and admissible option; no arbitrary evidence setters.
func ordinary_page(speaker:String,role:String,text:String,extra:Dictionary={}) -> Dictionary:
	var p={"speaker":speaker,"role":role,"text":text};p.merge(extra,true);return p
func ordinary_hours_offer(id:String)->Dictionary:
	if g.battle!=null or direct_exposure_active() or not OrdinaryHours.available(self,id) or not nearby(id):return {}
	var c=g.ordinaryHours
	var body="";var options:Array=[];var speaker="FIELD RECORD";var role=""
	match id:
		"ordinary-start":
			speaker="ADRIAN MERCER";role="officer"
			if c.phase=="closed":return {"kind":"dialogue","pages":[ordinary_page(speaker,role,"Report accepted. Next field briefing will be made available when the regional survey is ready. You earned a little ordinary time.")],"message":"Ordinary Hours filed."}
			if c.phase=="idle":
				body="You're cleared for ordinary duties. Ordinary is a technical term, not a promise. Personnel has approved a transfer to an office that Facilities says doesn't exist."
				options=[["ACCEPT ASSIGNMENT","start"]]
			else:body=OrdinaryHours.objective(g)
		"ordinary-personnel":
			speaker="PERSONNEL CLERK";role=""
			if c.phase=="resolved":
				body="Maren is here beside the counter. We have a temporary desk ready for her. Her original assignment stays in the record; neither copy will be destroyed."
				options=[["REASSIGN AND PRESERVE","close"]]
			elif c.phase=="closed":body="Temporary desk allocated. The prior transfer and access record remain preserved."
			else:body="Maren Ellis remembers working there. Facilities remembers a wall. Inspect the signed transfer beside this counter. The approved access card is not proof of a door." if not c.classified.has("transfer") else "You have the original transfer. Maren is waiting in Personnel & Training. Take the other readings to Vale."
		"ordinary-transfer","ordinary-plan","ordinary-access":
			var record=id.trim_prefix("ordinary-")
			body={"transfer":"The transfer form is signed, and the signature matches the paper register. No floor plan is attached.","plan":"Both independent Facilities plans show the same physical wall. Measurements agree. No missing floor area.","access":"The reader records an accepted credential at the disputed designation. It does not record a physical door opening."}[record]
			if not c.records.has(record):options=[["PRESERVE ORIGINAL READING","inspect"]]
			elif not c.classified.has(record):options=[["Permission to use the office","authorization"],["Physical layout of the building","geometry"],["Badge accepted by reader","acceptance"]]
			else:body+="\n\nCorrectly classified. The original remains unchanged."
		"ordinary-lab":
			speaker="VALE";role="vale"
			if c.phase=="ready":
				body="A credential, an address, a room. Three different things. Oh, this is perfect for a control. Test the known room first. If it works, change only the address. Nobody crosses."
				options=[["RUN KNOWN-ROOM CONTROL","control"],["TEST DISPUTED ROOM NOW","invalid_control"]]
			elif c.phase=="collecting":body="Collect and classify the three independent records first. A valid access log isn't proof of architecture."
			elif c.phase in ["resolved","closed"]:
				body="Meridian wants the test protocol. I'd like their readings, but I don't like how quickly this became about access. We can discuss it without a personal file."
				options=[["CONTACT RAO","rao"]]
			else:body="The known-room control passed. Check the independent return marker and employee's consent. No one crosses the test boundary."
		"ordinary-employee":
			speaker="MAREN ELLIS";role="maren"
			if c.phase=="manifested":
				body="It turns whenever I move my badge. You think it's following the card? I can set it down, but I don't want it destroyed."
				options=[["ASK TO SET BADGE DOWN","separate_badge"]] if not c.badge_removed else []
			elif c.phase=="closed":
				return {"kind":"dialogue","pages":[ordinary_page("MAREN ELLIS","maren","Morning. This terminal and I are getting used to each other. If somebody tells you there’s a problem with your personnel record, send them over to me; I want to make sure they tell you what the actual problem is.",{"expression":"relieved","pose":"talk"})],"message":"Maren is back at work in Personnel."}
			elif c.phase in ["ready","controlled"]:
				body="I remember the ventilation and my bag under the desk. I don't want to go through a strange doorway. You can test my card if you don't cancel it."
				options=[["REQUEST VOLUNTARY CONSENT","consent"],["NOT TODAY","refuse"]] if c.phase=="controlled" and not c.consent else []
			else:body="Thank you for coming back with me. Please don't erase the record because the room is wrong. I still need somewhere to work."
		"ordinary-marker":
			body="Independent work lamp and return marker. The battery is separate from the portable reader. Verify it before energizing the disputed designation."
			if c.phase=="controlled":options=[["VERIFY INDEPENDENT RETURN","marker"]]
		"ordinary-panel":
			body="Known-room control: "+("PASSED" if c.control else "NOT VERIFIED")+". Employee consent: "+("GIVEN" if c.consent else "NOT YET")+". Independent return marker: "+("VERIFIED" if c.return_verified else "NOT VERIFIED")+"."
			if c.phase=="controlled":options=[["TEST DISPUTED DESIGNATION","test"]]
			elif c.phase=="manifested":options=[["DISCONNECT / RETREAT","retreat"]]
		"ordinary-manifestation":
			body="A Threshold manifestation turns toward the employee's badge, not the corridor. We can test the association without entering the office."
			if c.badge_removed and not c.response_observed:options.append(["OBSERVE AFTER REMOVAL","observe"])
			if c.response_observed:options.append(["ISOLATE THE PANEL","separate"])
			options.append(["SUPERVISED ENCOUNTER","battle"]);options.append(["DISCONNECT / RETREAT","retreat"])
	return {"kind":"ordinaryHours","id":id,"speaker":speaker,"role":role,"message":body,"options":options}

func ordinary_hours_action(id:String,action_id:String,path=SAVE_PATH)->Dictionary:
	var offer=ordinary_hours_offer(id)
	if offer.is_empty() or not offer.get("options",[]).any(func(o):return o[1]==action_id):return {"ok":false,"message":"That response is not available at this site."}
	var before=g.duplicate(true);var msg_before=last_message;var c=g.ordinaryHours;var text="";var pages:Array=[]
	match action_id:
		"start":
			c.phase="collecting";pages=ordinary_opening()
		"inspect":
			c.records.append(id.trim_prefix("ordinary-"));text="Original saved. Select the fact this document proves."
		"authorization","geometry","acceptance":
			var record=id.trim_prefix("ordinary-")
			if OrdinaryHours.CLASSIFICATION[record]!=action_id:return {"ok":false,"message":{"transfer":"A signature grants permission; it does not establish that a room exists.","plan":"A floor plan shows the physical wall, not who may enter.","access":"A badge log proves the reader accepted a card, not that a door opened."}[record]}
			c.classified.append(record)
			if c.classified.size()==3:c.phase="ready";text="The three records are independent. Report to Vale at the control monitor in the Compatibility Lab."
			else:text="Classification recorded. Preserve the other independent records."
		"invalid_control":return {"ok":false,"message":"Vale: Not before we test the known room. A valid output is not proof of a valid procedure."}
		"control":
			c.control=true;c.phase="controlled";text="Control result matches the physical lab door. Verify the independent marker and ask the employee in Personnel & Training."
		"consent":c.consent=true;text="The employee consents to a supervised test without entering or surrendering the card."
		"refuse":return {"ok":false,"message":"Mercer: That's fine. No test until consent is clear."}
		"marker":c.return_verified=true;text="The independent lamp stays lit with the portable designation panel disconnected."
		"test":
			if not c.consent or not c.return_verified:return {"ok":false,"message":"Stop. Verify the independent return marker and obtain the employee's consent first."}
			c.phase="manifested";pages=[ordinary_page("VALE","vale","It accepted the control! Same reader, separate address. Oh, look at the wall—wait, stay there. Don't walk toward it.",{"vitalityBeat":"speculation"}),{"speaker":"FIELD RECORD","role":"","text":"The disputed office appears. The independently measured corridor has not changed.","crisis_sequence":"office","music_cue":"ordinary_manifest"},ordinary_page("MAREN ELLIS","maren","That's my bag beside the desk. I can hear the vent. It always rattled like that in the morning."),ordinary_page("VALE","vale","The old test window just lit up. We haven't touched it. Look beyond the rail platform. Something moved behind it. Mercer, look!",{"expression":"concern","vitalityBeat":"realization"}),{"speaker":"FIELD RECORD","role":"","text":"The independent optical channel records an immense unidentified form at the boundary. The rail and stone surfaces begin to agree; a second shape remains unresolved.","crisis_sequence":"primordial","music_cue":"vestigia_crisis"},ordinary_page("VALE","vale","The rails actually moved. Not the image. They changed to fit the stone when that shape passed. The other shape didn't follow it. That is... Mercer, cut the reader. Now.",{"expression":"concern","vitalityBeat":"realization"}),ordinary_page("MERCER","officer","Everybody off the line. Maren, I know you can see your things. We can't verify the passage. Recruit, observe the manifestation beside the panel from here.")]
			consequentia_insert(pages,6,"CQ-17",{"action_id":action_id,"c":c})
			consequentia_insert(pages,3,"CQ-05",{"action_id":action_id,"c":c})
		"separate_badge":c.badge_removed=true;text="Maren places the card on the independent tray. You can see the manifestation turn away from her. The credential remains her property."
		"observe":c.response_observed=true;text="Two witnesses preserved: Maren remains where she was; the manifestation follows the badge. Vale: Oh! It’s not following Maren at all. It’s following what the reader believes she is allowed to access."
		"separate":
			c.phase="resolved";c.resolution="separation";learn(OrdinaryHours.SPECIES,1);text="The response separates when the panel is isolated. The original office remains unknown; the corridor is safe."
		"battle":
			if not begin_battle(OrdinaryHours.SPECIES,"wild","Threshold Intersection",false,11):return {"ok":false,"message":"Recover your partners first."}
			g.battle.ordinary_hours=true
		"retreat":OrdinaryHours.retreat(c);text="The panel is disconnected. Verify the marker and consent again before restarting."
		"close":
			if g.credits>99999985:return {"ok":false,"message":"The case cannot be filed right now."}
			c.phase="closed";c.reassigned=true;c.rewarded=true;g.credits+=15
			pages=[ordinary_page("MAREN ELLIS","maren","I spent the morning wondering if I'd imagined that whole office. I've worked every day for years and suddenly I couldn't prove where I sat.",{"music_cue":"ordinary_returned"}),ordinary_page("PERSONNEL CLERK","","There's a desk for you here, Maren. We'll keep your original transfer. If your old room comes back, it's your choice whether you want it."),ordinary_page("VALE","vale","I got terribly excited about the wall. I'm sorry. That was your office, not my experiment. Both readings stay. I won't claim we found a safe entrance."),ordinary_page("MERCER","officer","You're on paid time. Go home if you'd like. If somebody needs another interview, they can speak to me."),ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","Our independent camera recorded both forms. You restored the appearance of a room without the Switch. My board wants a controlled test of whether a missing ward could be made accessible by that same relation.",{"expression":"focused","vitalityBeat":"conviction","music_cue":"vestigia_meridian","illustration":"meridian-rao"}),ordinary_page("MERCER","officer","We saw a room, not a safe entrance. You're not putting a ward full of people on the other end of that test."),ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","I saw physical rail meet stone. Your team has the Switch, but this result didn't even need it. I have families waiting and equipment ready. If you keep refusing a joint study, Meridian will build a panel of its own.",{"expression":"skeptical","vitalityBeat":"disagreement"}),ordinary_page("VALE","vale","We don't know where the material went when it changed! That's the part we haven't measured. If somebody's living in that space, Anika, you could displace them.",{"expression":"focused","vitalityBeat":"command"}),ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","Send me both observations. The county is reviewing our provisional boundary survey in Alder Basin. They have jurisdiction over public routes. I'm sending my team there; I'll pursue a test on independent equipment.",{"expression":"focused"}),ordinary_page("FIELD RECORD","","Ordinary Hours filed. +15 CR. The employee remains safe. Rhea has a field request at Alder Basin; speak with her when ready.")]
			consequentia_insert(pages,pages.size()-2,"CQ-06",{"action_id":action_id,"c":c})
		"rao":
			return {"ok":true,"kind":"dialogue","pages":[ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","A badge produced a visible destination. Not the Switch. Send us the reader logs and protocol; we could test the relationship with our own panel.",{"expression":"focused","vitalityBeat":"conviction","music_cue":"ordinary_independent","illustration":"meridian-rao"}),ordinary_page("VALE","vale","One employee agreed to one controlled test. She didn't consent to a repeat. And those logs don't tell us where the actual office ended up."),ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","Respect her refusal. I'm asking for an anonymized protocol, not Maren's badge or another test on her. Don't keep the method inside the Directorate.",{"vitalityBeat":"disagreement","expression":"skeptical"}),ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","Send the anonymized originals. If you decline, we'll build our own panel with what our equipment recorded.",{"vitalityBeat":"conviction","expression":"focused"})],"message":"Meridian requests the original technical records and test protocol. No records have been transferred."}
	if not save_case(path):g=before;last_message=msg_before;return {"ok":false,"message":"The change was not saved. The original state remains intact."}
	if action_id=="battle":return {"ok":true,"kind":"battle"}
	if not pages.is_empty():return {"ok":true,"kind":"dialogue","pages":pages,"message":str(pages[-1].text)}
	note(text);return {"ok":true,"kind":"ordinaryHoursResult","id":id,"message":text}

# ORDINARY THINGS / Chapter One.	All actions are committed through this state owner.
# Meridian's field equipment is optional. The case is never opened or seized.
# Existing observation receipts own the label and the actual suspension response.
func meridian_case_offer(id:String)->Dictionary:
	var alder=id=="alder-meridian-case"
	var record_id="vestigia-meridian-alder-label" if alder else "vestigia-meridian-ridge-label"
	var paused=alder and g.observations.has("vestigia-meridian-alder-pause")
	var filed=g.observations.has(record_id)
	var body="A sealed Meridian receiver case sits by the public survey trail. Its outside label lists passive reception and an independent clock. It is not connected to the abandoned relay."
	if alder:body="Meridian's locked recorder sits on the public verge. The equipment tag says PASSIVE BOUNDARY SURVEY. Its status lamp is "+("dark. Monitoring is paused." if paused else "lit. It is taking measurements.")
	var options=[["FILE THE EXTERIOR LABEL","meridian_read"]] if not filed else [["READ FILED LABEL","meridian_review"]]
	if alder and filed and not paused and g.alderBasin.phase in ["investigating","surveying"]:options.append(["REQUEST SURVEY PAUSE","meridian_pause"])
	var status="PAUSED" if paused else "PASSIVE MONITORING"
	if not alder and not meridian_pair_offer().is_empty():
		status=MeridianEvidence.status(g)
		if not g.observations.has(MeridianEvidence.COMP):
			body+=" The Alder recorder’s independently retained trace is available for comparison. The read-only head can examine it without linking the clocks."
			options.append(["COMPARE THE CLOCK TRACES","meridian_pair"])
		else:
			body+=" The two separate traces retain the same 11:17 future-dated index. It is a recurrence, not a verified schedule."
			if MeridianEvidence.choice(g).is_empty():
				body+=" Rao wants a redacted calibration copy. Decide its custody without disclosing a witness or connecting the two clocks."
				options.append_array([["SHARE TECHNICAL COPY","meridian_share"],["KEEP COPY INDEPENDENT","meridian_hold"]])
			else:body+=" "+("A technical copy was received; no synchronization authorized." if MeridianEvidence.choice(g)=="shared" else "The Directorate copy remains independent; no transmission authorized.")
			options.append(["READ CLOCK COMPARISON","meridian_pair_review"])
	return {"kind":"alderCase" if alder else "chapter2Case","id":id,"speaker":"MERIDIAN / FIELD KIT","role":"","message":body,"options":options,"meridian_status":status}

# Optional cross-site comparison. The physical read head submits both source
# identifiers. The native case rejects partial readings and repeat filing.
func meridian_pair_offer()->Dictionary:
	if g.map!="broadcast_ridge" or coherence_busy() or not MeridianEvidence.admitted(g) or not point_available(MeridianEvidence.RIDGE_POINT) or not nearby(MeridianEvidence.RIDGE_POINT):return {}
	return {"recorded":g.observations.has(MeridianEvidence.COMP),"segments":["alder","ridge"],"lines":MeridianEvidence.readings(g),"custody":MeridianEvidence.choice(g)}

func file_meridian_pair(samples:Array,path=SAVE_PATH)->Dictionary:
	var offer=meridian_pair_offer()
	if offer.is_empty() or offer.recorded:return {"ok":false,"message":"The independent comparison is not available."}
	if samples.size()!=2 or not samples.has("alder") or not samples.has("ridge"):return {"ok":false,"message":"Read each original independently. Repeating a single trace is not evidence."}
	var before=g.duplicate(true)
	g.observations.append(MeridianEvidence.COMP)
	if not save_case(path):g=before;return {"ok":false,"message":"The previous record remains intact. No comparison was filed."}
	var opening="Alder's retained trace is from before the pause. The receiver here has its own power and clock." if g.observations.has(MeridianEvidence.PAUSE) else "The Alder kit and the ridge receiver have separate clocks. Neither is connected to June's return instrument."
	var late=g.deadAirChapter.relay.phase=="closed"
	var pages=[
		ordinary_page("VALE / COMMS","vale",opening,{"vitalityBeat":"command"}),
		ordinary_page("VALE / COMMS","vale","11:17. Again! The same number as the station ticket, beside the same forward date. Oh, that is not ordinary clock drift. But wait: one trace followed a moving address and the other a voice. They are different events, and something is making their readings agree.",{"vitalityBeat":"realization","leitmotif_cue":"rv_hypothesis","expression":"focused"}),
		ordinary_page("RHEA","rhea","The county has people living downstream. If we tell them that number is an appointment rather than a possible warning, they'll plan their lives around it. We can't promise what happens at 11:17.",{"vitalityBeat":"concern"}),
		ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","I have a county warning office asking for one reliable clock. We can compare the calibration without guessing what happens tomorrow. Give me the two times and the separate receiver references; I don't want the witness's voice.",{"vitalityBeat":"conviction","music_cue":"vestigia_meridian","illustration":"meridian-rao"}),
		ordinary_page("VALE / COMMS","vale","Copies only. No shared time source, no synchronization. If both independently move toward agreement again, that tells us far more than a clock we set ourselves.",{"vitalityBeat":"command"}),
		{"speaker":"FIELD RECORD","role":"","record_id":MeridianEvidence.COMP,"text":MeridianEvidence.RECORDS[MeridianEvidence.COMP].text}]
	if late:pages[2].text="We already delivered the residents an independent warning. The retained trace tells us why we were right not to make the hour into a promise. Let's make sure the county doesn't start calling this a schedule."
	return {"ok":true,"kind":"dialogue","pages":pages,"message":"Two independent traces retained."}

func meridian_custody(action:String,path:String)->Dictionary:
	var offer=meridian_pair_offer()
	if offer.is_empty() or not offer.recorded or not offer.custody.is_empty() or action not in [MeridianEvidence.ACTION_SHARED,MeridianEvidence.ACTION_HELD]:return {"ok":false,"message":"The comparison custody has already been settled or is not yet available."}
	var before=g.duplicate(true);var shared=action==MeridianEvidence.ACTION_SHARED
	var id=MeridianEvidence.SHARED if shared else MeridianEvidence.HELD
	g.observations.append(id)
	if not save_case(path):g=before;return {"ok":false,"message":"The previous case remains intact. No copy was transmitted."}
	var pages=[
		ordinary_page("RHEA","rhea","Redacted calibration copy only. No names, no original warning, and no order to set either clock." if shared else "We'll keep both original readings separate in the case. Meridian can keep its own log. No connection and no copy from us."),
		ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","Received. I can test that without touching your witness's recording. The county gets a provisional caution, not an appointment." if shared else "Understood. I'll use our original logs. If our receiver still disagrees with the county's, don't ask me to certify the Directorate's clock by default.",{"vitalityBeat":"conviction","music_cue":"vestigia_meridian"}),
		{"speaker":"FIELD RECORD","role":"","record_id":id,"text":MeridianEvidence.RECORDS[id].text}]
	return {"ok":true,"kind":"dialogue","pages":pages,"message":str(pages[-1].text)}

func meridian_case_action(id:String,action:String,path=SAVE_PATH)->Dictionary:
	var alder=id=="alder-meridian-case"
	if id not in ["alder-meridian-case","chapter2-meridian-case"] or g.battle!=null or direct_exposure_active() or not point_available(id) or not nearby(id):return {"ok":false,"message":"The Meridian kit is not accessible."}
	if not alder and action in [MeridianEvidence.ACTION_SHARED,MeridianEvidence.ACTION_HELD]:return meridian_custody(action,path)
	if not alder and action=="meridian_pair_review":
		var pair=meridian_pair_offer()
		if pair.is_empty() or not pair.recorded:return {"ok":false,"message":"The comparison has not been filed."}
		var review_pair=[{"speaker":"FIELD RECORD","role":"","record_id":MeridianEvidence.COMP,"text":MeridianEvidence.RECORDS[MeridianEvidence.COMP].text}]
		if not pair.custody.is_empty():
			var custody_id=MeridianEvidence.SHARED if pair.custody=="shared" else MeridianEvidence.HELD
			review_pair.append({"speaker":"FIELD RECORD","role":"","record_id":custody_id,"text":MeridianEvidence.RECORDS[custody_id].text})
		return {"ok":true,"kind":"dialogue","pages":review_pair}
	var record_id="vestigia-meridian-alder-label" if alder else "vestigia-meridian-ridge-label"
	var before=g.duplicate(true);var pages:Array=[]
	if action=="meridian_review":
		if not g.observations.has(record_id):return {"ok":false,"message":"The label has not been recorded."}
		var review=[{"speaker":"FIELD RECORD","role":"","record_id":record_id,"text":VESTIGIA_RECORDS[record_id].text}]
		if alder and g.observations.has("vestigia-meridian-alder-pause"):review.append({"speaker":"FIELD RECORD","role":"","record_id":"vestigia-meridian-alder-pause","text":VESTIGIA_RECORDS["vestigia-meridian-alder-pause"].text})
		return {"ok":true,"kind":"dialogue","pages":review}
	if action=="meridian_read":
		if g.observations.has(record_id) or not vestigia_gate(VESTIGIA_RECORDS[record_id],g):return {"ok":false,"message":"The exterior label is unavailable."}
		g.observations.append(record_id)
		pages=[{"speaker":"FIELD RECORD","role":"","record_id":record_id,"text":VESTIGIA_RECORDS[record_id].text}]
		if alder:
			pages.append_array([ordinary_page("THEO BELL","theo","Meridian beat us here. They wanted to test the old threshold. Elsie hadn't given permission, so I turned them away. They put this recorder on the verge instead.",{"expression":"concern"}),ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","I told Mercer we'd find our own way. The county accepted this survey. I'll file the original measurements unless you demonstrate why the old boundary isn't usable. The Directorate's refusal isn't evidence.",{"illustration":"meridian-rao","vitalityBeat":"conviction","music_cue":"vestigia_meridian"}),ordinary_page("RHEA","rhea","Their map can become a work order. Theo, ask them to stop acquisition while we establish the independent boundary. I don't want Elsie to find a notice on her front door." if g.alderBasin.phase in ["investigating","surveying"] else "We finished our survey. That doesn't give Meridian permission to start testing Elsie's property. Let's keep this label with the case.",{"vitalityBeat":"concern"})])
		else:
			var opening="A second Meridian kit. They really did start their own survey." if g.observations.has("vestigia-meridian-alder-label") else "That logo again. Meridian has a kit beside the old station."
			pages.append(ordinary_page("RHEA","rhea",opening,{"vitalityBeat":"concern"}))
			var response="The Alder unit is still paused, as agreed. This receiver is separate. The county is asking us to restore its warning service, and tomorrow’s recording gives me very little time. I need the original signal timing, not people's names." if g.observations.has("vestigia-meridian-alder-pause") else "The county needs a functioning warning system. We're offering one. If the Directorate cannot explain this recording before tomorrow, the council will ask us to certify a replacement receiver. I need the raw timing data before that meeting."
			pages.append_array([ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao",response,{"illustration":"meridian-rao","vitalityBeat":"conviction","music_cue":"vestigia_meridian"}),ordinary_page("RHEA","rhea","Lena has the original. They can ask her before copying anything. We don't need another researcher deciding for her.")])
	elif action=="meridian_pause" and alder and g.alderBasin.phase in ["investigating","surveying"]:
		var pause_id="vestigia-meridian-alder-pause"
		if g.observations.has(pause_id) or not vestigia_gate(VESTIGIA_RECORDS[pause_id],g):return {"ok":false,"message":"The monitoring request is unavailable."}
		g.observations.append(pause_id)
		pages=[ordinary_page("THEO BELL","theo","Anika, we need to know what changes when we move the boundary. I can't guarantee that if another instrument is recording from this close."),ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","AB-04 goes dark until your survey is complete. I'll need both originals afterward. If your office refuses them, I'll apply for separate authorization.",{"vitalityBeat":"disagreement","music_cue":"vestigia_meridian"}),ordinary_page("THEO BELL","theo","There, the lamp's gone dark. Now we can do the job Elsie asked us to do."),{"speaker":"FIELD RECORD","role":"","record_id":pause_id,"text":VESTIGIA_RECORDS[pause_id].text}]
	else:return {"ok":false,"message":"Unsupported Meridian request."}
	if not save_case(path):g=before;return {"ok":false,"message":"The previous case remains intact. The record was not filed."}
	return {"ok":true,"kind":"dialogue","pages":pages,"message":str(pages[-1].text)}

# Contextual witness responses use retained independent local evidence only.
# Global registration does not prove a creature was observed at this site.
func regional_observed(entity:String,areas:Array)->bool:
	for area in areas:
		if g.ecology.regions.get(area,{}).get("observed",[]).has(entity):return true
		if g.fieldReadings.keys().any(func(k):return str(k).begins_with(str(area)+":") and g.fieldReadings[k].entity==entity):return true
	return false
func alder_offer(id:String)->Dictionary:
	if g.battle!=null or direct_exposure_active() or not point_available(id) or not nearby(id):return {}
	if AlderLife.is_new(id):return AlderLife.offer(g,id)
	if id=="alder-meridian-case":return meridian_case_offer(id)
	if id in AlderBasin.Region.POINTS:
		var regional=AlderBasin.Region.offer(g,id)
		if not regional.is_empty() and g.observations.has(AlderLife.COMPARED):
			if id=="alder-square-theo":regional.message+=" Nell and Jonah's independent delivery records helped us keep the occupied road open."
			if id=="alder-square-lena":regional.message+=" The postal carrier is keeping his own arrival times now. I want the warning service to do the same."
		return regional
	var c=g.alderBasin;var speaker="FIELD RECORD";var role="";var body="";var options:Array=[]
	match id:
		"alder-assignment":
			speaker="MERCER";role="officer"
			body="Alder Basin. People are finding things they gave away on doorsteps where they used to live. The local naturalist is asking for help, not an extraction team."
			if c.phase=="idle":options=[["ACCEPT ALDER BASIN ASSIGNMENT","accept"]]
			else:options=[["DEPART FOR ALDER BASIN","depart"]]
		"alder-resident":
			speaker="ELSIE HUDSON";role="elsie"
			if c.phase=="resolved":
				body="The kettle actually stayed where I put it this morning. I don't want the old house back. Just let me keep the kettle, please."
				options=[["HONOR HER REQUEST / FILE CASE","return"]]
			elif c.phase=="closed":body="I made tea with it. Then I put it away, and there was no noise outside. First decent morning in weeks."
			else:
				body="I gave that kettle to my sister when I moved. It keeps appearing on the old front step. Yesterday my mail followed it. A neighbor says she saw our front window in the empty lot. There’s nothing there but the slab. I don’t want anything from my old life to swallow the one I have now."
				if not c.consent:options=[["ASK PERMISSION TO COMPARE THE ADDRESSES","consent"]]
		"alder-receipt":
			body="A handwritten household transfer receipt. Elsie gave the kettle to her sister when she moved from Orchard Lane. That is ownership evidence, not proof of where it appeared."
			if not c.records.has("receipt"):options=[["PRESERVE THE TRANSFER RECORD","record"]]
		"alder-old-address":
			body="The old house has been dismantled. Its weathered front step and stone threshold remain. The same scratches appear on the kettle recovered here." if c.phase not in ["resolved","closed"] else "The front step is empty. One displaced edge of the foundation remains visible in the soil. The old address is not calling the resident’s property back, but the wider discrepancy has not vanished."
			if not c.records.has("old_address"):options=[["RECORD THE OLD LOCATION","record"]]
		"alder-current-address":
			body="This address is currently occupied by Elsie. Neither the kettle's gift receipt nor the old step gives its new owner a reason to return it there." if c.phase not in ["resolved","closed"] else "Elsie’s mail is arriving at the occupied house again. The local anomaly has settled; the two original survey maps remain in Theo’s records."
			if not c.records.has("current_address"):options=[["RECORD THE CURRENT ADDRESS","record"]]
			if g.observations.has(MeridianEvidence.ALDER_NOTICE):
				body+=" The provisional county service hold was removed; both copies remain in the case." if g.observations.has(MeridianEvidence.ALDER_WITHDRAWN) else " An official service-hold notice is pinned below the mailbox nameplate. The county has not confirmed her occupied address."
				options.append(["REVIEW COUNTY NOTICE","county_notice_review"])
		"alder-theo":
			speaker="THEO BELL";role="theo"
			if c.phase=="closed":
				body="I can send you the monitoring results. Not the residents' names. Call me if the kettle starts wandering again."
				if regional_observed("AWE-091",["alder_trail","alder_habitat"]):body="Your Knurl observation explains the survey's reversed markings. The full boundary is behaving like its shell. I'll keep the original readings separate and send you changes, not the residents' names."
				elif regional_observed("AWE-067",["alder_trail","alder_habitat"]):body="Your Umbrellit reading matches the weather sheltering under the orchard canopy. It isn't drawing from Elsie's house. I'll compare the new rainfall with your notes; keep the residents' names out of it."
				if not c.contact:options=[["KEEP AN INDEPENDENT FIELD CONTACT","contact"]]
			elif c.phase=="investigating":
				body="The kettle is following a relationship to a place, not its owner. Let's compare the gift receipt, old threshold and current address before we test anything."
				if c.consent and c.records.size()==3:options=[["COMPARE THE THREE SOURCES","compare"]]
			else:body="The trail behind the last house reaches an abandoned orchard. There is an independent stake in the ground there. Don't move the guardian until we've measured its response."
		"alder-marker":
			body="A measured brass survey marker. Unlike the displaced kettle, this stake has held its location through three independent readings. It is a candidate reference, not a prison."
			if c.phase=="surveying" and not c.marker:options=[["VERIFY STABLE RELOCATION MARKER","marker"]]
		"alder-habitat-log":
			body="Theo's orchard notes: puddles sometimes climb toward a canopy, and old iron hinges turn without being touched. Watch from a step away before approaching the residents. The altered boundary is their habitat, not a trap."
			if regional_observed("AWE-067",["alder_habitat"]) and regional_observed("AWE-069",["alder_habitat"]):body="Your orchard observations separate two phenomena: Umbrellit shelters from inside its weather boundary, while Keyling responds to closed guards and latches. They share the site without sharing the same mechanism."
			elif regional_observed("AWE-067",["alder_habitat"]):body="Your Umbrellit reading confirms the weather collects within the canopy. Theo marked a second independent phenomenon near the iron fence; keep its observation separate."
			elif regional_observed("AWE-069",["alder_habitat"]):body="Your Keyling reading confirms the iron responds to a closed relation. Theo also noted reversed rain by the canopy; keep those observations separate."
		"alder-guardian":
			body="Something vast crouches under the apple trees. Its overlapping walls do not agree with one another. The warm windows dim whenever the survey marker is moved."
			if c.marker and not c.response:options=[["OBSERVE WITHOUT TOUCHING","observe"]]
			if c.rhea:options=[["GUIDE IT TO THE EMPTY FOUNDATION","relocate"],["SEPARATE THE IMPOSSIBLE ROOMS","battle"]]
		"alder-rhea":
			speaker="AGENT RHEA";role="rhea"
			body="The first thing I thought was that if we take it away, the kettle will stop moving. But the marker gave it something else to respond to. What if the guidance is wrong?"
			if c.phase in ["resolved","closed"]:
				body="It’s settled by the stake. We didn’t have to take it away to do our job." if c.disposition=="relocated" else "The immediate manifestation has been stabilized. We’ll keep monitoring this boundary even though the encounter is over."
				if c.phase=="closed":
					body+=" Mercer should know why the old guidance was insufficient."
					if regional_observed("AWE-091",["alder_trail","alder_habitat"]):body="I saw the survey stake hold while Knurl reversed its own relation. We preserved a home and learned how the boundary behaves. That's a better field report than an extraction tally."
			if c.response and not c.rhea:options=[["COMPARE PROCEDURE WITH THE EVIDENCE","challenge"]]
		"alder-rest":
			body="Theo's supervised field recovery kit. No new records are required. Recover your partners before approaching the orchard again."
			options=[["RECOVER THE PARTY","rest"]]
	return {"kind":"alderCase","id":id,"speaker":speaker,"role":role,"message":body,"options":options}

# Optional local evidence uses the same native commit/rollback contract.
func alder_delivery_action(id:String,action:String,path:String)->Dictionary:
	if not AlderLife.available(g,id) or not AlderBasin.gate(g) or not nearby(id) or coherence_busy():return {"ok":false,"message":"This local contact is unavailable."}
	var offer=AlderLife.offer(g,id)
	if not offer.get("options",[]).any(func(o):return str(o[1])==action):return {"ok":false,"message":"That independent delivery action is unavailable."}
	var before=g.duplicate(true);var pages:Array=[]
	if action=="delivery_read" and id in [AlderLife.POST,AlderLife.LEDGER]:
		if g.observations.has(id):return {"ok":false,"message":"This independent copy is already filed."}
		g.observations.append(id)
		pages=[{"speaker":"FIELD RECORD","role":"","record_id":id,"text":AlderLife.RECORDS[id].text}]
	elif action=="delivery_compare" and id=="alder-postmaster":
		if not g.observations.has(AlderLife.POST) or not g.observations.has(AlderLife.LEDGER) or g.observations.has(AlderLife.COMPARED):return {"ok":false,"message":"Both original copies must be retained independently."}
		if g.credits>99999992:return {"ok":false,"message":"Make space in the requisition account before filing."}
		g.observations.append(AlderLife.COMPARED);g.credits+=8
		pages=[ordinary_page("NELL AVERY","nell","The same parcel came back to me. I could hold it in both hands. But the place it was meant to reach was gone. We need the county to listen to the people who actually live here."),ordinary_page("RHEA","rhea","You've given us something better than a copied map. We will leave both originals with you. Tell the carriers to confirm the destination with the resident, not the new sign."),ordinary_page("VALE / COMMS","vale","The parcel was still in his hands when he got back? Oh, so the object wasn't duplicated, the destination changed! That gives us a different hypothesis. Nell—could I have the route and times, without the recipient's details?" ,{"vitalityBeat":"delight","leitmotif_cue":"rv_hypothesis"}),{"speaker":"FIELD RECORD","role":"","record_id":AlderLife.COMPARED,"text":"Independent deliveries documented. +8 field requisition credits."}]
	else:return {"ok":false,"message":"Unsupported local delivery action."}
	if not save_case(path):g=before;return {"ok":false,"message":"The previous case remains intact. The original copy was not filed."}
	return {"ok":true,"kind":"dialogue","pages":pages,"message":str(pages[-1].text)}

func alder_region_action(id:String,action:String,path:String)->Dictionary:
	var before=g.duplicate(true);var pages:Array=[];var result="Observation preserved."
	if action=="region_wrong":return {"ok":false,"message":"The newly displaced concrete edge appeared after the discrepancy. Use an independently measured reference, not the effect itself."}
	if action=="region_talk":
		pages=[ordinary_page("LENA ORTIZ","lena","They’re closing roads when the two maps disagree. One family couldn’t get a delivery to the house. I've got a maintenance recording that may turn out to be connected, but I'm not giving you a private witness's name before she agrees."),ordinary_page("RHEA","rhea","Keep the original. Call us when you're ready.")]
		return {"ok":true,"kind":"dialogue","pages":pages,"message":"Independent contact."}
	if action=="region_rest":recover();result="Recovered at the public shelter."
	else:
		var receipt={"alder-square-report":"alder_square_report","alder-square-theo":"alder_square_commit","alder-trail-a":"alder_trail_a","alder-trail-b":"alder_trail_b","alder-trail-test":"alder_trail_commit"}.get(id,"")
		if receipt.is_empty() or g.observations.has(receipt):return {"ok":false,"message":"This original observation is already preserved."}
		g.observations.append(receipt)
		if receipt=="alder_square_commit":
			pages=[ordinary_page("THEO BELL","theo","It was Elsie Hudson who called. She went to collect her post and found it sitting on the foundations of the house she moved out of. The other order identifies her actual home. Neither office has admitted a fault."),ordinary_page("RHEA","rhea","If the addresses keep overlapping, a family could open its front door and find a different street. That’s not a paperwork problem."),ordinary_page("THEO BELL","theo","Orchard Lane is east. Forget the dispatch directions; follow the actual road. We need her permission before we start doing anything.")]
		elif receipt=="alder_trail_commit":
			pages=[ordinary_page("VALE / COMMS","vale","Good! You have two different material edges, but only one measurable reference that predates the anomaly. The new boundary isn't proof of a new property. We can follow the stable one without making the contradiction worse.",{"vitalityBeat":"delight","leitmotif_cue":"rv_hypothesis"}),ordinary_page("RHEA","rhea","Then that's the path we're taking. Keep the original mark in view.")]
	if not save_case(path):g=before;return {"ok":false,"message":"The previous record remains intact."}
	if not pages.is_empty():return {"ok":true,"kind":"dialogue","pages":pages,"message":result}
	return {"ok":true,"kind":"alderResult","id":id,"message":result}

func alder_action(id:String,action_id:String,path=SAVE_PATH)->Dictionary:
	var offer=alder_offer(id)
	if offer.is_empty() or not offer.get("options",[]).any(func(o):return o[1]==action_id):return {"ok":false,"message":"That action is not supported by the current evidence."}
	if AlderLife.is_new(id):return alder_delivery_action(id,action_id,path)
	if id=="alder-meridian-case":return meridian_case_action(id,action_id,path)
	if id=="alder-current-address" and action_id=="county_notice_review":
		if not g.observations.has(MeridianEvidence.ALDER_NOTICE):return {"ok":false,"message":"The notice has not been recorded."}
		var review_pages=[{"speaker":"COUNTY SERVICE HOLD","role":"","record_id":MeridianEvidence.ALDER_NOTICE,"text":MeridianEvidence.RECORDS[MeridianEvidence.ALDER_NOTICE].text}]
		if g.observations.has(MeridianEvidence.ALDER_WITHDRAWN):review_pages.append({"speaker":"COUNTY UPDATE","role":"","record_id":MeridianEvidence.ALDER_WITHDRAWN,"text":MeridianEvidence.RECORDS[MeridianEvidence.ALDER_WITHDRAWN].text})
		return {"ok":true,"kind":"dialogue","pages":review_pages}
	if id in AlderBasin.Region.POINTS:return alder_region_action(id,action_id,path)
	var before=g.duplicate(true);var msg_before=last_message;var c=g.alderBasin;var text="";var pages:Array=[]
	match action_id:
		"accept":
			c.phase="accepted"
			pages=[ordinary_page("MERCER","officer","Venn asked me to keep the future-dated slip unchanged. I've requested a regional copy. But we aren't going to put an entire county under investigation just to explain our own records.",{"leitmotif_cue":"leitmotif_mercer"}),ordinary_page("RHEA","rhea","So we help the people who actually called us?",{"expression":"focused"}),ordinary_page("MERCER","officer","Exactly. You can put that on the forms if anyone asks. Talk to the field naturalist, Theo Bell. We don't take property without permission.",{"manifestationBeat":"dry_amusement"})]
		"depart":
			var first=c.phase=="accepted"
			if first:c.phase="investigating"
			var enter_square=first or (c.phase=="investigating" and not g.observations.has("alder_square_commit"))
			visit("alder_square" if enter_square else "alder_town");g.x=3;g.y=11 if enter_square else 10;g.dir="right"
			if before.alderBasin.phase=="accepted":
				pages=alder_opening()
			else:text="Returned to Alder Basin. The case evidence is unchanged."
		"consent":
			c.resident=true;c.consent=true;text="Elsie agrees to the non-destructive comparison. Her request to retain the kettle is noted."
		"record":
			var key=id.trim_prefix("alder-").replace("-","_")
			c.records.append(key);text="Independent record preserved. It does not substitute for the other sources."
		"compare":
			c.theo=true;c.phase="surveying"
			# Concrete county service consequence follows the actual comparison.
			if not g.observations.has(MeridianEvidence.ALDER_NOTICE):g.observations.append(MeridianEvidence.ALDER_NOTICE)
			pages=[
				ordinary_page("THEO BELL","theo","Three different records. Look: the kettle changed hands, Elsie moved, and the old step never moved an inch. Which one of those facts does it care about?"),
				ordinary_page("ELSIE HUDSON","elsie","My husband set that step himself. I've moved twice since then. Yesterday my letters went to a patch of empty ground. I chose this house. I don't want the old one back at its expense.",{"expression":"concern"}),
				ordinary_page("VALE / COMMS","vale","The STEP stayed and the kettle moved! So the object and the address give us independent references. If we compare which one changes the edge, we could—",{"leitmotif_cue":"rv_hypothesis","vitalityBeat":"delight"}),
				ordinary_page("VALE / COMMS","vale","Right. Elsie, we're not going to move your home. Theo, find us a marker that was in the ground before this began.",{"vitalityBeat":"concern","expression":"concern"})
			]
			if g.observations.has(AlderLife.COMPARED):
				pages.append_array([ordinary_page("RHEA","rhea","Nell kept the postmark; Jonah kept his ledger. Their carrier reached the empty lot even though the parcel was still in his hands. We have a witness to a different destination, not just another map."),ordinary_page("ELSIE HUDSON","elsie","That was my delivery. Jonah sent it again. The second driver came to the door because I told him how to get here. I thought I was going mad." ,{"expression":"concern"}),ordinary_page("VALE / COMMS","vale","Then let’s preserve the route the second driver took. If the old reference can reassert itself, the ordinary directions matter. Thank you, Elsie.",{"vitalityBeat":"resolve"})])
			pages.append(ordinary_page("ELSIE HUDSON","elsie","You see that notice? My deliveries are on hold until I've proved my address. I pay the bills here. Am I meant to stand on a foundation to collect my post?",{"expression":"concern"}))
			if g.observations.has("vestigia-meridian-alder-pause"):
				pages.append_array([
					ordinary_page("THEO BELL","theo","I called dispatch. They used the old survey result they had before Rao paused her recorder. The pause is still in effect, but their decision isn't."),
					ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","The county has used an earlier provisional result. I didn't sign a change of address. I'll request a correction now; I still need a boundary they'll accept.",{"illustration":"meridian-rao","vitalityBeat":"conviction","music_cue":"vestigia_meridian"}),
					ordinary_page("RHEA","rhea","You switched off the equipment, but the reading's still doing harm. Get her service hold reviewed while we find the marker.")
					])
			else:
				pages.append_array([
					ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","I gave the county a provisional reading. It points to the former parcel. Dispatch was not authorized by Meridian to suspend her deliveries.",{"illustration":"meridian-rao","vitalityBeat":"conviction","music_cue":"vestigia_meridian"}),
					ordinary_page("ELSIE HUDSON","elsie","It's funny. All these signatures, and it's my name at the top."),
					ordinary_page("RHEA","rhea","They acted on your survey, Anika. She's the one who can't get a delivery. Tell dispatch to stop treating her house as a mistake."),
					ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","I'll ask them to hold the boundary decision. I'm not withdrawing the original observation. Give me a marker the county engineer can check without either team's equipment.",{"expression":"focused","vitalityBeat":"conviction"}),
					ordinary_page("VALE / COMMS","vale","Yes! A control that existed before the discrepancy. A receiver agreeing with itself is no help to Elsie. We need that independent position.",{"vitalityBeat":"command"})
					])
			pages.append({"speaker":"COUNTY SERVICE HOLD","role":"","record_id":MeridianEvidence.ALDER_NOTICE,"text":MeridianEvidence.RECORDS[MeridianEvidence.ALDER_NOTICE].text})
			consequentia_insert(pages,pages.size(),"CQ-07",{"action_id":action_id,"c":c})
			pages.append(ordinary_page("THEO BELL","theo","Old iron stake, on the orchard trail. I'll meet you past it. Elsie, give dispatch my number if they call again. They're not making you explain this alone."))
		"marker":c.marker=true;text="The marker remains at the same measured position after the kettle is moved away. Independent reference recorded."
		"observe":
			c.response=true;text="As the independent marker holds, the distorted roots settle. The guardian turns from the old stone to the stable boundary. No hostile response. Speak with Rhea before choosing an intervention."
			pages=[ordinary_page("FIELD RECORD","","The physical edge of the orchard splits into two incompatible positions. The Occupant unfolds from the old foundation. Its living rooms are drawn toward the independently verified marker, not the displaced object.",{"crisis_sequence":"alder","music_cue":"vestigia_method"}),ordinary_page("THEO BELL","theo","It isn't following the kettle. It's following the boundary. Did you see it turn?"),ordinary_page("VALE / COMMS","vale","Look at the upstairs window! Same room through two different walls. It's moving toward the marker, not the kettle. It might be looking for somewhere those rooms can fit.",{"vitalityBeat":"delight","expression":"excited","leitmotif_cue":"rv_hypothesis"}),ordinary_page("RHEA","rhea","And what if the place it finds is Elsie's living room? Vale, she's still in that house.",{"expression":"concern"}),ordinary_page("VALE / COMMS","vale","Right. Keep her house outside the experiment. Theo, which foundation was empty before this?",{"expression":"focused","vitalityBeat":"command"})]
		"challenge":
			c.rhea=true
			pages=[ordinary_page("RHEA","rhea","I know what the field guide says. Remove the source. But if we remove it, where do the rooms go?",{"music_cue":"alder_conscience","vitalityBeat":"resolve"}),ordinary_page("THEO BELL","theo","Moving the creature might break the effect, or displace the habitat. We can start with the reference it already recognizes."),ordinary_page("RHEA","rhea","We could win a fight and leave her with no house. I'm not putting that down as a successful containment."),ordinary_page("THEO BELL","theo","We can guide the Occupant to the verified boundary, or separate its overlapping rooms under supervision. Keep both readings whichever way we do it.")]
		"relocate":c.phase="resolved";c.disposition="relocated";text="The Occupant folds its borrowed rooms away. The old foundation remains independent of Elsie’s home."
		"battle":
			if not begin_battle(Occupant.ID,Occupant.KIND,"Alder Basin / Orchard Boundary",false,14):return {"ok":false,"message":"Recover your partners before approaching the guardian."}
			g.battle.alder_guardian=true
		"rest":recover();text="Your party has recovered. The investigation and independent evidence remain intact."
		"return":
			if g.credits>99999980:return {"ok":false,"message":"The case cannot be filed right now."}
			c.phase="closed";c.returned=true;c.rewarded=true;g.credits+=20
			if g.observations.has(MeridianEvidence.ALDER_NOTICE) and not g.observations.has(MeridianEvidence.ALDER_WITHDRAWN):g.observations.append(MeridianEvidence.ALDER_WITHDRAWN)
			var outcome="The manifestation withdrew from the verified boundary." if c.disposition=="relocated" else "The guardian was stabilized during the supervised encounter; Theo will monitor the original habitat."
			pages=[ordinary_page("ELSIE HUDSON","elsie","My sister wanted me to throw it away. First kettle I bought when I moved out. I think I'd like to have tea with it, if that's allowed.",{"music_cue":"alder_home"}),ordinary_page("RHEA","rhea","Tea sounds perfect.",{"expression":"relieved","vitalityBeat":"admiration"}),ordinary_page("THEO BELL","theo",outcome),ordinary_page("THEO BELL","theo","The old foundation still has two edges. Today the carrier found your house. That's what I'll put on the report, no more and no less."),ordinary_page("RHEA","rhea","I'm glad it didn't bring back the old house. Elsie, you didn't have to give up the life you've built just because a machine found the other one.",{"expression":"focused"}),ordinary_page("MERCER / FIELD RADIO","officer","Give dispatch the stable marker, Theo. Keep both maps. No work on that parcel until somebody verifies it. Elsie's home isn't our laboratory.",{"leitmotif_cue":"leitmotif_mercer"}),ordinary_page("LENA ORTIZ / COMMS","lena","Theo gave me your contact. Lena Ortiz, up at Broadcast Ridge. A receiver has a repair call dated tomorrow, but there isn't a repair on the schedule. Can you come hear it before dispatch sends someone?"),ordinary_page("FIELD RECORD","","ORDINARY THINGS / FILED. Household property remains with the resident. Case reward: 20 CR. An independent future-dated recording awaits at Broadcast Ridge.")]
			if g.observations.has(MeridianEvidence.ALDER_WITHDRAWN):
				pages.insert(4,ordinary_page("THEO BELL","theo","Dispatch withdrew the hold after they saw the marker and heard Elsie. They took the notice down. Both maps stay on file."))
				pages.insert(5,ordinary_page("ELSIE HUDSON","elsie","Someone knocked and handed me my mail. That's all I wanted. Thank you.",{"expression":"relieved"}))
				pages.insert(6,ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","The revised dispatch reference is accepted. I've retained my earlier reading. No further testing on Elsie's parcel; the discrepancy goes to a separate site.",{"vitalityBeat":"conviction","expression":"focused","music_cue":"vestigia_meridian"}))
				pages.insert(7,{"speaker":"COUNTY UPDATE","role":"","record_id":MeridianEvidence.ALDER_WITHDRAWN,"text":MeridianEvidence.RECORDS[MeridianEvidence.ALDER_WITHDRAWN].text})
				consequentia_insert(pages,8,"CQ-08",{"action_id":action_id,"c":c})
		"contact":c.contact=true;text="Theo's independent technical contact is retained. No resident identifiers are included."
	var manifestation=""
	var witness_id="INT-07" if action_id=="record" and id=="alder-old-address" else "INT-08" if action_id=="marker" else ""
	if not witness_id.is_empty() and not g.interference.committed.has(witness_id) and g.interference.pending.is_empty():
		var event=Interference.by_id(witness_id)
		if event.map==g.map and Interference.gate(g,event):
			var committed=Interference.commit(g.interference,event)
			if not committed.is_empty():g.interference=committed;manifestation=witness_id
	if not save_case(path):g=before;last_message=msg_before;return {"ok":false,"message":"The change was not saved. The previous case remains intact."}
	if action_id=="battle":return {"ok":true,"kind":"battle"}
	if not pages.is_empty():return {"ok":true,"kind":"dialogue","pages":pages,"message":str(pages[-1].text)}
	note(text);return {"ok":true,"kind":"alderResult","id":id,"message":text,"manifestation":manifestation}

# INTERFERENCE: Native case owns all durable mutations. Presentation is
# replayable from a pending event, and no progression record is inferred.
# Optional evidence, derived from the existing committed incident. The
# player's placement is checked independently of the presentation.
func crisis_comparison_history_valid(c:Dictionary)->bool:
	if not c.get("observations",[]).has(CRISIS_COMPARISON_ID):return true
	var ledger=c.get("interference",{})
	return ledger.get("committed",{}).has("INT-10") and not ledger.get("pending",[]).has("INT-10") and c.get("visited",[]).has("operations")
func crisis_comparison_offer()->Dictionary:
	if g.map!="operations" or g.battle!=null or direct_exposure_active():return {}
	if not g.interference.committed.has("INT-10") or not g.interference.pending.is_empty():return {}
	return {"recorded":g.observations.has(CRISIS_COMPARISON_ID),"stations":[{"name":"WEST / 03","variant":"astral","node":"Obstacle_0"},{"name":"CENTRE / 09","variant":"damp","node":"Obstacle_2"},{"name":"EAST / 03","variant":"broken","node":"Obstacle_1"}]}
func file_crisis_comparison(readings:Array,path=SAVE_PATH)->Dictionary:
	var offer=crisis_comparison_offer()
	if offer.is_empty() or offer.recorded:return {"ok":false,"message":"This comparison is not available."}
	if readings!=["fold","water","fracture"]:return {"ok":false,"message":"The original photographs disagree with that placement. Check the physical evidence; no finding was filed."}
	var prior=g.duplicate(true)
	g.observations.append(CRISIS_COMPARISON_ID)
	if not save_case(path):g=prior;return {"ok":false,"message":"The previous record remains intact. Retry when ready."}
	return {"ok":true,"message":"Three distinct conditions on a shared circuit. Original observations retained.","pages":[ordinary_page("VALE","vale","Three banks, same circuit. Fold, water, fracture! That doesn't fit an ordinary electrical fault. Oh, can I have the photographs separately? Nobody needs to stand at the banks again.",{"vitalityBeat":"delight","expression":"focused","leitmotif_cue":"rv_hypothesis"}),ordinary_page("MERCER","officer","Keep them separate. Then we get this floor back to a place people can work without guessing which desk is safe.",{"expression":"focused"})]}

# The returned receiver is a read-only comparison of witnessed evidence,
# not a way to replay the warning or begin the next chapter.
func relay_warning_history_valid(c:Dictionary)->bool:
	var observations=c.get("observations",[])
	if not observations.has(RELAY_WARNING_ID):return true
	var ledger=c.get("interference",{})
	var relay=c.get("deadAirChapter",{}).get("relay",{})
	return observations.count(RELAY_WARNING_ID)==1 and relay.get("phase","")=="closed" and relay.get("delivered",false) and ledger.get("committed",{}).has("INT-13") and not ledger.get("pending",[]).has("INT-13") and c.get("visited",[]).has("operations")
func relay_warning_comparison_offer()->Dictionary:
	if g.map!="operations" or g.battle!=null or direct_exposure_active():return {}
	if not g.deadAirChapter.relay.delivered or not g.interference.committed.has("INT-13") or not g.interference.pending.is_empty():return {}
	var delta=position()-Vector2i(12,8)
	if absi(delta.x)+absi(delta.y)>2:return {}
	return {"recorded":g.observations.has(RELAY_WARNING_ID),"segments":["source","local"],"route":g.deadAirChapter.relay.route}
func file_relay_warning_comparison(samples:Array,path=SAVE_PATH)->Dictionary:
	var offer=relay_warning_comparison_offer()
	if offer.is_empty() or offer.recorded:return {"ok":false,"message":"The original comparison is not available."}
	if samples.size()!=2 or not samples.has("source") or not samples.has("local"):return {"ok":false,"message":"Read both independent records before filing. Neither reading alone establishes an event."}
	var prior=g.duplicate(true)
	g.observations.append(RELAY_WARNING_ID)
	if not save_case(path):g=prior;return {"ok":false,"message":"The previous record remains intact. Retry when ready."}
	var pages=[
		ordinary_page("VALE","vale","There! A second timestamp. The relay's disconnected and an independent clock got the same destination. That is an entirely testable hypothesis! We can compare whether the overlap follows the signal or the place.",{"expression":"excited","vitalityBeat":"delight","leitmotif_cue":"rv_hypothesis"}),
		ordinary_page("VALE","vale","Except that place is the Interstice. Living specimens. Right. We compare the existing readings, not a new event. Nobody powers that receiver to see what it predicts.",{"expression":"concern","vitalityBeat":"realization"}),
		ordinary_page("JUNE","june","I kept wondering if the slip meant I had to leave again tomorrow. Please check whether those creatures are safe without expecting them to be anywhere a machine says.",{"expression":"concern","leitmotif_cue":"leitmotif_june"}),
		ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","My clock is independent. Both warnings point to tomorrow. I want independent observers present before that time, not an after-action report that says every cell was fine.",{"illustration":"meridian-rao","expression":"focused","vitalityBeat":"conviction","music_cue":"vestigia_meridian"}),
		ordinary_page("MERCER","officer","Technical comparisons, yes. No access to occupied cells. We don't yet know what a crossing changes.",{"expression":"focused","vitalityBeat":"protection","leitmotif_cue":"leitmotif_mercer"}),
		ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","Then who checks your count? Your printer already produced a return that hadn't happened. A tidy occupancy report tomorrow could be an observation or a prediction. You need someone who hasn't used your clock.",{"illustration":"meridian-rao","expression":"skeptical","vitalityBeat":"disagreement"}),
		ordinary_page("VALE","vale","We can count with the custodians and compare an independent reading. Keep both if they disagree. Check the actual cells and partners. No new test signal.",{"expression":"focused","vitalityBeat":"command"})]
	var prior_survey="You let Theo stop the Alder survey, Anika. I want the same arrangement here: a change gets reported before either team intervenes." if g.observations.has("vestigia-meridian-alder-pause") else "Your kit at the ridge was independent. Keep it that way. If you see a change, call us before you connect anything."
	pages.append(ordinary_page("RHEA","rhea",prior_survey,{"expression":"focused"}))
	var custody="The protected recording remains with its custodian. We'll exchange only technical timestamps." if g.deadAirChapter.custody!="anonymized" else "Lena's anonymized copy is the limit of what we agreed. We'll exchange only technical timestamps."
	pages.append(ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao",custody+" If any of your cells change, I expect to hear about it from you, not in next week's minutes. I will submit an oversight request with the original timestamps. I will not wait for the Directorate to declare this closed.",{"illustration":"meridian-rao","expression":"focused","vitalityBeat":"conviction"}))
	consequentia_insert(pages,pages.size(),"CQ-16")
	pages.append(ordinary_page("MERCER","officer","We'll exchange technical updates. No new access today. Vale, check the cells with their custodians. Recruit, once you have your own projection established, check the visitor tray on the east side of the exchange desk. Bring the originals back. Don't follow a printed destination.",{"expression":"focused","vitalityBeat":"protection"}))
	return {"ok":true,"message":"Both original warnings remain independent. No signal was replayed.","pages":pages}

# A signed-looking future receipt is not admission authority. This optional
# post-Relay observation uses the physical exchange desk and the existing
# case ledger. Neither the roster nor the projection anchor can be modified.
func meridian_visitor_history_valid(c:Dictionary)->bool:
	var obs=c.get("observations",[])
	if not obs.has(MERIDIAN_VISITOR_ID):return true
	return obs.count(MERIDIAN_VISITOR_ID)==1 and obs.has(RELAY_WARNING_ID) and relay_warning_history_valid(c) and c.get("vestibule",{}).get("first_visit",false)
func meridian_visitor_visible()->bool:
	return g.map==Interstice.MAP and g.vestibule.projection!=null and g.observations.has(RELAY_WARNING_ID) and relay_warning_history_valid(g)
func meridian_visitor_offer()->Dictionary:
	if not meridian_visitor_visible() or g.battle!=null or direct_exposure_active():return {}
	# Leave the west, north and south approaches to the actual exchange
	# terminal unchanged. The visitor tray has its own approach on the east.
	if position()!=Vector2i(15,5):return {}
	return {"recorded":g.observations.has(MERIDIAN_VISITOR_ID),"segments":["denial","receipt"],"reserve_count":g.reserve.size()}
func file_meridian_visitor_receipt(samples:Array,path=SAVE_PATH)->Dictionary:
	var offer=meridian_visitor_offer()
	if offer.is_empty() or offer.recorded:return {"ok":false,"message":"The visitor tray is not available here."}
	if samples.size()!=2 or not samples.has("denial") or not samples.has("receipt"):return {"ok":false,"message":"Read both originals. A future-dated receipt cannot open a cell."}
	var prior=g.duplicate(true)
	g.observations.append(MERIDIAN_VISITOR_ID)
	if not save_case(path):g=prior;return {"ok":false,"message":"The originals remain in place. Retry the filing."}
	var pages=[
		ordinary_page("FIELD RECORD","","The paper is warm. Its embossed visitor seal is from the exchange terminal itself. The original access log still reads REFUSED. The second sheet says MERIDIAN / VISITOR ADMITTED / INSPECTION COMPLETE, TOMORROW 11:17."),
		ordinary_page("VALE / COMMS","vale","Oh! The same embossing. The terminal has never been linked to Meridian, yet it has a refusal AND a completed visit. Two outcomes from one request. Don't scan it. Photograph the seal; keep both sheets apart.",{"expression":"excited","vitalityBeat":"delight","leitmotif_cue":"rv_hypothesis"}),
		ordinary_page("MERCER / COMMS","officer","Our local ledger has "+str(offer.reserve_count)+" reserved partners assigned here. I won't have a predicted inspection close their files. Nobody has authorized Meridian to enter or move a specimen.",{"expression":"concern","vitalityBeat":"protection","leitmotif_cue":"leitmotif_mercer"}),
		ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","I submitted the oversight request after our conversation. I have not crossed into the Interstice. Your terminal says I've completed an inspection? Keep both records. I am not withdrawing the request.",{"illustration":"meridian-rao","expression":"focused","vitalityBeat":"conviction","music_cue":"vestigia_meridian"}),
		ordinary_page("RHEA / COMMS","rhea","Anika, the village lost a shelter after your shared-clock trial. Living things wait in these cells for us to come back. That receipt doesn't entitle you to cross." if g.observations.has(MeridianEvidence.COUNTY_TRIAL) else "Anika, these cells aren't empty offices. A receipt from tomorrow can't tell us who's inside today. We need to check the creatures, not let the receipt decide where they belong.",{"expression":"concern","vitalityBeat":"resolve"}),
		ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","And if the denial is the piece of paper that disappears tomorrow? Somebody outside this building needs to be able to testify that it existed. Send me the discrepancy without the names. I'll file the request as unresolved.",{"expression":"focused","vitalityBeat":"conviction"}),
		ordinary_page("MERCER / COMMS","officer","No names, no habitat inspection. An independently witnessed review of the disputed papers, yes. Recruit, use your original anchor. That sheet does not change the way you return.",{"expression":"focused","vitalityBeat":"command"}),
		ordinary_page("VALE / COMMS","vale","We can preserve the disagreement even if tomorrow's terminal can't. That's a useful experiment in its own right. Please keep the original route.",{"expression":"concern","vitalityBeat":"realization"})]
	return {"ok":true,"message":"Two contradictory original receipts preserved. No admission or specimen transfer occurred.","pages":pages}

# The local material witness is separate from the actual traversal contract.
func meridian_anchor_history_valid(c:Dictionary)->bool:
	var obs=c.get("observations",[])
	return not obs.has(MERIDIAN_ANCHOR_ID) or (obs.count(MERIDIAN_ANCHOR_ID)==1 and obs.has(MERIDIAN_VISITOR_ID) and meridian_visitor_history_valid(c))
func meridian_anchor_offer()->bool:
	return meridian_visitor_visible() and g.battle==null and not direct_exposure_active() and g.observations.has(MERIDIAN_VISITOR_ID) and not g.observations.has(MERIDIAN_ANCHOR_ID) and nearby("interstice-return")
func file_meridian_anchor_witness(path=SAVE_PATH)->Dictionary:
	if not meridian_anchor_offer():return {"ok":false,"message":"There is no independent anchor observation here."}
	var prior=g.duplicate(true)
	g.observations.append(MERIDIAN_ANCHOR_ID)
	if not save_case(path):g=prior;return {"ok":false,"message":"Physical anchor unchanged. The observation was not filed."}
	var pages=[
		ordinary_page("RHEA / COMMS","rhea","The return ring! There's a second edge on the camera. Don't reach into the dark one. Stay where you are.",{"expression":"concern","vitalityBeat":"preparation"}),
		ordinary_page("VALE / COMMS","vale","It's a solid arc on the SAME mounting points, but the original anchor is still there. No second departure relation in the readings. It looks like another exit. It isn't verified as one.",{"expression":"excited","vitalityBeat":"realization","leitmotif_cue":"rv_hypothesis"}),
		ordinary_page("MERCER / COMMS","officer","The original position where you projected is your route home. We're not using the other arc to admit anybody, no matter what that receipt says.",{"expression":"focused","vitalityBeat":"protection"}),
		ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","My request didn't open a ring. The terminal recorded a completed visit, then your machinery changed. I'm filing for emergency county oversight tonight. If your office can't distinguish an application from a completed visit, we need an independent review.",{"illustration":"meridian-rao","expression":"focused","vitalityBeat":"conviction","music_cue":"vestigia_meridian"}),
		ordinary_page("MERCER / COMMS","officer","You're asking the county to authorize access somewhere we can't map. I won't open a door because a piece of paper has an emergency stamp on it.",{"expression":"focused","vitalityBeat":"command"}),
		ordinary_page("RHEA / COMMS","rhea","Ask the people in those cells before you turn a disputed visit into a real one. Recruit, use the original ring. I'll be waiting.",{"expression":"focused","vitalityBeat":"resolve"})]
	return {"ok":true,"pages":pages,"message":"Independent material witness filed. The verified projection remains unchanged."}

# The visitor is admitted to the ordinary Operations meeting area only.
# This is an optional in-person conversation, not a threshold admission.
func meridian_oversight_history_valid(c:Dictionary)->bool:
	var obs=c.get("observations",[])
	return not obs.has(MERIDIAN_OVERSIGHT_ID) or (obs.count(MERIDIAN_OVERSIGHT_ID)==1 and obs.has(MERIDIAN_ANCHOR_ID) and meridian_anchor_history_valid(c) and c.get("visited",[]).has("operations"))
func meridian_petition_at_board()->bool:
	return g.map=="operations" and nearby("story-caseboard") and not institutional_record(MERIDIAN_OVERSIGHT_ID).is_empty()
func meridian_oversight_pending()->bool:
	return g.map=="operations" and g.observations.has(MERIDIAN_ANCHOR_ID) and not g.observations.has(MERIDIAN_OVERSIGHT_ID) and g.vestibule.projection==null and g.interference.pending.is_empty()
func meridian_oversight_point(occupied:Array)->Dictionary:
	if not meridian_oversight_pending():return {}
	for pos in [Vector2i(15,6),Vector2i(16,6),Vector2i(15,7)]:
		if not valid_cell(pos,map_data()) or not door_at(pos).is_empty():continue
		if occupied.any(func(p):return Vector2i(int(p.x),int(p.y))==pos):continue
		return {"id":MERIDIAN_OVERSIGHT_POINT,"x":pos.x,"y":pos.y,"kind":"npc","label":"ANIKA RAO / OVERSIGHT PETITION","asset":"map-rao"}
	return {}
func meridian_oversight_offer()->Dictionary:
	if not meridian_oversight_pending() or g.battle!=null or direct_exposure_active() or not nearby(MERIDIAN_OVERSIGHT_POINT):return {}
	return {"kind":"dialogue","message":"Rao waits with a paper copy of her pending petition.","pages":[]}
func file_meridian_oversight(path=SAVE_PATH)->Dictionary:
	if meridian_oversight_offer().is_empty():return {"ok":false,"message":"Rao is not available here."}
	var prior=g.duplicate(true)
	g.observations.append(MERIDIAN_OVERSIGHT_ID)
	if not save_case(path):g=prior;return {"ok":false,"message":"The visit was not filed. The previous record remains intact."}
	var pages=[
		ordinary_page("ANIKA RAO","rao","Here. Paper copy, signed in ink. I brought it myself because I don't trust either terminal to tell you what I applied for.",{"expression":"focused","vitalityBeat":"conviction","music_cue":"vestigia_meridian"}),
		ordinary_page("MERCER","officer","I'll take the copy. The county hasn't granted the review. This isn't permission to enter a threshold sector.",{"expression":"focused","vitalityBeat":"command","leitmotif_cue":"leitmotif_mercer"}),
		ordinary_page("ANIKA RAO","rao","A girl in the county has waited three years for an answer about her father. Your office gave her a case number. I gave her a date. That date passed. I can't send another letter that says we're still investigating.",{"expression":"concern","vitalityBeat":"discomfort"}),
		ordinary_page("VALE","vale","I want to find him too. A real return, not a terminal printing RETURNED. We just watched a machine invent a completed inspection. Forcing it to agree could give her a result with no person behind it.",{"expression":"focused","vitalityBeat":"command","leitmotif_cue":"rv_hypothesis"}),
		ordinary_page("ANIKA RAO","rao","Then let independent witnesses examine the originals. If you refuse, I'll take that refusal to the county. Meridian's public-land work will continue. Your office doesn't get a veto over every missing-person case in Stillwater.",{"expression":"focused","vitalityBeat":"conviction"}),
		ordinary_page("RHEA","rhea","The people who live on that land get to refuse. You called Switchback a dry run, and they lost their shelter. If the county sends you back there, ask them what they're actually agreeing to." if g.observations.has(MeridianEvidence.COUNTY_TRIAL) else "Then ask the people on that land before you set up another test. Public land doesn't mean the people there are public property.",{"expression":"focused","vitalityBeat":"resolve"}),
		ordinary_page("JUNE","june","I was a name on a board for a while. Now I'm standing right here. Please don't promise that girl another June. I can't tell you how to bring her father back.",{"expression":"concern","vitalityBeat":"resolve","leitmotif_cue":"leitmotif_june"}),
		ordinary_page("MERCER","officer","The petition and refusal stay on file. I'll arrange a review of technical readings with independent witnesses. No names, no new route, no access to the cells. The residents still get to say no.",{"expression":"focused","vitalityBeat":"protection"}),
		ordinary_page("ANIKA RAO","rao","Then that's what I'll bring to the county. I want your refusal available tomorrow, even if the receipt says we already settled this.",{"expression":"skeptical","vitalityBeat":"disagreement"})]
	if SwitchbackRefuge.opened(g):
		pages.insert(5,ordinary_page("RHEA","rhea","Those neighbors offered their porch because the cabin is still part of your receiver. Thank you for the blankets, but they shouldn't have to run an emergency shelter in their own house.",{"expression":"focused","vitalityBeat":"resolve"}))
		pages.insert(6,ordinary_page("ANIKA RAO","rao","The county has the repair request. It isn't contingent on my petition. They shouldn't be charged for my test.",{"expression":"concern","vitalityBeat":"discomfort"}))
	if g.observations.has(MeridianEvidence.PAUSE):
		pages.insert(5,ordinary_page("ANIKA RAO","rao","Theo's instruction to pause acquisition in Alder Basin stands. The petition doesn't reopen that survey.",{"expression":"focused"}))
	consequentia_insert(pages,pages.size(),"CQ-14")
	for page in pages:page["meridian_in_person"]=true
	return {"ok":true,"kind":"dialogue","pages":pages,"message":"Petition received without granting access. Native custody and return remain unchanged."}

func interference_step(path=SAVE_PATH)->Dictionary:
	if g.battle!=null or direct_exposure_active() or elevator_in_transit() or lab_intro_pending():return {}
	var e=Interference.choose(self)
	return commit_local_interference(e,path)
# The explicit post-credits choice selects the canonical incident, not a
# proximity-based optional encounter. It remains inside the same save transaction.
func interference_postcredits(path=SAVE_PATH)->Dictionary:
	if not next_chapter_available("ordinary") or g.battle!=null or direct_exposure_active():return {}
	var e=Interference.by_id("INT-10")
	if not Interference.gate(g,e) or g.map!=e.map:return {}
	var cell=Interference.center(e)
	if not valid_cell(cell,map_data()) or not door_at(cell).is_empty():return {}
	return commit_local_interference(e,path)
func commit_local_interference(e:Dictionary,path:String)->Dictionary:
	if e.is_empty():return {}
	var next=Interference.commit(g.interference,e)
	if next.is_empty():return {}
	var prior=g.interference;g.interference=next
	if not save_case(path):g.interference=prior;return {}
	return e
func interference_acknowledge(id:String,path=SAVE_PATH)->bool:
	var next=Interference.acknowledge(g.interference,id)
	if next.is_empty():return false
	var prior=g.interference;g.interference=next
	if not save_case(path):g.interference=prior;return false
	return true

# CHAPTER II: Dead Air. Explicit native transitions; the existing optional
# investigation and Merrin's Last Call do not gate this separate follow-up.
func chapter2_offer(id:String)->Dictionary:
	if g.battle!=null or direct_exposure_active() or not DeadAirChapter.available(self,id) or not nearby(id):return {}
	if id=="chapter2-meridian-case":return meridian_case_offer(id)
	if id.begins_with(DeadAirChapter.Domain.PREFIX):return DeadAirChapter.Domain.offer(g,id)
	if id.begins_with(Relay06.PREFIX):
		var offer=Relay06.offer(g,id)
		if id=="chapter2-relay-lena" and not offer.is_empty() and g.deadAirChapter.relay.phase=="accepted":
			offer.message+=" The red survey cabin beside the houses doubles as our flood refuge. Everyone knows to go to the red door if the road closes. Meridian's county office has a replacement-warning demonstration planned; the gauge stays separate."
		if not offer.is_empty() and g.observations.has(MeridianEvidence.COUNTY_TRIAL):
			if id=="chapter2-relay-lena" and offer.has("message"):
				offer.message+=" The survey cabin remains unsafe. The neighbor’s porch is open for anyone waiting on the gauge." if SwitchbackRefuge.opened(g) else " The survey cabin remains unsafe; we can still meet at the lower crossing. A neighbor has offered a porch, but the blankets need to be brought over."
			if id=="chapter2-relay-rain_gauge":offer.message=offer.message+" Meridian’s shared-clock demonstration is off. The gauge is still the village’s independent reference."
		return offer
	var c=g.deadAirChapter;var speaker="FIELD RECORD";var role="";var body="";var options:Array=[]
	var content=DeadAirChapter.content()
	match id:
		"chapter2-assignment":
			speaker="MERCER";role="officer";body="Lena has recorded a warning for tomorrow. The source is an abandoned municipal relay beyond Listening Gorge."
			options=[["ACCEPT NEW ASSIGNMENT","accept"]] if c.phase=="idle" else [["DEPART FOR BROADCAST RIDGE","depart"]]
			if c.phase=="closed":
				body="Lena called again. The switchback community is worried we have silenced their only warning before the gorge floods." if c.relay.phase=="idle" else "The original testimony remains preserved. You can return to the ridge."
				if c.relay.phase=="idle":options.insert(0,["INVESTIGATE THE VILLAGE WARNING","relay_accept"])
		"chapter2-lena":
			speaker="LENA ORTIZ";role="lena"
			body="You came. I've kept the original copy alone. The voice says tomorrow's date. There is no work scheduled."
			if not c.consent:options=[["ASK ABOUT THE RECORDING","consent"]]
			else:body="I’ll meet you by the junction when you’ve checked all three. The paper schedule is in the kit, and the portable recording is separate from the receiver. Please don’t plug either of them in."
			if g.observations.has(AlderLife.COMPARED):body+=" Nell taught me something useful with those parcel records: the time a person arrives and the time a machine prints are not the same thing."
		"chapter2-programme","chapter2-maintenance","chapter2-copy":
			if not c.consent:return {"kind":"chapter2Case","id":id,"speaker":speaker,"role":role,"message":"Ask Lena for the context before touching the receiver or original recordings.","options":[]}
			var key=id.trim_prefix("chapter2-")
			var row=content.evidence[0 if key=="programme" else 1 if key=="maintenance" else 2]
			body=str(row.claim)
			if c.records.has(key):body+="

Original evidence preserved."
			else:options=[["RECORD OBSERVATION","record"]]
		"chapter2-compare":
			speaker="LENA ORTIZ";role="lena";body="What have we actually learned from the three records?"
			if c.phase=="collecting" and c.consent and c.records.size()==3:
				for o in content.comparison.options:options.append([o.label,o.id])
			elif not c.consent or c.records.size()!=3:body="We still need the paper schedule, receiver and the independent copy."
			elif c.phase=="verified":body="The warning may be conditional. The county has agreed to keep the old relay shut; check the independent battery near the mast before going inside."
			elif c.phase=="manifested":body="I heard it stop halfway through the sentence. That wasn’t on either recording. I’ll keep the original safe while you work with the reference tone."
			elif c.phase=="resolved":body="There’s no callout on the schedule now. I’m going to the custody desk to check what can be kept without exposing the worker."
			elif c.phase=="closed":
				body="I haven’t changed the original. "+("The anonymized copy is separate from it." if c.custody=="anonymized" else "The protected witness copy is safe.")+" The village still needs a warning system. Tell Mercer that silence isn’t the same as safety."
				if c.relay.phase=="closed":
					body="The village has its own independent warnings again. I’ll compare their records with the county’s, but nobody will have to take our word for it."
					if regional_observed("AWE-081",["broadcast_ridge"]) and regional_observed("AWE-081",["relay_woods"]):body="That same Echolet phrase was heard here and in the grove, but you recorded two different replies. I’ll file them alongside the separate village warnings. Nobody should have to make a predicted action come true just to prove the recording exists."
		"chapter2-marker":
			body="Independent battery and receiver. The station's main switch supplies neither. Confirm this reference before energizing any instrument." if not c.marker else "The reference remains on its own battery. The old station is not supplying it; the station path is open."
			if not c.marker and c.phase=="verified":options=[["VERIFY INDEPENDENT POWER","marker"]]
		"chapter2-isolate":
			body="The old relay cutout is disconnected. No one needs to recreate its predicted failure."
			if c.phase=="verified" and c.marker and not c.isolated:options=[["ISOLATE RELAY POWER","isolate"]]
		"chapter2-check":
			body="The isolated monitor can receive a new observation without energizing the old relay." if not c.independent else "The independent trace is filed. The relay remains isolated; the original recordings are unchanged."
			if c.phase=="verified" and c.isolated and not c.independent:options=[["COMPARE LIVE RECEIVER","check"]]
		"chapter2-receiver":
			body="Both recordings remain preserved. The receiver is physically independent of the old relay."
		"chapter2-tone":
			body="The reference tone is stable. The repeated voice arrives at changing intervals, but Refrain's ribbon follows the tone."
			if c.phase=="manifested" and not c.tone:options=[["VERIFY RESPONSE WITHOUT TOUCHING","tone"]]
		"chapter2-refrain":
			body="Refrain waits at the dead relay, repeating the last syllable before the first echo ends. It isn’t attacking the worker or the recruit."
			if c.phase=="manifested" and c.tone:options=[["OFFER STABLE REFERENCE","reconcile"],["SUPERVISED PARTNER ENCOUNTER","battle"]]
		"chapter2-custody":
			speaker="LENA ORTIZ";role="lena";body="I want people to have a copy the Directorate can't rewrite. But the person on that recording deserves a say in what happens to their voice. We can preserve the signal without identifying them."
			if c.phase=="resolved":
				for o in content.custody:options.append([o.label,o.id])
			elif c.phase=="closed":body="The original is protected. The independent copy remains intact."
		"chapter2-rest":
			body="A supervised field recovery kit. Restore your partners before the next encounter."
			options=[["RECOVER PARTY","rest"]]
		"chapter2-return":
			body="Return to Operations without abandoning the chapter or its observations."
			options=[["RETURN TO DIRECTORATE","return"]]
	return {"kind":"chapter2Case","id":id,"speaker":speaker,"role":role,"message":body,"options":options}

func chapter2_action(id:String,action:String,path=SAVE_PATH)->Dictionary:
	var offer=chapter2_offer(id)
	if offer.is_empty() or not offer.get("options",[]).any(func(o):return o[1]==action):return {"ok":false,"message":"That action is not supported by the observed evidence."}
	if id=="chapter2-meridian-case":return meridian_case_action(id,action,path)
	if id.begins_with(DeadAirChapter.Domain.PREFIX):return memetic_domain_action(id,action,path)
	var before=g.duplicate(true);var previous_message=last_message;var c=g.deadAirChapter;var text="";var pages:Array=[]
	var content=DeadAirChapter.content()
	if action.begins_with("relay_"):
		var relay=relay06_action(id,action,path)
		return relay
	match action:
		"accept":
			c.phase="accepted";pages=content.opening.duplicate(true)
		"depart":
			if c.phase=="accepted":c.phase="collecting"
			visit("broadcast_ridge");g.x=3;g.y=17;g.dir="right"
			if before.deadAirChapter.phase=="accepted":pages=dead_air_arrival()
			else:text="Returned to Broadcast Ridge. Original evidence preserved."
		"consent":
			c.consent=true
			pages=(content.lena_intro_sealed if g.observations.has("deadair-sealed") else content.lena_intro_grounded if g.observations.has("deadair-grounded") else content.lena_intro_new).duplicate(true)
			if g.observations.has(AlderLife.COMPARED):
				pages.append(ordinary_page("LENA ORTIZ","lena","Remember the carrier at Alder Basin? He could come back and tell us where he really went. I've asked the county not to send anyone up the ridge just to satisfy a date on the receiver. If we heard a forecast, we don't have to help it come true.",{"expression":"concern"}))
		"record":
			c.records.append(id.trim_prefix("chapter2-"));text="Independent original recorded."
		"prediction","fault":
			var row=content.comparison.options.filter(func(o):return o.id==action)[0]
			return {"ok":false,"message":str(row.feedback)}
		"conditional":
			c.phase="verified";pages=content.test.duplicate(true)
			# The original county evidence has been independently compared. A
			# nonfunctional cable reel undergoes a visible cross-domain change
			# while the station still has no power. Existing phase and one earned
			# observation are the only durable facts.
			if not g.observations.has(MeridianEvidence.RIDGE_MATERIAL):g.observations.append(MeridianEvidence.RIDGE_MATERIAL)
			pages=[
				ordinary_page("RHEA","rhea","Lena! Look at that reel. The cable isn't even connected. Something is replacing the wood with the same black stuff we saw at the Directorate.",{"expression":"concern","vitalityBeat":"realization"}),
				ordinary_page("VALE / COMMS","vale","The spool is half wood, half that mineral from Operations! And the receiver's cold. No power, no connection. Something can make two places share material without a wire between them.",{"expression":"concern","vitalityBeat":"realization","leitmotif_cue":"rv_hypothesis"}),
				ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","The county has asked Meridian for a replacement warning. We can tie our monitored reference to the old receiver and issue a provisional evacuation alert on one consistent time. I can't tell residents to wait until we agree about the cause.",{"illustration":"meridian-rao","vitalityBeat":"conviction","music_cue":"vestigia_meridian"}),
				ordinary_page("RHEA","rhea","That clock could send someone into the very event it's warning them about. No shared time source. We'll give the county a warning it can use without following the recording's instructions.",{"vitalityBeat":"resolve"}),
				ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","Then bring dispatch a reading they can check without your laboratory. My recorder is on the ridge. I will keep surveying independently.",{"vitalityBeat":"disagreement"}),
				{"speaker":"FIELD RECORD","role":"","record_id":MeridianEvidence.RIDGE_MATERIAL,"text":MeridianEvidence.RECORDS[MeridianEvidence.RIDGE_MATERIAL].text}]+pages
			consequentia_insert(pages,6,"CQ-15",{"action":action,"c":c})
			if g.observations.has(MeridianEvidence.COMP):
				pages.append(ordinary_page("LENA ORTIZ","lena","Two clocks, same number, different events. I won't put eleven-seventeen on a notice like it's a deadline. If the receiver answers before we speak, find out what changes the answer.",{"expression":"concern"}))
		"marker":
			c.marker=true;text="Independent receiver reference verified. The door to the old broadcast station is now admitted."
		"isolate":
			c.isolated=true;text="Relay power is isolated. The independent receiver remains active on a separate battery."
		"check":
			c.independent=true;c.phase="manifested";pages=content.manifestation.duplicate(true)
			pages[0].music_cue="rv_frequency"
		"tone":
			c.tone=true;text="Refrain turns toward the stable reference. No hostile response."
		"reconcile":
			c.phase="resolved";c.disposition="reconciled";learn(DeadAirChapter.SPECIES,1)
			text="The intervals synchronize. The old relay stays isolated. The original recording remains legible."
			pages=[ordinary_page("LENA ORTIZ","lena","It finally left a gap between those words. Like it was waiting for someone to finish speaking.",{"music_cue":"rv_reconciliation"}),ordinary_page("RHEA","rhea","The receiver's quiet. The record is intact. Let's leave the station alone.") ]
		"battle":
			if not begin_battle(DeadAirChapter.SPECIES,"wild","Broadcast Station / Retained Conversation",false,14):return {"ok":false,"message":"Recover your partners before stabilizing the manifestation."}
			g.battle.dead_air_chapter=true
		"sealed","anonymized":
			if g.credits>99999975:return {"ok":false,"message":"The report cannot be filed right now."}
			c.phase="closed";c.custody=action;c.contact=true;c.rewarded=true;g.credits+=25
			pages=content.payoff.duplicate(true)
			var decision=content.custody.filter(func(o):return o.id==action)[0]
			pages.insert(0,ordinary_page("LENA ORTIZ","lena",str(decision.response),{"expression":"relieved"}))
			# The dispute is a mandatory chapter consequence; reading the physical
			# field kit remains entirely optional and does not grant or invent access.
			if action in ["sealed","anonymized"]:
				if action=="sealed":
					pages.append(ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","The date matches your return entry. If we can prevent tomorrow's call, we might be able to alter the conditions trapping someone else. Keep Lena's voice sealed. I still want permission to compare the clocks independently.",{"vitalityBeat":"disagreement","music_cue":"vestigia_meridian"}))
					pages.append(ordinary_page("LENA ORTIZ","lena","You can listen to the receiver you brought. This recording stays with me, just as we agreed."))
				else:
					pages.append(ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","An anonymized signal gives me something I can compare without identifying the speaker. If tomorrow's repair is conditional, a missing person's return may be too. I'll ask for the timing after Lena approves the copy.",{"vitalityBeat":"conviction","music_cue":"vestigia_meridian"}))
					pages.append(ordinary_page("LENA ORTIZ","lena","After I've checked the waveform. And it stays a measurement, not a public schedule. I don't want anyone volunteering to be the voice on that tape."))
			consequentia_insert(pages,pages.size(),"CQ-09",{"action":action,"c":c})
			pages.append(ordinary_page("FIELD RECORD","","DEAD AIR / FILED. Witness identity protected; original evidence retained. +25 CR."))
		"return":
			visit("operations");g.x=11;g.y=7;g.dir="up";text="Returned to the Directorate. The broadcast record remains unchanged."
		"rest":recover();text="Partners recovered. Existing evidence is unchanged."
	if not save_case(path):g=before;last_message=previous_message;return {"ok":false,"message":"The change was not saved. Your previous case is intact."}
	if action=="battle":return {"ok":true,"kind":"battle"}
	if not pages.is_empty():return {"ok":true,"kind":"dialogue","pages":pages,"message":str(pages[-1].text)}
	note(text);return {"ok":true,"kind":"chapter2Result","id":id,"message":text}


func memetic_domain_action(id:String,action:String,path:String)->Dictionary:
	var row=DeadAirChapter.Domain.spec_for_point(id)
	if row.is_empty() or not DeadAirChapter.Domain.available(g,id) or not nearby(id):return {"ok":false,"message":"The local relation is not within reach."}
	var index=row.points.find(id);var before=g.duplicate(true)
	if action=="memetic_wrong":return {"ok":false,"message":row.feedback}
	if action=="memetic_repeat_prediction":return {"ok":false,"message":"The receiver repeats the forecast. That is not independent evidence. Try saying what you actually see."}
	if action=="memetic_read" and index<2 and not g.observations.has(row.receipts[index]):
		g.observations.append(row.receipts[index])
		if not save_case(path):g=before;return {"ok":false,"message":"The previous observation was preserved."}
		return {"ok":true,"kind":"chapter2Result","id":id,"message":"Reading saved. "+row.readings[index]}
	var trial=DeadAirChapter.Domain.trial_receipt(row,index,action)
	if not trial.is_empty():
		if not DeadAirChapter.Domain.ready(g,row) or g.observations.has(trial) or DeadAirChapter.Domain.completed(g,row):return {"ok":false,"message":"The independent trial is not available."}
		if row.id=="studio" and index==1 and not g.observations.has("memetic_trial_studio_spoken"):return {"ok":false,"message":"Speak a different phrase at the microphone first."}
		g.observations.append(trial)
		if not save_case(path):g=before;return {"ok":false,"message":"The previous trial was preserved."}
		return {"ok":true,"kind":"chapter2Result","id":id,"message":DeadAirChapter.Domain.trial_message(row,index,action)}
	if action!="memetic_commit" or index!=2 or not DeadAirChapter.Domain.ready(g,row) or not DeadAirChapter.Domain.trial_complete(g,row) or g.observations.has(row.receipts[2]):
		return {"ok":false,"message":"Both original observations must be recorded."}
	g.observations.append(row.receipts[2])
	if not save_case(path):g=before;return {"ok":false,"message":"The relation was not committed; previous state preserved."}
	var pages=[ordinary_page("FIELD WITNESS","",row.settled),ordinary_page(row.speaker,row.role,row.dialogue,{"expression":"excited" if row.role=="vale" else "concern","vitalityBeat":"curiosity" if row.role=="vale" else "concern"})]
	return {"ok":true,"kind":"dialogue","pages":pages,"message":row.settled}

func switchback_refuge_action(id:String,path=SAVE_PATH)->Dictionary:
	if g.battle!=null or direct_exposure_active() or not SwitchbackRefuge.available(g,id) or not nearby(id):return {}
	if id==SwitchbackRefuge.PORCH_POINT and SwitchbackRefuge.opened(g):
		return {"kind":"dialogue","pages":[ordinary_page("FIELD OBSERVATION","","The orange pennant is up. Dry blankets are stacked beside the lit lantern. The survey cabin across the road is still closed.")],"message":"The independent waiting porch remains open."}
	if id==SwitchbackRefuge.PORCH_POINT and not SwitchbackRefuge.carrying(g):
		return {"kind":"dialogue","pages":[ordinary_page("LENA / COMMS","lena","The people in that house said we can use their porch while the cabin is closed. They offered a key to the gate, not the house. Could you bring the dry blankets beside me over here?")],"message":"Pick up the dry blankets near Lena."}
	var before=g.duplicate(true);var old_message=last_message;var pages=[]
	if id==SwitchbackRefuge.KIT_POINT:
		g.observations.append(SwitchbackRefuge.SUPPLIES)
		pages=[ordinary_page("LENA ORTIZ","lena","Those are dry, thank goodness. The neighbor offered their porch as a waiting point. Take these to the front steps; they've put a lantern on the crate. We don't need anyone's photograph or name on a form.",{"expression":"relieved"}),ordinary_page("RHEA / COMMS","rhea","I'll stay with the gauge. The house to the northwest, with the wide front porch. Let's make one thing better while we're here.",{"expression":"focused"})]
	else:
		g.observations.append(SwitchbackRefuge.OPENED)
		pages=[ordinary_page("LENA ORTIZ","lena","I can see the pennant. That's where the people waiting for a warning can sit now. The owners offered it, but we'll take the supplies away when they ask us to."),ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","Meridian supplied the blankets. No receivers, no measurements. I know what a few blankets are worth next to a ruined building. I authorized that trial; the county's getting our original logs.",{"expression":"concern","vitalityBeat":"discomfort"}),ordinary_page("RHEA / COMMS","rhea","Good. The porch is theirs, Anika. Let's leave them something useful without turning it into another experiment.",{"expression":"focused","vitalityBeat":"resolve"}),ordinary_page("FIELD NOTICE","","Temporary waiting porch. The independent gauge and its local warning remain in service. The survey cabin remains closed.",{"record_id":SwitchbackRefuge.OPENED})]
	if not save_case(path):g=before;last_message=old_message;return {"kind":"dialogue","pages":[ordinary_page("FIELD NOTICE","","The transfer could not be saved. The supplies are still where you left them.")],"message":"Previous record preserved."}
	return {"kind":"dialogue","pages":pages,"message":"Dry blankets delivered to the neighbor's porch." if id==SwitchbackRefuge.PORCH_POINT else "Carry the dry blankets to the northwest porch."}

func relay06_action(id:String,action:String,path:String)->Dictionary:
	var before=g.duplicate(true);var old_message=last_message;var r=g.deadAirChapter.relay
	var text="";var pages=[];var manifestation=""
	match action:
		"relay_accept":
			r.phase="accepted";pages=relay_opening()
		"relay_consent":
			r.consent=true;r.phase="collecting"
			# This separate local incident is only witnessed when the recruit
			# earns actual consent here. Historic completed cases are valid
			# without inventing a new witnessed event.
			if not g.observations.has(MeridianEvidence.COUNTY_TRIAL):g.observations.append(MeridianEvidence.COUNTY_TRIAL)
			pages=[
				ordinary_page("LENA ORTIZ","lena","Meridian's county pilot. They told us two receivers would share a clock, nothing more. My neighbor was standing outside the survey cabin when they synchronized them.",{"expression":"concern"}),
				ordinary_page("RHEA","rhea","Lena. Look at the door. Is anyone inside that building?",{"expression":"concern","vitalityBeat":"preparation"}),
				ordinary_page("LENA ORTIZ","lena","No. The operator was outside. Thank God. But that's where everybody waits when the road floods. The village has lost its shelter.",{"expression":"concern"}),
				ordinary_page("VALE / COMMS","vale","That housing in the wall is bronze—the same seams as the station receiver! Two clocks, one wall, no cable. Did the timing change where the building belongs? No. No more measurements at that door. Lena, stand clear.",{"expression":"concern","vitalityBeat":"realization","leitmotif_cue":"rv_hypothesis"}),
				ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","I authorized a shared clock, not a threshold opening. Both receivers are disconnected. Lena, are the road and the gauge accessible?",{"expression":"focused","vitalityBeat":"conviction","illustration":"meridian-rao","music_cue":"vestigia_meridian"}),
				ordinary_page("LENA ORTIZ","lena","Yes. The gauge works on its own. But people can't shelter inside a gauge, Anika."),
				ordinary_page("RHEA","rhea","You wanted one time everyone could trust. Now the village has lost a room. Don't ask them for another demonstration.",{"vitalityBeat":"resolve"}),
				ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","This trial is over. I'll retain the two original logs. If timing can displace a building, it may explain why people cannot return. I won't abandon independent research, but nobody is running this linked setup here again.",{"vitalityBeat":"disagreement"}),
				ordinary_page("MERCER / COMMS","officer","Good. Send me your signed authorization and both logs. No linked trials in this village. Lena, show the recruit how the local warning works without Meridian's clock.",{"vitalityBeat":"command","leitmotif_cue":"leitmotif_mercer"}),
				ordinary_page("LENA ORTIZ","lena","They told me not to photograph their houses. Measure the water, not who lives there."),
				ordinary_page("RHEA","rhea","No household photos. Show us the high-water mark."),
				{"speaker":"FIELD RECORD","role":"","record_id":MeridianEvidence.COUNTY_TRIAL,"text":MeridianEvidence.RECORDS[MeridianEvidence.COUNTY_TRIAL].text}]
			if g.observations.has(AlderLife.COMPARED):
				pages.insert(3,ordinary_page("LENA ORTIZ","lena","Nell's ledger recorded where the carrier actually arrived. I'll do the same for the village. If somebody says the water isn't where the instrument puts it, I want that written down.",{"expression":"focused"}))
			if g.observations.has(MeridianEvidence.PAUSE):
				pages.insert(5 if not g.observations.has(AlderLife.COMPARED) else 6,ordinary_page("ANIKA RAO / MERIDIAN COMMS","rao","AB-04 remains paused. This pilot used two separate county receivers. I did not restart the Alder recorder."))
			consequentia_insert(pages,pages.size()-1,"CQ-10",{"action":action})

		"relay_record":
			r.records.append(id.trim_prefix(Relay06.PREFIX));text="Independent observation recorded."
		"relay_inevitable":return {"ok":false,"message":"The historical marks show that people changed their behavior after the warning. It is not a command."}
		"relay_fault":return {"ok":false,"message":"The gauge only records the present. The separate historical warnings still agree."}
		"relay_conditional":
			r.phase="verified";pages=[ordinary_page("LENA ORTIZ","lena","The voice told my neighbor to move his goats. He moved them. The water never got to the pen. That doesn't mean the warning was wrong."),ordinary_page("VALE / COMMS","vale","Conditional! The response changed what could happen. That's why the old records can disagree. Good. Follow the stone marker instead of the receiver.",{"leitmotif_cue":"rv_hypothesis","vitalityBeat":"realization"})]
			if g.observations.has(MeridianEvidence.COUNTY_TRIAL):
				pages.append_array([
					ordinary_page("LENA ORTIZ","lena","The cabin still hasn't returned. I don't know exactly what caused it, but I know nobody can wait there tonight. We'll keep the gauge and the stone independent."),
					ordinary_page("VALE / COMMS","vale","Yes! If the readings disagree, that's information, not a defect to correct. Keep them separate. The stone is your reference now; follow that, not the old receiver.",{"vitalityBeat":"resolve","leitmotif_cue":"rv_hypothesis"})])

		"relay_battle":
			if not begin_battle(Morrow.ID,"morrowcall","Relay 06 / Resonant Interior",false,17):return {"ok":false,"message":"Recover your partners before entering."}
		"relay_rest":recover();text="Partners recovered."
		"relay_preserve":
			r.route="preserve";text="The receiver meter settles. A monitored upper warning is ready; the lower crossing remains available. No household voice was recorded."
		"relay_quiet":
			r.route="quiet";text="The cabinet falls quiet and stone folds across the upper passage. A separate lower-crossing advisory stands ready."
		"relay_finish":
			if r.delivered:return {"ok":false,"message":"Already filed."}
			r.delivered=true;r.phase="closed"
			var warning="Lena has the monitored upper warning. The lower crossing is still open. Nobody's testimony leaves this file." if r.route=="preserve" else "Lena has the lower-crossing advisory. No one is being sent through the disconnected relay. Nobody's testimony leaves this file."
			var witness="The bell worked. No voices, just one measured warning. I'll make sure someone's here to check the gauge." if r.route=="preserve" else "I've told the households to use the lower crossing. It feels strange, hearing the gorge quiet. But quiet isn't the same thing as being left alone."
			var relation="The same kind of mistaken destination as Maren's credential" if g.ordinaryHours.phase=="closed" else "It’s another address where two independent sources disagree, just like the old parcel at Alder Basin"
			pages=[ordinary_page("MERCER / COMMS","officer",warning),ordinary_page("LENA / COMMS","lena",witness),ordinary_page("VALE / COMMS","vale","Oh! That recorder has our Interstice address! "+relation+", except this time it's announcing an event tomorrow. Oh. Mercer, those cells are occupied. We need to check the actual specimens before we even think about that receiver. It's a warning, not a route.",{"leitmotif_cue":"rv_hypothesis","vitalityBeat":"realization","expression":"concern"}),ordinary_page("RHEA","rhea","We're taking the warning back. Not following it into the Interstice. I remember how long June stood waiting for an announcement. Nobody else does that on our watch.")]
			if g.observations.has(MeridianEvidence.COUNTY_TRIAL):
				pages.insert(2,ordinary_page("LENA / COMMS","lena","The gauge is still ours. The neighbor’s porch is open, so people have a place to wait while the cabin is unsafe. Thank you for bringing the blankets. Meridian has not fixed the door." if SwitchbackRefuge.opened(g) else "The gauge is still ours. The neighbor has offered their porch, but we still need to take blankets there. Meridian’s pilot hasn’t fixed the door.",{"expression":"concern"}))
			consequentia_insert(pages,3 if g.observations.has(MeridianEvidence.COUNTY_TRIAL) else 2,"CQ-11",{"action":action})
		"relay_return":
			visit("operations");g.x=11;g.y=7;g.dir="up";text="Returned safely. Warning and original testimony preserved."
			var event=Interference.by_id("INT-13")
			if not event.is_empty() and Interference.gate(g,event) and g.interference.pending.is_empty() and not g.interference.committed.has(event.id):
				var committed=Interference.commit(g.interference,event)
				if not committed.is_empty():g.interference=committed;manifestation=event.id
		_:return {"ok":false,"message":"Unsupported response."}
	if not save_case(path):g=before;last_message=old_message;return {"ok":false,"message":"The previous record is intact."}
	if action=="relay_battle":return {"ok":true,"kind":"battle"}
	if not pages.is_empty():return {"ok":true,"kind":"dialogue","pages":pages,"message":str(pages[-1].text)}
	note(text);return {"ok":true,"kind":"chapter2Result","id":id,"message":text,"manifestation":manifestation}


func next_chapter_available(which:String)->bool:
	if g.battle!=null or direct_exposure_active() or not EpisodeConclusion.ready(self):return false
	match which:
		"ordinary":return g.map=="operations" and g.ordinaryHours.phase=="idle"
		"alder":return g.map in ["reception","operations"] and g.ordinaryHours.phase=="closed" and g.alderBasin.phase=="idle"
		"dead_air":return g.map in ["alder_town","operations"] and g.alderBasin.phase=="closed" and g.deadAirChapter.phase=="idle"
		"relay":return g.map in ["broadcast_station","operations"] and g.deadAirChapter.phase=="closed" and g.deadAirChapter.relay.phase=="idle"
	return false
func ordinary_opening()->Array:
	var pages=[
		ordinary_page("JUNE","june","Can we have breakfast? I keep looking at the clock to see whether I'm late for something. I don't even know what. I just want to eat without being examined.",{"music_cue":"leitmotif_june","expression":"concern","manifestationBeat":"exhausted"}),
		ordinary_page("RHEA","rhea","Breakfast. You pick where. If anybody comes looking for a statement, I'll send them to Mercer.",{"expression":"relieved"}),
		ordinary_page("MERCER","officer","Personnel just called. Maren signed in, the reader accepted her badge, and there was a wall where her office door belonged. She's at Reception. The office is off limits. No more expeditions until we know the building is safe.",{"manifestationBeat":"command"}),
		ordinary_page("VALE","vale","Wait, the BADGE worked? That's extraordinary! The reader still recognizes her relation to a room that isn't accessible. A credential, a reader, an address—three variables and a testable hypothesis, for once!",{"music_cue":"rv_hypothesis","expression":"focused","vitalityBeat":"delight"}),
		ordinary_page("VALE","vale","Sorry. Maren first. Is she all right? Get her signed transfer, the floor plan and access log. Don't put anyone through that wall.",{"expression":"concern","vitalityBeat":"concern"}),
		ordinary_page("JUNE","june","Tell her it isn't her fault. I would have liked somebody to say that to me.",{"expression":"relieved"})
	]
	if g.observations.has(CRISIS_COMPARISON_ID):
		pages.insert(3,ordinary_page("VALE","vale","Like the three banks: one circuit, three physical outcomes. We need the originals before anyone adjusts that reader.",{"vitalityBeat":"speculation","expression":"focused"}))
	return pages
# Both accepted-assignment travel and direct chapter continuation use the same
# first-arrival performances. Returning later does not replay an introduction.
func alder_opening()->Array:
	return [
		ordinary_page("RHEA","rhea","June sent a message. She's eating breakfast, apparently the toast is awful. Best thing I've heard all week.",{"expression":"relieved","leitmotif_cue":"leitmotif_june"}),
		ordinary_page("RHEA","rhea","Orchard Lane, east of the square. A carrier tried to take a delivery to a house that was demolished years ago. He swears he followed the right address.",{"expression":"concern"}),
		ordinary_page("THEO BELL","theo","Theo Bell, county surveyor. Two maps, one address, two parcels. The crew's parked until we settle which route to use. Elsie Hudson is the one having to answer for all of it."),
		ordinary_page("VALE / COMMS","vale","One address in two measurable places! Not just a fault in a badge reader, then. Theo, please keep both original maps exactly as they are. No moved markers yet.",{"leitmotif_cue":"rv_hypothesis","expression":"focused","vitalityBeat":"speculation"}),
		ordinary_page("RHEA","rhea","Let's see Theo's dispatch maps. Nell at the post office and Jonah at the shop may know where the carrier actually went. Then we'll ask Elsie herself.")
	]
func dead_air_arrival()->Array:
	return [
		ordinary_page("RHEA","rhea","We got Elsie's post to the right door. Now there's a repair call for a job nobody's been asked to do. Let's keep it that way until we've heard Lena's recording.",{"expression":"concern","manifestationBeat":"worried"}),
		ordinary_page("VALE / COMMS","vale","Your return slip and this receiver are both dated ahead of us. Oh, that's a comparison we can actually make! The critical question is whether a change today can alter what the voice says. No experimental callouts.",{"leitmotif_cue":"rv_hypothesis","expression":"focused","vitalityBeat":"speculation"}),
		ordinary_page("LENA ORTIZ","lena","Good, you're here. Keep the equipment off for now. I'll play you my original.")
	]
func relay_opening()->Array:
	return [
		ordinary_page("LENA ORTIZ","lena","Someone down the hill called when the receiver went quiet. They used that warning to get out of the water last time. Silence isn't much use if your house is in the floodplain."),
		ordinary_page("RHEA","rhea","We stopped the signal and didn't ask who relied on it. That's on us. Let's find out what people actually need.",{"expression":"concern","vitalityBeat":"resolve"}),
		ordinary_page("MERCER / COMMS","officer","A safe alternative first. If proving a new warning works requires putting somebody on that ridge, we haven't improved a damn thing.",{"leitmotif_cue":"leitmotif_mercer","pose":"safety"})
	]
func start_next_chapter(which:String,path=SAVE_PATH)->Dictionary:
	if not next_chapter_available(which):return {"ok":false,"message":"This chapter is already underway or not yet available."}
	var before=g.duplicate(true);var pages=[]
	match which:
		"ordinary":g.ordinaryHours.phase="collecting";pages=ordinary_opening()
		"alder":
			g.alderBasin.phase="investigating";visit("alder_square");g.x=3;g.y=11;g.dir="right"
			pages=alder_opening()
		"dead_air":
			g.deadAirChapter.phase="collecting";visit("broadcast_ridge");g.x=3;g.y=17;g.dir="right"
			pages=DeadAirChapter.content().opening.duplicate(true);pages.append_array(dead_air_arrival())
		"relay":
			g.deadAirChapter.relay.phase="accepted";visit("broadcast_ridge");g.x=3;g.y=17;g.dir="right"
			pages=relay_opening()
	if not save_case(path):g=before;return {"ok":false,"message":"Record not saved; previous progress preserved."}
	return {"ok":true,"kind":"dialogue","pages":pages,"message":str(pages[-1].text)}


## PROJECT CONSEQUENTIA — exact authored additive scene page variants.
## Read-only projection, no receipt creation or persistence. Native callers own gates and transactions.
func consequentia_pages(scene_id:String,context:Dictionary={})->Array:
	var state=self;var c=context.get("c",{});var r=g.deadAirChapter.relay;var event=context.get("event",{});var action_id=str(context.get("action_id",""));var action=str(context.get("action",""))
	var pages:Array=[]
	match scene_id:
		"CQ-01":
			# A Minute Without the Clock
			if not (causal_return() and g.returnSpine.dark_exit and flag("darkFiled") and flag("darkReunited")):return []
			pages.append_array([
				{"speaker":"JUNE","role":"june","text":"Could you turn that clock around? Just for a minute.","expression":"concern","pose":"talk","leitmotif_cue":"leitmotif_june","consequentia_scene":"CQ-01","sceneAction":"return_june_hold"},
				{"speaker":"RHEA","role":"rhea","text":"Yeah. Here. Look at me instead.","expression":"focused","pose":"talk","consequentia_scene":"CQ-01"},
				{"speaker":"JUNE","role":"june","text":"Your hair looks different.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-01"},
				{"speaker":"RHEA","role":"rhea","text":"That's what you noticed?","expression":"relieved","pose":"talk","consequentia_scene":"CQ-01"},
				{"speaker":"JUNE","role":"june","text":"It looks like you. Not like an image of you. Everything at the station was exactly the same.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-01"},
				{"speaker":"RHEA","role":"rhea","text":"We can sit here until you're bored of looking at me.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-01","sceneAction":"return_june_relief"},
			])
		"CQ-02":
			# The Name on the Carbon Copy
			if not (state.causal_return() and EpisodeConclusion.ready(state) and state.g.map=="operations"):return []
			if state.g.observations.has("story-punchclock") and state.g.observations.has("story-quality-misdirected-mail"):
				pages.append_array([
					{"speaker":"JUNE","role":"june","text":"My cards and my mail said tomorrow, too. Is it doing the same thing to you now?","expression":"concern","pose":"talk","consequentia_scene":"CQ-02"},
					{"speaker":"RHEA","role":"rhea","text":"Those were your records. This one's theirs. Neither of you is going anywhere because a clock says so.","expression":"focused","pose":"talk","consequentia_scene":"CQ-02"},
				])
			else:
				pages.append_array([
					{"speaker":"JUNE","role":"june","text":"Is that about another expedition? Please tell me somebody actually asked you to go.","expression":"concern","pose":"talk","consequentia_scene":"CQ-02"},
					{"speaker":"RHEA","role":"rhea","text":"Nobody has. We found a slip, not an assignment.","expression":"focused","pose":"talk","consequentia_scene":"CQ-02"},
				])
			pages.append_array([
				{"speaker":"ADRIAN MERCER","role":"officer","text":"Turn it over. The name can wait. I want to know who was standing at this printer when it ran.","expression":"focused","pose":"talk","consequentia_scene":"CQ-02","sceneAction":"officer_paperwork"},
				{"speaker":"JUNE","role":"june","text":"I can tell you who was standing here. Me. And if anyone asks later, that's still my answer.","expression":"concern","pose":"talk","consequentia_scene":"CQ-02"},
			])
		"CQ-03":
			# Count the People, Not the Chairs
			if not (event.id=="INT-10" and state.g.interference.committed.has("INT-10")):return []
			pages.append_array([
				{"speaker":"ADRIAN MERCER","role":"officer","text":"If you're on the floor, answer with your name. Not your station number.","expression":"focused","pose":"talk","consequentia_scene":"CQ-03"},
				{"speaker":"FIELD RECORD","role":"","text":"Several voices answer from the clear side of the aisle. All three damaged banks remain in incompatible states.","expression":"neutral","pose":"talk","consequentia_scene":"CQ-03"},
				{"speaker":"RHEA","role":"rhea","text":"June?","expression":"concern","pose":"talk","consequentia_scene":"CQ-03"},
				{"speaker":"JUNE","role":"june","text":"Here. And I'm not going to the platform. That's a noise, not a place I have to be.","expression":"focused","pose":"talk","consequentia_scene":"CQ-03"},
				{"speaker":"VALE","role":"vale","text":"I can see water inside the casing. The desk next to it is dry. Don't touch the rack. Mercer, tell me when the aisle is clear.","expression":"concern","pose":"talk","consequentia_scene":"CQ-03"},
			])
		"CQ-04":
			# The Shape Behind Two Buildings
			if not (event.id=="INT-10" and state.g.interference.committed.has("INT-10")):return []
			pages.append_array([
				{"speaker":"VALE","role":"vale","text":"Look at the desk in the foreground. It stays still in both recordings. Everything behind it moves in the same direction.","expression":"focused","pose":"talk","consequentia_scene":"CQ-04"},
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"Then we have a fixed point. If we can hold a fixed point long enough, we may be able to bring something back to it.","expression":"focused","pose":"talk","vitalityBeat":"conviction","illustration":"meridian-rao","consequentia_scene":"CQ-04"},
				{"speaker":"JUNE","role":"june","text":"Or move the thing that's already there out of the way.","expression":"concern","pose":"talk","consequentia_scene":"CQ-04"},
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"Yes. That is the other possibility.","expression":"concern","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-04"},
				{"speaker":"ADRIAN MERCER","role":"officer","text":"We start with the desks. They aren't occupied now. Until we know where the missing space went, nobody volunteers a person.","expression":"focused","pose":"talk","consequentia_scene":"CQ-04"},
			])
		"CQ-05":
			# The Bag Under the Desk
			if not (action_id=="test" and c.phase=="manifested" and c.control and c.consent and c.return_verified):return []
			pages.append_array([
				{"speaker":"MAREN ELLIS","role":"maren","text":"That's my bag. I left it open because I was coming straight back.","expression":"concern","pose":"talk","consequentia_scene":"CQ-05"},
				{"speaker":"VALE","role":"vale","text":"Maren—don't reach in. The corridor hasn't moved, but we cannot measure how far that desk is from you.","expression":"concern","pose":"talk","consequentia_scene":"CQ-05"},
				{"speaker":"MAREN ELLIS","role":"maren","text":"I know. I'm not going in. Can I just look at it for a second?","expression":"focused","pose":"talk","consequentia_scene":"CQ-05"},
				{"speaker":"ADRIAN MERCER","role":"officer","text":"Of course. From there.","expression":"focused","pose":"talk","consequentia_scene":"CQ-05"},
			])
		"CQ-06":
			# The Ward on the Map
			if not (action_id=="close" and c.phase=="closed" and c.reassigned and c.rewarded):return []
			if c.resolution=="separation":
				pages.append_array([
					{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"You took the badge away and the thing followed it. I don't need a person in a test if the relationship moves with an object.","expression":"focused","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-06"},
				])
			else:
				pages.append_array([
					{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"You stopped the manifestation. But the office was visible before the fight. What if there is a way to hold that opening without another encounter?","expression":"focused","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-06"},
				])
			pages.append_array([
				{"speaker":"VALE","role":"vale","text":"We can see a bag. We haven't established where it is. If I open that room on a map, I might put a wall where somebody is standing.","expression":"focused","pose":"talk","consequentia_scene":"CQ-06"},
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"There is a ward on a map in my office. We have families asking about it every day. I cannot tell them that leaving it alone is the safest choice when I don't even know where it is.","expression":"concern","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-06"},
				{"speaker":"ADRIAN MERCER","role":"officer","text":"I can explain what we did and what it didn’t establish. I can't give you Maren's permission to run a different test.","expression":"focused","pose":"talk","consequentia_scene":"CQ-06"},
				{"speaker":"MAREN ELLIS","role":"maren","text":"I agreed to my card. This morning. I didn't agree to become your example.","expression":"focused","pose":"talk","consequentia_scene":"CQ-06"},
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"You're right. I won't request her file. I will ask the county to authorize a survey of a site without a resident in it.","expression":"concern","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-06"},
				{"speaker":"VALE","role":"vale","text":"Then tell them what we didn't establish, too. Put that in the first paragraph.","expression":"concern","pose":"talk","consequentia_scene":"CQ-06"},
			])
		"CQ-07":
			# A Notice Nobody Asked For
			if not (action_id=="compare" and c.phase=="surveying" and g.observations.has(MeridianEvidence.ALDER_NOTICE)):return []
			if g.observations.has("vestigia-meridian-alder-pause"):
				pages.append_array([
					{"speaker":"ELSIE HUDSON","role":"elsie","text":"If the box is off, why am I still the one who has to go to the depot?","expression":"focused","pose":"talk","consequentia_scene":"CQ-07"},
					{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"Because dispatch acted on the reading we sent before the pause. I can retract that recommendation. I cannot pretend it wasn't acted on.","expression":"concern","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-07"},
				])
			else:
				pages.append_array([
					{"speaker":"ELSIE HUDSON","role":"elsie","text":"You can call it provisional. The paper doesn't say provisional when I go to collect my letters. It says they won't deliver.","expression":"focused","pose":"talk","consequentia_scene":"CQ-07"},
					{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"Then I should have put the limit on the reading before I submitted it. I'll contact dispatch.","expression":"concern","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-07"},
				])
			if g.observations.has(AlderLife.COMPARED):
				pages.append_array([
					{"speaker":"THEO BELL","role":"theo","text":"Nell and Jonah have separate records of where the carrier went. Send dispatch that comparison, without the household details. They need a route they can actually drive.","expression":"focused","pose":"talk","consequentia_scene":"CQ-07"},
				])
			else:
				pages.append_array([
					{"speaker":"THEO BELL","role":"theo","text":"Nobody here verified the former parcel was a usable delivery address. We will give dispatch a surveyed route after we finish.","expression":"focused","pose":"talk","consequentia_scene":"CQ-07"},
				])
			pages.append_array([
				{"speaker":"RHEA","role":"rhea","text":"She's not a badly placed dot on your map. She's the one who has to walk to the depot.","expression":"concern","pose":"talk","consequentia_scene":"CQ-07"},
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"I understand. I still need evidence that tells us why the old address keeps returning. I won't ask your resident to provide it by moving.","expression":"focused","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-07"},
				{"speaker":"ELSIE HUDSON","role":"elsie","text":"Good. I'll be here. At this house.","expression":"focused","pose":"talk","consequentia_scene":"CQ-07"},
			])
		"CQ-08":
			# The Correction Has Her Name
			if not (action_id=="return" and c.phase=="closed" and g.observations.has(MeridianEvidence.ALDER_WITHDRAWN)):return []
			if c.disposition=="relocated":
				pages.append_array([
					{"speaker":"THEO BELL","role":"theo","text":"The marker will stay out there. It chose the empty foundation. If it moves again, I'll call before anybody moves the stake.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-08"},
				])
			else:
				pages.append_array([
					{"speaker":"THEO BELL","role":"theo","text":"I'll check the orchard after the encounter. A quiet field doesn't mean the old boundary is fixed.","expression":"focused","pose":"talk","consequentia_scene":"CQ-08"},
				])
			pages.append_array([
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"The county confirmed the correction. I'm keeping the old reading in our file. It may explain what moved.","expression":"focused","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-08"},
				{"speaker":"ELSIE HUDSON","role":"elsie","text":"You can keep your reading. Next time you put my address on something, ask me where I live.","expression":"focused","pose":"talk","consequentia_scene":"CQ-08"},
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"I will.","expression":"concern","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-08"},
				{"speaker":"RHEA","role":"rhea","text":"Come on. Let's let her have the rest of her day.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-08"},
			])
		"CQ-09":
			# A Call is Not a Person
			if not (action in ["sealed","anonymized"] and c.phase=="closed" and c.custody==action):return []
			if c.custody=="sealed":
				pages.append_array([
					{"speaker":"LENA ORTIZ","role":"lena","text":"I know the difference between his voice and the things a machine says with it. That's why I want the tape put somewhere quiet.","expression":"concern","pose":"talk","consequentia_scene":"CQ-09"},
					{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"I can work with a clock reading that doesn't contain his voice. I won't say that's the same as having your record.","expression":"focused","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-09"},
				])
			elif c.custody=="anonymized":
				pages.append_array([
					{"speaker":"LENA ORTIZ","role":"lena","text":"I'll show you the timing marks. The sound itself stays with me until I've checked the copy. I don't want to hear that sentence on the county radio.","expression":"focused","pose":"talk","consequentia_scene":"CQ-09"},
					{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"Agreed. I'll request the markings, not the call.","expression":"focused","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-09"},
				])
			else:return []
			pages.append_array([
				{"speaker":"RHEA","role":"rhea","text":"June used to tell me the same stupid joke before every test. I'd have answered a machine if it told it the right way.","expression":"concern","pose":"talk","consequentia_scene":"CQ-09"},
				{"speaker":"LENA ORTIZ","role":"lena","text":"You would have. That doesn't make you foolish.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-09"},
				{"speaker":"RHEA","role":"rhea","text":"If someone needs a warning from here, we'd better give them one that doesn't sound like somebody they miss.","expression":"focused","pose":"talk","consequentia_scene":"CQ-09"},
			])
		"CQ-10":
			# The Shelter Nobody Can Use
			if not (action=="relay_consent" and r.phase=="collecting" and g.observations.has(MeridianEvidence.COUNTY_TRIAL)):return []
			pages.append_array([
				{"speaker":"LENA ORTIZ","role":"lena","text":"When the rain gets bad, people bring a chair out of that cabin for anyone who can't stand long. The chair is still inside. We haven't got a way to get it.","expression":"concern","pose":"talk","consequentia_scene":"CQ-10"},
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"I'll arrange replacement supplies. No receivers. No test. Who do I speak to?","expression":"concern","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-10"},
				{"speaker":"LENA ORTIZ","role":"lena","text":"Me, first. Then the people who'll be waiting here. Don't send a crew to the door.","expression":"focused","pose":"talk","consequentia_scene":"CQ-10"},
				{"speaker":"ADRIAN MERCER / COMMS","role":"officer","text":"Anika, have someone speak to Lena before they come. Clear the affected area. We can verify the gauge from this side.","expression":"focused","pose":"talk","consequentia_scene":"CQ-10"},
				{"speaker":"RHEA","role":"rhea","text":"That's what I'm afraid of. Every time we find a way to help, somebody turns it into a way to test the next thing.","expression":"concern","pose":"talk","consequentia_scene":"CQ-10"},
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"I will not run another linked trial here. I still believe a reliable warning is possible. I can hold both of those positions.","expression":"focused","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-10"},
				{"speaker":"LENA ORTIZ","role":"lena","text":"Then let's get people somewhere dry before we try to prove anything.","expression":"focused","pose":"talk","consequentia_scene":"CQ-10"},
			])
		"CQ-11":
			# The Bell and the Silence
			if not (action=="relay_finish" and r.delivered and r.phase=="closed"):return []
			if r.route=="preserve":
				pages.append_array([
					{"speaker":"LENA ORTIZ / COMMS","role":"lena","text":"Someone asked me whether the bell was him. I said no. It's just telling us to check the gauge. They understood.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-11"},
					{"speaker":"RHEA","role":"rhea","text":"Good. Nobody has to know the voice to know what the warning means.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-11"},
				])
			elif r.route=="quiet":
				pages.append_array([
					{"speaker":"LENA ORTIZ / COMMS","role":"lena","text":"Someone kept asking when the old receiver would come back. I told them where to meet instead. They stopped waiting for the call.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-11"},
					{"speaker":"RHEA","role":"rhea","text":"That's a real plan. Not a voice asking them to do something.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-11"},
				])
			else:return []
			if g.observations.has("switchback-refuge-opened"):
				pages.append_array([
					{"speaker":"LENA ORTIZ / COMMS","role":"lena","text":"The neighbors have a place on the porch for now. The blankets are there. The cabin isn't safe, so that's where we'll wait.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-11"},
				])
			elif g.observations.has(MeridianEvidence.COUNTY_TRIAL):
				pages.append_array([
					{"speaker":"LENA ORTIZ / COMMS","role":"lena","text":"We'll use the waiting point at the lower crossing. I still need something dry before the weather changes. The cabin stays closed.","expression":"concern","pose":"talk","consequentia_scene":"CQ-11"},
				])
			else:
				pages.append_array([
					{"speaker":"LENA ORTIZ / COMMS","role":"lena","text":"I'll keep someone at the gauge. Nobody should have to rely on one machine.","expression":"focused","pose":"talk","consequentia_scene":"CQ-11"},
				])
			pages.append_array([
				{"speaker":"RHEA","role":"rhea","text":"We can do something about what happens next without pretending we know what happens tomorrow.","expression":"focused","pose":"talk","consequentia_scene":"CQ-11"},
			])
		"CQ-12":
			# The Other Side of the Glass
			if not (event.id=="INT-13" and state.g.interference.committed.has("INT-13")):return []
			pages.append_array([
				{"speaker":"VALE","role":"vale","text":"There are separate contours inside that ring. They aren't just the same shadow repeated. The center is still changing when the others stop.","expression":"focused","pose":"talk","consequentia_scene":"CQ-12"},
				{"speaker":"ADRIAN MERCER","role":"officer","text":"Can you tell how many things are in that recording?","expression":"focused","pose":"talk","consequentia_scene":"CQ-12"},
				{"speaker":"VALE","role":"vale","text":"No. If I count the outline twice, I might be counting the camera twice. Keep the frames separate.","expression":"concern","pose":"talk","consequentia_scene":"CQ-12"},
				{"speaker":"JUNE","role":"june","text":"That empty shape. Is it a person missing from the picture, or a shape that's empty?","expression":"concern","pose":"talk","consequentia_scene":"CQ-12"},
				{"speaker":"VALE","role":"vale","text":"I can't tell. I'm not going to give it a name just because we can see a space.","expression":"concern","pose":"talk","consequentia_scene":"CQ-12"},
				{"speaker":"RHEA","role":"rhea","text":"Then stop the recording there. We need to look at what it did to this room.","expression":"focused","pose":"talk","consequentia_scene":"CQ-12"},
			])
		"CQ-13":
			# The Empty Bay
			if not (event.id=="INT-13" and state.g.interference.committed.has("INT-13")):return []
			pages.append_array([
				{"speaker":"DR. SOREN / COMMS","role":"soren","text":"I can draw you a bay with no occupants in it. That doesn't tell me whether the other end is empty. You're right about that.","expression":"focused","pose":"talk","consequentia_scene":"CQ-13"},
				{"speaker":"JUNE","role":"june","text":"At the station there was a door I thought took me home. It took me back to the same platform. The person who drew that route would've said it was clear.","expression":"focused","pose":"talk","consequentia_scene":"CQ-13"},
				{"speaker":"DR. SOREN / COMMS","role":"soren","text":"Then let's define what we can verify: an empty local bay, no transmitted signal, and no attempt to move the warning. We don't call a changed map a result.","expression":"concern","pose":"talk","consequentia_scene":"CQ-13"},
				{"speaker":"VALE","role":"vale","text":"An empty bay and a separate camera could tell us if the change propagates while everything is off! Oh—but we have a working receiver standing here without power. We can begin without switching anything on.","expression":"excited","pose":"talk","vitalityBeat":"delight","consequentia_scene":"CQ-13"},
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"I will supply our original clock reading. That is not permission to bury the comparison.","expression":"focused","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-13"},
				{"speaker":"ADRIAN MERCER","role":"officer","text":"Original readings. Yes. A test in a bay. Not today.","expression":"focused","pose":"talk","consequentia_scene":"CQ-13"},
			])
		"CQ-14":
			# A Receipt Cannot Carry Someone Home
			if not (g.observations.has(MERIDIAN_OVERSIGHT_ID) and g.observations.has(MERIDIAN_ANCHOR_ID) and g.vestibule.projection==null and g.map=="operations"):return []
			if g.observations.has("meridian-calibration-shared"):
				pages.append_array([
					{"speaker":"ANIKA RAO","role":"rao","text":"You trusted me with the technical copy at the ridge. I didn't make your clock agree with mine. I want that comparison to stay on the record.","expression":"focused","pose":"talk","consequentia_scene":"CQ-14"},
				])
			elif g.observations.has("meridian-calibration-held"):
				pages.append_array([
					{"speaker":"ANIKA RAO","role":"rao","text":"You kept your comparison. My clock still recorded the same alarm. That's why I want an independent review, not why I want your copy.","expression":"focused","pose":"talk","consequentia_scene":"CQ-14"},
				])
			else:
				pages.append_array([
					{"speaker":"ANIKA RAO","role":"rao","text":"You have observations I haven't compared. I will not call that proof of a cover-up. But I will ask for a review.","expression":"focused","pose":"talk","consequentia_scene":"CQ-14"},
				])
			pages.append_array([
				{"speaker":"JUNE","role":"june","text":"What will you tell the girl while you're waiting for that review?","expression":"concern","pose":"talk","consequentia_scene":"CQ-14"},
				{"speaker":"ANIKA RAO","role":"rao","text":"That I don't have a date. I should never have given her one.","expression":"concern","pose":"talk","consequentia_scene":"CQ-14"},
				{"speaker":"JUNE","role":"june","text":"That's a start.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-14"},
				{"speaker":"ADRIAN MERCER","role":"officer","text":"Leave a number where a person will answer. We can send the review time there. Not a destination.","expression":"focused","pose":"talk","consequentia_scene":"CQ-14"},
				{"speaker":"ANIKA RAO","role":"rao","text":"I'll answer. And I'll be back.","expression":"focused","pose":"talk","consequentia_scene":"CQ-14"},
			])
		"CQ-15":
			# Someone Has to Answer the Telephone
			if not (action=="conditional" and c.phase=="verified" and g.observations.has(MeridianEvidence.RIDGE_MATERIAL)):return []
			if g.observations.has("meridian-alder-service-restored"):
				pages.append_array([
					{"speaker":"LENA ORTIZ","role":"lena","text":"When Elsie’s letters stopped coming, dispatch said it was only a provisional hold. What are they going to tell the worker if a provisional warning sends him into that station?","expression":"focused","pose":"talk","consequentia_scene":"CQ-15"},
				])
			else:
				pages.append_array([
					{"speaker":"LENA ORTIZ","role":"lena","text":"The person on this recording has a job to do. If the county sends somebody because of a provisional warning, it becomes a real job for a real person.","expression":"focused","pose":"talk","consequentia_scene":"CQ-15"},
				])
			pages.append_array([
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"The warning office asked me for something they can use before the next shift. I can offer them a time or I can tell them we do not have a time. I know which answer they want.","expression":"focused","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-15"},
				{"speaker":"LENA ORTIZ","role":"lena","text":"Give them my number. If somebody hears the warning, they can ask me about the gauge. They don't need an appointment with tomorrow.","expression":"focused","pose":"talk","consequentia_scene":"CQ-15"},
				{"speaker":"RHEA","role":"rhea","text":"If they need a person to answer the phone, give them a person. Not another recording.","expression":"focused","pose":"talk","consequentia_scene":"CQ-15"},
				{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"I can ask the office to use a person while we check the time. I won't certify that as our permanent solution.","expression":"concern","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-15"},
				{"speaker":"VALE / COMMS","role":"vale","text":"Good. Then we can isolate the receiver without leaving the warning unanswered.","expression":"focused","pose":"talk","consequentia_scene":"CQ-15"},
			])
		"CQ-16":
			# The Custodians Are Not Numbers
			if not (g.observations.has(RELAY_WARNING_ID) and g.deadAirChapter.relay.delivered and g.interference.committed.has("INT-13") and g.interference.pending.is_empty()):return []
			if g.deadAirChapter.relay.route=="quiet":
				pages.append_array([
					{"speaker":"DR. SOREN / COMMS","role":"soren","text":"You stopped the old relay. That makes this local reading more useful to me. We cannot explain it by a signal you left running.","expression":"focused","pose":"talk","consequentia_scene":"CQ-16"},
				])
			else:
				pages.append_array([
					{"speaker":"DR. SOREN / COMMS","role":"soren","text":"You kept one warning under observation. But this receiver isn't connected to it. I want to compare the two original times, not force a match.","expression":"focused","pose":"talk","consequentia_scene":"CQ-16"},
				])
			if g.deadAirChapter.custody=="sealed":
				pages.append_array([
					{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"I will compare timing only. The sealed voice stays sealed.","expression":"focused","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-16"},
				])
			else:
				pages.append_array([
					{"speaker":"ANIKA RAO / COMMS","role":"rao","text":"We will use the permitted technical record, not the household recording.","expression":"focused","pose":"talk","illustration":"meridian-rao","consequentia_scene":"CQ-16"},
				])
			pages.append_array([
				{"speaker":"ADRIAN MERCER","role":"officer","text":"The people responsible for the habitats have actual partners to look after. I want them to check what is in front of them, not what the terminal says should be there.","expression":"focused","pose":"talk","consequentia_scene":"CQ-16"},
				{"speaker":"VALE","role":"vale","text":"We can ask for a count and an observation from each custodian. Separate messages, not one shared form. If two people give different answers, keep both.","expression":"focused","pose":"talk","consequentia_scene":"CQ-16"},
				{"speaker":"DR. SOREN / COMMS","role":"soren","text":"Yes. If my assumption is wrong, I would rather be corrected by someone who was there.","expression":"concern","pose":"talk","consequentia_scene":"CQ-16"},
				{"speaker":"JUNE","role":"june","text":"don't make me go through a door to check the other side. Not because you think I know how it feels.","expression":"focused","pose":"talk","consequentia_scene":"CQ-16"},
				{"speaker":"ADRIAN MERCER","role":"officer","text":"No one is asking you to.","expression":"focused","pose":"talk","consequentia_scene":"CQ-16"},
			])
		"CQ-17":
			# The Shape That Did Not Move
			if not (action_id=="test" and c.phase=="manifested" and c.control and c.consent and c.return_verified):return []
			pages.append_array([
				{"speaker":"VALE","role":"vale","text":"One shape passed and the rail changed. The second reading did not follow. Oh, that is an actual difference! We have to keep the two originals.","expression":"focused","pose":"talk","vitalityBeat":"realization","consequentia_scene":"CQ-17"},
				{"speaker":"MAREN ELLIS","role":"maren","text":"Which one is my office? The room I can see, or the place the camera says it belongs?","expression":"concern","pose":"talk","consequentia_scene":"CQ-17"},
				{"speaker":"VALE","role":"vale","text":"I don't know. You are looking at something you recognize. That isn't enough for me to tell you to walk into it.","expression":"concern","pose":"talk","consequentia_scene":"CQ-17"},
				{"speaker":"MAREN ELLIS","role":"maren","text":"Then I am staying here.","expression":"focused","pose":"talk","consequentia_scene":"CQ-17"},
			])
		"CQ-T01":
			# The quiet part of the morning
			if not (Personhood.gate(state,"future_return","june")):return []
			if state.g.ordinaryHours.phase=="closed":
				pages.append_array([
					{"speaker":"JUNE","role":"june","text":"I saw Maren in Reception. She had her coat over the chair and a real cup of coffee. I think ordinary things are starting to make me happy again.","expression":"relieved","pose":"talk","leitmotif_cue":"leitmotif_june","consequentia_scene":"CQ-T01"},
				])
			else:
				pages.append_array([
					{"speaker":"JUNE","role":"june","text":"I made myself a cup of tea this morning and forgot I had made it. I went to make another one. It was the first time I lost track of time without feeling frightened.","expression":"relieved","pose":"talk","leitmotif_cue":"leitmotif_june","consequentia_scene":"CQ-T01"},
				])
			pages.append_array([
				{"speaker":"JUNE","role":"june","text":"It still happens, though. A bell rings and I check the door before I know what I am doing. I don’t want anyone treating that as another test.","expression":"concern","pose":"talk","consequentia_scene":"CQ-T01"},
				{"speaker":"JUNE","role":"june","text":"If you ever see me doing it, you can just sit nearby. We do not have to talk about the station.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-T01"},
			])
		"CQ-T02":
			# What I told the county
			if not (Personhood.gate(state,"later_relay_delivered","officer")):return []
			if state.g.deadAirChapter.relay.route=="quiet":
				pages.append_array([
					{"speaker":"ADRIAN MERCER","role":"officer","text":"I had a call about the quiet relay. They asked whether we should restore it because the old warning had been working. I told them to check with Lena about the lower crossing.","expression":"focused","pose":"talk","leitmotif_cue":"leitmotif_mercer","consequentia_scene":"CQ-T02"},
				])
			elif state.g.deadAirChapter.relay.route=="preserve":
				pages.append_array([
					{"speaker":"ADRIAN MERCER","role":"officer","text":"They asked if the monitored bell was going to become a county-wide warning. I told them it was for one valley, with people there checking the gauge.","expression":"focused","pose":"talk","leitmotif_cue":"leitmotif_mercer","consequentia_scene":"CQ-T02"},
				])
			else:
				pages.append_array([
					{"speaker":"ADRIAN MERCER","role":"officer","text":"Lena has the warning. I am keeping the county request separate from the field report.","expression":"focused","pose":"talk","leitmotif_cue":"leitmotif_mercer","consequentia_scene":"CQ-T02"},
				])
			pages.append_array([
				{"speaker":"ADRIAN MERCER","role":"officer","text":"You can write a very tidy report that says everyone is safe. Then somebody goes home and finds their door missing. If you have to choose between another report and talking to the person, talk to the person.","expression":"concern","pose":"talk","consequentia_scene":"CQ-T02"},
				{"speaker":"ADRIAN MERCER","role":"officer","text":"And then come back and tell me. I can do the paperwork.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-T02"},
			])
		"CQ-T03":
			# The thing I missed
			if not (Personhood.gate(state,"later_warning_compared","vale")):return []
			if state.g.observations.has("meridian-calibration-held"):
				pages.append_array([
					{"speaker":"VALE","role":"vale","text":"We kept our copy here. Meridian had theirs. Neither instrument knew our result and they still agreed. I thought that would be a lovely control. It is a horrible control.","expression":"focused","pose":"talk","leitmotif_cue":"rv_hypothesis","consequentia_scene":"CQ-T03"},
				])
			elif state.g.observations.has("meridian-calibration-shared"):
				pages.append_array([
					{"speaker":"VALE","role":"vale","text":"The calibration copy told them when to look. It did not set their clock. We have to keep that distinction in every comparison.","expression":"focused","pose":"talk","leitmotif_cue":"rv_hypothesis","consequentia_scene":"CQ-T03"},
				])
			else:
				pages.append_array([
					{"speaker":"VALE","role":"vale","text":"I still have the two warning readings. They agree even though nobody connected the instruments. Do you know how many things I want to measure about that? Too many.","expression":"focused","pose":"talk","leitmotif_cue":"rv_hypothesis","consequentia_scene":"CQ-T03"},
				])
			if state.g.ordinaryHours.phase=="closed":
				pages.append_array([
					{"speaker":"VALE","role":"vale","text":"Maren had a bag under that desk. I was so interested in where the room was that I had forgotten somebody had worked there.","expression":"concern","pose":"talk","consequentia_scene":"CQ-T03"},
				])
			else:
				pages.append_array([
					{"speaker":"VALE","role":"vale","text":"I used to think of a containment cell as a set of coordinates. There are living things in those cells, not coordinates.","expression":"concern","pose":"talk","consequentia_scene":"CQ-T03"},
				])
			pages.append_array([
				{"speaker":"VALE","role":"vale","text":"I need somebody to remind me who might get hurt before I get excited about moving a boundary.","expression":"concern","pose":"talk","consequentia_scene":"CQ-T03"},
				{"speaker":"VALE","role":"vale","text":"You are welcome to be that somebody. Mercer certainly has the voice for it.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-T03"},
			])
		"CQ-T04":
			# After the warning
			if not (Personhood.gate(state,"later_relay_delivered","rhea")):return []
			if state.g.observations.has("switchback-refuge-opened"):
				pages.append_array([
					{"speaker":"RHEA","role":"rhea","text":"I keep picturing those blankets on the porch. That was something we could actually carry to someone.","expression":"relieved","pose":"talk","leitmotif_cue":"leitmotif_rhea","consequentia_scene":"CQ-T04"},
				])
			elif state.g.observations.has("meridian-switchback-trial"):
				pages.append_array([
					{"speaker":"RHEA","role":"rhea","text":"I keep seeing that cabin door. I know the people had a way to the road. I still wish we could have left them with the room they needed.","expression":"concern","pose":"talk","leitmotif_cue":"leitmotif_rhea","consequentia_scene":"CQ-T04"},
				])
			else:
				pages.append_array([
					{"speaker":"RHEA","role":"rhea","text":"I keep hearing that warning in my head. It is quiet now, but people still have to get up in the morning and work.","expression":"concern","pose":"talk","leitmotif_cue":"leitmotif_rhea","consequentia_scene":"CQ-T04"},
				])
			pages.append_array([
				{"speaker":"RHEA","role":"rhea","text":"When June was missing, I had a horrible habit of deciding what would be best for her if she came back. I have to catch myself doing it even now.","expression":"focused","pose":"talk","consequentia_scene":"CQ-T04"},
				{"speaker":"RHEA","role":"rhea","text":"She told me she wanted a different breakfast place. I told her to pick one. It is a small thing. It felt pretty big.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-T04"},
			])
		"CQ-T05":
			# A parcel at the right door
			if not (Personhood.gate(state,"aftermath_alder_closed","elsie")):return []
			if state.g.observations.has("meridian-alder-service-restored"):
				pages.append_array([
					{"speaker":"ELSIE HUDSON","role":"elsie","text":"I heard the knock and thought it was going to be somebody with another notice. It was a parcel. A perfectly ordinary parcel. I almost hugged the poor man.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-T05"},
				])
			else:
				pages.append_array([
					{"speaker":"ELSIE HUDSON","role":"elsie","text":"The kettle was still on the stove when I got back. I started laughing. I hadn't realized how much time I spent checking it.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-T05"},
				])
			pages.append_array([
				{"speaker":"ELSIE HUDSON","role":"elsie","text":"I don't need the old house taken off a map. I lived there. It mattered. I just don't want the map to decide which house I live in now.","expression":"focused","pose":"talk","consequentia_scene":"CQ-T05"},
				{"speaker":"ELSIE HUDSON","role":"elsie","text":"If Theo comes by, tell him there is tea. I will make it in the kettle.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-T05"},
			])
		"CQ-T06":
			# A voice I can leave alone
			if not (Personhood.gate(state,"aftermath_lena_delivered","lena")):return []
			if state.g.deadAirChapter.custody=="sealed":
				pages.append_array([
					{"speaker":"LENA ORTIZ","role":"lena","text":"The tape stays in its case. Some days I want to listen, some days I don't. It is good to have that choice again.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-T06"},
				])
			else:
				pages.append_array([
					{"speaker":"LENA ORTIZ","role":"lena","text":"I know what the technical copy is allowed to contain. I kept the original. It isn't a county announcement.","expression":"focused","pose":"talk","consequentia_scene":"CQ-T06"},
				])
			if state.g.deadAirChapter.relay.route=="quiet":
				pages.append_array([
					{"speaker":"LENA ORTIZ","role":"lena","text":"They know about the lower crossing now. We can talk to each other without waiting for the old receiver.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-T06"},
				])
			else:
				pages.append_array([
					{"speaker":"LENA ORTIZ","role":"lena","text":"The bell means check the gauge. That is all. I did not realize how relieved I would be to hear a warning without a voice.","expression":"relieved","pose":"talk","consequentia_scene":"CQ-T06"},
				])
			pages.append_array([
				{"speaker":"LENA ORTIZ","role":"lena","text":"I still miss him. But I don't have to answer every time something says his name.","expression":"concern","pose":"talk","consequentia_scene":"CQ-T06"},
			])
	return pages
func consequentia_insert(rows:Array,index:int,scene_id:String,context:Dictionary={}):
	var add=consequentia_pages(scene_id,context)
	for i in range(add.size()):rows.insert(index+i,add[i])
