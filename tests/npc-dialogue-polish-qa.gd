extends SceneTree
var passed=0
var failed=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 if ok:passed+=1;print("PASS ",msg)
 else:failed+=1;push_error(msg)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state.new_case();app.reduced_scene_motion=false;app.text_speed="Slow"
 var lab=JSON.parse_string(FileAccess.get_file_as_string("res://data/lab-reveal.json"))
 var delight:Dictionary=lab[0].duplicate(true);delight.erase("sceneAction")
 ck(app.dialogue_gesture(delight,"vale")=="relieved","Vale authored delighted beat selects an existing articulated pose")
 var explicit=delight.duplicate(true);explicit.pose="concern"
 ck(app.dialogue_gesture(explicit,"vale")=="concern","Explicit authored pose outranks sentiment")
 ck(app.dialogue_gesture({"manifestationBeat":"protective_concern"},"officer")=="safety","Mercer protective moment uses actual safety pose")
 ck(app.dialogue_gesture({"expression":"relieved"},"rhea")=="relieved","Rhea emotional expression links to actual motion")
 var before=app.state.g.duplicate(true)
 var finish={"done":false}
 app.show_pages([delight],func():finish.done=true);await process_frame;await process_frame
 var face=app.layer.find_child("ConversationPortrait",true,false)
 var sprite=app.layer.find_child("SpeakerSprite",true,false)
 ck(face!=null and face.texture.resource_path.contains("vale-delight"),"Authored Vale delight portrait remains selected")
 ck(sprite!=null and sprite.get_meta("SpeakerAction","")=="relieved","Actual native dialogue uses synchronized relieved gesture")
 var button=app.layer.find_child("DialogueContinue",true,false)
 ck(button!=null and button.text=="REVEAL TEXT","Visible text-reveal action")
 app.advance_conversation();await process_frame;await process_frame
 ck(sprite.get_meta("SpeakerAction","")=="idle","NPC body settles when text finished")
 ck(app.state.g==before,"Presentation does not mutate native case")
 var content=JSON.parse_string(FileAccess.get_file_as_string("res://data/chapter02-content.json"))
 var pages=[]
 collect(content,pages)
 pages.sort_custom(func(a,b):return str(a.text).length()>str(b.text).length())
 var longest=pages[0].duplicate(true)
 ck(str(longest.text).length()>250,"Real authored long dialogue selected")
 app.text_speed="Instant";app.show_pages([longest],func():finish.done=true);await process_frame;await process_frame
 var sc=app.layer.find_child("DialogueTextScroll",true,false)
 var read=app.layer.find_child("DialogueContinue",true,false)
 ck(sc!=null and app.dialogue_scroll_remaining(sc),"Real long line overflows the visible native card")
 ck(read.text.begins_with("READ MORE"),"Native continuation tells player there is additional text")
 ck(not finish.done,"No narrative advancement yet")
 read.pressed.emit();await process_frame
 ck(sc.scroll_vertical>0 and not finish.done,"Continue reveals additional text without advancing page")
 ck(read.text=="CONTINUE","Once read, button returns to Continue")
 read.pressed.emit();await process_frame
 ck(finish.done,"Completing the line reaches the original callback")
 app.reduced_scene_motion=true;app.text_speed="Slow";app.show_pages([delight],func():pass);await process_frame
 sprite=app.layer.find_child("SpeakerSprite",true,false)
 ck(sprite.get_meta("SpeakerAction","")=="relieved","Reduced motion displays selected still gesture")
 var n=sprite.get_meta("SpeakerFrame",-1);await create_timer(.3).timeout
 ck(sprite.get_meta("SpeakerFrame",-1)==n,"Reduced motion never cycles")
 print("NPC UI QA ",passed," passed / ",failed," failed")
 quit(1 if failed else 0)
func collect(value:Variant,out:Array):
 if value is Dictionary:
  if value.get("role","")=="vale" and value.has("text"):out.append(value)
  for v in value.values():collect(v,out)
 elif value is Array:
  for v in value:collect(v,out)
