extends Node2D
# Presentation-only response rings for committed specimen experiments. No state changes.
var species:String=""
var elapsed=0.0
var atlas:Sprite2D
const AffinityImpact=preload("res://scripts/AffinityImpactAtlas.gd")
func configure(id:String,affinity:String=""):
 species=id;z_index=2;name="SpecimenReaction"
 if species not in ["AWE-001","AWE-004","AWE-007","AWE-061","AWE-063","AWE-022"] and not affinity.is_empty():
  var motion=AffinityImpact.new()
  if motion.configure(affinity,false):
   motion.scale*=.77;motion.modulate.a=.76;add_child(motion);atlas=motion
  else:motion.queue_free()

func _process(dt):
 elapsed+=dt
 if elapsed>1.2:queue_free();return
 if is_instance_valid(atlas):
  atlas.set_progress(elapsed/1.2)
  atlas.modulate.a=sin(clampf(elapsed/1.2,0.0,1.0)*PI)*.76
 queue_redraw()
func _draw():
 var p=clampf(elapsed/1.2,0.0,1.0)
 var alpha=sin(p*PI)*.72
 var mint=Color("#a3d7c7",alpha);var brass=Color("#e2c88e",alpha)
 match species:
  "AWE-001":
   for i in range(3):
    var offset=float(i)*17.0
    draw_arc(Vector2(34+offset,-11),12+22*p,PI*.65,PI*1.35,24,Color(mint,alpha*(1.0-.22*i)),1.2,true)
  "AWE-004":
   for i in range(5):
    if i==3:continue
    var x=-36+18*i
    draw_rect(Rect2(Vector2(x,46),Vector2(10,8)),brass,false,1.4)
  "AWE-007":
   for i in range(5):
    var a=TAU*i/5.0+p*.75
    draw_line(Vector2.from_angle(a)*35,Vector2.from_angle(a)*53,brass,1.2,true)
  "AWE-061","AWE-063":
   for i in range(3):
    var f=clampf(p*1.4-float(i)*.15,0.0,1.0)
    draw_arc(Vector2(0,-17),10+f*40,PI*1.12,PI*1.88,32,Color(mint,alpha*(1-f)),1.5,true)
  "AWE-022":
   var w=42.0+12*p
   draw_polyline(PackedVector2Array([Vector2(-w,42),Vector2(-w,-42),Vector2(w,-42),Vector2(w,42)]),mint,1.6,true)
