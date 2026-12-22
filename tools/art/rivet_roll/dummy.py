"""n44 roll: a jointed dummy of Rivet, seen by the game's two cameras: the animatic and the pose guide.
Ground axes: x right, y toward the camera, z up (metres-ish; 1 = his standing height)."""
import numpy as np
from math import sin, cos, radians, pi, sqrt
from PIL import Image

def rx(a): c,s=cos(a),sin(a); return np.array([[1,0,0],[0,c,-s],[0,s,c]])
def ry(a): c,s=cos(a),sin(a); return np.array([[c,0,s],[0,1,0],[-s,0,c]])
def rz(a): c,s=cos(a),sin(a); return np.array([[c,-s,0],[s,c,0],[0,0,1]])
V=lambda *a: np.array(a,float)

BUILD={
 'p70':dict(T=.27,W=.17,w=.09,head=.235,neck=.20,tr=.145,arm=(.15,.15),ar=.062,fist=.085,leg=(.145,.145),lr=.07,boot=.09,collar=.17),
 'p55':dict(T=.28,W=.17,w=.09,head=.165,neck=.15,tr=.135,arm=(.18,.18),ar=.055,fist=.078,leg=(.18,.18),lr=.066,boot=.085,collar=.135),
}
COL=dict(helmet=(150,105,80),visor=(255,215,40),torso=(120,86,66),collar=(240,120,20),rarm=(205,150,110),rfist=(235,190,150),
 larm=(60,56,66),lfist=(235,235,235),rleg=(165,95,60),lleg=(95,70,58),rboot=(200,110,60),lboot=(110,80,66),cap=(70,50,40),ear=(185,140,110))

MASS=dict(helmet=30,torso=2.2,rarm=.15,larm=.15,rfist=3,rleg=.3,lleg=.3,rboot=1,lboot=1)
ART={'p70':44,'p55':36}
PX={'p70':350,'p55':370}
def ik(a,b,l1,l2,hint):
    d=b-a; n=np.linalg.norm(d)
    if n>l1+l2-1e-4: b=a+d*((l1+l2-1e-4)/n); d=b-a; n=np.linalg.norm(d)
    n=max(n,abs(l1-l2)+1e-3,1e-3); e=d/n
    k=(l1*l1-l2*l2+n*n)/(2*n); h=sqrt(max(l1*l1-k*k,0))
    p=hint-e*np.dot(hint,e); m=np.linalg.norm(p); p=p/m if m>1e-6 else V(0,0,1)
    return a+e*k+p*h, b

