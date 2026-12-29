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
def configure(name, target, scale, lateral=0.0, elevation=5.0):
    sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.samples=96;sc.cycles.use_denoising=False;sc.cycles.adaptive_threshold=.025
    sc.render.threads_mode='FIXED';sc.render.threads=4
    sc.render.resolution_x=640;sc.render.resolution_y=640;sc.render.resolution_percentage=100
    sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA';sc.render.film_transparent=True
    sc.world=bpy.data.worlds.new('Neutral atmospheric studio');sc.world.use_nodes=True
    sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.22,.25,.28,1);sc.world.node_tree.nodes.get('Background').inputs[1].default_value=.48
    def light(n,loc,power,size,color):
        bpy.ops.object.light_add(type='AREA',location=loc);o=bpy.context.object;o.name=n;o.data.energy=power;o.data.shape='DISK';o.data.size=size;o.data.color=color;o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
    light('Soft warm key',(-3,-5,5),470,4,(1,.86,.72));light('Cool fill',(3,-2,3),270,3,(.66,.82,1));light('High rear edge',(1,3,5),380,3,(.85,.90,1))
    bpy.ops.object.camera_add(location=Vector(target)+Vector((lateral,-10,elevation)));cam=bpy.context.object;cam.name='Calibrated 2.5D camera';cam.rotation_euler=(Vector(target)-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=scale;sc.camera=cam
    sc.view_settings.view_transform='AgX';sc.view_settings.look='AgX - Medium High Contrast'
    sc.render.filepath=os.path.join(root,'renders',name+'.png')
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(root,'source',name+'.blend'))
    bpy.ops.render.render(write_still=True)
    print('PRODUCED',name,flush=True)
# New authored first-party evidence: reuse the established material pipeline.
def extra():
    M.update({
      'cream':material('Old stationery',(.68,.58,.39),0,.83,.12,82),
      'card':material('Faded off-white card',(.78,.70,.49),0,.83,.10,76),
      'redink':material('Muted annotation',(.28,.055,.035),0,.83,.10,75),
      'greenink':material('Faded cypress green',(.10,.22,.15),0,.84,.14,60),
      'blueink':material('Weathered blue ink',(.16,.29,.35),0,.83,.14,60),
      'tanink':material('Ochre landscape',(.53,.35,.16),0,.84,.15,61),
      'enamel':material('Pale cream enamel',(.56,.58,.49),.14,.32,.13,45),
      'edge-dark':material('Deep petrol enamel rim',(.035,.07,.07),.2,.40,.18,48),
      'rubber':material('Aged insulated rubber',(.026,.029,.03),0,.69,.17,65),
      'plastic':material('Warm smoke plastic',(.15,.13,.09),.04,.48,.15,55),
      'foldshadow':material('Paper fold undersides',(.51,.43,.28),0,.84,.16,65),
      'folder':material('Worn cardboard sleeve',(.45,.35,.21),0,.77,.20,48),
    })
def face(n,verts,mat):
    me=bpy.data.meshes.new(n);me.from_pydata(verts,[],[list(range(len(verts)))]);me.update()
    o=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(o)
    objmat(o,mat);return o
def print_text(n,s,x,y,z,size,mat='ink',align='CENTER'):
    return txt(n,s,(x,y,z),size,mat,(0,0,0),align)
def ink_line(n,x1,y1,x2,y2,z=.04,mat='ink',r=.008):
    return line(n,[(x1,y1,z),(x2,y2,z)],r,mat)
def paper_rect(n,loc,dims,mat='cream',bevel=.008,rot=None):
    return cube(n,loc,dims,mat,bevel,rot)
