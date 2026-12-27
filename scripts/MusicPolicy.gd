extends RefCounted
# Pure presentation policy. The canonical game state is read, never modified.
const ONE_SHOTS=["victory","acquire","manifestation","ending","return"]
const FALLBACK={
	"starter":"hq","stability":"hq","architecture":"restricted","research":"restricted",
	"revelation":"restricted","rival_theme":"hq","astral":"restricted","astral_wild":"wild",
	"intelligence":"astral","unobservable":"astral","astral_guardian":"boss","return":"restricted",
	"ending":"title"
}
static func region(map_id:String,flags:Dictionary,has_partner:bool)->String:
	match map_id:
		"reception","orientation","operations":return "hq"
		"lab":return "hq" if has_partner else "starter"
		"archive":return "research"
		"annex":return "architecture"
		"astral":return "astral"
		"thirteen":return "stability" if flags.get("resolved",false) or flags.get("sanctuaryRecovery",false) else "architecture"
		_:return "restricted"
static func resolve(running:bool,map_id:String,flags:Dictionary,has_partner:bool,battle,context:String="",prelude:bool=false)->String:
	if not running:return "title"
	if prelude and context=="rival_theme":return context
	if battle!=null:
		if map_id=="astral":return "astral_guardian" if battle.kind=="astral_guardian" else "astral_wild"
		if battle.kind=="boss":return "boss"
		return "agent" if battle.trainer else "wild"
	if not context.is_empty():return context
	return region(map_id,flags,has_partner)
static func available(key:String,available_keys:Array)->String:
	var seen=[]
	while not available_keys.has(key):
		if seen.has(key):return ""
		seen.append(key);key=FALLBACK.get(key,"")
		if key.is_empty():return ""
	return key
