extends SceneTree
const S=preload("res://scripts/State.gd")
var passes=0
var fails=0
func ck(ok:bool,n:String):
 if ok:passes+=1;print("PASS ",n)
 else:fails+=1;push_error(n)
func _initialize():call_deferred("run")
func walk(s:S,id:String)->bool:
 var pt=s.field_points().filter(func(p):return p.id==id)
 if pt.is_empty():return false
 var route=s.route(Vector2i(pt[0].x,pt[0].y))
 if route.is_empty():return false
 for step in route.steps:
  if not s.step(step.x,step.y):return false
 return s.nearby(id)
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.state.new_case();m.text_speed="Instant"
 m.opening_shots=JSON.parse_string(FileAccess.get_file_as_string("res://data/opening.json"))
 m.begin_field_prologue();await process_frame
 ck(m.field_lines.size()==3,"mandatory scripted handoff contains only three beats")
 ck(m.field_text.visible_ratio==1.0 and m.field_next.text!="REVEAL TEXT","Instant text preference honored in scripted opening")
 ck(not m.state.flag("register") and m.state.g.observations.is_empty(),"opening only presents, cannot register or invent evidence")
 m.advance_opening();m.advance_opening();await process_frame
 ck(m.field_next.text=="TAKE CONTROL","third scripted beat visibly grants field control")
 m.finish_opening();await process_frame;await process_frame
 ck(m.hint.text.contains("Adrian Mercer") and m.hint.text.contains("desk"),"fresh objective identifies actual person and location")
 ck(m.guide_active and m.wayfinding.guide_steps.size()>0 and m.wayfinding.guide_targets.any(func(t):return t.id=="register" and not t.optional),"fresh guide visibly routes to actual registration")
 var tip=m.hud.get_node_or_null("FieldControlsTip") as Label
 ck(tip!=null and tip.visible and tip.text.contains("WASD") and tip.text.contains("CLICK") and tip.text.contains("E"),"visible first-field movement and interaction instructions")
 ck(not m.party_button.visible,"unavailable party command does not occupy fresh recruit HUD")
 var before=m.state.g.duplicate(true)
 ck(InputMap.has_action("field_guide") and InputMap.action_get_events("field_guide").size()>=2,"guide has central keyboard and controller binding")
 var toggle=InputEventKey.new();toggle.physical_keycode=KEY_G;toggle.pressed=true;m._unhandled_input(toggle);await process_frame
 ck(not m.guide_active and m.wayfinding.guide_steps.is_empty() and m.state.g==before,"keyboard guidance toggle is presentation only")
 var joy=InputEventJoypadButton.new();joy.button_index=JOY_BUTTON_LEFT_STICK;joy.pressed=true;m._unhandled_input(joy);await process_frame
 ck(m.guide_active and not m.wayfinding.guide_steps.is_empty(),"controller guide toggle equivalent")
 m.toggle_guide();await process_frame;m.guide_active=true;m.load_presentation_preferences()
 ck(not m.guide_active,"explicit guide preference survives settings reload")
 var s=S.new();ck(walk(s,"rhea-reception"),"ordinary steps reach Rhea before registration")
 var r=s.interact("rhea-reception")
 ck(r.pages.any(func(p):return "We had a system" in str(p.text)) and r.pages.any(func(p):return "You were in her intake?" in str(p.text)),"relocated emotional beats available through real voluntary interaction")
 ck(not s.flag("register") and s.g.credits==0,"optional narrative cannot alter mandatory progress")
 var dir=OS.get_environment("AWE_105_FIXTURES")
 var signal_case=S.new();ck(signal_case.load_case(dir+"/return-signal-before.json"),"earned signal house record restores")
 m.state=signal_case;m.start_case();await process_frame;await process_frame
 ck(m.action_button.visible and m.action_button.text.contains("\n") and m.action_button.text.contains("TEST INDEPENDENT CIRCUITS"),"long actual field action has a readable two-line name")
 ck(m.action_button.tooltip_text.contains("TEST INDEPENDENT CIRCUITS") and m.action_button.accessibility_name.contains("TEST INDEPENDENT CIRCUITS"),"full action name available to accessible controls")
 ck(m.hint.autowrap_mode==TextServer.AUTOWRAP_WORD_SMART and m.hint.max_lines_visible>=2,"objective supports more than one visible line")
 var eval=S.new();ck(eval.load_case(dir+"/chapter-before-rhea.json"),"earned evaluation record restores")
 ck(walk(eval,"rival"),"actual rival reached")
 var encounter=eval.interact("rival");ck(encounter.kind=="battle" and eval.g.battle.kind=="rival","actual evaluation creates native opponent")
 ck(encounter.pages.any(func(p):return "PP" in str(p.text) and "½×" in str(p.text)),"intro explains affinity forecasts and resources before action")
 m.state=eval;m.start_case();await process_frame;await process_frame;m.build_battle();await process_frame;await process_frame
 var cue=m.battle_layer.get_node_or_null("EvaluationTacticalCue") as Label
 ck(cue!=null and cue.visible and cue.text==eval.evaluation_guidance(),"persistent actionable rival guidance independent of technique focus")
 var controls=m.battle_controls.find_children("*","Button",true,false)
 for b in controls:
  if b.has_meta("move_id") and not b.disabled:b.grab_focus();break
 await process_frame
 ck(cue!=null and cue.text==eval.evaluation_guidance(),"focusing a technique does not overwrite tactical lesson")
 if eval.g.battle!=null:
  eval.action("move","Guard")
  eval.g.party[int(eval.g.active)].pp["Disrupt"]=0
  ck(not "Disrupt" in eval.evaluation_guidance() and "Guard" in eval.evaluation_guidance(),"surge guidance does not offer exhausted Disrupt")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame;print("FIELD INITIATION QA ",passes," checks / ",fails," failures");quit(1 if fails else 0)
