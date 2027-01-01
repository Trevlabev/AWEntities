extends RefCounted
## Presentation metadata: only an actual admitted story speaker can open a card.
## Rhea retains the previously authored KINESIS evaluation film.
const PROFILES={
 "officer":{"name":"ADRIAN MERCER","title":"CASE OFFICER / FIELD OPERATIONS","description":"Responsible for field clearance, incident response and bringing personnel home.","quote":"That's a problem with the record, not with you.","background":"bureau.png","accent":"#b45142","cue":"leitmotif_mercer"},
 "vale":{"name":"VALE","title":"INSTRUCTOR / COMPATIBILITY RESEARCH","description":"Studies how people and entities form stable bonds.","quote":"Oh! An entirely testable hypothesis.","background":"bureau.png","accent":"#b45142","cue":"rv_hypothesis","expression":"delighted"},
 "june":{"name":"JUNE","title":"RECRUIT / COMPATIBILITY PROGRAM","description":"A recruit at the center of a test that never truly ended.","quote":"I'm a person, not a case file.","background":"attendance.webp","accent":"#b45142","cue":"leitmotif_june"},
 "rao":{"name":"ANIKA RAO","title":"MERIDIAN APPLIED SYSTEMS / FIELD RESEARCH","description":"Leads Meridian's independent research; opposes exclusive custody.","quote":"If you won't share the method, we'll build our own.","background":"illustrations/meridian-rao.webp","accent":"#478f89","cue":"vestigia_meridian"},
 "mara":{"name":"MARA","title":"TWELVE PINES / MOTEL MANAGEMENT","description":"Oversees Twelve Pines and knows every guest by name.","quote":"I just need to know they're safe.","background":"motel.png","accent":"#a96e45","cue":""},
 "theo":{"name":"THEO BELL","title":"ALDER BASIN / COUNTY SURVEY","description":"Helps residents whose physical addresses no longer agree.","quote":"The map is not the person who lives there.","background":"illustrations/alder-orchard.webp","accent":"#9a7954","cue":""},
 "lena":{"name":"LENA ORTIZ","title":"STILLWATER / INDEPENDENT WITNESS","description":"Preserves original records for witnesses who are dismissed.","quote":"I'm not throwing this one away either.","background":"illustrations/crisis-relay-return.webp","accent":"#926b50","cue":""},
 "soren":{"name":"DR. SOREN","title":"MERIDIAN / THRESHOLD RESEARCH","description":"Questions whether the Directorate's locks still protect people.","quote":"Leaving the circuit as it is is also a decision.","background":"illustrations/meridian-traces/meridian-independent-briefing.webp","accent":"#478f89","cue":""}
}
static func profile(role:String)->Dictionary:return PROFILES.get(role,{})
static func valid(receipts:Variant)->bool:
 if not receipts is Array or receipts.size()>PROFILES.size():return false
 for role in receipts:
  if not role is String or not PROFILES.has(role) or receipts.count(role)!=1:return false
 return true
static func migrated(g:Dictionary)->Array:
 var result=[]
 var flags=g.get("flags",{})
 var lim=g.get("liminalChapter",{})
 if flags.get("register",false):result.append("officer")
 if flags.get("orientation",false) or g.get("visited",[]).has("lab"):result.append("vale")
 if flags.get("darkReunited",false):result.append("june")
 if lim.get("astral_return",false):result.append("rao")
 if lim.get("mara",false) or g.get("evidence",[]).has("clerk"):result.append("mara")
 if g.get("alderBasin",{}).get("phase","idle") not in ["idle","accepted"]:result.append("theo")
 if g.get("deadAirChapter",{}).get("consent",false):result.append("lena")
 if g.get("interference",{}).get("committed",{}).has("INT-13"):result.append("soren")
 return result
