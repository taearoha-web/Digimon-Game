extends RefCounted
## เกาะลอยฟ้าเทพมังกร (eastern dragons on a green isle in the clouds) and ดินแดนเทวาลัย
## (the Thai heaven: crowns, sashes and gold on a near-white ground).
const T := preload("res://tools/monster_sculpt/toon_sculpt.gd")
const IDS := ["cloud_whelp", "jade_drake", "gold_wyrmling", "cloud_kirin", "storm_wyvern", "shrine_dragon", "emerald_elder", "dragon_god",
	"heaven_lantern", "heaven_hound", "golden_hamsa", "jade_yaksha", "cloud_hermit", "heaven_gatekeeper", "celestial_naga", "heaven_monkey_king"]

const GOLD := Color("d99a2a")
const GOLD_HI := Color("f0c050")
const GOLD_LOW := Color("94561a")
const PUFF := Color("c3cbe4")
const PUFF_LOW := Color("8d9cc8")


# --- shared builders ---------------------------------------------------------------------

## `keys` (rows of numbers) smoothed into n + 1 rows.
static func _smooth(keys: Array, n: int) -> Array:
	var out := []
	var last := keys.size() - 1
	for i in n + 1:
		var f := float(i) / float(n) * float(last)
		var k := mini(int(f), last - 1)
		var row := []
		for q in (keys[0] as Array).size():
			row.append(cubic_interpolate(float(keys[k][q]), float(keys[k + 1][q]), float(keys[maxi(k - 1, 0)][q]), float(keys[mini(k + 2, last)][q]), f - float(k)))
		out.append(row)
	return out


static func _v(row: Array) -> Vector3:
	return Vector3(row[0], row[1], row[2])


## A dragon's long body along `rows` ([x, y, z, radius, belly x, y, z]), bent by the bones
## `names` (each the child of the one before). c: back, mid, low (the skin round the ring),
## belly, belly_low (its ribbed plates; none without), scale (how strong the scales show).
## Gives back the frames: {at, t, belly, side, r, bone}.
func _serpent(s: T, rows: Array, names: Array, parent: String, c: Dictionary, sides := 14, plates := Vector2(0, 1)) -> Array:
	var n := rows.size()
	var up := parent
	for k in names.size():
		s.bone(names[k], up, _v(rows[int(round(float(k) * float(n - 1) / float(names.size())))]))
		up = names[k]
	var frames := []
	var rings := []
	var strip := []
	var back: Color = c.back
	var mid: Color = c.get("mid", back)
	var low: Color = c.low
	var from := int(round(plates.x * float(n - 1)))
	var to := int(round(plates.y * float(n - 1)))
	for i in n:
		var t := (_v(rows[mini(i + 1, n - 1)]) - _v(rows[maxi(i - 1, 0)])).normalized()
		var belly := Vector3(rows[i][4], rows[i][5], rows[i][6])
		belly = (belly - t * belly.dot(t)).normalized()
		var side := belly.cross(t).normalized()
		var r: float = maxf(rows[i][3], 0.002)
		var f := clampf(float(i) * float(names.size()) / float(n - 1) - 0.5, 0.0, float(names.size() - 1))
		frames.append({"at": _v(rows[i]), "t": t, "belly": belly, "side": side, "r": r, "bone": names[int(round(f))]})
		rings.append({"c": _v(rows[i]), "u": side * r, "w": -belly * r, "top": back, "mid": mid, "low": low})
		if c.has("belly") and i >= from and i <= to:
			var odd := (i - from) % 2 == 1
			var ease_end := 0.96 if i == from or i == to else (1.075 if odd else 1.025)
			strip.append({"c": _v(rows[i]), "u": side * r * ease_end, "w": -belly * r * ease_end, "col": c.belly if odd else c.belly_low})
	s._stamp()
	var first := s.verts.size()
	s.loft(rings, sides)
	_weigh(s, first, n, sides + 1, names, 0, n)
	var scale: float = c.get("scale", 0.0)
	if scale > 0.0:
		for i in n:
			for j in sides + 1:
				if (i + j % sides) % 2 == 0:
					s.cols[first + i * (sides + 1) + j] = s.cols[first + i * (sides + 1) + j].darkened(scale)
	if strip.size() > 1:
		first = s.verts.size()
		var half: float = c.get("half", 0.95)
		s.loft(strip, 6, PI * 1.5 - half, PI * 1.5 + half)
		_weigh(s, first, strip.size(), 7, names, from, n)
	s.bone(names[0])
	return frames


func _weigh(s: T, first: int, rows: int, per_row: int, names: Array, offset: int, total: int) -> void:
	s._stamp()
	for i in rows:
		var f := float(i + offset) * float(names.size()) / float(total - 1) - 0.5
		var k := clampi(int(floor(f)), 0, names.size() - 1)
		var k2 := mini(k + 1, names.size() - 1)
		for j in per_row:
			s._ba[first + i * per_row + j] = s._index[names[k]]
			s._bb[first + i * per_row + j] = s._index[names[k2]]
			s._bw[first + i * per_row + j] = clampf(f - float(k), 0.0, 1.0)


## Fins (or a mane) along the back of a serpent's frames; `lean` 1 sweeps them along the path.
func _ridge(s: T, frames: Array, from: int, to: int, step: int, size: float, col: Color, tip: Color, lean := 0.7, soft := false) -> void:
	for i in range(from, to, step):
		var f: Dictionary = frames[i]
		var r: float = f.r
		var root: Vector3 = f.at - f.belly * r * 0.8
		var dir: Vector3 = (-f.belly + f.t * lean).normalized()
		s.bone(f.bone)
		if soft:
			s.tuft(root, dir, f.t * 0.3 * signf(lean), size * (0.5 + r * 2.0), Vector2(size * 0.3, size * 0.2), col, tip, f.side, 4, 5)
		else:
			s.spike(root, dir, f.t * 0.25 * signf(lean), size * (0.45 + r * 2.0), size * 0.3, col, tip, 2, 5)


## A bank of cloud: soft balls round `c`.
func _cloud(s: T, c: Vector3, r: float, count: int, size: float, flat := 0.7, top := PUFF, low := PUFF_LOW, phase := 0.4) -> void:
	for i in count:
		var a := TAU * float(i) / float(count) + phase
		var q := size * (1.0 + 0.22 * sin(float(i) * 2.7 + 1.0))
		s.ball(c + Vector3(cos(a) * r, q * 0.12 * sin(float(i) * 1.9), sin(a) * r), Vector3(q, q * flat, q), top, low, 10, 5)


## A curl of cloud (the scrolls of temple clouds): a spiral in the plane x, y about c.
func _curl(s: T, c: Vector3, x: Vector3, y: Vector3, size: float, thick: float, col: Color, tip: Color, turns := 1.4, a0 := 0.0) -> void:
	var path := []
	var radii := []
	var tones := []
	var n := int(8.0 * turns)
	for i in n + 1:
		var t := float(i) / float(n)
		var a := a0 + TAU * turns * t
		var r := size * lerpf(1.0, 0.16, pow(t, 0.8))
		path.append(c + x * cos(a) * r + y * sin(a) * r)
		var w := thick * lerpf(1.0, 0.75, t)
		radii.append(Vector2(w, w))
		tones.append(col.lerp(tip, t))
	s.limb(path, radii, tones, 6, x.cross(y).normalized())


## An antler from `root`: sweeping up, back and out, with `tines`.
func _antler(s: T, side: float, root: Vector3, size: float, col: Color, tip: Color, tines := 2, spread := 0.5, back := 0.5) -> void:
	var d := Vector3(side * spread, 1.0, -back).normalized()
	var curl := Vector3(-side * spread * 0.45, 0.12, -0.1)
	var path := []
	var radii := []
	var tones := []
	for i in 7:
		var t := float(i) / 6.0
		path.append(root + d * size * t + curl * size * t * t)
		radii.append(Vector2.ONE * size * lerpf(0.115, 0.03, t))
		tones.append(col.lerp(tip, t))
	s.limb(path, radii, tones, 6)
	for i in tines:
		var t := 0.34 + 0.3 * float(i)
		var p: Vector3 = root + d * size * t + curl * size * t * t
		s.spike(p, Vector3(side * (0.55 if i % 2 == 0 else 0.9), 0.75, 0.75 if i % 2 == 0 else -0.4), Vector3(0, 0.35, 0), size * (0.42 - 0.08 * float(i)), size * 0.075, col.lerp(tip, 0.3), tip, 3, 6)


## A long whisker on its own swaying bone.
func _whisker(s: T, side: float, root: Vector3, size: float, thick: float, col: Color, tip: Color, name := "sway_w") -> void:
	s.bone(name + ("l" if side > 0.0 else "r"), "head", root)
	var rows := _smooth([[0, 0, 0], [side * 0.22, -0.1, 0.1], [side * 0.48, -0.21, 0.08], [side * 0.74, -0.17, -0.04], [side * 0.92, 0.02, -0.14], [side * 0.98, 0.28, -0.18]], 12)
	var path := []
	var radii := []
	var tones := []
	for i in rows.size():
		var t := float(i) / float(rows.size() - 1)
		path.append(root + _v(rows[i]) * size)
		radii.append(Vector2.ONE * thick * lerpf(1.0, 0.45, t))
		tones.append(col.lerp(tip, t))
	s.limb(path, radii, tones, 5, Vector3.BACK)
	s.bone("head")


## An eastern dragon's head, size k, facing +Z at c, on bone "head" with its "jaw".
## o: skin, deep, cream, cream_low, iris, iris_low; mood, eye, long (the snout), fangs, nose.
func _lung_head(s: T, parent: String, c: Vector3, k: float, o: Dictionary) -> void:
	var skin: Color = o.skin
	var deep: Color = o.deep
	var long: float = o.get("long", 1.0)
	s.bone("head", parent, c + Vector3(0, -0.28, -0.1) * k)
	var hr := Vector3(0.47, 0.42, 0.44) * k
	s.ball(c, hr, skin.lightened(0.06), deep.lightened(0.06), 18, 10)
	# Round cheeks, then the muzzle with its plump nose.
	for side: float in [-1.0, 1.0]:
		s.ball(c + Vector3(side * 0.27, -0.16, 0.2) * k, Vector3(0.2, 0.17, 0.2) * k, skin.lightened(0.04), deep.lightened(0.05), 10, 6)
	var sc := c + Vector3(0, -0.14, 0.34 * long) * k
	var sr := Vector3(0.29, 0.165, 0.33 * long) * k
	s.ball(sc, sr, skin.lightened(0.1), skin, 14, 8)
	var tipz := sc.z + sr.z
	s.ball(Vector3(c.x, sc.y + 0.055 * k, tipz - 0.08 * k), Vector3(0.17, 0.105, 0.1) * k, o.get("nose", skin.lightened(0.16)), skin, 10, 6)
	s.bone("jaw", "head", c + Vector3(0, -0.2, 0.12) * k)
	s.ball(c + Vector3(0, -0.275, 0.31 * long) * k, Vector3(0.25, 0.105, 0.3 * long) * k, o.cream, o.cream_low, 13, 6)
	s.paint(T.UNLIT)
	s.ball(c + Vector3(0, -0.225, 0.32 * long) * k, Vector3(0.23, 0.06, 0.28 * long) * k, Color("a83048"), Color("581228"), 11, 5)
	s.ball(c + Vector3(0, -0.19, 0.38 * long) * k, Vector3(0.12, 0.04, 0.2 * long) * k, Color("f07888"), Color("c84a60"), 8, 4)
	s.paint(T.LIT)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.paint(T.UNLIT)
		s.ball(Vector3(c.x + side * 0.085 * k, sc.y + 0.09 * k, tipz - 0.02 * k), Vector3(0.034, 0.024, 0.024) * k, deep.darkened(0.55), deep.darkened(0.55), 6, 4)
		s.paint(T.LIT, 0.2)
		s.spike(Vector3(c.x + side * 0.17 * k, sc.y - 0.07 * k, sc.z + sr.z * 0.62), Vector3(side * 0.08, -1, 0.12), Vector3.ZERO, 0.14 * k * float(o.get("fangs", 1.0)), 0.038 * k, Color("e8dcc4"), Color.WHITE, 3)
		s.gloss(0.0)
	s.eyes("head", c, hr, o.get("yaw", 31.0), o.get("pitch", 9.0), float(o.get("eye", 0.145)) * k, o.iris, o.iris_low, o.get("mood", "cute"), deep.lightened(0.04))


## Locks fanning out round the back of a head: from ear to ear over the top.
func _mane(s: T, c: Vector3, k: float, count: int, length: float, thick: float, col: Color, tip: Color, z := -0.12, sweep := 130.0, back := 0.8, wave := 0.3) -> void:
	for i in count:
		var a := deg_to_rad(lerpf(-sweep, sweep, float(i) / float(count - 1)))
		var out := Vector3(sin(a), cos(a), 0)
		var l := length * k * (1.0 if i % 2 == 0 else 0.76)
		s.tuft(c + (out * 0.34 + Vector3(0, 0, z)) * k, (out + Vector3(0, 0, -back)).normalized(), Vector3(0, wave, -0.1), l, Vector2(thick, thick * 0.6) * k, col if i % 2 == 0 else col.lerp(tip, 0.25), tip, out.cross(Vector3.BACK).normalized(), 4, 5)


## A dragon's paw of three toes at `at`, facing `ahead`.
func _paw(s: T, at: Vector3, size: float, ahead: Vector3, skin: Color, low: Color, claw: Color, toes := 3) -> void:
	s.ball(at, Vector3(size, size * 0.72, size * 1.1), skin, low, 10, 6)
	var x := Vector3.UP.cross(ahead).normalized()
	s.gloss(0.3)
	for i in toes:
		var f := (float(i) - float(toes - 1) * 0.5)
		var out := (ahead + x * f * 0.45).normalized()
		s.spike(at + out * size * 0.82 + Vector3(0, -size * 0.15, 0), out + Vector3(0, -0.1, 0), Vector3(0, -0.35, 0), size * 0.85, size * 0.27, claw, Color.WHITE, 3, 6)
	s.gloss(0.0)


## The dragon pearl: a glowing core in a shell of flames.
func _pearl(s: T, at: Vector3, r: float, col: Color, core: Color, flames := 5) -> void:
	s.paint(T.GLOW)
	s.ball(at, Vector3.ONE * r, core.lightened(0.3), core, 12, 8)
	for i in flames:
		var a := TAU * float(i) / float(flames)
		var out := Vector3(cos(a), 0.0, sin(a))
		s.tuft(at + out * r * 0.7 + Vector3(0, r * 0.1, 0), (out * 0.7 + Vector3.UP).normalized(), Vector3(0, 0.4, 0) - out * 0.35, r * 1.5, Vector2.ONE * r * 0.3, col, core, Vector3.RIGHT, 4, 6)
	s.paint(T.LIT)


# --- เกาะลอยฟ้าเทพมังกร ---------------------------------------------------------------------

func cloud_whelp(s: T) -> void:
	s.rig = "float"
	s.rim = Color("e4f4ff")
	s.rim_amount = 0.45
	var blue := Color("6ea4dc")
	var deep := Color("4a74bc")
	var cream := Color("d8d2c0")
	var frames := _serpent(s, _smooth([[0, 1.0, 0.0, 0.25, 0, 0, 1], [0, 0.8, 0.06, 0.33, 0, 0, 1], [0, 0.56, 0.02, 0.33, 0, -0.2, 1], [0.02, 0.36, -0.2, 0.25, 0, -1, 0.6], [0.14, 0.3, -0.5, 0.18, 0, -1, 0], [0.32, 0.42, -0.72, 0.13, 0, -1, -1], [0.4, 0.66, -0.74, 0.08, 0, 0, -1]], 18),
		["body", "tail", "tail2", "tail3"], "body", {"back": blue, "low": deep, "belly": cream, "belly_low": Color("b0a898"), "half": 1.0}, 14, Vector2(0.03, 0.62))
	_ridge(s, frames, 4, 16, 3, 0.26, Color("d8ae48"), Color("f4dc90"), 0.6)
	s.bone("tail3")
	_cloud(s, Vector3(0.4, 0.8, -0.7), 0.11, 4, 0.13, 0.95)
	s.ball(Vector3(0.4, 0.93, -0.7), Vector3.ONE * 0.12, PUFF, PUFF_LOW, 10, 6)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.22, 0.42, 0.06)
		s.bone("leg_" + tag, "body", hip)
		s.tube([hip, hip + Vector3(side * 0.05, -0.14, 0.12)], [Vector2.ONE * 0.13, Vector2.ONE * 0.1], [blue, deep], 10)
		_paw(s, hip + Vector3(side * 0.06, -0.19, 0.16), 0.105, Vector3(side * 0.2, -0.2, 1).normalized(), blue, deep, Color("e8d8b0"))
		var sh := Vector3(side * 0.27, 0.84, 0.12)
		s.bone("arm_" + tag, "body", sh)
		s.tube([sh, sh + Vector3(side * 0.1, -0.1, 0.13), sh + Vector3(-side * 0.02, -0.1, 0.27)], [Vector2.ONE * 0.09, Vector2.ONE * 0.08, Vector2.ONE * 0.075], [blue, blue, deep], 10, Vector3.UP)
		_paw(s, sh + Vector3(-side * 0.05, -0.1, 0.31), 0.085, Vector3(-side * 0.5, 0, 1).normalized(), blue, deep, Color("e8d8b0"))
		# Little wings: scrolls of cloud.
		var root := Vector3(side * 0.2, 0.84, -0.22)
		s.bone("wing_" + tag, "body", root)
		s.limb([root, root + Vector3(side * 0.2, 0.08, -0.08), root + Vector3(side * 0.36, 0.06, -0.12)], [Vector2.ONE * 0.07, Vector2.ONE * 0.085, Vector2.ONE * 0.085], [PUFF], 8, Vector3.UP)
		_curl(s, root + Vector3(side * 0.44, 0.24, -0.12), Vector3(side, 0, 0), Vector3.UP, 0.19, 0.085, PUFF, PUFF.lightened(0.15), 1.2, -PI * 0.5)
		s.ball(root + Vector3(side * 0.22, 0.0, -0.1), Vector3(0.13, 0.11, 0.1), PUFF, PUFF_LOW, 8, 5)
	s.bone("body")
	_cloud(s, Vector3(0, 1.02, 0.0), 0.27, 8, 0.145, 0.8)
	# The head: all eyes and cheeks.
	var c := Vector3(0, 1.42, 0.08)
	var r := Vector3(0.52, 0.45, 0.46)
	s.bone("head", "body", Vector3(0, 1.08, 0.0))
	s.ball(c, r, blue.lightened(0.08), deep.lightened(0.12), 18, 10)
	var sc := c + Vector3(0, -0.15, 0.36)
	var sr := Vector3(0.25, 0.17, 0.22)
	s.ball(sc, sr, Color("dcd6c8"), Color("b8ae9c"), 14, 8)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.ball(sc + Vector3(side * 0.07, 0.1, 0.16), Vector3(0.024, 0.018, 0.016), Color("3c4a78"), Color("3c4a78"), 6, 4)
	s.paint(T.LIT)
	s.mouth(sc, sr, 0, -4, 0.42, 0.5, 2)
	s.eyes("head", c, r, 33, 6, 0.17, Color("1c4a9c"), Color("58c4f4"))
	s.cheeks(c, r, 55, -16, 0.15, Color("f0a0b8"))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.gloss(0.4)
		s.limb([c + Vector3(side * 0.22, 0.34, -0.02), c + Vector3(side * 0.28, 0.5, -0.06), c + Vector3(side * 0.27, 0.62, -0.1)], [Vector2.ONE * 0.075, Vector2.ONE * 0.06, Vector2.ONE * 0.045], [GOLD, GOLD_HI, GOLD_HI], 9)
		s.limb([c + Vector3(side * 0.27, 0.46, -0.04), c + Vector3(side * 0.37, 0.55, 0.0)], [Vector2.ONE * 0.045, Vector2.ONE * 0.035], [GOLD_HI], 8)
		s.gloss(0.0)
		s.bone("ear_" + tag, "head", c + Vector3(side * 0.46, 0.04, -0.06))
		var at := Transform3D(Basis(Vector3(0, side, 0), Vector3(side, 0.3, -0.35).normalized(), Vector3(0.3 * side, 0, 1).normalized()).orthonormalized(), c + Vector3(side * 0.42, 0.04, -0.08))
		s.plate(T.leaf(0.36, 0.13), at, 0.05, blue.lightened(0.15), deep, deep, 0.03)
		s.bone("head")
	s.bone("sway_puff", "head", c + Vector3(0, 0.38, -0.05))
	for k: Array in [[0, 0.45, 0.02, 0.16], [0.13, 0.4, -0.14, 0.14], [-0.13, 0.4, -0.14, 0.14], [0, 0.32, -0.3, 0.17], [0.2, 0.18, -0.36, 0.15], [-0.2, 0.18, -0.36, 0.15], [0, 0.06, -0.42, 0.17]]:
		s.ball(c + Vector3(k[0], k[1], k[2]), Vector3.ONE * float(k[3]), PUFF, PUFF_LOW, 10, 6)
	_curl(s, c + Vector3(0.02, 0.6, 0.1), Vector3(0, 0, 1), Vector3.UP, 0.1, 0.05, PUFF.lightened(0.1), PUFF.lightened(0.25), 1.1, PI)


