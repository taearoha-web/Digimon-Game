extends RefCounted
## The two great ladies of the จอมเวทย์ร่ม, sculpted in the game's toon style: เทพีแห่งสายฝน
## (rain_goddess_parasol) in vermilion and petal pink, and นางมณีเมขลา (chatur_mekhala) in
## sea-green and pearl. A ชฎา with its ear pieces and flowers, a สไบ over one shoulder, gold
## at the neck, arms and waist, a pleated ผ้านุ่ง, long hair and a heavenly scarf.
## About 4.5 m tall, facing +Z; the soles near the origin.
const K := preload("res://combat/god_art/_kit_ranged.gd")

const RAIN := {
	"cloth": Color("f0485a"), "pale": Color("ffb6cc"), "deep": Color("a81e3e"), "sabai": Color("ff9ab8"), "sabai_end": Color("ffe9f0"),
	"hair": Color("3a1a2a"), "hair_end": Color("a83a62"), "iris": Color("c23a5a"), "gem": Color("ff5a78"), "scarf": Color("ffd0de"), "scarf_end": Color("9ad8ff"),
	"flower": Color("fff0f4"), "float": false, "sway": 0.05,
	# The right hand holds the umbrella's pole, the left is offered to the field.
	"right": [Vector3(0.62, 2.12, 0.18), Vector3(0.62, 2.62, 0.48)],
	"left": [Vector3(-0.74, 2.02, 0.16), Vector3(-1.12, 2.3, 0.52)],
}
const MEKHALA := {
	"cloth": Color("34cfae"), "pale": Color("a8f5e0"), "deep": Color("0f7f86"), "sabai": Color("f2fffb"), "sabai_end": Color("8af0d8"),
	"hair": Color("12303c"), "hair_end": Color("2f9aa0"), "iris": Color("149a96"), "gem": Color("5affc8"), "scarf": Color("c8fff0"), "scarf_end": Color("f8fffd"),
	"flower": Color("ffd9e8"), "float": true, "sway": 0.1,
	# The right hand raises the jewel, the left curls at the hip as in the dance.
	"right": [Vector3(0.72, 2.6, 0.1), Vector3(0.86, 3.34, 0.24)],
	"left": [Vector3(-0.78, 1.98, 0.02), Vector3(-0.98, 2.34, 0.5)],
}
const GOLD := Color("ffc545")
const PALE := Color("fff0b0")
const BRONZE := Color("d8902a")
const SKIN := Color("ffe2cf")
const BLUSH := Color("ff9a94")
const SHADE := Color("f2bfa6")
## The head: centre height, half axes.
const HEAD := Vector3(0, 3.02, 0.03)
const SKULL := Vector3(0.37, 0.4, 0.36)
const NECK := Vector3(0, 2.62, 0)
const HEAD_SCALE := 1.2
## Where the raised right hand of MEKHALA holds her jewel; the pole in RAIN's right hand.
const JEWEL := Vector3(0.88, 3.62, 0.28)
const POLE := Vector3(0.64, 2.66, 0.56)


static func build(b: K.Build, o: Dictionary) -> void:
	_scarf(b, o)
	_skirt(b, o)
	_torso(b, o)
	# The head a little large on the body, as every figure of the game wears it.
	b.xf = Transform3D(Basis.from_scale(Vector3.ONE * HEAD_SCALE), NECK * (1.0 - HEAD_SCALE))
	_hair(b, o)
	_head(b, o)
	_crown(b, o)
	b.xf = Transform3D.IDENTITY
	_arm(b, o, 1.0, o.right[0], o.right[1], not bool(o["float"]))
	_arm(b, o, -1.0, o.left[0], o.left[1], false)


# --- body -------------------------------------------------------------------------

## The line of the body: a soft S, the hip to one side and the head back over the feet.
static func _lean(o: Dictionary, y: float) -> float:
	return float(o.sway) * sin((y - 0.4) * 2.1)


static func _ring(o: Dictionary, y: float, rx: float, rz: float, z: float, c: Color, e := 0.2) -> Array:
	return [Vector3(_lean(o, y), y, z), Vector3(rx, 0, 0), Vector3(0, 0, rz), c, e]


