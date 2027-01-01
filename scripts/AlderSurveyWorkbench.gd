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
var coordinates:Array[Vector2i]=[]
var pending_record:int=-1
var target_focus:int=0
var feedback:String=""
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
  if matches.size()==1:
   var coord=Vector2i(int(matches[0].x),int(matches[0].y))
   coordinates.append(coord)
   positions.append(grid_origin+(Vector2(coord)+Vector2(.5,.5))*cell)
 focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
 tooltip_text="Plot each measured E/S coordinate on the map. Drag or pick a record with A/Enter, arrows select a map socket, A/Enter plots it. Once both are placed, use the route pin to choose the stable reference."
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
func bearing(i:int)->String:return "E %02d / S %02d" % [coordinates[i].x,coordinates[i].y]
func candidate_at(point:Vector2)->int:
 var best=-1;var dist=14.0
 for j in range(positions.size()):
  var now=point.distance_to(positions[j])
  if now<dist:best=j;dist=now
 return best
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
 # Mark every fifth authored grid cell with east/south bearings; the two
 # unfiled sockets intentionally do not show source artwork or names.
 for x in range(0,int(survey.width),5):
  var at=grid_origin+Vector2((x+.5)*cell,0)
  draw_line(at,at+Vector2(0,survey.height*cell),Color("#282f3940"))
  text_at(at+Vector2(-4,-3),str(x),INK,8)
 for y in range(0,int(survey.height),5):
  var at=grid_origin+Vector2(0,(y+.5)*cell)
  draw_line(at,at+Vector2(survey.width*cell,0),Color("#282f3940"))
  text_at(at+Vector2(-16,3),str(y),INK,8)
 text_at(plan.position+Vector2(3,10),"S ↓",INK,8)
 text_at(plan.position+Vector2(plan.size.x-24,10),"E →",INK,8)
 for i in range(2):
  var r=card(i);outline(r,has_focus() and focus==i and pending_record<0 or pending_record==i)
  fit_art(source_art[i],Rect2(r.position+Vector2(3,5),Vector2(45,49)))
  text_at(r.position+Vector2(50,15),"OLD STAKE" if i==0 else "NEW EDGE",GOLD,10)
  text_at(r.position+Vector2(50,31),bearing(i),PAPER,9)
  text_at(r.position+Vector2(50,48),"BEDROCK / OLD" if i==0 else "DUPLICATE / NEW",READ if filed[i] else MUTED,8)
  var p=positions[i]
  draw_circle(p,8,Color("#c7c0a3"))
  draw_arc(p,10,0,TAU,32,READ if filed[i] else INK,1.8,true)
  if filed[i]:
   fit_art(source_art[i],Rect2(p-Vector2(10,11),Vector2(20,22)))
   draw_line(r.position+Vector2(r.size.x,r.size.y*.5),p,Color("#c6cbba"),1.3,true)
  else:text_at(p+Vector2(-3,3),["A","B"][i],INK,10)
  if pending_record>=0 and target_focus==i:
   draw_arc(p,14,0,TAU,32,GOLD,2.4,true)
  if reference==i:draw_arc(p,19,0,TAU,32,GOLD,3,true)
 outline(token(),has_focus() and focus>=2 and pending_record<0)
 text_at(Vector2(14,165),"ROUTE PIN   "+("STAKE" if reference==0 else "EDGE" if reference==1 else "UNSET"),GOLD,10)
 var line=feedback
 if line.is_empty():
  if pending_record>=0:line="Choose socket A or B; match the measured E/S bearing."
  elif filed.all(func(v):return v):line="Pin the reference supported by the earlier survey."
  else:line="Locate each measured coordinate; place both records."
 text_at(Vector2(158,163),line,PAPER,9)
 if drag in [0,1]:
  fit_art(source_art[drag],Rect2(cursor-Vector2(21,24),Vector2(42,48)))
 elif drag==2:
  draw_circle(cursor,9,GOLD);draw_circle(cursor,5,INK)
func place_record(i:int)->void:
 if i not in [0,1] or positions.size()!=2:return
 filed[i]=true;pending_record=-1;feedback="";focus=2 if filed.all(func(v):return v) else 1-i;selection_changed.emit(ready());queue_redraw()
func choose_reference(i:int)->void:
 if not filed.all(func(v):return v) or i not in [0,1]:return
 reference=i;feedback="";selection_changed.emit(ready());queue_redraw()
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
    if card(i).has_point(cursor) and not filed[i]:drag=i;focus=i;pending_record=i;target_focus=0;feedback=""
   if token().has_point(cursor) and filed.all(func(v):return v):drag=2
  else:
   if drag in [0,1]:
    var target=candidate_at(cursor)
    if target==drag:place_record(drag)
    else:feedback="Bearing mismatch. Match the recorded E/S coordinate.";pending_record=-1
   elif drag==2:
    var closest=0 if cursor.distance_to(positions[0])<cursor.distance_to(positions[1]) else 1
    if cursor.distance_to(positions[closest])<18:choose_reference(closest);focus=2+closest
   drag=-1
  queue_redraw();accept_event()
 elif e is InputEventMouseMotion and drag>=0:cursor=e.position;queue_redraw();accept_event()
 elif e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var delta=-1 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up") else 1
  if pending_record>=0:target_focus=posmod(target_focus+delta,2)
  elif filed.all(func(v):return v):focus=2+posmod(focus-2+delta,2)
  else:
   focus=posmod(focus+delta,2)
   if filed[focus]:focus=1-focus
  queue_redraw();accept_event()
 elif e.is_action_pressed("ui_cancel") and pending_record>=0:
  pending_record=-1;feedback="Record returned to tray.";queue_redraw();accept_event()
 elif e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if pending_record>=0:
   if target_focus==pending_record:place_record(pending_record)
   else:feedback="Bearing mismatch. Choose the other measured socket.";queue_redraw()
  elif focus<2 and not filed[focus]:
   pending_record=focus;target_focus=0;feedback="";queue_redraw()
  elif ready() and reference==focus-2:request_attestation_focus.emit()
  else:choose_reference(focus-2)
  accept_event()
