"""FOUNDRY physical-prop source. Original GreenKappa Labs geometry; Blender 4.3.
Front -Y, up +Z, orthographic pitch 26.565deg down; transparent runtime renders."""
import bpy, math, os, sys, random
from mathutils import Vector
from math import sin, cos, pi
root=os.path.dirname(os.path.abspath(__file__))
for d in ("source","renders"):os.makedirs(os.path.join(root,d),exist_ok=True)
todo=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
def material(name, base, metal=0, rough=.55, noise=.1, scale=28, emission=0):
    m=bpy.data.materials.new(name); m.diffuse_color=(*base,1); m.use_nodes=True
    p=m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value=(*base,1); p.inputs["Metallic"].default_value=metal; p.inputs["Roughness"].default_value=rough
    if emission: p.inputs["Emission Color"].default_value=(*base,1); p.inputs["Emission Strength"].default_value=emission
    if noise:
        n=m.node_tree.nodes.new("ShaderNodeTexNoise"); n.inputs["Scale"].default_value=scale; n.inputs["Detail"].default_value=3
        ramp=m.node_tree.nodes.new("ShaderNodeValToRGB")
        ramp.color_ramp.elements[0].position=.18; ramp.color_ramp.elements[0].color=(*(max(0,c*(1-noise)) for c in base),1)
        ramp.color_ramp.elements[1].position=.85; ramp.color_ramp.elements[1].color=(*(min(1,c*(1+noise)) for c in base),1)
        m.node_tree.links.new(n.outputs["Fac"],ramp.inputs[0]); m.node_tree.links.new(ramp.outputs[0],p.inputs["Base Color"])
        bump=m.node_tree.nodes.new("ShaderNodeBump"); bump.inputs["Strength"].default_value=min(noise,.4); bump.inputs["Distance"].default_value=.025
        m.node_tree.links.new(n.outputs["Fac"],bump.inputs["Height"]); m.node_tree.links.new(bump.outputs["Normal"],p.inputs["Normal"])
    return m
def mats():
    global M
    M={k:material(k,*v) for k,v in {
       'stone':((.027,.031,.039),.22,.67,.38,18), 'slate':((.057,.064,.076),.18,.64,.32,24),
       'brass':((.36,.23,.085),.76,.38,.34,36), 'edge':((.53,.37,.14),.67,.29,.2,48),
       'steel':((.14,.19,.20),.54,.53,.34,28), 'iron':((.036,.047,.052),.60,.57,.3,28),
       'black':((.015,.019,.022),.1,.7,.1,30),'paper':((.68,.54,.32),0,.81,.20,56),
       'white':((.8,.78,.65),0,.67,.04,42),'ink':((.056,.062,.063),0,.9,.05,40),
       'amber':((.83,.28,.035),.14,.29,.1,36,.35),'teal':((.18,.48,.50),.21,.32,.05,28,.24),
       'canvas':((.09,.115,.08),0,.82,.27,72),'canvaslight':((.14,.17,.105),0,.86,.20,85),
       'leather':((.19,.105,.061),.0,.52,.22,60),'thread':((.48,.40,.26),0,.78,.1,80),
       'wood':((.23,.115,.054),0,.61,.32,26),'chalk':((.91,.85,.65),0,.91,.08,38),
    }.items()}
def objmat(o, mat):
    if mat: o.data.materials.append(M[mat])
    return o
def cube(n,loc,dims,mat,b=.02,rot=None):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc); o=bpy.context.object; o.name=n
    o.dimensions=dims; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if rot:o.rotation_euler=rot
    if b: mod=o.modifiers.new("Machined or worn edge","BEVEL"); mod.width=b; mod.segments=3
    o.modifiers.new("Weighted corner normals","WEIGHTED_NORMAL")
    return objmat(o,mat)
def cylinder(n,loc,r,depth,mat,axis='Y',verts=48):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts,radius=r,depth=depth,location=loc)
    o=bpy.context.object; o.name=n
    if axis=='Y':o.rotation_euler.x=pi/2
    if axis=='X':o.rotation_euler.y=pi/2
    bevel=o.modifiers.new("Rounded rim","BEVEL");bevel.width=min(.012,r*.13);bevel.segments=3
    o.modifiers.new("Weighted normals","WEIGHTED_NORMAL")
    return objmat(o,mat)
def line(n,points,r,mat):
    c=bpy.data.curves.new(n,'CURVE');c.dimensions='3D';c.bevel_depth=r;c.bevel_resolution=3
    s=c.splines.new('POLY');s.points.add(len(points)-1)
    for p,co in zip(s.points,points):p.co=(*co,1)
    o=bpy.data.objects.new(n,c);bpy.context.collection.objects.link(o);return objmat(o,mat)
