"""Offline VGA palette, raster art and fixed-point coefficients. Python 3 + Pillow."""
from math import *
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
from random import Random
import os,struct
os.chdir(Path(__file__).parent)
rng=Random(0x2567cd)
names='Mercury Venus Earth Mars Jupiter Saturn Uranus Neptune'.split()
days=[88,224.7,365.25,687,4333,10759,30687,60190]
ecc=[.206,.007,.017,.093,.049,.057,.046,.011]
a=[25,39,53,68,88,109,127,144]
b=[round(x*.51*sqrt(1-e*e)) for x,e in zip(a,ecc)]
focus=[round(x*e) for x,e in zip(a,ecc)]
bg=Image.new('RGB',(320,200))
d=ImageDraw.Draw(bg)
for y in range(200):
 for x in range(320):
    v=exp(-((y-155+.38*x+8*sin(x/33))/27)**2)*(1+sin(x/23)*.4)*rng.random()
    glow=exp(-hypot(x-160,y-100)/14)
    bg.putpixel((x,y),(int(5+12*v+195*glow),int(10+14*v+85*glow),int(25+35*v+10*glow)))
for i in range(810):
 x,y=rng.randrange(320),rng.randrange(19,181)
 t=int(35+175*rng.random()**4)
 if i%90==0:
    d.line((x-1,y,x+1,y),fill='#3b516a')
    d.line((x,y-1,x,y+1),fill='#3b516a')
 d.point((x,y),(t,t,min(t+40,255)))
for r in range(11,0,-1):
 d.ellipse((160-r,100-r,160+r,100+r),(255,220-r*8,135-r*10))
for i in range(130):
 x,y=rng.randint(-10,10),rng.randint(-10,10)
 if hypot(x,y)<10:d.point((160+x,100+y),(255,rng.randrange(165,246),70))
d.ellipse((154,94,166,106),'#fff7be')
cyan='#65e8ee'
white='#effaff'
def label(canvas,x,y,s,c=white,size=9):
 draw=ImageDraw.Draw(canvas); draw.fontmode='1'; draw.text((x,y),s,c,font=ImageFont.truetype('consolab.ttf',size),anchor='lt')
for y in (17,182):d.line((6,y,313,y),'#25445e')
label(bg,7,4,'ORBIT',cyan,13)
label(bg,49,6,'/  SOLAR ATLAS',white)
label(bg,6,188,'1-8 AIM  G GLOBE  ENTER AUTO  ARROWS FLY  SPACE HOLD  V REV',cyan)
tiles=[]
def tile(w,h):
 im=Image.new('RGB',(w,h),'#ff00ff')
 tiles.append(im)
 return im
for i,(r,c) in enumerate(zip([3,4,5,3,9,7,5,5],['c5b6aa','ffc777','389aff','f5744e','f2bd91','f4d280','65e5de','496fff'])):
 im=tile(26,26)
 for y in range(-r,r+1):
  for x in range(-r,r+1):
   if x*x+y*y>r*r:continue
   shade=.33+.68*sqrt(max(0,1-(x*x+y*y)/r**2))-.28*(x+y)/r
   col=c
   if i==2 and sin(x*1.3+y*.8)+cos(y*1.7)>.38:col='68db99'
   if i==4:shade*=1+.19*sin(y*1.7)
   if i==5:shade*=1+.12*sin(y*2)
   im.putpixel((13+x,13+y),tuple(min(255,int(k*shade)) for k in bytes.fromhex(col)))
 if i==5:
  for j in range(100):
   t=j*pi/100
   im.putpixel((13+round(12*cos(t)),13+round(3*sin(t)-4*cos(t))),(255,227,164))
im=tile(26,26)
for x in (1,24):
 for y in (1,24):
  ImageDraw.Draw(im).line((x,5 if y==1 else 20,x,y,5 if x==1 else 20,y),cyan)
for i,n in enumerate(names):
 im=tile(110,16)
 label(im,0,4,f'0{i+1} {n.upper():8} {days[i]:g}d',cyan,10)
for s in ['1D','2D','4D','8D','HOLD']:
 label(tile(40,16),0,5,s+('/T' if s!='HOLD' else ''),'#ffc472')
for s in ['PILOT','CHASE','SCANNING','REVERSE','SURVEY OK']:
 label(tile(60,10),0,1,s,'#ffc472' if s=='REVERSE' else cyan)
ship=ImageDraw.Draw(tile(13,13))
ship.polygon([(6,0),(12,10),(6,8),(0,10)],white)
ship.polygon([(6,3),(8,7),(4,7)],'#3077be')
ship.line((6,9,6,12),'#ffc472',2)
for e in ecc:
 label(tile(60,12),0,0,f'{e:.3f}',white,12)
lab=Image.new('RGB',(320,200),'#070d20')
ld=ImageDraw.Draw(lab)
for i in range(350):
 x,y=rng.randrange(200),rng.randrange(21,180)
 ld.point((x,y),rng.choice(['#183357','#4a6386','#9eabc8']))
