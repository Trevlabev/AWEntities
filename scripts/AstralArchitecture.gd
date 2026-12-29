extends Node2D
# Floating objects exist exclusively in already blocked void. Their phase is
# merely a projection of observed plinth state, never spatial permission.
var rows:Array=[]
var elapsed=0.0
var reduced=false
var west=false
var east=false
var filed=false
func configure(m:Dictionary,reduce:bool,id:String="astral",layout_override:Array=[]):
	name="AstralArchitecture";reduced=reduce;set_process(not reduced)
	var layout=[["expedition-folded-stair",Vector2i(5,2),130.0,"west"],["expedition-terraced-ring",Vector2i(24,2),122.0,"east"],["expedition-observatory",Vector2i(5,15),125.0,"west"],["expedition-fractured-sculpture",Vector2i(24,15),127.0,"east"],["expedition-fractured-sculpture",Vector2i(9,2),42.0,"west"],["expedition-folded-stair",Vector2i(20,17),44.0,"east"]]
	if id=="astral_approach":layout=[["expedition-folded-stair",Vector2i(5,5),132.0,"west"],["expedition-terraced-ring",Vector2i(25,5),122.0,"east"],["expedition-observatory",Vector2i(4,21),128.0,"west"],["expedition-fractured-sculpture",Vector2i(27,21),132.0,"east"]]
	if id=="astral_vault":layout=[["expedition-folded-stair",Vector2i(4,3),118.0,"west"],["expedition-terraced-ring",Vector2i(24,3),122.0,"east"],["expedition-observatory",Vector2i(4,14),122.0,"west"],["expedition-fractured-sculpture",Vector2i(25,14),128.0,"east"]]

	if not layout_override.is_empty():
		layout=[]
		for r in layout_override:layout.append([r[0],Vector2i(r[1],r[2]),float(r[3]),"west" if int(r[1])<int(m.width)/2 else "east"])
	for i in range(layout.size()):
		var row=layout[i];var q:Vector2i=row[1];assert(not m.walk[q.y*int(m.width)+q.x]);var tex:Texture2D=load("res://assets/world/dressing/"+row[0]+".png")
		var art=Sprite2D.new();art.name="Suspended_"+str(i);art.texture=tex;art.position=Vector2(q)*24+Vector2(12,12);art.scale=Vector2.ONE*float(row[2])*(.70 if ResourceLoader.exists("res://assets/world/dressing/scenery-"+id.replace("_","-")+".webp") else 1.0)/maxf(tex.get_width(),tex.get_height());art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;art.modulate=Color(1,1,1,.56 if i<4 else .36);art.set_meta("void_cell",q);add_child(art)
		rows.append({"node":art,"position":art.position,"phase":float(i)*1.8,"side":row[3],"base":art.rotation})
func set_stage(left:bool,right:bool,complete:bool):
	west=left;east=right;filed=complete
	if reduced:project(0.0)
func _process(delta:float):elapsed+=delta;project(elapsed)
func project(time:float):
	for row in rows:
		var node:Sprite2D=row.node;var locked=filed or (west if row.side=="west" else east);var phase=float(row.phase)
		var target=Vector2(row.position)
		if not reduced and not locked:target+=Vector2(sin(time*.23+phase)*5.0,cos(time*.34+phase)*6.0)
		node.position=target if reduced else node.position.lerp(target,.08)
		var angle=0.0 if locked or reduced else .045*sin(time*.34+phase)
		node.rotation=angle if reduced else lerpf(node.rotation,angle,.08)
		node.modulate.r=1.0;node.modulate.g=.96 if locked else 1.0;node.modulate.b=.82 if locked else 1.0

func set_reduced(value:bool):
	reduced=value;set_process(not value)
	if value:project(0.0)
