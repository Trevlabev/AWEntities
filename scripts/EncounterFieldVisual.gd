extends Node2D
# Presentation only. Each motif reflects a committed field-state snapshot.
var phenotype:String
var stable=false
var observed=false
var reduced=false
var t=0.0
var vacancy_mode=false
func _ready():
 # Node entry auto-enables _process; restore the configured motion policy.
 set_process(not reduced and not (vacancy_mode and stable))
func configure(b:Dictionary,reduce:bool):
 var rules=preload("res://scripts/EncounterPhenomena.gd")
 phenotype=rules.id(b);stable=rules.ready(b);observed=b.observed or b.scanned;reduced=reduce
 name="EncounterPhenomenonVisual"
 set_process(not reduced)
func configure_reading(entity:String,visual:String,recorded:bool,reduce:bool):
 # A field reading illustrates behavior, not guaranteed binding readiness.
 var styles={"ink":"AWE-010","roots":"AWE-013","signal":"AWE-037","shade":"AWE-028","ring":"AWE-061","aperture":"AWE-022","void":"AWE-125","orbit":"AWE-109","future":"AWE-016","lantern":"AWE-085","shadowbite":"AWE-093","inverse_flame":"AWE-083","silence":"AWE-019","dream_bloom":"AWE-034"}
 phenotype=entity if entity in ["AWE-014","AWE-084"] else str(styles.get(visual,entity))
 stable=false;observed=recorded;reduced=reduce
 name="ReadingPhenomenonVisual"
 scale=Vector2(1.15,1.15);position=Vector2(97,148)-Vector2(367,159)*scale
 set_process(not reduced)
# Reuse the canonical void motif in direct exposure at the actual specimen.
# The protective relation stabilizes its movement; this never commits a fact.
func configure_protected_vacancy(protected:bool,recorded:bool,reduce:bool):
 phenotype="AWE-125";stable=protected;observed=recorded;reduced=reduce;vacancy_mode=true
 name="ProtectedVacancyVisual"
 scale=Vector2(.95,.95);position=Vector2(364,142)-Vector2(367,159)*scale
 set_process(not reduced and not stable)
func _process(dt:float):
 t+=dt
 queue_redraw()
func _draw():
 var now=0.0 if reduced else t
 var origin=Vector2(367,159)
 var tint=Color("#a9e0b7") if stable else Color("#e6b586")
 match phenotype:
  "AWE-019":
   var center=origin+Vector2(0,-30)
   for i in range(5):
    var q=.55 if stable or reduced else fmod(now*.42+float(i)*.20,1.0)
    var radius=lerpf(55.0,17.0,q)
    draw_arc(center,radius,-2.87,-.28,40,Color(.87,.69,.49,.48*(1.0-q)),1.3,true)
  "AWE-034":
   var center=origin+Vector2(0,-37)
   for i in range(7):
    var angle=float(i)*TAU/7.0+(0.0 if stable or reduced else now*.23)
    var tip=center+Vector2(cos(angle)*35,sin(angle)*22)
    draw_circle(tip,2.0,Color("#e3b9e7a0"),true,-1,true)
    draw_circle(tip,5.5,Color("#d1b5eb18"),true,-1,true)
  "AWE-083","AWE-084":
   # The negative flame draws pale reflections inward; the underlying
   # animated specimen is never concealed by the telemetry.
   var center=origin+Vector2(0,-32 if phenotype=="AWE-083" else -50)
   draw_set_transform(origin+Vector2(0,2),0,Vector2(1,.29))
   draw_arc(Vector2.ZERO,47,0,TAU,48,Color("#231923bc"),5.0,true)
   draw_arc(Vector2.ZERO,47,0,TAU,48,Color(tint,.44),1.15,true)
   draw_set_transform(Vector2.ZERO)
   for i in range(7):
    var a=float(i)*TAU/7.0
    var q=.55 if stable or reduced else fmod(now*.48+float(i)*.17,1.0)
    var r=lerpf(43.0,13.0,q)
    var tip=center+Vector2.from_angle(a)*r
    draw_line(tip+Vector2.from_angle(a)*5.0,tip,Color(tint,.70),1.1,true)
    draw_circle(tip,1.5,Color("#d7d0bd"),true,-1,true)
  "AWE-016":
   for i in range(3):
    var d=Vector2(12*i-12,-24-8*i)
    var shift=0.0 if stable else sin(now*3-i)*5
    var center=origin+d+Vector2(shift,0)
    draw_polyline(PackedVector2Array([center+Vector2(-9,0),center+Vector2(0,-8),center+Vector2(9,0),center]),Color(tint,.51-i*.09),1.2,true)
  "AWE-085":
   for i in range(3):
    var w=20+i*10+(0.0 if stable else sin(now*1.6-i)*4)
    draw_polyline(PackedVector2Array([origin+Vector2(-w,2),origin+Vector2(-w,-59-i*4),origin+Vector2(0,-76-i*5),origin+Vector2(w,-59-i*4),origin+Vector2(w,2)]),Color(tint,.46-i*.085),1.0,true)
  "AWE-093":
   var gap=.2 if stable else .6+sin(now*1.8)*.35
   draw_set_transform(origin+Vector2(0,2),0,Vector2(1,.24))
   draw_arc(Vector2.ZERO,49,gap,TAU-gap,48,Color(tint,.46),3.3,true)
   draw_arc(Vector2.ZERO,39,gap*2,TAU-gap*2,48,Color("#30233e"),7.0,true)
   draw_set_transform(Vector2.ZERO)
  "AWE-109":
   for i in range(2):
    var c=origin+Vector2((-1 if i==0 else 1)*(24 if stable else 36+sin(now+i)*9),-23)
    draw_arc(c,26,0,TAU,36,Color(tint,.34),1.0,true)
    draw_line(c,origin,Color(tint,.30),1,true)
  "AWE-014":
   for i in range(6):
    var ang=float(i)*TAU/6
    var a=origin+Vector2(cos(ang)*21,sin(ang)*7)
    var b=origin+Vector2(cos(ang)*55,sin(ang)*18)
    draw_line(a,b,Color(tint,.42),1.2,true)
    draw_circle(b,2 if stable else 2+absf(sin(now*2+i))*2,Color(tint,.55),true,-1,true)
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
