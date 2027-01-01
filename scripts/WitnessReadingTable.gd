extends Control
## Presentation only: compare the observations already committed by the
## native ritual. A draft record is never an exposure action.
signal selection_changed(ready:bool)
signal request_submit_focus
signal request_back
const INK=Color("#172126")
const BRASS=Color("#d3b67f")
const PAPER=Color("#e3ddc6")
const SUB=Color("#a9b8b8")
const GREEN=Color("#9ed0b8")
const READINGS={
 "office:wild62":[
  ["WOMAN / OFFICE","2 clicks | pause | 1 click","res://assets/ui/evidence/record-telephone.png"],
  ["MAN / HALL","2 clicks | pause | 1 click","res://assets/ui/evidence/record-telephone.png"],
  ["CHILD / STAIRS","2 clicks | pause | 1 click","res://assets/ui/evidence/record-telephone.png"]],
 "astral_gallery:gallery-wild24":[
  ["OFFICE / BRASS","Origin mark 06","res://assets/world/dressing/finish-bureau-desk.png"],
  ["STATION / IRON","Origin mark 06","res://assets/encounter/arenas/battle-broadcast-station.webp"],
  ["ARCH / STONE","Origin mark 06","res://assets/world/dressing/astral-folded-structure.png"]],
 "thirteen:wild125":[
  ["EMPTY SEAT","Outline holds at seat","res://assets/world/dressing/finish-motel-sofa.png"],
  ["SEAT OCCUPIED","Outline moves to floor","res://assets/world/dressing/finish-motel-sofa.png"],
  ["SEAT REMOVED","Outline holds on floor","res://assets/encounter/arenas/battle-thirteen.webp"]],
 "astral_archive:wild101":[
  ["SURVEY / ARCHIVE","Fixed terrace address","res://assets/world/dressing/finish-astral-archive.webp"],
  ["PROJECTED / DIRECTORATE","Memory image","res://assets/encounter/arenas/battle-lab.webp"],
  ["PROJECTED / PLATFORM","Memory image","res://assets/encounter/arenas/battle-broadcast-station.webp"]]}
const ADDRESS_CHOICES=[["inscribe:archive","ARCHIVE"],["inscribe:directorate","DIRECTORATE"],["inscribe:platform","PLATFORM 3"]]
var readings:Array=[]
var images:Array=[]
var choices:Array=[]
var focused:int=0
var selected:int=-1
var staged:int=-1
var pointer:=Vector2.ZERO
var dragging:bool=false
var observed:bool=false
var site:String=""
func configure(d:Dictionary,options:Array):
 site=str(d.site);observed=bool(d.get("evidence",false))
 readings=READINGS.get(site,[]).duplicate(true)
 choices=options.duplicate(true)
 for r in readings:
  images.append(load(r[2]) as Texture2D if ResourceLoader.exists(r[2]) else null)
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 accessibility_name="Independent observation comparison. Choose one record to file."
 tooltip_text="Compare all three readings. Drag a conclusion to the record slot, then attest; or select with arrows and press OK to stage."
 focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
func token(i:int)->Rect2:return Rect2(4+i*148,118,140,29)
func slot()->Rect2:return Rect2(4,154,436,29)
func ready()->bool:return staged>=0
func command()->String:return str(choices[staged][0]) if ready() else ""
func stage(n:int):
 if n<0 or n>=choices.size():return
 staged=n;selected=-1;dragging=false;focused=n
 selection_changed.emit(true);queue_redraw()
func word(at:Vector2,s:String,c:Color=PAPER,font:int=10):
 draw_string(ThemeDB.fallback_font,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,font,c)
func fitted(t:Texture2D,r:Rect2):
 if t==null:return
 var ratio=minf(r.size.x/t.get_width(),r.size.y/t.get_height())
 var extent=t.get_size()*ratio
 draw_texture_rect(t,Rect2(r.get_center()-extent*.5,extent),false)
