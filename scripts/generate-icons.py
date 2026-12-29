"""Original Forever Reactions artwork. Python standard-library renderer; no downloaded art."""
import math, struct, zlib, pathlib
ROOT=pathlib.Path(__file__).resolve().parents[1]
N=64; S=3
D=N*S
def canvas(): return bytearray(D*D*4)
def paint(im, x, y, rgba):
    if 0<=x<D and 0<=y<D:
        i=(y*D+x)*4; im[i:i+4]=bytes(rgba)
def ellipse(im, cx,cy,rx,ry,c):
    for y in range(max(0,int((cy-ry)*S)),min(D,int((cy+ry)*S)+1)):
        for x in range(max(0,int((cx-rx)*S)),min(D,int((cx+rx)*S)+1)):
            if ((x/S-cx)/rx)**2+((y/S-cy)/ry)**2<=1: paint(im,x,y,c)
def poly(im, pts, c):
    for y in range(max(0,int(min(p[1] for p in pts)*S)),min(D,int(max(p[1] for p in pts)*S)+1)):
        for x in range(max(0,int(min(p[0] for p in pts)*S)),min(D,int(max(p[0] for p in pts)*S)+1)):
            px,py=x/S,y/S; inside=False
            for a,b in zip(pts,pts[1:]+pts[:1]):
                if (a[1]>py)!=(b[1]>py) and px<(b[0]-a[0])*(py-a[1])/(b[1]-a[1])+a[0]: inside=not inside
            if inside: paint(im,x,y,c)
def stroke(im, pts, width, c):
    for a,b in zip(pts,pts[1:]):
        steps=max(1,int(math.dist(a,b)*S))
        for i in range(steps+1):
            t=i/steps; ellipse(im,a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,width/2,width/2,c)
def down(im):
    out=bytearray(N*N*4)
    for y in range(N):
        for x in range(N):
            q=[im[((y*S+dy)*D+x*S+dx)*4:((y*S+dy)*D+x*S+dx)*4+4] for dy in range(S) for dx in range(S)]
            a=sum(v[3] for v in q)
            if a: out[(y*N+x)*4:(y*N+x)*4+4]=bytes([round(sum(v[k]*v[3] for v in q)/a) for k in range(3)]+[round(a/(S*S))])
    return out
INK=(72,43,39,255); DARK=(31,29,42,255); GOLD=(255,192,71,255); LIGHT=(255,225,131,255); WHITE=(255,248,226,255); RED=(242,78,103,255); BLUE=(76,194,250,255)
def face(im, color=GOLD):
    ellipse(im,32,33,29,29,(86,44,36,255)); ellipse(im,32,31,27,27,color); ellipse(im,26,17,17,9,LIGHT)
def eyes(im):
    ellipse(im,22,29,3.7,5.2,INK); ellipse(im,42,29,3.7,5.2,INK)
def smile(im): stroke(im,[(20,39),(24,44),(32,47),(40,44),(44,39)],4,INK)
def heart(im,c=RED):
    ellipse(im,20,23,15,15,c); ellipse(im,44,23,15,15,c); poly(im,[(6,24),(58,24),(32,57)],c)
def hand(im,c=GOLD):
    poly(im,[(20,52),(17,36),(22,28),(27,29),(28,12),(34,6),(40,12),(38,26),(52,27),(57,32),(54,48),(46,56),(24,56)],INK)
    poly(im,[(23,50),(20,36),(25,32),(31,33),(31,13),(34,10),(37,14),(34,29),(51,30),(53,33),(50,47),(45,52)],c)
    poly(im,[(6,31),(20,31),(20,56),(6,56)],BLUE)
