import bpy, math, sys, os, random
from mathutils import Vector
sys.path.insert(0,os.path.dirname(__file__))
from map_design import *
root=os.path.dirname(__file__)
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
random.seed(12)
# Physically rendered stage plate, viewed overhead for an exact tile registration.
def mat(name,rgba,metal=0,rough=.5,noise=False):
 m=bpy.data.materials.new(name);m.diffuse_color=(*rgba,1);m.use_nodes=True
 n=m.node_tree.nodes;bs=n.get("Principled BSDF");bs.inputs['Base Color'].default_value=(*rgba,1);bs.inputs['Metallic'].default_value=metal;bs.inputs['Roughness'].default_value=rough
 if noise:
  tex=n.new('ShaderNodeTexNoise');tex.inputs['Scale'].default_value=7;tex.inputs['Detail'].default_value=5
  ramp=n.new('ShaderNodeValToRGB');ramp.color_ramp.elements[0].position=.15;ramp.color_ramp.elements[0].color=(*(max(0,x*.55) for x in rgba),1);ramp.color_ramp.elements[1].position=.85;ramp.color_ramp.elements[1].color=(*(min(1,x*1.65+.011) for x in rgba),1)
  bump=n.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.22;bump.inputs['Distance'].default_value=.055
  m.node_tree.links.new(tex.outputs['Fac'],ramp.inputs['Fac']);m.node_tree.links.new(ramp.outputs['Color'],bs.inputs['Base Color']);m.node_tree.links.new(tex.outputs['Fac'],bump.inputs['Height']);m.node_tree.links.new(bump.outputs['Normal'],bs.inputs['Normal'])
 return m
void=mat('Black mineral substrate',(.018,.025,.032),.2,.7,True)
slate=mat('Nexus mineral composite',(.115,.163,.177),.22,.49,True)
aut=mat('Verdigris terrazzo',(.075,.139,.129),.19,.55,True)
obj=mat('Warm bronze slate',(.17,.133,.092),.28,.44,True)
spa=mat('Violet-grey obsidian',(.12,.112,.163),.24,.4,True)
res=mat('Light zinc stone',(.156,.17,.182),.28,.48,True)
brass=mat('Brushed pale brass',(.52,.36,.19),.8,.34,True)
rail=mat('Anodized nickel',(.3,.39,.41),.7,.32,True)
dark=mat('Deep cut recess',(.022,.034,.041),.18,.55)
light=mat('Pale signage',(.79,.83,.79),.1,.43)
teal=mat('Stabilizer enamel',(.098,.35,.32),.62,.29)
teal.node_tree.nodes.get("Principled BSDF").inputs['Emission Color'].default_value=(.08,.29,.23,1)
teal.node_tree.nodes.get("Principled BSDF").inputs['Emission Strength'].default_value=.65
def loc(x,y,z):return (x-WIDTH/2,HEIGHT/2-y,z)
def cube(name,x,y,z,sx,sy,sz,m,bevel=0):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc(x,y,z));o=bpy.context.object;o.name=name;o.dimensions=(sx,sy,sz);bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(m)
 if bevel:
  b=o.modifiers.new("Machined softened edges",'BEVEL');b.width=bevel;b.segments=2
  o.modifiers.new("Surface normals",'WEIGHTED_NORMAL')
 return o
def cyl(name,x,y,z,radius,depth,m,verts=64):
 bpy.ops.mesh.primitive_cylinder_add(vertices=verts,radius=radius,depth=depth,location=loc(x,y,z));o=bpy.context.object;o.name=name;o.data.materials.append(m);return o
def ring(name,x,y,z,r,w,m):
 bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=w,major_segments=96,minor_segments=8,location=loc(x,y,z));o=bpy.context.object;o.name=name;o.data.materials.append(m);return o
def caption(t,x,y,z,size):
 bpy.ops.object.text_add(location=loc(x,y,z));o=bpy.context.object;o.data.body=t;o.data.align_x='CENTER';o.data.align_y='CENTER';o.data.size=size;o.data.extrude=.003;o.name='Engraved '+t;o.data.materials.append(light);return o
cube('Substrate',WIDTH/2,HEIGHT/2,-.42,WIDTH,HEIGHT,.4,void)
materials={'autonomous':aut,'object':obj,'spatial':spa,'resonance':res,'nexus':slate,'concourse':slate}
# Slab cells contiguous with crisp fine seams; non-walk cells remain visibly lower.
for y in range(HEIGHT):
 for x in range(WIDTH):
  if not walk(x,y):continue
  zone=next(k for k,(a,b,c,d) in zones.items() if a<=x<=c and b<=y<=d)
  cube('Floor '+zone+f' {x}:{y}',x+.5,y+.5,0,.999,.999,.15,materials[zone],.009)
# Chamber perimeter bands, inlay only (no physical collision).
for zone,(a,b,c,d) in zones.items():
 if zone not in ['autonomous','object','spatial','resonance']:continue
 cx=(a+c+1)/2;cy=(b+d+1)/2;w=c-a+1;h=d-b+1
 for yy in [b+.12,d+.88]:cube(zone+' brass border',cx,yy,.082,w-.24,.075,.015,brass)
 for xx in [a+.12,c+.88]:cube(zone+' brass border',xx,cy,.082,.075,h-.24,.015,brass)
 caption({'autonomous':'01 / AUTONOMOUS','object':'02 / OBJECT','spatial':'03 / SPATIAL','resonance':'04 / RESONANCE'}[zone],cx,b+.55,.096,.28)