static func _torso(b: K.Build, o: Dictionary) -> void:
	# Bodice of silk up to the gold edge, the skin of shoulders and neck above it.
	b.loft([
		_ring(o, 1.6, 0.27, 0.21, 0.0, o.cloth),
		_ring(o, 1.76, 0.235, 0.18, 0.0, o.cloth),
		_ring(o, 1.95, 0.275, 0.205, 0.015, o.cloth),
		_ring(o, 2.12, 0.33, 0.25, 0.04, o.pale),
		_ring(o, 2.27, 0.34, 0.225, 0.03, o.pale)], 16)
	b.loft([
		_ring(o, 2.25, 0.345, 0.23, 0.03, GOLD, 0.75),
		_ring(o, 2.31, 0.345, 0.222, 0.022, PALE, 0.75)], 16)
	b.loft([
		_ring(o, 2.29, 0.34, 0.215, 0.02, SKIN, 0.7),
		_ring(o, 2.38, 0.37, 0.18, 0.0, SKIN, 0.7),
		_ring(o, 2.47, 0.3, 0.15, -0.01, SKIN, 0.7),
		_ring(o, 2.55, 0.13, 0.115, 0.0, SKIN, 0.7),
		_ring(o, 2.76, 0.105, 0.1, 0.02, SHADE, 0.3)], 14)
	# กรองศอ: a broad collar of gold with drops along its edge.
	b.loft([
		_ring(o, 2.56, 0.15, 0.135, 0.005, PALE, 0.8),
		_ring(o, 2.49, 0.27, 0.19, 0.01, GOLD, 0.7),
		_ring(o, 2.42, 0.36, 0.232, 0.015, BRONZE, 0.7),
		_ring(o, 2.4, 0.37, 0.236, 0.015, PALE, 0.8)], 18)
	for k in 9:
		var a := lerpf(-1.25, 1.25, float(k) / 8.0)
		var p := Vector3(_lean(o, 2.4) + sin(a) * 0.37, 2.385, 0.02 + cos(a) * 0.24)
		b.emit = 1.0
		b.ball(p, Vector3.ONE * 0.032, Color.WHITE, o.gem, 5, 3)
	b.emit = 1.0
	b.ball(Vector3(_lean(o, 2.4), 2.42, 0.25), Vector3(0.06, 0.075, 0.04), Color.WHITE, o.gem, 7, 5)
	# The สไบ: from the right hip across the breast over the left shoulder.
	var front := []
	for i in 9:
		var t := float(i) / 8.0
		var y := lerpf(1.72, 2.5, t)
		var a := lerpf(0.95, -1.35, t)
		var swell := 0.075 * sin(t * PI)
		front.append(Vector3(_lean(o, y) + sin(a) * (0.27 + 0.1 * t), y, 0.02 + cos(a) * (0.21 + 0.03 * t) + swell * 0.6))
	b.emit = 0.45
	for i in 8:
		var p: Vector3 = front[i]
		var q: Vector3 = front[i + 1]
		var w := Vector3(-0.05, 0.13, 0.015)
		b.quad(p - w, q - w, q + w, p + w, o.sabai, o.sabai)
		b.emit = 0.85
		b.quad(p + w, q + w, q + w * 1.22, p + w * 1.22, GOLD, PALE)
		b.quad(p - w * 1.22, q - w * 1.22, q - w, p - w, GOLD, PALE)
		b.emit = 0.45
	# It streams away behind the shoulder.
	_ribbon(b, K.Build.bezier(Vector3(-0.3, 2.5, -0.05), Vector3(-0.95, 2.5, -0.75), Vector3(-1.3, 1.1, -0.9), 9), 0.2, 0.34, o.sabai, o.sabai_end, Vector3(0.6, 0.5, 0.4))
	# เข็มขัด and its great buckle, with a chain of pearls round the hip.
	b.loft([
		_ring(o, 1.55, 0.29, 0.228, 0.0, BRONZE, 0.7),
		_ring(o, 1.6, 0.285, 0.225, 0.0, PALE, 0.8),
		_ring(o, 1.7, 0.255, 0.2, 0.0, GOLD, 0.7)], 16)
	b.emit = 0.85
	b.ball(Vector3(_lean(o, 1.62), 1.62, 0.225), Vector3(0.105, 0.095, 0.045), PALE, GOLD, 8, 5)
	b.emit = 1.0
	b.ball(Vector3(_lean(o, 1.62), 1.62, 0.262), Vector3(0.05, 0.05, 0.03), Color.WHITE, o.gem, 7, 4)


