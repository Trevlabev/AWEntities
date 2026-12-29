"""FOUNDRY physical-prop source. Original GreenKappa Labs geometry; Blender 4.3.
Front -Y, up +Z, orthographic pitch 26.565deg down; transparent runtime renders."""
import bpy, math, os, sys, random
from mathutils import Vector
from math import sin, cos, pi
root=os.path.dirname(os.path.abspath(__file__))
for directory in ("source","renders"):
    os.makedirs(os.path.join(root,directory),exist_ok=True)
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
def transcript():
    # A field note visibly held by an impossible, stony reading apparatus.
    cube("Stepped plinth foot",(0,0,.11),(1.65,.85,.22),'stone',.045)
    cube("Stepped plinth",(0,.05,.29),(1.45,.72,.18),'slate',.025)
    cube("Central mineral backing",(0,.1,1.0),(1.02,.43,1.28),'stone',.045)
    for s in [-1,1]:
        cube("Layered buttress",(s*.62,.06,.91),(.18,.58,1.25),'slate',.025,rot=(0,s*-.10,0))
        cube("Narrow brass inlay",(s*.52,-.145,.94),(.028,.026,1.03),'brass',.003)
        for z in [.44,1.43]:screw(s*.5,-.155,z,'edge',.035)
    cube("Document backing",(0,-.19,1.00),(.92,.08,1.05),'brass',.025)
    cube("Folded training page",(0,-.248,1.00),(.79,.025,.92),'paper',.018)
    txt("Field note heading","FIELD NOTE", (0,-.277,1.35),.083)
    # Geometric sketch: landing, two lit pillars, the distant doorway.
    line('Landing sketch',[(-.31,-.276,.90),(0,-.276,.72),(.31,-.276,.90),(0,-.276,1.09),(-.31,-.276,.90)],.013,'ink')
    for x in [-.23,.23]:
        line('Illuminated pillar',[(x,-.277,.93),(x,-.277,1.18)],.026,'ink')
        cylinder('Ink lamp mark',(x,-.285,1.20),.035,.004,'teal',verts=24)
    line('Door outline',[(-.095,-.28,.94),(-.095,-.28,1.19),(.095,-.28,1.19),(.095,-.28,.94)],.014,'ink')
    txt("Name on training sheet","JUNE",(0,-.278,.62),.095)
    for x in [-.31,.31]: cube("Brass document clip",(x,-.29,1.45),(.12,.035,.10),'edge',.012)
    cube("Folded ticket tucked underneath",(.30,-.29,.63),(.27,.033,.13),'white',.012,rot=(0,.13,0))
def relay(silent=False):
    cube("Wall-mounted steel backplate",(0,0,.78),(1.02,.19,1.45),'iron',.05)
    cube("Weathered switch housing",(0,-.13,.78),(.91,.29,1.30),'steel',.06)
    cube("Recessed matte face",(0,-.294,.78),(.76,.05,1.12),'iron',.035)
    for x in [-.32,.32]:
        for z in [.30,1.26]:screw(x,-.33,z)
    for z in [.45,1.10]:
        cube("Enamel label mount",(0,-.33,z),(.50,.025,.13),'black',.009)
    txt("Announcement circuit label","ANNOUNCE",(0,-.352,1.10),.077,'white')
    txt("Exit circuit label","EXIT",(0,-.352,.45),.09,'white')
    for z,mat in [(1.25,'black' if silent else 'amber'),(.63,'white')]:
        cylinder("Brass lamp rim",(0,-.36,z),.068,.05,'brass')
        cylinder("Glass indicator",(0,-.405,z),.047,.044,mat)
    cylinder("Switch pivot",(0,-.355,.84),.11,.07,'brass')
    cube("Insulated lever",(-.075 if silent else .075,-.42,.85),(.12,.14,.27),'black',.035,rot=(0,.49 if silent else -.49,0))
    cube("Lever grip",(-.13 if silent else .13,-.45,.74),(.17,.16,.10),'steel',.027)
    for x in [-.25,.25]:
        cylinder("Cable gland",(x,-.075,.075),.11,.12,'brass',axis='Z')
        line("Armored cable",[(x,-.075,.05),(x,-.075,-.08),(x*1.35,-.06,-.18)],.052,'black')
