extends RefCounted
# Pure field capability resolver. No durable authority or independent collision.
static func extra_cell(definitions:Dictionary,records:Dictionary,map_id:String,pos:Vector2i)->bool:
	for id in definitions:
		var d=definitions[id]
		if d.map!=map_id or not records.has(id):continue
		for cell in d.cells:
			if Vector2i(int(cell[0]),int(cell[1]))==pos:return true
	return false
static func compatible(data:Dictionary,d:Dictionary,party:Array)->Array:
	var out=[]
	for i in range(party.size()):
		var u=party[i]
		if int(u.hp)<=0:continue
		var e=data.entities[u.id]
		if e.affinities.any(func(a):return d.affinities.has(a)):out.append({"index":i,"id":u.id,"name":e.name})
	return out
static func valid(definitions:Dictionary,records:Variant,data:Dictionary,rituals:Dictionary,flags:Dictionary)->bool:
	if not records is Dictionary:return false
	for id in records:
		if not definitions.has(id) or not flags.get("deployed",false):return false
		var r=records[id];var d=definitions[id]
		if d.has("required_flag") and not flags.get(d.required_flag,false):return false
		if not r is Dictionary or r.size()!=2:return false
		if r.get("method")=="artifact":
			if r.get("partner")!="" or not rituals.get(d.artifact,{}).get("traced",false):return false
		elif r.get("method")=="partner":
			if not data.entities.has(r.get("partner")) or not data.entities[r.partner].affinities.any(func(a):return d.affinities.has(a)):return false
		else:return false
	return true