func jade_drake(s: T) -> void:
	s.rig = "biped"
	s.strike = "bite"
	s.rim = Color("c0ffe0")
	var jade := Color("168a78")
	var deep := Color("0c5560")
	var plate := Color("2fc09a")
	var cream := Color("dccf96")
	var cream_low := Color("b08e52")
	var c := Vector3(0, 0.78, 0)
	var r := Vector3(0.44, 0.47, 0.41)
	var path := [Vector3(0, 0.62, -0.26), Vector3(0, 0.46, -0.56), Vector3(0.05, 0.34, -0.84), Vector3(0.16, 0.36, -1.08), Vector3(0.27, 0.5, -1.24)]
	s.flex(["tail", "tail2", "tail3"], "body", path, [Vector2(0.3, 0.3), Vector2(0.24, 0.22), Vector2(0.17, 0.16), Vector2(0.12, 0.11), Vector2(0.05, 0.05)], [jade, jade, jade.lerp(deep, 0.4), deep, deep], 14)
	s.gloss(0.7)
	for i in 5:
		s.bone(["tail", "tail", "tail2", "tail2", "tail3"][i])
		var p: Vector3 = path[i]
		_shard(s, p + Vector3(0, [0.24, 0.17, 0.12, 0.08, 0.03][i], 0), Vector3(0, 1, -0.45), 0.3 - 0.035 * i, 0.1 - 0.012 * i, plate, Color("b8ffd8"))
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.27, 0.5, 0.02)
		s.bone("leg_" + tag, "body", hip)
		s.ball(hip + Vector3(side * 0.05, -0.04, 0.0), Vector3(0.21, 0.27, 0.25), jade, deep, 11, 7)
		s.tube([hip + Vector3(side * 0.06, -0.14, 0.02), hip + Vector3(side * 0.07, -0.38, 0.04)], [Vector2.ONE * 0.15, Vector2.ONE * 0.13], [jade, deep], 12)
		_paw(s, hip + Vector3(side * 0.07, -0.4, 0.12), 0.165, Vector3(side * 0.15, 0, 1).normalized(), jade, deep, Color("e8c870"))
		_scale_plate(s, hip + Vector3(side * 0.21, 0.02, 0.1), Vector3(side, 0.1, 0.5), 0.13, plate, jade)
	s.bone("chest", "body", Vector3(0, 0.55, 0))
	s.ball(c, r, jade, deep, 18, 10)
	s.patch(c, r, 0, -4, T.circle(0.62, 0.86, 20), cream, cream_low, 0.012, 4)
	for i in 4:
		s.line_on(c, r, 0, 28 - i * 20, T.arc(0.46 - absf(float(i) - 1.4) * 0.05, 0.05), 0.013, cream_low.darkened(0.15))
	for i in 3:
		s.gloss(0.7)
		_shard(s, Vector3(0, 1.16 - i * 0.24, -0.3 - i * 0.07), Vector3(0, 0.75, -1), 0.4 - i * 0.02, 0.13, plate, Color("b8ffd8"))
		s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.38, 0.98, 0.12)
		s.bone("arm_" + tag, "chest", sh)
		s.tube([sh, sh + Vector3(side * 0.13, -0.14, 0.08), sh + Vector3(side * 0.08, -0.2, 0.25)], [Vector2.ONE * 0.125, Vector2.ONE * 0.105, Vector2.ONE * 0.095], [jade, jade, deep], 10, Vector3.BACK)
		_paw(s, sh + Vector3(side * 0.07, -0.21, 0.29), 0.105, Vector3(0, -0.35, 1).normalized(), jade, deep, Color("e8c870"))
		_scale_plate(s, sh + Vector3(side * 0.09, 0.06, 0.02), Vector3(side, 0.7, 0.2), 0.17, plate, jade)
	# The head: a broad muzzle, jade brows and swept horns.
	s.bone("head", "chest", Vector3(0, 1.18, 0.04))
	var hc := Vector3(0, 1.56, 0.12)
	var hr := Vector3(0.5, 0.43, 0.45)
	s.ball(hc, hr, jade.lightened(0.05), deep.lightened(0.05), 18, 10)
	var sc := hc + Vector3(0, -0.15, 0.32)
	var sr := Vector3(0.36, 0.2, 0.3)
	s.ball(sc, sr, jade.lightened(0.12), cream, 16, 8)
	s.mouth(sc, sr, 0, 0, 0.62, 0.52, 2)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.ball(sc + Vector3(side * 0.11, 0.13, 0.21), Vector3(0.03, 0.022, 0.02), Color("083038"), Color("083038"), 6, 4)
	s.paint(T.LIT)
	s.eyes("head", hc, hr, 34, 10, 0.15, Color("a84a08"), Color("ffc030"), "angry", deep.lightened(0.06))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		s.gloss(0.35)
		s.spike(hc + Vector3(side * 0.3, 0.27, -0.12), Vector3(side * 0.55, 0.6, -0.8), Vector3(0, 0.45, 0.05), 0.55, 0.115, Color("a86a28"), Color("f8e4a4"), 7, 9)
		s.gloss(0.7)
		_shard(s, hc + Vector3(side * 0.44, -0.04, -0.12), Vector3(side, 0.15, -0.7), 0.3, 0.1, plate, Color("b8ffd8"))
		_shard(s, hc + Vector3(side * 0.4, -0.2, -0.1), Vector3(side, -0.25, -0.7), 0.22, 0.08, plate, Color("b8ffd8"))
		s.gloss(0.0)
	for i in 3:
		_scale_plate(s, hc + Vector3(0, 0.26 + 0.12 * i - 0.03 * i * i, 0.36 - 0.2 * i), Vector3(0, 0.55 + 0.4 * i, 1.0 - 0.45 * i), 0.15 - 0.01 * i, plate, jade)
	for side: float in [-1.0, 1.0]:
		_scale_plate(s, c + Vector3(side * 0.4, 0.06, -0.1), Vector3(side, 0.1, -0.2), 0.13, plate, jade)
		_scale_plate(s, c + Vector3(side * 0.36, -0.14, -0.2), Vector3(side, -0.1, -0.5), 0.12, plate, jade)
		_scale_plate(s, hc + Vector3(side * 0.3, 0.24, 0.24), Vector3(side * 0.7, 0.6, 0.6), 0.1, plate, jade)
	s.gloss(0.7)
	s.ball(hc + Vector3(0, 0.27, 0.42), Vector3(0.055, 0.075, 0.035), Color("ffe08a"), Color("d08a20"), 8, 5)


## A six-sided crystal.
func _shard(s: T, root: Vector3, dir: Vector3, length: float, r: float, col: Color, tip: Color) -> void:
	dir = dir.normalized()
	s.tube([root - dir * length * 0.15, root + dir * length * 0.45, root + dir * length], [Vector2.ONE * r * 0.75, Vector2.ONE * r, Vector2.ONE * 0.002], [col, col.lerp(tip, 0.35), tip], 6, Vector3.RIGHT if absf(dir.x) < 0.75 else Vector3.BACK)


## One great rounded scale lying on the skin.
func _scale_plate(s: T, at: Vector3, n: Vector3, size: float, top: Color, low: Color) -> void:
	s.gloss(0.6)
	s.dome(at, n, Vector3.UP if absf(n.normalized().y) < 0.9 else Vector3.BACK, size, size * 1.05, size * 0.42, top, low, 6, 2)
	s.gloss(0.0)


func gold_wyrmling(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("fff0b0")
	var gold := Color("e0a024")
	var deep := Color("b0641a")
	var red := Color("d83a2a")
	var flame := Color("ff9a3c")
	var cream := Color("e8d49a")
	# A long low puppy of a dragon: rump, back and chest, then the tail held high.
	var tone := {"back": gold, "mid": gold, "low": deep, "belly": cream, "belly_low": Color("bc8c4c"), "scale": 0.1, "half": 0.8}
	var frames := _serpent(s, _smooth([[0, 0.95, 0.42, 0.2, 0, -0.4, 1], [0, 0.76, 0.4, 0.29, 0, -0.6, 1], [0, 0.6, 0.14, 0.31, 0, -1, 0.3], [0, 0.56, -0.2, 0.29, 0, -1, 0], [0, 0.58, -0.52, 0.27, 0, -1, 0], [0, 0.76, -0.8, 0.2, 0, -1, -0.8], [0.02, 1.04, -0.88, 0.14, 0, 0, -1], [0.08, 1.28, -0.8, 0.09, 0, 0.6, -1]], 22),
		["body", "body", "tail", "tail2"], "body", tone, 14, Vector2(0.03, 0.66))
	_ridge(s, frames, 3, 19, 2, 0.32, red, flame, 0.55, true)
	s.bone("tail2")
	for i in 6:
		var a := TAU * float(i) / 5.0
		var out := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 5 else 1.0)
		s.tuft(Vector3(0.08, 1.26, -0.8) + out * 0.05, Vector3(0.1, 1, 0.25) + out * 0.55, Vector3(0, 0.2, 0.1) - out * 0.3, 0.5 if i == 5 else 0.36, Vector2.ONE * (0.13 if i == 5 else 0.1), red, flame, Vector3.RIGHT, 5, 7)
	for k: Array in [["fl", 1.0, 0.3], ["fr", -1.0, 0.3], ["bl", 1.0, -0.46], ["br", -1.0, -0.46]]:
		var side: float = k[1]
		var hip := Vector3(side * 0.24, 0.52, k[2])
		s.bone("leg_" + String(k[0]), "body", hip)
		s.ball(hip + Vector3(side * 0.03, -0.04, 0), Vector3(0.17, 0.22, 0.2), gold, deep, 10, 6)
		s.tube([hip + Vector3(side * 0.05, -0.16, 0.0), hip + Vector3(side * 0.05, -0.38, 0.03)], [Vector2.ONE * 0.125, Vector2.ONE * 0.11], [gold, deep], 10)
		_paw(s, hip + Vector3(side * 0.05, -0.42, 0.08), 0.135, Vector3(side * 0.1, 0, 1).normalized(), gold, deep, Color("f4e8c8"))
		s.tuft(hip + Vector3(side * 0.17, -0.12, -0.1), Vector3(side * 0.35, 0.5, -1).normalized(), Vector3(0, 0.3, 0), 0.26, Vector2(0.075, 0.05), red, flame, Vector3.RIGHT, 4, 6)
	s.bone("neck", "body", Vector3(0, 0.86, 0.4))
	var c := Vector3(0, 1.3, 0.52)
	_lung_head(s, "neck", c, 1.0, {"skin": gold, "deep": deep, "cream": cream, "cream_low": Color("bc8c4c"), "iris": Color("8a1a10"), "iris_low": Color("ff6a3a"), "eye": 0.165, "long": 0.86, "fangs": 0.5, "yaw": 32.0, "nose": Color("f4c050")})
	s.cheeks(c, Vector3(0.47, 0.42, 0.44), 60, -10, 0.15, Color("f07050"))
	_mane(s, c, 1.0, 9, 0.42, 0.13, red, flame, -0.14, 120.0, 0.9)
	for side: float in [-1.0, 1.0]:
		_antler(s, side, c + Vector3(side * 0.18, 0.34, -0.06), 0.42, Color("d8c8a4"), Color("fff4d8"), 1, 0.6, 0.35)
		s.bone("ear_" + ("l" if side > 0.0 else "r"), "head", c + Vector3(side * 0.4, 0.12, -0.08))
		s.tuft(c + Vector3(side * 0.4, 0.12, -0.08), Vector3(side, 0.15, -0.35).normalized(), Vector3(0, -0.25, 0), 0.36, Vector2(0.09, 0.05), gold.lightened(0.1), deep, Vector3.BACK, 5, 7)
		s.bone("head")
		s.tuft(c + Vector3(side * 0.12, 0.3, 0.33), Vector3(side, 0.4, 0.0).normalized(), Vector3(0, 0.15, -0.2), 0.24, Vector2(0.05, 0.045), flame, Color("ffd070"), Vector3.BACK, 4, 6)
		_whisker(s, side, c + Vector3(side * 0.17, -0.1, 0.58), 0.52, 0.026, Color("ffce60"), Color("ff9a3c"))
	# A coin-bell on a red collar.
	s.bone("neck")
	s.ring(Vector3(0, 0.98, 0.44), Vector3(0, 1, 0.1), 0.23, 0.05, Color("c8342c"), Color("7e1a20"), 14, 5)
	s.gloss(0.6)
	s.ball(Vector3(0, 0.9, 0.72), Vector3(0.09, 0.09, 0.08), Color("ffd860"), Color("b87418"), 10, 6)


