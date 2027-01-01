"""The painted world map of the warp crystal (assets/ui/world_map/world_map.webp, ui/world_map_view.gd).

A diorama of the whole travel order (data/map_plan.gd) modelled by this script alone: one
coast from the village to the underworld, each map's landmark on it and the trail from one to
the next. Blender's Python module renders it once; the game shows the finished picture.

    pip install bpy pillow numpy
    python tests/tools/world_map_art.py OUT.png [share of full size] [samples] [x0,x1]

OUT.json gets where every map's spot is in the picture (0..1): those go into
WorldMapView.SPOTS. x0,x1 (0..1) renders a strip of it only. The webp: PIL, quality 82.
"""
import json
import math
import random
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector

OUT = sys.argv[1]
SCALE = float(sys.argv[2]) if len(sys.argv) > 2 else 1.0
SAMPLES = int(sys.argv[3]) if len(sys.argv) > 3 else 48
STRIP = [float(v) for v in sys.argv[4].split(",")] if len(sys.argv) > 4 else None

# The picture, and the board under it: thirteen pixels of a 3600 x 1080 picture to one unit.
BIG = 1.3
W, H = 360.0 / BIG, 108.0 / BIG
FULL = (3200, 960)
TILT = math.radians(52.0)
SIN, COS = math.sin(TILT), math.cos(TILT)

# Map -> where its node stands in the picture (tens of pixels from the top left), how far the
# land reaches round it and how high it floats (units).
SPOTS = {
    "town": (17, 70, 15, 0), "meadow": (41, 86, 13, 0), "dark_forest": (53, 53, 14, 0), "desert": (76, 84, 15, 0),
    "snow": (87, 46, 15, 0), "volcano": (108, 73, 14, 0),
    "graveyard": (130, 91, 13, 0), "swamp": (142, 61, 14, 0), "storm": (152, 33, 13, 0), "sky": (173, 48, 11, 9),
    "abyss": (175, 89, 15, 0), "void": (200, 72, 14, 0),
    "dawn_forest": (213, 41, 14, 0), "crystal_valley": (233, 77, 14, 0), "sky_citadel": (244, 40, 14, 0), "eclipse_realm": (264, 72, 14, 0),
    "lotus_sanctum": (279, 38, 14, 0), "drowned_abyss": (291, 83, 14, 0),
    "sky_dragon_isle": (309, 51, 11.5, 11), "heaven_realm": (335, 40, 13, 12), "underworld": (342, 84, 14, 0),
}
SPOTS = {k: (v[0] / BIG, v[1] / BIG, v[2] * (0.92 if v[3] == 0 else 0.95), v[3]) for k, v in SPOTS.items()}
ORDER = list(SPOTS)
# Ground colour of each map, and of the sea round it.
GROUND = {
    "town": "9bd45f", "meadow": "8fd14f", "dark_forest": "6d5a93", "desert": "f0cb78", "snow": "dbe8f8", "volcano": "6b4a48",
    "graveyard": "6a6a86", "swamp": "6f9a4e", "storm": "7488a8", "sky": "cfe3a0",
    "abyss": "5a2c3a", "void": "4d3f86",
    "dawn_forest": "a6dd6c", "crystal_valley": "a9dcf4", "sky_citadel": "dfe6c4", "eclipse_realm": "6a4b9c",
    "lotus_sanctum": "f6c9de", "drowned_abyss": "2f8f93",
    "sky_dragon_isle": "9ad66a", "heaven_realm": "b9dca0", "underworld": "4a2030",
}
SEA = {
    "town": "3aa7e8", "meadow": "38a5e6", "dark_forest": "4a82d2", "desert": "35b0e2", "snow": "5db4ee", "volcano": "4b86c8",
    "graveyard": "4d6fb8", "swamp": "3f93b0", "storm": "3f6cb4", "sky": "59b0f0",
    "abyss": "7a3a66", "void": "4b3a98",
    "dawn_forest": "46b2dc", "crystal_valley": "4fb6f0", "sky_citadel": "5aaef2", "eclipse_realm": "5a48ac",
    "lotus_sanctum": "a58be0", "drowned_abyss": "17668a",
    "sky_dragon_isle": "58b4ee", "heaven_realm": "8cc8f6", "underworld": "7a2436",
}
rng = random.Random(7)
nrng = np.random.default_rng(7)


def rgb(h, k=1.0):
    """A hex colour as Blender's linear one."""
    c = [int(h[i:i + 2], 16) / 255 * k for i in (0, 2, 4)]
    return [min(1.0, v) / 12.92 if v <= 0.04045 else ((min(1.0, v) + 0.055) / 1.055) ** 2.4 for v in c]


def board(px, py, z=0.0):
    """The board point seen at (px, py) of the picture when it lies z high."""
    return Vector((px, ((H - py) - z * COS) / SIN, z))


def seen(p):
    return (p[0], H - (p[1] * SIN + p[2] * COS))


# --- The scene ------------------------------------------------------------------------------
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
root = scene.collection
mats, meshes = {}, {}


def mat(c, rough=0.75, emit=0.0, metal=0.0):
    key = (c, rough, emit, metal)
    if key not in mats:
        m = bpy.data.materials.new(c)
        m.use_nodes = True
        b = m.node_tree.nodes["Principled BSDF"]
        col = rgb(c) + [1]
        b.inputs["Base Color"].default_value = col
        b.inputs["Roughness"].default_value = rough
        b.inputs["Metallic"].default_value = metal
        if emit:
            b.inputs["Emission Color"].default_value = col
            b.inputs["Emission Strength"].default_value = emit
        mats[key] = m
    return mats[key]


def put(mesh, m, at=(0, 0, 0), size=1.0, yaw=0.0, lean=0.0, lean_to=0.0, parent=None):
    o = bpy.data.objects.new(mesh.name, mesh)
    root.objects.link(o)
    s = size if hasattr(size, "__len__") else (size, size, size)
    o.matrix_world = (Matrix.Translation(Vector(at)) @ Matrix.Rotation(lean_to, 4, "Z") @ Matrix.Rotation(lean, 4, "Y")
                      @ Matrix.Rotation(yaw - lean_to, 4, "Z") @ Matrix.Diagonal((*s, 1)))
    o.active_material = m
    o.material_slots[0].link = "OBJECT"
    o.material_slots[0].material = m
    return o


def finish(name, verts, faces, angle=40):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(map(float, v)) for v in verts], [], faces)
    me.validate()
    me.update()
    for p in me.polygons:
        p.use_smooth = True
    me.set_sharp_from_angle(angle=math.radians(angle))
    me.materials.append(None)
    meshes[name] = me
    return me


def lathe(profile, n=20, angle=40):
    """A turned shape: profile [(radius, height)…] from the foot up."""
    key = "l%s_%d_%d" % (profile, n, angle)
    key = str(hash(key))
    if key in meshes:
        return meshes[key]
    verts, faces = [], []
    for r, z in profile:
        for k in range(n):
            a = math.tau * (k + 0.5) / n
            verts.append((r * math.cos(a), r * math.sin(a), z))
    for i in range(len(profile) - 1):
        for k in range(n):
            a, b = i * n + k, i * n + (k + 1) % n
            faces.append((a, b, b + n, a + n))
    if profile[0][0] > 1e-4:
        faces.append(tuple(reversed(range(n))))
    if profile[-1][0] > 1e-4:
        faces.append(tuple(range((len(profile) - 1) * n, len(profile) * n)))
    return finish(key, verts, faces, angle)


def ball(sub=3, rough=0.0, seed=0):
    key = "b%d_%s_%d" % (sub, rough, seed)
    if key in meshes:
        return meshes[key]
    import bmesh
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
    r = random.Random(seed)
    ways = [(Vector((r.uniform(-1, 1), r.uniform(-1, 1), r.uniform(-1, 1))).normalized(), r.uniform(0, 6)) for _ in range(7)]
    for v in bm.verts:
        if rough:
            v.co *= 1.0 + rough * sum(math.sin(3.1 * v.co.dot(w) + p) for w, p in ways) / 3.0
    me = bpy.data.meshes.new(key)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = sub > 1 or not rough
    me.materials.append(None)
    meshes[key] = me
    return me


def prism(points, depth, key):
    """A flat outline (x, z) given `depth` along y."""
    if key in meshes:
        return meshes[key]
    n = len(points)
    verts = [(x, -depth / 2, z) for x, z in points] + [(x, depth / 2, z) for x, z in points]
    faces = [tuple(range(n)), tuple(reversed(range(n, 2 * n)))]
    faces += [(k, k + n, (k + 1) % n + n, (k + 1) % n) for k in range(n)]
    return finish(key, verts, faces, 30)


def box():
    b = 0.06
    return lathe([(0.5 * 1.41421 * (1 - b), 0), (0.5 * 1.41421, b), (0.5 * 1.41421, 1 - b), (0.5 * 1.41421 * (1 - b), 1)], 4, 50)


def gable():
    return prism([(-0.5, 0), (0.5, 0), (0, 0.62)], 1.0, "gable")


def tube(points, r, m, n=10):
    """A bent pipe through points; r a number or one for each end."""
    c = bpy.data.curves.new("tube", "CURVE")
    c.dimensions = "3D"
    c.bevel_depth = 1.0
    c.bevel_resolution = 3
    c.use_fill_caps = True
    s = c.splines.new("NURBS")
    s.points.add(len(points) - 1)
    for i, p in enumerate(points):
        s.points[i].co = (*p, 1)
        t = i / max(1, len(points) - 1)
        s.points[i].radius = r if not hasattr(r, "__len__") else r[0] + (r[1] - r[0]) * t
    s.use_endpoint_u = True
    s.order_u = 3
    o = bpy.data.objects.new("tube", c)
    c.materials.append(m)
    root.objects.link(o)
    return o


def ring(R, r, m, at, lean=0.0, lean_to=0.0):
    key = "r%.3f" % (r / R)
    if key not in meshes:
        verts, faces, q = [], [], r / R
        for i in range(48):
            a = math.tau * i / 48
            for j in range(10):
                b = math.tau * j / 10
                verts.append(((1 + q * math.cos(b)) * math.cos(a), (1 + q * math.cos(b)) * math.sin(a), q * math.sin(b)))
        for i in range(48):
            for j in range(10):
                i2, j2 = (i + 1) % 48, (j + 1) % 10
                faces.append((i * 10 + j, i2 * 10 + j, i2 * 10 + j2, i * 10 + j2))
        finish(key, verts, faces)
    return put(meshes[key], m, at, R, 0, lean, lean_to)


# --- The land -------------------------------------------------------------------------------
STEP = 0.5
NX, NY = int(W / STEP) + 41, int(H / SIN / STEP) + 61
xs = np.arange(NX) * STEP - 10
ys = np.arange(NY) * STEP - 12
GX, GY = np.meshgrid(xs, ys)


