"""kit.py : boîte à outils commune aux modèles Blender de Recyclo.

Conventions :
  - 1 unité Blender = 1 case de la grille.
  - Un modèle est construit orienté vers la DROITE (+X), centré sur son empreinte, posé sur z = 0.
  - La caméra est orthographique, inclinée de TILT degrés. L'image est ensuite étirée
    verticalement pour que le sol garde des cases carrées : on voit donc le dessus
    ET la face avant des machines, sans déformer la grille.
"""
import bpy, math, os
from mathutils import Matrix, Vector
from PIL import Image

TILT = math.radians(28)
PPC = 160            # pixels par case
# --- Palette -----------------------------------------------------------------
P = dict(navy="#1f2a3a", steel="#5d6b7c", light="#c9d3da", cream="#f4ead2", amber="#f5a623",
         yellow="#ffd34e", teal="#1fa38a", green="#4fb95b", dgreen="#23735a", red="#e2553d",
         orange="#ff8a3c", blue="#3c8ddb", dblue="#24588f", brown="#a9713f", kraft="#cf9d63",
         purple="#8a63c9", pink="#ef7fa0", glass="#8fe3dc", copper="#d9793f", alu="#cfd8e0",
         belt="#2e3646", belt2="#7d8aa0", white="#ffffff", black="#12161f", concrete="#83867f",
         concrete2="#8d9088", dark="#2b3340", rubber="#20252e")
_mats = {}

def lin(h):
    h = h.lstrip("#")
    c = [int(h[i:i+2], 16) / 255 for i in (0, 2, 4)]
    return [x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in c]

def mat(name, rough=.5, metal=0.0, glow=0.0, alpha=1.0):
    """Matériau (mis en cache). `name` = clé de la palette ou code hexadécimal."""
    key = (name, rough, metal, glow, alpha)
    if key in _mats: return _mats[key]
    m = bpy.data.materials.new(f"{name}_{len(_mats)}"); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    col = (*lin(P.get(name, name)), 1)
    b.inputs["Base Color"].default_value = col
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if glow:
        b.inputs["Emission Color"].default_value = col
        b.inputs["Emission Strength"].default_value = glow
    if alpha < 1: b.inputs["Alpha"].default_value = alpha
    m.diffuse_color = col
    _mats[key] = m
    return m

def reset():
    """Scène vide (les matériaux sont recréés)."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _mats.clear()

def clear():
    """Supprime les maillages, garde caméra et lumières."""
    for o in list(bpy.data.objects):
        if o.type in {"MESH", "EMPTY", "CURVE", "FONT"}: bpy.data.objects.remove(o, do_unlink=True)
    for blk in (bpy.data.meshes, bpy.data.curves):
        for d in list(blk):
            if d.users == 0: blk.remove(d)

def _fin(o, m, bev, seg, rot, smooth):
    o.data.materials.append(m if not isinstance(m, str) else mat(m))
    if rot: o.rotation_euler = [math.radians(a) for a in rot]
    if bev:
        b = o.modifiers.new("Bevel", "BEVEL"); b.width = bev; b.segments = seg; b.limit_method = "ANGLE"
    if smooth:
        for p in o.data.polygons: p.use_smooth = True
        w = o.modifiers.new("WN", "WEIGHTED_NORMAL"); w.keep_sharp = True
    return o

def box(x, y, z, sx, sy, sz, m, bev=.02, rot=None):
    """Boîte : (x, y) = centre, z = BAS, (sx, sy, sz) = dimensions."""
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, z + sz / 2))
    o = bpy.context.object; o.scale = (sx, sy, sz)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return _fin(o, m, min(bev, sx * .45, sy * .45, sz * .45), 3, rot, True)

def cyl(x, y, z, r, h, m, r2=None, bev=.012, rot=None, n=32):
    """Cylindre (ou cône si r2 est donné) : z = BAS."""
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r, radius2=r if r2 is None else r2, depth=h, location=(x, y, z + h / 2))
    return _fin(bpy.context.object, m, min(bev, h * .4), 2, rot, True)

def ball(x, y, z, r, m, scale=(1, 1, 1), sub=3, flat=False):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub, radius=r, location=(x, y, z))
    o = bpy.context.object; o.scale = scale
    return _fin(o, m, 0, 0, None, not flat)

def torus(x, y, z, R, r, m, rot=None):
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, location=(x, y, z), major_segments=40, minor_segments=12)
    return _fin(bpy.context.object, m, 0, 0, rot, True)

def poly(points, z, h, m, bev=.01):
    """Prisme : contour 2D extrudé de z à z + h."""
    n = len(points)
    v = [(p[0], p[1], z) for p in points] + [(p[0], p[1], z + h) for p in points]
    f = [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
    me = bpy.data.meshes.new("poly"); me.from_pydata(v, [], f); me.update()
    o = bpy.data.objects.new("poly", me); bpy.context.collection.objects.link(o)
    return _fin(o, m, bev, 2, None, False)

def group(objs, x=0, y=0, z=0, rz=0, rx=0, ry=0):
    """Déplace / tourne un ensemble d'objets autour de l'origine."""
    M = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(rz), 4, "Z") @ Matrix.Rotation(math.radians(ry), 4, "Y") @ Matrix.Rotation(math.radians(rx), 4, "X")
    bpy.context.view_layer.update()
    for o in objs: o.matrix_world = M @ o.matrix_world
    return objs

def new_objs(fn, *a, **k):
    """Exécute fn et renvoie les objets qu'elle a créés."""
    before = set(bpy.data.objects); fn(*a, **k)
    return [o for o in bpy.data.objects if o not in before]

