"""First-party realm geography. Coordinates are the authoritative walk mask."""
from pathlib import Path
import json,copy
p=Path('data/reference.json');d=json.loads(p.read_text());maps=d['maps']
profiles_path=Path('data/world-art-direction.json');profiles=json.loads(profiles_path.read_text())
def portal(x,y,to,tx,ty,label,gate=None):
 a={'x':x,'y':y,'to':to,'tx':tx,'ty':ty,'label':label,'created_with':'convergence-023'}
 if gate:a['gate']=gate
 return a
def pt(id,x,y,label,asset,kind='story',entity=None):
 a={'id':id,'x':x,'y':y,'label':label,'asset':asset,'kind':kind,'created_with':'convergence-023'}
 if entity:a['entity']=entity
 return a
def rect(x1,y1,x2,y2):return {(x,y) for x in range(x1,x2+1) for y in range(y1,y2+1)}
def map_new(id,name,w,h,theme,walk,doors,points,objective,floor,ink,tint,lights,atmosphere='motes',battle=''):
 assert all((p['x'],p['y']) in walk for p in points),(id,[(p['id'],p['x'],p['y']) for p in points if (p['x'],p['y']) not in walk])
 for q in doors:assert (q['x'],q['y']) in walk,(id,q)
 # Existing atlas provides fallback terrain; authored floor plates are rendered atop it.
 maps[id]={'name':name,'theme':theme,'objective':objective,'doors':doors,'points':points,'width':w,'height':h,'tiles':['tile-archive-'+str((x+y)%4) for y in range(h) for x in range(w)],'walk':[(x,y) in walk for y in range(h) for x in range(w)],'obstacles':[]}
 profiles[id]={'label':'','ink':ink,'tint':tint,'walls':[],'dressing':[],'zones':[],'lights':lights,'atmosphere':atmosphere,'battle':battle,'floor':floor}
# Operations connects to a dedicated, clearly identified expedition facility.
maps['operations']['doors']=[x for x in maps['operations']['doors'] if x['to']!='expedition']+[portal(16,2,'expedition',12,12,'EXPEDITIONS','deployed')]
# The archive retains a research clue, never an entrance from the motel chain.
maps['archive']['doors']=[x for x in maps['archive']['doors'] if x['to']!='astral']
for q in maps['archive']['points']:
 if q['id']=='astral-entry':q['label']='ASTRAL EXPEDITION NOTE'
# Hub.
walk=rect(1,2,23,13)-rect(2,3,4,4)-rect(20,3,22,4)-rect(9,3,10,4)-rect(14,3,15,4)
map_new('expedition','Bureau / Expedition Chamber',25,15,'hq',walk,[portal(12,13,'operations',17,3,'FIELD OPERATIONS')],[
 pt('realm-guide',12,5,'FIELD TECHNICIAN','map-tech','npc'),pt('realm-astral',6,5,'ASTRAL PLANE','realm-astral-array','terminal'),pt('realm-dark',18,5,'THE DARK PLACE','realm-dark-array','terminal'),pt('realm-return-desk',12,10,'RETURN DESK','map-console','terminal')
],'Choose an expedition, or return south to Field Operations.','expedition','#b8c0a5','#83ada2',[[6,5],[18,5],[12,10]])
# Astral approach: bottom island, two actual branching lamp islands, and suspended bridge gap.
walk=rect(12,18,19,22)|rect(4,16,27,18)|rect(2,12,10,17)|rect(21,12,29,17)|rect(13,14,18,18)|rect(12,3,19,9)
map_new('astral_approach','Astral Plane / The Landing',32,24,'anomaly',walk,[portal(16,22,'expedition',10,12,'RETURN TETHER'),portal(16,3,'astral',15,17,'THE CROSSING','astralApproach')],[
 pt('astral-guide',13,20,'LOST RECRUIT','map-june','npc'),pt('astral-approach-west',5,14,'WEST BEACON','realm-astral-beacon','sign'),pt('astral-approach-east',26,14,'EAST BEACON','realm-astral-beacon','sign'),pt('traversal-astral-approach',13,14,'MISSING SPAN','astral-plinth','story')
],'Speak to the lost recruit. Light both beacons, then ask your partner to bridge the gap.','astral-approach','#cbb379','#d5c5ab',[[5,14],[26,14],[15,20]],'motes','astral')
# Preserve the exact inherited crossing and all original plinth/encounter cells.
maps['astral']['name']='Astral Plane / The Crossing'
maps['astral']['doors']=[portal(15,18,'expedition',10,12,'RETURN TETHER'),portal(16,2,'astral_vault',15,17,'THE HEART','astralCrown')]
for x in maps['astral']['points']:
 if x['id']=='astral-terminus':x['label']='HEART GATE'
