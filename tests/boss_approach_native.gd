extends SceneTree
var checks=0
var fails=0
func ck(ok:bool,why:String):
 checks+=1
 if ok:print("PASS ",why)
 else:fails+=1;printerr("FAIL ",why)
func _initialize():call_deferred("run")
func pause():await create_timer(.20).timeout
func by_text(m,title:String):
 for n in m.layer.find_children("*","Button",true,false):
  if n.text==title:return n
 return null
func press(m,title:String)->bool:
 var b=by_text(m,title)
 if b==null:return false
 b.pressed.emit();return true
func run():
 var a=OS.get_cmdline_user_args()
 if a.size()>1:ck(ProjectSettings.load_resource_pack(a[1],true),"candidate source overlay")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await pause()
 ck(m.has_method("show_boss_approach") and m.has_method("restore_boss_approach"),"native live-map preparation API present")
 if fails:quit(1);return
 for row in [["return-carrier-field.json","benediction","FACE CARRIER","ISOLATE SIGNAL"],["return-tribunal-guardian.json","tribunal-guardian","FACE PHANTAXIS","STABILIZE REFLECTION"],["expanded-locus-AWE-004.json","chapter2-relay-morrowcall","APPROACH THE MANIFESTATION",""]]:
  ck(m.state.load_case(a[0]+"/"+row[0]),"earned boss fixture "+row[0])
  m.reduced_scene_motion=true;m.start_case();await pause();m.close_panel()
  var s=m.state
  if not s.nearby(row[1]):
   var target=s.field_points().filter(func(x):return x.id==row[1])
   ck(target.size()==1,"actual field manifestation exists")
   if target.is_empty():continue
   var route=s.route(Vector2i(target[0].x,target[0].y))
   for step in route.get("steps",[]):
    if not s.step(step.x,step.y):break
   m.load_map();await pause()
  ck(s.nearby(row[1]),"player adjacent to actual case point")
  var before=s.g.duplicate(true)
  m.interact_world(row[1]);await pause()
  ck(m.layer.name=="BossApproach","native encounter opens in-map preparation rather than disconnected terminal")
  ck(s.g.battle==null and s.g==before,"opening scene grants no battle or new case state")
  ck(by_text(m,row[2]) is Button,"original combat choice retained "+row[2])
  if row[3]!="":ck(by_text(m,row[3]) is Button,"original peaceful alternative retained")
  ck(by_text(m,"CHECK PARTY") is Button and by_text(m,"LEAVE") is Button,"party preparation and retreat are available")
  ck(press(m,"LEAVE"),"leave without commitment");await pause()
  ck(not m.modal and s.g==before and m.boss_approach_camera.is_empty(),"leave restores original camera and native case")
  m.interact_world(row[1]);await pause()
  ck(press(m,"CHECK PARTY"),"open real existing party");await pause()
  ck(m.layer.name=="PartyTerminal" or m.layer.name.begins_with("Party"),"actual party screen")
  ck(s.g.battle==null and m.boss_approach_camera.is_empty(),"party preparation does not admit encounter")
  m.close_panel();m.interact_world(row[1]);await pause()
  ck(press(m,row[2]),"commit actual original battle action");await pause()
  ck(s.g.battle!=null and m.boss_approach_camera.is_empty(),"battle commits only after confirmed native action")
  # Reload next independently earned fixture instead of pretending to win.
  m.clear(m.battle_layer);m.battle_layer=null;m.close_panel()
 print("BOSS APPROACH NATIVE ",checks-fails,"/",checks);quit(int(fails>0))
