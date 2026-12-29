extends RefCounted
# Consume the authoritative enemy intent; never select an attack, change HP or advance a turn.
const PROFILES={"AWE-064":{"phase":"CARRIER INVERSION","kind":"boss","motif":"carrier"},"AWE-110":{"phase":"THE IMPOSSIBLE WITNESS","kind":"astral_guardian","motif":"facet"},"AWE-039":{"phase":"TERMINAL TRANSMISSION","kind":"dark_guardian","motif":"departure"}}
static func describe(b:Dictionary,intent:Dictionary)->Dictionary:
 var id=str(b.get("enemy",{}).get("id",""));var p=PROFILES.get(id,{})
 if p.is_empty() or p.kind!=b.get("kind") or int(b.get("phase",0))!=2 or intent.is_empty():return {}
 var k=str(intent.get("kind",""));var cue=""
 match k:
  "surge","charge":cue="Brace or disrupt the announced surge."
  "ward":cue="Suppress or pierce the mirror ward."
  "reframe":cue="Observe the actual signal."
  "recover":cue="Suppress the reconstruction."
  "attack":cue="Review the announced attack."
  _:return {}
 return {"title":p.phase,"motif":p.motif,"kind":k,"caption":str(intent.get("caption","")),"cue":cue}
