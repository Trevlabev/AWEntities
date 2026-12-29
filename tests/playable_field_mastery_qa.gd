extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func setup(site:Array,mode:String,starter="AWE-004")->State:
 var s=State.new();s.choose(starter);s.set_difficulty(mode);s.g.flags.deployed=true;s.visit(site[0])
 var p=s.map_data().points.filter(func(x):return x.id==site[1])[0]
 for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  var c=Vector2i(p.x,p.y)+d
  if s.valid_cell(c,s.map_data()) and s.point_at(c).is_empty() and s.door_at(c).is_empty():s.g.x=c.x;s.g.y=c.y;break
 if site==["motel","wild61"]:
  # The current payphone is a direct ritual. Preserve this exact pre-migration
  # authored encounter as an in-progress legacy compatibility fixture.
  ck(s.begin_battle("AWE-061","wild","Standard Environment",false),"legacy Ringring encounter restored")
  s.g.battle.field_site="motel:wild61";s.g.battle.field_rules=2
 else:ck(s.interact(site[1]).get("kind")=="battle","actual "+str(site)+" approach")
 return s
func run():
 var site=["road","wild10"]
 var standard=setup(site,"Standard");var operational=setup(site,"Operational");var critical=setup(site,"Critical")
 ck(standard.g.battle.get("field_rules")==2,"new versioned field rules")
 ck(standard.enemy_intent().kind=="attack" and operational.enemy_intent().kind=="ward","Operational forecasts outline defense rather than Standard attack")
 ck(critical.enemy_intent().kind=="ward","Critical begins with same readable ward")
 var r=operational.action("move","Observe")
 ck(r.enemy_action=="ward_blocked" and operational.g.battle.status.enemy_guard==0,"observation counters announced outline ward")
 # Committed repetition changes the NEXT forecast, not the current response.
 critical.action("move","Observe");critical.action("move","Reconcile")
 critical.action("move","Strike")
 if critical.g.battle!=null:critical.action("move","Strike")
 if critical.g.battle!=null:
  ck(critical.enemy_intent().kind=="reframe","Critical repeated attack announces displaced outline")
  var copy=critical.g.battle.duplicate(true);critical.enemy_intent();ck(copy==critical.g.battle,"forecast read-only")
  r=critical.action("move","Observe");ck(r.enemy_action=="reframe_blocked" and critical.g.battle.observed,"Observe preserves documented outline")
 else:ck(false,"critical trace survives representative repetition")
 var q=setup(["road","wild13"],"Critical");q.action("move","Scan Field");q.action("move","Strike");if q.g.battle!=null:q.action("move","Strike")
 if q.g.battle!=null:
  ck(q.enemy_intent().kind=="reconnect","Critical colony announces network reconnection")
  r=q.action("move","Scan Field");ck(r.enemy_action=="reconnect_blocked" and q.g.battle.scanned,"scan prevents reconnected roots")
 else:ck(false,"critical colony survives representative repetition")
 # A counter that the player ignores must actually change the next state.
 var ignored=setup(site,"Critical");ignored.action("move","Observe");ignored.action("move","Reconcile");ignored.action("move","Strike");if ignored.g.battle!=null:ignored.action("move","Strike")
 if ignored.g.battle!=null:
  r=ignored.action("move","Guard");ck(r.enemy_action=="reframe" and not ignored.g.battle.observed and not ignored.protocol_ready(),"ignored outline forecast closes the binding window")
  ignored.action("move","Observe");ignored.action("move","Reconcile");ck(ignored.protocol_ready(),"correct tools reestablish the window")
 var colony=setup(["road","wild13"],"Critical");colony.action("move","Scan Field");colony.action("move","Strike");if colony.g.battle!=null:colony.action("move","Strike")
 if colony.g.battle!=null:
  r=colony.action("move","Reconcile");ck(r.enemy_action=="reconnect" and not colony.g.battle.scanned and not colony.protocol_ready(),"ignored root forecast changes actual field state")
  colony.action("move","Scan Field");ck(colony.protocol_ready(),"scan reopens binding after reconnection")
 # Repeated damaging moves cause a Critical response; utility repetition does not.
 var ring=setup(["motel","wild61"],"Critical");ring.action("move","Observe");ring.action("move","Observe");ck(ring.protocol_ready() and ring.enemy_intent().kind=="settle","same harmless procedure answers the Ringring")
 var saved="user://field-mastery-revised.json";ck(ring.save_case(saved),"versioned new encounter saved");var resumed=State.new();ck(resumed.load_case(saved) and resumed.enemy_intent()==ring.enemy_intent() and resumed.bind_chance("Material")==1.0,"new field forecast and binding window restored")
 var forged=ring.g.duplicate(true);forged.battle.field_rules=99;ck(not ring.stage_portable_record(JSON.stringify({"native_version":1,"case":forged}).to_utf8_buffer()).ok,"unknown field rules rejected")
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  for mode in ["Narrative","Standard","Operational","Critical"]:
   for row in [[["motel","wild61"],["Observe","Observe"],"Material"],[["hall","wild22"],["Observe"],"Dimensional"],[["thirteen","wild125"],["Guard","Reconcile"],"Dimensional"]]:
    var s=setup(row[0],mode,starter)
    for move in row[1]:
     if s.g.battle!=null:s.action("move",move)
    ck(s.g.battle!=null and s.protocol_ready() and s.bind_chance(row[2])==1.0,"authored non-damage procedure "+str(row[0])+" "+mode+" "+starter)
    if s.g.battle!=null:
     r=s.action("bind",row[2],.999);ck(r.get("bound",false) and s.g.party.size()==2,"stable relation enters party")
 # Prior in-progress authored battle uses unchanged rules.
 var old=setup(site,"Operational");old.g.battle.erase("field_rules")
 ck(old.enemy_intent().kind=="attack","existing field battle retains legacy forecast")
 var path="user://field-mastery-old.json";ck(old.save_case(path),"old encounter save");var loaded=State.new();ck(loaded.load_case(path) and loaded.enemy_intent()==old.enemy_intent(),"old encounter forecast survives restore")
 print("FIELD MASTERY FAILURES ",failures);quit(1 if failures else 0)
