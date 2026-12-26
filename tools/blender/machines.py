"""machines.py : bâtiments, orientés vers la DROITE (+X). t = avancement de l'animation (0..1)."""
from kit import *
DEEP = dict(red="#b8422f", green="#36944a", blue="#2f70ae", pink="#c95f80", steel="#4a5666", dgreen="#1a5946", yellow="#d9ab2f", teal="#178f78", purple="#7550b0", amber="#dd9017", orange="#ea7526", dblue="#1b4a78")
S, C, PI2 = math.sin, math.cos, 2 * math.pi

def base(w, h, col, bh=.3, trim="navy"):
    """Socle + caisson coloré arrondi, vis dans les coins."""
    box(0, 0, 0, w - .08, h - .08, .09, mat(trim, .5), .05)
    box(0, 0, .07, w - .2, h - .2, bh, mat(col, .42), .06)
    if w * h >= 4:       # grandes machines : plaque en retrait et grilles d'aération
        box(0, 0, bh + .04, w - .44, h - .44, .045, mat(DEEP[col], .5), .05)
        for k in range(4): box(-w / 2 + .42 + k * .09, -h / 2 + .36, bh + .08, .04, .2, .015, mat("black", .7), .006)
    for sx in (-1, 1):
        for sy in (-1, 1): cyl(sx * (w / 2 - .17), sy * (h / 2 - .17), bh + .065, .026, .02, mat("alu", .3, .6), n=12)

def mouth(x, y, side, out=False):
    """Bouche d'entrée (cadre sombre + ambre) ou goulotte de sortie (vert) sur le bord d'une case.
    (x, y) = centre de la case ; side = 'L','R','U','D'."""
    a = dict(R=0, U=90, L=180, D=270)[side]
    def f():
        box(.43, 0, .02, .13, .62, .3, mat("green" if out else "amber", .4), .03)
        box(.455, 0, .06, .1, .46, .2, mat("black", .8), .01)
        if out: poly([(.33, -.13), (.33, .13), (.47, 0)], .315, .025, mat("white", .4), .004)
        else: poly([(.47, -.12), (.47, .12), (.34, 0)], .315, .025, mat("navy", .4), .004)
    group(new_objs(f), x, y, rz=a)

def one(col, bh=.3):
    base(1, 1, col, bh); mouth(0, 0, "R", True)
    for s in "LUD": mouth(0, 0, s)

# --- Machines 1x1 ---------------------------------------------------------------
def smelter(t):      # Fonderie : canettes -> aluminium
    one("red", .34)
    cyl(0, 0, .38, .3, .13, mat("steel", .4, .4)); cyl(0, 0, .43, .25, .085, mat("orange", .4, glow=1.5 + .5 * S(PI2 * t)))
    for i in range(5):
        a = i * 1.257 + .3; k = (t + i * .2) % 1; r = .035 + .035 * S(math.pi * k)
        ball(.15 * C(a), .15 * S(a), .515, r, mat("yellow", .3, glow=1.8), (1, 1, .5), 2)
    torus(0, 0, .515, .275, .03, mat("dark", .4, .3))

def shredder(t):     # Broyeur : bouteilles -> granulés
    one("blue", .34); box(0, 0, .38, .64, .6, .13, mat("dblue", .45), .04); box(0, 0, .42, .54, .5, .1, mat("black", .8), .02)
    for s in (-1, 1):
        def roll():
            cyl(0, 0, -.25, .085, .5, mat("steel", .35, .5), n=20)
            for k in range(6):
                for q in range(3):
                    a = PI2 * (k / 6 + q * .055 + s * t / 3)
                    box(.1 * C(a), .1 * S(a), -.2 + q * .15, .06, .06, .1, mat("yellow", .4), .01, rot=(0, 0, math.degrees(a)))
        group(new_objs(roll), s * .125, 0, .49, rx=90)

def pulper(t):       # Pulpeur : cartons -> papier
    one("brown", .32); cyl(0, 0, .36, .31, .15, mat("kraft", .5)); cyl(0, 0, .42, .265, .095, mat("cream", .5))
    for k in range(4):
        g = new_objs(lambda: box(.115, 0, .5, .21, .055, .05, mat("dgreen", .4), .015)); group(g, rz=k * 90 + 90 * t)
    cyl(0, 0, .5, .065, .09, mat("alu", .3, .6)); torus(0, 0, .51, .285, .028, mat("brown", .5))
    ball(.2 * C(PI2 * t / 4 + .8), .2 * S(PI2 * t / 4 + .8), .515, .025, mat("white", .4), sub=2)

def furnace(t):      # Four verrier : bocaux -> verre
    one("teal", .34); p = .5 + .5 * S(PI2 * t)
    box(0, 0, .38, .58, .58, .1, mat("dgreen", .45), .05)
    ball(0, 0, .46, .245, mat("glass", .12, glow=.35 + .5 * p), (1, 1, .8)); torus(0, 0, .48, .25, .035, mat("alu", .3, .6))
    for k in range(4):
        a = PI2 * k / 4 + .785; cyl(.3 * C(a), .3 * S(a), .42, .045, .1 + .06 * S(PI2 * (t + k / 4)), mat("orange", .4, glow=.5))

# --- Machines à ports --------------------------------------------------------------
def arm(x, y, z, a, L, col, tool="alu"):
    """Bras articulé vu de dessus : pivot, bras, pince. a en degrés."""
    def f():
        cyl(0, 0, 0, .13, .16, mat("navy", .4)); cyl(0, 0, .16, .09, .06, mat("amber", .4))
        box(L / 2, 0, .15, L, .1, .09, mat(col, .4), .03); cyl(L, 0, .1, .075, .16, mat("navy", .4))
        for s in (-1, 1): box(L + .1, s * .05, .08, .13, .03, .1, mat(tool, .3, .6), .008)
    group(new_objs(f), x, y, z, rz=a)

