extends Control
# Transient physical instrument. Only State.submit_relation_puzzle attests a
# relationship; manipulating or leaving this instrument never changes a save.
signal request_attestation_focus
signal adjusted(kind:String,row:int,value)
var kind:String
var draft:Array
var active_row:int=0
var dragging:bool=false
var visual_values:Array[float]=[]
var contact_phase:float=0.0
const INK=Color("#c8d4d9")
const GOLD=Color("#c9ad79")
const LINE=Color("#63717a")
const GOOD=Color("#8ed6ae")
const PANEL=Color("#1a2127")
const RED=Color("#d99e86")
const BOUNDARIES=["lobby","staff","corridor"]
const BOUNDARY_TEXT=["LOBBY","STAFF HATCH","GUEST CORRIDOR"]
func configure(id:String,values:Array):
	kind=id;draft=values.duplicate()
	visual_values.clear()
	for i in range(draft.size()):visual_values.append(_draft_value(i))
	focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP;set_process(false)
	tooltip_text="Drag the graph controls, or focus the instrument and use arrow keys. Up/Down changes track; Left/Right changes its setting."
	focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
func _draft_value(row:int)->float:
	return float(maxi(0,BOUNDARIES.find(draft[row]))) if kind=="key" else float(draft[row])
func _visible_value(row:int)->float:
	return _draft_value(row) if registration_static else visual_values[row]
func _response():
	if registration_static:
		for i in range(draft.size()):visual_values[i]=_draft_value(i)
	else:
		contact_phase=1.0;set_process(true)
	queue_redraw()
func _inset(box:Rect2,col:Color):
	draw_rect(box,Color("#0b1115"))
	draw_rect(box.grow(-1),col)
	draw_line(box.position+Vector2(1,1),box.position+Vector2(box.size.x-1,1),col.lightened(.45),1)
	draw_line(box.end-Vector2(box.size.x-1,1),box.end-Vector2(1,1),col.darkened(.55),1)
func _ink(p:Vector2,value:String,color:Color=INK,sz:int=9):
	draw_string(ThemeDB.fallback_font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,color)
func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),PANEL)
	draw_rect(Rect2(Vector2.ZERO,size),GOLD if has_focus() else LINE,false,1.)
	if kind=="phone":
		_phone()
	elif kind=="clock":
		_clock()
	else:
		_key()
	if has_focus() or dragging:
		var r=active_row
		if kind=="phone":_register(Rect2(150+(int(draft[r])-1)*105,9+r*26,20,16),false)
		elif kind=="key":
			var k=BOUNDARIES.find(draft[r])
			if k>=0:_register(Rect2(65+k*130,10,28,26),false)
		elif r==2:_register(Rect2(88+(int(draft[r])-1)*60,58,16,16),false)
		else:_register(Rect2(71+((2 if r==0 else 7)+int(draft[r])+6)*13,9+25*r,53,15),false)

# Moving registration marks show the active control. A double edge indicates
# pointer overlap only. Never report whether the experiment is correct.
var registration_static:=true
var _travel:=0.0
var _last_box:=Rect2()
func _register(box:Rect2,inside:bool):
	if box!=_last_box:
		_last_box=box
		_travel=0.0 if registration_static else 1.0
		if _travel>0:set_process(true)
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
	contact_phase=maxf(0.0,contact_phase-delta*2.8)
	var moving=false
	for i in range(draft.size()):
		var desired=_draft_value(i)
		if registration_static:visual_values[i]=desired
		else:visual_values[i]=move_toward(visual_values[i],desired,delta*maxf(3.0,absf(desired-visual_values[i])*8.0))
		moving=moving or not is_equal_approx(visual_values[i],desired)
	if not moving and _travel==0.0 and contact_phase==0.0:set_process(false)
	queue_redraw()
func _row_frame(row:int,y:float,h:float):
	if active_row==row and has_focus():draw_rect(Rect2(2,y, size.x-4,h),Color("#39424a"),false,1.)
func _phone():
	# A pause is a physical length between successive voice packets. Selecting
	# a track position moves its endpoint, the waveform itself responds.
	for row in range(3):
		var y=8.0+row*26
		_row_frame(row,y-3,25)
		_ink(Vector2(8,y+11),"GAP "+str(row+1),GOLD)
		var left=Vector2(80,y+9)
		draw_line(left,Vector2(410,y+9),LINE,1)
		for x in range(3):
			var slot=Vector2(160+x*105,y+9)
			draw_line(slot-Vector2(0,6),slot+Vector2(0,6),LINE,1)
			_ink(slot+Vector2(-3,14),str(x+1),INK,8)
		var end=Vector2(160+(_visible_value(row)-1)*105,y+9)
		_inset(Rect2(77,y+4,338,10),Color("#26353b"))
		draw_line(left,end,GOLD,2)
		if active_row==row and contact_phase>0.0 and not registration_static:
			var pulse=left.lerp(end,1.0-contact_phase)
			draw_circle(pulse,3.0,Color(GOOD,.7*contact_phase+.25))
		for i in range(5):
			var a=left+Vector2(-4-i*3,0)
			draw_line(a-Vector2(0,3+i%3*2),a+Vector2(0,3+i%3*2),INK,1)
			var b=end+Vector2(6+i*3,0)
			draw_line(b-Vector2(0,3+i%3*2),b+Vector2(0,3+i%3*2),INK,1)
		_inset(Rect2(end-Vector2(6,7),Vector2(12,14)),GOLD)
		draw_circle(end,2.5,PANEL)
