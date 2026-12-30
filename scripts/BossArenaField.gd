extends Node2D
# Battle ambience follows the real committed boss phase, not a gameplay flag.
var boss_kind=""
var phase=1
var reduced=false
var age=0.0
func configure(kind:String,stage:int,reduce:bool):
 boss_kind=kind;phase=stage;reduced=reduce;name="BossArenaPresence";set_process(not reduced);queue_redraw()
func _process(delta:float):
 age+=delta;queue_redraw()
func set_phase(stage:int):
 phase=stage;queue_redraw()
func _draw():
 var c=Vector2(363,116);var strength=.35 if phase==2 else .12
 var t=0.0 if reduced else age
 if boss_kind=="astral_guardian":
  # Projection planes intersect as the observed angle changes.
  for j in range(3):
   var theta=float(j)*PI*.67+t*.17
   var axis=Vector2(cos(theta),sin(theta)*.34)
   var normal=Vector2(-axis.y,axis.x)
   var vertices=PackedVector2Array([c-axis*74,c+normal*25,c+axis*74,c-normal*25,c-axis*74])
   draw_polyline(vertices,Color(.78,.64,.36,strength),.95,true)
   if phase==2:
    var q=c+axis*(61+sin(t*.8+j)*5)
    draw_colored_polygon(PackedVector2Array([q+Vector2(-3,0),q+Vector2(0,-4),q+Vector2(3,0),q+Vector2(0,4)]),Color(.91,.75,.48,.78))
 elif boss_kind=="dark_guardian":
  # The incoming station transmission spreads low, across the physical stage.
  for j in range(5):
   var points=PackedVector2Array()
   for i in range(45):
    var x=-108.0+float(i)*216.0/44.0
    var e=sin(float(i)*PI/44.0)
    var y=24.0+j*5.0+sin(x*.07+t*.8+j*.9)*e*(3.0 if phase==1 else 8.0)
    points.append(c+Vector2(x,y))
   draw_polyline(points,Color(.77,.53,.32,strength*.75),1.1,true)
