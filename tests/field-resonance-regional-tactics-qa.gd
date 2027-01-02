extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func place(s,area:String):
 # Existing completed native fixture has actually visited these areas;
 # control the test start at a legal doorway approach, never fabricate flags.
 s.visit(area)
 var m=s.map_data()
 for y in range(1,int(m.height)-1):
  for x in range(1,int(m.width)-1):
   if s.valid_cell(Vector2i(x,y),m) and s.point_at(Vector2i(x,y)).is_empty() and s.door_at(Vector2i(x,y)).is_empty():
    s.g.x=x;s.g.y=y;return
func fresh(area:String="")->RefCounted:
 var s=S.new()
 if not s.load_case("user://188-relay.json"):printerr("earn fixture missing");quit(2)
 s.recover()
 if not area.is_empty():place(s,area)
 return s
func start(id:String,area:String,level:int):
 var s=fresh(area);var field="Broadcast Interference" if id in ["AWE-081","AWE-090","AWE-099","AWE-100","AWE-130"] else "Threshold Intersection" if id in ["AWE-068","AWE-069","AWE-070","AWE-092"] else "Standard Environment"
 ck(s.begin_battle(id,"wild",field,false,level),"native new "+id+" encounter in "+area)
 return s
func pkey(s)->String:return "player:"+str(s.g.party[int(s.g.active)].specimen_id)
func ekey(s)->String:return "enemy:"+str(s.g.battle.enemy.combat_id)
func set_hit_seed(s,name):
 for i in range(300):
  var b=s.g.battle.duplicate(true);b.accuracy_seed=i
  if s.Rules.attack_hits(b,s.data.moves[name],{},true):s.g.battle.accuracy_seed=i;return
