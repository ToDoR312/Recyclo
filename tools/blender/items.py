"""items.py : les 15 objets transportés (déchets, matières, produits).

Même style que les machines : volumes simples, gros arrondis, couleurs franches et mates.
Pas de contour : la lisibilité vient des arêtes claires et de l'ombre portée au sol.
"""
from kit import *

def ingot(x, y, z, rz, col="#93a9be"):
    """Lingot trapu aux arêtes très arrondies, empreinte en creux sur le dessus."""
    o = box(0, 0, 0, .62, .3, .2, mat(col, .38), .035)
    for v in o.data.vertices:
        if v.co.z > 0: v.co.x *= .82; v.co.y *= .72
    t = box(0, 0, .192, .3, .1, .014, mat("#64798f", .5), .03); group([o, t], x, y, z, rz=rz)

def can():
    def f():
        cyl(0,0,0,.215,.54,mat("red",.4),bev=.05); cyl(0,0,.53,.17,.035,mat("#d5e0ea",.35),bev=.012); cyl(0,0,-.025,.17,.04,mat("#d5e0ea",.35))
        cyl(0,0,.17,.219,.17,mat("cream",.5),bev=.006); box(.02,0,.56,.13,.07,.018,mat("#8fa6bd",.4),.008)
    group(new_objs(f),0,-.14,.215,rz=24,rx=-68)
def bottle():
    def f():
        cyl(0,0,0,.19,.4,mat("#4fb4ee",.3),bev=.05); cyl(0,0,.39,.185,.15,mat("#7cc9f5",.3),r2=.08); cyl(0,0,.53,.095,.1,mat("cream",.5),bev=.02)
        cyl(0,0,.1,.196,.18,mat("blue",.45),bev=.006); cyl(0,0,.165,.2,.05,mat("yellow",.45),bev=.004)
    group(new_objs(f),.02,-.19,.2,rz=-26,rx=-68)
def cardboard():
    box(0,0,0,.64,.54,.4,mat("kraft",.75),.035); box(0,0,.392,.13,.55,.014,mat("cream",.6),.004); box(0,-.27,.24,.13,.014,.16,mat("cream",.6),.004)
    box(.19,-.272,.07,.13,.012,.1,mat("brown",.7),.004)
def jar():
    cyl(0,0,0,.26,.4,mat("#7fd8c0",.25),bev=.06); cyl(0,0,.38,.2,.06,mat("#a9ecdb",.3)); cyl(0,0,.42,.235,.11,mat("amber",.4),bev=.03)
    cyl(0,0,.1,.264,.17,mat("cream",.6),bev=.006); cyl(0,0,.525,.15,.012,mat("yellow",.45))
def phone():
    def f():
        box(0,0,0,.44,.72,.1,mat("#54698a",.4),.05); box(0,.035,.095,.35,.5,.014,mat("#7fe3f0",.25,glow=.15),.03); cyl(0,-.29,.095,.045,.014,mat("#c4d3e2",.4))
        L=[(-.1,.2),(.0,.05),(-.06,-.05),(.09,-.17)]
        for (a,b),(c,d) in zip(L,L[1:]): box((a+c)/2,(b+d)/2,.105,math.hypot(c-a,d-b)+.01,.022,.008,mat("white",.5),.003,rot=(0,0,math.degrees(math.atan2(d-b,c-a))))
    group(new_objs(f),0,0,.04,rz=-16,rx=10)
def screen():
    box(0,.08,0,.38,.26,.05,mat("#54698a",.45),.025); box(0,.1,.04,.12,.09,.12,mat("#54698a",.45),.015)
    def f():
        box(0,0,0,.76,.11,.52,mat("#6b83a6",.42),.05); box(0,-.055,.075,.62,.02,.37,mat("teal",.3,glow=.12),.03)
        for x,z,l,a in ((-.12,.28,.24,28),(.07,.2,.22,-48)): box(x,-.068,z,l,.01,.026,mat("white",.5),.004,rot=(0,a,0))
    group(new_objs(f),0,-.02,.12,rx=-26)
