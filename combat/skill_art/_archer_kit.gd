extends RefCounted
## The Archer's language: wind and wings. Arrows as long as a spear, a great bow of light drawn in the
## wind-up, hawks and a phoenix with every feather painted, ribbons of teal wind; hawk gold and phoenix
## fire beside it, leaf green for the wild. Built on _paint.gd; used by the Archer's
## combat/skill_art/<skill id>.gd only.
const P := preload("res://combat/skill_art/_paint.gd")
const A := P.A
const K := P.K
const B := preload("res://combat/skill_art/_blade.gd")
# Palettes, dark to light: ink, deep, body, light, core.
const WIND := [Color("06403f"), Color("0a8a86"), Color("1fcfb4"), Color("9df7da"), Color("ffffff")]
const GOLD := [Color("6e4208"), Color("d08c10"), Color("ffc62a"), Color("ffe878"), Color("ffffee")]
const HAWK := [Color("4a2408"), Color("a8601c"), Color("eba03a"), Color("ffdc92"), Color("fff8e2")]
const FIRE := [Color("5c0c08"), Color("cc200e"), Color("ff5c14"), Color("ffb828"), Color("fff6bc")]
const LEAF := [Color("143c18"), Color("1f8a34"), Color("58cf3c"), Color("c8f56e"), Color("ffffe4")]
const STORM := [Color("38187a"), Color("7a48e4"), Color("ffd62c"), Color("fff28c"), Color("ffffff")]
const FROST := [Color("1c3f7a"), Color("3f86d8"), Color("8fd0ff"), Color("dff4ff"), Color("ffffff")]
const CLOUD := [Color("2a1f52"), Color("4a3c86"), Color("7a6cc0"), Color("b4a8ea"), Color("ffffff")]
const DUST := [Color("7a5a3a"), Color("b08a5c"), Color("d9b988"), Color("f4dfb6"), Color("fff6e0")]
const JADE := {"tint": Color("d8ffe0"), "shadow": Color("5fb890"), "glow": Color("f0ffc0")}
const BLOOM := [Color("6a1440"), Color("d83a80"), Color("ff82b4"), Color("ffd0e2"), Color("fff6d0")]


static func root(c: A.Cast, at: Vector3, target: Vector3, seconds: float, part: String, windup := 0.0) -> K:
	return P.root(c, at, target, seconds, part, windup)


static func hand(c: A.Cast, r: K) -> Vector3:
	return r.to_local(c.hand())


static func struck(parent: Node3D, skill: Dictionary, at: Vector3, pal: Array, size := 0.8, n := 5) -> void:
	P.struck(parent, skill, at, pal, size, n)


# ---------------------------------------------------------------------------
# Arrows and the bow
# ---------------------------------------------------------------------------
const ARROWS := {
	"wind": ["f2fff6", "18bfa6", "c4ffec", "0fa28e", "ffffff"], "gold": ["8a4a1c", "ffc22a", "fff4c0", "d8303a", "ffd86a"],
	"fire": ["6a1a10", "ff5a1c", "ffe07a", "e02a18", "ffb428"], "storm": ["4a2a9a", "ffd92e", "fffce0", "8a5aff", "ffe94a"],
	"steel": ["5a3a24", "c4d4e8", "ffffff", "18a88e", "c4ffec"], "leaf": ["6a4420", "58c83c", "f0ffb0", "2a9a3c", "c8f56e"],
}


static func _paints(kind: String) -> Array:
	return (ARROWS[kind] as Array).map(func(h: String) -> Color: return Color(h))


## The arrow, tail at the origin, point at +Y 1.
static func arrow(kind := "wind") -> Mesh:
	return P.arrow("a_" + kind, _paints(kind), 1.5, kind in ["fire", "storm", "gold"])


## The arrow stood in the ground on its point.
static func planted(kind := "wind") -> Mesh:
	return P.planted("a_planted_" + kind, func() -> Variant: return _arrow_part(kind), 0.16)