def postcard():
    paper_rect("Postcard card stock",(0,0,.025),(1.62,1.05,.048),'card',.015)
    # A faded local print on the left and non-readable destination lines on the right.
    face("Hand-printed sky",[(-.73,-.39,.052),(.15,-.39,.052),(.15,.43,.052),(-.73,.43,.052)],'blueink')
    for z,mat,pts in [
      (.054,'cream',[(-.73,.14),(-.57,.31),(-.46,.25),(-.34,.37),(-.2,.19),(-.08,.29),(.15,.13),(.15,-.27),(-.73,-.27)]),
      (.056,'greenink',[(-.73,.05),(-.59,.19),(-.53,.10),(-.41,.24),(-.36,.12),(-.23,.17),(-.15,.06),(-.03,.16),(.15,.05),(.15,-.22),(-.73,-.22)]),
      (.058,'blueink',[(-.73,-.39),(.15,-.39),(.15,-.11),(-.73,-.11)]),
      (.060,'tanink',[(-.73,-.39),(-.40,-.39),(-.32,-.29),(-.49,-.26),(-.64,-.33),(-.73,-.30)])]:
        face("Period lithographic color plate",[(x,y,z) for x,y in pts],mat)
    rnd=random.Random(1943)
    for i in range(30):
        x=rnd.uniform(-.69,.09);y=rnd.uniform(-.37,-.13);w=rnd.uniform(.025,.12)
        if x+w>.14:continue
        ink_line('Fine engraved lake reflection',x,y,x+w,y,.061,'card',.0025)
    for x,w,h in [(-.66,.14,.40),(-.56,.12,.31),(.04,.16,.48),(-.07,.10,.32)]:
        for i in range(4):
            yy=-.39+i*h*.145;ww=w*(1-i*.14)
            face('Printed evergreen silhouette',[(x-ww/2,yy,.063),(x+ww/2,yy,.063),(x+.012,yy+h*.52,.063)],'greenink')
    print_text("Printed postcard footer","STILLWATER",-.29,-.46,.055,.060,'ink')
    ink_line('Thin address divider',.22,-.40,.22,.42,.055,'foldshadow',.006)
    for yy,ll in [(.00,.36),(-.13,.42),(-.26,.31)]:
        ink_line('Postal writing line',.30,yy,.30+ll,yy,.055,'ink',.006)
    paper_rect("Small printed postage frame",(.59,.30,.059),(.24,.22,.015),'redink',.004)
    face("Stamp inner design",[(.50,.22,.071),(.68,.22,.071),(.68,.38,.071),(.50,.38,.071)],'cream')
    ink_line('Stamp profile',.525,.25,.66,.35,.073,'greenink',.012)
    face('Worn card corner',[(.71,.48,.052),(.81,.48,.052),(.81,.36,.052)],'cream')
def schedule():
    # A real folded route leaflet. No invented departure times.
    paper_rect('Folded schedule rear',(.05,0,.02),(1.35,.92,.035),'foldshadow',.01)
    paper_rect('Schedule front',(-.045,0,.058),(1.33,.92,.035),'card',.006,(0,0,-.055))
    print_text('Bus schedule title','BUS SERVICE',-.05,.30,.080,.13,'ink')
    print_text('Schedule section','AFTERNOON',-.05,.12,.080,.107,'ink')
    for y in [-.02,-.17,-.31]:
        ink_line('Printed timetable',-.54,y,.43,y,.082,'ink',.009)
    # Two marks, one canceled, and the precise existing clue.
    line('First departure mark',[(-.57,-.035,.087),(-.63,.01,.087),(-.57,.05,.087),(-.49,.008,.087),(-.57,-.035,.087)],.013,'redink')
    ink_line('Crossed out',-.64,-.09,-.46,.10,.09,'redink',.015)
    line('Second departure mark',[(-.57,-.24,.087),(-.63,-.18,.087),(-.57,-.12,.087),(-.49,-.18,.087),(-.57,-.24,.087)],.013,'redink')
    print_text("Handwritten annotation","After I call",.05,-.385,.084,.085,'redink')
    ink_line('Crease',.34,-.41,.34,.38,.083,'foldshadow',.012)
