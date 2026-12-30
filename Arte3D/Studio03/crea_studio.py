"""Frontiera • Studio 03. Eseguire con Blender in modalità background."""
from pathlib import Path
import numpy as np
here=Path(__file__).resolve().parent
previous=(here.parent/'Studio02'/'crea_studio.py').read_text()
exec(previous.split('exec(base)')[0])
base=base[:base.index(" ball('Palmo'")]+base[base.index(" bone='torso'\nstrip('Tracolla'"):]
base=base.replace('(140,0,1,8,7),(152,0,1,6,6),(163,0,1,6.4,6)','(140,0,1,8,7),(148,0,1,4.7,4.7),(154,0,1,4.35,4.4)')
base=base.replace("[(44,12*s,-1,6,6),(49,12*s,-2,8,9),(53,12*s,-1,7,7)", "[(44,12*s,-1,5,5),(48,12*s,-1,7.3,8.2),(50,12*s,-1,8.1,8.8),(52,12*s,-1,7.9,8.5),(54,12*s,-1,8.4,8.9)")
base=base.replace("vs.append((x+w*sin(a)*f,y-h*cos(a)*f,z+wr*6*sin(a*3+j)))","""px=x+w*sin(a)*f
   py=y-h*cos(a)*f
   if name in ['Coscia','Pantaloni','Manica','Avambraccio','Camicia']:
    zfold=sin(2*a+.82*j)*1.12+cos(3*a-.64*j)*.68
    f2=1+.049*sin(1.7*j+2.3*sin(a))+.025*cos(5*a+2*j)
    px=x+w*sin(a)*f2*f;py=y-h*cos(a)*f2*f
   else:zfold=0
   vs.append((px,py,z+wr*6*sin(a*3+j)+zfold))""")
exec(base)
from pathlib import Path
src=here/'fonti'
verts=[];groups={};uv=[]
for row in (src/'base.obj').read_text().splitlines():
 if row.startswith('v '):verts.append(list(map(float,row.split()[1:4])))
 if row.startswith('vt '):uv.append(list(map(float,row.split()[1:3])))
 if row.startswith('g '):g=row.split()[1];groups.setdefault(g,[])
 if row.startswith('f '):groups[g].append([int(k.split('/')[0])-1 for k in row.split()[1:]])
for fn,weight in [('caucasian-male-young',.84),('caucasian-male-old',.16),('universal-male-young-maxmuscle-averageweight',.24)]:
 for row in (src/(fn+'.target')).read_text().splitlines():
  if not row or row[0]=='#':continue
  i,*d=row.split()
  for a in range(3):verts[int(i)][a]+=weight*float(d[a])
def center(key):
 ids=set(i for f in groups[key] for i in f)
 return [sum(verts[i][a] for i in ids)/len(ids) for a in range(3)]

def extract(name,coords,valid,material):
 faces=[f for f in groups['body'] if all(valid(i) for i in f)]
 ids=sorted(set(i for f in faces for i in f))
 remap={k:j for j,k in enumerate(ids)}
 return mesh(name,[coords[i] for i in ids],[[remap[i] for i in f] for f in faces],material,1)
bone='head'
def headpoint(vec):
 x,y,z=vec
 return (10.72*x,-7.47-(z-1.29)*10.65,165.05+(y-8.16)*10.65)
coords=list(map(headpoint,verts))
# Raccordo svasato sul collo, nascosto dentro il colletto della camicia.
for i,(x,y,z) in enumerate(coords):
 if 146<z<154:
  t=min(1,max(0,(154-z)/5))
  coords[i]=(x*(1-.13*t),y*(1-.13*t),z-3.1*t)
faceMat=mat('Incarnato',(.44,.195,.098),.56)
head=extract('Viso',coords,lambda i:verts[i][1]>6.52,faceMat)
# Mappa locale del colore con variazioni di pigmentazione, orbite, labbra e barba.
def texture(name,colors):
 h,w,_=colors.shape
 img=b.data.images.new(name,width=w,height=h,alpha=False,float_buffer=False)
 rgba=np.ones((h,w,4),np.float32);rgba[:,:,:3]=np.clip(colors,.003,.98)
 img.colorspace_settings.name='Non-Color';rgba[:,:,:3]=np.where(rgba[:,:,:3]<.0031308,rgba[:,:,:3]*12.92,1.055*rgba[:,:,:3]**(1/2.4)-.055);img.pixels.foreach_set(rgba.ravel());img.update()
 img.filepath_raw=str(here/(name+'.png'));img.file_format='PNG';img.save()
 img.colorspace_settings.name='sRGB';img.reload();img.pack()
 return img
