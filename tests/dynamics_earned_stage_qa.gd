extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(v:bool,m:String):
 if v:checks+=1;print("PASS ",m)
 else:fails+=1;push_error(m)
func _initialize():call_deferred("run")
func go(s,pos:Vector2i)->bool:
 var r=s.route(pos)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func door(s,to)->bool:
 var d=s.map_data().doors.filter(func(x):return x.to==to)
 return d.size()>0 and go(s,Vector2i(d[0].x,d[0].y)) and s.g.map==to
func near(s,id)->bool:
 var rows=s.field_points().filter(func(x):return x.id==id)
 if rows.size()!=1:return false
 var r=s.route(Vector2i(rows[0].x,rows[0].y))
 if r.is_empty():return false
 return go(s,Vector2i(rows[0].x,rows[0].y)) and s.nearby(id)
func run():
 var s=S.new();ck(s.load_case(OS.get_environment("EXACT")),"actual completed episode")
 s.set_ecology_enabled(false)
 ck(door(s,"road") and door(s,"motel"),"normal route from Directorate to motel")
 ck(near(s,"wild61"),"actual phone manifestation in lobby")
 ck(s.start_direct_exposure("motel:wild61").ok,"normal direct-exposure admission")
 if not s.direct_exposure_active():quit(1);return
 for n in ["ground","anchor","attune"]:
  ck(s.direct_exposure_action(n).get("status","")=="active","actual independent relation "+n)
 var res=s.direct_exposure_action("seal")
 ck(res.get("status","")=="bound" and res.get("species","")=="AWE-061","genuine Ringring bound")
 var i=s.g.party.find_custom(func(x):return x.id=="AWE-061")
 ck(i>=0,"new specimen in actual party")
 if i<0:quit(1);return
 var p=s.g.party[i]
 ck(p.moves.has("Object Shift"),"original signature is learned")
 if not s.equipped_techniques(p).has("Object Shift"):
  ck(s.equip_technique(i,false,"Object Shift",s.equipped_techniques(p)[0],"user://stage-earned.json").ok,"equip original signature")
 ck(s.set_field_lead(i),"select actual acquired Ringring")
 ck(door(s,"office"),"normal entry to office")
 ck(near(s,"wild62"),"actual prior-unresolved related Dialgeist")
 s.interact("wild62")
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-062","ordinary actual field encounter")
 if s.g.battle==null:quit(1);return
 ck(s.save_case("user://stage-browser.json"),"save genuine actual Ringring browser record")
 res=s.action("move","Object Shift")
 ck(res.ok and res.get("stage_feedback","")=="DEFENSE +1" and int(s.encounter_stages().player.get("def",0))==1,"actual learned signature changes defense")
 ck(s.save_case("user://stage-after.json"),"persist actual applied stage")
 var t=S.new();ck(t.load_case("user://stage-after.json") and int(t.encounter_stages().player.get("def",0))==1,"actual specimen stage restored")
 print("EARNED STAGES ",checks," passed ",fails," failed")
 quit(1 if fails else 0)