def lead():
    # Continuous coiled unplugged lead with recognizable plug, not a symbol.
    pts=[]
    for i in range(220):
        t=i/(219)*pi*5.45;r=.38+.075*t/(pi*5.45)
        pts.append((r*cos(t)*1.08,r*sin(t)*.76,.055+.019*sin(t*.5)))
    line('Coiled insulated cable',pts,.047,'rubber')
    p=pts[-1]
    line('Loose tail',[p,(.58,.06,.064),(.68,-.15,.064),(.83,-.20,.069)],.045,'rubber')
    cube('Moulded plug head',(.98,-.20,.086),(.30,.25,.16),'rubber',.068)
    cube('Strain relief',(.79,-.20,.076),(.11,.13,.12),'plastic',.018)
    for y in [-.255,-.145]:
        cube('Unconnected plug blade',(1.19,y,.095),(.23,.035,.08),'brass',.009)
    for y in [-.26,-.20,-.14]:
        cube('Grip rib',(.99,y,.175),(.12,.018,.024),'rubber',.006)
def bird():
    # Named crease planes and a strongly readable origami crane.
    body=[(-.12,-.28,.09),(.13,-.26,.09),(.22,.03,.25),(0,.32,.28),(-.20,.04,.23)]
    face('Central folded body left',[body[0],body[4],body[3],(0,-.05,.43)],'cream')
    face('Central folded body right',[body[1],(0,-.05,.43),body[3],body[2]],'card')
    face('Central low body',[body[0],body[1],body[2],body[3],body[4]],'foldshadow')
    # Origami wings: deliberate creases, broad silhouettes, distinct height.
    face('Left wing upper',[(-.12,-.06,.35),(-.92,.05,.53),(-.44,.55,.20),(-.19,.11,.18)],'card')
    face('Left wing lower',[(-.92,.05,.53),(-.44,.55,.20),(-.27,.20,.17),(-.12,-.06,.35)],'cream')
    face('Right wing upper',[(.12,-.05,.34),(.88,.16,.66),(.45,.59,.22),(.22,.11,.20)],'card')
    face('Right wing lower',[(.88,.16,.66),(.45,.59,.22),(.23,.20,.17),(.12,-.05,.34)],'cream')
    face('Long folded neck front',[(-.055,-.16,.28),(-.10,-.49,.85),(.06,-.45,.88),(.08,-.14,.27)],'card')
    face('Long folded neck reverse',[(-.055,-.16,.28),(0,-.27,.22),(.06,-.45,.88),(-.10,-.49,.85)],'cream')
    face('Folded pointed beak',[(-.1,-.49,.85),(.06,-.45,.88),(-.11,-.75,.74)],'card')
    face('Rear pointed tail',[(-.10,.21,.25),(0,.78,.39),(.15,.19,.25)],'cream')
    # Printed checkout rule fragments run across the physical fold planes.
    line('Printed stationery fragment',[(-.17,.03,.354),(-.51,.07,.433),(-.65,.077,.47)],.010,'greenink')
    line('Printed stationery fragment',[(-.20,.10,.305),(-.53,.145,.38)],.008,'greenink')
    line('Printed stationery fragment',[(.23,.05,.388),(.52,.12,.48),(.66,.15,.52)],.010,'greenink')
    line('Central paper crease',[(-.11,-.25,.095),(0,-.05,.43),(0,.32,.28)],.003,'foldshadow')
    # Thin, physically layered paper rather than an opaque solid.
    for o in bpy.context.scene.objects:
        if o.type=='MESH':
            mod=o.modifiers.new('Paper stock thickness','SOLIDIFY');mod.thickness=.009