func cloud_kirin(s: T) -> void:
	s.rig = "quad"
	s.rim = Color("fff0f6")
	s.rim_amount = 0.4
	var white := Color("d8c8c4")
	var shade := Color("b08ca4")
	var teal := Color("1fa79a")
	var teal_low := Color("127080")
	var rose := Color("e0608c")
	var rose_tip := Color("ffb0b8")
	var c := Vector3(0, 0.98, -0.12)
	var r := Vector3(0.35, 0.33, 0.5)
	s.ball(c, r, white, shade, 18, 10)
	s.ball(c + Vector3(0, 0.04, 0.26), Vector3(0.32, 0.34, 0.3), white, shade, 14, 9)
	# Scales of teal over the back, gold at their rims.
	for row in 4:
		for i in range(-2, 3):
			if row % 2 == 1 and i == 2:
				continue
			var yaw := (float(i) + (0.5 if row % 2 == 1 else 0.0)) * 32.0
			var at := Vector3(sin(deg_to_rad(yaw)) * 0.345, 0.985 - 0.985 + cos(deg_to_rad(yaw)) * 0.325, 0.0)
			var z := 0.16 - 0.17 * float(row)
			var pinch := sqrt(maxf(1.0 - pow((z - 0.02) / 0.56, 2.0), 0.1))
			var n := Vector3(at.x, at.y, (z - 0.02) * 0.4).normalized()
			s.gloss(0.5)
			s.dome(Vector3(at.x * pinch, 0.985 + at.y * pinch, z - 0.12), n, Vector3.BACK, 0.1, 0.12, 0.035, teal_low, teal.lightened(0.1), 6, 2)
			s.gloss(0.0)
	for k: Array in [["fl", 1.0, 0.18], ["fr", -1.0, 0.18], ["bl", 1.0, -0.42], ["br", -1.0, -0.42]]:
		var side: float = k[1]
		var hip := Vector3(side * 0.2, 0.86, k[2])
		s.bone("leg_" + String(k[0]), "body", hip)
		s.tube([hip, hip + Vector3(side * 0.03, -0.2, 0.02), hip + Vector3(side * 0.03, -0.36, 0.0), hip + Vector3(side * 0.03, -0.46, 0.02)], [Vector2.ONE * 0.17, Vector2.ONE * 0.13, Vector2.ONE * 0.105, Vector2.ONE * 0.11], [white, white, shade, shade], 9)
		s.gloss(0.5)
		s.tube([hip + Vector3(side * 0.03, -0.42, 0.02), hip + Vector3(side * 0.03, -0.52, 0.03), hip + Vector3(side * 0.03, -0.64, 0.05)], [Vector2.ONE * 0.1, Vector2.ONE * 0.13, Vector2.ONE * 0.15], [GOLD_HI, GOLD, GOLD_LOW], 9)
		s.gloss(0.0)
		var foot := hip + Vector3(side * 0.03, -0.54, 0.03)
		_cloud(s, foot + Vector3(0, -0.04, 0), 0.13, 3, 0.135, 0.8, Color("bfc8e6"), Color("8c98c8"), float(k[2]) * 5.0)
		if float(k[2]) > 0.0:
			_curl(s, foot + Vector3(side * 0.13, 0.08, -0.16), Vector3(0, 0, -1), Vector3.UP, 0.09, 0.045, Color("c8d0ea"), Color("dce4f6"), 1.1, -PI * 0.5)
	# Tail and mane: sunset cloud, all curls.
	for side: float in [-1.0, 1.0]:
		s.gloss(0.5)
		for q: Array in [[0.3, 0.98, 0.2, 0.1], [0.33, 0.86, 0.06, 0.09], [0.28, 0.92, -0.5, 0.1], [0.3, 0.8, -0.4, 0.085]]:
			s.dome(Vector3(side * float(q[0]), q[1], q[2]), Vector3(side, 0.35, 0.0), Vector3.BACK, q[3], float(q[3]) * 1.15, 0.035, teal_low, teal.lightened(0.1), 6, 2)
		s.gloss(0.0)
	s.bone("tail", "body", Vector3(0, 1.08, -0.58))
	for k: Array in [[0, 0.1, -0.1, 0.13, 0.1], [0, 0.16, -0.24, 0.15, 0.4], [0.05, 0.05, -0.38, 0.16, 0.7]]:
		s.ball(Vector3(k[0], 1.06 + float(k[1]), -0.56 + float(k[2])), Vector3.ONE * float(k[3]), rose.lerp(rose_tip, k[4]), rose, 9, 5)
	s.bone("tail2", "tail", Vector3(0.04, 1.12, -0.94))
	_curl(s, Vector3(0.05, 1.3, -1.02), Vector3(0, 0, -1), Vector3.UP, 0.2, 0.1, rose, rose_tip, 1.3, -PI * 0.5)
	s.bone("neck", "body", Vector3(0, 1.12, 0.2))
	s.tube([Vector3(0, 0.98, 0.14), Vector3(0, 1.24, 0.28), Vector3(0, 1.5, 0.36)], [Vector2(0.27, 0.27), Vector2(0.21, 0.21), Vector2(0.2, 0.2)], [white, white, white], 13)
	s.gloss(0.6)
	s.ring(Vector3(0, 1.12, 0.24), Vector3(0, 1, 0.55), 0.29, 0.045, GOLD_HI, GOLD_LOW, 14, 5)
	s.ball(Vector3(0, 0.98, 0.53), Vector3(0.08, 0.1, 0.055), Color("5ff0d0"), Color("0e8a80"), 8, 6)
	s.gloss(0.0)
	s.bone("head", "neck", Vector3(0, 1.46, 0.34))
	var hc := Vector3(0, 1.72, 0.42)
	var hr := Vector3(0.44, 0.4, 0.4)
	s.ball(hc, hr, white.lightened(0.06), shade.lightened(0.1), 18, 10)
	var sc := hc + Vector3(0, -0.15, 0.35)
	var sr := Vector3(0.21, 0.16, 0.24)
	s.ball(sc, sr, Color("dcc4c0"), Color("b8949c"), 13, 8)
	s.line_on(sc, sr, 0, -14, T.arc(0.42, 0.22), 0.014, Color("7a4a60"))
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.ball(sc + Vector3(side * 0.075, 0.07, 0.2), Vector3(0.022, 0.018, 0.016), Color("7a4a60"), Color("7a4a60"), 6, 4)
	s.paint(T.LIT)
	s.eyes("head", hc, hr, 38, 6, 0.16, Color("0c6a78"), Color("4ce8c8"))
	s.cheeks(hc, hr, 56, -18, 0.16, Color("f08098"))
	for side: float in [-1.0, 1.0]:
		s.gloss(0.5)
		_antler(s, side, hc + Vector3(side * 0.14, 0.33, 0.02), 0.58, GOLD, Color("ffe694"), 2, 0.5, 0.3)
		s.gloss(0.0)
		s.bone("ear_" + ("l" if side > 0.0 else "r"), "head", hc + Vector3(side * 0.36, 0.12, -0.04))
		s.tuft(hc + Vector3(side * 0.35, 0.12, -0.04), Vector3(side, 0.35, -0.2).normalized(), Vector3(0, -0.15, 0), 0.34, Vector2(0.1, 0.05), white, rose_tip, Vector3.BACK, 5, 8)
		s.bone("head")
	s.dome(hc + Vector3(0, 0.2, 0.355), Vector3(0, 0.45, 1), Vector3.UP, 0.055, 0.075, 0.03, Color("5ff0d0"), Color("0e8a80"), 10, 2)
	s.bone("sway_mane", "head", hc + Vector3(0, 0.3, -0.1))
	for k: Array in [[0.0, 0.38, 0.1, 0.13], [0.12, 0.36, -0.08, 0.15], [-0.12, 0.35, -0.1, 0.15], [0.15, 0.2, -0.28, 0.17], [-0.15, 0.2, -0.28, 0.17], [0, 0.04, -0.4, 0.2]]:
		s.ball(hc + Vector3(k[0], k[1], k[2]), Vector3.ONE * float(k[3]), rose_tip.lerp(rose, 0.35), rose, 9, 5)
	_curl(s, hc + Vector3(0.0, 0.32, 0.22), Vector3(0, 0, 1), Vector3.UP, 0.09, 0.05, rose, rose_tip, 1.1, PI * 0.5)
	s.bone("sway_mane2", "neck", Vector3(0, 1.5, 0.1))
	for k: Array in [[0.0, 1.46, 0.04, 0.2], [0.0, 1.28, -0.04, 0.18], [0.24, 1.34, 0.26, 0.13], [-0.24, 1.34, 0.26, 0.13], [0.16, 1.24, 0.42, 0.13], [-0.16, 1.24, 0.42, 0.13], [0, 1.2, 0.48, 0.14]]:
		s.ball(Vector3(k[0], k[1], k[2]), Vector3.ONE * float(k[3]), rose_tip.lerp(rose, 0.5), rose.darkened(0.08), 9, 5)
	for side: float in [-1.0, 1.0]:
		_curl(s, Vector3(side * 0.27, 1.4, 0.06), Vector3(0, 0, -1), Vector3.UP, 0.15, 0.075, rose, rose_tip, 1.2, 0.0)


func storm_wyvern(s: T) -> void:
	s.rig = "fly"
	s.strike = "cast"
	s.rim = Color("d8c8ff")
	s.rim_amount = 0.5
	var violet := Color("6a4cc4")
	var deep := Color("39288a")
	var night := Color("463c78")
	var bolt := Color("ffd22e")
	var pale := Color("c4b2ea")
	var c := Vector3(0, 0.92, -0.04)
	var r := Vector3(0.42, 0.46, 0.44)
	var path := [Vector3(0, 0.76, -0.3), Vector3(0, 0.6, -0.6), Vector3(-0.05, 0.52, -0.9), Vector3(-0.14, 0.6, -1.18), Vector3(-0.2, 0.8, -1.38)]
	s.flex(["tail", "tail2", "tail3"], "body", path, [Vector2(0.24, 0.24), Vector2(0.17, 0.17), Vector2(0.12, 0.12), Vector2(0.09, 0.09), Vector2(0.06, 0.06)], [violet, violet, deep, deep, deep], 12)
	s.bone("tail3")
	s.paint(T.GLOW)
	s.plate(T.bolt(0.34), Transform3D(Basis(Vector3(0, 0, 1), Vector3(-0.2, 1, -0.35).normalized(), Vector3(-1, 0, 0)).orthonormalized(), Vector3(-0.24, 1.08, -1.5)), 0.08, Color("fff08a"), bolt, Color("e89a18"))
	s.paint(T.LIT)
	s.bone("body")
	s.ball(c, r, violet, deep, 18, 10)
	s.patch(c, r, 0, -8, T.circle(0.6, 0.84, 20), pale, Color("9a86cc"), 0.012, 4)
	for i in 3:
		s.line_on(c, r, 0, 14 - i * 22, T.arc(0.42, 0.05), 0.013, Color("7a64b4"))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var hip := Vector3(side * 0.26, 0.62, 0.02)
		s.bone("leg_" + tag, "body", hip)
		s.ball(hip + Vector3(side * 0.03, -0.02, 0), Vector3(0.17, 0.2, 0.2), violet, deep, 10, 6)
		s.tube([hip + Vector3(side * 0.05, -0.12, 0.02), hip + Vector3(side * 0.07, -0.28, 0.08)], [Vector2.ONE * 0.09, Vector2.ONE * 0.07], [deep, bolt.darkened(0.3)], 9)
		_paw(s, hip + Vector3(side * 0.07, -0.33, 0.12), 0.1, Vector3(side * 0.15, -0.2, 1).normalized(), Color("e0a024"), Color("a8661c"), Color("fff0c0"))
		# Great wings whose skin is lit by a bolt.
		s.wing_skin(side, Vector3(side * 0.24, 1.18, -0.2), 1.75, 1.35, Color("8a66e0"), Color("4a34a8"), deep, "body", 4)
		s.bone("wing2_" + tag)
		s.paint(T.GLOW)
		for q in 2:
			var z := 0.045 if q == 0 else -0.1
			s.plate(T.bolt(0.24), Transform3D(Basis(Vector3(side, 0, 0), Vector3(side * 0.35, 1, 0).normalized(), Vector3(0, 0, 1)).orthonormalized(), Vector3(side * 1.18, 1.52, -0.48 + z)), 0.05, Color("fff08a"), bolt, bolt)
		s.paint(T.LIT)
	# A collar of thunder cloud.
	s.bone("neck", "body", Vector3(0, 1.22, 0.04))
	s.tube([Vector3(0, 1.1, -0.02), Vector3(0, 1.3, 0.06), Vector3(0, 1.5, 0.12)], [Vector2.ONE * 0.27, Vector2.ONE * 0.23, Vector2.ONE * 0.23], [violet], 12)
	_cloud(s, Vector3(0, 1.3, 0.03), 0.28, 8, 0.155, 0.85, Color("7a70b0"), night)
	s.bone("head", "neck", Vector3(0, 1.44, 0.08))
	var hc := Vector3(0, 1.76, 0.16)
	var hr := Vector3(0.48, 0.4, 0.43)
	s.ball(hc, hr, violet.lightened(0.07), deep.lightened(0.08), 18, 10)
	var sc := hc + Vector3(0, -0.13, 0.34)
	var sr := Vector3(0.27, 0.17, 0.27)
	s.ball(sc, sr, violet.lightened(0.16), violet, 14, 8)
	s.bone("jaw", "head", hc + Vector3(0, -0.2, 0.14))
	s.ball(hc + Vector3(0, -0.255, 0.31), Vector3(0.23, 0.1, 0.25), pale, Color("9a86cc"), 13, 6)
	s.paint(T.UNLIT)
	s.ball(hc + Vector3(0, -0.205, 0.32), Vector3(0.21, 0.055, 0.23), Color("a02c60"), Color("481040"), 11, 5)
	s.paint(T.LIT)
	s.bone("head")
	s.spike(sc + Vector3(0, 0.12, 0.17), Vector3(0, 1, 0.5), Vector3(0, 0.2, -0.3), 0.2, 0.065, bolt, Color("fff4b0"), 4, 8)
	for side: float in [-1.0, 1.0]:
		s.spike(sc + Vector3(side * 0.15, -0.09, 0.17), Vector3(side * 0.05, -1, 0.1), Vector3.ZERO, 0.12, 0.035, Color("e8dcc4"), Color.WHITE, 3)
		s.bone("ear_" + ("l" if side > 0.0 else "r"), "head", hc + Vector3(side * 0.42, 0.02, -0.1))
		for k in 3:
			s.tuft(hc + Vector3(side * 0.4, 0.06 - 0.12 * k, -0.1), Vector3(side, 0.35 - 0.4 * k, -0.6).normalized(), Vector3(0, 0.15, 0), 0.4 - 0.07 * k, Vector2(0.09, 0.035), violet, Color("ffd860"), Vector3.UP, 4, 6)
		s.bone("head")
		# Horns that are bolts themselves.
		s.paint(T.GLOW)
		s.plate(T.bolt(0.38), Transform3D(Basis(Vector3(-side * 0.8, 0, 0.6), Vector3(side * 0.42, 1, -0.3).normalized(), Vector3(side * 0.6, 0, 0.8)).orthonormalized(), hc + Vector3(side * 0.3, 0.5, -0.1)), 0.11, Color("fff08a"), bolt, Color("e89a18"))
		s.paint(T.LIT)
	s.eyes("head", hc, hr, 33, 6, 0.14, Color("9a6a08"), Color("ffe23c"), "angry", deep.lightened(0.04))
	for i in 3:
		s.spike(Vector3(0, 1.0 - i * 0.2, -0.42 - i * 0.05), Vector3(0, 0.6, -1), Vector3(0, 0.1, -0.1), 0.26, 0.085, bolt, Color("fff4b0"), 3)


func shrine_dragon(s: T) -> void:
	s.rig = "float"
	s.rim = Color("ffd0a0")
	s.rim_amount = 0.45
	var red := Color("c8322a")
	var deep := Color("7e1824")
	var cream := Color("ecc67a")
	var cream_low := Color("b87a36")
	var mane := Color("f0a02c")
	var mane_tip := Color("ffe08a")
	var tone := {"back": red, "mid": red, "low": deep, "belly": cream, "belly_low": cream_low, "scale": 0.14, "half": 0.9}
	# Coiled at the foot, the chest risen in an S.
	var coil := []
	for i in 9:
		var a := PI * 0.5 + TAU * 0.86 * float(i) / 8.0
		coil.append([cos(a) * 0.62, 0.62 - 0.05 * float(i), sin(a) * 0.56 - 0.12, lerpf(0.29, 0.15, float(i) / 8.0), 0.0, -1.0, 0.0])
	coil[0] = [0.0, 0.8, 0.3, 0.29, 0, -0.6, 1]
	coil[1] = [-0.42, 0.62, 0.26, 0.28, 0, -1, 0.3]
	coil.append([0.86, 0.34, 0.62, 0.09, 0, -1, 0])
	coil.append([1.1, 0.52, 0.72, 0.04, 0, -1, 0.4])
	var tail := _serpent(s, _smooth(coil, 34), ["body", "body", "tail", "tail2", "tail3"], "body", tone, 13, Vector2(0, 0.5))
	_ridge(s, tail, 5, 33, 2, 0.3, mane, mane_tip, 0.6)
	s.bone("tail3")
	for i in 6:
		var a := TAU * float(i) / 5.0
		var out := Vector3(0, cos(a), sin(a)) * (0.0 if i == 5 else 1.0)
		s.tuft(Vector3(1.06, 0.5, 0.71), (Vector3(0.7, 0.8, 0.1) + out * 0.5).normalized(), Vector3(0.0, 0.35, 0) - out * 0.3, 0.52 if i == 5 else 0.38, Vector2.ONE * 0.09, mane, mane_tip, Vector3.BACK, 5, 6)
	var rise := _serpent(s, _smooth([[-0.2, 0.68, 0.32, 0.24, 0, -0.6, 1], [0.0, 0.86, 0.34, 0.33, 0, -0.3, 1], [0, 1.2, 0.24, 0.36, 0, 0, 1], [0, 1.52, 0.1, 0.31, 0, 0.1, 1], [0, 1.82, 0.08, 0.26, 0, 0, 1], [0, 2.08, 0.2, 0.25, 0, -0.3, 1]], 16), ["body", "chest", "neck"], "body", tone, 14, Vector2(0.1, 0.97))
	_ridge(s, rise, 6, 16, 2, 0.34, mane, mane_tip, -0.6)
	# The shrine's sacred rope with its paper charms, a bell in front.
	s.bone("chest")
	var ropes := []
	for i in 21:
		var a := TAU * float(i) / 20.0
		ropes.append(Vector3(cos(a) * 0.44, 1.32 - 0.12 * sin(a), 0.19 + sin(a) * 0.46))
	for q in 2:
		var twist := []
		for i in ropes.size():
			var b := float(i) * 1.3 + PI * q
			twist.append(ropes[i] + Vector3(0, sin(b), 0) * 0.035 + (ropes[i] - Vector3(0, 1.32, 0.19)).normalized() * cos(b) * 0.035)
		s.tube(twist, [Vector2.ONE * 0.055], [Color("d8c08a") if q == 0 else Color("b89658")], 6, Vector3.UP)
	s.gloss(0.6)
	s.ball(Vector3(0, 1.1, 0.72), Vector3(0.12, 0.125, 0.11), Color("ffd860"), Color("a8661c"), 11, 7)
	s.ring(Vector3(0, 1.1, 0.72), Vector3.UP, 0.12, 0.018, GOLD_HI, GOLD_LOW, 11, 4)
	s.gloss(0.0)
	s.bone("sway_charm", "chest", Vector3(0, 1.3, 0.55))
	for side: float in [-1.0, 1.0]:
		for q in 2:
			var root := Vector3(side * (0.2 + 0.13 * q), 1.2 + 0.04 * q, 0.65 - 0.12 * q)
			var x := Vector3(1, 0, -side * 0.75).normalized()
			for z in 3:
				var at := Transform3D(Basis(x, Vector3.UP, x.cross(Vector3.UP)), root + x * (0.03 if z % 2 == 0 else -0.03) + Vector3(0, -0.09 * z, 0.01 * z))
				s.plate(PackedVector2Array([Vector2(-0.045, -0.12), Vector2(0.045, -0.1), Vector2(0.045, 0.02), Vector2(-0.045, 0.0)]), at, 0.012, Color("e0dcd8"), Color("c0b8b8"), Color("b8b0b0"))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.32, 1.52, 0.16)
		s.bone("arm_" + tag, "chest", sh)
		var hand := sh + (Vector3(0.5, -0.24, 0.36) if side > 0.0 else Vector3(-0.28, -0.32, 0.34))
		s.tube([sh, sh.lerp(hand, 0.5) + Vector3(side * 0.12, -0.1, -0.04), hand], [Vector2.ONE * 0.13, Vector2.ONE * 0.105, Vector2.ONE * 0.09], [red, red, deep], 10, Vector3.UP)
		s.tuft(sh.lerp(hand, 0.5) + Vector3(side * 0.16, -0.08, -0.06), Vector3(side * 0.7, 0.4, -1).normalized(), Vector3(0, 0.3, 0), 0.34, Vector2(0.08, 0.05), mane, mane_tip, Vector3.UP, 4, 6)
		_paw(s, hand, 0.125, Vector3(side * 0.1, 0.2 if side > 0.0 else -0.3, 1).normalized(), red, deep, Color("f4e2b0"), 4)
		if side > 0.0:
			_pearl(s, hand + Vector3(0.03, 0.24, 0.1), 0.17, Color("e85a14"), Color("ffd060"))
	var c := Vector3(0, 2.36, 0.32)
	_lung_head(s, "neck", c, 1.12, {"skin": red, "deep": deep, "cream": cream, "cream_low": cream_low, "iris": Color("8a5200"), "iris_low": Color("ffd23c"), "mood": "angry", "eye": 0.14, "long": 1.0, "nose": Color("e85a3c")})
	_mane(s, c, 1.12, 11, 0.52, 0.13, mane, mane_tip, -0.12, 135.0, 0.75)
	_lung_trim(s, c, 1.12, mane, mane_tip, Color("e8c87a"), Color("fff6d8"), Color("ffd070"), 0.62)
	s.gloss(0.6)
	s.dome(c + Vector3(0, 0.3, 0.38), Vector3(0, 0.6, 1), Vector3.UP, 0.08, 0.11, 0.05, Color("fff0a0"), Color("e89a24"), 12, 3)


## What an old dragon's head wears: antlers, brows, ears, beard and whiskers.
func _lung_trim(s: T, c: Vector3, k: float, hair: Color, hair_tip: Color, horn: Color, horn_tip: Color, whisker: Color, antler := 0.6, beard := 0.3, tines := 2) -> void:
	for side: float in [-1.0, 1.0]:
		s.gloss(0.35)
		_antler(s, side, c + Vector3(side * 0.2, 0.33, -0.08) * k, antler * k, horn, horn_tip, tines, 0.55, 0.45)
		s.gloss(0.0)
		s.bone("ear_" + ("l" if side > 0.0 else "r"), "head", c + Vector3(side * 0.42, 0.06, -0.08) * k)
		s.tuft(c + Vector3(side * 0.4, 0.08, -0.06) * k, Vector3(side, 0.2, -0.3).normalized(), Vector3(0, -0.12, 0), 0.4 * k, Vector2(0.1, 0.05) * k, s.cols[0].lightened(0.1), hair_tip, Vector3.BACK, 5, 7)
		s.bone("head")
		s.tuft(c + Vector3(side * 0.09, 0.24, 0.39) * k, Vector3(side, 0.42, -0.05).normalized(), Vector3(0, 0.18, -0.3), 0.36 * k, Vector2(0.06, 0.055) * k, hair, hair_tip, Vector3.BACK, 5, 6)
		_whisker(s, side, c + Vector3(side * 0.18, -0.1, 0.6) * k, 0.62 * k, 0.026 * k, whisker, hair_tip)
	s.bone("jaw")
	for i in 5:
		var x := (float(i) - 2.0) * 0.085
		s.tuft(c + Vector3(x * 0.9, -0.29, 0.42 - absf(x) * 0.6) * k, Vector3(x * 1.8, -1, 0.1).normalized(), Vector3(-x * 1.6, 0, 0.25), (beard * 1.15 - absf(x) * beard * 1.6) * k, Vector2(0.09, 0.075) * k, hair, hair_tip, Vector3.BACK, 5, 6)
	s.bone("head")