def flask_asm(t):    # Assembleur de gourdes (2x2)
    base(2, 2, "teal", .3); mouth(-.5, .5, "L"); mouth(-.5, -.5, "L"); mouth(.5, .5, "R", True)
    cyl(0, 0, .35, .52, .07, mat("dgreen", .4)); torus(0, 0, .42, .5, .03, mat("alu", .3, .6))
    for k in range(4):
        a = PI2 * (k / 4 + t / 4); cyl(.32 * C(a), .32 * S(a), .42, .11, .16, mat("green", .35)); cyl(.32 * C(a), .32 * S(a), .58, .07, .06, mat("alu", .3, .6))
    cyl(0, 0, .42, .1, .3 + .08 * S(PI2 * t), mat("amber", .4)); box(.5, -.55, .37, .5, .34, .12, mat("cream", .5), .04)
    box(.44, -.55, .485, .24, .2, .015, mat("glass", .2, glow=.4), .01); cyl(.67, -.5, .48, .03, .03, mat("red", .4, glow=.6 if t < .5 else 0)); cyl(.67, -.6, .48, .03, .03, mat("green", .4, glow=.6 if t >= .5 else 0))

def binder(t):       # Relieuse de cahiers (2x2)
    base(2, 2, "purple", .3); mouth(-.5, .5, "L"); mouth(-.5, -.5, "D"); mouth(.5, .5, "R", True)
    box(0, .1, .36, 1.2, .8, .05, mat("dark", .5), .03)
    def roll():
        cyl(0, 0, -.33, .19, .66, mat("cream", .7)); cyl(0, 0, -.38, .06, .76, mat("steel", .4))
        for k in range(2): box(.19 * C(math.pi * (t + k)), .19 * S(math.pi * (t + k)), -.33, .02, .06, .66, mat("green", .5), .004, rot=(0, 0, 180 * t))
    group(new_objs(roll), -.34, .1, .56, rx=90)
    z = .5 + .13 * S(math.pi * t) ** 2; box(.3, .1, .41, .42, .54, .06, mat("purple", .5), .02)
    box(.3, .1, z, .5, .6, .09, mat("alu", .35, .4), .03); cyl(.3, .1, z + .09, .09, .14, mat("amber", .4))
    for s in (-1, 1): cyl(.3, .1 + s * .37, .36, .05, .42, mat("steel", .35, .5))
    gear(.45, -.6, .37, .24, .07, mat("amber", .4), 8, 45 * t); gear(.05, -.62, .37, .17, .07, mat("alu", .3, .5), 8, 22 - 45 * t)

def lamp_asm(t):     # Assembleur de lampes (2x2)
    base(2, 2, "amber", .3); mouth(-.5, .5, "U"); mouth(-.5, -.5, "L"); mouth(.5, -.5, "R", True)
    p = .5 + .5 * S(PI2 * t); cyl(.02, .02, .36, .42, .1, mat("dark", .4))
    for k in range(5): torus(.02, .02, .47 + k * .035, .33 - k * .035, .025, mat("copper", .3, .5))
    ball(.02, .02, .72, .2, mat("yellow", .2, glow=.5 + 1.6 * p))
    arm(.58, .55, .36, 205 + 22 * S(PI2 * t), .42, "cream"); box(.05, -.62, .37, .62, .2, .1, mat("cream", .5), .03)
    for k in range(3): cyl(-.12 + k * .17, -.62, .46, .04, .03, mat(["red", "green", "blue"][k], .4, glow=.9 if int(t * 3) == k else 0))

def robot_asm(t):    # Atelier de robots (3x2)
    base(3, 2, "orange", .3); mouth(-1, .5, "L"); mouth(-1, -.5, "L"); mouth(0, -.5, "D"); mouth(1, .5, "R", True)
    cyl(0, .08, .36, .5, .08, mat("dark", .4)); torus(0, .08, .44, .48, .03, mat("yellow", .4))
    def rb():
        box(0, 0, .2, .3, .22, .16, mat("alu", .3, .3), .04); box(0, 0, .37, .36, .26, .2, mat("blue", .35), .06); box(0, -.133, .42, .26, .02, .1, mat("dark", .2), .02)
        for s in (-1, 1): ball(s * .06, -.145, .47, .026, mat("#7dfcff", .2, glow=2)); box(s * .2, 0, .2, .06, .1, .16, mat("copper", .3, .4), .02)
        cyl(0, 0, .57, .012, .08, "steel"); ball(0, 0, .67, .035, mat("red", .3, glow=.8))
    group(new_objs(rb), 0, .08, .26, rz=12 * S(PI2 * t))
    arm(-.92, .1, .36, 4 + 16 * S(PI2 * t), .46, "cream"); arm(.86, -.3, .36, 158 + 16 * C(PI2 * t), .46, "cream")
    gear(.95, -.68, .37, .18, .07, mat("alu", .3, .5), 8, 45 * t)

def saw(x, y, z, r, t, col="alu"):
    pts = []
    for i in range(24):
        a = PI2 * (i / 24 + t / 3); rr = r if i % 2 == 0 else r * .82; pts.append((x + rr * C(a), y + rr * S(a)))
    poly(pts, z, .03, mat(col, .25, .6), .003); cyl(x, y, z + .03, r * .3, .05, mat("red", .4))
    for k in range(3): cyl(x + r * .55 * C(PI2 * (k / 3 + t / 3)), y + r * .55 * S(PI2 * (k / 3 + t / 3)), z + .026, r * .1, .008, mat("dark"))

def phone_dis(t):    # Démonteur de téléphones (1x2)
    base(1, 2, "pink", .3); mouth(0, .5, "L"); mouth(0, .5, "R", True); mouth(0, -.5, "R", True)
    box(-.02, 0, .36, .5, 1.5, .05, mat("dark", .5), .04); saw(-.02, .4, .5, .25, t); saw(-.02, -.12, .46, .2, 1 - t)
    box(-.02, -.58, .4, .34, .3, .1, mat("cream", .5), .03); box(-.02, -.56, .5, .22, .14, .012, mat("glass", .2, glow=.5), .01)

