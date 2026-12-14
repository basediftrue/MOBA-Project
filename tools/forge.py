"""Bake the arena and articulated character parts as shared, vertex-coloured triangle meshes."""
import math as m, random,struct,os,sys
from pathlib import Path
from math import sin,cos,pi,sqrt,hypot
R=random.Random(8431)
U=R.uniform
pick=R.choice
meshes={}
triangles=[]
def mesh(name):
 global triangles
 triangles=[]
 meshes[name]=triangles
def rgb(c):
 if isinstance(c,str):
  return tuple(bytes.fromhex(c))
 return c
def tint(c,v):
 return tuple(int(max(0,min(255,x*v))) for x in rgb(c))
def mix(c,d,f):
 return tuple(int(x*(1-f)+y*f) for x,y in zip(rgb(c),rgb(d)))
SMOOTH=1
def tri(a,b,c,col,lit=True):
 if lit:
  u,v,w=[d-e for d,e in zip(b,a)];x,y,z=[d-e for d,e in zip(c,a)]
  nx,ny,nz=v*z-w*y,w*x-u*z,u*y-v*x
  dist=sqrt(nx*nx+ny*ny+nz*nz)
  if dist<.0001:return
  shade=(.8+.31*(-nx*.58+ny*.74+nz*.35)/dist)*(U(.956,1.045) if SMOOTH==1 else 1)
  col=tint(col,shade)
 triangles.append((a,b,c,rgb(col)))
def quad(a,b,c,d,col,lit=True):
 tri(a,b,c,col,lit);tri(a,c,d,col,lit)
def ring(x,y,z,w,d,n=8,ang=0):
 return [(x+w*cos(ang+2*pi*i/n),y,z+d*sin(ang+2*pi*i/n)) for i in range(n)]
def cylinder(x,y,z,r1,r2,h,c,n=8,aspect=1,angle=0,lean=0):
 n=int(n*SMOOTH)
 a=ring(x,y,z,r1,r1*aspect,n,angle)
 b=ring(x+lean,y+h,z,r2,r2*aspect,n,angle)
 for i in range(n):
  j=(i+1)%n
  quad(a[i],b[i],b[j],a[j],c)
  if r2>0:tri((x+lean,y+h,z),b[j],b[i],c)
def ball(x,y,z,rx,ry,rz,c,n=7,l=4):
 n,l=int(n*SMOOTH),int(l*SMOOTH)
 a=ring(x,y-ry,z,0,0,n)
 for k in range(1,l+1):
  theta=pi*k/l
  b=ring(x,y-ry*cos(theta),z,rx*sin(theta),rz*sin(theta),n,.23*(k%2))
  for i in range(n):quad(a[i],b[i],b[(i+1)%n],a[(i+1)%n],c)
  a=b
def box(x,y,z,w,h,d,c):
 a=[(x+i*w*.5,y-h*.5,z+j*d*.5) for i,j in [(1,1),(-1,1),(-1,-1),(1,-1)]]
 b=[(p[0],y+h*.5,p[2]) for p in a]
 for i in range(4):quad(a[i],b[i],b[(i+1)%4],a[(i+1)%4],c)
 quad(*b[::-1],c)
def tube(a,b,r,s,c,n=6):
 import math
 n=int(n*SMOOTH)
 dx,dy,dz=[q-p for p,q in zip(a,b)]
 length=math.hypot(dx,dy,dz)
 if length<0.01:return
 ang=m.atan2(dz,dx);v=[-sin(ang),0,cos(ang)];w=[dy*cos(ang)/length,-hypot(dx,dz)/length,dy*sin(ang)/length]
 def section(p,rad):
  return [tuple(p[k]+rad*(cos(i*2*pi/n)*v[k]+sin(i*2*pi/n)*w[k]) for k in range(3)) for i in range(n)]
 aa=section(a,r);bb=section(b,s)
 for i in range(n):
  quad(aa[i],bb[i],bb[i-1],aa[i-1],c)
  tri(b,bb[i-1],bb[i],c)
def disc(x,y,z,w,d,c,n=12):
 a=ring(x,y,z,w,d,n)
 for i in range(n):tri((x,y,z),a[i-1],a[i],c,False)
def band(x,y,z,r,width,c,n=16):
 a,b=ring(x,y,z,r,r,n),ring(x,y,z,r-width,r-width,n)
 for i in range(n):quad(a[i],a[i-1],b[i-1],b[i],c,False)

gold='e8a435';glint='ffe391';iron='506878';silver='b5d5df';white='f9f4dc';dark='202035';wood='713c27';leather='9e532e';aqua='3cfbea';ice='65deff';red='df4330'
def gem(x,y,z,r,c):
 global SMOOTH
 keep,SMOOTH=SMOOTH,1
 cylinder(x,y-r*1.5,z,0,r,r*1.65,c,5)
 cylinder(x,y+.15*r,z,r,0,r*1.3,tint(c,1.25),5)
 SMOOTH=keep
def face(x,y,z,r,c,hair,eyes='9ffff8',elf=False):
 ball(x,y+2,z,r,r*1.08,r*.97,c,8,5)
 ball(x,y+r*.6,z-2,r*1.1,r*.79,r,hair)
 for side in [-1,1]:
  ball(x+side*r*.44,y+2,z+r*.875,r*.32,r*.18,r*.16,dark,5,3)
  ball(x+side*r*.44,y+2,z+r*.98,r*.21,r*.095,r*.09,eyes,5,3)
  tube((x+side*r*.16,y+3.6,z+r*.97),(x+side*r*.82,y+5,z+r*.64),.85,1.25,hair)
  if elf:tube((x+side*r*.85,y+1,z),(x+side*r*1.84,y+8,z-4),3.8,.15,c)
 ball(x,y-.45,z+r*.98,1.45,1.68,1.6,tint(c,.92),5,3)
