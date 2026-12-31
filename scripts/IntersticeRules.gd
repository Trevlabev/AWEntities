extends RefCounted
# Pure read-only calculations. State.gd is the single mutation/persistence owner.
const MAP="interstice"
const ARRIVAL=Vector2i(12,16)
const AstralTopology=preload("res://scripts/AstralTopology.gd")
const DarkTopology=preload("res://scripts/DarkTopology.gd")
const Traversal=preload("res://scripts/TraversalRules.gd")
const LastCall=preload("res://scripts/LastCall.gd")
const Specimens=preload("res://scripts/SpecimenIdentity.gd")
const ZONES={
 "autonomous":{"name":"AUTONOMOUS HABITAT","point":"interstice-autonomous","anchors":[[3,5],[5,5],[7,5],[3,7],[5,7],[7,7]]},
 "object":{"name":"OBJECT HABITAT","point":"interstice-object","anchors":[[20,5],[22,5],[24,5],[20,7],[22,7],[24,7]]},
 "spatial":{"name":"SPATIAL HABITAT","point":"interstice-spatial","anchors":[[3,14],[5,14],[7,14],[3,16],[5,16],[7,16]]}
}
static func cleared(c:Dictionary)->bool:
 return c.get("flags",{}).get("training",false) and c.get("flags",{}).get("deployed",false) and not c.get("party",[]).is_empty()
static func origin_valid(c:Dictionary,a:Variant,data:Dictionary,trav:Dictionary)->bool:
 if not a is Dictionary or a.size()!=4 or not a.get("map") is String or a.map==MAP or not data.maps.has(a.map) or not c.get("visited",[]).has(a.map):return false
 if a.get("dir") not in ["up","down","left","right"] or not Specimens.whole(a.get("x")) or not Specimens.whole(a.get("y")):return false
 var m=data.maps[a.map];var p=Vector2i(int(a.x),int(a.y))
 if p.x>=int(m.width) or p.y>=int(m.height):return false
 if m.points.any(func(pt):return int(pt.x)==p.x and int(pt.y)==p.y) or m.doors.any(func(d):return int(d.x)==p.x and int(d.y)==p.y):return false
 if a.map=="annex" and p==Vector2i(9,6) and not c.flags.get("annexSolved",false):return false
 if str(a.map).begins_with("astral") and not c.flags.get("astralAccess",false):return false
 if str(a.map).begins_with("dark_") and not c.flags.get("darkAccess",false):return false
 return bool(m.walk[p.y*int(m.width)+p.x]) or Traversal.extra_cell(trav,c.get("traversal",{}),a.map,p) or LastCall.extra_cell(c,a.map,p) or AstralTopology.extra_cell(c,a.map,p) or DarkTopology.extra_cell(c,a.map,p) or (a.map=="guest12" and c.get("antechamber") in ["open","filed"] and p in [Vector2i(14,3),Vector2i(15,3)])
static func available(c:Dictionary,data:Dictionary,trav:Dictionary)->bool:
 if not cleared(c) or c.get("battle")!=null or c.get("directExposure",{}).get("active")!=null or c.get("vestibule",{}).get("projection")!=null or c.get("map")==MAP:return false
 # A placed postcard is a still-active physical experiment. Projection may not complete it.
 if c.get("attachmentTrial")=="placed" or c.get("recordingTrial",{}).get("stage")=="armed" or c.get("elevatorEvent",{}).get("stage")=="transit" or c.get("labIntro")=="pending":return false
 return origin_valid(c,{"map":c.map,"x":c.x,"y":c.y,"dir":c.dir},data,trav)
static func unavailable_reason(c:Dictionary,data:Dictionary,trav:Dictionary)->String:
 if c.get("party",[]).is_empty():return "Choose a compatibility partner first."
 if not c.get("flags",{}).get("training",false):return "Complete Vale’s supervised lesson to prepare for projection."
 if not c.get("flags",{}).get("deployed",false):return "Obtain field deployment clearance from Mercer in Field Operations. Then the Interstice is available from safe positions in the field."
 if c.get("battle")!=null or c.get("directExposure",{}).get("active")!=null:return "Finish the active encounter or withdraw from the ritual before projecting."
 if c.get("attachmentTrial")=="placed" or c.get("recordingTrial",{}).get("stage")=="armed" or c.get("elevatorEvent",{}).get("stage")=="transit" or c.get("labIntro")=="pending":return "Complete or safely leave the active field experiment before projecting."
 if not origin_valid(c,{"map":c.map,"x":c.x,"y":c.y,"dir":c.dir},data,trav):return "Step onto an open, safe floor tile away from a doorway or occupied interaction point, then try again."
 return "Projection is unavailable from the current relation. Your physical anchor and record are unchanged."
static func experiment(data:Dictionary,species:String)->Dictionary:
 return data.get("interstice_experiments",{}).get(species,{})
static func zone(data:Dictionary,species:String)->String:
 var profile=experiment(data,species)
 if not profile.is_empty():return profile.zone
 var e=data.entities.get(species,{})
 # Starter families stay together; other explicitly object-bound/spatial affinites follow their manifestation.
 if species in ["AWE-002","AWE-003","AWE-005","AWE-006","AWE-008","AWE-009"]:return "autonomous"
 if e.get("affinities",[]).has("Altered"):return "object"
 if e.get("affinities",[]).has("Threshold") or e.get("affinities",[]).has("Astral"):return "spatial"
 return "autonomous"
static func valid(c:Dictionary,data:Dictionary,trav:Dictionary)->bool:
 var v=c.get("vestibule",{})
 if not v is Dictionary or not v.get("unlocked") is bool or not v.get("first_visit") is bool:return false
 if v.unlocked and not cleared(c):return false
 if v.first_visit and not v.unlocked:return false
 var a=v.get("projection")
 if a==null:
  if c.map==MAP:return false
 else:
  if c.map!=MAP or not v.unlocked or not v.first_visit or c.battle!=null or c.get("directExposure",{}).get("active")!=null or not origin_valid(c,a,data,trav):return false
  var m=data.maps[MAP];var point=Vector2i(c.x,c.y)
  if point.x<0 or point.y<0 or point.x>=int(m.width) or point.y>=int(m.height) or not m.walk[point.y*int(m.width)+point.x] or m.points.any(func(p):return int(p.x)==point.x and int(p.y)==point.y):return false
 for u in c.party+c.reserve:
  if not u.get("ics") is Dictionary:return false
  var bond=0
  for record in u.ics.discoveries:
   var matched=false
   for species in data.get("interstice_experiments",{}):
    var d=experiment(data,species)
    if d.id==record and data.entities[u.id].family==data.entities[species].family:
     if not c.research.get(species,{}).get("proof",{}).get("ics_"+record,false):return false
     bond+=int(d.gain);matched=true;break
   if not matched:return false
  if int(u.ics.bond)!=bond:return false
  if bond>0 and not v.first_visit:return false
 return true
