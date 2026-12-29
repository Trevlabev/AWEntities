extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i):
 var r=s.route(target)
 if r.is_empty():ck(false,"connected route "+s.g.map+" "+str(target));return false
 for d in r.steps:
  if not s.step(d.x,d.y):ck(false,"committed step "+s.g.map);return false
 return true
func door(s,to):
 var doors=s.map_data().doors.filter(func(d):return d.to==to)
 if doors.is_empty():ck(false,"door to "+to+" exists");return false
 var d=doors[0];return go(s,Vector2i(d.x,d.y)) and s.g.map==to
func look(s,id):
 var ps=s.map_data().points.filter(func(p):return p.id==id)
 if ps.is_empty():ck(false,"actual point "+id);return {}
 var p=ps[0]
 if not go(s,Vector2i(p.x,p.y)):return {}
 return s.interact(id)
func run():
 var s=State.new();s.set_ecology_enabled(false);s.choose("AWE-004");s.g.flags.training=true;s.g.flags.rival=true;s.g.flags.deployed=true;s.visit("operations");s.g.x=2;s.g.y=6
 ck(not s.enter_realm("astral").get("ok",false),"cannot teleport from arbitrary map")
 ck(door(s,"expedition"),"dedicated expedition hub separate from motel")
 ck(look(s,"realm-astral").kind=="realmLaunch","actual intentional launch")
 ck(s.enter_realm("astral").get("ok",false) and s.g.map=="astral_approach","enter dedicated Astral level")
 ck(not s.valid_cell(Vector2i(15,12),s.map_data()),"visible gap begins impassable")
 ck(s.route(Vector2i(16,3)).is_empty(),"cannot bypass lamp bridge")
 look(s,"astral-approach-west");look(s,"astral-approach-east")
 ck(s.flag("astralLamps"),"two actual approach lamps activate")
 ck(look(s,"traversal-astral-approach").kind=="traversal","real partner bridge")
 ck(s.establish_traversal("astral-approach-span","partner",0) and s.valid_cell(Vector2i(15,12),s.map_data()),"bridge changes canonical movement")
 ck(door(s,"astral"),"distinct Astral crossing zone")
 look(s,"astral-west");look(s,"astral-east")
 ck(s.flag("astralCrown") and not s.flag("astralFiled"),"both plinths open separate destination without false completion")
 ck(door(s,"astral_vault"),"third zone accessible")
 var credits=s.g.credits
 var r=look(s,"astral-heart")
 ck(r.kind=="astralHeart","actual final communication")
 ck(s.complete_astral("listen").get("ok",false) and s.flag("astralFiled") and s.g.credits==credits+40,"finish dedicated expedition once")
 ck(not s.complete_astral("listen").get("ok",false),"no repeated reward")
 ck(s.save_case("user://realm-astra.json") and State.new().load_case("user://realm-astra.json"),"Astral state restores")
 ck(door(s,"astral") and door(s,"expedition"),"Astral tether returns to hub, not motel")
 ck(look(s,"realm-dark").kind=="realmLaunch" and s.enter_realm("dark").get("ok",false) and s.g.map=="dark_street","Dark Place independent launch")
 ck(s.route(Vector2i(16,3)).is_empty(),"station route requires actual clues")
 look(s,"dark-phone");look(s,"dark-ticket")
 ck(s.flag("darkStreetCleared") and door(s,"dark_station"),"phone and ticket establish station route")
 look(s,"dark-board");look(s,"dark-june")
 ck(s.flag("darkStationCleared") and door(s,"dark_platform"),"real station conversation unlocks platform")
 look(s,"dark-signal");r=look(s,"dark-speaker")
 ck(r.kind=="darkResolution","actual final choice between noncombat and confrontation")
 var c=s.g.credits
 ck(s.resolve_dark("silence").get("ok",false) and s.flag("darkFiled") and s.g.credits==c+35,"resolve by disconnecting carrier")
 ck(not s.resolve_dark("silence").get("ok",false),"one resolution")
 ck(s.save_case("user://dark-final.json") and State.new().load_case("user://dark-final.json"),"Dark Place state restores")
 ck(not s.point_available("dark-june-platform"),"rescued June leaves the platform")
 ck(door(s,"dark_station"),"return through Waiting Room")
 ck(not s.point_available("dark-june"),"rescued June no longer waits at station")
 var quiet_board=look(s,"dark-board")
 ck(quiet_board.kind=="dialogue" and str(quiet_board.pages).contains("CANCELLED"),"station board reflects resolved story")
 ck(door(s,"dark_street"),"return through Last Street")
 ck(not s.point_available("dark-june-street"),"rescued June no longer repeats street dialogue")
 var quiet_phone=look(s,"dark-phone")
 ck(quiet_phone.kind=="dialogue" and not str(quiet_phone.pages).contains("Platform three. Last departure"),"telephone no longer plays the false announcement")
 ck(door(s,"expedition"),"separate level has actual return route")
 ck(look(s,"realm-june-return").kind=="dialogue" and s.flag("darkReunited"),"June physically returns and reunites at hub")
 ck(not s.flag("certification"),"optional realms do not fabricate main completion")
 # Test battle alternative independently, preserving real lifecycle and reward.
 var q=State.new();q.set_ecology_enabled(false);q.choose("AWE-004");q.g.flags.deployed=true;q.visit("expedition");q.g.x=18;q.g.y=6
 ck(q.enter_realm("dark").ok,"independent Dark Place entry")
 look(q,"dark-phone");look(q,"dark-ticket");door(q,"dark_station");look(q,"dark-board");look(q,"dark-june");door(q,"dark_platform");look(q,"dark-speaker")
 ck(not q.resolve_dark("silence").ok,"cannot cut untraced wire")
 ck(q.resolve_dark("confront").ok and q.g.battle.kind=="dark_guardian","real alternate guardian encounter")
 ck(q.save_case("user://guardian-pending.json") and State.new().load_case("user://guardian-pending.json"),"pending guardian persists")
 q.g.battle.enemy.hp=1
 var active=q.g.party[q.g.active];var move="Strike"
 for candidate in active.moves:
  if q.data.moves[candidate].get("power",0)>0:move=candidate;break
 var outcome=q.action("move",move,0.0)
 ck(outcome.get("reborn",false) and q.g.battle!=null and not q.flag("darkFiled"),"first apparent defeat recomposes Broadcastor")
 q.g.battle.enemy.hp=1;outcome=q.action("move",move,0.0)
 ck(outcome.get("won",false) and q.flag("darkFiled") and q.g.realmChoices.dark=="confront","authoritative combat victory resolves Dark Place")
 ck(q.save_case("user://guardian-confront.json") and State.new().load_case("user://guardian-confront.json"),"combat resolution restores")
 quit(1 if fails else 0)
