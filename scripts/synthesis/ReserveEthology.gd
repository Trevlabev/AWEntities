extends RefCounted
# Stateless presentation. IDs are stable, poses derived from current occupants;
# no timers, relationships, rewards or discoveries written to State or save.
var data:Dictionary={}
# Presentation-only layout cache: social links depend on stable identities,
# home positions and zones, not time or visitor movement.
var cached_rows:Array=[]
var cached_links:Dictionary={}
var layout_rebuilds:int=0
func configure(profiles:Dictionary):
 data=profiles;cached_rows=[];cached_links={};layout_rebuilds=0
static func seed_for(id:String)->float:
 return float(abs(id.hash())%997)*0.013
func social_motif(a:String,b:String)->String:
 for p in data.get("social_pairs",[]):
  if (p.a==a and p.b==b) or (p.a==b and p.b==a):return str(p.motif)
 return ""
func social_links(rows:Array)->Dictionary:
 var candidates:Array=[]
 for i in range(rows.size()):
  for j in range(i+1,rows.size()):
   var a=rows[i]
   var b=rows[j]
   if a.zone!=b.zone or a.sid==b.sid:continue
   var distance:float=a.home.distance_to(b.home)
   if distance>68.0:continue
   var motif=social_motif(a.species,b.species)
   if motif.is_empty():continue
   var ids=[str(a.sid),str(b.sid)]
   ids.sort()
   candidates.append({"a":ids[0],"b":ids[1],"motif":motif,"distance":distance})
 candidates.sort_custom(func(a,b):
  if not is_equal_approx(a.distance,b.distance):return a.distance<b.distance
  return (a.a+"|"+a.b)<(b.a+"|"+b.b))
 var out={}
 for p in candidates:
  if out.has(p.a) or out.has(p.b):continue
  out[p.a]={"partner":p.b,"motif":p.motif}
  out[p.b]={"partner":p.a,"motif":p.motif}
 return out
func pose(row:Dictionary,t:float,visitor:Vector2,reduced:bool,link:Dictionary={})->Dictionary:
 var result={"offset":Vector2.ZERO,"rotation":0.0,"alpha":1.0,"mode":"rest","partner":""}
 if reduced:return result
 var profile=data.get("profiles",{}).get(row.species,{})
 if profile.is_empty():
  var fallback_phase=t+seed_for(row.sid)
  match row.zone:
   "autonomous":result.offset=Vector2(sin(fallback_phase*.8)*3,sin(fallback_phase*1.9)*2.1)
   "object":result.rotation=sin(fallback_phase*1.25)*.028
   _:result.offset.y=sin(fallback_phase*1.1)*4.0
  return result
 var cycle=float(profile.cycle)
 var amp=float(profile.amplitude)
 var z=fposmod((t+seed_for(row.sid))/cycle,1.0)
 var s=sin(z*TAU)
 var gate=pow(maxf(0.0,s),3.0)
 var near=clampf((70.0-row.home.distance_to(visitor))/40.0,0,1)
 var dir:Vector2=row.home.direction_to(visitor)
 var motion=str(profile.mode)
 result.mode=motion
 match motion:
  "hover":result.offset=Vector2(amp*.5*s,-amp*gate);result.rotation=.025*s
  "pulse":result.offset.y=-amp*gate;result.alpha=1.0-.05*gate
  "rock":result.rotation=.035*s;result.offset.x=amp*.35*gate
  "orbit":result.offset=Vector2(amp*s,-amp*.5*cos(z*TAU));result.rotation=.035*s
  "facet":result.rotation=.055*s;result.offset.x=amp*.3*gate
  "hop":result.offset=Vector2(amp*.5*s,-amp*gate);result.rotation=.045*s
  "sketch":result.offset=Vector2(amp*s,-amp*.4*gate);result.rotation=.06*s
  "root":result.rotation=.025*s;result.offset.y=amp*.25*gate
  "flutter":result.offset=Vector2(amp*.45*s,-amp*gate);result.rotation=.07*sin(z*TAU*3)*gate
  "hinge":result.rotation=.065*s;result.offset.x=amp*.3*gate
  "fold":result.rotation=.052*s;result.offset.x=amp*.3*gate
  "approach":result.offset=dir*amp*gate*near;result.rotation=.025*s
  "signal":result.offset.x=amp*sin(z*TAU*6)*gate;result.alpha=1.0-.10*gate
  "glow":result.offset.y=-amp*gate;result.alpha=1.0-.075*gate
  "vacancy":result.offset.x=amp*.5*s;result.alpha=1.0-.12*gate
 if not link.is_empty():
  var ids=[str(row.sid),str(link.partner)]
  ids.sort()
  var social_phase=fposmod(t+seed_for(ids[0]+ids[1]),9.0)/9.0
  var social_gate=pow(maxf(0.0,sin(social_phase*TAU)),6.0)
  if social_gate>.1:
   result.partner=str(link.partner)
   var sign=1.0 if ids[0]==row.sid else -1.0
   match str(link.motif):
    "align":result.rotation=lerpf(result.rotation,.025*sin(social_phase*TAU),.7*social_gate)
    "echo":result.offset.y+=-.85*social_gate;result.alpha-=.035*social_gate
    "approach":result.offset.x+=sign*.7*social_gate
 result.offset=Vector2(result.offset).limit_length(4.0)
 result.rotation=clampf(result.rotation,-.10,.10)
 result.alpha=clampf(result.alpha,.82,1.0)
 return result
func snapshot(rows:Array,t:float,visitor:Vector2,reduced:bool)->Dictionary:
 var links=social_links(rows) if not reduced else {}
 var poses={}
 for row in rows:poses[row.sid]=pose(row,t,visitor,reduced,links.get(row.sid,{}))
 return poses
func apply_occupants(occupants:Array,t:float,visitor:Vector2,reduced:bool,visible_world:Rect2=Rect2()):
 var rows:Array=[]
 for row in occupants:
  if not is_instance_valid(row.node):continue
  var n:Sprite2D=row.node
  rows.append({"sid":str(n.get_meta("specimen_id","")),"species":str(n.get_meta("species","")),"home":row.home,"zone":str(row.zone)})
 if rows!=cached_rows:
  cached_rows=rows.duplicate(true)
  cached_links=social_links(cached_rows);layout_rebuilds+=1
 var index=0
 for row in occupants:
  if not is_instance_valid(row.node):continue
  var n:Sprite2D=row.node
  var source=rows[index];index+=1
  # Social topology still includes offscreen partners; only drawing work
  # is culled. Home bounds include the caller's conservative safety margin.
  if visible_world.has_area() and not visible_world.has_point(row.home):continue
  var p=pose(source,t,visitor,reduced,cached_links.get(source.sid,{}))
  n.position=row.home+p.offset
  n.rotation=p.rotation
  n.modulate=Color(1,1,1,p.alpha)
  n.set_meta("ethology_mode",p.mode)
  n.set_meta("ethology_partner",p.partner)
