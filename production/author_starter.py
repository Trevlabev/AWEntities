import bpy, math, sys, os
from mathutils import Vector
from pathlib import Path
R=Path(__file__).resolve().parents[1]
AS=R/'assets/ritual-live'; MODELS=R/'models'; QA=R/'qa'
for p in (AS,MODELS,QA):p.mkdir(exist_ok=True,parents=True)
mode=sys.argv[sys.argv.index('--')+1] if '--' in sys.argv else 'memetic'
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
for mat in list(bpy.data.materials):bpy.data.materials.remove(mat)
def mat(name,rgba,rough=.7,metal=.05):
 m=bpy.data.materials.new(name);m.diffuse_color=(*rgba,1);m.use_nodes=True;bs=m.node_tree.nodes.get('Principled BSDF');bs.inputs['Base Color'].default_value=(*rgba,1);bs.inputs['Roughness'].default_value=rough;bs.inputs['Metallic'].default_value=metal
 if False: # runtime triplanar authored textures supply this surface detail
  nodes=m.node_tree.nodes;links=m.node_tree.links
  noise=nodes.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=5;noise.inputs['Detail'].default_value=5;noise.inputs['Roughness'].default_value=.8
  ramp=nodes.new('ShaderNodeValToRGB');ramp.color_ramp.elements[0].position=.15;ramp.color_ramp.elements[0].color=tuple(v*.56 for v in rgba)+(1,);ramp.color_ramp.elements[1].position=.85;ramp.color_ramp.elements[1].color=tuple(min(1,v*1.4) for v in rgba)+(1,)
  links.new(noise.outputs['Fac'],ramp.inputs[0]);links.new(ramp.outputs['Color'],bs.inputs['Base Color'])
 return m
basalt=mat('Basalt / teal charcoal',(.075,.092,.092),.83,.12);deep=mat('Basalt / split dark',(.025,.032,.031),.91,.05);brass=mat('Brass / worn gold',(.50,.305,.11),.57,.45);edge=mat('Brass / pale engraving',(.75,.48,.14),.5,.35);glass=mat('Teal mineral glass',(.055,.37,.33),.31,.25);ivory=mat('Paper / ivory field tags',(.80,.71,.48),.83,.03);ink=mat('Ink',(.025,.031,.029),.88,0);steel=mat('Gunmetal / worn steel',(.10,.13,.14),.65,.45);white=mat('White witness lens',(.8,.85,.79),.36,.12);wood=mat('Wood / Twelve Pines walnut',(.095,.046,.022),.82,.01); lining=mat('Upholstery / faded valise velvet',(.16,.13,.093),.9,0); leather=mat('Bakelite / weathered olive leather',(.095,.112,.075),.78,.03); amber=mat('Amber phosphor glass',(.68,.215,.043),.34,.13); bronze=mat('Brass / oxidized copper receiver',(.22,.095,.035),.6,.38); rug=mat('Upholstery / deep pine woven rug',(.09,.16,.125),.93,0)
def mdl(obj,name,material,parent=None):
 obj.name=name
 if material:obj.data.materials.append(material)
 if parent:
  obj.parent=parent
 return obj
def group(name,pos):
 o=bpy.data.objects.new(name,None);bpy.context.collection.objects.link(o);o.location=pos;return o
def cube(name,pos,size,material,parent=None,bevel=.045):
 bpy.ops.mesh.primitive_cube_add(size=1,location=pos);o=bpy.context.object;o.dimensions=size;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 if bevel:
  m=o.modifiers.new('Worn corners','BEVEL');m.width=bevel;m.segments=3; m=o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
 return mdl(o,name,material,parent)
def cyl(name,pos,r,depth,material,parent=None,axis='Z',v=48):
 bpy.ops.mesh.primitive_cylinder_add(vertices=v,radius=r,depth=depth,location=pos);o=bpy.context.object
 if axis=='Y':o.rotation_euler.x=math.pi/2
 if axis=='X':o.rotation_euler.y=math.pi/2
 m=o.modifiers.new('Soft rim','BEVEL');m.width=min(.025,depth*.14);m.segments=3;m=o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
 return mdl(o,name,material,parent)
