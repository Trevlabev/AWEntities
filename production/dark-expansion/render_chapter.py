"""Original Dark Place service architecture and prop production."""
import bpy, math, os, sys, random
from mathutils import Vector
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from level_design import MAPS
OUT=Path(os.environ.get('DARK_ART_OUT',str(Path(__file__).resolve().parent/'renders')));OUT.mkdir(parents=True,exist_ok=True)
def clear():
 bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
 for m in list(bpy.data.materials):
  if m.users==0:bpy.data.materials.remove(m)
def mat(n,c,metal=0,rough=.5,grain=0,em=0):
 m=bpy.data.materials.new(n);m.use_nodes=True;p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*c,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
 if grain:
  tex=m.node_tree.nodes.new('ShaderNodeTexNoise');tex.inputs['Scale'].default_value=12;tex.inputs['Detail'].default_value=4
  ramp=m.node_tree.nodes.new('ShaderNodeValToRGB');ramp.color_ramp.elements[0].position=.13;ramp.color_ramp.elements[0].color=(*(x*.55 for x in c),1);ramp.color_ramp.elements[1].position=.85;ramp.color_ramp.elements[1].color=(*(min(1,x*1.55+.008) for x in c),1)
  bump=m.node_tree.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=grain;bump.inputs['Distance'].default_value=.025
  m.node_tree.links.new(tex.outputs['Fac'],ramp.inputs['Fac']);m.node_tree.links.new(ramp.outputs['Color'],p.inputs['Base Color']);m.node_tree.links.new(tex.outputs['Fac'],bump.inputs['Height']);m.node_tree.links.new(bump.outputs['Normal'],p.inputs['Normal'])
 if em:p.inputs['Emission Color'].default_value=(*c,1);p.inputs['Emission Strength'].default_value=em
 return m
def box(n,loc,dim,material,bevel=.02):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object;o.name=n;o.dimensions=dim;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(material)
 if bevel:
  b=o.modifiers.new('Carved softened edges','BEVEL');b.width=bevel;b.segments=2;o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
 return o
def cyl(n,loc,r,depth,m,verts=64):
 bpy.ops.mesh.primitive_cylinder_add(vertices=verts,radius=r,depth=depth,location=loc);o=bpy.context.object;o.name=n;o.data.materials.append(m);return o
def arc(n,loc,r,w,m,a=0,b=math.tau):
 coords=[(loc[0]+math.cos(a+(b-a)*i/96)*r,loc[1]+math.sin(a+(b-a)*i/96)*r,loc[2]) for i in range(97)]
 cv=bpy.data.curves.new(n,'CURVE');cv.dimensions='3D';cv.resolution_u=1;cv.bevel_depth=w;cv.bevel_resolution=2
 spl=cv.splines.new('POLY');spl.points.add(len(coords)-1)
 for p,v in zip(spl.points,coords):p.co=(*v,1)
 ob=bpy.data.objects.new(n,cv);bpy.context.scene.collection.objects.link(ob);cv.materials.append(m);return ob
def area(n,loc,power,size,c,target=(0,0,0)):
 bpy.ops.object.light_add(type='AREA',location=loc);o=bpy.context.object;o.name=n;o.data.energy=power;o.data.size=size;o.data.color=c
 o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
def setup_render(cam,sz,res,filename,transparent=False,samples=28):
 sc=bpy.context.scene;sc.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=sz;sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=samples;sc.cycles.use_denoising=False
 sc.world.color=(.20,.20,.20);sc.render.film_transparent=transparent;sc.render.resolution_x=res[0];sc.render.resolution_y=res[1];sc.render.resolution_percentage=100
 sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA' if transparent else 'RGB'
 sc.view_settings.view_transform='AgX';sc.view_settings.exposure=-.12
 sc.render.filepath=str(OUT/filename)
 return sc
