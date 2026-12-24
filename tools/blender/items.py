"""items.py : les 15 objets transportés (déchets, matières, produits)."""
from kit import *

def can():
    def f():
        cyl(0,0,0,.2,.56,mat("red",.3,.3)); cyl(0,0,.56,.2,.05,mat("alu",.25,.9),r2=.15); cyl(0,0,-.04,.15,.05,mat("alu",.25,.9),r2=.2)
        cyl(0,0,.22,.204,.13,mat("cream",.4)); torus(0,0,.61,.14,.018,mat("alu",.25,.9)); box(.03,0,.61,.12,.06,.02,"steel",.005)
    group(new_objs(f),0,-.12,.2,rz=28,rx=-62)
def bottle():
    def f():
        cyl(0,0,0,.18,.42,mat("#4fb4ee",.15)); cyl(0,0,.42,.18,.16,mat("#4fb4ee",.15),r2=.07); cyl(0,0,.58,.08,.09,mat("white",.4))
        cyl(0,0,.13,.184,.17,mat("dblue",.4)); cyl(0,0,.19,.187,.05,mat("yellow",.4)); torus(0,0,.06,.18,.015,mat("#2f8fcb",.2))
    group(new_objs(f),.02,-.17,.2,rz=-30,rx=-64)
def cardboard():
    box(0,0,0,.62,.5,.36,mat("kraft",.85),.015); box(0,0,.36,.1,.5,.008,mat("cream",.6),.002); box(0,-.253,.2,.1,.006,.16,mat("cream",.6),.001)
    box(-.17,.02,.37,.26,.46,.02,mat("#dcae76",.85),.004,rot=(0,-9,0)); box(.17,.02,.37,.26,.46,.02,mat("#dcae76",.85),.004,rot=(0,12,0))
    box(.2,-.254,.05,.12,.006,.1,mat("brown",.8),.001)
def jar():
    cyl(0,0,0,.25,.42,mat("#7fd8b4",.08)); cyl(0,0,.42,.25,.05,mat("#7fd8b4",.08),r2=.19); cyl(0,0,.47,.215,.1,mat("yellow",.35,.4))
    box(0,-.235,.1,.26,.05,.2,mat("cream",.7),.02); cyl(0,0,.572,.16,.01,mat("amber",.4,.4)); box(-.15,-.19,.1,.03,.06,.28,mat("white",.2),.01)
def phone():
    def f():
        box(0,0,0,.42,.7,.09,mat("dark",.35),.05); box(0,.04,.09,.34,.5,.012,mat("#6fd3e8",.15),.02); cyl(0,-.28,.09,.04,.012,mat("steel",.3))
        for a,b,c,d in ((-.1,.2,.02,-.02),(.02,-.02,.14,-.12),(.02,-.02,-.06,-.16),(.02,-.02,.13,.1)):
            L=math.hypot(c-a,d-b); box((a+c)/2,(b+d)/2,.1,L,.014,.006,mat("white",.4),.001,rot=(0,0,math.degrees(math.atan2(d-b,c-a))))
    group(new_objs(f),0,0,.05,rz=-18,rx=12)
def screen():
    box(0,.06,0,.36,.24,.04,mat("dark"),.02); box(0,.08,.04,.1,.08,.12,mat("dark"),.01)
    def f():
        box(0,0,0,.74,.08,.5,mat("#4a5668",.4),.035); box(0,-.045,.06,.64,.012,.38,mat("#58c6a4",.15),.015)
        box(-.1,-.054,.26,.3,.008,.016,mat("white"),.002,rot=(0,25,0)); box(.07,-.054,.17,.22,.008,.016,mat("white"),.002,rot=(0,-50,0))
    group(new_objs(f),0,-.02,.12,rx=-24)
def alu():
    def ing(x,y,z,r):
        o=poly([(-.27,-.13),(.27,-.13),(.27,.13),(-.27,.13)],0,.17,mat("alu",.28,.55),.02)
        for v in o.data.vertices:
            if v.co.z>.1: v.co.x*=.8; v.co.y*=.68
        t=box(0,0,.165,.26,.08,.012,mat("#9fb0bd",.3,.5),.01); group([o,t],x,y,z,rz=r)
    ing(-.02,-.17,0,4); ing(.02,.14,0,-5); ing(0,0,.175,10)
