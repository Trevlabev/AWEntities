extends Control
## Drag independently observed material readings onto the photographed bank.
## Drafts are local, reorderable and expendable. State validates attestation.
signal selection_changed(ready:bool)
signal attested(readings:Array)
signal request_submit_focus
const GOLD=Color("#d7bd87")
const LIGHT=Color("#d8d1bc")
const DARK=Color("#182125")
const MUTED=Color("#7b9396")
const MATCH=Color("#a5d3be")
const IDS=["water","fracture","fold"]
const TITLES=["WATER RETAINED","FRACTURED CABINET","MINERAL FOLD"]
var stations:Array=[]
var textures:Array=[]
var photo_bounds:Array=[]
var placed:Array=["","",""]
var selected:int=-1
var target:int=0
var focus_tag:int=0
var cursor:=Vector2.ZERO
var dragging:=false
func configure(offer:Dictionary,art:Array):
 stations=offer.stations.duplicate(true);textures=art.duplicate()
 for tex in textures:
  var bounds=Rect2(Vector2.ZERO,tex.get_size()) if tex!=null else Rect2()
  if tex!=null:
   var img=tex.get_image()
   if img!=null and not img.is_empty():
    var used=img.get_used_rect()
    if used.has_area():bounds=Rect2(used)
  photo_bounds.append(bounds)
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 accessibility_name="Three independent terminal banks. Match the documented material condition to each actual photograph."
 tooltip_text="Drag a material record to its bank, or pick with Enter/A, choose bank with arrows, Enter/A to place. Confirm all three separately."
 focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
func photo(i:int)->Rect2:return Rect2(5+i*145,5,140,108)
func card(i:int)->Rect2:return Rect2(5+i*145,122,140,36)
func ready()->bool:return not placed.has("")
func assign(index:int,which:int):
 if index<0 or index>=3 or which<0 or which>=3:return
 var id=IDS[which]
 for i in range(3):
  if placed[i]==id:placed[i]=""
 placed[index]=id;selected=-1;target=index;dragging=false
 selection_changed.emit(ready());queue_redraw()
func submit():
 if ready():attested.emit(placed.duplicate())
func write(at:Vector2,value:String,col:Color=LIGHT,sz:int=9):
 draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func art_fit(index:int,box:Rect2):
 var tex:Texture2D=textures[index]
 var source:Rect2=photo_bounds[index]
 if tex==null or not source.has_area():return
 var extent=source.size*minf(box.size.x/source.size.x,box.size.y/source.size.y)
 draw_texture_rect_region(tex,Rect2(box.get_center()-extent*.5,extent),source)
func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),DARK)
 for i in range(3):
  var p=photo(i)
  draw_rect(p,Color("#263338"));draw_rect(p,GOLD if has_focus() and selected>=0 and target==i else MUTED,false,1)
  if i<stations.size():write(p.position+Vector2(6,13),str(stations[i].name),GOLD,9)
  if i<textures.size():art_fit(i,Rect2(p.position+Vector2(5,16),Vector2(130,72)))
  var j=IDS.find(placed[i])
  draw_rect(Rect2(p.position+Vector2(3,87),Vector2(134,17)),Color("#11191b"))
  write(p.position+Vector2(7,99),TITLES[j] if j>=0 else "PLACE READING",MATCH if j>=0 else MUTED,9)
  var c=card(i)
  draw_rect(c,Color("#c8b996") if selected==i else Color("#324243"))
  draw_rect(c,GOLD if (selected==i or (has_focus() and selected<0 and focus_tag==i)) else MUTED,false,1)
  write(c.position+Vector2(6,14),TITLES[i],DARK if selected==i else LIGHT,9)
  write(c.position+Vector2(6,28),"PLACED / MOVE" if placed.has(IDS[i]) else "UNASSIGNED",Color("#344d47") if selected==i else MATCH if placed.has(IDS[i]) else MUTED,8)
 if dragging and selected>=0:
  var box=Rect2(cursor-Vector2(54,11),Vector2(108,22))
  draw_rect(box,GOLD);write(box.position+Vector2(4,14),TITLES[selected],DARK,8)
func _gui_input(event:InputEvent):
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
  cursor=event.position
  if event.pressed:
   grab_focus()
   for i in range(3):
    if card(i).has_point(cursor):
     selected=i;focus_tag=i;dragging=true;queue_redraw();accept_event();return
   for i in range(3):
    if photo(i).has_point(cursor) and selected>=0:assign(i,selected);accept_event();return
  elif dragging:
   dragging=false
   for i in range(3):
    if photo(i).has_point(cursor):assign(i,selected);accept_event();return
   queue_redraw();accept_event()
 elif event is InputEventMouseMotion and dragging:cursor=event.position;queue_redraw();accept_event()
 elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
  var d=-1 if event.is_action_pressed("ui_left") else 1
  if selected>=0:target=posmod(target+d,3)
  else:focus_tag=posmod(focus_tag+d,3)
  queue_redraw();accept_event()
 elif event.is_action_pressed("ui_accept"):
  if selected<0:selected=focus_tag;target=0
  else:
   assign(target,selected)
   if ready():request_submit_focus.emit()
  queue_redraw();accept_event()
 elif event.is_action_pressed("ui_cancel") and selected>=0:
  selected=-1;dragging=false;queue_redraw();accept_event()
