extends RefCounted
# Explicit central action registry. Physical key bindings are preserved from
# established builds; controller and keyboard now share one named vocabulary.
const KEYS={"field_left":[KEY_A,KEY_LEFT],"field_right":[KEY_D,KEY_RIGHT],"field_up":[KEY_W,KEY_UP],"field_down":[KEY_S,KEY_DOWN],"field_confirm":[KEY_E,KEY_SPACE,KEY_ENTER],"field_cancel":[KEY_ESCAPE,KEY_BACKSPACE],"field_terminal":[KEY_TAB],"field_partner":[KEY_Q],"field_sprint":[KEY_SHIFT],"field_cases":[KEY_J],"field_guide":[KEY_G],"field_party":[KEY_P],"field_kit":[KEY_I],"field_map":[KEY_L],"field_audio":[KEY_M],"field_projection":[KEY_V],"field_fullscreen":[KEY_F11]}
const JOY={"field_left":[JOY_BUTTON_DPAD_LEFT],"field_right":[JOY_BUTTON_DPAD_RIGHT],"field_up":[JOY_BUTTON_DPAD_UP],"field_down":[JOY_BUTTON_DPAD_DOWN],"field_confirm":[JOY_BUTTON_A],"field_cancel":[JOY_BUTTON_B],"field_guide":[JOY_BUTTON_LEFT_STICK],"field_terminal":[JOY_BUTTON_START],"field_partner":[JOY_BUTTON_X],"field_sprint":[JOY_BUTTON_LEFT_SHOULDER],"field_projection":[JOY_BUTTON_RIGHT_SHOULDER]}
static func install():
	for action in KEYS:
		if InputMap.has_action(action):continue
		InputMap.add_action(action,.35)
		for code in KEYS[action]:
			var ev=InputEventKey.new();ev.physical_keycode=code;InputMap.action_add_event(action,ev)
		for code in JOY.get(action,[]):
			var ev=InputEventJoypadButton.new();ev.button_index=code;InputMap.action_add_event(action,ev)
static func move_from_event(event:InputEvent)->Vector2i:
	for row in [["field_left",Vector2i.LEFT],["field_right",Vector2i.RIGHT],["field_up",Vector2i.UP],["field_down",Vector2i.DOWN]]:
		if event.is_action_pressed(row[0],false,true):return row[1]
	return Vector2i.ZERO
