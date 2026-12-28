"""Authored scenic silhouettes; every object anchor is in a blocked cell."""
import json,hashlib
from pathlib import Path
r=Path(__file__).resolve().parents[1];o=r/'assets/world/dressing'
new={
'street-lantern':'<path d="M61 125V12H97" stroke="#303a3e" stroke-width="8" fill="none"/><path d="M82 13H110L115 29H77Z" fill="#655b47" stroke="#ac996c" stroke-width="3"/><path d="M82 28H110L106 43H86Z" fill="#e0ba70"/><path d="M43 126H79" stroke="#535958" stroke-width="6"/>',
'station-seat':'<path d="M7 29H121V71H7Z" fill="#493c30" stroke="#947653" stroke-width="4"/><path d="M13 37H115M13 48H115M13 60H115" stroke="#886c4e" stroke-width="3"/><path d="M4 75H124L109 94H19Z" fill="#866b4c" stroke="#403a33" stroke-width="4"/><path d="M23 94V123M105 94V123" stroke="#73766d" stroke-width="8"/>',
'station-train':'<rect x="2" y="12" width="124" height="102" rx="11" fill="#3e464a" stroke="#8b8d7e" stroke-width="4"/><path d="M3 88H125" stroke="#9e7453" stroke-width="6"/><rect x="9" y="35" width="30" height="36" rx="3" fill="#212c35" stroke="#b8a279" stroke-width="3"/><rect x="47" y="35" width="30" height="36" rx="3" fill="#938054" stroke="#b8a279" stroke-width="3"/><rect x="85" y="23" width="29" height="79" fill="#29343a" stroke="#a1977d" stroke-width="3"/><path d="M17 117H39M92 117H115" stroke="#21272a" stroke-width="12"/>',
'street-shop':'<path d="M8 27 64 4 120 27V120H8Z" fill="#413b37" stroke="#6b6055" stroke-width="4"/><path d="M7 32H121V44H7Z" fill="#65564a"/><path d="M9 55H119M9 68H119M9 82H119M9 97H119" stroke="#655a50" stroke-width="2"/><rect x="19" y="54" width="34" height="39" fill="#21313c" stroke="#a08a63" stroke-width="3"/><rect x="73" y="54" width="33" height="39" fill="#856b3f" stroke="#aa8d62" stroke-width="3"/><path d="M13 97H115" stroke="#84705d" stroke-width="5"/><rect x="55" y="75" width="19" height="45" fill="#151e26"/>',
'astral-marker':'<path d="M64 5 91 38 81 97 64 124 47 97 37 38Z" fill="#666e6a" stroke="#c3ab73" stroke-width="4"/><path d="M64 5V124L91 38Z" fill="#363d3e"/><path d="M64 32 76 54 64 76 52 54Z" fill="#e5d29b"/>',
'expedition-pillar':'<path d="M28 119V11H100V119Z" fill="#3b5051" stroke="#7d8780" stroke-width="4"/><rect x="37" y="21" width="54" height="37" fill="#17292d"/><path d="M43 41 54 50 67 33 78 43" stroke="#99bb9e" stroke-width="3" fill="none"/><rect x="42" y="76" width="44" height="31" fill="#60716d"/><circle cx="64" cy="92" r="7" fill="#d1b578"/>'
}
for name,s in new.items():(o/(name+'.svg')).write_text('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">'+s+'</svg>')
p=r/'data/world-art-direction.json';j=json.loads(p.read_text());m=json.loads((r/'data/reference.json').read_text())['maps']
d={
'expedition':[['expedition-pillar',3,3,64],['expedition-pillar',9,3,58],['expedition-pillar',15,3,58],['expedition-pillar',21,3,64]],
'astral_approach':[['astral-marker',11,5,43],['astral-marker',20,5,43],['astral-marker',1,17,44],['astral-marker',31,17,44]],
'astral_vault':[['astral-marker',9,4,51],['astral-marker',20,4,51],['astral-marker',8,12,51],['astral-marker',21,12,51]],
'dark_street':[['street-shop',7,5,104],['street-shop',26,5,104],['street-lantern',3,11,65],['street-lantern',31,14,65],['street-shop',9,19,110],['street-shop',25,19,110]],
'dark_station':[['station-seat',7,5,60],['station-seat',22,5,60],['station-seat',6,11,60],['station-seat',23,11,60]],
'dark_platform':[['station-train',6,5,126],['station-train',11,5,126],['station-train',16,5,126],['station-train',21,5,126],['street-lantern',4,10,54],['street-lantern',28,10,54]]
}
for k,v in d.items():
 for a,x,y,size in v:assert not m[k]['walk'][y*m[k]['width']+x],(k,a,x,y)
 j[k]['dressing']=v
p.write_text(json.dumps(j,indent=2)+'\n')
p=r/'data/realm-art-manifest.json';j=json.loads(p.read_text())
for name in new:
 f=o/(name+'.svg');j['runtime'][str(f.relative_to(r))]=hashlib.sha256(f.read_bytes()).hexdigest()
p.write_text(json.dumps(j,indent=2)+'\n')
