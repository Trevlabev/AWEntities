extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(v:bool,msg:String):
 checks+=1
 if v:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id==id:
   var r=s.route(Vector2i(p.x,p.y))
   if r.is_empty():return false
   for d in r.steps:
    if not s.step(d.x,d.y):return false
   return s.nearby(id)
 return false
func act(s,id:String,a:String,path:String)->Dictionary:
 if not go(s,id):return {}
 return s.chapter2_action(id,a,path)

func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to==to and s.door_open(d):
   var r=s.route(Vector2i(d.x,d.y))
   if r.is_empty():return false
   for step in r.steps:
    if not s.step(step.x,step.y):return false
   return s.g.map==to
 return false
func encounter(s)->bool:
 var move=Vector2i.ZERO
 for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
  if s.valid_cell(s.position()+d,s.map_data()) and s.point_at(s.position()+d).is_empty() and s.door_at(s.position()+d).is_empty():move=d;break
 if move==Vector2i.ZERO:return false
 for i in range(250):
  if not s.habitat_point().is_empty() or s.g.battle!=null:break
  if not s.step(move.x,move.y):return false
  move=-move
 for i in range(100):
  if s.g.battle!=null:return true
  var q=s.habitat_point()
  if q.is_empty():return false
  if s.nearby(q.id):s.read_field_phenomenon(q.id);s.interact(q.id);return s.g.battle!=null
  var r=s.route(Vector2i(q.x,q.y))
  if r.is_empty() or r.steps.is_empty():return false
  s.step(r.steps[0].x,r.steps[0].y)
 return s.g.battle!=null
func prep_facet(s,path:String)->bool:
 # Astral lead needs different resources against the deliberately level-17
 # Memetic boss. Use ordinary party-building, not stat or XP edits.
 s.set_ecology_enabled(false)
 for id in ["relay_interior","relay06_threshold","relay_assembly"]:
  if not door(s,id):return false
 if not act(s,"chapter2-relay-rest","relay_rest",path).get("ok",false):return false
 s.set_ecology_enabled(true)
 var before=s.g.party.size()
 for i in range(2):
  if not encounter(s):return false
  var anchor="Harmonic" if s.g.anchors.get("Harmonic",0)>0 and s.bind_chance("Harmonic")>0 else "Isolation" if s.g.anchors.get("Isolation",0)>0 and s.bind_chance("Isolation")>0 else "Standard"
  if s.bind_chance(anchor)<=0.0:return false
  var acquired=s.action("bind",anchor,0.0)
  if not acquired.get("bound",false):return false
  if not act(s,"chapter2-relay-rest","relay_rest",path).get("ok",false):return false
 ck(s.g.party.size()==before+2,"Facet earned two appropriate new companions through the new Assembly ecology")
 # The species and levels come from the native habitat tables; field lead is a normal command.
 var strongest=0
 for i in range(s.g.party.size()):
  if int(s.g.party[i].level)>int(s.g.party[strongest].level):strongest=i
 ck(s.set_field_lead(strongest),"player may lead with an earned regional partner")
 s.set_ecology_enabled(false)
 for id in ["relay06_threshold","relay_interior","relay_gorge"]:
  if not door(s,id):return false
 return true

func _initialize():call_deferred("run")
func run():
 for family in ["AWE-001","AWE-004","AWE-007"]:
  var s=S.new();var path="user://finale-"+family+".json"
  ck(s.load_case("user://expanded-locus-"+family+".json"),"earned full chapter route "+family)
  if family=="AWE-007":ck(prep_facet(s,path),"actual training and return route available")
  ck(act(s,"chapter2-relay-rest","relay_rest",path).get("ok",false),"native field recovery "+family)
  ck(act(s,"chapter2-relay-morrowcall","relay_battle",path).get("ok",false),"actual boss entry "+family)
  var phases=[];var contradiction=false;var victory_reward={};var previous_credits=int(s.g.credits)
  for turn in range(75):
   if s.g.battle==null:break
   var b=s.g.battle;var active=int(s.g.active);var p=s.g.party[active]
   if not phases.has(b.phase):phases.append(b.phase)
   var pred=str(s.enemy_intent().get("prediction",""))
   var kind="move";var arg=""
   if p.hp<maxi(14,roundi(p.maxHp*.42)) and s.supply_details("salve",active).usable and pred!="item":
    kind="item";arg="salve"
   elif p.hp<12 and not s.anchored(b,p,false):
    for i in range(s.g.party.size()):
     if i!=active and s.g.party[i].hp>20 and pred!="switch":kind="switch";arg=str(i);break
   if arg.is_empty():
    var best=-1
    for token in s.morrowcall_legal(b):
     if not token.begins_with("move:") or token==pred:continue
     var m=token.trim_prefix("move:");var d=s.move_details(m)
     if not d.allowed or int(d.power)<=0:continue
     var score=int(d.damage)+ (2 if str(d.get("effect",""))=="suppress" else 0)
     if score>best:arg=m;best=score
    if arg.is_empty():arg="Guard"
   var r=s.action(kind,arg,0)
   if not r.get("ok",false):print("INVALID ",family," ",kind," ",arg);break
   if r.get("won",false):victory_reward=r
   if b.phase==3 and pred!="" and kind=="move" and pred!="move:"+arg:contradiction=true
   print("TURN ",family," ",turn," ",kind," ",arg," PHASE ",b.phase," BOSS HP ",b.enemy.hp," PARTNER ",p.hp)
  ck(phases==[1,2,3] and contradiction,"all three actual boss phases with counterplay "+family)
  ck(s.g.battle==null and s.g.deadAirChapter.relay.phase=="resolved","actual earned victory "+family)
  if s.g.deadAirChapter.relay.phase!="resolved":continue
  ck(victory_reward.get("xp",0)==20 and victory_reward.get("credits",0)==25 and int(s.g.credits)==previous_credits+25,"unique three-phase boss earns exact increased reward "+family)
  ck(not s.chapter2_action("chapter2-relay-morrowcall","relay_battle",path).get("ok",false),"resolved boss cannot be farmed "+family)
  var decision="relay_preserve" if family=="AWE-004" else "relay_quiet"
  ck(act(s,"chapter2-relay-route",decision,path).get("ok",false),"canonical choice "+decision)
  ck(act(s,"chapter2-relay-return","relay_finish",path).get("ok",false),"warning delivered "+family)
  ck(s.save_case("user://145-relay-return-before-"+family+".json"),"earned final approach fixture "+family)
  var result=act(s,"chapter2-relay-return","relay_return",path)
  ck(result.get("manifestation","")=="INT-13" and s.g.map=="operations","actual crisis return for "+family)
  var pages=S.Interference.pages(s,S.Interference.by_id("INT-13"))
  ck(pages.size()>=9 and pages.any(func(p):return p.get("crisis_sequence","")=="relay_return") and pages.any(func(p):return p.get("crisis_sequence","")=="choral_trace") and (pages[0].text.contains("disconnected") if decision=="relay_quiet" else pages[0].text.contains("upper warning")),"dialogue acknowledges disposition "+family)
  ck(s.interference_acknowledge("INT-13",path),"actual post-return acknowledgment")
 print("CHAPTER II FINALE ",checks-fails,"/",checks);quit(int(fails>0))