def section(i,part='hero',side=0):
 global triangles
 triangles=meshes.setdefault(part+str(i)+(str(side) if side else ''),[])
def hero(i):
 robe,trim,skin,hair,eyes=[
 ('2457bd',gold,'f3b079','ffc049',ice),('22448e',ice,'e6ae9a','eaf4ff',aqua),
 ('98b3ce',gold,'df9866','774323',ice),('3a2355','c63c59','b07ca9','271d33','96ff4c'),
 ('b65125','ea9334','88b73a','41582d','ccff4a'),('79452a','49bace','955330','4e291e','efcf69'),
 ('952339','ff6841','73354b','38192d','fff070')][i]
 big=i in [2,5,3]
 w=1.18 if big else 1
 mesh('hero'+str(i))
 disc(0,1,1,31*w,21,'273f32')
 cloak=[white,'3875dc','a31e32','861633','794024','333758','bb2736'][i]
 cylinder(0,6,-8,23*w,14*w,44,cloak,8,.55)
 cylinder(0,7,-8,23.3*w,22*w,3,trim,8,.57)
 for side in [-1,1]:
  section(i,"leg",side)
  tube((side*9,23,0),(side*10,7,4),6,6,dark)
  ball(side*10,6,6,7,6,10,leather if not big else iron)
 section(i)
 if i in [0,1,3,6]:
  cylinder(0,6,0,21,12,32,robe,9,.78)
  cylinder(0,6,0,21,20,3,trim,9,.8)
  box(0,21,14,10,29,3,white if i==0 else trim)
 cylinder(0,23,0,12*w,19*w,27,robe,8,.72)
 cylinder(0,28,0,14*w,14*w,5,wood,8,.8)
 box(0,30,12,7,5,3,gold)
 cylinder(0,46,0,18*w,13,8,trim,9,.73)
 gem(0,45,13*w,4.5,eyes)
 for side in [-1,1]:
  section(i,"arm",side)
  x=side*19*w
  tube((x,46,1),(side*24*w,33,10),9,5.5,robe)
  ball(x,46,0,12*w,10*w,13,trim,6)
  ball(x,49,1,10*w,9*w,11,white if i==0 else robe,6)
  if i in [0,1,2,3,6]:
   tube((x,52,0),(x*1.32,64 if i!=1 else 73,-3),5,0,trim,5)
  tube((side*24*w,32,10),(side*24*w,38,19),6,5,trim)
  ball(side*24*w,39,19,5.7,6,5.5,skin)
  section(i)
  if i==3:
   for k in range(3):
    p=(side*(51-k*7),83-k*12,-13)
    tube((side*12,51,-9),p,5,1.1,'513352')
    tri((side*11,39,-12),p,(p[0]+side*2,28-k*4,-16),'862348',False)
    tri((side*11,39,-12),p,(side*18,65,-15),'c13b60',False)
 if i==5:
  ball(0,62,5,18,17,15,skin,8)
  ball(0,54,19,13,8,8,'c88458')
  for side in [-1,1]:
   tube((side*12,64,5),(side*26,69,1),7,4.7,white)
   tube((side*26,69,1),(side*31,82,-1),4.7,0,glint)
   ball(side*7,63,18,3,2.5,2,eyes)
   ball(side*5,55,25,2,1,2,dark)
  for k in range(4):tube((-5+k*3,71,0),(-9+k*6,85,-8),5,0,red)
 else:
  face(0,61,3,14,skin,hair,eyes,i in [0,1,3,4])
  if i in [0,1]:
   for side in [-1,1]:tube((side*11,69,-1),(side*16,38,-13),7,3,hair)
   cylinder(0,67,3,15.8,16.1,3,trim,9)
   gem(0,69,18,3.4,eyes)
  if i==2:
   cylinder(0,41,12,3,13,18,hair,6,.74)
  if i in [3,6]:
   for side in [-1,1]:
    tube((side*10,66,1),(side*18,82,-2),6,3,'462b32')
    tube((side*18,82,-2),(side*13,90,-1),3,0,glint)
 if i==0:
  section(i,"arm",-1)
  tube((-24,4,19),(-24,72,19),2.4,2.7,gold)
  for side in [-1,1]:tube((-24,66,19),(-24+side*10,81,19),4,.5,glint)
  gem(-24,79,19,7,ice)
  section(i,"arm",1)
  box(26,53,19,12,12,12,gold);gem(26,54,26,4,aqua)
 elif i in [1,3,6]:
  for side in [-1,1]:
   section(i,"arm",side)
   gem(side*24*w,50,20,8,eyes)
   for j in range(3):gem(side*24*w+U(-10,10),U(56,65),U(12,23),2.3,eyes)
 elif i==2:
  section(i,"arm",-1)
  tube((-29,8,20),(-29,62,20),3.8,3.8,wood)
  box(-29,60,20,30,17,17,iron)
  for s in [-1,1]:box(-29+s*12,60,20,6,19,19,gold)
  gem(-29,60,29,5,glint)
  section(i,"arm",1)
  ball(28,37,22,16,19,6,gold)
  ball(28,37,25,13,16,5,'3159a5')
  gem(28,37,30,5,glint)
 elif i==4:
  for k in [-1,1]:
   section(i)
   ball(k*7,64,16,7.1,6,4,wood);ball(k*7,64,19,5.5,4.5,4,glint)
   cylinder(k*12,41,-13,8,8,27,'74e122',6)
   cylinder(k*12,66,-13,9,9,4,gold,6)
   section(i,"arm",k)
   ball(k*25,48,20,9,9,8,'81f553');cylinder(k*25,55,20,4,4,6,gold)
 elif i==5:
  section(i,"arm",1)
  cylinder(32,4,20,6,7,48,wood,7)
  cylinder(32,48,20,12,13,36,'ba6931',7)
  for h in [49,59,79]:cylinder(32,h,20,13,13,4,trim)
  gem(32,69,33,6,glint)
