import bpy as b, math, random, os
from math import sin,cos,pi,exp
from mathutils import Vector
random.seed(1827)
root=os.path.dirname(os.path.abspath(__file__))
b.ops.wm.read_factory_settings(use_empty=True)
sc=b.context.scene
sc.render.engine='CYCLES'
sc.cycles.samples=6
sc.cycles.use_denoising=True
sc.render.resolution_percentage=100
sc.render.image_settings.file_format='PNG'
sc.view_settings.view_transform='AgX'
sc.world=b.data.worlds.new('Studio')
sc.world.color=(.19,.15,.12)
def mat(name,c,rough=.72,grain=0,metal=0):
 m=b.data.materials.new(name);m.use_nodes=True
 n=m.node_tree.nodes;l=m.node_tree.links;p=n.get('Principled BSDF')
 p.inputs['Base Color'].default_value=(*c,1);p.inputs['Roughness'].default_value=rough;p.inputs['Metallic'].default_value=metal
 if grain:
  tex=n.new('ShaderNodeTexNoise');tex.inputs['Scale'].default_value=grain
  tex.inputs['Detail'].default_value=4
  bump=n.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.32;bump.inputs['Distance'].default_value=.0008
  l.new(tex.outputs['Fac'],bump.inputs['Height']);l.new(bump.outputs['Normal'],p.inputs['Normal'])
  ramp=n.new('ShaderNodeValToRGB')
  for el,f in zip(ramp.color_ramp.elements,[.41,1.35]):el.color=(*[x*f for x in c],1)
  l.new(tex.outputs['Fac'],ramp.inputs[0]);l.new(ramp.outputs[0],p.inputs['Base Color'])
 return m
hide=mat('Daino',(.19,.071,.025),.84,52)
suede=mat('Daino chiaro',(.39,.187,.075),.8,58)
linen=mat('Lino',(.68,.47,.29),.9,100)
pants=mat('Tela',(.166,.098,.056),.88,90)
red=mat('Foulard',(.38,.045,.023),.88,75)
boot=mat('Cuoio',(.108,.043,.022),.42,50)
gold=mat('Ottone',(.65,.34,.09),.32,0,.78)
skin=mat('Pelle',(.44,.195,.098),.57,0)
hair=mat('Castano',(.063,.023,.011))
lock=mat('Riflessi',(.119,.048,.019))
dark=mat('Ombra',(.017,.009,.006))
lip=mat('Labbra',(.32,.083,.05))
ivory=mat('Avorio',(.65,.55,.42),.34)
floor=mat('Fondale',(.071,.047,.034))
def v(x):return Vector(x)*.01
bone='torso';parts=[]
def finish(o,name,m):
 o.name=name;o.data.materials.append(m)
 for p in getattr(o.data,'polygons',[]):p.use_smooth=True
 if bone:parts.append((o,bone))
 return o
def ball(name,pos,r,m,rot=0):
 b.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=14,location=v(pos))
 o=b.context.object;o.scale=v(r);o.rotation_euler.y=rot
 return finish(o,name,m)
def line(name,points,r,m,radii=None):
 d=b.data.curves.new(name,'CURVE');d.dimensions='3D';d.bevel_depth=r*.01;d.bevel_resolution=2;d.resolution_u=5;d.use_fill_caps=True
 s=d.splines.new('BEZIER');s.bezier_points.add(len(points)-1)
 for i,(p,co) in enumerate(zip(s.bezier_points,points)):
  p.co=v(co);p.handle_left_type=p.handle_right_type='AUTO';p.radius=radii[i] if radii else 1
 o=b.data.objects.new(name,d);sc.collection.objects.link(o);return finish(o,name,m)
def mesh(name,vs,fs,m,sub=1):
 d=b.data.meshes.new(name);d.from_pydata([v(p) for p in vs],[],fs);d.update()
 o=b.data.objects.new(name,d);sc.collection.objects.link(o)
 if sub:
  mod=o.modifiers.new('Superficie','SUBSURF');mod.levels=mod.render_levels=sub
 return finish(o,name,m)
def loft(name,rows,m,wr=0,n=40):
 vs=[];fs=[]
 for j,(z,x,y,w,h) in enumerate(rows):
  for i in range(n):
   a=2*pi*i/n;f=1+wr*(.5*sin(9*a+j*.61)+.4*sin(5*a-j*.33))
   vs.append((x+w*sin(a)*f,y-h*cos(a)*f,z+wr*6*sin(a*3+j)))
   k=j*n+i;q=j*n+(i+1)%n
   if j:fs.append((k-n,q-n,q,k))
 fs.extend([tuple(reversed(range(n))),tuple(range(len(vs)-n,len(vs)))])
 return mesh(name,vs,fs,m,2)
