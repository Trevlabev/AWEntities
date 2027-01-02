extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func point(s,id:String)->Dictionary:
 for p in s.field_points():
  if str(p.id)==id:return p
 return {}
func xy(p:Dictionary)->Vector2i:return Vector2i(int(p.get("x",-99)),int(p.get("y",-99)))
func approach(s,id:String)->bool:
 for i in range(180):
  if s.nearby(id):return true
  var p=point(s,id)
  if p.is_empty():return false
  var r=s.route(xy(p))
  if r.get("steps",[]).is_empty():return false
  var d=r.steps[0]
  if not s.step(d.x,d.y):return false
  if s.g.battle!=null:return false
 return false
func place(s,area:String,x:int,y:int):
 s.visit(area);s.g.x=x;s.g.y=y
func run():
 var s=S.new()
 ck(s.load_case("user://188-relay.json"),"previous genuine closed campaign loads")
 s.set_ecology_enabled(false)
 place(s,"alder_square",20,14)
 var before=s.g.duplicate(true)
 var ids=["alder-square-theo","alder-square-lena","alder-postmaster","alder-shopkeeper"]
 var home={}
 for id in ids:home[id]=xy(point(s,id))
 ck(ids.all(func(id):return not point(s,id).is_empty()),"four distinct local adults in square")
 var seen={}
 for i in range(50):
  var old={}
  for id in ids:old[id]=xy(point(s,id))
  s.patrol_staff_idle(i)
  var occupied=[]
  for id in ids:
   var now=xy(point(s,id));if now!=old[id]:seen[id]=true
   ck(abs(now.x-old[id].x)+abs(now.y-old[id].y)<=1,id+" follows adjacent walk cell")
   ck(s.valid_cell(now,s.map_data()) and s.door_at(now).is_empty() and not occupied.has(now),id+" legal unique location")
   occupied.append(now)
 ck(seen.size()==ids.size(),"all four local adults actually patrol")
 ck(s.g==before,"routine does not mutate durable case or step count")
 ck(approach(s,"alder-postmaster"),"native route reaches moving postal clerk")
 var near=xy(point(s,"alder-postmaster"))
 for i in range(20):s.patrol_staff_idle(i)
 ck(xy(point(s,"alder-postmaster"))==near and s.nearby("alder-postmaster"),"approaching player is never chased away by patrol")
 ck(s.interact("alder-postmaster").get("speaker","")=="NELL AVERY","physical contact opens actual named local")
 var first=s.g.duplicate(true)
 ck(not s.alder_action("alder-postmaster","delivery_compare","user://town-life.json").get("ok",false) and s.g==first,"reward cannot bypass independent records")
 ck(s.institutional_record("alder-delivery-postmark").is_empty(),"undiscovered postmark not in archive")
 ck(approach(s,"alder-delivery-postmark"),"walk to physical mail crate")
 ck(s.alder_action("alder-delivery-postmark","delivery_read","user://town-life.json").get("ok",false),"record actual returned parcel label")
 ck(not s.institutional_record("alder-delivery-postmark").is_empty(),"new record immediately in native archive")
 ck(approach(s,"alder-delivery-ledger"),"walk to store's independent ledger")
 ck(s.alder_action("alder-delivery-ledger","delivery_read","user://town-life.json").get("ok",false),"record actual store ledger")
 ck(approach(s,"alder-postmaster"),"walk to final local contact")
 var credits=int(s.g.credits)
 ck(s.alder_action("alder-postmaster","delivery_compare","user://town-life.json").get("ok",false),"reconcile two independent records through witness")
 ck(int(s.g.credits)==credits+8 and s.g.observations.has("alder-delivery-compared"),"one modest native authorized requisition reward")
 ck(not s.alder_action("alder-postmaster","delivery_compare","user://town-life.json").get("ok",false) and int(s.g.credits)==credits+8,"no duplicate rewards")
 ck(not s.institutional_record("alder-delivery-compared").is_empty(),"reconciled independent record filed")
 var restored=S.new();ck(restored.load_case("user://town-life.json"),"new case reopens with all evidence and reward")
 ck(restored.g.observations.has("alder-delivery-compared") and int(restored.g.credits)==credits+8,"optional case persists")
 place(restored,"alder_town",16,12);before=restored.g.duplicate(true)
 var a=xy(point(restored,"alder-resident"));var b=xy(point(restored,"alder-theo"));var a_moved=false;var b_moved=false
 for i in range(60):
  restored.patrol_staff_idle(i)
  a_moved=a_moved or xy(point(restored,"alder-resident"))!=a
  b_moved=b_moved or xy(point(restored,"alder-theo"))!=b
 ck(a_moved and b_moved,"Elsie walks to mail and Theo checks the foundation")
 ck(restored.g==before,"town routines do not change save")
 print("ALDER TOWN LIFE ",n," checks ",fail," failures")
 quit(0 if fail==0 else 1)