def receipt():
    paper_rect('Receipt back fold',(.06,0,.02),(.76,1.12,.035),'foldshadow',.008)
    paper_rect('Thermal printed receipt',(-.045,0,.055),(.75,1.12,.03),'card',.01,(0,0,.045))
    print_text('Receipt heading','TWELVE PINES',-.04,.44,.075,.086,'ink')
    print_text('Receipt heading 2','BREAKFAST',-.04,.32,.075,.076,'ink')
    for i,y in enumerate([.17,.045,-.078]):
        print_text('Breakfast line '+str(i+1),'BREAKFAST',-.28,y,.077,.060,'ink','LEFT')
        print_text('Quantity '+str(i+1),'1',.23,y,.077,.072,'ink')
    ink_line('Subtotal rule',-.32,-.18,.25,-.18,.078,'ink',.006)
    print_text('Coffee line','COFFEE',-.29,-.28,.077,.06,'ink','LEFT')
    print_text('Quantity coffee','1',.23,-.28,.077,.07,'ink')
    print_text('Handwritten Mara note','for Mara',-.01,-.43,.078,.104,'redink')
    ink_line('Fold impression',-.36,-.13,.31,-.11,.08,'foldshadow',.007)
def sleeve():
    paper_rect('Empty postcard sleeve rear',(0,0,.022),(1.56,.98,.044),'folder',.015)
    # Open sleeve frame, visibly empty; no ghost postcard.
    for x in [-.71,.71]:
        paper_rect('Sleeve side lip',(x,0,.065),(.14,.94,.08),'cream',.009)
    paper_rect('Bottom lip',(0,-.44,.07),(1.46,.11,.085),'cream',.009)
    face('Fold seam',[(-.62,-.386,.112),(.62,-.386,.112),(.10,-.14,.112)],'foldshadow')
    # negative space/open top remains clear on the backdrop.
    ink_line('Empty sleeve bottom seam',-.59,-.37,.59,-.37,.115,'card',.008)
def folded_note():
    paper_rect('Folded note, lower sheet',(0,0,.027),(1.12,.76,.054),'cream',.012,(0,0,-.05))
    face('Open edge folded face',[(-.56,-.37,.062),(.56,-.37,.062),(.56,.35,.062),(-.56,.35,.062)],'card')
    face('Tucked triangular fold',[(-.56,.35,.066),(.56,.35,.066),(.18,-.11,.082)],'cream')
    ink_line('Small personal note line',-.32,-.23,.33,-.23,.069,'greenink',.009)
    ink_line('Small personal note line',-.33,-.30,.15,-.30,.069,'greenink',.008)
def cassette_case():
    cube('Closed translucent-patina cassette case',(0,0,.105),(1.28,.82,.21),'plastic',.055)
    cube('Case dark liner',(0,0,.165),(1.16,.73,.09),'rubber',.025)
    cube('Pale paper index card',(0,.045,.225),(1.00,.54,.035),'card',.012)
    print_text('Case annotation','CAL',0,.08,.249,.19,'ink')
    print_text('Case annotation 2','02:14 / 02:15',0,-.115,.249,.095,'redink')
    for x in [-.54,.54]:cube('Case retaining hinge',(x,.34,.14),(.11,.18,.12),'plastic',.018)
def enamel_tray():
    # Lathed enamel profile, elliptical rather than generic oval sprite.
    prof=[(0,0.03),(.45,.03),(.71,.035),(.76,.085),(.82,.15),(.82,.19),(.79,.215),(.75,.19),(.69,.105),(.58,.075),(0,.075)]
    n=96;verts=[];faces=[]
    for r,z in prof:
        for i in range(n):
            t=2*pi*i/n;verts.append((r*cos(t),r*sin(t)*.66,z))
    for j in range(len(prof)-1):
        for i in range(n):
            q=j*n+i;nxt=j*n+(i+1)%n;faces.append((q,nxt,nxt+n,q+n))
    me=bpy.data.meshes.new('Lathed enamel dish');me.from_pydata(verts,[],faces);me.update()
    ob=bpy.data.objects.new('Shallow enamel dish',me);bpy.context.collection.objects.link(ob);objmat(ob,'enamel');ob.data.materials.append(M['edge-dark'])
    for j in range(len(prof)-1):
        for i in range(n):
            poly=me.polygons[j*n+i];poly.use_smooth=True;poly.material_index=1 if j in (4,5,6) else 0
