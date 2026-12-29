"""Editable original Blender sources and exact-grid orthographic render plates."""
import bpy, math, os, sys, random
from mathutils import Vector
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from level_design import MAPS
OUT=Path(os.environ.get('ASTRAL_ART_OUT',str(Path(__file__).resolve().parent/'renders')));OUT.mkdir(parents=True,exist_ok=True)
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
def floor(mid,z):
 clear();w,h=z['size'];cells=z['walk'];random.seed(mid)
 def pos(x,y,height):return (x-w/2,h/2-y,height)
 charcoal=mat('Honed charcoal mineral',(.018,.025,.026),.26,.47,.36)
 slate=mat('Slate grey terrace',(.035,.046,.047),.18,.47,.31)
 warm=mat('Warm dark grey',(.046,.038,.024),.26,.47,.31)
 cold=mat('Cool shadow stone',(.023,.040,.046),.24,.45,.32)
 brass=mat('Dulled gold seams',(.50,.32,.105),.72,.34,.09)
 nickel=mat('Pale cyan conductor',(.20,.38,.36),.5,.36,0,.24)
 deep=mat('Deep side faces',(.014,.019,.020),.14,.64,.16)
 ivory=mat('Pale lower plane',(.43,.46,.43),0,.76,.07)
 box('Lower unreachable plane',pos(w/2,h/2,-3.85),(w+12,h+12,.25),ivory,0)
 material_map=[]
 for y in range(h):
  for x in range(w):
   if (x,y) not in cells:continue
   # Continuous platform geometry; very fine joints, no checkerboard.
   base=warm if mid=='astral_archive' and y<=9 else cold if mid=='astral_gallery' else slate
   m=base if random.random()<.96 else charcoal
   box(f'Structural platform slab {x}:{y}',pos(x+.5,y+.5,-.24),(.998,.998,.48),m,.017)
   # Border stack and thin metallic cap on actual cliff surfaces.
   for dx,dy in [(0,-1),(0,1),(-1,0),(1,0)]:
    if (x+dx,y+dy) in cells:continue
    bx=x+.5+.43*dx;by=y+.5+.43*dy
    box('Inset edge conductor',pos(bx,by,.013),(.055 if dx else .88,.055 if dy else .88,.026),brass,.004)
    box('Terrace side rail',pos(x+.5+.54*dx,y+.5+.54*dy,-.41),(.19 if dx else 1.00,.19 if dy else 1.00,.23),deep,.018)
    if (x*11+y*7)%5==0:
     box('Capped edge strut',pos(x+.5+.59*dx,y+.5+.59*dy,-.58),(.20 if dx else .84,.20 if dy else .84,.35),slate,.028)
 # Signature floor engraving and physically modeled boundary ledges.
 def trace(x,y,dx,dy,m=brass):
  if (int(x),int(y)) not in cells:return
  box('Inset guide',pos(x,y,.017),(dx,dy,.014),m,.003)
 def rings(x,y,rs,m):
  for i,r in enumerate(rs):arc('Engraved radial anchor',pos(x,y,.023),r,.026 if i==0 else .015,m)
 if mid=='astral_archive':
  for cx,cy in [(8.5,13.5),(27.5,13.5),(18.5,9.5)]:
   rings(cx,cy,[2.05,1.64,.83],brass)
  for y in range(7,18):
   for x in [15.22,20.76]:trace(x,y+.5,.055,.80,brass)
  for x in range(7,29):trace(x+.5,16.25,.80,.04,nickel)
  for x in [8,27]:
   for y in range(5,9):
    trace(x+.24,y+.5,.035,.82,brass)
 elif mid=='astral_gallery':
  for cx,cy in [(7.5,18.5),(10.5,8.5),(25.5,7.5)]:
   rings(cx,cy,[1.75,1.37,.72],nickel)
  for x in list(range(8,15))+list(range(19,28)):
   trace(x+.5,12.18,.90,.045,nickel);trace(x+.5,12.82,.90,.045,brass)
  for y in range(7,19):trace(11.2,y+.5,.045,.85,nickel)
 elif mid=='astral_tribunal':
  for r in [7.75,7.23,5.25,3.85,2.2]:arc('Tribunal concentric relation',pos(18.5,12,.021),r,.022,brass)
  for k in range(16):
   a=k*math.tau/16;x=18.5+6.65*math.cos(a);y=12+6.65*math.sin(a)
   if (int(x),int(y)) in cells:
    o=box('Engraved measurement index',pos(x,y,.025),(.1,.43,.018),nickel,.006);o.rotation_euler.z=-a
  for y in range(19,24):
   for x in [15.25,21.75]:trace(x,y+.5,.06,.8,brass)
  for cx,cy in [(7.5,14.5),(30.5,14.5)]:rings(cx,cy,[1.22,.73],brass)
 # Framed terraces have carved stone anchor buttresses on nonwalkable edge cells.
 # These stay outside the navigation mask; they cast shadows into the unreachable space.
 anchors={
 'astral_archive':[(3,12),(3,16),(32,12),(32,16),(14,19),(21,19),(6,4),(29,4)],
 'astral_gallery':[(3,12),(3,17),(15,7),(15,9),(18,9),(31,12),(31,15),(21,20)],
 'astral_tribunal':[(5,8),(31,8),(10,21),(27,21),(13,23),(24,23),(14,3),(23,3)]
 }[mid]
 for i,(x,y) in enumerate(anchors):
  if (x,y) in cells:continue
  box('Architectural anchor lower step',pos(x+.5,y+.5,-.13),(.88,.88,.75),deep,.05)
  box('Carved support body',pos(x+.5,y+.5,.37),(.67,.67,1.10),charcoal,.055)
  box('Projecting bronze collar',pos(x+.5,y+.5,.95),(.72,.72,.13),brass,.025)
  box('Faceted upper stone',pos(x+.5,y+.5,1.10),(.49,.49,.22),slate,.03)
  for sgn in [-1,1]:
   box('Fine brass fillet',pos(x+.5+.27*sgn,y+.5,.80),(.025,.54,.36),brass,.003)
 # Large floating ledges purely on void coordinates, low so they do not look traversable.
 for _,x,y,_ in z['void']:
  for i in range(3):
   o=box('Broken lower satellite fragment',pos(x+.5+i*.24,y+.5-i*.25,-1.05-i*.22),(.52+.11*i,.64+.13*i,.45),deep,.045);o.rotation_euler.z=.26+i*.17
 bpy.ops.object.camera_add(location=(0,0,48));cam=bpy.context.object;cam.rotation_euler=(0,0,0)
 area('Pale vastness',pos(w/2,h/2,20),2800,18,(.88,.93,1))
 area('Angled warm bounce',pos(w*.25,h*.18,13),1900,11,(1,.85,.66))
 area('Cold gallery bounce',pos(w*.82,h*.77,15),1250,14,(.75,.9,1))
 sc=setup_render(cam,w,(w*48,h*48),'floor-'+z['floor']+'.png',False,24)
 sc.cycles.use_denoising=False
 bpy.ops.wm.save_as_mainfile(filepath=str(OUT/(z['floor']+'-floor.blend')))
 bpy.ops.render.render(write_still=True)
