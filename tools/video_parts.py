#!/usr/bin/env python3
"""Runs tests/tools/video_parts.tscn with a debugger attached and adds the engine's own list
of every texture on the GPU (path, size, format, bytes), sorted, with who holds it.
  tools/video_parts.py GODOT TREE OUT SITUATION [args of smooth_probe / video_parts...]
Needs a display (xvfb-run). RES (844x390) and T (seconds) from the environment."""
import collections, os, re, socket, struct, subprocess, sys

godot, tree, out, args = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]


def dec(b, o):
    h, = struct.unpack_from('<I', b, o); o += 4
    t = h & 0xff; big = h & (1 << 16)
    if t == 0: return None, o
    if t == 1: return bool(struct.unpack_from('<I', b, o)[0]), o + 4
    if t == 2: return (struct.unpack_from('<q', b, o)[0], o + 8) if big else (struct.unpack_from('<i', b, o)[0], o + 4)
    if t == 3: return (struct.unpack_from('<d', b, o)[0], o + 8) if big else (struct.unpack_from('<f', b, o)[0], o + 4)
    if t in (4, 21):
        n, = struct.unpack_from('<I', b, o); o += 4
        return b[o:o + n].decode('utf8', 'replace'), o + ((n + 3) & ~3)
    if t == 28:
        n, = struct.unpack_from('<I', b, o); o += 4; r = []
        for _ in range(n & 0x7fffffff):
            v, o = dec(b, o); r.append(v)
        return r, o
    raise ValueError(t)


def text(s):
    b = s.encode()
    return struct.pack('<II', 4, len(b)) + b + b'\0' * (-len(b) % 4)


ASK = struct.pack('<II', 28, 3) + text('servers:memory') + struct.pack('<Ii', 2, 1) + struct.pack('<II', 28, 0)
srv = socket.socket(); srv.bind(('127.0.0.1', 0)); srv.listen(1)
log = open(out + '.log', 'w')
p = subprocess.Popen(['timeout', os.environ.get('T', '400'), 'xvfb-run', '-a', '-s', '-screen 0 2600x1300x24', godot, '--remote-debug', 'tcp://127.0.0.1:%d' % srv.getsockname()[1],
    '--rendering-driver', 'opengl3', '--audio-driver', 'Dummy', '--fixed-fps', '60', '--resolution', os.environ.get('RES', '844x390'), '--path', tree, 'res://tests/tools/video_parts.tscn', '--'] + args, stdout=log, stderr=log)
srv.settimeout(120)
c, _ = srv.accept(); c.settimeout(400)
buf = b''; tex = None
while True:
    while len(buf) >= 4 and len(buf) >= 4 + struct.unpack_from('<I', buf)[0]:
        n = struct.unpack_from('<I', buf)[0]; m = buf[4:4 + n]; buf = buf[4 + n:]
        if tex is None and b'PARTS ready' in m: c.sendall(struct.pack('<I', len(ASK)) + ASK)
        try: v, _ = dec(m, 0)
        except Exception: continue
        if v[0] == 'servers:memory_usage': tex = v[2]
        elif v[0] == 'error': log.write('SCRIPT ERROR (debugger) %s\n' % str(v[2])[:400]); log.flush()
        elif v[0] == 'debug_enter':  # a script error stops the game under a debugger: go on
            log.write('SCRIPT ERROR (stopped) %s\n' % str(v[2])[:400]); log.flush()
            go = struct.pack('<II', 28, 3) + text('continue') + struct.pack('<Iq', 2 | 1 << 16, v[1]) + struct.pack('<II', 28, 0)
            c.sendall(struct.pack('<I', len(go)) + go)
    try: x = c.recv(1 << 20)
    except Exception: break
    if not x: break
    buf += x
p.wait()
lines = [l.rstrip('\n') for l in open(out + '.log', errors='replace')]
keep = re.compile(r'^(PARTS|MESH|SKINNED|MULTI|SUM|BYOWNER|VIEWPORT|LIGHT|GLYPHS|SMOOTH)')
refs = [l.split(' ', 2)[2] for l in lines if l.startswith('TEXREF ')]
with open(out + '.txt', 'w') as f:
    f.write('\n'.join(l for l in lines if keep.match(l)) + '\n')
    if tex is None:
        f.write('NO TEXTURE LIST\n'); sys.exit(1)
    rows = [tex[i:i + 4] for i in range(1, len(tex), 4)]  # path, format, type, bytes
    by = collections.defaultdict(lambda: [0, 0])
    kind = collections.defaultdict(lambda: [0, 0])
    for path, fmt, _, size in rows:
        by[(path, fmt)][0] += size; by[(path, fmt)][1] += 1
        kind[re.sub(r'^\S+ ', '', fmt)][0] += size; kind[re.sub(r'^\S+ ', '', fmt)][1] += 1
    f.write('TEX %d textures %.2f MB\n' % (len(rows), sum(r[3] for r in rows) / 1048576))
    for k, v in sorted(kind.items(), key=lambda x: -x[1][0]): f.write('TEXFORMAT %7.2f MB %4d %s\n' % (v[0] / 1048576, v[1], k))
    where = collections.defaultdict(lambda: [0, 0])
    for path, fmt, _, size in rows:
        d = '/'.join(path.replace('res://', '').split('::')[0].split('/')[:3]) if path else 'made at run time (or a font, a render target)'
        where[d][0] += size; where[d][1] += 1
    for k, v in sorted(where.items(), key=lambda x: -x[1][0]): f.write('TEXWHERE %7.2f MB %4d %s\n' % (v[0] / 1048576, v[1], k))
    for (path, fmt), v in sorted(by.items(), key=lambda x: -x[1][0])[:int(os.environ.get('TOP', '120'))]:
        size = fmt.split(' ')[0]
        who = [r for r in refs if (path and path in r) or (not path and r.startswith(size + ' '))]
        f.write('TEXTOP %7.3f MB x%d %s %s <- %s\n' % (v[0] / 1048576, v[1], fmt, path or '(no path)', ' ;; '.join(sorted(set(w.split(' | ')[-1] + (' [cache]' if ' cache ' in w else '') for w in who))[:3])))
