extends RefCounted
# Pure presentation policy. The canonical game state is read, never modified.
const FINITE_CONTEXT=["vestigia_crisis", "vestigia_meridian", "vestigia_method", "vestigia_tomorrow", "vestigia_memorial", "vestigia_missing", "vestigia_staff", "vestigia_vale", "vestigia_mercer", "vestigia_june","ordinary_returned"]
const ONE_SHOTS=["victory","acquire","manifestation","ending","return","channel_zero_reveal","phantaxis_reveal","broadcastor_reveal"]
const FALLBACK={
	"alder_basin":"stability",
	"starter":"hq","stability":"hq","architecture":"restricted","research":"restricted",
	"revelation":"restricted","rival_theme":"hq","astral":"restricted","astral_wild":"wild",
	"intelligence":"astral","unobservable":"astral","astral_guardian":"boss","return":"restricted",
	"channel_zero_battle":"boss","phantaxis_battle":"astral_guardian","broadcastor_battle":"boss",
	"ending":"title","direct_exposure":"restricted","interstice":"research",
	"astral_coordinates":"unobservable","astral_angles":"unobservable","dark_last_street":"revelation","dark_repeat":"dark_last_street","dark_lost_property":"stability","dark_platform_three":"revelation"
}
static func region(map_id:String,flags:Dictionary,has_partner:bool)->String:
	match map_id:
		"interstice":return "interstice"
		"reception","orientation","operations","expedition":return "hq"
		"lab":return "hq" if has_partner else "starter"
		"alder_town":return "alder_basin"
		"alder_habitat":return "alder_basin"
		"archive":return "research"
		"annex":return "architecture"
		"astral","astral_approach":return "astral"
		"astral_archive":return "astral_coordinates"
		"astral_gallery":return "astral_angles" if not flags.get("astralFiled",false) else "stability"
		"astral_tribunal","astral_vault":return "intelligence"
		"dark_street":return "dark_repeat" if int(flags.get("darkStreetLoop",0))>0 and not flags.get("darkFiled",false) else "dark_last_street"
		"dark_underpass":return "architecture"
		"dark_lost_property":return "dark_lost_property"
		"dark_station":return "restricted"
		"dark_signal_house":return "research"
		"dark_platform":return "stability" if flags.get("darkFiled",false) else "dark_platform_three"
		"thirteen":return "stability" if flags.get("resolved",false) or flags.get("sanctuaryRecovery",false) else "architecture"
		_:return "restricted"
static func resolve(running:bool,map_id:String,flags:Dictionary,has_partner:bool,battle,context:String="",prelude:bool=false)->String:
	if not running:return "title"
	if prelude and context=="rival_theme":return context
	if battle!=null:
		if battle.enemy.id=="AWE-064" and battle.kind=="boss":return "channel_zero_battle"
		if battle.enemy.id=="AWE-110" and battle.kind=="astral_guardian":return "astral_guardian" if battle.get("escalation",false) and int(battle.get("phase",1))==2 else "phantaxis_battle"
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
