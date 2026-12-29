"""Original editable Dark Place period railway fixtures, physically authored in Blender."""
import bpy, math, random, os, sys
from pathlib import Path
from mathutils import Vector
OUT=Path(os.environ['STATION_ART_OUT']);OUT.mkdir(parents=True,exist_ok=True)
# Reuse the established production material/lighting vocabulary without executing its top-level jobs.
source=Path(__file__).resolve().parents[1]/'dark-expansion/render_chapter.py'
scope={'__file__':str(source),'__name__':'station_materials'}
os.environ['DARK_ART_OUT']=str(OUT)
exec(source.read_text().split('from collections import defaultdict')[0],scope)
clear,mat,box,cyl,area,setup_render=[scope[k] for k in ['clear','mat','box','cyl','area','setup_render']]
def curve(n,coords,m,r=.021):
 c=bpy.data.curves.new(n,'CURVE');c.dimensions='3D';c.bevel_depth=r;c.bevel_resolution=4;c.resolution_u=16
 sp=c.splines.new('BEZIER');sp.bezier_points.add(len(coords)-1)
 for p,v in zip(sp.bezier_points,coords):p.co=v;p.handle_left_type=p.handle_right_type='AUTO'
 ob=bpy.data.objects.new(n,c);bpy.context.scene.collection.objects.link(ob);c.materials.append(m);return ob
def rotc(n,pos,r,d,m):o=cyl(n,pos,r,d,m,40);o.rotation_euler.x=math.pi/2;return o
def torus(n,pos,r,small,m,front=True):
 bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=small,major_segments=48,minor_segments=12,location=pos)
 o=bpy.context.object;o.name=n;o.data.materials.append(m)
 if front:o.rotation_euler.x=math.pi/2
 for p in o.data.polygons:p.use_smooth=True
 return o
def text(n,value,pos,size,m):
 c=bpy.data.curves.new(n,'FONT');c.body=value;c.align_x='CENTER';c.align_y='CENTER';c.size=size;c.extrude=.0008;c.bevel_depth=.0003
 o=bpy.data.objects.new(n,c);bpy.context.scene.collection.objects.link(o);o.location=pos;o.rotation_euler.x=math.pi/2;c.materials.append(m);return o
def screws(cx,cy,zs,w,m):
 for xx in [cx-w/2,cx+w/2]:
  for z in zs:
   rotc('Slotted brass fastener',(xx,cy,z),.033,.025,m)
def wood(n,c):
 m=mat(n,c,.0,.56,.26);p=m.node_tree.nodes.get('Principled BSDF');nodes=m.node_tree.nodes
 tex=nodes.new('ShaderNodeTexNoise');tex.inputs['Scale'].default_value=5;tex.inputs['Detail'].default_value=5
 coord=nodes.new('ShaderNodeTexCoord');mapping=nodes.new('ShaderNodeVectorMath');mapping.operation='MULTIPLY';mapping.inputs[1].default_value=(3,4,42)
 m.node_tree.links.new(coord.outputs['Generated'],mapping.inputs[0]);m.node_tree.links.new(mapping.outputs[0],tex.inputs['Vector'])
 ramp=nodes.new('ShaderNodeValToRGB');ramp.color_ramp.elements[0].color=(*(x*.32 for x in c),1);ramp.color_ramp.elements[1].color=(*(min(.8,x*1.65+.01) for x in c),1)
 m.node_tree.links.new(tex.outputs['Fac'],ramp.inputs['Fac']);m.node_tree.links.new(ramp.outputs[0],p.inputs['Base Color'])
 b=nodes.new('ShaderNodeBump');b.inputs['Strength'].default_value=.28;b.inputs['Distance'].default_value=.018;m.node_tree.links.new(tex.outputs['Fac'],b.inputs['Height']);m.node_tree.links.new(b.outputs[0],p.inputs['Normal']);return m
