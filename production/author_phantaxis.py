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

# A distinct tribunal observatory: cut black mineral, gold inlays, a twin-optic
# station with separately moving witness and actual transverse survey carriage.
base()
# Chipped layered stones and raised optical altar frame.
for x in [-1.78,1.78]:
 c=cube('Carved flanking mineral buttress',(x,.37,.46),(.52,1.45,.32),basalt,bevel=.07);c.rotation_euler.z=.09 if x<0 else -.09
 for yy in [-.20,.20,.6]:
  o=cube('Gold architectural seam',(x,yy,.64),(.29,.021,.014),edge,bevel=.003);o.rotation_euler.z=.4 if x<0 else -.4
cube('Elevated observation sill',(0,.77,.35),(3.45,1.02,.15),deep,bevel=.07)
for x in [-1.26,1.26]:
 cyl('Independent socket',(x,.73,.47),.48,.14,basalt,v=8);ring('Fine fixed ring',(x,.73,.56),.43,.018,edge)
# One optical image is attached to a physically moving witness plate, the
# other is the unchanging source reading. Surface art derives from canonical AWE-110.
def optical_plate(name,x,texture_name,echo=False):
 g=group(name,(x,.72,.58));cube('Braided optical plate support',(0,0,.07),(.88,.88,.16),basalt,g,bevel=.045)
 cube('Recessed thin brass bezel',(0,0,.16),(.89,.89,.035),brass,g,bevel=.035)
 cube('Optical viewing field',(0,0,.181),(.79,.79,.025),deep,g,bevel=.025)
 q=group('Angled viewing plate',(0,0,.20));q.parent=g;q.rotation_euler.x=.18
 printed_face('Canonical optical image '+name,texture_name,(0,0,.018),.77,.77,q)
 for i in range(4):
  a=math.pi/4+i*math.pi/2;cyl('Metal witness retainer',(.43*math.cos(a),.43*math.sin(a),.21),.037,.028,edge,g,v=14)
 return g
optical_plate('PW_Echo',-1.26,'phantaxis-reflected-optic.png',True)
optical_plate('PW_Body',1.26,'phantaxis-stable-optic.png')
# The two fixed target dots give separate readings, never a decorative UI choice.
for x in [-1.26,1.26]:
 cyl('Fixed optical site',(x,.05,.39),.10,.07,glass,v=24)
 ring('Delicate calibration line',(x,.05,.43),.19,.014,brass)
# Brass rail and engraved stops. Moving carriage is one independent assembly.
cube('Transverse obsidian guide',(0,-.27,.34),(3.75,.56,.12),deep,bevel=.04)
for yy in [-.45,-.09]:cube('Transverse gold rail',(0,yy,.46),(3.60,.065,.065),brass,bevel=.025)
for x in [-1.27,0,1.27]:
 cyl('Physical detent socket',(x,-.49,.49),.075,.02,edge,v=24)
 q=cube('Fine transverse engraving',(x,-.66,.31),(.02,.11,.012),edge,bevel=.004)
g=group('PW_Lens',(0,-.27,.51));cube('Independent slide carriage',(0,0,.04),(.79,.58,.11),brass,g,bevel=.055)
for x in [-.27,.27]:cube('Obsidian carriage arm',(x,0,.28),(.14,.34,.44),basalt,g,bevel=.035)
ring('Crowned lens frame',(0,0,.49),.28,.038,edge,g,'Y');cyl('Teal movable witness lens',(0,0,.49),.23,.08,glass,g,'Y')
cube('Wide textured physical handgrip',(0,-.25,.17),(.55,.15,.12),wood,g,bevel=.045)
for x in [-.27,.27]:cyl('Brass locator pin',(x,0,.63),.035,.10,edge,g,v=20)
# Real press-contact is independent of the carriage position.
contact=group('PW_Seal',(0,-1.01,.34));cyl('Confirm contact recessed holder',(0,0,.035),.22,.125,deep,contact,v=12);ring('Gold receiving collar',(0,0,.12),.17,.038,edge,contact);cyl('Amber witness contact',(0,0,.13),.13,.05,amber,contact)
label('RECORD',(1.06,-1.04,.312),.12);label('VIEWPOINT / SLIDE',(-1.14,-1.04,.312),.105)
# Enamel labels are not choices; they identify the two independent optical surfaces.
for x,s in [(-1.26,'WITNESS / A'),(1.26,'WITNESS / B')]:label(s,(x,1.18,.312),.11)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(MODELS/'phantaxis-optics-master.blend'))
bpy.ops.export_scene.gltf(filepath=str(AS/'phantaxis-optics-live.glb'),export_format='GLB',export_apply=True,export_materials='EXPORT')
for m in bpy.data.materials:
 name=m.name.lower();kind='metal' if any(t in name for t in ('brass','steel','gunmetal')) else 'basalt' if 'basalt' in name or 'mineral' in name else 'wood' if 'wood' in name else 'paper' if 'paper' in name else ''
 if not kind or not m.use_nodes or 'canonical optical image' in name:continue
 bs=m.node_tree.nodes.get('Principled BSDF')
 if bs is None:continue
 sample=R/'reference'/('surface-'+kind+'.webp')
 if not sample.exists():continue
 original=tuple(bs.inputs['Base Color'].default_value);img=m.node_tree.nodes.new('ShaderNodeTexImage');img.image=bpy.data.images.load(str(sample),check_existing=True);img.image.pack();img.projection='BOX';img.projection_blend=.3;coord=m.node_tree.nodes.new('ShaderNodeTexCoord');m.node_tree.links.new(coord.outputs['Generated'],img.inputs['Vector'])
 mul=m.node_tree.nodes.new('ShaderNodeMixRGB');mul.blend_type='MULTIPLY';mul.inputs[0].default_value=.8;mul.inputs[1].default_value=original;m.node_tree.links.new(img.outputs['Color'],mul.inputs[2]);m.node_tree.links.new(mul.outputs[0],bs.inputs['Base Color'])
bpy.ops.object.camera_add(location=(.25,-6.5,8.2));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,.30))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=5.8;bpy.context.scene.camera=cam
for loc,power,color in [((-3,-4,6),1200,(1,.83,.64)),((4,2,5),650,(.62,.80,1)),((0,3,4),350,(1,.79,.55))]:
 bpy.ops.object.light_add(type='AREA',location=loc);l=bpy.context.object;l.data.energy=power;l.data.color=color;l.data.shape='DISK';l.data.size=5;l.rotation_euler=(Vector((0,0,0))-l.location).to_track_quat('-Z','Y').to_euler()
scene=bpy.context.scene;scene.render.engine='CYCLES';scene.cycles.samples=24;scene.cycles.use_denoising=True;scene.render.resolution_x=900;scene.render.resolution_y=600;scene.render.resolution_percentage=100;scene.world.color=(.12,.13,.12);scene.render.filepath=str(QA/'phantaxis-optics-preview.png');bpy.ops.wm.save_as_mainfile(filepath=str(MODELS/'phantaxis-optics-master.blend'));bpy.ops.render.render(write_still=True)
