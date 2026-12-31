extends Control
## Reconstruct the two physically observed bearings on the actual map plan.
## This records no state. The native alder_region_action remains authoritative.
signal operated(action:String)
signal selection_changed(ready:bool)
signal request_attestation_focus
const PAPER=Color("#d7c9a6")
const GOLD=Color("#d8bd82")
const DARK=Color("#172125")
const MUTED=Color("#7c8a86")
const INK=Color("#25363a")
const READ=Color("#b0d2bf")
var survey:Dictionary
var source_art:Array[Texture2D]=[]
var positions:Array[Vector2]=[]
var filed:Array[bool]=[false,false]
var reference:int=-1
var focus:int=0
var drag:int=-1
var cursor:Vector2
var plan=Rect2(158,8,276,138)
var grid_origin:Vector2
var cell:float
var locked:=false
func configure(map:Dictionary,stake:Texture2D,edge:Texture2D):
 survey=map;source_art=[stake,edge];focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 cell=minf((plan.size.x-18)/float(survey.width),(plan.size.y-18)/float(survey.height))
 grid_origin=plan.position+(plan.size-Vector2(survey.width*cell,survey.height*cell))*.5
 for id in ["alder-trail-a","alder-trail-b"]:
  var matches=survey.points.filter(func(p):return p.id==id)
  if matches.size()==1:positions.append(grid_origin+(Vector2(float(matches[0].x),float(matches[0].y))+Vector2(.5,.5))*cell)
 focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
 tooltip_text="Drag each recorded object to the corresponding place on the surveyed plan, then drag the brass route marker to the verified reference. With focus: arrows choose a record/reference, A or Enter places it."
func text_at(at:Vector2,value:String,col:Color=PAPER,sz:int=10):
 draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func outline(r:Rect2,selected:bool):
 draw_rect(r,Color("#242f31"));draw_rect(r,GOLD if selected else MUTED,false,1.5 if selected else 1)
func fit_art(tex:Texture2D,rect:Rect2):
 if tex==null:return
 var size_now=tex.get_size()*minf(rect.size.x/tex.get_width(),rect.size.y/tex.get_height())
 draw_texture_rect(tex,Rect2(rect.get_center()-size_now*.5,size_now),false)
func card(i:int)->Rect2:return Rect2(8,8+i*69,140,62)
func token()->Rect2:return Rect2(8,148,140,28)
func ready()->bool:return filed.all(func(v):return v) and reference in [0,1]
func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),DARK)
 draw_rect(Rect2(Vector2.ZERO,size),GOLD if has_focus() else MUTED,false,1)
 if positions.size()!=2:return
 draw_rect(plan,Color("#cabd9e"));draw_rect(plan,GOLD,false,1)
 for y in range(int(survey.height)):
  for x in range(int(survey.width)):
   var i=y*int(survey.width)+x
   var tile=str(survey.tiles[i])
   var ink=Color("#7f967d") if survey.walk[i] else Color("#4f655b")
   if "water" in tile:ink=Color("#769199")
   elif "gravel" in tile:ink=Color("#b0a181")
   elif "pine" in tile:ink=Color("#4b5d51")
   draw_rect(Rect2(grid_origin+Vector2(x,y)*cell,Vector2.ONE*cell),ink)
 for i in range(2):
  var r=card(i);outline(r,has_focus() and focus==i)
  fit_art(source_art[i],Rect2(r.position+Vector2(3,5),Vector2(45,49)))
  text_at(r.position+Vector2(50,15),"OLD STAKE" if i==0 else "NEW EDGE",GOLD,10)
  text_at(r.position+Vector2(50,31),"Original survey" if i==0 else "Duplicate map",PAPER,9)
  text_at(r.position+Vector2(50,48),"PLATTED" if filed[i] else "DRAG TO PLAN",READ if filed[i] else MUTED,9)
  var p=positions[i]
  draw_arc(p,13,0,TAU,32,INK,2,true)
  draw_circle(p,10,Color("#c7c0a3"))
  fit_art(source_art[i],Rect2(p-Vector2(13,14),Vector2(26,28)))
  draw_rect(Rect2(p-Vector2(14,14),Vector2(28,28)),READ if filed[i] else INK,false,2 if filed[i] else 1)
  var offset=Vector2(-15,-18) if i==0 else Vector2(-15,27)
  text_at(p+offset,"STAKE" if i==0 else "EDGE",INK,9)
  if filed[i]:
   draw_line(r.position+Vector2(r.size.x,r.size.y*.5),p,Color("#c6cbba"),1.5,true)
 for i in range(2):
  if reference==i:
   draw_arc(positions[i],20,0,TAU,32,GOLD,3,true)
 outline(token(),has_focus() and focus>=2)
 text_at(Vector2(14,165),"ROUTE PIN   "+("STAKE" if reference==0 else "EDGE" if reference==1 else "UNSET"),GOLD,10)
 if filed.all(func(v):return v):
  text_at(Vector2(158,163),"Choose which measured reference predates the anomaly.",PAPER,9)
 else:text_at(Vector2(158,163),"Plot both physical observations before choosing a route.",PAPER,9)
 if drag in [0,1]:
  fit_art(source_art[drag],Rect2(cursor-Vector2(21,24),Vector2(42,48)))
 elif drag==2:
  draw_circle(cursor,9,GOLD);draw_circle(cursor,5,INK)
func place_record(i:int)->void:
 if i not in [0,1] or positions.size()!=2:return
 filed[i]=true;selection_changed.emit(ready());queue_redraw()
func choose_reference(i:int)->void:
 if not filed.all(func(v):return v) or i not in [0,1]:return
 reference=i;selection_changed.emit(ready());queue_redraw()
func submit():
 if not ready() or locked:return
 locked=true;operated.emit("region_commit" if reference==0 else "region_wrong")
func _gui_input(e:InputEvent):
 if positions.size()!=2 or locked:return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  cursor=e.position
  if e.pressed:
   grab_focus()
   for i in range(2):
    if card(i).has_point(cursor):drag=i;focus=i
   if token().has_point(cursor) and filed.all(func(v):return v):drag=2
  else:
   if drag in [0,1] and cursor.distance_to(positions[drag])<21:place_record(drag);focus=2 if filed.all(func(v):return v) else 1-drag
   elif drag==2:
    var closest=0 if cursor.distance_to(positions[0])<cursor.distance_to(positions[1]) else 1
    if cursor.distance_to(positions[closest])<21:choose_reference(closest);focus=2+closest
   drag=-1
  queue_redraw();accept_event()
 elif e is InputEventMouseMotion and drag>=0:cursor=e.position;queue_redraw();accept_event()
 elif e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var delta=-1 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up") else 1
  focus=posmod(focus+delta,4 if filed.all(func(v):return v) else 2);queue_redraw();accept_event()
 elif e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if focus<2:place_record(focus);focus=2 if filed.all(func(v):return v) else 1-focus
  elif ready() and reference==focus-2:request_attestation_focus.emit()
  else:choose_reference(focus-2)
  accept_event()
