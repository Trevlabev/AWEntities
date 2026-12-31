extends Control
## Original witness records cross a real physical evidence desk. The three
## observations already exist natively; the temporary sorting is presentation.
signal ready_changed(ready:bool)
signal request_attestation_focus
signal operated(action:String)
const PAPER=Color("#d8ccb0")
const DARK=Color("#182127")
const GOLD=Color("#cdad78")
const GREEN=Color("#a5d9bb")
const BORDER=Color("#52616a")
const SOURCE_NAMES=["TRANSFER RECEIPT","WEATHERED STEP","OCCUPIED ADDRESS"]
const SOURCE_NOTES=["Gifted to her sister","Found beside old step","Elsie lives here now"]
const SLOT_NAMES=["WHERE IT APPEARS","WHO RECEIVED IT","WHERE SHE LIVES"]
# The independent record of the site, not possession or the current home,
# establishes the manifest relationship. Sorting does not invent evidence.
const EXPECTED=[1,0,2]
var art:Array[Texture2D]=[]
var assigned:Array[int]=[-1,-1,-1]
var focus_source:int=0
var focus_slot:int=0
var carrying:int=-1
var dragging:=false
var cursor:Vector2
var feedback:=""
var locked:=false
func configure(textures:Array[Texture2D]):
 art=textures;focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
 tooltip_text="Drag each recovered record into the proposition it can support. With focus, use left/right and A to pick up or place records; up/down returns between the tray and propositions."
func card(i:int)->Rect2:return Rect2(9+i*143,9,137,64)
func slot(i:int)->Rect2:return Rect2(9+i*143,86,137,65)
func text_at(at:Vector2,value:String,col:Color=PAPER,sz:int=9):
 draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func fit_art(tex:Texture2D,box:Rect2):
 if tex==null:return
 var extent=tex.get_size()*minf(box.size.x/tex.get_width(),box.size.y/tex.get_height())
 draw_texture_rect(tex,Rect2(box.get_center()-extent*.5,extent),false)
func draw_source(i:int,box:Rect2,selected:bool=false):
 draw_rect(box,Color("#2b3336"));draw_rect(box,GOLD if selected else BORDER,false,1.5 if selected else 1.)
 fit_art(art[i],Rect2(box.position+Vector2(4,4),Vector2(40,54)))
 text_at(box.position+Vector2(47,17),SOURCE_NAMES[i],PAPER,8)
 text_at(box.position+Vector2(47,31),SOURCE_NOTES[i],PAPER,8)
 text_at(box.position+Vector2(47,48),"ORIGINAL RECORD",GOLD,8)
func ready()->bool:return assigned==EXPECTED
func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),DARK);draw_rect(Rect2(Vector2.ZERO,size),GOLD if has_focus() else BORDER,false,1.)
 if art.size()!=3:return
 for i in range(3):
  var r=card(i)
  if i in assigned:draw_rect(r,Color("#26302f"));text_at(r.position+Vector2(12,34),"FILED BELOW",GREEN,9)
  else:draw_source(i,r,has_focus() and carrying<0 and focus_source==i)
  r=slot(i)
  draw_rect(r,Color("#10191d"));draw_rect(r,GOLD if has_focus() and carrying>=0 and focus_slot==i else BORDER,false,1.5)
  text_at(r.position+Vector2(6,14),SLOT_NAMES[i],GOLD,9)
  if assigned[i]>=0:
   fit_art(art[assigned[i]],Rect2(r.position+Vector2(6,20),Vector2(37,39)))
   text_at(r.position+Vector2(48,36),SOURCE_NAMES[assigned[i]],GREEN if assigned[i]==EXPECTED[i] else PAPER,8)
  else:text_at(r.position+Vector2(25,45),"PLACE RECORD",BORDER,9)
 if dragging and carrying>=0:draw_source(carrying,Rect2(cursor-Vector2(63,25),Vector2(126,53)),true)
 text_at(Vector2(10,167),feedback if not feedback.is_empty() else "What does each record establish? Keep observations independent.",PAPER,9)
func place(dest:int):
 if carrying<0 or carrying>2 or dest<0 or dest>2:return
 # Returning a misplaced record does not remove the underlying observation.
 for i in range(3):
  if assigned[i]==carrying:assigned[i]=-1
 assigned[dest]=carrying;carrying=-1;dragging=false
 if ready():feedback="Three sources agree: the object returns to the abandoned address."
 elif assigned[dest]!=EXPECTED[dest]:feedback="That record does not establish this proposition. Try another relation."
 else:feedback="Independent record placed. Continue the comparison."
 ready_changed.emit(ready());queue_redraw()
func submit():
 if not ready() or locked:return
 locked=true;operated.emit("compare")
func _gui_input(e:InputEvent):
 if locked:return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  cursor=e.position
  if e.pressed:
   grab_focus()
   for i in range(3):
    if card(i).has_point(cursor) and i not in assigned:carrying=i;dragging=true;focus_source=i
    elif slot(i).has_point(cursor) and assigned[i]>=0:carrying=assigned[i];dragging=true;focus_slot=i
  elif dragging:
   var placed=false
   for i in range(3):
    if slot(i).has_point(cursor):place(i);placed=true;break
   if not placed:
    if card(carrying).has_point(cursor):
     for i in range(3):
      if assigned[i]==carrying:assigned[i]=-1
     ready_changed.emit(ready())
    carrying=-1;dragging=false
  queue_redraw();accept_event()
 elif e is InputEventMouseMotion and dragging:cursor=e.position;queue_redraw();accept_event()
 elif e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right"):
  var delta=-1 if e.is_action_pressed("ui_left") else 1
  if carrying<0:focus_source=posmod(focus_source+delta,3)
  else:focus_slot=posmod(focus_slot+delta,3)
  queue_redraw();accept_event()
 elif e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  if carrying>=0:carrying=-1;dragging=false
  else:
   if assigned[focus_slot]>=0:carrying=assigned[focus_slot]
  queue_redraw();accept_event()
 elif e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if carrying<0 and ready():request_attestation_focus.emit()
  elif carrying<0:carrying=focus_source
  else:place(focus_slot)
  queue_redraw();accept_event()