static func _arrow_part(kind: String) -> P.MK.Part:
	var paints := _paints(kind)
	var p := P.MK.Part.new()
	p.ink(paints[0], 0.3)
	p.tube(Vector3(0, 0.06, 0), Vector3(0, 0.76, 0), 0.03, 0.03, 5)
	for turn in 2:
		var part := P.MK.Part.new()
		for s in [-1.0, 1.0]:
			part.ink(paints[1], 0.6)
			part.tri(Vector3(0, 0.7, 0), Vector3(0, 1.0, 0), Vector3(s * 0.13, 0.72, 0))
			part.ink(paints[3], 0.3)
			part.quad(Vector3(0, 0.04, 0), Vector3(s * 0.12, 0.0, 0), Vector3(s * 0.13, 0.17, 0), Vector3(0, 0.29, 0))
			part.ink(paints[4], 0.3, 0.2)
			part.quad(Vector3(s * 0.075, 0.018, 0), Vector3(s * 0.15, -0.02, 0), Vector3(s * 0.15, 0.16, 0), Vector3(s * 0.08, 0.21, 0))
		p.add(part, Transform3D(Basis(Vector3.UP, PI * 0.5 * float(turn)), Vector3.ZERO))
	return p


## The great bow of light, belly towards +Y, 2 across, its grip at the origin (string drawn back).
static func bow(c: Array) -> Mesh:
	return P.keep("a_bow|%s" % c.hash(), func() -> Mesh:
		var k := P.Ink.new()
		k.stroke(PackedVector2Array([Vector2(-1.0, -0.42), Vector2(-0.5, -0.62), Vector2(0.0, -0.82), Vector2(0.5, -0.62), Vector2(1.0, -0.42)]), 0.03, c[4], 0.5, 1.0)
		for s in [-1.0, 1.0]:
			var limb := PackedVector2Array()
			for i in 17:
				var t := float(i) / 16.0
				limb.append(Vector2(s * (0.02 + 1.02 * t - 0.08 * t * t), 0.1 * sin(t * PI) * (1.0 - t) - 0.62 * pow(t, 1.7) + 0.26 * pow(t, 7.0)))
			for layer in [[0.24, c[0]], [0.18, c[2]], [0.1, c[3]], [0.035, c[4]]]:
				k.stroke(limb, layer[0], layer[1], 0.3, 0.4)
			var feather := P.pts([0.0, 0.0, 0.16, 0.1, 0.2, 0.34, 0.06, 0.22])
			for i in 3:
				var q := P.moved(feather, limb[5 + i * 3], 0.9 - 0.18 * float(i), -s * (0.5 + 0.35 * float(i)) if s > 0 else 0.5 + 0.35 * float(i) + 0.6)
				k.fill(P.fat(q, 0.02), c[0])
				k.fill(q, c[3])
		k.dot(Vector2(0, 0.0), Vector2(0.13, 0.15), c[0], 14)
		k.dot(Vector2(0, 0.0), Vector2(0.095, 0.11), c[4], 14)
		return k.done())


## The archer's wind-up: the great bow opens before him, its arrow nocked, wind running into the point.
static func draw(c: A.Cast, r: K, seconds: float, pal: Array, kind: String, size := 1.35, arrows := 1, spread := 0.16) -> void:
	if not r:
		return
	var at := Vector3(0, 1.45, 0.6)
	var tilt := Vector3(PI / 2 - 0.5, 0, 0)
	P.card(r, bow(pal), at, size, 0.0, seconds + 0.02, {"near": 0.0}, {"grow": seconds * 0.55, "from": 0.25, "fout": 0.02, "priority": 1}, tilt)
	var ahead := Vector3(0, sin(0.5) * 0.6, 1).normalized()
	for i in arrows:
		var a := (float(i) - float(arrows - 1) * 0.5) * spread
		var way := ahead.rotated(Vector3.UP, a)
		P.thing(r, arrow(kind), at - way * size * 0.55, size * 1.7, A.along(way), 0.0, seconds + 0.02, {}, {"travel": -way * 0.3, "tw": Vector2(0, seconds), "grow": seconds * 0.4, "from": 0.3, "fout": 0.02, "priority": 2})
	P.gather(r, at + ahead * size * 0.9, 1.5, pal, 0.0, seconds, c.n(3, 6, 9), 0.2)


