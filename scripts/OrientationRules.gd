extends RefCounted
# Read-only evidence eligibility and validated choice. State owns persistence.
static func ready(definition:Dictionary,observations:Array)->bool:
	for id in definition.required:
		if not observations.has(id):return false
	return true
static func valid(definition:Dictionary,choice,flags:Dictionary,observations:Array)->bool:
	return choice==null or (choice is String and definition.choices.has(choice) and bool(flags.get("orientation",false)) and ready(definition,observations))