def prop(name):
 clear()
 dark=mat('Carved weathered charcoal',(.032,.045,.048),.17,.58,.27)
 slate=mat('Milled slate',(.077,.092,.086),.23,.5,.20)
 brass=mat('Patinated gold',(.48,.33,.15),.72,.33,.15)
 gold=mat('Thin conductor',(.74,.48,.16),.67,.26,.05,.15)
 glow=mat('Pale teal glass',(.08,.36,.36),.28,.2,.05,.72)
 black=mat('Deep aperture',(.008,.012,.012),0,.65)
 if name=='astral-position-archive':
  box('Stepped lectern footing',(0,0,.15),(1.76,1.5,.3),dark,.09);box('Second terrace',(0,0,.34),(1.47,1.23,.14),slate,.06)
  box('Weighty stone body',(0,.1,.72),(1.22,.91,.65),dark,.065)
  top=box('Brass rimmed reading table',(0,-.08,1.12),(1.50,1.04,.15),brass,.05);top.rotation_euler.x=.16
  plaque=box('Archive position tablet',(0,-.12,1.22),(1.23,.82,.11),slate,.035);plaque.rotation_euler.x=.16
  for x in [-.47,.47]:box('Index metal seam',(x,-.12,1.30),(.028,.62,.015),gold,.003).rotation_euler.x=.16
  for y in [-.28,-.10,.08]:box('Incised record strip',(0,y,1.31+y*.16),(.64,.022,.009),gold,.002)
  cyl('Record origin seal',(-.34,-.3,1.31),.081,.023,glow,24)
 elif name in ['astral-lens-near','astral-lens-far']:
  box('Foundation',(0,0,.13),(1.95,1.60,.26),dark,.09);box('Stepped sill',(0,0,.31),(1.67,1.33,.1),slate,.04)
  for x in [-.62,.62]:
   o=box('Inclined carved buttress',(x,.14,.78),(.31,.83,.90),dark,.055);o.rotation_euler.y=x*.26
  for x in [-.74,.74]:box('Vertical brass rib',(x,-.23,.85),(.035,.035,.67),gold,.006)
  lens=cyl('Observation glass',(0,-.13,1.08),.52,.075,glow);lens.rotation_euler.x=math.pi/2
  for i,r in enumerate([.58,.66,.41]):
   bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=.035 if i<2 else .018,major_segments=80,minor_segments=10,location=(0,-.19-i*.008,1.08),rotation=(math.pi/2,0,0));bpy.context.object.data.materials.append(brass if i!=1 else gold)
  for k in range(8):
   a=k*math.tau/8;box('Lens bezel index',(math.cos(a)*.575,-.23,1.08+math.sin(a)*.575),(.065,.035,.065),gold,.01)
  turn=.30 if name.endswith('near') else -.35
  for o in list(bpy.context.scene.objects):
   if o.type=='MESH' and o.name not in ['Foundation','Stepped sill']:
    o.rotation_euler.z+=turn*.22
 elif name=='astral-witness-pillar':
  cyl('Octagonal ground seal',(0,0,.15),.99,.3,dark,8);cyl('Carved pedestal',(0,0,.36),.76,.13,slate,8)
  for i in range(3):
   a=i*math.tau/3; x=.52*math.cos(a);y=.52*math.sin(a)
   o=box('Separated upright',(x,y,1.17),(.49,.48,1.42),dark,.07);o.rotation_euler.z=a+.23;o.rotation_euler.y=.10*(i-1)
   box('Narrow etched line',(x,y-.23,1.13),(.022,.02,1.16),gold,.003)
  for h,r in [(1.31,.68),(1.75,.54),(2.08,.37)]:
   a=arc('Incomplete authority ring',(0,0,h),r,.033,brass,.30,math.tau-.6);a.rotation_euler.x=.15
  box('Sealed dark absence',(0,0,1.38),(.25,.25,.75),black,.025)
 bpy.ops.object.camera_add(location=(3,-5,5.8));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,.95))-cam.location).to_track_quat('-Z','Y').to_euler()
 area('Warm key',(4,-4,6),540,4,(1,.87,.67))
 area('Cold rim',(-4,3,6),420,3,(.70,.91,1))
 area('Front fill',(-3,-5,4),290,4,(.94,1,1))
 sc=setup_render(cam,3.1 if name=='astral-witness-pillar' else 2.65,(512,512),name+'.png',True,48)
 bpy.ops.wm.save_as_mainfile(filepath=str(OUT/(name+'.blend')))
 bpy.ops.render.render(write_still=True)
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['all']
for name,z in MAPS.items():
 if 'all' in args or name in args:floor(name,z)
for n in ['astral-position-archive','astral-lens-near','astral-lens-far','astral-witness-pillar']:
 if 'all' in args or n in args:prop(n)
