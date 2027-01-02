extends Node2D
# A visual projection of the canonically anchored nearby entity. These traces
# never move an entity, change collision, reveal an unseen encounter or initiate combat.
var state
var current:Array=[]
var time=0.0
var reduced=false
var authored_loops={}
const CUES={"shelter":"reverse_puddle","receiver":"twin_voices","echo":"twin_voices","audience":"twin_voices"}
func frame_cue(key:String,at:Vector2,t:float,alpha:float,extent:float):
 if not authored_loops.has(key):
  var tex=load("res://assets/coherence-wave1/loops/"+key+".webp") as Texture2D
  if tex==null or tex.get_size()!=Vector2(768,384):return
  authored_loops[key]=tex
 var frame=7 if reduced else posmod(floori(t*10.0),24)
 var r=Rect2(Vector2((frame%6)*128,floori(frame/6.0)*96),Vector2(128,96))
 var sz=Vector2(extent,extent*.75)
 draw_texture_rect_region(authored_loops[key],Rect2(at-sz*.5,sz),r,Color(1,1,1,alpha),false,true)

func configure(s,reduce:bool):
 state=s;reduced=reduce;name="FieldPhenomena";z_index=2;refresh_points()
func refresh_points(projected:Variant=null):
 current=(state.field_points() if projected==null else projected).filter(func(p):return p.kind=="wild" and state.field_phenomena.has(p.entity))
 set_process(not current.is_empty())
 queue_redraw()
func _process(dt):
 if not reduced:time+=dt
 queue_redraw()
