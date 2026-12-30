extends Node2D
# Read-only presentation of the committed briefing incident and case ledger.
# The animation never opens a door, advances a quest, or changes collision.
const Poses=preload("res://scripts/ActorPoseLibrary.gd")
const ManifestationFX=preload("res://scripts/ManifestationPerformance.gd")
const ACTIVE=["breach","choice","responding"]
var state
var room:Node
var rhea:Sprite2D
var stage=""
var filed=false
var reduced=false
var aperture=0.0
var age=0.0
var closing=false
var portal:Sprite2D
var portal_shader:ShaderMaterial
var actor_move:Tween
func configure(owner,objects:Node,reduce_motion:bool=false):
 state=owner;room=objects;z_index=5;reduced=reduce_motion
 rhea=Sprite2D.new();rhea.name="AttendanceRhea";rhea.position=Vector2(12*24+12,6*24+24);rhea.z_index=7;add_child(rhea)
 Poses.set_world_pose(rhea,"rhea","idle",36.0,reduced)
 var art=load("res://assets/manifestation/attendance-breach.png") as Texture2D
 if art!=null:
  portal=Sprite2D.new();portal.name="RenderedAttendanceBreach";portal.texture=art;portal.position=Vector2(16*24+12,5*24+12-37);portal.scale=Vector2.ONE*(86.0/float(art.get_height()));portal.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;portal.z_index=2
  portal_shader=ManifestationFX.portal_material(reduced);portal.material=portal_shader;add_child(portal);portal.hide()
 refresh()
func set_reduced(value:bool):
 reduced=value
 if reduced:
  aperture=1.0 if stage in ACTIVE else 0.0
  closing=false
 if is_instance_valid(portal_shader):portal_shader.set_shader_parameter("reduced_motion",value)
 _process(0.0)
 queue_redraw()
func refresh():
 var next=str(state.g.orientationEvent.stage)
 filed=state.g.orientationDebrief!=null
 if next!=stage:
  var prior=stage
  stage=next
  if stage in ACTIVE:
   if prior=="" or reduced:aperture=1.0
   closing=false
  elif stage=="ready" and prior in ACTIVE and not reduced:
   closing=true
  else:
   aperture=0.0;closing=false
  age=0.0
  if actor_move and actor_move.is_valid():actor_move.kill()
  var destination=Vector2(14*24+12,6*24+24) if stage in ["choice","responding"] else Vector2(12*24+12,6*24+24)
  var pose="concern" if stage in ["choice","responding","ready","resolved"] else "idle"
  var start=rhea.position
  if not reduced and not prior.is_empty() and start.distance_to(destination)>1.0 and stage in ACTIVE:
   actor_move=rhea.create_tween()
   actor_move.tween_method(func(t:float):
    rhea.position=start.lerp(destination,t);Poses.set_world_walk(rhea,"rhea",destination-start,start.distance_to(rhea.position),36.0,false)
   ,0.0,1.0,.72)
   actor_move.tween_callback(func():Poses.set_world_pose(rhea,"rhea",pose,36.0,false))
  else:rhea.position=destination;Poses.set_world_pose(rhea,"rhea",pose,36.0,reduced)
 _process(0)
 queue_redraw()
# Presentation gate only. The existing native incident stage is already
# committed. Do not reveal the aperture before the actual incoming call.
var pre_record=false
func set_pre_record(value:bool):
 if value==pre_record:return
 pre_record=value
 if value:
  aperture=0.0
  if is_instance_valid(portal):portal.hide()
  queue_redraw()
 elif stage in ACTIVE:
  aperture=1.0 if reduced else 0.0
  _process(0.0)
func _process(delta:float):
 var cinematic=room.get_parent().get_node_or_null("SceneEventDirector/CinematicRhea")
 rhea.visible=not filed and stage in ["breach","choice","responding","ready","resolved"] and (not is_instance_valid(cinematic) or cinematic.is_queued_for_deletion())
 if pre_record:
  aperture=0.0
  if is_instance_valid(portal):portal.hide()
  return
 if reduced:
  if is_instance_valid(portal):
   portal.visible=aperture>0.001;portal_shader.set_shader_parameter("aperture",aperture);portal_shader.set_shader_parameter("phase",0.0)
  return
 age+=delta
 if stage in ACTIVE:
  aperture=move_toward(aperture,1.0,delta*2.6);queue_redraw()
 elif closing:
  aperture=move_toward(aperture,0.0,delta*1.35)
  if aperture<=0.0:closing=false
  queue_redraw()
 if is_instance_valid(portal):
  portal.visible=aperture>0.001;portal_shader.set_shader_parameter("aperture",aperture);portal_shader.set_shader_parameter("phase",age)