## A cloth ribbon along a path; its width runs along [param across] and it thins to its end.
static func _ribbon(b: K.Build, path: Array, w0: float, w1: float, c0: Color, c1: Color, across: Vector3, alpha_end := 1.0) -> void:
	var n := path.size() - 1
	var axis := across.normalized()
	for i in n:
		var t0 := float(i) / float(n)
		var t1 := float(i + 1) / float(n)
		var a0 := axis * lerpf(w0, w1, sin(t0 * PI * 0.62)) * (1.0 - 0.6 * pow(t0, 4.0)) * 0.5
		var a1 := axis * lerpf(w0, w1, sin(t1 * PI * 0.62)) * (1.0 - 0.6 * pow(t1, 4.0)) * 0.5
		# A fold runs down the middle, so the silk catches two tones.
		var fold := axis.cross((path[i + 1] as Vector3) - (path[i] as Vector3)).normalized() * 0.07 * sin(float(i) * 1.7 + 0.6)
		var p: Vector3 = path[i]
		var q: Vector3 = path[i + 1]
		var ca := c0.lerp(c1, t0)
		var cb := c0.lerp(c1, t1)
		b.emit = 0.5
		b.alpha = 1.0 if alpha_end >= 1.0 else lerpf(1.0, alpha_end, t1)
		b.tri(p - a0, q - a1, q + fold, ca, cb, cb.darkened(0.12))
		b.tri(p - a0, q + fold, p + fold, ca, cb.darkened(0.12), ca.darkened(0.12))
		b.tri(p + fold, q + fold, q + a1, ca.darkened(0.06), cb.darkened(0.06), cb)
		b.tri(p + fold, q + a1, p + a0, ca.darkened(0.06), cb, ca)
		b.emit = 0.85
		b.quad(p + a0, q + a1, q + a1 * 1.12, p + a0 * 1.12, GOLD, PALE)
	b.alpha = 1.0


