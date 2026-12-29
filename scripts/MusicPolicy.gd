extends RefCounted
# Pure presentation policy. The canonical game state is read, never modified.
const ONE_SHOTS=["victory","acquire","manifestation","ending","return","channel_zero_reveal","phantaxis_reveal","broadcastor_reveal"]
const FALLBACK={
	"starter":"hq","stability":"hq","architecture":"restricted","research":"restricted",
	"revelation":"restricted","rival_theme":"hq","astral":"restricted","astral_wild":"wild",
	"intelligence":"astral","unobservable":"astral","astral_guardian":"boss","return":"restricted",
	"channel_zero_battle":"boss","phantaxis_battle":"astral_guardian","broadcastor_battle":"boss",
	"ending":"title","direct_exposure":"restricted","interstice":"research"
}
static func region(map_id:String,flags:Dictionary,has_partner:bool)->String:
	match map_id:
		"interstice":return "interstice"
		"reception","orientation","operations","expedition":return "hq"
		"lab":return "hq" if has_partner else "starter"
		"archive":return "research"
		"annex":return "architecture"
		"astral","astral_approach","astral_archive","astral_gallery","astral_tribunal":return "astral"
		"astral_vault":return "intelligence"
		"dark_street","dark_station","dark_platform","dark_lost_property","dark_underpass","dark_signal_house":return "revelation"
		"thirteen":return "stability" if flags.get("resolved",false) or flags.get("sanctuaryRecovery",false) else "architecture"
		_:return "restricted"
static func resolve(running:bool,map_id:String,flags:Dictionary,has_partner:bool,battle,context:String="",prelude:bool=false)->String:
	if not running:return "title"
	if prelude and context=="rival_theme":return context
	if battle!=null:
		if battle.enemy.id=="AWE-064" and battle.kind=="boss":return "channel_zero_battle"
		if battle.enemy.id=="AWE-110" and battle.kind=="astral_guardian":return "phantaxis_battle"
		if battle.enemy.id=="AWE-039" and battle.kind=="dark_guardian":return "broadcastor_battle"
		if map_id.begins_with("astral"):return "astral_guardian" if battle.kind=="astral_guardian" else "astral_wild"
		if battle.kind in ["boss","dark_guardian","last_call"]:return "boss"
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
