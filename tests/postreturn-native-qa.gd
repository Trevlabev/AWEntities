extends SceneTree
var checks=0
var fails=0
func ck(ok:bool,s:String):
 checks+=1
 if ok:print("PASS ",s)
 else:fails+=1;printerr("FAIL ",s)
func _initialize():call_deferred("run")
func pause(sec=.15):await create_timer(sec).timeout
func run():
 var args=OS.get_cmdline_user_args()
 ck(ProjectSettings.get_setting("application/config/version")=="0.203.0-alpha","load exact candidate pack")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await pause()
 var s=m.state
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  ck(s.load_case("user://episode-zero-qualified-"+starter+".json"),"earned genuine return "+starter)
  m.reduced_scene_motion=true;m.start_case();await pause()
  ck(s.next_chapter_available("ordinary") and not s.g.interference.committed.has("INT-10"),"native postcredits gate intact")
  var before=s.g.duplicate(true)
  var cast=m.return_quiet_cast()
  ck(cast.any(func(r):return r.role=="june") and cast.any(func(r):return r.role=="rhea"),"actual admitted June and Rhea, not new actors")
  var orig_positions=cast.map(func(r):return r.actor.position)
  m.begin_postcredits();await pause()
  ck(m.post_return_quiet_seen and m.post_return_quiet_cast.size()>=2,"quiet dialogue entered on ordinary Continue")
  ck(s.g.interference==before.interference and s.g.returnSpine==before.returnSpine,"no premature incident or altered genuine rescue")
  ck(m.page_queue.size()>=1 and m.page_queue[0].speaker=="RHEA","Rhea responds to her sister before the emergency")
  ck(cast.map(func(r):return r.actor.position)==orig_positions,"no NPC teleport/shared native location")
  for i in range(5):
   if s.g.interference.committed.has("INT-10"):break
   m.advance_page();await pause()
  ck(s.g.interference.committed.has("INT-10") and s.g.interference.pending.has("INT-10"),"actual one incident commits only after quiet scene")
  var e=load("res://scripts/Interference.gd").by_id("INT-10")
  var pages=load("res://scripts/Interference.gd").pages(s,e)
  ck(pages.size()>7 and str(pages[0].speaker).begins_with("JUNE"),"actual crisis opens on June, then other witnesses")
  var first_reveal=-1;var command=-1
  for i in range(pages.size()):
   if pages[i].get("crisis_sequence","")=="primordial_hint":first_reveal=i
   if str(pages[i].get("text","")).begins_with("Everybody clear of the terminals."):command=i
  ck(command>=0 and first_reveal>command,"Mercer protects the actual people before the existing primordial reveal")
  ck(pages.filter(func(p):return p.get("crisis_sequence","")=="primordial_hint").size()==1,"original reveal preserved exactly once")
  ck(m.post_return_quiet_cast.is_empty(),"quiet actors restored for the existing crisis")
  ck(s.save_case("user://exemplar-pending-"+starter+".json"),"native pending replay saved")
  m.close_panel();ck(s.load_case("user://exemplar-pending-"+starter+".json"),"reload real pending event")
  m.start_case();await pause();m.begin_postcredits();await pause()
  ck(not m.post_return_quiet_seen and s.g.interference.pending.has("INT-10"),"pending witness replays native incident, not homecoming")
  # Abandon prelude on a separate earned case; no commit.
  m.close_panel();ck(s.load_case("user://episode-zero-qualified-"+starter+".json"),"reload authentic pre-event state")
  m.start_case();await pause();m.begin_postcredits();await pause()
  m.close_panel();await pause()
  ck(not s.g.interference.committed.has("INT-10") and m.post_return_quiet_cast.is_empty(),"closing quiet dialogue preserves pre-event save")
 print("POSTRETURN NATIVE ",checks-fails,"/",checks);quit(int(fails>0))