func _draw():
 if state==null or state.g.battle!=null:return
 var player=Vector2(state.position())*24+Vector2(12,12)
 var objects=get_parent().get_node_or_null("Objects")
 for p in current:
  # The committed battle consumes a habitat spawn before its animation
  # finishes. Never dereference a cached field actor's vanished receipt.
  var habitat_observed=false
  if p.get("habitat",false):
   var live=state.habitat_point()
   if live.is_empty() or live.id!=p.id or live.entity!=p.entity:continue
   var receipt=state.g.ecology.regions.get(state.g.map,{}).get("spawn")
   if not receipt is Dictionary:continue
   habitat_observed=bool(receipt.get("read",false))
  var profile=state.field_phenomena[p.entity]
  if state.g.directExposure.resolved.has(str(state.g.map)+":"+str(p.id)):continue
  var at=Vector2(float(p.x)*24+12,float(p.y)*24+18)
  # Keep environmental traces attached to the actual interpolated actor.
  var actor=objects.get_node_or_null("HabitatManifestation" if p.get("habitat",false) else "Point_"+str(p.id)) if objects else null
  if actor is Sprite2D and actor.visible:at=actor.position-Vector2(0,6)
  var distance=at.distance_to(player)
  if distance>112 or not state.point_available(str(p.id)):continue
  var f=clampf(1.0-distance/130.0,.17,1.0);var t=time+float(p.x+p.y)*.27
  var wave=0.5 if reduced else (sin(t*2.1)+1.0)*.5
  var col:Color
  var local=str(profile.get("regional_behavior","")) if profile.get("regional_readings",{}).has(state.g.map) else ""
  if CUES.has(local):
   # The original Sol motion atlas replaces redundant schematic marks.
   # Reverse rain belongs at the creature's feet; a voice pair is emitted
   # from its body, not an unrelated meter on the ground.
   frame_cue(CUES[local],at+Vector2(0,4 if local=="shelter" else -18),t,.80*f,46.0 if local=="shelter" else 38.0)
  match "" if CUES.has(local) else str(profile.visual):
   "silence":
    # Sound waves attenuate into the ear/field boundary, not an arbitrary icon.
    col=Color("#cfad86");col.a=.48*f
    for i in range(4):
     var q=.55 if reduced else fmod(t*.42+float(i)*.25,1.0)
     var radius=lerpf(24.0,7.0,q)
     var center=at+Vector2(0,-15)
     draw_arc(center,radius,-2.7,-.35,26,Color(col.r,col.g,col.b,col.a*(1.0-q)),1.2,true)
   "dream_bloom":
    col=Color("#d7b4e1");col.a=.59*f
    for i in range(5):
     var a=float(i)*TAU/5.0
     var orbit=Vector2(cos(a)*15.0,sin(a)*9.0)
     if not reduced:orbit=orbit.rotated(t*.18)
     var tip=at+orbit+Vector2(0,-17)
     draw_circle(tip,1.6+wave*.5,col,true,-1,true)
     draw_circle(tip,3.8,Color(col.r,col.g,col.b,.09*f),true,-1,true)
   "inverse_flame":
    var center=at+Vector2(0,-16)
    var darkness=Color("#141119");darkness.a=.58*f
    var rim=Color("#b8a6c3");rim.a=.64*f
    draw_circle(center,8.0+wave*3.0,darkness,true,-1,true)
    for i in range(5):
     var a=float(i)*TAU/5.0
     var q=.55 if reduced else fmod(t*.45+float(i)*.24,1.0)
     var radius=lerpf(24.0,6.0,q)
     var start=center+Vector2.from_angle(a)*radius
     var end=center+Vector2.from_angle(a)*maxf(4.0,radius-6.0)
     draw_line(start,end,rim,1.4,true)
     draw_circle(end,1.4,rim,true,-1,true)
   "roots":
    col=Color("#b1daa5");col.a=.58*f
    for i in range(5):
     var angle=float(i)*TAU/5.0
     var tip=at+Vector2(cos(angle)*16,sin(angle)*7)
     var mid=at.lerp(tip,.56)+Vector2(sin(angle)*3,-2)
     draw_polyline(PackedVector2Array([at,mid,tip]),col,1.05,true)
     draw_circle(tip,1.4+wave,col,true,-1,true)
   "signal":
    col=Color("#e0b07c");col.a=.51*f
    for i in range(4):
     var y=-23+i*5+sin(t*3+i)*1.5
     var offset=sin(t*4+i)*3
     draw_line(at+Vector2(-13+offset,y),at+Vector2(5+offset,y),col,1.0,true)
   "shade","void":
    col=Color("#3e3146");col.a=.67*f
    draw_set_transform(at+Vector2(5+wave*6,4),0,Vector2(1,.39))
    draw_circle(Vector2.ZERO,17,col,true,-1,true)
    draw_set_transform(Vector2.ZERO)
    var edge=Color("#a48eb0");edge.a=.37*f
    draw_arc(at+Vector2(5+wave*6,3),13,0.0,PI,22,edge,1.0,true)
   "aperture":
    col=Color("#b7d5c8");col.a=.54*f
    var skew=wave*3
    var shape=PackedVector2Array([at+Vector2(-12,4),at+Vector2(-12+skew,-25),at+Vector2(10+skew,-25),at+Vector2(10,4)])
    draw_polyline(shape,col,1.25,true)
    draw_line(at+Vector2(-5,7),at+Vector2(12,7),col,1.0,true)
   "ring":
    col=Color("#d2ae88");col.a=.5*f
    var radius=8+wave*7
    draw_arc(at+Vector2(0,-17),radius,-2.7,-.4,26,col,1.1,true)
    draw_arc(at+Vector2(0,-17),radius+5,.4,2.7,26,col,1.0,true)
   "ink":
    col=Color("#b3b0d1");col.a=.46*f
    var points=PackedVector2Array()
    for i in range(19):
     var u=float(i)/18.0;points.append(at+Vector2(-16+u*32,sin(u*TAU+t*.9)*3+5))
    draw_polyline(points,col,1.1,true)
   "orbit":
    col=Color("#d6d5ba");col.a=.58*f
    for i in range(3):
     var a=(0.0 if reduced else t*.8)+float(i)*TAU/3.0
     var pos=at+Vector2(cos(a)*19,sin(a)*11-11)
     draw_circle(pos,1.9,col,true,-1,true)
    draw_arc(at+Vector2(0,-10),16,0,TAU,36,Color(col.r,col.g,col.b,.19*f),.8,true)
   "future":
    col=Color("#efe6ad");col.a=.52*f
    for i in range(3):
     var gap=8+i*5;var shift=0.0 if reduced else sin(t*2.7+i)*2
     draw_arc(at+Vector2(gap,-14+shift),6+i*2,-1.5,1.4,18,Color(col,.26+float(2-i)*.11),1,true)
   "lantern":
    col=Color("#f0cf88");col.a=.58*f
    var w=6+wave*2
    draw_polyline(PackedVector2Array([at+Vector2(-w,4),at+Vector2(-w,-21),at+Vector2(0,-28),at+Vector2(w,-21),at+Vector2(w,4)]),col,1.0,true)
   "shadowbite":
    col=Color("#b4a1ce");col.a=.54*f
    draw_arc(at+Vector2(5,3),14,0.15+wave*.7,PI*1.4,24,col,1.2,true)
  var key=str(state.g.map)+":"+str(p.id)
  if state.g.fieldReadings.has(key) or habitat_observed:
   var mark=Color("#a7d6b9");mark.a=.85*f
   draw_circle(at+Vector2(12,-23),2.1,mark,true,-1,true)
