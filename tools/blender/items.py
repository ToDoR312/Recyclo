"""items.py : les 31 objets transportés (déchets, matières, produits).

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

# --- Électronique et véhicules ------------------------------------------------------
def computer():
    """Vieil ordinateur portable ouvert, écran fêlé."""
    box(0,-.13,0,.72,.42,.08,mat("#54698a",.45),.035); box(0,-.09,.078,.6,.2,.012,mat("#2b3a52",.6),.02)
    for i in range(3): box(0,-.15+i*.06,.088,.54,.035,.012,mat("#8ea3be",.5),.006)
    box(0,-.265,.078,.2,.09,.012,mat("#8ea3be",.5),.02)
    def f():
        box(0,0,0,.72,.06,.5,mat("#6b83a6",.42),.03); box(0,-.033,.05,.62,.012,.4,mat("blue",.3,glow=.15),.02)
        for x,z,l,a in ((-.1,.27,.24,30),(.08,.2,.2,-46)): box(x,-.042,z,l,.01,.022,mat("white",.5),.004,rot=(0,a,0))
    group(new_objs(f),0,.09,.07,rx=-24)
def battery_old():
    """Batterie usée : bosselée, coulure, bornes ternes."""
    box(0,0,0,.6,.42,.38,mat("#4b5a70",.5),.05); box(0,0,.36,.64,.46,.07,mat("#33405a",.5),.03)
    for s in(-1,1): cyl(s*.18,0,.42,.06,.08,mat("#8c98a8",.5),bev=.015)
    box(0,-.222,.1,.34,.02,.17,mat("#c9a23a",.6),.01); box(.0,.02,.43,.1,.3,.012,mat("red",.5),.004,rot=(0,0,-20))
    ball(.2,-.2,.06,.085,mat("#9fd05a",.3),(1.3,.7,.5)); ball(.08,-.25,.03,.055,mat("#9fd05a",.3),(1.5,.8,.4))
def tire():
    def f():
        torus(0,0,.12,.26,.115,mat("#5b6779",.75))
        for i in range(14):
            a=2*math.pi*i/14; box(.372*math.cos(a),.372*math.sin(a),.03,.035,.075,.18,mat("#434d5c",.8),.01,rot=(0,0,math.degrees(a)))
        torus(0,0,.17,.2,.02,mat("#8e9bb0",.6))
    group(new_objs(f),0,-.03,.12,rx=-34,rz=12)
def scrap():
    """Tas de ferraille : tôle pliée, tuyau, engrenage."""
    box(-.08,.08,0,.56,.4,.14,mat("#8a6a55",.6),.04,rot=(0,0,14)); box(.12,-.1,.08,.46,.24,.1,mat("#7d8fa5",.45),.03,rot=(0,10,-22))
    def p(): cyl(0,0,-.3,.075,.6,mat("#b5623c",.5),bev=.02); cyl(0,0,-.31,.05,.62,mat("#4a3328",.6))
    group(new_objs(p),-.03,.03,.28,ry=90,rz=28)
    gear(.16,.14,.2,.19,.09,mat("#93a9be",.4),8,10)
def circuit():
    def f():
        box(0,0,0,.7,.54,.07,mat("green",.4),.025); box(0,0,.066,.24,.24,.06,mat("navy",.4),.015); box(0,0,.12,.14,.14,.014,mat("#93a9be",.35),.006)
        for i in range(4):
            for s in(-1,1): box(-.09+i*.06,s*.145,.066,.025,.06,.02,mat("yellow",.4),.003); box(s*.145,-.09+i*.06,.066,.06,.025,.02,mat("yellow",.4),.003)
        for x,y,c in((-.26,.17,"copper"),(-.26,.05,"copper"),(.26,-.16,"blue")): cyl(x,y,.066,.045,.09,mat(c,.4),bev=.012)
        box(.25,.15,.066,.1,.13,.05,mat("cream",.5),.01); box(-.24,-.17,.066,.14,.06,.04,mat("amber",.45),.01)
        for y in(-.2,.2): box(0,y+.0,.066,.4,.018,.008,mat("#a8ecb0",.4),.002)
    group(new_objs(f),0,0,.05,rz=-12,rx=16)
def steel():
    """Poutrelles d'acier empilées."""
    def beam(x,y,z,a,c):
        o=[box(0,0,0,.7,.2,.045,mat(c,.35,.2),.012),box(0,0,.04,.7,.06,.1,mat(c,.4,.2),.01),box(0,0,.135,.7,.2,.045,mat(c,.35,.2),.012)]; group(o,x,y,z,rz=a)
    beam(0,-.14,0,5,"#5f7ea8"); beam(0,.14,0,5,"#5f7ea8"); beam(0,0,.185,-8,"#86a5cf")
