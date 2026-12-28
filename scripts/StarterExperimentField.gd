extends Control
# Original instrument geometry. Purely depicts the transient procedure state;
# the authoritative State experiment decides whether a gesture is complete.
const TRACE=[Vector2(22,73),Vector2(99,19),Vector2(198,62),Vector2(134,106),Vector2(94,68)]
const CURVES=[[Vector2(17,36),Vector2(49,18)],[Vector2(155,18),Vector2(202,31)],[Vector2(197,93),Vector2(166,111)],[Vector2(106,104),Vector2(77,88)]]
const WAVE=[Vector2(64,70),Vector2(170,70)]
var trial:Dictionary={}
var hue=Color("#cbb484")
var reduced=false
var t=0.0
func configure(model:Dictionary,color:Color,reduce:bool):
 trial=model.duplicate(true);hue=color;reduced=reduce;mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_process(not reduced);queue_redraw()
func update_model(model:Dictionary):
 trial=model.duplicate(true);queue_redraw()
func _process(dt:float):
 t+=dt;queue_redraw()
func _draw():
 if trial.is_empty():return
 var c=Color(hue,.7);var faint=Color(hue,.28);var ready=Color("#bfe8c1")
 draw_rect(Rect2(Vector2.ZERO,size),Color("#14242a"))
 for x in range(12,int(size.x),22):draw_line(Vector2(x,0),Vector2(x,size.y),Color("#3a50522c"),.6)
 for y in range(12,int(size.y),22):draw_line(Vector2(0,y),Vector2(size.x,y),Color("#3a50522c"),.6)
 var center=Vector2(size.x*.5,size.y*.5)
 match str(trial.choice):
  "echo":
   var expected=["tap_right","tap_left","tap_right"];var n=int(trial.progress)
   for i in range(3):
    var at=Vector2(87+i*30,19)
    draw_circle(at,7,ready if i<n else Color("#36464b"))
    draw_arc(at,9,0,TAU,28,c,1.1,true)
   for i in range(2):
    var at=WAVE[i];var active=n<3 and expected[n]==("tap_left" if i==0 else "tap_right")
    var amp=0.0 if reduced else sin(t*3.0)*3.0
    for j in range(3):draw_arc(at,25.0+j*6+amp if active else 25.0+j*6,0,TAU,38,Color(hue,.8-float(j)*.19) if active else faint,1.2,true)
   draw_line(WAVE[0],WAVE[1],faint,1.2,true)
  "trace":
   for i in range(TRACE.size()-1):
    var curve=PackedVector2Array()
    for j in range(25):curve.append(TRACE[i].bezier_interpolate(CURVES[i][0],CURVES[i][1],TRACE[i+1],float(j)/24.0))
    draw_polyline(curve,ready if i+1<int(trial.progress) else faint,2.0 if i+1<int(trial.progress) else 1.25,true)
   for i in range(TRACE.size()):
    var col=ready if i<int(trial.progress) else c
    draw_arc(TRACE[i],16,0,TAU,32,col,2.0 if i==int(trial.progress) else .8,true)
  "reflect":
   var current=float(trial.index)*PI/4.0
   var target=PI/2.0
   draw_circle(center,48,Color("#1d343a"))
   draw_arc(center,49,0,TAU,80,faint,1.0,true)
   for i in range(8):
    var off=Vector2(cos(float(i)*PI/4.0),sin(float(i)*PI/4.0))
    draw_line(center+off*43,center+off*48,faint,1.0,true)
   var target_line=Vector2(cos(target),sin(target))*39
   var line=Vector2(cos(current),sin(current))*39
   draw_line(center-target_line,center+target_line,ready,2.4,true)
   draw_arc(center+target_line,8,0,TAU,28,ready,1.5,true)
   draw_circle(center+target_line,2.0,ready)
   draw_line(center-line,center+line,c,4.0,true)
   draw_circle(center+line,4.0,ready if int(trial.index)==2 else c)
  "angle":
   for i in range(3):
    var p=Vector2(32+i*84,105)
    draw_line(center,p,faint,1.2,true)
    draw_circle(p,7,ready if i==int(trial.index) else Color("#596b73"))
    draw_arc(p,11,0,TAU,32,c,1.0,true)
   var a=Vector2(0,-20);var pts=PackedVector2Array([center+a,center+Vector2(22,8),center+Vector2(0,19),center+Vector2(-22,8),center+a])
   draw_polyline(pts,c,2.0,true)
   var off=Vector2(32*(2-int(trial.index)),0)
   var echo=PackedVector2Array()
   for p in pts:echo.append(p+off)
   draw_polyline(echo,ready if int(trial.index)==2 else faint,2.0,true)
  "listen","wait":
   var progress=clampf(float(trial.elapsed)/2.4,0,1)
   draw_arc(center,41,0,TAU,64,faint,2.0,true)
   draw_arc(center,41,-PI/2,-PI/2+TAU*maxf(.01,progress),64,ready,4.2,true)
   var distance=24.0*(1.0-progress)
   draw_circle(center+Vector2(-distance,0),7,Color(hue,.55))
   draw_circle(center+Vector2(distance,0),7,ready)
