extends SceneTree
const Poses=preload("res://scripts/ActorPoseLibrary.gd")
const Appearance=preload("res://scripts/RecruitAppearance.gd")
var fails=0
var checks=0
var app
var out=""
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()!="headless":
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(out+"/"+name+".png")
func pages_from(x:Variant,result:Array):
 if x is Dictionary:
  if x.has("speaker") and x.has("text") and str(x.speaker)=="MARA":result.append(x)
  for v in x.values():pages_from(v,result)
 elif x is Array:
  for v in x:pages_from(v,result)
func run():
 out=OS.get_environment("VISUAL_OUT")
 app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state.new_case();app.reduced_scene_motion=false
 ck(app.dialogue_role({"speaker":"MARA","role":"clerk"})=="mara","historical clerk alias resolves canonical Mara")
 ck(app.dialogue_role({"speaker":"RECRUIT","role":""})=="recruit","legacy unnamed protagonist")
 ck(app.speaker_portrait("recruit")!=null,"default player portrait before registration")
 ck(app.speaker_portrait("mara","concern")!=null,"canonical Mara expression exists")
 ck(app.dialogue_role({"speaker":"FIELD RECORD","role":""})=="","unidentified/document page stays faceless")
 app.state.g.name="Mara";ck(app.dialogue_role({"speaker":"MARA","role":"mara"})=="mara","NPC identity precedes identical recruit name");app.state.g.name="Recruit"
 app.clear(app.title_layer);app.title_layer=null;app.begin_field_prologue();await process_frame
 # Current authored prologue has three Mercer/Rhea pages and no
 # scripted recruit reply; qualify the real current cast, not retired index 4.
 ck(app.field_lines.size()>0,"current authored scripted opening loaded")
 var face:TextureRect
 var icon:TextureRect
 for stage in range(app.field_lines.size()):
  app.field_stage=stage;app.render_field_stage();await process_frame
  var role=app.dialogue_role(app.field_lines[stage],str(app.field_lines[stage].portrait))
  face=app.opening_layer.find_child("ConversationPortrait",true,false) as TextureRect
  icon=app.opening_layer.find_child("AnimatedSpeakerSprite",true,false) as TextureRect
  ck(face!=null and face.texture!=null and str(face.get_meta("AuthoredPortraitSource",face.texture.resource_path)).contains(role),"actual scripted opening portrait for "+role)
  ck(icon!=null and icon.get_meta("SpeakerAction","")=="talk","actual opening speaking motion for "+role)
  if icon!=null:
   var initial=icon.get_meta("SpeakerFrameBox",Rect2())
   ck(initial.size.y>0 and icon.size.y>0,"speaker icon has normalized frame box")
   app.opening_next();await process_frame;await process_frame
   ck(icon.get_meta("SpeakerAction","")=="idle","opening sprite settles when text finishes")
  await capture("opening-"+role+"-"+str(stage))
 app.finish_opening();await process_frame
 var look=Appearance.default();look.base=5;look.hair=7;look.skin=5;look.accessory=2
 ck(app.state.set_recruit_appearance(look),"select customized protagonist")
 app.state.g.name="Marlow"
 app.show_pages([{"speaker":"RECRUIT","role":"","text":"I am ready.","pose":"talk"}],func():pass);await process_frame
 face=app.layer.find_child("ConversationPortrait",true,false) as TextureRect
 icon=app.layer.find_child("SpeakerSprite",true,false) as TextureRect
 ck(face!=null and face.texture.resource_path.ends_with("/5.webp") and face.material is ShaderMaterial,"named customized portrait preserved")
 ck(icon!=null and icon.texture is AtlasTexture and icon.material is ShaderMaterial,"customized rich speaker sprite")
 await capture("custom-recruit")
 var authored=JSON.parse_string(FileAccess.get_file_as_string("res://data/humanity-scenes.json"));var mara=[]
 pages_from(authored,mara);ck(mara.size()>=2,"authored Mara pages recovered")
 for i in range(mara.size()):
  app.show_pages([mara[i]],func():pass);await process_frame
  face=app.layer.find_child("ConversationPortrait",true,false) as TextureRect
  icon=app.layer.find_child("SpeakerSprite",true,false) as TextureRect
  ck(face!=null and face.texture!=null and str(face.get_meta("AuthoredPortraitSource",face.texture.resource_path)).contains("mara"),"actual Mara page "+str(i)+" portrait")
  ck(icon!=null and icon.size.y>0,"actual Mara page "+str(i)+" sprite")
  if i==0:
   ck(face.texture is ImageTexture,"isolated portrait prevents neighboring atlas face bleed")
   await capture("mara-dialogue")
 app.reduced_scene_motion=true
 app.show_pages([{"speaker":"MARA","role":"clerk","text":"The kettle is on."}],func():pass);await process_frame
 face=app.layer.find_child("ConversationPortrait",true,false) as TextureRect
 ck(face!=null and str(face.get_meta("AuthoredPortraitSource",face.texture.resource_path)).contains("mara") and face.get_child_count()==0,"reduced motion uses still portrait")
 var ids=["019","020","021","031","032","033","043","044","045","049","050","051","055","056","057"]
 for id in ids:
  for side in ["front","back"]:
   var path="res://assets/sprites/AWE-"+id+"-"+side+".png"
   var tex=load(path) as Texture2D
   ck(tex!=null and tex.get_size()==Vector2(512,512),"new sprite "+id+" "+side)
   var b=tex.get_image().get_used_rect()
   ck(b.size.x>100 and b.size.y>100 and b.end.y<=483 and b.position.x>0,"valid transparent cropped art "+id+" "+side)
   var action=load("res://assets/sprites/action/AWE-"+id+"-"+side+"-action.png") as Texture2D
   ck(action!=null and action.get_size()==tex.get_size(),"matching action pose "+id+" "+side)
  ck(ResourceLoader.exists("res://assets/sprites/AWE-"+id+"-icon.png"),"matching icon "+id)
 app.close_panel();app.queue_free();await process_frame
 print("VISUAL QA ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
