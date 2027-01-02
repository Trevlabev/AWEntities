extends RefCounted
# Deterministic regional encounter policy; State retains all mutations and presentation.
# Every result is computed from prior persisted state and legal native cell candidates.
# This never alters the authored reference registries or begins a battle.
const MOD=2147483647
static func fresh(seed:int)->Dictionary:
 return {"enabled":true,"seed":clampi(seed,1,MOD-1),"serial":0,"regions":{}}
static func roll(seed:int)->int:
 return posmod(seed*48271,MOD)
static func region()->Dictionary:return {"steps":0,"cooldown":0,"spawn":null,"observed":[]}
static func step(prior:Dictionary,map_id:String,h:Dictionary,candidates:Array,player:Vector2i,m:Dictionary={},profiles:Dictionary={})->Dictionary:
 var out=prior.duplicate(true)
 if not out.enabled:return out
 if not out.regions.has(map_id):out.regions[map_id]=region()
 var r=out.regions[map_id]
 # The same visible species persists between sessions or region transitions.
 # It is never created on the recruit, an authored encounter, doorway or an invalid cell.
 if r.spawn!=null:return out
 if r.cooldown>0:r.cooldown-=1;return out
 r.steps=mini(120,int(r.steps)+1)
 candidates=candidates.filter(func(q):return q is Vector2i and abs(q.x-player.x)+abs(q.y-player.y)>=2)
 if r.steps<int(h.min_steps) or candidates.is_empty():return out
 var allowed=h.entries.filter(func(e):return e.get("status","")=="eligible")
 if allowed.is_empty():return out
 out.seed=roll(int(out.seed))
 var chance=mini(int(h.max_percent),int(h.base_percent)+(r.steps-int(h.min_steps))*int(h.increment_percent))
 if int(out.seed)%100>=chance:return out
 var total=0
 for e in allowed:total+=int(e.weight)
 out.seed=roll(int(out.seed));var choice=int(out.seed)%total;var entry=allowed[0]
 for e in allowed:
  if choice<int(e.weight):entry=e;break
  choice-=int(e.weight)
 out.seed=roll(int(out.seed))
 var behavior=regional_behavior(profiles,str(entry.species),map_id)
 var preferred=regional_spawn_candidates(m,candidates,behavior) if not behavior.is_empty() else candidates
 var pos=preferred[int(out.seed)%preferred.size()]
 out.serial+=1;r.spawn={"species":str(entry.species),"x":int(pos.x),"y":int(pos.y),"serial":out.serial,"read":false}
 r.steps=0;return out
# One deterministic adjacent grid step. Player contact is committed by State.
static func roam(prior:Dictionary,map_id:String,m:Dictionary,blocked:Array,player:Vector2i,visual:String="",behavior:String="")->Dictionary:
 var out=prior.duplicate(true)
 if not out.enabled or not out.regions.has(map_id):return out
 var spawn=out.regions[map_id].spawn
 if spawn==null:return out
 var at=Vector2i(int(spawn.x),int(spawn.y));var choices=[]
 for direction in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]:
  var q=at+direction
  if q.x>=0 and q.y>=0 and q.x<int(m.width) and q.y<int(m.height) and m.walk[q.y*int(m.width)+q.x] and not blocked.has(q):choices.append(q)
 if choices.is_empty():return out
 # Observed residents remain available for an adjacent choice. A reading does
 # not create consent, remove the wild encounter, or end the encounter.
 var distance=absi(at.x-player.x)+absi(at.y-player.y)
 if not visual.is_empty() and bool(spawn.read) and distance<=1:return out
 out.seed=roll(int(out.seed))
 var pulse=int(out.seed)
 if not behavior.is_empty():
  var regional=regional_destination(behavior,m,at,choices,player,pulse)
  spawn.x=regional.x;spawn.y=regional.y;return out
 # Regional residents use the same authored behavior vocabulary as placed
 # individuals. All movement still uses native legal cells and existing RNG.
 # Rooted colonies move in pulses; dream blooms and signal-bearing specimens
 # pause after their approach. Shy specimens make room rather than pursue.
 if visual in ["roots","dream_bloom"] and pulse%3!=0:return out
 var dest:Vector2i=choices[pulse%choices.size()]
 if visual in ["shade","silence","inverse_flame"] and distance<=3:
  var retreat=choices.filter(func(q):return absi(q.x-player.x)+absi(q.y-player.y)>distance)
  if retreat.is_empty():return out
  var farthest=distance
  for q in retreat:farthest=maxi(farthest,absi(q.x-player.x)+absi(q.y-player.y))
  retreat=retreat.filter(func(q):return absi(q.x-player.x)+absi(q.y-player.y)==farthest)
  dest=retreat[pulse%retreat.size()]
 elif visual=="signal" and distance<=3:
  if pulse%3==1:return out
  if pulse%3==0:
   var near=choices.filter(func(q):return absi(q.x-player.x)+absi(q.y-player.y)<distance)
   if not near.is_empty():dest=near[pulse%near.size()]
 elif visual in ["orbit","aperture"] and distance<=4:
  # At close range alternate an oblique orbit with a still observation.
  # The shared grid makes a diagonal step two tiles: never perform one.
  if pulse%3==0:return out
  var lateral=choices.filter(func(q):return (q.x-at.x)*(player.x-at.x)+(q.y-at.y)*(player.y-at.y)==0)
  if not lateral.is_empty():dest=lateral[pulse%lateral.size()]
 elif visual not in ["roots","dream_bloom","shade","silence","inverse_flame"] and distance<=3 and pulse%3==0:
  # Preserve the established unspecialized encounter policy.
  choices.sort_custom(func(a,b):return a.distance_squared_to(player)<b.distance_squared_to(player));dest=choices[0]
 spawn.x=dest.x;spawn.y=dest.y;return out