func emerald_elder(s: T) -> void:
	s.rig = "slither"
	s.strike = "bite"
	s.rim = Color("d0ffd8")
	s.rim_amount = 0.45
	var green := Color("0f8a5a")
	var deep := Color("0a5048")
	var gold := Color("e0b048")
	var white := Color("d2d6cc")
	var white_low := Color("9caaa4")
	var tone := {"back": green, "mid": green, "low": deep, "belly": Color("dcd08c"), "belly_low": Color("a88a44"), "scale": 0.16, "half": 0.9}
	# The long body winds away behind and round to the front again.
	var tail := _serpent(s, _smooth([[0, 0.86, 0.12, 0.34, 0, -0.8, 1], [-0.02, 0.56, -0.12, 0.35, 0, -1, 0.3], [-0.24, 0.36, -0.5, 0.33, 0, -1, 0], [-0.74, 0.33, -0.62, 0.3, 0, -1, 0], [-1.12, 0.3, -0.24, 0.27, 0, -1, 0], [-1.02, 0.26, 0.28, 0.23, 0, -1, 0], [-0.54, 0.22, 0.58, 0.18, 0, -1, 0], [0.0, 0.18, 0.72, 0.14, 0, -1, 0], [0.48, 0.16, 0.7, 0.1, 0, -1, 0], [0.8, 0.26, 0.58, 0.05, 0, -1, 0]], 40),
		["body", "seg1", "seg2", "seg3", "seg4", "seg5"], "body", tone, 13, Vector2(0, 0.35))
	_ridge(s, tail, 4, 39, 2, 0.34, white_low.lerp(gold, 0.3), Color("fff0b0"), 0.6)
	s.bone("seg5")
	for i in 6:
		var a := TAU * float(i) / 5.0
		var out := Vector3(0, cos(a), sin(a)) * (0.0 if i == 5 else 1.0)
		s.tuft(Vector3(0.76, 0.25, 0.6), (Vector3(0.8, 0.7, -0.2) + out * 0.5).normalized(), Vector3(0.0, 0.3, 0) - out * 0.3, 0.5 if i == 5 else 0.36, Vector2.ONE * 0.085, white_low, white, Vector3.BACK, 5, 6)
	var rise := _serpent(s, _smooth([[-0.02, 0.6, -0.1, 0.3, 0, -1, 0.8], [0, 0.9, 0.12, 0.37, 0, -0.5, 1], [0, 1.24, 0.14, 0.35, 0, 0, 1], [0, 1.56, 0.04, 0.29, 0, 0.1, 1], [0, 1.84, 0.12, 0.26, 0, -0.3, 1]], 14), ["body", "chest", "neck"], "body", tone, 14, Vector2(0.15, 0.97))
	_ridge(s, rise, 4, 14, 2, 0.4, white_low, white, -0.7, true)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.32, 1.02, 0.18)
		s.bone("arm_" + tag, "body", sh)
		var hand := Vector3(side * 0.52, 0.14, 0.42) if side > 0.0 else Vector3(-0.66, 0.92, 0.6)
		s.tube([sh, sh.lerp(hand, 0.5) + Vector3(side * 0.16, 0.02, -0.08), hand], [Vector2.ONE * 0.16, Vector2.ONE * 0.13, Vector2.ONE * 0.11], [green, green, deep], 11, Vector3.UP if side < 0.0 else Vector3.BACK)
		s.tuft(sh.lerp(hand, 0.5) + Vector3(side * 0.2, 0.06, -0.12), Vector3(side * 0.6, 0.6, -1).normalized(), Vector3(0, 0.3, 0), 0.4, Vector2(0.09, 0.06), white_low, white, Vector3.UP, 4, 6)
		s.gloss(0.6)
		s.ring(hand.lerp(sh, 0.22) + Vector3(side * 0.05, 0, -0.02), hand - sh, 0.125, 0.035, GOLD_HI, GOLD_LOW, 11, 4)
		s.gloss(0.0)
		_paw(s, hand, 0.16, Vector3(side * 0.1, 0.0, 1).normalized(), green, deep, Color("f0d890"), 4)
	var c := Vector3(0, 2.14, 0.26)
	_lung_head(s, "neck", c, 1.2, {"skin": green, "deep": deep, "cream": Color("dcd08c"), "cream_low": Color("a88a44"), "iris": Color("8a5a08"), "iris_low": Color("ffe060"), "mood": "sleepy", "eye": 0.145, "long": 1.1, "nose": Color("38b078"), "fangs": 0.9})
	_mane(s, c, 1.2, 11, 0.5, 0.14, white_low, white, -0.14, 140.0, 0.9)
	_lung_trim(s, c, 1.2, white, Color("f0f0e8"), Color("b88a3c"), Color("ffe8a8"), gold, 0.72, 0.62, 3)
	# Long white moustaches and a jade of rank on the brow.
	for side: float in [-1.0, 1.0]:
		s.bone("sway_m" + ("l" if side > 0.0 else "r"), "head", c + Vector3(side * 0.15, -0.16, 0.74))
		s.tuft(c + Vector3(side * 0.1, -0.15, 0.76), Vector3(side * 0.9, -0.35, 0.1).normalized(), Vector3(-side * 0.25, -0.7, 0), 0.5, Vector2(0.065, 0.055), white, Color("f0f0e8"), Vector3.BACK, 6, 7)
	s.bone("head")
	s.gloss(0.8)
	s.dome(c + Vector3(0, 0.33, 0.42), Vector3(0, 0.6, 1), Vector3.UP, 0.085, 0.12, 0.05, Color("b0ffd0"), Color("18b878"), 12, 3)


func dragon_god(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("fff0c0")
	s.rim_amount = 0.5
	var white := Color("dcd8d4")
	var shade := Color("c8985a")
	var jade := Color("1fb08e")
	var jade_tip := Color("a0f8d0")
	var tone := {"back": white, "mid": white, "low": shade, "belly": Color("eab83e"), "belly_low": Color("a86c1e"), "scale": 0.045, "half": 0.85}
	_cloud(s, Vector3(0, 0.14, 0), 1.02, 8, 0.38, 0.62, Color("b8c4e4"), Color("8494c8"))
	s.ball(Vector3(0.1, 0.5, 0.0), Vector3(0.72, 0.3, 0.6), shade, shade.darkened(0.2), 12, 6)
	# Two great coils, the tail flung up behind.
	var coil := [[0.05, 1.06, 0.42, 0.33, 0, -0.8, 1], [-0.4, 0.92, 0.42, 0.33, 0, -1, 0.3], [-0.74, 0.82, 0.02, 0.33, 0, -1, 0], [-0.52, 0.76, -0.5, 0.32, 0, -1, 0], [0.12, 0.7, -0.68, 0.31, 0, -1, 0], [0.72, 0.6, -0.4, 0.3, 0, -1, 0], [0.92, 0.5, 0.2, 0.28, 0, -1, 0], [0.5, 0.42, 0.72, 0.26, 0, -1, 0], [-0.22, 0.4, 0.8, 0.24, 0, -1, 0], [-0.9, 0.42, 0.44, 0.21, 0, -1, 0], [-1.2, 0.56, -0.1, 0.17, 0, -1, 0], [-1.24, 0.86, -0.5, 0.13, 0, -1, -0.6], [-1.1, 1.24, -0.68, 0.09, 0, -0.5, -1], [-0.98, 1.54, -0.62, 0.04, 0, 0, -1]]
	var tail := _serpent(s, _smooth(coil, 40), ["body", "body", "body", "body", "tail", "tail2", "tail3"], "body", tone, 13, Vector2(0, 0.45))
	_ridge(s, tail, 4, 39, 3, 0.4, GOLD, Color("ffe694"), 0.6)
	s.bone("tail3")
	for i in 7:
		var a := TAU * float(i) / 6.0
		var out := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 6 else 1.0)
		s.tuft(Vector3(-0.99, 1.48, -0.63), (Vector3(0.15, 1, 0.1) + out * 0.6).normalized(), Vector3(0.1, 0.25, 0) - out * 0.3, 0.68 if i == 6 else 0.5, Vector2.ONE * 0.12, jade, jade_tip, Vector3.RIGHT, 5, 6)
	var rise := _serpent(s, _smooth([[-0.16, 0.98, 0.42, 0.26, 0, -1, 1], [0.0, 1.2, 0.42, 0.37, 0, -0.4, 1], [0.0, 1.58, 0.26, 0.38, 0, 0.1, 1], [0, 1.94, 0.08, 0.33, 0, 0.15, 1], [0, 2.26, 0.1, 0.29, 0, -0.2, 1], [0, 2.5, 0.24, 0.27, 0, -0.4, 1]], 15), ["body", "chest", "neck"], "body", tone, 14, Vector2(0.1, 0.97))
	_ridge(s, rise, 4, 15, 2, 0.46, jade, jade_tip, -0.7, true)
	# A collar and breast jewel of temple gold.
	s.bone("chest")
	s.gloss(0.6)
	s.ring(Vector3(0, 1.92, 0.09), Vector3(0, 1, 0.1), 0.36, 0.06, GOLD_HI, GOLD_LOW, 18, 5)
	for i in range(-2, 3):
		var a := deg_to_rad(float(i) * 30.0)
		var out := Vector3(sin(a), 0, cos(a))
		_kranok(s, Vector3(0, 1.9, 0.08) + out * 0.4, Vector3(0, -1, 0) + out * 0.25, out, 0.3 if i == 0 else 0.22, 1.0 if i >= 0 else -1.0, GOLD_HI, GOLD, 0.04)
	s.ball(Vector3(0, 1.88, 0.5), Vector3(0.085, 0.1, 0.05), jade_tip, jade, 10, 6)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		var sh := Vector3(side * 0.36, 1.74, 0.16)
		s.bone("arm_" + tag, "chest", sh)
		var hand := sh + Vector3(side * 0.06, -0.2, 0.66)
		var elbow := sh.lerp(hand, 0.45) + Vector3(side * 0.26, -0.16, -0.08)
		s.tube([sh, elbow, hand], [Vector2.ONE * 0.155, Vector2.ONE * 0.125, Vector2.ONE * 0.105], [white, white, shade], 11, Vector3.UP)
		s.tuft(elbow + Vector3(side * 0.05, 0.02, -0.06), Vector3(side * 0.7, 0.5, -1).normalized(), Vector3(0, 0.3, 0), 0.44, Vector2(0.1, 0.06), jade, jade_tip, Vector3.UP, 4, 6)
		s.gloss(0.6)
		s.ring(hand.lerp(elbow, 0.35), hand - elbow, 0.125, 0.04, GOLD_HI, GOLD_LOW, 11, 4)
		s.gloss(0.0)
		_paw(s, hand, 0.145, Vector3(side * 0.05, 0.1, 1).normalized(), GOLD_HI, GOLD, Color("fff0c0"), 4)
	# The sun-halo behind the head: a rim, a jade ring and tongues of flame.
	s.bone("chest")
	var hub := Vector3(0, 2.86, -0.3)
	var face := Vector3(0, 0.12, 1).normalized()
	s.gloss(0.5)
	s.ring(hub, face, 0.9, 0.05, GOLD_HI, GOLD, 26, 5)
	s.paint(T.GLOW)
	s.ring(hub, face, 0.78, 0.024, jade_tip, Color("5ff0c0"), 22, 4)
	s.paint(T.LIT, 0.5)
	s.plate(T.circle(0.88, -1.0, 30), Transform3D(Basis(Vector3.RIGHT, Vector3.UP.slide(face).normalized(), face), hub), 0.03, Color("0c7a7c"), Color("1a3f78"), GOLD)
	for i in 12:
		var a := TAU * float(i) / 12.0
		var out := Vector3(cos(a), sin(a), 0)
		out = (out - face * out.dot(face)).normalized()
		_kranok(s, hub + out * 0.92, out, face, 0.42 if i % 2 == 0 else 0.27, 1.0 if cos(a) >= 0.0 else -1.0, Color("ffe07a"), GOLD, 0.05)
	s.gloss(0.0)
	var c := Vector3(0, 2.8, 0.36)
	_lung_head(s, "neck", c, 1.25, {"skin": white, "deep": shade, "cream": Color("eab83e"), "cream_low": Color("a86c1e"), "iris": Color("0a6a5c"), "iris_low": Color("4cf0b8"), "mood": "angry", "eye": 0.145, "long": 1.0, "nose": Color("f0c050")})
	_mane(s, c, 1.25, 11, 0.48, 0.145, jade, jade_tip, -0.12, 140.0, 0.55)
	_lung_trim(s, c, 1.25, jade, jade_tip, GOLD, Color("fff0a8"), GOLD_HI, 0.86, 0.4, 3)
	s.gloss(0.6)
	for i: int in [-1, 0, 1]:
		var out := Vector3(float(i) * 0.5, 0.45, 1).normalized()
		_kranok(s, c + Vector3(float(i) * 0.2, 0.36, 0.42 - absf(float(i)) * 0.06), Vector3(float(i) * 0.45, 1, -0.2), out, 0.56 if i == 0 else 0.4, 1.0 if i >= 0 else -1.0, Color("ffe07a"), GOLD, 0.05)
	s.dome(c + Vector3(0, 0.36, 0.48), Vector3(0, 0.5, 1), Vector3.UP, 0.1, 0.13, 0.06, jade_tip, jade, 12, 3)
	s.gloss(0.0)
	# The dragon pearl floats between his claws; two jade stars circle him.
	s.bone("sway_pearl", "chest", Vector3(0, 1.5, 0.9))
	_pearl(s, Vector3(0, 1.56, 1.02), 0.22, Color("e8821c"), Color("ffe07a"), 5)
	s.bone("spin_stars", "body", Vector3(0, 1.5, 0))
	s.paint(T.GLOW)
	for i in 2:
		var a := 2.4 + PI * i
		s.ball(Vector3(cos(a) * 1.3, 1.5 + 0.3 * i, sin(a) * 1.3), Vector3.ONE * 0.1, Color("e8fff4"), Color("3cd8b0"), 8, 5)
	s.paint(T.LIT)


# --- the Thai heaven: shared dress -------------------------------------------------------

## กนก, the Thai flame: from `at` toward `up`, facing `out`, curling to its left (flip 1).
func _kranok(s: T, at: Vector3, up: Vector3, out: Vector3, size: float, flip: float, top: Color, low: Color, thick := 0.03) -> void:
	up = up.normalized()
	var x := up.cross(out).normalized() * flip
	var shape := PackedVector2Array()
	for p: Array in [[-0.15, 0.0], [-0.27, 0.2], [-0.23, 0.45], [-0.08, 0.66], [0.02, 0.82], [0.22, 1.0], [0.16, 0.8], [0.18, 0.64], [0.32, 0.5], [0.2, 0.4], [0.24, 0.2], [0.14, 0.0]]:
		shape.append(Vector2(p[0], p[1]) * size)
	s.plate(shape, Transform3D(Basis(x, up, x.cross(up).normalized()), at), thick, top, low, low.darkened(0.25))


## ชฎา, a tiered Thai crown on the top of a head: `c` the middle of its band, R the band's
## radius, `tall` the height to its tip. `cloth` colours the bands between the gold.
func _chada(s: T, c: Vector3, R: float, tall: float, cloth: Color, gem: Color, tiers := 3, ears := 0.0, squeeze := 0.95) -> void:
	var was := s._gloss
	s.gloss(0.55)
	var pts := [[-0.05, 1.0, GOLD_LOW], [-0.02, 1.08, GOLD], [0.06, 1.08, GOLD_HI], [0.08, 0.99, GOLD_LOW], [0.14, 0.97, cloth], [0.16, 1.02, GOLD], [0.2, 0.98, GOLD_HI], [0.22, 0.88, GOLD_LOW]]
	for i in tiers:
		var h := lerpf(0.24, 0.6, float(i) / float(tiers))
		var step := 0.36 / float(tiers)
		var r := lerpf(0.84, 0.3, float(i) / float(tiers))
		pts.append([h, r * 0.94, cloth if i % 2 == 0 else GOLD])
		pts.append([h + step * 0.72, r, GOLD_HI])
		pts.append([h + step * 0.95, r * 0.8, GOLD_LOW])
	pts.append_array([[0.64, 0.24, GOLD], [0.68, 0.24, GOLD_HI], [0.72, 0.15, GOLD], [0.84, 0.08, GOLD_HI], [1.0, 0.015, GOLD_HI]])
	var rings := []
	for p: Array in pts:
		rings.append({"c": c + Vector3(0, float(p[0]) * tall, -float(p[0]) * tall * 0.08), "u": Vector3(R * float(p[1]), 0, 0), "w": Vector3(0, 0, R * float(p[1]) * squeeze), "col": p[2]})
	s.loft(rings, 11)
	# The diadem's flame in front with its gem, smaller ones beside it.
	for i: int in [-2, -1, 0, 1, 2]:
		var a := deg_to_rad(float(i) * 34.0)
		var out := Vector3(sin(a), 0, cos(a) * squeeze)
		_kranok(s, c + out * R * 1.05 + Vector3(0, tall * 0.08, 0), Vector3.UP + out * 0.12, out.normalized(), tall * (0.34 if i == 0 else 0.24), 1.0 if i >= 0 else -1.0, GOLD_HI, GOLD, R * 0.1)
	s.ball(c + Vector3(0, tall * 0.13, R * squeeze * 1.12), Vector3(R * 0.14, tall * 0.07, R * 0.09), gem.lightened(0.4), gem, 8, 5)
	if ears > 0.0:
		for side: float in [-1.0, 1.0]:
			_kranok(s, c + Vector3(side * R * 1.06, -ears * 0.55, R * 0.12), Vector3(side * 0.42, 1, -0.12), Vector3(-side * 0.15, 0, 1), ears, side, GOLD_HI, GOLD, R * 0.12)
			s.ball(c + Vector3(side * R * 1.07, -ears * 0.62, R * 0.16), Vector3.ONE * ears * 0.11, gem.lightened(0.4), gem, 6, 4)
	s.gloss(was)


