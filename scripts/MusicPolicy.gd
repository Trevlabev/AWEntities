extends RefCounted
# Pure presentation policy. The canonical game state is read, never modified.
const FINITE_CONTEXT=["wv6_architecture_existence","vestigia_crisis", "vestigia_meridian", "vestigia_method", "vestigia_tomorrow", "vestigia_memorial", "vestigia_missing", "vestigia_staff", "vestigia_vale", "vestigia_mercer", "vestigia_june","ordinary_returned","rv_cup_of_tea","rv_hypothesis","rv_borrowed_threshold","rv_wasnt_here","rv_measurement","rv_disobedience","rv_home","rv_foreign_geometry","rv_uninvited","rv_pattern","rv_two_places","rv_master_clock","rv_reconciliation","rv_frequency","rv_truths","rv_emergency","leitmotif_vale","leitmotif_mercer","leitmotif_june","leitmotif_june_absence","leitmotif_rhea","leitmotif_rao"]
const ONE_SHOTS=["victory","acquire","manifestation","ending","return","channel_zero_reveal","phantaxis_reveal","broadcastor_reveal"]
const FALLBACK={
	"vale_calculus":"rv_practice",
	"morrowcall_soloist":"rv_dead_air","morrowcall_ensemble":"morrowcall_soloist","morrowcall_consensus":"morrowcall_ensemble",
	"rv_ordinary_hours":"hq","rv_occupational_hazards":"hq","rv_administrative":"research",
	"rv_alder":"alder_basin","rv_leave_behind":"alder_basin","rv_underbrush":"alder_basin","rv_object_affection":"alder_basin",
	"rv_local_phenomena":"wild","rv_right_remain":"wild","rv_practice":"agent","rv_listening":"restricted","rv_carrier":"wild","rv_stations":"research","rv_dead_air":"boss",
	"rv_residual":"stability","rv_truths":"vestigia_crisis","rv_emergency":"boss",
	"alder_basin":"stability",
	"starter":"hq","stability":"hq","architecture":"restricted","research":"restricted",
	"revelation":"restricted","rival_theme":"hq","astral":"restricted","astral_wild":"wild",
	"intelligence":"astral","unobservable":"astral","astral_guardian":"boss","return":"restricted",
	"channel_zero_battle":"boss","phantaxis_battle":"astral_guardian","broadcastor_battle":"boss",
	"ending":"title","direct_exposure":"restricted","interstice":"research",
	"astral_coordinates":"unobservable","astral_angles":"unobservable","dark_last_street":"revelation","dark_repeat":"dark_last_street","dark_lost_property":"stability","dark_platform_three":"revelation"
}
static func region(map_id:String,flags:Dictionary,has_partner:bool)->String:
	# An active chapter has a deliberately authored regional score. Persistent
	# residue remains an exploration layer, not a permanent override.
	var ordinary=str(flags.get("ordinaryPhase","idle"))
	if ordinary in ["collecting","ready","controlled","manifested","resolved"]:
		if map_id=="operations":return "rv_ordinary_hours"
		if map_id=="orientation":return "rv_occupational_hazards"
		if map_id=="reception":return "rv_administrative"
	var alder=str(flags.get("alderPhase","idle"))
	if alder!="idle":
		if map_id in ["alder_town","alder_square"]:return "rv_alder" if alder=="closed" else "rv_leave_behind" if flags.get("alderConsent",false) else "alder_basin"
		if map_id in ["alder_habitat","alder_trail"] and alder!="closed":return "rv_underbrush"
	var dead_air=str(flags.get("deadAirPhase","idle"))
	if dead_air not in ["idle","closed"] or flags.get("relayActive",false):
		if map_id in ["broadcast_ridge","switchback_village"]:return "rv_listening"
		if map_id in ["relay_archive","relay_chamber","relay_assembly","relay06_threshold","relay_interior","relay_gorge"]:return "rv_dead_air"
		if map_id in ["broadcast_station","relay_studio"]:return "rv_stations"
		if map_id in ["relay_approach","relay_woods"]:return "rv_dead_air"
	if flags.get("interferenceResidue",false) and flags.get("interferenceAudioAvailable",false):return "rv_residual"
	match map_id:
		"interstice":return "interstice"
		"listening_gorge":return "rv_listening"
		"reception","orientation","operations","expedition":return "hq"
		"lab":return "hq" if has_partner else "starter"
		"alder_town","alder_square":return "rv_alder" if flags.get("alderPhase","")=="closed" else "rv_leave_behind" if flags.get("alderConsent",false) else "alder_basin"
		"alder_habitat","alder_trail":return "rv_underbrush"
		"broadcast_ridge","switchback_village":return "rv_listening"
		"relay_archive","relay_chamber","relay_assembly","relay06_threshold","relay_interior","relay_gorge":return "rv_dead_air"
		"relay_approach","relay_woods":return "rv_listening"
		"relay_studio":return "rv_stations"
		"broadcast_station":return "rv_stations"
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
	if prelude and context in ["rival_theme","rv_hypothesis"]:return context
	if battle!=null:
		if battle.kind=="morrowcall":return ["morrowcall_soloist","morrowcall_ensemble","morrowcall_consensus"][clampi(int(battle.phase)-1,0,2)]
		if battle.get("dead_air_chapter",false):return "rv_dead_air"
		if map_id in ["broadcast_ridge","broadcast_station"] and battle.kind=="wild":return "rv_carrier"
		if battle.get("alder_guardian",false):return "rv_right_remain"
		if map_id in ["alder_town","alder_habitat","alder_square","alder_trail"]:return "rv_local_phenomena"
		if battle.kind=="training":return "vale_calculus"
		if battle.has("trainer_trial"):return "vale_calculus" if str(battle.trainer_trial).begins_with("vale") else "agent"
		if battle.kind=="rival" and map_id=="lab" and not prelude:return "rv_practice"
		if map_id=="listening_gorge" and battle.kind=="wild" and not battle.trainer:return "rv_carrier"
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