static func consume(prior:Dictionary,map_id:String,h:Dictionary)->Dictionary:
 var out=prior.duplicate(true)
 if not out.regions.has(map_id) or out.regions[map_id].spawn==null:return out
 var r=out.regions[map_id];r.spawn=null;r.steps=0;r.cooldown=int(h.cooldown_steps)
 return out

static func whole(n:Variant)->bool:return (n is int or n is float) and int(n)==n
static func eligible(h:Dictionary,id:String)->bool:return h.get("entries",[]).any(func(x):return x.get("species")==id and x.get("status")=="eligible")
static func recordable(h:Dictionary,id:String)->bool:return h.get("entries",[]).any(func(x):return x.get("species")==id and x.get("status") in ["eligible","legacy"])
static func read(prior:Dictionary,map_id:String)->Dictionary:
 var out=prior.duplicate(true)
 if not out.enabled or not out.regions.has(map_id):return {"state":out,"first":false,"ok":false}
 var r=out.regions[map_id];var spawn=r.spawn
 if spawn==null or spawn.read:return {"state":out,"first":false,"ok":false}
 var first=not r.observed.has(spawn.species)
 if first:r.observed.append(spawn.species)
 spawn.read=true;return {"state":out,"first":first,"ok":true}
static func valid(v:Variant,habitats:Dictionary,maps:Dictionary)->bool:
 if not v is Dictionary or v.size()!=4 or not v.get("enabled") is bool or not whole(v.get("seed")) or v.seed<1 or v.seed>=MOD or not whole(v.get("serial")) or v.serial<0 or not v.get("regions") is Dictionary:return false
 var serials=[]
 for key in v.regions:
  if not habitats.has(key) or not maps.has(key):return false
  var h=habitats[key];var r=v.regions[key];var m=maps[key]
  if not r is Dictionary or r.size()!=4 or not whole(r.get("steps")) or r.steps<0 or r.steps>120 or not whole(r.get("cooldown")) or r.cooldown<0 or r.cooldown>h.cooldown_steps or not r.get("observed") is Array or not r.has("spawn"):return false
  var seen=[]
  for id in r.observed:
   if not id is String or not recordable(h,id) or seen.has(id):return false
   seen.append(id)
  var p=r.spawn
  if p==null:continue
  if not p is Dictionary or p.size()!=5 or not p.get("species") is String or not recordable(h,p.species) or not whole(p.get("x")) or not whole(p.get("y")) or not whole(p.get("serial")) or p.serial<1 or p.serial>v.serial or serials.has(p.serial) or not p.get("read") is bool or r.cooldown!=0 or r.steps!=0:return false
  if p.read and not seen.has(p.species):return false
  serials.append(p.serial)
  if p.x<0 or p.y<0 or p.x>=m.width or p.y>=m.height:return false
  if not m.walk[int(p.y)*int(m.width)+int(p.x)] or m.points.any(func(q):return q.x==p.x and q.y==p.y) or m.doors.any(func(q):return q.x==p.x and q.y==p.y):return false
 return true
