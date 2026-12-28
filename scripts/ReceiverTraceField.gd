extends Node2D
# Render only the committed sequence and the next nearby spatial clue.
const Trace=preload("res://scripts/ReceiverTrace.gd")
var state
var reduced=false
var elapsed=0.0
func configure(s,reduce:bool):
 state=s;reduced=reduce;name="ReceiverTraceField";z_index=3
func _process(dt):
 if not reduced:elapsed+=dt
 queue_redraw()
func cell(p:Vector2i)->Vector2:return Vector2(p)*24+Vector2(12,17)
func _draw():
 if state==null:return
 # The physical receiver continues to twitch even when the optional case
 # was skipped. Only an earned trace reveals its hidden path.
 var meter=cell(Vector2i(27,6))+Vector2(3,-30)
 var phase=.6 if reduced else (sin(elapsed*9.0)+1.0)*.5
 draw_circle(meter,1.9,Color(.88,.68,.33,.55+.45*phase),true,-1,true)
 draw_line(meter+Vector2(-5,3),meter+Vector2(4,3),Color(.77,.78,.52,.7),.8,true)
 if state.g.rheaCase.found:return
 var d=state.receiver_trace_details()
 if d.is_empty() or state.position().distance_to(Vector2i(27,7))>7:return
 var stage=int(d.stage)
 var current=cell(d.target)
 var t=.5 if reduced else (sin(elapsed*3.0)+1.0)*.5
 var brass=Color("#f3d895");var ghost=Color("#b3dbcf")
 # Faint fragmented traces behind the active mark establish direction.
 for i in range(mini(stage,2)):
  var a=cell(Trace.TARGETS[i]);var b=cell(Trace.TARGETS[i+1])
  for j in range(1,7):
   var u=float(j)/7.0;var p=a.lerp(b,u)+Vector2(sin(u*PI)*4,-sin(u*PI)*4)
   draw_circle(p,1.0,Color(brass.r,brass.g,brass.b,.43),true,-1,true)
 if stage==3:
  if state.g.rheaCase.found:return
  draw_polyline(PackedVector2Array([current+Vector2(-7,0),current+Vector2(-2,5),current+Vector2(8,-6)]),ghost,1.7,true)
  return
 # A distinctive trace on the ground, not a UI overlay or automatic movement.
 draw_set_transform(current,0,Vector2(1,.53))
 draw_arc(Vector2.ZERO,12+t*2,0,TAU,36,Color(brass.r,brass.g,brass.b,.72),1.6,true)
 draw_arc(Vector2.ZERO,8,0,TAU,32,ghost,1.2,true)
 draw_set_transform(Vector2.ZERO)
 for i in range(3):
  var p=current+Vector2((i-1)*5,-10-abs(i-1)*2)
  draw_line(p,p+Vector2(0,-3-t*4),ghost,1.4,true)
 if d.can_act:
  draw_circle(current,3,brass,true,-1,true)
  draw_string(ThemeDB.fallback_font,current+Vector2(-4,-25),"Q",HORIZONTAL_ALIGNMENT_LEFT,-1,10,brass)
