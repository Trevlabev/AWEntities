extends RefCounted
# Next Dead Air investigation. Durable mutations are committed by State only.
const Domain=preload("res://scripts/MemeticDomain.gd")
const MAPS=["switchback_village","relay_gorge"]+Domain.MAPS
const PHASES=["idle","accepted","collecting","verified","resolved","closed"]
const RECORDS=["flood_log","rain_gauge","retained_phrase"]
const PREFIX="chapter2-relay-"
static func fresh()->Dictionary:
 return {"phase":"idle","consent":false,"records":[],"route":"","delivered":false}
static func valid(g:Dictionary)->bool:
 var c=g.get("deadAirChapter",{})
 var r=c.get("relay")
 if not r is Dictionary or r.size()!=fresh().size() or not str(r.get("phase","")) in PHASES:return false
 if not r.get("consent") is bool or not r.get("records") is Array or not r.get("delivered") is bool:return false
 for id in r.records:
  if not id in RECORDS or r.records.count(id)!=1:return false
 var phase=PHASES.find(r.phase)
 if phase==0:return r==fresh() and not str(g.get("map","")) in MAPS
 if c.phase!="closed":return false
 if phase==1 and (r.consent or not r.records.is_empty()):return false
 if phase>=2 and not r.consent:return false
 if phase>=3 and r.records.size()!=3:return false
 if phase<4 and r.route!="":return false
 if phase==5 and (not r.route in ["quiet","preserve"] or not r.delivered):return false
 if phase==4 and not r.route in ["","quiet","preserve"]:return false
 if phase<5 and r.delivered:return false
 if (g.get("map","")=="relay_gorge" or g.get("map","") in Domain.MAPS) and phase<3:return false
 var b=g.get("battle")
 if b is Dictionary and b.get("kind")=="morrowcall" and (phase!=3 or g.map!="relay_gorge"):return false
 return true
static func active(g:Dictionary)->bool:
 return g.get("deadAirChapter",{}).get("relay",{}).get("phase","idle") in ["accepted","collecting","verified","resolved"]
static func admitted(g:Dictionary)->bool:
 return g.get("deadAirChapter",{}).get("phase","")=="closed" and g.deadAirChapter.get("relay",{}).get("phase","idle")!="idle"
static func verified(g:Dictionary)->bool:
 return g.get("deadAirChapter",{}).get("relay",{}).get("phase","idle") in ["verified","resolved","closed"]
static func available(g:Dictionary,id:String)->bool:
 if not admitted(g):return false
 var r=g.deadAirChapter.relay;var key=id.trim_prefix(PREFIX)
 match key:
  "lena":return r.phase in ["accepted","collecting","verified","resolved","closed"]
  "flood_log","rain_gauge","retained_phrase":return r.consent
  "compare":return r.consent
  "recorder","rest":return true
  "morrowcall":return r.phase=="verified"
  "route":return r.phase in ["resolved","closed"]
  "return":return r.phase in ["resolved","closed"] and not r.route.is_empty()
 return false
static func target_ids(g:Dictionary)->Array:
 var r=g.deadAirChapter.relay
 match r.phase:
  "accepted":return [PREFIX+"lena"]
  "collecting":
   var missing=RECORDS.filter(func(k):return not r.records.has(k))
   return missing.map(func(k):return PREFIX+k) if not missing.is_empty() else [PREFIX+"compare"]
  "verified":return [PREFIX+"morrowcall"]
  "resolved":return [PREFIX+"route"] if r.route.is_empty() else [PREFIX+"return"]
 return []
static func objective(g:Dictionary)->String:
 var r=g.deadAirChapter.relay
 match r.phase:
  "accepted":return "Switchback Village: ask Lena what the warning means to residents."
  "collecting":
   if r.records.size()<3:return "Inspect the flood record, independent gauge and retained warning in Switchback Village."
   return "Compare the three independent warning records with Lena."
  "verified":return "Follow the marked road into Relay 06. Find the source of the copied warning."
  "resolved":return "Choose an upper monitored warning or a quiet lower-crossing route." if r.route.is_empty() else "Use the return microphone to send your chosen warning to Lena."
  "closed":
   if str(g.get("map",""))=="operations" and g.interference.committed.has("INT-13"):return "Containment warning filed. The next investigation is pending."
   if str(g.get("map","")) in ["operations","reception","orientation","lab"]:return "Relay 06 resolved; warning delivered. Return to Operations to review the alarm."
   return "Relay 06 resolved; warning delivered. Revisit the village or return to the Directorate."
 return "Dead Air filed. Mercer has a follow-up concerning the village."