## The volley for a rain: arrows leap from the bow into the sky at the release, on their own root.
static func skyward(parent: Node3D, skill: Dictionary, origin: Vector3, center: Vector3, pal: Array, kind: String, n := 3) -> void:
	var c := A.cast(parent, skill, origin, 0.7, null, false)
	var r := root(c, origin, center, 0.6, "Volley")
	if not r:
		return
	for i in n:
		var a := (float(i) - float(n - 1) * 0.5) * 0.24
		var way := Vector3(sin(a), 1.5, 0.75).normalized()
		var from := Vector3(sin(a) * 0.5, 1.4, 0.5)
		P.thing(r, arrow(kind), from, 2.3, A.along(way), 0.0, 0.34, {}, {"travel": way * 9.0, "tw": Vector2(0, 0.32), "ease": 1, "fout": 0.05, "priority": 2})
		P.card(r, P.trail(pal, 1.0), from, Vector3(0.5, 7.5, 0.5), 0.0, 0.5, {"sweep": 0.3, "tail": 0.9}, {"fout": 0.12}, A.along(way))
	P.card(r, P.ring(pal, 0.1, 9, 0.24, 0.3, false), Vector3(0, 1.9, 0.6), 1.3, 0.0, 0.32, {}, {"grow": 0.2, "from": 0.25, "travel": Vector3(0, 0.9, 0.4), "fout": 0.16}, Vector3(0.45, 0, 0))


## Clouds rolling together [param high] over the ground until the shower has fallen.
static func clouds(r: K, radius: float, high: float, pal: Array, seconds: float, n: int) -> void:
	if not r or n <= 0:
		return
	var xf := []
	var data := []
	for i in n:
		var a := TAU * float(i) / float(n)
		var far := radius * (0.25 + 0.5 * K.rand(float(i) * 2.1))
		xf.append(K.card(Vector3(sin(a) * far, high + 0.5 * K.rand(float(i)), cos(a) * far * 0.6), 1.25 * (0.8 + 0.6 * K.rand(float(i) * 3.0))))
		data.append(Color(0.1 * K.rand(float(i) * 1.3), K.rand(float(i) * 4.0), 0, 0))
	P.many(r, P.puff(pal), xf, data, 0.0, seconds, {"face": 2, "pop": 0.18, "shrink": 0.3, "scatter": 0.2})


## The string let go: a ring of wind off the bow and splinters forward.
static func loose(c: A.Cast, r: K, pal: Array, big := 1.0) -> void:
	if not r:
		return
	P.card(r, P.ring(pal, 0.1, 9, 0.24, 0.3, false), Vector3(0, 1.15, 0.95), 1.0 * big, 0.0, 0.32, {"roll": 3.0}, {"grow": 0.2, "from": 0.25, "travel": Vector3(0, 0.1, 0.9), "fout": 0.16}, Vector3(PI / 2, 0, 0))
	P.sparks(r, Vector3(0, 1.2, 0.9), 0.26 * big, pal, 0.0, c.n(0, 5, 8), 8.0, Vector3(0, 0.1, 1), 0.45)


## An arrow's flight: the solid arrow and a tapering trail; returns [root, trail root, path].
static func shot(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size: float, kind: String, pal: Array, long := 2.3, trail := 0.55) -> Array:
	var c := A.cast(parent, skill, from, seconds + 0.5, null, false)
	var made := P.fly(c, arrow(kind), from, to, seconds, long * size, {}, pal, trail)
	return made + [c]


## A swirl of wind and feathers where an arrow struck.
static func gust(c: A.Cast, r: K, at: Vector3, size: float, pal: Array, feathers: Array, start := 0.0) -> void:
	if not r:
		return
	P.card(r, P.coil(pal, 0.5, 1.0, 1.2, 0.16, 2), at + Vector3.DOWN * size * 0.6, Vector3(size * 0.75, size * 1.3, size * 0.75), start, 0.5, {"sweep": 0.14, "tail": 2.4}, {"spin": Vector3(0, 13, 0), "fout": 0.16})
	plumage(r, at, size, feathers, start, c.n(0, 4, 7))


