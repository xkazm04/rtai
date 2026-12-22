"""The roll, eight poses, over the RIGHT (claw) shoulder. pitch: how far the trunk has turned over forward."""
def stand(b): 
    return dict(pitch=4,z=.36,rhand=('b',.03,.27,.02),lhand=('b',.03,-.27,.02),rfoot=('w',.0,.10,.09),lfoot=('w',.0,-.10,.09))
P=[
 # 1 push-off: deep lunge, claw arm reaching down ahead, rear boot shoving
 dict(name='reach',pitch=52,yaw=-8,lean=6,z=.33,spine=14,head=(6,-8),rhand=('w',.42,.10,.07),lhand=('b',-.12,-.30,.10),rfoot=('w',.10,.12,.09),lfoot=('w',-.32,-.10,.12),x=.0),
 # 2 a long dive onto the claw arm and shoulder, helmet tucked to his left, both boots trailing off the ground
 dict(name='shoulder',pitch=84,yaw=-6,lean=22,z=.36,spine=34,head=(30,-24),rhand=('w',.20,-.06,.05),relbow=(.6,.8,.2),lhand=('b',.16,-.20,.10),rfoot=('b',.02,.12,-.29),lfoot=('b',-.04,-.14,-.29),x=.0),
 # 3 on the shoulder blade: hips highest, knees folding in
 dict(name='over',pitch=168,yaw=-16,lean=40,z=.36,spine=40,head=(34,-26),rhand=('b',.20,.05,.10),lhand=('b',.22,-.10,.12),rfoot=('b',.10,.10,-.22),lfoot=('b',.02,-.12,-.25),x=.0),
 # 4 on the back: a ball with knees to the chest, soles to the sky
 dict(name='back',pitch=224,yaw=-12,lean=20,z=.26,spine=40,head=(34,-14),rhand=('b',.24,.13,.10),lhand=('b',.24,-.12,.10),rfoot=('b',.24,.12,-.10),lfoot=('b',.20,-.12,-.13),x=.0),
 # 5 over the opposite hip: boots swing down ahead, trunk coming up behind them
 dict(name='hip',pitch=285,yaw=-4,lean=-10,z=.16,spine=34,head=(24,-4),rhand=('b',.22,.22,.12),lhand=('b',.10,-.28,.10),rfoot=('b',.27,.12,-.12),lfoot=('b',.20,-.14,-.08),x=.0),
 # 6 boots bite: a tight squat, weight behind the boots, drill arm pushing off the road behind
 dict(name='squat',pitch=338,yaw=0,lean=-6,z=.20,spine=36,head=(8,0),rhand=('b',.26,.20,.16),lhand=('w',-.22,-.22,.10),rfoot=('w',.20,.12,.09),lfoot=('w',.06,-.12,.09),x=.0),
 # 7 up on one knee, claw boot planted ahead, trunk driving forward
 dict(name='knee',pitch=384,yaw=4,lean=0,z=.27,spine=16,head=(-10,0),rhand=('b',-.06,.27,.04),lhand=('b',.22,-.20,.12),rfoot=('w',.20,.10,.09),lfoot=('w',-.20,-.11,.08),lknee=(.7,-.2,-1),x=.0),
 # 8 driving out of it into the first stride
 dict(name='rise',pitch=374,yaw=2,lean=0,z=.36,spine=8,head=(-8,0),rhand=('b',.20,.22,.12),lhand=('b',-.12,-.28,.06),rfoot=('w',-.24,.09,.12),lfoot=('w',.20,-.09,.17),x=.0),
]
# Seen from ahead the big helmet hides him as he bends, and his trunk hides the helmet once he is over; seen from
# behind, the dive is foreshortened to a knot and the helmet hides his legs as he sits up. Those cells are drawn at
# another moment of the turn.
REACH_AHEAD=dict(P[0],pitch=20,yaw=14,lean=12,z=.24,spine=22,head=(-14,-10),rhand=('w',.30,.30,.07),lfoot=('w',-.22,-.28,.12),rfoot=('w',.24,.08,.09))
OVER_AHEAD=dict(P[2],pitch=140,yaw=-14,lean=26,head=(28,-28))
DIVE_BEHIND=dict(P[1],pitch=74,lean=16,spine=30)
HIP_BEHIND=dict(P[4],pitch=268,rfoot=('b',.20,.16,-.20),lfoot=('b',.12,-.17,-.20))
def of(o):
    """The eight poses for heading `o` (0 screen right, then clockwise by 45 degrees)."""
    out=list(P)
    if o in(1,2): out[0]=REACH_AHEAD; out[2]=OVER_AHEAD
    if o in(6,7): out[1]=DIVE_BEHIND
    if o==6: out[4]=HIP_BEHIND
    return out
# The second round's sheet, 5 x 2: (pose index, heading) of the cells the first round got wrong.
REDRAWN=[(0,2),(0,1),(1,2),(1,1),(1,0),(1,7),(1,6),(2,2),(2,1),(4,6)]
