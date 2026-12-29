extends SceneTree
var count=0
var fails=0
func ck(ok:bool,msg:String):
 count+=1
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func look(m,id:String):
 var s=m.state
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return
  for d in route.steps:
   if not s.step(d.x,d.y):return
  m.player.position=m.foot(s.position());m.handle(s.interact(id));return
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.reduced_scene_motion=true
 ck(m.state.load_case(OS.get_environment("DEAD_AIR_FIXTURE")),"restore actual field capture")
 m.state.set_ecology_enabled(false);m.start_case();await process_frame
 var objects=m.world.get_node("Objects")
 var radio=objects.get_node_or_null("Point_deadair-radio") as Sprite2D
 var ledger=objects.get_node_or_null("Point_deadair-log") as Sprite2D
 var lena=objects.get_node_or_null("Point_quest-deadAir") as Sprite2D
 ck(radio!=null and radio.texture.resource_path.ends_with("deadair-radio.png"),"actual illustrated radio in game")
 ck(ledger!=null and ledger.texture.resource_path.ends_with("deadair-shift-log.png"),"actual illustrated ledger in game")
 ck(lena!=null and lena.texture.resource_path.ends_with("map-lena.png"),"actual matching Lena overworld actor")
 ck(radio.has_meta("point") and ledger.has_meta("point"),"rendered clues have canonical interaction anchors")
 look(m,"quest-deadAir");await process_frame
 ck(m.layer.get_node_or_null("ConversationPortrait")!=null,"actual illustrated expressive dialogue portrait")
 ck(m.music_context=="research","opening case uses existing soundtrack's research cue")
 m.close_panel()
 look(m,"deadair-radio");await process_frame;ck(m.state.g.observations.has("deadair-radio"),"actual first clue committed")
 m.close_panel();look(m,"deadair-log");await process_frame
 ck(m.state.quest_status("deadAir")=="ready","real evidence and earned research")
 m.close_panel();look(m,"quest-deadAir");await process_frame
 var buttons=m.layer.find_children("*","Button",true,false)
 var choose=buttons.filter(func(b):return b.text=="KEEP ONE COPY")
 ck(choose.size()==1,"actual choice button exposed")
 if choose.size()==1:choose[0].pressed.emit()
 await process_frame
 ck(m.state.quest_status("deadAir")=="complete" and m.state.g.observations.has("deadair-sealed"),"UI choice commits actual disposition")
 ck(radio.texture.resource_path.ends_with("deadair-radio-quiet.png"),"physical radio switches to silent artwork")
 ck(radio.get_node("RadioInterference").quiet,"actual visual waveform stops")
 ck(objects.get_node_or_null("DeadAirPrivateCopy")!=null,"chosen recording materializes visually")
 ck(m.music_context=="stability","existing track for relief")
 ck(m.layer.get_node_or_null("ConversationPortrait")!=null,"authored emotional aftermath portrait")
 m.close_panel();m.queue_free();await process_frame
 print("DEAD AIR UI ",count," checks ",fails," failures");quit(1 if fails else 0)
