extends Node2D
## Original semantic combat presentation. No state, HP or PP ownership.
## A registered affinity atlas supplies material and light; these telemetry
## marks explain the *relationship*, distinguishing a ward, a target and
## the environment. Compact labels remain on the native battle HUD.
var effect: String=""
var tint=Color.WHITE
var elapsed:float=0.0
var duration:float=.66
var settled=false
var reduced=false
func configure(name_in:String,property:String,recipient:String,color:Color,low_motion:bool):
 name="TacticalTechnique"
 effect=property;tint=color;reduced=low_motion
 duration=.25 if reduced else .66
 set_meta("technique",name_in);set_meta("effect",effect);set_meta("recipient",recipient)
 z_index=6
func _process(delta):
 elapsed+=delta
 if elapsed>=duration:settled=true;set_process(false)
 queue_redraw()
func tick_ring(radius:float,a:float,c:Color,n:int=8):
 for i in range(n):
  var v=Vector2.from_angle(a+TAU*float(i)/n)
  draw_line(v*(radius-4),v*radius,c,1.5,true)
func _draw():
 var life=clampf(elapsed/duration,0.0,1.0)
 var t=.68 if reduced else smoothstep(0,1,life)
 var alpha=minf(1.0,(life+.05)*7.0)*(1.0-smoothstep(.78,1.0,life))
 var c=Color(tint,alpha*.94)
 var dim=Color(tint,alpha*.48)
 var white=Color("#e9efdf",alpha*.87)
 var r=lerpf(38.0,24.0,t)
 match effect:
  "mark","fracture","dissolve","disorient":
   # Four calibrated corners fix the target, not the caster.
   var gap=lerpf(37.0,22.0,t)
   for x in [-1.0,1.0]:
    for y in [-1.0,1.0]:
     var p=Vector2(x*gap,y*gap*.78)
     draw_polyline(PackedVector2Array([p-Vector2(x*9,0),p,p-Vector2(0,y*9)]),c,1.8,true)
   if effect=="fracture" or effect=="dissolve":
    var crack=PackedVector2Array([Vector2(-12,-24),Vector2(-4,-8),Vector2(-10,2),Vector2(6,10),Vector2(11,24)])
    draw_polyline(crack,dim if effect=="dissolve" else white,2.0,true)
   elif effect=="disorient":
    draw_arc(Vector2(-9,2),18,-PI*.87,PI*.52,28,dim,1.6,true)
    draw_arc(Vector2(9,-2),18,-PI*.50,PI*.87,28,c,1.6,true)
   else:draw_circle(Vector2.ZERO,3.0,white,true,-1,true)
  "colonize":
   # Branching paths propagate from the colony toward the affected form.
   for i in range(5):
    var a=float(i)*TAU/5.0
    var v=Vector2.from_angle(a)
    var q=v*lerpf(8.0,37.0,t)
    var points=PackedVector2Array([Vector2.ZERO,v*6,q+v.orthogonal()*5.0,q])
    draw_polyline(points,c,1.4,true)
    draw_line(q,q+v.rotated(-.7)*7,dim,1.3,true)
    draw_circle(q,2.5,white,true,-1,true)
  "drowse":
   for i in range(3):
    var q=clampf(t-float(i)*.12,0.0,1.0)
    var p=Vector2(-6+float(i-1)*9,-lerpf(-10.0,28.0,q))
    draw_arc(p,8+float(i)*3,PI*.18,PI*1.65,26,dim if i==2 else c,1.8,true)
  "anchor":
   # Two grounded foot restraints with a closing bridge.
   for side in [-1.0,1.0]:
    var p=Vector2(side*lerpf(37.0,24.0,t),24)
    draw_polyline(PackedVector2Array([p+Vector2(-8,-17),p+Vector2(-8,0),p+Vector2(8,0),p+Vector2(8,-17)]),c,2.0,true)
    draw_line(p,Vector2(0,24),dim,1.4,true)
   draw_line(Vector2(-12,24),Vector2(12,24),white,2.1,true)
  "guard","projection","chronal_shelter","cleanse","symbiosis":
   # A protective shell closes around the acting combatant. The
   # orientation of the time markers distinguishes a chronal shelter.
   draw_arc(Vector2.ZERO,r,-PI*.95,PI*.95,48,c,2.1,true)
   draw_arc(Vector2.ZERO,r+5,PI*.05,PI*.95,32,dim,1.3,true)
   if effect=="chronal_shelter":tick_ring(r+4,0.0,white,12)
   elif effect=="cleanse" or effect=="symbiosis":
    for i in range(3):
     var p=Vector2(float(i-1)*15,-12.0-16.0*t)
     draw_line(p-Vector2(0,5),p+Vector2(0,5),white,1.5,true)
     draw_line(p-Vector2(5,0),p+Vector2(5,0),white,1.5,true)
   elif effect=="projection":tick_ring(r,.5,dim,6)
  "false_signal","suppress","fear","deferred_hit":
   # Interrupted or retained events read as incomplete rings.
   draw_arc(Vector2.ZERO,r,-PI*.78,PI*.28,30,c,2.2,true)
   draw_arc(Vector2.ZERO,r,PI*.52,PI*1.10,24,dim,1.4,true)
   if effect=="deferred_hit":
    tick_ring(r,0.0,white,12)
    var a=-PI/2+t*TAU
    draw_line(Vector2.ZERO,Vector2.from_angle(a)*r*.66,white,2.0,true)
   else:
    draw_line(Vector2(-13,11),Vector2(6,-12),white,2.0,true)
  "sync":
   # Both signatures meet in shared space; no target damage implied.
   for side in [-1.0,1.0]:
    var origin=Vector2(side*lerpf(33.0,20.0,t),0)
    draw_arc(origin,22,0,TAU,40,c,1.8,true)
    draw_arc(origin,17,-PI*.8,PI*.8,24,dim,1.2,true)
   draw_line(Vector2(-14,0),Vector2(14,0),white,1.5,true)
   draw_circle(Vector2.ZERO,3.0,white,true,-1,true)
  "field_stabilization","field":
   # A thin neutral horizon spans the shared space without obscuring
   # either creature. Its three sample markers converge independently.
   var width=lerpf(70.0,103.0,t)
   draw_line(Vector2(-width,25),Vector2(width,25),c,1.6,true)
   draw_line(Vector2(-width,-25),Vector2(width,-25),dim,1.2,true)
   for x in [-1.0,0.0,1.0]:draw_line(Vector2(x*width,21),Vector2(x*width,29),white,2.0,true)
  _:
   draw_arc(Vector2.ZERO,r,0,TAU,36,c,1.5,true)
   tick_ring(r+3,0.0,dim)
