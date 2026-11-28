import sys
from PIL import Image
root="C:/Users/kazda/kiro/gtai-wt/n23-street/"
out=root+"evidence/n33-fight/05-plasma/"
a=root+"project/features/characters/art/view/p70/"
for n in ["rivet_eq_plasma_sword","rivet_strike"]:
    im=Image.open(a+n+".png"); bg=Image.new("RGBA",im.size,(70,70,70,255)); bg.alpha_composite(im); bg.convert("RGB").save(out+"view_"+n+".png"); print(n,im.size)
