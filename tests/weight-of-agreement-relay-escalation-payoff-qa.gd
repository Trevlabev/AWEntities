extends SceneTree
var total=0
var fail=0
func _initialize():call_deferred("run")
func ck(v:bool,msg:String):
 total+=1
 if v:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id==id:
   var route=s.route(Vector2i(int(p.x),int(p.y)))
   if route.is_empty():return false
   for d in route.steps:
    if not s.step(d.x,d.y):return false
   return s.nearby(id)
 return false
func compare(s,path:String):
 var offer=s.relay_warning_comparison_offer()
 if offer.is_empty():
  for n in [Vector2i(1,0),Vector2i(0,1),Vector2i(-1,0)]:
   if s.step(n.x,n.y) and not s.relay_warning_comparison_offer().is_empty():break
 ck(not s.relay_warning_comparison_offer().is_empty(),"actual field proximity comparison")
 var prior=s.g.duplicate(true)
 ck(not s.file_relay_warning_comparison(["source"],path).get("ok",false) and s.g==prior,"one reading cannot file; prior state untouched")
 var result=s.file_relay_warning_comparison(["source","local"],path)
 ck(result.get("ok",false),"two actual records file once")
 var pages=result.get("pages",[]);var lines=pages.map(func(p):return str(p.text));var all="\n".join(lines)
 ck(pages.size()==10,"one authored confrontation, ten actual dialogue pages")
 ck(all.contains("independent observers") and all.contains("oversight request") and all.contains("No new access today"),"Rao makes a concrete independent access demand; Mercer refuses")
 ck(all.contains("cells") and all.contains("future-dated") and all.contains("custodians"),"concrete crisis stakes and future record, no next chapter invented")
 ck(pages.any(func(p):return p.role=="vale" and p.get("expression","")=="excited" and p.get("leitmotif_cue","")=="rv_hypothesis"),"Vale's actual excited expression and preferred leitmotif")
 ck(pages.any(func(p):return p.role=="rao" and p.get("illustration","")=="meridian-rao" and p.get("music_cue","")=="vestigia_meridian"),"canonical Rao portrait and cue used")
 ck(s.g.deadAirChapter==prior.deadAirChapter and s.g.returnSpine==prior.returnSpine and s.g.party==prior.party and s.g.credits==prior.credits,"comparison does not grant access, rewards, or change testimony")
 ck(s.g.observations.has("relay-independent-warning") and not s.file_relay_warning_comparison(["source","local"],path).get("ok",false),"cannot replay the record or confrontation")
 var restored=load("res://scripts/State.gd").new();ck(restored.load_case(path) and restored.g.observations.has("relay-independent-warning"),"actual preserved warning file reloads")
func run():
 var S=load("res://scripts/State.gd")
 var s=S.new();ck(s.load_case("user://188-warning-return-before.json"),"earned preserve-route return, no fabricated case")
 compare(s,"user://193-warning-preserve.json")
 var t=S.new();ck(t.load_case("user://expanded-locus-AWE-001.json"),"earned quiet-branch preboss state")
 ck(t.g.observations.has("meridian-switchback-trial"),"actual trial was witnessed through full campaign")
 ck(go(t,"chapter2-relay-rest") and t.chapter2_action("chapter2-relay-rest","relay_rest","user://193-warning-quiet.json").ok,"native recovery")
 ck(go(t,"chapter2-relay-morrowcall") and t.chapter2_action("chapter2-relay-morrowcall","relay_battle","user://193-warning-quiet.json").ok,"native Morrowcall admission")
 var result={}
 for turn in range(75):
  if t.g.battle==null:break
  var b=t.g.battle;var active=int(t.g.active);var actor=t.g.party[active];var pred=str(t.enemy_intent().get("prediction",""));var kind="move";var arg=""
  if actor.hp<maxi(14,roundi(actor.maxHp*.42)) and t.supply_details("salve",active).usable and pred!="item":kind="item";arg="salve"
  elif actor.hp<12 and not t.anchored(b,actor,false):
   for i in range(t.g.party.size()):
    if i!=active and t.g.party[i].hp>20 and pred!="switch":kind="switch";arg=str(i);break
  if arg.is_empty():
   var best=-1
   for token in t.morrowcall_legal(b):
    if not token.begins_with("move:") or token==pred:continue
    var m=token.trim_prefix("move:");var d=t.move_details(m)
    if not d.allowed or int(d.power)<=0:continue
    var score=int(d.damage)+(2 if str(d.get("effect",""))=="suppress" else 0)
    if score>best:arg=m;best=score
   if arg.is_empty():arg="Guard"
  result=t.action(kind,arg,0)
  if not result.get("ok",false):break
 ck(result.get("won",false) and t.g.deadAirChapter.relay.phase=="resolved","real boss victory for alternative route")
 if not result.get("won",false):quit(1);return
 ck(go(t,"chapter2-relay-route") and t.chapter2_action("chapter2-relay-route","relay_quiet","user://193-warning-quiet.json").ok,"quiet route chosen via actual native action")
 ck(go(t,"chapter2-relay-return"),"actual warning delivery site reachable")
 var finish=t.chapter2_action("chapter2-relay-return","relay_finish","user://193-warning-quiet.json")
 ck(finish.get("ok",false) and t.g.deadAirChapter.relay.delivered,"quiet route delivered")
 var words="\n".join(finish.get("pages",[]).map(func(p):return str(p.text)))
 ck(t.g.ordinaryHours.phase=="idle" and not words.contains("Maren") and words.contains("Alder Basin"),"legacy case never refers to an unplayed employee investigation")
 ck(words.contains("cabin is unsafe") and words.contains("lower crossing"),"village safety payoff acknowledges actual lost shelter")
 var ret=t.chapter2_action("chapter2-relay-return","relay_return","user://193-warning-quiet.json")
 ck(ret.get("ok",false) and t.g.map=="operations","native return to Directorate")
 if not str(ret.get("manifestation","")).is_empty():
  var pages=S.Interference.pages(t,S.Interference.by_id(str(ret.manifestation)))
  var dialogue="\n".join(pages.map(func(p):return str(p.text)))
  ck(dialogue.contains("pilot at Switchback was my authorization") and dialogue.contains("village without its shelter") and dialogue.contains("cells are occupied"),"actual final reveal reacts to witnessed Meridian escalation")
  ck(t.interference_acknowledge(str(ret.manifestation),"user://193-warning-quiet.json"),"actual manifested interruption acknowledged")
 compare(t,"user://193-warning-quiet.json")
 print("RELAY CONFRONTATION ",total," checks / ",fail," failures")
 quit(1 if fail else 0)
