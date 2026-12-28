extends RefCounted
# Uses the existing canonical observation ledger. These are voluntary actions,
# not a second inventory, reward authority, or new required investigation.
const ORDER=["inez","cal","noor"]
static func key(id:String,stage:String)->String:return "aftercare-"+id+"-"+stage
static func stage(g:Dictionary,id:String)->int:
	for n in [3,2,1]:
		if g.observations.has(key(id,["request","action","close"][n-1])):return n
	return 0
static func register_records(data:Dictionary,definitions:Dictionary):
	for id in ORDER:
		var d=definitions[id]
		for s in ["request","action","close"]:
			var location=d.room if s=="action" else d.recipient_map if s=="close" else "thirteen"
			var point=d.point if s=="action" else d.recipient if s=="close" else d.witness
			var loc=data.maps[location].points.filter(func(p):return p.id==point)[0]
			var k=key(id,s)
			var title=d.label+" / "+{"request":"Requested by guest","action":"Guest’s request carried out","close":"Returned to guest" if id=="inez" else "Guest informed" if id=="cal" else "Gift delivered"}[s]
			data.environmentStories[k]={"id":k,"map":location,"x":loc.x,"y":loc.y,"title":title,"asset":d.asset,"text":d.action if s=="action" else d.request[-1] if s=="request" else d.return[-1]}
static func valid(g:Dictionary,definitions:Dictionary)->bool:
	for id in ORDER:
		var n=stage(g,id)
		if n==0:continue
		var d=definitions[id]
		if not g.flags.get("resolved",false) or not g.flags.get("spoke",false) or not g.visited.has("thirteen"):return false
		for i in range(n):
			if g.observations.count(key(id,["request","action","close"][i]))!=1:return false
		if n>=2 and not g.visited.has(d.room):return false
		if n>=3 and not g.visited.has(d.recipient_map):return false
	return true
static func active(g:Dictionary,definitions:Dictionary)->Array:
	var rows=[]
	for id in ORDER:
		var n=stage(g,id);var d=definitions[id]
		if n>0:rows.append({"id":id,"stage":n,"title":d.label,"objective":d.retrieve_objective if n==1 else d.return_objective if n==2 else "Done.","asset":d.asset})
	rows.sort_custom(func(a,b):
		# Prefer the current room's task, then other open requests, then receipts.
		var score_a=0 if a.stage<3 and (g.map==definitions[a.id].room or (a.stage==2 and g.map==definitions[a.id].recipient_map)) else 1 if a.stage<3 else 2
		var score_b=0 if b.stage<3 and (g.map==definitions[b.id].room or (b.stage==2 and g.map==definitions[b.id].recipient_map)) else 1 if b.stage<3 else 2
		return ORDER.find(a.id)<ORDER.find(b.id) if score_a==score_b else score_a<score_b)
	return rows
static func objective(g:Dictionary,definitions:Dictionary)->String:
	if not g.flags.get("resolved",false):return ""
	if g.map not in ["motel","hall","guest04","guest08","guest12","thirteen"]:return ""
	for id in ORDER:
		var d=definitions[id];var n=stage(g,id)
		if g.map==d.room and n in [1,2]:return d.retrieve_objective if n==1 else d.return_objective
		if g.map==d.recipient_map and n==2:return d.return_objective
	if g.map=="thirteen" and ORDER.any(func(id):return stage(g,id)==0):return "Speak to the other guests before leaving, if you wish."
	# Finish the remaining room actions while already in the corridor.
	for row in active(g,definitions):
		if row.stage==1:return row.objective
	for row in active(g,definitions):
		if row.stage==2:return row.objective
	if g.map=="thirteen":return "Talk to the guests, or return west to Field Operations."
	if g.map=="motel":return "Return west to Field Operations for certification."
	if g.map=="hall":return "The rooms are safe. Return west for certification."
	return "The room is quiet. Return to the guest corridor."
