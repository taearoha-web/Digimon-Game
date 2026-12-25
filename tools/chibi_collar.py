"""Lets the dye of the worn armour reach the two original heroes' own collar and shoulder
plate (chibi_boy, chibi_girl), which stayed grey, red or brown under every outfit:
  python tools/chibi_collar.py        (numpy + Pillow; then import twice in Godot)
The dye mask (vertex colour R) fades out towards the head, half way up the collar: every
cloth vertex of the collar takes the full dye. The collar's piping and the boy's shoulder
plate are painted in skin-like beige, which the outfit shader leaves alone: their texels
turn to plain steel grey (the boy's; the girl's gold piping stays). Skin, hair and shirt are not touched. Runs once: a second run
finds nothing left to change."""
import io, json, os, struct
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'models', 'heroes')
TYPE = {5126: np.float32, 5123: np.uint16, 5121: np.uint8, 5125: np.uint32}
SIZE = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}


def load(path):
    d = open(path, 'rb').read()
    n = struct.unpack('<I', d[12:16])[0]
    j = json.loads(d[20:20 + n])
    return j, bytearray(d[28 + n:28 + n + struct.unpack('<I', d[20 + n:24 + n])[0]])


def view(j, b, i):
    a = j['accessors'][i]
    v = j['bufferViews'][a['bufferView']]
    assert not v.get('byteStride') or v['byteStride'] == SIZE[a['type']] * np.dtype(TYPE[a['componentType']]).itemsize
    return np.frombuffer(b, TYPE[a['componentType']], a['count'] * SIZE[a['type']],
                         v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(a['count'], -1)


def save(path, j, b, image):
    """Writes the glb back with a new picture in its image's buffer view."""
    k = j['images'][0]['bufferView']
    v = j['bufferViews'][k]
    at, old = v.get('byteOffset', 0), v['byteLength']
    room = min([w['byteOffset'] for w in j['bufferViews'] if w.get('byteOffset', 0) > at] + [len(b)])
    fill = image + b'\0' * (-len(image) % 8)
    shift = len(fill) - (room - at)
    b[at:room] = fill
    v['byteLength'] = len(image)
    for w in j['bufferViews']:
        if w.get('byteOffset', 0) > at:
            w['byteOffset'] += shift
    j['buffers'][0]['byteLength'] = len(b)
    head = json.dumps(j, separators=(',', ':'), ensure_ascii=False).encode()
    head += b' ' * (-len(head) % 4)
    b += b'\0' * (-len(b) % 4)
    with open(path, 'wb') as f:
        f.write(struct.pack('<4sII', b'glTF', 2, 28 + len(head) + len(b)))
        f.write(struct.pack('<I4s', len(head), b'JSON') + head)
        f.write(struct.pack('<I4s', len(b), b'BIN\0') + b)


def cross(a, c):
    return a[..., 0] * c[..., 1] - a[..., 1] * c[..., 0]


def hsv(c):
    top, low = c.max(-1), c.min(-1)
    return np.where(top > 0, (top - low) / np.maximum(top, 1e-6), 0), top


def run(name, jacket, picture):
    path = os.path.join(ROOT, name + '.glb')
    j, b = load(path)
    prim = j['meshes'][0]['primitives'][0]
    at, uv, dye = (view(j, b, prim['attributes'][k]) for k in ('POSITION', 'TEXCOORD_0', 'COLOR_0'))
    tris = view(j, b, prim['indices']).reshape(-1, 3).astype(int)
    v = j['bufferViews'][j['images'][0]['bufferView']]
    img = np.asarray(Image.open(io.BytesIO(bytes(b[v.get('byteOffset', 0):v.get('byteOffset', 0) + v['byteLength']]))).convert('RGB')).astype(np.float32) / 255
    h, w = img.shape[:2]
    full = 65535 if dye.dtype == np.uint16 else (255 if dye.dtype == np.uint8 else 1)
    red = dye[:, 0] / full

    def texel(p):
        return img[(p[..., 1] * h).astype(int) % h, (p[..., 0] * w).astype(int) % w]

    mid = texel(uv[tris].mean(1))
    pos, r3 = at[tris].mean(1), red[tris].mean(1)
    sat, top = hsv(mid)
    collar = (pos[:, 1] > 0.55) & (pos[:, 1] < 0.668) & (r3 > 0.12)
    cloth = collar & jacket(mid) & (r3 < 0.999) & (np.abs(pos[:, 0]) < 0.125)
    piping = (name == 'chibi_boy') & collar & (sat < 0.33) & (top > 0.33) & (np.abs(pos[:, 0]) > 0.045) & (pos[:, 1] > 0.575)
    plate = np.zeros(len(tris), bool)
    if name == 'chibi_boy':
        plate = (pos[:, 0] > 0.1) & (pos[:, 1] > 0.53) & (pos[:, 1] < 0.64) & (r3 > 0.8) & (sat < 0.5) & (top > 0.3)
    fresh = np.array(dye)
    for t in np.where(cloth | piping)[0]:
        fresh[tris[t], 0] = full
    # The texels of the piping and the plate, a texel wider than their triangles.
    paint = np.zeros((h, w), bool)
    for t in np.where(piping | plate)[0]:
        p = uv[tris[t]] * [w, h]
        x0, y0 = np.floor(p.min(0) - 1).astype(int)
        x1, y1 = np.ceil(p.max(0) + 1).astype(int)
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1))
        q = np.stack([gx + 0.5, gy + 0.5], -1)
        d = cross(p[1] - p[0], p[2] - p[0])
        if abs(d) < 1e-6:
            continue
        l1, l2 = cross(q - p[0], p[2] - p[0]) / d, cross(p[1] - p[0], q - p[0]) / d
        m = (l1 > -0.15) & (l2 > -0.15) & (l1 + l2 < 1.15)
        paint[gy[m] % h, gx[m] % w] = True
    s2, t2 = hsv(img)
    paint &= (s2 > 0.05) & (s2 < 0.6) & (img[..., 0] > img[..., 2])
    lum = img @ np.array([0.299, 0.587, 0.114], np.float32)
    img[paint] = np.clip(lum[paint][:, None] * np.array([0.98, 0.995, 1.04]), 0, 1)
    out = io.BytesIO(bytes(b[v.get('byteOffset', 0):v.get('byteOffset', 0) + v['byteLength']]))
    if paint.any():
        out = io.BytesIO()
        Image.fromarray((img * 255 + 0.5).astype(np.uint8)).save(out, 'JPEG', quality=91, subsampling=0)
    a = j['accessors'][prim['attributes']['COLOR_0']]
    o = j['bufferViews'][a['bufferView']].get('byteOffset', 0) + a.get('byteOffset', 0)
    raw = fresh.tobytes()
    changed = int((fresh != dye).any(1).sum())
    del at, uv, dye, red
    b = bytearray(b)
    b[o:o + len(raw)] = raw
    print(name, 'vertices dyed', changed, 'texels turned grey', int(paint.sum()))
    save(path, j, b, out.getvalue())
    if paint.any():
        open(os.path.join(ROOT, picture), 'wb').write(out.getvalue())


run('chibi_boy', lambda c: c[:, 2] > c[:, 0] * 1.05, 'chibi_boy_chibi_fantasy_figure_3d_model_basecolor.jpg')
run('chibi_girl', lambda c: (c[:, 0] > c[:, 1] * 1.75) & (c[:, 0] > 0.2), 'chibi_girl_chibi_adventurer_figure_3d_model_basecolor.jpg')
