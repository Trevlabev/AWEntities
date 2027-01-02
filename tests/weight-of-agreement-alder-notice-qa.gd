extends SceneTree
const S=preload("res://scripts/State.gd")
const NOTICE="meridian-alder-service-hold"
const WITHDRAWN="meridian-alder-service-restored"
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func go(s,id):
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,target):
 for d in s.map_data().doors:
  if d.to!=target:continue
  var r=s.route(Vector2i(d.x,d.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==target
 return false
func action(s,id,a,path):
 if not go(s,id):ck(false,"reachable "+id);return {}
 var q=s.alder_action(id,a,path);ck(q.get("ok",false),"native "+id+" / "+a)
 if not str(q.get("manifestation","")).is_empty():ck(s.interference_acknowledge(str(q.manifestation),path),"acknowledge genuine interference before next step")
 return q
func run():
 for fixture in ["alder-before-notice.json","alder-paused-before-notice.json"]:
  var s=S.new();ck(s.load_case("user://"+fixture),"earned before comparison "+fixture)
  var paused=fixture.begins_with("alder-paused");var path="user://notice-"+str(paused)+".json"
  ck(s.g.alderBasin.phase=="investigating" and s.g.alderBasin.records.size()==3 and s.nearby("alder-theo"),"three authentic independent originals")
  ck(s.institutional_record(NOTICE).is_empty(),"no invented notice before action")
  var baseline=s.g.duplicate(true)
  ck(not s.alder_action("alder-theo","compare","user://bad-folder/file.json").ok and s.g==baseline,"failed compare cannot add service hold")
  var q=s.alder_action("alder-theo","compare",path)
  ck(q.ok and s.g.alderBasin.phase=="surveying" and s.g.observations.has(NOTICE),"new native service hold filed at actual comparison")
  var lines="\n".join(q.get("pages",[]).map(func(p):return str(p.text)))
  ck(lines.contains("deliveries are on hold") and lines.contains("dispatch"),"Rao's map has visible human consequences")
  if paused:ck(lines.contains("pause is still in effect") and s.g.observations.has("vestigia-meridian-alder-pause"),"honors actual prior survey pause")
  else:ck(lines.contains("I gave the county a provisional reading"),"Rao accepts concrete operation")
  ck(s.g.credits==baseline.credits and s.g.party==baseline.party,"no fake gain/party mutation")
  var rec=s.institutional_record(NOTICE)
  ck(not rec.is_empty() and rec.public_body.contains("still in force"),"actual searchable original notice readout")
  ck(go(s,"alder-current-address"),"actual mailbox reachable")
  var review=s.alder_action("alder-current-address","county_notice_review",path)
  ck(review.get("ok",false) and review.pages.size()==1,"one real notice can be reviewed on existing mailbox")
  var reopened=S.new();ck(reopened.load_case(path) and reopened.g.observations.has(NOTICE),"actual committed notice survives reload")
  # Existing known route, real physical marker/observation/guardian result.
  ck(door(s,"alder_trail"),"trail reachable without optional new requirement")
  for pair in [["alder-trail-a","region_record"],["alder-trail-b","region_record"],["alder-trail-test","region_commit"]]:
   var row=action(s,pair[0],pair[1],path)
   if not row.get("ok",false):quit(1);return
  ck(door(s,"alder_habitat"),"native orchard gate")
  for pair in [["alder-marker","marker"],["alder-guardian","observe"],["alder-rhea","challenge"],["alder-guardian","relocate"]]:
   var row=action(s,pair[0],pair[1],path)
   if not row.get("ok",false):quit(1);return
  ck(door(s,"alder_town"),"resident route remains")
  var finish=action(s,"alder-resident","return",path)
  ck(finish.get("ok",false) and s.g.observations.has(WITHDRAWN) and s.g.alderBasin.phase=="closed","case resolution withdraws actual service hold")
  ck(s.g.credits==baseline.credits+20,"only original native reward")
  ck(s.institutional_record(NOTICE).public_body.contains("subsequently withdrawn") and not s.institutional_record(WITHDRAWN).is_empty(),"both original records retained")
  var final_text="\n".join(finish.get("pages",[]).map(func(p):return str(p.text)))
  ck(final_text.contains("They took the notice down") and final_text.contains("revised dispatch reference is accepted"),"resident and Rao acknowledge concrete outcome")
  ck(go(s,"alder-current-address"),"restored mailbox reachable")
  var post=s.alder_action("alder-current-address","county_notice_review",path)
  ck(post.get("ok",false) and post.pages.size()==2,"review both hold and withdrawal without new mutation")
  var end=S.new();ck(end.load_case(path) and end.g.observations.has(WITHDRAWN),"restored address record persists")
 var old=S.new();ck(old.load_case("user://188-relay.json") and not old.g.observations.has(NOTICE) and old.institutional_record(NOTICE).is_empty(),"older historical close remains valid without inventing county action")
 print("ALDER COUNTY NOTICE ",n," checks ",f," failures")
 quit(0 if f==0 else 1)
