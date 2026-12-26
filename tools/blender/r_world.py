"""Rend convoyeurs, sols, mur et décor."""
import sys; sys.path.insert(0,'.')
from kit import *; import machines as M
out=sys.argv[1]; os.makedirs(out,exist_ok=True); tmp="/tmp/w.png"; reset(); studio(24); F=8
# Convoyeurs : 4 lignes droites (droite, bas, gauche, haut) puis 8 virages.
# Chaque image dépasse de la case (1,1 x 1,3) : les rails, surélevés, débordent vers le haut.
F=16; ROWS=[int(a) for a in sys.argv if a.isdigit()] or range(12); BW,BH=1.1,1.3; PW,PH=round(BW*PPC),round(BH*PPC)
S=Image.new('RGBA',(PW*F,PH*12))
for r in ROWS:
    for k in range(F):
        clear(); M.belt(k/F,r>=4)
        if r>=8:                          # virage inverse : miroir vertical (entre à gauche, sort en bas)
            bpy.context.view_layer.update()
            for o in list(bpy.data.objects):
                if o.type=="MESH": o.matrix_world=Matrix.Scale(-1,4,(0,1,0))@o.matrix_world
        rotate_all(-90*(r%4)); S.paste(shot(tmp,BW,BH,0,.1,shadow=False),(k*PW,r*PH))
    print("ROW",r,flush=True)
S.save(f"{out}/conveyor.png"); print("DONE belts",flush=True)
if "belts" in sys.argv: sys.exit()
sc=bpy.context.scene
for v in range(3):
    clear(); 
    for x in range(-1,2):
        for y in range(-1,2): group(new_objs(M.floor,v),x,y)
    shot(f"{out}/floor_{v}.png",1,1,shadow=False)
clear()
box(0,0,-.21,12,12,.2,mat("#46716b",.9),0)
for x in range(-2,3):
    for y in range(-2,3): box(x*2,y*2,-.2,1.975,1.975,.203,mat("#4f7f78",.9),.02)
shot(f"{out}/ground.png",2,2,shadow=False,ppc=128)
clear()                                   # mur 3x3 découpé en 9 dans Godot
for s in(-1,1):
    box(0,s*1.68,0,3.72,.3,.34,mat("cream",.6),.04); box(s*1.68,0,0,.296,3.714,.332,mat("cream",.6),.04)
    box(0,s*1.68,.33,3.6,.14,.03,mat("dgreen",.5),.01); box(s*1.68,0,.322,.14,3.4,.03,mat("dgreen",.5),.01)
shot(f"{out}/wall.png",5,5)
for n,f in M.PROPS.items():
    clear(); f(); shot(f"{out}/{n}.png",1.8,1.8)
print("DONE world")