maps['astral']['objective']='Look at the west and east plinths. Cross the north gate when they settle.'
# Distinct heart zone.
walk=rect(11,13,19,18)|rect(13,9,16,13)|rect(10,3,19,10)|rect(3,6,10,9)|rect(20,6,26,9)
map_new('astral_vault','Astral Plane / The Heart',30,20,'anomaly',walk,[portal(15,18,'astral',16,3,'THE CROSSING')],[
 pt('astral-june',10,8,'JUNE','map-june','npc'),pt('astral-fragment',23,8,'A TICKET TO STILLWATER','realm-ticket','story'),pt('astral-heart',15,5,'THE HEART','realm-astral-heart','terminal'),pt('wild109vault',22,7,'GLIMPH','AWE-109-front','wild','AWE-109')
],'Find June and the ticket. Approach the heart to open the return tether.','astral-vault','#d4c397','#b2c6b9',[[10,8],[15,5],[23,8]],'motes','astral')
# Dark Place. Distinct outdoor street, branching places with a physical station entrance.
walk=rect(4,11,29,15)|rect(12,15,21,20)|rect(5,7,28,11)|rect(15,3,18,7)|rect(4,8,6,18)|rect(28,8,30,18)
map_new('dark_street','The Dark Place / Last Street',34,22,'anomaly',walk,[portal(16,20,'expedition',14,12,'RETURN TETHER'),portal(16,3,'dark_station',15,15,'STATION','darkStreetCleared')],[
 pt('dark-phone',7,12,'RINGING TELEPHONE','map-phone','story'),pt('dark-ticket',25,10,'TICKET WINDOW','realm-dark-ticket','story'),pt('dark-june-street',16,8,'JUNE','map-june','npc'),pt('wild28dark',26,15,'WISPUP','AWE-028-front','wild','AWE-028'),pt('wild61dark',8,10,'RINGRING','AWE-061-front','wild','AWE-061')
],'Find the telephone and ticket window. Locate June and the station.','dark-street','#d4ad76','#7086a1',[[7,12],[25,10],[16,8],[16,3]],'mist','dark')
# Station lobby and boarded gate toward the final platform.
walk=rect(2,3,27,16)-rect(6,5,9,6)-rect(20,5,23,6)-rect(5,11,8,12)-rect(21,11,24,12)
map_new('dark_station','The Dark Place / The Waiting Room',30,18,'anomaly',walk,[portal(15,16,'dark_street',16,4,'LAST STREET'),portal(15,3,'dark_platform',16,17,'PLATFORM 3','darkStationCleared')],[
 pt('dark-board',9,7,'DEPARTURES BOARD','realm-departures','sign'),pt('dark-june',19,7,'JUNE','map-june','npc'),pt('dark-ticket-window',14,11,'CLOSED TICKET DESK','realm-dark-ticket','story'),pt('wild62dark',24,13,'DIALGEIST','AWE-062-front','wild','AWE-062')
],'Read the departures board, then tell June which platform is real.','dark-station','#b59b78','#817f64',[[9,7],[19,7],[15,3]],'dust','dark')
# Final platform: long isolated railway island and actual signal switch.
walk=rect(5,8,27,13)|rect(14,13,17,18)
map_new('dark_platform','The Dark Place / Platform 3',32,20,'anomaly',walk,[portal(16,18,'dark_station',15,4,'WAITING ROOM')],[
 pt('dark-speaker',16,9,'LOUDSPEAKER','realm-platform-speaker','terminal'),pt('dark-signal',25,10,'SIGNAL SWITCH','realm-signal','sign'),pt('dark-exit-note',8,10,'ABANDONED BAG','motel-suitcase','story'),pt('wild29dark',6,10,'GLOAMHOUND','AWE-029-front','wild','AWE-029')
],'Trace the loudspeaker to the signal switch. Silence it or confront the carrier.','dark-platform','#d2a06f','#697992',[[16,9],[25,10],[8,10]],'mist','dark')
# Add exact known observations to the existing journal data, preserving all historical keys.
def obs(id,mid,x,y,title,asset,text):
 d['environmentStories'][id]={'id':id,'map':mid,'x':x,'y':y,'title':title,'asset':asset,'text':text}