def strip(name,rows,m):
 vs=[];fs=[]
 for j,(x,y,z,w) in enumerate(rows):
  vs.extend([(x-w,y,z),(x,y-.45,z),(x+w,y,z)])
  k=3*j
  if j:fs.extend([(k-3,k-2,k+1,k),(k-2,k-1,k+2,k+1)])
 o=mesh(name,vs,fs,m,1);o.modifiers.new('Spessore','SOLIDIFY').thickness=.004
 for side in [-1,1]:line('Cucitura',[(x+side*w*.91,y-.17,z) for x,y,z,w in rows],.075,suede)
def panel(name,rows,m,side):
 vs=[];fs=[];n=24
 for j,(z,w,h,start) in enumerate(rows):
  for i in range(n):
   a=start+(pi+.015-start)*i/(n-1);f=1+.035*sin(11*a+.25*j)+.028*sin(6*a)
   vs.append((side*w*sin(a)*f,-h*cos(a)*f,z+.66*sin(5*a+j*.31)))
   k=j*n+i
   if i*j:fs.append((k-n-1,k-n,k,k-1))
 o=mesh(name,vs,fs,m,2);o.modifiers.new('Spessore','SOLIDIFY').thickness=.006
 return vs
loft('Camicia',[(91,0,0,14,9),(98,0,0,17,11),(102,0,0,19,12),(107,0,0,15,10),(124,0,0,20,13),(137,0,0,22,12),(145,0,0,19,10),(149,0,0,7,7)],linen,.067)
loft('Bacino',[(83,0,0,15,9),(90,0,0,19,12),(100,0,0,16,10)],pants)
loft('Cinturone',[(92,0,0,18,12),(92.3,0,0,19,13),(98,0,0,18,12),(98.4,0,0,17,11)],boot)
line('Fibbia',[(-3,-13,97),(3,-13,97),(3,-13,93),(-3,-13,93),(-3,-13,97)],.45,gold)
for i in range(6):
 x=-5-i*1.7;y=-13*math.sqrt(1-(x/19)**2)
 line('Cartuccia',[(x,y,93),(x,y,97)],.59,gold)
loft('Collo',[(140,0,1,8,7),(152,0,1,6,6),(163,0,1,6.4,6)],skin)
for side in [-1,1]:
 s=side
 vs=panel('Cappotto',[(36,32,23,1.05),(39,32,23,1.04),(72,25,17,.94),(97,21,14,.86),(117,22,15,.54),(137,25,15,.43),(145,24,13,.4),(150,10,9,.6)],hide,s)
 for x,y,z in vs[:24]:
  line('Frangia orlo',[(x,y,z+1),(x+s*.4,y,z-3),(x+random.uniform(-1,1),y-.5,z-random.uniform(6,9))],.32,suede,[1,1,.4])
 line('Bordo',vs[::24],.56,suede)
 strip('Revers',[(s*7,-7,151,1),(s*12,-12,146,5),(s*15,-14,139,5),(s*10,-15,136,2),(s*11,-15,134,5),(s*11,-15,118,1)],suede)
 line('Colletto',[(s*6,1,151),(s*8,-7,147),(s*9,-12,140)],2.3,linen,[.8,1,.1])
 bone='leg'+str(s)
 loft('Pantaloni',[(13,12*s,0,6,7),(19,12*s,0,8,8),(23,12*s,0,6,6),(26,12*s,0,9,8),(29,12*s,0,6,6),(41,12*s,0,8,8),(46,12*s,-1,6.6,7),(49,12*s,-2,8,9),(53,12*s,-1,7,7),(72,10*s,0,10,11),(86,9*s,0,10,11),(93,9*s,0,9,9)],pants,.073)
 loft('Stivale',[(1.2,12*s,-4,8,14),(6,12*s,-5,8,15),(9,12*s,-3,7,11),(14,12*s,0,7,8),(18,12*s,0,8,8),(21,12*s,0,7,7)],boot,.025)
 loft('Suola',[(0,12*s,-5,8,15),(1,12*s,-5,8.5,15.5),(3,12*s,-5,8.5,15.5)],dark)
 bone='arm'+str(s)
 loft('Manica',[(110,28*s,-2,6,6),(114,28*s,-2,9,8),(118,28*s,-1,7,7),(121,27*s,0,9,9),(126,26*s,0,8,8),(139,22*s,0,10,11),(144,21*s,0,8,8),(147,19*s,0,4,5)],hide,.075)
 for i in range(17):
  a=i*.19;x=s*(22+10*sin(a));y=-11*cos(a);z=139-3*sin(a)
  line('Frangia spalla',[(x-s*2,y*.8,z+3),(x,y,z),(x+s*1.5,y*1.07,z-random.uniform(6,11))],.43,suede,[1,1,.28])
 bone='fore'+str(s)
 loft('Avambraccio',[(86,30*s,-10,5,5),(93,30*s,-9,6,6),(103,29*s,-6,8,7),(107,29*s,-4,6,6),(112,28*s,-3,9,8),(118,28*s,-1,6,6)],hide,.054)
 loft('Polsino',[(85,30*s,-10,5,5),(86,30*s,-10,6,6),(91,30*s,-10,6.6,6.6),(93,30*s,-9,6,6)],suede)
 ball('Palmo',(30*s,-10,82),(3.1,4.6,5.9),skin)
 for i in range(4):
  y=-13+i*2
  line('Dito',[(30*s,y,80),(30*s,y-.4,76),(28*s,y-.4,72+abs(1-i))],1.08,skin,[1,.92,.72])
 line('Pollice',[(29*s,-13,84),(28*s,-15,81),(27*s,-15,78)],1.4,skin,[1,.87,.61])
 bone='torso'
