extends SceneTree
const State=preload("res://scripts/State.gd")
const Archive=preload("res://scripts/SpecimenArchive.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if not ok:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var s=State.new();var d=s.dossier_definition
 ck(d.records.size()==151 and Archive.packet_ids(d).size()==65,"canonical registry and expanded recoverable Echolet family scope")
 var summaries={};var proposals={}
 for id in Archive.packet_ids(d):
  var r=d.records[id];var p=r.passages
  ck(p.size()>=4 and p[0].unlock=="recovered" and p[1].unlock=="recovered" and p[2].unlock=="registered" and p[3].unlock=="registered","authority and disclosure gates intact "+id)
  ck(not p[0].text.contains("is indexed under") and not p[1].text.contains("Record a baseline before introducing the specimen"),"actual individualized observations and experiment "+id)
  summaries[p[0].text]=true;proposals[p[1].text]=true
  ck(r.name==s.data.entities[id].name and r.affinities==s.data.entities[id].affinities,"canonical identity "+id)
 ck(summaries.size()==65 and proposals.size()==65,"sixty-five distinct specimen notes and proposed experiments")
 var a=d.records["AWE-037"].passages
 ck(a[2].text.contains("Disrupt") and a[2].text.contains("Isolation") and a[3].text.contains("Level 8"),"actual field preparation and evolution guidance for Staticub")
 ck(d.records["AWE-061"].passages[2].text.contains("direct exposure") and d.records["AWE-101"].passages[2].text.contains("direct exposure"),"direct exposure identified as distinct from battle")
 ck(d.records["AWE-064"].passages[2].text.contains("cannot be bound"),"commissioned boss does not promise a binding")
 ck(d.records["AWE-023"].passages[3].text.contains("Level 13") and d.records["AWE-023"].passages[3].text.contains("align two frames"),"canonical individual Threshold evolution requirement")
 print("SPECIMEN INTELLIGENCE ",checks," checks / ",failures," failures");quit(1 if failures else 0)
