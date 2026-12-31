extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(value:bool,why:String):
 checks+=1
 if not value:failures+=1;push_error("FAIL "+why)
 else:print("PASS "+why)
# Reference pre-optimization order, including exact-facing priority, gates,
# native movable entities, dossiers, traversal cells and annex plate semantics.
func old_point(s,at:Vector2i)->Dictionary:
 for p in s.field_points():
  if s.point_available(str(p.id)) and Vector2i(p.x,p.y)==at:return p
 return {}
func old_adjacent(s)->Dictionary:
 var d=Vector2i.RIGHT if s.g.dir=="right" else Vector2i.LEFT if s.g.dir=="left" else Vector2i.UP if s.g.dir=="up" else Vector2i.DOWN
 var exact=old_point(s,s.position()+d)
 if not exact.is_empty():return exact
 for p in s.field_points():
  if s.point_available(str(p.id)) and abs(int(p.x)-int(s.g.x))+abs(int(p.y)-int(s.g.y))<=1:return p
 return {}
func old_route(s,target:Vector2i)->Dictionary:
 var m=s.map_data()
 if not s.valid_cell(target,m):return {}
 var point=old_point(s,target)
 var d=s.door_at(target)
 if not d.is_empty() and not s.door_open(d):return {}
 var q=[s.position()];var seen={s.position():Vector2i.ZERO};var goal=Vector2i(-1,-1);var k=0
 while k<q.size():
  var at:Vector2i=q[k];k+=1
  if (point.is_empty() and at==target) or (not point.is_empty() and (at==Vector2i(14,3) if point.id==s.antechamber_definition.memory else (abs(at.x-target.x)+abs(at.y-target.y)==1 or ((point.get("habitat",false) or point.get("research_packet",false)) and at==target)))):
   goal=at;break
  for v in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
   var nxt=at+v
   if seen.has(nxt) or not s.valid_cell(nxt,m):continue
   var obj=old_point(s,nxt)
   if (not obj.is_empty() and not obj.get("habitat",false) and not obj.get("research_packet",false)) or (not s.door_at(nxt).is_empty() and nxt!=target):continue
   if s.g.map=="annex" and not s.flag("annexSolved") and nxt!=target and s.annex_plate_index(nxt)>=0:continue
   seen[nxt]=v;q.append(nxt)
 if goal.x<0:return {}
 var result:Array=[]
 while goal!=s.position():
  var v:Vector2i=seen[goal];result.push_front(v);goal-=v
 return {"steps":result,"point":point}
func check_map(s,label:String):
 var before=s.g.duplicate(true)
 var candidates=[s.position(),Vector2i(-1,-1)]
 for row in s.field_objectives():candidates.append(row.target)
 for row in s.map_data().doors:candidates.append(Vector2i(row.x,row.y))
 var sorted=s.field_points()
 sorted.sort_custom(func(a,b):return s.position().distance_squared_to(Vector2i(a.x,a.y))>s.position().distance_squared_to(Vector2i(b.x,b.y)))
 for p in sorted.slice(0,3):candidates.append(Vector2i(p.x,p.y))
 var checked={}
 var old_us=0;var new_us=0
 for target in candidates:
  if checked.has(target):continue
  checked[target]=true
  var t=Time.get_ticks_usec();var original_result=old_route(s,target);old_us+=Time.get_ticks_usec()-t
  t=Time.get_ticks_usec();var current=s.route(target);new_us+=Time.get_ticks_usec()-t
  ck(current==original_result,label+" exact route "+str(target))
 var dir=s.g.dir
 for direction in ["up","down","left","right"]:
  s.g.dir=direction
  ck(s.adjacent_point()==old_adjacent(s),label+" exact adjacent "+direction)
 s.g.dir=dir
 ck(s.g==before,label+" navigation is read-only")
 print("ROUTE BENCH ",label," reference_us=",old_us," optimized_us=",new_us," routes=",checked.size())
func run():
 var s=S.new()
 check_map(s,"fresh-reception")
 for fixture in ["legacy-late-case","return-before-rupture","return-after-fold","return-street-upgrade","fabula-optional-lab","100-debrief-before"]:
  ck(s.load_case("user://"+fixture+".json"),"restore native "+fixture)
  check_map(s,str(s.g.map))
 # Test fresh point index after real transient staff movement; no lasting cache.
 if s.g.map=="operations":
  for i in range(6):
   s.patrol_staff_idle(i)
   ck(s.navigation_point_index()==s.navigation_point_index(),"native point projection stable in synchronous frame")
  for p in s.field_points():
   if p.get("staff",false):ck(s.point_at(Vector2i(p.x,p.y))==s.navigation_point_index().get(Vector2i(p.x,p.y),{}),"current staff position freshly admitted")
 print("NAVIGATION PERFORMANCE ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