def fbm(x, y, scale, octaves=4, seed=0):
    """Soft value noise, -1..1."""
    out = np.zeros_like(x)
    amp, total = 1.0, 0.0
    for o in range(octaves):
        g = np.random.default_rng(seed * 31 + o).uniform(-1, 1, (97, 97)).astype(np.float32)
        fx, fy = x / scale * 2 ** o + 41.3 * o, y / scale * 2 ** o + 17.7 * o
        ix, iy = np.floor(fx).astype(int), np.floor(fy).astype(int)
        tx, ty = fx - ix, fy - iy
        tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
        a = g[iy % 97, ix % 97] * (1 - tx) + g[iy % 97, (ix + 1) % 97] * tx
        b = g[(iy + 1) % 97, ix % 97] * (1 - tx) + g[(iy + 1) % 97, (ix + 1) % 97] * tx
        out += (a * (1 - ty) + b * ty) * amp
        total += amp
        amp *= 0.5
    return out / total


BASE = {k: board(v[0], v[1], 2.0) for k, v in SPOTS.items()}


def trail(i):
    """The way from map i to the next, one smooth line through all of them (board points, flat)."""
    at = [BASE[ORDER[max(0, min(len(ORDER) - 1, j))]] for j in (i - 1, i, i + 1, i + 2)]
    out = []
    for k in range(41):
        u = k / 40
        out.append(0.5 * (2 * at[1] + (at[2] - at[0]) * u + (2 * at[0] - 5 * at[1] + 4 * at[2] - at[3]) * u * u
                          + (3 * at[1] - at[0] - 3 * at[2] + at[3]) * u ** 3))
    return out


TRAILS = [trail(i) for i in range(len(ORDER) - 1)]
AFLOAT = {k for k, v in SPOTS.items() if v[3] > 0}


def land_at(x, y):
    """How far inside the coast a spot is (sea below 0)."""
    wob = fbm(x, y, 15, 4, 3) * 5.0 + fbm(x, y, 5, 2, 4) * 1.2
    out = np.full_like(x, -60.0)
    for k, v in SPOTS.items():
        if k in AFLOAT:
            continue
        p = BASE[k]
        d = v[2] - np.hypot((x - p.x) * 0.92, y - p.y - 3.0)
        out = np.maximum(out, d)
    for i, t in enumerate(TRAILS):
        if ORDER[i] in AFLOAT or ORDER[i + 1] in AFLOAT:
            continue
        for p in t[::3]:
            out = np.maximum(out, 6.5 - np.hypot(x - p.x, y - p.y))
    return out + wob


def weights(x, y):
    """Whose ground a spot is: one share a map."""
    jx, jy = fbm(x, y, 11, 4, 8) * 9.0, fbm(x, y, 11, 4, 9) * 9.0
    w = []
    for k in ORDER:
        p, v = BASE[k], SPOTS[k]
        d = np.hypot(x + jx - p.x, y + jy - p.y - 2.5) / v[2]
        w.append(np.exp(-d * d * 3.4) * (0.0 if k in AFLOAT else 1.0))
    w = np.stack(w) + 1e-12
    w = w ** 2.2
    return w / w.sum(0)


def peaks(x, y):
    """Hills and mountains that are the land itself."""
    z = np.zeros_like(x)

    def hill(at, dx, dy, r, h, power=1.0, craggy=0.0, seed=1):
        nonlocal z
        p = BASE[at]
        d = np.hypot(x - p.x - dx, y - p.y - dy) / r
        if craggy:
            a = np.arctan2(y - p.y - dy, x - p.x - dx)
            d = d * (1 + craggy * (np.abs(np.sin(a * 3 + seed)) - 0.5) + craggy * 0.6 * fbm(x, y, 3.0, 3, seed))
        z = np.maximum(z, h * np.clip(1 - d, 0, 1) ** power)

    hill("snow", -5, 12, 11, 19, 1.15, 0.28, 2)
    hill("snow", 6, 13, 10, 15, 1.15, 0.28, 5)
    hill("snow", -13, 7, 7, 9, 1.1, 0.25, 7)
    hill("snow", 14, 7, 6, 7, 1.1, 0.25, 8)
    hill("volcano", 1, 12, 14, 21, 1.35, 0.12, 3)
    hill("volcano", -10, 7, 6, 6, 1.1, 0.2, 4)
    hill("storm", -4, 10, 6.5, 17, 0.9, 0.34, 11)
    hill("storm", 5, 9, 5.5, 12, 0.9, 0.34, 13)
    hill("storm", -12, 5, 5, 8, 0.9, 0.34, 14)
    hill("storm", 11, 4, 4.5, 6, 0.9, 0.34, 15)
    hill("desert", 11, 9, 9, 3.2, 1.3)
    hill("desert", -11, 8, 8, 2.4, 1.3)
    hill("town", -9, 12, 9, 4.0, 1.4)
    hill("meadow", -9, 8, 8, 2.6, 1.4)
    hill("dawn_forest", -11, 9, 9, 3.5, 1.4)
    hill("abyss", -11, 9, 7, 9, 1.0, 0.3, 21)
    hill("abyss", 12, 9, 7, 10, 1.0, 0.3, 22)
    hill("underworld", -11, 10, 7, 9, 1.0, 0.3, 23)
    hill("underworld", 11, 9, 7, 11, 1.0, 0.3, 24)
    hill("crystal_valley", -12, 9, 7, 6, 1.1, 0.25, 25)
    hill("crystal_valley", 12, 9, 6, 5, 1.1, 0.25, 26)
    return z


def height(x, y):
    inside = land_at(x, y)
    shore = np.clip(inside / 1.3, -1.5, 1)
    z = np.where(shore > 0, 0.25 + 1.75 * np.sqrt(np.clip(shore, 0, 1)), shore * 2.0)
    roll = np.clip(inside / 8, 0, 1)
    z = z + roll * (0.35 * fbm(x, y, 7, 3, 12))
    way = np.full_like(x, 99.0)
    for t in TRAILS:
        for p in t[::2]:
            way = np.minimum(way, np.hypot(x - p.x, y - p.y))
    for k in ORDER:
        way = np.minimum(way, np.hypot(x - BASE[k].x, y - BASE[k].y) - 2.0)
    clear = np.clip((way - 1.5) / 4.0, 0, 1)
    z = z + peaks(x, y) * clear * np.clip(inside / 3.0, 0, 1)
    # ปล่องภูเขาไฟ: the crater.
    p = BASE["volcano"]
    d = np.hypot(x - p.x - 1, y - p.y - 12)
    z = np.where(d < 3.6, np.minimum(z, 13.5 + 0.35 * d * d), z)
    # The drowned city lies in a bowl of water.
    p = BASE["drowned_abyss"]
    d = np.hypot((x - p.x) * 0.85, y - p.y - 9.5)
    z = np.where(d < 9.0, np.minimum(z, -1.5 + 0.32 * np.clip(d - 5.5, 0, 9) ** 2), z)
    return z


GZ = height(GX, GY)
INSIDE = land_at(GX, GY)


def ground(x, y, of=None):
    i, j = int(round((x + 10) / STEP)), int(round((y + 12) / STEP))
    return float((GZ if of is None else of)[max(0, min(NY - 1, j)), max(0, min(NX - 1, i))])


def near_way(x, y):
    return min(min((p.x - x) ** 2 + (p.y - y) ** 2 for p in t) for t in TRAILS) ** 0.5


def image(name, arr):
    h, w, _ = arr.shape
    im = bpy.data.images.new(name, w, h, float_buffer=True)
    im.colorspace_settings.name = "Non-Color"
    im.pixels.foreach_set(np.dstack([arr, np.ones((h, w))]).astype(np.float32).ravel())
    im.pack()
    return im


