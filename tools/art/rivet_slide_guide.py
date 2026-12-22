"""Rivet as a posed 3D mannequin: the slide's animatic and the pose guides for its drawings.
py mannequin.py guide <55|70> <variant> <out.png> [front|back]   4 facings x 4 poses
py mannequin.py film <variant> <out.mp4>                         eight directions, both pitches, true speed
Body axes: f = travel, r = his right, u = up. Metres on the drawn figure (1.65 street, 1.95 boss)."""
import sys, math, subprocess
import numpy as np
from PIL import Image, ImageDraw

BUILD = {70: dict(head=.41, neck=.02, torso=.44, tr=.25, leg=(.27,.27), lr=.115, arm=(.26,.28), ar=.095, boot=.15, cam=42),
         55: dict(head=.33, neck=.05, torso=.62, tr=.25, leg=(.42,.42), lr=.115, arm=(.33,.36), ar=.095, boot=.16, cam=36)}
# hip, torso dir, helmet nod (added to the torso dir), left boot, right boot, right hand (claw), left hand (drill);
# knee and elbow hints. f and u of legs in leg lengths, arms in arm lengths from the hip / shoulder line.
POSES = {
 "hip": [  # A: feet first on the claw-side hip, one long diagonal from helmet to boot
  dict(hip=(-.08,.02,.60), tor=(-.45,.22,.86), nod=(.6,-.1,.3), lb=(.85,-.24,.12), rb=(-.12,.16,.0), rh=(-.85,.50,.30), lh=(.60,-.50,.95), kl=(0,0,1), kr=(1,.5,.3), el=(-.3,-1,0)),
  dict(hip=(.0,.04,.20), tor=(-.88,.36,.40), nod=(.95,-.15,.55), lb=(1.0,-.34,.10), rb=(.10,-.06,.06), rh=(-1.35,.72,.04), lh=(.10,-.85,1.15), kl=(0,0,1), kr=(.75,1,.12), el=(-.3,-1,.3)),
  dict(hip=(-.05,.02,.38), tor=(-.25,.18,.95), nod=(.4,0,.2), lb=(.75,-.24,.0), rb=(-.28,.18,.06), rh=(-.70,.58,.04), lh=(.65,-.50,.60), kl=(.2,0,1), kr=(1,.5,-.3), el=(-.3,-1,0)),
  dict(hip=(.05,0,.66), tor=(.42,0,.88), nod=(.05,0,.3), lb=(.42,-.14,.0), rb=(-.72,.14,.12), rh=(.50,.42,.55), lh=(-.55,-.42,.55), kl=(1,0,.4), kr=(.8,0,-.4), el=(-1,-.4,0)),
 ],
 "skid": [  # B: side-on on both boots, three points down
  dict(hip=(-.10,0,.62), tor=(-.10,.35,.9), nod=(.4,-.2,.2), lb=(.62,-.20,.0), rb=(-.35,.20,.0), rh=(-.45,.55,.35), lh=(.35,-.55,.95), kl=(.3,-.3,1), kr=(0,.6,1), el=(-.3,-1,0)),
  dict(hip=(-.15,.05,.40), tor=(-.05,.55,.8), nod=(.4,-.3,.3), lb=(.85,-.10,.0), rb=(-.35,.20,.0), rh=(-.35,.85,.04), lh=(-.10,-.80,1.05), kl=(.2,-.2,1), kr=(-.1,.8,.8), el=(-.3,-1,.3)),
  dict(hip=(-.05,0,.50), tor=(.10,.25,.93), nod=(.2,-.1,.2), lb=(.60,-.15,.0), rb=(-.40,.20,.0), rh=(-.20,.60,.12), lh=(.1,-.65,.8), kl=(.3,0,1), kr=(.3,.6,.8), el=(-.3,-1,0)),
  dict(hip=(.05,0,.66), tor=(.42,0,.88), nod=(.05,0,.3), lb=(.42,-.12,.0), rb=(-.72,.12,.12), rh=(.45,.42,.55), lh=(-.55,-.42,.55), kl=(1,0,.4), kr=(.8,0,-.4), el=(-1,-.4,0)),
 ]}
RUN = dict(hip=(0,0,.92), tor=(.18,0,.97), nod=(.0,0,.3), lb=(-.55,-.12,.35), rb=(.55,.12,.05), rh=(-.45,.42,.55), lh=(.45,-.42,.6), kl=(1,0,.2), kr=(1,0,.4), el=(-1,-.4,0))
RUN2 = dict(RUN, lb=(.55,-.12,.05), rb=(-.55,.12,.35), rh=(.45,.42,.6), lh=(-.45,-.42,.55))
KEYS = [(-6,RUN),(0,RUN),(3,0),(7,1),(15,1.0),(19,2),(24,3),(29,RUN2),(34,RUN2)]
C = dict(metal=(150,98,70), helm=(168,112,80), ring=(238,110,30), visor=(255,205,40), claw=(70,120,230), drill=(60,60,66), tip=(240,225,205), rl=(120,170,235), ll=(150,98,70), sole=(60,45,40))

