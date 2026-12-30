extends SceneTree
const P=preload("res://scripts/EncounterPhenomena.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if not ok:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func legacy(e:String,b:Dictionary)->bool:
 match e:
  "AWE-019","AWE-014":return b.scanned and b.status.suppression>0
  "AWE-034":return b.observed and b.synced and b.guard
  "AWE-031","AWE-093":return b.scanned and b.guard
  "AWE-043","AWE-085":return b.observed and b.guard
  "AWE-049","AWE-061":return b.observed and b.repeat
  "AWE-055","AWE-083":return b.scanned and b.synced and b.status.suppression>0
  "AWE-084":return b.scanned and b.synced and b.guard and b.status.suppression>0
  "AWE-016":return b.scanned and b.synced
  "AWE-109":return b.observed and b.scanned
  "AWE-010":return b.observed and (b.synced or b.enemy.hp*2<=b.enemy.maxHp)
  "AWE-013":return b.scanned
  "AWE-037":return b.observed and b.status.suppression>0
  "AWE-028":return b.guard
  "AWE-022":return b.observed
  "AWE-125":return b.guard and b.synced
 return false
func battle(site:String,flags:int,hp:int)->Dictionary:
 return {"field_site":site,"field_rules":2,"kind":"wild","trainer":false,"enemy":{"id":P.SITES[site],"hp":hp,"maxHp":32},"scanned":bool(flags&1),"observed":bool(flags&2),"synced":bool(flags&4),"guard":bool(flags&8),"repeat":bool(flags&16),"status":{"suppression":1 if flags&32 else 0}}
func run():
 var checked={}
 for site in P.SITES:
  var e=P.SITES[site]
  if checked.has(e):continue
  checked[e]=true
  for f in range(64):
   for hp in [32,16]:
    var b=battle(site,f,hp)
    ck(P.ready(b)==legacy(e,b),"canonical readiness unchanged %s %s %s"%[e,f,hp])
    ck((not P.guaranteed_anchor(b).is_empty())==P.ready(b),"guarantee remains contingent on actual complete preparation")
 var carrier=battle("road:wild37",2,32)
 ck(P.hint(carrier).contains("Disrupt") and not P.hint(carrier).contains("Observe"),"actual field observation removes completed Observe instruction")
 carrier.status.suppression=1
 ck(P.hint(carrier).contains("Isolation anchor"),"ready guidance shows matched anchor")
 carrier.status.suppression=0
 ck(P.hint(carrier).contains("Disrupt") and not P.hint(carrier).contains("Observe"),"expiry restores only missing action")
 var dream=battle("clearing:habitat-AWE-034",6,32)
 ck(P.hint(dream).contains("Guard") and not P.hint(dream).contains("Observe") and not P.hint(dream).contains("Reconcile"),"completed dream steps omitted")
 var l=battle("road:wild13",1,32)
 ck(P.hint(l).contains("Material anchor"),"mapped roots become ready without another turn")
 print("CONTAINMENT GUIDANCE ",checks," checks / ",failures," failures");quit(1 if failures else 0)