def gear(x, y, z, r, h, m, teeth=8, rot=0, hub="navy"):
    pts = []
    for i in range(teeth * 4):
        a = 2 * math.pi * (i + .5) / (teeth * 4) + math.radians(rot)
        rr = r if i % 4 in (0, 1) else r * .78
        pts.append((x + rr * math.cos(a), y + rr * math.sin(a)))
    poly(pts, z, h, m, .008); cyl(x, y, z + h, r * .3, .03, hub)

# --- Rendu ---------------------------------------------------------------------
def studio(samples=24):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"; sc.cycles.device = "CPU"; sc.cycles.samples = samples
    sc.cycles.use_denoising = True; sc.cycles.max_bounces = 3; sc.cycles.denoising_prefilter = 'FAST'; sc.cycles.denoising_quality = 'FAST'; sc.cycles.use_adaptive_sampling = True
    sc.render.film_transparent = True; sc.view_settings.view_transform = "Standard"
    sc.render.use_persistent_data = False
    sc.render.image_settings.file_format = "PNG"; sc.render.image_settings.color_mode = "RGBA"
    w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (.80, .88, 1, 1); bg.inputs[1].default_value = .85
    s = bpy.data.lights.new("Sun", "SUN"); s.energy = 3.1; s.angle = math.radians(12); s.color = (1, .95, .86)
    so = bpy.data.objects.new("Sun", s); sc.collection.objects.link(so)
    so.rotation_euler = (math.radians(-30), math.radians(-30), 0)     # lumière venant du haut-gauche
    c = bpy.data.cameras.new("Cam"); c.type = "ORTHO"; c.sensor_fit = "HORIZONTAL"
    co = bpy.data.objects.new("Cam", c); sc.collection.objects.link(co); sc.camera = co

def shot(path, w, h, cx=0, cy=0, ppc=PPC, shadow=True, stretch=True):
    """Rend la zone de w x h cases centrée sur (cx, cy) ; renvoie une image PIL RGBA."""
    sc = bpy.context.scene; cam = sc.camera
    D = 20
    cam.location = (cx, cy - math.sin(TILT) * D, math.cos(TILT) * D); cam.rotation_euler = (TILT, 0, 0)
    cam.data.ortho_scale = w; cam.data.clip_end = 60
    sc.render.resolution_x = round(w * ppc); sc.render.resolution_y = round(h * ppc * math.cos(TILT)); sc.render.resolution_percentage = 100
    cat = None
    if shadow:
        bpy.ops.mesh.primitive_plane_add(size=30, location=(0, 0, 0)); cat = bpy.context.object; cat.is_shadow_catcher = True
    sc.render.filepath = path; bpy.ops.render.render(write_still=True)
    if cat: bpy.data.objects.remove(cat, do_unlink=True)
    im = Image.open(path).convert("RGBA")
    if stretch: im = im.resize((round(w * ppc), round(h * ppc)), Image.LANCZOS)
    if shadow:       # retire le voile presque transparent laissé par le récepteur d'ombre
        im.putalpha(im.getchannel("A").point(lambda a: max(0, min(255, int((a - 14) * 255 / 241)))))
    im.save(path); return im

def rotate_all(deg):
    """Tourne tout le modèle autour de Z (les lumières ne bougent pas)."""
    bpy.context.view_layer.update()
    M = Matrix.Rotation(math.radians(deg), 4, "Z")
    for o in bpy.data.objects:
        if o.type in {"MESH", "FONT"} and o.parent is None: o.matrix_world = M @ o.matrix_world
