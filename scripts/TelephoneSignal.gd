extends Node2D
# Subtle diegetic phone response, driven by observed canonical evidence.
var time=0.0
var reduced=false
func _ready():
	visibility_changed.connect(sync)
	sync()
func set_reduced(value:bool):
	reduced=value
	sync()
func sync():
	set_process(is_visible_in_tree() and not reduced)
	queue_redraw()
func _process(delta:float):
	if not is_visible_in_tree() or reduced:return
	time+=delta;queue_redraw()
func _draw():
	var phase=.46 if reduced else fmod(time,2.5)
	if phase>1.35:return
	for i in range(3):
		var p=clampf((phase-i*.19)/.85,0.0,1.0)
		if p<=0.0 or p>=1.0:continue
		draw_arc(Vector2.ZERO,7.0+p*13.0,PI*1.12,PI*1.88,22,Color("#d7b489",.85*(1.0-p)),1.2,true)
	draw_circle(Vector2(0,-3),2.0,Color("#eaa78a",.65))
