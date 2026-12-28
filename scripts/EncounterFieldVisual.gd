extends Node2D
# Presentation only. Each motif reflects a committed field-state snapshot.
var phenotype:String
var stable=false
var observed=false
var reduced=false
var t=0.0
func configure(b:Dictionary,reduce:bool):
 var rules=preload("res://scripts/EncounterPhenomena.gd")
 phenotype=rules.id(b);stable=rules.ready(b);observed=b.observed or b.scanned;reduced=reduce
 name="EncounterPhenomenonVisual"
 set_process(not reduced)
func _process(dt:float):
 t+=dt
 queue_redraw()
func _draw():
 var now=0.0 if reduced else t
 var origin=Vector2(367,159)
 var tint=Color("#a9e0b7") if stable else Color("#e6b586")
 match phenotype:
  "AWE-010":
   # Offset ink impressions shift around the sprite footprint until traced.
   for i in range(3):
    var path=PackedVector2Array()
    for j in range(33):
     var a=float(j)*TAU/32.0
     var wobble=0.0 if observed else 3.0*sin(a*5+now*2+i)
     path.append(origin+Vector2(cos(a)*(39+i*6+wobble),sin(a)*(8+i*2+wobble*.4)))
    var c=Color(tint,.48-float(i)*.09)
    draw_polyline(path,c,1.0,true)
  "AWE-013":
   # Linked root network with distinct junctions. Scanning reveals its
   # branch nodes; the pulse ceases once contact stabilizes.
   for j in range(7):
    var a=PI+float(j)*PI/6.0
    var end=origin+Vector2(cos(a)*61,sin(a)*15)
    var mid=origin.lerp(end,.47)+Vector2(sin(a*3)*7,-3)
    draw_polyline(PackedVector2Array([origin,mid,end]),Color(tint,.6),1.1,true)
    var amplitude=0.0 if stable else .5+.5*sin(now*2.7-j*.76)
    draw_circle(end,1.7+amplitude*2.0,Color(tint,.8),true,-1,true)
  "AWE-037":
   for i in range(5):
    var radius=9.0+i*6.0
    var center=origin+Vector2(0,-54)
    var pulse=0.0 if stable else sin(now*4-i*.8)*3
    draw_arc(center,radius+pulse,-2.83,-.31,32,Color(tint,.42-float(i)*.045),1.2,true)
    draw_arc(center,radius+pulse,.31,2.83,32,Color(tint,.22),.8,true)
  "AWE-028":
   var shift=2.0 if stable else 11.0+sin(now*2.2)*3
   var path=PackedVector2Array()
   for j in range(33):
    var a=float(j)*TAU/32.0
    path.append(origin+Vector2(shift+cos(a)*51,sin(a)*9))
   draw_colored_polygon(path,Color("#3b284e70"))
   draw_polyline(path,Color(tint,.62),1.2,true)
  "AWE-061":
   var c=origin+Vector2(0,-57)
   for i in range(3):
    var r=10.0+float(i)*9.0+(0.0 if stable else sin(now*3-i)*2.5)
    draw_arc(c,r,-2.62,-.52,28,Color(tint,.55-float(i)*.08),1.5,true)
    draw_arc(c,r,.52,2.62,28,Color(tint,.28),1.0,true)
   for i in range(3):
    draw_circle(c+Vector2((i-1)*8,0),2 if stable else 1.2+absf(sin(now*2+i)),Color(tint,.85),true,-1,true)
  "AWE-022":
   for i in range(3):
    var shift=0.0 if observed else sin(now*1.8+i)*5.0
    var a=origin+Vector2(-30-i*5+shift,0);var b=origin+Vector2(30+i*5+shift,0)
    draw_polyline(PackedVector2Array([a,a+Vector2(0,-75-i*4),b+Vector2(0,-75-i*4),b]),Color(tint,.52-float(i)*.10),1.25,true)
  "AWE-125":
   for i in range(4):
    var r=18.0+i*9.0
    var phase=0.0 if stable else now*.42+i*.8
    for j in range(3):
     var a=phase+j*TAU/3.0
     draw_arc(origin+Vector2(0,-19),r,a,a+.92,20,Color(tint,.44-i*.055),1.2,true)
   draw_circle(origin+Vector2(0,-19),12,Color("#16172290"),true,-1,true)
