extends Node2D
# Small tangible clock response, anchored to the prop rather than screen HUD.
# Read-only presentation of the canonical first investigation.
var phase=0.0
var stage=""
var reduced=false
func configure(at:Vector2,reduce:bool):
 name="ReceptionClockField";position=at;reduced=reduce;set_process(not reduced)
func set_reduced(value:bool):
 reduced=value;set_process(not reduced);queue_redraw()
func update_stage(value:String):
 if stage==value:return
 stage=value;queue_redraw()
func _process(dt):
 phase+=dt
 if stage in ["unseen","seeking"]:queue_redraw()
func _draw():
 # The two pieces of paper remain physically with the clock.
 if stage in ["listened","compared","told"]:
  draw_rect(Rect2(6,7,10,7),Color("#302c25"),true)
  draw_colored_polygon(PackedVector2Array([Vector2(4,5),Vector2(13,5),Vector2(16,12),Vector2(7,12)]),Color("#d3bd91"))
  draw_line(Vector2(7,7),Vector2(13,7),Color("#716654"),.7)
  draw_line(Vector2(8,9),Vector2(14,9),Color("#716654"),.7)
 else:
  var beat=0.5 if reduced else pow(maxf(0.0,cos(phase*TAU)),7)
  draw_arc(Vector2.ZERO,7+beat*4,0,TAU,30,Color(.95,.70,.36,.16+beat*.33),.8,true)
  draw_line(Vector2(-2,-12),Vector2(2,-12),Color(.94,.7,.37,.3+beat*.5),1.0)
