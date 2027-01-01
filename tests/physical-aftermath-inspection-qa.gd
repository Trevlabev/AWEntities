extends SceneTree
const I=preload("res://scripts/Interference.gd")
var checks=0;var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func go(s,pos:Vector2i)->bool:
 if s.position()==pos:return true
 var r=s.route(pos)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y) or s.g.battle!=null:return false
 return true
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to==to and s.door_open(d):return go(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false
func witness(s,id:String)->bool:
 var e=I.by_id(id)
 for pos in [I.center(e),I.center(e)+Vector2i.LEFT,I.center(e)+Vector2i.RIGHT,I.center(e)+Vector2i.DOWN,I.center(e)+Vector2i.UP]:
  if go(s,pos) and I.accessible(s,e):
   return s.interference_step("user://163-aftermath.json").get("id","")==id and s.interference_acknowledge(id,"user://163-aftermath.json")
 return false
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var s=m.state
 ck(s.load_case("user://fabula-optional-complete.json"),"earned episode clear")
 s.set_ecology_enabled(false)
 ck(door(s,"road") and door(s,"motel"),"actual motel route")
 m.reduced_scene_motion=true;m.start_case();await process_frame
 for row in [["INT-04","motel-window",Vector2i(12,2),"CrisisLobbyWindow","damp"],["INT-03","hall-frame",Vector2i(8,2),"CrisisSideFrame","astral"],["INT-03","hall-window",Vector2i(15,3),"CrisisHallWindow","astral"]]:
  if row[0]=="INT-03" and s.g.map!="hall":ck(door(s,"hall"),"native corridor entrance")
  if not s.g.interference.committed.has(row[0]):
   ck(witness(s,row[0]),"original native committed physical event "+row[0])
  m.load_map();await process_frame
  var prop=m.world.get_node_or_null("Objects/"+row[3])
  ck(prop!=null and prop.get_meta("crisis_prop_state","")==row[4],"rendered altered object persisted "+row[3])
  var reachable=false
  for dir in [Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.ZERO]:
   if go(s,row[2]+dir):
    var context=m.field_context_action()
    if context.point.get("id","")=="crisis-prop:"+row[1]:reachable=true;break
  ck(reachable,"ordinary field affordance at actual altered object "+row[1])
  if not reachable:continue
  var prior=s.g.duplicate(true)
  m.use_near();await process_frame
  var panel=m.layer
  ck(panel!=null and panel.name=="CrisisPropInspection","actual inspection opens "+row[1])
  if panel==null or panel.name!="CrisisPropInspection":continue
  var old=panel.get_node_or_null("OriginalProp")
  var now=panel.get_node_or_null("AlteredProp")
  ck(old is TextureRect and now is TextureRect and old.texture.resource_path.contains("-base") and now.texture.resource_path.contains("-"+row[4]),"original and actual transformed art are compared")
  ck(s.g==prior,"inspection creates no duplicate record, change or reward")
  m.close_panel();await process_frame
  ck(s.save_case("user://163-inspect-"+row[1]+".json"),"preserve actual earned inspection position")
 ck(door(s,"motel"),"original corridor exit retained")
 print("PHYSICAL AFTERMATH ",checks-fails,"/",checks);quit(int(fails>0))