def ring(name,pos,r,minor,material,parent=None,axis='Z'):
 bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=minor,major_segments=48,minor_segments=10,location=pos);o=bpy.context.object
 if axis=='Y':o.rotation_euler.x=math.pi/2
 if axis=='X':o.rotation_euler.y=math.pi/2
 return mdl(o,name,material,parent)
def text(name,s,pos,scale,material,parent=None,vertical=False):
 bpy.ops.object.text_add(location=pos);o=bpy.context.object;o.data.body=s;o.data.align_x='CENTER';o.data.align_y='CENTER';o.data.size=scale;o.data.extrude=.001
 if vertical:o.rotation_euler.x=math.pi/2
 bpy.ops.object.convert(target='MESH');return mdl(bpy.context.object,name,material,parent)
def base():
 cube('Weathered basalt foundation',(0,0,.10),(4.65,2.65,.20),deep,bevel=.09)
 cube('Instrument deck',(0,0,.22),(4.46,2.47,.13),basalt,bevel=.07)
 for x in (-2.06,2.06):
  for y in (-1.04,1.04):
   cyl('Brass fixture',(x,y,.30),.065,.03,brass,v=24)
   cube('Screw slot',(x,y,.319),(.073,.012,.008),ink,bevel=.002)
 for x in [-2.16,2.16]:cube('Long inlaid deck edge',(x,0,.298),(.025,2.1,.016),brass,bevel=.006)
def test(pos=(0,-1.02,.34)):
 g=group('REL_Confirm',pos);cyl('Witness base',(0,0,.02),.23,.12,deep,g,v=12);ring('Witness brass bezel',(0,0,.09),.165,.035,brass,g);cyl('Independent cyan witness lens',(0,0,.105),.135,.033,glass,g);return g
def label(s,pos,scale=.12,parent=None):
 x,y,z=pos;cube('Inset engraved brass label',(x,y,z),(1.32,.22,.025),brass,parent,bevel=.012);text('Engraving '+s,s,(x,y,z+.016),scale,ink,parent)
def tablet(name,pos,head,sub,parent=None):
 g=group(name,pos)
 cube('Tablet mineral body',(0,0,.06),(1.76,.72,.16),basalt,g,bevel=.06)
 cube('Finely inset golden rim',(0,0,.15),(1.64,.61,.035),brass,g,bevel=.02)
 cube('Face with paper inset',(0,0,.176),(1.54,.51,.026),ivory,g,bevel=.015)
 text('Departure number',head,(0,.085,.193),.17,ink,g);text('Independent address',sub,(0,-.105,.194),.121,ink,g)
 for x in [-.74,.74]:
  cube('Metal locator lug',(x,0,.19),(.06,.24,.055),steel,g,bevel=.01)
 return g
def socket(name,pos,w=1.85,h=.78):
 x,y,z=pos;cube(name+' recessed seat',(x,y,z),(w,h,.04),deep,bevel=.035)
 for dx in (-w/2,w/2):cube(name+' brass guide',(x+dx,y,z+.018),(.035,h,.035),brass,bevel=.006)
 for dy in (-h/2,h/2):cube(name+' brass guide',(x,y+dy,z+.018),(w,.035,.035),brass,bevel=.006)
def lens(name,pos,title,rot):
 g=group(name,pos)
 cyl('Articulated rotating lens foot',(0,0,.05),.40,.15,deep,g,v=12)
 for x in (-.45,.45):
  cube('Basalt fork',(x,0,.43),(.23,.42,.85),basalt,g,bevel=.05)
 ring('Large lens brass collar',(0,0,.50),.43,.045,edge,g,'Y');ring('Inner bevel rim',(0,0,.50),.37,.03,brass,g,'Y')
 cyl('Translucent mineral aperture',(0,0,.50),.345,.09,glass,g,'Y')
 cube('Viewing axis marker',(0,-.36,.50),(.055,.64,.045),edge,g,bevel=.01)
 g.rotation_euler.z=rot
 return g

