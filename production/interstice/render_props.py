import bpy, math, os, sys
from mathutils import Vector
root=os.path.dirname(__file__)
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
def material(n,c,metal=0,rough=.38,em=0):
 m=bpy.data.materials.new(n);m.use_nodes=True;p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*c,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
 if em:p.inputs['Emission Color'].default_value=(*c,1);p.inputs['Emission Strength'].default_value=em
 return m
stone=material('Obsidian ceramic',(.055,.08,.09),.16,.36)
brass=material('Antique brass',(.48,.33,.18),.82,.26)
steel=material('Brushed nickel',(.25,.35,.38),.72,.3)
glass=material('Resonance enamel',(.04,.24,.23),.48,.17,.3)
glow=material('Conductive green glass',(.09,.61,.5),.4,.2,1.2)
white=material('Pale signal',(.64,.83,.78),.25,.31,.6)
wood=material('Vegetal ceramic',(.15,.25,.13),.03,.7)
def bevel(o,r=.045):
 mod=o.modifiers.new('Machined edges','BEVEL');mod.width=r;mod.segments=3;o.modifiers.new('Normals','WEIGHTED_NORMAL')
def move(o,col):
 for c in list(o.users_collection):c.objects.unlink(o)
 col.objects.link(o)
def box(col,n,loc,dim,m,r=.04):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object;o.name=n;o.dimensions=dim;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(m);bevel(o,r);move(o,col);return o
def cylinder(col,n,loc,r,depth,m,vertices=64):
 bpy.ops.mesh.primitive_cylinder_add(vertices=vertices,radius=r,depth=depth,location=loc);o=bpy.context.object;o.name=n;o.data.materials.append(m);bevel(o,.02);move(o,col);return o
def torus(col,n,loc,r,w,m,rotation=(0,0,0)):
 bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=w,major_segments=72,minor_segments=12,location=loc,rotation=rotation);o=bpy.context.object;o.name=n;o.data.materials.append(m);move(o,col);return o
def base(col,shape='square'):
 if shape=='square':
  box(col,'Recessed instrument foot',(0,0,.12),(2.4,1.9,.24),stone,.11);box(col,'Machined top fascia',(0,0,.29),(2.25,1.75,.13),steel,.045)
 else:
  cylinder(col,'Recessed circular base',(0,0,.14),1.2,.28,stone);cylinder(col,'Inset conductive rim',(0,0,.31),1.09,.08,brass)
def screwbank(col,x,y,z):
 for k in range(4):cylinder(col,'Captive turned brass screw',(x+(k-1.5)*.26,y,z),.052,.04,brass,16)
def console(col,large=False):
 base(col);box(col,'Angled pedestal',(0,.18,.71),(1.35,1.07,.86),stone,.1)
 box(col,'Keyboard mount',(0,-.10,1.22),(2.1,1.32,.15),steel,.05)
 panel=box(col,'Recessed green instrument window',(0,.24,1.36),(1.75,.68,.11),glass,.035);panel.rotation_euler.x=.13
 for i in range(5):box(col,'Status trace '+str(i),(-.68+i*.33,.25,1.43),(.20,.25,.03),glow if i==2 else steel,.01)
 for i in range(6):cylinder(col,'Tactile actuator',(-.75+i*.3,-.48,1.34),.073,.08,brass if i%2 else stone,24)
 screwbank(col,0,-.82,.37)
def anchor(col):
 base(col,'circle')
 for i in range(3):
  r=.92-i*.22;torus(col,'Grounded conductor '+str(i),(0,0,.4+i*.015),r,.035,glow if i==1 else brass)
 for k in range(3):
  a=k*math.tau/3; x=.88*math.cos(a); y=.88*math.sin(a)
  cylinder(col,'Stabilizer tower',(x,y,.82),.16,.75,steel,12);cylinder(col,'Amber-green insulator',(x,y,1.22),.14,.1,glow,16)
 torus(col,'Return aperture', (0,0,1.03),.7,.065,brass,(math.pi/2,0,0))
 torus(col,'Inner harmonic', (0,0,1.03),.53,.035,glow,(math.pi/2,0,0))
def habitat(col):
 base(col);box(col,'Low planter',(0,.2,.57),(1.78,1.05,.36),stone,.09);box(col,'Vegetal habitat substrate',(0,.2,.76),(1.61,.90,.08),wood,.03)
 for x,y,h in [(-.55,.1,.32),(.24,.28,.42),(.6,-.05,.24)]:
  for k in range(5):
   bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=.23,location=(x+math.cos(k*1.25)*.13,y+math.sin(k*1.25)*.13,.81+h*(1+.10*k)));o=bpy.context.object;o.name='Broad mineral foliage';o.scale=(.57,.57,1.25);o.data.materials.append(wood);move(o,col)
 box(col,'Observation transparent instrument', (0,-.54,.62),(1.2,.24,.32),steel)
 for i in range(3):box(col,'Observation indicator',(-.36+.36*i,-.54,.80),(.16,.13,.034),glow)
