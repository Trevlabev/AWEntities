"""Explicit environmental art direction; no gameplay map edits."""
from pathlib import Path
import json
root=Path(__file__).resolve().parents[1];reference=json.loads((root/'data/reference.json').read_text())
H=['wall-window','wall-column','wall-banner','wall-window','wall-window','wall-banner','wall-column','wall-window']
L=['wall-observation','wall-conduit','wall-observation','wall-column','wall-column','wall-observation','wall-conduit','wall-observation']
M=['wall-motel','wall-motel','wall-column','wall-motel','wall-motel','wall-column','wall-motel','wall-motel']
A=['wall-archive','wall-archive','wall-column','wall-archive','wall-archive','wall-column','wall-archive','wall-archive']
C=['wall-conduit','wall-column','wall-conduit','wall-conduit','wall-conduit','wall-conduit','wall-column','wall-conduit']
# slug x y maximum display size; labels in zones are ordinary wayfinding,
# never clues, gates or mechanically meaningful state.
rows={
'reception':('PUBLIC RECEPTION','#d0b985','#9db8b0',H,'plant 1 1 36;stanchion 5 3 32;lamp 12 1 32;mail-shelf 18 1 31;wastebasket 3 10 24','CHECK IN|4 4 6 3;WAITING AREA|2 9 5 2;TRANSIT|10 6 8 1','6 4;14 4;17 9','dust',''),
'orientation':('PERSONNEL / BRIEFING','#d5aa72','#9daea2',['wall-banner','wall-column','wall-window','wall-banner','wall-banner','wall-window','wall-column','wall-banner'],'lamp 2 1 31;mail-shelf 17 1 30;plant 3 3 30;wastebasket 12 8 22','BRIEFING|7 3 6 3;ASSEMBLY|4 7 5 2;ASSEMBLY|11 7 5 2','10 3;4 7;15 7','dust',''),
'lab':('APPLIED PHENOMENA','#8bd3b6','#65b8b1',L,'transformer 2 1 30;lamp 8 1 29;transformer 18 1 29;wastebasket 7 10 22','OBSERVATION AISLE|2 7 16 1','5 4;10 4;15 4','motes',''),
'operations':('FIELD OPERATIONS','#d9ba77','#84bcae',['wall-banner','wall-observation','wall-conduit','wall-window','wall-window','wall-conduit','wall-observation','wall-banner'],'archive-cart 3 3 31;lamp 8 1 25;mail-shelf 17 1 28;transformer 11 9 26','DEPLOYMENT|7 3 6 3;SUPPORT|3 8 4 2;CERTIFICATION|13 7 4 3','10 3;4 8;15 8','motes',''),
'road':('COUNTY ACCESS','#bdb886','#8eaa9b',[],'survey-sign 0 5 31;@streetlamp 20 2 48;survey-cache 21 8 33;@utility-poles 29 9 45;@fern 6 16 29;@fallen-log 17 16 30;survey-sign 30 16 28','MILE ZERO|7 7 3 3;SURVEY CROSSING|11 13 3 3','8 8;18 6;25 18','mist',''),
'motel':('TWELVE PINES','#d4a479','#b39360',M,'lamp 2 1 31;plant 10 1 31;luggage-rack 18 1 28;radiator 7 10 27','GUEST RECEPTION|3 4 7 3;WAITING|6 9 8 2','5 3;13 4;10 10','dust',''),
'hall':('GUEST CORRIDOR','#d1a183','#b08c83',['wall-motel','wall-motel','wall-anomaly','wall-motel','wall-motel','wall-anomaly','wall-motel','wall-column'],'radiator 2 1 31;lamp 5 1 29;luggage-rack 9 4 28;wastebasket 14 10 23','GUEST WING|2 5 16 2;SERVICE ACCESS|8 2 4 2','6 4;13 7;17 6','dust',''),
'thirteen':('UNNUMBERED THRESHOLD','#e0a088','#b2758f',['wall-anomaly','wall-motel','wall-anomaly','wall-anomaly','wall-anomaly','wall-motel','wall-anomaly','wall-column'],'luggage-rack 3 3 29;lamp 6 1 30;radiator 16 1 30;lockbox 10 10 26','THRESHOLD|12 8 5 3;|3 7 4 3;|9 5 3 3','5 4;14 9;11 6','anomaly','thirteen'),
'clearing':('LOGGING CUT','#bba476','#9baa86',[],'survey-sign 2 3 30;@fern 13 7 30;survey-cache 20 8 33;@survey-station 27 9 43;@fallen-log 4 16 31','SURVEY|22 14 4 3;|4 4 3 3','5 5;15 9;24 15','mist',''),
'office':('BACK OFFICE','#c4a17d','#b29670',['wall-archive','wall-motel','wall-archive','wall-column','wall-column','wall-motel','wall-archive','wall-motel'],'mail-shelf 2 3 28;archive-cart 15 3 29;lamp 4 1 30;wastebasket 9 8 24','RECORDS|3 4 4 3;CORRESPONDENCE|13 4 4 3','5 5;10 5;15 5','dust',''),
'service':('SERVICE / MAINTENANCE','#bdab76','#829693',C,'transformer 3 3 29;radiator 14 3 30;wastebasket 9 5 24;lamp 6 1 30','SERVICE AISLE|2 6 16 1;MAINTENANCE|8 4 4 3','5 5;14 5;4 7','motes',''),
'relay':('RELAY STATION 06','#83d0b2','#65bda9',C,'transformer 3 2 29;transformer 15 2 29;lamp 6 1 29;survey-cache 15 10 29','PHASE A|2 6 5 3;PHASE B|8 6 4 3;PHASE C|13 6 5 3','4 7;10 7;16 7','motes','relay'),
'reservoir':('ABANDONED PUMP HOUSE','#a9bca5','#7baec0',C,'transformer 3 2 29;survey-cache 15 2 33;radiator 9 4 28;lamp 2 10 29','PUMP BANK|7 3 6 3;SERVICE WALK|2 6 16 1','5 4;14 4;10 8','mist','reservoir'),
'archive':('UNWRITTEN ARCHIVE','#cda775','#a79575',A,'archive-cart 2 2 30;mail-shelf 15 2 30;lamp 9 4 29;lockbox 16 10 28','CATALOGUE|4 4 4 3;RESTRICTED INDEX|13 5 4 3','5 4;14 4;16 6','dust',''),
'annex':('UNREGISTERED ANNEX','#d6b086','#9f8bb3',['wall-archive','wall-anomaly','wall-archive','wall-column','wall-column','wall-anomaly','wall-archive','wall-anomaly'],'archive-cart 2 2 27;lockbox 12 2 29;lamp 9 4 28;mail-shelf 17 3 25','|2 3 5 4;|11 3 6 4;|11 8 6 3','3 3;14 4;16 8','anomaly','annex')
}
result={}
for id,(label,ink,tint,walls,props,zones,lights,weather,arena) in rows.items():
 m=reference['maps'][id];w,h=m['width'],m['height'];dressing=[]
 for row in props.split(';'):
  name,*nums=row.split();x,y,size=map(int,nums)
  assert 0<=x<w and 0<=y<h and not m['walk'][y*w+x],(id,name,x,y)
  key=name[1:] if name.startswith('@') else 'decor-'+name
  dressing.append([key,x,y,size])
 result[id]=dict(label=label,ink=ink,tint=tint,walls=walls,dressing=dressing,zones=[[s.split('|')[0],*map(int,s.split('|')[1].split())] for s in zones.split(';')],lights=[list(map(int,v.split())) for v in lights.split(';')],atmosphere=weather,battle=arena)
# Preserve outdoor terrain transitions and water exactly; interior
# presentation may use a continuous floor plate over the editor-native tiles.
materials={'reception':'marble','orientation':'terrazzo','lab':'epoxy','operations':'terrazzo','motel':'wood','hall':'carpet','thirteen':'carpet','office':'wood','service':'archival','relay':'epoxy','reservoir':'epoxy','archive':'archival','annex':'archival'}
for id,profile in result.items():profile['floor']=materials.get(id,'')
(root/'data/world-art-direction.json').write_text(json.dumps(result,indent=2)+'\n')
print(f"{len(result)} profiles, {sum(len(p['dressing']) for p in result.values())} blocked decorative anchor placements")
