"""Offline rasterizer for the pilot's eight-way, distance-locked step cycle.
Run from the game folder with Pillow. The Godot project uses the prebuilt sheet.
Each row has a still pose, then 16 contact, loading, passing and swing poses.
"""
from PIL import Image,ImageDraw
import math
from math import cos,sin,pi
sheet=Image.new("RGBA",(68*17,104*8));d=ImageDraw.Draw(sheet)
ink='#101326'; boot='#65382e';strap='#a46238';edge='#ffb159';hi='#ffda8d'
dark='#162334';low='#203449';blue='#2c5664';jade='#498492';rim='#86c4cf'
skin='#ffbf83';ochre='#bc5433';pants='#22263b';crease='#40435c'
def dot(p,r,c,v=None):
 x,y=p;v=r if v is None else v
 d.ellipse((x-r,y-v,x+r,y+v),fill=c)
def seg(a,b,r,c):
 d.line((a,b),fill=c,width=r*2)
 dot(a,r,c);dot(b,r,c)
def off(a,x,y):return a[0]+x,a[1]+y
def draw(x0,y0,row,fr):
 ang=row*pi/4
 f,g=sin(ang),cos(ang)
 m=0 if fr==0 else 1
 phi=(fr-1)*pi/8
 fall=m*round(-2*sin(phi)**2)
 side=int(m*1.45*sin(phi))
 def at(w,h=0,z=0):return (round(x0+g*w+f*z),round(y0-h+.25*(g*z-f*w)))
 def rect(a,w,h,c):
  x,y=a;d.rectangle((x,y,x+w-1,y+h-1),fill=c)
 def stroke(c,w,*pts):d.line(pts,c,w)
 limbs=[]
 for leg in [-1,1]:
  ph=(phi+(0 if leg==1 else pi))%(pi*2)
  travel=(1.-ph*2/pi if ph<=pi else -cos(ph-pi))*19.5*m
  up=round(9*max(0,-sin(ph))*m)
  knee=travel*.53+up*.91
  hip=at(leg*4+side,38-fall,cos(ph)*2*m)
  kne=at(leg*5,21+up*.45-fall*.5,knee)
  ankle=at(leg*(5 if m else 6),5+up,travel)
  toe=at(leg*6,3+round(up*.55),travel+5)
  shoulder=at(leg*9+side,58-fall,1.6-m*2*cos(ph))
  elbow=at(leg*11+side,46-fall+2*m*abs(cos(ph)),-2-m*7*cos(ph))
  hand=at(leg*11,35-fall+5*m*abs(cos(ph)),2-m*13*cos(ph))
  limbs.append((leg,(hip,kne,ankle,toe),(shoulder,elbow,hand)))
 for i,(_,points,_) in enumerate(sorted(limbs,key=lambda o:o[1][2][1])):
  h,k,b,t=points
  for a,e,r in [(h,k,5),(k,b,4),(b,t,4)]:seg(a,e,r,ink)
  seg(h,k,4,pants if i else '#1d2030');seg(k,b,3,low if i else dark)
  stroke(crease,2,off(h,-2,1),off(k,-3,-5),off(k,1,-2))
  stroke('#4d5365',1,off(k,-3,-3),off(k,2,-2),off(k,-2,0))
  seg(off(b,0,-4),b,3,boot);seg(b,t,3,boot)
  rect(off(b,-3,-4),7,2,strap);rect(off(b,-2,-4),3,1,hi)
  stroke('#aa6a42',2,off(b,0,-1),off(t,1,-2));rect(off(t,-2,2),5,1,'#ba8762')
  stroke(ink,1,off(b,-2,3),off(t,2,3))
 def arm(item):
  leg,_,(a,e,b)=item
  seg(a,e,5,ink);seg(e,b,4,ink);seg(a,e,4,blue)
  seg(e,b,3,low);seg(a,off(a,-2,4),2,jade)
  stroke(rim,1,off(a,-3,-2),off(a,-4,3),off(e,-4,-1))
  rect(off(a,-2,0),5,5,ochre);rect(off(a,-1,1),3,3,edge);rect(off(a,0,1),1,2,hi)
  rect(off(e,-3,-1),7,2,'#77a0a7')
  dot(b,3,ink);dot(off(b,0,-1),2,boot);rect(off(b,-3,-4),6,1,edge)
 far,near=sorted(limbs,key=lambda o:-o[0]*f)
 arm(far)
 if abs(f)<.3:arm(near)
 center=at(side,0,1)
 cx,cy=center[0],center[1]+fall
 def pos(x,y):return cx+x,cy+y
 def poly(c,*ps):d.polygon([pos(x,y) for x,y in zip(*[iter(ps)]*2)],fill=c)
 poly(ink,-10,-57,-6,-63,7,-62,10,-56,8,-44,10,-36,-10,-36,-9,-50)
 poly(blue,-9,-56,-5,-61,5,-61,9,-55,7,-43,8,-38,-8,-38)
 poly(low,-8,-53,-6,-47,1,-44,7,-46,8,-38,-8,-38)
 poly(jade,-9,-57,-4,-59,0,-56,-4,-55,-6,-49,-8,-48)
 rect(pos(-9,-40),18,3,ink);rect(pos(-7,-40),15,1,strap)
 if g>0:
  poly(dark,-4,-59,3,-59,4,-44,-1,-41)
  stroke('#ee9655',1,pos(-4,-59),pos(0,-48),pos(-1,-40))
  rect(pos(4,-51),4,2,rim);rect(pos(1,-40),4,2,hi)
 stroke(ink,4,pos(5,-59),pos(-6,-39))
 stroke(strap,2,pos(5,-59),pos(-6,-39));rect(pos(-1,-49),2,3,edge)
 if g<.1:
  P=at(side,50-fall,-6)
  rect(off(P,-7,-5),14,16,ink);rect(off(P,-6,-4),12,14,boot)
  rect(off(P,-6,-4),12,5,strap);rect(off(P,-6,-3),10,1,edge)
  rect(off(P,-1,-1),2,4,hi)
  rect(off(P,2,6),2,2,'#70faff')
 else:
  rect(pos(-10,-43),8,9,ink);rect(pos(-9,-42),6,6,strap);rect(pos(-7,-41),2,2,hi)
 if abs(f)>.3:arm(near)
 rect(pos(-5,-69),10,9,ink);rect(pos(-3,-67),7,6,ochre)
 poly(ink,-10,-65,2,-64,10,-66,7,-59,2,-56,-7,-60)
 poly('#cf6229',-9,-64,1,-63,9,-65,6,-60,3,-57,-6,-61)
 stroke(edge,2,pos(-8,-64),pos(2,-61),pos(8,-64))
 # Tousled swept hair. Separate silhouettes for each viewing direction.
 hx=cx+round(f*2);hy=cy-72
 flip=-1 if f<0 else 1
 def hp(x,y):return hx+x*flip,hy+y
 def hair(c,*pts):d.polygon([hp(x,y) for x,y in zip(*[iter(pts)]*2)],fill=c)
 dot(hp(0,0),10,ink,10)
 if g>-.2:
  dot(hp(2,2),8,ochre,7)
  dot(hp(4,2),6,skin,6)
  if abs(f)<.3:dot(hp(-3,2),4,skin,5)
  for eye in ([-3,5] if abs(f)<.3 else [6]):
   rect(hp(eye,0),3,1,boot);rect(hp(eye,1),2,3,ink);rect(hp(eye,2),1,1,hi)
  rect(hp(5,6),2,1,ochre)
 hair(ink,-7,8,-11,7,-9,5,-12,1,-9,0,-13,-4,-10,-4,-12,-8,-7,-7,-5,-11,-2,-10,3,-13,2,-10,10,-9,8,-7,13,-4,10,-4,12,1,7,-2,6,0,3,-2,-1,3,-2,1,-5,7)
 hair('#242638',-6,6,-9,3,-7,3,-10,-2,-6,-2,-10,-7,-6,-6,-5,-10,-3,-8,1,-11,1,-9,8,-8,6,-6,10,-4,8,-4,9,-2,5,-4,5,-2,1,-3,-1,0,-3,-2)
 if g<-.2:
  dot(hp(0,1),8,'#22263b',6)
  hair('#191d2c',-9,3,-6,3,-6,0,2,3,7,1,6,6,4,8,0,6,-2,9,-4,5)
 hair('#45445a',-9,-7,-5,-5,-3,-8,2,-8,-2,-5,5,-6,2,-4,-4,-3,-6,-1)
 stroke('#bc7948',1,hp(-11,-7),hp(-7,-7),hp(-5,-10),hp(-5,-8))
 stroke('#5683a5',1,hp(3,-10),hp(9,-9),hp(7,-8),hp(11,-5))
for row in range(8):
 for frame in range(17):
  draw(frame*68+34,row*104+92,row,frame)
sheet.save('assets/walk.png')