def printed_face(name,path,pos,w,h,g):
 m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes
 tex=n.new('ShaderNodeTexImage');tex.image=bpy.data.images.load(str(R/'reference'/path),check_existing=True);tex.image.pack()
 m.node_tree.links.new(tex.outputs['Color'],n.get('Principled BSDF').inputs['Base Color']);n.get('Principled BSDF').inputs['Roughness'].default_value=.9
 bpy.ops.mesh.primitive_plane_add(size=1,location=pos);o=bpy.context.object;o.scale=(w,h,1);bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);mdl(o,name,m,g)
def bezier(name,points,material,parent=None,depth=.027):
 curve=bpy.data.curves.new(name,'CURVE');curve.dimensions='3D';curve.bevel_depth=depth;curve.bevel_resolution=4
 sp=curve.splines.new('BEZIER');sp.bezier_points.add(len(points)-1)
 for p,co in zip(sp.bezier_points,points):p.co=co;p.handle_left_type='AUTO';p.handle_right_type='AUTO'
 o=bpy.data.objects.new(name,curve);bpy.context.collection.objects.link(o);o.data.materials.append(material)
 if parent:o.parent=parent
 return o

# Physical instruments of the existing Compatibility Lab, each with
# manipulable mechanical assemblies and authentic separate witness contacts.
enamel=mat('Gunmetal / Directorate olive enamel',(.090,.129,.113),.75,.15)
dark=mat('Gunmetal / recessed charcoal',(.035,.049,.043),.82,.12)
resin=mat('Bakelite / damped touch rail',(.10,.074,.045),.86,.03)
oxide=mat('Brass / warm etched bronze',(.41,.24,.08),.65,.35)
cream=mat('Paper / engraved ivory labels',(.80,.71,.50),.77,.02)
lensgreen=mat('Teal mineral glass',(.055,.27,.24),.40,.15)
clearamber=mat('Amber phosphor lens',(.64,.24,.035),.38,.04)
off=mat('Muted amber lens',(.15,.085,.025),.55,.04)
silver=mat('Steel / polished reflector',(.42,.48,.43),.36,.55)
lavender=mat('Astral mineral glass',(.36,.29,.56),.40,.1)
def plank():
 cube('Olive enamel instrument chassis',(0,0,.14),(4.85,2.86,.28),enamel,bevel=.10)
 cube('Recessed charcoal equipment deck',(0,0,.305),(4.59,2.56,.12),dark,bevel=.07)
 for x in (-2.15,2.15):
  for y in (-1.18,1.18):
   cyl('Recessed brass corner screw',(x,y,.385),.075,.043,oxide,v=24)
   cube('Slotted screw head',(x,y,.412),(.105,.013,.009),dark,bevel=.002)
 for x in (-2.37,2.37):
  cube('Brass cassette handle inset',(x,0,.15),(.12,1.05,.11),oxide,bevel=.05)
 for y in (-1.34,1.34):
  cube('Protective metal rail',(0,y,.28),(4.36,.045,.09),steel,bevel=.02)
 for side in (-1,1):
  for i in range(8):
   cube('Actual ventilation slit',(side*2.42,-.72+i*.20,.17),(.018,.11,.035),deep,bevel=.004)
 for x in (-2.05,2.05):
  cube('Enamel inset frame seam',(x,0,.371),(.018,1.75,.012),oxide,bevel=.003)

def tag(s,x,y,w=1.3,scale=.13):
 cube('Engraved plate '+s,(x,y,.39),(w,.28,.045),oxide,bevel=.018)
 text('Engraving '+s,s,(x,y,.418),scale,ink)