rng=np.random.default_rng(1827)
N=1024
def noise(n):
 vals=rng.standard_normal((n+1,n+1)).astype('f')
 a=np.arange(N)*n/N;k=a.astype(int);t=(a-k).astype('f');t=t*t*(3-2*t)
 h=vals[:,k]*(1-t)+vals[:,k+1]*t
 return h[k,:]*(1-t[:,None])+h[k+1,:]*t[:,None]
def pigment():
 z,x=np.mgrid[0:N,0:N].astype('f')/N
 x=(x-.5)*24;z=z*32+149
 a=abs(x)
 def soft(u,h,w,r):return np.exp(-((a-u)/w)**2-((z-h)/r)**2)
 freckles=noise(290);pore=noise(820)
 mottled=.038*noise(13)+.037*noise(37)+.034*noise(96)+.045*freckles+.042*pore
 cheek=soft(4,162.6,2.1,1.88)+.7*soft(0,160.8,1.8,1.3)
 orbit=soft(3.2,165.3,2.4,1.21)
 lips=np.exp(-((z-158.02+.14*(a/2.5)**2)/.53)**2-(a/2.45)**4)
 beard=np.clip((160.7-z-.48*np.sin(x*1.7)+.4*noise(25)+np.maximum(0,a-3.5)*.81)/2.4,0,1)*(1-lips)
 beard*=np.clip((z-150)*.5,0,1)
 base=np.array([.425,.19,.102],np.float32)*(1+mottled-.32*orbit-.20*beard)[:,:,None]
 base+=cheek[:,:,None]*[.04,-.017,-.008]
 base+=lips[:,:,None]*[-.038,-.092,-.041]
 base-=beard[:,:,None]*[.054,.012,-.003]
 base*=np.where((pore+.44*freckles>1.55)&(beard>.25),.57,1)[:,:,None]
 return texture('Pelle',base)
uvLayer=head.data.uv_layers.new(name='Layout')
for loop in head.data.loops:
 p=head.data.vertices[loop.vertex_index].co
 uvLayer.data[loop.index].uv=(.5+p.x/.24,(p.z-1.49)/.32)
def cloth_texture():
 grain=noise(1024)
 shade=1+.072*noise(7)+.09*noise(18)+.081*noise(47)+.10*noise(138)+.084*noise(382)+.10*grain
 return texture('Daino',shade[:,:,None]*np.array([.203,.082,.031]))
leatherTexture=cloth_texture()
node=faceMat.node_tree.nodes.new('ShaderNodeTexImage');node.image=pigment()
p=faceMat.node_tree.nodes.get('Principled BSDF')
faceMat.node_tree.links.new(node.outputs['Color'],p.inputs['Base Color'])
p.inputs['Subsurface Weight'].default_value=.06
p.inputs['Subsurface Scale'].default_value=.003
for s in [-1,1]:
 tag='l' if s>0 else 'r'
 x,y,z=headpoint(center('joint-'+tag+'-eye'))
 ball('Occhio',(x,y,z),(1.36,1.48,1.34),ivory)
 ball('Iride',(x,y-1.452,z-.22),(.596,.115,.595),hair)
 ball('Pupilla',(x,y-1.56,z-.26),(.273,.057,.276),dark)
 ball('Luce',(x-.14,y-1.626,z-.066),(.089,.043,.088),ivory)
# Proietta i peli sul viso per seguire le sopracciglia anche di profilo.
from mathutils.bvhtree import BVHTree
b.context.view_layer.update()
surface=BVHTree.FromObject(head,b.context.evaluated_depsgraph_get())
def depth(x,z):
 hit=surface.ray_cast((x*.01,-.4,z*.01),(0,1,0))[0]
 return hit.y*100 if hit else 0
for s in [-1,1]:
 for j in range(105):
  u=random.random();x=1.11+4.49*u
  z=166.16+.63*sin(u*2.7)+random.uniform(-.225,.21)
  pts=[]
  for t in (0,.5,1):
   a=s*(x+t*(.33+.53*u));h=z+.32*t*(1-1.6*u)
   pts.append((a,depth(a,h)-.043,h))
  line('Sopracciglio',pts,.052,hair,[.75,1,.12])