# JSON numeric fields decode as floats; restore canonical integer identity after validation.
static func normalized(v:Variant,habitats:Dictionary,maps:Dictionary)->Dictionary:
 if not valid(v,habitats,maps):return {}
 var out=v.duplicate(true);out.seed=int(out.seed);out.serial=int(out.serial)
 for key in out.regions:
  var r=out.regions[key];r.steps=int(r.steps);r.cooldown=int(r.cooldown)
  if r.spawn!=null:r.spawn.x=int(r.spawn.x);r.spawn.y=int(r.spawn.y);r.spawn.serial=int(r.spawn.serial)
 return out

# Authored chapter ecology: appearance, behavior and place are distinct inputs.
# Pure, legal-candidate selection; never creates a second population or
# crosses an invalid cell, reserved object, doorway, or recruit boundary.
static func regional_behavior(profiles:Dictionary,id:String,map_id:String)->String:
 var p=profiles.get(id,{})
 return str(p.get("regional_behavior","")) if p.get("regional_readings",{}).has(map_id) else ""
static func open_neighbours(m:Dictionary,p:Vector2i)->int:
 var open=0
 for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  var q=p+d
  if q.x>=0 and q.y>=0 and q.x<int(m.width) and q.y<int(m.height) and m.walk[q.y*int(m.width)+q.x]:open+=1
 return open
static func source_distance(m:Dictionary,p:Vector2i)->int:
 var nearest=32
 for q in m.points:
  var id=str(q.id)
  if id.ends_with("-test") or "receiver" in id or "copy" in id or "programme" in id or "maintenance" in id:
   nearest=mini(nearest,absi(int(q.x)-p.x)+absi(int(q.y)-p.y))
 return nearest
static func microhabitat_score(m:Dictionary,p:Vector2i,behavior:String)->int:
 var open=open_neighbours(m,p)
 match behavior:
  "shelter","latch":return 5-open
  "receiver","echo":return maxi(0,10-absi(source_distance(m,p)-3))
  "audience","orbit","sideways":return open
  "retreat":return 5-open
 return 0
static func regional_spawn_candidates(m:Dictionary,candidates:Array,behavior:String)->Array:
 if m.is_empty() or candidates.is_empty():return candidates
 var best=-1
 for p in candidates:best=maxi(best,microhabitat_score(m,p,behavior))
 # Choose among best available reachable cells. A missing preferred
 # feature never blocks spawning; the score ranks the native candidates.
 var preferred=candidates.filter(func(p):return microhabitat_score(m,p,behavior)==best)
 return candidates if preferred.is_empty() else preferred
static func regional_destination(behavior:String,m:Dictionary,at:Vector2i,choices:Array,player:Vector2i,pulse:int)->Vector2i:
 choices=choices.filter(func(q):return q!=player)
 if choices.is_empty():return at
 var distance=absi(at.x-player.x)+absi(at.y-player.y)
 var cadence=3 if behavior in ["shelter","receiver","audience"] else 4
 if posmod(pulse,cadence)==0:return at
 # Shy locks and redactors move away when approached; they never leave a
 # legal native path or push the player. Echoes close distance but stop short.
 if behavior in ["latch","retreat"] and distance<=3:
  var far=choices.filter(func(q):return absi(q.x-player.x)+absi(q.y-player.y)>distance)
  if far.is_empty():return at
  choices=far
 elif behavior=="echo" and distance<=6:
  if distance<=2:return at
  if posmod(pulse,3)==1:
   var near=choices.filter(func(q):return absi(q.x-player.x)+absi(q.y-player.y)<distance)
   if not near.is_empty():return near[posmod(pulse,near.size())]
 elif behavior in ["orbit","sideways","audience"] and distance<=5:
  if distance<=1:return at
  # The same grid supports only cardinal moves. Favor the least radial
  # movement; don't promise a diagonal orbit that cannot be performed.
  var closest=9999
  for p in choices:closest=mini(closest,absi(((p.x-at.x)*(player.x-at.x)+(p.y-at.y)*(player.y-at.y))))
  var lateral=choices.filter(func(q):return absi(((q.x-at.x)*(player.x-at.x)+(q.y-at.y)*(player.y-at.y)))==closest)
  if not lateral.is_empty():return lateral[posmod(pulse,lateral.size())]
 var preferred=regional_spawn_candidates(m,choices,behavior)
 return preferred[posmod(pulse,preferred.size())]
