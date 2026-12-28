extends RefCounted
# An optional opening observation. Derived solely from the existing case ledger.
# A commitment to compare is not evidence, and Rhea only hears a completed result.
const CLOCK="story-punchclock"
const MAIL="story-quality-misdirected-mail"
const CONTACT="rhea-reception"
const LISTEN="reception-clock-listen"
const SEEK="reception-clock-seek"
const COMPARE="reception-clock-compare"
const TOLD="reception-clock-told"
const RECORDS={
 LISTEN:{"title":"Clock / counted ticks","text":"Ten ticks. The hands never moved; the punch mechanism clicked twice. June’s card is dated tomorrow. Compare it with her mail at the west shelf."},
 SEEK:{"title":"Clock / comparison planned","text":"Compare the clock's duplicate signatures with the delivery date at the mail shelf. No conclusion yet."},
 COMPARE:{"title":"Clock / two dates","text":"June’s envelope and one punch card are both dated tomorrow. Her signature matches the card from yesterday. Take these records to Vale."},
 TOLD:{"title":"Rhea / shared finding","text":"The recruit shared the clock finding with Rhea. She will ask Vale about the missing trainee without pretending the timestamp proves where she is."}
}
static func register_records(data:Dictionary):
 for id in RECORDS:
  var p=RECORDS[id].duplicate()
  p.merge({"id":id,"map":"reception","x":13 if id!=TOLD else 10,"y":8 if id!=TOLD else 7,"asset":"bureau-clock" if id!=TOLD else "map-rhea"})
  data.environmentStories[id]=p
static func stage(c:Dictionary)->String:
 var a=c.observations
 if a.has(TOLD):return "told"
 if a.has(COMPARE):return "compared"
 if a.has(LISTEN):return "listened"
 if a.has(SEEK):return "seeking"
 return "unseen"
static func result(c:Dictionary)->String:
 return "compare" if c.observations.has(COMPARE) else "listen" if c.observations.has(LISTEN) else ""
static func valid(c:Dictionary)->bool:
 var a=c.observations
 for id in RECORDS:
  if a.count(id)>1:return false
  if a.has(id) and (not c.visited.has("reception") or not a.has(CLOCK)):return false
 if a.has(LISTEN) and a.has(SEEK):return false
 if a.has(COMPARE) and (not a.has(SEEK) or not a.has(MAIL)):return false
 if a.has(TOLD) and result(c).is_empty():return false
 return true
static func objective(c:Dictionary)->String:
 if c.flags.get("orientation",false) or c.visited.has("orientation"):return ""
 match stage(c):
  "seeking":return "Compare June’s punch cards with the mail shelf."
  "listened","compared":return "Optional: tell Rhea what the clock did."
  "told":return ""
 return "Sign in and help Rhea check June’s records."
