import math,sys
from PIL import Image
V=(0xE8,0x50,0x2A)
def lum(c):return .299*c[0]+.587*c[1]+.114*c[2]
def bil(px,x,y):
    x0=int(x);y0=int(y);fx=x-x0;fy=y-y0;o=[]
    for i in range(3):
        o.append(px[x0,y0][i]*(1-fx)*(1-fy)+px[x0+1,y0][i]*fx*(1-fy)+px[x0,y0+1][i]*(1-fx)*fy+px[x0+1,y0+1][i]*fx*fy)
    return tuple(o)
for t in('before','after'):
    im=Image.open(f'width_32_{t}.png').convert('RGB');px=im.load()
    blood=px[975,675]
    print(t,'blood px',blood)
    for ang in (0,25,50,75):
        a=math.radians(ang)
        s=[(r/4,bil(px,960+r/4*math.cos(a),540+r/4*math.sin(a))) for r in range(380,500)]
        core=[(r,c) for r,c in s if c[0]-c[1]>=60 and c[0]>=150]
        if not core: print(ang,'no core');continue
        r0=min(r for r,c in core);r1=max(r for r,c in core)
        cc=[c for r,c in core]
        m=tuple(sum(c[i] for c in cc)/len(cc) for i in range(3))
        asph_in=lum(bil(px,960+(r0-9)*math.cos(a),540+(r0-9)*math.sin(a)))
        asph_out=lum(bil(px,960+(r1+9)*math.cos(a),540+(r1+9)*math.sin(a)))
        # rim: dark run just outside core each side, lum < min(asphalt,..)
        def rim(direction,asph):
            n=0;mn=999;r=(r0 if direction<0 else r1)
            for k in range(1,17):
                rr=r+direction*k*0.25
                c=bil(px,960+rr*math.cos(a),540+rr*math.sin(a))
                if lum(c)<asph-8 and c[0]-c[1]<60: n+=1
                mn=min(mn,lum(c))
            return n*0.25,mn
        (rin,mi),(rout,mo)=rim(-1,asph_in),rim(1,asph_out)
        dv=math.dist(m,V);db=math.dist(m,blood)
        print(f'{ang:3d} core {r1-r0+.25:.2f}px r={r0:.1f}-{r1:.1f} rim_in {rin:.2f}(min {mi:.0f}) rim_out {rout:.2f}(min {mo:.0f}) mean({m[0]:.0f},{m[1]:.0f},{m[2]:.0f}) dV {dv:.0f} dBlood {db:.0f} asph {asph_in:.0f}/{asph_out:.0f}')