def pad(n,x,y):
 cyl('Deep resonator collar',(x,y,.42),.56,.14,steel)
 for a in range(12):
  z=a*math.tau/12;cyl('Rail collar screw',(x+.49*math.cos(z),y+.49*math.sin(z),.50),.033,.035,oxide,v=16)
 g=group(n,(x,y,.51));cyl('Physical copper diaphragm',(0,0,.036),.40,.078,oxide,g);ring('Membrane rolled rim',(0,0,.075),.35,.035,brass,g)
 cyl('Tarnished contact diaphragm',(0,0,.062),.317,.048,resin,g)
 for r in (.105,.18,.265):ring('Engraved winding on rail contact',(0,0,.091),r,.008,oxide,g)
 return g
def lamp(n,x,y):
 g=group(n,(x,y,.59));cyl('Witness recessed collar',(0,0,.035),.122,.065,oxide,g);cyl('Witness amber glass',(0,0,.082),.084,.045,off,g);return g
def lever(n,x,y):
 cyl('Switch bezel',(x,y,.43),.18,.12,oxide,v=24)
 g=group(n,(x,y,.49));cyl('Quiet isolation lever foot',(0,0,.04),.09,.08,steel,g,v=24)
 cube('Physical isolation paddle',(0,.12,.18),(.16,.27,.10),resin,g,bevel=.04)
 return g
plank()
if mode=='memetic':
 # Contact rail designed for an echo with two pads and an independently
 # observable quiet witness. Recessed diaphragms are real movable geometry.
 cube('Acoustic resonance assembly',(0,.25,.43),(3.60,1.5,.14),enamel,bevel=.11)
 pad('ST_PadL',-1.05,.20);pad('ST_PadR',1.05,.20)
 for x in (-1.05,1.05):
  bezier('Independent copper lead',[(x,.78,.47),(x,.90,.59),(x*.90,1.08,.55),(x*.8,1.20,.42)],oxide,depth=.022)
 tag('LEFT',-1.05,-.53,.83);tag('RIGHT',1.05,-.53,.90)
 cube('Raised return indicator bridge',(0,1.02,.53),(1.55,.30,.13),steel,bevel=.025)
 for i,x in enumerate([-.43,0,.43]):lamp('ST_Indicator'+str(i),x,1.02)
 tag('RETURNING RHYTHM',0,1.28,1.95,.11)
 lever('ST_Quiet',-1.83,-.84);tag('QUIET',-1.83,-1.16,.68,.105)
 lever('ST_Observe',1.83,-.84);tag('LISTEN',1.83,-1.16,.80,.105)
 # The observation dial moves as the native still-time receipt accumulates.
 cyl('Quiet response meter',(.02,-.89,.42),.36,.09,steel)
 ring('Quiet dial bronze bezel',(.02,-.89,.49),.32,.029,oxide)
 cyl('Quiet meter cream face',(.02,-.89,.495),.272,.025,cream)
 for i in range(9):
  a=math.pi*.15+i*math.pi*.70/8
  o=cube('Quiet meter tick',(.02+math.cos(a)*.226,-.89+math.sin(a)*.226,.518),(.032,.014,.006),dark,bevel=.003);o.rotation_euler.z=a
 g=group('ST_Timer',(.02,-.89,.53));cube('Quiet meter hand',(0,.12,0),(.035,.24,.013),dark,g,bevel=.008)
