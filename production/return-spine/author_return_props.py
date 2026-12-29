import bpy, math, os
from mathutils import Vector
from pathlib import Path
root=Path(__file__).resolve().parent
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
def mat(name,c,metal,rough,grain=0,em=0):
 m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes; p=n.get('Principled BSDF');p.inputs['Base Color'].default_value=(*c,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
 if grain:
  noise=n.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=21;noise.inputs['Detail'].default_value=4
  bump=n.new('ShaderNodeBump');bump.inputs['Strength'].default_value=grain;bump.inputs['Distance'].default_value=.08;m.node_tree.links.new(noise.outputs['Fac'],bump.inputs['Height']);m.node_tree.links.new(bump.outputs['Normal'],p.inputs['Normal'])
 if em:p.inputs['Emission Color'].default_value=(*c,1);p.inputs['Emission Strength'].default_value=em
 return m
stone=mat('Basalt honed edges',(.075,.092,.092),.18,.58,.23);warped=mat('Basalt sawcut',(.045,.054,.054),.16,.65,.36)
patina=mat('Antique brass',(.5,.305,.11),.73,.34,.2);ceramic=mat('Glazed warm porcelain',(.65,.59,.45),.05,.28,.07)
phenolic=mat('Dark oxblood phenolic',(.105,.033,.021),.1,.3,.09);steel=mat('Blackened gunmetal',(.16,.20,.21),.76,.32,.13)
glass=mat('Luminous green indicator',(.055,.37,.33),.28,.18,.02,1.2);black=mat('Recess and stamp',(.012,.016,.015),0,.66)
gold=mat('Inlaid conductor',(.75,.48,.14),.67,.28,.03,.16)
def bevel(o,r):
 m=o.modifiers.new('Machined bevel','BEVEL');m.width=r;m.segments=4;o.modifiers.new('Weighted face normals','WEIGHTED_NORMAL')
def box(n,loc,d,m,r=.03):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object;o.name=n;o.dimensions=d;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(m);bevel(o,r);return o
def cyl(n,loc,r,d,m,num=64):
 bpy.ops.mesh.primitive_cylinder_add(vertices=num,radius=r,depth=d,location=loc);o=bpy.context.object;o.name=n;o.data.materials.append(m);bevel(o,.018);return o
def txt(n,content,loc,size,m):
 bpy.ops.object.text_add(location=loc);o=bpy.context.object;o.name=n;o.data.body=content;o.data.align_x='CENTER';o.data.align_y='CENTER';o.data.size=size;o.data.extrude=.001;o.data.materials.append(m);return o
def group(n):
 c=bpy.data.collections.new(n);bpy.context.scene.collection.children.link(c);return c
def place(c,fn):
 prev=set(bpy.data.objects);fn()
 for o in set(bpy.data.objects)-prev:
  for col in list(o.users_collection):col.objects.unlink(o)
  c.objects.link(o)
def slab():
 box('Lower split basalt',(0,0,.11),(1.54,1.54,.22),warped,.07)
 box('Top beveled fitted plane',(0,0,.28),(1.69,1.69,.14),stone,.035)
 for x in [-.74,.74]:
  box('Long inlaid edge',(x,0,.355),(.022,1.52,.008),gold,.002)
  for y in [-.48,.48]:
   box('Corner seam',(x*.91,y,.356),(.13,.019,.008),patina,.002)
 for y in [-.74,.74]:
  box('Transverse inlay',(0,y,.356),(1.52,.023,.008),gold,.002)
 box('Panel expansion groove',(0,0,.355),(1.4,.019,.006),black,.001)
 box('Panel expansion groove',(0,0,.355),(.019,1.4,.006),black,.001)
def switch():
 box('Layered brass field plate',(0,0,.06),(1.4,2.15,.12),steel,.09)
 box('Stamped brass perimeter',(0,0,.14),(1.35,2.04,.10),patina,.07)
 box('Glazed porcelain face',(0,0,.24),(1.19,1.86,.19),ceramic,.115)
 box('Phenolic actuator well',(0,0,.36),(.65,1.11,.085),phenolic,.09)
 box('Deep black pivot recess',(0,0,.414),(.45,.9,.035),black,.055)
 pivot=cyl('Brass hinge',(0,0,.46),.11,.44,patina);pivot.rotation_euler.y=math.pi/2
 lever=box('Asymmetric mnemonic toggle',(0,-.13,.55),(.32,.62,.18),phenolic,.06);lever.rotation_euler.x=.35
 box('Engraved silver index',(0,-.22,.66),(.13,.10,.022),steel,.02)
 for y in [-.79,.79]:
  for x in [-.44,.44]:
   cyl('Captive slotted screw',(x,y,.35),.045,.035,patina,24);z=box('Screw slot',(x,y,.370),(.07,.016,.008),black,.001);z.rotation_euler.z=(x+y)*2
 for x in [-.21,.21]:
  cyl('Return aperture contact',(x,.66,.35),.095,.06,steel);cyl('Mint indicator',(x,.66,.389),.056,.025,glass if x<0 else black)
 txt('Stamp','R E T U R N',(0,.39,.353),.118,black)
 txt('Station','11:17',(0,-.68,.353),.13,black)
def socket():
 box('Examination instrument foot',(0,0,.12),(2.25,1.83,.24),warped,.08)
 box('Machined worktop',(0,0,.30),(2.18,1.75,.18),steel,.06)
 box('Inset ceramic examination bed',(-.42,0,.42),(1.08,1.47,.08),ceramic,.055)
 box('Artifact seat',(-.42,0,.467),(.76,1.25,.04),black,.05)
 box('Independent test lamp control',(0.63,.31,.47),(.55,.57,.09),phenolic,.06)
 cyl('Test lamp unlit',(0.63,.31,.67),.2,.36,steel);cyl('Smoked lamp lens',(0.63,.31,.87),.15,.075,black)
 for y in [-.45,-.14]:
  box('Independent circuit button',(.63,y,.50),(.32,.15,.1),patina,.04)
 for x in [-.88,.88]:
  for y in [-.7,.7]:cyl('Captive fastener',(x,y,.42),.065,.035,patina,24)
 for y in [-.52,.52]:
  box('Engraved guide rail',(-.42,y,.50),(.86,.023,.02),gold,.002)
def ring(n,loc,r,w,m,rotation=(0,0,0)):
 bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=w,major_segments=80,minor_segments=10,location=loc,rotation=rotation);o=bpy.context.object;o.name=n;o.data.materials.append(m);return o