def txt(n,s,loc,size,mat='ink',rotation=(pi/2,0,0),align='CENTER'):
    cu=bpy.data.curves.new(n,'FONT');cu.body=s;cu.size=size;cu.align_x=align;cu.align_y='CENTER';cu.extrude=.0005
    o=bpy.data.objects.new(n,cu);bpy.context.collection.objects.link(o);o.location=loc;o.rotation_euler=rotation;objmat(o,mat);return o
def screw(x,y,z,mat='brass',r=.045):
    cylinder("Slotted fastener",(x,y,z),r,.035,mat);line("Screw slot",[(x-r*.6,y-.02,z),(x+r*.6,y-.02,z)],.007,'iron')
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True); mats()
def configure(name, target, scale, lateral=0.0):
    sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.samples=96;sc.cycles.use_denoising=False;sc.cycles.adaptive_threshold=.025
    sc.render.threads_mode='FIXED';sc.render.threads=4
    sc.render.resolution_x=640;sc.render.resolution_y=640;sc.render.resolution_percentage=100
    sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA';sc.render.film_transparent=True
    sc.world=bpy.data.worlds.new('Neutral atmospheric studio');sc.world.use_nodes=True
    sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.22,.25,.28,1);sc.world.node_tree.nodes.get('Background').inputs[1].default_value=.48
    def light(n,loc,power,size,color):
        bpy.ops.object.light_add(type='AREA',location=loc);o=bpy.context.object;o.name=n;o.data.energy=power;o.data.shape='DISK';o.data.size=size;o.data.color=color;o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
    light('Soft warm key',(-3,-5,5),470,4,(1,.86,.72));light('Cool fill',(3,-2,3),270,3,(.66,.82,1));light('High rear edge',(1,3,5),380,3,(.85,.90,1))
    bpy.ops.object.camera_add(location=Vector(target)+Vector((lateral,-10,5)));cam=bpy.context.object;cam.name='Calibrated 2.5D camera';cam.rotation_euler=(Vector(target)-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=scale;sc.camera=cam
    sc.view_settings.view_transform='AgX';sc.view_settings.look='AgX - Medium High Contrast'
    sc.render.filepath=os.path.join(root,'renders',name+'.png')
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(root,'source',name+'.blend'))
    bpy.ops.render.render(write_still=True)
    print('PRODUCED',name,flush=True)
def extra():
 M.update({
  'screen':material('Smoked teal display glass',(.025,.087,.084),.28,.24,.12,24),
  'cyan':material('Arcane signal glass',(.08,.56,.52),.13,.27,.05,60,.85),
  'magenta':material('Muted memetic instrumentation',(.42,.13,.31),.22,.32,.16,32,.25),
  'goldlit':material('Astral instrument lamp',(.60,.38,.10),.25,.32,.09,32,.45),
  'pattern':material('Patterned blue instrumentation',(.13,.35,.60),.28,.31,.12,45,.40),
  'porcelain':material('Pale ceramic insulator',(.49,.52,.45),.12,.37,.09,70)
 })
def monitor(x,z,w,h,name):
 cube(name+' outer chassis',(x,0,z),(w,.32,h),'iron',.06)
 cube(name+' worn bezel',(x,-.18,z),(w-.08,.055,h-.08),'steel',.03)
 cube(name+' recessed display',(x,-.218,z),(w-.18,.032,h-.20),'screen',.028)
 for xx in [x-w/2+.075,x+w/2-.075]:
  for zz in [z-h/2+.075,z+h/2-.075]:screw(xx,-.242,zz,'brass',.027)
def chassis(kind):
 extra()
 cube('Reinforced metal plinth',(0,0,.10),(2.20,.76,.19),'iron',.07)
 cube('Lower rack casing',(0,0,.30),(2.08,.64,.28),'steel',.055)
 for x in [-.90,-.33,.25,.86]:
  cube('Individual removable module',(x,-.32,.30),(.38,.055,.20),'iron',.014)
  cube('Frame lip',(x,-.35,.30),(.28,.024,.10),'brass',.014)
 for x in [-1.02,1.02]:
  screw(x,-.36,.32,'edge',.03)
 # Main station uses the same footprint and deck height for all starter pods.
 cube('Horizontal worktop',(0,.03,.48),(2.17,.76,.13),'slate',.04)
 for x in [-.95,.95]:cube('Side upright',(x,.06,.86),(.16,.54,.64),'iron',.025)
 cube('Upper backplane',(0,.16,.96),(1.84,.27,.90),'steel',.045)
 for x in [-.77,.77]:
  cube('Top housing',(x,.11,1.43),(.37,.35,.08),'iron',.018)
  for i in range(5):
   cube('Vent',(x-.11+i*.055,-.08,1.41),(.022,.028,.12),'black',.004)
 # Individual switches and independent lamps on the shared lower deck.
 for i in range(8):
  x=-.84+i*.24
  cylinder('Mechanical indicator flange',(x,-.38,.55),.039,.047,'brass')
  cylinder('Indicator lens',(x,-.409,.55),.024,.025,kind if i in (1,5) else ('amber' if i%3==0 else 'white'))