## Feathers (or leaves) blown out of [param at] and drifting down.
static func plumage(r: K, at: Vector3, size: float, pal: Array, start: float, n: int, leaf := false, life := 0.8) -> void:
	if not r or n <= 0:
		return
	var xf := []
	var data := []
	for i in n:
		var s := float(i) * 1.73 + size
		var a := TAU * float(i) / float(n) + K.rand(s)
		var out := Vector3(sin(a), 0.5 + 0.6 * K.rand(s + 2.0), cos(a)).normalized()
		xf.append(K.card(at + out * size * 0.2, 0.42 * (0.75 + 0.5 * K.rand(s + 1.0)), out))
		data.append(Color(0.04 * K.rand(s + 3.0), K.rand(s + 4.0), 0, 0))
	P.many(r, P.feather(pal, leaf), xf, data, start, life, {"face": 2, "burst": 3.2 * size, "gravity": 1.6, "sway": 0.4, "roll": 3.0, "scatter": 1.0, "pop": 0.05, "shrink": 0.35, "near": 0.4}, {"priority": 2})


## A thorned vine standing on the origin, curling over at the top, 1 tall.
static func vine(flower := false) -> Mesh:
	return P.solid("a_vine%s" % flower, func() -> Variant:
		var p := P.MK.Part.new()
		var line := []
		for i in 10:
			var t := float(i) / 9.0
			line.append(Vector3(0.1 * sin(t * 5.0), t * 1.02 - 0.12 - maxf(0.0, t - 0.75) * 1.3, 0.34 * t * t - maxf(0.0, t - 0.8) * 0.5))
		for i in 9:
			var w := lerpf(0.085, 0.018, float(i) / 9.0)
			p.ink(Color("2f9a3a").lerp(Color("9be04a"), float(i) / 9.0), 0.3)
			p.tube(line[i], line[i + 1], w, lerpf(0.085, 0.018, float(i + 1) / 9.0), 6, 1.0, false)
			if i % 2 == 1 and i < 8:
				var side := Vector3(1 if i % 4 == 1 else -1, 0.35, 0.1).normalized()
				p.ink(Color("fff2b0"), 0.3)
				p.tube(line[i], (line[i] as Vector3) + side * 0.17, 0.035, 0.0, 4, 1.0, false)
		p.ink(Color("5fd043"), 0.4)
		for i in [3, 6]:
			var side := Vector3(1 if i == 3 else -1, 0.2, 0.4)
			p.quad(line[i], (line[i] as Vector3) + side * 0.16 + Vector3(0, 0.07, 0), (line[i] as Vector3) + side * 0.34, (line[i] as Vector3) + side * 0.16 + Vector3(0, -0.07, 0.05))
		if flower:
			for q in 5:
				var a := TAU * float(q) / 5.0
				var d := Vector3(cos(a), sin(a), 0.25)
				var side := Vector3(-sin(a), cos(a), 0)
				p.ink(Color("ff6aa8") if q % 2 == 0 else Color("ff90c0"), 0.5)
				p.quad(line[5], (line[5] as Vector3) + d * 0.1 + side * 0.07, (line[5] as Vector3) + d * 0.2, (line[5] as Vector3) + d * 0.1 - side * 0.07)
			p.ink(Color("ffe45a"), 0.5, 0.5)
			p.ball((line[5] as Vector3) + Vector3(0, 0, 0.05), Vector3.ONE * 0.05, 6, 3)
		return p)


## Vines springing up on [param spots], leaning in towards [param mid] ([param lean] < 0) or out.
static func vines(r: K, spots: Array, mid: Vector3, size: float, start: float, seconds: float, inward := true, flower := false, spread := 0.08) -> void:
	if not r:
		return
	var xf := []
	var data := []
	for i in spots.size():
		var out: Vector3 = (spots[i] as Vector3) - mid
		var a := atan2(out.x, out.z) + (PI if inward else 0.0)
		xf.append(Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * size * (0.8 + 0.45 * K.rand(float(i) * 1.7))), spots[i]))
		data.append(Color(spread * K.rand(float(i) * 2.9), 0, 0, 0))
	P.things(r, vine(flower), xf, data, start, seconds, {"motion": 2, "hold": seconds - spread - 0.35})


## Bolts falling on [param spots] ([param tall] high), one after another from [param start].
static func bolts(r: K, pal: Array, spots: Array, start: float, span: float, tall: float) -> void:
	for i in spots.size():
		P.card(r, P.bolt(pal, i % 3, 2), spots[i], Vector3(tall * 0.9, tall, tall * 0.9), start + span * float(i) / float(spots.size()), 0.26, {"face": 1, "sweep": 0.04}, {"fout": 0.12, "priority": 2})


