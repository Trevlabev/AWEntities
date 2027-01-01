extends SceneTree
var fails=0
var checks=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func offer(s,id:String,p:String)->Dictionary:
 for row in s.personhood_topics(p):
  if row.id==id:return row
 return {}
func near(s,location:String,p:String)->bool:
 # Only this test harness repositions the loaded fixture; no gameplay flag is fabricated.
 # All admission conditions and conversation history come from native earned saves.
 s.g.map=location
 for point in s.field_points():
  if point.id==p:s.g.x=point.x;s.g.y=point.y;return s.coherence_at(p)
 return false
func load_snapshot(s,name:String)->bool:
 return s.load_case("user://"+name+".json")
func run():
 var S=load("res://scripts/State.gd");var s=S.new()
 ck(load_snapshot(s,"episode-zero-qualified-AWE-004"),"earned prologue")
 ck(near(s,"operations","return-june"),"June physically available")
 ck(offer(s,"later_june_maren","return-june").is_empty(),"Ordinary Hours callback not exposed before completion")
 ck(near(s,"operations","rhea-closing"),"Rhea physically available")
 ck(offer(s,"later_rhea_alder_relocated","rhea-closing").is_empty(),"Alder callback not exposed before completion")
 ck(near(s,"lab","training"),"Vale physically available")
 ck(offer(s,"later_vale_warning","training").is_empty(),"future warning callback not exposed early")
 ck(load_snapshot(s,"161-earned-locus"),"earned completed Ordinary Hours and Alder")
 ck(near(s,"operations","return-june"),"June reachable after Ordinary Hours")
 var june=offer(s,"later_june_maren","return-june")
 ck(not june.is_empty(),"new June callback about Maren admitted")
 if not june.is_empty():
  ck(june.pages.size()>=2 and june.pages[0].role=="june","character-specific authored scene")
  var prior=s.g.duplicate(true)
  ck(s.personhood_complete("return-june",june.id,june.token,"user://callback-176-qa.json"),"once scene completion saves")
  var after=s.g.duplicate(true);after.personhood=prior.personhood
  ck(after==prior,"only existing conversation record changes")
  ck(offer(s,june.id,"return-june").is_empty(),"completed topic no longer cluttered")
  ck(s.load_case("user://callback-176-qa.json") and offer(s,june.id,"return-june").is_empty(),"once completion survives reload")
 ck(near(s,"operations","rhea-closing"),"Rhea reachable after Alder")
 ck(not offer(s,"later_rhea_alder_relocated","rhea-closing").is_empty(),"Rhea reflects noncombat relocation")
 ck(offer(s,"later_rhea_alder_fight","rhea-closing").is_empty(),"battle-only callback excluded on relocation")
 ck(load_snapshot(s,"alder-qa"),"earned Alder battle stabilization")
 ck(near(s,"operations","rhea-closing"),"Rhea available after battle")
 ck(not offer(s,"later_rhea_alder_fight","rhea-closing").is_empty(),"battle branch admitted after actual stabilization")
 ck(offer(s,"later_rhea_alder_relocated","rhea-closing").is_empty(),"noncombat callback excluded on battle")
 ck(load_snapshot(s,"warning-ready-preserve"),"earned warning before optional independent comparison")
 ck(near(s,"lab","training"),"Vale reachable before comparison")
 ck(offer(s,"later_vale_warning","training").is_empty(),"Vale comparison scene requires actual evidence")
 for route in ["preserve","quiet"]:
  ck(load_snapshot(s,"173-warning-"+route),"earned warning "+route)
  ck(near(s,"operations","deploy"),"Mercer available "+route)
  ck(not offer(s,"later_mercer_relay_"+route,"deploy").is_empty(),"Mercer remembers actual "+route)
  ck(offer(s,"later_mercer_relay_"+("quiet" if route=="preserve" else "preserve"),"deploy").is_empty(),"other warning outcome excluded")
  ck(near(s,"lab","training"),"Vale available")
  var v=offer(s,"later_vale_warning","training")
  ck(not v.is_empty(),"Vale acknowledges independently compared warning")
  ck(s.personhood_topics("training")[0].id=="later_vale_warning","fresh callback prioritized before historical conversations")
  if not v.is_empty():ck(v.pages[0].expression=="excited" and v.pages[0].leitmotif_cue=="rv_hypothesis","Vale excited portrait and existing primary leitmotif")
  ck(near(s,"operations","return-june"),"June available after warning")
  ck(not offer(s,"later_june_warning","return-june").is_empty(),"June acknowledges recorded conditional warning")
  ck(near(s,"operations","rhea-closing"),"Rhea available after warning")
  ck(not offer(s,"later_rhea_relay","rhea-closing").is_empty(),"Rhea reflects resident warning commitment")
 print("CONTEXTUAL CALLBACKS ",checks-fails,"/",checks)
 quit(int(fails>0))
