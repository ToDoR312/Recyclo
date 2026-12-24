"""Rend les planches : une ligne par orientation (droite, bas, gauche, haut), une colonne par image."""
import sys; sys.path.insert(0,'.')
from kit import *; import machines as M
out=sys.argv[1]; os.makedirs(out,exist_ok=True); sel=sys.argv[2:]
reset(); studio(10); tmp=f"/tmp/m{os.getpid()}.png"
for n,(f,w,h,ori,fr) in M.MACHINES.items():
    if sel and n not in sel: continue
    side=max(w,h)+.8; px=round(side*PPC); S=Image.new('RGBA',(px*fr,px*ori))
    for o in range(ori):
        for k in range(fr):
            clear(); f(k/fr); rotate_all(-90*o); S.paste(shot(tmp,side,side),(k*px,o*px))
    S.save(f"{out}/{n}.png"); print("DONE",n,flush=True)