def object_plinth(col):
 base(col,'circle');cylinder(col,'Specimen mount',(0,0,.56),.83,.44,stone)
 for i in range(3):torus(col,'Material restraint inlay',(0,0,.78+i*.04),.78-i*.10,.022,glow if i==1 else brass)
 for a in range(4):
  x=.94*math.cos(a*math.pi/2);y=.94*math.sin(a*math.pi/2)
  box(col,'Isolator column',(x,y,.82),(.17,.17,1.0),steel)
  cylinder(col,'Isolation cap',(x,y,1.35),.14,.08,brass,20)
def spatial(col):
 base(col,'circle');cylinder(col,'Observation hub',(0,0,.52),.58,.34,stone)
 for i in range(3):torus(col,'Lens ring '+str(i),(0,0,1.08),.87-i*.16,.06 if i==0 else .038,brass if i==0 else glow if i==2 else steel,(math.pi/2,0,i*.39))
 for x in [-.78,.78]:box(col,'Lens brace',(x,0,.69),(.14,.30,.64),stone)
def resonance(col):
 base(col,'circle')
 cylinder(col,'Acoustic core',(0,0,.61),.40,.55,steel)
 for i in range(4):torus(col,'Tuned plate '+str(i),(0,0,.39+i*.22),.98-i*.13,.048,brass if i%2==0 else steel)
 cylinder(col,'Status node',(0,0,1.21),.14,.17,glow,24)
def column(col):
 base(col,'circle')
 for i in range(5):
  h=.34+i*.38
  cylinder(col,'Machined monolith segment',(0,0,h+.14),.48-(.045*i),.27,stone,8)
  cylinder(col,'Inlaid conductor',(0,0,h+.26),.50-(.045*i),.055,brass,8)
 cylinder(col,'Raised guide light',(0,0,2.14),.19,.18,glow,12)
def observation_screen(col):
 base(col);box(col,'Insulated enclosure',(0,0,.90),(2.05,.42,1.12),stone,.09)
 box(col,'Brass frame',(0,-.23,1.02),(1.82,.07,.82),brass,.03)
 box(col,'Laminated observation surface',(0,-.285,1.02),(1.66,.04,.66),glass,.026)
 for i in range(3):
  box(col,'Observation datum',(-.58+i*.57,-.315,1.02),(.025,.012,.58),steel,.002)
 box(col,'Status transducer',(0,-.33,.54),(1.8,.13,.11),steel)
 for i in range(4):cylinder(col,'Status light',(-.58+i*.39,-.4,.62),.045,.045,glow,24)
def terrarium(col):
 base(col)
 box(col,'Raised soil recess',(0,0,.45),(1.77,1.35,.25),stone,.10);box(col,'Earth and living mineral',(0,0,.6),(1.63,1.22,.06),wood,.06)
 for x,y,h in [(-.5,-.16,.6),(.08,.2,.75),(.50,-.03,.35)]:
  cylinder(col,'Branch stem',(x,y,.61+h*.38),.035,h*.76,wood,12)
  for i in range(7):
   a=i*math.tau/7
   bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=.3,location=(x+.17*math.cos(a),y+.17*math.sin(a),.65+h*(.54+.07*i)));o=bpy.context.object;o.name='Frond leaf';o.scale=(.4,.8,.2);o.rotation_euler.z=a;o.data.materials.append(wood);move(o,col)
cases={'ics-exchange':console,'ics-anchor':anchor,'ics-habitat-pod':habitat,'ics-object-plinth':object_plinth,'ics-specimen-terminal':spatial,'ics-console':resonance,'ics-column':column,'ics-observation-screen':observation_screen,'ics-terrarium':terrarium}
cols={}
for name,fn in cases.items():
 col=bpy.data.collections.new(name);bpy.context.scene.collection.children.link(col);cols[name]=col;fn(col)
def aim(o,p):o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(3,-5,4.55));cam=bpy.context.object;aim(cam,(0,0,.65));cam.data.type='ORTHO';cam.data.ortho_scale=3.8;bpy.context.scene.camera=cam
for name,pos,pow,size,c in [('Key',(3,-4,6),430,4,(1,.88,.73)),('Fill',(-4,-1,4),220,3,(.66,.85,1)),('Rim',(0,4,5),350,3,(.64,1,.89))]:
 bpy.ops.object.light_add(type='AREA',location=pos);l=bpy.context.object;l.name=name;l.data.energy=pow;l.data.size=size;l.data.color=c;aim(l,(0,0,.5))
scene=bpy.context.scene;scene.render.engine='CYCLES';scene.cycles.samples=32;scene.cycles.use_denoising=False;scene.cycles.device='CPU';scene.world.color=(.22,.22,.22);scene.render.film_transparent=True;scene.render.resolution_x=512;scene.render.resolution_y=512;scene.render.resolution_percentage=100;scene.render.image_settings.file_format='PNG';scene.render.image_settings.color_mode='RGBA'
only=set(sys.argv[sys.argv.index('--')+1:]) if '--' in sys.argv else set()
for name,col in cols.items():
 if only and name not in only:continue
 for other,c in cols.items():c.hide_render=(other!=name)
 scene.render.filepath=root+'/'+name+'.png';bpy.ops.render.render(write_still=True)
for c in cols.values():c.hide_render=False
bpy.ops.wm.save_as_mainfile(filepath=root+'/Interstice-Props.blend')
