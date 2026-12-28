extends RefCounted
# Recovered from verified private 0.8 core.mjs, adapted to modern native State.
const MODES={
	"Narrative":"Gentler incoming damage; all protocols and rewards preserved.",
	"Standard":"Balanced encounters. Read the phenomenon and find its binding opening.",
	"Operational":"Telegraphed wards, reconstruction and more frequent carrier charges.",
	"Critical":"Operational tactics plus announced adaptive counterplay against repeated attacks."
}
static func advanced(b:Dictionary)->bool:
	return str(b.get("difficulty","Standard")) in ["Operational","Critical"] and b.kind!="training"
static func incoming_scale(b:Dictionary)->float:return .75 if b.get("difficulty","Standard")=="Narrative" else 1.0
static func profile(affinity:String)->String:
	if affinity in ["Memetic","Altered"]:return "carrier"
	if affinity in ["Threshold","Patterned","Astral"]:return "threshold"
	if affinity=="Darkness":return "night"
	if affinity=="Mold":return "mold"
	return ""
static func intent(data:Dictionary,b:Dictionary)->Dictionary:
	if not advanced(b):return {}
	var e=data.entities[b.enemy.id];var first=str(e.affinities[0]);var group=profile(first)
	var step=int(b.turn)%4;var primary=str(data.primary.get(first,"Strike"))
	if b.charging:return {"kind":"surge","move":primary,"caption":"SURGE / "+primary.to_upper(),"factor":1.7}
	# The forecast is constructed from already committed history. State captures
	# it before an action; the current selection cannot cause a surprise counter.
	if b.difficulty=="Critical" and step==1 and b.get("recent_repeat",false) and int(b.status.enemy_guard)==0 and int(b.status.suppression)==0:
		return {"kind":"ward","move":"","caption":"ADAPTIVE WARD / vary your tactics","factor":0.0}
	if group.is_empty():return {}
	if (group=="carrier" and step==0) or (group=="threshold" and step==2) or (group in ["night","mold"] and step==1):
		return {"kind":"charge","move":"","caption":"GATHER RESONANCE / "+group.to_upper(),"factor":0.0}
	if group=="threshold" and step==0:
		return {"kind":"ward","move":"","caption":"THRESHOLD WARD / suppress or pierce","factor":0.0}
	if group in ["carrier","mold"] and step==3 and b.enemy.hp<b.enemy.maxHp:
		return {"kind":"recover","move":"","caption":"RECONSTRUCTION / interrupt with suppression","factor":0.0}
	if group=="night" and step==3:return {"kind":"pounce","move":primary,"caption":"PURSUIT / guard or change affinity","factor":1.3}
	if group=="night" and step==0:return {"kind":"test","move":"Strike","caption":"TESTING STRIKE","factor":.75}
	return {"kind":"attack","move":primary,"caption":"ATTACK / "+primary.to_upper(),"factor":1.0}