darkstone=mat('Obsidian dark mineral',(.025,.032,.031),.2,.55,.24)
warm_light=mat('Warm pale resonance',(.60,.42,.13),.2,.27,.05,1.4)
def beacon():
 box('Broad quarried foundation',(0,0,.12),(1.75,1.65,.24),darkstone,.10)
 box('Carved base course',(0,0,.28),(1.35,1.25,.16),stone,.045)
 for sx in [-1,1]:
  leg=box('Asymmetric stone fin',(sx*.38,0,.91),(.45,.76,1.22),darkstone,.08);leg.rotation_euler.y=sx*.13
  box('Embedded vertical conductor',(sx*.55,-.38,.9),(.025,.024,.94),gold,.005)
 box('Recessed aperture frame',(0,-.015,1.06),(.46,.78,.96),steel,.05)
 box('Deep aperture',(0,-.425,1.04),(.26,.033,.72),black,.04)
 for z in [.84,1.04,1.24]:box('Triplicate beacon signal',(0,-.45,z),(.18,.03,.065),warm_light,.016)
 for x in [-.45,.45]:
  box('Base engraved route line',(x,0,.37),(.024,1.0,.015),patina,.003)
 ring('Upper suspended halo',(0,0,1.67),.46,.035,gold,(math.pi/2,0,0))
def plinth():
 for z,d in [(.14,1.6),(.29,1.32)]:
  cyl('Stepped octagonal foundation',(0,0,z),d/2,.19,darkstone,8)
 cyl('Grooved black basalt instrument',(0,0,.59),.55,.44,stone,8)
 cyl('Gold face seat',(0,0,.84),.63,.085,patina,8)
 cyl('Laminated muted teal lens',(0,0,.90),.49,.08,glass,64)
 for r in [.32,.46]:ring('Concentric calibration seam',(0,0,.95),r,.017,gold)
 for i in range(8):
  a=i*math.pi/4;x=.46*math.cos(a);y=.46*math.sin(a)
  box('Engraved alignment notch',(x,y,.95),(.08,.023,.02),warm_light,.003).rotation_euler.z=a
 for i in range(4):
  a=i*math.pi/2+math.pi/4;x=.61*math.cos(a);y=.61*math.sin(a)
  cyl('Machined cap',(x,y,.88),.055,.08,steel,20)
