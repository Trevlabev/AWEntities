extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func text(r:Dictionary)->String:return "\n".join(r.get("pages",[]).map(func(p):return str(p.text)))
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id==id:
   var route=s.route(Vector2i(p.x,p.y))
   if route.is_empty():return false
   for d in route.steps:
    if not s.step(d.x,d.y):return false
   return s.nearby(id)
 return false
func run():
 var s=S.new();ck(s.load_case("user://anchor-case.json") and s.return_from_interstice().ok,"genuine witnessed anchor and original return")
 var orig=s.g.duplicate(true)
 var mercy=S.DirectorateContinuity.context(s,"deploy")
 ck(text(mercy).contains("emergency county oversight") and text(mercy).contains("doesn't grant her clearance"),"Mercer responds to actual escalation with credible institutional stance")
 var vale=S.DirectorateContinuity.context(s,"training")
 ck(text(vale).contains("physical ring changed") and text(vale).contains("not going to use your partner") and vale.pages[0].expression=="excited","Vale acknowledges witnessed contradiction in her voice")
 var rhea=S.DirectorateContinuity.context(s,"rhea-closing")
 ck(text(rhea).contains("Switchback lost a shelter") and text(rhea).contains("June's hand"),"Rhea connects earlier consequence with emotional stakes")
 var june=S.DirectorateContinuity.context(s,"return-june")
 ck(text(june).contains("You're here. I'm here.") and june.pages[0].get("leitmotif_cue","")=="leitmotif_june","June recognizes return and prior fear")
 var after=s.g.duplicate(true);after.erase("log");orig.erase("log")
 ck(after==orig,"only ordinary dialogue log may change, no access, creatures or observations")
 if go(s,"deploy"):
  var actual=s.interact("deploy");ck(text(actual).contains("emergency county oversight"),"actual native Mercer interaction returns new context")
 else:ck(false,"actual Mercer contact accessible")
 var v=S.new();ck(v.load_case("user://visitor-case.json") and v.return_from_interstice().ok,"genuine visitor-only branch")
 ck(text(S.DirectorateContinuity.context(v,"deploy")).contains("unissued visitor receipt") and not text(S.DirectorateContinuity.context(v,"training")).contains("physical ring changed"),"receipt-only branch does not invent anchor witness")
 var w=S.new();ck(w.load_case("user://visitor-before-filing.json") and w.return_from_interstice().ok,"genuine warning-only stage")
 ck(text(S.DirectorateContinuity.context(w,"deploy")).contains("visitor tray on the east side") and text(S.DirectorateContinuity.context(w,"training")).contains("Let the original anchor bring you home"),"Mercer and Vale direct the actual follow-up without granting access")
 var a=load("res://scenes/Main.tscn").instantiate();a.state=w
 ck(a.current_field_objective().contains("visitor tray"),"visible objective directs the earned optional projection")
 a.free()
 var old=S.new();ck(old.load_case("user://switchback-before-consent.json"),"older earned fixture accepted")
 ck(not text(S.DirectorateContinuity.context(old,"deploy")).contains("emergency county oversight"),"past campaign retains earlier dialogue")
 print("MERIDIAN AFTERCARE ",n," checks / ",f," failures");quit(0 if f==0 else 1)