for r in (77,79):
 ld.ellipse((101-r,100-r,101+r,100+r),outline='#193953')
for j in range(60):
 t=tau*j/60
 ld.line([(101+round(v*cos(t)),100+round(v*sin(t))) for v in (77,82 if j%5==0 else 79)],cyan if j%5==0 else '#285677')
for y in (17,182):ld.line((6,y,313,y),'#25445e')
ld.rectangle((195,27,313,170),'#0c1932',outline='#25445e')
label(lab,8,4,'ORBIT',cyan,13)
label(lab,51,6,'/  PLANET LAB',white)
label(lab,247,6,'3D   /   LIVE',cyan)
for y,s in [(37,'TARGET / PERIOD'),(78,'ECCENTRICITY'),(121,'VIEW TILT'),(146,'MAGNIFICATION')]:
 label(lab,203,y,s,'#83a6c6')
for y in [136,161]:ld.line((203,y,301,y),'#345273',2)
label(lab,6,188,'G BACK  1-8 BODY  ARROWS TURN  +/- ZOOM  M GRID  SPACE STOP',cyan)
tex=Image.new('RGB',(128,256))
for i,c in enumerate(['b5b1a9','e8b269','3087ce','dd7449','ecc498','e3c782','76dcdf','4775dc']):
 for y in range(32):
  for x in range(128):
   t=tau*x/128
   col=c
   v=.94+rng.random()*.08
   if i==2:
    if sin(t*4+y*.28)+cos(t*7-y*.44)+sin(y*.61)>.62:col='54be8d'
    if abs(y-15.5)>13 or sin(11*t+sin(y))+cos(y*1.4+t*2)>1.84:col='e4f9ff'
   elif i in (1,4,5,6,7):
    v+=.16*sin(y*1.8+.35*cos(t*3))+.09*sin(y*.55)
    if i==4 and ((x-39)/7)**2+((y-19)/2.4)**2<1:col='c85531'
   else:v+=.16*cos(t*5+sin(y))+.08*sin(t*8+y)
   tex.putpixel((x,i*32+y),tuple(min(255,int(k*v)) for k in bytes.fromhex(col)))
atlas=Image.new('RGB',(320,1300),'#ff00ff')
atlas.paste(lab,(0,810))
atlas.paste(tex,(0,1010))
atlas.paste(bg)
y=200
for im in tiles:atlas.paste(im,(0,y));y+=im.height
q=atlas.quantize(255,dither=Image.Dither.NONE)
pal=q.getpalette()
key=q.getpixel((319,599))
def index(c):
 return min(range(len(pal)//3),key=lambda i:sum((x-y)**2 for x,y in zip(c,pal[3*i:3*i+3])))
raw=bytes(v//4 for v in pal).ljust(768,b'\0')
y=200
for im in tiles:
 raw+=q.crop((0,y,im.width,y+im.height)).tobytes();y+=im.height
Path('ART.BIN').write_bytes(raw)
Path('SKY.BIN').write_bytes(q.crop((0,0,320,200)).tobytes())
Path('LAB.BIN').write_bytes(q.crop((0,810,320,1010)).tobytes())
maps=q.crop((0,1010,128,1266)).tobytes()
# Quadrant lookup, latitude and z coordinates, illumination ramps
maps+=bytes(round(atan2(x,z)*256/tau) for z in range(67) for x in range(65))
maps+=bytes(min(31,round(15.5+31*asin(max(-1,min(1,y/64)))/pi)) for y in range(-66,67))
maps+=bytes(round(sqrt(4096-i)) for i in range(4097))
for k in range(16):
 maps+=bytes(index(tuple(int(v*(.18+.82*k/15)) for v in pal[i:i+3])) for i in range(0,len(pal),3)).ljust(256,b'\0')
for r in (42,55,68):
 maps+=bytes(round(i*64/r)&255 for i in range(-r,r+1)).ljust(137,b'\0')
Path('MAP.BIN').write_bytes(maps)
with open('DATA.INC','w') as f:
 print('artsize equ',len(raw),'\ncyan equ',index((101,232,238)),'\ngold equ',index((255,196,114)),file=f)
 print('keycol equ',key,'\ntrack equ',index((41,61,86)),'\nbright equ',index((65,141,156)),file=f)
 for name,vals in [('axisX',a),('axisY',b),('shiftX',focus),('factor',[round(e*1024/tau) for e in ecc]),('phase0',[int(x*65536/360) for x in [220,96,155,305,205,25,128,337]])]:
  print(name,'dw',','.join(map(str,vals)),file=f)
 rates=[round(2**32/p) for p in days]
 for name,vals in [('lowInc',[x%65536 for x in rates]),('highInc',[x>>16 for x in rates])]:
  print(name,'dw',','.join(map(str,vals)),file=f)
 for j in range(0,1024,16):
  print('sines dw' if not j else ' dw',','.join(str(round(16384*sin(tau*i/1024))) for i in range(j,j+16)),file=f)