def alu(): ingot(-.0,-.17,0,3); ingot(.0,.17,0,-3); ingot(0,0,.2,6,"#a6bacd")
def pellets():
    """Bac arrondi rempli de grosses billes."""
    box(0,0,0,.66,.56,.24,mat("dblue",.45),.06); box(0,0,.17,.7,.6,.09,mat("blue",.42),.04); box(0,0,.2,.56,.46,.07,mat("#1c4670",.7),.03)
    P=[(-.19,.12),(0,.14),(.19,.12),(-.2,-.05),(-.01,-.04),(.18,-.05),(-.11,-.14),(.1,-.14)]
    for i,(x,y) in enumerate(P): ball(x,y,.28+(.02 if i in(1,4) else 0),.105,mat(["#6cc0f7","#a5dcff","#4da6ea"][i%3],.35))
    ball(.08,.05,.36,.1,mat("#a5dcff",.35)); ball(-.1,.04,.35,.1,mat("#6cc0f7",.35))
def paper():
    for i in range(3): box(.012*(i%2),.01*((i*2)%3),i*.1,.54,.66,.094,mat(["#efe3c4","#fff8e6","#f6ecd2"][i],.7),.03,rot=(0,0,(i*5)%4-1.5))
    box(0,0,.01,.14,.69,.3,mat("green",.5),.03)
def glass():
    for i in range(3): box(0,.14-i*.13,.05+i*.015,.62,.07,.46,mat(["#4bbdb4","#74d9cf","#a8f0e8"][i],.2),.035,rot=(-26,0,0))
    box(0,-.02,0,.72,.42,.09,mat("kraft",.65),.035); box(0,-.23,.03,.72,.06,.12,mat("brown",.6),.025)
def copper():
    def f():
        for z in (0,.34): cyl(0,0,z,.32,.07,mat("cream",.5),bev=.025)
        cyl(0,0,.05,.2,.3,mat("copper",.4)); cyl(0,0,.405,.1,.015,mat("navy",.5))
        for i in range(4): torus(0,0,.105+i*.066,.225,.042,mat("copper",.35,.25))
    group(new_objs(f),0,.02,.3,rz=20,rx=-58)
def flask():
    def f():
        cyl(0,0,0,.2,.5,mat("teal",.38),bev=.05); cyl(0,0,.48,.195,.1,mat("teal",.38),r2=.14); cyl(0,0,.57,.15,.13,mat("#d5e0ea",.35),bev=.03)
        torus(0,0,.73,.075,.026,mat("amber",.4),rot=(90,0,0)); cyl(0,0,.17,.206,.1,mat("yellow",.45),bev=.006)
    group(new_objs(f),0,-.2,.16,rz=18,rx=-48)
def notebook():
    def f():
        box(0,0,0,.52,.66,.04,mat("purple",.45),.02); box(.015,0,.035,.48,.61,.1,mat("cream",.7),.01); box(0,0,.13,.52,.66,.045,mat("purple",.45),.03)
        box(.03,.13,.17,.28,.16,.012,mat("cream",.6),.02); box(.17,0,.165,.05,.665,.016,mat("yellow",.45),.004)
        for i in range(5): torus(-.25,-.24+i*.12,.085,.06,.02,mat("#d5e0ea",.35),rot=(90,0,0))
    group(new_objs(f),0,0,.02,rz=-14,rx=8)
def lamp():
    cyl(0,-.1,0,.21,.08,mat("copper",.4),bev=.03); cyl(0,-.1,.07,.045,.22,mat("copper",.4))
    def f():
        ball(0,0,-.03,.18,mat("#ffe27a",.3,glow=1.0)); cyl(0,0,.02,.3,.25,mat("teal",.42),r2=.13,bev=.025); cyl(0,0,.26,.1,.07,mat("copper",.4),bev=.02)
    group(new_objs(f),0,-.02,.42,rx=-46)
def robot():
    box(0,0,.1,.42,.32,.26,mat("#d5e0ea",.4),.06); box(0,0,.38,.54,.38,.31,mat("orange",.4),.09); box(0,-.185,.43,.4,.03,.18,mat("navy",.3),.05)
    for s in(-1,1):
        ball(s*.095,-.2,.52,.045,mat("#7dfcff",.2,glow=2)); box(s*.115,0,0,.15,.24,.12,mat("#54698a",.45),.04); box(s*.275,-.02,.13,.1,.15,.22,mat("copper",.4),.045)
    cyl(0,0,.68,.02,.09,mat("#d5e0ea",.4)); ball(0,0,.8,.055,mat("red",.35)); ball(0,-.165,.24,.045,mat("green",.35,glow=.5))

ITEMS = dict(can=can,bottle=bottle,cardboard=cardboard,jar=jar,phone=phone,screen=screen,alu=alu,pellets=pellets,
             paper=paper,glass=glass,copper=copper,flask=flask,notebook=notebook,lamp=lamp,robot=robot)
