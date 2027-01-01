extends RefCounted
## Shared rendering and actual projected picking for close-up interactive models.
static func render_size(logical: Vector2) -> Vector2i:
 var s=Vector2(maxf(1,logical.x),maxf(1,logical.y))
 var scale=minf(3.4,minf(1600.0/s.x,960.0/s.y))
 return Vector2i(roundi(s.x*scale),roundi(s.y*scale))
static func install_surface(view: TextureRect, owner: Control, viewport: SubViewport):
 view.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 viewport.size=render_size(owner.size)
 viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
 owner.resized.connect(func():
  if is_instance_valid(viewport):
   viewport.size=render_size(owner.size)
   viewport.render_target_update_mode=SubViewport.UPDATE_ONCE)
static func screen(cam: Camera3D, vp:SubViewport, extent:Vector2, p:Vector3)->Vector2:
 return cam.unproject_position(p)/Vector2(vp.size)*extent
static func hit_bounds(node:Node3D,cam:Camera3D,vp:SubViewport,extent:Vector2)->Rect2:
 var meshes=node.find_children("*","MeshInstance3D",true,false)
 if node is MeshInstance3D:meshes.push_front(node)
 var first=true
 var bounds=Rect2()
 for mesh in meshes:
  if not mesh.visible or mesh.mesh==null:continue
  var box:AABB=mesh.get_aabb()
  for i in range(8):
   var q=screen(cam,vp,extent,mesh.global_transform*box.get_endpoint(i))
   if first:bounds=Rect2(q,Vector2.ZERO);first=false
   else:bounds=bounds.expand(q)
 if first:bounds=Rect2(screen(cam,vp,extent,node.global_position)-Vector2(7,7),Vector2(14,14))
 return bounds.grow(6)
static func hit_score(node:Node3D,cam:Camera3D,vp:SubViewport,extent:Vector2,pointer:Vector2,center:Vector2)->float:
 var b=hit_bounds(node,cam,vp,extent)
 if not b.has_point(pointer) and pointer.distance_to(center)>17:return INF
 return pointer.distance_to(center)
static func arrow(canvas:Control,a:Vector2,b:Vector2,color:Color):
 if a.distance_to(b)<7:return
 var d=(b-a).normalized()
 canvas.draw_line(a,b,Color("#152026"),4,true)
 canvas.draw_line(a,b,color,1.8,true)
 var n=d.orthogonal()
 canvas.draw_colored_polygon(PackedVector2Array([b,b-d*8+n*4,b-d*8-n*4]),color)
 canvas.draw_arc(b,7,0,TAU,32,color,1.5,true)
static func tag(canvas:Control,point:Vector2,content:String,tint:Color):
 var font=ThemeDB.fallback_font
 var width=font.get_string_size(content,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x+10
 var at=Vector2(clampf(point.x-width*.5,3,maxf(3,canvas.size.x-width-3)),clampf(point.y,20,canvas.size.y-15))
 canvas.draw_style_box(_tag_style(tint),Rect2(at,Vector2(width,14)))
 canvas.draw_string(font,at+Vector2(5,10),content,HORIZONTAL_ALIGNMENT_LEFT,-1,10,tint)
static func _tag_style(tint:Color)->StyleBoxFlat:
 var b=StyleBoxFlat.new()
 b.bg_color=Color("#121c22");b.border_color=tint;b.set_border_width_all(1);b.set_corner_radius_all(3)
 return b

# A physically grounded matte examination surface. The prop still owns every
# moving mesh; the shadow catcher is presentation-only and never pickable.
static func place_stage(rig:Node3D,viewport:SubViewport):
 var floor=INF
 for node in rig.find_children("*","MeshInstance3D",true,false):
  var mesh=node as MeshInstance3D
  if mesh.mesh==null:continue
  var bounds=mesh.get_aabb()
  for i in range(8):floor=minf(floor,(mesh.global_transform*bounds.get_endpoint(i)).y)
 if floor==INF:return
 var platform=MeshInstance3D.new();platform.name="ExaminationSurface"
 var plane=PlaneMesh.new();plane.size=Vector2(24,24);platform.mesh=plane
 var material=StandardMaterial3D.new()
 material.albedo_color=Color("#11191e");material.roughness=.96;material.metallic=0.;material.metallic_specular=.12
 platform.material_override=material;platform.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 viewport.add_child(platform);platform.position.y=floor-.04
