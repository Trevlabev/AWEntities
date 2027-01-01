extends Control
## Physical exposure instrument. Draft manipulation never touches durable state.
## Only a completed mechanical operation emits an existing native command.
signal operated(command:String)
signal return_tools
const BRASS=Color("#c5a978")
const LIGHT=Color("#e6d9b8")
const DARK=Color("#10161a")
const EDGE=Color("#44535a")
const STEEL=Color("#8d9997")
const GREEN=Color("#92d5b7")
const RED=Color("#d99b83")
const TOOLS={
 "observe":["WITNESS LENS","Sweep the lens across the trace."],
 "inscribe":["RECORD SLOT","Feed the record under the reader."],
 "ground":["GROUND CONTACT","Seat the contact in the grounded socket."],
 "anchor":["ORIGIN CLAMP","Slide the latch around the origin pin."],
 "shield":["PROTECTIVE SHUTTER","Draw the shutter across the exposure."],
 "attune":["PHASE TUNER","Align the two traces: phase and gain."],
 "seal":["RELATION SEAL","Turn the locking wheel clockwise."],
 "stabilize":["FOCUS REGULATOR","Turn the regulator to recenter."]
}
var details:Dictionary={}
var tool:String=""
var values:Vector2=Vector2.ZERO
var target:Vector2=Vector2(.72,.76)
var drag_axis:int=-1
var dragging:bool=false
var committed:bool=false
var settling:float=0.0
var reduced:bool=false
var elapsed:float=0.0
var draw_clock:float=0.0
var message:String="SELECT AN INSTRUMENT"
func configure(d:Dictionary,low:bool=false):
 details=d.duplicate(true);reduced=low
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 accessibility_name="Physical ritual instrument. Choose a tool, then operate it."
 tooltip_text="Choose a tool below; drag its physical handle. Arrows adjust; confirm when seated. No exposure is committed before operation."
 # Different sites produce distinct visible reference traces. These are
 # presentation coordinates, never a second binding rule or hidden stat check.
 var site=str(d.get("site",""))
 target=Vector2(.65+float(posmod(site.hash(),4))*.075,.65+float(posmod(site.hash(),3))*.1)
 focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
 set_process(false)
func tuning_kind()->String:
 if bool(details.get("artifact",false)) or details.get("visual","")=="threshold":return "aperture"
 if details.get("visual","")=="void":return "vacancy"
 return "signal"
func tool_title()->String:
 if tool=="attune":
  return {"aperture":"APERTURE ALIGNMENT","vacancy":"VACANCY ALIGNMENT","signal":"PHASE TUNER"}[tuning_kind()]
 if tool=="shield" and tuning_kind()=="vacancy":return "PROTECT EMPTY PLACE"
 return str(TOOLS[tool][0])
func select_tool(id:String):
 if not TOOLS.has(id) or committed:return
 tool=id;values=Vector2(.12,.22) if tool=="attune" else Vector2.ZERO
 drag_axis=-1;dragging=false;message=str(TOOLS[tool][1])
 if tool=="attune" and tuning_kind()!="signal":message="Match the two open boundaries by adjusting angle and depth." if tuning_kind()=="aperture" else "Match the two empty footprints without filling them."
 if tool=="shield" and tuning_kind()=="vacancy":message="Move the protective frame around the empty place."
 tooltip_text=message
 accessibility_name=tool_title()+". "+message+" Arrow keys adjust; confirm when ready."
 set_process(not reduced);queue_redraw();grab_focus()
func is_ready()->bool:
 if tool.is_empty():return false
 if tool=="attune":return absf(values.x-target.x)<.09 and absf(values.y-target.y)<.12
 return values.x>=.91
func _finish_if_ready():
 if committed:return
 if not is_ready():
  message="ALIGN BOTH TRACES" if tool=="attune" else "COMPLETE THE MOVEMENT"
  queue_redraw();return
 committed=true;message="CONTACT RECORDED";queue_redraw()
 var chosen=tool
 if reduced:
  values=target if tool=="attune" else Vector2(1.0,values.y)
  operated.emit(chosen);return
 var final_value=target if tool=="attune" else Vector2(1.0,values.y)
 var motion=create_tween()
 motion.tween_property(self,"values",final_value,.17).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
 motion.parallel().tween_property(self,"settling",1.0,.17)
 motion.tween_callback(func():
  if is_instance_valid(self) and is_inside_tree():operated.emit(chosen))