## ผ้านุ่ง: pleats round the legs, a panel of folded gold-edged silk down the front.
static func _skirt(b: K.Build, o: Dictionary) -> void:
	var rows: Array
	if bool(o["float"]):
		# She floats: the knees forward, the hem swept back and to her left.
		rows = [
			[1.66, 0.25, 0.2, 0.0, 0.0], [1.42, 0.37, 0.29, 0.03, 0.02], [1.12, 0.4, 0.33, 0.07, 0.1], [0.8, 0.36, 0.32, 0.08, 0.2],
			[0.5, 0.31, 0.27, 0.02, 0.18], [0.2, 0.3, 0.24, -0.14, 0.0], [-0.08, 0.36, 0.24, -0.38, -0.28], [-0.3, 0.46, 0.24, -0.68, -0.58]]
	else:
		rows = [
			[1.66, 0.25, 0.2, 0.0, 0.0], [1.42, 0.36, 0.28, 0.02, 0.0], [1.1, 0.37, 0.3, 0.03, 0.03], [0.78, 0.35, 0.3, 0.02, 0.04],
			[0.48, 0.36, 0.31, 0.0, 0.02], [0.22, 0.44, 0.38, -0.01, 0.0], [0.04, 0.58, 0.5, -0.02, -0.03]]
	var sides := 32
	var folds := 8.0
	var last := rows.size() - 1
	for i in last:
		var t0 := float(i) / float(last)
		var t1 := float(i + 1) / float(last)
		for j in sides:
			var a0 := TAU * float(j) / float(sides)
			var a1 := TAU * float(j + 1) / float(sides)
			var pts := []
			var cols := []
			for pair in [[rows[i], a0, t0], [rows[i + 1], a0, t1], [rows[i + 1], a1, t1], [rows[i], a1, t0]]:
				var row: Array = pair[0]
				var a := float(pair[1])
				var t := float(pair[2])
				var wave := cos(a * folds + t * 1.2)
				var k := 1.0 + 0.085 * wave * smoothstep(0.1, 0.8, t)
				pts.append(Vector3(float(row[3]) + sin(a) * float(row[1]) * k, float(row[0]), float(row[4]) + cos(a) * float(row[2]) * k))
				var c: Color = (o.deep as Color).lerp(o.cloth, 0.5 + 0.5 * wave).lerp(o.pale, 0.55 * smoothstep(0.55, 1.0, t))
				cols.append(c)
			b.emit = 0.22
			b.tri(pts[0], pts[1], pts[2], cols[0], cols[1], cols[2])
			b.tri(pts[0], pts[2], pts[3], cols[0], cols[2], cols[3])
			if i == last - 1:
				# The hem: two lines of gold.
				b.emit = 0.85
				for band in [[0.62, 0.72], [0.82, 1.02]]:
					var c0 := (pts[0] as Vector3).lerp(pts[1], float(band[0]))
					var c1 := (pts[0] as Vector3).lerp(pts[1], float(band[1]))
					var d0 := (pts[3] as Vector3).lerp(pts[2], float(band[0]))
					var d1 := (pts[3] as Vector3).lerp(pts[2], float(band[1]))
					var mid := Vector3(float(rows[i + 1][3]), 0, float(rows[i + 1][4]))
					var off := func(p: Vector3) -> Vector3: return p + ((p - mid) * Vector3(1, 0, 1)).normalized() * 0.012
					b.quad(off.call(c0), off.call(c1), off.call(d1), off.call(d0), GOLD, PALE)
	# จีบหน้านาง: the folded front panel, gold edges, gems down its middle.
	for i in last:
		var r0: Array = rows[i]
		var r1: Array = rows[i + 1]
		var t := float(i) / float(last)
		var w0 := 0.09 + 0.07 * t
		var w1 := 0.09 + 0.07 * (t + 1.0 / float(last))
		var p := Vector3(float(r0[3]), float(r0[0]), float(r0[4]) + float(r0[2]) * 1.1 + 0.02)
		var q := Vector3(float(r1[3]), float(r1[0]), float(r1[4]) + float(r1[2]) * 1.12 + 0.02)
		var x := Vector3(1, 0, 0)
		b.emit = 0.45
		b.quad(p - x * w0, q - x * w1, q + Vector3(0, 0, 0.03), p + Vector3(0, 0, 0.03), o.pale, o.pale)
		b.quad(p + Vector3(0, 0, 0.03), q + Vector3(0, 0, 0.03), q + x * w1, p + x * w0, (o.pale as Color).lerp(o.cloth, 0.35), (o.pale as Color).lerp(o.cloth, 0.35))
		b.emit = 0.85
		for s in [-1.0, 1.0]:
			b.quad(p + x * w0 * s, q + x * w1 * s, q + x * (w1 + 0.03) * s, p + x * (w0 + 0.03) * s, GOLD, PALE)
		b.emit = 1.0
		b.ball((p + q) * 0.5 + Vector3(0, 0, 0.045), Vector3(0.026, 0.04, 0.02), PALE, GOLD, 5, 3)
	# Two sashes fly from the belt.
	for s in [-1.0, 1.0]:
		_ribbon(b, K.Build.bezier(Vector3(0.24 * s, 1.6, 0.06), Vector3(0.9 * s, 1.3, 0.1), Vector3((0.85 if s > 0.0 else 1.25) * s, 0.25, -0.35), 8), 0.1, 0.24, o.cloth, o.scarf, Vector3(0.5, 0.45, 0.6 * s))
	if bool(o["float"]):
		# Bare feet with gold anklets, the toes pointed.
		for s in [0.0, 1.0]:
			var ankle := Vector3(-0.6 - 0.2 * s, -0.28 - 0.05 * s, -0.5 - 0.12 * s)
			var toe := ankle + Vector3(-0.2, -0.26, -0.1)
			b.emit = 0.7
			b.tube([ankle, ankle.lerp(toe, 0.55) + Vector3(0, 0, 0.05), toe], [0.07, 0.075, 0.02], 6, SKIN, SKIN)
			b.emit = 0.85
			b.tube([ankle + Vector3(-0.02, -0.03, -0.01), ankle + Vector3(-0.05, -0.08, -0.03)], [0.095, 0.095], 8, GOLD, PALE)


