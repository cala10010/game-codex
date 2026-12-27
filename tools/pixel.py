"""Regenerate the metal tile offline with Pillow from the root of this project."""
from PIL import Image,ImageDraw
import random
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