func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),INK)
 for i in range(readings.size()):
  var p=Vector2(4+i*148,4)
  var box=Rect2(p,Vector2(140,103))
  draw_rect(box,Color("#26353a"));draw_rect(box,Color("#607478"),false,1)
  word(p+Vector2(6,12),"READING "+str(i+1),BRASS,9)
  draw_rect(Rect2(p+Vector2(5,16),Vector2(130,51)),Color("#10191c"))
  if observed:
   if site=="thirteen:wild125":
    # Different observed seat conditions, presented as a measurement plate.
    # The silhouette is an anonymous observation marker, not a new NPC.
    if i<2:
     fitted(images[i],Rect2(p+Vector2(8,23),Vector2(74,38)))
     if i==1:
      draw_circle(p+Vector2(42,34),5,SUB)
      draw_line(p+Vector2(42,40),p+Vector2(42,52),SUB,7,true)
    else:
     fitted(images[i],Rect2(p+Vector2(8,18),Vector2(124,47)))
    var origin=p+Vector2(43 if i==0 else 103,48)
    draw_arc(origin,15,0,TAU,32,Color(GREEN,.90),1.5,true)
    draw_line(origin-Vector2(19,0),origin+Vector2(19,0),Color(GREEN,.55),.8,true)
   else:fitted(images[i],Rect2(p+Vector2(8,18),Vector2(124,47)))
   if site=="astral_gallery:gallery-wild24":
    # The survey instrument marks the invariant at its local origin.
    draw_rect(Rect2(p+Vector2(102,48),Vector2(29,15)),INK)
    word(p+Vector2(107,59),"06",BRASS,10)
   if site=="office:wild62":
    # Oscilloscope record: same two transients and delayed third,
    # drawn as a measurement rather than a replacement physical prop.
    var points=PackedVector2Array()
    for j in range(65):
     var t=float(j);var h=0.0
     for pulse in [9,18,49]:h+=exp(-pow((t-float(pulse))/1.9,2))*11.0
     points.append(p+Vector2(10+t*1.86,57-h))
    draw_polyline(points,GREEN,1.2,true)
   word(p+Vector2(6,81),str(readings[i][0]),PAPER,9)
   word(p+Vector2(6,95),str(readings[i][1]),GREEN,9)
  else:
   word(p+Vector2(14,44),"NOT OBSERVED",SUB,10)
   word(p+Vector2(6,81),"RETURN TO FIELD",SUB,9)
   word(p+Vector2(6,95),"Read before deciding",SUB,9)
 for i in range(choices.size()):
  var r=token(i)
  var active=selected==i or (has_focus() and focused==i)
  draw_rect(r,Color("#bfae88") if selected==i else Color("#344549"))
  draw_rect(r,BRASS if active else Color("#657c7e"),false,1.5 if active else 1.0)
  word(r.position+Vector2(6,11),"CONCLUSION "+str(i+1),INK if selected==i else SUB,8)
  word(r.position+Vector2(6,24),str(choices[i][1]),INK if selected==i else PAPER,11)
 var s=slot()
 draw_rect(s,Color("#0c1519"))
 draw_rect(s,GREEN if ready() else BRASS,false,1)
 if ready():
  word(s.position+Vector2(8,11),"RECORD STAGED / NOT YET FILED",GREEN,8)
  word(s.position+Vector2(8,24),str(choices[staged][1]),PAPER,11)
 else:word(s.position+Vector2(8,18),"DRAG THE SUPPORTED CONCLUSION INTO THIS RECORD SLOT",BRASS,9)
 if dragging and selected>=0:
  var r=Rect2(pointer-Vector2(64,10),Vector2(128,22))
  draw_rect(r,BRASS);word(r.position+Vector2(5,14),str(choices[selected][1]),INK,10)
func _gui_input(event:InputEvent):
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
  pointer=event.position
  if event.pressed:
   grab_focus()
   for i in range(choices.size()):
    if token(i).has_point(pointer):
     selected=i;focused=i;dragging=true;queue_redraw();accept_event();return
   if slot().has_point(pointer) and selected>=0:
    stage(selected);accept_event();return
  elif dragging:
   dragging=false
   if slot().has_point(pointer):stage(selected)
   queue_redraw();accept_event()
 elif event is InputEventMouseMotion and dragging:
  pointer=event.position;queue_redraw();accept_event()
 elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or (event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]):
  var left=event.is_action_pressed("ui_left") or (event is InputEventJoypadButton and event.button_index==JOY_BUTTON_DPAD_LEFT)
  focused=posmod(focused+(-1 if left else 1),choices.size())
  selected=-1;queue_redraw();accept_event()
 elif event.is_action_pressed("ui_accept") or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_A) or (event is InputEventKey and event.pressed and event.physical_keycode==KEY_E):
  stage(focused);request_submit_focus.emit();accept_event()
 elif event.is_action_pressed("ui_cancel") or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_B):
  if selected>=0:
   selected=-1;dragging=false;queue_redraw()
  else:request_back.emit()
  accept_event()
