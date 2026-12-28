extends Node2D
# Rendering only. Rain, reflected light and signal flicker do not affect gameplay.
var bounds=Vector2.ZERO
var elapsed=0.0
var indoors=false
var reduced=false
func configure(m:Dictionary,reduce:bool,id:String):
 name="RealmAtmosphere";bounds=Vector2(float(m.width)*24,float(m.height)*24);indoors=id in ["dark_station","dark_lost_property"];reduced=reduce;set_process(not reduce);z_index=4
func _process(delta:float):
 elapsed+=delta;queue_redraw()
func _draw():
 if indoors:return
 for i in range(46):
  var x=fposmod(float(i*139)+elapsed*34.0,bounds.x)
  var y=fposmod(float(i*83)+elapsed*144.0,bounds.y)
  draw_line(Vector2(x,y),Vector2(x-4,y+12),Color("#adc4d644"),.65)

func set_reduced(value:bool):
 reduced=value;set_process(not value);queue_redraw()
