extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
var checks=0
func ck(v:bool,msg:String):
 if v:checks+=1;print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func look(s,id:String)->Dictionary:
 for p in s.map_data().points:
  if p.id==id:
   if go(s,Vector2i(p.x,p.y)):return s.interact(id)
   break
 ck(false,"reachable point "+id+" in "+str(s.g.map));return {}
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to==to:return go(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false
func best(s)->String:
 var p=s.g.party[int(s.g.active)]
 var options=p.moves.filter(func(n):return s.data.moves[n].get("power",0)>0 and p.pp.get(n,s.data.moves[n].pp)>0)
 if options.is_empty():return "Guard"
 options.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
 return options[0]
func begin(s,starter:String,point:String)->bool:
 look(s,"register");ck(s.register_recruit("Marlow").ok,"register")
 look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");ck(door(s,"orientation") and s.complete_elevator(),"orientation elevator");look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"grounding");look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"file June search");ck(door(s,"lab") and s.complete_lab_intro(),"lab")
 look(s,point);ck(s.choose(starter),"partner bound")
 look(s,"training");for move in ["Observe","Reconcile","Guard"]:ck(s.action("move",move).ok,"practice "+move)
 ck(s.action("calibrate","complete").get("training_calibrated",false),"calibration completed")
 look(s,"heal");look(s,"rival")
 for i in range(35):
  if s.g.battle==null:break
  if not s.action("move",best(s)).get("ok",false):break
 ck(s.flag("rival"),"rival evaluation completed")
 look(s,"heal");ck(door(s,"operations"),"operations");look(s,"deploy")
 ck(door(s,"road"),"road");ck(door(s,"clearing"),"forest");ck(door(s,"relay"),"relay")
 return s.g.map=="relay"
func run():
 for row in [["ground","AWE-004","starter4","release","keep"],["echo","AWE-007","starter7","overpower","erase"]]:
  var s=State.new();s.set_ecology_enabled(false)
  if not begin(s,row[1],row[2]):continue
  ck(not s.flag("lastCallAccepted"),"new case initially locked")
  ck(not s.choose_last_call_route(row[0]).ok,"remote route cannot be fabricated")
  ck(look(s,"lastcall-merrin").pages.size()==3 and s.flag("lastCallAccepted"),"actual request starts emotional incident")
  ck(door(s,"listening_gorge"),"enter additional gorge level")
  ck(not s.valid_cell(Vector2i(8,10),s.map_data()) and not s.valid_cell(Vector2i(21,10),s.map_data()),"both reflected crossings initially impassable")
  ck(look(s,"lastcall-"+row[0]).message.contains("Examine"),"switch needs two actual findings")
  ck(not look(s,"lastcall-wire").is_empty() and not look(s,"lastcall-log").is_empty(),"two physical readings")
  ck(look(s,"lastcall-"+row[0]).kind=="lastCallRoute" and s.choose_last_call_route(row[0]).ok,"commit one real crossing")
  var x=8 if row[0]=="ground" else 21
  var other=21 if x==8 else 8
  ck(s.valid_cell(Vector2i(x,10),s.map_data()) and not s.valid_cell(Vector2i(other,10),s.map_data()),"route choices have distinct geometry")
  ck(not s.choose_last_call_route("echo" if row[0]=="ground" else "ground").ok,"no remote alternate activation")
  ck(go(s,Vector2i(x,10)),"walk onto committed crossing")
  var f="user://lastcall-crossing-"+row[0]+".json";ck(s.save_case(f),"save on bridge")
  var cross=State.new();ck(cross.load_case(f) and cross.position()==Vector2i(x,10) and cross.g.lastCall.route==row[0],"restore on real chosen route");s=cross
  ck(door(s,"listening_vault"),"enter distinct listening house")
  ck(look(s,"lastcall-carrier").message.contains("Read"),"cannot bypass original evidence")
  ck(not look(s,"lastcall-memory").is_empty() and not look(s,"lastcall-console").is_empty(),"original tape and feedback read")
  ck(look(s,"lastcall-carrier").kind=="battle" and s.g.battle.kind=="last_call","unique incident combat begins")
  ck(not s.action("last_call","release").ok,"no fabricated release")
  if row[3]=="release":
   var full=s.g.battle.enemy.hp
   for move in ["Observe","Guard","Reconcile","Scan Field","Guard","Reconcile"]:
    ck(s.last_call_combat().expected==move,"telegraphed "+move)
    var result=s.action("move",move);ck(result.ok and s.g.battle!=null,"actual turn "+move)
    if s.g.battle==null:break
    if move=="Observe":
     var f2="user://lastcall-battle.json";ck(s.save_case(f2),"save after actual read")
     var resumed=State.new();ck(resumed.load_case(f2) and resumed.g.battle.last_call.chain==1,"restore mid-cycle");s=resumed
   ck(s.g.battle!=null and s.last_call_combat().ready and s.g.battle.enemy.hp==full,"two successful cycles full HP")
   ck(s.action("last_call","release").get("last_call_release",false) and s.g.lastCall.outcome=="release","nonviolent release")
  else:
   var weak=s.move_details(best(s)).damage
   for i in range(36):
    if s.g.battle==null:break
    var phase=int(s.g.battle.turn)%3
    var move=best(s) if phase==2 else "Guard" if phase==1 else "Scan Field"
    ck(s.action("move",move).ok,"timed damage strategy "+move)
   ck(s.g.battle==null and s.g.lastCall.outcome=="overpower","alternative damage outcome")
  if s.g.lastCall.outcome==null:continue
  ck(not look(s,"lastcall-record").is_empty(),"quiet transmitter")
  ck(door(s,"listening_gorge") and door(s,"relay"),"actual route return")
  ck(look(s,"lastcall-merrin").kind=="lastCallChoice","Merrin asks for consent")
  var old=s.g.credits
  ck(s.finish_last_call(row[4]).ok and s.g.lastCall.reported and s.g.credits==old+35,"actual ending choice and one reward")
  ck(not s.finish_last_call(row[4]).ok and s.g.credits==old+35,"no duplicate outcome")
  var save="user://lastcall-finished-"+row[0]+".json";ck(s.save_case(save),"save incident")
  var end=State.new();ck(end.load_case(save) and end.g.lastCall.choice==row[4] and end.g.lastCall.outcome==row[3],"persistent narrative branch")
  var bad=end.g.duplicate(true);bad.lastCall.log=false
  var file=FileAccess.open("user://lastcall-forged.json",FileAccess.WRITE);file.store_string(JSON.stringify({"native_version":1,"case":bad}));file.close()
  ck(not State.new().load_case("user://lastcall-forged.json"),"invalid evidence chain rejected")
  ck(door(end,"clearing") and door(end,"road") and door(end,"motel"),"incident connects back to main case")
  look(end,"clerk");look(end,"registerClue");ck(door(end,"hall"),"main case continues")
  look(end,"broadcastClue");var reaction=look(end,"rhea-midpoint")
  ck(reaction.pages.any(func(p):return p.text.contains("Merrin")),"actual main narrative remembers distinct completed incident")

 print("LAST CALL CHECKS ",checks," FAIL ",failures);quit(1 if failures else 0)
