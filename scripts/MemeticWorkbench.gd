extends Control
## A visible, transient physical interface for the native Memetic experiment.
## The receiver, recorded words and reels are drawn as objects, not action
## codes. Only the already-authorized State action commits a fact.
signal operated(action:String)
signal draft_changed(order:Array)
const PAPER=Color("#d9cfb2")
const INK=Color("#12191e")
const GOLD=Color("#d0ae76")
const GREEN=Color("#9bd7bd")
const RED=Color("#dcaa98")
const RIM=Color("#53616a")
const WAVES=[[2,6,13,7,2,9,3],[3,12,4,10,4,12,3],[2,4,6,12,10,3,2]]
var kind:String=""
var prop:Texture2D
var stage_index:int
var order:Array=[0,2,1]
var drag_index:int=-1
var focus_index:int=0
var cursor_pos:Vector2
var carried:bool=false
var callback_busy:bool=false
static func mode_for(opts:Array,id:String)->String:
 var actions=opts.map(func(o):return str(o[1]))
 if actions.has("memetic_speak_dark"):return "studio"
 if actions.has("memetic_seal_tape"):return "archive"
 if actions.has("memetic_isolate_receiver"):return "chamber"
 if id.contains("voice-woods-test") and actions.has("memetic_commit"):return "woods"
 return ""
func configure(which:String,texture:Texture2D,index:int):
 kind=which;prop=texture;stage_index=index;mouse_filter=MOUSE_FILTER_STOP;focus_mode=FOCUS_ALL;set_process(false)
 focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
 tooltip_text="Drag the movable object into its matching position. Arrow keys select or arrange; confirm operates the focused control."
