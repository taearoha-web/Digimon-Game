extends RefCounted
## The lancer's Chatur set (ClassSuit): a dragoon of the sky, in royal blue, white and platinum.
## He: a half helm with a beak over the brow and wings swept back, she a winged diadem. Both: a
## white scarf streaming behind, slim lames on the shoulders and the coat's split tails; and a
## long spear with wings at the root of its blade. (The pointed greaves are painted.)

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const S := preload("res://characters/regalia/swift_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const P := preload("res://characters/regalia/plate_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")

const PALETTE := {"metal": Color("d9e2ee"), "edge": Color("f6f9ff"), "cloth": Color("1f4fd8"), "gem": Color("3a86ff"),
	"dark": Color("12287a"), "glow": Color("cfe0ff"), "white": Color("f7f9ff"), "steel": Color("93a4bf"), "pale": Color("6f9cff"), "shade": Color("8ea6da")}
const PARTS := {"armor": ["chest", "belt", "pauldron"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"spear": 1.0}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm":
			if girl:
				_diadem(b, p)
			else:
				_half_helm(b, p)
		"chest": _scarf(b, p, girl)
		"pauldron": _lames(b, p, side, 0.82 if girl else 0.94)
		"belt": _tails(b, p, girl)


# --- On the head ------------------------------------------------------------------------

const MID := Vector3(0, 0.15, 0)


## Where the helm lies in the direction [param d] from the middle of the head.
static func _on_helm(d: Vector3, lift := 0.0) -> Vector3:
	var lo := 0.05
	var hi := 0.34
	for k in 18:
		var r := (lo + hi) * 0.5
		var q := MID + d * r
		var y := 0.15 + (q.y - 0.15) / 0.99
		if y < 0.334 and Vector2(q.x, q.z).length() < ClassSuit.skull(90.0, y).x * 1.085:
			lo = r
		else:
			hi = r
	return MID + d * (lo + lift + 0.006 * smoothstep(0.35, 0.8, absf(d.x)) + 0.01 * smoothstep(0.15, 0.8, -d.z))


static func _toward(deg: float, el: float) -> Vector3:
	var a := deg_to_rad(deg)
	var e := deg_to_rad(el)
	return Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e))


## The helm's lower edge: how high it stands (degrees over the middle) round the head.
const BRIM := [[0.0, 14.0], [14.0, 19.0], [32.0, 27.0], [48.0, 24.0], [60.0, 10.0], [70.0, -16.0], [78.0, -24.0], [86.0, -14.0], [96.0, 2.0], [115.0, 2.0], [140.0, -6.0], [165.0, -11.0], [180.0, -12.0]]


static func _brim(deg: float) -> float:
	var a := absf(wrapf(deg, -180.0, 180.0))
	for k in BRIM.size() - 1:
		if a <= BRIM[k + 1][0]:
			return lerpf(BRIM[k][1], BRIM[k + 1][1], smoothstep(0.0, 1.0, inverse_lerp(BRIM[k][0], BRIM[k + 1][0], a)) * 0.4 + inverse_lerp(BRIM[k][0], BRIM[k + 1][0], a) * 0.6)
	return BRIM[-1][1]


## ... and its upper: a point at the crown, hollowed down to the temples. Behind it the hair is free.
static func _peak(deg: float) -> float:
	return 22.0 + 42.0 * pow(1.0 - minf(absf(deg) / 88.0, 1.0), 1.5)


