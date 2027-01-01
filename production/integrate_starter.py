from pathlib import Path
r=Path(__file__).resolve().parents[1];p=r/'scripts/Main.gd';s=p.read_text()
# Remove legacy pointer-to-hidden-numbered-command routing. Only the
# physical instrument's focused surface now translates this interaction.
a=s.index('func trace_node_at(');b=s.index('func _input(',a);s=s[:a]+s[b:]
a=s.index('\t# Pointer tracing and discrete focused node presses share the same procedure.');b=s.index('\tif running and not modal and not battle_animating',a);s=s[:a]+s[b:]
s=s.replace(';starter_trace_drag=false;starter_trace_last=""','').replace('var starter_trace_drag=false\nvar starter_trace_last=""\n','')
a=s.index('func show_starter_contact(id:String):');b=s.index('func commit_initial_partner(id:String):',a)
s=s[:a]+'''# The first-contact ritual is a physical lab instrument alongside the
# canonical partner illustration. Separate voluntary binding remains native.
func starter_contact_instrument(id:String,choice:String,model:Dictionary)->Control:
 var instrument=preload("res://scripts/LiveStarterInstrument.gd").new()
 instrument.name="PhysicalStarterInstrument";instrument.position=Vector2(151,43);instrument.size=Vector2(312,172)
 instrument.configure(id,choice,model,reduced_scene_motion);layer.add_child(instrument)
 return instrument
func starter_exhibit(id:String,hue:Color):
 rect(layer,Vector2(17,43),Vector2(130,172),Color("#162a2c"))
 var field=ManifestationBackdrop.new();field.position=Vector2(17,43);field.size=Vector2(130,172);field.clip_contents=true;field.configure(str(state.data.entities[id].affinities[0]),4.0);layer.add_child(field)
 if reduced_scene_motion:field.settle()
 var subject=image(layer,texture(id+"-front"),Vector2(19,51),Vector2(126,151))
 subject.name="TrialSpecimen";subject.pivot_offset=subject.size*.5;subject.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
func show_starter_contact(id:String):
 state.cancel_starter_experiment()
 var contact=state.starter_contact_details(id)
 if contact.is_empty():show_compatibility_dossier(id);return
 modal=true;new_layer();layer.name="StarterContact"
 bureau_surface(layer,Vector2(8,8),Vector2(464,272),affinity_tint(contact.affinity),34)
 layer.add_child(label("MEET "+data_name(id).to_upper()+"  /  VOLUNTARY FIRST CONTACT",Vector2(19,13),Vector2(440,21),12,PAPER))
 if contact.choice.is_empty():
  starter_exhibit(id,affinity_tint(contact.affinity))
  var instrument=starter_contact_instrument(id,"",{})
  var prompts={"AWE-001":"Touch either diaphragm to answer; use the quiet lever to let the smaller voice finish.","AWE-004":"Trace the glass spiral, or touch the stillness lever and watch its spindle.","AWE-007":"Grip the rotating reflector or move the observer carriage. Each is an independent way to meet Facet."}
  var readout=label(str(prompts[id]),Vector2(20,219),Vector2(438,30),10,PAPER)
  readout.name="StarterInstrumentCue";readout.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(readout)
  instrument.chosen.connect(func(choice):
   if not is_instance_valid(layer) or layer.get_node_or_null("PhysicalStarterInstrument")!=instrument:return
   var result=state.begin_starter_experiment(id,choice)
   if result.ok:show_starter_experiment(id,choice))
  instrument.exit_requested.connect(func():show_compatibility_dossier(id))
  layer.add_child(button("BACK TO PARTNER",Vector2(20,252),Vector2(438,23),func():show_compatibility_dossier(id)))
  return
 # Committed contact reads as a relationship, not another experiment menu.
 var field=ManifestationBackdrop.new();field.position=Vector2(24,48);field.size=Vector2(192,178);field.clip_contents=true;field.configure(contact.affinity,4.0);layer.add_child(field)
 if reduced_scene_motion:field.settle()
 var response=load("res://scripts/StarterContactResponse.gd").new();response.position=Vector2(24,48);response.size=Vector2(192,178);response.configure(contact.choice,affinity_tint(contact.affinity),reduced_scene_motion);layer.add_child(response)
 var subject=image(layer,texture(id+"-front"),Vector2(31,57),Vector2(177,161));subject.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;subject.pivot_offset=subject.size*.5
 var description=label(contact.options[contact.choice].text,Vector2(229,58),Vector2(225,116),13,PAPER);description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;layer.add_child(description)
 layer.add_child(label("FIRST CONTACT RECORDED",Vector2(229,191),Vector2(222,22),11,GOLD))
 if not reduced_scene_motion:
  var motion=subject.create_tween()
  match contact.affinity:
   "Memetic":motion.tween_property(subject,"scale",Vector2(1.05,.95),.24);motion.tween_property(subject,"scale",Vector2(.97,1.04),.23);motion.tween_property(subject,"scale",Vector2.ONE,.3)
   "Patterned":motion.tween_property(subject,"rotation",.09,.2);motion.tween_property(subject,"rotation",-.09,.38);motion.tween_property(subject,"rotation",0.0,.2)
   "Astral":motion.tween_property(subject,"position:x",subject.position.x+13,.3);motion.tween_property(subject,"position:x",subject.position.x,.4)
 var bind=button("BIND PARTNER",Vector2(24,244),Vector2(208,24),func():commit_initial_partner(id));bind.name="BindAfterContact";layer.add_child(bind)
 var back=button("BACK TO PARTNER",Vector2(244,244),Vector2(212,24),func():show_compatibility_dossier(id));back.set_meta("preferred_focus",true);layer.add_child(back)
func starter_experiment_action(input_id:String):
 if not is_instance_valid(layer) or layer.name!="StarterExperiment" or state.starter_trial.is_empty():return
 var id=str(state.starter_trial.id);var before=state.g.duplicate(true);var message=state.last_message
 var result=state.starter_experiment_input(input_id)
 if result.get("complete",false):
  if not state.save_case():
   state.g=before;state.last_message=message;state.cancel_starter_experiment()
   show_panel("RECORD NOT SAVED","First contact was not recorded. You may retry without losing a partner or resource.",[["RETURN",func():show_starter_contact(id)]]);return
  play_action_effect("field-scan");show_starter_contact(id)
 elif result.get("ok",false):refresh_starter_experiment()
func refresh_starter_experiment():
 if not is_instance_valid(layer) or layer.name!="StarterExperiment" or state.starter_trial.is_empty():return
 var d=state.starter_trial_details()
 var field=layer.get_node_or_null("PhysicalStarterInstrument")
 if is_instance_valid(field):field.update_model(d)
 var line=layer.get_node_or_null("TrialFeedback") as Label
 if is_instance_valid(line):
  var caption={"trace":"Trace from the first engraved mark along the physical spiral. Touch or drag the brass contacts.","echo":"Observe the returning rhythm: right · left · right. Answer on the two real diaphragms.","reflect":"Grip and turn the actual reflector until its blade meets the fixed teal witness. Press the brass TEST contact.","angle":"Drag the observer carriage along its three detents to the far aperture. Press the brass TEST contact.","listen":"Stay quiet. Let the smaller voice answer in its own rhythm.","wait":"Stay still. Let the spindle make its own pattern."}[d.choice]
  line.text=str(d.feedback) if not str(d.feedback).is_empty() else caption
  if d.choice in ["listen","wait"]:line.text=caption+"  "+str(roundi(100.0*float(d.elapsed)/2.4))+"%"
 var creature=layer.get_node_or_null("TrialSpecimen")
 if is_instance_valid(creature) and not reduced_scene_motion:
  match str(d.choice):
   "echo":creature.scale=Vector2(1.0+.025*int(d.progress),1.0)
   "trace":creature.rotation=float(d.progress)*.045
   "reflect":creature.rotation=float(d.index)*PI/32.0
   "angle":creature.position.x=19+int(d.index)*5
func show_starter_experiment(id:String,choice:String):
 var contact=state.starter_contact_details(id)
 if state.starter_trial.is_empty():show_starter_contact(id);return
 modal=true;new_layer();layer.name="StarterExperiment"
 var hue=affinity_tint(contact.affinity)
 bureau_surface(layer,Vector2(8,8),Vector2(464,272),hue,34)
 layer.add_child(label(data_name(id).to_upper()+" / "+str(contact.options[choice].label),Vector2(19,13),Vector2(440,21),13,PAPER))
 starter_exhibit(id,hue)
 var instrument=starter_contact_instrument(id,choice,state.starter_trial_details())
 instrument.operated.connect(func(action):
  if is_instance_valid(layer) and layer.get_node_or_null("PhysicalStarterInstrument")==instrument:starter_experiment_action(action))
 instrument.exit_requested.connect(func():show_starter_contact(id))
 var line=label("",Vector2(20,219),Vector2(438,30),10,PAPER);line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;line.name="TrialFeedback";layer.add_child(line)
 layer.add_child(button("RETURN WITHOUT RECORDING",Vector2(20,252),Vector2(438,23),func():show_starter_contact(id)))
 refresh_starter_experiment()
'''+s[b:]
# Match the existing file's tab indent convention.
start=s.index('func starter_contact_instrument');end=s.index('func commit_initial_partner',start)
frag=s[start:end]
s=s[:start]+''.join(('\t'*(len(line)-len(line.lstrip(' ')))+line.lstrip(' ')) if line.startswith(' ') else line for line in frag.splitlines(True))+s[end:]
# Preserve actual elapsed-time witness while making a failed-save completion
# return to the unrecorded state instead of carrying a false receipt.
old='''\tif is_instance_valid(layer) and layer.name=="StarterExperiment" and state.starter_trial.get("choice","") in ["listen","wait"]:
\t\tvar id=str(state.starter_trial.id)
\t\tvar result=state.starter_experiment_tick(delta)
\t\tif result.get("complete",false):
\t\t\tstate.save_case();show_starter_contact(id)
\t\telse:refresh_starter_experiment()
'''
new='''\tif is_instance_valid(layer) and layer.name=="StarterExperiment" and state.starter_trial.get("choice","") in ["listen","wait"]:
\t\tvar id=str(state.starter_trial.id)
\t\tvar about_to_finish=float(state.starter_trial.elapsed)+minf(delta,.15)>=2.4
\t\tvar before=state.g.duplicate(true) if about_to_finish else {}
\t\tvar message=state.last_message
\t\tvar result=state.starter_experiment_tick(delta)
\t\tif result.get("complete",false):
\t\t\tif state.save_case():show_starter_contact(id)
\t\t\telse:
\t\t\t\tif not before.is_empty():state.g=before
\t\t\t\tstate.last_message=message;state.cancel_starter_experiment()
\t\t\t\tshow_panel("RECORD NOT SAVED","First contact was not recorded. You may retry without losing a partner or resource.",[["RETURN",func():show_starter_contact(id)]])
\t\telse:refresh_starter_experiment()
'''
assert old in s;s=s.replace(old,new,1)
needle='''\tif panel.name=="LiveRouteInstrument":
'''
insert='''\tif panel.name in ["StarterContact","StarterExperiment"]:
\t\tvar contact=panel.get_node_or_null("PhysicalStarterInstrument")
\t\tif is_instance_valid(contact):contact.grab_focus();return
'''
assert needle in s;s=s.replace(needle,insert+needle,1)
assert 'StarterExperimentField.gd' not in s and 'TrialNode_' not in s and 'TrialAction_' not in s and 'StarterGesture_' not in s
p.write_text(s)
print('Old starter menu and 2D schematic removed from active native path; existing explicit binding and state retained.')
