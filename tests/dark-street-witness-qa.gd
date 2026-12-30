extends SceneTree
const S=preload("res://scripts/State.gd")
var pass_count=0
var fail_count=0
func ck(ok:bool,message:String):
 if ok:pass_count+=1;print("PASS ",message)
 else:fail_count+=1;push_error(message)
func _initialize():call_deferred("run")
func route_to(s,target:Vector2i)->bool:
 var route=s.route(target)
 if route.is_empty():return false
 for d in route.steps:
  if not s.step(d.x,d.y):return false
 return true
func run():
 var s=S.new()
 ck(s.load_case(OS.get_environment("AWE_DARK_LOOP_FIXTURE")) and s.g.liminalChapter.loop==0,"actual earned pre-loop record")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame;await process_frame
 var objects=app.world.get_node("Objects")
 var marker=objects.get_node("Point_dark-loop-marker") as Sprite2D
 var anchor=marker.position
 var witness=objects.get_node_or_null("UnmarkedShopfrontLandmark") as Sprite2D
 ck(not marker.visible and not s.point_available("dark-loop-marker"),"before loop there is no interaction admission")
 ck(witness!=null and witness.visible and witness.texture.resource_path.ends_with("dark-shopfront-unmarked.png"),"before loop the same unmarked physical shopfront is visible")
 var station=s.map_data().doors.filter(func(v):return v.to=="dark_station")[0]
 ck(route_to(s,Vector2i(station.x,station.y)) and s.g.map=="dark_street" and int(s.g.liminalChapter.loop)==1,"actual attempted departure loops to street")
 app.load_map();await process_frame;await process_frame
 objects=app.world.get_node("Objects");marker=objects.get_node("Point_dark-loop-marker") as Sprite2D
 witness=objects.get_node_or_null("UnmarkedShopfrontLandmark") as Sprite2D
 ck(marker.visible and s.point_available("dark-loop-marker"),"only after looping may player mark the storefront")
 ck(marker.texture.resource_path.ends_with("dark-shopfront-unmarked.png"),"actual markable shopfront is initially unmarked")
 ck(witness==null or not witness.visible,"no duplicate landmark over active point")
 var p=marker.get_meta("point")
 ck(route_to(s,Vector2i(int(p.x),int(p.y))),"actual walk to shopfront")
 var result=s.interact("dark-loop-marker")
 ck(int(s.g.liminalChapter.loop)==2 and result.pages.size()>0,"actual contact commits the chalk")
 ck(result.pages.any(func(page):return page.get("illustration","")=="dark-shopfront-chalk"),"authored witness scene shows the actual mark")
 var snapshot=JSON.stringify(s.g)
 app.refresh_field_objects();await process_frame
 ck(marker.texture.resource_path.ends_with("dark-shopfront-marked.png") and marker.position==anchor,"chalk appears without moving the interaction anchor")
 ck(JSON.stringify(s.g)==snapshot,"physical mark is read-only state projection")
 ck(s.save_case("user://dark-loop-marked.json"),"save after actual chalk")
 var restored=S.new();ck(restored.load_case("user://dark-loop-marked.json") and int(restored.g.liminalChapter.loop)==2,"actual mark survives reload")
 app.state=restored;app.start_case();await process_frame;await process_frame
 marker=app.world.get_node("Objects/Point_dark-loop-marker") as Sprite2D
 ck(marker.texture.resource_path.ends_with("dark-shopfront-marked.png"),"actual reload shows persistent chalk")
 app.queue_free();await process_frame
 print("DARK STREET WITNESS QA ",pass_count," checks / ",fail_count," failures");quit(1 if fail_count else 0)
