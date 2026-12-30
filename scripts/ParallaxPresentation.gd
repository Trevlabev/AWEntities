extends RefCounted
# Read-only transient visuals. These functions accept the actual scene's CanvasItems.
const SURFACE=preload("res://scripts/ParallaxSurface.gdshader")
static func material_for(effect:int,reduced:bool)->ShaderMaterial:
	var material=ShaderMaterial.new();material.shader=SURFACE
	material.set_shader_parameter("effect",effect);material.set_shader_parameter("reduced_motion",reduced)
	material.set_shader_parameter("strength",0.0);material.set_shader_parameter("phase",0.0)
	return material
static func divergence(plate:TextureRect,reduced:bool):
	if reduced or not is_instance_valid(plate):return
	var mat=material_for(0,false);plate.material=mat;mat.set_shader_parameter("strength",0.66)
	# Subtle physical seam settles while the original divergence remains visible.
	var rise=plate.create_tween();rise.tween_method(func(v:float):mat.set_shader_parameter("strength",v),0.66,0.25,1.45).set_trans(Tween.TRANS_SINE)
static func record_edge(paper:TextureRect,reduced:bool):
	if reduced or not is_instance_valid(paper):return
	var mat=material_for(1,false);paper.material=mat
	var motion=paper.create_tween();motion.tween_method(func(v:float):mat.set_shader_parameter("strength",v),0.0,0.85,.24);motion.tween_method(func(v:float):mat.set_shader_parameter("strength",v),0.85,0.0,.70).set_trans(Tween.TRANS_SINE)
static func align(surface:Sprite2D,reduced:bool,delay:float=0.0):
	if reduced or not is_instance_valid(surface):return
	# A prior material may be part of the actual skin; never overwrite it.
	if surface.material!=null:return
	var mat=material_for(2,false);surface.material=mat
	var move=surface.create_tween();move.tween_interval(maxf(0.0,delay))
	move.tween_method(func(v:float):mat.set_shader_parameter("strength",sin(v*PI)*0.8);mat.set_shader_parameter("phase",v),0.0,1.0,.80).set_trans(Tween.TRANS_SINE)
	move.tween_callback(func():if is_instance_valid(surface) and surface.material==mat:surface.material=null)
static func doorway(curtain:ColorRect,reduced:bool)->Tween:
	if reduced or not is_instance_valid(curtain):return null
	var mat=material_for(3,false);curtain.material=mat
	var fade=curtain.create_tween();fade.tween_method(func(v:float):mat.set_shader_parameter("phase",v),0.0,1.0,.70).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return fade