strip('Tracolla',[(-17,-5,146,2.1),(-17,-15,141,2.2),(-11,-17,132,2.2),(-1,-16,116,2.2),(11,-14,100,2.2),(13,-12,96,2.2)],boot)
line('Passante',[(-15,-17.8,133),(-11,-17.8,136),(-9,-17.8,133),(-13,-17.8,130),(-15,-17.8,133)],.33,gold)
line('Foulard',[(-7,1,150),(-8,-7,146),(0,-16,138),(8,-7,146),(7,1,150)],2.1,red)
ball('Nodo',(0,-16,138),(3,2.4,3.3),red)
for s in [-1,1]:
 strip('Lembo',[(0,-17,138,1.5),(s*2,-19,134,2),(s*3,-19,128,3),(s*3.6,-19,123,2.8),(s*2,-18,116+s*3,.1)],red)
bone='head'
loft('Viso',[(153,0,-4,3,4),(154,0,-3,5,6),(157,0,-1,7,8),(162,0,0,8.2,9.3),(166,0,0,8.4,8.6),(169,0,0,8.5,9.6),(176,0,1,8.6,9),(180,0,1,6,6),(181,0,1,2,2)],skin)
loft('Naso',[(160.6,0,-9,1,1),(161.5,0,-10,1.52,1.95),(163,0,-9.6,1.25,1.7),(168,0,-8.6,.9,.8)],skin)
ball('Capelli',(0,3,169),(9.3,8.9,12.7),hair)
for s in [-1,1]:
 ball('Orecchio',(s*8.15,0,163),(1.4,1.8,3),skin)
 ball('Occhio',(s*3.35,-8.04,165.1),(1.89,.63,.74),ivory)
 ball('Iride',(s*3.35,-8.6,165.1),(.67,.18,.69),hair)
 ball('Pupilla',(s*3.35,-8.75,165.1),(.36,.1,.4),dark)
 ball('Luce',(s*3.35-.16,-8.85,165.29),(.098,.07,.095),ivory)
 line('Palpebra',[(s*1.52,-8.64,165),(s*3.38,-8.68,165.78),(s*5.25,-7.55,165.26)],.22,skin,[.3,1,.4])
 line('Sopracciglio',[(s*1.16,-9.08,166.68),(s*4,-8.26,167.29),(s*6.06,-6.25,166.88)],.44,hair,[.72,1,.11])
 ball('Narice',(s*.92,-10.9,161.3),(.45,.32,.21),boot)
 line('Labbro',[(0,-9.17,158.55),(s*.82,-9.1,158.68),(s*2.7,-8.51,158.31)],.32,lip,[.7,1,.1])
 for i in range(13):
  u=i/12
  line('Ciocca',[(s*(1+u*5),-2+u*8,180),(s*7,-7+u*13,177+random.random()*2),(s*(8+u),-6+u*14,171),(s*(9+random.random()),-4+u*13,165),(s*9,-3+u*10,159+random.random()*4)],1.32,lock if i%3==0 else hair,[.9,1.3,1,.8,.05])
