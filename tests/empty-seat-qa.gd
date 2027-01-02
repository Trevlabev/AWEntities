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
 return true
func run():
 var s=S.new();ck(s.load_case("user://anchor-case.json") and s.return_from_interstice().ok,"real return to Operations")
 ck(s.g.map=="operations" and not s.g.interference.committed.has("INT-02") and go(s,Vector2i(8,7)),"actual untouched empty seat scene reachable")
 var before=s.g.duplicate(true);var e=s.interference_step("user://empty-seat.json")
 ck(e.get("id","")=="INT-02","actual proximity commits real native incident")
 if e.is_empty():quit(1);return
 var after=s.g.duplicate(true);before.erase("interference");after.erase("interference");ck(before==after,"only original native interference ledger changes")
 var b=P.BINDINGS.operations[0]
 ck(b.node=="Point_vestigia-witness-home" and P.state_for(s,b)=="damp","actual existing bench state bound to native event")
 var base=P.tex("waiting-bench","base");var wet=P.tex("waiting-bench","damp")
 ck(base!=null and wet!=null and base.get_size()==wet.get_size(),"paired art shares dimensions")
 ck(s.interference_acknowledge("INT-02","user://empty-seat.json"),"native acknowledgement")
 var restore=S.new();ck(restore.load_case("user://empty-seat.json") and P.state_for(restore,b)=="damp","settled wet seat persists across save")
 var reached=false
 for cell in [Vector2i(13,5),Vector2i(14,4),Vector2i(13,3),Vector2i(12,4)]:
  if go(restore,cell) and P.inspect_near(restore).get("id","")=="operations-seat":reached=true;break
 ck(reached,"actual bench reachable via existing floor, separate native witness point preserved")
 var words=" ".join(S.Interference.pages(s,e).map(func(p):return p.text))
 ck(words.contains("middle cushion is wet") and words.contains("Account for the people actually on shift"),"dialogue describes visible object without inventing missing person")
 print("EMPTY SEAT ",n," checks / ",fail," failures");quit(0 if fail==0 else 1)
