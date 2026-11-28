import sys,math
from PIL import Image,ImageFilter
V=(0xE8,0x50,0x2A);B=(0xA3,0x05,0x09)
def d(a,b):return math.dist(a,b)
tag=sys.argv[1];rows=[]
for ppm in (32,64):
    im=Image.open(f'ring_{tag}_{ppm}.png').convert('RGB')
    for name,img in (('raw',im),('blur',im.filter(ImageFilter.GaussianBlur(0.8)))):
        s=ppm/48;R=3*ppm;px=img.load();acc=[0,0,0];n=0
        for y in range(600):
            for x in range(600):
                r=math.hypot(x-300,y-300)
                if abs(r-R)<=1.2*s:
                    c=px[x,y]
                    for i in range(3):acc[i]+=c[i]
                    n+=1
        m=tuple(a/n for a in acc)
        rows.append(f'| {tag} | {ppm} | {name} | {n} | ({m[0]:.0f},{m[1]:.0f},{m[2]:.0f}) | {d(m,V):.0f} | {d(m,B):.0f} |')
print('\n'.join(rows))
