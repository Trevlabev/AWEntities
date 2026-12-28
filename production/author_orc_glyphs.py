"""Original first-party geometric ORC masters. Run from project root.
SVG masters are runtime assets; contact sheets and raster derivatives are production review assets.
"""
from pathlib import Path
import json, re, subprocess, hashlib
from PIL import Image, ImageDraw, ImageFont
from io import BytesIO

# Deliberate geometry, not copied pictograms. All cutouts are true negative space.
records=[
("Memetic","The Replicating Thought","Existence through information transmission.","Adaptation, replication and cognitive disruption.","Propagation, duplication and informational echoes.","C14FBA","67286F","F5B6E8",'<g fill="none" stroke="{p}" stroke-width="5" stroke-linejoin="miter"><path d="M7 21 16 12 25 21 18 28 M22 36 31 27 40 36 33 43 M37 51 46 42 55 51 48 58"/></g>'),
("Patterned","The Recursive Lattice","Existence through mathematical order.","Sequencing, precision and structural exploitation.","Tessellation and synchronized geometric construction.","438DC5","203E70","B8E2FF",'<g fill="none" stroke="{p}" stroke-width="3.7"><path d="M8 8H56V56H8Z M18 18H46V46H18Z M28 28H36V36H28Z"/><path d="M32 8V18 M46 32H56 M32 46V56 M8 32H18" stroke="{a}"/></g>'),
("Astral","The Higher Projection","Existence beyond ordinary physical geometry.","Metaphysical resonance and defensive control.","Suspended geometry, golden fractures and dimensional realignment.","CDA44E","28252F","FFF0C2",'<g fill="none" stroke="{p}" stroke-width="3.5" stroke-linejoin="miter"><path d="M32 5 52 22 48 43 32 59 16 43 12 22Z M32 5 24 21 M32 59 40 43 M12 22 24 21 M52 22 40 21 M16 43 24 43 M48 43 40 43"/><path d="M32 21 41 32 32 43 23 32Z" fill="{a}" stroke="none"/></g>'),
("Darkness","The Occluded Presence","Existence through concealment and suppressed observation.","Ambush, concealment and disruption.","Localized occlusion and expanding negative space.","655079","211A30","A397BD",'<path fill="{p}" d="M47 10A25 25 0 1 0 52 48L39 38 29 43 20 33 36 19 38 13Z"/><path fill="{a}" d="M51 17 57 26 52 38 45 30Z"/>'),
("Light","The Revealing Aperture","Existence through revelation.","Exposure, precision and counter-suppression.","Expanding apertures and revealed contours.","F5E9B1","F9FBF4","D5CA71",'<path fill="{p}" d="M32 20 44 32 32 44 20 32Z M32 5 36 16 28 16Z M59 32 48 36 48 28Z M32 59 28 48 36 48Z M5 32 16 28 16 36Z"/><path fill="{a}" d="M32 26 38 32 32 38 26 32Z"/>'),
("Art","The Living Gesture","Existence through intentional creative expression.","Improvisation, transformation and technique modification.","Authored gestures, ink trails and unfolding ribbons.","E76579","F3B56B","852C50",'<path fill="none" stroke="{p}" stroke-width="4.5" d="M40 9H9V55H48V39"/><path fill="{s}" d="M18 41C24 15 44 21 49 5L56 10C53 30 35 23 31 41 27 54 17 51 13 48 17 48 17 45 18 41Z"/>'),
("Telekinetic","The Force Convergence","Existence through noncontact physical force.","Momentum, interruption and force manipulation.","Acceleration, suspension and compressed force.","4268ED","253B91","A9BCFF",'<path fill="{p}" d="M6 12 22 32 6 52 6 42 14 32 6 22Z M58 12 42 32 58 52 58 42 50 32 58 22Z"/><path fill="{a}" d="M32 24 39 32 32 40 25 32Z"/>'),
("Mold","The Living Colony","Existence through biological assimilation and distributed growth.","Attrition, regeneration and colonization.","Spreading filaments, spores and branching.","94B83E","3B592D","D7E79A",'<path fill="none" stroke="{p}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round" d="M31 56V38Q31 31 20 26L12 21 M31 39Q41 34 49 23 M31 32V13"/><g fill="{p}"><circle cx="12" cy="18" r="7"/><circle cx="31" cy="11" r="7"/><circle cx="51" cy="19" r="7"/></g><path fill="none" stroke="{a}" stroke-width="3" stroke-linecap="round" d="M31 48 17 43 M34 45 46 45"/>'),
("Threshold","The Impossible Door","Existence between distinguishable states or locations.","Switching, passage and interception.","Opening seams, folding architecture and transitions.","28B7AA","175A60","B4F4E8",'<g fill="none" stroke="{p}" stroke-width="4.5"><path d="M8 55V8H56V55 M19 55V19H45V55"/><path d="M31 55V30H41" stroke="{a}"/></g><path fill="{a}" d="M25 55H40L46 59H19Z"/>'),
("Temporal","The Displaced Instant","Existence through chronology and causality.","Timing, initiative and delayed effects.","Staggered afterimages and delayed event echoes.","91B5C9","455E7A","E0F1F7",'<g fill="none" stroke="{p}" stroke-width="4.3" stroke-linecap="square"><path d="M41 9A23 23 0 1 0 55 39 M43 56A27 27 0 0 0 59 24"/><path d="M25 17V32L41 41" stroke="{a}"/><path d="M38 14V26L49 33"/></g>'),
("Altered","The Transformed Artifact","Existence through anomalously transformed matter.","Durability, specialized properties and reactive adaptation.","Mechanical articulation and material reconstruction.","D28C45","654A39","EAD0A5",'<path fill="{p}" d="M8 10H40L28 25H8Z M8 30H28L43 56H8Z M32 29 48 10 56 19V56H49Z"/><path fill="{a}" d="M43 6 55 6 59 12 53 18Z"/>'),
("Entropy","The Dissolving Structure","Existence through degradation and irreversible dissolution.","Deterioration and anti-fortification.","Fragmentation, erosion and structural collapse.","A7664B","51403D","C4A89B",'<path fill="{p}" d="M8 9H38V20H27V31H39V43H27V55H8Z M43 13H54V24H43Z M42 33H50V41H42Z"/><path fill="{a}" d="M55 28H59V33H55Z M50 47H56V53H50Z M38 49H44V55H38Z"/>'),
("Dream","The Inner Witness","Existence through subconscious subjectivity.","Illusion, emotional states and subjective manipulation.","Fluid morphing and surreal transitions.","A58BE5","68539D","E6C9FF",'<path fill="none" stroke="{p}" stroke-width="4" stroke-linejoin="round" d="M6 32Q32 2 58 32Q32 62 6 32Z"/><path fill="none" stroke="{a}" stroke-width="4" stroke-linecap="round" d="M43 32A11 11 0 1 1 32 21C43 21 45 39 32 38 27 38 27 32 32 32"/>'),
("Paranatural","The Resonance Field","Existence through direct self-sustaining anomalous resonance.","Resonance manipulation and stabilization.","Oscillation, interference and unstable materialization.","58D49A","206B50","C1FFE0",'<path fill="none" stroke="{p}" stroke-width="4" d="M17 9H8V55H17 M47 9H56V55H47"/><path fill="none" stroke="{a}" stroke-width="4.5" stroke-linejoin="round" d="M12 32H20L26 40 33 12 39 44 45 32H52"/>'),
("Paradox","The Irreconcilable Form","Existence through mutually incompatible conditions.","Conditional rule modification and contradiction.","Conflicting trajectories and discontinuous geometry.","E44750","721E3D","F5D9E4",'<path fill="{p}" d="M32 5 58 49H47L26 13Z"/><path fill="{s}" d="M24 12 5 44 11 54 31 20Z"/><path fill="{a}" d="M14 57H59L54 50H26L34 36 29 28Z"/>'),
]
ROOT=Path(".")
out=ROOT/"assets/ui/affinities/svg";out.mkdir(parents=True,exist_ok=True)
prod=ROOT/"production/affinities";prod.mkdir(parents=True,exist_ok=True)
def rgb(s):return tuple(int(s[i:i+2],16) for i in (0,2,4))
def lum(s):
 c=[v/255 for v in rgb(s)];return sum(k*(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4) for k,v in zip((.2126,.7152,.0722),c))