from collections import defaultdict
def floor(mid,z):
 clear();w,h=z['size'];cells=z['walk'];random.seed(mid);under=mid=='dark_underpass'
 def pos(x,y,z):return (x-w/2,h/2-y,z)
 asphalt=mat('Water-stained concrete',(.035,.043,.044),.18,.42,.42)
 asphalt2=mat('Cool repaired concrete',(.023,.032,.038),.12,.39,.34)
 asphalt3=mat('Worn station slabs',(.060,.058,.048),.1,.56,.24)
 border=mat('Weathered stone curb',(.10,.093,.076),.05,.68,.31)
 wall=mat('Glazed brick and concrete',(.038,.047,.047),.08,.55,.27)
 void=mat('Deep wet ballast',(.012,.017,.022),.27,.35,.36)
 rail=mat('Oxidized steel rail',(.14,.13,.105),.67,.32,.1)
 brass=mat('Faded yellow safety paint',(.47,.30,.075),.16,.64,.17)
 red=mat('Amber announcement conduit',(.32,.10,.035),.45,.3,.09,.09)
 white=mat('Independent exit conduit',(.26,.37,.33),.42,.38,.07,.16)
 dark=mat('Black rubber cable channel',(.012,.014,.013),.2,.46,.2)
 glow=mat('Small sodium safety markers',(.58,.23,.046),.2,.4,0,.3)
 glass=mat('Opaque puddle glints',(.05,.08,.09),.6,.19,.05)
 group=defaultdict(list)
 def b(n,x,y,z,dx,dy,dz,m):
  group[m].append((n,pos(x,y,z),(dx,dy,dz)))
 b('Lower railway trench',w/2,h/2,-.75,w+2,h+2,.2,void)
 for y in range(h):
  for x in range(w):
   if (x,y) not in cells:continue
   m=asphalt if under else asphalt3
   if (x*13+y*7)%17==0:m=asphalt2
   b('Walk surface',x+.5,y+.5,-.12,.999,.999,.24,m)
   for dx,dy in [(0,-1),(0,1),(-1,0),(1,0)]:
    if (x+dx,y+dy) in cells:continue
    # Gap edges are real shoulders; no obstruction on a future light bridge.
    if under and (x,y) in [(15,14),(15,15),(21,14),(21,15)] and dx!=0:continue
    b('Edge kerb',x+.5+.48*dx,y+.5+.48*dy,.022,.09 if dx else .94,.09 if dy else .94,.045,border)
    if (x*3+y*5)%4==0:
     b('Safety strip',x+.5+.34*dx,y+.5+.34*dy,.007,.043 if dx else .8,.043 if dy else .8,.014,brass)
   if under and (x*13+y*19)%31==0:
    b('Wet shallow recess',x+.54,y+.46,.005,.43,.29,.012,glass)
 # Walls occupy blocked cells only. Entry and walk surfaces never hidden by oversized meshes.
 for y in range(1,h-1):
  for x in range(1,w-1):
   if (x,y) in cells:continue
   if under and (16<=x<=20 and 10<=y<=18):continue
   if (x,y-1) in cells or (x+1,y) in cells or (x-1,y) in cells:
    b('Retaining wall footing',x+.5,y+.5,-.02,.85,.85,.36,wall)
    if (x+y)%5==0:b('Concrete buttress',x+.5,y+.5,.22,.58,.58,.62,border)
 if under:
  # The lower track beneath the disconnected walkway is never a walk surface.
  for x in [17.28,19.74]:
   b('Sunken rail',x,14.5,-.46,.13,13,.12,rail)
  for y in range(9,20):
   b('Rail sleeper',18.50,y+.5,-.56,3.42,.29,.085,asphalt2)
  for x in [15.35,20.65]:
   b('Safety post shoulder',x,13.5,.29,.18,.18,.48,brass);b('Safety post amber cap',x,13.5,.58,.21,.21,.105,glow)
  # Distinct wet stair landings on the west and east ends.
  for y in range(17,21):
   if (8,y) in cells:b('Drainage trench cover',8.24,y+.5,.014,.28,.8,.018,rail)
  for y in range(5,11):
   if (29,y) in cells:b('East drainage trench',29.25,y+.5,.014,.28,.8,.018,rail)
 else:
  # Physical floor conduits run down separate sides, never shared.
  for y in range(8,14):
   b('Announcement channel',7.55,y+.5,.034,.16,.95,.055,dark);b('Amber cable',7.55,y+.5,.072,.075,.95,.034,red)
   b('Exit channel',25.45,y+.5,.034,.16,.95,.055,dark);b('White cable',25.45,y+.5,.072,.075,.95,.034,white)
  for x in range(7,16):
   b('Announcement channel',x+.5,13.55,.025,.94,.15,.05,dark);b('Amber cable',x+.5,13.55,.061,.94,.077,.035,red)
  for x in range(16,26):
   b('Exit channel',x+.5,12.55,.025,.94,.15,.05,dark);b('White cable',x+.5,12.55,.061,.94,.077,.035,white)
  for y in range(10,14):
   b('Amber return cable',15.55,y+.5,.062,.077,.94,.035,red)
  for y in range(10,13):
   b('Independent exit cable',16.55,y+.5,.062,.077,.94,.035,white)
 # Mesh batch by material, preserving named semantic geometry groups and physical dimensions.
 for m,items in group.items():
  verts=[];faces=[]
  for n,origin,dim in items:
   ox,oy,oz=origin;dx,dy,dz=[v/2 for v in dim];base=len(verts)
   verts += [(ox+a*dx,oy+b*dy,oz+c*dz) for a,b,c in [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]]
   faces += [tuple(base+i for i in f) for f in [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]]
  mesh=bpy.data.meshes.new(m.name+' geometry');mesh.from_pydata(verts,[],faces);mesh.update()
  ob=bpy.data.objects.new(items[0][0]+' / '+m.name,mesh);bpy.context.scene.collection.objects.link(ob);ob.data.materials.append(m)
  mod=ob.modifiers.new('Soft material edges','BEVEL');mod.width=.013;mod.segments=2
 bpy.ops.object.camera_add(location=(0,0,45));cam=bpy.context.object;cam.rotation_euler=(0,0,0)
 area('Cool railway bounce',pos(w*.6,h*.38,19),2200,17,(.70,.83,1))
 area('Warm low service lantern',pos(w*.23,h*.72,10),1700,9,(1,.77,.45))
 area('Independent cold lamp',pos(w*.78,h*.25,11),1900,8,(.74,.95,.94))
 name='dark-underpass' if under else 'dark-signal-house'
 sc=setup_render(cam,w,(w*48,h*48),'floor-'+name+'.png',False,24)
 sc.view_settings.exposure=-.03;sc.cycles.use_denoising=False
 bpy.ops.wm.save_as_mainfile(filepath=str(OUT/(name+'-floor.blend')));bpy.ops.render.render(write_still=True)