def rubber():
    """Plaques et rouleau de caoutchouc."""
    box(0,.02,0,.66,.5,.09,mat("#566275",.75),.03); box(.01,.02,.09,.62,.46,.08,mat("#6b788d",.75),.03)
    def f():
        cyl(0,0,-.26,.15,.52,mat("#566275",.75),bev=.03); cyl(0,0,-.27,.09,.54,mat("#94a1b5",.6),bev=.01); cyl(0,0,-.275,.05,.55,mat("#262d38",.8),bev=.01)
        cyl(0,0,-.06,.156,.12,mat("red",.5),bev=.006)
    group(new_objs(f),0,-.02,.32,ry=90,rz=8)
def lithium():
    """Cristaux clairs dans un godet."""
    cyl(0,0,0,.27,.2,mat("purple",.45),r2=.32,bev=.03); torus(0,0,.2,.305,.03,mat("#a98be0",.4)); cyl(0,0,.17,.28,.02,mat("#3d2d61",.7))
    for x,y,h,r,a,b in((0,.05,.42,.11,0,0),(-.15,.02,.3,.085,0,-18),(.15,.03,.32,.085,0,18),(-.06,-.13,.26,.08,20,-8),(.09,-.14,.24,.075,22,10)):
        def c(): cyl(0,0,0,r,h*.65,mat("#e6d9ff",.2,glow=.12),n=6,bev=.008); cyl(0,0,h*.65,r,h*.35,mat("#cdb6fb",.2,glow=.12),r2=.012,n=6,bev=.004)
        group(new_objs(c),x,y,.16,rx=a,ry=b)
def battery():
    box(0,0,0,.58,.4,.42,mat("green",.4),.05); box(0,0,.4,.62,.44,.06,mat("navy",.45),.025)
    for s,c in((-1,"#d5e0ea"),(1,"yellow")): cyl(s*.17,0,.45,.065,.09,mat(c,.35),bev=.018)
    box(0,-.206,.09,.36,.02,.22,mat("cream",.5),.015); P=[(.02,.1),(-.07,-.015),(-.005,-.015),(-.03,-.1),(.075,.02),(.01,.02)]
    o=poly(P,0,.014,mat("amber",.4),.002); group([o],0,-.216,.2,rx=90)
def wheel():
    def f():
        torus(0,0,.12,.275,.105,mat("#525e70",.7)); cyl(0,0,.05,.215,.16,mat("#d5e0ea",.35),bev=.02); cyl(0,0,.18,.15,.015,mat("#93a9be",.4))
        for i in range(5): a=2*math.pi*i/5; box(.1*math.cos(a),.1*math.sin(a),.18,.17,.05,.035,mat("#eef4f9",.35),.012,rot=(0,0,math.degrees(a)))
        cyl(0,0,.18,.06,.06,mat("red",.4),bev=.015)
    group(new_objs(f),0,-.03,.14,rx=-38)
def motor():
    def f():
        cyl(0,0,-.26,.23,.46,mat("blue",.42),bev=.035); cyl(0,0,.19,.2,.08,mat("#d5e0ea",.35),bev=.025); cyl(0,0,.26,.045,.17,mat("#93a9be",.3),bev=.01)
        for i in range(8): a=2*math.pi*i/8; box(.23*math.cos(a),.23*math.sin(a),-.2,.06,.035,.34,mat("dblue",.45),.01,rot=(0,0,math.degrees(a)))
        cyl(0,0,-.3,.17,.06,mat("copper",.4),bev=.015)
    group(new_objs(f),-.05,0,.27,ry=90,rz=-14); box(-.05,0,0,.4,.42,.08,mat("navy",.5),.025); box(-.1,-.0,.47,.17,.15,.09,mat("amber",.42),.025)