static func offer(g:Dictionary,id:String)->Dictionary:
 if not available(g,id):return {}
 var r=g.deadAirChapter.relay;var k=id.trim_prefix(PREFIX)
 var speaker="FIELD RECORD";var role="";var text="";var options=[]
 match k:
  "lena":
   speaker="LENA ORTIZ";role="lena"
   text="People here tie red thread above the waterline. When the quarry calls, they move the livestock and check the lower crossing. They don't always have time to check a radio."
   if not r.consent:options=[["ASK ABOUT THE LOCAL WARNING","relay_consent"]]
   elif r.phase=="closed":
    text="The upper warning is back, but there's a person at the other end this time. I listened while my neighbor tested the bell. Nobody had to put their address in the report." if r.route=="preserve" else "The relay is finally quiet. My neighbor walked the lower crossing with me this morning. We've told the uphill households to take that route. Nobody had to put their address in the report."
    text+="\n\nThose little translucent creatures up on the broadcast ridge used to hide when the loudspeaker came on. Now they follow quiet voices. Vale left a field folio by the south trail."
  "flood_log":
   text="Three floods are marked on separate dates. In every case the quarry call came first. The red marks show a warning, not a command."
   if r.delivered:text+="\n\nA new entry records the monitored upper warning and the lower retreat path." if r.route=="preserve" else "\n\nA new entry directs households to the verified lower crossing. The upper passage is closed."
  "rain_gauge":
   text="The mechanical float is stationary. No rise recorded. The gauge is independent of the relay."
   if not r.delivered:text+=" The bell has sounded twice, but the water hasn't risen."
   elif r.route=="preserve":text+=" The next warning will be checked against this reading."
   else:text+=" The village bell is now independent of the disconnected relay."
  "retained_phrase":text="The stone repeats the local phrase even with the receiver battery removed. It keeps changing the time, not the place."
  "compare":
   speaker="LENA ORTIZ";role="lena";text="If the voice predicts a flood, does that mean the flood has already been decided?"
   if r.phase=="collecting" and r.records.size()==3:options=[["THE EVENT IS INEVITABLE","relay_inevitable"],["A WARNING CAN CHANGE THE OUTCOME","relay_conditional"],["THE GAUGE PROVES NOTHING IS WRONG","relay_fault"]]
   elif r.records.size()!=3:text="We need the flood marks, independent gauge and the retained phrase. Don't guess."
   elif r.phase=="closed":text="You were right. We heard the warning and chose what to do with it. We can keep each other safe without obeying the voice."
   elif r.phase=="resolved":text="The voice has stopped. We still need to give the village a dependable warning."
   else:text="The warning can change what happens. Follow it to Relay 06."
  "recorder":
   text="The unplugged reel turns a fraction before each breath. Its microphone faces the stone, not the doorway." if r.phase=="verified" else "The reels are still. The captured voice stopped when its prediction failed. The original tape stays protected."
  "rest":text="Rhea left a field kit on this stable slab. Your partners can recover here. The observed spatial relationships remain intact." if g.map=="relay_assembly" else "Recover here. The emergency route remains open.";options=[["RECOVER PARTY","relay_rest"]]
  "morrowcall":
   speaker="VALE / COMMS";role="vale";text="That is a vowel with formants and no speaker! Wait. It is breathing before you do. I can stay on the line. Change your approach whenever it starts to anticipate you."
   options=[["APPROACH THE MANIFESTATION","relay_battle"]]
  "route":
   text="The uncontrolled signal has fallen silent. The upper circuit can deliver a monitored warning without recording household voices. Or disconnect it and send a safe crossing advisory separately."
   if r.phase=="resolved" and r.route.is_empty():options=[["RETAIN THE MONITORED UPPER WARNING","relay_preserve"],["KEEP THE RELAY QUIET","relay_quiet"]]
   elif r.route=="preserve":text="The amber receiver meter holds a steady reading. The upper warning is monitored; lower crossing remains open for retreat."
   else:text="The receiver is disconnected. The folded stone blocks the upper passage. The lower crossing advisory is independent."
  "return":
   speaker="MERCER / COMMS";role="officer";text="The village has its advisory. The original testimony is secure. Come back to Operations; we have to compare the warning." if r.delivered else "Send the warning before the report. Custody of Lena's original testimony stays exactly as she chose."
   options=[["DELIVER WARNING AND FILE REPORT","relay_finish"]] if not r.delivered else [["RETURN TO DIRECTORATE","relay_return"]]
 if k in RECORDS:
  if not r.records.has(k):options=[["RECORD INDEPENDENT OBSERVATION","relay_record"]]
  else:text+="\n\nIndependent evidence preserved."
 return {"kind":"chapter2Case","id":id,"speaker":speaker,"role":role,"message":text,"options":options}
