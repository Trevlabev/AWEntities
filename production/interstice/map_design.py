# Canonical proposed new map: geometry and logical mask share units.
WIDTH, HEIGHT = 29,23
zones={
 'autonomous':(2,3,9,10),
 'object':(19,3,26,10),
 'spatial':(2,12,9,20),
 'resonance':(19,12,26,20),
 'nexus':(10,2,18,21),
 'concourse':(2,10,26,12)
}
POINTS=[
 ('interstice-exchange',14,5,'EXCHANGE / ACTIVE PARTY','ics-exchange'),
 ('interstice-autonomous',7,9,'AUTONOMOUS HABITAT','ics-habitat-pod'),
 ('interstice-object',22,9,'OBJECT HABITAT','ics-object-plinth'),
 ('interstice-spatial',7,17,'SPATIAL HABITAT','ics-specimen-terminal'),
 ('interstice-resonance',22,17,'RESONANCE GALLERY','ics-console'),
 ('interstice-return',14,20,'RETURN ANCHOR','ics-anchor')
]
ANCHORS={'autonomous':[(3,5),(5,5),(7,5),(3,7),(5,7),(7,7)],'object':[(20,5),(22,5),(24,5),(20,7),(22,7),(24,7)],'spatial':[(3,14),(5,14),(7,14),(3,16),(5,16),(7,16)]}

WALL_CELLS={(x,y) for x in [9,19] for y in [3,4,5,7,8,9,13,14,15,17,18,19]}
SEAT_CELLS={p for anchors in ANCHORS.values() for p in anchors}
BLOCKERS=WALL_CELLS|SEAT_CELLS
def walk(x,y):
 return (x,y) not in BLOCKERS and any(x0<=x<=x1 and y0<=y<=y1 for x0,y0,x1,y1 in zones.values())