def tablet():
    def f():
        box(0,0,0,.56,.74,.09,mat("navy",.4),.045); box(0,.03,.085,.47,.58,.014,mat("#5cc8f2",.25,glow=.2),.03); cyl(0,-.325,.085,.032,.014,mat("#c4d3e2",.4))
        for i,c in enumerate(["amber","green","red","purple","yellow","cream"]): box(-.13+(i%3)*.13,.17-(i//3)*.14,.097,.09,.09,.014,mat(c,.4),.02)
        box(0,-.17,.097,.36,.08,.012,mat("white",.4),.02)
    group(new_objs(f),0,0,.04,rz=-14,rx=12)
def speaker():
    box(0,0,0,.5,.36,.74,mat("orange",.42),.07); box(0,-.17,.05,.42,.04,.64,mat("navy",.5),.05)
    def c(r,z,col):
        o=new_objs(lambda:(cyl(0,0,0,r,.03,mat("#d5e0ea",.35),bev=.01),cyl(0,0,.02,r*.8,.03,mat("#39424f",.6),bev=.01),ball(0,0,.05,r*.36,mat(col,.4),(1,1,.6)))); group(o,0,-.185,z,rx=90)
    c(.165,.24,"amber"); c(.095,.54,"teal"); box(0,0,.74,.26,.07,.06,mat("cream",.5),.025)
def bike():
    def w(x): torus(x,0,.2,.17,.038,mat("#39424f",.7),rot=(90,0,0)); torus(x,0,.2,.135,.012,mat("#d5e0ea",.35),rot=(90,0,0)); cyl(x,0,.17,.03,.06,mat("#d5e0ea",.4),rot=(90,0,0))
    def bar(a,b,m,r=.03):
        dx,dz=b[0]-a[0],b[1]-a[1]; L=math.hypot(dx,dz); box((a[0]+b[0])/2,0,(a[1]+b[1])/2-r,L+.03,r*2,r*2,m,.018,rot=(0,-math.degrees(math.atan2(dz,dx)),0))
    def f():
        w(-.27); w(.27); m=mat("red",.4); S,H,B=(-.12,.46),(.17,.48),(-.03,.2)
        bar((-.27,.2),S,m); bar(S,H,m); bar(S,B,m); bar(B,H,m); bar((-.27,.2),B,m); bar((.27,.2),(.15,.58),mat("#d5e0ea",.35)); bar(S,(-.145,.56),mat("#93a9be",.35))
        box(-.15,0,.56,.2,.1,.05,mat("navy",.5),.024); box(.13,0,.58,.06,.3,.05,mat("navy",.5),.02); cyl(-.03,0,.17,.05,.06,mat("amber",.4),rot=(90,0,0))
    group(new_objs(f),0,-.02,.02,rz=16,rx=-22)
def scooter():
    def f():
        for x in(-.27,.25): torus(x,0,.13,.095,.052,mat("#39424f",.7),rot=(90,0,0)); cyl(x,0,.1,.06,.06,mat("#d5e0ea",.35),rot=(90,0,0),bev=.01)
        box(-.03,0,.13,.5,.2,.09,mat("orange",.4),.035); box(-.03,0,.215,.38,.15,.014,mat("navy",.6),.02); box(-.27,0,.25,.16,.12,.035,mat("orange",.4),.015)
        box(.2,0,.17,.07,.08,.56,mat("#d5e0ea",.35),.025,rot=(0,-9,0)); box(.15,0,.7,.07,.4,.06,mat("navy",.45),.028); ball(.19,-.0,.64,.05,mat("yellow",.3,glow=.6)); box(.25,0,.24,.15,.12,.035,mat("orange",.4),.015)
        box(-.05,-.105,.145,.2,.012,.05,mat("cream",.4),.01)
    group(new_objs(f),0,-.06,.02,rz=20,rx=-14)
def car():
    """Petite voiture électrique."""
    def f():
        for x in(-.24,.24):
            for y in(-.2,.2): cyl(x,y,.0,.115,.1,mat("#39424f",.7),rot=(90,0,0),bev=.03); cyl(x,y*1.24,.05,.06,.02,mat("#d5e0ea",.35),rot=(90,0,0),bev=.006)
        box(0,0,.09,.82,.44,.22,mat("red",.38),.09); box(-.05,0,.28,.46,.38,.21,mat("#5cc8f2",.2),.08); box(-.05,0,.45,.34,.32,.05,mat("red",.38),.024)
        box(-.05,0,.3,.05,.39,.18,mat("red",.38),.015)
        for y in(-.13,.13): ball(.4,y,.22,.05,mat("white",.3,glow=.6)); box(-.4,y,.18,.04,.09,.06,mat("navy",.35),.015)
        box(.41,0,.12,.03,.2,.05,mat("navy",.5),.012); box(-.18,-.223,.17,.16,.012,.05,mat("cream",.4),.01)
    group(new_objs(f),0,-.02,.02,rz=-32)

ITEMS = dict(can=can,bottle=bottle,cardboard=cardboard,jar=jar,phone=phone,screen=screen,alu=alu,pellets=pellets,
             paper=paper,glass=glass,copper=copper,flask=flask,notebook=notebook,lamp=lamp,robot=robot,
             computer=computer,battery_old=battery_old,tire=tire,scrap=scrap,circuit=circuit,steel=steel,rubber=rubber,lithium=lithium,
             battery=battery,wheel=wheel,motor=motor,tablet=tablet,speaker=speaker,bike=bike,scooter=scooter,car=car)