def render(key):
 clear();random.seed(key)
 iron=mat('Patinated near-black cast iron',(.038,.047,.050),.62,.46,.31)
 brass=mat('Worn tarnished brass',(.34,.20,.062),.74,.38,.25)
 steel=mat('Weathered midnight enamel',(.055,.074,.076),.46,.46,.31)
 ivory=mat('Old cream ceramic',(.48,.42,.30),.08,.65,.15)
 rubber=mat('Cracked rubber and bakelite',(.014,.018,.016),.1,.68,.25)
 amber=mat('Sodium lamp glass',(.78,.32,.052),.12,.26,.04,.8)
 off=mat('Dark amber glass unpowered',(.125,.058,.017),.23,.32,.09)
 walnut=wood('Water-darkened walnut',(.14,.063,.027))
 mahogany=wood('Old station mahogany',(.13,.065,.047))
 darkglass=mat('Smoky station dark window',(.024,.037,.041),.29,.24,.12)
 leather=mat('Cracked suitcase hide',(.16,.074,.031),.08,.68,.32)
 ink=mat('Faded painted markings',(.58,.48,.30),.06,.65,.16)
 if key.startswith('speaker'):
  active=key=='speaker-active'
  box('Heavy cast mounting foot',(0,0,.1),(1.25,1.15,.2),iron,.065)
  for x in [-.43,.43]:
   for y in [-.38,.38]:cyl('Anchor bolts',(x,y,.22),.08,.13,brass,12)
  cyl('Riveted dark pole',(0,.07,1.15),.15,2.05,steel,64)
  for z in [.35,.78,1.38,1.92]:cyl('Cast ring collars',(0,.07,z),.205,.1,iron,48)
  box('Relay junction box',(0,-.12,.83),(.72,.35,.64),steel,.045)
  box('Service plate',(0,-.305,.83),(.56,.035,.48),rubber,.021)
  screws(0,-.33,[.65,1.02],.45,brass)
  rotc('Actual announcement state lamp',(0,-.36,.97),.085,.05,amber if active else off)
  text('Feed label','ANN.',(0,-.334,.68),.10,ink)
  # Real spun-metal horn with thick double wall; front is negative Y.
  prof=[(.16,.40),(.20,.36),(.23,.23),(.27,.04),(.40,-.19),(.59,-.43),(.70,-.51),(.70,-.56),(.66,-.58),(.60,-.48),(.54,-.39),(.35,-.16),(.23,.04),(.16,.23),(.12,.37)]
  vv=[];ff=[];N=64
  for r,y in prof:
   for i in range(N):
    a=i*math.tau/N;vv.append((r*math.cos(a),y-.10,2.12+r*math.sin(a)))
  for j in range(len(prof)-1):
   for i in range(N):ff.append((j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i))
  mesh=bpy.data.meshes.new('Rolled horn with throat and lip');mesh.from_pydata(vv,[],ff);mesh.update()
  horn=bpy.data.objects.new('Hollow cast station horn',mesh);bpy.context.scene.collection.objects.link(horn);mesh.materials.append(steel)
  for face in mesh.polygons:face.use_smooth=True
  torus('Rolled brass rim',(0,-.64,2.12),.678,.027,brass)
  rotc('Dark throat diaphragm',(0,.24,2.12),.14,.04,rubber)
  rotc('Back compression driver',(0,.47,2.12),.24,.33,iron)
  for x in [-.52,.52]:curve('Curved heavy horn bracket',[(x,-.11,2.1),(x,.15,1.86),(x*.26,.1,1.7)],brass,.042)
  for z in [1.05,1.50,1.83]:
   for r in [.10,.15,.19]:cyl('Ceramic insulator',(0.22,.08,z+(r-.14)*.25),r,.045,ivory,32)
  curve('Slack old speaker cable',[(0,.42,2.13),(.37,.44,1.98),(.43,.15,1.45),(.29,-.09,.98),(.46,.03,.45),(.33,.04,.17)],rubber,.037)
  curve('Independent visible conduit',[(-.30,-.10,.85),(-.46,-.14,.55),(-.39,.07,.22),(-.61,.19,.08)],brass,.019)
  target=(0,0,1.35);scale=3.33
 elif key.startswith('departures'):
  for x in [-1.04,1.04]:
   box('Cast iron plinth',(x,.06,.11),(.50,.72,.22),iron,.06)
   cyl('Fluted stand',(x,.06,.78),.093,1.34,iron)
   for z in [.26,.43,1.37]:cyl('Stand collar',(x,.06,z),.14,.09,brass,32)
  box('Case timber body',(0,.12,1.92),(2.68,.55,1.43),walnut,.055)
  box('Ornate top cap',(0,.10,2.69),(2.84,.66,.17),walnut,.04)
  box('Brass rim',(0,-.188,1.92),(2.5,.043,1.22),brass,.025)
  box('Black display face',(0,-.22,1.92),(2.40,.045,1.13),rubber,.022)
  text('Permanent board heading','DEPARTURES',(0,-.258,2.38),.20,ink)
  for z in [1.54,1.76,1.98,2.19]:
   for i in range(13):
    x=(i-6)*.174
    box('Split flap mechanism',(x,-.259,z),(.160,.055,.15),darkglass,.01)
    box('Horizontal split flap hinge',(x,-.293,z),(.147,.012,.008),brass,.002)
  text('Visible platform and time','03   11:17',(0,-.31,2.19),.145,ink)
  text('Actual current departure state','CANCELLED' if key=='departures-cancelled' else 'BOARDING',(0,-.31,1.98),.14,ink)
  for z in [1.64,1.86,2.08]:box('Brass row dividers',(0,-.297,z),(2.34,.04,.025),brass,.003)
  screws(0,-.29,[1.36,2.51],2.39,brass)
  for x in [-1.26,1.26]:rotc('Bakelite service light',(x,-.27,2.58),.065,.045,amber)
  box('Lower service trough',(0,.01,1.17),(2.49,.66,.13),iron,.035)
  target=(0,0,1.42);scale=4.0
 elif key=='lost-shelves':
  box('Raised toe and base',(0,0,.13),(3.23,1.08,.26),walnut,.045)
  box('Back panel',(0,.44,1.53),(3.19,.12,2.8),mahogany,.02)
  for x in [-1.55,0,1.55]:box('Upright partition',(x,.02,1.57),(.14,1.0,2.8),walnut,.025)
  for z in [.32,1.05,1.77,2.52,3.0]:box('Shelf',(0,0,z),(3.15,1.0,.12),walnut,.025)
  box('Cornice',(0,.02,3.06),(3.32,1.10,.14),walnut,.045)
  for z in [.38,1.11,1.83,2.58]:
   for x in [-.87,.80]:
    w=random.uniform(.45,.78);h=random.uniform(.31,.47);y=random.uniform(-.08,.13)
    lc=[leather,mahogany,steel][random.randrange(3)]
    box('Individual forgotten suitcase',(x,y,z+h*.5),(w,.50,h),lc,.065)
    for q in [-.25,.25]:
     box('Luggage strap',(x+q*w,y-.265,z+h*.5),(.04,.04,h*.84),brass,.012)
    curve('Suitcase handle',[(x-.12,y,z+h),(x-.10,y,z+h+.10),(x+.10,y,z+h+.10),(x+.12,y,z+h)],rubber,.027)
    box('Paper luggage tag',(x+w*.32,y-.30,z+h*.23),(.12,.025,.17),ivory,.007)
  for x in [-1.40,-.13,.12,1.40]:screws(x,-.53,[.27,2.93],.03,brass)
  target=(0,0,1.55);scale=4.65
 elif key=='ticket-booth':
  box('Raised booth plinth',(0,0,.13),(2.7,1.42,.26),walnut,.06)
  for x in [-1.16,1.16]:
   box('Paneled timber side',(x,.05,1.37),(.16,1.22,2.4),walnut,.035)
   box('Brass corner pillar',(x,-.65,1.53),(.11,.13,2.64),brass,.015)
  box('Rear shiplap',(0,.63,1.42),(2.27,.13,2.5),mahogany,.03)
  box('Lower counter front',(0,-.51,.6),(2.29,.21,.91),steel,.053)
  for x in [-.72,0,.72]:
   box('Recessed panel frame',(x,-.645,.60),(.60,.05,.57),walnut,.025)
   box('Recessed flat green face',(x,-.679,.60),(.51,.02,.47),steel,.02)
  box('Continuous counter ledge',(0,-.47,1.17),(2.61,.53,.15),walnut,.04)
  box('Ticket slide tray',(0,-.68,1.275),(.53,.36,.045),brass,.02)
  for x in [-1.04,1.04]:
   box('Side window frame',(x,-.52,1.87),(.10,.15,1.30),walnut,.02)
  for x in [-.82,-.65,-.48,-.31,-.14,.03,.20,.37,.54,.71,.88]:
   cyl('Narrow teller brass security bar',(x,-.50,1.93),.018,1.20,brass,12)
  box('Window recessed interior',(0,.23,1.92),(2.0,.08,1.23),darkglass,.02)
  box('Carved roof and sign hood',(0,-.04,2.73),(2.72,1.43,.28),walnut,.075)
  box('Old brass label plate',(0,-.81,2.70),(1.20,.05,.17),brass,.012)
  text('Permanent booth heading','TICKETS',(0,-.85,2.70),.13,rubber)
  rotc('Vacant booth lamp',(.98,-.75,2.20),.10,.08,amber)
  target=(0,0,1.40);scale=4.20
 else:raise ValueError(key)
 bpy.ops.object.camera_add(location=(5.5,-9,6.5));cam=bpy.context.object;cam.rotation_euler=(Vector(target)-cam.location).to_track_quat('-Z','Y').to_euler()
 area('Warm amber station key',(3,-5,6),900,4.5,(1,.74,.46),target)
 area('Cool wet bounced light',(-4,1,5),650,4,(.58,.77,.94),target)
 area('Soft overhead',(-1,-3,8),450,3,(.91,.92,.85),target)
 sc=setup_render(cam,scale,(640,640),key+'.png',True,40);sc.cycles.use_denoising=False;sc.view_settings.exposure=-.17
 bpy.ops.wm.save_as_mainfile(filepath=str(OUT/(key+'.blend')))
 bpy.ops.render.render(write_still=True)
for key in sys.argv[sys.argv.index('--')+1:]:render(key)
