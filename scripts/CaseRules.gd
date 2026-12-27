extends RefCounted
# Authored case projection only. State remains the durable case/flag owner.
static func main_assignment(definitions:Dictionary,flags:Dictionary)->Dictionary:
	var stages=definitions.mainStages
	for i in range(stages.size()):
		var a=stages[i]
		if not bool(flags.get(a.flag,false)):return {"title":a.title,"location":a.location,"description":a.description,"done":i,"total":stages.size()}
	return {"title":"Orientation complete","location":"Field Operations","description":"Certification awarded. Outstanding field files remain available.","done":stages.size(),"total":stages.size()}
static func ready(definition:Dictionary,records:Array)->bool:
	return definition.required.all(func(id):return records.has(id))
static func project(definition:Dictionary,records:Array,current:Dictionary)->Dictionary:
	var out=definition.duplicate(true)
	out.ready=ready(definition,records)
	out.record=current.duplicate(true);out.found=0
	for e in out.evidence:
		e.available=records.has(e.id)
		if e.available:out.found+=1
		else:e.summary="Record not yet acquired."
	return out
static func valid_record(definition:Dictionary,record:Variant,records:Array)->bool:
	if not record is Dictionary or record.size()!=2 or not ready(definition,records):return false
	if not definition.conclusions.any(func(c):return c.id==record.get("conclusion")):return false
	var n=record.get("revision")
	return (n is int or n is float) and n==int(n) and n>=1 and n<=9999