def screen_dis(t):   # Démonteur d'écrans (2x2)
    base(2, 2, "dblue", .3, "black"); mouth(-.5, .5, "L"); mouth(.5, .5, "R", True); mouth(.5, -.5, "R", True)
    cyl(-.05, 0, .35, .56, .06, mat("dark", .5)); saw(-.05, 0, .46, .4, t); torus(-.05, 0, .41, .54, .03, mat("yellow", .4))
    arm(-.35, -.66, .36, 45 + 18 * S(PI2 * t), .38, "amber"); box(.42, -.68, .37, .4, .2, .1, mat("cream", .5), .03)
    for k in range(3): cyl(.3 + k * .12, -.68, .46, .03, .03, mat("red", .4, glow=1 if int(t * 3) == k else 0))

# --- Logistique ----------------------------------------------------------------------
def connectors(t=0):
    """Socle commun des petits bâtiments : quatre départs de convoyeur, avec les mêmes profils que `belt`.
    Il est affiché dans la couche des tapis, sous le bâtiment : les rails se suivent donc sans coupure."""
    e = .008; rail = lambda s: rounded(s * .36, .14, .03, .145, .035)
    for a in range(0, 360, 90):
        path = lambda L, y: (L, y)
        o = [sweep([(-.4, 0), (.4, 0), (.4, .05), (-.4, .05)], 0, .5 + e, path, ("navy", .6)), sweep([(-.29, .05), (.29, .05), (.29, .09), (-.29, .09)], 0, .5 + e, path, ("belt", .75))]
        for s in (-1, 1):
            o.append(sweep(rail(s), .29, .5 + e, path, ("amber", .4)))
            o.append(sweep([(s * .36 - .028, .14), (s * .36 + .028, .14), (s * .36 + .028, .152), (s * .36 - .028, .152)], .332, .5 + e, path, ("yellow", .4)))
            o.append(sweep(rail(s), .5 + e, 1.4, path, ("amber", .4), True))          # voisin : ombre seulement
        group(o, rz=a)
    for x in (-.36, .36):
        for y in (-.36, .36): box(x, y, .06, .14, .14, .0852, mat("amber", .4), .02); cyl(x, y, .144, .03, .016, mat("navy", .4), n=16)
def hood(a, col, r=.36, h=.2):
    """Tunnel entre les rails, du corps du bâtiment jusqu'au bord de la case ; bouche sombre au bout."""
    L = .5 - r
    group(new_objs(lambda: (box(r + L / 2, 0, .09, L, .56, h - .09, mat(col, .42), .02), box(.485, 0, .092, .034, .44, h - .125, mat("black", .8), .004))), rz=a)
def tag(a, p, z, col="white"): group(new_objs(lambda: poly(p, z, .02, mat(col, .4), .004)), rz=a)

def splitter(t):     # Séparateur
    for a in range(0, 360, 90): hood(a, "dgreen"); tag(a, [(.25, -.12), (.25, .12), (.38, 0)], .245)
    box(0, 0, .05, .8, .8, .19, mat("green", .42), .07); cyl(0, 0, .22, .22, .05, mat("dgreen", .4))
    g = new_objs(lambda: (box(0, 0, .27, .34, .07, .05, mat("yellow", .4), .02), box(0, 0, .27, .07, .34, .05, mat("yellow", .4), .02))); group(g, rz=180 * t)

def junction(t):     # Croisement
    for a in range(0, 360, 90): hood(a, "steel", .24, .19)
    box(0, 0, .05, .58, .58, .24, mat("#74859c", .42), .06); box(0, 0, .28, .4, .13, .03, mat("cream", .5), .02); box(0, 0, .285, .13, .4, .03, mat("cream", .5), .02)

def sorter(t):       # Trieur
    IN, OUT = [(.38, -.11), (.38, .11), (.26, 0)], [(.27, -.11), (.27, .11), (.39, 0)]
    for a, c in ((0, "green"), (90, "steel"), (270, "steel"), (180, "amber")): hood(a, c); tag(a, IN if a == 180 else OUT, .255)
    box(0, 0, .05, .82, .82, .2, mat("purple", .42), .07)
    cyl(0, 0, .24, .3, .06, mat("navy", .4)); cyl(0, 0, .29, .25, .02, mat("cream", .5))
    a = PI2 * t; ball(.275 * C(a), .275 * S(a), .31, .035, mat("#7dfcff", .2, glow=2.5), sub=2)

def dock(t):         # Entrée du niveau (benne de déchets)
    box(-.06, 0, 0, .84, .92, .1, mat("navy", .5), .04); box(-.1, 0, .08, .74, .8, .34, mat("green", .42), .06)
    box(-.1, 0, .36, .6, .66, .09, mat("dgreen", .5), .03); box(-.1, 0, .4, .5, .56, .07, mat("black", .8), .02)
    box(.36, 0, .02, .26, .62, .26, mat("dgreen", .4), .03); box(.41, 0, .05, .2, .46, .18, mat("black", .8), .01)
    poly([(.29, -.11), (.29, .11), (.42, 0)], .28, .02, mat("white", .4), .004)

def bin_(t):         # Sortie du niveau (caisse d'expédition) : l'objet arrive par la GAUCHE
    box(.06, 0, 0, .84, .92, .1, mat("navy", .5), .04); box(.1, 0, .08, .74, .8, .34, mat("amber", .42), .06)
    box(.1, 0, .36, .6, .66, .09, mat("brown", .5), .03); box(.1, 0, .4, .5, .56, .07, mat("black", .8), .02)
    box(-.36, 0, .02, .26, .62, .26, mat("brown", .4), .03); box(-.41, 0, .05, .2, .46, .18, mat("black", .8), .01)
    poly([(-.42, -.11), (-.42, .11), (-.29, 0)], .28, .02, mat("white", .4), .004)

# --- Convoyeurs --------------------------------------------------------------------------
# Droit et virage sortent de la MÊME fonction (`belt`) : un profil balayé le long d'un
# chemin. L'éclairage est donc identique de part et d'autre d'un raccord.
ARC = math.pi / 4                 # longueur réelle du virage (quart de cercle de rayon 0,5)