def v(*a): return np.array(a, float)
def unit(a): return a / (np.linalg.norm(a) + 1e-9)
def ik(a, b, l1, l2, hint):
    d = b - a; n = min(np.linalg.norm(d), (l1 + l2) * .999); d = unit(d); b = a + d * n
    c = (l1*l1 + n*n - l2*l2) / (2*l1*n + 1e-9); c = max(-1, min(1, c))
    h = unit(hint - d * np.dot(hint, d))
    return a + d * l1 * c + h * l1 * math.sqrt(1 - c*c), b

def balls(p, B):
    """[(centre fru, radius, colour)]"""
    L = sum(B["leg"]); A = sum(B["arm"]); out = []
    def tube(a, b, r0, r1, col, n=9):
        for i in range(n): t = i/(n-1); out.append((a+(b-a)*t, r0+(r1-r0)*t, col))
    hip = v(p["hip"][0]*L, p["hip"][1]*L, max(p["hip"][2]*L, .17))
    tor = unit(v(*p["tor"])); right = unit(v(0,1,0) - tor*tor[1])
    chest = hip + tor*B["torso"]
    tube(hip, chest, B["tr"]*.82, B["tr"], C["metal"])
    up = unit(tor + v(*p["nod"])); fwd = unit(np.cross(right, up)*1.0); fwd = fwd if fwd[0] > 0 else -fwd
    ring = chest + tor*.06
    for k in range(20):
        a = k*TAU/20; q = ring + (right*math.cos(a) + unit(np.cross(tor,right))*math.sin(a))*B["tr"]*1.05
        out.append((q, .06, C["ring"] if k % 2 else (40,34,34)))
    head = chest + tor*.04 + up*(B["head"]*.86 + B["neck"])
    out.append((head, B["head"], C["helm"]))
    out.append((head + up*B["head"]*1.02, .085, (120,80,60)))
    for s in (-.42,-.25,-.08,.08,.25,.42):
        out.append((head + unit(fwd - up*.05 + right*s)*B["head"]*.95, .062, C["visor"]))
    for s in (-1,1): out.append((head + right*s*B["head"]*.93, .10, (130,90,66)))
    for side, bk, kk, col in ((-1,"lb","kl",C["ll"]), (1,"rb","kr",C["rl"])):
        h = hip + right*side*B["tr"]*.5
        foot = v(p[bk][0]*L, p[bk][1], p[bk][2]*L + B["boot"]*.7)
        knee, foot = ik(h, foot, *B["leg"], unit(v(*p[kk])))
        tube(h, knee, B["lr"], B["lr"], col); tube(knee, foot, B["lr"], B["lr"]*1.1, col)
        shin = unit(foot - knee)
        toe = unit(v(1,0,0) - shin*shin[0]) if abs(shin[0]) < .97 else v(0,0,1)
        if toe[2] < -.6: toe = v(1,0,0)
        tube(foot, foot + toe*B["boot"]*1.1, B["boot"]*.85, B["boot"]*.75, col, 4)
    for side, hk, col, tip in ((1,"rh",C["claw"],C["claw"]), (-1,"lh",C["drill"],C["tip"])):
        s = chest + right*side*(B["tr"]+.05) - tor*.06
        q = v(p[hk][0]*A, p[hk][1]*1.0 , p[hk][2]*A*1.1)
        e, q = ik(s, q, *B["arm"], unit(v(*p["el"])*v(1,-side,1)))
        tube(s, e, B["ar"]*1.1, B["ar"], col); tube(e, q, B["ar"], B["ar"]*(1.0 if side > 0 else .8), col)
        d = unit(q-e)
        if side > 0: out.append((q, .13, tip))
        else: tube(q, q + d*.2, .07, .015, tip, 6)
    return out
TAU = 2*math.pi

def project(bs, ang, cam):
    """ang: screen heading (0 right, +90 deg toward the camera)."""
    f = v(math.cos(ang), math.sin(ang)); r = v(-math.sin(ang), math.cos(ang))
    s, c = math.sin(math.radians(cam)), math.cos(math.radians(cam))
    res = []
    for p, rad, col in bs:
        g = f*p[0] + r*p[1]
        res.append((g[0], g[1]*s - p[2]*c, g[1]*c + p[2]*s, rad, col))
    return res

def draw(img, pr, ox, oy, k):
    H, W, _ = img.shape; z = np.full((H,W), -1e9)
    for grow, ink in ((.035, True), (0, False)):
        zz = np.full((H,W), -1e9) if ink else z
        for x, y, d, rad, col in pr:
            R = (rad+grow)*k; cx, cy = ox+x*k, oy+y*k
            x0,x1,y0,y1 = int(max(cx-R,0)),int(min(cx+R+2,W)),int(max(cy-R,0)),int(min(cy+R+2,H))
            if x0>=x1 or y0>=y1: continue
            Y,X = np.mgrid[y0:y1,x0:x1]; q = R*R-(X-cx)**2-(Y-cy)**2; m = q>0
            dep = d*k + np.sqrt(np.maximum(q,0)); sub = zz[y0:y1,x0:x1]; m &= dep>sub
            sub[m] = dep[m]
            if ink: img[y0:y1,x0:x1][m] = (18,14,12)
            else:
                n = (-(X-cx)*.45-(Y-cy)*.6+np.sqrt(np.maximum(q,0))*.65)/R
                sh = np.clip(.62+.45*n,.45,1.12)[...,None]
                img[y0:y1,x0:x1][m] = np.clip(np.array(col)*sh,0,255)[m]

