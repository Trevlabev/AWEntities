extends SceneTree
var total=0
var missing=0
var pointer=0
var stale=0
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate()
 root.add_child(m);await process_frame
 m.reduced_scene_motion=true;m.start_case();m.guide_active=true
 var f=FileAccess.open(OS.get_environment("AWE_UI_TRACE"),FileAccess.READ)
 if f==null:push_error("AWE_UI_TRACE missing");quit(1);return
 while not f.eof_reached():
  var line=f.get_line()
  if line.is_empty():continue
  var row=JSON.parse_string(line)
  if not row is Dictionary:continue
  var loaded=m.state.stage_portable_record(JSON.stringify({"native_version":1,"case":row.record}).to_utf8_buffer())
  if not loaded.ok:print("UI STATE INVALID ",row.event);continue
  m.close_panel()
  m.state.g=loaded.case;m.load_map();m.refresh_hud();await process_frame
  var objects=m.world.get_node("Objects")
  var rows=m.state.field_objectives()
  for objective in rows:
   total+=1
   var node=objects.get_node_or_null(("Point_" if objective.kind=="point" else "Door_")+objective.id)
   if not is_instance_valid(node):
    for candidate in objects.get_children():
     if candidate.has_meta("point") and candidate.get_meta("point").get("id","")==objective.id:node=candidate;break
   if not is_instance_valid(node):missing+=1;print("UI MISSING ",row.map," ",objective.id," ",row.event," optional=",objective.optional);continue
   if not node.is_visible_in_tree():missing+=1;print("UI INVISIBLE ",row.map," ",objective.id," ",row.event);continue
   if not node.has_meta("point") and not node.has_meta("portal"):
    stale+=1;print("UI NO SEMANTIC POINTER ",row.map," ",objective.id," ",row.event);continue
   if not node is Sprite2D or node.texture==null:continue
   var rect=node.get_rect();var hit=false
   for y in [.2,.35,.5,.65,.8,.95]:
    for x in [.15,.35,.5,.65,.85]:
     var local=rect.position+Vector2(rect.size.x*x,rect.size.y*y)
     if node.is_pixel_opaque(local) and m.field_pick_cell(node.to_global(local))==objective.target:hit=true
   if not hit:pointer+=1;print("UI POINTER FAIL ",row.map," ",objective.id," ",row.event," optional=",objective.optional)
  print("UI STAGE ",row.map," ",row.event," HUD=",m.hint.text," JOURNAL=",m.state.main_assignment().title," / ",m.state.main_assignment().description)
  await process_frame
 print("UI AUDIT TOTAL ",total," missing/invisible ",missing," no metadata ",stale," pointer failure ",pointer)
 m.queue_free();await process_frame;quit(1 if missing+pointer+stale>0 else 0)
