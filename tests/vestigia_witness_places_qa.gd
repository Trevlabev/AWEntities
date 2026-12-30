extends SceneTree
const State=preload("res://scripts/State.gd")
const P=preload("res://scripts/EpisodeConclusion.gd")
var checks=0;var fails=0
func ck(b:bool,m:String):
 if b:checks+=1;print("PASS ",m)
 else:fails+=1;push_error(m)
func _initialize():call_deferred("run")
func go(s,at:Vector2i)->bool:
 var r=s.route(at)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func near(s,id:String)->bool:
 var rows=s.field_points().filter(func(p):return p.id==id)
 return rows.size()==1 and go(s,Vector2i(rows[0].x,rows[0].y))
func look(s,id:String)->Dictionary:
 return s.interact(id) if near(s,id) else {}
func door(s,to:String)->bool:
 var a=s.map_data().doors.filter(func(p):return p.to==to)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y)) and s.g.map==to
func fixture(path:String):
 var s=State.new()
 ck(s.load_case(path),"load actual played fixture "+path.get_file());s.set_ecology_enabled(false);return s
func physical(s,id:String):
 var rows=s.field_points().filter(func(p):return p.id==id)
 ck(rows.size()==1,"one admitted physical point "+id)
 if rows.size()!=1:return
 var row=rows[0];var at=Vector2i(row.x,row.y)
 ck(s.valid_cell(at,s.map_data()) and s.door_at(at).is_empty(),"walkable non-door point")
 ck(s.field_points().filter(func(p):return Vector2i(p.x,p.y)==at).size()==1,"no overlap with existing points")
 var objects=Node2D.new();root.add_child(objects)
 P.project_witnesses(objects,s)
 var art=objects.get_node_or_null("Point_"+id) as Sprite2D
 ck(art!=null and art.texture!=null and art.visible and art.position==Vector2(at.x*24+12,at.y*24+24),"actual visible canonical sprite, aligned world position")
 ck(art!=null and ResourceLoader.exists(str(row.asset)),"exact original asset exists")
 P.project_witnesses(objects,s)
 ck(objects.get_children().filter(func(n):return str(n.name)=="Point_"+id).size()==1,"refresh idempotent")
 objects.free()
func scene(s,id:String,expected:String,fixture_name:String=""):
 ck(near(s,id),"walk to actual witness "+id)
 physical(s,id)
 var before=s.g.duplicate(true)
 var event=s.interact(id)
 ck(event.get("kind","")=="vestigiaWitness" and event.get("id","")==expected,"one context-bound cinematic "+expected)
 if event.get("kind","")!="vestigiaWitness":return
 ck(event.pages.size()>=2 and str(event.pages[0].sceneAction).begins_with("vestigia_"),"authored physical camera beat")
 ck(s.g==before,"inspection doesn't commit story or rewards")
 ck(s.interact(id).pages==event.pages and s.g==before,"dismissed scene remains available")
 if not fixture_name.is_empty():ck(s.save_case("user://"+fixture_name+".json"),"actual browser fixture")
 ck(s.personhood_complete(id,event.id,event.token,"user://"+expected+".json"),"complete scene through existing durable ledger")
 var after=s.g.duplicate(true);after.erase("personhood");before.erase("personhood")
 ck(after==before,"only presentation history mutated")
 ck(s.interact(id).get("kind","")=="dialogue" and s.personhood_topics(id).is_empty(),"readable physical prop persists without replaying dialogue")
 var t=State.new();ck(t.load_case("user://"+expected+".json") and t.g.personhood.seen.has(expected),"actual scene survives reload")
func run():
 var f=OS.get_environment("EXACT")
 var alt=OS.get_environment("ALT")
 var s=State.new();s.set_ecology_enabled(false)
 ck(near(s,"register") and s.register_recruit("Marlow").ok,"actual registration")
 ck(door(s,"orientation") and s.complete_elevator(),"actual orientation arrival")
 scene(s,"vestigia-witness-held","vestigia_place_held","held-browser")
 s=fixture(f+"/right-of-return-full.json")
 scene(s,"vestigia-witness-home","vestigia_place_home","home-browser")
 ck(door(s,"lab") and door(s,"orientation"),"return to old briefing")
 ck(s.field_points().all(func(p):return p.id!="vestigia-witness-held"),"held-place scene absent after real June restoration")
 s=fixture(f+"/return-before-rupture.json")
 scene(s,"vestigia-witness-motel","vestigia_place_motel_protect","motel-browser")
 for choice in ["monitor","secure"]:
  s=fixture(alt+"/"+choice+"-conversation.json")
  ck(door(s,"hall") and door(s,"motel"),"walk out of genuine alternate refuge "+choice)
  ck(s.field_points().all(func(p):return p.id!="vestigia-witness-motel"),"aftercare not prematurely shown "+choice)
  look(s,"clerk");ck(s.acknowledge_liminal("mara"),"actual safe guest report "+choice)
  scene(s,"vestigia-witness-motel","vestigia_place_motel_"+choice)
 s=fixture(f+"/return-archive-before.json")
 ck(s.field_points().all(func(p):return p.id!="vestigia-witness-archive"),"correlated record withheld before actual conclusion")
 look(s,"archive-origin");look(s,"archive-substituted");look(s,"archive-correlator")
 ck(s.astral_puzzle_action("archive","substituted").ok,"actual independent archive readings")
 scene(s,"vestigia-witness-archive","vestigia_place_archive","archive-browser")
 ck(door(s,"astral_gallery"),"optional point does not block main route")
 print("WITNESS 080 ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
