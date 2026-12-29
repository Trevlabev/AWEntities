extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(v:bool,t:String):
 checks+=1
 if v:print("PASS "+t)
 else:failures+=1;push_error("FAIL "+t)
func _initialize():call_deferred("run")
func named_button(node:Node,text:String)->Button:
 for b in node.find_children("*","Button",true,false):
  if b.text==text:return b
 return null
func run():
 var args=OS.get_cmdline_user_args()
 ck(args.size()==1,"deferred pack supplied")
 var fixture=FileAccess.get_file_as_bytes("user://qa-coherence-survey.json")
 ck(fixture.size()>0,"earned disposable test record exists")
 var s=State.new()
 var out=FileAccess.open(s.SAVE_PATH,FileAccess.WRITE)
 out.store_buffer(fixture);out.close()
 var before=FileAccess.get_file_as_bytes(s.SAVE_PATH)
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.media_required=true;m.media_ready=false;m.media_phase="downloading";m.media_total=434898356.0;m.media_downloaded=134217728.0;m.show_title();await process_frame
 ck(m.media_new_button.disabled and m.media_resume_button.disabled,"new and resume visibly disabled until content mounts")
 ck(m.media_status.text=="PREPARING FIELD CONTENT" and m.media_detail.text=="128 / 414 MB","actual loading indicator reflects bytes")
 m.begin_opening();m.resume_title_case();m.start_case();m.review_portable_record(fixture);await process_frame
 print("GUARD running=",m.running," opening=",m.opening_index," title=",m.title_layer.name," parent=",m.media_new_button.get_parent()==m.title_layer)
 ck(not m.running and m.opening_index<0 and is_instance_valid(m.title_layer) and m.media_new_button.get_parent()==m.title_layer,"guard blocks field and new opening through direct entry methods")
 ck(FileAccess.get_file_as_bytes(s.SAVE_PATH)==before,"admission attempts preserve exact active record")
 m.show_title_settings();await process_frame
 ck(m.layer.name=="TitleSettings","settings usable before media")
 m.close_panel();m.show_portable_records();await process_frame
 ck(not named_button(m.layer,"EXPORT RECORD").disabled and named_button(m.layer,"IMPORT RECORD").disabled,"export remains usable; import disabled")
 m.close_panel();m.media_phase="failed";m.media_controls_update();await process_frame
 ck(m.media_retry.visible and m.media_status.text=="DOWNLOAD INTERRUPTED","failure offers retry without hiding title")
 ck(not m.accept_staged_media("/does-not-exist.pck"),"failed mount stays blocked")
 ck(not m.media_ready and FileAccess.get_file_as_bytes(s.SAVE_PATH)==before,"failed mount leaves record intact")
 ck(m.accept_staged_media(args[0]),"native deferred content non-replacing mount")
 await process_frame
 ck(m.available_music.has("phantaxis_battle") and not m.media_new_button.disabled and not m.media_resume_button.disabled,"music and title commands ready")
 ck(m.media_status.text=="FIELD CONTENT READY" and not m.media_retry.visible,"ready indicator")
 m.show_portable_records();await process_frame
 ck(not named_button(m.layer,"IMPORT RECORD").disabled,"import enabled only after mount")
 m.close_panel();m.resume_title_case();await process_frame;await process_frame
 ck(m.running and str(m.state.g.map)=="road" and is_instance_valid(m.world),"ordinary resume opens earned Access Road")
 ck(m.state.g.party.size()==2,"canonical party preserved")
 m.queue_free();await process_frame;await process_frame
 print("ARRIVAL CONTENT ADMISSION ",checks," CHECKS ",failures," FAILURES");quit(0 if failures==0 else 1)