## An arm in gold armlets on bones arm_ and hand_, ending in a fist with its thumb.
func _arm(s: T, side: float, sh: Vector3, elbow: Vector3, hand: Vector3, r: float, skin: Color, low: Color, parent := "chest", sleeve := Color(0, 0, 0, 0), fist := 1.15) -> void:
	var tag := "l" if side > 0.0 else "r"
	s.bone("arm_" + tag, parent, sh)
	s.tube([sh, elbow, hand], [Vector2.ONE * r, Vector2.ONE * r * 0.92, Vector2.ONE * r * 0.82], [skin, skin, low], 9, Vector3.BACK)
	if sleeve.a > 0.0:
		s.tube([sh, sh.lerp(elbow, 0.55)], [Vector2.ONE * r * 1.14, Vector2.ONE * r * 1.12], [sleeve, sleeve.darkened(0.15)], 9, Vector3.BACK)
	s.gloss(0.55)
	s.ring(sh.lerp(elbow, 0.68), elbow - sh, r * 1.02, r * 0.26, GOLD_HI, GOLD_LOW, 11, 4)
	s.bone("hand_" + tag, "arm_" + tag, hand)
	s.tube([hand.lerp(elbow, 0.42), hand.lerp(elbow, 0.3), hand.lerp(elbow, 0.1), hand], [Vector2.ONE * r * 0.92, Vector2.ONE * r * 1.12, Vector2.ONE * r * 1.0, Vector2.ONE * r * 1.12], [GOLD_LOW, GOLD_HI, GOLD, GOLD_HI], 12, Vector3.BACK)
	s.gloss(0.0)
	var dir := (hand - elbow).normalized()
	s.ball(hand + dir * r * 0.75, Vector3.ONE * r * fist, skin, low, 10, 6)
	s.ball(hand + dir * r * 0.7 + Vector3(-side * r * 0.8, 0, r * 0.6), Vector3(0.45, 0.45, 0.6) * r * fist, skin, low, 6, 4)


## A leg in puffed silk breeches (โจงกระเบน), gold anklet and a round foot.
func _leg(s: T, side: float, hip: Vector3, ground: float, r: float, cloth: Color, cloth_low: Color, skin: Color, skin_low: Color) -> void:
	s.bone("leg_" + ("l" if side > 0.0 else "r"), "body", hip)
	var foot := Vector3(hip.x + side * r * 0.2, ground, hip.z)
	s.ball(hip + Vector3(side * r * 0.12, -r * 0.35, 0), Vector3(1.12, 1.2, 1.12) * r, cloth, cloth_low, 11, 7)
	s.tube([hip + Vector3(side * r * 0.16, -r * 1.0, 0), foot + Vector3(0, r * 0.7, 0)], [Vector2.ONE * r * 0.74, Vector2.ONE * r * 0.68], [skin, skin_low], 9)
	s.gloss(0.55)
	s.ring(hip + Vector3(side * r * 0.16, -r * 1.35, 0), Vector3.UP, r * 0.84, r * 0.17, GOLD_HI, GOLD_LOW, 11, 4)
	s.ring(foot + Vector3(0, r * 0.75, 0), Vector3.UP, r * 0.72, r * 0.18, GOLD_HI, GOLD_LOW, 11, 4)
	s.gloss(0.0)
	s.ball(foot + Vector3(side * r * 0.06, r * 0.42, r * 0.4), Vector3(0.86, 0.45, 1.25) * r, skin, skin_low, 11, 6)


## กรองคอ, the wide jewelled collar lying on the shoulders round `c`.
func _collar(s: T, c: Vector3, neck: float, wide: float, drop: float, cloth: Color, gem: Color, squeeze := 0.85) -> void:
	s.gloss(0.2)
	var rings := []
	for p: Array in [[0.0, 0.05, GOLD], [0.12, 0.1, GOLD_HI], [0.25, 0.04, GOLD_LOW], [0.32, -0.02, cloth], [0.68, -0.4, cloth.darkened(0.12)], [0.75, -0.46, GOLD_LOW], [0.88, -0.62, GOLD_HI], [1.0, -0.86, GOLD], [0.96, -1.0, GOLD_LOW]]:
		var r := lerpf(neck, wide, p[0])
		rings.append({"c": c + Vector3(0, float(p[1]) * drop, 0), "u": Vector3(r, 0, 0), "w": Vector3(0, 0, r * squeeze), "col": p[2]})
	s.loft(rings, 14)
	s.ball(c + Vector3(0, -drop * 0.55, wide * squeeze * 0.9), Vector3(wide * 0.17, wide * 0.2, wide * 0.1), gem.lightened(0.4), gem, 8, 5)
	s.gloss(0.0)


## อินทรธนู, the flame rising from a shoulder.
func _epaulet(s: T, side: float, at: Vector3, size: float, parent := "chest") -> void:
	s.bone(parent)
	s.gloss(0.5)
	_kranok(s, at, Vector3(side * 0.95, 0.75, -0.05), Vector3(-side * 0.1, 0.1, 1), size, -side, GOLD_HI, GOLD, size * 0.16)
	_kranok(s, at + Vector3(-side * size * 0.1, 0, -size * 0.16), Vector3(side * 0.55, 1, -0.2), Vector3(-side * 0.1, 0.1, 1), size * 0.75, -side, GOLD_HI, GOLD_LOW, size * 0.12)
	s.gloss(0.0)


## A gold belt round `c`, with a buckle and the hanging panels of royal dress in front.
func _belt(s: T, c: Vector3, rx: float, rz: float, thick: float, long: float, cloth: Color, cloth2: Color, gem: Color) -> void:
	s.gloss(0.5)
	s.ring(c, Vector3.UP, rx, thick, GOLD_HI, GOLD_LOW, 18, 5, rz / rx)
	for side: float in [-1.0, 1.0]:
		var at := Transform3D(Basis(Vector3(1, 0, -side * 0.55).normalized(), Vector3(side * 0.12, 1, 0.14).normalized(), Vector3(side * 0.55, 0, 1)).orthonormalized(), c + Vector3(side * rx * 0.42, -thick * 0.5, rz * 0.96 + thick * 0.4))
		s.plate(_tongue(long * 0.8, rx * 0.24), at, thick * 0.5, GOLD_HI, GOLD, GOLD_LOW)
		s.plate(_tongue(long * 0.7, rx * 0.16), at.translated_local(Vector3(0, 0, thick * 0.3)), thick * 0.3, cloth2, cloth2.darkened(0.15), cloth2.darkened(0.3))
	var mid := Transform3D(Basis(Vector3.RIGHT, Vector3(0, 1, 0.12).normalized(), Vector3(0, -0.12, 1).normalized()), c + Vector3(0, -thick * 0.4, rz + thick * 0.8))
	s.plate(_tongue(long, rx * 0.3), mid, thick * 0.5, GOLD_HI, GOLD, GOLD_LOW)
	s.plate(_tongue(long * 0.88, rx * 0.2), mid.translated_local(Vector3(0, 0, thick * 0.35)), thick * 0.3, cloth, cloth.darkened(0.2), cloth.darkened(0.3))
	s.ball(c + Vector3(0, 0, rz + thick * 1.1), Vector3(thick * 1.7, thick * 1.5, thick * 0.9), GOLD_HI, GOLD_LOW, 10, 6)
	s.ball(c + Vector3(0, 0, rz + thick * 1.7), Vector3(thick * 0.9, thick * 0.8, thick * 0.6), gem.lightened(0.4), gem, 7, 5)
	s.gloss(0.0)


static func _tongue(long: float, half: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-half * 0.8, 0), Vector2(half * 0.8, 0), Vector2(half, -long * 0.55), Vector2(half * 0.75, -long * 0.8), Vector2(0, -long), Vector2(-half * 0.75, -long * 0.8), Vector2(-half, -long * 0.55)])


## A silk ribbon along `rows` ([x, y, z, half width]); `across` is the way its width lies.
func _silk(s: T, rows: Array, across: Vector3, col: Color, tip: Color, n := 12) -> void:
	var path := []
	var radii := []
	var tones := []
	var all := _smooth(rows, n)
	for i in all.size():
		path.append(_v(all[i]))
		radii.append(Vector2(0.012 + 0.12 * maxf(all[i][3], 0.0), maxf(all[i][3], 0.002)))
		tones.append(col.lerp(tip, float(i) / float(all.size() - 1)))
	s.tube(path, radii, tones, 6, across)


## A gentle human face: brows, a dot of a nose, eyes, cheeks and a smile.
func _face(s: T, c: Vector3, r: Vector3, size: float, iris: Color, iris_low: Color, brow: Color, blush: Color, mood := "cute", lid := Color("c08868"), smile := 0.2) -> void:
	s.eyes("head", c, r, 25, -2, size, iris, iris_low, mood, lid)
	s.cheeks(c, r, 42, -20, 0.13, blush)
	if smile > 0.0:
		s.mouth(c, r, 0, -22, smile, smile * 0.9)
	for side: float in [-1.0, 1.0]:
		s.line_on(c, r, side * 25, 24, PackedVector2Array([Vector2(-0.15, -0.02 * side), Vector2(-0.05, 0.035), Vector2(0.05, 0.035), Vector2(0.15, 0.02 * side)]), 0.018, brow)
	s.line_on(c, r, 0, -11, T.arc(0.035, 0.03, 5), 0.012, lid.darkened(0.2))


# --- ดินแดนเทวาลัย ---------------------------------------------------------------------------

func heaven_lantern(s: T) -> void:
	s.rig = "float"
	s.rim = Color("fff0d0")
	var skin := Color("dba27c")
	var skin_low := Color("b87860")
	var silk := Color("8a3fae")
	var silk_low := Color("5a2888")
	var sash := Color("e0487c")
	_cloud(s, Vector3(0, 0.16, 0), 0.27, 7, 0.17, 0.72, Color("a8bce8"), Color("7488c8"))
	_curl(s, Vector3(0.44, 0.24, 0.06), Vector3(1, 0, -0.3).normalized(), Vector3.UP, 0.13, 0.06, Color("b4c6ee"), Color("ccdaf6"), 1.2, -PI * 0.5)
	_curl(s, Vector3(-0.44, 0.22, -0.06), Vector3(-1, 0, -0.3).normalized(), Vector3.UP, 0.12, 0.055, Color("b4c6ee"), Color("ccdaf6"), 1.2, -PI * 0.5)
	# The silk skirt with its gold hem.
	var rings := []
	for p: Array in [[0.78, 0.2, silk], [0.66, 0.235, silk], [0.5, 0.29, silk], [0.36, 0.33, silk_low], [0.35, 0.35, GOLD_LOW], [0.33, 0.36, GOLD_HI], [0.28, 0.365, GOLD], [0.26, 0.3, GOLD_LOW]]:
		rings.append({"c": Vector3(0, p[0], 0), "u": Vector3(p[1], 0, 0), "w": Vector3(0, 0, float(p[1]) * 0.9), "col": p[2]})
	s.loft(rings, 16)
	_belt(s, Vector3(0, 0.74, 0), 0.215, 0.19, 0.035, 0.4, sash, Color("2aa090"), Color("38d0c0"))
	s.bone("chest", "body", Vector3(0, 0.76, 0))
	s.ball(Vector3(0, 0.9, 0), Vector3(0.225, 0.23, 0.185), skin, skin_low, 14, 9)
	_silk(s, [[-0.2, 0.72, 0.1, 0.07], [-0.06, 0.84, 0.2, 0.08], [0.1, 0.99, 0.17, 0.075], [0.2, 1.1, 0.0, 0.07], [0.16, 1.02, -0.18, 0.08], [0.2, 0.78, -0.32, 0.1]], Vector3(0.75, 0.65, 0), sash, sash.darkened(0.1))
	s.bone("sway_sabai", "chest", Vector3(0.18, 0.9, -0.24))
	_silk(s, [[0.18, 0.9, -0.24, 0.085], [0.24, 0.66, -0.38, 0.11], [0.4, 0.44, -0.44, 0.13], [0.62, 0.34, -0.42, 0.12], [0.76, 0.42, -0.4, 0.02]], Vector3(0.3, 0.3, 1), sash, Color("ff9ab8"))
	s.bone("chest")
	_collar(s, Vector3(0, 1.06, 0), 0.12, 0.24, 0.1, Color("2aa090"), sash)
	_arm(s, 1.0, Vector3(0.21, 0.99, 0.02), Vector3(0.34, 0.86, 0.1), Vector3(0.28, 0.9, 0.28), 0.075, skin, skin_low)
	_arm(s, -1.0, Vector3(-0.21, 0.99, 0.02), Vector3(-0.38, 0.86, 0.1), Vector3(-0.42, 0.92, 0.28), 0.075, skin, skin_low)
	# The lantern on its bent pole.
	s.gloss(0.5)
	s.limb([Vector3(-0.42, 0.5, 0.3), Vector3(-0.44, 1.0, 0.33), Vector3(-0.46, 1.42, 0.34), Vector3(-0.54, 1.62, 0.36), Vector3(-0.7, 1.66, 0.4), Vector3(-0.78, 1.56, 0.42)], [Vector2.ONE * 0.03, Vector2.ONE * 0.03, Vector2.ONE * 0.028, Vector2.ONE * 0.026, Vector2.ONE * 0.024, Vector2.ONE * 0.022], [GOLD_LOW, GOLD, GOLD, GOLD_HI], 8, Vector3.BACK)
	s.ball(Vector3(-0.44, 1.44, 0.34), Vector3.ONE * 0.05, GOLD_HI, GOLD_LOW, 7, 5)
	s.bone("sway_lamp", "hand_r", Vector3(-0.78, 1.56, 0.42))
	var lamp := Vector3(-0.78, 1.2, 0.42)
	s.limb([Vector3(-0.78, 1.56, 0.42), Vector3(-0.78, 1.42, 0.42)], [Vector2.ONE * 0.014], [GOLD_LOW], 6)
	s.paint(T.GLOW, 0.0)
	var glow := []
	for p: Array in [[0.15, 0.1, Color("ffb23c")], [0.08, 0.185, Color("ffd668")], [0.0, 0.215, Color("fff0a4")], [-0.08, 0.185, Color("ffd668")], [-0.15, 0.1, Color("ff9a34")]]:
		glow.append({"c": lamp + Vector3(0, p[0], 0), "u": Vector3(p[1], 0, 0), "w": Vector3(0, 0, p[1]), "col": p[2]})
	s.loft(glow, 12)
	s.paint(T.LIT, 0.4)
	for i in 6:
		var a := TAU * float(i) / 6.0
		var out := Vector3(cos(a), 0, sin(a))
		s.tube([lamp + out * 0.1 + Vector3(0, 0.15, 0), lamp + out * 0.195 + Vector3(0, 0.08, 0), lamp + out * 0.225, lamp + out * 0.195 + Vector3(0, -0.08, 0), lamp + out * 0.1 + Vector3(0, -0.15, 0)], [Vector2.ONE * 0.014], [Color("c8342c")], 4, out.cross(Vector3.UP))
	s.tube([lamp + Vector3(0, 0.13, 0), lamp + Vector3(0, 0.16, 0), lamp + Vector3(0, 0.22, 0), lamp + Vector3(0, 0.27, 0)], [Vector2.ONE * 0.13, Vector2.ONE * 0.15, Vector2.ONE * 0.06, Vector2.ONE * 0.002], [GOLD_LOW, GOLD_HI, GOLD, GOLD_HI], 12)
	s.ring(lamp + Vector3(0, -0.15, 0), Vector3.UP, 0.1, 0.028, GOLD_HI, GOLD_LOW, 10, 4)
	for i in 3:
		s.tuft(lamp + Vector3((i - 1) * 0.06, -0.16, 0), Vector3((i - 1) * 0.2, -1, 0), Vector3.ZERO, 0.24, Vector2.ONE * 0.03, Color("d83a3a"), Color("ff8a5a"), Vector3.RIGHT, 3, 6)
	s.gloss(0.0)
	s.bone("head", "chest", Vector3(0, 1.08, 0.02))
	var c := Vector3(0, 1.42, 0.03)
	var r := Vector3(0.42, 0.375, 0.38)
	s.ball(c, r, skin.lightened(0.06), skin_low.lightened(0.12), 18, 10)
	s.ball(c + Vector3(0, 0.05, -0.075), r * 1.04, Color("4a3048"), Color("2c1c34"), 14, 8)
	_face(s, c, r, 0.13, Color("5a2a78"), Color("b878e8"), Color("4a3048"), Color("f08078"))
	_chada(s, c + Vector3(0, 0.27, -0.03), 0.27, 0.62, silk, sash, 3, 0.36)
	# A small ring of light behind the head.
	s.gloss(0.5)
	var hub := c + Vector3(0, 0.1, -0.5)
	s.plate(T.circle(0.5, -1.0, 24), Transform3D(Basis(), hub), 0.03, Color("ffe9a8"), Color("f0b058"), GOLD)
	s.ring(hub, Vector3.BACK, 0.5, 0.032, GOLD_HI, GOLD, 22, 4)
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var out := Vector3(cos(a), sin(a), 0)
		_kranok(s, hub + out * 0.53, out, Vector3.BACK, 0.17, 1.0 if cos(a) > 0.0 else -1.0, GOLD_HI, GOLD, 0.025)
	s.gloss(0.0)


