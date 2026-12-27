extends Control
# Purely presentational weather; stable bounded particles, no gameplay effects.
var time=0.0
func _process(delta):
	time+=minf(delta,.05);queue_redraw()
func _draw():
	var extent=size
	for i in range(83):
		var x=fposmod(float(i*137)+time*(16.0+float(i%5)*2.0),extent.x+22.0)-11.0
		var y=fposmod(float(i*71)+time*(108.0+float(i%9)*8.0),extent.y+30.0)-15.0
		draw_line(Vector2(x,y),Vector2(x-2.0,y+10.0+float(i%5)),Color(.78,.84,.91,.14+float(i%4)*.03),.7,true)
