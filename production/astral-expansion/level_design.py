"""Canonical floor masks, native interaction coordinates and rendering registration.
All coordinates refer to actual Godot tiles. Point/door cells must be walkable.
No decorative geometry modifies admission."""
def rect(x0,y0,x1,y1):
 return {(x,y) for y in range(y0,y1+1) for x in range(x0,x1+1)}
def ellipse(cx,cy,rx,ry):
 return {(x,y) for y in range(int(cy-ry)-1,int(cy+ry)+2) for x in range(int(cx-rx)-1,int(cx+rx)+2) if ((x-cx)/rx)**2+((y-cy)/ry)**2<=1}
def point(id,x,y,label,asset,kind='story',entity=None):
 p={'id':id,'x':x,'y':y,'label':label,'kind':kind,'asset':asset}
 if entity:p['entity']=entity
 return p
def door(x,y,to,tx,ty,label,gate=None):
 d={'x':x,'y':y,'to':to,'tx':tx,'ty':ty,'label':label,'created_with':'liminal-ii-astral'}
 if gate:d['gate']=gate
 return d
# Broad two-leaf archive, separate lower and upper promenades, clear voids.
A=36,25
arc=(rect(15,18,20,23)|rect(7,16,28,18)|rect(4,11,13,17)|rect(22,11,31,17)|rect(15,7,20,17)|rect(7,5,28,8)|rect(7,8,10,11)|rect(25,8,28,11)|rect(15,3,20,5)|rect(4,13,6,15)|rect(29,13,31,15))
# Split gallery: two physical anchor views on west deck, four missing cells to east deck.
G=36,26
gallery=(rect(5,18,13,23)|rect(4,11,14,18)|rect(6,6,14,11)|rect(9,3,14,6)|rect(19,8,30,17)|rect(22,4,31,8)|rect(26,2,29,4)|rect(22,17,27,20)|rect(19,12,20,14))
GALLERY_BRIDGE=[(15,12),(16,12),(17,12),(18,12)]
# Tribunal amphitheatre: concentric contour, side evidence alcoves, raised central approach.
T=38,27
trib=(ellipse(18.5,12,13,9)|rect(15,17,22,24)|rect(15,3,22,6)|rect(17,2,20,3)|rect(4,11,8,16)|rect(29,11,33,16))
MAPS={
 'astral_archive':{'size':A,'walk':arc,'name':'Astral Plane / Archive of Positions','title':'Compare the two return records.','floor':'astral-archive','ink':'#ccb78b','battle':'astral','doors':[door(17,23,'astral',18,3,'THE CROSSING'),door(17,3,'astral_gallery',9,22,'OBSERVATION GALLERY','astralArchiveFiled')],'points':[
   point('archive-origin',8,13,'ORIGINAL DEPARTURE RECORD','astral-position-archive'),
   point('archive-substituted',27,13,'SUBSTITUTED DESTINATION','astral-position-archive'),
   point('archive-repeat',8,6,'REPEAT RECORD / OPTIONAL','astral-transcript'),
   point('archive-correlator',18,9,'CORRELATION DESK','astral-relation-console-painterly','terminal'),
   point('archive-wild109',25,6,'GLIMPH','AWE-109-front','wild','AWE-109')],
   'void':[['expedition-folded-stair',3,4,110],['expedition-observatory',32,4,118],['expedition-terraced-ring',2,21,102],['expedition-fractured-sculpture',33,21,104]],
   'pools':[(8,13),(27,13),(18,9)]},
 'astral_gallery':{'size':G,'walk':gallery,'name':'Astral Plane / Observation Gallery','title':'Compare near and far reflections.','floor':'astral-gallery','ink':'#b7cdbf','battle':'astral','doors':[door(9,23,'astral_archive',17,4,'ARCHIVE OF POSITIONS'),door(27,2,'astral_tribunal',18,23,'TRIBUNAL APPROACH','astralGalleryWitness')],'points':[
   point('gallery-near',7,18,'NEAR OBSERVATION LENS','astral-lens-near','story'),
   point('gallery-far',10,8,'FAR OBSERVATION LENS','astral-lens-far','story'),
   point('gallery-alignment',13,12,'CONVERGENCE CONTROL','astral-relation-console-painterly','terminal'),
   point('gallery-echo',25,7,'JUNE’S RETAINED IMAGE','map-june','npc'),
   point('gallery-extra',24,19,'UNBOUND REFLECTION','astral-transcript'),
   point('gallery-wild24',26,14,'PORTALLAX','AWE-024-front','wild','AWE-024')],
   'void':[['expedition-observatory',2,5,120],['expedition-terraced-ring',31,22,115],['expedition-folded-stair',25,23,105],['expedition-fractured-sculpture',33,5,110]],
   'pools':[(7,18),(10,8),(25,7)]},
 'astral_tribunal':{'size':T,'walk':trib,'name':'Astral Plane / The Uncounted','title':'Challenge the voice’s claim with the independent records.','floor':'astral-tribunal','ink':'#d1b279','battle':'astral','doors':[door(18,24,'astral_gallery',27,3,'OBSERVATION GALLERY'),door(18,2,'astral_vault',17,17,'THE HEART','astralCrown')],'points':[
   point('tribunal-voice',18,19,'THE UNCOUNTED / VOICE','astral-witness-pillar','terminal'),
   point('tribunal-left',7,14,'RETURN MARK / ORIGIN','astral-position-archive','story'),
   point('tribunal-right',30,14,'RETURN MARK / DESTINATION','astral-position-archive','story'),
   point('tribunal-choice',18,13,'HOLD BOTH POSITIONS','astral-plinth-real','terminal'),
   point('tribunal-guardian',18,6,'PHANTAXIS / UNSEEN ANGLE','AWE-110-front','terminal'),
   point('tribunal-wild109',25,17,'GLIMPH','AWE-109-front','wild','AWE-109')],
   'void':[['expedition-folded-stair',3,4,125],['expedition-terraced-ring',34,4,118],['expedition-observatory',3,23,112],['expedition-fractured-sculpture',34,23,118]],
   'pools':[(7,14),(30,14),(18,8)]}
}
# New native gateways occupy distinct boundary cells, preserving legacy traversals.
CROSSING_DOOR=door(18,2,'astral_archive',17,22,'ARCHIVE OF POSITIONS','astralArchiveOpen')
HEART_DOOR=door(17,18,'astral_tribunal',18,3,'THE UNCOUNTED','astralTribunalReturn')
RECORDS={
 'archive-origin':('astral_archive','ORIGINAL RETURN RECORD','The original Directorate test was to return June to the Compatibility Lab. The departure number, J-00, is intact. The return location is not a station.'),
 'archive-substituted':('astral_archive','SUBSTITUTED RETURN RECORD','The same departure number, J-00, appears here. The return destination has changed: a platform numbered III, at 11:17. Someone or something altered the relation.'),
 'archive-repeat':('astral_archive','A REPEATED ENTRY','A second record has your departure number but no arrival. It may be a retained possibility, not a prediction. Do not erase it.'),
 'gallery-near':('astral_gallery','NEAR OBSERVATION','At this angle, the image of June appears beside the brass lens. The image moves with the lens, not with you. The near reflection marks the left side of the missing span.'),
 'gallery-far':('astral_gallery','FAR OBSERVATION','The same image appears here, with the opposite alignment. Two observations of the same instant are not two people. The far mark aligns with the right side of the span.'),
 'gallery-echo':('astral_gallery','JUNE’S RETAINED IMAGE','The image of June reaches toward an empty doorway. The voice repeats her first word every time. She is not standing here; the destination record points to where she may be.'),
 'gallery-extra':('astral_gallery','UNBOUND REFLECTION','A reflected doorway hangs over the void without a corresponding entrance. An open image alone does not make a path.'),
 'tribunal-voice':('astral_tribunal','THE UNCOUNTED SPEAKS','The enormous instrument answers in a voice like several rooms speaking at once: “One departure. One arrival. The excess record must be surrendered.” It has not proven that rule.'),
 'tribunal-left':('astral_tribunal','ORIGIN MARK','The lab address is still carved at the origin marker. It did not disappear when the station was written in the archive.'),
 'tribunal-right':('astral_tribunal','DESTINATION MARK','The station address is recorded separately. It is possible for a route to retain its origin while admitting a different destination.')
}