func note(p:Vector2,text_value:String,col:Color=PAPER,sz:int=10):
 draw_string(ThemeDB.fallback_font,p,text_value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func field(r:Rect2,col:Color=INK):
 draw_rect(r,col);draw_rect(r,RIM,false,1.)
func line_sample(pos:Vector2,no:int,col:Color):
 draw_line(pos-Vector2(7,0),pos+Vector2(70,0),RIM)
 for i in range(7):
  var x=pos+Vector2(i*9,0);var y=float(WAVES[no][i])
  draw_line(x-Vector2(0,y),x+Vector2(0,y),col,2.,true)
func slot(r:Rect2,no:int,c:Color):
 field(r,Color("#252e35"));line_sample(r.position+Vector2(20,r.size.y/2),no,c)
func _draw():
 field(Rect2(Vector2.ZERO,size),Color("#192126"))
 if kind=="woods":
  note(Vector2(12,17),"ORIGINAL CALL   /   FILED BY LENA",GREEN)
  note(Vector2(12,84),"GROVE ECHO   /   RESTORE THE PHRASE",GOLD)
  for i in range(3):
   var r=Rect2(30+i*128,24,118,45);slot(r,i,GREEN)
   r.position.y=91;slot(r,int(order[i]),GOLD)
   if i==focus_index and has_focus():draw_rect(r,GOLD,false,2.)
  if drag_index>=0:slot(Rect2(cursor_pos-Vector2(59,22),Vector2(118,45)),int(order[drag_index]),PAPER)
  note(Vector2(12,153),"Compare each shape, not a presumed speaker.",PAPER,9)
 elif kind=="studio":
  note(Vector2(12,18),"THE LAMP IS DARK. THE MICROPHONE HAS NO MAINS POWER.",GREEN,9)
  if prop!=null:draw_texture_rect(prop,Rect2(332,18,88,115),false)
  for i in range(2):
   var r=Rect2(14,34+52*i,258,38)
   if carried and i==drag_index:r.position=cursor_pos-Vector2(129,19)
   field(r,PAPER);note(r.position+Vector2(8,23),["THE LAMP IS ON.","THE LAMP STAYS DARK."][i],INK,12)
   if has_focus() and (i==focus_index):draw_rect(r,GOLD,false,2.)
  note(Vector2(301,144),"SPEAK INTO MIC",GOLD)
 elif kind=="archive":
  note(Vector2(12,18),"ORIGINAL REEL "+("A" if stage_index==0 else "B")+"   /   PROTECT ITS UNEDITED RECORD",GREEN)
  var tape=Rect2(24,30,140,106)
  if carried:tape.position=cursor_pos-tape.size/2
  if prop!=null:draw_texture_rect(prop,tape,false)
  var sleeve=Rect2(245,34,175,104);field(sleeve,Color("#aaa18a"))
  draw_rect(Rect2(257,46,151,80),Color("#7d7768"),false,1)
  note(Vector2(267,66),"EVIDENCE SLEEVE",INK,12)
  note(Vector2(267,85),"ORIGINAL "+("A" if stage_index==0 else "B"),INK,10)
  note(Vector2(267,110),"NO OVERWRITING",INK,10)
  if has_focus():draw_rect(tape,GOLD,false,2.)
 elif kind=="chamber":
  note(Vector2(12,18),("LEFT" if stage_index==0 else "RIGHT")+" RECEIVER / INDIVIDUAL RHYTHM",GREEN)
  if prop!=null:draw_texture_rect(prop,Rect2(15,29,125,110),false)
  var socket=Vector2(238,77)
  var end=cursor_pos if carried else socket
  draw_polyline(PackedVector2Array([Vector2(132,90),Vector2(163,90),Vector2(163,110),Vector2(198,110),end]),GOLD,5,true)
  draw_rect(Rect2(socket-Vector2(8,10),Vector2(16,20)),RIM,false,2.)
  draw_rect(Rect2(end-Vector2(9,6),Vector2(18,12)),GOLD)
  note(Vector2(188,54),"SHARED CLOCK",RED,10)
  field(Rect2(316,39,104,94),Color("#28343a"))
  draw_circle(Vector2(368,77),12,RIM,false,2)
  note(Vector2(327,113),"ISOLATED",GREEN,10)
  if has_focus():draw_rect(Rect2(end-Vector2(12,10),Vector2(24,20)),PAPER,false,1.)
 if carried or drag_index>=0:
  var target=Rect2()
  match kind:
   "woods":
    if Rect2(30,91,374,45).has_point(cursor_pos):
     target=Rect2(30+clampi(floori((cursor_pos.x-30)/128),0,2)*128,91,118,45)
   "studio":target=Rect2(300,15,130,130)
   "archive":target=Rect2(245,34,175,104)
   "chamber":target=Rect2(316,39,104,94)
  if target.has_area():_register(target,target.has_point(cursor_pos))
 elif has_focus() and kind=="woods":
  _register(Rect2(30+128*focus_index,91,118,45),false)

# Moving registration marks show the active control. A double edge indicates
# pointer overlap only. Never report whether the experiment is correct.
var registration_static:=true
var _travel:=0.0
var _last_box:=Rect2()
func _register(box:Rect2,inside:bool):
 if box!=_last_box:
  _last_box=box
  _travel=0.0 if registration_static else 1.0
  set_process(_travel>0)
 var bounds=box.grow(1+3*_travel*_travel).intersection(Rect2(Vector2.ONE,size-Vector2.ONE*2))
 var tint=Color("#fae8bb") if inside else GOLD
 for x in [-1,1]:
  for y in [-1,1]:
   var pt=bounds.get_center()+bounds.size*Vector2(x,y)*0.5
   var arm=minf(9.0,bounds.size.y*0.34)
   var mark=PackedVector2Array([pt-Vector2(x*arm,0),pt,pt-Vector2(0,y*arm)])
   draw_polyline(mark,Color("#10161c"),3)
   draw_polyline(mark,tint,1)
 if inside:draw_rect(bounds.grow(-3),tint,false,1)
func _process(delta:float):
 _travel=maxf(0.0,_travel-delta*6)
 if _travel==0:set_process(false)
 queue_redraw()
func current_action()->String:
 if kind=="woods":return "memetic_commit" if order==[0,1,2] else "memetic_wrong"
 if kind=="studio":return "memetic_speak_dark" if focus_index==1 else "memetic_repeat_prediction"
 return "memetic_seal_tape" if kind=="archive" else "memetic_isolate_receiver"
func send_action():
 if callback_busy:return
 callback_busy=true;operated.emit(current_action())
func _gui_input(event:InputEvent):
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
  var p=event.position
  if event.pressed:
   grab_focus()
   if kind=="woods":
    if Rect2(30,91,374,45).has_point(p):drag_index=clampi(floori((p.x-30)/128),0,2);focus_index=drag_index
   elif kind=="studio":
    for i in range(2):
     if Rect2(14,34+52*i,258,38).has_point(p):drag_index=i;focus_index=i;carried=true
   elif kind=="archive" and Rect2(24,30,140,106).has_point(p):carried=true;drag_index=0
   elif kind=="chamber" and p.distance_to(Vector2(238,77))<22:carried=true;drag_index=0
   cursor_pos=p;queue_redraw();accept_event()
  else:
   if kind=="woods" and drag_index>=0 and Rect2(30,91,374,45).has_point(p):
    var dest=clampi(floori((p.x-30)/128),0,2);var tmp=order[dest];order[dest]=order[drag_index];order[drag_index]=tmp;focus_index=dest
    if dest!=drag_index:draft_changed.emit(order.duplicate())
   var committed=carried and ((kind=="studio" and Rect2(300,15,130,130).has_point(p)) or (kind=="archive" and Rect2(245,34,175,104).has_point(p)) or (kind=="chamber" and Rect2(316,39,104,94).has_point(p)))
   carried=false;drag_index=-1;queue_redraw();accept_event()
   if committed:send_action()
 elif event is InputEventMouseMotion and (carried or drag_index>=0):
  cursor_pos=event.position;queue_redraw();accept_event()
 elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
  var delta=-1 if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up") else 1
  if kind=="woods":
   var dest=posmod(focus_index+delta,3)
   # Direction moves the selected echo segment; no answer is chosen for the player.
   if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
    var tmp=order[dest];order[dest]=order[focus_index];order[focus_index]=tmp
    if dest!=focus_index:draft_changed.emit(order.duplicate())
   focus_index=dest
  elif kind=="studio":focus_index=posmod(focus_index+delta,2)
  queue_redraw();accept_event()
 elif event.is_action_pressed("ui_accept") or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_A):
  send_action();accept_event()