def path_arc(L, y):
    """Virage : entre par la GAUCHE, sort par le HAUT ; prolongé en ligne droite aux deux bouts."""
    if L < 0: return (-.5 + L, y * -1)
    if L > ARC: return (y, .5 + L - ARC)
    a = -math.pi / 2 + L / .5; return (-.5 + (.5 + y) * C(a), .5 + (.5 + y) * S(a))
def sweep(profile, L0, L1, path, m, hidden=False):
    """Balaye un profil fermé [(y, z)...] le long du chemin. hidden : invisible, mais projette ses ombres."""
    n = max(1, round((L1 - L0) * 60)); k = len(profile); v = []; f = []
    for i in range(n + 1):
        L = L0 + (L1 - L0) * i / n
        for y, z in profile: p = path(L, y); v.append((p[0], p[1], z))
    for i in range(n):
        for j in range(k): f.append((i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j))
    f += [tuple(range(k)), tuple(range(n * k, n * k + k))]
    import bmesh
    me = bpy.data.meshes.new("sweep"); me.from_pydata(v, [], f)
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    me.set_sharp_from_angle(angle=math.radians(28)); o = bpy.data.objects.new("sweep", me); bpy.context.collection.objects.link(o)
    me.materials.append(mat(*m)); me.materials.append(mat(m[0], .9, glow=.75))      # extrémités claires : pas de trait noir au raccord
    for p in list(me.polygons)[-2:]: p.material_index = 1; p.use_smooth = False
    o.visible_camera = not hidden; return o

def rounded(y, w, z0, z1, r):
    """Profil rectangulaire aux deux coins du haut arrondis."""
    pts = [(y - w / 2, z0), (y + w / 2, z0)]
    for i in range(5): a = math.pi / 2 * i / 4; pts.append((y + w / 2 - r + r * C(a), z1 - r + r * S(a)))
    for i in range(5): a = math.pi / 2 * (1 + i / 4); pts.append((y - w / 2 + r + r * C(a), z1 - r + r * S(a)))
    return pts

def belt(t, turn=False, x0=-.5, length=1.0):
    """Convoyeur d'une case (ou ligne droite de longueur `length` commençant en x0)."""
    path = path_arc if turn else (lambda L, y: (L + x0, y)); T = ARC if turn else length; e = .008
    parts = [([(-.4, 0), (.4, 0), (.4, .05), (-.4, .05)], ("navy", .6)), ([(-.29, .05), (.29, .05), (.29, .09), (-.29, .09)], ("belt", .75))]
    for s in (-1, 1):
        parts.append((rounded(s * .36, .14, .03, .145, .035), ("amber", .4)))
        parts.append(([(s * .36 - .028, .14), (s * .36 + .028, .14), (s * .36 + .028, .152), (s * .36 - .028, .152)], ("yellow", .4)))
    for prof, m in parts:
        sweep(prof, -e, T + e, path, m)
        sweep(prof, -.9, -e, path, m, True); sweep(prof, T + e, T + .9, path, m, True)      # voisins : ombres seulement
    for k in ((.25, .75) if turn else [(i * .5 + .25) / T for i in range(int(T * 2))]):
        for s in (-1, 1):
            if turn and s < 0: continue        # rail intérieur trop court
            x, y = path(k * T, s * .36); cyl(x, y, .152, .03, .012, mat("navy", .4), n=16)
            x, y = path(k * T, s * .435); a = math.degrees(k * T / .5) if turn else 0
            box(x, y, .015, .16, .05, .07, mat("dblue", .4), .015, rot=(0, 0, a))
    for q in range(-2, math.ceil(4 * (1 if turn else T)) + 2):                     # chevrons : période 0,25 en avancement logique
        s = q * .25 + .25 * t + REF; chevron(s if not turn or s < 0 else s * T if s < 1 else T + s - 1, T, path, turn, e)      # virage : espacement régulier

REF = .07             # centre du chevron, derrière sa pointe
def chevron(L, T, path, turn, e):
    """Chevron plat et RIGIDE : il tourne d'un bloc dans les virages, sans se déformer."""
    if not -.2 < L < T + .2: return
    if not turn or L <= 0 or L >= T: ang = math.pi / 2 if turn and L >= T else 0.
    else: ang = math.pi / 2 * min(max((L - .06) / (T - .12), 0), 1)               # droit près des bords : raccord avec la case voisine
    cx, cy = path(L, 0); ca, sa = math.cos(ang), math.sin(ang); xa, xb = path(0, 0)[0] - e, path(T, 0)
    for s in (-1, 1):                    # deux bras, coupés net au bord de la case
        P = [(cx + u * ca - v * sa, cy + u * sa + v * ca) for u, v in ((.07, 0), (-.03, s * .19), (-.085, s * .19), (.015, 0))]
        P = clip(P, lambda p: p[0] - xa); P = clip(P, (lambda p: xb[1] + e - p[1]) if turn else (lambda p: xb[0] + e - p[0]))
        if len(P) < 3: continue
        me = bpy.data.meshes.new("chevron"); me.from_pydata([(x, y, .0925) for x, y in P], [], [tuple(range(len(P)))]); me.materials.append(mat("belt2", .6))
        bpy.context.collection.objects.link(bpy.data.objects.new("chevron", me))
def clip(P, f):
    """Garde la partie du polygone où f >= 0."""
    R = []
    for i, p in enumerate(P):
        q = P[(i + 1) % len(P)]; a, b = f(p), f(q)
        if a >= 0: R.append(p)
        if a * b < 0: k = a / (a - b); R.append((p[0] + k * (q[0] - p[0]), p[1] + k * (q[1] - p[1])))
    return R

# --- Électronique et véhicules --------------------------------------------------------
def ports(w, h, ins, outs):
    """Bouches et goulottes à partir des ports du jeu : [(colonne, ligne, côté)], ligne 0 en haut."""
    for lst, out in ((ins, False), (outs, True)):
        for c, l, s in lst: mouth(c - (w - 1) / 2, (h - 1) / 2 - l, s, out)
