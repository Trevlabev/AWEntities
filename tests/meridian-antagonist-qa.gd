extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func near(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,target:String)->bool:
 for d in s.map_data().doors:
  if d.to!=target:continue
  var route=s.route(Vector2i(d.x,d.y))
  if route.is_empty():return false
  for step in route.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==target
 return false
func rao_pages(rows:Array)->Array:return rows.filter(func(p):return str(p.get("role",""))=="rao")
func joined(rows:Array)->String:return " ".join(rows.map(func(p):return str(p.get("text",""))))
func face(app,row:Dictionary)->void:
 app.show_pages([row],func():pass);await process_frame
 var portrait=app.layer.find_child("ConversationPortrait",true,false) as TextureRect
 ck(portrait!=null and portrait.texture!=null and portrait.texture.resource_path=="res://assets/vitality/expressions/rao-"+str(row.vitalityBeat)+".webp","Actual Rao dialogue displays "+str(row.vitalityBeat))
func run():
 var s=State.new()
 ck(s.load_case("user://return-heart-exit.json") and s.return_from_heart().ok,"earned Astral return")
 ck(near(s,"return-switch") and s.save_case("user://meridian-before-contact.json"),"actual walk to Return Switch; reusable pre-contact save")
 var offer=s.interact("return-switch")
 ck(offer.get("kind","")=="liminalAstralReturn","mandatory Meridian scene reached naturally")
 var rows=offer.pages;var rao=rao_pages(rows)
 ck(rao.size()==6 and "I want access to it" in joined(rao) and "Meridian will build its own threshold" in joined(rao),"Rao has specific competing objective and independent response")
 ck("patients we cannot help" in joined(rao) and "signed the stop order" in joined(rao),"credible research motive and caution survive")
 ck("The switch stays here" in joined(rows) and "proof of concept" in joined(rows),"Mercer will not bargain with June's safety")
 ck(rows.filter(func(p):return p.get("meridian_trace",false)).size()==1 and rows.filter(func(p):return p.get("crisis_sequence","")=="independent").size()==1,"existing independent visual proof and cinema remain")
 var before=s.g.duplicate(true);var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame;app.reduced_scene_motion=true
 for row in rao:await face(app,row)
 ck(s.g==before,"portrait playback preserves native case")
 ck(s.acknowledge_liminal("astral_return"),"existing post-dialogue acknowledgement")
 ck(near(s,"vestigia-packet-correspondence"),"physically reach existing Meridian correspondence")
 var record=s.interact("vestigia-packet-correspondence")
 ck(s.g.observations.has("vestigia-vst-r08"),"existing collectible is recovered")
 var spec=State.VESTIGIA_RECORDS["vestigia-vst-r08"]
 ck("exclusive Directorate custody" in spec.public_body and "not been approved" in spec.public_body,"correspondence documents the real dispute without falsely authorizing transfer")
 ck(s.load_case("user://fabula-optional-complete.json") and State.EpisodeConclusion.ready(s),"earned June rescued and actual return slip")
 app.start_case();await process_frame
 before=s.g.duplicate(true);rows=State.EpisodeConclusion.pages(s);rao=rao_pages(rows)
 ck("whoever it names" in joined(rao) and "oversight board" in joined(rao) and "not the name" in joined(rows),"renewed pressure after genuine rescue; privacy protected")
 for row in rao:await face(app,row)
 ck(s.g==before,"return slide preserves case")
 var e=s.interference_postcredits("user://rao-crisis-proof.json")
 ck(e.get("id")=="INT-10","native post-credits crisis commits")
 rao=rao_pages(State.Interference.pages(s,e))
 ck(rao.size()==1 and "with or without" in joined(rao),"physical crisis escalates Meridian's agenda")
 for row in rao:await face(app,row)
 var ord=State.new()
 ck(ord.load_case("user://ordinary-hours-test.json") and ord.g.ordinaryHours.phase=="closed","earned Ordinary Hours outcome")
 ck(door(ord,"orientation") if ord.g.map=="reception" else true,"real passage toward lab")
 ck(door(ord,"lab") if ord.g.map=="orientation" else true,"real entrance to lab")
 ck(near(ord,"ordinary-lab"),"walk to actual optional Meridian contact")
 before=ord.g.duplicate(true)
 var call=ord.ordinary_hours_action("ordinary-lab","rao","user://rao-ordinary-proof.json")
 ck(call.ok and "build our own panel" in joined(call.pages) and "Respect her refusal" in joined(call.pages),"actual contact presses commercial agenda while respecting patient's refusal")
 ck(ord.g==before and "No records have been transferred" in call.message,"optional discussion does not fabricate transfer or consent")
 app.state=ord;app.start_case();await process_frame
 for row in rao_pages(call.pages):await face(app,row)
 app.queue_free();await process_frame
 print("MERIDIAN ANTAGONIST ",checks-fails,"/",checks)
 quit(1 if fails else 0)
