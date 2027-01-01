extends Control
## A local, reversible physical placement. Durable removal belongs to State.
signal selection_changed(placed:bool)
signal request_commit_focus
const LEFT=Vector2(92,102)
const RIGHT=Vector2(339,102)
const CARD_SIZE=Vector2(108,69)
const GOLD=Color("#d7b782")
const PAPER=Color("#e2d9c0")
const READ=Color("#a4d6bf")
var credential:Texture2D
var reader:Texture2D
var specimen:Texture2D
var person:Texture2D
var badge_view:TextureRect
var badge_pos:=LEFT
var response_pos:=Vector2(205,59)
var dragging:=false
var selected:=0
var placed:=false
var reduce:=false
var feedback:=""
var motion:Tween
func configure(badge:Texture2D,panel:Texture2D,entity:Texture2D,maren:Texture2D,reduced:bool,appearance:Material):
 credential=badge;reader=panel;specimen=entity;person=maren;reduce=reduced
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 tooltip_text="Drag Maren's credential onto the independent tray. Keyboard/controller: Left/Right selects position; A/Enter places the card; Down focuses confirmation."
 focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
 var portrait=TextureRect.new();portrait.texture=person;portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;portrait.position=Vector2(30,16);portrait.size=Vector2(124,92);portrait.material=appearance;portrait.mouse_filter=MOUSE_FILTER_IGNORE;add_child(portrait)
 badge_view=TextureRect.new();badge_view.texture=credential;badge_view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;badge_view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;badge_view.mouse_filter=MOUSE_FILTER_IGNORE;add_child(badge_view);update_card_view()
func update_card_view():
 if is_instance_valid(badge_view):badge_view.position=card_rect().position;badge_view.size=CARD_SIZE
func text_at(p:Vector2,value:String,col:Color=PAPER,sz:int=11):
 draw_string(ThemeDB.fallback_font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func fit_art(tex:Texture2D,area:Rect2):
 if tex==null:return
 var dim=tex.get_size()*minf(area.size.x/tex.get_width(),area.size.y/tex.get_height())
 draw_texture_rect(tex,Rect2(area.get_center()-dim*.5,dim),false)
func card_rect()->Rect2:return Rect2(badge_pos-CARD_SIZE*.5,CARD_SIZE)
func tray()->Rect2:return Rect2(RIGHT-Vector2(71,45),Vector2(142,90))
func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),Color("#172429"))
 draw_rect(Rect2(Vector2.ZERO,size),GOLD if has_focus() else Color("#65736b"),false,1)
 draw_rect(Rect2(11,9,164,139),Color("#263337"))
 draw_rect(Rect2(262,9,164,139),Color("#263337"))
 fit_art(reader,Rect2(276,19,126,74))
 # Felt tray and brass rim anchored to the actual reader.
 draw_rect(tray(),Color("#47544d"))
 draw_rect(tray(),Color("#a09b7d"),false,2)
 var inner=tray().grow(-5);draw_rect(inner,Color("#2d3834"))
 if dragging or selected==1:draw_rect(tray().grow(3),READ if placed else GOLD,false,2)
 if selected==0 and has_focus() and not dragging:draw_rect(Rect2(20,63,144,81),GOLD,false,1.5)
 var contact=Vector2(response_pos.x,109)
 draw_ellipse_shadow(contact,Vector2(39,7))
 fit_art(specimen,Rect2(response_pos-Vector2(39,43),Vector2(78,86)))
 text_at(Vector2(19,16),"MAREN · CONSENT GIVEN",GOLD,10)
 text_at(Vector2(271,16),"INDEPENDENT TEST TRAY",GOLD,10)
 text_at(Vector2(14,164),feedback if not feedback.is_empty() else ("Badge placed. Maren retains ownership." if placed else "Move the credential from Maren to the tray; watch what follows."),READ if placed else PAPER,10)
 text_at(Vector2(14,180),"No private record is transmitted. No one crosses the threshold.",PAPER,9)
func draw_ellipse_shadow(center:Vector2,r:Vector2):
 var pts=PackedVector2Array()
 for i in range(32):
  var a=TAU*float(i)/32.0;pts.append(center+Vector2(cos(a)*r.x,sin(a)*r.y))
 draw_colored_polygon(pts,Color(0,0,0,.25))
func set_response_at(value:Vector2):
 response_pos=value;queue_redraw()
func place(on_tray:bool):
 placed=on_tray;selected=int(on_tray);badge_pos=RIGHT if on_tray else LEFT;update_card_view()
 if motion is Tween and motion.is_valid():motion.kill()
 var target=Vector2(310,57) if on_tray else Vector2(205,59)
 if reduce:set_response_at(target)
 else:motion=create_tween();motion.tween_method(set_response_at,response_pos,target,.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
 feedback="Hands off the card. The manifestation has turned toward it." if on_tray else ""
 selection_changed.emit(placed);queue_redraw()
func _gui_input(e:InputEvent):
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed and card_rect().grow(6).has_point(e.position):
   grab_focus();dragging=true;feedback="";accept_event()
  elif not e.pressed and dragging:
   dragging=false
   if tray().has_point(e.position):place(true)
   else:place(false);feedback="Set the card inside the independent tray. No change recorded."
   queue_redraw();accept_event()
 elif e is InputEventMouseMotion and dragging:
  badge_pos=e.position.clamp(Vector2(56,44),size-Vector2(56,45));update_card_view();queue_redraw();accept_event()
 elif e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right"):
  selected=0 if e.is_action_pressed("ui_left") else 1;queue_redraw();accept_event()
 elif e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if placed and selected==1:request_commit_focus.emit()
  else:place(selected==1)
  accept_event()
 elif e.is_action_pressed("ui_down") and placed:request_commit_focus.emit();accept_event()