def marker(marked=False):
    # Architectural shopfront siding and a fresh chalk witness mark, not a relay box.
    cube("Weathered timber backing",(0,.08,.65),(1.02,.20,1.30),'wood',.035)
    for x in [-.32,0,.32]:
        cube("Individual painted pilaster board",(x,-.055,.65),(.30,.13,1.27),'steel',.02)
    cube("Bottom moulding",(0,-.09,.10),(1.07,.18,.16),'iron',.035)
    cube("Upper moulding",(0,-.09,1.23),(1.07,.18,.12),'iron',.025)
    for x,z in [(-.34,.18),(.34,.18),(-.34,1.13),(.34,1.13)]:screw(x,-.145,z,'iron',.03)
    # Deliberate neutral blank paint scuffs do not reveal the unmade mark.
    for i in range(9):
        x=-.42+i*.098; z=.28+(i%3)*.14
        line("Old weather scratches",[(x,-.126,z),(x+.04,-.126,z+.04)],.004,'slate')
    if marked:
        line("Player's committed chalk mark",[(-.31,-.131,.79),(-.18,-.132,.78),(.02,-.135,.80),(.22,-.132,.785),(.35,-.130,.80)],.027,'chalk')
def bag():
    # Round stitched canvas body; full silhouette plus tag and carry handles.
    cube("Canvas satchel body",(0,0,.48),(1.55,.66,.90),'canvas',.16)
    cube("Filled front pocket",(0,-.34,.36),(1.20,.19,.52),'canvaslight',.10)
    cube("Pocket flap",(0,-.442,.58),(1.24,.10,.25),'canvas',.06)
    cube("Reinforced leather base",(0,0,.10),(1.49,.67,.13),'leather',.055)
    for x in [-.52,.52]:
        cube("Reinforcing leather strap",(x,-.413,.45),(.10,.04,.69),'leather',.014)
        cube("Buckle frame",(x,-.452,.52),(.15,.04,.13),'brass',.017)
        cube("Buckle center",(x,-.480,.52),(.089,.018,.072),'leather',.010)
        cube('Leather loop anchor',(x,.01,.89),(.15,.18,.16),'leather',.03)
    line('Curved stitched leather handle',[(.52*cos(pi*t/32),.03,.89+.34*sin(pi*t/32)) for t in range(33)],.058,'leather')
    for x in [-.50,.5]:
        for j in range(9):
            z=.17+j*.071;line("Stitch",[(x-.025,-.443,z),(x+.024,-.443,z)],.004,'thread')
    line("Main zipper arc",[(-.62,-.22,.84),(-.36,-.27,.87),(0,-.28,.88),(.38,-.27,.87),(.62,-.22,.84)],.021,'iron')
    for i in range(18):
        x=-.55+1.1*i/17;line("Zip teeth",[(x,-.294,.864),(x,-.245,.875)],.009,'brass')
    # A cassette attached to strap is established evidence, but no speculative labels.
    cube("Tape on the carrying strap",(.66,-.49,.76),(.41,.12,.27),'black',.035,rot=(0,-.16,0))
    cube("Cassette label",(.66,-.56,.80),(.31,.02,.08),'paper',.009,rot=(0,-.16,0))
    for x in [.57,.75]:cylinder("Cassette spool",(x,-.567,.73),.043,.025,'white',verts=24)
    line("Tape tether",[(.54,-.40,.94),(.76,-.43,.92),(.79,-.49,.82)],.028,'thread')
