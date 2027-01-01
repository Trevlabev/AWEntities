extends SceneTree
var n=0
var f=0
func ck(ok:bool,h:String):
 n+=1
 if ok:print("PASS ",h)
 else:f+=1;push_error(h)
func _initialize():call_deferred("run")
func wait():await create_timer(.25).timeout
func near(s,m:String,id:String)->bool:
 s.visit(m)
 for p in s.field_points():
  if p.id==id:
   for step in [Vector2i(0,1),Vector2i(1,0),Vector2i(-1,0),Vector2i(0,-1)]:
    var q=Vector2i(p.x,p.y)+step
    if s.valid_cell(q,s.map_data()) and s.point_at(q).is_empty() and s.door_at(q).is_empty():
     s.g.x=q.x;s.g.y=q.y;return s.nearby(id)
 return false
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await wait()
 var s=main.state
 ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"campaign-earned fixture")
 ck(near(s,"motel","wild61"),"reachable actual Ringring source")
 main.start_case();await wait()
 var offer=s.interact("wild61")
 ck(offer.kind=="directExposureOffer","native world interaction offers direct exposure")
 main.handle(offer);await wait()
 ck(s.direct_exposure_active(),"physical object opens immediately from the field")
 ck(main.layer.get_node_or_null("LiveEntityRitual")!=null,"no intermediate ritual menu")
 ck(s.direct_exposure_details().turn==0,"admission spends zero exposure")
 main.layer.get_node("LiveRitualExit").pressed.emit();await wait()
 ck(not s.direct_exposure_active() and not s.g.directExposure.resolved.has("motel:wild61"),"exit remains a genuine nonbinding outcome")
 main.close_panel()
 ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"fresh campaign-earned fixture")
 ck(near(s,"office","wild62"),"reachable optional call")
 main.start_case();await wait()
 main.show_field_reading("wild62");await wait()
 var field=main.layer.get_node("FieldDirectRitual")
 ck(field.disabled,"native optional gate still required")
 main.layer.get_node("FieldObserve").pressed.emit();await wait()
 field=main.layer.get_node("FieldDirectRitual")
 ck(not field.disabled and field.text=="EXAMINE OBJECT","actual observation unlocks physical object")
 field.pressed.emit();await wait()
 ck(s.direct_exposure_active() and main.layer.get_node_or_null("LiveEntityRitual")!=null,"optional field choice opens live artifact instead of a menu")
 main.commit_direct_exposure("withdraw");await wait();main.close_panel()
 ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"archive test fixture")
 main.start_case();await wait();main.show_artifacts("phone");await wait()
 ck(main.layer.name=="AlteredItems","altered item records retained")
 var buttons=main.layer.find_children("*","Button",true,false)
 ck(not buttons.any(func(b):return "RITUAL" in b.text or b.text=="EXAMINE OBJECT"),"archive is read-only, no ritual shortcut")
 print("LIVE ENTRY ",n-f,"/",n);quit(int(f>0))