for i in range(7):hero(i)
def star(x,y,z,r,c,facing=1):
 pts=[(x+(r if k%2==0 else r*.42)*sin(k*pi/5),y+(r if k%2==0 else r*.42)*cos(k*pi/5),z) for k in range(10)]
 for k in range(10):
  a,b=pts[k],pts[(k+1)%10]
  tri((x,y,z),a,b,c,False) if facing>0 else tri((x,y,z),b,a,c,False)
# Joint pivots of Sky Assist's skeleton, in model units. scripts/painter.gd uses the same numbers.
SKY_PIVOTS={'sky_hips':(0,46,0),'sky_chest':(0,50,0),'sky_head':(0,72,0),'sky_cloak':(0,70,-8),
 'sky_upper-1':(-15,68,0),'sky_upper1':(15,68,0),'sky_fore-1':(-17.5,52,0),'sky_fore1':(17.5,52,0),
 'sky_thigh-1':(-6,46,0),'sky_thigh1':(6,46,0),'sky_shin-1':(-7,26,1),'sky_shin1':(7,26,1),'sky_staff':(0,0,0)}
def sky_assist():
 """Sky Assist (hero 0): a tall elven battle-mage in blue pauldrons, a high white collar, gold plate and a long cloak.
 Each bone is its own mesh, built in place and then moved to its pivot. pose0 is the whole figure at rest for the portrait."""
 global SMOOTH,triangles
 blue='2350b8';navy='183a88';snow='e9ecef';slate='3d4452';coal='2c313c';gold='d49a2e';shine='f0c75a';bronze='9c6b1c'
 hide='6b3f22';skin='f0cfb0';hair='efd27a';ash='c9a54e';steel='5b6066';pale='aeb4ba';wrap='c9d2da';sea='3a5a8a';timber='5e3a20'
 for name in list(SKY_PIVOTS)+['pose0']:meshes[name]=[]
 def part(name):
  global triangles
  triangles=meshes[name]
 def turned(start,pivot,axis,angle):
  c,s=cos(angle),sin(angle)
  def r(p):
   x,y,z=p[0]-pivot[0],p[1]-pivot[1],p[2]-pivot[2]
   if axis=='z':x,y=x*c-y*s,x*s+y*c
   elif axis=='x':y,z=y*c-z*s,y*s+z*c
   else:x,z=x*c+z*s,-x*s+z*c
   return (x+pivot[0],y+pivot[1],z+pivot[2])
  triangles[start:]=[(r(a),r(b),r(c_),col) for a,b,c_,col in triangles[start:]]
 def cog(x,y,z,r,col,hub='2c313c',facing=1):
  # Flat brass gear facing +z (or -z): eight square teeth and a dark hub.
  pts=[]
  for k in range(32):
   a=k*2*pi/32;rad=r if (k//2)%2==0 else r*.76
   pts.append((x+rad*sin(a),y+rad*cos(a),z))
  for i in range(32):
   if facing>0:tri((x,y,z),pts[i-1],pts[i],col,False)
   else:tri((x,y,z),pts[i],pts[i-1],col,False)
  hole=[(x+r*.3*sin(k*pi/4),y+r*.3*cos(k*pi/4),z+.15*facing) for k in range(8)]
  for i in range(8):tri((x,y,z+.15*facing),hole[i-1] if facing>0 else hole[i],hole[i] if facing>0 else hole[i-1],hub,False)
 SMOOTH=2
 # Hips: trousers, belt with a gold buckle plate, the front tabard and a book satchel on the back hip.
 part('sky_hips')
 cylinder(0,39,0,9.8,10.2,11,slate,8,.72)
 cylinder(0,46.4,0,11,11,3.6,bronze,10,.76)
 cylinder(0,49.6,0,11.1,11.1,.8,shine,10,.76)
 box(0,48.2,8.7,8.4,6.4,1.6,gold);cog(0,48.2,9.6,3.4,shine);gem(0,48.2,10.2,1.2,'65deff')
 def flap(grow,z,col,top=43.5,tip=10):
  a,b=5.2+grow,6.6+grow
  quad((-a,top,9.4+z),(a,top,9.4+z),(b,tip+6-grow,11.8+z),(-b,tip+6-grow,11.8+z),col)
  tri((-b,tip+6-grow,11.8+z),(b,tip+6-grow,11.8+z),(0,tip-grow*1.4,12.4+z),col)
 flap(.9,0,gold);flap(0,.3,snow);flap(-1.9,.6,blue)
 quad((0,40,13.4),(2.2,33,13.9),(0,26,14.3),(-2.2,33,13.9),snow)
 quad((0,37,13.6),(1.1,33,13.95),(0,29,14.2),(-1.1,33,13.95),gold)
 box(-10.5,41,-6,4.6,10,8,hide);box(-12.9,42,-6,.8,2.2,2.6,shine)
 tube((-10.8,47,-2),(-10.8,46.5,-9),.8,.8,hide,4)
 # Chest: slate tunic, white lapels in a V with gold piping, a tall flared white collar and a leather strap.
 part('sky_chest')
 cylinder(0,50,0,10.2,13.6,16,slate,10,.7)
 cylinder(0,66,0,13.6,8.5,5,slate,10,.72)
 for s in [-1,1]:
  quad((s*10.5,69,5.5),(s*3.4,69,8.8),(0,55,10.3),(s*8.6,58,8.6),snow)
  tube((s*3.4,69,8.9),(0,55,10.5),.75,.75,gold,5)
  tube((s*10.5,69,5.6),(s*8.6,58,8.7),.75,.75,gold,5)
 cylinder(0,67.5,-1.2,8.2,11.5,9,snow,10,.86)
 cylinder(0,76.3,-1.2,11.6,11.6,.9,gold,10,.86)
 cylinder(0,67.5,-1.2,8.4,8.4,.9,gold,10,.86)
 tube((10.5,69,6),(-9,48,9.4),1.4,1.4,hide,5)
 box(1.2,59,9.6,3,3,1.2,shine)
 # Head: strong jaw, fair skin, glowing eyes, swept-back blond hair with a long tail, and tall elven ears.
 part('sky_head')
 cylinder(0,69,0,3.9,3.6,9,skin,6)
 face(0,82,1.6,7.8,skin,hair,'a8fff4',False)
 ball(0,77.6,3.6,5.4,3.6,4.6,skin)
 for s in [-1,1]:
  tube((s*7,83.4,0),(s*16.5,97,-5.5),2.7,.2,skin,5)
  tube((s*7.2,83.2,.6),(s*14.5,93.5,-4),1.1,.1,'e0a88a',4)
  tube((s*2,90.5,6.5),(s*8,86.5,2),2.3,1.2,hair,5)
  tube((s*7.6,85,1),(s*8.2,77,-3),2,1,ash,5)
 ball(0,86.6,-1.8,8.9,6.8,9.6,hair)
 tube((0,87,-7.5),(0,77,-11.5),4.2,3.6,hair);tube((0,77,-11.5),(0,61,-12.8),3.6,1.4,hair)
 cylinder(0,74,-11.6,3.9,3.9,1.8,gold,6)
 # Cloak: white field, blue border, gold edge, navy lining, and a blue emblem of our own (a winged sky star).
 part('sky_cloak')
 def drape(u,v,inset=0):
  half=13.5+11*v*v**.15
  return (u*half,70-66*v,-8-11*v-3*(1-u*u)*(.4+.6*v)+inset)
 cols,rows=10,12
 for r in range(rows):
  for c in range(cols):
   u0,u1=-1+2*c/cols,-1+2*(c+1)/cols;v0,v1=r/rows,(r+1)/rows
   edge=c in (0,cols-1) or r==rows-1
   quad(drape(u0,v0),drape(u1,v0),drape(u1,v1),drape(u0,v1),blue if edge else snow)
   quad(drape(u0,v0,.7),drape(u0,v1,.7),drape(u1,v1,.7),drape(u1,v0,.7),navy)
 for k in range(cols):
  for v in [1.0]:tube(drape(-1+2*k/cols,v,-.3),drape(-1+2*(k+1)/cols,v,-.3),.9,.9,gold,4)
 for k in range(rows):
  for u in [-1,1]:tube(drape(u,k/rows,-.3),drape(u,(k+1)/rows,-.3),.9,.9,gold,4)
 def mark(points,col,depth=.8):
  pts=[drape(u,v,-depth) for u,v in points]
  cx=sum(p[0] for p in pts)/len(pts);cy=sum(p[1] for p in pts)/len(pts);cz=sum(p[2] for p in pts)/len(pts)
  for i in range(len(pts)):tri((cx,cy,cz),pts[i],pts[i-1],col,False)
 star_pts=[]
 for k in range(16):
  a=k*pi/8;rad=(.46 if k%4==0 else .3 if k%2==0 else .12)
  star_pts.append((rad*sin(a),.3-rad*cos(a)*.42))
 mark(star_pts,blue)
 mark([(0,.25),(.1,.3),(0,.35),(-.1,.3)],gold,1.1)
 for s in [-1,1]:
  mark([(s*.2,.42),(s*.78,.5),(s*.72,.6),(s*.18,.5)],blue)
  mark([(s*.16,.6),(s*.66,.7),(s*.6,.78),(s*.14,.68)],blue)
 mark([(-.42,.92),(0,.7),(.42,.92),(.3,.92),(0,.8),(-.3,.92)],blue)
 # Arms: broad swept pauldrons (blue shell, white rim, gold edge) over slate sleeves, gold bracers and gloves.
 for s in [-1,1]:
  part('sky_upper'+str(s))
  start=len(triangles)
  ball(s*18.5,70,0,12.5,5.6,12,blue)
  ball(s*18.5,72.4,0,8,3.2,9,blue)
  ball(s*19,67.2,0,13.2,2.7,12.6,snow)
  ball(s*19.2,66,0,13.6,1.3,13,gold)
  tube((s*12,75,0),(s*27,69.5,0),1,1,gold,5)
  cog(s*19,70,12.3,2.6,shine)
  turned(start,(s*15,68,0),'z',s*-.32)
  tube((s*16,66,0),(s*17.5,52,0),4.7,4.1,slate)
  part('sky_fore'+str(s))
  ball(s*17.5,52,-.6,4.5,4.5,4.5,gold)
  cylinder(s*17.5,52.5,-4.6,1.5,0,3.5,shine,5)
  tube((s*17.5,51,.4),(s*17.5,40.5,3),4.4,5.5,gold)
  cylinder(s*17.5,41,2.9,5.6,5.6,1.2,shine,8)
  ball(s*17.5,37.6,3.8,3.6,4.3,3.5,bronze)
  ball(s*(17.5-3.2),39,6,1.5,2.4,1.5,bronze,5,3)
 # Legs: slate trousers with gold thigh plates, round knee guards, broad greaves and curled boots.
 for s in [-1,1]:
  part('sky_thigh'+str(s))
  tube((s*6,46,0),(s*7,26,1),5.8,4.7,slate)
  ball(s*6.8,35,3.6,4.6,8.4,2.8,gold)
  part('sky_shin'+str(s))
  ball(s*7,25.6,3.4,5.2,5.2,4.8,gold)
  ball(s*7,25.6,6.8,2.6,3,2,shine)
  tube((s*7,24,1.4),(s*7.4,8,1.2),5.4,4.6,gold)
  cylinder(s*7.4,7,1.2,5.3,5.6,2.4,shine,8)
  ball(s*7.4,4,4.6,5.4,4.2,9.8,gold)
  tube((s*7.4,3.4,12.5),(s*7.4,6.2,17.5),2.8,.4,gold,5)
  disc(s*7.4,.3,4.6,5.2,9.6,coal)
 # Staff, built around the grip: tall wooden shaft, a spiral of silver and blue cord, a bronze collar and a steel orb.
 part('sky_staff')
 cylinder(0,-38,0,1.8,1.6,110,timber,6)
 for k in range(14):
  a=k*1.6;y=-35+k*2.2
  tube((2*cos(a),y,2*sin(a)),(2*cos(a+1.6),y+2.2,2*sin(a+1.6)),.75,.75,wrap if k%2 else sea,4)
 cylinder(0,-5,0,2.1,2.1,9,hide,6)
 cylinder(0,68,0,2,3.4,3.5,bronze,6)
 cylinder(0,71.4,0,3.4,2.4,1.5,shine,6)
 ball(0,77,0,6.2,6.2,6.2,steel,9,6)
 ball(1.8,79.2,2.4,2.4,2.2,2.2,pale,6,3)
 for k in range(4):
  a=k*pi/2
  tube((3.1*cos(a),71.5,3.1*sin(a)),(6.9*cos(a),77,6.9*sin(a)),.7,.7,bronze,4)
  tube((6.9*cos(a),77,6.9*sin(a)),(2*cos(a),83.6,2*sin(a)),.7,.5,bronze,4)
 cylinder(0,76.4,0,6.6,6.6,1.2,bronze,10)
 cylinder(0,83.4,0,1.4,.6,2.4,shine,6)
 SMOOTH=1
 # Baked light: a soft top-to-bottom gradient, like a hand-painted texture.
 for name in SKY_PIVOTS:
  if name=='sky_staff':continue
  meshes[name][:]=[(a,b,c,tint(col,.8+.26*min(1,max(0,(a[1]+b[1]+c[1])/280)))) for a,b,c,col in meshes[name]]
 hand=(-17.5,37.6,3.8)
 moved=lambda p:(p[0]+hand[0],p[1]+hand[1],p[2]+hand[2])
 for name in SKY_PIVOTS:
  if name!='sky_staff':meshes['pose0']+=meshes[name]
 meshes['pose0']+=[(moved(a),moved(b),moved(c),col) for a,b,c,col in meshes['sky_staff']]
 for name,(px,py,pz) in SKY_PIVOTS.items():
  local=lambda p:(p[0]-px,p[1]-py,p[2]-pz)
  meshes[name][:]=[(local(a),local(b),local(c),col) for a,b,c,col in meshes[name]]
# Sky Assist gets its own skeleton from its own random stream, so every other mesh bakes exactly as before.
saved_U,U=U,random.Random(2025).uniform
sky_assist()
U=saved_U
for name,parts in meshes.items():
 if name.startswith(('leg','arm')):
  pivot=23 if name.startswith('leg') else 46
  def local(point):return (point[0],point[1]-pivot,point[2])
  parts[:]=[(local(a),local(b),local(c),col) for a,b,c,col in parts]
for kind in ['boar','stag']:
 mesh(kind);stag=kind=='stag'
 fur='e5c991' if stag else '8e5030'
 disc(0,1,0,32,33,'2c4329')
 for s in [-1,1]:
  for v in [-1,1]:tube((s*12,27,v*15),(s*13,3,v*18),6.5,4,wood)
 ball(0,30,0,21,18,31,fur,8)
 ball(0,44 if stag else 37,21,16,16,15,fur)
 ball(0,37 if stag else 31,34,10,8,8,leather if stag else 'dd8c71')
 for s in [-1,1]:
  ball(s*8,44 if stag else 37,33,2.7,2.4,2,'ffca4b')
  if stag:
   tube((s*8,52,19),(s*32,78,10),4,1,gold)
   for j in range(3):
    tube((s*(12+j*7),56+j*7,17-j*2),(s*(10+j*7),72+j*7,12-j*2),3,0,glint)
   tube((s*25,70,11),(s*41,75,16),3.2,.2,glint)
  else:
   tube((s*10,27,34),(s*19,39,36),4,0,white)
   tube((s*10,43,18),(s*16,54,16),5,0,fur)
 for j in range(5):tube((0,43,j*7-16),(0,57,j*7-23),7,1,white if stag else '472523')
mesh('stone');disc(0,1,0,33,23,'2e462c')
for s in [-1,1]:
 ball(s*12,11,3,12,11,14,iron,6,3)
 ball(s*25,25,10,12,18,13,'727a70',6,3)
 ball(s*19,41,0,16,14,16,'94ad4e',6,3)
ball(0,29,0,21,24,16,'6d7769')
ball(0,51,7,15,13,13,'8e9e90',6,3)
for s in [-1,1]:gem(s*6,51,18,3.4,'99ff41')
for k in range(5):tube((0,58,2),(U(-16,16),U(63,78),U(-13,4)),5,0,'81b83e')
mesh('snake');disc(0,1,0,36,31,'253633')
for k in range(13):
 a=k*.65;ball(20*cos(a),10+k*.9,18*sin(a),13,11,13,'7436af',6,3)
tube((0,15,0),(0,60,4),15,11,'ba57c9')
for s in [-1,1]:
 ball(s*16,50,0,17,26,10,'642284')
 ball(s*17,52,7,12,20,6,'b849c5')
ball(0,61,12,16,13,16,'8539be')
for s in [-1,1]:
 gem(s*8,65,25,3,'fff733')
 tube((s*8,58,24),(s*7,46,25),2.8,0,white)
gem(0,73,15,5,'ff8feb')
for team in range(2):
 c=['299abd','c93b37'][team];tone=[aqua,'ff754c'][team]
 mesh('creep'+str(team))
 disc(0,1,0,16,12,'31412d')
 for side in [-1,1]:box(side*5,6,0,6,9,6,wood)
 cylinder(0,8,0,10,12,15,c,6)
 ball(0,27,0,11,10,10,iron,6)
 ball(0,30,0,10,8,10,c,6)
 box(0,27,9,12,3,2,tone)
 tube((10,17,3),(11,35,12),2.7,.7,silver)
 ball(-11,18,5,7,8,3,c)
 mesh('core'+str(team))
 disc(0,.6,0,90,87,'4e5746',16)
 for y,r,col in [(1,77,iron),(10,68,'a59780'),(18,58,iron),(28,53,c)]:
  cylinder(0,y,0,r,r-3,11,col,12)
 for k in range(8):
  x,z=49*cos(k*pi/4),49*sin(k*pi/4)
  cylinder(x,31,z,10,10,32,'acaaa1',6)
  cylinder(x,59,z,13,1,19,c,6)
  gem(x,79,z,4,tone)
 cylinder(0,33,0,33,32,41,'827d78')
 cylinder(0,70,0,38,32,10,gold)
 gem(0,115,0,30,tone)
# Rune-topped stalls and local wildlife
for i,hue in enumerate(['247bb8','6745a5','cd5c36','23837d','b13844','4b913a']):
 mesh('shop'+str(i))
 disc(0,1,1,112,94,'3c533b')
 cylinder(0,2,0,100,92,20,'82766e',8,.76)
 box(0,44,-21,134,60,51,wood)
 for s in [-1,1]:
  for z in [39,-47]:
   cylinder(69*s,14,z,8,7,100,'5e3628',6)
   cylinder(69*s,97,z,10,10,9,gold,6)
  gem(69*s,86,48,11,'ffdf78')
 box(0,42,42,150,45,25,wood)
 box(0,66,42,156,5,30,'c39150')
 for k in range(7):
  x=26*k-91
  col=hue if k%2==0 else 'eedcae'
  for sign in [-1,1]:
   quad((x,150,0),(x+26,150,0),(x+26,108,70*sign),(x,108,70*sign),col)
   tri((x,108,70*sign),(x+26,108,70*sign),(x+13,91,70*sign),col)
  if k%2==0:gem(x+13,75,42,8,['ff4e43',aqua,'bc7cff','ffde44'][k//2])
 cylinder(0,148,0,5,5,40,wood)
 gem(0,189,0,17,hue)
for i,(model,skin,shirt) in enumerate([('ogre','dc9c69','8f3430'),('troll','79ad87','623791'),('bone','decdb1','53355e'),('mammoth','b88052','854828')]):
 mesh(model)
 disc(0,1,0,31,19,'2d4129')
 for side in [-1,1]:
  tube((side*9,3,0),(side*8,20,0),7,5,wood)
  tube((side*14,39,2),(side*24,21,9),8,6,skin)
  ball(side*15,40,0,10,9,10,shirt,6,3)
 ball(0,29,0,18,20,14,skin,8,4)
 cylinder(0,14,0,18,15,11,shirt)
 cylinder(0,22,0,17,16,4,gold)
 face(0,48,6,12,skin,wood if i!=2 else skin,elf=i==1)
 if i==3:
  tube((0,48,14),(0,20,26),7,4,skin)
  for s in [-1,1]:tube((s*7,39,16),(s*14,49,33),4,0,white)
 if i==1:
  for j in range(5):tube((0,54,10-j*4),(0,69,7-j*6),5,.5,'da3538')
mesh('spider')
disc(0,1,0,30,25,'2c4425')
ball(0,18,-9,18,17,22,'66387b')
ball(0,18,12,14,13,14,'38194e')
for side in [-1,1]:
 for j in range(4):
  tip=(side*(26+j*1.8),30,14*j-22)
  tube((0,16,0),tip,5,3,'492651')
  tube(tip,(side*43,3,18*j-25),3,.7,'d48768')
  ball(side*(2+3*j),21,26-j,1.7,2,2,'ff6344',5,3)
 tube((side*5,16,22),(side*9,6,31),3,0,white)
mesh('drake')
disc(0,1,0,27,24,'35463d')
ball(0,27,0,14,18,23,'327bae')
tube((0,24,-12),(0,16,-52),10,1,'4785ac')
ball(0,46,15,14,13,17,'387cb8')
ball(0,41,28,10,6,9,'72d4e0')
for side in [-1,1]:
 ball(side*7,49,27,3,2,2,'ffdb76')
 for j in range(3):
  a=(side*10,32,0);b=(side*(50-7*j),56-j*3,21-17*j);c=(side*(43-7*j),53-j*3,4-17*j)
  tri(a,b,c,'78c4f7');tube(a,b,3,1,'255e9d')
 tube((side*9,53,7),(side*16,67,-4),4,.4,gold)
 tube((side*8,23,7),(side*14,3,14),5,3,iron)

# This bake is self-contained. Positions are in world units, +Z = south.
import json
root=Path(__file__).resolve().parents[1]
layout=json.loads((root/'tools/valley.json').read_text())
surface=(root/'tools/surface.dat').read_bytes()
for team,col in enumerate(['2759d5','c12f25']):
 mesh('tower'+str(team))
 tone=['61eaff','ff8135'][team]
 cylinder(0,-91,0,105,92,94,'625850',9)
 disc(12,1,11,94,79,'273a32',10)
 for r,y,h,c in [(83,1,22,'4b4944'),(74,23,15,'b99971'),(60,38,112,'858279'),(76,151,16,'47454b'),(79,167,11,'d6ac69'),(73,178,45,'9a9587')]:
  cylinder(0,y,0,r,r*.94,h,c,8)
 for j in range(8):
  a=pi*.25*j
  x,z=cos(a),sin(a)
  box(x*57,90,z*57,18,112,18,'69696b')
  box(x*64,202,z*64,21,49,21,col)
  box(x*70,214,z*70,10,26,10,tone)
 cylinder(0,224,0,90,39,64,col,8)
 cylinder(0,286,0,41,36,13,gold,8)
 cylinder(0,298,0,34,5,66,col,8)
 gem(0,367,0,16,tone)
 tube((0,361,0),(0,427,0),3,3,gold)
 for s in [-1,1]:tri((0,426,0),(92,403,19*s),(0,380,0),tint(col,1.38),False)
 for s in [-1,1]:box(s*24,83,55,19,63,11,col)
for i,col in enumerate(['f8d66c','cf76ff','7cfff4']):
 mesh('loot'+str(i))
 disc(0,0,0,56,38,'334028')
 box(0,26,0,68,44,48,wood)
 box(0,52,0,70,14,52,col)
 for x in [-23,23]:box(x,36,0,8,58,56,'fff1ad')
 gem(0,76,0,15,col)
# Group the static terrain into sections for view culling.
def loc(x,z):
 global triangles
 triangles=meshes.setdefault('land_%d_%d'%(x//1024,z//1024),[])
def ground(x,z):
 return bool(surface[int((12288+z)//32)*768+int((14336+x)//32)])
def mat(x,z):
 return surface[768*768+int((12288+z+64)//128)*193+int((14336+x+64)//128)]
def turf(x,z):
 f=.92+sin(x*.005+z*.002)*.052+cos(z*.007)*.055+sin(z*.015+x*.014)*.028
 k=mat(x,z)
 c=['977850','b3905b','9f814b','638cab','69a24a','538342','987459'][min(k,6)]
 if k==4 and x>120:c=mix('7eab45','a29346',min(1,(x-120)/2700))
 if z>5900:c=mix(c,'4a8274',.38)
 if z<-5900:c=mix(c,'b49f41',.29)
 if abs(z)<590 and 3100<abs(x)<8100:c=mix(c,'a88f65',.67)
 return tint(c,f)
def surface_patch(x,z,size):
 cx=x+size*.5;cz=z+size*.5
 if size>64 and any(ground(x+i,z+j)!=ground(cx,cz) for i in (16,size-16) for j in (16,size-16)):
  for k in (0,64):
   for j in (0,64):surface_patch(x+k,z+j,64)
  return
 loc(cx,cz)
 flag=ground(cx,cz)
 if not flag:return
 c=turf(cx,cz)
 a,b,d,e=(x,0,z),(x+size,0,z),(x+size,0,z+size),(x,0,z+size)
 v=(cx+U(-.24,.24)*size,-U(.2,3.1),cz+U(-.24,.24)*size)
 for i,j in ((a,b),(b,d),(d,e),(e,a)):
  tri(i,v,j,tint(c,U(.964,1.04)),False)
  if not ground(i[0]+j[0]-cx,i[2]+j[2]-cz):
   quad(i,j,(j[0],-86,j[2]),(i[0],-86,i[2]),pick(['87765b','686553','625948','524e49']),False)
   xx,zz=(i[0]+j[0])/2,(i[2]+j[2])/2
   disc(xx,-77,zz,abs(j[0]-i[0])*.67+20,abs(j[2]-i[2])*.67+20,'74cdba',6)
   if R.random()<.27:ball(xx,2,zz,U(14,36),U(12,28),U(14,38),'838076',5,2)
 if abs(cz)<360 and 3250<abs(cx)<7950 or (abs(abs(cx)-abs(cz))<200 and abs(cx)<4700):
  for i in range(3):
   xx,zz=cx+U(-52,52),cz+U(-51,51)
   disc(xx,.4+i*.33,zz,U(25,49),U(12,26),pick(['af9466','b8a171','c1aa80','a98a5b']),6)
 elif R.random()<.46:
  for i in range(4):
   xx,zz=cx+U(-28,28),cz+U(-28,28)
   tri((xx,-1,zz),(xx+U(-20,20),U(8,32),zz-8),(xx+8,-1,zz),pick(['9dc854','78a545','efdf94','5a813c','658936']),False)
for x in range(-14336,10240,512):
 for z in range(-12288,12288,512):
  loc(x,z)
  for i in (0,256):
   for j in (0,256):
    xx,zz=x+i,z+j
    c=tint('1b6482',.89+.13*sin(.005*xx+.004*zz)+U(0,.09))
    quad((xx,-81,zz),(xx+256,-81,zz),(xx+256,-81,zz+256),(xx,-81,zz+256),c,False)
    if U(0,1)<.6:disc(xx+90,-80,zz+104,U(25,93),U(2,7),'3b91a0',5)
for x in range(-13184,9856,128):
 for z in range(-10624,10624,128):surface_patch(x,z,128)
for x,z,s,typ in layout['trees']:
 loc(x,z)
 if typ in ['LTlt','ATtr','VTlt','LTrc','LTw2']:
  c=pick(['387836','4c8c34','407738','376337','599543','40643a'])
  if z<-5350:c=pick(['7a9839','a2a137','c07622','927c27','64833a'])
  if z>5500:c=pick(['427844','316f50','317361','3b7044','527255'])
  disc(x+18,.6,z+12,118*s,79*s,'355030',7)
  cylinder(x,0,z,22*s,14*s,125*s,wood,5)
  if R.random()<.41:
   for y,r,f in [(60,118,.71),(114,98,.95),(185,70,1.14)]:
    cylinder(x,y*s,z,r*s,0,145*s,tint(c,f),7,.91,angle=U(0,1))
  else:
   for i in [-1,1,0]:
    ball(x+i*48*s,(129 if i else 202)*s,z+U(-26,22),86*s,94*s,89*s,tint(c,1 if i else 1.21),6,3)
 elif typ in ['ZPsh','LOsm','LOpg','LPwh']:
  if ground(x,z):ball(x,7,z,31*s,22*s,24*s,'9c9582',5,2)
# Hunt circles. All sites correspond to walkable positions.
for k,x,z in layout['camps']:
 loc(x,z)
 r=198 if k>1 else 139
 disc(x,.8,z,r+12,r+8,'4f5431')
 disc(x,1,z,r,r,'827440' if k<2 else '665662')
 band(x,2,z,r-12,4,['d8ac61','aad769','fed245','d989ff'][k],24)
 for i in range(10):
  xx,zz=x+r*cos(i*pi/5),z+r*sin(i*pi/5)
  ball(xx,6,zz,U(12,26),U(11,35),26,'87816c',5,2)
 for sx in [-1,1]:
  xx=x+sx*r*.75;zz=z-r*.62
  cylinder(xx,0,zz,14,10,70,wood,6);gem(xx,87,zz,16,'ffa72c')
# Fountain platform at the two hero start regions
for x,z,c in [(-7360,16,'2a80ec'),(7312,16,'f14433')]:
 loc(x,z)
 for r,y,cl in [(231,1,'504d51'),(217,2,'a08a62'),(198,3,'706a60'),(167,4,'807869')]:disc(x,y,z,r,r,cl,16)
 band(x,5,z,144,7,c,20)
 for j in range(8):
  a=j*pi/4
  disc(x+187*cos(a),5,z+187*sin(a),13,13,'ffdc7d',4)
 for j in [-1,1]:
  xx=x+(-1 if x<0 else 1)*161;zz=z+j*154
  cylinder(xx,0,zz,45,24,93,iron,7)
  cylinder(xx,89,zz,34,42,19,gold,7)
  gem(xx,140,zz,27,c)
# Clusters of reeds, moss and boulders trace the water edge and vary the skyline.
for x in range(-12544,9500,128):
 for z in range(-9984,9990,128):
  if not ground(x,z):continue
  for dx,dz in [(-128,0),(128,0),(0,-128),(0,128)]:
   if ground(x+dx,z+dz):continue
   loc(x,z)
   xx,zz=x+dx*.3,z+dz*.3
   if R.random()<.47:
    for j in range(3):
     b=U(14,58)
     ball(xx+U(-39,39),-6,zz+U(-42,42),b,b*U(.54,1.3),b*.81,pick(['636962','686858','737a60','979071']),5,2)
   else:
    for j in range(5):
     r=xx+U(-37,37);t=zz+U(-33,33)
     tri((r,0,t),(r+U(-26,26),U(19,63),t+U(-17,17)),(r+17,0,t+4),pick(['83ad49','5a8626','9fb448']),False)
   break
# Trees that tools/sight.py planted to close forest gaps. Drawn last with
# their own random stream so the rest of the map keeps its look.
R=random.Random(5120);U=R.uniform;pick=R.choice
for x,z,s,typ in layout.get('fill',[]):
 loc(x,z)
 c=pick(['387836','4c8c34','407738','376337','599543','40643a'])
 if z<-5350:c=pick(['7a9839','a2a137','c07622','927c27','64833a'])
 if z>5500:c=pick(['427844','316f50','317361','3b7044','527255'])
 x+=U(-14,14);z+=U(-14,14)
 disc(x+18,.6,z+12,118*s,79*s,'355030',7)
 cylinder(x,0,z,22*s,14*s,125*s,wood,5)
 if R.random()<.41:
  for y,r,f in [(60,118,.71),(114,98,.95),(185,70,1.14)]:
   cylinder(x,y*s,z,r*s,0,145*s,tint(c,f),7,.91,angle=U(0,1))
 else:
  for i in [-1,1,0]:
   ball(x+i*48*s,(129 if i else 202)*s,z+U(-26,22),86*s,94*s,89*s,tint(c,1 if i else 1.21),6,3)
mesh('spark')
gem(0,0,0,12,'ffdd5f')
gem(0,2,0,9,'fffed7')
out=root/'art/arena.bin' 
with out.open("wb") as f:
 f.write(struct.pack("<I",len(meshes)))
 for name,tris in meshes.items():
  f.write(struct.pack("<24sI",name.encode(),len(tris)))
  for a,b,c,d in tris:f.write(struct.pack("<9f3Bx",*a,*b,*c,*d))
print(len(meshes),sum(map(len,meshes.values())),out.stat().st_size)
