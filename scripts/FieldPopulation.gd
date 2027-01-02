extends RefCounted
# Persistent individual sightings. State.gd owns every transition.
const Ecology=preload("res://scripts/HabitatEcology.gd")
const STATIONARY=["motel:wild61","astral_archive:wild101","thirteen:wild125","listening_vault:lastcall-carrier"]
static func fresh()->Dictionary:return {"positions":{},"resolved":{}}
static func site(map_id:String,p:Dictionary)->String:return map_id+":"+str(p.id)
static func mobile(map_id:String,p:Dictionary)->bool:return p.get("kind","")=="wild" and not STATIONARY.has(site(map_id,p))
static func lookup(maps:Dictionary,key:String)->Dictionary:
 var parts=key.split(":")
 if parts.size()!=2 or not maps.has(parts[0]):return {}
 for p in maps[parts[0]].points:
  if p.id==parts[1] and p.kind=="wild":return p
 return {}
static func position_for(record:Dictionary,map_id:String,p:Dictionary)->Vector2i:
 var v=record.positions.get(site(map_id,p),[p.x,p.y])
 return Vector2i(int(v[0]),int(v[1]))
static func projected(record:Dictionary,map_id:String,p:Dictionary)->Dictionary:
 if not mobile(map_id,p):return p
 var r=p.duplicate();var v=position_for(record,map_id,p);r.x=v.x;r.y=v.y;r.roaming=true
 return r
static func whole(v:Variant)->bool:return (v is int or v is float) and int(v)==v
static func valid_cell(m:Dictionary,v:Vector2i)->bool:
 return v.x>=0 and v.y>=0 and v.x<int(m.width) and v.y<int(m.height) and m.walk[v.y*int(m.width)+v.x] and not m.doors.any(func(d):return int(d.x)==v.x and int(d.y)==v.y)
static func valid(record:Variant,maps:Dictionary,visited:Array)->bool:
 if not record is Dictionary or record.size()!=2 or not record.get("positions") is Dictionary or not record.get("resolved") is Dictionary:return false
 var occupied={}
 for key in record.positions:
  if not key is String or record.resolved.has(key):return false
  var p=lookup(maps,key);var parts=key.split(":")
  if p.is_empty() or not visited.has(parts[0]) or not mobile(parts[0],p):return false
  var v=record.positions[key]
  if not v is Array or v.size()!=2 or not whole(v[0]) or not whole(v[1]):return false
  var dest=Vector2i(int(v[0]),int(v[1]));var origin=Vector2i(int(p.x),int(p.y));var m=maps[parts[0]]
  if not valid_cell(m,dest) or abs(dest.x-origin.x)+abs(dest.y-origin.y)>2:return false
  if m.points.any(func(q):return q.id!=p.id and Vector2i(q.x,q.y)==dest):return false
  var unique=parts[0]+":"+str(dest)
  if occupied.has(unique):return false
  occupied[unique]=true
 for key in record.resolved:
  if not key is String:return false
  var p=lookup(maps,key)
  if p.is_empty() or not visited.has(key.split(":")[0]) or record.resolved[key] not in ["defeated","contained"]:return false
 return true
# One grid step of motion, every three committed player steps. Legal cells
# come from the native reference, never from decoration or a second map.
static func patrol(record:Dictionary,map_id:String,m:Dictionary,step:int,player:Vector2i,habitat:Dictionary,extra_blocked:Array=[],profiles:Dictionary={})->Dictionary:
 var out=record.duplicate(true)
 if step%3!=0:return out
 var blocked={}
 for p in m.points:blocked[Vector2i(p.x,p.y)]=true
 for p in m.points:
  if mobile(map_id,p):blocked[position_for(out,map_id,p)]=true
 if not habitat.is_empty():blocked[Vector2i(habitat.x,habitat.y)]=true
 for cell in extra_blocked:
  if cell is Vector2i:blocked[cell]=true
 for p in m.points:
  if not mobile(map_id,p) or p.get("alder_legacy",false):continue
  var key=site(map_id,p)
  if out.resolved.has(key):continue
  var origin=Vector2i(p.x,p.y);var at=position_for(out,map_id,p)
  if abs(player.x-at.x)+abs(player.y-at.y)>8 or abs(player.x-at.x)+abs(player.y-at.y)<=1:continue
  var visual=str(profiles.get(p.entity,{}).get("visual",""))
  var behavior=Ecology.regional_behavior(profiles,str(p.entity),map_id)
  if not behavior.is_empty():
   var legal=[]
   for direction in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]:
    var cell=at+direction
    if cell==player or abs(cell.x-origin.x)+abs(cell.y-origin.y)>2 or not valid_cell(m,cell) or (blocked.has(cell) and cell!=origin):continue
    legal.append(cell)
   var new_pos=Ecology.regional_destination(behavior,m,at,legal,player,int(step/3)+int(p.x)*17+int(p.y)*13)
   if new_pos!=at:
    if at!=origin:blocked.erase(at)
    blocked[new_pos]=true;out.positions[key]=[new_pos.x,new_pos.y]
   continue
  # Mycelial species pause between locomotion pulses; shy species prefer retreat.
  if visual=="roots" and posmod(int(step/3)+int(p.x)+int(p.y),2)==0:continue
  var order=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]
  var start=posmod(int(p.x)+int(p.y)+step/3,4)
  if visual in ["shade","silence"]:
   order.sort_custom(func(a,b):return (at+a).distance_squared_to(player)>(at+b).distance_squared_to(player))
   start=0
  for i in range(4):
   var dest:Vector2i=at+order[(start+i)%4]
   if dest==player or abs(dest.x-origin.x)+abs(dest.y-origin.y)>2 or not valid_cell(m,dest):continue
   if blocked.has(dest) and dest!=origin:continue
   # The authored anchor remains reserved for its own individual.
   if at!=origin:blocked.erase(at)
   blocked[dest]=true
   out.positions[key]=[dest.x,dest.y];break
 return out
