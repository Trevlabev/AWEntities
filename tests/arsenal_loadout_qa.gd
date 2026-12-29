extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 ck(s.load_case(OS.get_environment("EARNED")),"exact 0.70 earned nonstarter restored")
 var u=s.g.party[0]
 ck(u.equipped_moves.size()<=4,"legacy technique library migration has max four")
 if s.manifestation_details(0).ready:ck(s.manifest_partner(0).ok,"earned starter manifestation for learning fixture")
 var un=s.g.party[0];var legal=un.moves.filter(func(n):return not n in State.Progression.PROCEDURES)
 print("library ",legal," equipped ",un.equipped_moves)
 var unused=legal.filter(func(x):return not un.equipped_moves.has(x))
 ck(not unused.is_empty(),"there are more learned techniques than prepared slots")
 if unused.is_empty():quit(1);return
 var incoming=str(unused[0]);var replaced=str(un.equipped_moves.back())
 # Test-only set legitimate existing depleted PP level (no gain from equip).
 un.pp[incoming]=0
 var old_pp=un.pp.duplicate(true);var old_library=un.moves.duplicate()
 ck(s.equip_technique(0,false,incoming,replaced,"user://loadout-qa.json").ok,"State commits legal out-of-battle change")
 ck(un.equipped_moves.has(incoming) and not un.equipped_moves.has(replaced),"selected loadout changes, old technique remains learned")
 ck(un.pp==old_pp and un.moves==old_library,"equipping neither refills PP nor forgets a move")
 var restored=State.new();ck(restored.load_case("user://loadout-qa.json"),"loadout restoration")
 ck(restored.g.party[0].equipped_moves==un.equipped_moves and restored.g.party[0].pp[incoming]==0,"equipped and depleted PP persist")
 ck(not restored.equip_technique(0,false,"invented","", "user://loadout-qa.json").ok,"unknown technique rejected")
 ck(restored.begin_battle("AWE-016","wild","Standard Environment",false),"new native encounter")
 ck(not restored.move_details(replaced).allowed and not restored.action("move",replaced).ok,"unequipped action not permitted by engine")
 ck(not restored.move_details(incoming).allowed and not restored.action("move",incoming).ok,"depleted equipped technique not permitted")
 ck(not restored.equip_technique(0,false,replaced,incoming,"user://loadout-qa.json").ok,"cannot reequip midcombat")
 print("ARSENAL ",checks," checks / ",fails," failures");quit(1 if fails else 0)
