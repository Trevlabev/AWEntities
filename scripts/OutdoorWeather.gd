extends Node2D
# A sparse read-only environmental motion layer. The actual reference tiles
# determine where water ripples; no visual ripple opens or closes a path.
const Wind=preload("res://scripts/OutdoorWind.gdshader")
var water:Array[Vector2]=[]
var elapsed=0.0
var reduced=false
func configure(world:Node2D,m:Dictionary,reduce:bool):
	name="OutdoorWeather";reduced=reduce;set_process(not reduced)
	if not reduced:
		var objects=world.get_node("Objects")
		for n in objects.get_children():
			if not n is Sprite2D or not n.visible or not str(n.name).begins_with("Tree_"):continue
			var mat=ShaderMaterial.new();mat.shader=Wind;mat.set_shader_parameter("amplitude",1.25/maxf(.01,n.scale.x));mat.set_shader_parameter("phase",n.position.x*.032+n.position.y*.015);n.material=mat
	for y in range(int(m.height)):
		for x in range(int(m.width)):
			if str(m.tiles[y*int(m.width)+x]).contains("water") and (x*13+y*7)%3==0:water.append(Vector2(x*24,y*24))
func _process(delta:float):elapsed+=delta;queue_redraw()
func _draw():
	var time=0.0 if reduced else elapsed
	for i in range(water.size()):
		var p=water[i];var x=fposmod(time*3.0+i*7,15.0);var y=5.0+fposmod(i*11,13.0)
		var color=Color(.60,.78,.77,.16+.08*sin(time*.9+i))
		draw_line(p+Vector2(x,y),p+Vector2(minf(23,x+9),y),color,.7,true)