for i in range(1000):
 z=random.uniform(153.65,161.3);x=random.uniform(-6.3,6.3)
 if (z>160.6 and abs(x)<4.4) or (abs(x)<2.9 and 157.35<z<158.86) or (abs(x)>3.5 and z>156+abs(x)*.68):continue
 y=depth(x,z)
 if y<-3:line('Barba',[(x,y+.01,z),(x+.018,y-.035,z-.072),(x+.048,y-.063,z-.148)],.019,hair,[1,.72,.12])
# Orientare ciascun polso secondo l'asse anatomico fino alla falange centrale.
for s in [-1,1]:
 tag='l' if s>0 else 'r'
 wrist=Vector(center('joint-'+tag+'-hand'))
 direction=(Vector(center('joint-'+tag+'-finger-3-1'))-wrist).normalized()
 rotation=direction.rotation_difference(Vector((0,-1,.08)).normalized())
 local=[rotation @ (Vector(p)-wrist) for p in verts]
 coords=[(s*30+q.x*10,-10-q.z*10,86+q.y*10) for q in local]
 bone='fore'+str(s)
 extract('Palmo',coords,lambda i:verts[i][0]*s>4.24 and local[i].y<.38 and verts[i][1]<3.22,skin)
bone='head'
ball('Capelli',(0,3.8,170),(8.64,8.48,10.22),hair)
for s in [-1,1]:
 for i in range(64):
  u=i/63;a=random.uniform(-1,1)
  line('Onde',[(s*(1+u*5),-2+u*8,179),(s*7,-7+u*13,176+a),(s*(9+a*.51),-6+u*14,171+a),(s*(8.7+a*1.12),-4+u*13,166),(s*(9.16+a),-2+u*12,162+a),(s*(8+a),-1+u*10,158+random.random()*3)],.56,lock if i%4==0 else hair,[.9,1.4,1,.88,.81,.04])
# Ciocche arcuate con scriminatura laterale e lunghezze indipendenti.
ball('Capelli',(.1,-.8,174.35),(8.44,8.42,6.47),hair)
for i in range(90):
 u=i/89
 x=random.uniform(-7.3,7.3)
 a=random.uniform(-1,1)
 h=181.38-.059*x*x+.48*a
 flow=-1 if x<2.8 else 1
 line('Ciuffo',[(x*.58,4,h-1.42),(x*.86,-.4,h),(x+.48,-5.7+.047*x*x,h-.6),(x+.4*flow,-8.23+.044*x*x,176.1+.91*a),(x+1.25*flow,-9.6+.044*x*x,174+.77*a),(x+2.55*flow,-9.22+.055*x*x,171.3+1.58*a)],.39+random.random()*.2,hair if i%5 else lock,[.3,1.56,1.23,.98,.69,.02])
for s in [-1,1]:
 for i in range(28):
  h=random.uniform(-1,1);y=random.uniform(-5,5)
  line('Onde',[(s*5,y,178+h),(s*8.14,y-1,174+h),(s*(9.26+.54*h),y,170+h),(s*(8.92+.81*h),y+1.1,166+h),(s*(10.44+.82*h),y+2,163+h),(s*(8.4+h),y+3,159+2*h)],.34,lock if i%4==0 else hair,[.5,1.16,1,.8,.69,.01])
# Tesa incurvata, nastro in pelle e corona di feltro.
felt=mat('Feltro',(.145,.065,.028),.91,69)
vs=[];fs=[]
for j in range(6):
 r=.44+j*.112
 for i in range(64):
  a=i*pi/32
  vs.append((19*r*sin(a),-17*r*cos(a),173.9+3.1*r*r*sin(a)**6-1.11*r*cos(a)))
  k=j*64+i;q=j*64+(i+1)%64
  if j:fs.append((k-64,k,q,q-64))
mesh('Tesa',vs,fs,felt).modifiers.new('Bordo','SOLIDIFY').thickness=.004
loft('Corona',[(173,0,0,11.4,11.8),(176,0,0,11.7,12.3),(184,0,0,10.4,11),(185,0,0,9.2,10),(183.5,0,0,6,7)],felt,.019)
loft('Nastro',[(174,0,0,11.77,12.4),(174.4,0,0,11.91,12.54),(176.8,0,0,11.74,12.49),(177,0,0,11.67,12.3)],boot)
exec("for i in range(25):"+source.split("for i in range(25):")[-1].split("render('TreQuarti'")[0].replace('Frontiera_Studio01','Frontiera_Studio03'))
render('Volto',.18,True)
render('TreQuarti',.36)
render('Profilo',1.45,True)
for o in sc.objects:
 if o.name.split('.')[0] in ['Tesa','Corona','Nastro']:o.hide_render=True
render('SenzaCappello',-.45,True)

