extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0;var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS "+msg)
 else:failures+=1;push_error(msg)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://chapter-before-dark.json"),"earned Astral return")
 app.start_case();await process_frame
 ck(go(app.state,"training"),"walk to existing Vale station")
 var prior=app.state.g.duplicate(true)
 app.interact_world("training");await process_frame
 var offer=app.layer.find_child("TrainerTrialOffer",true,false)
 ck(offer!=null and "SPAR" in offer.text,"actual contextual practice button")
 if offer==null:quit(1);return
 ck(app.state.g==prior,"viewing offer does not mutate case")
 offer.pressed.emit();await process_frame
 ck(app.layer.name=="BureauSpeakerDialogue","actual Vale dialogue before match")
 for i in range(5):
  if app.layer.name=="SceneChoice":break
  app.advance_page();await process_frame
 ck(app.layer.name=="SceneChoice","explicit consent before battle")
 var no=app.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="NOT YET")
 if not no.is_empty():no[0].pressed.emit();await process_frame
 ck(app.state.g==prior and app.layer.find_child("TrainerTrialOffer",true,false)!=null,"decline safe and offer retained")
 app.layer.find_child("TrainerTrialOffer",true,false).pressed.emit();await process_frame
 for i in range(5):
  if app.layer.name=="SceneChoice":break
  app.advance_page();await process_frame
 var yes=app.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="BEGIN MATCH")
 ck(yes.size()==1,"actual Match button")
 if yes.is_empty():quit(1);return
 yes[0].pressed.emit();await process_frame
 ck(app.state.g.battle!=null and app.state.g.battle.trainer_trial=="vale_astral","native battle commits through UI")
 ck(app.battle_layer.find_child("EncounterHeader",true,false).text.begins_with("VALE"),"battle header identifies correct opponent")
 var saved=S.new();ck(saved.load_case() and saved.g.battle.trainer_trial=="vale_astral","actual UI writes resumable active battle")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("TRAINER CIRCUIT UI ",n-failures,"/",n);quit(int(failures>0))
