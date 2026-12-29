extends RefCounted
static func eligible(site:Dictionary,party:Array,entities:Dictionary)->Array:
 var out=[]
 for i in range(party.size()):
  var u=party[i]
  if int(u.get("hp",0))<=0 or not entities.has(u.get("id","")):continue
  var e=entities[u.id]
  if e.affinities.any(func(a):return site.affinities.has(a)):out.append({"index":i,"id":u.id,"name":e.name})
 return out
static func can_survey(site:Dictionary,map_id:String,point:String,flags:Dictionary,party:Array,entities:Dictionary,busy:bool)->bool:
 return not busy and site.map==map_id and site.point==point and flags.get("deployed",false) and site.flags.all(func(f):return flags.get(f,false)) and not eligible(site,party,entities).is_empty()
static func survey(site:Dictionary,map_id:String,point:String,flags:Dictionary,party:Array,entities:Dictionary,busy:bool,index:int)->Dictionary:
 if not can_survey(site,map_id,point,flags,party,entities,busy):return {}
 if not eligible(site,party,entities).any(func(u):return u.index==index):return {}
 return {"id":site.id,"species":party[index].id,"finding":site.finding,"capability":site.capability}
