extends Control
# Inspect and select a real warning path. Only the parent commits State.
var app
var panel:Control
var submit:Callable
var selected=""
var confirm:Button
var details:Label
var left:Button
var right:Button
var left_line:ColorRect
var right_line:ColorRect
var meter:TextureRect
var bell:TextureRect
var gauge:TextureRect
var contact:TextureRect
func configure(host,root:Control,callback:Callable):
 app=host;panel=root;submit=callback
 name="WarningCircuitPreview";mouse_filter=Control.MOUSE_FILTER_IGNORE
 # The art is the selectable circuit: the two full illustrated endpoints
 # are buttons, and previewing a circuit never sends a warning.
 left=app.button("",Vector2(20,67),Vector2(132,139),func():select("relay_preserve"))
 right=app.button("",Vector2(328,67),Vector2(132,139),func():select("relay_quiet"))
 left.name="Chapter2Action_relay_preserve";right.name="Chapter2Action_relay_quiet"
 left.tooltip_text="Keep the monitored upper warning";right.tooltip_text="Disconnect; deliver a separate lower-crossing advisory"
 left.set_meta("preferred_focus",true);panel.add_child(left);panel.add_child(right)
 meter=app.image(left,app.texture("vox-receiver-rack"),Vector2(9,5),Vector2(114,103))
 bell=app.image(right,app.texture("switchback-warning-bell"),Vector2(3,10),Vector2(80,86))
 gauge=app.image(right,app.texture("switchback-water-gauge"),Vector2(86,9),Vector2(38,89))
 for item in [meter,bell,gauge]:item.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var a=app.label("UPPER CIRCUIT",Vector2(4,105),Vector2(124,15),11,Color("#d7c8a3"));a.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;left.add_child(a)
 var b=app.label("LOWER ADVISORY",Vector2(4,105),Vector2(124,15),11,Color("#d7c8a3"));b.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;right.add_child(b)
 var sub=app.label("Monitor the signal",Vector2(3,121),Vector2(126,12),9);sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;left.add_child(sub)
 sub=app.label("Disconnect the relay",Vector2(3,121),Vector2(126,12),9);sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;right.add_child(sub)
 # Small circuit diagram lines connect the physical source, not a
 # fabricated second instrument. They indicate the candidate path.
 left_line=app.rect(panel,Vector2(151,123),Vector2(39,2),Color("#536060"))
 right_line=app.rect(panel,Vector2(290,123),Vector2(39,2),Color("#536060"))
 contact=app.image(panel,app.texture("vox-copper-terminal"),Vector2(177,80),Vector2(126,93))
 contact.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var caption=app.label("RELAY TERMINAL",Vector2(167,178),Vector2(146,15),10,Color("#b4bfb5"));caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;panel.add_child(caption)
 details=app.label("Select the receiver rack or the village bell and gauge to inspect the route.",Vector2(20,211),Vector2(440,32),11,Color("#e3d5ae"))
 details.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;panel.add_child(details)
 confirm=app.button("FILE SELECTED WARNING",Vector2(155,249),Vector2(305,23),func():
  if not selected.is_empty():submit.call(selected))
 confirm.name="RelayRouteConfirm";confirm.disabled=true;panel.add_child(confirm)
func select(action:String):
 selected=action
 var preserve=action=="relay_preserve"
 left_line.color=Color("#a7d7a8") if preserve else Color("#536060")
 right_line.color=Color("#e3bf79") if not preserve else Color("#536060")
 left.modulate=Color.WHITE if preserve else Color("#a3a8a5")
 right.modulate=Color.WHITE if not preserve else Color("#a3a8a5")
 meter.modulate=Color("#e1eecf") if preserve else Color.WHITE
 details.text="Keep the upper channel monitored. The lower path stays open. Never record household voices." if preserve else "Disconnect the upper channel. Send the safe lower-crossing advisory without reopening the voice."
 confirm.text="FILE UPPER WARNING" if preserve else "FILE LOWER ADVISORY"
 confirm.disabled=false
 if not app.reduced_scene_motion and is_inside_tree():
  var line=left_line if preserve else right_line
  line.modulate.a=.2
  var tw=create_tween();tw.tween_property(line,"modulate:a",1.0,.25)