def heart():
 box('Convergence foundation',(0,0,.11),(2.6,2.5,.22),darkstone,.08)
 for z,d in [(.27,2.32),(.37,1.95)]:
  cyl('Nested polygonal foundation',(0,0,z),d/2,.13,stone,8)
 for i in range(4):
  a=i*math.pi/2+math.pi/4;x=.86*math.cos(a);y=.86*math.sin(a)
  fin=box('Inclined monumental spine',(x,y,1.03),(.31,.63,1.36),darkstone,.07);fin.rotation_euler.z=a;fin.rotation_euler.x=.10 if i%2==0 else -.10
  box('Inlaid vertical gold seam',(x,y-.32,1.03),(.035,.035,1.02),gold,.005)
 for i,r in enumerate([.84,.66,.47]):ring('Suspended relational arc',(0,0,1.35),r,.036 if i==0 else .024,gold if i!=1 else steel,(math.pi/2,0,i*.45))
 box('Central stone reliquary',(0,0,.59),(.66,.66,.37),warped,.06)
 box('Gold offering seat',(0,0,.80),(.49,.49,.06),patina,.04)
 box('Dark recess for recovered artifact',(0,0,.84),(.30,.38,.03),black,.02)
 ring('Grounded return inscription',(0,0,.45),.70,.018,warm_light)
cols={name:group(name) for name in ['return-switch','return-socket','astral-fold-slab','astral-beacon-real','astral-plinth-real','astral-heart-real']}
for k,fn in [('return-switch',switch),('return-socket',socket),('astral-fold-slab',slab),('astral-beacon-real',beacon),('astral-plinth-real',plinth),('astral-heart-real',heart)]:place(cols[k],fn)
def aim(o,p):o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(2,-4,5.5));cam=bpy.context.object;cam.data.type='ORTHO';sc=bpy.context.scene;sc.camera=cam
for name,pos,power,size,c in [('Key',(2,-4,6),420,4,(1,.88,.70)),('Fill',(-4,-1,5),240,3,(.69,.82,1)),('Rim',(0,4,5),320,3,(.75,.95,1))]:
 bpy.ops.object.light_add(type='AREA',location=pos);l=bpy.context.object;l.name=name;l.data.energy=power;l.data.size=size;l.data.color=c;aim(l,(0,0,0))
sc.render.engine='CYCLES';sc.cycles.samples=40;sc.cycles.device='CPU';sc.cycles.use_denoising=False;sc.world.color=(.28,.28,.28);sc.render.film_transparent=True;sc.render.resolution_x=512;sc.render.resolution_y=512;sc.render.resolution_percentage=100;sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA'
for name,col in cols.items():
 if name in ['return-switch','return-socket','astral-fold-slab'] and (root/(name+'.png')).exists():continue
 for other,c in cols.items():c.hide_render=other!=name
 if name=='astral-fold-slab':
  cam.location=(0,-2.9,9);aim(cam,(0,0,.15));cam.data.ortho_scale=1.83
 elif name in ['astral-beacon-real','astral-plinth-real','astral-heart-real']:
  cam.location=(2,-5,5.6);aim(cam,(0,0,.78 if name!='astral-plinth-real' else .43));cam.data.ortho_scale=3.25 if name=='astral-heart-real' else 2.55 if name=='astral-beacon-real' else 1.95
 elif name=='return-switch':
  cam.location=(2,-3.4,8);aim(cam,(0,0,.35));cam.data.ortho_scale=2.50
 else:
  cam.location=(2,-4,5.5);aim(cam,(0,0,.43));cam.data.ortho_scale=2.95
 sc.render.filepath=str(root/(name+'.png'));bpy.ops.render.render(write_still=True)
for c in cols.values():c.hide_render=False
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Return-Props.blend'))
