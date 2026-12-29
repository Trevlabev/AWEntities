extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func fixture()->State:
 var s=State.new()
 assert(s.load_case(OS.get_environment("EARNED")))
 assert(s.begin_battle("AWE-016","wild","Standard Environment",false))
 return s
func exhaust(s):
 var p=s.g.party[int(s.g.active)]
 for name in s.equipped_techniques(p):
  if s.data.moves[name].get("power",0)>0:p.pp[name]=0
 return p
func run():
 var s=fixture();var turn=s.g.battle.turn
 ck(not s.move_details("Strain").allowed and not s.action("move","Strain").ok and s.g.battle.turn==turn,"fallback blocked while a damaging technique remains")
 var p=exhaust(s)
 ck(s.move_details("Strain").allowed and "Strain" in s.battle_techniques(p),"fallback admitted and displayed when damaging PP depleted")
 var hp=p.hp;var mx=p.maxHp;var old_pp=p.pp.duplicate();var e=s.g.battle.enemy
 e.hp=999;e.maxHp=999
 var response=s.action("move","Strain")
 ck(response.ok and response.player_damage>0 and response.player_recoil==ceili(float(mx)/8),"real damage plus exact 1/8 max HP recoil")
 ck(response.player_hp_after_player==hp-response.player_recoil,"recoil precedes opponent action")
 ck(p.pp==old_pp and not p.moves.has("Strain") and not p.pp.has("Strain"),"fallback never refills PP or enters learned library")
 ck(not s.equip_technique(0,false,"Strain").ok,"fallback cannot be equipped")
 s=fixture();p=exhaust(s);p.hp=1;s.g.battle.enemy.hp=999;s.g.battle.enemy.maxHp=999
 var backup=s.g.party[1];var backup_hp=backup.hp
 response=s.action("move","Strain")
 ck(response.ok and p.hp==0 and s.g.battle!=null and s.g.active==1,"recoil incapacitates and admits conscious backup")
 ck(response.enemy_action=="none" and backup.hp==backup_hp,"opponent does not attack replacement after recoil faint")
 s=fixture();p=exhaust(s);p.hp=1;s.g.battle.enemy.hp=1
 response=s.action("move","Strain")
 ck(response.get("won",false) and p.hp==0 and s.g.active==1 and s.g.battle==null,"simultaneous knockout with backup is completed without revival")
 s=fixture();p=exhaust(s);p.hp=1
 for i in range(1,s.g.party.size()):s.g.party[i].hp=0
 s.g.battle.enemy.hp=1
 response=s.action("move","Strain")
 ck(response.get("lost",false) and not response.get("won",false) and s.g.battle==null,"last-partner simultaneous KO is canonical defeat, not hollow win")
 ck(s.g.party.any(func(u):return u.hp>0),"normal recovery path restores party")
 print("STRAIN ",checks," checks / ",fails," failures");quit(1 if fails else 0)