SIDE = {0:1, 45:1, 90:1, 135:-.3, 180:.3, 225:1, 270:1, 315:-.3}  # how far he lies to his claw side
def faced(p, deg):
    """The long diagonal must stay readable: he lies over more or less by the way he goes on screen."""
    k = SIDE[deg % 360]; q = dict(p)
    if p["tor"][0] < -.4:
        q["tor"] = (p["tor"][0], p["tor"][1]*k, p["tor"][2]); q["lb"] = (p["lb"][0], p["lb"][1]*max(k,.3)*(1.8 if deg == 270 else 1), p["lb"][2])
        if deg == 270: q["lh"] = (p["lh"][0]-.5, p["lh"][1]-.25, p["lh"][2]*.7)
    return q
def mix(a, b, t): return {k: tuple(np.array(a[k])*(1-t)+np.array(b[k])*t) for k in a}
def pose_at(var, tick):
    P = POSES[var]; get = lambda q: P[int(q)] if not isinstance(q, dict) else q
    for (t0,a),(t1,b) in zip(KEYS, KEYS[1:]):
        if t0 <= tick <= t1:
            t = (tick-t0)/(t1-t0); t = t*t*(3-2*t); return mix(get(a), get(b), t)
    return get(KEYS[-1][1])
def travel(tick, c, run=6.75):
    if tick < 0: return tick*run/60
    if tick <= 22: u = tick/22; return 3.2*((1+c)*u - c*u*u)
    return 3.2 + (tick-22)*(3.4 if tick < 32 else 5)/60

FAC = {"front": [0,45,90,135], "back": [180,225,270,315]}
def guide(pitch, var, out, half="front"):
    B = BUILD[pitch]; W, H, k = 384, 256 if pitch == 70 else 256, 118 if pitch == 70 else 104
    img = np.zeros((H*4, W*4, 3), float); img[:] = (0,177,64)
    for row in range(4):
        for col, a in enumerate(FAC[half]):
            cell = img[row*H:(row+1)*H, col*W:(col+1)*W]
            pr = project(balls(faced(POSES[var][row], a), B), math.radians(a), B["cam"])
            xs = [q[0]-q[3] for q in pr]+[q[0]+q[3] for q in pr]; ys=[q[1]-q[3] for q in pr]+[q[1]+q[3] for q in pr]
            draw(cell, pr, W/2-(min(xs)+max(xs))/2*k, H/2-(min(ys)+max(ys))/2*k, k)
    Image.fromarray(img.astype(np.uint8)).save(out)

def film(var, out, c=.6):
    W, H = 1280, 720; k = 62; n = 0
    ff = subprocess.Popen(["ffmpeg","-y","-loglevel","error","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r","60","-i","-","-pix_fmt","yuv420p","-crf","20",out], stdin=subprocess.PIPE)
    frames = []
    for tick in range(-6, 40):
        im = Image.new("RGB",(W,H),(74,72,80)); d = ImageDraw.Draw(im)
        spots = []
        for j, pitch in enumerate((70,55)):
            gk = math.sin(math.radians(pitch))
            for i in range(8):
                cx, cy = 160+(i%4)*320, 95+(i//4)*180+j*360
                a = math.radians(i*45); s = travel(tick, c) - 1.7
                x, y = cx+math.cos(a)*s*k, cy+30+math.sin(a)*s*k*gk
                for g in (-1.6,0,1.6): d.line((cx+math.cos(a)*g*k-20*math.sin(a), cy+30+math.sin(a)*g*k*gk+20*math.cos(a)*gk, cx+math.cos(a)*g*k+20*math.sin(a), cy+30+math.sin(a)*g*k*gk-20*math.cos(a)*gk), fill=(110,108,115))
                d.ellipse((x-22,y-9,x+22,y+9), fill=(52,50,58)); spots.append((x,y,a,pitch))
        img = np.array(im).astype(float)
        for x,y,a,pitch in spots: draw(img, project(balls(faced(pose_at(var,tick),round(math.degrees(a))),BUILD[pitch]),a,BUILD[pitch]["cam"]), x, y, k)
        frames.append(img.astype(np.uint8).tobytes())
    for rep in range(4):
        for f in frames: ff.stdin.write(f)
    for f in frames:
        for _ in range(4): ff.stdin.write(f)
    ff.stdin.close(); ff.wait()
if __name__ == "__main__":
    if sys.argv[1] == "guide": guide(int(sys.argv[2]), sys.argv[3], sys.argv[4], *(sys.argv[5:6]))
    else: film(sys.argv[2], sys.argv[3])
