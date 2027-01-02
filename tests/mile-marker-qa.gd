extends SceneTree
const S=preload("res://scripts/State.gd")
const P=preload("res://scripts/CrisisPhysicalProps.gd")
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func go(s,cell:Vector2i)->bool:
 var q=s.route(cell)
 if q.is_empty():return false
 for d in q.steps:
  if not s.step(d.x,d.y):return false
  if s.g.battle!=null:return false
 return true
func run():
 var s=S.new();ck(s.load_case("user://anchor-case.json") and s.return_from_interstice().ok,"genuine actual return")
 ck(go(s,Vector2i(18,6)) and s.g.map=="road","ordinary road door")
 ck(not s.g.interference.committed.has("INT-05") and go(s,Vector2i(25,7)),"actual road marker locality reachable")
 var before=s.g.duplicate(true);var e=s.interference_step("user://mile-marker.json")
 ck(e.get("id","")=="INT-05","native actual local event commits")
 if e.is_empty():quit(1);return
 var after=s.g.duplicate(true);before.erase("interference");after.erase("interference");ck(before==after,"only existing ledger changes")
 var b=P.BINDINGS.road[0];ck(P.state_for(s,b)=="astral","physical marker follows committed state")
 var base=P.tex("survey-sign","base");var changed=P.tex("survey-sign","astral")
 ck(base!=null and changed!=null and base.get_size()==changed.get_size(),"exact pose and size maintained")
 ck(s.interference_acknowledge("INT-05","user://mile-marker.json"),"native acknowledgement")
 var restored=S.new();ck(restored.load_case("user://mile-marker.json") and P.state_for(restored,b)=="astral","saved material state persists")
 var reached=go(restored,Vector2i(26,8))
 ck(reached and P.inspect_near(restored).get("id","")=="road-survey-sign" and restored.nearby("story-quality-false-distance"),"existing sign can be inspected at its actual point")
 var old=restored.interact("story-quality-false-distance")
 ck(not old.is_empty() and restored.g.observations.has("story-quality-false-distance"),"original story record remains first available")
 var words=" ".join(S.Interference.pages(s,e).map(func(p):return p.text))
 ck(words.contains("posts haven't moved") and words.contains("original endpoints"),"Rhea and Vale acknowledge real visible change without rewriting traversal")
 print("MILE MARKER ",n," checks / ",fail," failures");quit(0 if fail==0 else 1)
