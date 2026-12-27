"""Original pixel character atlas. Optional rebuild from the project root with Pillow."""
from PIL import Image,ImageDraw
import math,random
I=Image.new("RGBA",(8*48,8*72)); D=ImageDraw.Draw(I)
line='#101327'; night='#1e223b'; jean='#27344a'; shade='#324862'; rim='#7391af'; cool='#93ebed'
white='#fff5cd'; skin='#ffbf83'; gold='#e78935'; red='#b64d27'; brown='#612f2d'
def P(c,*points):
 D.polygon([(ox+x,oy+y) for x,y in zip(*[iter(points)]*2)],c)
def B(c,x,y,w,h):
 D.rectangle((ox+x,oy+y,ox+x+w-1,oy+y+h-1),c)
def L(c,w,*points):
 D.line([(ox+x,oy+y) for x,y in zip(*[iter(points)]*2)],c,w)
def O(c,x,y,r,h):
 D.ellipse((ox+x-r,oy+y-h,ox+x+r,oy+y+h),c)
def seg(c,r,*pts):
 L(c,2*r,*pts)
 for x,y in zip(*[iter(pts)]*2):O(c,x,y,r,r)
for row in range(8):
 for frame in range(8):
  ox,oy=frame*48+23,row*72+70
  a=frame*math.pi/4; v=math.sin(a); lift=round(abs(v)*2)
  if row<5:
   side=row in (1,3); back=row in (2,3); girl=row==4
   for i in (-1,1):
    dx=round(v*(9 if side else 2))*i; x=(0 if side else 5)*i+dx; y=-4-round(max(0,-v*i)*(6 if side else 4))
    k=round(dx*.42)+(0 if side else 4*i); col=jean if i==1 else night
    seg(line,4,i*3,-28-lift,k,-16-lift,x,y)
    seg(col,3,i*3,-28-lift,k,-16-lift,x,y)
    L(shade,2,i*3+2,-27-lift,k+2,-18-lift);B(shade,k-2,-17-lift,6,2)
    B(line,x-4,y-4,10,8);B('#874938',x-3,y-2,7,4);B('#532e2b',x-3,y-1,7,2)
    B(gold,x-3,y-3,3,1);B('#b77950',x-2,y+2,8,1);B(white,x+3,y,2,1)
   oy-=lift
   if girl:
    P(line,-6,-53,-12,-54,-15,-49,-15,-38,-20,-31,-12,-33,-13,-27,-5,-37)
    P('#8b3428',-7,-51,-12,-51,-14,-44,-13,-36,-17,-33,-11,-35,-11,-32,-7,-41)
    L(gold,1,-8,-50,-12,-48,-13,-42)
   # coat and scarf
   P(line,-5,-45,6,-45,9,-40,7,-33,9,-25,6,-23,-10,-24,-8,-35,-9,-40)
   P('#215264' if not girl else '#59382f',-6,-42,7,-42,6,-33,7,-26,-8,-26)
   P('#327084' if not girl else '#d46b31',0,-41,6,-40,5,-32,0,-31)
   B(night,-7,-30,14,3);B(gold,2,-29,3,1)
   if not back:B('#b9986d',3 if side else 1,-40,1,10)
   L('#5b3027',3,-5,-41,6,-28);L('#c78148',1,-5,-41,6,-28)
   if back:
    B(line,-5,-39,11,11);B('#945339',-4,-38,9,9);B('#d89248',-4,-37,9,3);B('#ffda74',0,-35,2,2)
   for i in (-1,1):
    if side and i>0:continue
    x=i*(9 if not side else 3);d=round(v*(6 if side else 2))*-i;end=x+d
    seg(line,3,x,-39,x+d//2,-34,end,-28)
    seg('#267089' if not girl else '#833d2f',2,x,-39,x+d//2,-34,end,-28)
    L('#539ea3' if not girl else skin,1,x-2,-39,x+d//2-2,-35)
    B('#ee883e',x-2,-38,4,2);B(white,x,-38,1,2)
    B(line,end-2,-30,5,5);B('#745e58',end-2,-29,4,2)
   B(line,-8,-46,16,5);B(red,-7,-45,14,4);B(gold,-7,-45,14,2);B('#ffc960',-7,-45,4,1)
   P(red,-5,-44,-13,-45,-17,-41+(frame%3),-13,-42,-6,-41)
   # head
   O(line,0,-52,9,8)
   if not back:
    O('#b25941',2,-51,7,7);O(skin,3,-51,6,6);B(skin,0,-47,6,3)
    B('#ffe5a7',4,-50,5,3)
    for start in ([5] if side else [0,6]):
     B(brown,start-1,-51,4,1);B(line,start,-50,2,3);B(cool,start,-48,1,1);B(white,start,-50,1,1)
    B('#d37a5a',4,-46,2,1)
   hair='#582b30' if girl else night
   P(line,-9,-49,-11,-54,-8,-54,-10,-59,-5,-58,-4,-61,0,-60,5,-63,4,-60,10,-57,8,-56,11,-52,6,-54,3,-50,2,-53,-3,-48,-3,-45,-7,-46,-9,-44)
   P(hair,-8,-51,-9,-53,-6,-54,-8,-58,-5,-56,-3,-60,-1,-58,3,-60,2,-59,8,-57,6,-56,9,-53,5,-55,3,-52,1,-54,-3,-50,-5,-47,-7,-48)
   if back:O(hair,-1,-52,8,6)
   P('#b64b29' if girl else '#39425c',-7,-54,-4,-57,2,-58,-1,-56,5,-57,0,-54,-3,-55,-6,-52)
   L('#ffb452',1,-9,-58,-5,-57,-4,-59,-1,-59)
   L(rim,1,4,-60,7,-58,9,-56)
   if girl:
    B(line,-7,-56,15,3)
    for x in (-3,4):
     B('#df712c',x,-57,5,4);B('#60818f',x+1,-56,3,2);B(cool,x+1,-56,1,1)
  elif row in (5,6):
   # orange tabby
   m=round(3*v)
   seg(line,2,-5,-5,-10,-7,-13,-16,-16+m,-16)
   seg(gold,1,-5,-5,-10,-7,-13,-16,-16+m,-16)
   O(line,0,-7,9,7);O(gold,0,-7,8,6)
   for x in (-5,-2,5,7):B(white,x,-4,2,4)
   P(line,-2,-13,-3,-24,3,-20,7,-20,13,-24,12,-10,5,-7)
   P(gold,0,-13,-2,-22,3,-18,8,-19,12,-22,11,-11,5,-9)
   O(white,6,-11,5,3);B(brown,6,-13,2,1)
   B(line,2,-16,2,1 if frame==6 else 3);B(line,9,-16,2,1 if frame==6 else 3)
   L(white,3,6,-11,4,-5);B(red,0,-8,7,2);B('#fcdc55',4,-7,2,2)
   if row==6:O('#ff855f',-7,-27,2,2);O('#ff855f',-3,-27,2,2);P('#ff855f',-9,-27,-5,-22,-1,-27)
  else:
   oy+=int(v*2)
   for x in [-14,14]:
    B(line,x-4,-31,9,18);B(shade,x-3,-30,7,14);B('#ff8147',x-3,-30,7,3)
    B('#92ffff',x-3,-16,7,2);B('#27b7e8',x-1,-15,3,frame%3+3)
   O(line,0,-22,13,11);O('#536378',0,-23,12,9);O('#9fa2a6',0,-25,11,7);O(line,0,-21,10,5)
   B('#fe4629',-6,-22,13,3);B('#ffec94',-1,-23,3,5);B(white,-6,-30,8,1)
   B(line,4,-39,1,8);B('#ff8b55',3,-39,3,2)
I.save('assets/crew.png')
# Paint a tileable brushed metal plate, rivets, etched grooves, scuffs.
random.seed(97)
N=128
I=Image.new('RGB',(N,N)); D=ImageDraw.Draw(I)
def grey(t):return (t,t,t)
for y in range(N):
 base=random.randint(113,125)
 for x in range(N): I.putpixel((x,y),grey(base+random.randint(-12,12)))
for _ in range(80):
 x,y=random.randrange(N),random.randrange(N)
 D.line((x,y,x+random.randrange(10),y),grey(random.randrange(90,145)))
for off,val in [(0,33),(1,62),(2,171),(4,95),(5,132)]:
 D.rectangle((off,off,N-1-off,N-1-off),outline=grey(val))
for x in (10,117):
 for y in (11,116):
  D.ellipse((x-2,y-2,x+2,y+3),grey(166));D.ellipse((x-2,y-2,x+2,y+1),grey(51))
for y in (5,119):
 D.rectangle((46,y,82,y+3),grey(42));D.rectangle((51,y+1,76,y+2),grey(81))
for x in range(17,36,4):D.rectangle((x,11,x+1,17),grey(78))
I.save('assets/plate.png')