for i in range(13):
 x=-7+i*1.15
 line('Ciuffo',[(x*.6,1,180),(x,-5,180+random.random()),(x-1,-8.8+abs(x)*.25,175),(x-3,-9.5+abs(x)*.32,170+random.random()*3)],1.23,hair if i%3 else lock,[1,1.4,1,.04])
ball('Labbro inferiore',(0,-8.97,157.96),(2.2,.33,.41),lip)
for i in range(25):
 x=(i-12)*.68
 y=3+8.8*math.sqrt(1-(x/9.5)**2)
 line('Nuca',[(x*.6,5,179),(x,y-.3,173),(x+1,y,167),(x-.6,y-1,161),(x+1,y-2,157+random.uniform(-2,2))],1.14,lock if i%4==0 else hair,[.75,1,1,.64,.03])
bone='torso'
for i in range(29):
 a=(i-14)*.098
 x=24*sin(a);y=14.6*cos(a);z=137-4*cos(a)
 line('Frangia schiena',[(x,y-.5,z+4),(x,y+1,z),(x+.5,y+1.6,z-random.uniform(6,9))],.46,suede,[1,1,.18])
line('Spallone',[(24*sin(a*.1),14.9*cos(a*.1),137-4*cos(a*.1)) for a in range(-14,15)],.74,suede)
bone=None
b.ops.object.armature_add(enter_editmode=True)
rig=b.context.object;rig.name='Frontiera | Rig di studio'
eb=rig.data.edit_bones;eb.remove(eb[0])
def joint(name,a,c,parent=None):
 j=eb.new(name);j.head=v(a);j.tail=v(c)
 if parent:j.parent=eb[parent]
joint('root',(0,0,84),(0,0,95))
joint('torso',(0,0,95),(0,0,149),'root')
joint('head',(0,0,149),(0,0,177),'torso')
for s in [-1,1]:
 joint('leg'+str(s),(9*s,0,90),(12*s,0,10),'root')
 joint('arm'+str(s),(21*s,0,140),(28*s,-2,114),'torso')
 joint('fore'+str(s),(28*s,-2,114),(30*s,-10,84),'arm'+str(s))
b.ops.object.mode_set(mode='OBJECT');b.context.view_layer.update()
for o,key in parts:
 world=o.matrix_world.copy();o.parent=rig;o.parent_type='BONE';o.parent_bone=key;o.matrix_world=world
sc.frame_end=120;sc.render.fps=24
for frame,f in [(1,0),(49,1),(92,0),(121,0)]:
 for key,angles in [('torso',(.018*f,0,.009*f)),('head',(-.024*f,.12*f,.027*f)),('fore-1',(.055*f,0,0))]:
  p=rig.pose.bones[key];p.rotation_mode='XYZ';p.rotation_euler=angles;p.keyframe_insert(data_path='rotation_euler',frame=frame)
sc.frame_set(1)
b.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.001));finish(b.context.object,'Studio',floor)
def aim(o,pt):o.rotation_euler=(Vector(pt)-o.location).to_track_quat('-Z','Y').to_euler()
for pos,power,tint,size in [((-2,-3,3.8),260,(1,.82,.65),2.3),((2,-2,2),68,(.73,.82,1),2),((1,2,3),490,(1,.72,.44),1.6)]:
 b.ops.object.light_add(type='AREA',location=pos);o=b.context.object;o.data.energy=power;o.data.color=tint;o.data.shape='DISK';o.data.size=size;aim(o,(0,0,1))
b.ops.object.camera_add();cam=b.context.object;sc.camera=cam;cam.data.type='ORTHO'
def render(name,a,close=False):
 h=1.58 if close else .91
 cam.location=(4*sin(a),-4*cos(a),h+.22);aim(cam,(0,0,h));cam.data.ortho_scale=.59 if close else 2.01
 sc.render.resolution_x=640 if close else 512;sc.render.resolution_y=720 if close else 960
 sc.render.filepath=os.path.join(root,name+'.png')
 if name=='TreQuarti':b.context.preferences.filepaths.save_version=0;b.ops.wm.save_as_mainfile(filepath=os.path.join(root,'Frontiera_Studio01.blend'))
 b.ops.render.render(write_still=True)
render('TreQuarti',.47)
render('Volto',.15,True)
render('Fronte',0)
render('Profilo',pi/2)
render('Retro',pi)