def key():
    # Vintage brass room key and tag, no extra digits or implied lock rules.
    ring=[(.29*cos(i*2*pi/80),.29*sin(i*2*pi/80),.075) for i in range(81)]
    line('Brass bow oval',[(x-.48,y*.90,z) for x,y,z in ring],.062,'brass')
    cube('Key shaft',(.15,0,.075),(.89,.10,.11),'brass',.021)
    cube('Bit heel',(.53,-.08,.075),(.12,.27,.10),'brass',.012)
    cube('Bit second tooth',(.39,-.06,.075),(.10,.18,.10),'edge',.012)
    # A continuous metal split ring attaches the small Roman XIII key tag.
    line('Small tag ring',[(-.56+.08*cos(i*2*pi/40),-.26+.08*sin(i*2*pi/40),.10) for i in range(41)],.019,'steel')
    cube('Oval key number tag',(-.53,-.47,.075),(.60,.36,.065),'brass',.12)
    print_text('Incised room number','XIII',-.53,-.47,.113,.145,'ink')
def report(slip=False):
    if slip:
        paper_rect('Case return slip',(0,0,.027),(1.42,.91,.05),'enamel',.013)
        print_text('Return slip heading','PERSONNEL RETURN',0,.32,.057,.09,'ink')
        print_text('Name only','JUNE',0,.10,.057,.18,'greenink')
        print_text('Return acknowledgment','RETURNED',0,-.22,.057,.13,'redink')
        ink_line('File line',-.59,-.37,.60,-.37,.06,'ink',.006)
    else:
        paper_rect('Return register backing',(0,0,.025),(1.45,1.08,.05),'cream',.012)
        print_text('Report heading','TWELVE PINES',0,.37,.056,.12,'ink')
        print_text('Report subheading','FIELD REPORT',0,.19,.056,.092,'ink')
        for y in [.03,-.12,-.26]:ink_line('Report body line',-.56,y,.52,y,.058,'greenink',.012)
        print_text('Filed case mark','FILED',.29,-.39,.06,.118,'redink')

def tomorrow_slip():
    # Distinct anomalous return record. The subject and relative date must be
    # drawn from the game UI, never hard-coded into this prop.
    paper_rect('Carbon-copy clipped return record',(0,0,.022),(1.72,1.04,.044),'card',.013)
    face('Carbon edge stripe',[(-.79,-.45,.047),(-.72,-.45,.047),(-.72,.45,.047),(-.79,.45,.047)],'blueink')
    paper_rect('Header printed band',(0,.34,.050),(1.47,.24,.006),'edge-dark',.002)
    print_text('Return record title','RETURN RECORD',0,.34,.054,.102,'cream')
    print_text('Subject index','SUBJECT',-.63,.105,.051,.063,'greenink','LEFT')
    ink_line('Unfilled subject',-.16,.084,.64,.084,.053,'greenink',.006)
    print_text('Date index','DATE',-.63,-.12,.051,.063,'greenink','LEFT')
    ink_line('Unfilled date',-.16,-.14,.64,-.14,.053,'greenink',.006)
    print_text('Record footer','FIELD OPERATIONS',0,-.36,.054,.064,'greenink')
    # Embossed small brass paper clip and perforated registry margin.
    clip=[(.63+.075*cos(i*2*pi/52),.43+.045*sin(i*2*pi/52),.073) for i in range(53)]
    line('Return slip paperclip',clip,.020,'steel')
    for i in range(13):
        x=-.68+i*.112
        line('Perforation cut',[(x,-.49,.052),(x+.05,-.49,.052)],.004,'foldshadow')
    # Fold shadow across corner, deliberately subtle.
    face('Folded corner',[(-.84,.49,.055),(-.64,.49,.065),(-.84,.29,.055)],'enamel')
jobs={
 'future-return-slip-world':(tomorrow_slip,(0,0,.04),1.88,.25,10.5),
 'future-return-slip-inspect':(tomorrow_slip,(0,0,.04),1.88,.05,38.0)
}
for name,(fn,target,scale,lat,elev) in jobs.items():
    if todo and name not in todo:continue
    reset();extra();fn();configure(name,target,scale,lat,elev)
