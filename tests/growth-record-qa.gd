extends SceneTree
const S=preload("res://scripts/State.gd")
const P=preload("res://scripts/EntityProgression.gd")
var count=0
var failures=0
func ck(ok:bool,msg:String):
 count+=1
 if ok:print("PASS ",msg)
 else:failures+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func run():
 var s=S.new();s.choose("AWE-001")
 # Directly encountered advanced forms retain the basic identity of the family,
 # even below the earned evolution threshold, without inventing a later move.
 var advanced=s.owned_unit("AWE-024",4)
 ck(advanced.moves.has("Hinge Lock"),"direct advanced specimen knows ancestral technique")
 ck(not advanced.moves.has("Doorway Slip"),"advanced milestone remains level gated")
 var p=s.g.party[0];p.xp=13
 var cap=s.owned_unit("AWE-004",P.MAX_LEVEL);cap.xp=P.XP_STEP-1
 var max_award=P.award(s.data,cap,8)
 ck(max_award.get("xp_applied",-1)==0 and max_award.get("xp_before",-1)==13 and max_award.get("xp_after",-1)==13,"cap cannot falsely imply progression")
 for id in ["AWE-004","AWE-007","AWE-010"]:s.g.party.append(s.owned_unit(id))
 s.g.party[3].hp=0;s.g.reserve.append(s.owned_unit("AWE-061"))
 var finisher=p.specimen_id
 s.begin_battle("AWE-061","wild","QA",false)
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.state=s;m.start_case();m.reduced_scene_motion=true
 # The native successful bind action spends an anchor, records the specimen
 # and awards XP exactly once. No fabricated result fields.
 var result=s.action("bind","Standard",0.0)
 ck(result.get("bound",false),"actual binding resolved")
 var records:Array=result.get("growth_records",[])
 ck(records.size()==3,"finisher and two conscious shared recipients only")
 if records.size()==3:
  var a:Dictionary=records[0]
  ck(a.specimen_id==finisher and a.species=="AWE-001" and a.role=="finisher","lead identified by stable specimen id")
  ck(a.level_before==5 and a.level_after==6 and a.xp_before==13 and a.xp_after==4 and a.xp==5 and a.xp_applied==5,"exact rollover XP from committed state")
  ck(a.learned.has("Shared Signal"),"actual level unlock recorded")
  ck(records[1].xp==2 and records[2].xp==2 and records[1].role=="shared","bench receives actual half XP with correct role")
  ck(not records.any(func(r):return r.specimen_id==s.g.party[3].specimen_id or r.specimen_id==s.g.party[4].specimen_id or r.specimen_id==s.g.reserve[0].specimen_id),"fainted acquired and reserve specimens excluded")
  ck(s.g.party[0].xp==a.xp_after and s.g.party[0].level==a.level_after,"event mirrors authoritative committed data")
 var saved=s.portable_record()
 ck(s.action("bind","Standard",0.0).ok==false and s.portable_record()==saved,"second resolution cannot pay or mutate")
 m.finish_battle(result,"AWE-061","bind")
 await process_frame
 var receipt=m.layer.get_node_or_null("GrowthReceiptButton")
 ck(is_instance_valid(receipt),"native containment report offers full earned growth view")
 if is_instance_valid(receipt):
  receipt.pressed.emit();await process_frame
  ck(m.layer.name=="BattleGrowthReport","actual result opens structured report")
  var bar=m.layer.get_node_or_null("RewardXpFill")
  ck(bar!=null and is_equal_approx(float(bar.get_meta("final_fraction",0)),4.0/14.0),"bar exactly represents new level progress")
  var note=m.layer.get_node_or_null("RewardNoteToggle")
  if note!=null:
   note.pressed.emit();await process_frame
   var body=m.layer.find_children("RewardFieldNote","Label",true,false)
   ck(body.size()==1 and body[0].text.contains("Shared Signal"),"full note gives actual unlocked technique text")
   m.layer.get_node("RewardNoteToggle").pressed.emit();await process_frame
  var next=m.layer.get_node_or_null("RewardPageNext")
  ck(is_instance_valid(next) and not next.disabled,"controller reachable next teammate")
  var recipient=m.layer.get_node_or_null("RewardRecipient")
  ck(recipient!=null and recipient.text.contains("Whisplet"),"committed finisher presented")
  if is_instance_valid(next):
   next.pressed.emit();await process_frame
   recipient=m.layer.get_node_or_null("RewardRecipient")
   ck(recipient!=null and recipient.text.contains("Motif"),"real teammate page reached")
  ck(s.portable_record()==saved,"result navigation read-only")
 if m.has_method("show_battle_growth"):
  var called=[0]
  m.show_battle_growth("DEBRIEF","The evidence holds.",result,[["CONTINUE",func():called[0]+=1;m.close_panel()]])
  await process_frame
  var ev=InputEventKey.new();ev.pressed=true;ev.physical_keycode=KEY_ESCAPE
  m._unhandled_input(ev)
  ck(called[0]==1 and not m.modal,"cancel routes through required narrative continuation")
 else:ck(false,"structured report is present")
 var library=S.new();library.choose("AWE-001");library.g.party=[library.owned_unit("AWE-062",17)]
 m.state=library;m.show_technique_library(0,false);await process_frame
 var labels=m.layer.find_children("*","Label",true,false)
 ck(labels.any(func(n):return n.text.contains("Disorients target") and n.text.contains("SIGNATURE")),"actual technique library reflects new ordinary effect and identity")
 library.begin_battle("AWE-007","wild","Standard Environment",false,18)
 m.start_case();await process_frame;m.render_battle_controls("techniques");await process_frame
 var cmds=m.battle_controls.find_children("*","Button",true,false).filter(func(n):return n.get_meta("move_id","")=="Wrong Number")
 ck(cmds.size()==1 and cmds[0].tooltip_text.is_empty() and cmds[0].accessibility_description.contains("hit chance"),"enabled command avoids duplicating the dedicated inspector; accessibility remains")
 print("GROWTH RECORD ",count-failures,"/",count)
 m.queue_free();await process_frame;quit(int(failures>0))
