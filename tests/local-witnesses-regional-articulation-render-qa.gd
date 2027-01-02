extends SceneTree
var pass_count=0
var fail_count=0
var ids=["AWE-067","AWE-068","AWE-069","AWE-070","AWE-089","AWE-090","AWE-091","AWE-092","AWE-130"]
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 if ok:pass_count+=1;print("PASS ",msg)
 else:fail_count+=1;printerr("FAIL ",msg)
func shot(key:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame;await RenderingServer.frame_post_draw
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+key+".png")
func run():
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 # Private test surface: reuse actual battle actor crop and configure methods;
 # no new art, no fake State, no public project mutation.
 app.process_mode=Node.PROCESS_MODE_DISABLED
 app.hide();app.ui.hide()
 var canvas=CanvasLayer.new();canvas.layer=15;root.add_child(canvas)
 var c=Control.new();c.size=Vector2(960,576);canvas.add_child(c)
 var bg=ColorRect.new();bg.color=Color("#283234");bg.size=c.size;c.add_child(bg)
 for side in ["front","back"]:
  var views=[]
  for i in range(ids.size()):
   var id=ids[i]
   var rect=TextureRect.new();rect.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;rect.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
   var x=float(i%3)*320.0;var y=floori(float(i)/3.0)*192.0
   rect.position=Vector2(x+16,y+18);rect.size=Vector2(288,166);rect.texture=app.battle_actor_texture(id+"-"+side);rect.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;c.add_child(rect)
   var label=Label.new();label.text=id+"  "+side.to_upper();label.position=Vector2(x+18,y+2);c.add_child(label)
   app.configure_creature_pose(rect,id)
   ck(rect.material is ShaderMaterial and int(rect.material.get_shader_parameter("regional_style"))==i+1,"real battle actor "+id+" style")
   ck(bool(rect.material.get_shader_parameter("regional_back"))==(side=="back"),"side-specific joint coordinates "+id+" "+side)
   views.append(rect)
  app.reduced_scene_motion=true
  for v in views:app.set_creature_phase(v,0.0);app.set_creature_drive(v,0.0,1.0)
  ck(views.all(func(v):return not v.material.get_shader_parameter("regional_enabled")),"exact canonical reduced-motion image "+side)
  await shot(side+"-reduced")
  app.reduced_scene_motion=false
  for v in views:app.set_creature_phase(v,0.7);app.set_creature_drive(v,0.0,1.0)
  await shot(side+"-idle")
  for v in views:v.material.set_shader_parameter("regional_mode",1);app.set_creature_phase(v,1.9);app.set_creature_drive(v,1.0,1.0)
  await shot(side+"-strike")
  for v in views:v.material.set_shader_parameter("regional_mode",4);app.set_creature_phase(v,0.7);app.set_creature_drive(v,1.0,1.0)
  await shot(side+"-guard")
  for v in views:v.material.set_shader_parameter("regional_mode",2);app.set_creature_phase(v,1.05);app.set_creature_drive(v,-1.0,-1.0)
  await shot(side+"-recoil")
  # No variant texture file is generated. Each actual front/rear preserves
  # its original Texture2D reference across four distinct motions.
  for i in range(views.size()):
   var rect=views[i];ck(rect.texture==app.battle_actor_texture(ids[i]+"-"+side),"canonical source retained "+ids[i]+" "+side)
   rect.queue_free()
  for ch in c.get_children():
   if ch is Label:ch.queue_free()
  await process_frame
 app.queue_free();canvas.queue_free();await process_frame
 print("REGIONAL ARTICULATION ",pass_count,"/",pass_count+fail_count);quit(fail_count>0)
