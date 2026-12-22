"""Pose guides for the image model: python guide.py <refs dir>: the eight poses of one direction, 4 x 2 on the
chroma ground, 1536 x 1024, one png a direction and pitch (Ref 2 of prompts.py)."""
import os,sys
from dummy import *; from poses import P
W,H=384,512
def guide(build,o,out):
    im=Image.new('RGB',(W*4,H*2),(0,177,64))
    for i,p in enumerate(P):
        S,_=body(p,build); big=render(S,o*pi/4,ART[build],PX[build],(900,900),(450,500)); a=np.asarray(big)[...,3]>0; ys,xs=np.where(a)
        x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1; c=big.crop((x0,y0,x1,y1)); assert c.width<W-2 and c.height<H-20,(o,p['name'],c.size)
        X=(i%4)*W+(W-c.width)//2; Y=(i//4)*H+(H-c.height)//2
        im.paste(c,(X,Y),c)
    im.save(out)
if __name__=='__main__':
    for b in('p70','p55'):
        for o,n in((0,'right'),(1,'fright'),(2,'front'),(7,'bright'),(6,'back')): guide(b,o,os.path.join(sys.argv[1],f'pose_{n}_{b[1:]}.png'))