static func _half_helm(b: Dictionary, p: Dictionary) -> void:
	var metal: Color = p.metal
	var blue := F.metal(p.cloth)
	var n := 32
	var pts := []
	var cols := []
	var outs := []
	# The plate, both its edges rolled. (A row: how far up, degrees more, off the plate, border.)
	for r: Array in [[0.0, 0.0, 0.0, 1], [0.0, 1.4, 0.004, 1], [0.0, 3.2, 0.0, 1], [0.0, 3.2, 0.0, 0], [0.3, 1.6, 0.0, 0], [0.6, 0.0, 0.0, 0], [1.0, -3.0, 0.0, 0], [1.0, -3.0, 0.0, 1], [1.0, -1.2, 0.004, 1], [1.0, 0.0, -0.002, 1]]:
		var line := []
		var tint := []
		var out := []
		for j in n + 1:
			var deg := lerpf(-88.0, 88.0, float(j) / n)
			var d := _toward(deg, lerpf(_brim(deg), _peak(deg), r[0]) + float(r[1]))
			line.append(_on_helm(d, float(r[2])))
			out.append(d)
			tint.append(p.edge if int(r[3]) == 1 else metal.lerp(F.metal(p.steel), 0.3 * absf(sin(deg_to_rad(deg)))))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)
	# Its lining, from the upper edge in to the hair, for the heads whose hair lies lower.
	var lining := [[], [], []]
	var dusk := [[], [], []]
	var back := [[], [], []]
	for j in n + 1:
		var deg := lerpf(-88.0, 88.0, float(j) / n)
		for k in 3:
			var d := _toward(deg, _peak(deg) + [-1.0, 2.0, 7.0][k])
			lining[k].append(_on_helm(d, [-0.002, -0.022, -0.052][k]))
			dusk[k].append([p.cloth, p.dark, p.dark][k])
			back[k].append(d + Vector3(0, 0, -1.5))
	H.grid(b, lining, dusk, back)
	# A band of blue from the brow to the crown; on it a crest, which leaves the head behind and
	# ends in a point.
	var ridge := []
	var ups := []
	for k in 9:
		var el := deg_to_rad(lerpf(22.0, 69.0, k / 8.0))
		var d := Vector3(0, sin(el), cos(el))
		ridge.append(_on_helm(d, 0.0012))
		ups.append(d)
	S.lay(b, ridge, ups, 0.066, "spindle", [blue, blue.lightened(0.08), blue], p.edge, {"band": 0.004, "round": 0.07})
	var spine: Array = ridge.slice(1)
	var top: Vector3 = spine[-1]
	spine.append_array([top + Vector3(0, 0.01, -0.035), top + Vector3(0, 0.013, -0.072), top + Vector3(0, 0.008, -0.11), top + Vector3(0, -0.004, -0.15)])
	var fin := [[], [], [], []]
	var dye := [[], [], [], []]
	for k in spine.size():
		var u := float(k) / (spine.size() - 1)
		var along: Vector3 = ((spine[mini(k + 1, spine.size() - 1)] as Vector3) - spine[maxi(k - 1, 0)]).normalized()
		var up := Vector3.RIGHT.cross(along).normalized()
		if up.y < 0.0:
			up = -up
		var high := 0.004 + 0.03 * sin(PI * pow(u, 1.25)) + 0.012 * u * (1.0 - u)
		var w := 0.0055 * sqrt(1.0 - u * 0.98)
		var q: Vector3 = spine[k]
		fin[0].append(q - up * (0.002 + 0.01 * smoothstep(0.6, 0.85, u) * (1.0 - u) * 2.0))
		fin[1].append(q + up * 0.003 + Vector3(w, 0, 0))
		fin[2].append(q + up * high * (1.0 if u < 1.0 else 0.0))
		fin[3].append(q + up * 0.003 - Vector3(w, 0, 0))
		for e in 4:
			dye[e].append([metal, metal, p.edge, metal][e])
	H.grid(b, [fin[1], fin[2]], [dye[1], dye[2]], Vector3(1, 0.2, 0))
	H.grid(b, [fin[2], fin[3]], [dye[2], dye[3]], Vector3(-1, 0.2, 0))
	H.grid(b, [fin[0], fin[1]], [dye[0], dye[1]], Vector3(1, -0.4, 0))
	H.grid(b, [fin[3], fin[0]], [dye[3], dye[0]], Vector3(-1, -0.4, 0))
	# The beak over the brow, a stone at its root.
	var root := []
	var lip := []
	for j in 13:
		var x := j / 6.0 - 1.0
		var deg := x * 40.0
		var d := _toward(deg, _brim(deg) + 3.0)
		var at := _on_helm(d, 0.004)
		root.append(at)
		var far := 0.026 * pow(1.0 - absf(x), 0.9) + 0.004
		lip.append(at + Vector3(d.x * 0.25, -0.45, 1.0).normalized() * far)
	var mid := []
	for j in 13:
		mid.append((root[j] as Vector3).lerp(lip[j], 0.82) + Vector3(0, 0.002, 0))
	var one := []
	var two := []
	for j in 13:
		one.append(metal)
		two.append(p.edge)
	H.grid(b, [root, mid], [one, one], Vector3(0, 1, 0.5))
	H.grid(b, [mid, lip], [two, two], Vector3(0, 1, 0.5))
	H.grid(b, [lip, root], [one, one], Vector3(0, -1, -0.2))
	K.stone(b, _on_helm(_toward(0.0, 27.0), 0.004), Basis(Vector3.RIGHT, -0.5), Vector3(0.0115, 0.015, 0.011), p.gem, p.edge, "kite")
	for s: float in [1.0, -1.0]:
		# Two pinions of blue drawn back along the temple.
		for k in 2:
			var path := []
			var faces := []
			for i in 7:
				var u := i / 6.0
				var d := _toward(s * lerpf(20.0 + 9.0 * k, 64.0 + 8.0 * k, u), lerpf(37.0 - 6.0 * k, [31.0, 21.0][k], u))
				path.append(_on_helm(d, 0.0015))
				faces.append(d)
			S.lay(b, path, faces, 0.022 - 0.004 * k, "blade", [blue, blue.lightened(0.1)], p.edge, {"band": 0.0028, "round": 0.1})
		_wing(b, p, _on_helm(_toward(s * 78.0, 18.0), 0.006), s, 1.0, 5)


