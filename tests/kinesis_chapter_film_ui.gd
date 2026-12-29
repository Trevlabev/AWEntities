extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func load_record(m,name):
 var s=State.new();ck(s.load_case(OS.get_environment("CHAPTER_FIXTURES")+"/"+name+".json"),"actual connected journey "+name)
 m.state=s;m.start_case();await process_frame;m.reduced_scene_motion=false;m.text_speed="Instant"
 return s
func pages(m):
 for i in range(24):
  if is_instance_valid(m.boss_reveal) or m.page_queue.is_empty() and not m.panel_done.is_valid():break
  m.advance_page();await process_frame
func capture(name):
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("user://"+name+".png")
func wait_for_film(m,key)->bool:
 for i in range(100):
  if is_instance_valid(m.boss_reveal) and m.current_story_film==key:return true
  await create_timer(.025).timeout
 return false
func finish(m,key,natural=false):
 if DisplayServer.get_name()!="headless":
  ck(await wait_for_film(m,key),"actual contextual film "+key)
  if not is_instance_valid(m.boss_reveal):return
  var before=m.state.g.duplicate(true)
  ck(m.boss_reveal.name=="ChapterFilm" and m.boss_video.stream.resource_path=="res://"+str(JSON.parse_string(FileAccess.get_file_as_string("res://data/kinesis-chapters.json")).clips[key].path),"exact approved derivative")
  await create_timer(.6).timeout
  ck(m.boss_video.stream_position>0.1,"actual video decode timeline "+key)
  await capture("chapter-"+key)
  if natural:
   for i in range(350):
    if not is_instance_valid(m.boss_reveal):break
    await create_timer(.03).timeout
  else:m.boss_reveal.get_node("SkipChapterFilm").pressed.emit()
  await process_frame
  ck(not is_instance_valid(m.boss_reveal),"natural or skipped completion "+key)
  ck(m.state.g==before,"film cannot alter native state "+key)
 else:
  await create_timer(.9).timeout
  ck(not is_instance_valid(m.boss_reveal),"headless motion fallback "+key)
func press(m,caption):
 var b=m.layer.find_children("*","Button",true,false).filter(func(x):return x.text==caption and not x.disabled)
 ck(b.size()==1,"actual control "+caption)
 if b.size()==1:b[0].pressed.emit();await process_frame
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var s=await load_record(m,"chapter-before-rhea")
 m.handle(s.interact("rival"));await process_frame;await pages(m)
 ck(s.g.battle!=null and s.g.battle.kind=="rival","actual Rhea battle committed")
 await finish(m,"rhea")
 ck(is_instance_valid(m.battle_layer) and s.g.battle!=null,"Rhea presentation enters real battle")
 var resumed=State.new();ck(resumed.load_case(State.SAVE_PATH) and resumed.g.battle.kind=="rival","actual Rhea battle save")
 m.state=resumed;m.start_case();await process_frame;ck(not is_instance_valid(m.boss_reveal),"resume bypasses Rhea film")
 s=await load_record(m,"chapter-before-thirteen")
 var door=s.map_data().doors.filter(func(q):return q.to=="thirteen")[0]
 var route=s.route(Vector2i(door.x,door.y));ck(not route.is_empty(),"actual unopened corridor route")
 for i in range(route.steps.size()):
  if i==route.steps.size()-1:m.do_step(route.steps[i])
  else:await m.do_step(route.steps[i])
 await finish(m,"thirteen",true)
 ck(s.g.map=="thirteen" and m.shown_map=="thirteen" and not m.modal,"actual Room XIII entered")
 resumed=State.new();ck(resumed.load_case(State.SAVE_PATH) and resumed.g.map=="thirteen","room entry is saved before film")
 m.state=resumed;m.start_case();await process_frame;ck(not is_instance_valid(m.boss_reveal),"restore does not replay Room XIII")
 s=await load_record(m,"return-before-rupture")
 m.handle(s.interact("return-radio"));await process_frame;await pages(m)
 await finish(m,"astral")
 await create_timer(.7).timeout
 ck(s.g.map=="astral_approach" and m.shown_map=="astral_approach" and s.g.returnSpine.ruptured,"actual Astral displacement remains")
 await capture("chapter-astral-arrival")
 s=await load_record(m,"chapter-before-dark")
 m.handle(s.interact("return-switch"));await process_frame;await press(m,"VERIFY RETURN TETHER");await pages(m)
 ck(s.g.returnSpine.artifact=="ready","verified tether")
 m.handle(s.interact("return-switch"));await process_frame;await press(m,"ENTER DARK PLACE")
 await finish(m,"dark",true);await create_timer(.7).timeout
 ck(s.g.map=="dark_street" and m.shown_map=="dark_street","physical Dark Place chapter opens")
 await capture("chapter-dark-arrival")
 resumed=State.new();ck(resumed.load_case(State.SAVE_PATH) and resumed.g.map=="dark_street","chapter entry saved before movie")
 m.state=resumed;m.start_case();await process_frame;ck(not is_instance_valid(m.boss_reveal),"restore does not replay Dark film")
 s=await load_record(m,"return-before-rupture");m.reduced_scene_motion=true
 m.handle(s.interact("return-radio"));await pages(m);await process_frame
 ck(s.g.map=="astral_approach" and not is_instance_valid(m.boss_reveal),"reduced motion preserves actual transition without film")
 print("KINESIS CHAPTER FILM ",checks," checks; ",fails," failures");quit(1 if fails else 0)
