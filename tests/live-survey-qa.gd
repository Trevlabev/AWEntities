extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,t:String):
 checks+=1
 if ok:print("PASS ",t)
 else:fails+=1;printerr("FAIL ",t)
func _initialize():call_deferred("run")
func site(s,map_id,point)->bool:
 s.visit(map_id)
 for p in s.field_points():
  if p.id!=point:continue
  for d in [Vector2i(0,1),Vector2i(1,0),Vector2i(0,-1),Vector2i(-1,0)]:
   var pos=Vector2i(p.x,p.y)+d
   if s.valid_cell(pos,s.map_data()) and s.point_at(pos).is_empty() and s.door_at(pos).is_empty():
    s.g.x=pos.x;s.g.y=pos.y;s.g.dir="up" if d.y==1 else "down" if d.y==-1 else "left" if d.x==1 else "right";return s.nearby(point)
 return false
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func btn(layer:Node,t:String)->Button:
 for b in layer.find_children("*","Button",true,false):
  if t in b.text:return b
 return null
func mouse(n:Control,p:Vector2,pressed:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=pressed;e.position=n.get_global_transform_with_canvas()*p;root.push_input(e,true);await process_frame
func move(n:Control,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=n.get_global_transform_with_canvas()*p;e.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(e,true);await process_frame
func drag(n:Control,a:Vector2,b:Vector2):
 await mouse(n,a,true);await move(n,b);await mouse(n,b,false)
func action(n:Control,a:String):
 var e=InputEventAction.new();e.action=a;e.pressed=true;n._gui_input(e);await process_frame
func solve(n:Control,s,prior:Dictionary,mode:String):
 while is_instance_valid(n) and not n.finished:
  var step=n.steps[n.progress];var part=str(step.part);var a=n.part_point(part)
  if str(step.kind)=="trace":
   await mouse(n,a,true)
   while not n.finished and n.progress<n.steps.size() and str(n.steps[n.progress].kind)=="trace":await move(n,n.part_point(str(n.steps[n.progress].part)))
   if is_instance_valid(n):await mouse(n,a,false)
  elif str(step.kind)=="drag":
   await drag(n,a,n.target_point(part))
  elif mode=="echo" and n.progress==0:
   var e=InputEventScreenTouch.new();e.index=0;e.position=a;e.pressed=true;n._gui_input(e);await process_frame
   e=InputEventScreenTouch.new();e.index=0;e.position=a;e.pressed=false;n._gui_input(e);await process_frame
  else:
   await drag(n,a,a)
   if str(step.kind)=="hold":
    ck(n.waiting and s.g==prior,"no native commit while partner listens")
    await create_timer(float(step.get("duration",1.8))+.25).timeout
  if not n.finished:ck(s.g==prior,"physical study stays temporary until complete")
func run():
 var overlay=OS.get_environment("AWE_SURVEY_OVERLAY")
 if not overlay.is_empty():ck(ProjectSettings.load_resource_pack(overlay,true),"load private source overlay")
 var s=S.new();ck(s.load_case("user://right-of-return-full.json"),"earned connected campaign fixture")
 s.set_ecology_enabled(false)
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.state=s;m.reduced_scene_motion=true;m.start_case();await process_frame
 for def in s.coherence.sites:
  if def.id=="coh-survey-07":
   s.recover();ck(site(s,"archive","annexScanner"),"actual annex entrance")
   s.interact("annexScanner");ck(s.flag("annexAccess"),"native annex admission")
   var door=s.map_data().doors.filter(func(d):return d.to=="annex")[0]
   ck(go(s,Vector2i(door.x,door.y)) and s.g.map=="annex","walk into actual annex")
   ck(site(s,"annex","annexInscription"),"actual inscription")
   s.interact("annexInscription")
   for p in s.data.annexPlates:ck(go(s,Vector2i(p.x,p.y)),"native seal walk "+p.label)
   ck(s.flag("annexSolved"),"annex solved before study")
  ck(site(s,def.map,def.point),"actual survey site "+def.id)
  if not s.coherence_site_observed(s.g,def.point):s.interact(def.point)
  var eligible=S.CoherenceLedger.Capability.eligible(def,s.g.party,s.data.entities)
  var added=false
  if eligible.is_empty():
   # Test-only controlled specimen using native owned-unit identity; no released shortcut.
   var available=s.data.entities.keys().filter(func(k):return s.data.entities[k].affinities.any(func(a):return def.affinities.has(a)) and k in ["AWE-028","AWE-037","AWE-001","AWE-004","AWE-007","AWE-010","AWE-013","AWE-022","AWE-031"])
   if available.is_empty():available=s.data.entities.keys().filter(func(k):return s.data.entities[k].affinities.any(func(a):return def.affinities.has(a)))
   var u=s.owned_unit(available[0]);s.g.party.append(u);s.learn(u.id,1,true);added=true
   eligible=S.CoherenceLedger.Capability.eligible(def,s.g.party,s.data.entities)
  ck(not eligible.is_empty(),"conscious qualifying partner "+def.id)
  var chosen=eligible[0]
  m.close_panel();m.load_map();m.refresh_hud();await process_frame
  var offers=s.coherence_offers(def.point).filter(func(r):return r.id==def.id)
  ck(offers.size()==1,"native survey admission "+def.id)
  if offers.is_empty():quit(1);return
  ck(s.save_case("user://189-survey-"+def.id+"-before.json"),"earned site fixture "+def.id)
  var prior=s.g.duplicate(true)
  m.open_coherence_offer(def.point,offers[0]);await process_frame
  var b=btn(m.layer,str(chosen.name));ck(b!=null,"party selection retains actual eligible entity")
  if b==null:quit(1);return
  b.pressed.emit();await process_frame
  ck(m.layer.name=="LivePartnerSurvey" and s.g==prior,"partner selection does not file; opens physical apparatus")
  if m.layer.name!="LivePartnerSurvey":quit(1);return
  var n=m.layer.get_node_or_null("LiveSurveyStimulus")
  ck(n!=null and n.ready_model and n.has_focus(),"actual 3D and accessible focus "+def.capability)
  if n==null or not n.ready_model:quit(1);return
  ck(m.layer.get_node_or_null("SurveyPartnerPortrait")!=null,"actual partner visual present")
  var cue=m.layer.get_node("SurveyPhysicalCue");ck(cue.get_visible_line_count()==cue.get_line_count(),"physical instructions fit actual UI")
  for k in n.controls:ck(Rect2(Vector2.ZERO,n.size).has_point(n.part_point(k)),"reachable "+k)
  if def.id=="coh-survey-01":
   var a=n.part_point(n.steps[0].part)
   await drag(n,a,a)
   ck(n.progress==0 and s.g==prior,"incomplete physical movement cannot file")
   await action(n,"ui_cancel");await process_frame
   ck(s.g==prior and m.layer.name=="PartnerSurvey","exit returns without finding")
   btn(m.layer,str(chosen.name)).pressed.emit();await process_frame;n=m.layer.get_node("LiveSurveyStimulus")
  if def.id=="coh-survey-01":
   # Controller can operate a real moving carriage from default focus.
   await action(n,"ui_accept")
   await action(n,"ui_right");await action(n,"ui_right");await action(n,"ui_right");await action(n,"ui_right")
   await action(n,"ui_accept")
   ck(n.progress==1 and s.g==prior,"controller physically moves observation carriage without filing")
   await action(n,"ui_accept");await action(n,"ui_accept")
  elif def.id=="coh-survey-02":
   # Test that abandoning the actual site during the temporary physical
   # operation cannot create a finding or reward.
   s.visit("reception");var remote=s.g.duplicate(true)
   await solve(n,s,remote,str(def.capability))
   ck(not s.g.coherence.findings.has(def.id) and s.g==remote and "NOT FILED" in m.layer.get_node("SurveyPhysicalNotice").text,"native remote filing rejected; no mutation")
   s.g=prior.duplicate(true);m.close_panel();m.load_map();m.refresh_hud();await process_frame
   m.open_coherence_offer(def.point,offers[0]);await process_frame;btn(m.layer,str(chosen.name)).pressed.emit();await process_frame
   n=m.layer.get_node("LiveSurveyStimulus")
   await solve(n,s,prior,str(def.capability))
  else:await solve(n,s,prior,str(def.capability))
  ck(n.finished and s.g.coherence.findings.has(def.id),"actual physical completion files native survey "+def.id)
  var expected=prior.duplicate(true);expected.erase("coherence");var actual=s.g.duplicate(true);actual.erase("coherence")
  ck(expected==actual,"no change to topology, party, progression or other state")
  ck(m.layer.name=="LivePartnerSurvey" and m.layer.get_node("LiveSurveyStimulus")==n,"final actual instrument remains visible")
  ck(not s.coherence_file_survey(def.id,def.point,chosen.index),"repeat survey rejected")
  m.close_panel()
  if added:s.g.reserve.append(s.g.party.pop_back())
 ck(s.save_case("user://189-survey-complete.json"),"save all eight survey receipts")
 var r=S.new();ck(r.load_case("user://189-survey-complete.json") and s.coherence.sites.all(func(d):return r.g.coherence.findings.has(d.id)),"all eight findings reload")
 print("LIVE SURVEY ",checks-fails,"/",checks);quit(int(fails>0))
