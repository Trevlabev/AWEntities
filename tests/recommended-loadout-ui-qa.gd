extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(v:bool,why:String):
 checks+=1
 if v:print("PASS ",why)
 else:fails+=1;push_error(why)
func _initialize():call_deferred("run")
func run():
 var s=S.new()
 ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"earned completed campaign party restored")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.state=s;m.start_case();m.reduced_scene_motion=true;await process_frame
 var u=s.g.party[0];var before=u.duplicate(true)
 m.show_partner_details(0,false);await process_frame
 var rec=m.layer.get_node_or_null("RecommendedLoadout")
 ck(rec is Button and not rec.disabled,"recommendation reachable in actual partner profile")
 if not rec is Button:quit(1);return
 rec.pressed.emit();await process_frame
 ck(m.layer.name=="RecommendedTechniqueLoadout" and u==before,"preview keeps player-selected loadout unchanged")
 var suggested=S.Progression.recommended_equipped(s.data,u)
 ck(suggested.size()<=4 and suggested.all(func(n):return u.moves.has(n)),"recommendation contains already learned techniques only")
 var apply=m.layer.find_children("*","Button",true,false).filter(func(q):return q.text=="APPLY")
 if apply.is_empty():ck(false,"apply control");quit(1);return
 apply[0].pressed.emit();await process_frame
 ck(u.equipped_moves==suggested and u.moves==before.moves and u.pp==before.pp and u.hp==before.hp and u.level==before.level,"explicit commit preserves learned library PP HP XP and level")
 var restored=S.new()
 ck(restored.load_case() and restored.g.party[0].equipped_moves==suggested,"new player-confirmed kit persists")
 var simulated=s.unit("AWE-010",10)
 var recommended=S.Progression.recommended_equipped(s.data,simulated)
 ck(recommended.has("Chromatic Sweep") and recommended.any(func(n):return n!="Strike" and n!="Disrupt" and n!="Ink Lash" and n!="Chromatic Sweep"),"experienced nonstarter kit includes role-specific tactical repertoire")
 var new_unit=s.owned_unit("AWE-010",10)
 ck(new_unit.equipped_moves==recommended and S.Progression.valid_equipped(s.data,new_unit),"new nonstarter specimen starts with real usable role-based kit")
 print("RECOMMENDED LOADOUT UI ",checks," checks / ",fails," failures")
 quit(int(fails>0))