obs('astral-fragment','astral_vault',23,8,'A TICKET TO STILLWATER','realm-ticket','The ticket was punched at 11:17, yesterday. It has June’s call sign on the back. Nobody issued it in the Bureau.')
obs('dark-ticket-window','dark_station',14,11,'CLOSED TICKET DESK','realm-dark-ticket','A half-finished cup of coffee and a stack of blank service slips. The last slip says: platform three, 11:17. No one signed it.')
obs('dark-exit-note','dark_platform',8,10,'ABANDONED BAG','motel-suitcase','A spare jacket, a bus timetable, and a note: “I’ll call when I get home.” The bag is empty of identification.')
# Mark actual observed story facts in the same journal catalog.
obs('astral-approach-west','astral_approach',5,14,'WEST BEACON','realm-astral-beacon','The west light holds steady. The far edge of the missing span lights up.')
obs('astral-approach-east','astral_approach',26,14,'EAST BEACON','realm-astral-beacon','A second light reaches the opposite ledge. Your partner can use both lights to find the crossing.')
obs('dark-phone','dark_street',7,12,'THE TELEPHONE','map-phone','A voice on the line says platform three, 11:17. June says it sounds like Vale. The same words repeat.')
obs('dark-ticket','dark_street',25,10,'LAST TICKET','realm-dark-ticket','The only ticket in the drawer reads Platform 3, 11:17. The station has a real entrance at the north end of the street.')
obs('dark-board','dark_station',9,7,'DEPARTURES BOARD','realm-departures','Every train is listed as cancelled except Platform 3, 11:17. Its status has been stuck at BOARDING.')
obs('dark-signal','dark_platform',25,10,'SIGNAL SWITCH','realm-signal','The speaker cable is fed directly from this switch. Disconnect it here and the repeated call will stop. The illuminated exit is independent.')
p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n');profiles_path.write_text(json.dumps(profiles,indent=2,ensure_ascii=False)+'\n')
t=Path('data/traversal.json');tr=json.loads(t.read_text());tr['astral-approach-span']={'id':'astral-approach-span','map':'astral_approach','point':'traversal-astral-approach','pointX':13,'pointY':14,'title':'The Missing Span','cells':[[x,y] for y in range(10,14) for x in [15,16]],'affinities':['Memetic','Patterned','Astral','Darkness','Light','Art','Telekinetic','Mold','Threshold','Temporal','Altered','Entropy','Dream','Paranatural','Paradox'],'artifact':'clock','required_flag':'astralLamps','description':'Both lights now reach across the same gap. Let your partner follow their reflections and bring the suspended slabs into line.','partnerExplanation':'Any conscious partner can follow the lit edges; no starter is excluded.','artifactExplanation':'The Chronal Index can hold the alignment for the same interval.','success':'The two ends agree. The stone slabs settle into a real bridge. You can cross north.'};t.write_text(json.dumps(tr,indent=2,ensure_ascii=False)+'\n')
print('Authored six new zones, dedicated hub, 3 Astral zones, 3 Dark Place zones, exact mask and gates.')