func heaven_hound(s: T) -> void:
	s.rig = "biped"
	s.strike = "bite"
	s.rim = Color("ffe0a0")
	var red := Color("cc3c26")
	var deep := Color("8a1e22")
	var gold := Color("e8a22c")
	var teal := Color("12908a")
	var c := Vector3(0, 0.8, 0)
	var r := Vector3(0.36, 0.38, 0.33)
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.18, 0.52, 0)
		s.bone("leg_" + ("l" if side > 0.0 else "r"), "body", hip)
		s.ball(hip + Vector3(side * 0.02, -0.04, 0), Vector3(0.18, 0.2, 0.19), teal, teal.darkened(0.35), 11, 6)
		s.tube([hip + Vector3(side * 0.03, -0.16, 0), hip + Vector3(side * 0.03, -0.42, 0.0)], [Vector2.ONE * 0.075, Vector2.ONE * 0.065], [gold, GOLD_LOW], 9)
		s.gloss(0.5)
		s.ring(hip + Vector3(side * 0.03, -0.2, 0), Vector3.UP, 0.1, 0.035, GOLD_HI, GOLD_LOW, 10, 4)
		s.gloss(0.0)
		for i in 4:
			var a := [-0.6, 0.0, 0.6, PI][i] as float
			var out := Vector3(sin(a), -0.02, cos(a))
			var root := hip + Vector3(side * 0.03, -0.45, 0.0)
			s.limb([root, root + out * (0.17 if i < 3 else 0.09)], [Vector2.ONE * 0.05, Vector2.ONE * 0.042], [gold, GOLD_LOW], 5)
			s.spike(root + out * (0.18 if i < 3 else 0.1), out, Vector3(0, -0.4, 0), 0.12, 0.036, Color("4a2430"), Color("7a4048"), 3, 6)
	s.bone("tail", "body", Vector3(0, 0.62, -0.26))
	for i in 5:
		var x := (float(i) - 2.0) * 0.36
		s.tuft(Vector3(x * 0.2, 0.62, -0.24), Vector3(x, 0.55 - absf(x) * 0.3, -1).normalized(), Vector3(0, 0.3, 0), 0.62 - absf(x) * 0.15, Vector2(0.11, 0.035), red if i % 2 == 0 else teal, gold, Vector3.UP, 4, 5)
	s.bone("chest", "body", Vector3(0, 0.56, 0))
	s.ball(c, r, red, deep, 18, 10)
	s.patch(c, r, 0, -4, T.circle(0.56, 0.8, 18), Color("f0b84a"), Color("c87c2c"), 0.01, 3)
	for row in 3:
		for i in 3 - row % 2:
			s.patch(c, r, (float(i) - (1.0 if row % 2 == 0 else 0.5)) * 24.0, 12 - row * 17, T.arc(0.13, 0.16, 7), Color("b8641e"), Color("b8641e"), 0.018, 1)
	_belt(s, Vector3(0, 0.58, 0), 0.31, 0.28, 0.045, 0.36, Color("c02c3c"), teal, Color("30d0b0"))
	_collar(s, Vector3(0, 1.08, 0.0), 0.17, 0.34, 0.13, teal, Color("f04a50"))
	for side: float in [-1.0, 1.0]:
		var tag := "l" if side > 0.0 else "r"
		_arm(s, side, Vector3(side * 0.31, 0.96, 0.05), Vector3(side * 0.48, 0.8, 0.13), Vector3(side * 0.4, 0.78, 0.33), 0.09, red, deep)
		for k in 3:
			s.spike(Vector3(side * 0.38 + (float(k) - 1.0) * 0.055, 0.76, 0.47), Vector3((float(k) - 1.0) * 0.3, -0.3, 1), Vector3(0, -0.4, 0), 0.11, 0.032, gold, Color("fff0c0"), 3, 6)
		_wing(s, side, Vector3(side * 0.2, 1.02, -0.24), 1.35, 1.05, teal, Color("e8a22c"), red, "chest", 6)
	s.bone("head", "chest", Vector3(0, 1.12, 0.02))
	var hc := Vector3(0, 1.48, 0.06)
	var hr := Vector3(0.45, 0.41, 0.41)
	s.ball(hc, hr, red.lightened(0.05), deep.lightened(0.08), 18, 10)
	# A pale mask round the eyes, then the great hooked beak.
	for side: float in [-1.0, 1.0]:
		s.patch(hc, hr, side * 30, 2, T.circle(0.36, 0.4, 16), Color("f2cf8a"), Color("e0a04c"), 0.006, 2)
		s.tuft(hc + Vector3(side * 0.1, 0.2, 0.36), Vector3(side, 0.4, 0.0).normalized(), Vector3(0, 0.25, -0.4), 0.42, Vector2(0.06, 0.05), Color("ffd060"), gold, Vector3.BACK, 5, 6)
	s.eyes("head", hc, hr, 33, 4, 0.155, Color("8a3206"), Color("ffb428"))
	var beak := hc + Vector3(0, -0.13, 0.37)
	s.gloss(0.45)
	s.loft([{"c": beak + Vector3(0, 0.02, -0.08), "u": Vector3(0.16, 0, 0), "w": Vector3(0, 0.12, 0), "w2": Vector3(0, 0.07, 0), "top": Color("ffd050"), "mid": gold, "low": GOLD_LOW},
		{"c": beak + Vector3(0, 0.02, 0.06), "u": Vector3(0.135, 0, 0), "w": Vector3(0, 0.12, 0.03), "w2": Vector3(0, 0.06, 0), "top": Color("ffd050"), "mid": gold, "low": GOLD_LOW},
		{"c": beak + Vector3(0, -0.01, 0.18), "u": Vector3(0.11, 0, 0), "w": Vector3(0, 0.1, 0.06), "w2": Vector3(0, 0.07, 0.03), "top": Color("ffd050"), "mid": gold, "low": GOLD_LOW},
		{"c": beak + Vector3(0, -0.09, 0.27), "u": Vector3(0.06, 0, 0), "w": Vector3(0, 0.07, 0.07), "w2": Vector3(0, 0.05, 0.05), "col": gold},
		{"c": beak + Vector3(0, -0.17, 0.27), "u": Vector3(0.006, 0, 0), "w": Vector3(0, 0.004, 0.006), "col": GOLD_LOW}], 16)
	s.bone("jaw", "head", beak + Vector3(0, -0.06, -0.06))
	s.ball(beak + Vector3(0, -0.085, 0.03), Vector3(0.13, 0.05, 0.16), Color("e0902a"), GOLD_LOW, 11, 6)
	s.gloss(0.0)
	s.bone("head")
	for side: float in [-1.0, 1.0]:
		s.bone("ear_" + ("l" if side > 0.0 else "r"), "head", hc + Vector3(side * 0.38, 0.06, -0.12))
		for k in 3:
			s.tuft(hc + Vector3(side * 0.38, 0.1 - k * 0.12, -0.12), Vector3(side, 0.5 - 0.35 * k, -0.6).normalized(), Vector3(0, 0.25, 0), 0.36 - 0.05 * k, Vector2(0.075, 0.04), teal if k == 1 else red, gold, Vector3.UP, 4, 6)
		s.bone("head")
	_chada(s, hc + Vector3(0, 0.31, -0.03), 0.28, 0.56, Color("0f8078"), Color("f04a50"), 3, 0.3)


## A feathered wing as T.wing_feather, its rows bolder and spread higher.
func _wing(s: T, side: float, root: Vector3, span: float, tall: float, base_col: Color, mid_col: Color, tip_col: Color, parent: String, count := 7) -> void:
	var tag := "l" if side > 0.0 else "r"
	var wrist := root + Vector3(side * span * 0.4, tall * 0.5, -span * 0.08)
	var end := root + Vector3(side * span * 0.66, tall * 0.66, -span * 0.16)
	s.bone("wing_" + tag, parent, root)
	s.bone("wing2_" + tag, "wing_" + tag, wrist)
	for row in 3:
		var tone: Color = [tip_col, mid_col, base_col][row]
		for i in count:
			var t := float(i) / float(count - 1)
			var at := root.lerp(wrist, t / 0.55) if t < 0.55 else wrist.lerp(end, (t - 0.55) / 0.45)
			s.bone("wing_" + tag if t < 0.5 else "wing2_" + tag)
			var a := lerpf(-1.35, 0.75, pow(t, 1.15))
			var dir := Vector3(cos(a) * side, sin(a), -0.12).normalized()
			var length: float = (tall * 0.4 + span * 0.3 * t) * [1.0, 0.7, 0.42][row]
			s.tuft(at + Vector3(0, 0, 0.022 * float(row) * span), dir, Vector3(0, 0.14 * t - 0.1, 0), length, Vector2(span * 0.088, span * 0.02), tone.darkened(0.08), tone.lightened(0.16), Vector3.BACK, 3, 4)
	s.bone("wing_" + tag)
	s.tube([root, root.lerp(wrist, 0.55) + Vector3(0, tall * 0.05, 0), wrist], [Vector2.ONE * span * 0.07, Vector2.ONE * span * 0.062, Vector2.ONE * span * 0.055], [tip_col.darkened(0.14)], 7, Vector3.BACK)
	s.bone("wing2_" + tag)
	s.tube([wrist, end, end + (end - wrist) * 0.12], [Vector2.ONE * span * 0.055, Vector2.ONE * span * 0.035, Vector2.ONE * 0.002], [tip_col.darkened(0.14)], 7, Vector3.BACK)
	s.gloss(0.5)
	s.ball(wrist + Vector3(0, 0, span * 0.05), Vector3.ONE * span * 0.045, GOLD_HI, GOLD_LOW, 7, 5)
	s.gloss(0.0)
	s.bone("wing_" + tag)


func golden_hamsa(s: T) -> void:
	s.rig = "float"
	s.rim = Color("fff0c0")
	var skin := Color("e0ac88")
	var skin_low := Color("bc8068")
	var plume := Color("e2a02e")
	var plume_low := Color("a4601c")
	var pink := Color("d23c78")
	var teal := Color("158f94")
	# Below the waist a golden bird: a feathered body, slim legs and a flame of a tail.
	var c := Vector3(0, 0.62, -0.08)
	var r := Vector3(0.29, 0.3, 0.34)
	s.ball(c, r, plume, plume_low, 16, 10)
	for row in 3:
		for i in 5:
			var yaw := (float(i) - 2.0 + 0.5 * float(row % 2)) * 32.0
			var at := T.on_ball(c, r, yaw, 10.0 - row * 26.0)
			s.dome(at[0], at[1], Vector3.UP, 0.098, 0.108, 0.03, [Color("f0b844"), Color("e07c3c"), pink][row], plume_low, 6, 2)
	s.bone("tail", "body", Vector3(0, 0.66, -0.36))
	for i in 7:
		var x := (float(i) - 3.0) * 0.3
		s.tuft(Vector3(x * 0.16, 0.66, -0.34), Vector3(x, 1.0 - absf(x) * 0.35, -0.75).normalized(), Vector3(x * 0.1, 0.12, 0.28), 0.98 - absf(x) * 0.36, Vector2(0.115, 0.04), pink if i % 2 == 0 else plume, Color("ffd66a") if i % 2 == 0 else Color("ff9a8a"), Vector3.BACK.cross(Vector3(x, 1, 0)).normalized().cross(Vector3(x, 1, 0).normalized()), 5, 5)
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.13, 0.4, -0.04)
		s.bone("leg_" + ("l" if side > 0.0 else "r"), "body", hip)
		s.tube([hip + Vector3(0, 0.05, 0), hip + Vector3(side * 0.02, -0.12, 0.0)], [Vector2.ONE * 0.12, Vector2.ONE * 0.07], [plume, plume_low], 10)
		s.tube([hip + Vector3(side * 0.02, -0.12, 0), hip + Vector3(side * 0.02, -0.32, -0.05)], [Vector2.ONE * 0.036, Vector2.ONE * 0.032], [Color("d8702c")], 8)
		for i in 3:
			var out := Vector3((float(i) - 1.0) * 0.55, -0.45, 1).normalized()
			s.tube([hip + Vector3(side * 0.02, -0.33, -0.05), hip + Vector3(side * 0.02, -0.33, -0.05) + out * 0.12], [Vector2.ONE * 0.028, Vector2.ONE * 0.014], [Color("d8702c"), Color("a84a1c")], 6)
	s.bone("chest", "body", Vector3(0, 0.84, 0))
	s.loft([{"c": Vector3(0, 0.78, -0.02), "u": Vector3(0.2, 0, 0), "w": Vector3(0, 0, 0.18), "col": skin_low}, {"c": Vector3(0, 0.92, 0), "u": Vector3(0.165, 0, 0), "w": Vector3(0, 0, 0.14), "col": skin}, {"c": Vector3(0, 1.0, 0), "u": Vector3(0.19, 0, 0), "w": Vector3(0, 0, 0.155), "col": pink},
		{"c": Vector3(0, 1.1, 0.01), "u": Vector3(0.2, 0, 0), "w": Vector3(0, 0, 0.165), "col": pink}, {"c": Vector3(0, 1.17, 0), "u": Vector3(0.18, 0, 0), "w": Vector3(0, 0, 0.14), "col": skin}, {"c": Vector3(0, 1.24, 0), "u": Vector3(0.09, 0, 0), "w": Vector3(0, 0, 0.08), "col": skin}, {"c": Vector3(0, 1.34, 0.01), "u": Vector3(0.085, 0, 0), "w": Vector3(0, 0, 0.08), "col": skin}], 13)
	s.gloss(0.5)
	s.ring(Vector3(0, 0.99, 0), Vector3.UP, 0.185, 0.022, GOLD_HI, GOLD_LOW, 14, 4, 0.82)
	s.gloss(0.0)
	_belt(s, Vector3(0, 0.82, -0.02), 0.215, 0.2, 0.034, 0.34, pink, teal, Color("38d0c0"))
	_collar(s, Vector3(0, 1.21, 0), 0.085, 0.215, 0.09, teal, pink)
	# The dance: one hand high, one held out.
	_arm(s, 1.0, Vector3(0.19, 1.15, 0.0), Vector3(0.38, 1.02, 0.08), Vector3(0.44, 1.2, 0.2), 0.06, skin, skin_low)
	_arm(s, -1.0, Vector3(-0.19, 1.15, 0.0), Vector3(-0.34, 0.98, 0.08), Vector3(-0.3, 1.02, 0.26), 0.06, skin, skin_low)
	for side: float in [-1.0, 1.0]:
		s.bone("hand_" + ("l" if side > 0.0 else "r"))
		var at := Vector3(0.45, 1.26, 0.23) if side > 0.0 else Vector3(-0.29, 1.03, 0.33)
		for i in 3:
			s.spike(at, Vector3(side * (0.3 + 0.3 * float(i)), 0.9 - 0.3 * i, 0.4), Vector3(0, 0.2, -0.25), 0.14, 0.026, skin, GOLD_HI, 2, 4)
		s.bone("sway_silk" + ("l" if side > 0.0 else "r"), "arm_" + ("l" if side > 0.0 else "r"), Vector3(side * 0.36, 1.0, 0.06))
		_silk(s, [[side * 0.36, 1.02, 0.06, 0.05], [side * 0.46, 0.86, 0.02, 0.07], [side * 0.5, 0.66, -0.04, 0.085], [side * 0.62, 0.48, -0.06, 0.09], [side * 0.72, 0.36, 0.0, 0.01]], Vector3(0.4, 0, 1).normalized(), teal, Color("60d8c8"), 12)
		_wing(s, side, Vector3(side * 0.13, 1.08, -0.16), 1.2, 1.05, plume, Color("f08a4a"), pink, "chest", 6)
	s.bone("head", "chest", Vector3(0, 1.28, 0.01))
	var hc := Vector3(0, 1.58, 0.04)
	var hr := Vector3(0.385, 0.35, 0.35)
	s.ball(hc, hr, skin.lightened(0.06), skin_low.lightened(0.14), 18, 10)
	s.ball(hc + Vector3(0, 0.05, -0.07), hr * 1.04, Color("3a2438"), Color("201428"), 14, 8)
	for side: float in [-1.0, 1.0]:
		s.tuft(hc + Vector3(side * 0.33, 0.02, 0.04), Vector3(side * 0.15, -1, 0.05).normalized(), Vector3(-side * 0.2, 0, 0.05), 0.4, Vector2(0.06, 0.05), Color("3a2438"), Color("241630"), Vector3.BACK, 4, 7)
	s.bone("sway_hair", "head", hc + Vector3(0, -0.1, -0.32))
	s.tuft(hc + Vector3(0, 0.0, -0.3), Vector3(0, -1, -0.25).normalized(), Vector3(0, 0, 0.1), 0.4, Vector2(0.17, 0.1), Color("3a2438"), Color("201428"), Vector3.BACK, 5, 8)
	s.bone("head")
	_face(s, hc, hr, 0.125, Color("8a2454"), Color("f070a0"), Color("3a2438"), Color("f07a80"), "cute", Color("c08868"), 0.12)
	_chada(s, hc + Vector3(0, 0.25, -0.03), 0.25, 0.66, pink, Color("30c8b8"), 4, 0.34)


## A temple giant (ยักษ์): p = skin, low, cloth, cloth_low, armour, gem, crown (height), big.
func _yaksha(s: T, p: Dictionary) -> void:
	s.rig = "biped"
	s.strike = "smash"
	var skin: Color = p.skin
	var low: Color = p.low
	var cloth: Color = p.cloth
	var mail: Color = p.mail
	var gem: Color = p.gem
	var w: float = p.get("wide", 1.0)
	for side: float in [-1.0, 1.0]:
		_leg(s, side, Vector3(side * 0.23 * w, 0.46, 0), 0.0, 0.185 * w, cloth, p.cloth_low, skin, low)
	s.bone("chest", "body", Vector3(0, 0.5, 0))
	var c := Vector3(0, 0.82, 0)
	var r := Vector3(0.42 * w, 0.4, 0.36)
	s.ball(c, r, mail, mail.darkened(0.35), 18, 10)
	# Breastplate: gold scales in rows, then the round belly guard.
	s.gloss(0.5)
	for row in 3:
		var n := 5 - row % 2
		for i in n:
			var at := T.on_ball(c, r, (float(i) - float(n - 1) * 0.5) * 27.0, 24.0 - row * 21.0)
			s.dome(at[0], at[1], Vector3.UP, 0.1, 0.11, 0.035, GOLD_HI, GOLD_LOW if row % 2 == 0 else GOLD, 6, 2)
	s.gloss(0.0)
	_belt(s, Vector3(0, 0.54, 0), 0.4 * w, 0.35, 0.055, 0.46, p.panel, p.panel2, gem)
	_collar(s, Vector3(0, 1.16, 0.0), 0.19, 0.41 * w, 0.17, p.panel, gem)
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.4 * w, 1.02, 0.02)
		_arm(s, side, sh, sh + Vector3(side * 0.17, -0.2, 0.06), sh + Vector3(side * 0.12, -0.34, 0.24), 0.125, skin, low, "chest", mail)
		s.bone("arm_" + ("l" if side > 0.0 else "r"))
		s.gloss(0.5)
		s.ball(sh + Vector3(side * 0.04, 0.05, 0), Vector3(0.19, 0.14, 0.19), GOLD_HI, GOLD_LOW, 11, 6)
		s.gloss(0.0)
		_epaulet(s, side, sh + Vector3(side * 0.06, 0.12, -0.04), 0.36 if w <= 1.0 else 0.44)


## The mask of a temple giant: round eyes under flaming brows, tusks and a wide grin.
func _yak_face(s: T, c: Vector3, r: Vector3, skin: Color, low: Color, iris: Color, iris_low: Color, line: Color, lips: Color, eye := 0.14) -> void:
	s.ball(c, r, skin.lightened(0.06), low.lightened(0.08), 18, 10)
	var jaw := c + Vector3(0, -0.17, 0.08)
	var jr := Vector3(r.x * 0.88, r.y * 0.62, r.z * 0.92)
	s.ball(jaw, jr, skin.lightened(0.03), low.lightened(0.05), 16, 8)
	s.ball(c + Vector3(0, -0.06, r.z + 0.01), Vector3(0.1, 0.07, 0.065), skin.lightened(0.16), skin, 10, 6)
	# The grin: a painted lip, teeth, and tusks curling up at the corners.
	var grin := PackedVector2Array()
	var mouth := PackedVector2Array()
	for i in 9:
		var t := float(i) / 8.0 * 2.0 - 1.0
		grin.append(Vector2(t * 0.62, 0.1 + 0.12 * t * t))
		mouth.append(Vector2(t * 0.54, 0.055 + 0.12 * t * t))
	for i in range(8, -1, -1):
		var t := float(i) / 8.0 * 2.0 - 1.0
		grin.append(Vector2(t * 0.62, -0.26 + 0.42 * t * t))
		mouth.append(Vector2(t * 0.54, -0.18 + 0.33 * t * t))
	s.paint(T.UNLIT)
	s.patch(jaw, jr, 0, -2, grin, lips, lips.darkened(0.2), 0.01, 2)
	s.patch(jaw, jr, 0, -2, mouth, Color("4a1020"), Color("701828"), 0.018, 2)
	for i in 5:
		var x := (float(i) - 2.0) * 0.17
		s.patch(jaw, jr, 0, -2, PackedVector2Array([Vector2(x - 0.075, 0.06 + 0.12 * x * x), Vector2(x + 0.075, 0.06 + 0.12 * x * x), Vector2(x + 0.06, -0.055), Vector2(x - 0.06, -0.055)]), Color.WHITE, Color("e0d8c8"), 0.024, 1)
	s.paint(T.LIT, 0.3)
	for side: float in [-1.0, 1.0]:
		var at := T.on_ball(jaw, jr, side * 36, -4)
		s.spike((at[0] as Vector3) - (at[1] as Vector3) * 0.02, Vector3(side * 0.7, 0.45, 0.45), Vector3(-side * 0.1, 0.5, -0.1), 0.125, 0.045, Color("e8dcc0"), Color.WHITE, 4, 8)
	s.gloss(0.0)
	s.eyes("head", c, r, 28, 8, eye, iris, iris_low, "angry", low.lightened(0.02), 0.95)
	for side: float in [-1.0, 1.0]:
		var brow := PackedVector2Array([Vector2(-0.2 * side, 0.0), Vector2(-0.08 * side, 0.02), Vector2(0.06 * side, 0.08), Vector2(0.18 * side, 0.2), Vector2(0.28 * side, 0.22), Vector2(0.3 * side, 0.15)])
		s.line_on(c, r, side * 28, 27, brow, 0.028, line)
		# The painted curls of the mask.
		s.line_on(c, r, side * 58, -14, PackedVector2Array([Vector2(-0.16 * side, -0.1), Vector2(0.0, -0.08), Vector2(0.1 * side, 0.02), Vector2(0.06 * side, 0.12), Vector2(-0.03 * side, 0.1), Vector2(-0.02 * side, 0.03)]), 0.016, line)