def lights(x, y, z, t, n=3, dx=.14):
    for k in range(n): cyl(x + k * dx, y, z, .035, .03, mat(["red", "yellow", "green", "blue"][k % 4], .4, glow=1.0 if int(t * n) == k else 0))
def desk(x, y, z, w=.5, d=.3, rz=0):
    """Pupitre : écran et boutons."""
    group(new_objs(lambda: (box(0, 0, 0, w, d, .11, mat("cream", .5), .035), box(-w * .12, .02, .105, w * .5, d * .6, .015, mat("glass", .2, glow=.45), .01), cyl(w * .32, 0, .105, .032, .03, mat("red", .4)))), x, y, z, rz=rz)
def tyre(x, y, z, r, t, rim="alu", h=.11):
    """Roue posée à plat, qui tourne d'un cinquième de tour par boucle."""
    cyl(x, y, z, r, h, mat("rubber", .7), bev=.03); cyl(x, y, z + h * .6, r * .66, h * .55, mat(rim, .35), bev=.012)
    for k in range(5): a = PI2 * (k + t) / 5; box(x + r * .34 * C(a), y + r * .34 * S(a), z + h, r * .5, r * .15, .03, mat("white", .4), .008, rot=(0, 0, math.degrees(a)))
    cyl(x, y, z + h, r * .2, .05, mat("red", .4))

def vulcanizer(t):   # Vulcaniseur : pneus -> caoutchouc
    one("steel", .34); cyl(0, 0, .38, .31, .12, mat("dark", .5)); torus(0, 0, .5, .245, .06, mat("rubber", .7))
    for k in range(10): a = PI2 * (k + t) / 10; box(.245 * C(a), .245 * S(a), .53, .14, .03, .04, mat("belt2", .6), .006, rot=(0, 0, math.degrees(a)))
    cyl(0, 0, .46, .13, .1 + .05 * S(PI2 * t) ** 2, mat("pink", .4)); cyl(0, 0, .56 + .05 * S(PI2 * t) ** 2, .06, .03, mat("cream", .4))

def steelworks(t):   # Aciérie : ferraille -> acier
    one("dblue", .34); box(0, 0, .38, .6, .6, .1, mat("dark", .5), .05); p = .5 + .5 * S(PI2 * t)
    box(0, 0, .43, .5, .24, .07, mat("orange", .3, glow=1.0 + .9 * p), .02)
    z = .5 + .09 * S(math.pi * t) ** 2
    for s in (-1, 1): box(s * .17, 0, z, .17, .4, .12, mat("alu", .35, .4), .03); box(s * .17, 0, z + .11, .08, .3, .02, mat("amber", .4), .006)
    for s in (-1, 1): cyl(0, s * .26, .42, .04, .16, mat("steel", .4))

def extractor(t):    # Extracteur : batteries usées -> lithium
    one("purple", .34); cyl(0, 0, .38, .32, .08, mat("dark", .5)); torus(0, 0, .46, .29, .03, mat("alu", .3, .5))
    cyl(0, 0, .44, .24, .05, mat("#cdb6fb", .2, glow=.25 + .25 * S(PI2 * t) ** 2))
    for k in range(6):
        a = PI2 * k / 6; q = (t + k / 6) % 1; h = .06 + .16 * S(math.pi * q); cyl(.15 * C(a), .15 * S(a), .47, .055, h, mat("#e6d9ff", .2, glow=.3), r2=.012, n=6, bev=.004)
    cyl(0, 0, .47, .06, .12, mat("purple", .4))

def pc_dis(t):       # Démonteur d'ordinateurs (2x2)
    base(2, 2, "green", .3); ports(2, 2, [(0, 0, "L")], [(1, 0, "R"), (1, 1, "R"), (0, 1, "D")])
    box(0, .06, .36, 1.16, 1.0, .06, mat("dark", .5), .04); box(0, .06, .42, .66, .46, .05, mat("#54698a", .45), .03); box(0, .06, .465, .5, .32, .02, mat("teal", .4), .01)
    y = .06 + .34 * S(PI2 * t)
    for s in (-1, 1): box(s * .52, .06, .42, .06, 1.0, .1, mat("alu", .35, .4), .015)
    box(0, y, .6, 1.12, .13, .09, mat("amber", .4), .03); x = .3 * C(PI2 * t); box(x, y, .56, .2, .2, .19, mat("navy", .4), .03); cyl(x, y, .5, .04, .08, mat("red", .3, glow=1.6)); cyl(x, y, .75, .055, .03, mat("yellow", .4))
    desk(.42, -.72, .37, .46, .24)

def battery_asm(t):  # Assembleur de batteries (2x1)
    base(2, 1, "yellow", .3, "black"); ports(2, 1, [(0, 0, "L"), (1, 0, "U")], [(1, 0, "R")])
    box(-.08, -.02, .37, 1.3, .5, .05, mat("dark", .5), .04)
    for k in range(3): x = -.5 + k * .4; box(x, -.02, .42, .26, .34, .16, mat("green", .4), .03); box(x, -.02, .57, .28, .36, .03, mat("navy", .45), .012)
    x = -.1 + .4 * C(PI2 * t); z = .72 - .06 * S(PI2 * 2 * t)
    box(-.1, -.02, .86, 1.24, .1, .06, mat("alu", .35, .4), .02); box(x, -.02, z, .2, .26, .16, mat("red", .42), .035)
    for s in (-1, 1): cyl(x + s * .055, -.02, z - .08, .025, .09, mat("copper", .35)); box(-.1 + s * .64, -.02, .37, .07, .12, .52, mat("steel", .4), .02)

