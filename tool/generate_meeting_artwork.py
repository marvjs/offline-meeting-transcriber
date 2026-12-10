"""Reproducible Meeting Notes artwork, using Python 3 standard library only."""
import argparse
import math
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
INK = (25, 35, 70)
VIOLET = (83, 60, 159)
LAVENDER = (207, 193, 255)
WHITE = (248, 245, 255)
DARK = (20, 23, 42)

class Canvas:
    def __init__(self, w, h, alpha=False):
        self.w, self.h, self.n = w, h, 4 if alpha else 3
        self.data = bytearray(w*h*self.n)

    def gradient(self, a, b):
        for y in range(self.h):
            t = y/max(1,self.h-1)
            c = bytes(round(x+(v-x)*t) for x,v in zip(a,b))
            if self.n==4: c += b'\xff'
            self.data[y*self.w*self.n:(y+1)*self.w*self.n] = c*self.w

    def rect(self, x0,y0,x1,y1,r,color):
        # Scanline rounded rectangle with subpixel coverage at left/right edges.
        if self.n == 4: color = (*color,255) if len(color)==3 else color
        for y in range(max(0, math.floor(y0)), min(self.h, math.ceil(y1))):
            cy = y+0.5
            d=max(y0+r-cy,cy-(y1-r),0)
            inset=r-math.sqrt(max(0,r*r-d*d)) if r else 0
            left=max(0,x0+inset); right=min(self.w,x1-inset)
            start=math.ceil(left); end=math.floor(right)
            row=y*self.w*self.n
            if end>start: self.data[row+start*self.n:row+end*self.n]=bytes(color)*(end-start)
            for x,coverage in [(start-1,start-left),(end,right-end)]:
                if 0<=x<self.w and coverage>0:
                    i=row+x*self.n
                    if self.n==4 and self.data[i+3]==0:
                        self.data[i:i+4]=bytes((*color[:3],round(255*coverage)))
                    else:
                        self.data[i:i+self.n]=bytes(round(v*coverage+old*(1-coverage)) for v,old in zip(color,self.data[i:i+self.n]))

    def save(self,path):
        path=Path(path);path.parent.mkdir(parents=True,exist_ok=True)
        def chunk(tag,data):
            return struct.pack('>I',len(data))+tag+data+struct.pack('>I',zlib.crc32(tag+data)&0xffffffff)
        stride=self.w*self.n
        raw=b''.join(b'\0'+self.data[i:i+stride] for i in range(0,len(self.data),stride))
        path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',self.w,self.h,8,6 if self.n==4 else 2,0,0,0))+chunk(b'IDAT',zlib.compress(raw,9))+chunk(b'IEND',b''))
        print(f'{path}: {self.w}x{self.h}')

def mark(c,cx,cy,size,outline=WHITE,inside=INK,bars=LAVENDER):
    # Seven-bar waveform, with the same silhouette as the original app icon.
    def box(x0,y0,x1,y1,r,col):
        c.rect(cx+x0*size,cy+y0*size,cx+x1*size,cy+y1*size,r*size,col)
    box(-.5,-.47,.5,.47,.235,outline)
    box(-.447,-.417,.447,.417,.184,inside)
    for i,height in enumerate([.17,.35,.56,.40,.20,.36,.16]):
        x=(i-3)*.105
        box(x-.031,-height/2,x+.031,height/2,.031,bars)

def icon(root, custom=None):
    c=Canvas(1024,1024);c.gradient(INK,VIOLET);mark(c,512,512,610)
    c.save(custom or root/'assets/launcher/app_icon.png')
    c=Canvas(1024,1024,True);mark(c,512,512,550)
    c.save(root/'assets/launcher/app_icon_adaptive.png')
    c=Canvas(512,512);c.gradient(INK,VIOLET);mark(c,256,256,305)
    c.save(root/'assets/store/play_store_icon.png')

def splash(root, output=None):
    folder=Path(output) if output else root/'assets/splash'
    for tone in ('light','dark'):
        outline=VIOLET if tone=='light' else LAVENDER
        for name,size,marksize in [('splash_logo',1024,440),('splash_icon_android12',1152,600)]:
            c=Canvas(size,size,True);mark(c,size/2,size/2,marksize,outline=outline)
            filename=f'{name}_android12_{tone}.png' if name=='splash_icon' else f'{name}_{tone}.png'
            c.save(folder/filename)

def feature(root,custom=None):
    # Language-neutral concept artwork. No embedded UI text or invented claims.
    c=Canvas(1024,500);c.gradient((22,29,61),(62,43,122))
    # Tonal decorative framing, kept away from the safe-area focal points.
    c.rect(-135,-180,376,275,210,(35,43,83))
    c.rect(823,285,1190,650,170,(76,55,145))
    c.rect(54,68,414,432,74,(42,44,88))
    c.rect(61,75,407,425,67,(31,38,75))
    mark(c,234,250,260)
    # Stylized recording and transcript cards, not a simulated app screenshot.
    c.rect(467,75,969,439,35,(22,23,48))
    c.rect(451,60,951,423,35,(49,47,93))
    c.rect(452,61,950,422,34,(32,35,66))
    c.rect(480,89,921,205,22,(55,48,106))
    c.rect(496,105,535,144,19,(110,93,190))
    c.rect(509,115,522,134,6,WHITE)
    for i,h in enumerate([17,34,53,28,71,43,21,52,68,34,18,46,60,31,19,40,26,15]):
        x=558+i*18
        c.rect(x,146-h/2,x+8,146+h/2,4,LAVENDER if i<11 else (143,129,202))
    for j in range(3):
        y=224+55*j
        c.rect(482,y,920,y+45,13,(43,46,80))
        c.rect(496,y+12,519,y+35,11,(119,102,200) if j!=1 else (95,145,157))
        c.rect(533,y+11, [820,867,790][j],y+17,3,(199,193,232))
        c.rect(533,y+26, [755,796,850][j],y+32,3,(115,119,158))
        if j==2:
            c.rect(876,y+10,902,y+36,13,(104,174,155))
    c.save(custom or root/'assets/store/feature_graphic.png')

def main():
    parser=argparse.ArgumentParser();parser.add_argument('kind',choices=['all','icon','splash','feature'],default='all',nargs='?');parser.add_argument('--root',type=Path,default=ROOT);parser.add_argument('--output');args=parser.parse_args()
    if args.output and args.kind=='all': parser.error('--output requires a single kind')
    if args.kind in ('all','icon'): icon(args.root,args.output)
    if args.kind in ('all','splash'): splash(args.root,args.output)
    if args.kind in ('all','feature'): feature(args.root,args.output)
if __name__=='__main__':main()
