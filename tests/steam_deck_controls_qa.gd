extends SceneTree
const Bindings=preload("res://scripts/InputBindings.gd")
var checks=0
var fails=0
func ck(ok:bool,message:String):
 if ok:checks+=1;print("PASS ",message)
 else:fails+=1;push_error("FAIL "+message)
func _initialize():call_deferred("run")
func joy(button_index:int,pressed=true)->InputEventJoypadButton:
 var e=InputEventJoypadButton.new();e.button_index=button_index;e.pressed=pressed;return e
func axis(axis_index:int,value:float)->InputEventJoypadMotion:
 var e=InputEventJoypadMotion.new();e.axis=axis_index;e.axis_value=value;return e
func has_button(action:String,index:int)->bool:
 return InputMap.action_get_events(action).any(func(e):return e is InputEventJoypadButton and e.button_index==index)
func run():
 OS.set_environment("AWENTITIES_STEAM_DECK","1")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 ck(m.controller_mode=="Automatic" and m.controller_profile=="Steam Deck","Steam Deck environment selects native preset automatically")
 ck(has_button("field_confirm",JOY_BUTTON_A) and has_button("field_cancel",JOY_BUTTON_B),"A confirm, B cancel")
 ck(has_button("field_cases",JOY_BUTTON_BACK) and has_button("field_map",JOY_BUTTON_RIGHT_STICK),"View case file and R3 local map")
 ck(has_button("field_sprint",JOY_BUTTON_LEFT_SHOULDER) and has_button("field_projection",JOY_BUTTON_RIGHT_SHOULDER),"shoulder sprint and projection")
 ck(is_instance_valid(m.title_layer) and is_instance_valid(m.get_viewport().gui_get_focus_owner()),"Deck title screen has immediate controller focus")
 m.show_controller_settings(true);await process_frame
 ck(m.layer.name=="ControllerSettings" and m.layer.get_node_or_null("ControllerSteamDeck")!=null,"profile selection reachable without a keyboard")
 m.set_controller_mode("Standard",false);ck(m.controller_profile=="Standard" and not has_button("field_cases",JOY_BUTTON_BACK),"explicit standard override survives Deck detection")
 var custom=joy(JOY_BUTTON_MISC1);InputMap.action_add_event("field_cases",custom)
 m.set_controller_mode("Steam Deck",false);ck(has_button("field_cases",JOY_BUTTON_BACK) and has_button("field_cases",JOY_BUTTON_MISC1),"profile change preserves independent custom controller binding")
 m.set_controller_mode("Automatic",false);m.show_title();await process_frame;m.start_case();await process_frame
 ck(m.field_controls_tip.text.contains("LEFT STICK") and m.field_controls_tip.text.contains("A"),"field HUD teaches active Deck controls")
 m._unhandled_input(joy(JOY_BUTTON_BACK));await process_frame
 ck(m.modal and is_instance_valid(m.layer),"View opens current case file");m.close_panel()
 m._unhandled_input(joy(JOY_BUTTON_RIGHT_STICK));await process_frame
 ck(m.layer.name=="FieldMapTerminal","R3 opens actual local map");m.close_panel()
 m._unhandled_input(joy(JOY_BUTTON_B));await process_frame
 ck(m.layer.name=="FieldTerminal","B opens terminal in field");m._unhandled_input(joy(JOY_BUTTON_B));await process_frame
 ck(not m.modal,"B returns from terminal")
 m._unhandled_input(axis(JOY_AXIS_TRIGGER_LEFT,0.9));await process_frame
 ck(m.modal,"L2 opens native field kit");m.close_panel()
 m._unhandled_input(axis(JOY_AXIS_TRIGGER_LEFT,0.95));await process_frame
 ck(not m.modal,"held trigger does not reopen menu")
 m._unhandled_input(axis(JOY_AXIS_TRIGGER_LEFT,0.0));m._unhandled_input(axis(JOY_AXIS_TRIGGER_LEFT,0.9));await process_frame
 ck(m.modal,"trigger release rearms next press");m.close_panel()
 m._unhandled_input(axis(JOY_AXIS_TRIGGER_LEFT,0.0));m._unhandled_input(axis(JOY_AXIS_TRIGGER_RIGHT,0.9));await process_frame
 ck(m.modal,"R2 opens native party");m.close_panel()
 m.set_controller_mode("Standard",false);var prefs=ConfigFile.new();ck(prefs.load(m.PRESENTATION_SETTINGS)==OK and prefs.get_value("presentation","controller_mode")=="Standard","explicit controller preference persisted")
 m.set_controller_mode("Automatic",false)
 for p in m.find_children("*","AudioStreamPlayer",true,false):p.stop()
 m.queue_free();await process_frame;print("STEAM DECK INPUT ",checks," passed / ",fails," failed");quit(1 if fails else 0)
