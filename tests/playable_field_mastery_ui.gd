extends SceneTree
var failures=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func button(m,caption:String):
 var matches=m.battle_controls.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with(caption))
 ck(matches.size()==1 and not matches[0].disabled,"available actual button "+caption)
 if matches.size()==1 and not matches[0].disabled:matches[0].pressed.emit()
 await process_frame
func settled(m):
 for n in range(180):
  if not m.battle_animating:break
  await create_timer(.05).timeout
 await process_frame
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.reduced_scene_motion=true;m.state.choose("AWE-004");m.state.set_difficulty("Critical");m.state.g.flags.deployed=true;m.state.visit("motel")
 var p=m.state.map_data().points.filter(func(q):return q.id=="wild61")[0]
 for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  var c=Vector2i(p.x,p.y)+d
  if m.state.valid_cell(c,m.state.map_data()) and m.state.point_at(c).is_empty() and m.state.door_at(c).is_empty():m.state.g.x=c.x;m.state.g.y=c.y;break
 m.load_map()
 # Legacy active Ringring battle remains fully playable after upgrade.
 m.state.begin_battle("AWE-061","wild","Standard Environment",false)
 m.state.g.battle.field_site="motel:wild61";m.state.g.battle.field_rules=2
 m.show_battle();await process_frame
 ck(m.battle_layer.get_node("EnemyIntent").text.contains("CALL REPEATS"),"Ringring-specific advance forecast")
 ck(m.battle_layer.get_node_or_null("EncounterPhenomenonVisual")!=null,"real Ringring visualization")
 for i in range(2):
  await button(m,"PROTOCOL")
  ck(m.battle_controls.get_node("PhenomenonGuidance").text.contains("repeat"),"visible procedure guidance")
  await button(m,"Observe");await settled(m)
 ck(m.state.protocol_ready() and m.battle_layer.get_node("PhenomenonState").text=="BINDING OPEN","real repeated procedure opens binding")
 await button(m,"BIND");await button(m,"Material")
 ck(m.battle_controls.get_node("BindingRequirements").text.contains("RECURSION"),"binding displays canonical protocol")
 await button(m,"ATTEMPT");await settled(m)
 ck(m.state.g.battle==null and m.state.g.party.size()==2 and m.state.g.party[1].id=="AWE-061","real guaranteed anchor adds Ringring")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame;quit(1 if failures else 0)
