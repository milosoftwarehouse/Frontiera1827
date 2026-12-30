"""Blender 5.3 • genera lo studio vestito e le parti mobili per RealityKit."""
from pathlib import Path
here = Path(__file__).resolve().parent
source = (here.parent/'Studio01'/'crea_studio.py').read_text()
base = source.split("bone='head'")[0]
base = base.replace('segments=24,ring_count=14','segments=16,ring_count=10').replace('d.bevel_resolution=2;d.resolution_u=5','d.bevel_resolution=1;d.resolution_u=3')
base = base.replace("mod.levels=mod.render_levels=sub","mod.levels=mod.render_levels=1")
base = base.replace("[(36,32,23,1.05),(39,32,23,1.04),(72,25,17,.94),(97,21,14,.86)", "[(96,21,17,.54),(100,21,17,.54)")
base = base.replace('for x,y,z in vs[:24]:','for x,y,z in []:')
base = base.replace("for i in range(6):","for i in range(0):")
base = base.replace('[(13,12*s,0,6,7)', '[(13,12*s,0,6,7)')
base = base.replace("(49,12*s,-2,8,9),(53", "(49,12*s,-2,8,9),(53,12*s,0,6,7)],pants,.073)\n loft('Coscia',[(44,12*s,-1,6,6),(49,12*s,-2,8,9),(53")
exec(base)
bone='head'
# Superficie continua dalla mandibola alle tempie. Le orbite e gli zigomi
# sono definiti rispetto alla superficie e condividono la stessa topologia.
profile=[(153,2.4,4,-4.7),(154,4.35,6.1,-3.6),(156,6.5,7.45,-1.9),(158,7.08,8.48,-.8),(160,7.25,8.84,-.23),(162,7.91,9.21,.06),(164,8.21,9.41,.2),(166,8.03,9.45,.24),(168,8.25,9.68,.22),(172,8.45,9.53,.39),(175,8.1,9.15,.62),(178,6.7,7.71,.8),(180,4.37,5.3,.8),(181,.4,.7,.8)]
def section(z):
 for a,c in zip(profile,profile[1:]):
  if z<=c[0]:
   t=(z-a[0])/(c[0]-a[0])
   return [i+(j-i)*t for i,j in zip(a[1:],c[1:])]
def face(x,z):
 w,h,y=section(z);u=abs(x)
 def g(a,c,d,e):return exp(-((u-a)/d)**2-((z-c)/e)**2)
 return y-h*max(0,1-(u/w)**2.4)**.48+.85*g(3.35,165,2.3,1.18)-.63*g(3.5,166.9,3,.75)-.55*g(4.7,162.6,2.12,1.2)-.42*g(0,158.9,3.8,1.15)-.34*g(0,154.84,3.8,.89)+.34*g(4.8,159.6,1.8,1.82)-.8*g(0,164.5,1.2,2.51)
vs=[];fs=[];n=80
for j in range(57):
 z=153+j*.5;w,h,y=section(z)
 for i in range(n):
  a=i*2*pi/n;x=w*sin(a);vs.append((x,face(x,z) if cos(a)>0 else y-h*cos(a),z))
  k=j*n+i;q=j*n+(i+1)%n
  if j:fs.append((k-n,q-n,q,k))
fs.extend([tuple(reversed(range(n))),tuple(range(len(vs)-n,len(vs)))])
mesh('Viso',vs,fs,skin)
loft('Naso',[(160.6,0,-9.6,.59,.63),(161.25,0,-10.07,1.25,1.76),(162,0,-10.31,1.26,1.91),(163.5,0,-9.73,1.05,1.57),(166.9,0,-9.21,.8,.69)],skin,0,22)
ball('Capelli',(0,3,169),(9.05,8.86,12.5),hair)
stubble=mat('Barba',(.089,.035,.017))
for s in [-1,1]:
 ball('Orecchio',(s*8.15,0,163),(1.3,1.8,3),skin)
 line('Elice',[(s*8.5,-1,161),(s*9.24,-1,164),(s*8.6,-1.35,165.4),(s*8,-1.46,164)],.28,skin)
 ball('Occhio',(s*3.35,-8.51,165.05),(1.68,.61,.66),ivory)
 ball('Iride',(s*3.35,-9.06,165.05),(.58,.14,.575),hair)
 ball('Pupilla',(s*3.35,-9.19,165.05),(.285,.069,.33),dark)
 ball('Luce',(s*3.35-.13,-9.26,165.21),(.075,.049,.075),ivory)
 for d in [-1,1]:
  lid=[(s*1.61,-8.95,165),(s*2.7,-9.18,165+d*.46),(s*3.71,-9.13,165.08+d*.53),(s*5.19,-8.08,165.17)]
  line('Palpebra',lid,.215,skin,[.42,1,.91,.25])
  if d==1:line('Ciglia',[(x,y-.15,z-.1) for x,y,z in lid],.082,hair,[.22,.73,1,.1])
 for j in range(8):
  pts=[]
  for u,z in [(1.26,166.69),(2.84,167.1),(4.13,167.35),(5.85,166.97)]:
   z+=random.uniform(-.22,.22);pts.append((s*u,face(u,z)-.13,z))
  line('Sopracciglio',pts,.104,hair,[.6,1,.82,.16])
 ball('Ala',(s*1.13,-9.76,161.4),(.77,.97,.56),skin)
 ball('Narice',(s*.92,-10.68,161.14),(.48,.23,.17),boot)
 line('Labbro',[(0,-9.86,158.71),(s*.77,-9.84,158.84),(s*2.63,-9.26,158.39)],.29,lip,[.67,1,.09])
 line('Bocca',[(0,-10.04,158.42),(s*1.38,-9.88,158.41),(s*2.72,-9.24,158.37)],.104,boot,[1,.92,.17])
 for i in range(33):
  u=i/32;a=random.uniform(-1,1)
  line('Onde',[(s*(1+u*5),-2+u*8,179),(s*7,-7+u*13,176+a),(s*(9+a*.51),-6+u*14,171+a),(s*(8.7+a),-4+u*13,166),(s*(10.32+a),-2+u*12,162+a),(s*(8+a),-1+u*10,158+random.random()*3)],.78,lock if i%4==0 else hair,[.9,1.4,1,.88,.81,.04])
ball('Labbro inferiore',(0,-9.62,158.06),(2.24,.47,.395),lip)
for i in range(460):
 z=random.uniform(153.6,161.7);w=section(z)[0];x=random.uniform(-w*.91,w*.91)
 if (z>160.6 and abs(x)<4.4) or (abs(x)<2.9 and 157.4<z<159.14) or (abs(x)>3.5 and z>156+abs(x)*.68):continue
 y=face(x,z)
 line('Barba',[(x,y+.05,z),(x+.055,y-.1,z-.18),(x+.07,y-.115,z-.32)],.044,stubble,[1,.65,.1])
for i in range(32):
 x=random.uniform(-7,7);z=random.uniform(170,174)
 line('Ciuffo',[(x*.6,2,179),(x+1,-4,181+random.uniform(-.6,.3)),(x+1,-8.72+abs(x)*.25,176),(x-2,-10.2+abs(x)*.29,174),(x-3,-9.72+abs(x)*.29,z)],.77,hair if i%3 else lock,[1,1.4,1,.64,.04])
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
exec("for i in range(25):"+source.split("for i in range(25):")[-1].split("render('TreQuarti'")[0].replace('Frontiera_Studio01','Frontiera_Studio02'))
render('TreQuarti',.36)
render('Volto',.18,True)