static func _arm(b: K.Build, o: Dictionary, s: float, elbow: Vector3, hand: Vector3, grip: bool) -> void:
	var shoulder := Vector3(_lean(o, 2.36) + s * 0.34, 2.37, 0.0)
	var path := []
	var radii := []
	for i in 9:
		var t := float(i) / 8.0
		var p := shoulder.lerp(elbow, t).lerp(elbow.lerp(hand, t), t)
		path.append(p.lerp(shoulder.lerp(elbow, t * 2.0) if t < 0.5 else elbow.lerp(hand, t * 2.0 - 1.0), 0.55))
		radii.append(lerpf(0.098, 0.052, t))
	b.emit = 0.7
	b.ball(shoulder, Vector3(0.115, 0.11, 0.115), SKIN, SKIN, 8, 5)
	b.tube(path, radii, 9, SKIN, SKIN)
	# พาหุรัด on the arm, ทองกร at the wrist.
	b.emit = 0.8
	for band in [[2, 1.42, 0.05], [7, 1.5, 0.035], [7, 1.35, -0.02]]:
		var i := int(band[0])
		var at: Vector3 = path[i]
		var along := ((path[i + 1] as Vector3) - (path[i - 1] as Vector3)).normalized()
		var r := float(radii[i]) * float(band[1])
		b.tube([at + along * (float(band[2]) - 0.028), at + along * float(band[2]), at + along * (float(band[2]) + 0.028)], [r * 0.95, r, r * 0.95], 9, GOLD, PALE)
	b.emit = 1.0
	b.ball((path[2] as Vector3) + Vector3(s * 0.12, 0.03, 0.06), Vector3.ONE * 0.036, Color.WHITE, o.gem, 5, 3)
	# The hand: a palm and long fingers; bent back as in the dance, or closed round a pole.
	b.emit = 0.75
	var up := (hand - elbow).normalized()
	b.ball(hand + up * 0.05, Vector3(0.062, 0.075, 0.05), SKIN, SKIN, 7, 5)
	var out := Vector3(s, 0, 0)
	for k in 4:
		var spread := (float(k) - 1.5) * 0.034
		var root := hand + up * 0.1 + out * spread
		if grip:
			b.tube([root, root + Vector3(0, 0.0, 0.07), root + Vector3(-s * 0.05, 0.0, 0.1)], [0.02, 0.02, 0.014], 5, SKIN, SKIN)
		else:
			var mid := root + up * 0.1 + Vector3(0, 0, 0.035)
			b.tube([root, mid, mid + up * 0.09 + out * (0.05 + 0.02 * float(k)) + Vector3(0, 0, -0.05)], [0.02, 0.018, 0.005], 5, SKIN, SKIN)
	b.tube([hand + up * 0.04 - out * 0.05, hand + up * 0.13 - out * 0.1 + Vector3(0, 0, 0.05)], [0.02, 0.008], 5, SKIN, SKIN)


# --- head -------------------------------------------------------------------------

## A point on the face: [param u] to her left, [param v] up (radians), [param lift] off the skin.
static func _face(u: float, v: float, lift := 0.004) -> Vector3:
	var n := Vector3(sin(u) * cos(v), sin(v), cos(u) * cos(v))
	return HEAD + n * SKULL + n * lift


static func _spot(b: K.Build, u: float, v: float, w: float, h: float, c: Color, c2: Color, lift: float, tilt := 0.0, sides := 12) -> void:
	for i in sides:
		var a0 := TAU * float(i) / float(sides)
		var a1 := TAU * float(i + 1) / float(sides)
		var p := []
		for a in [a0, a1]:
			var x := cos(a) * w
			var y := sin(a) * h
			p.append(_face(u + x * cos(tilt) - y * sin(tilt), v + x * sin(tilt) + y * cos(tilt), lift))
		b.tri(_face(u, v, lift), p[0], p[1], c.lerp(c2, 0.5), c.lerp(c2, 0.5 - 0.5 * sin(a0)), c.lerp(c2, 0.5 - 0.5 * sin(a1)))


static func _stroke(b: K.Build, pts: Array, widths: Array, c: Color, lift: float) -> void:
	for i in pts.size() - 1:
		var p: Vector2 = pts[i]
		var q: Vector2 = pts[i + 1]
		var d := (q - p).normalized()
		var n := Vector2(-d.y, d.x)
		var w0 := float(widths[i])
		var w1 := float(widths[i + 1])
		b.quad(_face(p.x - n.x * w0, p.y - n.y * w0, lift), _face(q.x - n.x * w1, q.y - n.y * w1, lift), _face(q.x + n.x * w1, q.y + n.y * w1, lift), _face(p.x + n.x * w0, p.y + n.y * w0, lift), c, c)


