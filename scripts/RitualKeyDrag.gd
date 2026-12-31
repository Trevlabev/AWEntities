extends Control
signal placed
var object:TextureRect
var tray:TextureRect
var home:Vector2
var drag_offset:Vector2
var carrying:bool
func configure(key:TextureRect,dish:TextureRect):
 object=key;tray=dish;home=key.position;mouse_filter=MOUSE_FILTER_STOP
 tooltip_text="Take the key from its rack and place it in the enamel dish."
func _gui_input(event):
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
  var p=event.position+position
  if event.pressed and Rect2(object.position,object.size).has_point(p):
   carrying=true;drag_offset=object.position-p;accept_event()
  elif not event.pressed and carrying:
   carrying=false;accept_event()
   if Rect2(tray.position+Vector2(8,4),tray.size-Vector2(16,8)).has_point(p):
    placed.emit()
   else:object.position=home
 elif event is InputEventMouseMotion and carrying:
  object.position=event.position+position+drag_offset;accept_event()