## A wing at the temple, swept back along the head: feathers of white and platinum, blue at
## their tips, a stone at the root.
static func _wing(b: Dictionary, p: Dictionary, at: Vector3, s: float, size: float, n: int) -> void:
	for k in n:
		var a := deg_to_rad(lerpf(62.0, 6.0, float(k) / (n - 1)))
		var dir := Vector3(s * 0.38, sin(a), -cos(a)).normalized()
		var face := Vector3(s, 0.1, 0.9)
		var long: float = lerpf(0.185, 0.105, float(k) / (n - 1)) * size
		var root := at + Vector3(s * 0.0035 * (n - k), -0.008 * k * size, -0.004 * k * size)
		K.blade(b, root, dir, face, long, 0.038 * size, [p.white, p.white, p.white, (p.white as Color).lerp(p.pale, 0.4), p.cloth], null, {"shape": "feather", "rows": 6, "ridge": 0.13, "bend": Vector3(0, 0.16, -0.05), "back": true})
	for k in 3:
		var a := deg_to_rad(70.0 - 42.0 * k)
		K.blade(b, at + Vector3(s * 0.022, 0, 0), Vector3(s * 0.1, sin(a), -cos(a)), Vector3(s, 0, 0.3), 0.062 * size, 0.026 * size, [F.metal(p.cloth), F.metal(p.pale)], p.edge, {"shape": "feather", "rows": 4, "ridge": 0.16, "edge": 0.0026, "bend": Vector3(0, 0.1, 0)})
	K.stone(b, at + Vector3(s * 0.026, 0, 0.004), Basis(Vector3.UP, s * 1.35), Vector3(0.0125, 0.0125, 0.01) * size, p.gem, p.edge, "round")


## The hair where a circlet lies, a little inside ClassSuit's skull.
static func _hair(deg: float, y: float, out := 0.0) -> Vector3:
	return ClassSuit.skull(deg, y, out - 0.01 - 0.003 * (1.0 - smoothstep(20.0, 60.0, absf(deg))) - 0.02 * smoothstep(95.0, 130.0, absf(deg)))


