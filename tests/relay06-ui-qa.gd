extends SceneTree
const State=preload("res://scripts/State.gd")
var pass_count=0
var fail_count=0
func ck(ok:bool,caption:String):
 if ok:pass_count+=1;print("PASS ",caption)
 else:fail_count+=1;printerr("FAIL ",caption)
func go(s:State,target:Vector2i)->bool:
 var route=s.route(target)
 if route.is_empty():return false
 for step in route.steps:
  if not s.step(step.x,step.y):return false
 return true
func door(s:State,dest:String)->bool:
 for d in s.map_data().doors:
  if d.to==dest:return go(s,Vector2i(d.x,d.y)) and s.g.map==dest
 return false
func point(s:State,id:String)->bool:
 for p in s.field_points():
  if p.id==id:return go(s,Vector2i(p.x,p.y)) and s.nearby(id)
 return false
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 ck(app.state.load_case("user://relay06-old-record.json"),"actual completed 0.122 save")
 app.start_case();await process_frame
 var s=app.state
 ck(s.g.map=="broadcast_station","start in old station")
 ck(door(s,"broadcast_ridge"),"walk actual station exit")
 ck(point(s,"chapter2-return"),"walk to Directorate vehicle")
 ck(s.chapter2_action("chapter2-return","return","user://relay06-ui.json").ok,"return to Operations")
 app.load_map();await process_frame
 ck(point(s,"chapter2-assignment"),"walk to assignment board")
 app.interact_world("chapter2-assignment");await process_frame
 var accept=app.layer.get_node_or_null("Chapter2Action_relay_accept")
 ck(accept!=null,"native follow-up action")
 if accept!=null:accept.pressed.emit();await process_frame
 ck(s.g.deadAirChapter.relay.phase=="accepted","accept via actual UI")
 app.close_panel();await process_frame
 ck(s.chapter2_action("chapter2-assignment","depart","user://relay06-ui.json").ok,"depart from same assignment")
 ck(door(s,"switchback_village"),"walk actual village entrance")
 app.load_map();await process_frame
 ck(app.world.name=="Map_switchback_village" and app.world.get_node_or_null("OutdoorTerrain")!=null,"native village and continuous terrain")
 ck(point(s,"chapter2-relay-lena"),"walk to Lena")
 app.interact_world("chapter2-relay-lena");await process_frame
 var consent=app.layer.get_node_or_null("Chapter2Action_relay_consent")
 ck(consent!=null,"actual witness-choice UI")
 if consent!=null:consent.pressed.emit();await process_frame
 app.close_panel()
 for key in ["flood_log","rain_gauge","retained_phrase"]:
  ck(point(s,"chapter2-relay-"+key),"walk to "+key)
  ck(s.chapter2_action("chapter2-relay-"+key,"relay_record","user://relay06-ui.json").ok,"record "+key)
 ck(point(s,"chapter2-relay-compare"),"walk village comparison")
 ck(s.chapter2_action("chapter2-relay-compare","relay_conditional","user://relay06-ui.json").ok,"verified observation")
 for row in State.DeadAirChapter.Domain.content().stages:
  ck(door(s,row.map),"walk actual Memetic route "+row.map)
  for i in range(2):
   ck(point(s,row.points[i]),"reach source "+row.points[i])
   ck(s.chapter2_action(row.points[i],"memetic_read","user://relay06-ui.json").ok,"record source "+row.points[i])
  var actions=[]
  if row.id=="studio":actions=[[2,"memetic_speak_dark"],[1,"memetic_verify_transcript"]]
  elif row.id=="archive":actions=[[0,"memetic_seal_tape"],[1,"memetic_seal_tape"]]
  elif row.id=="chamber":actions=[[1,"memetic_isolate_receiver"],[0,"memetic_isolate_receiver"]]
  for pair in actions:
   ck(point(s,row.points[pair[0]]),"reach native operating station")
   ck(s.chapter2_action(row.points[pair[0]],pair[1],"user://relay06-ui.json").ok,"complete meaningful trial "+pair[1])
  ck(point(s,row.points[2]),"reach actual Memetic test")
  ck(s.chapter2_action(row.points[2],"memetic_commit","user://relay06-ui.json").ok,"commit conditional relation")
 ck(door(s,"relay_gorge"),"walk actual bridge and signal locus doorway")
 app.load_map();await process_frame
 ck(app.world.name=="Map_relay_gorge" and app.world.get_node_or_null("ContinuousFloor")!=null and app.world.get_node_or_null("OutdoorTerrain")==null,"native distinct Memetic core environment")
 for asset in ["recorder","morrowcall"]:
  var obj=app.world.get_node_or_null("Objects/Point_chapter2-relay-"+asset)
  ck(obj!=null and obj.texture.resource_path.contains("vox-") if asset=="recorder" else obj!=null and obj.texture.resource_path.contains("morrowcall-soloist"),"real rendered prop "+asset)
 ck(point(s,"chapter2-relay-morrowcall"),"walk to actual boss")
 app.interact_world("chapter2-relay-morrowcall");await process_frame
 var start=app.layer.get_node_or_null("Chapter2Action_relay_battle")
 ck(start!=null,"actual boss offer")
 if start!=null:start.pressed.emit();await process_frame
 ck(s.g.battle!=null and app.battle_layer!=null,"native battle UI and state")
 if s.g.battle==null or app.battle_layer==null:quit(1);return
 for phase in [1,2,3]:
  if phase>1:
   ck(s.load_case("user://morrowcall-phase-"+str(phase)+".json"),"actual phase save "+str(phase))
   app.start_case();await process_frame;app.show_battle();await process_frame
  var name=["soloist","ensemble","consensus"][phase-1]
  ck(app.music_key=="morrowcall_"+name,"correct committed phase soundtrack "+name)
  ck(app.enemy_view.get_meta("MorrowPhase")==phase,"actual phase sprite")
  ck(app.set_kinesis_frame(app.enemy_view,"attack",.5),"vocal animation frame")
  ck(app.enemy_view.texture is AtlasTexture,"actual atlas frame")
  ck(app.battle_layer.get_node("EncounterHeader").text.contains(str(phase)+"/3"),"actual phase telemetry")
  if phase==3:
   ck(app.battle_layer.get_node_or_null("ConditionalAperture")!=null,"prediction aperture")
   ck(app.battle_layer.get_node("EnemyIntent").text.contains("PREDICTED"),"explicit prediction text")
 print("RELAY06 UI ",pass_count," passed / ",fail_count," failed")
 quit(int(fail_count>0))
