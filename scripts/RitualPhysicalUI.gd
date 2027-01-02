extends RefCounted
## Shared rendering and actual projected picking for close-up interactive models.
static var profile="Automatic"
static func set_profile(value:String):
 profile=value if value in ["Automatic","Full","Balanced","Performance"] else "Automatic"
static func software_renderer()->bool:
 var name=RenderingServer.get_video_adapter_name().to_lower()
 return "llvmpipe" in name or "swiftshader" in name or "software" in name
static func budget()->String:
 # WebGL's memory budget is separate from the desktop display resolution.
 # Never allocate the legacy 3.4x target plus MSAA on it.
 if OS.has_feature("web"):return "Performance" if profile=="Performance" else "Balanced"
 if profile=="Automatic":return "Balanced" if software_renderer() else "Full"
 return profile
static func render_size(logical: Vector2) -> Vector2i:
 var s=Vector2(maxf(1,logical.x),maxf(1,logical.y))
 var mode=budget()
 var scale=1.65 if mode=="Performance" else 2.6 if mode=="Balanced" else 2.8
 var cap=Vector2(960,576) if mode=="Performance" else Vector2(1280,768)
 scale=minf(scale,minf(cap.x/s.x,cap.y/s.y))
 return Vector2i(maxi(16,roundi(s.x*scale)),maxi(16,roundi(s.y*scale)))
static func shadows()->bool:
 return budget()=="Full" and not OS.has_feature("web")
static func configure_viewport(viewport:SubViewport,logical:Vector2):
 # Apply the final resolution before adding the SubViewport to the tree.
 # This avoids two GPU-target allocations during construction.
 viewport.size=render_size(logical)
 viewport.msaa_3d=Viewport.MSAA_2X if shadows() else Viewport.MSAA_DISABLED
 viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
static func install_surface(view: TextureRect, owner: Control, viewport: SubViewport):
 view.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var target=render_size(owner.size)
 if viewport.size!=target:viewport.size=target
 viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
 owner.resized.connect(func():
  if is_instance_valid(viewport):
   var next=render_size(owner.size)
   if viewport.size!=next:viewport.size=next;viewport.render_target_update_mode=SubViewport.UPDATE_ONCE)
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


# Compile the real common material pipeline during initial title preparation,
# not on the player's first instrument interaction. A 64px offscreen target
# owns no gameplay state, is freed immediately and never appears in the UI.
static var warmed_mode=""
static func warm_common_pipeline(host:Node)->int:
 var mode=budget()
 if warmed_mode==mode or DisplayServer.get_name()=="headless":return 0
 var t=Time.get_ticks_msec()
 var vp=SubViewport.new();vp.name="InstrumentPipelineWarmup";vp.size=Vector2i(64,64);vp.own_world_3d=true
 vp.msaa_3d=Viewport.MSAA_2X if shadows() else Viewport.MSAA_DISABLED
 vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 host.add_child(vp)
 var rig=preload("res://scripts/LiveObjectMaterials.gd").load_model("res://assets/ritual-live/return-switch-live.glb")
 if rig==null:vp.queue_free();return 0
 vp.add_child(rig);preload("res://scripts/LiveObjectMaterials.gd").apply(rig);place_stage(rig,vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#10181c")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#9cb6c4");env.ambient_light_energy=.42
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 var cam=Camera3D.new();vp.add_child(cam);cam.projection=Camera3D.PROJECTION_ORTHOGONAL;cam.size=3.36;cam.position=Vector3(.85,7.7,3.15);cam.look_at(Vector3(0,.23,0),Vector3.UP);cam.current=true
 for i in range(3):
  var light=DirectionalLight3D.new();light.rotation_degrees=[Vector3(-53,-38,0),Vector3(-30,135,0),Vector3(-20,46,0)][i]
  light.light_energy=[.85,.36,.27][i];light.light_color=[Color("#fff0cc"),Color("#a4cad1"),Color("#eac59a")][i]
  light.shadow_enabled=i==0 and shadows();vp.add_child(light)
 await RenderingServer.frame_post_draw
 if is_instance_valid(vp):
  vp.render_target_update_mode=SubViewport.UPDATE_DISABLED
  host.remove_child(vp);vp.queue_free()
 warmed_mode=mode
 return Time.get_ticks_msec()-t
