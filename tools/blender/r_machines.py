"""Rend les machines.
  nom.png      : une image fixe par orientation (droite, bas, gauche, haut), l'une sous l'autre.
  nom_anim.webp : la seule zone qui bouge (ANIM dans machines.py), FR images par orientation,
                  COLS images par ligne, orientations l'une sous l'autre. Le bord est fondu pour
                  se raccorder à l'image fixe. 64 images = une par rafraîchissement à 60 Hz.
"""
import sys; sys.path.insert(0,'.')
from kit import *; import machines as M, json, numpy as np
out=sys.argv[1]; os.makedirs(out,exist_ok=True); sel=sys.argv[2:]; FR,COLS=64,8
reset(); studio(12); tmp=f"/tmp/m{os.getpid()}.png"; T=math.tan(TILT)
def feather(im,b=5):
    a=np.array(im); h,w=a.shape[:2]; f=lambda n: np.clip((np.minimum(np.arange(n),n-1-np.arange(n))+.5)/b,0,1)
    a[...,3]=(a[...,3]*(f(h)[:,None]*f(w)[None,:])).astype(np.uint8); return Image.fromarray(a)
for n,(f,w,h,ori,_) in M.MACHINES.items():
    if sel and n not in sel: continue
    side=max(w,h)+.8; px=round(side*PPC); S=Image.new('RGBA',(px,px*ori)); clear(); f(0)
    for o in range(ori):
        if o: rotate_all(-90)
        S.paste(shot(tmp,side,side),(0,o*px))
    a=np.array(S)
    for o in range(ori): a[o*px:o*px+2]=0; a[o*px+px-2:o*px+px]=0
    a[:,:2]=0; a[:,-2:]=0; Image.fromarray(a).save(f"{out}/{n}.png")
    if n not in M.ANIM: print("DONE",n,flush=True); continue
    ax,ay,aw,ah=M.ANIM[n]; boxes=[]
    for o in range(ori):
        x,y,bw,bh=[(ax,ay,aw,ah),(ay,-ax,ah,aw),(-ax,-ay,aw,ah),(-ay,ax,ah,aw)][o]
        up=.30 if w*h==1 and n not in("splitter","sorter") else (.1 if w*h==1 else .24)   # hauteur des pièces à l'écran
        boxes.append([x,y+up,bw,bh])
    cells=[(round(b[2]*PPC),round(b[3]*PPC)) for b in boxes]; rows=math.ceil(FR/COLS); tops=[]; y0=0
    for cw,ch in cells: tops.append(y0); y0+=ch*rows
    S=Image.new('RGBA',(max(c[0] for c in cells)*COLS,y0))
    for k in range(FR):
        clear(); f(k/FR)
        for o in range(ori):
            if o: rotate_all(-90)
            x,y,bw,bh=boxes[o]; cw,ch=cells[o]; im=feather(shot(tmp,cw/PPC,ch/PPC,x,y,shadow=True))
            S.paste(im,(k%COLS*cw,tops[o]+k//COLS*ch))
    S.save(f"{out}/{n}_anim.webp",quality=95,alpha_quality=100,method=4)
    json.dump(dict(tops=tops,frames=FR,cols=COLS,boxes=[[b[0],-b[1],c[0]/PPC,c[1]/PPC] for b,c in zip(boxes,cells)]),open(f"{out}/{n}.json","w")); print("DONE",n,flush=True)