def painted(im, rough=0.85, emit_im=None):
    m = bpy.data.materials.new(im.name)
    m.use_nodes = True
    t = m.node_tree
    b = t.nodes["Principled BSDF"]
    n = t.nodes.new("ShaderNodeTexImage")
    n.image = im
    t.links.new(n.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = rough
    if emit_im:
        e = t.nodes.new("ShaderNodeTexImage")
        e.image = emit_im
        t.links.new(e.outputs["Color"], b.inputs["Emission Color"])
        b.inputs["Emission Strength"].default_value = 1.6
    return m


def sheet(name, x, y, z, m):
    """A grid of ground with its picture laid flat on it."""
    ny, nx = x.shape
    me = bpy.data.meshes.new(name)
    idx = np.arange(nx * ny).reshape(ny, nx)
    quads = np.stack([idx[:-1, :-1], idx[:-1, 1:], idx[1:, 1:], idx[1:, :-1]], -1).reshape(-1, 4)
    me.vertices.add(nx * ny)
    me.vertices.foreach_set("co", np.stack([x, y, z], -1).astype(np.float32).ravel())
    me.loops.add(quads.size)
    me.loops.foreach_set("vertex_index", quads.ravel().astype(np.int32))
    me.polygons.add(len(quads))
    me.polygons.foreach_set("loop_start", np.arange(0, quads.size, 4, dtype=np.int32))
    uv = me.uv_layers.new()
    u = (x - x.min()) / (x.max() - x.min())
    v = (y - y.min()) / (y.max() - y.min())
    uv.data.foreach_set("uv", np.stack([u, v], -1).reshape(-1, 2)[quads.ravel()].astype(np.float32).ravel())
    me.update()
    me.polygons.foreach_set("use_smooth", np.ones(len(quads), dtype=bool))
    me.materials.append(m)
    o = bpy.data.objects.new(name, me)
    root.objects.link(o)
    return o


def mix(a, b, t):
    return a * (1 - t[..., None]) + np.asarray(b) * t[..., None]


def lay_land():
    k = 5
    x, y = np.meshgrid(np.linspace(xs[0], xs[-1], NX * k), np.linspace(ys[0], ys[-1], NY * k))
    w = weights(x, y)
    col = np.tensordot(np.moveaxis(w, 0, -1), np.array([rgb(GROUND[n]) for n in ORDER]), 1)
    # Patches of a lighter and a darker tone with a painted edge.
    spots = fbm(x, y, 6, 3, 21)
    col *= (1 + 0.10 * np.tanh((spots - 0.12) * 14) + 0.05 * np.tanh((spots + 0.25) * 14))[..., None]
    col *= (1 + 0.05 * fbm(x, y, 1.2, 2, 22))[..., None]
    inside = land_at(x, y)
    zy, zx = np.gradient(GZ, STEP)
    up = lambda a: np.kron(a, np.ones((k, k)))
    slope = up(np.hypot(zx, zy))
    z = up(GZ)
    # Beaches, and the rock of the steep sides.
    sand = np.clip((1.9 - inside) / 0.9, 0, 1) * np.clip(1 - w[ORDER.index("abyss")] - w[ORDER.index("underworld")] - w[ORDER.index("void")], 0, 1)
    col = mix(col, rgb("f3dca4"), sand * 0.85)
    dark = sum(w[ORDER.index(n)] for n in ("volcano", "abyss", "underworld", "graveyard", "storm", "void", "dark_forest", "eclipse_realm"))
    rock = np.clip((slope - 0.85) / 0.5, 0, 1) * (z > 2.6)
    col = mix(col, rgb("8b8fa6"), rock * 0.55 * (1 - dark * 0.3))
    # Snow on the high white peaks: their own ground already; bare rock only low down.
    s = w[ORDER.index("snow")]
    col = mix(col, rgb("ffffff"), np.clip(s * 1.3, 0, 1) * np.clip((z - 6.5 + 2 * spots) / 1.5, 0, 1))
    glow = np.zeros_like(col)
    lava, hot = np.array(rgb("ff6a1e")), np.array(rgb("ffd23e"))

    def burn(mask):
        nonlocal col, glow
        m = np.clip(mask, 0, 1)
        col = mix(col, lava, m)
        glow = np.maximum(glow, (lava * (1 - m[..., None] ** 3) + hot * m[..., None] ** 3) * m[..., None])

    p = BASE["volcano"]
    dx, dy = x - p.x - 1, y - p.y - 12
    d, a = np.hypot(dx, dy), np.arctan2(dy, dx)
    burn((3.5 - d) * 2)
    for way, reach in ((-1.9, 11.5), (-1.15, 12.5), (-2.7, 9)):
        off = np.abs(np.angle(np.exp(1j * (a - way - 0.16 * np.sin(d * 0.9 + way))))) * d
        burn((0.55 + 0.05 * d - off) * 3 * (d < reach) * (d > 2.5))
    # Cracks of fire in the abyss and the underworld.
    veins = np.abs(fbm(x, y, 7, 3, 31))
    hell = w[ORDER.index("abyss")] + w[ORDER.index("underworld")]
    burn((0.035 - veins) * 40 * np.clip((hell - 0.55) * 4, 0, 1) * (inside > 1.5))
    veins = np.abs(fbm(x, y, 8, 3, 33))
    v = np.clip((0.03 - veins) * 45, 0, 1) * np.clip((w[ORDER.index("void")] - 0.55) * 4, 0, 1)
    col = mix(col, rgb("b06cff"), v)
    glow = np.maximum(glow, np.array(rgb("a04cff")) * 0.9 * v[..., None])
    # Marsh pools.
    pool = np.clip((fbm(x, y, 7, 2, 35) - 0.13) * 14, 0, 1) * np.clip((w[ORDER.index("swamp")] - 0.5) * 4, 0, 1)
    col = mix(col, rgb("9bd53e"), np.clip(pool * 4, 0, 1) * 0.6)
    col = mix(col, rgb("3c7a5e"), np.clip(pool * 2 - 1, 0, 1))
    # The trail's bed.
    way = np.full_like(x, 99.0)
    wob = fbm(x, y, 3, 2, 41) * 0.5
    for i, t in enumerate(TRAILS):
        for p in t:
            box_ = (slice(max(0, int((p.y - 4 - ys[0]) / STEP * k)), int((p.y + 4 - ys[0]) / STEP * k)),
                    slice(max(0, int((p.x - 4 - xs[0]) / STEP * k)), int((p.x + 4 - xs[0]) / STEP * k)))
            way[box_] = np.minimum(way[box_], np.hypot(x[box_] - p.x, y[box_] - p.y))
    bed = np.clip((1.55 + wob - way) * 2.5, 0, 1)
    col = mix(col, rgb("e9cf9a"), bed * 0.72)
    return sheet("land", GX, GY, GZ, painted(image("land", col), 0.9, image("glow", glow)))


def lay_sea():
    x, y = np.meshgrid(np.linspace(-60, W + 60, 2400), np.linspace(-60, 200, 1500))
    w = []
    for n in ORDER:
        p = BASE[n]
        w.append(np.exp(-((x - p.x) ** 2 / 2 + (y - p.y) ** 2) / 300.0))
    w = np.stack(w) + 1e-9
    w /= w.sum(0)
    col = np.tensordot(np.moveaxis(w, 0, -1), np.array([rgb(SEA[n]) for n in ORDER]), 1)
    away = -land_at(x, y)
    light = np.clip(1 - away / 7.0, 0, 1)
    col = mix(col, rgb("9df0ee"), light ** 1.6 * 0.62)
    rip = fbm(x, y, 4, 3, 51)
    col *= (1 + 0.07 * np.tanh(rip * 9))[..., None]
    for at, wide, k in ((0.5, 0.45, 0.95), (2.1, 0.22, 0.6), (3.9, 0.16, 0.35)):
        line = np.clip((wide - np.abs(away - at - 0.5 * rip)) * 6, 0, 1)
        col = mix(col, [1, 1, 1], line * k)
    # The drowned city's whirl.
    p = BASE["drowned_abyss"]
    dx, dy = (x - p.x) * 0.85, y - p.y - 9.5
    d, a = np.hypot(dx, dy), np.arctan2(dy, dx)
    deep = np.clip((8.2 - d) / 1.2, 0, 1)
    col = mix(col, rgb("0f6f86"), deep)
    col = mix(col, rgb("083a5c"), np.clip(1 - d / 6.5, 0, 1))
    arm = np.clip((np.sin(a * 3 + d * 1.25) - 0.72) * 5, 0, 1) * np.clip((8.0 - d) / 2, 0, 1) * np.clip(d / 1.5, 0, 1)
    col = mix(col, rgb("8ff3ea"), arm * 0.8)
    sheet("sea", x[::30, ::30], y[::30, ::30], np.zeros_like(x[::30, ::30]), painted(image("sea", col), 0.45))


# --- Things on it ---------------------------------------------------------------------------
WOOD, TRUNK = "8a5a35", "7a5238"


class Spot:
    """Places things by metres from a map's node."""

    def __init__(self, at):
        self.at = at
        self.p = BASE[at]
        self.top = None

    def v(self, dx, dy, dz=0.0):
        x, y = self.p.x + dx, self.p.y + dy
        z = self.top if self.top is not None else ground(x, y)
        return Vector((x, y, z - 0.1 + dz))

    def add(self, mesh, c, dx, dy, dz=0.0, size=1.0, yaw=0.0, lean=0.0, to=0.0, rough=0.7, emit=0.0, metal=0.0):
        return put(mesh, mat(c, rough, emit, metal), self.v(dx, dy, dz), size, yaw, lean, to)


CANOPY = [(0, -0.15), (0.75, 0.0), (1.0, 0.4), (0.92, 0.85), (0.6, 1.25), (0, 1.45)]
DOME = [(1.0, 0), (0.97, 0.25), (0.82, 0.55), (0.5, 0.82), (0, 0.95)]


def tree(s, dx, dy, k=1.0, c="5fb83f", c2="86d552"):
    s.add(lathe([(0.3, 0), (0.18, 1.2)], 8), TRUNK, dx, dy, 0, k)
    s.add(ball(3, 0.10, 3), c, dx, dy, 1.9 * k, (1.15 * k, 1.15 * k, 1.05 * k), rng.uniform(0, 6))
    s.add(ball(3, 0.10, 4), c2, dx - 0.25 * k, dy + 0.1 * k, 2.55 * k, (0.78 * k, 0.78 * k, 0.72 * k), rng.uniform(0, 6))


def pine(s, dx, dy, k=1.0, c="3f9a62", snow=False):
    s.add(lathe([(0.22, 0), (0.18, 0.8)], 8), TRUNK, dx, dy, 0, k)
    for i, (r, z) in enumerate(((1.15, 0.6), (0.9, 1.35), (0.62, 2.05))):
        s.add(lathe([(r, 0), (r * 0.92, 0.12), (0.06, 1.25)], 12), c, dx, dy, z * k, k)
        if snow:
            s.add(lathe([(r * 0.74, 0), (0.07, 0.92)], 12), "ffffff", dx, dy, (z + 0.38) * k, k)


def mushroom(s, dx, dy, k=1.0, cap="e8413c", dots="ffffff", stem="f6ead0", emit=0.0):
    s.add(lathe([(0.42, 0), (0.34, 0.7), (0.42, 1.3)], 12), stem, dx, dy, 0, k)
    s.add(lathe([(0.3, -0.12), (1.15, 0), (1.2, 0.2), (1.0, 0.65), (0.6, 0.98), (0, 1.1)], 22), cap, dx, dy, 1.1 * k, k, emit=emit)
    for a, r, z in ((0.3, 0.86, 0.62), (-1.2, 0.84, 0.66), (-2.3, 0.9, 0.55), (-0.5, 0.45, 0.98), (2.2, 0.6, 0.9)):
        if dots:
            s.add(ball(2), dots, dx + math.cos(a) * r * k, dy + math.sin(a) * r * k, (1.1 + z) * k, 0.19 * k, emit=emit)


def house(s, dx, dy, k=1.0, roof="e2574c", wall="fbeed2", yaw=0.0, tall=1.0):
    s.add(box(), wall, dx, dy, 0, (2.2 * k, 1.8 * k, 1.5 * k * tall), yaw + math.pi / 4 * 0)
    top = s.v(dx, dy, 1.5 * k * tall)
    put(gable(), mat(roof), top, (2.75 * k, 2.3 * k, 2.1 * k), yaw)
    f = Vector((math.sin(yaw), -math.cos(yaw), 0))
    put(box(), mat(WOOD), s.v(dx, dy) + f * 0.9 * k, (0.55 * k, 0.12 * k, 0.95 * k), yaw)
    for side in (-1, 1):
        w = Vector((math.cos(yaw), math.sin(yaw), 0)) * side * 0.72 * k
        put(box(), mat("ffe08a", 0.5, 0.6), s.v(dx, dy, 0.6 * k * tall) + f * 0.9 * k + w, (0.42 * k, 0.1 * k, 0.5 * k), yaw)


def tower(s, dx, dy, r, h, wall, roof, k=1.0, tip="ffd75a", roof_h=1.9):
    s.add(lathe([(r * 1.15, 0), (r, 0.5), (r * 0.94, h), (r * 1.18, h + 0.15), (r * 1.18, h + 0.6), (r, h + 0.6)], 16), wall, dx, dy, 0, k)
    s.add(lathe([(r * 1.35, 0), (r * 0.9, roof_h * 0.45), (0.05, roof_h * 1.25)], 16), roof, dx, dy, (h + 0.55) * k, k)
    s.add(ball(2), tip, dx, dy, (h + 0.55 + roof_h * 1.28) * k, 0.2 * k, metal=0.3, rough=0.35)
    s.add(box(), "3b2c46", dx, dy - r * 0.9 * k, h * 0.62 * k, (0.3 * k, 0.3 * k, 0.6 * k))


def crystal(s, dx, dy, k, c, lean=0.0, to=0.0, emit=0.25):
    s.add(lathe([(0.5, 0), (0.62, 0.9), (0.55, 2.3), (0, 3.3)], 6, 10), c, dx, dy, -0.2, k, rng.uniform(0, 1), lean, to, 0.15, emit)


def rock(s, dx, dy, k, c="8b8fa6", dz=0.0):
    s.add(ball(1, 0.25, rng.randrange(9)), c, dx, dy, dz + 0.2 * k, (k, k * 0.9, k * 0.75), rng.uniform(0, 6))


def bare(s, dx, dy, k=1.0, c="4a3d4e"):
    at = s.v(dx, dy)
    tube([at, at + Vector((0.1, 0, 1.5)) * k, at + Vector((-0.2, 0, 2.8)) * k], (0.28 * k, 0.1 * k), mat(c))
    for ax, az, b in ((1.3, 2.9, 1.2), (-1.3, 2.5, 1.4), (0.8, 3.7, 2.2), (-0.9, 3.6, 2.3)):
        tube([at + Vector((0, 0, b)) * k, at + Vector((ax * 0.6, 0, b + 0.5)) * k, at + Vector((ax, 0.2, az)) * k], (0.15 * k, 0.04 * k), mat(c))


def palm(s, dx, dy, k=1.0):
    at = s.v(dx, dy)
    tip = at + Vector((0.7, 0, 3.1)) * k
    tube([at, at + Vector((0.1, 0, 1.7)) * k, tip], (0.24 * k, 0.16 * k), mat("a87445"))
    for i in range(7):
        a = math.tau * i / 7 + 0.3
        w = Vector((math.cos(a), math.sin(a), 0))
        tube([tip, tip + (w * 0.9 + Vector((0, 0, 0.5))) * k, tip + (w * 1.75 + Vector((0, 0, -0.5))) * k], (0.24 * k, 0.05 * k), mat("4fae48"))


def puff(at, k, c="ffffff", n=6, flat=0.62, seed=0, emit=0.12):
    """A cloud."""
    r = random.Random(seed)
    for i in range(n):
        t = (i + 0.5) / n * 2 - 1
        big = (1 - 0.55 * abs(t)) * r.uniform(0.85, 1.1)
        put(ball(3), mat(c, 0.95, emit), Vector(at) + Vector((t * 2.4 * k, r.uniform(-0.5, 0.5) * k, big * 0.35 * k)), (big * k * 1.15, big * k, big * k * flat * 1.3))


def isle(s, r, grass, rocky="a98f7c", seed=1):
    """A floating island under a map's node; its top is where things stand."""
    z = SPOTS[s.at][3]
    s.p = board(SPOTS[s.at][0], SPOTS[s.at][1], z)
    s.top = z
    c = s.p + Vector((0, 3.5, 0))
    n, rings = 72, [(1.0, 0.0), (1.03, -0.5), (0.95, -1.3), (0.72, -3.4), (0.5, -5.2), (0.26, -7.4), (0.08, -9.0)]
    verts = [(0, 0, 0)]
    for q, h in rings:
        for k in range(n):
            a = math.tau * k / n
            lob = 1 + 0.07 * math.sin(3 * a + seed) + 0.05 * math.sin(7 * a + 2 * seed) + (0.12 * math.sin(11 * a + h) if h < -1 else 0)
            verts.append((r * 1.08 * q * lob * math.cos(a), r * 0.92 * q * lob * math.sin(a), h * (1 + (0.18 * math.sin(9 * a + seed) if h < -1 else 0))))
    faces = [(0, 1 + k, 1 + (k + 1) % n) for k in range(n)]
    for i in range(len(rings) - 1):
        for k in range(n):
            a, b = 1 + i * n + k, 1 + i * n + (k + 1) % n
            faces.append((a + n, b + n, b, a))
    faces.append(tuple(1 + (len(rings) - 1) * n + k for k in reversed(range(n))))
    me = finish("isle" + s.at, verts, faces, 32)
    me.materials.clear()
    me.materials.append(mat(grass, 0.9))
    me.materials.append(mat(rocky, 0.95))
    for p in me.polygons:
        p.material_index = 0 if p.center.z > -0.9 else 1
    o = bpy.data.objects.new("isle", me)
    root.objects.link(o)
    o.location = c
    for k in range(9):
        a = math.tau * k / 9 + seed
        puff(c + Vector((math.cos(a) * r * 1.0, math.sin(a) * r * 0.8, -3.6 + 0.8 * math.sin(k * 2.1))), 1.5 + 0.5 * (k % 2), seed=k + seed)


def scatter(s, n, reach, make, gap=1.6, clear=4.2, inner=5.0, back=3.0):
    """Strews things round a map, off the trail and the node's own plate."""
    got = []
    for _ in range(n * 30):
        if len(got) >= n:
            break
        a, r = rng.uniform(0, math.tau), rng.uniform(inner, reach)
        dx, dy = math.cos(a) * r, math.sin(a) * r * 0.95 + back
        x, y = s.p.x + dx, s.p.y + dy
        if s.top is None and (ground(x, y) < 1.35 or ground(x, y) > 5.5 or ground(x, y, INSIDE) < 1.6):
            continue
        if near_way(x, y) < 2.6 or any((dx - q[0]) ** 2 + (dy - q[1]) ** 2 < gap * gap for q in got + s.kept):
            continue
        if abs(dx) < 7.5 and -7.5 < dy < 1.5:
            continue
        got.append((dx, dy))
        make(dx, dy)


def each(fn):
    s = Spot(fn.__name__)
    s.kept = []
    fn(s)


def keep(s, dx, dy, r):
    """Nothing strewn stands within r of this spot."""
    for k in range(int(r * 2) + 1):
        for j in range(int(r * 2) + 1):
            s.kept.append((dx - r + k, dy - r + j))


def big_tree(s, dx, dy, k, leaves, drop=None, trunk="8b5e3c"):
    at = s.v(dx, dy)
    s.add(lathe([(1.7, 0), (1.05, 0.7), (0.78, 2.2), (0.95, 3.8)], 14), trunk, dx, dy, 0, k)
    for a in range(6):
        w = Vector((math.cos(a * 1.05 + 0.3), math.sin(a * 1.05 + 0.3), 0))
        tube([at + (w * 0.5 + Vector((0, 0, 1.0))) * k, at + (w * 1.4 + Vector((0, 0, 0.35))) * k, at + (w * 2.5 + Vector((0, 0, -0.1))) * k], (0.42 * k, 0.1 * k), mat(trunk))
    spots = [(0, 0, 6.3, 2.5), (-2.1, 0.2, 5.2, 1.9), (2.1, 0.1, 5.3, 1.9), (0.3, -1.6, 5.0, 1.8), (-1.1, 0.9, 6.9, 1.7), (1.3, 0.8, 7.0, 1.7), (-0.2, 0, 8.1, 1.6), (3.1, -0.7, 4.5, 1.2), (-3.1, -0.6, 4.4, 1.2)]
    for i, (x, y, z, r) in enumerate(spots):
        put(ball(3, 0.09, i), mat(leaves[i % len(leaves)], 0.85), at + Vector((x, y, z)) * k, r * k, i)
    if drop:
        for i in range(22):
            a = i * 2.4
            r = 1.5 + (i * 0.37) % 2.0
            put(lathe([(0.0, 0), (0.17, 0.5), (0.2, 1.3), (0.1, 1.7)], 8), mat(drop[i % len(drop)], 0.8, 0.25), at + Vector((math.cos(a) * r, math.sin(a) * r * 0.8 - 0.8, 2.6 + (i * 0.53) % 1.2)) * k, k)


def town(s):
    big_tree(s, 0, 11.5, 1.05, ["5cb845", "7ccf52", "4ba53f"], ["d9a2f0", "f7a8d6", "c08bea"])
    keep(s, 0, 11, 4.5)
    for dx, dy, roof, k in ((-8.5, 6.5, "e2574c", 1.15), (8.6, 7.0, "4b86d8", 1.15), (-5.2, 3.6, "f0a33a", 1.0), (5.4, 3.8, "8f63cf", 1.0),
                            (-10.5, 11.5, "4b86d8", 1.0), (10.6, 12.0, "e2574c", 1.05), (10.2, 2.4, "4faf6d", 0.9), (-10.4, 2.0, "e77fb0", 0.9)):
        house(s, dx, dy, k, roof, yaw=0.18 * (1 if dx < 0 else -1))
        keep(s, dx, dy, 1.6)
    s.add(lathe([(1.5, 0), (1.6, 0.5), (1.3, 0.5), (1.25, 0.3)], 24), "f2e6cc", 0, 5.2)
    s.add(lathe([(1.25, 0), (1.25, 0.06)], 24), "59c8f5", 0, 5.2, 0.34, rough=0.2)
    s.add(lathe([(0.3, 0), (0.16, 1.1), (0.55, 1.25), (0, 1.5)], 12), "ffffff", 0, 5.2, 0.3)
    scatter(s, 12, 13, lambda x, y: tree(s, x, y, rng.uniform(0.75, 1.05)))


def meadow(s):
    # The windmill.
    s.add(lathe([(1.9, 0), (1.25, 4.6), (1.4, 4.8)], 18), "fff3dc", -6, 7.5)
    s.add(lathe([(1.75, 0), (1.3, 0.9), (0.05, 2.0)], 18), "e2574c", -6, 7.5, 4.8)
    s.add(box(), WOOD, -6, 5.8, 0, (0.8, 0.3, 1.4))
    hub = s.v(-6, 5.7, 4.9)
    for i in range(4):
        a = math.pi / 2 * i + 0.5
        o = put(box(), mat("fffaf0"), hub, (0.95, 0.12, 3.1))
        o.matrix_world = Matrix.Translation(hub) @ Matrix.Rotation(a, 4, "Y") @ Matrix.Translation((0.35, 0, 0.35)) @ Matrix.Diagonal((0.95, 0.1, 2.9, 1))
        o = put(box(), mat(WOOD), hub, 1)
        o.matrix_world = Matrix.Translation(hub + Vector((0, -0.05, 0))) @ Matrix.Rotation(a, 4, "Y") @ Matrix.Diagonal((0.16, 0.2, 3.4, 1))
    put(ball(2), mat(WOOD), hub + Vector((0, -0.2, 0)), 0.34)
    keep(s, -6, 7.5, 2.6)
    for dx, dy, k, c in ((5.5, 7.5, 2.1, "e8413c"), (9.2, 4.5, 1.5, "f08a32"), (1.6, 9.0, 1.35, "e8413c")):
        mushroom(s, dx, dy, k, c)
        s.add(box(), WOOD, dx, dy - 0.42 * k, 0, (0.34 * k, 0.12 * k, 0.55 * k))
        keep(s, dx, dy, 2)
    scatter(s, 12, 12.5, lambda x, y: tree(s, x, y, rng.uniform(0.7, 1.0), "6cc24a", "9be05c"))
    scatter(s, 26, 12, lambda x, y: s.add(ball(2), rng.choice(["ff8fc4", "ffd84a", "ffffff", "b58cff"]), x, y, 0.3, 0.27, emit=0.15), 0.8, inner=3)


def dark_forest(s):
    def shade(dx, dy, k):
        at = s.v(dx, dy)
        tube([at, at + Vector((0.3, 0, 1.6)) * k, at + Vector((-0.1, 0, 3.2)) * k], (0.45 * k, 0.28 * k), mat("3f2f5c"))
        for x, z, r in ((0, 3.5, 1.7), (-1.2, 3.0, 1.1), (1.25, 3.1, 1.15), (0.1, 4.6, 1.1)):
            s.add(ball(3, 0.08, int(z * 3)), rng.choice(["8a5bd0", "a473e6", "7347b8"]), dx + x * k, dy, z * k, (r * k, r * k, r * 0.62 * k))
    for dx, dy, k in ((-5.5, 8, 1.45), (4.5, 9.5, 1.7), (10, 5.5, 1.1), (-10.5, 3.5, 1.05), (-0.8, 12.0, 1.2)):
        shade(dx, dy, k)
        keep(s, dx, dy, 2)
    for dx, dy, k in ((0.2, 6.2, 0.9), (7.2, 4.4, 0.7), (-7.4, 3.6, 0.75), (-3, 4.8, 0.55)):
        mushroom(s, dx, dy, k, "ff8b3d", "ffe28a", "e9d7f5", 0.5)
        keep(s, dx, dy, 1)
    scatter(s, 16, 13, lambda x, y: shade(x, y, rng.uniform(0.5, 0.75)), 1.9)
    scatter(s, 14, 12, lambda x, y: s.add(ball(2), rng.choice(["7df0c8", "ffe28a"]), x, y, 0.5, 0.2, emit=2.0), 1.0, inner=3)


def desert(s):
    def pyramid(dx, dy, k):
        for i in range(6):
            w = 1 - i / 6.5
            s.add(box(), "f6c95e" if i % 2 == 0 else "eab547", dx, dy, i * 1.02 * k, (8.6 * w * k, 8.6 * w * k, 1.06 * k), 0.5)
        s.add(box(), "4fc3c0", dx, dy, 6.1 * k, (0.9 * k, 0.9 * k, 0.9 * k), 0.5)
        keep(s, dx, dy, 4 * k)
    pyramid(-4, 9.2, 1.0)
    pyramid(7.2, 9.5, 0.66)
    s.add(lathe([(0, 0), (1.0, 0.0), (1.0, 0.22), (0, 0.22)], 28), "ffe06a", -4, 7.6, 9.6, 1.5, lean=math.pi / 2, to=-math.pi / 2, emit=0.9)
    for i in range(12):
        a = math.tau * i / 12
        put(lathe([(0.28, 0), (0, 1.0)], 6), mat("ffb52e", 0.6, 0.7), s.v(-4, 7.6, 9.6) + Vector((math.cos(a), 0, math.sin(a))) * 1.6, 1, 0, a and (math.pi / 2 - a) or math.pi / 2)
    for dx, dy, k in ((11, 3.0, 1.0), (9.2, 1.6, 0.8), (-10.5, 4.5, 1.05), (1.9, 6.2, 0.85)):
        palm(s, dx, dy, k)
        keep(s, dx, dy, 1.5)

    def cactus(x, y):
        k = rng.uniform(0.6, 0.95)
        s.add(lathe([(0.4, 0), (0.45, 1.6), (0.28, 2.1), (0, 2.2)], 10), "56a860", x, y, 0, k)
        for side in (-1, 1):
            at = s.v(x, y, 0.9 * k)
            tube([at, at + Vector((side * 0.8, 0, 0.05)) * k, at + Vector((side * 0.85, 0, 0.9)) * k], 0.2 * k, mat("56a860"))
    scatter(s, 9, 13, cactus, 2.0)
    scatter(s, 9, 13, lambda x, y: rock(s, x, y, rng.uniform(0.4, 0.8), "d9a25c"), 1.5)


def snow(s):
    for dx, dy, k in ((-2.5, 5.0, 1.2), (4.2, 4.6, 0.95)):
        s.add(lathe([(1.5, 0), (1.45, 0.4), (1.2, 0.9), (0.7, 1.35), (0, 1.5)], 18), "dff0ff", dx, dy, 0, k)
        s.add(lathe([(0.7, 0), (0.66, 0.3), (0.4, 0.62), (0, 0.7)], 14), "bcd9f4", dx, dy - 1.3 * k, 0, k)
        s.add(ball(2), "3a5f92", dx, dy - 1.85 * k, 0.25 * k, (0.36 * k, 0.2 * k, 0.36 * k))
        keep(s, dx, dy, 2)
    for dx, dy, k, l in ((9.8, 3.6, 0.9, 0.2), (10.9, 4.0, 0.65, 0.5), (8.9, 4.3, 0.6, -0.4), (-9.5, 2.8, 0.7, -0.3)):
        crystal(s, dx, dy, k, "7cc8ff", l)
        keep(s, dx, dy, 1)
    scatter(s, 22, 14.5, lambda x, y: pine(s, x, y, rng.uniform(0.75, 1.15), "4a9a86", True), 1.7)


def volcano(s):
    at = Vector((s.p.x + 1, s.p.y + 12, 18))
    for i, (x, z, k) in enumerate(((0, 3.2, 1.5), (1.4, 6.0, 1.9), (3.4, 8.8, 2.2))):
        puff(at + Vector((x, 0, z)), k, ["6d5a64", "84707a", "9c8a92"][i], 5, seed=i, emit=0.0)
    for i in range(7):
        a = i * 0.9
        put(ball(2), mat("ffb02e", 0.5, 3.0), at + Vector((math.cos(a) * (1 + i * 0.35), -0.5, 1 + (i * 1.7) % 4)), 0.24)
    scatter(s, 20, 13, lambda x, y: rock(s, x, y, rng.uniform(0.45, 1.1), rng.choice(["4b383c", "5d474a"])), 1.5)
    scatter(s, 6, 12.5, lambda x, y: bare(s, x, y, rng.uniform(0.6, 0.85), "3a2b2e"), 2.2)


def graveyard(s):
    wall, roof = "8d8fb0", "3d3a5e"
    s.add(box(), wall, 0, 9.5, 0, (4.4, 6.0, 4.0))
    put(gable(), mat(roof), s.v(0, 9.5, 4.0), (5.2, 6.6, 4.6))
    for side in (-1, 1):
        tower(s, side * 2.9, 6.6, 0.9, 5.2, wall, roof, 1.0, "c9c9e8", 3.0)
        keep(s, side * 2.9, 7, 2)
    rose = s.v(0, 6.35, 4.5)
    put(lathe([(0, 0), (0.95, 0), (0.95, 0.25), (0, 0.25)], 24), mat("ff3b4e", 0.4, 1.4), rose, 1, 0, math.pi / 2, -math.pi / 2)
    ring(1.0, 0.14, mat("d8d8ee"), rose + Vector((0, -0.2, 0)), math.pi / 2, math.pi / 2)
    s.add(box(), "2a2238", 0, 6.45, 0, (1.3, 0.3, 2.1))
    keep(s, 0, 9, 3.5)
    moon = s.v(8.5, 13, 9.5)
    put(ball(3), mat("ff8a7a", 0.9, 0.9), moon, 1.9)

    def grave(x, y):
        k = rng.uniform(0.7, 1.0)
        s.add(prism([(-0.5, 0), (0.5, 0), (0.5, 0.9), (0.35, 1.25), (0, 1.4), (-0.35, 1.25), (-0.5, 0.9)], 0.3, "grave"), rng.choice(["b9bbd2", "a3a5c0"]), x, y, 0, k, rng.uniform(-0.3, 0.3), rng.uniform(-0.12, 0.12))
    scatter(s, 20, 11.5, grave, 1.5, inner=5)
    scatter(s, 8, 12.5, lambda x, y: bare(s, x, y, rng.uniform(0.7, 1.0)), 2.2)


def swamp(s):
    def mangrove(dx, dy, k):
        at = s.v(dx, dy)
        for a in range(5):
            w = Vector((math.cos(a * 1.26), math.sin(a * 1.26), 0))
            tube([at + w * 1.1 * k, at + (w * 0.7 + Vector((0, 0, 0.9))) * k, at + Vector((0, 0, 1.5)) * k], 0.17 * k, mat("5c4a34"))
        tube([at + Vector((0, 0, 1.2)) * k, at + Vector((0.2, 0, 2.4)) * k, at + Vector((0, 0, 3.4)) * k], (0.42 * k, 0.3 * k), mat("5c4a34"))
        for x, y, z, r in ((0, 0, 3.9, 1.8), (-1.5, 0, 3.4, 1.2), (1.5, 0.1, 3.5, 1.25)):
            s.add(ball(3, 0.1, int(r * 9)), rng.choice(["4e8a3c", "679f45", "3f7a3e"]), dx + x * k, dy + y, z * k, (r * k, r * k, r * 0.6 * k))
    for dx, dy, k in ((-6, 8.0, 1.45), (5.5, 9.0, 1.6), (11, 4.0, 1.0)):
        mangrove(dx, dy, k)
        keep(s, dx, dy, 2.2)
    for dx, dy, k in ((-0.5, 7.0, 1.2), (1.7, 5.4, 0.7), (-10.2, 3.6, 0.9), (8.4, 3.0, 0.6)):
        mushroom(s, dx, dy, k, "a24fd0", "f3e36a", "dfe8c0")
        keep(s, dx, dy, 1.2)
    scatter(s, 11, 13, lambda x, y: mangrove(x, y, rng.uniform(0.5, 0.75)), 2.2)
    scatter(s, 10, 12, lambda x, y: s.add(ball(2), "c7ff5a", x, y, 0.35, rng.uniform(0.2, 0.42), emit=1.0), 1.4, inner=3.5)


BOLT = [(0.15, 3.0), (1.1, 3.0), (0.45, 1.75), (1.0, 1.75), (-0.55, -0.6), (-0.05, 1.05), (-0.65, 1.05)]


def storm(s):
    for dx, dy, dz, k, seed in ((-4, 10, 19.5, 2.6, 1), (5, 9, 14.8, 2.1, 2), (-12, 6, 11.5, 1.5, 3)):
        puff(Vector((s.p.x + dx, s.p.y + dy, dz)), k, "55668c", 6, seed=seed, emit=0.02)
        b = put(prism(BOLT, 0.4, "bolt"), mat("ffe14a", 0.4, 3.2), Vector((s.p.x + dx + 0.6, s.p.y + dy - 2.6, dz - 4.6 * k / 2)), k * 0.72)
    for dx, dy, k in ((8.5, 3.4, 1.0), (-7.6, 2.4, 0.85)):
        s.add(lathe([(0.7, 0), (0.5, 0.4), (0.36, 3.4), (0.55, 3.6), (0, 3.9)], 8), "cfd6ea", dx, dy, 0, k)
        s.add(ball(3), "ffe14a", dx, dy, 4.35 * k, 0.55 * k, emit=2.2)
        keep(s, dx, dy, 1.4)
    scatter(s, 16, 12, lambda x, y: rock(s, x, y, rng.uniform(0.5, 1.1), rng.choice(["66759a", "56658a"])), 1.6)
    scatter(s, 7, 12, lambda x, y: pine(s, x, y, rng.uniform(0.6, 0.85), "3d6f78"), 2.0)


def sky(s):
    isle(s, SPOTS["sky"][2], GROUND["sky"], "b8a08c", 2)
    marble, gold = "fbf6ea", "f3c044"

    def column(dx, dy, h, whole=True):
        s.add(box(), marble, dx, dy, 0, (1.15, 1.15, 0.35))
        s.add(lathe([(0.42, 0), (0.36, h)], 12), marble, dx, dy, 0.3)
        if whole:
            s.add(box(), gold, dx, dy, 0.25 + h, (1.1, 1.1, 0.4))
    s.add(lathe([(4.6, 0), (4.6, 0.4), (4.0, 0.4), (4.0, 0.8)], 32), marble, 0, 7)
    for a in (0.35, 1.05, 1.75, 2.45, 2.95, 0.0):
        column(math.cos(a) * 3.3, 7 + math.sin(a) * 2.9, 3.6)
    column(3.3, 5.4, 1.5, False)
    column(-3.3, 5.3, 2.2, False)
    s.add(lathe([(3.9, 0), (3.9, 0.45), (3.3, 1.5), (2.0, 2.6), (0, 3.2)], 32), gold, 0, 8.2, 4.5, metal=0.25, rough=0.4)
    s.add(ball(2), gold, 0, 8.2, 7.9, 0.45, metal=0.25, rough=0.35)
    column(-7.5, 2.5, 1.7, False)
    column(7.8, 3.0, 2.6)
    for dx, dy, k in ((-8, 5.5, 0.85), (8.4, 6, 0.85), (-6.4, 8.8, 0.8), (6.6, 9.2, 0.8), (-5.5, 0.4, 0.6)):
        tree(s, dx, dy, k, "8cc955", "c3e77a")


def spikes(s, dx, dy, c, n=5, k=1.0):
    for i in range(n):
        a = math.tau * i / n + 0.4
        s.add(lathe([(0.55, 0), (0.4, 0.8), (0, 3.0 - 0.3 * (i % 3))], 6), c, dx + math.cos(a) * 0.7 * k, dy + math.sin(a) * 0.5 * k, 0, k, 0, 0.45, a)


def abyss(s):
    dark, red = "3a2436", "e0332f"
    for side in (-1, 1):
        s.add(lathe([(1.5, 0), (1.15, 0.9), (0.95, 5.2), (1.25, 5.6), (1.25, 6.2)], 8), dark, side * 3.5, 8.0)
        at = s.v(side * 3.5, 8.0, 6.0)
        tube([at, at + Vector((side * 1.7, 0, 1.0)), at + Vector((side * 1.9, 0, 3.2)), at + Vector((side * 0.7, 0, 4.4))], (0.62, 0.05), mat("e9d9c0"))
        s.add(ball(2), "ff8a2a", side * 3.5, 6.75, 4.6, 0.42, emit=3.0)
        keep(s, side * 3.5, 8, 2.2)
    s.add(box(), dark, 0, 8.0, 5.2, (7.0, 1.7, 1.5))
    s.add(ball(3), "e9d9c0", 0, 7.2, 7.3, (1.25, 1.1, 1.15))
    s.add(box(), "e9d9c0", 0, 6.7, 5.9, (1.3, 1.1, 0.8))
    for side in (-1, 1):
        s.add(ball(2), "ff4a2a", side * 0.48, 6.3, 7.35, 0.32, emit=3.0)
    s.add(box(), "ff5a24", 0, 8.3, 0.0, (5.4, 0.3, 5.3), emit=1.7)
    for dx, dy, k in ((-8, 4.0, 1.1), (8.2, 4.4, 1.2), (-10.8, 1.8, 0.8), (11, 1.4, 0.8)):
        spikes(s, dx, dy, "4a2e42", 5, k)
        keep(s, dx, dy, 1.7)
    scatter(s, 14, 13, lambda x, y: rock(s, x, y, rng.uniform(0.45, 0.95), rng.choice(["47293a", "3a2232"])), 1.6)
    scatter(s, 5, 12.5, lambda x, y: bare(s, x, y, 0.75, "2c1a28"), 2.4)


def void(s):
    at = s.v(0, 9.5, 5.2)
    ring(4.0, 0.5, mat("8b6bff", 0.4, 0.5), at, math.pi / 2, math.pi / 2)
    ring(3.2, 0.16, mat("f2d6ff", 0.4, 1.8), at + Vector((0, -0.2, 0)), math.pi / 2, math.pi / 2)
    put(lathe([(0, 0), (3.5, 0), (3.5, 0.1), (0, 0.1)], 40), mat("2a1560", 0.4, 0.6), at + Vector((0, 0.3, 0)), 1, 0, math.pi / 2, -math.pi / 2)
    for i in range(46):
        t = i / 46
        a = t * math.tau * 2.3
        put(ball(2), mat(["c89bff", "7fe0ff", "ffffff"][i % 3], 0.4, 2.0), at + Vector((math.cos(a) * 3.0 * (1 - t), -0.1, math.sin(a) * 3.0 * (1 - t))), 0.13 + 0.2 * t)
    s.add(lathe([(3.2, 0), (3.0, 0.7), (2.4, 0.7)], 8), "3c2f70", 0, 9.5)
    keep(s, 0, 9, 4)
    planet = s.v(-8.5, 11, 9.0)
    put(ball(3), mat("f29bd0", 0.6, 0.15), planet, 1.7)
    ring(2.7, 0.2, mat("ffe6a8", 0.5, 0.5), planet, 0.45, 0.5)
    for dx, dy, dz, k in ((7, 9, 6.2, 1.0), (9.2, 7, 3.9, 0.7), (-5.8, 6.5, 2.9, 0.6), (5.4, 11.5, 9.3, 0.6)):
        rock(s, dx, dy, k, "6a56b4", dz)
    for dx, dy, k, l in ((-9.5, 3.4, 0.95, -0.25), (-8.4, 3.0, 0.65, 0.3), (9.8, 2.8, 0.95, 0.25), (8.7, 2.5, 0.6, -0.35)):
        crystal(s, dx, dy, k, "b07cff", l, emit=0.7)
        keep(s, dx, dy, 1.1)
    scatter(s, 13, 12.5, lambda x, y: rock(s, x, y, rng.uniform(0.4, 0.9), rng.choice(["5a4a9c", "453880"])), 1.6)
    scatter(s, 14, 12, lambda x, y: s.add(ball(2), "ffffff", x, y, rng.uniform(0.5, 2.5), 0.13, emit=3.5), 1.2, inner=3)


def dawn_forest(s):
    big_tree(s, 0, 10.0, 1.35, ["b6e05a", "ffdf7a", "8fd05a", "ffc46a"], ["fff1a8", "ffd0e2"], "9a6b45")
    keep(s, 0, 10, 5)
    scatter(s, 24, 13.5, lambda x, y: tree(s, x, y, rng.uniform(0.75, 1.15), *rng.choice([("74c24d", "b5e86a"), ("f4b45e", "ffd98a"), ("5cb25a", "93dc72")])), 1.9)
    scatter(s, 12, 12, lambda x, y: s.add(ball(2), rng.choice(["fff6b0", "ffc2dd"]), x, y, rng.uniform(0.3, 1.6), 0.18, emit=1.6), 1.2, inner=3)


def crystal_valley(s):
    for dx, dy, k, l, c in ((0, 9.5, 2.9, 0, "6ccbff"), (-2.9, 8.6, 2.0, -0.3, "ff9fe0"), (2.9, 8.8, 2.1, 0.3, "9aa8ff"), (-1.4, 7.0, 1.2, -0.2, "8ff0ff"),
                            (1.7, 6.8, 1.1, 0.35, "ffb5ea"), (-5.2, 7.4, 1.2, -0.5, "9aa8ff"), (5.3, 7.3, 1.3, 0.45, "6ccbff")):
        crystal(s, dx, dy, k, c, l)
        keep(s, dx, dy, 1.6)

    def gem(x, y):
        k = rng.uniform(0.45, 0.85)
        c = rng.choice(["6ccbff", "ff9fe0", "9aa8ff", "8ff0ff"])
        crystal(s, x, y, k, c, rng.uniform(-0.25, 0.25))
        crystal(s, x + 0.6 * k, y - 0.2, k * 0.6, c, 0.5)
    scatter(s, 15, 13, gem, 2.0)
    scatter(s, 9, 13, lambda x, y: pine(s, x, y, rng.uniform(0.7, 0.95), "5fb0b8", True), 2.0)


def castle(s, wall, roof, tip, k=1.0, dy=9.5, glow=None):
    s.add(box(), wall, 0, dy, 0, (7.6 * k, 4.6 * k, 3.2 * k))
    s.add(box(), wall, 0, dy + 0.4, 3.0 * k, (4.6 * k, 3.6 * k, 3.0 * k))
    for i in range(7):
        s.add(box(), wall, (-3.3 + i * 1.1) * k, dy - 2.1 * k, 3.1 * k, (0.6 * k, 0.4 * k, 0.6 * k))
    for dx, ey, r, h in ((-3.9, -1.9, 0.95, 4.4), (3.9, -1.9, 0.95, 4.4), (-2.2, 0.6, 0.85, 7.4), (2.2, 0.6, 0.85, 7.4), (0, 1.0, 1.25, 9.4)):
        tower(s, dx * k, dy + ey * k, r, h, wall, roof, k, tip, 2.4)
    s.add(box(), glow or "6b4a2e", 0, dy - 2.35 * k, 0, (1.5 * k, 0.3 * k, 2.2 * k), emit=1.2 if glow else 0)
    s.add(box(), tip, 0, dy - 2.5 * k, 2.2 * k, (2.0 * k, 0.3 * k, 0.35 * k), metal=0.2)
    keep(s, 0, dy, 5 * k)


def sky_citadel(s):
    castle(s, "fdf9f0", "3f86e0", "ffc93c", 1.05)
    for dx, dy, dz, k in ((-9, 8, 0.6, 1.3), (9, 8.5, 0.6, 1.4), (-6.5, 13.5, 0.8, 1.6), (6.8, 13.5, 0.8, 1.6)):
        puff(s.v(dx, dy, dz), k, seed=int(dx + 20))
        keep(s, dx, dy, 2.4)
    for dx, dy in ((-6.6, 3.4), (6.6, 3.4)):
        s.add(lathe([(0.5, 0), (0.3, 0.3), (0.22, 3.2), (0.3, 3.3)], 10), "ffd45a", dx, dy, metal=0.2)
        put(prism([(0, 0), (1.7, -0.15), (1.2, -0.75), (1.7, -1.35), (0, -1.5)], 0.1, "flag"), mat("3f86e0"), s.v(dx, dy, 3.2), 1)
        keep(s, dx, dy, 1)
    scatter(s, 15, 13, lambda x, y: tree(s, x, y, rng.uniform(0.7, 0.95), "7fc65c", "b7e57c"), 1.8)


def eclipse_realm(s):
    castle(s, "8a6cc4", "3a2260", "ffc93c", 0.95, 8.6, "ff7a4a")
    sun = s.v(0, 14, 11.5)
    put(ball(4), mat("1b0f2e", 0.8), sun, 2.6)
    ring(2.9, 0.34, mat("ffc24a", 0.4, 3.0), sun, math.pi / 2 - (math.pi / 2 - TILT), math.pi / 2)
    for i in range(16):
        a = math.tau * i / 16
        r = 3.9 if i % 2 else 3.6
        w = Vector((math.cos(a), 0, math.sin(a)))
        put(ball(2), mat("ffdd8a", 0.4, 2.5), sun + w * r, 0.26 if i % 2 else 0.16)
    for dx, dy, k, l in ((-9.5, 4.0, 1.0, -0.3), (9.6, 4.2, 1.0, 0.3), (-8.3, 3.5, 0.6, 0.2), (8.4, 3.6, 0.65, -0.2)):
        crystal(s, dx, dy, k, "ff5ab0", l, emit=0.5)
        keep(s, dx, dy, 1.2)
    scatter(s, 12, 13, lambda x, y: pine(s, x, y, rng.uniform(0.7, 1.0), "5a3c98"), 1.9)
    scatter(s, 8, 13, lambda x, y: bare(s, x, y, rng.uniform(0.6, 0.85), "3a2850"), 2.0)


def petals(s, dx, dy, dz, r, n, c, up, k=1.0):
    for i in range(n):
        a = math.tau * (i + 0.5 * (dz > 0.6)) / n
        o = put(ball(3), mat(c, 0.6, 0.08), s.v(dx, dy, dz), 1)
        o.matrix_world = (Matrix.Translation(s.v(dx, dy, dz)) @ Matrix.Rotation(a, 4, "Z") @ Matrix.Rotation(-up, 4, "Y")
                          @ Matrix.Translation((r * k, 0, 0)) @ Matrix.Diagonal((r * k, 0.62 * r * k, 0.16 * r * k, 1)))


def lotus_sanctum(s):
    s.add(lathe([(6.4, 0), (6.4, 0.3), (6.0, 0.3)], 40), "fff2f7", 0, 9)
    s.add(lathe([(6.0, 0), (6.0, 0.05)], 40), "7fd6ea", 0, 9, 0.26, rough=0.2)
    petals(s, 0, 9, 0.5, 2.5, 12, "ff8fc0", 0.25)
    petals(s, 0, 9, 0.8, 2.2, 10, "ffb0d4", 0.62)
    petals(s, 0, 9, 1.0, 1.8, 8, "ffd6e8", 0.98)
    gold = "ffc93c"
    s.add(lathe([(1.5, 0), (1.6, 0.5), (1.1, 1.0), (1.25, 1.4), (0.8, 2.3), (0.9, 2.6), (0.5, 3.8), (0.2, 5.6), (0, 7.4)], 20), gold, 0, 9, 1.4, 1.1, metal=0.25, rough=0.35)
    ring(3.0, 0.16, mat("fff0b0", 0.4, 1.6), s.v(0, 9.5, 7.4), math.pi / 2, math.pi / 2)
    keep(s, 0, 9, 6.5)
    for dx, dy, k in ((-9.2, 5, 0.6), (9.3, 5.2, 0.6), (-7.6, 2.9, 0.4), (7.8, 2.9, 0.42)):
        petals(s, dx, dy, 0.15, 1.6, 8, "ff8fc0", 0.35, k)
        petals(s, dx, dy, 0.25, 1.3, 7, "ffd6e8", 0.85, k)
        keep(s, dx, dy, 1.4)
    scatter(s, 18, 13.5, lambda x, y: tree(s, x, y, rng.uniform(0.7, 1.0), "f58fc0", "ffc3de"), 1.8)


def drowned_abyss(s):
    coral = ["ff7a8a", "ff9f5a", "c77aff", "ffd25a"]

    def reef(x, y, k=None):
        at, c = s.v(x, y), mat(rng.choice(coral), 0.6, 0.15)
        k = k or rng.uniform(0.7, 1.1)
        for a in range(5):
            w = Vector((math.cos(a * 1.3), math.sin(a * 1.3) * 0.5, 0))
            tube([at, at + (w * 0.5 + Vector((0, 0, 0.8))) * k, at + (w * 0.9 + Vector((0, 0, 1.9 - 0.2 * (a % 3)))) * k], (0.24 * k, 0.14 * k), c)
    # A temple half under water, the sea king's trident over it.
    x, y = 0, 10.5
    top = s.p + Vector((x, y, 0))
    for k in range(6):
        px = -3.4 + k * 1.36
        put(lathe([(0.5, 0), (0.38, 0.3), (0.34, 3.5 - (1.4 if k == 5 else 0)), (0.5, 3.7 - (1.4 if k == 5 else 0))], 12), mat("bfe9e4"), top + Vector((px, -1.2, -0.3)))
    put(box(), mat("a9dcd8"), top + Vector((-0.55, 0, 3.3)), (6.6, 3.2, 0.5))
    put(gable(), mat("2f9aa8"), top + Vector((-0.55, 0, 3.8)), (7.0, 3.4, 2.2))
    pole = top + Vector((0, 0.4, 0))
    gold = mat("ffd04a", 0.35, 0.5, 0.2)
    tube([pole + Vector((0, 0, 4)), pole + Vector((0, 0, 7)), pole + Vector((0, 0, 11.5))], 0.2, gold)
    for side in (-1, 1):
        tube([pole + Vector((0, 0, 7.6)), pole + Vector((side * 1.5, 0, 7.8)), pole + Vector((side * 1.5, 0, 9.0)), pole + Vector((side * 1.4, 0, 11.0))], 0.19, gold)
    for px in (-1.4, 0, 1.4):
        put(lathe([(0.45, 0), (0, 1.1)], 4), gold, pole + Vector((px, 0, 10.9 if px else 11.4)))
    for side, yy, h in ((-1, 4.6, 4.2), (1, 4.2, 4.6), (-1, 14.0, 3.6)):
        at = s.p + Vector((side * 6.6, yy, -0.5))
        tube([at, at + Vector((side * 0.9, 0, h * 0.5)), at + Vector((0, 0, h * 0.85)), at + Vector((-side * 1.3, 0, h * 0.9)), at + Vector((-side * 1.2, 0, h * 0.65))], (0.75, 0.16), mat("8b5bd0", 0.4))
    for dx, dy, dz in ((-9.5, 9, 4.5), (9.6, 10, 5.2)):
        put(lathe([(0.9, 0), (1.05, 0.2), (0.85, 0.75), (0.45, 1.05), (0, 1.15)], 16), mat("ffb0ee", 0.3, 0.7), s.v(dx, dy, dz))
        for a in range(5):
            at = s.v(dx + math.cos(a * 1.25) * 0.55, dy + math.sin(a * 1.25) * 0.55, dz + 0.1)
            tube([at, at + Vector((0.15, 0, -0.8)), at + Vector((-0.1, 0, -1.7))], 0.07, mat("ffd6f6", 0.3, 0.7))
    keep(s, 0, 10, 7)
    scatter(s, 17, 14, lambda a, b: reef(a, b), 1.8)
    scatter(s, 8, 13, lambda a, b: rock(s, a, b, rng.uniform(0.4, 0.8), "2a6f7c"), 1.5)


def pagoda(s, dx, dy, tiers, wall, roof, k=1.0, trim="ffc93c", grow=1.0):
    z = 0.0
    s.add(box(), "efe2cc", dx, dy, 0, (6.2 * k * grow, 4.6 * k * grow, 0.6 * k))
    z = 0.5
    for i in range(tiers):
        w = (1 - 0.2 * i) * grow
        s.add(box(), wall, dx, dy, z * k, (3.9 * w * k, 2.9 * w * k, 1.9 * k))
        s.add(box(), "ffd98a", dx, dy - 1.5 * w * k, (z + 0.35) * k, (0.9 * w * k, 0.14 * k, 1.1 * k), emit=0.9)
        s.add(lathe([(0.72 * 3.9 * w, 0.28), (0.705 * 3.5 * w, 0.2), (0.6 * 3.0 * w, 0.62), (0.3 * 3.9 * w, 1.15)], 4, 20), roof, dx, dy, (z + 1.7) * k, (k, 0.8 * k, k))
        s.add(lathe([(0.735 * 3.9 * w, 0.2), (0.735 * 3.9 * w, 0.34)], 4, 20), trim, dx, dy, (z + 1.68) * k, (k, 0.8 * k, k), metal=0.2)
        z += 2.65
    s.add(lathe([(0.35, 0), (0.18, 0.5), (0.3, 0.8), (0, 2.0)], 10), trim, dx, dy, (z - 0.15) * k, k, metal=0.3, rough=0.35)


def torii(s, dx, dy, k=1.0, c="e23c2e"):
    for side in (-1, 1):
        s.add(lathe([(0.32, 0), (0.24, 3.4)], 10), c, dx + side * 1.5 * k, dy, 0, k)
    s.add(box(), c, dx, dy, 2.5 * k, (3.6 * k, 0.3 * k, 0.32 * k))
    at = s.v(dx, dy, 3.4 * k)
    tube([at + Vector((-2.6, 0, 0.45)) * k, at + Vector((-1.3, 0, 0.05)) * k, at + Vector((1.3, 0, 0.05)) * k, at + Vector((2.6, 0, 0.45)) * k], 0.27 * k, mat(c))


def sky_dragon_isle(s):
    isle(s, SPOTS["sky_dragon_isle"][2], GROUND["sky_dragon_isle"], "a98a78", 4)
    pagoda(s, 1.2, 8.2, 3, "fff2dc", "1f9a8c", 1.05)
    torii(s, 0, 3.2, 0.95)
    gold = mat("ffc02e", 0.35, 0.25, 0.15)
    c = s.v(1.2, 8.2, 0)
    pts = []
    for i in range(40):
        t = i / 39
        a = -0.6 + t * math.tau * 1.9
        pts.append(c + Vector((math.cos(a) * (4.6 - 1.7 * t), math.sin(a) * (3.7 - 1.4 * t), 1.0 + 7.2 * t)))
    tube(pts, (0.16, 0.62), gold)
    for i in range(3, 39, 2):
        put(lathe([(0.2, 0), (0, 0.65)], 5), mat("ff6a2e"), pts[i] + Vector((0, 0, 0.25 + 0.3 * i / 39)))
    head = pts[-1]
    put(ball(3), gold, head + Vector((0.2, -0.5, 0.2)), (1.0, 1.15, 0.85))
    put(ball(3), gold, head + Vector((0.25, -1.4, -0.05)), (0.62, 0.85, 0.5))
    for side in (-1, 1):
        put(ball(2), mat("20302a", 0.3), head + Vector((0.2 + side * 0.5, -1.15, 0.5)), 0.17)
        tube([head + Vector((0.2 + side * 0.4, -0.3, 0.7)), head + Vector((0.2 + side * 0.9, 0.3, 1.5)), head + Vector((0.2 + side * 0.8, 0.4, 2.1))], (0.17, 0.04), mat("fff0d0"))
    for dx, dy, k in ((-8.3, 4.6, 0.95), (-6.9, 8.0, 1.05), (8.8, 5.6, 0.95), (7.4, 1.6, 0.75), (-4.3, 11.2, 0.95), (7.3, 9.9, 0.95), (-8.6, 1.2, 0.65)):
        tree(s, dx, dy, k, "f28ab4", "ffc0d8")


def heaven_realm(s):
    isle(s, SPOTS["heaven_realm"][2], GROUND["heaven_realm"], "d8c6b4", 6)
    white, gold = "fffaf0", "ffc93c"
    for i in range(4):
        s.add(box(), white, 0, 8.8, 0.45 * i, (11.5 - 1.1 * i, 7.0 - 0.9 * i, 0.5))
    for k in range(6):
        px = -3.25 + k * 1.3
        s.add(lathe([(0.42, 0), (0.32, 0.25), (0.28, 3.0), (0.42, 3.2)], 12), white, px, 6.8, 1.8)
    s.add(box(), "fff0cf", 0, 9.2, 1.7, (6.4, 3.2, 3.2))
    s.add(box(), "ffdf8a", 0, 7.5, 1.8, (1.4, 0.3, 2.3), emit=1.0)
    s.add(lathe([(5.9, 0.35), (5.6, 0.15), (3.6, 1.35), (2.7, 1.9)], 4, 20), gold, 0, 8.7, 4.9, (1, 0.72, 1), metal=0.25, rough=0.4)
    s.add(box(), white, 0, 8.9, 6.6, (3.6, 2.2, 1.5))
    s.add(lathe([(3.9, 0.35), (3.7, 0.15), (2.0, 1.2), (0.25, 2.2)], 4, 20), gold, 0, 8.8, 7.9, (1, 0.72, 1), metal=0.25, rough=0.4)
    s.add(lathe([(0.4, 0), (0.2, 0.7), (0.35, 1.0), (0, 2.6)], 12), gold, 0, 8.8, 10.0, metal=0.3, rough=0.3)
    halo = s.v(0, 10.8, 9.4)
    ring(5.2, 0.2, mat("fff0b0", 0.4, 1.8), halo, math.pi / 2, math.pi / 2)
    for i in range(20):
        a = math.tau * i / 20
        put(lathe([(0.26, 0), (0, 1.5)], 5), mat("ffdc7a", 0.4, 1.0), halo + Vector((math.cos(a), 0, math.sin(a))) * 5.6, 1, 0, math.pi / 2 - a)
    for side in (-1, 1):
        s.add(lathe([(0.55, 0), (0.35, 0.3), (0.25, 2.7), (0.45, 2.9)], 12), white, side * 8.2, 4.2)
        s.add(ball(3), "9fe8ff", side * 8.2, 4.2, 3.4, 0.55, emit=1.2)
        puff(s.v(side * 9.6, 8.6, 0.3), 1.5, seed=3 + side)
        puff(s.v(side * 6.6, 0.9, 0.1), 0.95, seed=8 + side)
    puff(s.v(0, 13.6, 0.6), 2.1, seed=4, n=8)


def underworld(s):
    pagoda(s, 0, 9.6, 3, "7a1f2b", "1f1420", 1.25, "ffb52e", 1.35)
    keep(s, 0, 9.6, 5.5)
    torii(s, 0, 4.0, 1.1, "2a1420")
    for side in (-1, 1):
        at = s.v(side * 5.6, 9.6, 1.0)
        tube([at, at + Vector((side * 1.8, 0, 2.5)), at + Vector((side * 1.4, 0, 5.5)), at + Vector((side * 0.1, 0, 7.4))], (0.8, 0.06), mat("e9d9c0"))
        for k in range(3):
            dx, dy = side * (4.6 + 2.3 * k), 3.4 + 0.5 * k
            s.add(lathe([(0.2, 0), (0.13, 1.9)], 8), "2a1420", dx, dy)
            s.add(ball(3), "ff5a2e", dx, dy, 2.3, (0.5, 0.5, 0.62), emit=2.2)
            keep(s, dx, dy, 1)
    for dx, dy, k in ((-11.3, 1.2, 0.8), (11.6, 1.0, 0.8)):
        spikes(s, dx, dy, "3a1c2a", 5, k)
        keep(s, dx, dy, 1.6)
    scatter(s, 13, 13, lambda x, y: rock(s, x, y, rng.uniform(0.45, 0.95), rng.choice(["3a1a26", "4a2230"])), 1.6)
    scatter(s, 6, 12.5, lambda x, y: bare(s, x, y, 0.8, "241018"), 2.3)


def lay_trail():
    """Pale stones from map to map, on land, over the water and up to the floating isles."""
    for i, t in enumerate(TRAILS):
        a, b = ORDER[i], ORDER[i + 1]
        za, zb = SPOTS[a][3] or ground(*BASE[a][:2]), SPOTS[b][3] or ground(*BASE[b][:2])
        pa, pb = board(*SPOTS[a][:2], za), board(*SPOTS[b][:2], zb)
        path = []
        for j, p in enumerate(t):
            u = j / (len(t) - 1)
            if a in AFLOAT or b in AFLOAT:
                # In the air the way is a bow between its two real ends.
                off = p - (BASE[a] * (1 - u) + BASE[b] * u)
                q = pa * (1 - u) + pb * u + off
                q.z = max(za * (1 - u) + zb * u + 1.5 * math.sin(math.pi * u), 0.3 if u in (0, 1) else ground(q.x, q.y) + 0.25)
            else:
                q = Vector((p.x, p.y, max(ground(p.x, p.y), 0.2)))
            path.append(q)
        run, want = 0.0, 3.4
        total = sum((path[j + 1] - path[j]).length for j in range(len(path) - 1))
        for j in range(len(path) - 1):
            d = (path[j + 1] - path[j]).length
            while want <= run + d and want < total - 3.0:
                q = path[j].lerp(path[j + 1], (want - run) / d)
                put(lathe([(0.72, 0), (0.8, 0.12), (0.74, 0.34), (0.5, 0.4)], 14), mat("fff6df", 0.8, 0.12), q + Vector((0, 0, -0.05)), (1, 0.95, 1))
                want += 2.1
            run += d


def sea_life():
    """Ships and little islands on the open water."""
    for px, py, k, yaw in ((62, 101, 1.0, 0.3), (24, 24, 0.9, -0.4), (120, 20, 0.9, 0.2), (232, 104, 1.0, -0.3), (325, 101, 0.9, 0.3)):
        at = board(px / BIG, py / BIG)
        put(lathe([(0.5, 0), (1.25, 0.45), (1.4, 0.95), (1.25, 0.95), (1.1, 0.7)], 16), mat("9a5f38"), at, (1.5 * k, 0.75 * k, k), yaw)
        put(lathe([(0.1, 0), (0.07, 4.2)], 8), mat(WOOD), at + Vector((0, 0, 0.5)), k)
        for z, w in ((1.2, 1.5), (2.9, 1.1)):
            o = put(ball(3), mat("fff8ea", 0.8, 0.1), at, 1)
            o.matrix_world = Matrix.Translation(at + Vector((0, -0.1, (z + 0.9) * k))) @ Matrix.Rotation(yaw, 4, "Z") @ Matrix.Diagonal((w * k, 0.32 * k, 0.85 * k, 1))
        put(prism([(0, 0), (0.9, 0.25), (0, 0.5)], 0.08, "pennon"), mat("e8413c"), at + Vector((0, 0, 4.6 * k)), k)
    for px, py, k, green in ((92, 104, 1.0, True), (186, 104, 0.9, False), (66, 17, 0.9, True), (262, 15, 1.0, True), (205, 12, 0.8, True), (286, 104, 0.9, True)):
        at = board(px / BIG, py / BIG)
        put(lathe([(3.4, -0.1), (2.9, 0.16), (1.4, 0.42), (0, 0.5)], 26), mat("f3dca4", 0.9), at, (k, 0.8 * k, k))
        put(lathe([(3.9, 0), (3.9, 0.04)], 26), mat("a9f2ee", 0.5), at, (k, 0.82 * k, k))
        if green:
            put(lathe([(1.9, 0), (1.6, 0.4), (0, 0.75)], 22), mat("8fd14f", 0.9), at + Vector((0.2, 0.3, 0.3)), (k, 0.8 * k, k))
            tip = at + Vector((0.9, 0.2, 3.4 * k))
            tube([at + Vector((0, 0.2, 0.4)), at + Vector((0.2, 0.2, 2.0 * k)), tip], (0.24 * k, 0.15 * k), mat("a87445"))
            for i in range(7):
                a = math.tau * i / 7
                w = Vector((math.cos(a), math.sin(a), 0))
                tube([tip, tip + (w * 0.9 + Vector((0, 0, 0.5))) * k, tip + (w * 1.7 + Vector((0, 0, -0.5))) * k], (0.24 * k, 0.05 * k), mat("4fae48"))
        else:
            for dx, dy, r in ((0, 0, 1.0), (1.0, -0.3, 0.7), (-0.9, 0.2, 0.6)):
                put(ball(1, 0.25, 3), mat("6f6a86"), at + Vector((dx, dy, 0.5)), r * k)


def frame_clouds():
    for px, py, k, seed in ((6, 9, 3.2, 1), (28, 5, 2.4, 2), (62, 7, 2.6, 3), (112, 12, 2.4, 4), (128, 4, 2.8, 5), (186, 9, 2.6, 6), (227, 6, 2.6, 7),
                            (262, 10, 2.8, 8), (301, 7, 2.6, 9), (355, 8, 3.4, 10), (4, 103, 3.0, 11), (57, 104, 2.4, 12), (104, 104, 2.6, 13), (152, 105, 2.5, 14),
                            (212, 102, 2.9, 15), (252, 103, 2.6, 16), (314, 103, 2.9, 17), (358, 105, 3.0, 18), (20, 32, 2.0, 19), (193, 27, 1.9, 20), (316, 78, 1.7, 21)):
        puff(board(px / BIG, py / BIG, 13), k * 0.85, seed=seed, n=7)


# --- The picture ----------------------------------------------------------------------------
lay_land()
lay_sea()
for fn in (town, meadow, dark_forest, desert, snow, volcano, graveyard, swamp, storm, sky, abyss, void, dawn_forest, crystal_valley, sky_citadel,
           eclipse_realm, lotus_sanctum, drowned_abyss, sky_dragon_isle, heaven_realm, underworld):
    each(fn)
lay_trail()
sea_life()
frame_clouds()

spots = {}
for k, v in SPOTS.items():
    spots[k] = [round(v[0] / W, 4), round(v[1] / H, 4)]
json.dump(spots, open(OUT.rsplit(".", 1)[0] + ".json", "w"))

sun = bpy.data.lights.new("sun", "SUN")
sun.energy = 2.9
sun.angle = math.radians(7)
sun.color = (1.0, 0.95, 0.86)
so = bpy.data.objects.new("sun", sun)
so.rotation_euler = (math.radians(38), math.radians(-24), math.radians(0))
root.objects.link(so)
scene.world = bpy.data.worlds.new("sky")
scene.world.use_nodes = True
bg = scene.world.node_tree.nodes["Background"]
bg.inputs[0].default_value = (0.62, 0.78, 1.0, 1)
bg.inputs[1].default_value = 0.8

cam = bpy.data.cameras.new("cam")
cam.type = "ORTHO"
cam.ortho_scale = W
cam.clip_end = 1000
co = bpy.data.objects.new("cam", cam)
# Looks at the middle of the picture from the south, tilted.
mid = Vector((W / 2, 0, 0))
view_up = Vector((0, SIN, COS))
ahead = Vector((0, COS, -SIN))
co.matrix_world = Matrix.Translation(mid + view_up * (H / 2) - ahead * 300) @ Matrix((Vector((1, 0, 0)), view_up, -ahead)).transposed().to_4x4()
root.objects.link(co)
scene.camera = co

scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = SAMPLES
scene.cycles.use_denoising = True
scene.cycles.max_bounces = 4
scene.cycles.diffuse_bounces = 2
scene.render.threads_mode = "FIXED"
scene.render.threads = 3
scene.render.resolution_x = int(FULL[0] * SCALE)
scene.render.resolution_y = int(FULL[1] * SCALE)
if STRIP:
    scene.render.use_border = True
    scene.render.use_crop_to_border = True
    scene.render.border_min_x, scene.render.border_max_x = STRIP[0], STRIP[1]
    scene.render.border_min_y, scene.render.border_max_y = 0, 1
scene.view_settings.view_transform = "Standard"
scene.view_settings.look = "None"
scene.view_settings.exposure = 0.0
scene.render.image_settings.file_format = "PNG"
scene.render.filepath = OUT
bpy.ops.render.render(write_still=True)
print("DONE", len(root.objects))
