"""Native Dark Place geography: exact walk and portal coordinates.
Coordinates are exact cell references, not inferred visual collision.
"""
def rect(x0,y0,x1,y1):return {(x,y) for y in range(y0,y1+1) for x in range(x0,x1+1)}
def pt(id,x,y,label,asset,kind='story'):return dict(id=id,x=x,y=y,label=label,asset=asset,kind=kind)
def door(x,y,to,tx,ty,label,gate=None):
 d=dict(x=x,y=y,to=to,tx=tx,ty=ty,label=label,created_with="liminal-ii-dark")
 if gate:d["gate"]=gate
 return d
# A long sunken railway service route, wet pavement, adjacent stairs and a
# shadowed gap with two independent means of admission: Switch or manual lamp.
UNDERPASS_LIGHT_CELLS=[(x,14) for x in range(16,21)]+[(x,15) for x in range(16,21)]
under=rect(3,16,13,21)|rect(10,11,15,17)|rect(4,7,14,10)|rect(10,10,14,12)|rect(21,11,28,17)|rect(25,4,31,12)|rect(21,4,25,7)|rect(25,2,29,4)
signal=rect(12,16,19,23)|rect(3,11,28,16)|rect(3,5,11,11)|rect(21,5,29,11)|rect(12,7,19,12)|rect(15,3,17,7)
MAPS={
 "dark_underpass":dict(size=(35,24),name="Dark Place / The Underpass",walk=under,points=[
 pt("underpass-june",11,18,"JUNE / THE UNDERPASS","map-june","npc"),
 pt("underpass-lamp",7,8,"MANUAL SERVICE LAMP","underpass-service-lamp","terminal"),
 pt("underpass-switch",14,14,"SHADOWED WALKWAY / RETURN SWITCH","return-switch","terminal"),
 pt("underpass-chalk",27,7,"JUNE'S CHALK MARK","underpass-chalk-mark"),
 ],doors=[door(4,20,"dark_street",5,17,"LAST STREET"),door(27,2,"dark_lost_property",9,11,"LOST PROPERTY","darkUnderpassCrossed")]),
 "dark_signal_house":dict(size=(33,25),name="Dark Place / The Signal House",walk=signal,points=[
 pt("signal-june",15,20,"JUNE / SIGNAL HOUSE","map-june","npc"),
 pt("signal-speaker-circuit",7,8,"SPEAKER RELAY / FEED","signal-house-speaker-relay","terminal"),
 pt("signal-exit-circuit",25,8,"EXIT LIGHT / INDEPENDENT FEED","signal-house-exit-breaker","terminal"),
 pt("signal-patchboard",15,10,"TEST INDEPENDENT CIRCUITS","signal-house-patchboard","terminal"),
 pt("signal-dispatch-record",17,5,"DEPARTURES / FALSE RECORD","realm-ticket"),
 ],doors=[door(15,23,"dark_station",26,14,"WAITING ROOM"),door(16,3,"dark_platform",16,17,"PLATFORM THREE","darkSignalVerified")])
}
EXISTING={
 "dark_street":[door(4,17,"dark_underpass",5,20,"THE UNDERPASS","liminalLostAccess")],
 "dark_lost_property":[door(16,10,"dark_underpass",27,3,"THE UNDERPASS")],
 "dark_station":[door(27,14,"dark_signal_house",15,22,"SIGNAL HOUSE","darkStationCleared")],
 "dark_platform":[door(17,18,"dark_signal_house",16,4,"SIGNAL HOUSE","darkSignalVerified")]
}
if __name__=='__main__':
 for k,v in MAPS.items():
  w,h=v['size'];assert all(0<=x<w and 0<=y<h for x,y in v['walk'])
  for p in v['points']+v['doors']:assert (p['x'],p['y']) in v['walk'],(k,p)
 assert not set(UNDERPASS_LIGHT_CELLS)&under
 print('Validated native coordinate drafts for two connected Dark Place maps; canonical integration pending.')