## The wolverine's head, front on, radius about 1.
static func beast(c: Array) -> Mesh:
	return P.keep("a_beast|%s" % c.hash(), func() -> Mesh:
		var k := P.Ink.new()
		var ink: Color = c[0]
		k.mane(Vector2(0, -0.05), 11, 0.7, 1.05, ink, 0.4, 0.1)
		k.mane(Vector2(0, -0.05), 11, 0.67, 0.98, c[1], 0.4, 0.1)
		for s in [-1.0, 1.0]:
			var ear := P.mirror([0.0, 0.0, 0.2, 0.0, 0.0, 0.5])
			k.fill(P.fat(P.moved(ear, Vector2(s * 0.42, 0.42), 1.0, -s * 0.4), 0.05), ink)
			k.fill(P.moved(ear, Vector2(s * 0.42, 0.42), 1.0, -s * 0.4), c[1])
			k.fill(P.moved(ear, Vector2(s * 0.42, 0.46), 0.6, -s * 0.4), c[3])
		var head := P.mirror([0.0, -0.72, 0.17, -0.66, 0.3, -0.38, 0.56, -0.18, 0.6, 0.12, 0.46, 0.42, 0.2, 0.56, 0.0, 0.54])
		k.inked(head, ink, 0.05, c[1])
		# The pale stripes from brow to cheek.
		for s in [-1.0, 1.0]:
			var cheek := P.pts([s * 0.12, 0.44, s * 0.4, 0.34, s * 0.52, 0.06, s * 0.46, -0.18, s * 0.26, -0.32, s * 0.2, -0.02])
			if s > 0: cheek.reverse()
			k.fill(cheek, c[3])
		k.fill(P.mirror([0.0, -0.66, 0.13, -0.6, 0.2, -0.4, 0.2, -0.22, 0.0, -0.18]), ink)
		k.fill(P.mirror([0.0, -0.61, 0.1, -0.56, 0.15, -0.4, 0.0, -0.32]), Color("e83a50"))
		for s in [-1.0, 1.0]:
			k.dot(Vector2(s * 0.11, -0.2), Vector2(0.15, 0.11), ink)
			k.dot(Vector2(s * 0.11, -0.19), Vector2(0.125, 0.085), c[4])
			for q in [[0.15, -0.26, -0.44, 0.045], [0.1, -0.6, -0.48, 0.035]]:
				var tooth := P.pts([s * q[0] - q[3], q[1], s * q[0] + q[3], q[1], s * q[0], q[2]])
				if q[2] < q[1]: tooth.reverse()
				k.fill(tooth, Color("fffdf0"))
			var eye := P.pts([s * 0.12, 0.04, s * 0.38, 0.14, s * 0.32, 0.26, s * 0.14, 0.16])
			if s < 0: eye.reverse()
			k.fill(P.fat(eye, 0.04), ink)
			k.fill(eye, Color("ffe84a"))
			k.dot(Vector2(s * 0.23, 0.14), Vector2(0.028, 0.055), ink, 8)
		k.fill(P.mirror([0.0, -0.2, 0.09, -0.1, 0.07, -0.02, 0.0, -0.01]), ink)
		return k.done())


## The emerald dragon's head, muzzle along +Y.
static func dragon() -> Mesh:
	return P.solid("a_dragon", func() -> Variant: return B.dragon_head(Color("22d488"), Color("ffe89a"), Color("ffd24a"), Color("ff5a3a")), Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO))


## The basic attack: a slim wind arrow with a short trail and a tiny star where it lands (drawn at
## [param seconds], when the hit lands).
static func basic(parent: Node3D, from: Vector3, to: Vector3, seconds: float) -> void:
	var c := A.cast(parent, {"id": "basic"}, from, 0.0, null, false)
	var made := P.fly(c, arrow("wind"), from, to, seconds, 1.7, {}, WIND, 0.32)
	var t: K = made[1]
	if t:
		var path: Vector3 = made[2]
		P.card(t, P.hit_star(WIND), path, 0.55, seconds, 0.2, {"face": 2, "pop": 0.05, "shrink": 0.6, "life": 0.2, "near": 0.6}, {"priority": 3, "fout": 0.03})
		P.sparks(t, path, 0.2, WIND, seconds, c.n(0, 3, 5), 5.0)
