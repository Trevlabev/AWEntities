extends Node2D
# Read-only presentation of the authoritative orientation event and case ledger.
const Poses=preload("res://scripts/ActorPoseLibrary.gd")
var state
var room:Node
var rhea:Sprite2D
var stage=""
var filed=false
func configure(owner,objects:Node):
 state=owner;room=objects;z_index=5
 rhea=Sprite2D.new();rhea.name="AttendanceRhea";rhea.position=Vector2(12*24+12,6*24+24);rhea.z_index=7;add_child(rhea)
 Poses.set_world_pose(rhea,"rhea","idle")
 refresh()
func refresh():
 stage=str(state.g.orientationEvent.stage);filed=state.g.orientationDebrief!=null
 # Cinematic staging is separate, so avoid two copies of the speaker.
 _process(0)
 queue_redraw()
func _process(_delta:float):
 var cinematic=room.get_parent().get_node_or_null("SceneEventDirector/CinematicRhea")
 rhea.visible=stage in ["breach","choice","responding","ready","resolved"] and (not is_instance_valid(cinematic) or cinematic.is_queued_for_deletion())
func _draw():
 if stage in ["breach","choice","responding"]:
  # A non-traversable apparition, not a second exit or collision authority.
  var origin=Vector2(16*24+12,5*24+12)
  var outline=Rect2(origin-Vector2(12,32),Vector2(24,40))
  var o=outline.position
  # The opening shows an impossible fragment of a railway platform: violet
  # light in the room, a night-black interior, receding rails and a tiny lamp.
  draw_rect(outline.grow(4),Color(0.39,0.34,0.64,0.08))
  draw_rect(outline.grow(2),Color(0.52,0.43,0.8,0.19))
  draw_rect(outline,Color(0.09,0.10,0.20,0.85))
  draw_colored_polygon(PackedVector2Array([o+Vector2(2,39),o+Vector2(9,19),o+Vector2(15,19),o+Vector2(22,39)]),Color(0.45,0.37,0.55,0.84))
  for side in [-1,1]:
   draw_line(o+Vector2(12+side*8,39),o+Vector2(12+side*2,17),Color(0.85,0.75,0.65,0.85),1)
  for i in range(4):
   draw_line(o+Vector2(6-i,24+i*4),o+Vector2(18+i,24+i*4),Color(0.27,0.22,0.43,0.8),1)
  draw_circle(o+Vector2(12,9),4,Color(0.83,0.69,0.5,0.20))
  draw_circle(o+Vector2(12,9),1.7,Color(1.0,0.85,0.58,0.85))
  draw_rect(outline,Color(0.76,0.69,0.9,0.82),false,1.4)
  draw_line(o+Vector2(2,2),o+Vector2(2,38),Color(0.89,0.83,1.0,0.75),1)
  draw_colored_polygon(PackedVector2Array([o+Vector2(-2,40),o+Vector2(26,40),o+Vector2(36,47),o+Vector2(-12,47)]),Color(0.52,0.43,0.8,0.13))
 if filed:
  var desk=room.get_node_or_null("Point_briefing") as Node2D
  if not is_instance_valid(desk):return
  # Mount the filed case on the briefing wall rather than a floating reward icon.
  var at=desk.position+Vector2(-27,-62)
  draw_rect(Rect2(at+Vector2(1,2),Vector2(70,23)),Color(0.04,0.07,0.10,0.65))
  draw_rect(Rect2(at,Vector2(70,23)),Color("#314044"))
  draw_rect(Rect2(at,Vector2(70,23)),Color("#a28e6a"),false,1)
  draw_rect(Rect2(at+Vector2(3,3),Vector2(17,17)),Color("#c4b993"))
  for i in range(3):draw_line(at+Vector2(5,6+i*3),at+Vector2(16,6+i*3),Color("#44525a"),1)
  draw_circle(at+Vector2(17,17),3,Color("#779d84"))
  draw_string(ThemeDB.fallback_font,at+Vector2(24,9),"FILE 00-00",HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#d6e2d3"))
  draw_string(ThemeDB.fallback_font,at+Vector2(24,19),"SEARCH OPEN",HORIZONTAL_ALIGNMENT_LEFT,-1,6,Color("#e5cf92"))
