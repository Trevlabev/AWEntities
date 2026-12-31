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
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to!=to or not s.door_open(d):continue
  var r=s.route(Vector2i(d.x,d.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==to
 return false
func fight(s)->Dictionary:
 var r={}
 for i in range(65):
  if s.g.battle==null:return r
  var p=s.g.party[int(s.g.active)]
  var best="";var damage=-1
  for move in s.battle_techniques(p):
   var d=s.move_details(move)
   if d.get("allowed",false) and int(d.get("damage",0))>damage and int(d.get("power",0))>0:best=move;damage=int(d.damage)
  if p.hp<int(p.maxHp*.45) and s.supply_details("salve",int(s.g.active)).usable:r=s.action("item","salve",0)
  else:r=s.action("move",best if not best.is_empty() else "Guard",0)
  if not r.get("ok",false):return r
 return r
func run():
 # Fresh identity contract for all starters with no player ownership mutation.
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  var f=S.new()
  ck(f.choose(starter),"starter selected "+starter)
  var a=S.TrainerCircuit.assignment(f.g,f.data)
  ck(a.player==starter and a.rhea!=a.player and a.vale!=a.player and a.rhea!=a.vale,"all three partners distinct "+starter)
  ck(f.g.party.size()==1 and f.g.reserve.is_empty() and f.g.party[0].id==starter,"NPC partners never put into player's roster")
  ck(S.TrainerCircuit.latest(f.g,"vale").is_empty(),"untrained recruits cannot enter circuit")
 # Actual older legitimate Episode Zero saves, not fabricated progression.
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  var s=S.new()
  ck(s.load_case("user://episode-zero-qualified-"+starter+".json"),"old earned save restored "+starter)
  var a=S.TrainerCircuit.assignment(s.g,s.data)
  ck(a.player==starter and a.rhea!=a.vale,"restored original starter family")
  ck(go(s,"rhea-closing"),"real Rhea contact in operations")
  var offer=s.trainer_offer("rhea-closing")
  ck(offer.get("id","")=="rhea_return","Rhea's post-reunion challenge")
  if offer.is_empty():continue
  var roster=S.TrainerCircuit.roster(s,offer)
  ck(roster.size()==3 and roster[0][0]==s.Progression.family(s.data,a.rhea).forms[1],"Rhea evolves her original partner and grows her team")
  ck(not s.begin_trainer_trial("rhea-closing","vale_astral"),"wrong challenge rejected")
  s.recover();ck(s.begin_trainer_trial("rhea-closing",offer.id),"starts actual supervised battle")
  ck(s.g.battle.trainer and s.g.battle.opponent_count==3 and s.g.battle.enemy.id==roster[0][0],"actual three-partner battle queue")
  ck(not s.action("bind","Standard",0).ok,"opponents cannot be bound")
  var path="user://trainer-return-"+starter+".json";ck(s.save_case(path),"save active trainer battle")
  var resumed=S.new();ck(resumed.load_case(path) and resumed.g.battle.get("trainer_trial","")==offer.id,"active trainer battle restored")
  # Deliberately play out the actual encounter. Both outcomes preserve the main case.
  var prior=s.g.flags.duplicate();var result=fight(resumed)
  ck(resumed.g.battle==null,"ordinary action loop reaches outcome "+starter)
  ck(resumed.flag("darkReunited") and resumed.g.liminalChapter.debrief,"no story regression")
  ck(resumed.g.flags.get("trainer_rhea_return",false)==result.get("won",false),"completion only on victory")
  if result.get("lost",false):
   ck(resumed.g.map=="operations" and not resumed.trainer_offer("rhea-closing").is_empty(),"loss remains in place with retry")
  else:
   ck(resumed.trainer_offer("rhea-closing").is_empty(),"won trial no duplicate reward")
  ck(resumed.g.flags.get("rivalRematch",false)==prior.get("rivalRematch",false),"legacy rematch authority is independent")
 # Real post-astral save, actual door and existing Vale contact.
 var v=S.new()
 ck(v.load_case("user://chapter-before-dark.json"),"earned Astral return save")
 ck(go(v,"training"),"actual Vale research station")
 var trial=v.trainer_offer("training")
 ck(trial.get("id","")=="vale_astral","Vale challenge after Astral return")
 if not trial.is_empty():
  var roster=S.TrainerCircuit.roster(v,trial);var a=S.TrainerCircuit.assignment(v.g,v.data)
  ck(roster.size()==2 and roster[0][0]==v.Progression.family(v.data,a.vale).forms[1],"Vale has third starter's evolved form")
  v.recover();ck(v.begin_trainer_trial("training",trial.id),"actual Vale encounter")
  ck(v.g.battle.enemy.id==roster[0][0] and v.g.battle.trainer_trial==trial.id,"correct trainer roster")
  ck(v.save_case("user://vale-trainer-active.json"),"save Vale's active match")
  var w=S.new();ck(w.load_case("user://vale-trainer-active.json") and w.TrainerCircuit.owner(w.g.battle)=="Vale","save preserves Vale identity")
  var outcome=fight(w)
  ck(w.g.battle==null and w.g.returnSpine.returned,"actual Vale fight resolved without changing narrative")
  ck(w.g.flags.get("trainer_vale_astral",false)==outcome.get("won",false),"Vale win-only result")
 # Actual first Rhea evaluation (from a legitimate pre-evaluation record), then Vale's solo offer.
 var e=S.new();ck(e.load_case("user://chapter-before-rhea.json"),"earned compatibility fixture")
 ck(go(e,"rival"),"Rhea's original contact")
 var intro=e.interact("rival")
 ck(intro.get("kind","")=="battle" and intro.pages.any(func(p):return "Vale took " in str(p.text)),"Rhea visibly confirms the other starter assignment")
 if e.g.battle!=null:fight(e)
 ck(e.flag("rival") and go(e,"training"),"opening Rhea evaluation completed, return to Vale")
 var early_trial=e.trainer_offer("training")
 ck(early_trial.get("id","")=="vale_early","Vale's first solo challenge appears before deployment")
 if not early_trial.is_empty():
  e.recover();ck(e.begin_trainer_trial("training",early_trial.id),"starts Vale's single-partner match")
  ck(e.g.battle.enemy.id==e.g.valePartner and e.g.battle.opponent_count==1,"actual third starter in battle")
  ck(e.save_case("user://vale-first-active.json"),"solo challenge save")
  var solo=S.new();ck(solo.load_case("user://vale-first-active.json"),"solo challenge reload")
  var outcome=fight(solo)
  ck(solo.g.battle==null and solo.flag("rival") and solo.g.map=="lab","solo match resolves without blocking story")
  ck(solo.g.flags.get("trainer_vale_early",false)==outcome.get("won",false),"solo outcome independent")
 # Each earned Relay 06 conclusion gives the newest Rhea and Vale offers, not stale ones.
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  var late=S.new()
  ck(late.load_case("user://finale-"+starter+".json") and late.g.deadAirChapter.relay.phase=="closed","earned Dead Air completion "+starter)
  ck(go(late,"rhea-closing"),"post-Relay Rhea contact")
  var last=late.trainer_offer("rhea-closing")
  ck(last.get("id","")=="rhea_relay","late Rhea challenge replaces earlier offer")
  if not last.is_empty():
   var roster=S.TrainerCircuit.roster(late,last);ck(roster.size()==4 and roster[0][1]==15,"four-partner final Rhea roster")
   late.recover();ck(late.begin_trainer_trial("rhea-closing",last.id),"real final Rhea challenge begins")
   ck(late.save_case("user://relay-trainer-"+starter+".json"),"late active battle preserved")
   var reload=S.new();ck(reload.load_case("user://relay-trainer-"+starter+".json") and reload.g.battle.opponent_count==4,"four-partner reload")
   var outcome=fight(reload);ck(reload.g.battle==null and reload.g.deadAirChapter.relay.phase=="closed","late challenge resolves without modifying finale")
  var after=S.new();after.load_case("user://finale-"+starter+".json")
  ck(door(after,"lab") and go(after,"training"),"return to Vale after Alder/Relay")
  var vale=after.trainer_offer("training")
  ck(vale.get("id","")=="vale_alder","latest Vale challenge unlocked")
  if not vale.is_empty():
   var roster=S.TrainerCircuit.roster(after,vale)
   ck(roster.size()==3 and roster[0][1]==14 and after.data.entities[roster[0][0]].stage==2,"Vale's final starter form and full three-partner team")
 print("TRAINER CIRCUIT ",n-failures,"/",n);quit(int(failures>0))
