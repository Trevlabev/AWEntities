extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0;var bad=0
func ck(ok:bool,m:String):
 n+=1
 if ok:print("PASS ",m)
 else:bad+=1;push_error(m)
func _initialize():call_deferred("run")
func run():
 var s=S.new()
 ck(s.load_case("user://legacy-deadair-sight.json"),"earned old regional sighting loads")
 ck(s.g.ecology.regions.relay_assembly.spawn==null,"deprecated resident no longer generated or visible")
 ck(s.g.ecology.regions.relay_assembly.observed.has("AWE-038"),"old observation preserved")
 var b=S.new();ck(b.load_case("user://legacy-deadair-battle.json"),"earned suspended old encounter loads")
 ck(b.g.battle!=null and b.g.battle.enemy.id=="AWE-038","old opponent preserved")
 if b.g.battle!=null:ck(b.action("retreat","",0.0).get("ok",false) and b.habitat_point().is_empty(),"retreat does not regenerate obsolete local resident")
 var c=S.new();ck(c.load_case("user://morrowcall-qa-ended.json"),"earned final chapter record loads")
 ck(c.g.deadAirChapter.relay.phase=="closed","actual closure")
 ck(c.active_habitat_profile("broadcast_ridge").entries.any(func(e):return e.species=="AWE-099"),"post-closure Antennit")
 ck(c.active_habitat_profile("relay_assembly").entries.any(func(e):return e.species=="AWE-100"),"post-closure Relaygon")
 print("LEGACY MEMETIC ",n-bad,"/",n);quit(int(bad>0))