def memetic():
 chassis('magenta')
 monitor(-.36,1.05,1.03,.65,'Signal oscilloscope')
 pts=[(-.77+i*.84/55,-.243,1.05+.15*sin(i*.48)*(.45+.42*sin(i*.17))) for i in range(56)]
 line('Measured waveform',pts,.012,'magenta')
 for x in [-.62,-.57,.55,.61]:
  cube('Tuned receiver grille',(x,-.24,.72),(.026,.026,.13),'brass',.005)
 # Twin audio receiver/dial assemblies and muted analog indicators.
 cylinder('Receiver flange',(.55,-.25,1.17),.28,.10,'iron')
 cylinder('Worn ferrite ring',(.55,-.315,1.17),.22,.09,'steel')
 cylinder('Receiver diaphragm',(.55,-.37,1.17),.15,.03,'magenta')
 for i in range(8):
  a=i*pi/4;line('Receiver radial mark',[(.55+.17*cos(a),-.387,1.17+.17*sin(a)),(.55+.22*cos(a),-.387,1.17+.22*sin(a))],.007,'brass')
 for x in [.30,.56,.80]:
  cylinder('Receiver control knob',(x,-.26,.88),.06,.09,'brass')
 txt('Instrument family','MEMETIC',(0,-.358,.39),.09,'white')
def patterned():
 chassis('pattern')
 monitor(0,1.02,1.67,.69,'Recursive lattice display')
 for size in [.12,.19,.28]:
  for x in [-.43,.43]:
   line('Nested closed measuring frame',[(x-size,-.242,1.04-size),(x+size,-.242,1.04-size),(x+size,-.242,1.04+size),(x-size,-.242,1.04+size),(x-size,-.242,1.04-size)],.009,'pattern')
 for i in range(5):
  x=-.24+i*.12
  line('Measured alignment ticks',[(x,-.242,.90),(x,-.242,1.18)],.005,'cyan')
 for x in [-.70,-.35,0,.35,.70]:
  cube('Discrete sequencer button',(x,-.30,.71),(.16,.15,.08),'porcelain',.025)
 txt('Instrument family','PATTERNED',(0,-.358,.39),.09,'white')
def astral():
 chassis('goldlit')
 monitor(-.46,1.05,.87,.64,'Observation display')
 for k in range(3):
  a=.11+k*.055
  line('Offset projection',[(-.46,-.242,1.05+a),(-.46+a,-.242,1.05),(-.46,-.242,1.05-a),(-.46-a,-.242,1.05),(-.46,-.242,1.05+a)],.009,'goldlit')
 cylinder('Dimensional lens bracket',(.49,-.275,1.08),.32,.09,'iron')
 cylinder('Precision brass rim',(.49,-.327,1.08),.27,.065,'brass')
 cylinder('Smoked optical element',(.49,-.366,1.08),.205,.04,'screen')
 for i in range(6):
  a=i*pi/3;line('Lens calibration ribs',[(.49+.06*cos(a),-.391,1.08+.06*sin(a)),(.49+.20*cos(a),-.391,1.08+.20*sin(a))],.012,'goldlit')
 bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=.082,location=(.49,-.40,1.08));o=bpy.context.object;o.name='Suspended reference facet';o.scale=(.8,.39,1.23);objmat(o,'stone')
 for x in [.20,.50,.80]:
  cylinder('Fine adjustment wheel',(x,-.26,.72),.07,.09,'brass')
 txt('Instrument family','ASTRAL',(0,-.358,.39),.09,'white')
jobs={'lab-memetic-terminal':memetic,'lab-patterned-terminal':patterned,'lab-astral-terminal':astral}
for name,fn in jobs.items():
 if todo and name not in todo:continue
 reset();fn();configure(name,(0,0,.76),2.40,1.2)
