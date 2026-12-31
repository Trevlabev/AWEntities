extends RefCounted
# Central field/controller defaults. Explicitly track only the events we
# installed so a profile switch never deletes independent remaps or keyboard input.
const KEYS={"field_left":[KEY_A,KEY_LEFT],"field_right":[KEY_D,KEY_RIGHT],"field_up":[KEY_W,KEY_UP],"field_down":[KEY_S,KEY_DOWN],"field_confirm":[KEY_E,KEY_SPACE,KEY_ENTER],"field_cancel":[KEY_ESCAPE,KEY_BACKSPACE],"field_terminal":[KEY_TAB],"field_partner":[KEY_Q],"field_sprint":[KEY_SHIFT],"field_cases":[KEY_J],"field_guide":[KEY_G],"field_party":[KEY_P],"field_kit":[KEY_I],"field_map":[KEY_L],"field_audio":[KEY_M],"field_projection":[KEY_V],"field_fullscreen":[KEY_F11],"field_coherence":[KEY_F]}
const JOY={"field_left":[JOY_BUTTON_DPAD_LEFT],"field_right":[JOY_BUTTON_DPAD_RIGHT],"field_up":[JOY_BUTTON_DPAD_UP],"field_down":[JOY_BUTTON_DPAD_DOWN],"field_confirm":[JOY_BUTTON_A],"field_cancel":[JOY_BUTTON_B],"field_guide":[JOY_BUTTON_LEFT_STICK],"field_terminal":[JOY_BUTTON_START],"field_partner":[JOY_BUTTON_X],"field_sprint":[JOY_BUTTON_LEFT_SHOULDER],"field_projection":[JOY_BUTTON_RIGHT_SHOULDER],"field_coherence":[JOY_BUTTON_Y]}
const DECK_EXTRA={"field_cases":[JOY_BUTTON_BACK],"field_map":[JOY_BUTTON_RIGHT_STICK]}
const MODES=["Automatic","Standard","Steam Deck"]
const DECK_TRIGGER_ACTIONS={JOY_AXIS_TRIGGER_LEFT:"field_kit",JOY_AXIS_TRIGGER_RIGHT:"field_party"}
static var managed_events:Dictionary={}
static var active_profile="Standard"
static func steam_deck_detected()->bool:
 if OS.has_feature("web"):return false
 for v in ["SteamDeck","STEAM_DECK","AWENTITIES_STEAM_DECK"]:
  if OS.get_environment(v).to_lower() in ["1","true","yes"]:return true
 if OS.get_cmdline_user_args().has("--steam-deck"):return true
 if OS.has_feature("linux"):
  var vendor=FileAccess.get_file_as_string("/sys/class/dmi/id/sys_vendor").strip_edges().to_lower()
  var product=FileAccess.get_file_as_string("/sys/class/dmi/id/product_name").strip_edges().to_lower()
  if vendor.contains("valve") and (product.contains("jupiter") or product.contains("galileo") or product.contains("steam deck")):return true
 for device in Input.get_connected_joypads():
  if Input.get_joy_name(device).to_lower().contains("steam deck"):return true
 return false
static func choose_profile(mode:String="Automatic")->String:
 if mode=="Steam Deck":return "Steam Deck"
 if mode=="Standard":return "Standard"
 return "Steam Deck" if steam_deck_detected() else "Standard"
static func add_managed(action:String,event:InputEvent):
 if not InputMap.has_action(action):InputMap.add_action(action,.35)
 if InputMap.action_has_event(action,event):return
 InputMap.action_add_event(action,event)
 if not managed_events.has(action):managed_events[action]=[]
 managed_events[action].append(event)
static func install(mode:String="Automatic")->String:
 for action in KEYS:
  if not InputMap.has_action(action):
   InputMap.add_action(action,.35)
   for code in KEYS[action]:
    var ev=InputEventKey.new();ev.physical_keycode=code;InputMap.action_add_event(action,ev)
 for action in managed_events:
  if InputMap.has_action(action):
   for ev in managed_events[action]:InputMap.action_erase_event(action,ev)
 managed_events.clear()
 active_profile=choose_profile(mode)
 for action in JOY:
  for code in JOY[action]:
   var ev=InputEventJoypadButton.new();ev.button_index=code;add_managed(action,ev)
 if active_profile=="Steam Deck":
  for action in DECK_EXTRA:
   for code in DECK_EXTRA[action]:
    var ev=InputEventJoypadButton.new();ev.button_index=code;add_managed(action,ev)
  for index in DECK_TRIGGER_ACTIONS:
   var ev=InputEventJoypadMotion.new();ev.axis=index;ev.axis_value=1.0;add_managed(DECK_TRIGGER_ACTIONS[index],ev)
  # Engine UI focus (title, dialogue, menus, battle rows) accepts stick directions.
  for row in [["ui_left",JOY_AXIS_LEFT_X,-1.0],["ui_right",JOY_AXIS_LEFT_X,1.0],["ui_up",JOY_AXIS_LEFT_Y,-1.0],["ui_down",JOY_AXIS_LEFT_Y,1.0]]:
   var ev=InputEventJoypadMotion.new();ev.axis=row[1];ev.axis_value=row[2];add_managed(row[0],ev)
 return active_profile
static func move_from_event(event:InputEvent)->Vector2i:
 for row in [["field_left",Vector2i.LEFT],["field_right",Vector2i.RIGHT],["field_up",Vector2i.UP],["field_down",Vector2i.DOWN]]:
  if event.is_action_pressed(row[0],false,true):return row[1]
 return Vector2i.ZERO