## A temple guard's club (ตะบอง) in the right hand, from `at` along `up`.
func _mace(s: T, at: Vector3, up: Vector3, long: float, r: float, cloth: Color, gem: Color) -> void:
	up = up.normalized()
	s.gloss(0.5)
	var path := []
	var radii := []
	var tones := []
	for p: Array in [[-0.3, 0.2, GOLD_HI], [-0.27, 0.42, GOLD], [-0.22, 0.3, GOLD_LOW], [-0.18, 0.24, cloth], [0.12, 0.26, cloth], [0.14, 0.5, GOLD_LOW], [0.18, 0.62, GOLD_HI], [0.23, 0.52, GOLD_LOW], [0.27, 0.58, cloth.lightened(0.06)], [0.5, 0.82, cloth], [0.54, 0.98, GOLD_LOW], [0.59, 1.06, GOLD_HI], [0.64, 0.92, GOLD_LOW], [0.68, 0.94, cloth.lightened(0.06)], [0.86, 1.0, cloth], [0.89, 1.1, GOLD_LOW], [0.94, 1.08, GOLD_HI], [0.99, 0.7, GOLD], [1.03, 0.4, GOLD_LOW], [1.07, 0.36, GOLD_HI], [1.14, 0.04, GOLD_HI]]:
		path.append(at + up * long * float(p[0]))
		radii.append(Vector2.ONE * r * float(p[1]))
		tones.append(p[2])
	s.tube(path, radii, tones, 11)
	var x := up.cross(Vector3.RIGHT if absf(up.x) < 0.7 else Vector3.BACK).normalized()
	var y := up.cross(x)
	for i in 5:
		var a := TAU * float(i) / 5.0
		var out := x * cos(a) + y * sin(a)
		s.ball(at + up * long * 0.77 + out * r * 0.95, Vector3.ONE * r * 0.24, gem.lightened(0.4), gem, 6, 4)
	s.gloss(0.0)


func jade_yaksha(s: T) -> void:
	s.rim = Color("d0ffe0")
	var skin := Color("23906a")
	var low := Color("125a50")
	_yaksha(s, {"skin": skin, "low": low, "cloth": Color("c03038"), "cloth_low": Color("7e1c30"), "mail": Color("1c5c78"), "panel": Color("c03038"), "panel2": Color("1c5c78"), "gem": Color("e83850"), "wide": 1.0})
	s.bone("hand_r")
	_mace(s, Vector3(-0.52, 0.62, 0.36), Vector3(-0.3, 1.0, 0.16), 0.8, 0.135, Color("c03038"), Color("38d8b0"))
	s.bone("head", "chest", Vector3(0, 1.14, 0.02))
	var c := Vector3(0, 1.52, 0.06)
	_yak_face(s, c, Vector3(0.46, 0.4, 0.41), skin, low, Color("a02c10"), Color("ffc038"), Color("f0c050"), Color("d83848"))
	for side: float in [-1.0, 1.0]:
		s.bone("ear_" + ("l" if side > 0.0 else "r"), "head", c + Vector3(side * 0.42, 0, 0))
		s.tuft(c + Vector3(side * 0.42, 0.0, -0.02), Vector3(side, 0.35, -0.2).normalized(), Vector3(0, 0.1, 0), 0.24, Vector2(0.09, 0.05), skin.lightened(0.1), low, Vector3.BACK, 4, 7)
		s.gloss(0.5)
		s.ball(c + Vector3(side * 0.48, -0.13, 0.02), Vector3.ONE * 0.05, GOLD_HI, GOLD_LOW, 7, 5)
		s.gloss(0.0)
	s.bone("head")
	_chada(s, c + Vector3(0, 0.29, -0.03), 0.32, 0.62, Color("c03038"), Color("e83850"), 3, 0.34)


func cloud_hermit(s: T) -> void:
	s.rig = "float"
	s.rim = Color("fff0d8")
	var skin := Color("cc9268")
	var skin_low := Color("a2684c")
	var hide := Color("e08a24")
	var hide_low := Color("b4601c")
	var stripe := Color("5a2c20")
	var beard := Color("b4b8c8")
	var beard_tip := Color("d8dae4")
	# His cloud: a deep cushion with scrolls at both ends.
	var top := Color("a4b8e6")
	var low := Color("7084c6")
	s.ball(Vector3(0, 0.24, 0), Vector3(0.6, 0.18, 0.46), top, low, 14, 7)
	_cloud(s, Vector3(0, 0.2, 0), 0.5, 8, 0.215, 0.8, top, low)
	for side: float in [-1.0, 1.0]:
		_curl(s, Vector3(side * 0.72, 0.36, 0.08), Vector3(side, 0, 0.2).normalized(), Vector3.UP, 0.18, 0.08, Color("b4c6ee"), Color("ccdaf6"), 1.3, -PI * 0.5)
	# Crossed legs under a tiger's hide.
	for side: float in [-1.0, 1.0]:
		s.tube([Vector3(side * 0.16, 0.5, 0.0), Vector3(side * 0.46, 0.46, 0.18), Vector3(side * 0.12, 0.42, 0.4)], [Vector2.ONE * 0.17, Vector2.ONE * 0.155, Vector2.ONE * 0.12], [hide, hide, hide_low], 12, Vector3.UP)
		for i in 3:
			var t := 0.25 + 0.3 * float(i)
			var p := Vector3(side * 0.16, 0.5, 0.0).lerp(Vector3(side * 0.46, 0.46, 0.18), t)
			s.tube([p + Vector3(0.0, 0.05, 0.155), p + Vector3(side * 0.03, 0.155, 0.05), p + Vector3(side * 0.02, 0.15, -0.07)], [Vector2.ONE * 0.012, Vector2.ONE * 0.032, Vector2.ONE * 0.008], [stripe], 6, Vector3.RIGHT)
		s.ball(Vector3(side * -0.12, 0.42, 0.46 + 0.02 * side), Vector3(0.14, 0.075, 0.09), skin, skin_low, 9, 6)
	s.bone("chest", "body", Vector3(0, 0.52, -0.02))
	s.ball(Vector3(0, 0.76, 0), Vector3(0.28, 0.32, 0.24), skin, skin_low, 14, 9)
	# The hide over one shoulder.
	_silk(s, [[-0.26, 0.54, 0.12, 0.13], [-0.08, 0.7, 0.24, 0.13], [0.13, 0.9, 0.2, 0.12], [0.24, 1.02, 0.0, 0.11], [0.14, 0.9, -0.22, 0.13], [-0.06, 0.62, -0.26, 0.15]], Vector3(0.7, 0.7, 0), hide, hide_low)
	_arm(s, 1.0, Vector3(0.27, 0.92, 0.02), Vector3(0.44, 0.74, 0.08), Vector3(0.3, 0.64, 0.3), 0.085, skin, skin_low)
	_arm(s, -1.0, Vector3(-0.27, 0.92, 0.02), Vector3(-0.44, 0.74, 0.08), Vector3(-0.47, 0.74, 0.28), 0.085, skin, skin_low)
	# His crooked staff with a glowing gourd of heaven.
	var wood := Color("8a5230")
	s.limb([Vector3(-0.48, 0.24, 0.36), Vector3(-0.49, 0.8, 0.37), Vector3(-0.5, 1.4, 0.34), Vector3(-0.54, 1.72, 0.32), Vector3(-0.68, 1.84, 0.32), Vector3(-0.8, 1.74, 0.34), Vector3(-0.76, 1.62, 0.34)], [Vector2.ONE * 0.036, Vector2.ONE * 0.04, Vector2.ONE * 0.042, Vector2.ONE * 0.045, Vector2.ONE * 0.042, Vector2.ONE * 0.036, Vector2.ONE * 0.028], [wood.darkened(0.25), wood, wood, wood.lightened(0.1)], 6, Vector3.BACK)
	s.tuft(Vector3(-0.5, 1.4, 0.36), Vector3(0.7, 0.7, 0.2).normalized(), Vector3(0, 0.2, 0), 0.16, Vector2(0.05, 0.02), Color("4a9a4c"), Color("90d060"), Vector3.BACK, 4, 6)
	s.bone("sway_gourd", "hand_r", Vector3(-0.76, 1.6, 0.34))
	s.paint(T.GLOW)
	s.ball(Vector3(-0.76, 1.45, 0.34), Vector3.ONE * 0.075, Color("fff6c0"), Color("ffb83c"), 8, 6)
	s.ball(Vector3(-0.76, 1.32, 0.34), Vector3.ONE * 0.105, Color("fff0a0"), Color("ff9a2c"), 10, 6)
	s.paint(T.LIT)
	s.tube([Vector3(-0.76, 1.6, 0.34), Vector3(-0.76, 1.5, 0.34)], [Vector2.ONE * 0.02], [wood], 6)
	s.bone("head", "chest", Vector3(0, 1.02, 0.02))
	var c := Vector3(0, 1.34, 0.05)
	var r := Vector3(0.4, 0.36, 0.36)
	s.ball(c, r, skin.lightened(0.05), skin_low.lightened(0.1), 18, 10)
	for side: float in [-1.0, 1.0]:
		s.ball(c + Vector3(side * 0.4, -0.04, -0.02), Vector3(0.06, 0.13, 0.07), skin, skin_low, 8, 6)
		s.ball(c + Vector3(side * 0.41, -0.17, 0.0), Vector3(0.045, 0.07, 0.045), skin, skin_low, 6, 5)
		# White hair at the temples.
		for k in 3:
			s.tuft(c + Vector3(side * 0.34, 0.12 - 0.1 * k, -0.12 - 0.04 * k), Vector3(side * 0.8, -0.35 - 0.2 * k, -0.4).normalized(), Vector3(0, -0.3, 0), 0.26, Vector2(0.075, 0.05), beard, beard_tip, Vector3.BACK, 4, 6)
	s.eyes("head", c, r, 25, 1, 0.115, Color("5a3420"), Color("d89a50"), "sleepy", skin_low.lightened(0.12))
	s.cheeks(c, r, 44, -16, 0.13, Color("e8806a"))
	s.ball(c + Vector3(0, -0.06, 0.36), Vector3(0.075, 0.065, 0.06), skin.lightened(0.14), Color("d8806a"), 9, 6)
	for side: float in [-1.0, 1.0]:
		s.tuft(c + Vector3(side * 0.06, 0.13, 0.36), Vector3(side, 0.25, -0.05).normalized(), Vector3(side * 0.05, -0.5, -0.15), 0.27, Vector2(0.05, 0.045), beard, beard_tip, Vector3.BACK, 5, 7)
		s.tuft(c + Vector3(side * 0.02, -0.13, 0.36), Vector3(side, -0.12, 0.05).normalized(), Vector3(-side * 0.12, -0.45, -0.1), 0.32, Vector2(0.06, 0.055), beard_tip, beard, Vector3.BACK, 5, 7)
	s.bone("sway_beard", "head", c + Vector3(0, -0.2, 0.28))
	for i in 7:
		var x := (float(i) - 3.0) * 0.085
		s.tuft(c + Vector3(x, -0.2 + absf(x) * 0.3, 0.3 - absf(x) * 0.5), Vector3(x * 1.2, -1, 0.22).normalized(), Vector3(-x * 1.3, 0, -0.05), 0.62 - absf(x) * 1.1, Vector2(0.085, 0.075), beard, beard_tip, Vector3.BACK, 5, 7)
	s.bone("head")
	# The hermit's tall hat, a tiger skin rolled to a point.
	var rings := []
	for p: Array in [[-0.03, 1.05, 0.0], [0.0, 1.14, 0.0], [0.07, 1.12, 0.0], [0.1, 1.0, 0.0], [0.24, 0.9, -0.01], [0.42, 0.72, -0.03], [0.58, 0.54, -0.07], [0.72, 0.36, -0.13], [0.82, 0.2, -0.19], [0.88, 0.05, -0.23]]:
		var h: float = p[0]
		rings.append({"c": c + Vector3(0, 0.2 + h, -0.05 + float(p[2])), "u": Vector3(0.31 * float(p[1]), 0, 0), "w": Vector3(0, 0, 0.29 * float(p[1])), "col": (GOLD_HI if h < 0.05 else GOLD) if h < 0.09 else hide.lightened(0.04).lerp(hide_low, h * 0.4)})
	var hat := s.tris()
	s.loft(rings, 18)
	s.cling(hat)
	var hc := c + Vector3(0, 0.55, -0.08)
	var hr := Vector3(0.26, 0.4, 0.26)
	for row in 4:
		for i in 3:
			var yaw := (float(i) + 0.5 * float((row + 1) % 2)) * 120.0
			s.line_on(hc, hr, yaw, -22 + row * 19, T.arc(0.82 - 0.06 * row, -0.2, 6), 0.045 - 0.006 * row, stripe)
	s.cling()
	s.gloss(0.7)
	s.ball(c + Vector3(0, 0.25, 0.29), Vector3(0.05, 0.06, 0.03), Color("70f0d8"), Color("14907c"), 8, 5)
	s.gloss(0.0)
	# Prayer beads.
	s.bone("chest")
	for i in 7:
		var a := lerpf(-1.0, 1.0, float(i) / 6.0)
		s.ball(Vector3(sin(a) * 0.24, 0.98 - 0.2 * cos(a) - 0.0, 0.08 + 0.2 * cos(a)), Vector3.ONE * 0.05, Color("b8462c"), Color("6a2020"), 6, 4)


func heaven_gatekeeper(s: T) -> void:
	s.rim = Color("ffe0b0")
	s.rim_amount = 0.4
	var skin := Color("b83034")
	var low := Color("741c30")
	var indigo := Color("2c3f94")
	_yaksha(s, {"skin": skin, "low": low, "cloth": indigo, "cloth_low": Color("1c2560"), "mail": Color("23307c"), "panel": Color("178a7c"), "panel2": Color("8a2c74"), "gem": Color("30d8c0"), "wide": 1.16})
	# A cloak of night falling from the shoulders.
	s.bone("sway_cape", "chest", Vector3(0, 1.12, -0.26))
	var rings := []
	for p: Array in [[1.14, 0.4, 0.26, 0.0], [0.95, 0.52, 0.34, 0.02], [0.6, 0.6, 0.42, 0.1], [0.28, 0.66, 0.46, 0.2], [0.14, 0.7, 0.48, 0.26]]:
		rings.append({"c": Vector3(0, p[0], -float(p[3])), "u": Vector3(p[1], 0, 0), "w": Vector3(0, 0, -float(p[2])), "col": Color("6a2c8a").lerp(Color("3a1c60"), 1.1 - float(p[0]))})
	s.loft(rings, 14, PI * 0.06, PI * 0.94)
	s.tube([Vector3(-0.69, 0.14, -0.34), Vector3(-0.48, 0.14, -0.62), Vector3(0, 0.14, -0.74), Vector3(0.48, 0.14, -0.62), Vector3(0.69, 0.14, -0.34)], [Vector2.ONE * 0.035], [GOLD], 6, Vector3.UP)
	s.bone("hand_r")
	_mace(s, Vector3(-0.58, 0.62, 0.38), Vector3(-0.34, 1.0, 0.16), 1.0, 0.175, Color("178a7c"), Color("ff5a6a"))
	s.bone("head", "chest", Vector3(0, 1.16, 0.02))
	var c := Vector3(0, 1.56, 0.06)
	_yak_face(s, c, Vector3(0.48, 0.42, 0.43), skin, low, Color("6a4a00"), Color("ffe04a"), Color("ffcf58"), Color("e8a030"), 0.142)
	for side: float in [-1.0, 1.0]:
		# A beard of flame at the jaw, gold ears.
		s.gloss(0.5)
		_kranok(s, c + Vector3(side * 0.46, -0.16, -0.02), Vector3(side * 0.8, 0.9, -0.1), Vector3(-side * 0.2, 0, 1), 0.36, -side, GOLD_HI, GOLD, 0.05)
		s.gloss(0.0)
	# The sun of flames behind his head.
	s.gloss(0.45)
	var hub := c + Vector3(0, 0.16, -0.47)
	s.ring(hub, Vector3.BACK, 0.66, 0.05, GOLD_HI, GOLD, 22, 5)
	s.paint(T.GLOW)
	s.ring(hub, Vector3.BACK, 0.5, 0.02, Color("ffe88a"), Color("ffb83c"), 21, 4)
	s.paint(T.LIT, 0.45)
	s.plate(T.circle(0.66, -1.0, 28), Transform3D(Basis(), hub), 0.03, Color("2a3c98"), Color("6a2c8a"), GOLD)
	for i in 13:
		var a := lerpf(-0.75, PI + 0.75, float(i) / 12.0)
		var out := Vector3(cos(a), sin(a), 0)
		_kranok(s, hub + out * 0.68, out, Vector3.BACK, 0.34 if i % 2 == 0 else 0.24, 1.0 if cos(a) < 0.0 else -1.0, Color("ff8a4a") if i % 2 == 0 else GOLD_HI, Color("c83a34") if i % 2 == 0 else GOLD, 0.045)
	s.gloss(0.0)
	_chada(s, c + Vector3(0, 0.31, -0.02), 0.34, 0.86, Color("178a7c"), Color("ff4a5a"), 4, 0.0)


