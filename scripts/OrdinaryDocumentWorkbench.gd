extends Control
## Classify the original through a physical docket tab, never by changing the
## document. Existing native classification/validation remains authoritative.
signal selected(category:String)
signal request_commit_focus
const IDS=["authorization","geometry","acceptance"]
const TITLES=["AUTHORIZATION","DOCUMENTED GEOMETRY","READER ACCEPTANCE"]
const COLOR=[Color("#9c6d49"),Color("#527e6c"),Color("#596f9a")]
const PAPER=Color("#e1d5ae")
const GOLD=Color("#d7b782")
var docs:Array[Texture2D]=[]
var focus_idx=0
var active=-1
var drag_idx=-1
var cursor=Vector2.ZERO
var status:=""
func configure(source:Array[Texture2D]):
 docs=source;focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 tooltip_text="Read the original and place a category tab on the annotation slip. Arrow keys choose a stamp; A/Enter places it. Down selects file."
 focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
func tab_rect(i:int)->Rect2:return Rect2(282,8+i*44,151,35)
func landing()->Rect2:return Rect2(164,109,112,43)
func text_at(at:Vector2,value:String,col:Color=PAPER,sz:int=10):
 draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func fit_art(tex:Texture2D,r:Rect2):
 if tex==null:return
 var d=tex.get_size()*minf(r.size.x/tex.get_width(),r.size.y/tex.get_height())
 draw_texture_rect(tex,Rect2(r.get_center()-d*.5,d),false)
func draw_tab(i:int,r:Rect2,highlight:bool):
 draw_rect(Rect2(r.position+Vector2(1,3),r.size),Color(0,0,0,.32))
 draw_rect(r,Color("#d8c9a5"))
 draw_rect(Rect2(r.position+Vector2(0,0),Vector2(6,r.size.y)),COLOR[i])
 draw_rect(r,GOLD if highlight else Color("#817c6b"),false,2 if highlight else 1)
 text_at(r.position+Vector2(12,14),["01","02","03"][i],COLOR[i],9)
 text_at(r.position+Vector2(12,27),TITLES[i],Color("#273b3b"),9)
func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),Color("#202b30"));draw_rect(Rect2(Vector2.ZERO,size),GOLD if has_focus() else Color("#69766d"),false,1)
 draw_rect(Rect2(8,8,151,148),Color("#393f3a"))
 if docs.size()==1:fit_art(docs[0],Rect2(11,11,145,140))
 elif docs.size()==2:
  fit_art(docs[0],Rect2(10,10,70,142));fit_art(docs[1],Rect2(82,10,74,142))
 for i in range(3):draw_tab(i,tab_rect(i),has_focus() and focus_idx==i)
 var r=landing()
 draw_rect(r,Color("#d5c9a8"));draw_rect(r,Color("#7b8170"),false,1)
 text_at(r.position+Vector2(6,13),"ANNOTATION COPY",Color("#52675b"),9)
 if active>=0:
  draw_rect(Rect2(r.position+Vector2(4,18),Vector2(r.size.x-8,20)),COLOR[active],false,2)
  text_at(r.position+Vector2(8,32),TITLES[active],COLOR[active],7)
 else:text_at(r.position+Vector2(9,32),"PLACE CATEGORY TAB",Color("#65695d"),8)
 if drag_idx>=0:draw_tab(drag_idx,Rect2(cursor-Vector2(64,15),Vector2(128,30)),true)
 text_at(Vector2(14,173),status if not status.is_empty() else ("File the annotation. The original remains unchanged." if active>=0 else "Read the evidence; drag the category it can actually establish onto the slip."),PAPER,10)
 text_at(Vector2(14,186),"The original is preserved. File only what the evidence establishes.",Color("#a1b2a6"),9)
func place(i:int):
 if i<0 or i>=IDS.size():return
 active=i;focus_idx=i;status="";selected.emit(IDS[i]);queue_redraw()
func _gui_input(e:InputEvent):
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:
   for i in range(3):
    if tab_rect(i).has_point(e.position):grab_focus();drag_idx=i;focus_idx=i;cursor=e.position;accept_event()
  elif drag_idx>=0:
   if landing().grow(4).has_point(e.position):place(drag_idx)
   else:status="Return the category tab; it must be placed on the annotation slip."
   drag_idx=-1;queue_redraw();accept_event()
 elif e is InputEventMouseMotion and drag_idx>=0:cursor=e.position;queue_redraw();accept_event()
 elif e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up"):
  focus_idx=posmod(focus_idx+(-1 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up") else 1),3);queue_redraw();accept_event()
 elif e.is_action_pressed("ui_down"):
  if active>=0:request_commit_focus.emit()
  else:focus_idx=posmod(focus_idx+1,3);queue_redraw()
  accept_event()
 elif e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if active==focus_idx:request_commit_focus.emit()
  else:place(focus_idx)
  accept_event()
