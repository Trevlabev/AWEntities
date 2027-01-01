extends SceneTree
const S=preload("res://scripts/State.gd")
var failures:=0
var checks:=0
func ck(ok:bool,msg:String)->bool:
 checks+=1
 if ok:print("PASS "+msg)
 else:failures+=1;printerr("FAIL "+msg)
 return ok
func _initialize():call_deferred("run")
func run():
 var s=S.new()
 if not ck(s.load_case("user://vox-field-AWE-100.json"),"genuine 0.128 earned field record loads"):quit(1);return
 var p=s.habitat_point()
 if not ck(p.get("entity","")=="AWE-100" and s.nearby(p.id),"genuine nearby Relaygon remains present"):quit(1);return
 if not ck(s.interact(p.id).get("kind","")=="battle","actual native roaming encounter"):quit(1);return
 ck(s.g.battle.field=="Broadcast Interference" and S.Phenomena.id(s.g.battle).is_empty(),"ordinary broadcast habitat")
 var battle=s.g.battle
 var active=s.g.party[int(s.g.active)]
 var names=s.equipped_techniques(active).filter(func(n):return s.data.moves[n].kind=="special" and int(s.data.moves[n].power)>0 and s.move_details(n).allowed)
 if not ck(not names.is_empty(),"actual equipped special technique"):quit(1);return
 var name=names[0]
 var d=s.move_details(name)
 ck(str(d.get("trait_caption","")).contains("SIGNAL FILTRATION"),"actual encounter predicts real Relaygon field trait")
 if not ck(s.save_case("user://field-trait-current.json"),"active encounter save persists revision"):quit(1);return
 var restored=S.new()
 ck(restored.load_case("user://field-trait-current.json") and restored.g.battle.get("field_traits_revision",0)==2,"restore exact current battle trait admission")
 ck(restored.move_details(name).damage==d.damage and restored.move_details(name).trait_caption==d.trait_caption,"same preview and trait after save reload")
 # Legacy counterpart of same earned encounter: missing new flag intentionally.
 battle.erase("field_traits_revision")
 ck(s.save_case("user://field-trait-legacy.json"),"legacy-shaped active battle saved without new revision")
 var old=S.new()
 ck(old.load_case("user://field-trait-legacy.json") and not old.g.battle.has("field_traits_revision"),"old suspended battle does not silently opt in")
 ck(str(old.move_details(name).get("trait_caption","")).is_empty() and old.move_details(name).damage>d.damage,"legacy battle keeps original damage")
 var corrupt=restored.g.battle.duplicate(true)
 corrupt.field_traits_revision=3;restored.g.battle=corrupt
 ck(not restored.save_case("user://invalid-field-trait.json"),"unsupported trait revision rejected")
 print("FIELD TRAITS LEGACY ",checks," checks / ",failures," failures")
 quit(int(failures>0))
