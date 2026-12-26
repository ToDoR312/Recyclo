"""Rend les machines.
  nom.png      : une image fixe par orientation (droite, bas, gauche, haut), l'une sous l'autre.
  nom_anim_O.webp : la seule zone qui bouge (ANIM dans machines.py), un fichier par orientation O, FR images,
                  COLS images par ligne. Le bord est fondu pour
                  se raccorder à l'image fixe. 64 images = une par rafraîchissement à 60 Hz.
"""
import sys; sys.path.insert(0,'.')
from kit import *; import machines as M, json, numpy as np
out=sys.argv[1]; os.makedirs(out,exist_ok=True); sel=sys.argv[2:]; FR,COLS=64,8
reset(); studio(12); tmp=f"/tmp/m{os.getpid()}.png"; T=math.tan(TILT)
def feather(im,b=5):
    a=np.array(im); h,w=a.shape[:2]; f=lambda n: np.clip((np.minimum(np.arange(n),n-1-np.arange(n))+.5)/b,0,1)
    a[...,3]=(a[...,3]*(f(h)[:,None]*f(w)[None,:])).astype(np.uint8); return Image.fromarray(a)
SMALL=("splitter","junction","sorter","sorter2","warehouse")     # posés sur le socle `connectors`
def soft(px):
    """Pour ces bâtiments, l'ombre s'efface avant le bord de la case : elle ne coupe pas le tapis voisin."""
    d=np.abs(np.arange(px)+.5-px/2)/PPC; f=np.clip((.5-d)/.13,0,1); return (f[:,None]*f[None,:])[...,None]
def shot2(w,h,x,y,small):
    b=shot(tmp,w,h,x,y,shadow=True).copy()
    if not small: return b
    a=np.array(shot(tmp,w,h,x,y,shadow=False)).astype(float); b=np.array(b).astype(float); px=round(1.8*PPC); m=soft(px)
    X0=round(px/2+(x-w/2)*PPC); Y0=round(px/2+(-y-h/2)*PPC); m=m[Y0:Y0+b.shape[0],X0:X0+b.shape[1]]
    al=b[...,3:]*m+a[...,3:]*(1-m); c=np.where(al>0,(b[...,:3]*b[...,3:]*m+a[...,:3]*a[...,3:]*(1-m))/np.maximum(al,1e-6),0)
    return Image.fromarray(np.dstack([c,al]).round().astype(np.uint8))
if not sel or "connectors" in sel:            # même cadrage que les convoyeurs, sans ombre au sol
    clear(); M.connectors(); shot(f"{out}/connectors.png",1.1,1.3,0,.1,shadow=False); print("DONE connectors",flush=True)
for n,(f,w,h,ori,_) in M.MACHINES.items():
    if sel and n not in sel: continue
    side=max(w,h)+.8; px=round(side*PPC); S=Image.new('RGBA',(px,px*ori)); clear(); f(0)
    for o in range(ori):
        if o: rotate_all(-90)
        S.paste(shot2(side,side,0,0,n in SMALL),(0,o*px))
    a=np.array(S)
    for o in range(ori): a[o*px:o*px+2]=0; a[o*px+px-2:o*px+px]=0
    a[:,:2]=0; a[:,-2:]=0; Image.fromarray(a).save(f"{out}/{n}.png")
    if n not in M.ANIM: print("DONE",n,flush=True); continue
    ax,ay,aw,ah=M.ANIM[n]; boxes=[]
    for o in range(ori):
        x,y,bw,bh=[(ax,ay,aw,ah),(ay,-ax,ah,aw),(-ax,-ay,aw,ah),(-ay,ax,ah,aw)][o]
        up=.30 if w*h==1 and n not in("splitter","sorter","sorter2") else (.1 if w*h==1 else (.34 if n=='car_asm' else .24))   # hauteur des pièces à l'écran
        boxes.append([x,y+up,bw,bh])
    cells=[(round(b[2]*PPC),round(b[3]*PPC)) for b in boxes]; rows=math.ceil(FR/COLS); tops=[]; y0=0
    for cw,ch in cells: tops.append(y0); y0+=ch*rows
    S=Image.new('RGBA',(max(c[0] for c in cells)*COLS,y0))
    for k in range(FR):
        clear(); f(k/FR)
        for o in range(ori):
            if o: rotate_all(-90)
            x,y,bw,bh=boxes[o]; cw,ch=cells[o]; im=feather(shot2(cw/PPC,ch/PPC,x,y,n in SMALL))
            S.paste(im,(k%COLS*cw,tops[o]+k//COLS*ch))
    for o in range(ori):              # un fichier par orientation : le jeu ne charge que celles qui servent
        cw,ch=cells[o]; S.crop((0,tops[o],cw*COLS,tops[o]+ch*rows)).save(f"{out}/{n}_anim_{o}.webp",quality=95,alpha_quality=100,method=4)
    json.dump(dict(frames=FR,cols=COLS,boxes=[[b[0],-b[1],c[0]/PPC,c[1]/PPC] for b,c in zip(boxes,cells)]),open(f"{out}/{n}.json","w")); print("DONE",n,flush=True)