func celestial_naga(s: T) -> void:
	s.rig = "float"
	s.strike = "cast"
	s.rim = Color("fff0b0")
	s.rim_amount = 0.45
	var gold := Color("d8941e")
	var deep := Color("8e4a1a")
	var teal := Color("148c84")
	var belly := Color("eccb86")
	var tone := {"back": gold, "mid": gold, "low": deep, "belly": belly, "belly_low": Color("b87c3c"), "scale": 0.16, "half": 0.95}
	_cloud(s, Vector3(0, 0.14, 0), 0.62, 9, 0.24, 0.6, Color("a4b8e6"), Color("7084c6"))
	# Two coils of gold, then the breast and the hood of seven.
	var tail := _serpent(s, _smooth([[0.04, 0.92, 0.1, 0.27, 0, -0.8, 1], [-0.36, 0.72, 0.2, 0.27, 0, -1, 0], [-0.52, 0.66, -0.2, 0.27, 0, -1, 0], [-0.12, 0.62, -0.5, 0.26, 0, -1, 0], [0.42, 0.56, -0.36, 0.25, 0, -1, 0], [0.62, 0.46, 0.12, 0.24, 0, -1, 0], [0.24, 0.38, 0.52, 0.23, 0, -1, 0], [-0.36, 0.36, 0.5, 0.21, 0, -1, 0], [-0.78, 0.36, 0.06, 0.18, 0, -1, 0], [-0.86, 0.5, -0.42, 0.14, 0, -1, -0.4], [-0.82, 0.86, -0.6, 0.09, 0, -0.3, -1], [-0.78, 1.14, -0.54, 0.04, 0, 0, -1]], 36),
		["body", "body", "body", "tail", "tail2"], "body", tone, 13, Vector2(0, 0.06))
	_ridge(s, tail, 5, 35, 2, 0.28, teal, Color("7ce8d0"), 0.6)
	s.bone("tail2")
	s.gloss(0.5)
	for i in 3:
		_kranok(s, Vector3(-0.79, 1.06, -0.55), Vector3((float(i) - 1.0) * 0.55, 1, 0), Vector3(0, 0, 1), 0.46 if i == 1 else 0.34, 1.0 if i > 0 else -1.0, GOLD_HI, Color("d8602c"), 0.06)
	s.gloss(0.0)
	_serpent(s, _smooth([[0.0, 0.5, 0.14, 0.24, 0, 0, 1], [0, 0.94, 0.2, 0.31, 0, 0, 1], [0, 1.34, 0.12, 0.32, 0, 0, 1], [0, 1.66, 0.02, 0.3, 0, 0.1, 1], [0, 1.96, 0.04, 0.27, 0, -0.1, 1], [0, 2.2, 0.14, 0.24, 0, -0.4, 1]], 16), ["body", "chest", "neck"], "body", tone, 14, Vector2(0.06, 0.96))
	s.bone("chest")
	_collar(s, Vector3(0, 1.66, 0.08), 0.27, 0.42, 0.17, teal, Color("f04a5a"), 0.95)
	# The hood.
	s.bone("neck")
	var fan := PackedVector2Array()
	for i in 17:
		var a := lerpf(-0.42, PI + 0.42, float(i) / 16.0)
		fan.append(Vector2(cos(a) * 0.98, 0.3 + sin(a) * 0.72))
	fan.append(Vector2(-0.34, -0.5))
	fan.append(Vector2(0.34, -0.5))
	var hood := Transform3D(Basis(Vector3.RIGHT, Vector3(0, 1, -0.12).normalized(), Vector3(0, 0.12, 1).normalized()), Vector3(0, 2.0, -0.16))
	s.plate(fan, hood, 0.12, gold, deep, deep, 0.08)
	s.gloss(0.45)
	for i in 6:
		var a := lerpf(0.12, PI - 0.12, float(i) / 5.0)
		_kranok(s, hood * Vector3(cos(a) * 0.99, 0.3 + sin(a) * 0.72, 0), hood.basis * Vector3(cos(a), sin(a), 0), hood.basis.z, 0.3, 1.0 if cos(a) > 0.0 else -1.0, Color("ff9a4a"), Color("d04a34"), 0.05)
	s.gloss(0.0)
	for i in 6:
		var a := lerpf(-0.2, PI + 0.2, float(i) / 5.0)
		for z: float in [0.09, -0.09]:
			s.tube([hood * Vector3(cos(a) * 0.1, -0.35, z), hood * Vector3(cos(a) * 0.55, 0.12 + sin(a) * 0.36, z * 1.35), hood * Vector3(cos(a) * 0.97, 0.3 + sin(a) * 0.7, z * 0.6)], [Vector2.ONE * 0.05, Vector2.ONE * 0.038, Vector2.ONE * 0.02], [deep, GOLD, GOLD_HI], 5, Vector3.BACK)
	s.gloss(0.4)
	_kranok(s, hood * Vector3(0.0, 0.05, -0.17), hood.basis.y, -hood.basis.z, 0.62, 1.0, Color("7ce8d0"), teal, 0.06)
	s.ball(hood * Vector3(0.0, 0.28, -0.2), Vector3(0.1, 0.13, 0.05), Color("ff9a8a"), Color("d83a4a"), 9, 6)
	s.gloss(0.0)
	# Three sisters on either side, smaller as they go.
	for side: float in [-1.0, 1.0]:
		for k in 3:
			var a := deg_to_rad([38.0, 8.0, -22.0][k])
			var k_size: float = [0.46, 0.42, 0.37][k]
			var at := hood * Vector3(side * cos(a) * 0.86, 0.32 + sin(a) * 0.72, 0.18)
			s.bone("sway_h%d%s" % [k, "l" if side > 0.0 else "r"], "neck", at + Vector3(0, -0.1, -0.16))
			_naga_head(s, at, k_size, Vector3(side * 0.35, 0, 1).normalized(), gold, deep, belly, teal)
	var c := Vector3(0, 2.42, 0.3)
	_lung_head(s, "neck", c, 1.0, {"skin": gold, "deep": deep, "cream": belly, "cream_low": Color("b87c3c"), "iris": Color("8a1c28"), "iris_low": Color("ff7a4a"), "mood": "angry", "eye": 0.145, "long": 0.95, "nose": Color("f4b83c")})
	for side: float in [-1.0, 1.0]:
		s.gloss(0.45)
		_kranok(s, c + Vector3(side * 0.42, -0.04, -0.06), Vector3(side * 0.7, 1, -0.1), Vector3(-side * 0.2, 0, 1), 0.42, -side, GOLD_HI, Color("d8602c"), 0.05)
		s.gloss(0.0)
	_chada(s, c + Vector3(0, 0.32, -0.04), 0.27, 0.62, teal, Color("f04a5a"), 3, 0.0)


## One of the hood's lesser heads, size k, facing `out` at `at`.
func _naga_head(s: T, at: Vector3, k: float, out: Vector3, skin: Color, deep: Color, belly: Color, crest: Color) -> void:
	var x := Vector3.UP.cross(out).normalized()
	var turn := Basis(x, Vector3.UP, out)
	s.ball(at, Vector3(0.44, 0.38, 0.42) * k, skin.lightened(0.06), deep.lightened(0.08), 9, 5, turn)
	s.ball(at + (out * 0.36 + Vector3(0, -0.1, 0)) * k, Vector3(0.27, 0.15, 0.27) * k, skin.lightened(0.16), skin, 9, 5, turn)
	s.ball(at + (out * 0.32 + Vector3(0, -0.23, 0)) * k, Vector3(0.23, 0.08, 0.24) * k, belly, deep, 8, 4, turn)
	s.gloss(0.4)
	s.spike(at + Vector3(0, 0.3, 0) * k, Vector3(0, 1, 0) - out * 0.2, Vector3.ZERO, 0.62 * k, 0.17 * k, GOLD, GOLD_HI, 4, 7)
	s.gloss(0.0)
	for side: float in [-1.0, 1.0]:
		s.tuft(at + x * side * 0.36 * k, (x * side + Vector3(0, 0.5, 0) - out * 0.4).normalized(), Vector3(0, 0.25, 0), 0.5 * k, Vector2(0.12, 0.05) * k, crest, Color("7ce8d0"), out, 4, 6)
		var n := (out * 0.85 + x * side * 0.62 + Vector3(0, 0.2, 0)).normalized()
		s.paint(T.UNLIT)
		var p := at + turn * ((turn.inverse() * n) * Vector3(0.44, 0.38, 0.42) * k * 0.98)
		s.dome(p, n, Vector3.UP, 0.13 * k, 0.16 * k, 0.05 * k, Color("2a1420"), Color("2a1420"), 9, 1)
		s.dome(p + n * 0.02 * k, n, Vector3.UP, 0.1 * k, 0.13 * k, 0.05 * k, Color("a82c28"), Color("ff8a4a"), 10, 2)
		s.dome(p + n * 0.06 * k + Vector3(0, 0.055, 0) * k, n, Vector3.UP, 0.04 * k, 0.045 * k, 0.02 * k, Color.WHITE, Color.WHITE, 7, 1)
		s.paint(T.LIT)


func heaven_monkey_king(s: T) -> void:
	s.rig = "biped"
	s.strike = "smash"
	s.rim = Color("e8fff4")
	s.rim_amount = 0.45
	var fur := Color("bcc4d0")
	var fur_low := Color("7f8caa")
	var face := Color("e0a08c")
	var red := Color("b82a3c")
	var teal := Color("128f88")
	var wind := Color("3cc8b4")
	var wind_tip := Color("a8f4dc")
	for side: float in [-1.0, 1.0]:
		_leg(s, side, Vector3(side * 0.25, 0.56, 0), 0.0, 0.18, red, Color("701c34"), fur, fur_low)
		s.gloss(0.5)
		_kranok(s, Vector3(side * 0.32, 0.22, 0.16), Vector3(side * 0.2, 1, 0.1), Vector3(side * 0.3, 0, 1), 0.24, side, GOLD_HI, GOLD, 0.05)
		s.gloss(0.0)
	# The tail, high and curled.
	s.flex(["tail", "tail2", "tail3"], "body", [Vector3(0, 0.62, -0.26), Vector3(0.12, 0.5, -0.52), Vector3(0.34, 0.56, -0.74), Vector3(0.52, 0.84, -0.82), Vector3(0.56, 1.16, -0.8), Vector3(0.46, 1.4, -0.76), Vector3(0.3, 1.4, -0.74), Vector3(0.28, 1.26, -0.74)], [Vector2.ONE * 0.085, Vector2.ONE * 0.09, Vector2.ONE * 0.09, Vector2.ONE * 0.088, Vector2.ONE * 0.085, Vector2.ONE * 0.08, Vector2.ONE * 0.07, Vector2.ONE * 0.05], [fur_low, fur, fur, fur, fur, fur.lightened(0.1)], 10)
	s.ball(Vector3(0.29, 1.25, -0.74), Vector3.ONE * 0.08, fur.lightened(0.12), fur, 8, 6)
	s.bone("chest", "body", Vector3(0, 0.62, 0))
	var c := Vector3(0, 0.94, 0)
	var r := Vector3(0.39, 0.4, 0.32)
	s.ball(c, r, Color("167a78"), Color("0c4a58"), 18, 10)
	s.gloss(0.55)
	# Breast armour in overlapping gold leaves.
	for row in 4:
		var n := 5 - row % 2
		for i in n:
			var at := T.on_ball(c, r, (float(i) - float(n - 1) * 0.5) * 27.0, 30.0 - row * 18.0)
			s.dome(at[0], at[1], Vector3.UP, 0.092, 0.1, 0.035, GOLD_HI, GOLD_LOW, 6, 2)
			at = T.on_ball(c, r, 180.0 + (float(i) - float(n - 1) * 0.5) * 27.0, 30.0 - row * 18.0)
			s.dome(at[0], at[1], Vector3.UP, 0.092, 0.1, 0.03, GOLD_HI, GOLD_LOW, 5, 1)
	s.gloss(0.0)
	_belt(s, Vector3(0, 0.64, 0), 0.36, 0.31, 0.055, 0.52, red, teal, Color("38e0c0"))
	_collar(s, Vector3(0, 1.28, 0.0), 0.17, 0.39, 0.16, red, Color("38e0c0"))
	for side: float in [-1.0, 1.0]:
		var sh := Vector3(side * 0.38, 1.14, 0.02)
		_arm(s, side, sh, sh + Vector3(side * 0.2, -0.18, 0.05), sh + Vector3(side * 0.2, -0.28, 0.28), 0.115, fur, fur_low)
		s.bone("arm_" + ("l" if side > 0.0 else "r"))
		s.gloss(0.5)
		s.ball(sh + Vector3(side * 0.03, 0.05, 0), Vector3(0.175, 0.14, 0.18), GOLD_HI, GOLD_LOW, 11, 6)
		s.gloss(0.0)
		_epaulet(s, side, sh + Vector3(side * 0.05, 0.12, -0.05), 0.42)
		# Tufts of fur at the elbows.
		s.bone("arm_" + ("l" if side > 0.0 else "r"))
		s.tuft(sh + Vector3(side * 0.24, -0.2, 0.0), Vector3(side * 0.7, 0.1, -1).normalized(), Vector3(0, 0.25, 0), 0.24, Vector2(0.075, 0.05), fur, fur.lightened(0.15), Vector3.UP, 4, 6)
	# ตรีศูล, the trident of the wind.
	s.bone("hand_r")
	var grip := Vector3(-0.6, 0.84, 0.4)
	var up := Vector3(-0.24, 1, 0.02).normalized()
	s.gloss(0.55)
	s.tube([grip - up * 0.8, grip - up * 0.76, grip - up * 0.7, grip - up * 0.1, grip + up * 0.7, grip + up * 0.78, grip + up * 0.84, grip + up * 0.92], [Vector2.ONE * 0.012, Vector2.ONE * 0.055, Vector2.ONE * 0.038, Vector2.ONE * 0.04, Vector2.ONE * 0.04, Vector2.ONE * 0.085, Vector2.ONE * 0.085, Vector2.ONE * 0.05], [GOLD_HI, GOLD, red, red, red, GOLD_HI, GOLD, GOLD_LOW], 10)
	var head := grip + up * 0.9
	s.spike(head, up, Vector3.ZERO, 0.56, 0.075, GOLD, Color("fff0b0"), 4, 8)
	for side: float in [-1.0, 1.0]:
		var x := Vector3(1, 0.12, 0).normalized() * side
		s.limb([head, head + x * 0.13 + up * 0.03, head + x * 0.2 + up * 0.14], [Vector2.ONE * 0.045, Vector2.ONE * 0.05, Vector2.ONE * 0.05], [GOLD, GOLD_HI], 8, Vector3.BACK)
		s.spike(head + x * 0.2 + up * 0.14, up + x * 0.05, -x * 0.18, 0.34, 0.055, GOLD_HI, Color("fff0b0"), 4, 7)
	s.paint(T.GLOW, 0.0)
	s.ball(head + Vector3(0, -0.02, 0.06), Vector3.ONE * 0.05, Color("e0fff4"), Color("30d8b0"), 7, 5)
	s.paint(T.LIT)
	# Scarves the wind never lets fall: a great arc behind the head and two tails.
	s.bone("sway_scarf", "chest", Vector3(0, 1.3, -0.24))
	_silk(s, [[-0.62, 0.86, -0.2, 0.06], [-0.86, 1.14, -0.28, 0.1], [-0.82, 1.62, -0.36, 0.13], [-0.46, 2.0, -0.42, 0.14], [0, 2.14, -0.44, 0.14], [0.46, 2.0, -0.42, 0.14], [0.82, 1.62, -0.36, 0.13], [0.86, 1.14, -0.28, 0.1], [0.62, 0.86, -0.2, 0.06]], Vector3(0, 0.25, 1).normalized(), wind, wind, 26)
	for side: float in [-1.0, 1.0]:
		s.bone("sway_tail" + ("l" if side > 0.0 else "r"), "arm_" + ("l" if side > 0.0 else "r"), Vector3(side * 0.6, 0.92, -0.06))
		_silk(s, [[side * 0.54, 0.98, 0.0, 0.05], [side * 0.72, 0.8, -0.12, 0.09], [side * 0.82, 0.52, -0.2, 0.12], [side * 1.04, 0.36, -0.22, 0.12], [side * 1.24, 0.46, -0.2, 0.09], [side * 1.36, 0.62, -0.18, 0.01]], Vector3(0.2, 0.3, 1).normalized(), wind, wind_tip, 16)
	# The face: white fur, a rosy mask, a laughing mouth.
	s.bone("head", "chest", Vector3(0, 1.28, 0.02))
	var hc := Vector3(0, 1.66, 0.06)
	var hr := Vector3(0.46, 0.41, 0.41)
	s.ball(hc, hr, fur.lightened(0.08), fur_low.lightened(0.12), 18, 10)
	for side: float in [-1.0, 1.0]:
		s.patch(hc, hr, side * 25, 5, T.circle(0.37, 0.42, 16), face.lightened(0.08), face, 0.006, 2)
		s.ball(hc + Vector3(side * 0.46, -0.03, -0.03), Vector3(0.12, 0.15, 0.06), fur, fur_low, 10, 6)
		s.ball(hc + Vector3(side * 0.475, -0.03, 0.015), Vector3(0.08, 0.1, 0.04), face, face.darkened(0.15), 8, 5)
		for k in 4:
			s.tuft(hc + Vector3(side * 0.36, -0.08 - 0.075 * k, 0.1 - 0.02 * k), Vector3(side, -0.2 - 0.25 * k, -0.1).normalized(), Vector3(0, 0.3, 0), 0.26 - 0.02 * k, Vector2(0.075, 0.05), fur.lightened(0.08), Color("e4e8ee"), Vector3.BACK, 4, 6)
	var mc := hc + Vector3(0, -0.16, 0.26)
	var mr := Vector3(0.3, 0.2, 0.22)
	s.ball(mc, mr, face.lightened(0.1), face.darkened(0.08), 14, 8)
	s.mouth(mc, mr, 0, 2, 0.6, 0.62, 2)
	s.paint(T.UNLIT)
	for side: float in [-1.0, 1.0]:
		s.ball(mc + Vector3(side * 0.045, 0.14, 0.155), Vector3(0.022, 0.018, 0.016), Color("7a3440"), Color("7a3440"), 6, 4)
	s.paint(T.LIT)
	s.eyes("head", hc, hr, 25, 9, 0.135, Color("0a6458"), Color("3ce8b4"), "angry", fur_low.lightened(0.1), 0.88)
	for side: float in [-1.0, 1.0]:
		s.line_on(hc, hr, side * 25, 28, PackedVector2Array([Vector2(-0.2 * side, -0.02), Vector2(-0.06 * side, 0.02), Vector2(0.08 * side, 0.09), Vector2(0.24 * side, 0.2)]), 0.03, red)
	_chada(s, hc + Vector3(0, 0.3, -0.03), 0.32, 0.76, red, Color("38e0c0"), 4, 0.36)
	# Curls of wind round his feet.
	s.bone("spin_wind", "body", Vector3.ZERO)
	s.paint(T.GLOW)
	for i in 3:
		var a := TAU * float(i) / 3.0
		var path := []
		var radii := []
		for k in 9:
			var t := float(k) / 8.0
			var b := a + t * 1.7
			path.append(Vector3(cos(b), 0, sin(b)) * lerpf(0.78, 0.6, t) + Vector3(0, 0.07 + 0.26 * t, 0))
			var q := 0.035 * sin(PI * (0.1 + 0.88 * t))
			radii.append(Vector2(q, q))
		s.limb(path, radii, [Color("5ce8cc"), Color("c8fff0")], 6, Vector3.UP)
	s.paint(T.LIT)
