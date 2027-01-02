extends SceneTree
const State=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func run():
 var s=State.new();ck(s.load_case("user://switchback-before-consent.json"),"earned legitimate campaign after crisis")
 ck(s.g.interference.committed.has("INT-10") and s.g.flags.darkReunited,"actual crisis and June rescue")
 var before=s.g.duplicate(true)
 var pages=State.Interference.pages(s,State.Interference.by_id("INT-10"))
 var text="\n".join(pages.map(func(p):return str(p.text)))
 ck(pages.any(func(p):return p.get("crisis_sequence","")=="primordial_hint") and pages.any(func(p):return p.get("crisis_sequence","")=="archival_alignment"),"both existing primordial cinematic reveals retained")
 ck(text.contains("return slip was dated tomorrow") and text.contains("who lives there") and text.contains("No record gets to tell us otherwise"),"personal stakes of rival histories and Rhea's response")
 ck(text.contains("concordance for now") and text.contains("not a species identification"),"provisional causal phenomenon without invented identity")
 ck(text.contains("separate county authorization") and text.contains("families we work with"),"Rao's concrete agenda and escalation path")
 ck(text.contains("not permission to put somebody on a train") and text.contains("Preserve both original feeds"),"Mercer's concrete moral refusal")
 ck(s.g==before,"presentation does not rewrite June or durable state")
 print("CRISIS STAKES ",n," checks ",f," failures")
 quit(0 if f==0 else 1)