# Nexus: concentric engineered resonance dais centered exactly under arrival.
for r,m in [(3.22,brass),(2.92,rail),(2.38,teal),(1.58,rail),(.76,brass)]:ring('Anchor conductor',14.5,15.7,.10,r,.035,m)
for k in range(12):
 a=k*math.tau/12;x=14.5+3.05*math.cos(a);y=15.7+3.05*math.sin(a)
 cyl('Resonator index',x,y,.10,.13,.05,teal if k%3==0 else brass,24)
caption('INTERSTICE / NEXUS',14.5,3.2,.11,.36)
caption('PHYSICAL RELATION',14.5,19.25,.11,.24)
# Secondary engraved circulation traces and a quiet instrument court.
for x in [11.0,18.0]:
 cube('Nexus circulation inlay',x,9,.084,.07,12,.014,rail)
for r,m in [(2.45,rail),(1.7,brass),(1.15,teal)]:ring('Resonance court inlay',22.5,16,.09,r,.026,m)
for i in range(8):
 a=i*math.tau/8;cyl('Gallery index',22.5+2.25*math.cos(a),16+2.25*math.sin(a),.10,.10,.035,rail,16)
# Four larger fabricated threshold stacks on the void margin, not walk cells.
for x,y in [(1.35,4.5),(1.35,17.5),(27.65,4.5),(27.65,17.5)]:
 cube('Deep-column base',x,y,.10,.62,1.65,.58,void,.06)
 cube('Floating machined shoulder',x,y,.48,.45,1.36,.22,rail,.05)
 cube('Conductive seam',x,y,.61,.18,1.12,.034,teal)

# Physical, grounded specimen stands remain shallow inset floor artwork.
for zone,anchors in ANCHORS.items():
 for x,y in anchors:
  px=x+.5;py=y+.5;cyl(zone+' structural specimen seat',px,py,-.07,.47,.35,dark)
  ring(zone+' indexed socket',px,py,.125,.47,.043,brass if zone=='object' else rail)
  cyl('Conductor center',px,py,.115,.08,.035,teal,24)
# Partition ribs at non-walk cells form real spatial thresholds instead of four unbounded rectangles.
for x,y in sorted(WALL_CELLS):
 cube('Chamber retaining wall',x+.5,y+.5,.06,.84,.99,.57,dark,.06)
 cube('Observation rail cap',x+.5,y+.5,.39,.8,.96,.10,rail,.035)
 cube('Conductive ridge',x+.5,y+.5,.46,.18,.92,.035,brass if x==19 else teal,.015)
# Architecture occupies only non-walkable rim tiles: low terraces, ribs, suspended fins.
for x in [1,27]:
 for y in [3,6,9,14,17,20]:
  cube('Outer monumental support',x+.5,y+.5,.17,.75,.75,.58,void,.08)
  cube('Inlaid support cap',x+.5,y+.5,.46,.65,.65,.08,rail,.03)
for x in [4,7,21,24]:
 for y in [2,21]:
  if walk(x,y):continue
  cube('Observation wall',x+.5,y+.5,.13,2.15,.75,.5,dark,.06)
  cube('Observation sill',x+.5,y+.5,.36,2.05,.58,.12,slate,.03)
# Compact chamber-specific decorative channels along perimeter of walking space.
for y in [4,7,14,18]:
 for x in [2.26,9.74,19.26,26.74]:
  if walk(int(x),y):
   cube('Inset axial guide',x,y+.5,.085,.045,.7,.015,teal)
# Render with soft broad physical lighting and colored bounce.
def area(name,x,y,z,power,size,color):
 bpy.ops.object.light_add(type='AREA',location=loc(x,y,z));o=bpy.context.object;o.name=name;o.data.energy=power;o.data.shape='DISK';o.data.size=size;o.data.color=color;o.rotation_euler=(0,0,0)
area('Overhead neutral softbox',14,11,18,2700,13,(.86,.94,1))
area('Autonomous local wash',5,5,8,320,6,(.72,1,.89))
area('Bronze chamber pool',24,5,8,390,6,(1,.82,.62))
area('Spatial local wash',5,17,8,330,6,(.82,.74,1))
area('Nexus pool',14,16,10,620,8,(.71,.94,.92))
bpy.ops.object.camera_add(location=(0,0,45));cam=bpy.context.object;cam.rotation_euler=(0,0,0);cam.data.type='ORTHO';cam.data.ortho_scale=WIDTH;scene=bpy.context.scene;scene.camera=cam
scene.render.engine='CYCLES';scene.cycles.samples=32;scene.cycles.use_denoising=False;scene.cycles.device='CPU'
scene.world.color=(.18,.18,.18)
scene.view_settings.view_transform='AgX';scene.view_settings.exposure=-.58
scene.render.resolution_x=WIDTH*48;scene.render.resolution_y=HEIGHT*48;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.render.filepath=root+'/floor-interstice.png'
bpy.ops.wm.save_as_mainfile(filepath=root+'/Interstice-Floor.blend')
bpy.ops.render.render(write_still=True)