static func _head(b: K.Build, o: Dictionary) -> void:
	b.emit = 0.8
	b.ball(HEAD, SKULL, SKIN, SKIN.lerp(SHADE, 0.3), 22, 16)
	# A small chin, ears with gold drops.
	b.ball(HEAD + Vector3(0, -0.3, 0.1), Vector3(0.17, 0.12, 0.17), SKIN.lerp(SHADE, 0.12), SKIN.lerp(SHADE, 0.3), 12, 8)
	b.emit = 0.75
	for s in [-1.0, 1.0]:
		b.ball(HEAD + Vector3(s * 0.365, -0.03, -0.02), Vector3(0.05, 0.09, 0.05), SKIN, SHADE, 6, 5)
	b.emit = 1.0
	for s in [-1.0, 1.0]:
		var u: float = 0.4 * s
		# Large calm eyes, the lids half lowered: white, iris, pupil, two sparks, a lash line.
		_spot(b, u, -0.13, 0.2, 0.19, Color("fffdf8"), Color("e6eef4"), 0.006, 0.12 * s)
		_spot(b, u - 0.012 * s, -0.135, 0.145, 0.182, (o.iris as Color).lightened(0.4), (o.iris as Color).darkened(0.4), 0.011)
		_spot(b, u - 0.012 * s, -0.12, 0.068, 0.095, Color("1c1420"), Color("1c1420"), 0.015, 0.0, 8)
		_spot(b, u - 0.058, -0.05, 0.046, 0.055, Color.WHITE, Color.WHITE, 0.02, 0.0, 8)
		_spot(b, u + 0.058, -0.21, 0.024, 0.03, Color.WHITE, Color.WHITE, 0.02, 0.0, 6)
		_stroke(b, [Vector2(u - 0.2 * s, -0.1), Vector2(u - 0.13 * s, 0.025), Vector2(u, 0.07), Vector2(u + 0.13 * s, 0.04), Vector2(u + 0.215 * s, -0.045), Vector2(u + 0.3 * s, 0.0)], [0.01, 0.024, 0.032, 0.034, 0.028, 0.002], Color("2a1420"), 0.021)
		_stroke(b, [Vector2(u - 0.13 * s, 0.115), Vector2(u, 0.145), Vector2(u + 0.15 * s, 0.11)], [0.002, 0.008, 0.002], SHADE.darkened(0.12), 0.014)
		_stroke(b, [Vector2(u - 0.18 * s, 0.215), Vector2(u - 0.04 * s, 0.285), Vector2(u + 0.11 * s, 0.28), Vector2(u + 0.25 * s, 0.2)], [0.004, 0.017, 0.016, 0.002], (o.hair as Color).lerp(Color("5a3038"), 0.35), 0.016)
		b.emit = 0.75
		_spot(b, 0.6 * s, -0.4, 0.13, 0.065, BLUSH.lerp(SKIN, 0.7), BLUSH.lerp(SKIN, 0.55), 0.007)
		b.emit = 1.0
	# Nose, a gentle smile.
	_stroke(b, [Vector2(-0.025, -0.28), Vector2(0.03, -0.285)], [0.004, 0.009], SHADE.darkened(0.15), 0.012)
	_spot(b, 0.0, -0.5, 0.1, 0.045, Color("ff7d86"), Color("d83a56"), 0.012)
	_stroke(b, [Vector2(-0.14, -0.465), Vector2(-0.05, -0.495), Vector2(0, -0.487), Vector2(0.05, -0.495), Vector2(0.14, -0.465)], [0.002, 0.007, 0.005, 0.007, 0.002], Color("a8283e"), 0.018)
	# อุณาโลม between the brows.
	_spot(b, 0.0, 0.27, 0.022, 0.042, PALE, GOLD, 0.014, 0.0, 6)
	for s in [-1.0, 1.0]:
		var ear := HEAD + Vector3(s * 0.4, -0.12, 0.0)
		b.emit = 0.9
		b.ball(ear, Vector3.ONE * 0.045, PALE, GOLD, 6, 4)
		b.cone(ear + Vector3(0, -0.04, 0), ear + Vector3(0, -0.3, 0), 0.05, 6, GOLD, o.gem)


static func _hair(b: K.Build, o: Dictionary) -> void:
	var dark: Color = o.hair
	var far: Color = o.hair_end
	b.emit = 0.18
	# The cap of hair, open at the brow, and two locks that frame the face.
	for s in [-1.0, 1.0]:
		b.tube(K.Build.bezier(HEAD + Vector3(s * 0.12, 0.33, 0.2), HEAD + Vector3(s * 0.44, 0.22, 0.2), HEAD + Vector3(s * 0.4, -0.18, 0.12), 6), [0.06, 0.09, 0.1, 0.09, 0.075, 0.055, 0.02], 7, dark.lightened(0.06), dark)
		b.tube(K.Build.bezier(HEAD + Vector3(s * 0.38, -0.05, 0.1), HEAD + Vector3(s * 0.5, -0.5, 0.18), HEAD + Vector3(s * 0.36, -0.95, 0.24), 7), [0.05, 0.06, 0.06, 0.055, 0.045, 0.035, 0.02, 0.0], 6, dark, far)
	b.ball(HEAD + Vector3(0, 0.05, -0.07), Vector3(0.42, 0.42, 0.37), dark.lightened(0.05), dark, 14, 9)
	# Long locks flow down the back and swing out to her left.
	for k in 7:
		var f := float(k) / 6.0 - 0.5
		var root := HEAD + Vector3(f * 0.55, 0.02, -0.28)
		var bend := Vector3(f * 1.5 - 0.1, 1.75, -0.62 - 0.12 * absf(f))
		var tip := Vector3(f * 1.35 - 0.55, 0.75 - 0.35 * K.rand(float(k) + 2.0), -0.75 - 0.25 * K.rand(float(k) + 5.0))
		b.tube(K.Build.bezier(root, bend, tip, 9), [0.13, 0.16, 0.17, 0.165, 0.15, 0.13, 0.105, 0.08, 0.045, 0.0], 7, dark, far)