func _draw():
 if aperture>0.001 and is_instance_valid(portal):
  draw_set_transform(Vector2(16*24+12,5*24+25),0.0,Vector2(1.0,.24))
  for i in range(6):
   var radius=48.0-float(i)*6.0
   draw_circle(Vector2.ZERO,radius,Color(.93,.61,.28,.027*aperture))
  draw_set_transform(Vector2.ZERO)
 if aperture>0.001 and not is_instance_valid(portal):
  # A fragment of an impossible railway platform. The spill on the actual
  # floor makes the threatened space clear; the slit collapses only when
  # the authoritative player action resolves the breach.
  var origin=Vector2(16*24+12,5*24+12);var a=aperture
  var pulse=1.0 if reduced else 0.90+0.10*sin(age*1.6)
  draw_set_transform(origin,0.0,Vector2(maxf(.025,a),1.0))
  var outline=Rect2(Vector2(-16,-42),Vector2(32,48))
  var o=outline.position
  var spill=PackedVector2Array([o+Vector2(-4,48),o+Vector2(36,48),o+Vector2(54,70),o+Vector2(-22,70)])
  draw_colored_polygon(spill,Color(.48,.37,.87,.19*a*pulse))
  draw_rect(outline.grow(7),Color(.39,.32,.71,.09*a*pulse))
  draw_rect(outline.grow(4),Color(.52,.43,.85,.18*a*pulse))
  draw_rect(outline.grow(2),Color(.72,.61,.96,.26*a*pulse))
  draw_rect(outline,Color(.05,.08,.15,.97))
  draw_colored_polygon(PackedVector2Array([o+Vector2(2,47),o+Vector2(12,19),o+Vector2(20,19),o+Vector2(30,47)]),Color(.38,.34,.53,.9))
  for side in [-1,1]:
   draw_line(o+Vector2(16+side*10,47),o+Vector2(16+side*2,20),Color(.85,.75,.65,.85),1.1)
  for i in range(6):
   draw_line(o+Vector2(10-i*1.3,23+i*4),o+Vector2(22+i*1.3,23+i*4),Color(.29,.23,.45,.9),1)
  draw_circle(o+Vector2(16,10),5,Color(.88,.71,.50,.23*pulse))
  draw_circle(o+Vector2(16,10),2,Color(1,.87,.61,.95*pulse))
  draw_rect(outline,Color(.72,.64,.99,.92),false,1.4)
  draw_line(o+Vector2(2,2),o+Vector2(2,46),Color(.89,.83,1,.8),1)
  draw_set_transform(Vector2.ZERO)
 if filed:
  var desk=room.get_node_or_null("Point_briefing") as Node2D
  if not is_instance_valid(desk):return
  # Persistent physical status board distinguishes the closed incident from
  # the person who is still missing, even after the player leaves and returns.
  var at=desk.position+Vector2(-43,-67)
  draw_rect(Rect2(at+Vector2(1,2),Vector2(88,26)),Color(.04,.07,.10,.65))
  draw_rect(Rect2(at,Vector2(88,26)),Color("#263d42"))
  draw_rect(Rect2(at,Vector2(88,26)),Color("#a28e6a"),false,1)
  draw_rect(Rect2(at+Vector2(3,3),Vector2(17,20)),Color("#c4b993"))
  for i in range(4):draw_line(at+Vector2(5,6+i*3),at+Vector2(16,6+i*3),Color("#44525a"),1)
  draw_circle(at+Vector2(17,20),3,Color("#779d84"))
  draw_string(ThemeDB.fallback_font,at+Vector2(23,10),"BRIEFING SAFE",HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#e0ebd6"))
  var rescue=state.june_search_details()
  draw_string(ThemeDB.fallback_font,at+Vector2(23,20),"JUNE / HOME" if rescue.stage=="reunited" else "JUNE / SEARCH",HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#e5cf92"))
