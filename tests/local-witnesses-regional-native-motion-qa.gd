extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var fails=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:fails+=1;printerr("FAIL ",msg)
func shot(key:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+key+".png")
func find_button(root_node:Node,caption:String)->Button:
 for b in root_node.find_children("*","Button",true,false):
  if str(b.text).begins_with(caption) and not b.disabled:return b
 return null
func place(s,area:String):
 s.set_ecology_enabled(false);s.visit(area)
 var m=s.map_data()
 for y in range(1,int(m.height)-1):
  for x in range(1,int(m.width)-1):
   var p=Vector2i(x,y)
   if not s.valid_cell(p,m) or not s.point_at(p).is_empty() or not s.door_at(p).is_empty():continue
   s.g.x=x;s.g.y=y
   if s.habitat_candidates().size()>=5:return
func fresh(area:String):
 var s=S.new()
 if not s.load_case("user://188-relay.json"):printerr("missing genuine fixture");quit(2)
 s.recover();place(s,area);return s
func locate(s,id:String)->Dictionary:
 for p in s.field_points():
  if p.id==id:return p
 return {}
func approach(s,id:String)->bool:
 for i in range(150):
  if s.nearby(id):return true
  var p=locate(s,id)
  if p.is_empty():return false
  var r=s.route(Vector2i(p.x,p.y))
  if r.get("steps",[]).is_empty():return false
  var d=r.steps[0]
  if not s.step(d.x,d.y) or s.g.battle!=null:return false
 return false
func capture_mode(a,mode:int,id:String,caption:String)->bool:
 var seen=false
 var limit=Time.get_ticks_msec()+18000
 while Time.get_ticks_msec()<limit and (a.battle_animating or not seen):
  if is_instance_valid(a.enemy_view) and a.enemy_view.material is ShaderMaterial:
   var mat=a.enemy_view.material
   if int(mat.get_shader_parameter("regional_mode"))==mode and absf(float(mat.get_shader_parameter("drive")))>.45 and not seen:
    seen=true;await shot(id+"-"+caption)
  if not a.battle_animating:break
  await process_frame
 return seen
func perform(a,mode:int,id:String,caption:String):
 while a.battle_animating:await process_frame
 var proto=find_button(a.battle_controls,"PROTOCOL")
 if proto!=null:proto.pressed.emit()
 await process_frame
 var guard=find_button(a.battle_controls,"Guard")
 if guard==null:guard=find_button(a.battle_controls,"GUARD")
 ck(guard!=null,"native Guard control exists "+id)
 if guard==null:return
 guard.pressed.emit()
 await process_frame
 var seen=await capture_mode(a,mode,id,caption)
 ck(seen,"actual committed enemy gesture rendered "+id+" mode "+str(mode))
func run():
 for row in [["alder_habitat","wild-alder-umbrellit","AWE-067",false],["alder_habitat","wild-alder-keyling","AWE-069",false],["relay_woods","wild-memetic-pagelet","AWE-089",true],["relay_assembly","wild-memetic-applause","AWE-130",false]]:
  var s=fresh(row[0]);s.set_ecology_enabled(true)
  ck(approach(s,row[1]),"native legal walking reaches "+row[2])
  var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
  app.reduced_scene_motion=false;app.state=s;app.start_case();app.cancel_cast_intro();await process_frame
  var actor=app.world.get_node_or_null("Objects/Point_"+row[1])
  ck(is_instance_valid(actor) and actor.material is ShaderMaterial and int(actor.material.get_shader_parameter("regional_style"))>0,"actual overworld creature material "+row[2])
  await shot(row[2]+"-field")
  app.interact_world(row[1]);await process_frame
  var observe=app.layer.get_node_or_null("FieldObserve")
  ck(observe!=null and not observe.disabled,"native field study displayed "+row[2])
  if row[3] and observe!=null:
   observe.pressed.emit();await process_frame
   var local=app.layer.find_children("*","TextureRect",true,false).filter(func(v):return v.material is ShaderMaterial and int(v.material.get_shader_parameter("regional_style"))==5)
   ck(local.size()==1,"actual observation portrait articulates Pagelet")
   await create_timer(.35).timeout;await shot(row[2]+"-observe")
  var btn=find_button(app.layer,"APPROACH")
  ck(btn!=null,"actual approach control available")
  if btn==null:app.queue_free();await process_frame;continue
  btn.pressed.emit();await process_frame
  ck(s.g.battle!=null and s.g.battle.enemy.id==row[2],"native encounter committed "+row[2])
  ck(app.enemy_view.material is ShaderMaterial and int(app.enemy_view.material.get_shader_parameter("regional_style"))>0,"actual battle actor uses region rig")
  while app.battle_animating:await process_frame
  await shot(row[2]+"-battle")
  if row[2] in ["AWE-067","AWE-069"]:
   var cue=app.regional_foley.stream(row[2],"encounter")
   ck(cue is AudioStreamWAV,"regional physical Foley clip exists")
   app.entity_voice.stop()
   ck(app.play_entity_voice(row[2],"encounter") and app.entity_voice.stream==cue,"actual encounter voice uses dedicated channel")
   ck(app.entity_voice.get_meta("specimen","")==row[2],"correct species voice metadata")
  if row[3]:
   var proto=find_button(app.battle_controls,"PROTOCOL")
   if proto:proto.pressed.emit()
   await process_frame
   var guard=find_button(app.battle_controls,"Guard")
   ck(guard!=null,"first safe-opening Guard button")
   if guard:guard.pressed.emit()
   await process_frame
   while app.battle_animating:await process_frame
  if row[2]=="AWE-067":
   await perform(app,4,row[2],"ward")
   ck(int(s.g.battle.status.enemy_guard)>0,"native ward actually granted")
  else:
   if row[2]=="AWE-130":
    # Exercise the hit and deferred branch, rather than the legitimate 5%
    # miss observed in the first render pass. Native roll remains authoritative.
    for seed in range(300):
     var probe=s.g.battle.duplicate(true);probe.accuracy_seed=seed
     if s.Rules.attack_hits(probe,s.data.moves["Standing Ovation"],{},true):s.g.battle.accuracy_seed=seed;break
   await perform(app,3 if row[2]=="AWE-130" else 1,row[2],"charge" if row[2]=="AWE-130" else "attack")
   if row[2]=="AWE-130":
    ck(not s.deferred_get(s.g.battle,s.g.party[int(s.g.active)],false).is_empty(),"actual delayed applause remains native")
    ck(app.entity_voice.get_meta("specimen","")=="AWE-130" and app.entity_voice.get_meta("event","")=="signature" and app.entity_voice.stream.resource_path.ends_with("AWE-130-signature.ogg"),"original VOX signature plays on deferred announcement")
  if s.g.battle!=null:
   ck(s.save_case("user://196-"+row[2]+".json"),"native record saves after visual gesture")
   var old=S.new();ck(old.load_case("user://196-"+row[2]+".json") and old.g.battle.enemy.id==row[2],"actual battle save reopens "+row[2])
  app.queue_free();await process_frame;await process_frame
 print("REGIONAL NATIVE MOTION ",n-fails,"/",n," failures ",fails);quit(fails!=0)
