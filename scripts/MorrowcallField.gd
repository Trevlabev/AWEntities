extends Node2D
# Tactical projection of a conditional future; behind, not over, the partner.
# Read-only presentation, disabled animation under reduced motion.
var time=0.0
var reduced=false
func configure(reduce:bool):
 reduced=reduce;name="ConditionalAperture";set_process(not reduced);queue_redraw()
func _process(d:float):
 time+=d;queue_redraw()
func _draw():
 var c=Vector2(115,120)
 var breath=0.0 if reduced else sin(time*1.8)*2.0
 var radius=49.0+breath
 for i in range(3):
  var points=PackedVector2Array()
  for j in range(37):
   var a=TAU*j/36.0
   points.append(c+Vector2(cos(a)*radius,sin(a)*(radius*.91)))
  draw_polyline(points,Color(0.12,0.065,0.13,0.66-i*.16),6.0-i*1.5,true)
  radius+=2.8
 draw_arc(c,54.0+breath,.13,TAU-.16,72,Color("#d5a18bb0"),1.8,true)
 draw_line(c+Vector2(-62,7),c+Vector2(62,-7),Color("#e35b5eae"),1.4,true)
