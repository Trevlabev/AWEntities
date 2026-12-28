extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
var checks=0
func ck(ok:bool,msg:String):
 checks+=1
 if not ok:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 if not ResourceLoader.exists("res://scripts/AffinityPresentation.gd"):
  ck(false,"central affinity presentation not implemented");quit(1);return
 var p=load("res://scripts/AffinityPresentation.gd")
 var s=State.new()
 var types=s.data.affinity.types
 ck(p.ids()==types,"fifteen exact canonical IDs in canonical order")
 for id in types:
  var d=p.record(id)
  ck(d.id==id and not p.icon(id)==null and not p.icon(id,"mono")==null and not p.icon(id,"light")==null,"all icon variants "+id)
 ck(p.record("Bogus").is_empty() and p.icon("Bogus")==null,"unknown not mistaken for Paranatural")
 for attack in types:
  for defend in types:
   var f=p.forecast(s.data,attack,[defend],true,true)
   ck(f.multiplier==s.effectiveness(attack,[defend]),"canonical single multiplier "+attack+"/"+defend)
 for e in s.data.entities.values():
  for attack in types:
   var f=p.forecast(s.data,attack,e.affinities,true,true)
   ck(f.multiplier==s.effectiveness(attack,e.affinities) if e.affinities.all(func(a):return types.has(a)) else f.status=="unknown","canonical entity multiplier "+attack+"/"+e.id)
 ck(p.forecast(s.data,"Astral",["Patterned"],false,true).status=="unknown","undiscovered forecast not leaked")
 ck(p.forecast(s.data,"Astral",["Patterned"],true,false).status=="support","support has no damage multiplier")
 ck(p.forecast(s.data,"Neutral",["Patterned"],true,true).multiplier==1.0,"neutral is neutral without a sixteenth ORC")
 ck(p.forecast(s.data,"Bogus",["Patterned"],true,true).status=="unknown","unknown attacking affinity not falsely neutral")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case();m.state.choose("AWE-004");m.state.visit("road");m.state.begin_battle("AWE-001","wild","Standard Environment",false);m.load_map();m.show_battle();await process_frame
 var direct=m.battle_controls.get_children().filter(func(n):return n is Button and n.has_meta("quick_move"))
 ck(direct.size()>=3,"quick techniques preserved")
 for button in direct:
  var details=m.state.move_details(button.get_meta("move_id"))
  ck(button.has_meta("affinity_forecast") and (button.get_meta("affinity_forecast",{}).multiplier==details.effectiveness if details.power>0 else button.get_meta("affinity_forecast",{}).status=="support"),"visible forecast mirrors authoritative move details")
  if details.type in types:ck(button.icon!=null,"canonical technique glyph")
  ck(not button.accessibility_name.is_empty() and button.has_node("ORCEffectiveness"),"separate named forecast and accessible action")
  var badge=button.get_node("ORCEffectiveness");ck(button.get_global_rect().encloses(badge.get_global_rect()),"forecast label remains within its control")
  var turn=m.state.g.battle.turn
  button.grab_focus();await process_frame
  ck(m.state.g.battle.turn==turn,"focusing technique never commits")
 ck(m.battle_layer.has_node("ORCEnemyAffinities") and m.battle_layer.has_node("ORCPartnerAffinities"),"telemetry uses separate glyph rows")
 m.state.g.battle=null;m.state.set_difficulty("Operational");m.state.begin_battle("AWE-001","wild","Standard Environment",false);m.build_battle();await process_frame
 var visible=m.battle_controls.get_children().filter(func(n):return n is Button and n.has_meta("quick_move"))
 for button in visible:ck(button.get_meta("affinity_forecast",{}).status=="unknown" or button.get_meta("affinity_forecast",{}).status=="support","harder-mode unrevealed forecast hidden")
 m.state.learn("AWE-001",2);m.build_battle();await process_frame
 for button in m.battle_controls.get_children().filter(func(n):return n is Button and n.has_meta("quick_move")):
  var det=m.state.move_details(button.get_meta("move_id"))
  if det.power>0:ck(button.get_meta("affinity_forecast").multiplier==det.effectiveness,"research reveals exact authoritative forecast")
 var first=m.state.g.party[0].moves[0];m.state.g.party[0].pp[first]=0;m.build_battle();await process_frame
 var exhausted=m.battle_controls.get_children().filter(func(n):return n is Button and n.get_meta("move_id","")==first)[0]
 ck(exhausted.disabled and exhausted.accessibility_description.contains("No remaining PP"),"disabled technique reason")
 m.render_battle_controls("protocol");await process_frame
 for button in m.battle_controls.get_children().filter(func(n):return n is Button and n.has_meta("move_id")):
  ck(button.get_meta("affinity_forecast").status=="support","non-damaging procedure not assigned a false multiplier")
 m.state.g.battle=null;m.state.recover();m.state.begin_battle("AWE-064","boss","Broadcast Interference",true);m.build_battle();await process_frame
 var row=m.battle_layer.get_node("ORCEnemyAffinities")
 ck(row.get_child_count()==2 and row.get_child(0).get_meta("affinity_id")=="Memetic" and row.get_child(1).get_meta("affinity_id")=="Altered","dual affinities independently ordered")
 m.state.g.battle=null;m.show_registry("all");await process_frame
 var filter=m.layer.get_node("ORCAffinityFilter");ck(filter.item_count==16,"fifteen practical affinity filters")
 filter.select(2);filter.item_selected.emit(2);await process_frame
 var lists=m.layer.find_children("*","VBoxContainer",true,false)
 var observed_count=0
 for list in lists:
  for child in list.get_children():
   if child is Button and child.text.begins_with("AWE-"):observed_count+=1;ck(not child.text.contains("UNOBSERVED"),"filter never reveals unobserved entity attributes")
 ck(observed_count>0,"filter returns identified affinity record")
 m.show_orc_reference();await process_frame
 ck(m.layer.name=="ORCReference" and m.layer.find_children("*","Button",true,false).size()>=17,"all fifteen reference tabs plus navigation")
 m.queue_free();await process_frame
 print("GENESIS: "+str(checks-fails)+"/"+str(checks)+" checks passed")
 quit(1 if fails else 0)