def contrast(a,b):
 x,y=sorted([lum(a),lum(b)]);return (y+.05)/(x+.05)
def safe(s,b,target,white):
 c=rgb(s);dest=255 if white else 0
 for i in range(101):
  a=i/100;v=''.join(f'{round(x*(1-a)+dest*a):02X}' for x in c)
  if contrast(v,b)>=target:return v
 return 'FFFFFF' if white else '000000'
def svg(body,p,s,a):
 return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">'+body.format(p="#"+p,s="#"+s,a="#"+a)+'</svg>\n'
manifest=[]
for i,(id,name,ontology,combat,motion,p,s,a,body) in enumerate(records,1):
 base="affinity_"+id.lower()
 dark=[safe(x,'29323D',4.5,True) for x in [p,s,a]]
 light=[safe(x,'F0F2F4',4.5,False) for x in [p,s,a]]
 variants={'color':[p,s,a],'mono':['FFFFFF']*3,'dark':dark,'light':light,'micro':[dark[0]]*3}
 paths={}
 for var,colors in variants.items():
  path=out/(base+('' if var=='color' else '_'+var)+'.svg')
  path.write_text(svg(body,*colors));paths[var]='res://'+str(path)
 manifest.append(dict(id=id,display_name=id,orc_id=f'ORC-{i:02}',symbol=name,ontology=ontology,combat_identity=combat,motion=motion,primary="#"+p,secondary="#"+s,accent="#"+a,dark_foreground="#"+dark[0],light_foreground="#"+light[0],icons=paths,accessible_label=id+" affinity",provenance="Original first-party deterministic geometry; GreenKappa Labs"))
 for var in ['color','dark','mono','light','micro']:
  path=Path(paths[var][6:]);png=prod/(base+'_'+var+'.png')
  subprocess.run(['inkscape',str(path),'--export-type=png','--export-filename='+str(png),'--export-width=256','--export-height=256'],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
  im=Image.open(png).convert('RGBA')
  if var=='color':
   for size in (16,24,32,48,64,128,256):
    dest=prod/'raster'/str(size);dest.mkdir(parents=True,exist_ok=True);im.resize((size,size),Image.Resampling.LANCZOS).save(dest/(base+'.png'))
data=json.load(open('data/reference.json'))
assert [r['id'] for r in manifest]==data['affinity']['types']
Path('data/affinity-presentation.json').write_text(json.dumps({'schema':1,'ontology':'Ontological Resonance Classification','records':manifest},indent=2)+'\n')
fontpath='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
boldpath='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
def font(n,bold=False):return ImageFont.truetype(boldpath if bold else fontpath,n)
def sheet(var,filename,bg,labels):
 w,h=1500,990;im=Image.new('RGB',(w,h),bg);d=ImageDraw.Draw(im)
 foreground='#edf0f2' if var!='light' else '#111419'
 muted='#b8c2cc' if var!='light' else '#44505a'
 d.text((66,35),"DIRECTORATE  /  ORC-01—15",fill=foreground,font=font(36,True))
 d.text((68,88),"ONTOLOGICAL RESONANCE CLASSIFICATION • "+("MONOCHROME RECOGNITION" if var=='mono' else "AFFINITY GLYPH MASTER ATLAS"),fill=muted,font=font(17))
 for i,r in enumerate(manifest):
  x=65+(i%5)*278;y=145+(i//5)*272
  icon=Image.open(prod/('affinity_'+r['id'].lower()+'_'+var+'.png')).convert('RGBA').resize((145,145),Image.Resampling.LANCZOS)
  im.paste(icon,(x+64,y+8),icon)
  d.line((x,y+163,x+250,y+163),fill='#39424a' if var!='light' else '#b9bfc4',width=1)
  if labels:
   d.text((x,y+174),r['orc_id']+'  '+r['display_name'].upper(),fill=foreground,font=font(17,True))
   d.text((x,y+202),r['symbol'],fill=muted,font=font(15))
 d.text((65,960),"GREENKAPPA LABS  /  PROJECT GENESIS   •   ORIGINAL VECTOR GEOMETRY",fill=muted,font=font(14))
 im.save(prod/filename)
sheet('dark','ORC-labeled.png','#101419',True)
sheet('mono','ORC-monochrome.png','#101419',True)
sheet('light','ORC-light.png','#F0F2F4',True)
# Unlabelled transparent exactly 5 x 3 symbols.
atlas=Image.new('RGBA',(1280,768))
for i,r in enumerate(manifest):
 item=Image.open(prod/('affinity_'+r['id'].lower()+'_color.png')).convert('RGBA')
 atlas.alpha_composite(item,((i%5)*256,(i//5)*256))
atlas.save(prod/'ORC-master-atlas.png')
# 16/24/32 actual pixels; color-blind simulation and grayscale proof generated separately.
proof=Image.new('RGB',(1000,540),'#29323D');d=ImageDraw.Draw(proof)
for i,r in enumerate(manifest):
 x=25+(i%5)*195;y=35+(i//5)*175
 im=Image.open(prod/('affinity_'+r['id'].lower()+'_dark.png')).convert('RGBA')
 for size,dx in [(16,0),(24,40),(32,90),(64,125)]:
  item=im.resize((size,size),Image.Resampling.LANCZOS);proof.paste(item,(x+dx,y+32),item)
 d.text((x,y),r['id'],fill='white',font=font(16))
proof.save(prod/'ORC-small-scale.png')
print("Generated",len(manifest),"records,",len(list(out.glob('*.svg'))),"SVGs and",len(list((prod/'raster').rglob('*.png'))),"raster exports")
