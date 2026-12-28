extends Control
signal target_selected(target:Vector2i)
var survey:Dictionary={}
var selected=Vector2i.ZERO
var path:Array=[]
var cell=8.0
var origin=Vector2.ZERO
func configure(data:Dictionary):
	survey=data;selected=data.position;name="LocalFieldMap";focus_mode=Control.FOCUS_ALL;mouse_filter=Control.MOUSE_FILTER_STOP
func grid_metrics():
	if survey.is_empty():return
	cell=minf((size.x-16)/maxi(1,int(survey.width)),(size.y-16)/maxi(1,int(survey.height)))
	origin=(size-Vector2(survey.width*cell,survey.height*cell))*.5
func select_target(t:Vector2i):
	if t.x<0 or t.y<0 or t.x>=survey.width or t.y>=survey.height:return
	selected=t;target_selected.emit(t);queue_redraw()
func set_path(steps:Array):
	path=steps.duplicate();queue_redraw()
func _gui_input(event:InputEvent):
	if survey.is_empty():return
	grid_metrics()
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		grab_focus();select_target(Vector2i(floor((event.position.x-origin.x)/cell),floor((event.position.y-origin.y)/cell)));accept_event()
	elif event is InputEventKey and event.pressed:
		var move=Vector2i.ZERO
		match event.physical_keycode:
			KEY_LEFT,KEY_A:move=Vector2i.LEFT
			KEY_RIGHT,KEY_D:move=Vector2i.RIGHT
			KEY_UP,KEY_W:move=Vector2i.UP
			KEY_DOWN,KEY_S:move=Vector2i.DOWN
		if move!=Vector2i.ZERO:select_target(selected+move);accept_event()
func _draw():
	if survey.is_empty():return
	grid_metrics()
	draw_rect(Rect2(Vector2.ZERO,size),Color("#1b2226"))
	var w=int(survey.width);var h=int(survey.height)
	var colors={"asphalt":Color("#57616a"),"gravel":Color("#887c60"),"grass":Color("#526954"),"pine":Color("#33483e"),"water":Color("#345e6d"),"wood":Color("#947951"),"archive":Color("#777972"),"concrete":Color("#797f79"),"steel":Color("#65757a"),"hall":Color("#776d5e"),"lab":Color("#81918b")}
	for y in range(h):
		for x in range(w):
			var p=origin+Vector2(x,y)*cell;var index=y*w+x
			var open=survey.cells[index]
			var t="" if not survey.has("terrain") else str(survey.terrain[index]).get_slice("-",1)
			var color=colors.get(t,Color("#58655d"))
			if not open:color=Color("#243338") if t=="pine" else Color("#315464") if t=="water" else Color("#1a2428")
			draw_rect(Rect2(p,Vector2.ONE*cell),color)
			if not open:continue
			# Continuous plan edges follow actual navigability rather than a
			# checkerboard. Adjacent open floor material remains unified.
			if x==0 or not survey.cells[index-1]:draw_line(p,p+Vector2(0,cell),Color("#b6b09c"),.65)
			if x==w-1 or not survey.cells[index+1]:draw_line(p+Vector2(cell,0),p+Vector2(cell,cell),Color("#b6b09c"),.65)
			if y==0 or not survey.cells[index-w]:draw_line(p,p+Vector2(cell,0),Color("#b6b09c"),.65)
			if y==h-1 or not survey.cells[index+w]:draw_line(p+Vector2(0,cell),p+Vector2(cell,cell),Color("#b6b09c"),.65)
	for e in survey.exits:
		var p=origin+(Vector2(e.target)+Vector2(.5,.5))*cell
		draw_rect(Rect2(p-Vector2.ONE*cell*.36,Vector2.ONE*cell*.72),Color("#d2be8b") if e.open else Color("#995f52"),false,1.5)
	for q in survey.points:
		var p=origin+(Vector2(q.target)+Vector2(.5,.5))*cell
		var r=cell*.28
		draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p+Vector2(-r,0)]),Color("#d2be8b"))
	for q in survey.get("objectives",[]):
		var p=origin+(Vector2(q.target)+Vector2(.5,.5))*cell
		var ink=Color("#ceb783") if q.optional else Color("#abf1d4")
		draw_arc(p,cell*.44,0,TAU,20,ink,1.5,true)
	var pts=PackedVector2Array([origin+(Vector2(survey.position)+Vector2(.5,.5))*cell])
	var cursor=survey.position
	for v in path:cursor+=v;pts.append(origin+(Vector2(cursor)+Vector2(.5,.5))*cell)
	if pts.size()>1:draw_polyline(pts,Color("#98dfc5"),1.6,true)
	var p=origin+(Vector2(survey.position)+Vector2(.5,.5))*cell
	draw_circle(p,cell*.33,Color("#b7ffe2"));draw_circle(p,cell*.22,Color("#265f4b"))
	draw_rect(Rect2(origin+Vector2(selected)*cell,Vector2.ONE*cell),Color("#f8d591"),false,2)
