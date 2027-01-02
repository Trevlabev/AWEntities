extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func run():
 for fixture in ["switchback-before-consent.json","switchback-optional-before-consent.json"]:
  var s=S.new();ck(s.load_case("user://"+fixture),"genuine earned "+fixture)
  var optional=fixture.contains("optional")
  ck(s.g.observations.has(S.AlderLife.COMPARED)==optional,"actual optional record matches selected fixture")
  var offer=s.chapter2_offer("chapter2-relay-lena")
  ck(offer.get("message","").contains("flood refuge") and offer.message.contains("red door"),"recognizable refuge established before trial")
  var q=s.chapter2_action("chapter2-relay-lena","relay_consent","user://continuity-"+str(optional)+".json")
  ck(q.ok and s.g.observations.has(S.MeridianEvidence.COUNTY_TRIAL),"actual same mandatory trial in both branches")
  var lines="\n".join(q.get("pages",[]).map(func(p):return str(p.text)))
  ck(lines.contains("Nell's ledger recorded where the carrier actually arrived")==optional,"earned callback only if optional case was actually completed")
  ck(lines.contains("lost its shelter"),"consequence applies regardless of optional case")
 print("SWITCHBACK CONTINUITY ",n," checks ",f," failures")
 quit(0 if f==0 else 1)