func guard(s)->Dictionary:return s.action("move","Guard")
func run():
 var rows=[
 ["AWE-067","alder_trail",10,"Rain Pocket"],["AWE-068","alder_habitat",14,"Rain Pocket"],["AWE-069","alder_trail",11,"Hinge Snap"],["AWE-070","alder_habitat",14,"Lock the Relation"],
 ["AWE-091","alder_trail",12,"Contradict"],["AWE-092","alder_habitat",15,"Contradict"],["AWE-081","broadcast_ridge",10,"Pulse"],["AWE-089","relay_woods",12,"Caption Trace"],
 ["AWE-090","relay_archive",14,"Caption Trace"],["AWE-099","relay_archive",13,"Mimetic Pulse"],["AWE-100","relay_assembly",16,"Mimetic Pulse"],["AWE-130","relay_assembly",15,"Standing Ovation"]]
 for row in rows:
  var s=start(row[0],row[1],row[2]);var b=s.g.battle;var before=b.duplicate(true);var plan=s.enemy_intent()
  ck(b.get("regional_tactics_revision",0)==1 and not b.has("field_site"),row[0]+" selects new ordinary regional tactics, not ritual hard gate")
  ck(plan.move==row[3],"forecast "+row[0]+" => "+str(plan.get("move",""))+" expected "+row[3])
  ck(b==before and s.enemy_intent()==plan,"forecast read-only deterministic")
  ck(s.bind_chance("Standard")>0 and s.bind_details("Standard").protocol=="Ordinary containment","ordinary binding remains possible without research")
  ck(s.save_case("user://195-active-"+row[0]+".json"),"save active regional encounter")
  var reload=S.new();ck(reload.load_case("user://195-active-"+row[0]+".json") and reload.enemy_intent()==plan,"reload preserves actual forecast")
  for m in b.enemy.moves:
   if int(s.data.moves[m].get("power",0))>0:b.enemy.pp[m]=0
  ck(s.enemy_intent().move=="Strain","depleted attacks cannot produce infinite support loop")
 var s=start("AWE-067","alder_trail",10)
 var result=guard(s)
 ck(result.ok and result.enemy_action=="support" and result.enemy_move=="Rain Pocket" and int(s.g.battle.status.enemy_guard)>0,"Rain Pocket spends real PP and establishes actual ward")
 ck(s.g.battle.enemy.pp.get("Rain Pocket",0)==7,"ward consumes PP")
 s=start("AWE-067","alder_trail",10);s.g.battle.status.suppression=2
 ck(s.enemy_intent().move!="Rain Pocket","suppression induces exposed shelter, avoids pointless ward")
 s=start("AWE-069","alder_trail",11);s.g.battle.last="Guard"
 ck(s.enemy_intent().move=="Permission Cut","Keyling reads committed Guard and uses guard break")
 s=start("AWE-070","alder_habitat",14);set_hit_seed(s,"Lock the Relation")
 result=guard(s);ck(result.ok and result.enemy_move=="Lock the Relation" and s.condition_get(s.g.battle,s.g.party[int(s.g.active)],false).get("kind")=="anchored","Locksmith genuinely anchors current partner")
 s=start("AWE-091","alder_trail",12);s.g.battle.stages[ekey(s)]={"def":-1}
 ck(s.enemy_intent().move=="Inside Out","Knurl reads its weakened stat")
 result=guard(s);ck(result.ok and result.enemy_move=="Inside Out" and int(s.g.battle.stages[ekey(s)].def)==1,"Inside Out reverses native negative stage")
 s=start("AWE-092","alder_habitat",15);s.g.battle.stages[pkey(s)]={"def":2};set_hit_seed(s,"No Outside")
 ck(s.enemy_intent().move=="No Outside","Möbiform telegraphs inversion of boosted target")
 result=guard(s);ck(result.ok and result.enemy_move=="No Outside" and int(s.g.battle.stages[pkey(s)].def)==-2,"No Outside actually reverses committed boost")
 s=start("AWE-089","relay_woods",12);set_hit_seed(s,"Caption Trace")
 result=guard(s);ck(result.ok and int(s.g.battle.status.player_mark)>0 and s.enemy_intent().move=="Living Stroke","Pagelet marks and uses authored follow-up")
 s=start("AWE-090","relay_archive",14);set_hit_seed(s,"Caption Trace")
 result=guard(s);ck(result.ok and int(s.g.battle.status.player_mark)>0 and s.enemy_intent().move=="Delete the Caption","Redactor marks then telegraphs consume-mark signature")
 s=start("AWE-099","relay_archive",13);set_hit_seed(s,"Mimetic Pulse")
 result=guard(s);ck(result.ok and int(s.g.battle.status.player_mark)>0 and s.enemy_intent().move=="Borrowed Syllable","Antennit establishes mark then borrowed syllable")
 s=start("AWE-100","relay_assembly",16);s.g.battle.stages[pkey(s)]={"def":2};set_hit_seed(s,"Dissonant Resolution")
 ck(s.enemy_intent().move=="Dissonant Resolution","Relaygon uses real counter-fortification")
 result=guard(s);ck(result.ok and not s.g.battle.stages.has(pkey(s)),"Relaygon clears committed positive stage")
 s=start("AWE-130","relay_assembly",15);set_hit_seed(s,"Standing Ovation")
 result=guard(s);ck(result.ok and result.enemy_move=="Standing Ovation" and result.enemy_type=="Memetic" and not s.deferred_get(s.g.battle,s.g.party[int(s.g.active)],false).is_empty(),"Applause actual delayed Memetic effect uses correct affinity")
 ck(s.enemy_intent().move!="Standing Ovation","pending echo cannot schedule another impact")
 s=start("AWE-081","broadcast_ridge",10);s.g.battle.turn=1
 var p=s.g.party[int(s.g.active)];var usable=s.battle_techniques(p).filter(func(x):return int(s.data.moves[x].get("power",0))>0 and s.move_details(x).allowed)
 usable.sort_custom(func(a,b):return int(s.move_details(a).damage)<int(s.move_details(b).damage))
 ck(not usable.is_empty(),"earned partner has legal damaging technique")
 if not usable.is_empty():
  var attack=str(usable[0]);s.g.battle.last=attack
  ck(s.enemy_intent().move=="False Signal" and s.enemy_intent().echo_word==attack,"Echolet announces response from prior committed choice")
  result=guard(s);ck(result.ok and result.enemy_move=="False Signal" and s.g.battle.status.player_suppression==0,"different action defeats false signal")
  s=start("AWE-081","broadcast_ridge",10);s.g.battle.turn=1;s.g.battle.last=attack
  result=s.action("move",attack)
  ck(result.ok and s.g.battle!=null and s.g.battle.status.player_suppression>0,"repeated committed phrase incurs actual suppression")
 s=start("AWE-081","broadcast_ridge",10);s.g.battle.erase("regional_tactics_revision")
 ck(s.save_case("user://195-legacy.json"),"legacy-style active encounter saves without regional revision")
 var old=S.new();ck(old.load_case("user://195-legacy.json") and not old.g.battle.has("regional_tactics_revision"),"old suspended battle never retroactively changes plan")
 s=start("AWE-081","broadcast_ridge",10);s.g.battle.regional_tactics_revision=99
 ck(not s.save_case("user://195-invalid.json"),"invalid tactical revision is rejected before save")
 print("REGIONAL TACTICS ",n," checks ",fail," failures");quit(1 if fail else 0)
