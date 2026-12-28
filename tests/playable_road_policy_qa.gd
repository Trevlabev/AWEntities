extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func _initialize():call_deferred("run")
func setup(starter:String,point:String,mode:String,old=false)->State:
 var s=State.new();s.choose(starter);s.set_difficulty(mode);s.g.flags.deployed=true;s.visit("road")
 var p=s.map_data().points.filter(func(q):return q.id==point)[0]
 for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  var c=Vector2i(p.x,p.y)+d
  if s.valid_cell(c,s.map_data()) and s.point_at(c).is_empty() and s.door_at(c).is_empty():s.g.x=c.x;s.g.y=c.y;break
 s.interact(point)
 if old:s.g.battle.erase("field_site")
 return s
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func run():
 var results={}
 for mode in ["Narrative","Standard","Operational","Critical"]:
  var result={"legacy_wins":0,"authored_greedy_wins":0,"legacy_turns":0,"authored_turns":0,"tactical_bindings":0,"tactical_turns":0}
  for starter in ["AWE-001","AWE-004","AWE-007"]:
   for point in ["wild10","wild13","wild37","wild28"]:
    for old in [true,false]:
     var s=setup(starter,point,mode,old);var win=false
     for i in range(25):
      if s.g.battle==null:break
      var p=s.g.party[int(s.g.active)]
      var options=p.moves.filter(func(n):return s.data.moves[n].get("power",0)>0 and s.move_details(n).allowed)
      if options.is_empty():break
      options.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
      var r=s.action("move",options[0]);result["legacy_turns" if old else "authored_turns"]+=1
      if r.get("won",false):result["legacy_wins" if old else "authored_greedy_wins"]+=1;win=true;break
    var tactical=setup(starter,point,mode)
    var moves={"wild10":["Observe","Reconcile"],"wild13":["Scan Field"],"wild37":["Observe","Disrupt"],"wild28":["Guard"]}[point]
    for move in moves:
     if tactical.g.battle!=null:tactical.action("move",move);result.tactical_turns+=1
    if tactical.g.battle!=null:
     var anchor={"wild10":"Material","wild13":"Material","wild37":"Isolation","wild28":"Standard"}[point]
     var r=tactical.action("bind",anchor,.999)
     if r.get("bound",false):result.tactical_bindings+=1
    ck(tactical.g.party.size()==2,mode+" "+starter+" "+point+" valid tactical path")
  results[mode]=result
 print("RESULTS ",JSON.stringify(results))
 ck(results.Standard.authored_greedy_wins<results.Standard.legacy_wins or results.Standard.authored_turns>results.Standard.legacy_turns,"authored encounters alter damage-race outcomes")
 quit(1 if failures else 0)
