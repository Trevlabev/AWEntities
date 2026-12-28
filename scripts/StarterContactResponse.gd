extends Control
# A brief response motif authored for the *actual completed* interaction.
# No state writes, replay safe, reduced mode shows the settled composition.
var choice=""
var hue=Color.WHITE
var elapsed=0.0
var reduced=false
func configure(id:String,tint:Color,reduce:bool):
 choice=id;hue=tint;reduced=reduce;mouse_filter=Control.MOUSE_FILTER_IGNORE
 elapsed=1.3 if reduced else 0.0;set_process(not reduced);queue_redraw()
func _process(delta:float):
 elapsed=minf(1.3,elapsed+delta);queue_redraw()
 if elapsed>=1.3:set_process(false)
func _draw():
 var u=smoothstep(0.0,1.3,elapsed)
 var center=Vector2(size.x*.5,size.y*.5+4)
 var bright=Color(hue,.7);var quiet=Color(hue,.25)
 match choice:
  "trace","wait":
   for side in [-1,1]:
    var points=PackedVector2Array()
    for i in range(81):
     var v=float(i)/80.0
     var angle=float(side)*(TAU*1.35*v+.8*u)
     var r=(12+63*v)*(1.0-.15*u)
     points.append(center+Vector2(cos(angle)*r,sin(angle)*r*.86))
    draw_polyline(points,bright if side==1 else quiet,1.5,true)
    draw_circle(points[points.size()-1],2.4,bright,true,-1,true)
  "echo","listen":
   for i in range(2):
    var point=center+Vector2(-1 if i==0 else 1,-.7)*(44+u*13)
    for j in range(3):
     draw_arc(point,13+j*8+u*3,0,TAU,42,Color(hue,.66-j*.16),1.45,true)
    draw_circle(point,3,bright)
  "reflect","angle":
   for side in [-1,1]:
    var offset=Vector2(side*25.0*(1-u),0)
    var shape=PackedVector2Array()
    for v in [Vector2(0,-67),Vector2(61,0),Vector2(0,67),Vector2(-61,0),Vector2(0,-67)]:
     shape.append(center+offset+v.rotated(float(side)*.24*(1-u)))
    draw_polyline(shape,bright if side==1 else quiet,1.8,true)
   draw_arc(center,74,0,TAU,64,quiet,1.0,true)