## มงกุฎ / ชฎา: a jewelled band, rising tiers and the spire, the กรรเจียก sweeping up beside
## the ears, a crest of กนก at the brow, flowers and an อุบะ on one side.
static func _crown(b: K.Build, o: Dictionary) -> void:
	var foot := HEAD + Vector3(0, 0.17, -0.03)
	var tiers := [
		[0.0, 0.395, BRONZE], [0.05, 0.415, PALE], [0.1, 0.4, GOLD], [0.11, 0.355, BRONZE], [0.22, 0.335, GOLD], [0.23, 0.37, PALE], [0.28, 0.35, GOLD],
		[0.29, 0.28, BRONZE], [0.4, 0.255, GOLD], [0.41, 0.295, PALE], [0.455, 0.275, GOLD], [0.46, 0.2, BRONZE], [0.58, 0.175, GOLD], [0.59, 0.215, PALE],
		[0.63, 0.195, GOLD], [0.64, 0.125, BRONZE], [0.78, 0.1, GOLD], [0.79, 0.135, PALE], [0.825, 0.115, GOLD], [0.83, 0.065, BRONZE], [1.05, 0.045, GOLD], [1.5, 0.004, PALE]]
	var rings := []
	for t in tiers:
		rings.append([foot + Vector3(0, float(t[0]), 0), Vector3(float(t[1]), 0, 0), Vector3(0, 0, float(t[1]) * 0.97), t[2], 0.5])
	b.loft(rings, 16)
	b.emit = 1.0
	for k in 10:
		var a := TAU * float(k) / 10.0
		b.ball(foot + Vector3(sin(a) * 0.41, 0.05, cos(a) * 0.4), Vector3.ONE * (0.045 if k == 0 else 0.03), Color.WHITE, o.gem if k % 2 == 0 else Color("ff8fb0"), 5, 3)
	b.ball(foot + Vector3(0, 0.36, 0.28), Vector3(0.05, 0.065, 0.04), Color.WHITE, o.gem, 6, 4)
	b.ball(foot + Vector3(0, 0.97, 0.0), Vector3.ONE * 0.062, Color.WHITE, o.gem, 6, 4)
	# The crest: กนก flames round the band, tallest over the brow.
	b.emit = 0.8
	for k in 13:
		var a := lerpf(-2.1, 2.1, float(k) / 12.0)
		var tall := 0.13 + 0.17 * pow(cos(a * 0.42), 6.0)
		var out := Vector3(sin(a), 0, cos(a))
		var side := Vector3(cos(a), 0, -sin(a)) * 0.055
		var base := foot + out * 0.4 + Vector3.UP * 0.09
		var tip := base + Vector3.UP * tall + out * 0.05
		b.tri(base - side, base + side, tip, GOLD, GOLD, PALE)
		b.tri(base - side * 0.5 + out * 0.012, base + side * 0.5 + out * 0.012, base.lerp(tip, 0.62) + out * 0.014, o.gem, o.gem, Color.WHITE)
	# กรรเจียกจร: a wing of gold behind each ear.
	for s in [-1.0, 1.0]:
		var root := HEAD + Vector3(s * 0.38, 0.0, -0.02)
		for f in [[0.0, 0.6, 0.12], [0.14, 0.5, 0.09], [0.28, 0.36, 0.07]]:
			var from := root + Vector3(s * float(f[0]) * 0.5, -0.1 * float(f[0]), 0)
			var path := K.Build.bezier(from, from + Vector3(s * 0.26, 0.05, 0), from + Vector3(s * (0.2 + 0.3 * float(f[0])), float(f[1]), -0.04), 5)
			for i in 5:
				var w0 := float(f[2]) * sin((float(i) + 0.6) / 5.6 * PI)
				var w1 := float(f[2]) * sin((float(i) + 1.6) / 5.6 * PI) if i < 4 else 0.0
				var p: Vector3 = path[i]
				var q: Vector3 = path[i + 1]
				var d := (q - p).normalized()
				var n := Vector3(-d.y, d.x, 0) * 0.5
				b.quad(p - n * w0, q - n * w1, q + n * w1, p + n * w0, GOLD if i % 2 == 0 else BRONZE, PALE)
	# ดอกไม้ทัด over her left ear, and a string of them hanging to the shoulder.
	b.emit = 0.6
	for f in [[Vector3(-0.42, 0.16, 0.14), 0.13], [Vector3(-0.47, 0.0, 0.16), 0.1], [Vector3(-0.47, -0.14, 0.15), 0.075], [Vector3(-0.46, -0.27, 0.15), 0.065], [Vector3(-0.45, -0.39, 0.15), 0.055]]:
		var at: Vector3 = HEAD + (f[0] as Vector3)
		var face := Vector3(-0.55, 0.1, 0.83)
		var u: Vector3 = face.cross(Vector3.UP).normalized() * float(f[1])
		var w: Vector3 = u.normalized().cross(face).normalized() * float(f[1])
		for p in 5:
			var a := TAU * float(p) / 5.0
			var tip := at + u * cos(a) + w * sin(a) + face * 0.02
			var l := at + (u * cos(a + 0.55) + w * sin(a + 0.55)) * 0.72 + face * 0.035
			var r := at + (u * cos(a - 0.55) + w * sin(a - 0.55)) * 0.72 + face * 0.035
			b.quad(at, l, tip, r, (o.flower as Color).lerp(BLUSH, 0.45), o.flower)
		b.ball(at + face * 0.03, Vector3.ONE * float(f[1]) * 0.24, PALE, GOLD, 5, 3)