def make(kind):
    im=canvas()
    if kind=='like': hand(im)
    elif kind=='love': heart(im); ellipse(im,16,17,6,4,(255,153,166,255))
    elif kind=='cheer':
        poly(im,[(7,57),(16,20),(43,46)],INK); poly(im,[(11,53),(18,26),(37,45)],GOLD)
        stroke(im,[(15,43),(25,47)],4,RED); stroke(im,[(34,30),(41,15),(49,13)],4,BLUE)
        stroke(im,[(27,20),(26,7)],4,RED); stroke(im,[(46,34),(58,29)],4,GOLD)
        ellipse(im,50,6,3,3,RED); ellipse(im,57,17,3,3,BLUE); ellipse(im,38,5,3,3,GOLD)
    elif kind=='clap':
        # Two overlapping hands, distinct silhouette plus motion marks.
        poly(im,[(5,40),(12,22),(23,12),(29,15),(26,25),(35,19),(40,24),(30,41),(23,55),(12,57)],(156,90,48,255))
        poly(im,[(18,40),(24,23),(36,9),(42,11),(39,23),(47,18),(53,24),(46,38),(39,55),(28,58)],GOLD)
        stroke(im,[(35,16),(31,26)],2,INK); stroke(im,[(43,24),(38,32)],2,INK)
        stroke(im,[(53,9),(58,5)],3,RED); stroke(im,[(55,16),(62,16)],3,BLUE)
    elif kind=='thanks':
        poly(im,[(8,51),(22,25),(28,9),(32,8),(32,41),(22,59)],INK)
        poly(im,[(12,51),(25,27),(29,13),(30,40),(22,54)],GOLD)
        poly(im,[(56,51),(42,25),(36,9),(32,8),(32,41),(42,59)],INK)
        poly(im,[(52,51),(39,27),(35,13),(34,40),(42,54)],GOLD)
        stroke(im,[(14,9),(9,4)],3,BLUE); stroke(im,[(50,9),(55,4)],3,BLUE)
    elif kind=='skull':
        ellipse(im,32,27,26,24,DARK); ellipse(im,32,26,23,21,WHITE)
        poly(im,[(15,35),(49,35),(46,56),(18,56)],DARK); poly(im,[(18,35),(46,35),(43,53),(21,53)],WHITE)
        ellipse(im,21,27,7,8,DARK); ellipse(im,43,27,7,8,DARK); poly(im,[(32,34),(28,42),(36,42)],DARK)
        for x in (26,32,38): stroke(im,[(x,47),(x,54)],2,DARK)
    else:
        face(im,(239,112,78,255) if kind=='angry' else GOLD)
        if kind=='laugh':
            for x in (22,42): stroke(im,[(x-5,30),(x,26),(x+5,30)],3.5,INK)
            ellipse(im,32,40,13,10,INK); ellipse(im,32,45,8,4,RED)
            ellipse(im,11,37,4,7,BLUE); ellipse(im,53,37,4,7,BLUE)
        elif kind=='wow':
            eyes(im); ellipse(im,32,44,8,10,INK)
        elif kind=='sad':
            eyes(im); stroke(im,[(22,46),(28,40),(36,40),(42,46)],4,INK); ellipse(im,45,42,4,8,BLUE)
        elif kind=='angry':
            eyes(im); stroke(im,[(16,23),(27,28)],4,INK); stroke(im,[(48,23),(37,28)],4,INK); stroke(im,[(23,45),(32,40),(41,45)],4,INK)
        elif kind=='cool':
            poly(im,[(11,23),(30,23),(29,36),(16,36)],DARK); poly(im,[(34,23),(53,23),(48,36),(35,36)],DARK); stroke(im,[(29,26),(35,26)],3,DARK); smile(im)
            stroke(im,[(17,27),(22,27)],2,WHITE); stroke(im,[(38,27),(43,27)],2,WHITE)
        elif kind=='confused':
            eyes(im); stroke(im,[(19,20),(25,18),(30,21)],3,INK); stroke(im,[(24,44),(40,39)],4,INK)
        elif kind=='shrug':
            eyes(im); stroke(im,[(26,43),(38,43)],3,INK); stroke(im,[(5,42),(12,49),(21,41)],7,LIGHT); stroke(im,[(59,42),(52,49),(43,41)],7,LIGHT)
        elif kind=='facepalm':
            eyes(im); stroke(im,[(24,43),(40,43)],3,INK); poly(im,[(8,45),(12,29),(19,14),(23,15),(22,27),(26,14),(31,16),(29,28),(34,19),(39,22),(35,36),(30,45),(21,55)],INK)
            poly(im,[(12,45),(15,30),(21,18),(20,30),(24,30),(28,18),(27,32),(32,31),(36,24),(32,37),(27,44),(21,51)],LIGHT)
        elif kind=='salute':
            eyes(im); smile(im); stroke(im,[(39,24),(55,16),(59,18)],8,INK); stroke(im,[(39,23),(55,15),(59,17)],5,LIGHT)
        else: eyes(im); smile(im)
    return down(im)
def tga(path,w,h,pixels):
    # Uncompressed 32-bit BGRA, bottom-left origin with 8-bit alpha.
    body=bytearray()
    for y in range(h-1,-1,-1):
        for x in range(w):
            r,g,b,a=pixels[(y*w+x)*4:(y*w+x)*4+4]; body.extend((b,g,r,a))
    path.write_bytes(struct.pack('<BBBHHBHHHHBB',0,0,2,0,0,0,0,0,w,h,32,8)+body)
def png(path,w,h,pixels):
    def chunk(t,d): return struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d)&0xffffffff)
    raw=b''.join(b'\0'+pixels[y*w*4:(y+1)*w*4] for y in range(h))
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(raw))+chunk(b'IEND',b''))
ids='like love laugh cheer wow sad smile angry clap thanks salute shrug confused facepalm cool skull'.split()
# Runtime atlas 128x128 (each cell 32x32), 64px original rendered then reduced with alpha.
def half(p):
    out=bytearray(32*32*4)
    for y in range(32):
        for x in range(32):
            v=[p[((y*2+dy)*64+x*2+dx)*4:((y*2+dy)*64+x*2+dx)*4+4] for dy in range(2) for dx in range(2)]
            a=sum(q[3] for q in v)
            if a: out[(y*32+x)*4:(y*32+x)*4+4]=bytes([round(sum(q[k]*q[3] for q in v)/a) for k in range(3)]+[round(a/4)])
    return out
atlas=bytearray(128*128*4)
for i,kind in enumerate(ids):
    p=half(make(kind)); ox=(i%4)*32; oy=(i//4)*32
    for y in range(32): atlas[((oy+y)*128+ox)*4:((oy+y)*128+ox+32)*4]=p[y*32*4:(y+1)*32*4]
tga(ROOT/'addon'/'Reactions.tga',128,128,atlas)
png(ROOT/'docs'/'Emoji-preview.png',128,128,atlas)
im=canvas(); ellipse(im,32,32,31,31,(36,32,53,255)); ellipse(im,32,32,28,28,(126,92,177,255)); ellipse(im,32,32,24,24,(49,39,72,255))
poly(im,[(12,18),(49,18),(49,42),(32,42),(21,52),(22,42),(12,42)],GOLD); ellipse(im,23,28,3,3,DARK); ellipse(im,39,28,3,3,DARK); stroke(im,[(23,34),(31,38),(39,34)],3,DARK)
tga(ROOT/'addon'/'Launcher.tga',64,64,down(im))
