extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func run():
 var s=S.new()
 ck(s.load_case("user://visitor-before-filing.json"),"genuine earned post-Relay Interstice save")
 if not s.has_method("meridian_visitor_offer"):
  ck(false,"visitor receipt and independent native filing missing");quit(1);return
 var before=s.g.duplicate(true)
 ck(s.meridian_visitor_visible() and s.position()==Vector2i(15,5),"actual exchange tray and physical approach")
 ck(s.meridian_visitor_offer().segments==["denial","receipt"],"two distinct original records")
 ck(not s.file_meridian_visitor_receipt(["receipt"],"user://visitor-case.json").ok and s.g==before,"incomplete filing cannot change case")
 ck(not s.file_meridian_visitor_receipt(["receipt","receipt"],"user://visitor-case.json").ok and s.g==before,"duplicate cannot replace independent log")
 ck(not s.file_meridian_visitor_receipt(["denial","receipt"],"user://nonexistent-folder/test.json").ok and s.g==before,"failed native save rolls back")
 ck(s.step(1,0) and s.meridian_visitor_offer().is_empty(),"offer only at actual east-side tray")
 ck(not s.file_meridian_visitor_receipt(["denial","receipt"],"user://visitor-case.json").ok,"remote filing rejected")
 ck(s.step(-1,0),"return to physical tray")
 before=s.g.duplicate(true)
 var result=s.file_meridian_visitor_receipt(["receipt","denial"],"user://visitor-case.json")
 ck(result.ok and s.g.observations.has("meridian-unissued-visitor-receipt"),"both physical readings committed in either order")
 var expected=before.duplicate(true);expected.observations.append("meridian-unissued-visitor-receipt")
 ck(s.g==expected,"only the native observation ledger changes")
 var words="\n".join(result.pages.map(func(p):return str(p.text)))
 ck(words.contains("TOMORROW 11:17") and words.contains("never been linked to Meridian"),"observable contradiction and no false admission")
 ck(words.contains("village lost a shelter") and words.contains("not withdrawing the request"),"earned village consequence and Rao's enduring agenda")
 ck(result.pages.any(func(p):return p.role=="vale" and p.get("expression","")=="excited" and p.get("leitmotif_cue","")=="rv_hypothesis"),"Vale uses established excited portrait and primary leitmotif")
 ck(not s.institutional_record("meridian-unissued-visitor-receipt").is_empty(),"actual archive record available")
 ck(not s.file_meridian_visitor_receipt(["denial","receipt"],"user://visitor-case.json").ok,"no duplicate filing")
 var restore=S.new()
 ck(restore.load_case("user://visitor-case.json") and restore.g.observations.has("meridian-unissued-visitor-receipt"),"case survives save/reload")
 ck(restore.meridian_visitor_offer().recorded,"after reload receipt is already filed")
 ck(restore.return_from_interstice().ok and restore.g.map=="operations","original return projection preserved")
 ck(restore.g.reserve==before.reserve and restore.g.party==before.party and restore.g.deadAirChapter==before.deadAirChapter,"specimens, party, warning and custody untouched")
 var forged=restore.g.duplicate(true);forged.observations.erase("relay-independent-warning")
 ck(not restore.meridian_visitor_history_valid(forged),"unearned receipt rejected by history validator")
 var old=S.new();ck(old.load_case("user://switchback-before-consent.json") and not old.meridian_visitor_visible() and old.meridian_visitor_offer().is_empty(),"legacy pre-Relay save remains valid without premature spoiler")
 print("MERIDIAN VISITOR ",n," checks / ",f," failures")
 quit(0 if f==0 else 1)