def ticket():
    # Punched ticket, raised folded edge and stamped legible high-res lettering.
    cube("Heavy paper ticket",(0,0,.03),(1.8,.96,.06),'paper',.035)
    cube("Folded return stub",(.72,0,.065),(.33,.96,.055),'white',.025,rot=(0,.045,0))
    rot=(0,0,0)
    txt("Destination","STILLWATER",(-.21,.30,.072),.15,'ink',rot)
    txt("Printed departure","11:17",(-.27,.05,.072),.25,'ink',rot)
    txt("Printed platform","PLATFORM III",(-.27,-.22,.072),.125,'ink',rot)
    for yy in [-.38,-.24,-.1,.04,.18,.32]:
        cylinder("Perforated stub dot",(.51,yy,.067),.018,.012,'ink',axis='Z',verts=12)
    for x in [.62,.78]:cylinder("Punch mark",(x,.18,.098),.045,.012,'ink',axis='Z',verts=24)
    line("Printed divider",[(-.73,-.34,.072),(.35,-.34,.072)],.011,'ink')
def dispatch():
    cube("Weathered clipboard",(0,0,.02),(1.18,1.68,.10),'wood',.035)
    cube("Station dispatch document",(0,-.02,.09),(1.02,1.46,.045),'paper',.024)
    cube("Metal clipboard spring",(0,.62,.14),(.52,.20,.075),'steel',.025)
    txt("Dispatch heading","DISPATCH",(0,.40,.12),.15,'ink',(0,0,0))
    line("Column divider",[(-.23,.25,.122),(-.23,-.61,.122)],.009,'ink')
    for i in range(5):
        y=.13-.145*i;line("Rule",[(-.46,y,.122),(.46,y,.122)],.008,'ink')
        line("Repeated passenger field",[(-.42,y+.045,.122),(-.29,y+.045,.122)],.019,'ink')
        txt("Repeated departure","11:17",(.02,y+.05,.124),.083,'ink',(0,0,0))
    # Empty departure acknowledgement column is visible and unfilled.
def latch():
    cube("Dark door jamb",(0,0,.78),(.68,.22,1.56),'wood',.023)
    cube("Recessed strike assembly",(0,-.138,.78),(.43,.07,1.14),'iron',.04)
    cube("Brass latch plate",(0,-.19,.78),(.37,.065,1.04),'brass',.04)
    for z in [.32,1.24]:screw(0,-.235,z,'iron',.043)
    cylinder("Keyhole head",(0,-.237,.72),.082,.015,'black')
    cube("Keyhole stem",(0,-.24,.60),(.08,.014,.17),'black',.012)
    # Four pre-existing scratch marks in the brass; fifth added only from existing state if needed.
    for i in range(4):
        z=.85+i*.065;line("Observed scratch %d"%(i+1),[(.065,-.235,z),(.145,-.235,z+.043)],.008,'edge')
    line('Fifth fresh scratch beside the keyhole',[(-.15,-.235,.75),(-.065,-.235,.79)],.012,'edge')
    cube("Upper bolt opening",(0,-.238,1.09),(.17,.018,.14),'black',.012)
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
jobs={'astral-training-transcript':(transcript,(0,0,.82),2.05,.55),'platform-announcement-relay':(relay,(0,0,.63),1.86,.50),'platform-announcement-relay-silent':(lambda:relay(True),(0,0,.63),1.86,.50),'dark-street-witness-marker':(marker,(0,0,.64),1.66,.30),'dark-street-witness-marked':(lambda:marker(True),(0,0,.64),1.66,.30),'june-satchel':(bag,(0,0,.58),1.95,.65),'astral-punched-ticket':(ticket,(0,0,.02),2.0,.32),'station-dispatch-record':(dispatch,(0,0,.04),1.8,.28),'staff-latch-plate':(latch,(0,0,.78),1.82,.34)}
for name,(fn,target,scale,lat) in jobs.items():
    if todo and name not in todo:continue
    reset();fn();configure(name,target,scale,lat)
