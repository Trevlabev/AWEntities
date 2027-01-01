extends SceneTree
const State=preload("res://scripts/State.gd")
var passed=0
var failed=0
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;printerr("FAIL ",label)
func _initialize():
 var s=State.new()
 check(s.load_case("user://expanded-AWE-004.json"),"earned battle fixture loads")
 if s.g.battle==null:quit(1);return
 var original=s.portable_record()
 var forecast=s.enemy_intent()
 check(forecast.caption.contains("FAMILIAR"),"native phase one forecast")
 var r=s.action("retreat","",0)
 check(r.ok and s.g.battle==null and s.g.deadAirChapter.relay.phase=="verified","retreat preserves case progress")
 check(s.chapter2_action("chapter2-relay-morrowcall","relay_battle","user://morrowcall-retry.json").ok,"retry begins without duplicate reward")
 var phase_history=[1];var contradiction=false;var fulfilled=false;var echo=false;var step=0
 while s.g.battle!=null and step<65:
  step+=1
  var b=s.g.battle;var active=int(s.g.active);var p=s.g.party[active];var plan=s.enemy_intent()
  var pred=str(plan.get("prediction",""));var kind="move";var arg=""
  # The ordinary earned party, no changes to HP, levels, PP, inventory or battle state.
  if p.hp<maxi(14,roundi(p.maxHp*.42)) and s.supply_details("salve",active).usable and pred!="item":
   kind="item";arg="salve"
  elif p.hp<12 and not s.anchored(b,p,false):
   for i in range(s.g.party.size()):
    if i!=active and s.g.party[i].hp>20 and pred!="switch":kind="switch";arg=str(i);break
  if arg.is_empty():
   var choices=s.morrowcall_legal(b)
   var best=-1
   for token in choices:
    if not token.begins_with("move:") or token==pred:continue
    var move=token.trim_prefix("move:");var d=s.move_details(move)
    if not d.allowed or d.power<=0:continue
    var score=int(d.damage)
    if str(d.get("effect",""))=="suppress":score+=2
    if score>best:arg=move;best=score
   if arg.is_empty():arg="Guard"
  r=s.action(kind,arg,0)
  if not r.get("ok",false):printerr("ACTION INVALID ",kind," ",arg," ",s.last_message);break
  if b.phase==3 and pred!="" and kind=="move":
   if pred=="move:"+arg:fulfilled=true
   else:contradiction=true
  echo=echo or int(r.get("player_deferred_damage",0))>0 or str(r.get("tactical_feedback","")).contains("VOX ECHO")
  print("TURN ",step," ",kind," ",arg," predicted=",pred," result=",s.last_message," phase=",b.phase," HP=",b.enemy.hp," partner=",p.hp)
  if s.g.battle!=null and not phase_history.has(b.phase):
   phase_history.append(b.phase)
   check(s.save_case("user://morrowcall-phase-"+str(b.phase)+".json"),"phase checkpoint saved")
   var reload=State.new();check(reload.load_case("user://morrowcall-phase-"+str(b.phase)+".json"),"phase checkpoint reloaded")
   check(reload.g.battle.phase==b.phase,"phase restored exactly")
 check(phase_history==[1,2,3],"three phases reached")
 check(echo,"native delayed echo observed")
 check(contradiction,"prediction contradicted")
 check(s.g.battle==null and s.g.deadAirChapter.relay.phase=="resolved","earned normal build party defeats Morrowcall")
 if s.g.deadAirChapter.relay.phase=="resolved":
  var points=s.field_points().filter(func(q):return q.id=="chapter2-relay-route")
  var route=s.route(Vector2i(points[0].x,points[0].y))
  for d in route.steps:check(s.step(d.x,d.y),"walk to warning circuit")
  check(s.nearby("chapter2-relay-route"),"reach actual warning circuit")
  check(s.save_case("user://187-warning-before.json"),"earned physical warning fixture")
  check(s.chapter2_action("chapter2-relay-route","relay_preserve","user://morrowcall-qa-ended.json").ok,"choose meaningful route")
  points=s.field_points().filter(func(q):return q.id=="chapter2-relay-return");s.g.x=points[0].x;s.g.y=points[0].y
  check(s.chapter2_action("chapter2-relay-return","relay_finish","user://morrowcall-qa-ended.json").ok,"deliver warning")
  check(s.g.deadAirChapter.relay.delivered and s.g.deadAirChapter.relay.phase=="closed","chapter actually filed")
  check(not s.chapter2_action("chapter2-relay-return","relay_finish","user://morrowcall-qa-ended.json").ok,"no duplicate filing")
  check(s.data.entities.size()==151 and not s.g.research.has("unique-morrowcall"),"no hidden specimen registration")
 print("MORROWCALL NATIVE ",passed," passed / ",failed," failed")
 quit(int(failed>0))