func _clock():
	# Both cards share one ruler: drag entire time strips, preserving the
	# observed bell/knock separation. The third row measures that interval.
	for row in range(3):
		var y=9.0+row*25
		_row_frame(row,y-3,24)
		_ink(Vector2(8,y+9),["CARD A","CARD B","MEASURE"][row],GOLD)
		var x0=78.;var dx=13.
		if row<2:
			var bell=float(2 if row==0 else 7)+_visible_value(row)
			var knock=bell+3
			draw_line(Vector2(x0,y+7),Vector2(x0+24*dx,y+7),LINE)
			for i in range(-6,19):
				var px=x0+(i+6)*dx
				draw_line(Vector2(px,y+3),Vector2(px,y+11),LINE,1)
			var bx=x0+(bell+6)*dx;var kx=x0+(knock+6)*dx
			_inset(Rect2(bx-8,y-1,kx-bx+16,16),Color("#8a795d"))
			for hx in [bx-4,kx+4]:
				draw_circle(Vector2(hx,y+2),1.8,PANEL)
				draw_circle(Vector2(hx,y+12),1.8,PANEL)
			draw_line(Vector2(bx,y+7),Vector2(kx,y+7),GOLD,2)
			draw_circle(Vector2(bx,y+7),5,GOOD)
			draw_rect(Rect2(kx-4,y+3,8,8),RED)
			_ink(Vector2(bx-4,y-1),"B",GOOD,8)
			_ink(Vector2(kx-4,y-1),"K",RED,8)
			_ink(Vector2(405,y+9),"%+d"%int(draft[row]),INK,9)
		else:
			draw_line(Vector2(96,y+7),Vector2(396,y+7),LINE)
			for t in range(1,7):
				var px=96+(t-1)*60
				draw_circle(Vector2(px,y+7),3,LINE)
				_ink(Vector2(px-3,y+20),str(t),INK,8)
			var gauge=Vector2(96+(_visible_value(row)-1)*60,y+7)
			_inset(Rect2(gauge-Vector2(6,7),Vector2(12,14)),GOLD)
			draw_line(gauge-Vector2(0,5),gauge+Vector2(0,5),PANEL,1)
func _key():
	# Two independent travel records, not a cycling list: place each observed
	# endpoint directly onto a chosen physical boundary.
	for i in range(3):
		var x=79.0+i*130
		draw_rect(Rect2(x-30,9,60,28),Color("#29343c"))
		draw_rect(Rect2(x-11,12,22,22),LINE,false,1)
		draw_line(Vector2(x-11,34),Vector2(x+11,34),GOLD,1)
		_ink(Vector2(x-40,47),BOUNDARY_TEXT[i],INK,8)
	for row in range(2):
		var y=56.0+row*16
		_row_frame(row,y-5,15)
		_ink(Vector2(6,y+6),"OUT" if row==0 else "BACK",GOLD,8)
		for i in range(3):
			var p=Vector2(79+i*130,y)
			draw_circle(p+Vector2(0,3),3.0,LINE)
		var index=_visible_value(row)
		var token=Vector2(79+index*130,y+3)
		draw_line(token,Vector2(token.x,37),GOLD,1)
		_inset(Rect2(token-Vector2(8,5),Vector2(16,10)),GOOD if row==0 else GOLD)
		draw_circle(token,2.0,PANEL)
func select_at(p:Vector2,row:int=-1):
	var previous=draft.duplicate()
	if kind=="phone":
		active_row=clampi(floori((p.y-5)/26),0,2) if row<0 else row
		draft[active_row]=clampi(roundi((p.x-160)/105)+1,1,3)
	elif kind=="clock":
		active_row=clampi(floori((p.y-5)/25),0,2) if row<0 else row
		if active_row==2:draft[2]=clampi(roundi((p.x-96)/60)+1,1,6)
		else:draft[active_row]=clampi(roundi((p.x-78)/13)-6-(2 if active_row==0 else 7),-8,8)
	else:
		active_row=clampi(floori((p.y-50)/16),0,1) if row<0 else row
		draft[active_row]=BOUNDARIES[clampi(roundi((p.x-79)/130),0,2)]
	if draft!=previous:
		adjusted.emit(kind,active_row,draft[active_row]);_response()
	queue_redraw()
func _gui_input(event:InputEvent):
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		dragging=event.pressed
		if dragging:grab_focus();select_at(event.position)
		accept_event()
	elif event is InputEventMouseMotion and dragging:
		select_at(event.position,active_row);accept_event()
	elif event.is_action_pressed("ui_accept") or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_A):
		request_attestation_focus.emit();accept_event()
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
		active_row=posmod(active_row+(-1 if event.is_action_pressed("ui_up") else 1),draft.size());queue_redraw();accept_event()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		var previous=draft[active_row]
		var delta=-1 if event.is_action_pressed("ui_left") else 1
		if kind=="key":draft[active_row]=BOUNDARIES[posmod(BOUNDARIES.find(draft[active_row])+delta,3)]
		elif kind=="phone":draft[active_row]=clampi(int(draft[active_row])+delta,1,3)
		else:draft[active_row]=clampi(int(draft[active_row])+delta,1 if active_row==2 else -8,6 if active_row==2 else 8)
		if draft[active_row]!=previous:
			adjusted.emit(kind,active_row,draft[active_row]);_response()
		queue_redraw();accept_event()