elif mode=='patterned':
 # Engraved spiral surface and five actual contact studs. The numbered
 # buttons are gone: the player traces or touches the physical spiral.
 cube('Inset optical glass plate',(0,.19,.42),(3.84,1.88,.115),lensgreen,bevel=.10)
 cube('Etched substrate',(0,.19,.475),(3.67,1.72,.025),dark,bevel=.06)
 points=[(-1.54,.26),(-.55,.83),(1.45,.28),(.43,-.53),(-.39,.12)]
 bezier('Etched spiral brass inlay',[(x,y,.501) for x,y in points],oxide,depth=.022)
 for i,(x,y) in enumerate(points):
  cyl('Glass stud fixed ring',(x,y,.51),.16,.04,oxide,v=24)
  g=group('ST_Node'+str(i),(x,y,.54))
  cyl('Trace stud movable brass',(0,0,.0),.092,.06,brass,g,v=32)
  cyl('Trace stud green lens',(0,0,.045),.062,.035,lensgreen,g,v=32)
  # Discreet etched tick count identifies order without overlay answer buttons.
  for j in range(i+1):
   cube('Spiral ordinal etching '+str(i)+' '+str(j),(x-.055+(j-i*.5)*.035,y-.19,.511),(.022,.06,.01),cream,bevel=.001)
 tag('GLASS SPIRAL / TRACE FROM FIRST MARK',0,1.27,3.5,.11)
 lever('ST_Quiet',-1.80,-.83);tag('STILL',-1.80,-1.18,.73,.105)
 cyl('Stillness spindle housing',(1.8,-.86,.45),.34,.13,steel)
 g=group('ST_Timer',(1.8,-.86,.55))
 ring('Calibrated turning spindle rim',(0,0,0),.27,.04,oxide,g)
 for i in range(8):
  a=i*math.tau/8
  o=cube('Reflective moving vane',(math.cos(a)*.17,math.sin(a)*.17,.026),(.16,.032,.026),silver,g,bevel=.007);o.rotation_euler.z=a
 cyl('Spindle central axle',(0,0,.042),.065,.11,enamel,g)
 tag('REST',1.21,-1.14,.70,.105)
elif mode=='astral':
 # Two independent experiment mechanisms: the left calibrated reflector,
 # and the right observer carriage on a three-position brass optical rail.
 cyl('Brass reflector detent base',(-1.12,.11,.43),.77,.14,steel,v=48)
 ring('Fixed witness ring',(-1.12,.11,.51),.67,.042,oxide)
 for i in range(8):
  a=i*math.tau/8;o=cube('Detent calibration mark',(-1.12+.62*math.cos(a),.11+.62*math.sin(a),.54),(.15,.025,.013),cream,bevel=.004);o.rotation_euler.z=a
 # Fixed target is the far witness, not a button.
 cube('Independent target reflector strut',(-1.12,.69,.58),(.025,.18,.09),lensgreen,bevel=.006)
 g=group('ST_Reflect',(-1.12,.11,.55))
 cyl('Rotating optical stage',(0,0,.035),.52,.07,oxide,g)
 cube('Polished movable reflector blade',(0,0,.22),(1.0,.13,.32),silver,g,bevel=.045)
 cube('Refractive face mounted on reflector',(0,-.08,.23),(.90,.026,.26),lavender,g,bevel=.02)
 cyl('Brass reflector handgrip',(.49,0,.40),.075,.18,oxide,g,v=24)
 tag('ROTATE REFLECTOR',-1.12,-.92,1.82,.10)
 # Independent optical track with three distinct physical slots and carriage.
 cube('Optical rail plinth',(1.12,.08,.43),(2.12,1.04,.15),enamel,bevel=.06)
 for yy in (-.26,.40):cube('Steel slide rail',(1.12,yy,.55),(1.86,.075,.06),silver,bevel=.024)
 for x in (.40,1.12,1.84):cyl('Carriage detent socket',(x,-.265,.59),.07,.04,oxide,v=20)
 g=group('ST_Carriage',(.40,.08,.60));cube('Sliding brass optical carriage',(0,0,.04),(.55,.72,.10),oxide,g,bevel=.025)
 mesh=bpy.data.meshes.new('Faceted optical prism mesh')
 mesh.from_pydata([(-.22,-.075,.0),(.22,-.075,0),(0,-.075,.42),(-.22,.075,0),(.22,.075,0),(0,.075,.42)],[],[(0,1,2),(3,5,4),(0,3,4,1),(1,4,5,2),(2,5,3,0)])
 mesh.update();prism=bpy.data.objects.new('Independently articulated triangular optical prism',mesh);bpy.context.collection.objects.link(prism);prism.parent=g;prism.location=(0,.06,.12);mesh.materials.append(lavender)
 bevel=prism.modifiers.new('Optical edge polish','BEVEL');bevel.width=.012;bevel.segments=2
 cube('Carriage handgrip',(0,-.25,.18),(.31,.16,.18),resin,g,bevel=.035)
 # Fixed twin apertures make differing viewpoints visible.
 for x in (.40,1.84):
  ring('Fixed survey aperture',(x,.58,.75),.14,.025,oxide,axis='Y')
 tag('SLIDE OBSERVER',1.12,1.16,1.55,.10)
 g=group('ST_Record',(1.15,-1.01,.42));cyl('Record contact bezel',(0,0,.06),.23,.13,steel,g);cyl('Record contact amber lens',(0,0,.15),.15,.063,clearamber,g)
 tag('TEST',1.65,-1.08,.62,.095)