## The heavenly scarf: one length of silk, from its left tail over the left arm, in an arc
## behind the head, over the right arm and away.
static func _scarf(b: K.Build, o: Dictionary) -> void:
	var right: Vector3 = o.right[0]
	var left: Vector3 = o.left[0]
	var keys := [Vector3(2.35, 0.35, -0.35), Vector3(1.75, 0.95, 0.3), Vector3(1.15, 1.75, 0.35), right + Vector3(0.3, 0.02, 0.12), Vector3(1.6, 3.0, -0.4)]
	for a in [0.9, 1.57, 2.24]:
		keys.append(Vector3(cos(a) * 1.7, 2.6 + sin(a) * 1.75, -0.75))
	keys.append_array([Vector3(-1.6, 3.0, -0.4), left + Vector3(-0.3, 0.02, 0.12), Vector3(-1.2, 1.6, 0.4), Vector3(-1.85, 0.85, 0.35), Vector3(-2.5, 0.3, -0.35)])
	var curve := Curve3D.new()
	for i in keys.size():
		var prev: Vector3 = keys[maxi(i - 1, 0)]
		var next: Vector3 = keys[mini(i + 1, keys.size() - 1)]
		var tangent := (next - prev) / 6.0
		curve.add_point(keys[i], -tangent, tangent)
	var length := curve.get_baked_length()
	var n := 46
	var last: Array = []
	for i in n + 1:
		var t := float(i) / float(n)
		var p := curve.sample_baked(length * t, true)
		var d := (curve.sample_baked(minf(length * t + 0.05, length), true) - curve.sample_baked(maxf(length * t - 0.05, 0.0), true)).normalized()
		var across := d.cross(Vector3(0.0, 0.35 + 0.25 * sin(t * 19.0), 1.0)).normalized()
		var far := absf(t * 2.0 - 1.0)
		var w := lerpf(0.13, 0.24, smoothstep(0.45, 0.85, far)) * (1.0 - 0.75 * smoothstep(0.9, 1.0, far))
		var fold := d.cross(across) * 0.05 * sin(t * 40.0)
		var c := (o.scarf as Color).lerp(o.scarf_end, smoothstep(0.4, 1.0, far))
		var row := [p - across * w, p + fold, p + across * w, c, p + across * w * 1.12, p - across * w * 1.12]
		if not last.is_empty():
			b.emit = 0.6
			b.quad(last[0], row[0], row[1], last[1], last[3], c)
			b.quad(last[1], row[1], row[2], last[2], (last[3] as Color).darkened(0.1), c.darkened(0.1))
			b.emit = 0.85
			b.quad(last[2], row[2], row[4], last[4], GOLD, PALE)
			b.quad(last[5], row[5], row[0], last[0], GOLD, PALE)
		last = row