func _process(delta:float):
 if reduced or tool.is_empty():return
 elapsed+=delta;draw_clock+=delta
 if draw_clock>=.067:draw_clock=0;queue_redraw()
func _label(p:Vector2,text:String,col:Color=LIGHT,sz:int=8):
 draw_string(ThemeDB.fallback_font,p,text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func _metal(box:Rect2,col:Color=EDGE):
 draw_rect(box,Color("#090d10"))
 draw_rect(box.grow(-1),col)
 draw_line(box.position+Vector2(1,1),box.position+Vector2(box.size.x-1,1),col.lightened(.38),1)
 draw_line(box.end-Vector2(box.size.x-1,1),box.end-Vector2(1,1),col.darkened(.45),1)
func _screw(at:Vector2):
 draw_circle(at,2.6,DARK);draw_circle(at,1.8,STEEL)
 draw_line(at-Vector2(1,1),at+Vector2(1,1),DARK,1)
func _handle(at:Vector2,r:float=6.0):
 draw_circle(at+Vector2(0,2),r+1,DARK)
 draw_circle(at,r,BRASS)
 draw_arc(at,r-1,PI,TAU,18,LIGHT,1.4,true)
 draw_arc(at,r-1,0,PI,18,Color("#6a5230"),1.5,true)
 draw_circle(at,2.0,DARK)
func _track(a:Vector2,b:Vector2,v:float):
 draw_line(a,b,DARK,9,true)
 draw_line(a,b,EDGE,5,true)
 draw_line(a,a.lerp(b,v),GREEN if is_ready() else BRASS,2.5,true)
 for i in range(1,6):
  var p=a.lerp(b,float(i)/6.0);var cross=(b-a).normalized().orthogonal()
  draw_line(p-cross*5,p+cross*5,STEEL,1,true)
func _slot(at:Vector2):
 draw_circle(at,8,DARK);draw_arc(at,7.5,0,TAU,24,BRASS,1.4,true);draw_circle(at,3.2,GREEN if is_ready() else EDGE)
func _wave(phase:float,gain:float,col:Color):
 var line=PackedVector2Array()
 for i in range(65):
  var t=float(i)/64.0
  var amp=5.0+gain*11.0
  var y=43.0+sin(t*TAU*2.0+phase*TAU)*amp
  line.append(Vector2(12+t*110,y))
 draw_polyline(line,col,1.5,true)
func _relation_trace(phase:float,gain:float,col:Color):
 var mode=tuning_kind()
 if mode=="signal":_wave(phase,gain,col);return
 if mode=="aperture":
  var tilt=(phase-.5)*25.0
  var w=17.0+gain*15.0
  var c=Vector2(67,43)
  var outline=PackedVector2Array([c+Vector2(-w+tilt,-15),c+Vector2(w+tilt,-15),c+Vector2(w-tilt,15),c+Vector2(-w-tilt,15),c+Vector2(-w+tilt,-15)])
  draw_polyline(outline,col,1.5,true)
  draw_line(c+Vector2(tilt,-15),c+Vector2(-tilt,15),Color(col,.45),1,true)
 else:
  var c=Vector2(42+phase*48,43)
  var w=13.0+gain*16.0
  # Leaving the inside unpainted is the actual visible invariant.
  draw_rect(Rect2(c-Vector2(w,15),Vector2(w*2,30)),col,false,1.5)
  for x in [-1,1]:
   draw_line(c+Vector2(x*w,-15),c+Vector2(x*w,-10),col,2)
   draw_line(c+Vector2(x*w,15),c+Vector2(x*w,10),col,2)
func _dial()->bool:return tool in ["seal","stabilize"]
func _vertical()->bool:return tool=="ground"
func _point()->Vector2:
 if _dial():return Vector2(67,53)+Vector2.from_angle(-PI/2.0+PI*values.x)*24
 if _vertical():return Vector2(67,29.0+50.0*values.x)
 return Vector2(22.0+90.0*values.x,54)
func handle_point(axis:int=0)->Vector2:
 if tool=="attune":return Vector2(20.0+94.0*(values.x if axis==0 else values.y),75 if axis==0 else 91)
 return _point()
func target_point(axis:int=0)->Vector2:
 if tool=="attune":return Vector2(20.0+94.0*(target.x if axis==0 else target.y),75 if axis==0 else 91)
 if _dial():return Vector2(67,77)
 if _vertical():return Vector2(67,79)
 return Vector2(112,54)
func _draw():
 _metal(Rect2(0,0,134,114),Color("#293337"))
 _metal(Rect2(4,17,126,82),Color("#192326"))
 for p in [Vector2(5,5),Vector2(129,5),Vector2(5,109),Vector2(129,109)]:_screw(p)
 draw_rect(Rect2(1,1,132,112),GREEN if committed else BRASS if has_focus() else EDGE,false,1)
 if committed and settling>0:draw_rect(Rect2(Vector2(3,3),Vector2(128,108)),Color(GREEN,.12*settling),false,2)
 if tool.is_empty():
  _metal(Rect2(13,28,108,45),Color("#232f33"))
  _label(Vector2(20,43),"DIRECT EXPOSURE",BRASS,9)
  _label(Vector2(22,57),"CHOOSE A TOOL",LIGHT,9)
  _label(Vector2(16,86),"NO TURN SPENT",GREEN,8)
  return
 _label(Vector2(12,12),tool_title(),BRASS,8 if tool_title().length()>18 else 9)
 if tool=="attune":
  draw_rect(Rect2(9,23,116,40),DARK)
  for x in range(15,125,14):draw_line(Vector2(x,24),Vector2(x,62),Color("#314146"),1)
  for y in range(28,62,9):draw_line(Vector2(10,y),Vector2(123,y),Color("#314146"),1)
  _relation_trace(target.x,target.y,GREEN);_relation_trace(values.x,values.y,LIGHT)
  _label(Vector2(7,72),"A" if tuning_kind()!="signal" else "P",STEEL,8);_track(Vector2(20,75),Vector2(114,75),values.x);_handle(handle_point(0),4.5)
  _label(Vector2(7,88),"D" if tuning_kind()!="signal" else "G",STEEL,8);_track(Vector2(20,91),Vector2(114,91),values.y);_handle(handle_point(1),4.5)
 elif _dial():
  var c=Vector2(67,53)
  draw_circle(c+Vector2(0,2),31,DARK);draw_circle(c,29,EDGE);draw_circle(c,25,Color("#172326"))
  draw_arc(c,25,-PI/2,PI/2,48,BRASS,4,true);draw_arc(c,25,-PI/2,-PI/2+PI*maxf(.002,values.x),32,GREEN,2,true)
  for i in range(7):
   var a=-PI/2+PI*i/6.0;var u=Vector2.from_angle(a)
   draw_line(c+u*27,c+u*31,STEEL,1,true)
  draw_line(c,_point(),BRASS,5,true);_handle(_point())
  _label(Vector2(30,92),"TURN TO LOCK",LIGHT,8)
 elif _vertical():
  var a=Vector2(67,29);var b=Vector2(67,79);_track(a,b,values.x);_slot(b)
  var p=_point()
  _metal(Rect2(p-Vector2(15,7),Vector2(30,14)),BRASS);draw_line(p+Vector2(0,7),p+Vector2(0,13),LIGHT,3)
  _label(Vector2(77,89),"EARTH",GREEN,8)
 else:
  var a=Vector2(22,54);var b=Vector2(112,54);_track(a,b,values.x);_slot(b)
  var p=_point()
  match tool:
   "observe":
    for i in range(10):
     var x=15+i*11
     draw_line(Vector2(x,29),Vector2(x,45+(i%3)*4),Color(GREEN,.45 if x<p.x else .12),1.2,true)
    draw_circle(p,12,DARK);draw_circle(p,9,Color("#28575a"));draw_arc(p,11,0,TAU,24,BRASS,2,true)
    draw_line(p-Vector2(7,0),p+Vector2(7,0),LIGHT,1,true)
    draw_line(Vector2(p.x,25),Vector2(p.x,84),Color(GREEN,.6),1.4,true)
   "inscribe":
    _metal(Rect2(96,39,22,30),EDGE);draw_line(Vector2(101,42),Vector2(101,66),DARK,3)
    _metal(Rect2(p-Vector2(9,12),Vector2(19,24)),Color("#b3a17b"))
    for y in [-6,-1,4]:draw_line(p+Vector2(-5,y),p+Vector2(6,y),DARK,1)
   "anchor":
    _metal(Rect2(101,35,19,38),STEEL)
    _metal(Rect2(p-Vector2(10,13),Vector2(16,26)),BRASS)
    draw_line(p+Vector2(2,-13),p+Vector2(13,-13),LIGHT,3)
    draw_line(p+Vector2(2,13),p+Vector2(13,13),LIGHT,3)
    draw_circle(Vector2(109,54),5,Color("#283437"))
   "shield":
    if tuning_kind()=="vacancy":
     draw_rect(Rect2(103,32,16,44),Color("#101719"))
     draw_rect(Rect2(101,30,20,48),GREEN if is_ready() else EDGE,false,1)
     _metal(Rect2(p-Vector2(12,24),Vector2(26,5)),STEEL)
     _metal(Rect2(p-Vector2(12,-19),Vector2(26,5)),STEEL)
     _metal(Rect2(p-Vector2(12,19),Vector2(5,38)),BRASS)
     draw_line(p+Vector2(12,-19),p+Vector2(12,-5),BRASS,2)
     draw_line(p+Vector2(12,5),p+Vector2(12,19),BRASS,2)
    else:
     draw_rect(Rect2(99,27,19,53),Color("#772f22") if not is_ready() else Color("#2b554b"))
     _metal(Rect2(p-Vector2(12,21),Vector2(24,42)),STEEL)
     for i in range(4):draw_line(p+Vector2(-8,-15+i*9),p+Vector2(8,-15+i*9),BRASS,2)
   _:_handle(p)
  var pulse=0.65 if reduced else .4+.25*sin(elapsed*5.0)
  draw_circle(Vector2(112,83),2.0,Color(GREEN if is_ready() else RED,pulse))
  _label(Vector2(15,91),"SEATED" if is_ready() else "MOVE TO CONTACT",GREEN if is_ready() else LIGHT,8)
 var lower="CONTACT RECORDED" if committed else "READY / RELEASE" if is_ready() else ("ALIGN BOUNDARIES" if tuning_kind()!="signal" else "ALIGN BOTH TRACES") if tool=="attune" else "DRAG / ARROWS + OK"
 _label(Vector2(12,109),lower,GREEN if is_ready() else STEEL,8)
func _move(p:Vector2):
 if tool=="attune":
  var x=clampf((p.x-20)/94.0,0,1)
  if drag_axis==0:values.x=x
  else:values.y=x
 elif _dial():
  var a=atan2(p.y-53,p.x-67)
  values.x=clampf((a+PI/2.0)/PI,0.0,1.0)
 elif _vertical():values.x=clampf((p.y-29)/50.0,0,1)
 else:values.x=clampf((p.x-22)/90.0,0,1)
 queue_redraw()
func _gui_input(event):
 if tool.is_empty() or committed:return
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
  if event.pressed:
   drag_axis=0
   if tool=="attune" and event.position.distance_to(handle_point(1))<event.position.distance_to(handle_point(0)):drag_axis=1
   dragging=event.position.distance_to(handle_point(drag_axis))<=14
   if dragging:grab_focus();accept_event()
  elif dragging:
   _move(event.position);dragging=false;accept_event();_finish_if_ready()
 elif event is InputEventMouseMotion and dragging:_move(event.position);accept_event()
 elif event.is_action_pressed("ui_cancel"):
  return_tools.emit();accept_event()
 elif event.is_action_pressed("ui_accept") or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_A) or (event is InputEventKey and event.pressed and event.physical_keycode==KEY_E):
  _finish_if_ready();accept_event()
 elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
  var increase=event.is_action_pressed("ui_right") or event.is_action_pressed("ui_up")
  var delta=.075 if increase else -.075
  if tool=="attune" and (event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down")):values.y=clampf(values.y+delta,0,1)
  else:values.x=clampf(values.x+delta,0,1)
  queue_redraw();accept_event()
