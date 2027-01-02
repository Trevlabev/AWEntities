extends SceneTree
var passes=0
var failures=0
func ck(ok:bool,desc:String):
 if ok:passes+=1;print("PASS ",desc)
 else:failures+=1;printerr("FAIL ",desc)
func _initialize():call_deferred("run")
func run():
 var a=OS.get_cmdline_user_args()
 if a.size()<1:quit(2);return
 if a.size()>1:ck(ProjectSettings.load_resource_pack(a[1],true),"candidate overlay loaded")
 var S=load("res://scripts/State.gd")
 var s=S.new()
 ck(s.has_method("fast_travel_status") and s.has_method("fast_travel_destinations") and s.has_method("commit_fast_travel"),"native travel API exposed")
 if failures:quit(1);return
 s.new_case()
 ck(not s.fast_travel_status().ok and s.fast_travel_destinations().is_empty(),"fresh recruit cannot travel")
 ck(not s.commit_fast_travel("motel","user://transit-qa.json").ok,"fresh recruit cannot bypass orientation")
 ck(s.load_case(a[0]+"/exemplar-pending-AWE-001.json"),"load earned genuine post-return pending save")
 ck(not s.fast_travel_status().ok,"pending cosmological witness cannot be bypassed")
 var snapshot=s.g.duplicate(true)
 ck(not s.commit_fast_travel("motel","user://transit-qa.json").ok and s.g==snapshot,"pending incident unchanged")
 ck(s.load_case(a[0]+"/exemplar-alder-posted.json"),"load earned surveying save")
 ck(s.fast_travel_status().ok,"stable surveyed hub enables network")
 var unlocked=s.fast_travel_destinations().map(func(d):return d.id)
 ck(unlocked.has("operations") and unlocked.has("motel") and unlocked.has("alder_square"),"visited authorized hubs are listed")
 ck(not unlocked.has("broadcast_ridge") and not unlocked.has("dark_street"),"unvisited and unstable realm hubs absent")
 snapshot=s.g.duplicate(true)
 ck(not s.commit_fast_travel("broadcast_ridge","user://transit-qa.json").ok and s.g==snapshot,"unvisited destination refused atomically")
 ck(not s.commit_fast_travel("dark_street","user://transit-qa.json").ok and s.g==snapshot,"realm destination refused")
 ck(not s.commit_fast_travel("alder_town","user://transit-qa.json").ok and s.g==snapshot,"same hub refused")
 ck(not s.commit_fast_travel("operations","user://missing-transit-test-directory/save.json").ok and s.g==snapshot,"failed write rolls back native location and records")
 var old_steps=s.g.steps
 var old_party=s.g.party.duplicate(true)
 var old_visited=s.g.visited.duplicate()
 var old_alder=s.g.alderBasin.duplicate(true)
 var old_interference=s.g.interference.duplicate(true)
 ck(s.commit_fast_travel("operations","user://transit-qa.json").ok,"native travel commits from Alder to headquarters")
 ck(s.g.map=="operations" and s.valid_cell(s.position(),s.map_data()) and s.door_at(s.position()).is_empty() and s.point_at(s.position()).is_empty(),"safe walkable arrival")
 ck(s.g.steps==old_steps and s.g.party==old_party and s.g.visited==old_visited and s.g.alderBasin==old_alder and s.g.interference==old_interference,"travel grants no progression, steps, health or discoveries")
 ck(s.load_case("user://transit-qa.json") and s.g.map=="operations","reload persisted arrival")
 ck(s.commit_fast_travel("alder_town","user://transit-qa.json").ok and s.g.map=="alder_town","return to visited authorized field hub")
 s.g.battle={}
 ck(not s.fast_travel_status().ok,"battle prevents fast travel")
 s.g.battle=null
 s.g.map="dark_street"
 ck(not s.fast_travel_status().ok,"unstable realm has no transit")
 print("FAST TRAVEL NATIVE ",passes," passed / ",failures," failed")
 quit(int(failures>0))
