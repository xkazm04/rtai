"""The roll, eight poses, over the RIGHT (claw) shoulder. pitch: how far the trunk has turned over forward."""
def stand(b): 
    return dict(pitch=4,z=.36,rhand=('b',.03,.27,.02),lhand=('b',.03,-.27,.02),rfoot=('w',.0,.10,.09),lfoot=('w',.0,-.10,.09))
P=[
 # 1 push-off: deep lunge, claw arm reaching down ahead, rear boot shoving
 dict(name='reach',pitch=52,yaw=-8,lean=6,z=.33,spine=14,head=(6,-8),rhand=('w',.42,.10,.07),lhand=('b',-.12,-.30,.10),rfoot=('w',.10,.12,.09),lfoot=('w',-.32,-.10,.12),x=.0),
 # 2 claw hand and forearm down, shoulder dropping, helmet tucked to his left, both boots leaving
 dict(name='shoulder',pitch=112,yaw=-16,lean=36,z=.36,spine=34,head=(26,-26),rhand=('w',.20,-.06,.05),relbow=(.6,.8,.2),lhand=('b',.16,-.20,.10),rfoot=('b',-.02,.10,-.27),lfoot=('b',-.16,-.12,-.26),x=.0),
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
