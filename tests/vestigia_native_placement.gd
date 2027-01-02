extends SceneTree
func _initialize():call_deferred("run")
func run():
 var component=load("res://scripts/VestigiaLivingOverworld.gd")
 var main=load("res://scripts/Main.gd")
 if component==null or main==null:quit(1);return
 var node=component.new()
 var st=load("res://scripts/State.gd").new()
 if not st.load_case("user://cq-sample-CQ-03.case.json"):printerr("Native sample unavailable");quit(1);return
 print("Native committed type ",type_string(typeof(st.g.interference.committed)))
 var map=load("res://scenes/Main.tscn").instantiate()
 root.add_child(map);await process_frame
 print("Compiled actual native Main and component")
 var first=true
 var tests=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("AWE_VESTIGIA_CASES")))
 for spec in tests:
  st=load("res://scripts/State.gd").new()
  if not st.load_case("user://"+spec[1]):printerr("FAIL load ",spec[0]);continue
  map.modal=true;map.state=st
  if first:map.start_case();map.cancel_cast_intro();first=false
  else:map.load_map();map.refresh_hud()
  map.modal=true
  var vis=map.world.get_node_or_null("VestigiaLivingOverworld")
  if not is_instance_valid(vis):printerr("FAIL hook ",spec[0]);continue
  var before=st.g.duplicate(true);vis.refresh()
  print("CASE ",spec[0]," effect ids ",vis.effects.keys()," same case ",before==st.g)
  for row in vis.rows:
   var host=map.world.get_node_or_null(str(row.host)) as Sprite2D
   if is_instance_valid(host) and host.texture!=null:
    print("HOST ",row.id," ",host.texture.resource_path," size ",host.texture.get_size()," visible ",host.visible," matched ",vis.eligible(row,host)," meta ",host.get_meta("crisis_prop_state","")," / ",host.get_meta("meridian_cabin_state","")," / ",host.get_meta("county_notice_state",""))
   else:print("HOST MISSING ",row.id)
  vis.set_reduced(true)
  print("REDUCED ",vis.is_processing()," ",vis.effects.keys())
  vis.set_reduced(false)
  await process_frame
 map.queue_free();node.free();await process_frame;await process_frame;quit()