def speaker_asm(t):  # Assembleur d'enceintes (2x2)
    base(2, 2, "orange", .3); ports(2, 2, [(0, 0, "L"), (0, 1, "L"), (1, 1, "D")], [(1, 0, "R")])
    cyl(-.05, .05, .35, .55, .07, mat("dark", .5)); torus(-.05, .05, .42, .52, .03, mat("yellow", .4)); q = S(PI2 * t)
    cyl(-.05, .05, .42, .4, .05, mat("alu", .35)); cyl(-.05, .05, .45, .34, .06 + .03 * q, mat("navy", .5), r2=.26); ball(-.05, .05, .52 + .05 * q, .15, mat("amber", .4), (1, 1, .6))
    for k in range(6): a = PI2 * (k + t) / 6; cyl(-.05 + .46 * C(a), .05 + .46 * S(a), .44, .035, .05, mat("teal", .4))
    desk(-.42, -.72, .37, .44, .22); lights(.52, .72, .37, t, 3, .13)

def tablet_asm(t):   # Assembleur de tablettes (3x2)
    base(3, 2, "blue", .3); ports(3, 2, [(0, 0, "L"), (0, 1, "L"), (1, 0, "U")], [(2, 1, "R")])
    box(-.1, -.1, .36, 1.7, .9, .06, mat("dark", .5), .05); box(-.1, -.1, .42, .62, .74, .07, mat("navy", .4), .04); box(-.1, -.08, .485, .5, .56, .014, mat("#5cc8f2", .25, glow=.35 + .35 * S(PI2 * t)), .02)
    for i, c in enumerate(["amber", "green", "red", "purple", "yellow", "cream"]): box(-.24 + (i % 3) * .14, .04 - (i // 3) * .15, .497, .09, .09, .014, mat(c, .4), .02)
    arm(-.78, -.1, .36, 14 * S(PI2 * t) + 2, .42, "cream"); arm(.6, -.1, .36, 180 + 14 * C(PI2 * t), .42, "cream")
    desk(1.05, .62, .37, .5, .3); lights(-.7, -.76, .37, t, 3); gear(1.08, -.08, .37, .2, .07, mat("amber", .4), 8, 45 * t)

def wheel_asm(t):    # Assembleur de roues (2x2)
    base(2, 2, "dgreen", .3); ports(2, 2, [(0, 0, "L"), (1, 1, "D")], [(1, 0, "R")])
    cyl(-.06, .04, .35, .56, .06, mat("dark", .5)); torus(-.06, .04, .41, .55, .025, mat("yellow", .4)); tyre(-.06, .04, .42, .44, t, h=.16)
    arm(.62, .64, .36, 222 + 10 * S(PI2 * t), .34, "amber"); desk(-.46, -.72, .37, .44, .22)

def motor_asm(t):    # Assembleur de moteurs (2x2)
    base(2, 2, "red", .3); ports(2, 2, [(0, 0, "L"), (1, 0, "U")], [(1, 1, "R")])
    box(-.06, -.02, .36, 1.2, .84, .06, mat("dark", .5), .05)
    def rotor():
        cyl(0, 0, -.42, .06, .92, mat("alu", .3, .4)); cyl(0, 0, -.27, .24, .5, mat("copper", .4), bev=.03)
        for k in range(6): a = PI2 * (k + t) / 6; box(.24 * C(a), .24 * S(a), -.25, .06, .05, .46, mat("blue", .4), .012, rot=(0, 0, math.degrees(a)))
        cyl(0, 0, .26, .17, .06, mat("cream", .4))
    group(new_objs(rotor), -.06, 0, .66, ry=90)
    for s in (-1, 1): box(-.06 + s * .42, 0, .42, .1, .3, .3, mat("navy", .45), .035)
    gear(.6, -.02, .37, .2, .08, mat("amber", .4), 8, 45 * t); desk(-.4, -.72, .37, .46, .22); lights(.2, -.74, .37, t)

def bike_asm(t):     # Atelier de vélos (3x2)
    base(3, 2, "purple", .3); ports(3, 2, [(0, 0, "L"), (0, 1, "L")], [(2, 0, "R")])
    box(0, 0, .36, 2.0, 1.0, .06, mat("dark", .5), .05); m = mat("red", .4)
    tyre(-.55, -.04, .42, .34, t, h=.08); tyre(.55, -.04, .42, .34, t, h=.08)
    def bar(a, b, r=.045): dx, dy = b[0] - a[0], b[1] - a[1]; box((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, .52, math.hypot(dx, dy) + .05, r * 2, .08, m, .025, rot=(0, 0, math.degrees(math.atan2(dy, dx))))
    for a, b in (((-.55, -.04), (-.2, .3)), ((-.2, .3), (.36, .3)), ((-.2, .3), (-.04, -.06)), ((-.04, -.06), (.36, .3)), ((-.55, -.04), (-.04, -.06)), ((.36, .3), (.55, -.04))): bar(a, b)
    box(-.24, .4, .54, .24, .1, .06, mat("navy", .5), .02); box(.4, .42, .54, .08, .26, .06, mat("navy", .5), .02)
    arm(-1.05, .1, .36, 6 + 14 * S(PI2 * t), .4, "cream"); arm(1.1, -.3, .36, 162 + 14 * C(PI2 * t), .4, "cream"); lights(-.2, -.76, .37, t, 4)

def scooter_asm(t):  # Atelier de trottinettes (3x3)
    base(3, 3, "teal", .32); ports(3, 3, [(0, 0, "L"), (0, 2, "L"), (1, 0, "U"), (1, 2, "D")], [(2, 1, "R")])
    cyl(0, 0, .37, 1.0, .07, mat("dark", .5)); torus(0, 0, .44, .97, .035, mat("yellow", .4)); torus(0, 0, .44, .62, .02, mat("belt2", .5))
    def sc():
        box(0, 0, .06, 1.0, .3, .12, mat("orange", .4), .05); box(-.04, 0, .175, .7, .22, .02, mat("navy", .6), .02); box(.52, 0, .08, .12, .16, .3, mat("alu", .35), .04); box(.56, 0, .36, .1, .62, .08, mat("navy", .45), .035)
    group(new_objs(sc), 0, 0, .44, rz=6 * S(PI2 * t)); tyre(-.62, 0, .46, .19, t, h=.1); tyre(.72, 0, .46, .19, t, h=.1)
    for a0, ph in ((45, 0), (135, .25), (225, .5), (315, .75)):
        a = math.radians(a0); arm(1.13 * C(a), 1.13 * S(a), .38, a0 + 180 + 14 * S(PI2 * (t + ph)), .44, "cream")
    desk(-1.02, 0, .39, .3, .5, 0); lights(-.2, 1.2, .39, t, 4)

def car_asm(t):      # Atelier de voitures (4x4)
    base(4, 4, "yellow", .32, "black"); ports(4, 4, [(0, 0, "L"), (0, 3, "L"), (1, 0, "U"), (2, 0, "U"), (2, 3, "D")], [(3, 1, "R")])
    box(0, 0, .37, 3.0, 1.9, .07, mat("dark", .5), .1)
    for s in (-1, 1): box(0, s * .86, .43, 2.9, .07, .05, mat("amber", .4), .015)
    def body():
        box(0, 0, .16, 2.0, 1.02, .34, mat("red", .38), .15); box(-.14, 0, .48, 1.06, .86, .3, mat("#5cc8f2", .2, glow=.1), .12); box(-.14, 0, .74, .8, .74, .07, mat("red", .38), .035)
        for s in (-1, 1): ball(.97, s * .32, .36, .1, mat("white", .3, glow=.8)); box(-.98, s * .32, .3, .06, .2, .12, mat("navy", .4), .02); box(.35, s * .5, .3, .3, .04, .08, mat("cream", .4), .015)
        for x in (-.62, .62):
            for s in (-1, 1): cyl(x, s * .52, .1, .24, .16, mat("rubber", .7), rot=(90, 0, 0), bev=.04); cyl(x, s * .6, .2, .13, .05, mat("alu", .35), rot=(90, 0, 0), bev=.01)
    body_o = new_objs(body); group(body_o, 0, 0, .42)
    for x, y, a0, ph in ((-1.35, 1.12, -50, 0), (1.35, 1.12, 230, .25), (-1.35, -1.12, 50, .5), (1.35, -1.12, 130, .75)): arm(x, y, .39, a0 + 13 * S(PI2 * (t + ph)), .62, "cream")
    x = -.14 + .62 * C(PI2 * t)
    box(x, 0, 1.02, .16, 1.9, .09, mat("amber", .4), .03); box(x, .3 * S(PI2 * t), .98, .24, .26, .2, mat("navy", .4), .04)
    desk(-.1, -1.55, .39, .7, .3); lights(.5, -1.55, .39, t, 4)

def sorter2(t):      # Trieur double : filtre 1 tout droit, filtre 2 à droite, le reste à gauche
    IN, OUT = [(.4, -.1), (.4, .1), (.31, 0)], [(.32, -.1), (.32, .1), (.41, 0)]
    for a, c in ((0, "green"), (270, "blue"), (90, "steel"), (180, "amber")): hood(a, c); tag(a, IN if a == 180 else OUT, .255)
    box(0, 0, .05, .82, .82, .2, mat("pink", .42), .07)
    cyl(0, 0, .24, .33, .06, mat("navy", .4)); cyl(0, 0, .29, .28, .02, mat("cream", .5))
    for k in (0, .5): a = PI2 * (t + k); ball(.305 * C(a), .305 * S(a), .31, .032, mat("#7dfcff" if k else "yellow", .2, glow=2.2), sub=2)

def warehouse(t):    # Entrepôt : stocke les objets en attente
    for a in range(0, 360, 90): hood(a, "amber" if a else "green", .36, .26); tag(a, [(.49, -.11), (.49, .11), (.37, 0)] if a else [(.37, -.11), (.37, .11), (.49, 0)], .262, "navy" if a else "white")
    box(0, 0, .05, .76, .76, .33, mat("brown", .5), .06)
    box(0, 0, .37, .66, .66, .06, mat("kraft", .5), .03); box(0, 0, .41, .54, .54, .05, mat("dark", .6), .02)
    for x, y, c in ((-.14, .13, "kraft"), (.13, .14, "#dcae76"), (-.12, -.14, "#dcae76"), (.14, -.12, "kraft")): box(x, y, .43, .23, .23, .1, mat(c, .75), .015); box(x, y, .53, .05, .23, .006, mat("cream", .6), .001)

# --- Décor ---------------------------------------------------------------------------------
def floor(v):
    box(0, 0, -.2, 1, 1, .2, mat("concrete", .9), 0); box(0, 0, -.19, .965, .965, .2, mat(["#a3a59c", "#9da097", "#a8aaa1"][v % 3], .9), .012)
    if v == 1:
        for sx in (-1, 1):
            for sy in (-1, 1): cyl(sx * .4, sy * .4, .01, .022, .006, mat("concrete2", .6), n=12)
    if v == 2: box(.12, -.1, .008, .3, .02, .003, mat("concrete2", .9), 0, rot=(0, 0, 24)); box(-.12, .16, .008, .16, .02, .003, mat("concrete2", .9), 0, rot=(0, 0, -30))
def crate(t=0):
    box(0, 0, 0, .84, .84, .5, mat("brown", .8), .02); box(0, 0, .46, .66, .66, .05, mat("kraft", .8), .005)
    for s in (-1, 1): box(0, s * .37, .46, .86, .13, .08, mat("#c08650", .8), .012); box(s * .37, 0, .46, .13, .62, .08, mat("#c08650", .8), .012); box(s * .37, -.425, 0, .13, .03, .5, mat("#c08650", .8), .008)
    box(0, 0, .5, .9, .1, .04, mat("#c08650", .8), .01, rot=(0, 0, 45)); box(0, -.43, .2, .62, .02, .1, mat("#c08650", .8), .008)
def barrels(t=0):
    for x, y, c in ((-.2, .2, "blue"), (.22, .16, "red"), (-.02, -.22, "yellow")):
        cyl(x, y, 0, .2, .52, mat(c, .4)); torus(x, y, .18, .2, .016, mat(c, .4)); torus(x, y, .36, .2, .016, mat(c, .4)); torus(x, y, .52, .18, .02, mat(c, .4)); cyl(x + .08, y + .05, .52, .035, .02, mat("dark", .4))
def bale(t=0):       # balle de déchets compressés
    import random; r = random.Random(7); box(0, 0, 0, .78, .78, .44, mat("steel", .6), .05)
    for i in range(34):
        x, y = r.uniform(-.32, .32), r.uniform(-.32, .32); box(x, y, .4, r.uniform(.1, .22), r.uniform(.08, .16), .08, mat(r.choice(["red", "blue", "green", "alu", "cream", "yellow", "teal"]), .5), .02, rot=(r.uniform(-12, 12), r.uniform(-12, 12), r.uniform(0, 180)))
    for i in range(12): box(r.uniform(-.3, .3), -.385, r.uniform(.05, .32), .16, .05, .1, mat(r.choice(["red", "blue", "green", "alu", "cream"]), .5), .02, rot=(0, r.uniform(-30, 30), 0))
    for x in (-.2, .2): box(x, 0, 0, .045, .84, .52, mat("black", .6), .01)
def plant(t=0):
    import random; r = random.Random(2); cyl(0, 0, 0, .2, .3, mat("cream", .6), r2=.27); cyl(0, 0, .28, .22, .03, mat("brown", .9))
    for i in range(16):
        a = i * 2.4; d = .06 + .018 * i; ball(d * C(a), d * S(a), .42 + .22 * (1 - i / 16), .13, mat(["green", "dgreen", "#6bcf6f"][i % 3], .6), (1.35, .55, .3), 2).rotation_euler = (0, -.4, a)
def rbin(col):
    box(0, 0, 0, .62, .56, .56, mat(col, .45), .07); box(0, .02, .56, .68, .62, .07, mat(col, .4), .03); box(0, -.292, .14, .3, .012, .24, mat("white", .5), .04); box(0, -.1, .6, .34, .1, .045, mat("black", .8), .02)
def pallet(t=0):
    for y in (-.36, -.18, 0, .18, .36): box(0, y, .1, .9, .13, .04, mat("kraft", .85), .008)
    for x in (-.36, 0, .36): box(x, 0, 0, .1, .84, .1, mat("brown", .85), .008)
    for x, y, c in ((-.2, .15, "kraft"), (.2, .13, "#dcae76"), (0, -.2, "kraft")): box(x, y, .14, .36, .32, .28, mat(c, .85), .012); box(x, y, .42, .06, .32, .006, mat("cream", .6), .001)
def cone(t=0):
    box(0, 0, 0, .44, .44, .05, mat("orange", .5), .02); cyl(0, 0, .05, .16, .46, mat("orange", .5), r2=.03); cyl(0, 0, .2, .122, .1, mat("white", .5), r2=.092)

# nom -> (fonction, largeur, hauteur, orientations, images)
MACHINES = dict(smelter=(smelter, 1, 1, 4, 8), shredder=(shredder, 1, 1, 4, 8), pulper=(pulper, 1, 1, 4, 8), furnace=(furnace, 1, 1, 4, 8),
    flask_asm=(flask_asm, 2, 2, 4, 8), binder=(binder, 2, 2, 4, 8), lamp_asm=(lamp_asm, 2, 2, 4, 8), robot_asm=(robot_asm, 3, 2, 4, 8),
    phone_dis=(phone_dis, 1, 2, 4, 8), screen_dis=(screen_dis, 2, 2, 4, 8),
    splitter=(splitter, 1, 1, 1, 8), junction=(junction, 1, 1, 1, 1), sorter=(sorter, 1, 1, 4, 8), vulcanizer=(vulcanizer, 1, 1, 4, 8), steelworks=(steelworks, 1, 1, 4, 8), extractor=(extractor, 1, 1, 4, 8),
    pc_dis=(pc_dis, 2, 2, 4, 8), battery_asm=(battery_asm, 2, 1, 4, 8), speaker_asm=(speaker_asm, 2, 2, 4, 8), tablet_asm=(tablet_asm, 3, 2, 4, 8), wheel_asm=(wheel_asm, 2, 2, 4, 8),
    motor_asm=(motor_asm, 2, 2, 4, 8), bike_asm=(bike_asm, 3, 2, 4, 8), scooter_asm=(scooter_asm, 3, 3, 4, 8), car_asm=(car_asm, 4, 4, 4, 8), sorter2=(sorter2, 1, 1, 4, 8), warehouse=(warehouse, 1, 1, 4, 1),
    dock=(dock, 1, 1, 4, 1), bin=(bin_, 1, 1, 4, 1))
# Zone animée de chaque machine : (x, y, largeur, hauteur) au sol, orientation de base.
ANIM = dict(smelter=(0, 0, .66, .66), shredder=(0, 0, .7, .66), pulper=(0, 0, .66, .66), furnace=(0, 0, .74, .74),
    flask_asm=(0, 0, 1.12, 1.12), binder=(0, -.12, 1.5, 1.5), lamp_asm=(.1, .05, 1.56, 1.4), robot_asm=(0, -.12, 2.4, 1.4),
    phone_dis=(0, .1, .6, 1.2), screen_dis=(-.05, -.18, 1.4, 1.3), splitter=(0, 0, .46, .46), sorter=(0, 0, .64, .64),
    vulcanizer=(0, 0, .66, .66), steelworks=(0, 0, .62, .7), extractor=(0, 0, .66, .66), pc_dis=(0, .08, 1.3, 1.3), battery_asm=(-.1, 0, 1.44, .8), speaker_asm=(.02, .05, 1.36, 1.6),
    tablet_asm=(.05, -.1, 2.5, 1.5), wheel_asm=(.08, .14, 1.5, 1.44), motor_asm=(.06, -.06, 1.66, 1.4), bike_asm=(0, -.05, 2.5, 1.5), scooter_asm=(0, .02, 2.62, 2.62), car_asm=(0, 0, 3.2, 2.9), sorter2=(0, 0, .7, .7))
PROPS = dict(crate=crate, barrels=barrels, bale=bale, plant=plant, pallet=pallet, cone=cone, bin_blue=lambda: rbin("blue"), bin_yellow=lambda: rbin("yellow"), bin_green=lambda: rbin("green"))
