extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func near(s,id:String)->bool:
 var a=s.field_points().filter(func(p):return p.id==id)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y))
func look(s,id:String)->Dictionary:
 return s.interact(id) if near(s,id) else {}
func door(s,dest:String)->bool:
 var a=s.map_data().doors.filter(func(d):return d.to==dest)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y)) and s.g.map==dest
func run():
 var s=State.new();ck(s.load_case(OS.get_environment("MOTIF")),"load genuine earned 0.75 Motif chapter save")
 var p=s.g.party[0];ck(p.id=="AWE-004" and int(p.level)>=8 and not p.moves.has("Recursive Strike"),"existing learned list unchanged on import")
 var moves=p.moves.duplicate();var pp=p.pp.duplicate(true)
 s.set_ecology_enabled(false)
 ck(door(s,"road"),"traverse actual road");look(s,"field-wagon")
 ck(door(s,"clearing"),"actual forest route")
 look(s,"wild38")
 ck(s.g.battle!=null,"actual roaming encounter")
 # Use regular legal techniques to earn the new learnset through a real victory.
 var result={}
 for i in range(8):
  if s.g.battle==null:break
  var legal=s.battle_techniques(s.g.party[int(s.g.active)]).filter(func(n):return s.move_details(n).allowed and s.data.moves[n].get("power",0)>0)
  if legal.is_empty():break
  legal.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
  result=s.action("move",legal[0])
 ck(result.get("won",false),"earned real victory without forged experience")
 p=s.g.party[0]
 ck(p.moves.has("Index Target") and p.moves.has("Recursive Strike") and moves.all(func(n):return p.moves.has(n)),"learned mark and consumer without destructive forgetting")
 ck(s.save_case("user://tactics-earned.json"),"new learned library serializes")
 var t=State.new();ck(t.load_case("user://tactics-earned.json") and t.g.party[0].moves.has("Recursive Strike"),"restore earned technique library")
 s=t
 var current=s.equipped_techniques(s.g.party[0])
 var replace_a=current[0]
 ck(s.equip_technique(0,false,"Index Target",replace_a).ok,"equip actual earned setup")
 current=s.equipped_techniques(s.g.party[0])
 var replace_b=current.filter(func(n):return n!="Index Target")[0]
 ck(s.equip_technique(0,false,"Recursive Strike",replace_b).ok,"equip actual earned consumer")
 # Controlled battle admission with two legitimate learned techniques; damage
 # and status only through canonical action().
 ck(s.begin_battle("AWE-038","wild","Standard Environment",false),"controlled ordinary battle")
 var b=s.g.battle;p=s.g.party[0]
 var base=s.move_details("Recursive Strike").damage
 var first=s.action("move","Index Target")
 ck(first.ok and first.player_damage==0 and State.Rules.timer(b,"mark")==1 and p.pp["Index Target"]==7,"status setup spends PP and deals no health damage")
 var bonus=s.move_details("Recursive Strike").damage
 ck(bonus>=base+2 and bonus>=floori(float(base)*1.4),"forecast shows mark-specific 50% bonus")
 var consumed=s.action("move","Recursive Strike")
 ck(consumed.ok and consumed.player_damage==mini(bonus,int(b.enemy.maxHp)) and p.pp["Recursive Strike"]==7,"committed consumer equals preview, spends PP")
 ck(State.Rules.timer(b,"mark")==0,"mark consumed")
 if s.g.battle!=null:s.action("retreat")
 # Direct catalog/rule fixtures isolate guard bypass and charge conditional.
 ck(s.data.moves["Force Arrest"].effect=="interrupt_charge" and s.data.moves["Vector Impact"].effect=="bonus_charge","telekinetic distinct response types")
 ck(s.data.moves["Terminal Dissolution"].effect=="guard_break" and s.data.moves["Fault in Logic"].effect=="guard_break","guard breakers not simple recolors")
 ck(s.data.moves["Pattern Lock"].effect=="suppress" and s.data.moves["Impossible Angle"].effect=="pierce","canonical techniques unchanged")
 print("TACTICS ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