def pellets():
    import random; r=random.Random(4)
    cyl(0,0,0,.33,.06,mat("#2c6fb3",.4),r2=.36)
    for i in range(70):
        a=r.random()*6.28; d=.31*math.sqrt(r.random()); z=.08+(.31-d)*.75*(1 if i%2 else r.random()**.4)
        ball(d*math.cos(a),d*math.sin(a),z,.062,mat(["blue","#5fb0f0","#2f79c4","#9fd4ff"][i%4],.3),sub=2)
def paper():
    for i in range(6): box(.006*(i%3),.008*((i*2)%3),i*.045,.54,.66,.04,mat("cream" if i%2 else "#fffaf0",.8),.006,rot=(0,0,(i*7)%5-2))
    box(0,0,.02,.12,.68,.262,mat("green",.6),.006)
def glass():
    for i in range(3): box(-.02+i*.03,.12-i*.11,.02+i*.02,.6,.05,.46,mat(["#5cc9c1","#79dcd4","#a5efe8"][i],.06),.02,rot=(-28,0,0))
    box(0,-.04,0,.68,.34,.06,mat("brown",.7),.015); box(-.12,-.21,.2,.05,.01,.2,mat("white",.1),.003,rot=(-28,25,0))
def copper():
    def f():
        cyl(0,0,0,.31,.05,mat("dark",.5)); cyl(0,0,.33,.31,.05,mat("dark",.5)); cyl(0,0,.38,.09,.02,mat("steel",.4))
        for i in range(6): torus(0,0,.082+i*.046,.235,.03,mat("copper",.28,.55))
    group(new_objs(f),0,.02,.28,rz=20,rx=-58)
def flask():
    def f():
        cyl(0,0,0,.19,.5,mat("teal",.3,.2)); cyl(0,0,.5,.19,.1,mat("teal",.3,.2),r2=.13); cyl(0,0,.6,.14,.12,mat("alu",.25,.6)); cyl(0,0,-.03,.17,.05,mat("alu",.25,.6))
        torus(0,0,.74,.07,.02,mat("dark"),rot=(90,0,0)); cyl(0,0,.2,.194,.03,mat("cream",.4)); cyl(0,0,.26,.194,.05,mat("yellow",.4))
    group(new_objs(f),0,-.2,.14,rz=16,rx=-42)
def notebook():
    def f():
        box(0,0,0,.5,.64,.03,mat("purple",.5),.02); box(.01,0,.03,.47,.6,.09,mat("cream",.8),.006); box(0,0,.12,.5,.64,.03,mat("purple",.5),.02)
        box(.04,.12,.15,.26,.14,.008,mat("cream",.6),.01); box(.15,0,.152,.03,.64,.006,mat("yellow",.5),.002)
        for i in range(7): torus(-.24,-.27+i*.09,.075,.055,.013,mat("alu",.25,.6),rot=(90,0,0))
    group(new_objs(f),0,0,.02,rz=-14,rx=10)
def lamp():
    cyl(0,-.1,0,.2,.06,mat("copper",.3,.5)); cyl(0,-.1,.06,.035,.22,mat("copper",.3,.5))
    def f():
        ball(0,0,-.02,.17,mat("#ffe27a",.2,glow=1.1)); cyl(0,0,.02,.29,.24,mat("teal",.4),r2=.11); cyl(0,0,.26,.09,.07,mat("copper",.3,.5))
    group(new_objs(f),0,-.02,.42,rx=-48)
def robot():
    box(0,0,.1,.38,.28,.26,mat("alu",.3,.3),.05); box(0,0,.38,.46,.32,.26,mat("orange",.35),.07); box(0,-.165,.43,.34,.02,.15,mat("dark",.2),.03)
    for s in(-1,1):
        ball(s*.085,-.18,.505,.036,mat("#7dfcff",.2,glow=2)); box(s*.1,0,0,.12,.2,.1,mat("dark"),.03); box(s*.245,-.02,.12,.08,.12,.2,mat("copper",.3,.4),.03)
    cyl(0,0,.64,.015,.1,"steel"); ball(0,0,.77,.045,mat("red",.3)); ball(0,-.145,.23,.04,mat("green",.3,glow=.6))

ITEMS = dict(can=can,bottle=bottle,cardboard=cardboard,jar=jar,phone=phone,screen=screen,alu=alu,pellets=pellets,
             paper=paper,glass=glass,copper=copper,flask=flask,notebook=notebook,lamp=lamp,robot=robot)