def body(p,build,neck=False):
    """p: pose dict in the frame of travel (+x forward, +y his RIGHT hand side, z up). Returns spheres [(c,r,name)]."""
    B=BUILD[build]
    R=rz(radians(p.get('yaw',0)))@ry(radians(p['pitch']))@rx(radians(p.get('lean',0)))
    # body axes: f = +x, r = +y (his right), u = +z
    root=V(p.get('x',0),0,p.get('z',.4))
    b=lambda v: root+R@V(*v)
    S=[]
    bend=radians(p.get('spine',0)); Rs=R@ry(bend*.5); chest=root+Rs@V(0,0,B['T']); R2=R@ry(bend)
    def tube(a,c,ra,rc,name):
        n=max(int(np.linalg.norm(c-a)/(min(ra,rc)*.25)),2)
        for t in np.linspace(0,1,n): S.append((a+(c-a)*t,ra+(rc-ra)*t,name))
    tube(root,chest,B['tr']*.82,B['tr'],'torso')
    hp,hr=p.get('head',(0,0)); Rh=R2@rx(radians(hr))@ry(radians(hp))
    nk=chest+R2@V(0,0,B['tr']*.35); hc=nk+Rh@V(0,0,B['neck'])
    S.append((hc,B['head'],'helmet'))
    capc=hc+Rh@V(0,0,B['head']*1.0); 
    for i in(-1,1):
        for j in(-1,1): S.append((capc+Rh@V(i*.04,j*.04,0),.035,'cap'))
    for a in np.linspace(-38,38,9): S.append((hc+Rh@(rz(radians(a))@V(B['head']*.93,0,-.015)),.034,'visor'))
    for i in(-1,1): tube(hc+Rh@V(-.02,i*B['head']*.95,-.03),hc+Rh@V(-.02,i*B['head']*1.06,-.03),.06,.055,'ear')
    for a in np.linspace(0,360,26)[:-1]: S.append((nk+Rh@V(B['collar']*cos(radians(a)),B['collar']*sin(radians(a)),.0),.036,'collar'))
    def tgt(t):
        k,*v=t
        return b(v) if k=='b' else V(root[0]+v[0],v[1],v[2])
    for side,sg in(('r',1),('l',-1)):
        sh=chest+R2@V(0,sg*B['W'],0); h=tgt(p[side+'hand']); hint=R2@V(*p.get(side+'elbow',(-.5,sg*1,-.3)))
        e,h=ik(sh,h,*B['arm'],hint)
        tube(sh,e,B['ar']*1.25,B['ar'],side+'arm'); tube(e,h,B['ar'],B['ar'],side+'arm')
        if side=='r': S.append((h,B['fist'],'rfist'))
        else:
            d=(h-e)/max(np.linalg.norm(h-e),1e-6); tube(h,h+d*.12,.055,.018,'lfist')
        hi=b((0,sg*B['w'],0)); f=tgt(p[side+'foot']); kh=R@V(*p.get(side+'knee',(1,sg*.25,.1)))
        k,f=ik(hi,f,*B['leg'],kh)
        tube(hi,k,B['lr']*1.1,B['lr'],side+'leg'); tube(k,f,B['lr'],B['lr'],side+'leg')
        sd=(f-k)/max(np.linalg.norm(f-k),1e-6); toe=R@V(1,0,0) if side+'toe' not in p else V(*p[side+'toe'])
        toe=toe-sd*np.dot(toe,sd); toe=toe/max(np.linalg.norm(toe),1e-6)
        tube(f-toe*.03,f+toe*.085,B['boot']*.8,B['boot']*.72,side+'boot')
    low=min(c[2]-r for c,r,_ in S); dz=-low+p.get('lift',0)
    m=sum(MASS.get(n,0)*c for c,r,n in S)/sum(MASS.get(n,0) for c,r,n in S)
    ox=-m[0]*p.get('com',1)+p.get('dx',0); oy=-m[1]*p.get('com',1)
    if neck: return nk+V(ox,oy,dz),Rh
    return [(c+V(ox,oy,dz),r,n) for c,r,n in S], V(m[0]+ox,m[1]+oy,m[2]+dz)

def render(S,heading,pitch,px,size,at):
    return paint(S,heading,pitch,px,size,at)[0]

def paint(S,heading,pitch,px,size,at):
    """heading: radians on the ground (0 right, pi/2 toward the camera). at: the pixel of ground point (0,0)."""
    H,W=size; col=np.zeros((H,W,3),np.float32); z=np.full((H,W),-9e9,np.float32); idm=np.zeros((H,W),np.int32)
    P=radians(pitch); names=list(COL)
    c,s=cos(heading),sin(heading)
    for q,r,n in S:
        # frame of travel: +x along heading; his right = clockwise from above; screen y down => right of (1,0) is (0,1)
        gx=q[0]*c-q[1]*s; gy=q[0]*s+q[1]*c; gz=q[2]
        sx=at[0]+gx*px; sy=at[1]+(gy*sin(P)-gz*cos(P))*px; d=(gy*cos(P)+gz*sin(P))*px; R=r*px
        x0,x1=max(int(sx-R),0),min(int(sx+R)+2,W); y0,y1=max(int(sy-R),0),min(int(sy+R)+2,H)
        if x0>=x1 or y0>=y1: continue
        yy,xx=np.mgrid[y0:y1,x0:x1]; dx=(xx-sx)/R; dy=(yy-sy)/R; rr=dx*dx+dy*dy; m=rr<1
        h=np.sqrt(np.clip(1-rr,0,1)); dep=d+h*R; zz=z[y0:y1,x0:x1]; m&=dep>zz
        zz[m]=dep[m]; sh=.62+.38*np.clip(h*.7-dx*.25-dy*.55,0,1)
        col[y0:y1,x0:x1][m]=(np.array(COL[n])[None,None]*sh[...,None])[m]; idm[y0:y1,x0:x1][m]=names.index(n)+1
    out=np.zeros((H,W,4),np.uint8); a=idm>0; out[...,:3]=col.clip(0,255); out[...,3]=a*255
    e=np.zeros_like(a)
    for ax in(0,1):
        q=np.roll(idm,1,ax)!=idm; dd=np.abs(np.roll(z,1,ax)-z)>px*.05; e|=q&(dd|(np.roll(idm,1,ax)==0)|(idm==0))
    e|=np.roll(e,1,0)|np.roll(e,1,1)
    out[e]=(18,14,20,255); return Image.fromarray(out,'RGBA'),z
