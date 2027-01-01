extends SceneTree
const State=preload("res://scripts/State.gd")
var passed=0
var failed=0
func _initialize():call_deferred("run")
func check(v:bool,desc:String):
 if v:passed+=1;print("PASS ",desc)
 else:failed+=1;printerr("FAIL ",desc)
func settle():
 await process_frame;await process_frame
func focus_name()->String:
 var f=root.gui_get_focus_owner()
 return str(f.name) if f else ""
func click_name(a:Node,n:String)->bool:
 var b=a.layer.find_child(n,true,false) as Button
 if b==null or b.disabled:return false
 b.pressed.emit();await settle();return true
func run():
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 var s=State.new()
 assert(s.load_case("user://scene-witness-authentic.json"))
 assert(s.g.party.size()>=2)
 a.state=s;a.reduced_scene_motion=true;a.start_case();a.set_process(false);await settle()
 var prior=s.g.duplicate(true)
 a.show_party();await settle()
 check(focus_name()=="PartyDetails_0","Party opens focused on active partner, not projection")
 check(await click_name(a,"PartyDetails_1") and a.layer.name=="PartnerProfile","Second actual specimen opens")
 var back=a.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="BACK")
 if back.size()==1:back[0].pressed.emit();await settle()
 check(a.layer.name=="PartyRoster" and focus_name()=="PartyDetails_1","Profile Back restores focus to selected specimen")
 a.show_party();await settle()
 check(await click_name(a,"PartyDetails_0"),"Lead profile open")
 var equipped=s.equipped_techniques(s.g.party[0])
 check(equipped.size()==4,"Earned lead has four equipped techniques")
 var visible=true
 for i in range(4):
  var q=a.layer.find_child("EquippedSlot_"+str(i),true,false) as Button
  if q==null:visible=false;continue
  var xf=q.get_global_transform_with_canvas()
  var area=Rect2(xf*Vector2.ZERO,q.size*xf.get_scale().abs())
  visible=visible and q.is_visible_in_tree() and root.get_visible_rect().encloses(area) and str(equipped[i]) in q.text and "PP" in q.text
 check(visible,"All four equipped techniques and PP visible at once")
 var open_library=await click_name(a,"OpenTechniqueLibrary")
 check(open_library and a.layer.name=="TechniqueLibrary","Full learned technique library is a distinct accessible surface")
 if open_library:
  for move in s.g.party[0].moves:
   check(a.layer.find_children("*","Button",true,false).any(func(b):return str(b.get_meta("technique_name",""))==move),"Library includes "+move)
  check(await click_name(a,"TechniqueLibraryReturn") and a.layer.name=="PartnerProfile","Library return preserves lead profile")
 check(s.g==prior,"Read-only party and technique navigation leaves exact gameplay state unchanged")
 for player in a.find_children("*","AudioStreamPlayer",true,false):player.stop()
 a.queue_free();await process_frame
 print("PARTY PROFILE WITNESS ",passed," pass / ",failed," fail")
 quit(1 if failed else 0)