def prop(name):
 clear();metal=mat('Oxidized enamel housing',(.046,.063,.066),.42,.38,.25)
 edge=mat('Worn nickel hardware',(.24,.22,.17),.72,.31,.16)
 brass=mat('Copper contact',(.42,.24,.078),.62,.29,.12)
 dark=mat('Black Bakelite rubber',(.017,.021,.023),.08,.48,.18)
 paper=mat('Old ivory service lettering',(.61,.53,.36),.02,.62,.10)
 amber=mat('Amber signal glass',(.68,.185,.035),.26,.23,.07,.9)
 exitlight=mat('White exit glass',(.54,.78,.67),.18,.26,.04,.7)
 steel=mat('Weathered plate steel',(.12,.14,.14),.65,.37,.2)
 if name=='underpass-service-lamp':
  box('Weighted steel plinth',(0,0,.13),(1.32,1.04,.26),metal,.10)
  box('Battery case',(0,0,.48),(.97,.78,.5),metal,.065)
  for xs in [-.36,.36]:box('Raised battery ribs',(xs,-.405,.49),(.05,.055,.45),edge,.008)
  cyl('Lamp stand',(0,0,.91),.09,.44,steel)
  h=cyl('Lamp housing',(0,-.085,1.32),.39,.40,metal,48);h.rotation_euler.x=math.pi/2
  lens=cyl('Lamp face',(0,-.30,1.32),.31,.047,exitlight,48);lens.rotation_euler.x=math.pi/2
  for x in [-.18,0,.18]:box('Protective lens rib',(x,-.336,1.32),(.027,.02,.53),steel,.006)
  for x in [-.4,.4]:box('Tilting yoke',(x,0,1.24),(.07,.13,.64),steel,.015)
  box('Manual switch',(.36,-.22,.79),(.17,.17,.12),brass,.025)
 elif name=='underpass-chalk-mark':
  box('Rough masonry marker',(0,0,.43),(1.07,.5,.86),metal,.075)
  box('Inset worn concrete',(0,-.275,.43),(.89,.055,.68),steel,.025)
  for x,z,ang in [(-.14,.51,.80),(.1,.5,-.82),(.15,.31,0.13)]:
   o=box('White chalk slash',(x,-.318,z),(.45,.018,.035),paper,.008);o.rotation_euler.y=ang
 elif name=='dark-walkway-grate':
  box('Steel deck',(0,0,.10),(1.8,1.8,.2),metal,.04)
  for x in [-.77,.77]:box('Painted edge strip',(x,0,.21),(.12,1.68,.04),brass,.01)
  for i in range(-4,5):
   box('Raised grip',(i*.13,0,.207),(.045,1.27,.04),steel,.008)
  for x in [-.54,.54]:
   for y in [-.67,.67]:cyl('Riveted fastener',(x,y,.225),.049,.05,edge,16)
 else:
  wide=name=='signal-house-patchboard';w=1.75 if wide else 1.42
  box('Cast steel base',(0,0,.13),(w,1.1,.26),metal,.075)
  box('Electrical cabinet',(0,.08,.76),(w-.14,.77,1.10),metal,.07)
  box('Panel edge trim',(0,-.344,.84),(w-.23,.065,.88),edge,.033)
  box('Bakelite panel',(0,-.392,.84),(w-.32,.036,.77),dark,.021)
  for x in [-w/2+.18,w/2-.18]:
   for zz in [.52,1.17]:
    o=cyl('Panel screw',(x,-.422,zz),.027,.055,brass,16);o.rotation_euler.x=math.pi/2
  if wide:
   for x,gl in [(-.40,amber),(.40,exitlight)]:
    o=cyl('Status lens',(x,-.438,1.07),.12,.075,gl,32);o.rotation_euler.x=math.pi/2
    for zz in [.64,.78]: 
     o=cyl('Test socket',(x,-.434,zz),.065,.07,brass,24);o.rotation_euler.x=math.pi/2
    box('Independent insulated feed',(x,.02,.21),(.12,.2,.33),gl,.022)
   box('Central isolation switch',(0,-.438,.67),(.20,.13,.27),steel,.031)
  elif name=='signal-house-speaker-relay':
   for x in [-.29,.29]:
    o=cyl('Amber relay indicator',(x,-.44,1.05),.115,.075,amber,32);o.rotation_euler.x=math.pi/2
   for x in [-.24,0,.24]:box('Relay contact lug',(x,-.445,.67),(.105,.08,.20),brass,.015)
   box('ANNOUNCE separate feed',(-.3,.02,.21),(.13,.21,.33),amber,.02)
  elif name=='signal-house-exit-breaker':
   o=cyl('Exit lamp indicator',(0,-.44,1.08),.135,.08,exitlight,32);o.rotation_euler.x=math.pi/2
   box('Heavy breaker handle',(0,-.46,.71),(.18,.14,.32),paper,.04)
   box('Independent insulated battery',(0,.05,.20),(.24,.34,.35),exitlight,.03)
 bpy.ops.object.camera_add(location=(0,0,5) if name=='dark-walkway-grate' else (2.8,-5.1,4.5))
 cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,.12 if name=='dark-walkway-grate' else .75))-cam.location).to_track_quat('-Z','Y').to_euler()
 area('Warm service lamp',(3,-4,5),530,4,(1,.81,.56));area('Cool wet reflected fill',(-4,2,5),410,3,(.69,.89,1));area('Front key',(0,-5,4),330,4,(.9,1,1))
 setup_render(cam,1.9 if name=='dark-walkway-grate' else 2.25,(448,448),name+'.png',True,32)
 bpy.ops.wm.save_as_mainfile(filepath=str(OUT/(name+'.blend')));bpy.ops.render.render(write_still=True)
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['all']
for name,z in MAPS.items():
 if 'all' in args or name in args:floor(name,z)
for name in ['underpass-service-lamp','underpass-chalk-mark','dark-walkway-grate','signal-house-speaker-relay','signal-house-exit-breaker','signal-house-patchboard']:
 if 'all' in args or name in args:prop(name)
