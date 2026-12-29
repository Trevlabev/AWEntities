extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func find_button(root_node:Node,text:String):
 return root_node.find_children("*","Button",true,false).filter(func(n):return n.text==text)
func run():
 var directory=OS.get_environment("AWE_BOUND_FIXTURES")
 for pair in [["AWE-032","AWE-033","Gravitational Collapse","pierce","align-orbit-study"],["AWE-044","AWE-045","Future Stampede","observe","trace-double-step"]]:
  var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
  var s=m.state
  var id=pair[0];var target=pair[1];var path="user://emergence-habitat-"+id+".json"
  var ok=s.load_case(path);ck(ok,"actual prior earned record loads "+id)
  if not ok:m.queue_free();await process_frame;continue
  var idx=s.g.party.find_custom(func(u):return u.id==id)
  ck(idx>=0,"previously bound specimen retained "+id)
  if idx<0:m.queue_free();await process_frame;continue
  ck(s.set_field_lead(idx),"native lead selection "+id)
  ck(s.manifestation_details(0).next==target and not s.manifestation_details(0).ready,"level gate blocks premature evolution "+id)
  var sid=s.g.party[0].specimen_id
  # Controlled encounter fixture: actual battles and XP, no direct level assignment.
  var victories=0
  while s.g.party[0].level<14 and victories<20:
   s.recover()
   ck(s.begin_battle("AWE-010","wild","",false),"native battle admitted "+id+" "+str(victories+1))
   for turn in range(40):
    if s.g.battle==null:break
    var p=s.g.party[int(s.g.active)]
    var options=p.moves.filter(func(n):return s.data.moves[n].get("power",0)>0 and p.pp.get(n,s.data.moves[n].pp)>0)
    if options.is_empty():break
    options.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
    var r=s.action("move",options[0])
    if not r.get("ok",false):break
   ck(s.g.battle==null and s.g.party[0].hp>0,"native encounter victory "+id)
   if s.g.battle!=null:break
   victories+=1
  var details=s.manifestation_details(0)
  ck(s.g.party[0].level>=14 and details.evidence_ready and details.ready,"battle-earned level and previous observation qualify "+id)
  if not details.ready:m.queue_free();await process_frame;continue
  # Deliberately remove only the known proof in a discarded clone to verify the evidence gate.
  var old=s.g.duplicate(true)
  s.g.research[id].proof.erase("ics_"+pair[4])
  ck(not s.manifestation_details(0).ready,"no observation means evolution locked "+id)
  s.g=old.duplicate(true)
  s.g.party[0].ics.discoveries.erase(pair[4]);ck(not s.manifestation_details(0).ready,"individual proof cannot be borrowed "+id)
  s.g=old.duplicate(true)
  ck(s.save_case("user://ascendance-ready-"+id+".json"),"persist battle-earned pre-evolution fixture "+id)
  m.start_case();m.reduced_scene_motion=false
  m.show_partner_details(0,false);await process_frame;await process_frame
  var description=m.layer.get_node_or_null("AbilityDescription")
  ck(description!=null and description.get_line_count()==description.get_visible_line_count(),"readable ability description "+id)
  var hint=m.layer.get_node_or_null("ManifestationRequirement")
  ck(hint!=null and hint.get_line_count()==hint.get_visible_line_count(),"readable evolution requirement "+id)
  m.close_panel()
  var before=s.g.party[0].duplicate(true)
  var r=s.manifest_partner(0,false);ck(r.ok and r.to==target and r.learned.has(pair[2]),"canonical evolution teaches new technique "+id)
  if not r.ok:m.queue_free();await process_frame;continue
  var u=s.g.party[0]
  ck(u.specimen_id==sid and u.level==before.level and u.xp==before.xp,"stable identity and progression "+id)
  ck(u.hp-before.hp==u.maxHp-before.maxHp and u.moves.has(pair[2]),"existing injury delta preserved "+id)
  var committed=s.g.duplicate(true)
  m.show_manifestation(r,0,false);await process_frame
  var affinity_row=m.layer.get_node_or_null("ORCManifestation")
  ck(affinity_row!=null and affinity_row.get_combined_minimum_size().x+affinity_row.position.x<=468.0,"two fully visible affinity names in manifestation "+id)
  var morph=m.layer.get_node_or_null("AnatomicalMorph")
  ck(morph!=null and morph.texture is AtlasTexture,"actual animation atlas "+id)
  await create_timer(1.25).timeout
  ck(morph!=null and morph.visible and int(morph.get_meta("morph_frame",0))>0,"active animation playback "+id)
  var skip=find_button(m.layer,"SKIP REVEAL")
  if not skip.is_empty():skip[0].pressed.emit();await process_frame
  ck(s.g==committed and not s.manifest_partner(0,false).ok,"skip does not mutate or duplicate transition "+id)
  var save="user://ascendance-"+id+".json"
  ck(s.save_case(save),"save evolved actual partner "+id)
  var restored=State.new();ck(restored.load_case(save) and restored.g.party[0].id==target and restored.g.party[0].specimen_id==sid,"restored evolved partner "+id)
  m.show_partner_details(0,false);await process_frame;await process_frame
  var profile_row=m.layer.get_node_or_null("ORCPartnerProfile")
  ck(profile_row!=null and profile_row.position.x+profile_row.get_combined_minimum_size().x<=172.0,"dual affinity names fit profile card "+id)
  var technique_labels=m.layer.find_children("*","Label",true,false).filter(func(n):return n.text.contains(pair[2]))
  ck(technique_labels.size()>=1 and technique_labels[0].is_visible_in_tree(),"new signature visible in profile "+id)
  m.close_panel();s.recover()
  ck(s.begin_battle("AWE-010","wild","",false),"evolved partner enters native battle "+target)
  var forecast=s.move_details(pair[2]);var hp=s.g.battle.enemy.hp
  ck(forecast.allowed and forecast.effect==pair[3] and forecast.damage>0,"new technique uses native rules "+target)
  m.show_battle();await process_frame
  var buttons=m.battle_controls.find_children("*","Button",true,false).filter(func(b):return b.get_meta("quick_move","")==pair[2])
  ck(buttons.size()==1 and not buttons[0].disabled,"native visible evolved technique "+target)
  if buttons.size()==1:buttons[0].pressed.emit()
  await create_timer(.30).timeout
  ck(m.battle_effects.find_children("SignatureTechnique","Node2D",true,false).any(func(e):return e.get_meta("technique","")==pair[2]),"unique signature choreography invoked "+target)
  var after=s.portable_record()
  if buttons.size()==1 and is_instance_valid(buttons[0]):buttons[0].pressed.emit()
  ck(s.portable_record()==after,"animation prevents duplicate commitment "+target)
  for i in range(120):
   if not m.battle_animating:break
   await create_timer(.05).timeout
  ck(not m.battle_animating and (s.g.battle==null or s.g.battle.enemy.hp==maxi(0,hp-forecast.damage)),"actual UI damage matches forecast "+target)
  ck(s.g.party[0].pp.get(pair[2],-1)==forecast.pp-1,"native PP decremented "+target)
  if s.g.battle!=null:s.action("retreat","")
  for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
  m.queue_free();await process_frame;await process_frame
 print("ASCENDANCE RECOVERY UI ",checks," checks ",failures," failures");quit(1 if failures else 0)
