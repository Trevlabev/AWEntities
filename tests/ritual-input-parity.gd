extends SceneTree
var count=0
var fail=0
func ck(ok:bool,msg:String):
 count+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func touch(n:Control,p:Vector2,pressed:bool):
 var e=InputEventScreenTouch.new();e.index=0;e.pressed=pressed;e.position=n.get_global_transform_with_canvas()*p;root.push_input(e,true);await process_frame
func swipe(n:Control,p:Vector2,relative:Vector2):
 var e=InputEventScreenDrag.new();e.index=0;e.position=n.get_global_transform_with_canvas()*p;e.relative=relative;root.push_input(e,true);await process_frame
func tap(n:Control,p:Vector2):
 await touch(n,p,true);await touch(n,p,false);await process_frame
func gesture(n:Control,p:Vector2,z:Vector2):
 await touch(n,p,true);await swipe(n,z,z-p);await touch(n,z,false);await process_frame
func key_event(code:Key,down:bool):
 var e=InputEventKey.new();e.physical_keycode=code;e.keycode=code;e.pressed=down;root.push_input(e,true);await process_frame
func key_press(code:Key):
 await key_event(code,true);await key_event(code,false)
func pad_button(btn:JoyButton,down:bool):
 var e=InputEventJoypadButton.new();e.button_index=btn;e.pressed=down;root.push_input(e,true);await process_frame
func pad_press(btn:JoyButton):
 await pad_button(btn,true);await pad_button(btn,false)
func run():
 ck(OS.get_environment("AWE_RITUAL_OVERLAY").is_empty() or ProjectSettings.load_resource_pack(OS.get_environment("AWE_RITUAL_OVERLAY"),true),"exact candidate overlay")
 load("res://scripts/InputBindings.gd").install("Standard")
 print("UI ACCEPT MAP ",InputMap.action_get_events("ui_accept"))
 print("UI RIGHT MAP ",InputMap.action_get_events("ui_right"))
 var rules=load("res://scripts/DirectExposure.gd")
 var site="motel:wild61"
 var a=rules.new_actions(site);var d:Dictionary=rules.replay({"site":site,"actions":a});d.site=site;d.clue=rules.relation_clue(site,d)
 var n=load("res://scripts/LiveEntityRitual.gd").new();n.position=Vector2(10,10);n.size=Vector2(357,164);n.configure(d,true);root.add_child(n);await process_frame;await process_frame
 var receipts:Array=[]
 n.operated.connect(func(command):receipts.append(command))
 await tap(n,n.point_for(1));ck(receipts==["ground"],"touch tap sends one ground command")
 a.append("ground");d=rules.replay({"site":site,"actions":a});d.site=site;n.refresh_receipt(d)
 var p=n.point_for(0);var z=n.drag_target(0)
 await gesture(n,p,p);ck(receipts.size()==1,"touch incomplete motion no receipt")
 await gesture(n,p,z);ck(receipts==["ground","observe"],"touch drag sends one observation")
 a.append("observe");d=rules.replay({"site":site,"actions":a});d.site=site;n.refresh_receipt(d)
 ck(n.suggested==[4],"keyboard focus at next physical dial")
 n.grab_focus();await key_press(KEY_ENTER)
 for i in range(4):await key_press(KEY_RIGHT)
 await key_press(KEY_ENTER)
 ck(receipts==["ground","observe","attune"],"keyboard rotate and confirm physical attunement")
 a.append("attune");d=rules.replay({"site":site,"actions":a});d.site=site;n.refresh_receipt(d)
 n.grab_focus();await pad_press(JOY_BUTTON_A)
 for i in range(4):await pad_press(JOY_BUTTON_DPAD_RIGHT)
 await pad_press(JOY_BUTTON_A)
 ck(receipts==["ground","observe","attune","anchor"],"mapped joypad gesture selects, drags and confirms anchor")
 a.append("anchor");d=rules.replay({"site":site,"actions":a});d.site=site;n.refresh_receipt(d)
 n.grab_focus();await pad_press(JOY_BUTTON_A)
 for i in range(4):await pad_press(JOY_BUTTON_DPAD_RIGHT)
 await pad_press(JOY_BUTTON_A)
 ck(receipts==["ground","observe","attune","anchor","seal"],"mapped joypad finishes actual seal command")
 if receipts.size()==5:
  a.append("seal");ck(rules.replay({"site":site,"actions":a}).status=="bound","native replay confirms genuine binding")
 print("RITUAL INPUT PARITY ",count," FAILURES ",fail)
 quit(1 if fail else 0)
