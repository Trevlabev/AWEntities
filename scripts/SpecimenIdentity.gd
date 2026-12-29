extends RefCounted
# Pure VESTIBULE specimen identity helpers. State.gd owns all mutation and persistence.
# Projection and experimentation are independently validated by IntersticeRules through State.
const SCHEMA = 1
const LIMIT = 6
static func fresh() -> Dictionary:
	return {"schema":SCHEMA,"next":1,"projection":null,"first_visit":false,"unlocked":false}
static func whole(v: Variant, minimum: int = 0) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) >= minimum and float(v) <= 2147483647 and float(v) == floor(float(v))
static func assign(g: Dictionary, u: Dictionary) -> bool:
	var v: Dictionary = g.vestibule
	if u.has("specimen_id") or u.has("ics") or not whole(v.next,1) or int(v.next)>=2147483647:return false
	u["specimen_id"] = "ICS-%08d" % int(v.next)
	v["next"] = int(v.next)+1
	u["ics"] = {"bond":0,"discoveries":[]}
	return true
static func migrate(g: Dictionary) -> bool:
	# Only migrate a staged save. Existing malformed new-schema data must fail, not reset.
	if g.has("vestibule"):
		if not valid(g):return false
		g.vestibule["schema"]=SCHEMA
		g.vestibule["next"]=int(g.vestibule.next)
		var projection=g.vestibule.projection
		if projection!=null:
			if not whole(projection.get("x")) or not whole(projection.get("y")):return false
			projection.x=int(projection.x);projection.y=int(projection.y)
		for u in g.party+g.reserve:u.ics["bond"]=int(u.ics.bond)
		return true
	if not g.get("party") is Array or not g.get("reserve") is Array:return false
	for u in g.party+g.reserve:
		if not u is Dictionary or u.has("specimen_id") or u.has("ics"):return false
	g.vestibule=fresh()
	for u in g.party+g.reserve:
		if not assign(g,u):return false
	return valid(g)
static func valid(g: Dictionary) -> bool:
	if not g.get("vestibule") is Dictionary or not g.get("party") is Array or not g.get("reserve") is Array:return false
	var v: Dictionary = g.vestibule
	if v.get("schema")!=SCHEMA or not whole(v.get("next"),1) or not v.has("projection") or (v.projection!=null and not v.projection is Dictionary) or not v.get("first_visit") is bool or not v.get("unlocked") is bool:return false
	if g.party.size()>LIMIT:return false
	var seen: Dictionary = {}
	for u in g.party+g.reserve:
		if not u is Dictionary or not u.get("specimen_id") is String or not u.get("ics") is Dictionary:return false
		var sid: String = u.specimen_id
		if not sid.begins_with("ICS-") or seen.has(sid):return false
		var suffix: String = sid.trim_prefix("ICS-")
		if not suffix.is_valid_int():return false
		var n: int = int(suffix)
		if n<1 or n>=int(v.next) or sid!="ICS-%08d"%n:return false
		seen[sid]=true
		if not whole(u.ics.get("bond")) or int(u.ics.bond)>100 or not u.ics.get("discoveries") is Array:return false
		var records: Dictionary={}
		for item in u.ics.discoveries:
			if not item is String or item.is_empty() or records.has(item):return false
			records[item]=true
	return true
