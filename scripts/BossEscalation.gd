extends RefCounted
# Fixed authored chapter bosses: one meaningful second form, not another
# arbitrary entity. Existing evidence-based alternate resolutions remain valid.
const Growth=preload("res://scripts/EntityProgression.gd")
const PROFILES={
 "boss":{"id":"AWE-064","level":8,"hp":50,"reborn_level":9,"reborn_hp":42,"name":"CHANNEL ZERO","first":"PRESERVATION","second":"CARRIER INVERSION","cue":"Memetic","line":"The room shudders. The carrier has broken apart, but the borrowed voices are gathering into a second signal."},
 "astral_guardian":{"id":"AWE-110","level":10,"hp":60,"reborn_level":12,"reborn_hp":54,"name":"PHANTAXIS","first":"UNSEEN ANGLE","second":"THE IMPOSSIBLE WITNESS","cue":"Astral","line":"The reflection fractures. Its pieces orbit a new center; Phantaxis is no longer confined to one observed angle."},
 "dark_guardian":{"id":"AWE-039","level":13,"hp":72,"reborn_level":15,"reborn_hp":64,"name":"BROADCASTOR","first":"THE LAST TRAIN","second":"TERMINAL TRANSMISSION","cue":"Memetic","line":"The last horn falls silent. From the dead speakers a second transmission swells; Broadcastor unfolds around the station's final call."}
}
static func profile(b:Dictionary)->Dictionary:
 var p=PROFILES.get(str(b.get("kind","")),{})
 return p if not p.is_empty() and b.get("enemy",{}).get("id")==p.id else {}
static func header(b:Dictionary)->String:
 var p=profile(b)
 if p.is_empty():return ""
 return p.name+" / "+("PHASE 1/2 · "+p.first if int(b.phase)==1 else "PHASE 2/2 · "+p.second)
static func intent(data:Dictionary,b:Dictionary)->Dictionary:
 var p=profile(b)
 if p.is_empty() or not b.get("escalation",false) or int(b.phase)!=2:return {}
 var turn=int(b.turn);var affinity=data.entities[b.enemy.id].affinities[0];var move=str(data.primary.get(affinity,"Strike"))
 var signature=Growth.signature(data,str(b.enemy.id))
 if (b.charging or turn%3==0) and not signature.is_empty() and int(b.enemy.pp.get(signature,data.moves[signature].get("pp",10)))>0:move=signature
 if int(b.enemy.pp.get(move,data.moves[move].get("pp",99)))<=0:move="Strike"
 if b.charging:return {"kind":"surge","move":move,"caption":p.second+" / SURGE · "+move.to_upper()}
 # Once its surge is interrupted, an experienced manifestation won't keep
 # winding up into the same suppression. It makes a clearly telegraphed
 # direct attack instead. Existing suppression still prevents wards,
 # reconstruction and interruption-sensitive charges.
 var st=b.get("status",{})
 if int(st.get("suppression",0))>0 or (bool(b.get("recent_repeat",false)) and str(b.get("last",""))=="Disrupt"):
  if not signature.is_empty() and data.moves.has(signature) and int(data.moves[signature].get("power",0))>0 and int(b.enemy.pp.get(signature,0))>0:move=signature
  var answer={"boss":"DIRECT CARRIER","astral_guardian":"CLOSE ANGLE","dark_guardian":"BACKUP TRANSMISSION"}.get(str(b.kind),"DIRECT RESPONSE")
  return {"kind":"attack","move":move,"caption":answer+" · "+move.to_upper()}

 if b.kind=="astral_guardian":
  if turn%4==0:return {"kind":"ward","move":"","caption":"MIRROR WARD · Suppress or pierce"}
  if turn%4==2:return {"kind":"charge","move":"","caption":"ORBITAL CONVERGENCE · Brace or disrupt"}
 elif b.kind=="dark_guardian":
  if turn%4==0:return {"kind":"reframe","move":"","caption":"FALSE DEPARTURE · Observe the actual signal"}
  if turn%4==2:return {"kind":"charge","move":"","caption":"FINAL TRANSMISSION · Brace or disrupt"}
 elif turn%3==0 and b.enemy.hp<b.enemy.maxHp-8:return {"kind":"recover","move":"","caption":"RECONSTRUCT THE SIGNAL · Suppress"}
 return {"kind":"attack","move":move,"caption":p.second+" / "+move.to_upper()}
