extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(v:bool,why:String):
 checks+=1
 if v:print("PASS ",why)
 else:failures+=1;push_error(why)
func _initialize():call_deferred("run")
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func run():
 var probe=S.new()
 ck(probe.has_method("relay_warning_comparison_offer"),"authored native comparison API")
 if not probe.has_method("relay_warning_comparison_offer"):
  print("RETURN WARNING ",checks-failures,"/",checks);quit(1);return
 for path in ["morrowcall-qa-ended","morrowcall-quiet-ended"]:
  var s=S.new()
  if not s.load_case("user://"+path+".json"):ck(false,"load prior earned "+path);continue
  ck(s.relay_warning_comparison_offer().is_empty(),"no comparison in old gorge")
  var route=str(s.g.deadAirChapter.relay.route)
  ck(go(s,"chapter2-relay-return"),"normal walk to return microphone "+route)
  var r=s.chapter2_action("chapter2-relay-return","relay_return","user://173-warning-"+route+".json")
  ck(r.ok and r.manifestation=="INT-13" and s.g.map=="operations","actual return commits previously unobserved warning")
  ck(s.relay_warning_comparison_offer().is_empty(),"pending witness cannot file")
  ck(s.interference_acknowledge("INT-13","user://173-warning-"+route+".json"),"acknowledge original scene")
  ck(s.save_case("user://warning-ready-"+route+".json"),"earned before-comparison fixture")
  var o=s.relay_warning_comparison_offer()
  ck(not o.is_empty() and not o.recorded,"optional prompt admitted")
  var before=s.g.duplicate(true)
  ck(not s.file_relay_warning_comparison(["local"],"user://173-warning-"+route+".json").ok and s.g==before,"one segment cannot claim comparison")
  ck(not s.file_relay_warning_comparison(["local","local"],"user://173-warning-"+route+".json").ok and s.g==before,"duplicate sample cannot file")
  var receipt=s.file_relay_warning_comparison(["local","source"],"user://173-warning-"+route+".json")
  ck(receipt.ok and receipt.pages.size()>=3,"independent original and local reading filed")
  ck(s.g.deadAirChapter==before.deadAirChapter and s.g.interference==before.interference and s.g.party==before.party,"prior outcome, ledger and owned partners unchanged")
  ck(s.g.observations.has("relay-independent-warning") and not s.institutional_record("relay-independent-warning").is_empty(),"native archive exposes actual receipt")
  ck(not s.file_relay_warning_comparison(["source","local"],"user://173-warning-"+route+".json").ok,"no duplicate comparison")
  var loaded=S.new()
  ck(loaded.load_case("user://173-warning-"+route+".json") and loaded.relay_warning_comparison_offer().recorded,"save/reload exact optional record")
  var forged=before.duplicate(true)
  forged.observations.append("relay-independent-warning");forged.interference.committed.erase("INT-13")
  ck(not s.relay_warning_history_valid(forged),"forged receipt without event rejected")
 print("RETURN WARNING ",checks-failures,"/",checks);quit(int(failures>0))
