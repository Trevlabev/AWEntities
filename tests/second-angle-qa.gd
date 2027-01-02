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
 var s=S.new()
 ck(s.load_case("user://anchor-case.json") and s.return_from_interstice().ok,"earned case and true body return")
 ck(go(s,Vector2i(1,6)) and s.g.map=="lab","ordinary lab door")
 ck(not s.g.interference.committed.has("INT-01") and go(s,Vector2i(11,7)),"actual unobserved local incident reachable")
 var before=s.g.duplicate(true)
 var e=s.interference_step("user://second-angle.json")
 ck(e.get("id","")=="INT-01","native real local incident commits")
 if e.is_empty():quit(1);return
 var after=s.g.duplicate(true);before.erase("interference");after.erase("interference");ck(before==after,"no alternate state authority or gameplay mutation")
 ck(P.tex("cross-monitor","base")!=null and P.tex("cross-monitor","astral")!=null and P.tex("cross-monitor","base").get_size()==P.tex("cross-monitor","astral").get_size(),"both exact same original console arrangements")
 var b=P.BINDINGS.lab[0]
 ck(P.state_for(s,b)=="astral","visual independently follows actual native commitment")
 ck(s.interference_acknowledge("INT-01","user://second-angle.json"),"native acknowledgement")
 var restored=S.new()
 ck(restored.load_case("user://second-angle.json") and P.state_for(restored,b)=="astral","settled visual reloads from same native ledger")
 var approached=false
 for cell in [Vector2i(13,9),Vector2i(14,10),Vector2i(13,11),Vector2i(12,10)]:
  var route=restored.route(cell)
  print("approach ",cell," valid ",restored.valid_cell(cell,restored.map_data())," route ",route)
  if go(restored,cell) and P.inspect_near(restored).get("id","")=="lab-monitor":approached=true;break
 ck(approached,"actual inspectable instrument from adjacent field cell")
 var words=" ".join(S.Interference.pages(s,e).map(func(p):return p.text))
 ck(words.contains("solid stone") and words.contains("same console"),"actor accurately describes visible material substitution")
 print("SECOND ANGLE ",n," checks / ",fail," failures");quit(0 if fail==0 else 1)
