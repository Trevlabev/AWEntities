extends Node2D
# Read-only presentation of the committed briefing incident and case ledger.
# The animation never opens a door, advances a quest, or changes collision.
const Poses=preload("res://scripts/ActorPoseLibrary.gd")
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
func configure(owner,objects:Node,reduce_motion:bool=false):
 state=owner;room=objects;z_index=5;reduced=reduce_motion
 rhea=Sprite2D.new();rhea.name="AttendanceRhea";rhea.position=Vector2(12*24+12,6*24+24);rhea.z_index=7;add_child(rhea)
 Poses.set_world_pose(rhea,"rhea","idle")
 refresh()
func set_reduced(value:bool):
 reduced=value
 if reduced:
  aperture=1.0 if stage in ACTIVE else 0.0
  closing=false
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
  if stage in ["choice","responding"]:
   rhea.position=Vector2(14*24+12,6*24+24)
   Poses.set_world_pose(rhea,"rhea","concern")
  else:
   rhea.position=Vector2(12*24+12,6*24+24)
   Poses.set_world_pose(rhea,"rhea","concern" if stage in ["ready","resolved"] else "idle")
 _process(0)
 queue_redraw()
func _process(delta:float):
 var cinematic=room.get_parent().get_node_or_null("SceneEventDirector/CinematicRhea")
 rhea.visible=not filed and stage in ["breach","choice","responding","ready","resolved"] and (not is_instance_valid(cinematic) or cinematic.is_queued_for_deletion())
 if reduced:return
 age+=delta
 if stage in ACTIVE:
  aperture=move_toward(aperture,1.0,delta*2.6);queue_redraw()
 elif closing:
  aperture=move_toward(aperture,0.0,delta*1.35)
  if aperture<=0.0:closing=false
  queue_redraw()
func _draw():
 if aperture>0.001:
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
