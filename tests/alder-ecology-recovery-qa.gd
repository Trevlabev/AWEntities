extends SceneTree
const S=preload("res://scripts/State.gd")
var failures=0
var checks=0
func _initialize():call_deferred("run")
func check(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(p.x,p.y));if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func run():
 var s=S.new();check(s.load_case("user://alder-guardian-ready.json"),"earned orchard fixture loaded")
 var p=s.field_points().filter(func(q):return q.id=="wild-alder-sporelet")
 check(p.size()==1 and p[0].roaming,"native wild colony is mobile")
 var record=s.g.fieldPopulation.duplicate(true)
 var original=Vector2i(p[0].x,p[0].y)
 var at=original+Vector2i(3,0)
 for tick in range(3,33,3):record=S.Population.patrol(record,"alder_habitat",s.map_data(),tick,at,{},[],s.field_phenomena)
 check(record.positions.has("alder_habitat:wild-alder-sporelet"),"committed ecology patrol moves around native footprint")
 check(S.Population.valid(record,s.data.maps,s.g.visited),"patrol record passes save validation")
 check(go(s,"alder-guardian") and s.alder_action("alder-guardian","battle","user://alder-defeat.json").ok,"real guardian battle started")
 # Controlled edge fixture: set conscious party to one HP, then use an actual legal turn.
 for u in s.g.party:u.hp=1
 var lost=false
 for i in range(50):
  if s.g.battle==null:break
  var u=s.g.party[int(s.g.active)]
  var choices=s.battle_techniques(u).filter(func(n):return s.move_details(n).allowed and int(s.data.moves[n].get("power",0))==0)
  var r={}
  if not choices.is_empty():r=s.action("move",choices[0])
  else:
   var other=s.g.party.find_custom(func(v):return v.hp>0 and v.specimen_id!=u.specimen_id)
   if other>=0:r=s.action("switch",str(other))
   else:
    var attacks=s.battle_techniques(u).filter(func(n):return s.move_details(n).allowed)
    attacks.sort_custom(func(x,y):return s.move_details(x).get("damage",0)<s.move_details(y).get("damage",0))
    if attacks.is_empty():break
    r=s.action("move",attacks[0])
  if r.get("lost",false):lost=true;break
 check(lost and s.g.battle==null and s.g.map=="alder_town" and s.g.alderBasin.phase=="surveying" and s.g.alderBasin.rhea,"actual defeat resolver restores safe locality and evidence")
 check(s.save_case("user://alder-defeat.json"),"recovered state saves")
 var next=S.new();check(next.load_case("user://alder-defeat.json") and next.g.alderBasin.response,"recovery persists after save/reload")
 print("ALDER ECOLOGY RECOVERY ",checks," checks / ",failures," failures");quit(1 if failures else 0)
