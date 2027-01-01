extends SceneTree
const S=preload("res://scripts/State.gd")
const Bank=preload("res://scripts/KinesisMotionBank.gd")
var count=0
var failures=0
func ck(ok:bool,msg:String):
 count+=1
 if ok:print("PASS ",msg)
 else:failures+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func actual_fixture(m,id:String,level:int,move:String,foe:String):
 var s=S.new();s.new_case()
 var u=s.owned_unit(id,level)
 s.g.party=[u];s.g.active=0;s.learn(id,1,true)
 if u.moves.has(move) and not u.equipped_moves.has(move):
  if u.equipped_moves.size()>=4:u.equipped_moves.pop_back()
  u.equipped_moves.append(move)
 s.begin_battle(foe,"wild","Standard Environment",false)
 m.state=s;m.start_case();m.reduced_scene_motion=true
 await process_frame
 return s
func run():
 var b=Bank.new()
 for id in ["AWE-061","AWE-062","AWE-024","AWE-101"]:
  ck(b.has_motion(id,"front","idle") and b.has_motion(id,"front","attack"),"real canonical front motion "+id)
  if not b.has_motion(id,"front","idle"):continue
  var first=b.frame(id,"front","idle",0.0)
  var p=b.frame(id,"front","attack",.20)
  ck(first!=null and p!=null and first.atlas==p.atlas and first.region!=p.region,"shared real atlas and distinct poses "+id)
  ck(b.frame(id,"front","idle",2.4,true).region==first.region,"reduced motion selects stable idle "+id)
  ck(not b.has_motion(id,"back","attack"),"front cannot impersonate partner's rear "+id)
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var s=await actual_fixture(m,"AWE-004",8,"Index Target","AWE-024")
 ck(m.has_method("support_target"),"native presentation identifies actual effect target")
 if m.has_method("support_target"):
  ck(m.support_target("mark",false)==m.enemy_view and m.support_target("projection",false)==m.ally_view,"player target vs own support")
  ck(m.support_target("mark",true)==m.ally_view and m.support_target("projection",true)==m.enemy_view,"enemy target vs own support")
  ck(m.support_target("field_stabilization",false)==null and m.support_target("sync",false)==null,"field and relationship techniques are shared")
  ck(m.move_hint(s.move_details("Index Target")).contains("Opponent"),"inspector predicts target before command")
  ck(m.move_hint(s.move_details("Guard")).contains("Partner"),"inspector predicts self-protection before command")
  ck(m.move_hint(s.move_details("Reconcile")).contains("Shared field"),"inspector predicts relationship focus")
  ck(m.support_target("deferred_hit",true)==m.ally_view,"delayed attack goes to real target")
 ck(m.set_kinesis_frame(m.enemy_view,"idle",.25),"native enemy front actually uses authored motion")
 if m.has_method("support_target"):
  var fx=m.begin_tactical_effect("Index Target","mark","Patterned",false)
  ck(is_instance_valid(fx) and fx.get_meta("recipient")=="opponent","visible mark is staged on opponent")
  if is_instance_valid(fx):fx.queue_free()
  var self_fx=m.begin_tactical_effect("Higher Projection","projection","Astral",false)
  ck(is_instance_valid(self_fx) and self_fx.get_meta("recipient")=="partner","self technique embellishes partner")
  if is_instance_valid(self_fx):self_fx.queue_free()
  var field_fx=m.begin_tactical_effect("Field Stabilization","field_stabilization","Paranatural",false)
  ck(is_instance_valid(field_fx) and field_fx.get_meta("recipient")=="field","field-wide technique has field presentation")
  if is_instance_valid(field_fx):field_fx.queue_free()
  var prior=s.g.duplicate(true)
  ck(m.support_target("anchor",false)==m.enemy_view and s.g==prior,"read-only visual routing")
  var before=int(s.g.party[0].pp.get("Index Target",s.data.moves["Index Target"].pp))
  m.render_battle_controls("techniques");await process_frame
  var controls=m.battle_controls.find_children("*","Button",true,false).filter(func(n):return n.get_meta("move_id","")=="Index Target")
  ck(controls.size()==1 and not controls[0].disabled,"actual technique button admitted")
  if controls.size()==1 and not controls[0].disabled:
   controls[0].pressed.emit()
   var found=false
   for i in range(120):
    if is_instance_valid(m.battle_effects) and m.battle_effects.has_node("TacticalTechnique"):
     found=true
     ck(m.battle_effects.get_node("TacticalTechnique").get_meta("recipient")=="opponent","committed button renders correct actor")
     break
    await create_timer(.015).timeout
   ck(found,"visible tactical effect spawned by actual battle action")
   while m.battle_animating:await process_frame
   ck(s.g.party[0].pp.get("Index Target",0)==before-1,"committed PP spent exactly once")
 m.queue_free();await process_frame
 print("ARTICULATED TACTICS ",count-failures,"/",count);quit(int(failures>0))
