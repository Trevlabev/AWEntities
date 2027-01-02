extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func frame():
 await process_frame;await process_frame
func joy(a,index):
 var e=InputEventJoypadButton.new();e.button_index=index;e.pressed=true
 a._unhandled_input(e);await frame()
func run():
 var s=S.new();ck(s.load_case("user://195-echolet-two-habitats.json"),"genuine field party")
 var initial=s.g.party.map(func(u):return u.specimen_id)
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await frame()
 a.state=s;a.start_case();a.cancel_cast_intro();await frame()
 a.show_party_order();await frame()
 ck(root.gui_get_focus_owner()!=null and root.gui_get_focus_owner().name=="PartyOrderSlot_0","controller begins on first occupied slot")
 var source=a.layer.get_node("PartyOrderSlot_2");source.grab_focus()
 await joy(a,JOY_BUTTON_A)
 ck(a.layer.get_node("PartyOrderSlot_2").text=="SELECTED" and root.gui_get_focus_owner().name=="PartyOrderSlot_2","gamepad confirm selects source and preserves focus")
 var target=a.layer.get_node("PartyOrderSlot_1");target.grab_focus()
 await joy(a,JOY_BUTTON_A)
 ck(s.g.party.map(func(u):return u.specimen_id)==[initial[0],initial[2],initial[1]] and root.gui_get_focus_owner().name=="PartyOrderSlot_1","gamepad confirm commits order and focuses destination")
 var back=a.layer.get_node("PartyOrderBack");back.grab_focus();await joy(a,JOY_BUTTON_A)
 ck(a.layer.name=="PartyRoster" and root.gui_get_focus_owner().name=="PartyDetails_1","return focuses moved specimen")
 a.queue_free();await frame()
 print("PARTY FOCUS ",n," checks ",f," failures")
 quit(0 if f==0 else 1)