## Her diadem: a beaked plate on the brow, a slender band, the same wings, smaller.
static func _diadem(b: Dictionary, p: Dictionary) -> void:
	for s: float in [1.0, -1.0]:
		var path := []
		var faces := []
		for i in 9:
			var deg := lerpf(0.0, 84.0, i / 8.0)
			var d := _hair(s * deg, 0.206 + 0.012 * sin(deg_to_rad(deg * 2.1)), 0.004)
			path.append(d)
			faces.append(Vector3(d.x, 0.02, d.z).normalized())
		S.lay(b, path, faces, 0.03, "horn", [p.metal, p.edge, p.metal], p.edge, {"band": 0.003, "round": 0.12})
		# Its lining, in to the hair.
		var inner := [[], []]
		var steel := [[], []]
		for i in 9:
			var q: Vector3 = path[i]
			for k in 2:
				inner[k].append(q + Vector3(0, [0.011, 0.007][k] * (1.0 - i / 9.0), 0) - (faces[i] as Vector3) * [0.001, 0.03][k])
				steel[k].append([p.metal, F.metal(p.steel)][k])
		H.grid(b, inner, steel, Vector3.UP)
		var line := []
		for k in 7:
			line.append(_hair(s * lerpf(78.0, 150.0, k / 6.0), 0.21, 0.002))
		K.tube(b, line, K.taper(line.size(), 0.0045, 0.3), [p.metal, p.edge], 5)
		for k in 2:
			var deg := 13.0 + 13.0 * k
			var at := _hair(s * deg, 0.214, 0.003)
			K.blade(b, at, Vector3(s * (0.28 + 0.22 * k), 1, 0.0) - Vector3(at.x, 0, at.z).normalized() * 0.2, Vector3(at.x, 0.03, at.z), 0.05 - 0.014 * k, 0.02, [p.metal, p.edge], p.edge, {"shape": "spear", "rows": 5, "edge": 0.0024, "ridge": 0.24, "bend": Vector3(s * 0.2, 0, 0), "back": true})
		_wing(b, p, _hair(s * 80.0, 0.212, 0.016), s, 0.84, 4)
	var brow := _hair(0, 0.2, 0.006)
	K.blade(b, brow + Vector3(0, -0.006, 0), Vector3(0, 1, -0.14), Vector3(0, 0.14, 1), 0.078, 0.034, [p.metal, p.edge], p.edge, {"shape": "spear", "rows": 6, "ridge": 0.22, "edge": 0.003, "back": true})
	K.blade(b, brow + Vector3(0, 0.002, 0.002), Vector3(0, -1, 0.1), Vector3(0, 0.1, 1), 0.032, 0.028, [p.metal, p.edge], p.edge, {"shape": "spear", "rows": 4, "ridge": 0.22, "edge": 0.003})
	K.stone(b, brow + Vector3(0, 0.006, 0.007), Basis.IDENTITY, Vector3(0.0105, 0.016, 0.011), p.gem, p.edge, "drop")


# --- On the body --------------------------------------------------------------------------