else:raise ValueError(mode)
# Licensed source is first-party canonical reference only; this is a newly
# authored editable physical instrument, not a downloaded model.
bpy.context.preferences.filepaths.save_version=0; bpy.ops.wm.save_as_mainfile(filepath=str(MODELS/('starter-'+mode+'-master.blend')))
bpy.ops.export_scene.gltf(filepath=str(AS/('starter-'+mode+'-live.glb')),export_format='GLB',export_apply=True,export_materials='EXPORT')
# Small still render, actual runtime will also render independently via Godot.
for m in bpy.data.materials:
 name=m.name.lower()
 kind="metal" if any(t in name for t in ("brass","steel","gunmetal")) else "basalt" if "basalt" in name or "mineral" in name else "bakelite" if "bakelite" in name else "paper" if "paper" in name else ""
 if not kind or not m.use_nodes:continue
 bs=m.node_tree.nodes.get('Principled BSDF')
 if bs is None:continue
 original=tuple(bs.inputs['Base Color'].default_value)
 img=m.node_tree.nodes.new('ShaderNodeTexImage');img.image=bpy.data.images.load(str(R/'reference'/('surface-'+kind+'.webp')),check_existing=True);img.image.pack();img.projection='BOX';img.projection_blend=.3
 coord=m.node_tree.nodes.new('ShaderNodeTexCoord')
 m.node_tree.links.new(coord.outputs['Generated'],img.inputs['Vector'])
 mul=m.node_tree.nodes.new('ShaderNodeMixRGB');mul.blend_type='MULTIPLY';mul.inputs[0].default_value=.8;mul.inputs[1].default_value=original
 m.node_tree.links.new(img.outputs['Color'],mul.inputs[2]);m.node_tree.links.new(mul.outputs[0],bs.inputs['Base Color'])
 
bpy.ops.object.camera_add(location=(.25,-6.5,8.2));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,.30))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=5.8;bpy.context.scene.camera=cam
for loc,power,color in [((-3,-4,6),1200,(1,.83,.64)),((4,2,5),650,(.62,.80,1)),((0,3,4),350,(1,.79,.55))]:
 bpy.ops.object.light_add(type='AREA',location=loc);l=bpy.context.object;l.data.energy=power;l.data.color=color;l.data.shape='DISK';l.data.size=5;l.rotation_euler=(Vector((0,0,0))-l.location).to_track_quat('-Z','Y').to_euler()
scene=bpy.context.scene;scene.render.engine='CYCLES';scene.cycles.samples=28;scene.cycles.use_denoising=False;scene.render.resolution_x=900;scene.render.resolution_y=600;scene.render.resolution_percentage=100;scene.world.color=(.12,.13,.12);scene.render.filepath=str(QA/('starter-'+mode+'-preview.png'));bpy.ops.wm.save_as_mainfile(filepath=str(MODELS/('starter-'+mode+'-master.blend')));bpy.ops.render.render(write_still=True)