## A streaming band of cloth through [param points], rippling more towards its end, lined.
static func _stream(b: Dictionary, points: Array, across: Vector3, w0: float, w1: float, fill: Array, rim: Color, ripple: float, band := 0.005) -> void:
	var path := T.curve(points, 4)
	var n := path.size() - 1
	var pts := []
	var cols := []
	var outs := []
	for i in n + 1:
		var u := float(i) / n
		var along: Vector3 = ((path[mini(i + 1, n)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
		var x := (across - along * across.dot(along)).normalized()
		var out := x.cross(along).normalized()
		var half := lerpf(w0, w1, u) * 0.5
		var c := T.shade(fill, u)
		var row := []
		var tint := []
		var face := []
		for q: Array in [[-1.0, 0], [-1.0 + band / half, 0], [-1.0 + band / half, 1], [-0.45, 1], [0.0, 1], [0.45, 1], [1.0 - band / half, 1], [1.0 - band / half, 0], [1.0, 0]]:
			var v: float = q[0]
			var fold := cos(v * PI * 1.5 + u * 4.0)
			row.append((path[i] as Vector3) + x * v * half + out * fold * ripple * (0.35 + 0.65 * u) - along * (half * 0.9 * (1.0 - absf(v)) if i == n else 0.0))
			tint.append(rim if int(q[1]) == 0 else c.darkened(0.07 - 0.07 * fold))
			face.append(out)
		pts.append(row)
		cols.append(tint)
		outs.append(face)
	H.grid(b, pts, cols, outs)


## The white scarf: wound loose about the neck, its two ends flying behind, one the longer.
static func _scarf(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var white: Color = p.white
	var fold := white.lerp(p.shade, 0.85)
	var pts := []
	var cols := []
	var outs := []
	for j in 41:
		var a := TAU * j / 40.0
		var front := 0.5 + 0.5 * cos(a)
		var vee := pow(front, 4.0)
		var line := []
		var tint := []
		var face := []
		for i in 27:
			var turn := deg_to_rad(lerpf(132.0, -126.0, i / 26.0))
			# (Rolls of cloth lying slantwise over one another, a crease between each and the next.)
			var roll := pow(absf(sin(turn * 2.7 + a * 2.0 + 0.5 * sin(a * 2.0 + 1.0))), 0.7)
			var r := (0.088 if girl else 0.094) + 0.02 * cos(turn) + 0.0105 * (roll - 0.6)
			line.append(Vector3(sin(a) * r, 0.162 - 0.026 * front - 0.016 * vee + (0.022 + 0.004 * front + 0.014 * vee) * sin(turn), cos(a) * (r - 0.004) - 0.014 + 0.013 * front))
			tint.append(fold.lerp(white, smoothstep(0.1, 0.95, roll)))
			face.append(Vector3(sin(a) * cos(turn), sin(turn), cos(a) * cos(turn)))
		pts.append(line)
		cols.append(tint)
		outs.append(face)
	H.grid(b, pts, cols, outs)
	K.stone(b, Vector3(0, 0.107, 0.103), Basis(Vector3.RIGHT, 0.12), Vector3(0.0115, 0.0145, 0.01), p.gem, p.metal, "kite")
	for s: float in [1.0, -1.0]:
		var long := (1.0 if s > 0.0 else 0.74) * (0.9 if girl else 1.0)
		var root := Vector3(s * 0.016, 0.155, -0.112)
		_stream(b, [root, root + Vector3(s * 0.01 + 0.006, -0.006, -0.045) * long, root + Vector3(s * 0.03 + 0.016, -0.05, -0.1) * long, root + Vector3(s * 0.042 + 0.024, -0.075, -0.175) * long, root + Vector3(s * 0.07 + 0.03, -0.14, -0.245) * long], Vector3(1, 0.45 * s, 0), 0.036, 0.088, [fold, white, white, white.lerp(p.pale, 0.12)], p.cloth, 0.008)


## Two lames bent over the shoulder, each drawn to a point, close to the arm.
static func _lames(b: Dictionary, p: Dictionary, side: float, size: float) -> void:
	var down := Vector3(0.5 * side, -0.866, 0)
	var out := Vector3(0.866 * side, 0.5, 0)
	for k in 3:
		var s0: float = [0.022, -0.004, -0.05][k]
		var s1: float = [0.05, 0.022, -0.01][k]
		var wide := deg_to_rad([54.0, 62.0, 70.0][k])
		var lift := 0.0035 * k
		var coat: Color = F.metal(p.cloth) if k == 1 else p.metal
		var pts := []
		var cols := []
		var outs := []
		for u: float in [0.0, 0.02, 0.35, 0.65, 1.0, 1.0, 1.06, 1.14]:
			var line := []
			var tint := []
			var face := []
			for j in 15:
				# (The first and last column are turned in to the arm: no gap under the plate.)
				var x := clampf((j - 1) / 6.0 - 1.0, -1.0, 1.0)
				var foot := s1 + 0.034 * pow(1.0 - absf(x), 1.5)
				var s := lerpf(s0, foot, minf(u, 1.0)) + maxf(0.0, u - 1.0) * 0.045
				var r := sqrt(maxf(0.0, 1.0 - pow(minf(s, 0.0) / 0.075, 2.0))) * (1.0 - 1.2 * maxf(s, 0.0))
				var up := lift + (0.0018 if u > 1.0 and u < 1.1 else 0.0) - ((0.04 if k == 2 else 0.016) if u == 0.0 else 0.0) + 0.006 * pow(1.0 - absf(x), 3.0) * minf(u, 1.0) - (0.028 if j == 0 or j == 14 else 0.0)
				line.append(Vector3(0, 0, -0.016) + down * s * size + (out * cos(x * wide) * (0.067 * r + up) + Vector3.BACK * sin(x * wide) * (0.054 * r + up)) * size)
				face.append(out * cos(x * wide) + Vector3.BACK * sin(x * wide))
				tint.append(p.edge if pts.size() >= 5 else coat.darkened(0.1 * absf(x)))
			pts.append(line)
			cols.append(tint)
			outs.append(face)
		H.grid(b, pts, cols, outs)
	var path := []
	var faces := []
	for k in 7:
		var s := lerpf(-0.036, 0.018, k / 6.0)
		var r := sqrt(maxf(0.0, 1.0 - pow(minf(s, 0.0) / 0.075, 2.0))) * (1.0 - 1.2 * maxf(s, 0.0))
		path.append(Vector3(0, 0, -0.016) + (down * s + out * (0.067 * r + 0.0145)) * size)
		faces.append((out - down * minf(0.0, s) * -9.0).normalized())
	S.lay(b, path, faces, 0.03 * size, "spindle", [F.metal(p.cloth), F.metal(p.cloth).lightened(0.12)], p.edge, {"band": 0.003, "round": 0.1})


## The coat's tails, narrow and split behind, lined in white.
static func _tails(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var blue: Color = p.cloth
	for s: float in [1.0, -1.0]:
		for k in (2 if girl else 1):
			var a := deg_to_rad(180.0 - s * ([24.0, 62.0][k] if girl else 25.0))
			var out := Vector3(sin(a), 0, cos(a))
			var at := Vector3(out.x * 0.113, 0.132, out.z * 0.102)
			var long: float = [0.235, 0.18][k] if girl else 0.24
			var x := Vector3.UP.cross(out)
			for face: float in [1.0, -1.0]:
				var line := [at, at + Vector3(0, -0.3 * long, 0) + out * 0.03, at + Vector3(0, -0.66 * long, 0) + out * 0.05, at + Vector3(0, -long, 0) + out * 0.072]
				K.sash(b, line.map(func(v: Vector3) -> Vector3: return v + out * 0.0015 * face), 0.066, 0.092 if girl else 0.08, [blue.darkened(0.06), blue, blue.lightened(0.05)] if face > 0.0 else [p.dark, (p.dark as Color).lightened(0.06)], p.metal, out * face, 0.0055, 0.05)
			# A pinion of platinum laid down each.
			S.petal(b, at + Vector3(0, -0.34 * long, 0) + out * 0.043, S.aim(Vector3(0, -1, 0) + out * 0.22, out), long * 0.5, 0.03, [p.metal, p.edge], null, {"rows": 5, "round": 0.14, "cut": "leaf", "vein": blue, "rib": 0.12})


# --- The spear ----------------------------------------------------------------------------

const HEAD := 1.34  ## where the blade leaves the shaft
const TIP := 2.2


static func arm(b: Dictionary, _kind: String, p: Dictionary) -> void:
	var metal: Color = p.metal
	var edge: Color = p.edge
	var blue := F.metal(p.cloth)
	var deep := F.metal(p.dark)
	var white: Color = p.white
	# The shaft in blue lacquer, a grip of white hide, a pointed foot.
	var rows := [[HEAD - 0.1, 0.03, blue], [0.42, 0.033, blue], [0.42, 0.045, edge], [0.37, 0.045, metal], [0.37, 0.036, white]]
	for k in 9:
		rows.append([0.33 - 0.0825 * k, 0.0385 if k % 2 == 0 else 0.0345, white if k % 2 == 0 else white.lerp(p.steel, 0.45)])
	rows.append_array([[-0.37, 0.036, white], [-0.37, 0.045, metal], [-0.42, 0.045, edge], [-0.42, 0.033, blue], [-0.56, 0.031, deep], [-0.56, 0.044, edge], [-0.6, 0.046, metal], [-0.63, 0.03, metal], [-0.68, 0.034, metal], [-0.78, 0.0, edge]])
	K.lathe(b, Vector3.ZERO, Basis.IDENTITY, rows, 9)
	for y: float in [0.62, 0.9]:
		K.lathe(b, Vector3(0, y, 0), Basis.IDENTITY, [[0.022, 0.033, edge], [0.016, 0.042, metal], [-0.016, 0.042, metal], [-0.022, 0.033, edge]], 9)
	# The socket.
	K.lathe(b, Vector3(0, HEAD, 0), Basis.IDENTITY, [[0.1, 0.03, edge], [0.05, 0.052, metal], [0.0, 0.058, metal], [-0.05, 0.044, edge], [-0.05, 0.05, blue], [-0.13, 0.04, blue], [-0.13, 0.052, edge], [-0.16, 0.05, metal], [-0.18, 0.03, edge]], 9)
	# The blade: a long leaf drawn in at its waist, a fuller of blue in platinum.
	var keys := [[0.0, 0.4], [0.06, 0.72], [0.14, 0.98], [0.2, 1.0], [0.3, 0.8], [0.4, 0.7], [0.55, 0.74], [0.7, 0.66], [0.85, 0.42], [0.94, 0.2], [1.0, 0.0]]
	var cut := []
	for q: Array in keys:
		var half: float = float(q[1]) * 0.108
		cut.append([lerpf(HEAD + 0.05, TIP, q[0]), -half, half, 0.05 * (1.0 - 0.75 * float(q[0]) * float(q[0]))])
	var steel := F.metal(p.steel)
	P.blade(b, Vector3.ZERO, Basis.IDENTITY, cut, [[0.0, 0.62, blue.lightened(0.1)], [0.24, 0.55, blue], [0.24, 1.0, edge], [0.34, 1.0, edge], [0.34, 0.86, steel.lightened(0.45)], [0.7, 0.55, metal], [0.7, 0.6, edge], [1.0, 0.0, edge]])
	# Its wings: an arm of blue reaching out and up from the socket either side, four pinions
	# spread from it, each longer than the one under it.
	for s: float in [1.0, -1.0]:
		for k in 4:
			var a := deg_to_rad([14.0, 34.0, 56.0, 82.0][k])
			K.blade(b, Vector3(s * [0.1, 0.088, 0.068, 0.044][k], HEAD + [0.07, 0.03, -0.01, -0.045][k], 0), Vector3(s * sin(a), cos(a), 0), Vector3.BACK, [0.4, 0.33, 0.25, 0.17][k], 0.078 - 0.006 * k, [metal, white, white, white.lerp(p.pale, 0.4)], edge, {"shape": "feather", "rows": 6, "ridge": 0.2, "edge": 0.006, "bend": Vector3(s * 0.05, 0.16, 0), "back": true})
		K.blade(b, Vector3(s * 0.02, HEAD - 0.05, 0), Vector3(s * 0.72, 1, 0), Vector3.BACK, 0.25, 0.085, [blue, blue, blue.lightened(0.15)], edge, {"shape": "feather", "rows": 6, "ridge": 0.42, "edge": 0.008, "bend": Vector3(s * -0.12, 0.16, 0), "back": true})
	for f: float in [0.0, PI]:
		var turn := Basis(Vector3.UP, f)
		K.stone(b, turn * Vector3(0, HEAD + 0.005, 0.055), turn, Vector3(0.036, 0.05, 0.03), p.gem, edge, "kite")
	# Two ribbons of white under the head.
	for s: float in [1.0, -1.0]:
		_stream(b, [Vector3(s * 0.03, HEAD - 0.15, 0), Vector3(s * 0.085, HEAD - 0.24, 0.02), Vector3(s * 0.07, HEAD - 0.37, 0.0), Vector3(s * 0.12, HEAD - (0.5 if s > 0.0 else 0.44), -0.01)], Vector3(s * 0.8, 0.5, 0.3), 0.04, 0.075, [white, white, white.lerp(p.pale, 0.2)], p.cloth, 0.008, 0.009)
