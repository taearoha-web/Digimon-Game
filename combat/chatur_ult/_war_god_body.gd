extends RefCounted
## The body of the Lancer's four-armed war god (_war_god.gd): one figure in golden plate and
## blue enamel, seven metres to the tip of its crest, sculpted here in code once and kept.
##
## One mesh: every plate, both pairs of arms and the four spears (fire, ice, lightning,
## light). Each point belongs to a bone (CUSTOM0: bone, second bone, the second's share,
## how far it sways in the wind) and to a piece of the armour (CUSTOM1: the piece's middle,
## its chance number: the armour closes and breaks up piece by piece). COLOR.rgb is its
## paint, COLOR.a its shade in the crevices, UV2 = (what it is made of, its glow or print).
## shaders/war_god.gdshader paints it, war_god_ink draws its outline, war_god_flare the
## elements that burn round the spear heads (flare_mesh).
##
## It stands at rest on y = 0 facing +Z, arms and legs straight down, each spear lying in
## its fist along +Z. The right hand is at -X.

## The bones. An arm is four of them: its shoulder plate, upper arm, forearm, hand (and spear).
const HIPS := 0
const CHEST := 1
const HEAD := 2
const ARM := 3
const LEG := 19
const BONES := 25
## The arms in order: front right (fire), front left (ice), back right (lightning), back left (light).
const SHOULDERS := [Vector3(-1.2, 4.62, 0.16), Vector3(1.2, 4.62, 0.16), Vector3(-0.98, 4.98, -0.46), Vector3(0.98, 4.98, -0.46)]
const WAIST := Vector3(0, 3.3, 0)
const NECK := Vector3(0, 5.12, 0.02)
const UPPER := 1.16
const FORE := 1.1
const THIGH := 1.32
const SHIN := 1.22
const HIP_X := 0.46
const HIP_Y := 2.86
const ANKLE_Y := HIP_Y - THIGH - SHIN
## The spear in the fist: where its middle passes the hand, its butt, the root of its head, its point.
const GRIP := Vector3(0, -0.2, 0)
const BUTT := -2.3
const NECK_Z := 2.7
const POINT := 4.55

## What a point is made of (UV2.x).
enum {CLOTH, METAL, ENAMEL, FACE, FIRE, ICE, BOLT, SUN, GEM, SUIT}

const GOLD := Color("ffd23a")
const PALE := Color("ffe48a")
const DEEP := Color("e6a428")
const LAPIS := Color("2358e0")
const NAVY := Color("152f86")
const DARK := Color("33284e")
const IVORY := Color("fff0d8")
const CRIMSON := Color("e0213f")
const WINE := Color("a8123a")
const RUBY := Color("ff4058")
const AZURE := Color("5fd0ff")

static var _meshes := {}


## The figure. [param fine] false: fewer sides and no small ornament (low quality, a crowd).
static func mesh(fine := true) -> ArrayMesh:
	var key := "body_%s" % fine
	if not _meshes.has(key):
		var k := Clay.new()
		k.dice.seed = 1911
		k.fine = fine
		_torso(k)
		_hips(k)
		_head(k)
		for arm in 4:
			_arm(k, arm)
		for leg in 2:
			_leg(k, leg)
		_meshes[key] = k.mesh()
	return _meshes[key]


static func warm(slicer: SceneTree = null) -> void:
	mesh(true)
	await FrameSlicer.pace(slicer)
	mesh(false)
	await FrameSlicer.pace(slicer)
	flare_mesh()
	await FrameSlicer.pace(slicer)


# ---------------------------------------------------------------------------
# Torso
# ---------------------------------------------------------------------------
static func _torso(k: Clay) -> void:
	var sides := 20 if k.fine else 12
	k.on(CHEST)
	# The suit under the plates, the belly's lames.
	k.begin()
	k.use(DARK, SUIT)
	k.loft([_ring(3.2, 0.56, 0.42, 0.42, sides), _ring(3.6, 0.6, 0.46, 0.44, sides), _ring(4.0, 0.8, 0.56, 0.5, sides)])
	for i in 3:
		k.begin()
		var y := 3.36 + 0.2 * i
		var r := 0.635 + 0.065 * i
		k.use(LAPIS if i != 1 else GOLD, ENAMEL if i != 1 else METAL)
		k.loft([_ring(y - 0.03, r - 0.03, r * 0.78, r * 0.74, sides), _ring(y + 0.02, r + 0.03, r * 0.82, r * 0.78, sides), _ring(y + 0.15, r + 0.05, r * 0.84, r * 0.8, sides), _ring(y + 0.2, r, r * 0.78, r * 0.75, sides)])
		k.use(PALE, METAL)
		k.hoop(y + 0.0, r + 0.035, r * 0.825, r * 0.785, 0.028, sides)
	# The cuirass: broad in the chest, tapering hard to the waist.
	k.begin()
	k.use(GOLD, METAL)
	k.loft([_ring(3.86, 0.8, 0.6, 0.55, sides), _ring(3.92, 0.88, 0.67, 0.6, sides), _ring(4.2, 1.02, 0.76, 0.66, sides), _ring(4.55, 1.14, 0.8, 0.68, sides),
			_ring(4.84, 1.08, 0.72, 0.64, sides), _ring(5.02, 0.82, 0.56, 0.54, sides), _ring(5.12, 0.45, 0.4, 0.42, sides)])
	k.use(PALE, METAL)
	k.hoop(3.88, 0.88, 0.67, 0.6, 0.045, sides)
	# The breast plates over it, edged in pale gold, and the back's.
	for s: float in [-1.0, 1.0]:
		k.begin()
		k.use(GOLD, METAL)
		k.ball(Vector3(s * 0.47, 4.5, 0.44), Vector3(0.55, 0.38, 0.4), 12 if k.fine else 8, 7 if k.fine else 5, Vector3(0.12, s * 0.42, s * 0.12))
		k.use(PALE, METAL)
		k.tube([Vector3(s * 0.1, 4.2, 0.79), Vector3(s * 0.42, 4.1, 0.8), Vector3(s * 0.82, 4.22, 0.62), Vector3(s * 1.02, 4.46, 0.36)], [0.02, 0.045, 0.045, 0.02], 5)
		if k.fine:
			k.plate([Vector3(s * 0.12, 4.02, 0.74), Vector3(s * 0.36, 3.98, 0.73), Vector3(s * 0.62, 4.08, 0.62), Vector3(s * 0.8, 4.3, 0.56)], Vector3(s * 0.4, -0.2, 1), [0.03, 0.09, 0.07, 0.0], 0.02, PALE, METAL, PALE)
		# Enamel flames across the breast and down the flanks.
		k.begin()
		k.plate([Vector3(s * 0.2, 4.36, 0.87), Vector3(s * 0.5, 4.44, 0.86), Vector3(s * 0.8, 4.66, 0.7), Vector3(s * 0.98, 4.94, 0.42)], Vector3(s * 0.35, 0.2, 1), [0.03, 0.17, 0.15, 0.0], 0.035, LAPIS, ENAMEL, PALE, 5)
		k.plate([Vector3(s * 0.98, 4.5, 0.32), Vector3(s * 0.98, 4.22, 0.36), Vector3(s * 0.84, 3.92, 0.36)], Vector3(s * 1.0, 0, 0.6), [0.05, 0.2, 0.0], 0.035, LAPIS, ENAMEL, PALE, 4)
		# Shoulder blades: enamel panels in gold frames.
		k.begin()
		k.plate([Vector3(s * 0.42, 4.98, -0.56), Vector3(s * 0.5, 4.6, -0.71), Vector3(s * 0.4, 4.2, -0.68), Vector3(s * 0.2, 3.84, -0.6)], Vector3(s * 0.35, 0.1, -1), [0.2, 0.36, 0.26, 0.0], 0.06, LAPIS, ENAMEL, PALE)
	# The spine: a row of flame-shaped scales.
	for i in (5 if k.fine else 3):
		k.begin()
		var y := 4.95 - 0.27 * i * (1.0 if k.fine else 1.7)
		k.plate([Vector3(0, y, -0.64), Vector3(0, y + 0.1, -0.78), Vector3(0, y + 0.32, -0.92)], Vector3(0, 0.6, -0.8), [0.12, 0.14, 0.0], 0.025, GOLD, METAL, PALE)
	# The collar: a wide enamel band, a ring of petals hanging from it.
	k.begin()
	k.use(LAPIS, ENAMEL)
	k.loft([_ring(5.2, 0.42, 0.4, 0.42, sides), _ring(5.16, 0.6, 0.52, 0.52, sides, 0.02), _ring(5.0, 0.92, 0.7, 0.66, sides, 0.02), _ring(4.93, 0.98, 0.74, 0.69, sides, 0.02)])
	k.use(PALE, METAL)
	k.hoop(5.2, 0.45, 0.43, 0.45, 0.05, sides)
	k.hoop(4.95, 0.99, 0.75, 0.7, 0.05, sides, 0.02)
	var petals := 16 if k.fine else 10
	for i in petals:
		var a := TAU * (i + 0.5) / petals
		var out := Vector3(cos(a), 0, sin(a))
		if absf(out.x) > 0.86:
			continue
		k.begin()
		var at := Vector3(out.x * 0.97, 4.95, out.z * (0.73 if out.z > 0.0 else 0.69) + 0.02)
		var fall := 0.34 if out.z > 0.0 else 0.26
		k.plate([at, at + out * 0.07 + Vector3(0, -fall * 0.5, 0), at + out * 0.04 + Vector3(0, -fall, 0)], out + Vector3(0, 0.25, 0), [0.1, 0.13, 0.0], 0.03, LAPIS if i % 2 == 0 else CRIMSON, ENAMEL, PALE)
	# The sun on its breast: rays, a ring, a stone that glows.
	k.begin()
	var heart := Vector3(0, 4.42, 0.86)
	for i in 8:
		var a := TAU * i / 8.0
		var d := Vector3(cos(a), sin(a), 0)
		k.plate([heart + d * 0.12, heart + d * 0.26, heart + d * (0.5 if i % 2 == 0 else 0.36) + Vector3(0, 0, -0.1)], Vector3(0, 0, 1), [0.06, 0.09, 0.0], 0.02, GOLD, METAL, PALE, 2)
	k.use(PALE, METAL)
	k.ball(heart, Vector3(0.21, 0.21, 0.1), 12, 5)
	k.use(AZURE, GEM)
	k.ball(heart + Vector3(0, 0, 0.06), Vector3(0.14, 0.14, 0.1), 10, 6)


# ---------------------------------------------------------------------------
# Hips: the belt, the skirt of plates, the sashes
# ---------------------------------------------------------------------------
static func _hips(k: Clay) -> void:
	var sides := 18 if k.fine else 12
	k.on(HIPS)
	k.begin()
	k.use(DARK, SUIT)
	k.loft([_ring(3.3, 0.55, 0.42, 0.42, sides), _ring(3.0, 0.62, 0.48, 0.48, sides), _ring(2.7, 0.6, 0.46, 0.46, sides), _ring(2.45, 0.36, 0.3, 0.3, sides)])
	k.begin()
	k.use(GOLD, METAL)
	k.loft([_ring(3.3, 0.62, 0.5, 0.48, sides), _ring(3.24, 0.74, 0.6, 0.58, sides), _ring(3.06, 0.78, 0.63, 0.61, sides), _ring(2.96, 0.7, 0.56, 0.54, sides)])
	k.use(CRIMSON, ENAMEL)
	k.hoop(3.15, 0.755, 0.61, 0.59, 0.065, sides)
	k.use(PALE, METAL)
	k.hoop(3.27, 0.72, 0.585, 0.565, 0.035, sides)
	k.hoop(3.03, 0.77, 0.625, 0.6, 0.035, sides)
	# The buckle.
	k.begin()
	k.plate([Vector3(0, 3.42, 0.6), Vector3(0, 3.2, 0.7), Vector3(0, 2.95, 0.72), Vector3(0, 2.66, 0.68)], Vector3(0, 0, 1), [0.0, 0.25, 0.24, 0.0], 0.05, GOLD, METAL, PALE)
	k.use(RUBY, GEM)
	k.ball(Vector3(0, 3.1, 0.75), Vector3(0.13, 0.15, 0.09), 10, 6)
	# The skirt: pointed plates of enamel, the lower row under the upper one. The side ones
	# go half the way with their thigh.
	var rows := [[8, 0.0, 0.98, 0.34, 0.74], [8, 0.5, 1.28, 0.36, 0.66]] if k.fine else [[8, 0.0, 1.15, 0.38, 0.72]]
	for r in rows.size():
		var row: Array = rows[r]
		for i in int(row[0]):
			var a := TAU * (i + float(row[1])) / float(row[0]) + PI * 0.5
			var out := Vector3(cos(a), 0, sin(a))
			var middle := absf(out.x) < 0.2
			if middle and r == 0:
				continue # The cloth hangs there.
			k.begin()
			k.on(HIPS, LEG + (0 if out.x < 0.0 else 3), 0.42 if absf(out.x) > 0.3 else 0.2)
			var root := Vector3(out.x * float(row[4]), 3.02, out.z * float(row[4]) * 0.82)
			var long := float(row[2])
			var flare := 0.3 + 0.14 * absf(out.x)
			k.plate([root, root + out * flare * 0.55 + Vector3(0, -long * 0.4, 0), root + out * flare + Vector3(0, -long * 0.75, 0), root + out * flare * 1.15 + Vector3(0, -long, 0)],
					out + Vector3(0, 0.25, 0), [float(row[3]) * 0.78, float(row[3]), float(row[3]) * 0.8, 0.0], 0.06, LAPIS if r == 0 else NAVY, ENAMEL, PALE if r == 0 else GOLD, 5)
	k.on(HIPS)
	# The hanging cloth before and behind, and the two long sashes the wind carries.
	for z: float in [1.0, -1.0]:
		k.begin()
		k.sway = 0.16
		k.plate([Vector3(0, 3.0, z * 0.62), Vector3(0, 2.45, z * 0.82), Vector3(0, 1.75, z * 0.94), Vector3(0, 1.15, z * 0.9)], Vector3(0, 0.1, z), [0.25, 0.32, 0.36, 0.0], 0.07, CRIMSON, CLOTH, PALE, 7)
		k.sway = 0.0
	for s: float in [-1.0, 1.0]:
		k.begin()
		k.sway = 0.75
		k.plate([Vector3(s * 0.38, 3.12, -0.5), Vector3(s * 0.66, 2.66, -0.95), Vector3(s * 0.92, 1.9, -1.35), Vector3(s * 1.02, 1.2, -1.95), Vector3(s * 1.3, 0.75, -2.7)], Vector3(s * 0.5, 0.55, -0.7), [0.13, 0.2, 0.24, 0.22, 0.0], 0.05, CRIMSON, CLOTH, PALE, 12)
		k.sway = 0.0
		# The knot they hang from.
		k.use(PALE, METAL)
		k.ball(Vector3(s * 0.38, 3.12, -0.58), Vector3(0.12, 0.12, 0.1), 8, 5)


# ---------------------------------------------------------------------------
# Head: the mask, the helm, its crest and plume
# ---------------------------------------------------------------------------
static func _head(k: Clay) -> void:
	k.on(HEAD)
	k.xf = Transform3D(Basis.IDENTITY, NECK)
	var fine := k.fine
	k.begin()
	k.use(DARK, SUIT)
	k.tube([Vector3(0, -0.1, -0.02), Vector3(0, 0.22, 0.0)], [0.29, 0.25], 10)
	k.use(PALE, METAL)
	for i in 2:
		k.hoop(0.05 + 0.1 * i, 0.3 - 0.02 * i, 0.3 - 0.02 * i, 0.3, 0.035, 10)
	# The face, its features painted by the shader (UV: -1..1 across and up).
	k.begin()
	k.use(IVORY, FACE)
	var c := Vector3(0, 0.56, 0.1)
	var r := Vector3(0.4, 0.5, 0.42)
	var rows := 14 if fine else 9
	var cols := 14 if fine else 9
	var base := k.v.size()
	for i in rows + 1:
		var y := lerpf(-1.0, 1.0, float(i) / rows)
		for j in cols + 1:
			var a := lerpf(-1.25, 1.25, float(j) / cols)
			var ring := sqrt(maxf(1.0 - y * y, 0.0))
			# A chin narrower than the brow, a straight nose, a hint of cheek.
			var narrow := 1.0 - 0.22 * smoothstep(-0.1, -1.0, y)
			var p := Vector3(sin(a) * ring * narrow, y, cos(a) * ring)
			var nose := exp(-pow(p.x / 0.13, 2.0)) * smoothstep(0.3, 0.05, y) * smoothstep(-0.34, -0.16, y)
			p.z += nose * 0.16
			p.z -= 0.07 * exp(-pow((absf(p.x) - 0.4) / 0.2, 2.0) - pow((y - 0.16) / 0.16, 2.0))
			k.pt(c + p * r, (p / r).normalized(), Vector2(p.x, y), 1.0)
	for i in rows:
		for j in cols:
			var q := base + i * (cols + 1) + j
			k.tri(q, q + 1, q + cols + 2)
			k.tri(q, q + cols + 2, q + cols + 1)
	# The helm: a shell open round the face, down to the cheeks and the nape.
	k.begin()
	k.use(GOLD, METAL)
	var shell := Vector3(0.52, 0.6, 0.56)
	var hc := Vector3(0, 0.58, 0.04)
	var hr := 11 if fine else 8
	var hs := 20 if fine else 14
	base = k.v.size()
	var lip := [[], []]
	for i in hr + 1:
		var th := lerpf(0.02, 0.8, float(i) / hr) * PI
		var y := cos(th)
		# How far the face opens on each side of the front.
		var gap := 0.0
		if y < 0.62:
			gap = 0.98 * smoothstep(0.62, 0.3, y) * (1.0 - 0.32 * smoothstep(0.0, -0.75, y))
		for j in hs + 1:
			var a := lerpf(gap, TAU - gap, float(j) / hs)
			var p := Vector3(sin(a) * sin(th), y, cos(a) * sin(th))
			var flare := 1.0 + 0.16 * smoothstep(-0.45, -0.85, y)
			k.pt(hc + Vector3(p.x * flare, p.y, p.z * flare) * shell, (p / shell).normalized(), Vector2(a, y), 1.0)
		if gap > 0.0:
			for s in 2:
				var a := gap if s == 0 else TAU - gap
				var flare := 1.0 + 0.16 * smoothstep(-0.45, -0.85, y)
				(lip[s] as Array).append(hc + Vector3(sin(a) * sin(th) * flare, y, cos(a) * sin(th) * flare) * shell * 1.02)
	for i in hr:
		for j in hs:
			var q := base + i * (hs + 1) + j
			k.tri(q, q + 1, q + hs + 2)
			k.tri(q, q + hs + 2, q + hs + 1)
	k.use(PALE, METAL)
	for s in 2:
		var edge: Array = lip[s]
		k.tube(edge, [0.045], 5)
	# The enamel band round the brow, a stone at its middle.
	k.begin()
	k.use(LAPIS, ENAMEL)
	var brow := []
	for j in 21:
		var a := lerpf(-2.5, 2.5, j / 20.0)
		brow.append(hc + Vector3(sin(a) * 0.525, 0.24 - 0.05 * cos(a) + 0.07 * exp(-a * a * 6.0), cos(a) * 0.565))
	k.tube(brow, [0.07], 6)
	k.use(RUBY, GEM)
	k.ball(hc + Vector3(0, 0.3, 0.57), Vector3(0.075, 0.1, 0.06), 8, 6)
	# The crown of flames over the brow: the middle one stands tallest.
	for i in (7 if fine else 5):
		var n := 3 if fine else 2
		var a := float(i - n) * (0.36 if fine else 0.5)
		var tall := 0.86 - 0.13 * absf(i - n) * (1.0 if fine else 1.5)
		var out := Vector3(sin(a), 0, cos(a))
		var foot := hc + Vector3(sin(a) * 0.5, 0.26, cos(a) * 0.54)
		k.begin()
		k.plate([foot, foot + Vector3(0, tall * 0.4, 0) + out * 0.1, foot + Vector3(0, tall * 0.75, 0) + out * 0.02, foot + Vector3(0, tall, 0) - out * 0.12], out, [0.1, 0.15, 0.07, 0.0], 0.035,
				LAPIS if (i - n) % 2 == 0 else GOLD, ENAMEL if (i - n) % 2 == 0 else METAL, PALE, 5)
	# The ears' flames, swept up and back.
	for s: float in [-1.0, 1.0]:
		k.begin()
		k.use(PALE, METAL)
		k.ball(hc + Vector3(s * 0.53, -0.04, 0.02), Vector3(0.08, 0.15, 0.15), 8, 6)
		k.use(AZURE, GEM)
		k.ball(hc + Vector3(s * 0.585, -0.04, 0.03), Vector3(0.04, 0.075, 0.075), 6, 5)
		k.plate([hc + Vector3(s * 0.54, 0.02, -0.02), hc + Vector3(s * 0.74, 0.28, -0.12), hc + Vector3(s * 0.84, 0.62, -0.2), hc + Vector3(s * 0.72, 1.02, -0.3)], Vector3(s * 0.55, 0, 1), [0.1, 0.17, 0.12, 0.0], 0.035, GOLD, METAL, PALE, 5)
		k.plate([hc + Vector3(s * 0.55, -0.1, -0.05), hc + Vector3(s * 0.82, -0.02, -0.14), hc + Vector3(s * 1.0, 0.24, -0.24)], Vector3(s * 0.4, 0.2, 1), [0.07, 0.1, 0.0], 0.025, LAPIS, ENAMEL, PALE, 3)
	# The crest: a tall blade of gold down the middle, a plume that streams from it.
	k.begin()
	for s: float in [-1.0, 1.0]:
		k.plate([hc + Vector3(s * 0.03, 0.46, 0.4), hc + Vector3(s * 0.035, 0.98, 0.26), hc + Vector3(s * 0.03, 1.42, -0.1), hc + Vector3(0.0, 1.72, -0.62)], Vector3(s, 0, 0), [0.1, 0.22, 0.2, 0.0], 0.05, LAPIS, ENAMEL, PALE, 6)
	k.use(GOLD, METAL)
	k.tube([hc + Vector3(0, 0.5, 0.36), hc + Vector3(0, 0.63, 0.0), hc + Vector3(0, 0.5, -0.36), hc + Vector3(0, 0.12, -0.56)], [0.07, 0.09, 0.08, 0.05], 7)
	var locks := 9 if fine else 5
	for i in locks:
		var f := float(i) / float(locks - 1)
		k.begin()
		k.sway = 0.34
		k.phase = f * 2.0
		var foot := hc + Vector3(0, lerpf(0.98, 0.2, f), lerpf(0.02, -0.56, f))
		var side := (0.16 if i % 2 == 0 else -0.16) * (0.4 + f)
		k.use(CRIMSON if i % 3 != 1 else WINE, CLOTH)
		k.blade([foot, foot + Vector3(side * 0.5, 0.3 - 0.2 * f, -0.45), foot + Vector3(side * 1.2, -0.1 - 0.3 * f, -1.02), foot + Vector3(side * 1.6, -0.75 - 0.25 * f, -1.36), foot + Vector3(side * 1.4, -1.45 - 0.1 * f, -1.5)],
				Vector3(1, 0.1, 0.0) if i % 2 == 0 else Vector3(0.7, 0.7, 0.2), [0.14, 0.27, 0.25, 0.17, 0.0], 0.07, 6)
	k.phase = 0.0
	k.sway = 0.0
	k.xf = Transform3D.IDENTITY


# ---------------------------------------------------------------------------
# Arms and spears
# ---------------------------------------------------------------------------
static func _arm(k: Clay, arm: int) -> void:
	var s := -1.0 if arm % 2 == 0 else 1.0
	var front := arm < 2
	var b := ARM + arm * 4
	var fine := k.fine
	var sides := 12 if fine else 8
	var at: Vector3 = SHOULDERS[arm]
	var size := 1.0 if front else 0.84
	# The shoulder plate: a dome leaning outwards, lames under it, a flame on its crown.
	k.on(b)
	var lean := Basis(Vector3.BACK, -s * 0.62) * Basis.from_scale(Vector3.ONE * size)
	k.xf = Transform3D(lean, at + Vector3(s * 0.1, 0.06, 0))
	k.begin()
	k.use(GOLD, METAL)
	k.lathe([[0.03, 0.5], [0.24, 0.47], [0.44, 0.36], [0.58, 0.16], [0.63, -0.08]], sides + 4, Vector2(0.94, 1.0))
	k.use(PALE, METAL)
	k.lathe([[0.6, -0.04], [0.68, -0.07], [0.68, -0.13], [0.6, -0.15]], sides + 4, Vector2(0.94, 1.0))
	k.begin()
	k.use(LAPIS, ENAMEL)
	k.lathe([[0.58, -0.1], [0.66, -0.16], [0.68, -0.3], [0.62, -0.34]], sides + 4, Vector2(0.9, 0.96))
	k.use(PALE, METAL)
	k.lathe([[0.62, -0.3], [0.69, -0.32], [0.68, -0.37], [0.6, -0.38]], sides + 4, Vector2(0.9, 0.96))
	k.begin()
	k.use(LAPIS, ENAMEL)
	k.ball(Vector3(0, 0.42, 0), Vector3(0.25, 0.13, 0.25), 10, 5)
	k.use(PALE, METAL)
	k.lathe([[0.22, 0.44], [0.28, 0.46], [0.29, 0.42]], 12)
	k.use(AZURE if front else RUBY, GEM)
	k.ball(Vector3(0, 0.53, 0), Vector3(0.12, 0.08, 0.12), 8, 5)
	for i in ((7 if front else 5) if fine else 0):
		# A lotus opens over it.
		var a := TAU * i / (7.0 if front else 5.0) + 0.3
		var d := Vector3(cos(a), 0, sin(a))
		k.plate([d * 0.27 + Vector3(0, 0.47, 0), d * 0.44 + Vector3(0, 0.385, 0), d * 0.6 + Vector3(0, 0.17, 0), d * 0.66 + Vector3(0, -0.02, 0)], d + Vector3(0, 0.9, 0), [0.08, 0.15, 0.12, 0.0], 0.03, LAPIS if i % 2 == 0 else GOLD, ENAMEL if i % 2 == 0 else METAL, PALE, 3)
	k.xf = Transform3D(Basis.from_scale(Vector3.ONE * size), at)
	# Three flames rise from its outer edge like a wing.
	for i in (3 if fine else 2):
		k.begin()
		var z := (float(i) - (1.0 if fine else 0.5)) * 0.34
		var root := Vector3(s * 0.52, 0.16, z)
		var tall := (0.92 if i == 1 or not fine else 0.66)
		k.plate([root, root + Vector3(s * 0.32, 0.26 * tall, z * 0.2), root + Vector3(s * 0.52, 0.66 * tall, z * 0.45), root + Vector3(s * 0.42, 1.12 * tall, z * 0.7)], Vector3(-s * 0.3, 0.2, 1) if front else Vector3(-s * 0.3, 0.2, -1), [0.14, 0.2, 0.13, 0.0], 0.04, GOLD if i != 1 else LAPIS, METAL if i != 1 else ENAMEL, PALE, 5)
	# The upper arm: the suit, an armlet with its own flame.
	k.on(b + 1)
	k.xf = Transform3D(Basis.IDENTITY, at)
	k.begin()
	k.use(DARK, SUIT)
	var g := 1.0 if front else 0.88
	k.tube([Vector3(0, 0.08, 0), Vector3(0, -0.4, 0), Vector3(0, -0.8, 0), Vector3(0, -UPPER, 0)], [0.27 * g, 0.32 * g, 0.27 * g, 0.22 * g], sides)
	k.begin()
	k.use(GOLD, METAL)
	k.lathe([[0.27 * g, -0.42], [0.35 * g, -0.46], [0.36 * g, -0.7], [0.27 * g, -0.76]], sides)
	k.use(PALE, METAL)
	for y: float in [-0.46, -0.72]:
		k.hoop(y, 0.355 * g, 0.355 * g, 0.355 * g, 0.03, sides)
	k.use(RUBY, GEM)
	k.ball(Vector3(s * 0.35 * g, -0.58, 0), Vector3(0.05, 0.08, 0.08), 6, 5)
	# The forearm: elbow, a flaring vambrace of enamel, a fin along its outer side.
	k.on(b + 2)
	k.xf = Transform3D(Basis.IDENTITY, at + Vector3(0, -UPPER, 0))
	k.begin()
	k.use(GOLD, METAL)
	k.ball(Vector3.ZERO, Vector3(0.27, 0.27, 0.27) * g, sides, 7)
	k.use(PALE, METAL)
	k.plate([Vector3(0, 0.0, -0.22 * g), Vector3(0, 0.06, -0.4 * g), Vector3(0, 0.28, -0.52 * g)], Vector3(0, -0.6, -1), [0.12, 0.13, 0.0], 0.03, GOLD, METAL, PALE, 3)
	k.begin()
	k.use(LAPIS, ENAMEL)
	k.lathe([[0.27 * g, -0.2], [0.33 * g, -0.34], [0.32 * g, -0.55], [0.25 * g, -0.82], [0.22 * g, -0.94]], sides)
	k.use(PALE, METAL)
	k.lathe([[0.25 * g, -0.12], [0.35 * g, -0.15], [0.36 * g, -0.23], [0.3 * g, -0.27]], sides)
	k.lathe([[0.21 * g, -0.86], [0.28 * g, -0.89], [0.29 * g, -0.96], [0.2 * g, -1.0]], sides)
	k.begin()
	k.plate([Vector3(s * 0.24, -0.92, 0), Vector3(s * 0.38, -0.62, 0), Vector3(s * 0.52, -0.2, 0), Vector3(s * 0.44, 0.24, 0)], Vector3(0, 0, 1), [0.06, 0.13, 0.12, 0.0], 0.035, GOLD, METAL, PALE, 5)
	# The hand: a gauntlet closed round the shaft.
	k.on(b + 3)
	k.xf = Transform3D(Basis.IDENTITY, at + Vector3(0, -UPPER - FORE, 0))
	k.begin()
	k.use(GOLD, METAL)
	k.ball(Vector3(-s * 0.02, -0.12, 0), Vector3(0.2, 0.22, 0.24), 10, 6)
	k.use(DEEP, METAL)
	for i in 4:
		k.ball(Vector3(0, -0.27 + 0.01 * absf(i - 1.5), -0.165 + 0.11 * i), Vector3(0.17, 0.12, 0.068), 7, 5)
	k.xf = k.xf * Transform3D(Basis.IDENTITY, GRIP)
	_spear(k, arm)
	k.xf = Transform3D.IDENTITY


## A spear along +Z through the fist: its shaft and its own head.
static func _spear(k: Clay, arm: int) -> void:
	var lacquer: Color = [Color("a81226"), Color("e9f6ff"), Color("4a26b8"), Color("fff3d2")][arm]
	var fine := k.fine
	k.begin()
	k.use(lacquer, ENAMEL, 1.0)
	k.tube([Vector3(0, 0, BUTT + 0.2), Vector3(0, 0, NECK_Z - 0.2)], [0.075, 0.075], 8 if fine else 6)
	k.use(PALE, METAL)
	for z: float in ([-1.9, -0.75, 0.75, 1.9] if fine else [-0.75, 0.75]):
		k.tube([Vector3(0, 0, z - 0.09), Vector3(0, 0, z - 0.05), Vector3(0, 0, z + 0.05), Vector3(0, 0, z + 0.09)], [0.07, 0.12, 0.12, 0.07], 8)
	k.use(GOLD, METAL)
	k.tube([Vector3(0, 0, BUTT), Vector3(0, 0, BUTT + 0.24), Vector3(0, 0, BUTT + 0.36), Vector3(0, 0, BUTT + 0.44)], [0.0, 0.13, 0.12, 0.07], 8)
	# The lotus the head grows from.
	k.tube([Vector3(0, 0, NECK_Z - 0.34), Vector3(0, 0, NECK_Z - 0.2), Vector3(0, 0, NECK_Z - 0.06), Vector3(0, 0, NECK_Z + 0.06)], [0.07, 0.17, 0.13, 0.17], 8)
	match arm:
		0: _fire_head(k)
		1: _ice_head(k)
		2: _bolt_head(k)
		3: _sun_head(k)


## Fire: a wavy blade like a flame, tongues licking out from its foot.
static func _fire_head(k: Clay) -> void:
	k.use(Color.WHITE, FIRE)
	k.begin()
	var way := []
	var wide := []
	var n := 9
	for i in n + 1:
		var t := float(i) / n
		way.append(Vector3(sin(t * 8.6) * 0.1 * (0.4 + t), 0, lerpf(NECK_Z, POINT + 0.12, t)))
		wide.append(0.27 * pow(sin(PI * clampf(t * 0.8 + 0.16, 0.0, 1.0)), 0.8) * (1.0 - pow(t, 3.0)))
	wide[n] = 0.0
	k.blade(way, Vector3.UP, wide, 0.09, n * 2)
	for turn in (2 if k.fine else 1):
		var side := Vector3.RIGHT if turn == 0 else Vector3.UP
		var face := Vector3.UP if turn == 0 else Vector3.RIGHT
		var m := 1.0 if turn == 0 else 0.7
		for s: float in [-1.0, 1.0]:
			k.begin()
			k.blade([side * s * 0.08 + Vector3(0, 0, NECK_Z), side * s * 0.42 * m + Vector3(0, 0, NECK_Z + 0.2), side * s * 0.44 * m + Vector3(0, 0, NECK_Z + 0.55 * m), side * s * 0.62 * m + Vector3(0, 0, NECK_Z + 0.98 * m)], face, [0.08, 0.15, 0.1, 0.0], 0.05, 6)
			k.blade([side * s * 0.06 + Vector3(0, 0, NECK_Z - 0.04), side * s * 0.34 * m + Vector3(0, 0, NECK_Z - 0.12), side * s * 0.58 * m + Vector3(0, 0, NECK_Z + 0.06), side * s * 0.72 * m + Vector3(0, 0, NECK_Z + 0.4 * m)], face, [0.06, 0.11, 0.08, 0.0], 0.04, 5)


## Ice: a tall six-sided crystal, a burst of lesser ones round its foot.
static func _ice_head(k: Clay) -> void:
	k.use(Color.WHITE, ICE)
	k.begin()
	k.crystal(Vector3(0, 0, NECK_Z - 0.05), Vector3(0, 0, POINT + 0.1), 0.23)
	var n := 6 if k.fine else 4
	for i in n:
		var a := TAU * i / n + 0.4
		var out := Vector3(cos(a), sin(a), 0)
		k.begin()
		var long := 0.92 if i % 2 == 0 else 0.62
		k.crystal(out * 0.06 + Vector3(0, 0, NECK_Z), out * 0.5 * (0.7 + 0.45 * long) + Vector3(0, 0, NECK_Z + long), 0.12)
	if k.fine:
		for i in 5:
			var a := TAU * i / 5.0
			var out := Vector3(cos(a), sin(a), 0)
			k.crystal(out * 0.08 + Vector3(0, 0, NECK_Z), out * 0.42 + Vector3(0, 0, NECK_Z - 0.16), 0.07)


## Lightning: a bolt for a blade, a forked prong on each side.
static func _bolt_head(k: Clay) -> void:
	k.use(Color.WHITE, BOLT)
	k.begin()
	k.blade([Vector3(0, 0, NECK_Z), Vector3(0.13, 0, NECK_Z + 0.42), Vector3(-0.12, 0, NECK_Z + 0.56), Vector3(0.1, 0, NECK_Z + 1.02), Vector3(-0.09, 0, NECK_Z + 1.16), Vector3(0.0, 0, POINT + 0.2)], Vector3.UP, [0.15, 0.2, 0.19, 0.16, 0.13, 0.0], 0.08, 0)
	for turn in (2 if k.fine else 1):
		var side := Vector3.RIGHT if turn == 0 else Vector3.UP
		var face := Vector3.UP if turn == 0 else Vector3.RIGHT
		var m := 1.0 if turn == 0 else 0.62
		for s: float in [-1.0, 1.0]:
			k.begin()
			k.blade([side * s * 0.08 + Vector3(0, 0, NECK_Z), side * s * 0.52 * m + Vector3(0, 0, NECK_Z + 0.08), side * s * 0.36 * m + Vector3(0, 0, NECK_Z + 0.32 * m), side * s * 0.66 * m + Vector3(0, 0, NECK_Z + 0.5 * m), side * s * 0.52 * m + Vector3(0, 0, NECK_Z + 1.12 * m)], face, [0.1, 0.12, 0.11, 0.11, 0.0], 0.05, 0)


## Light: a slender leaf through two crossing rings, short rays round them.
static func _sun_head(k: Clay) -> void:
	k.use(Color.WHITE, SUN)
	k.begin()
	k.blade([Vector3(0, 0, NECK_Z), Vector3(0, 0, NECK_Z + 0.55), Vector3(0, 0, NECK_Z + 1.1), Vector3(0, 0, POINT + 0.28)], Vector3.UP, [0.06, 0.13, 0.17, 0.0], 0.09, 8)
	var hub := Vector3(0, 0, NECK_Z + 0.44)
	for turn in (2 if k.fine else 1):
		var x := Vector3.RIGHT if turn == 0 else Vector3.UP
		var r := 0.46 if turn == 0 else 0.36
		k.begin()
		k.use(PALE, METAL)
		var ring := []
		for j in 25:
			var a := TAU * j / 24.0
			ring.append(hub + (x * cos(a) + Vector3.BACK * sin(a)) * r)
		k.tube(ring, [0.05], 5)
		k.use(Color.WHITE, SUN)
		for j in 8:
			var a := TAU * (j + 0.5) / 8.0
			var d := x * cos(a) + Vector3.BACK * sin(a)
			var long := 0.3 if j % 2 == 0 else 0.2
			if absf(cos(a)) < 0.42 and sin(a) < 0.0:
				continue
			k.blade([hub + d * (r + 0.03), hub + d * (r + 0.12), hub + d * (r + long)], x.cross(Vector3.BACK), [0.05, 0.065, 0.0], 0.03, 3)


# ---------------------------------------------------------------------------
# Legs
# ---------------------------------------------------------------------------
static func _leg(k: Clay, leg: int) -> void:
	var s := -1.0 if leg == 0 else 1.0
	var b := LEG + leg * 3
	var fine := k.fine
	var sides := 12 if fine else 8
	var at := Vector3(s * HIP_X, HIP_Y, 0)
	k.on(b)
	k.xf = Transform3D(Basis.IDENTITY, at)
	k.begin()
	k.use(DARK, SUIT)
	k.tube([Vector3(0, 0.05, 0), Vector3(0, -0.5, 0.02), Vector3(0, -THIGH, 0)], [0.4, 0.38, 0.27], sides)
	k.begin()
	k.use(GOLD, METAL)
	k.lathe([[0.36, -0.52], [0.43, -0.58], [0.4, -0.9], [0.34, -1.1], [0.29, -1.14]], sides)
	k.use(PALE, METAL)
	k.hoop(-0.56, 0.42, 0.42, 0.42, 0.04, sides)
	k.on(b + 1)
	k.xf = Transform3D(Basis.IDENTITY, at + Vector3(0, -THIGH, 0))
	k.begin()
	k.use(PALE, METAL)
	k.ball(Vector3(0, 0, 0.06), Vector3(0.31, 0.31, 0.31), sides, 7)
	k.plate([Vector3(0, -0.1, 0.34), Vector3(0, 0.16, 0.46), Vector3(0, 0.36, 0.44), Vector3(0, 0.62, 0.36)], Vector3(0, 0.1, 1), [0.12, 0.2, 0.14, 0.0], 0.04, LAPIS, ENAMEL, PALE, 4)
	k.begin()
	k.use(GOLD, METAL)
	k.lathe([[0.26, -0.16], [0.35, -0.24], [0.38, -0.48], [0.31, -0.82], [0.25, -1.06], [0.3, -1.16]], sides, Vector2(0.95, 1.08))
	k.use(PALE, METAL)
	k.hoop(-0.2, 0.33, 0.36, 0.37, 0.045, sides)
	k.hoop(-1.12, 0.29, 0.31, 0.31, 0.045, sides)
	k.begin()
	k.plate([Vector3(0, -0.24, 0.36), Vector3(0, -0.5, 0.45), Vector3(0, -0.82, 0.39), Vector3(0, -1.08, 0.32)], Vector3(0, 0, 1), [0.14, 0.2, 0.13, 0.0], 0.04, LAPIS, ENAMEL, PALE, 5)
	k.plate([Vector3(s * 0.32, -0.7, -0.04), Vector3(s * 0.44, -0.4, -0.08), Vector3(s * 0.56, 0.0, -0.18)], Vector3(0, 0, 1), [0.08, 0.13, 0.0], 0.03, GOLD, METAL, PALE, 4)
	# The foot: a pointed sole, its toe curled up.
	k.on(b + 2)
	k.xf = Transform3D(Basis.IDENTITY, at + Vector3(0, -THIGH - SHIN, 0))
	k.begin()
	k.use(GOLD, METAL)
	var y := -ANKLE_Y
	var rings := []
	for r: Array in [[-0.42, 0.1, 0.04, 0.16], [-0.34, 0.22, 0.0, 0.34], [-0.05, 0.27, 0.0, 0.42], [0.25, 0.3, 0.0, 0.3], [0.55, 0.27, 0.0, 0.21], [0.8, 0.17, 0.04, 0.2], [1.0, 0.05, 0.2, 0.28]]:
		rings.append(_oval_z(float(r[0]), float(r[1]), y + float(r[2]), y + float(r[3]), sides))
	k.loft(rings, true)
	k.use(PALE, METAL)
	k.plate([Vector3(0, y + 0.4, 0.1), Vector3(0, y + 0.34, 0.36), Vector3(0, y + 0.24, 0.66), Vector3(0, y + 0.42, 1.12)], Vector3(0, 1, 0.3), [0.17, 0.16, 0.1, 0.0], 0.04, LAPIS, ENAMEL, PALE, 4)
	k.xf = Transform3D.IDENTITY


# ---------------------------------------------------------------------------
# The elements round the spear heads: one mesh of cards (war_god_flare)
# ---------------------------------------------------------------------------
## UV across (-1..1) and along (0 the head's foot, 1 past its point), UV2 = (element,
## the card's number). Element 4: a card turned to the camera at a jewel or a spear's heart.
static func flare_mesh() -> ArrayMesh:
	if _meshes.has("flare"):
		return _meshes.flare
	var k := Clay.new()
	for arm in 4:
		k.on(ARM + arm * 4 + 3)
		k.xf = Transform3D(Basis.IDENTITY, (SHOULDERS[arm] as Vector3) + Vector3(0, -UPPER - FORE, 0) + GRIP)
		k.begin()
		var cards := 3
		for i in cards:
			var a := PI * i / cards + 0.3
			var x := Vector3(cos(a), sin(a), 0)
			var wide: float = [0.72, 0.6, 0.72, 0.62][arm]
			var from := NECK_Z - 0.35
			var to: float = [POINT + 0.9, POINT + 0.35, POINT + 0.55, POINT + 0.5][arm]
			k.use(Color.WHITE, arm, float(i))
			var base := k.v.size()
			for j in 7:
				var t := float(j) / 6.0
				for q: float in [-1.0, 1.0]:
					k.pt(x * q * wide + Vector3(0, 0, lerpf(from, to, t)), Vector3.UP, Vector2(q, t), 1.0)
			for j in 6:
				var q := base + j * 2
				k.idx.append_array([q, q + 1, q + 3, q, q + 3, q + 2])
		# Its heart: a flare facing the camera.
		k.use(Color.WHITE, 4, float(arm))
		var hub := Vector3(0, 0, [NECK_Z + 0.7, NECK_Z + 0.8, NECK_Z + 0.6, NECK_Z + 0.44][arm])
		var first := k.v.size()
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			k.pt(hub, Vector3.UP, q, 1.0)
		k.idx.append_array([first, first + 1, first + 2, first, first + 2, first + 3])
	_meshes["flare"] = k.mesh()
	return _meshes.flare


# ---------------------------------------------------------------------------
# Rings
# ---------------------------------------------------------------------------
## A level ring: half as wide as [param rx], [param zf] deep before and [param zb] behind,
## a little squarer than an ellipse.
static func _ring(y: float, rx: float, zf: float, zb: float, sides: int, z := 0.0) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for j in sides + 1:
		var a := TAU * j / sides
		var c := cos(a)
		var s := sin(a)
		ring.append(Vector3(signf(c) * pow(absf(c), 0.88) * rx, y, z + signf(s) * pow(absf(s), 0.94) * (zf if s >= 0.0 else zb)))
	return ring


static func _oval_z(z: float, rx: float, low: float, high: float, sides: int) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for j in sides + 1:
		var a := TAU * j / sides
		ring.append(Vector3(cos(a) * rx, lerpf(low, high, pow(0.5 + 0.5 * sin(a), 0.85)), z))
	return ring


# ---------------------------------------------------------------------------
# The sculptor
# ---------------------------------------------------------------------------
class Clay:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var c0 := PackedFloat32Array()
	var c1 := PackedFloat32Array()
	var idx := PackedInt32Array()
	var xf := Transform3D.IDENTITY
	var fine := true
	var dice := RandomNumberGenerator.new()
	## The wind's hold on the end of a plate or a blade (metres), and its phase.
	var sway := 0.0
	var phase := 0.0
	var _bone := 0
	var _second := 0
	var _share := 0.0
	var _paint := Color.WHITE
	var _kind := 0.0
	var _print := 0.0
	var _from := 0

	func on(bone: int, second := -1, share := 0.0) -> void:
		_bone = bone
		_second = second if second >= 0 else bone
		_share = share if second >= 0 else 0.0

	func use(color: Color, kind: int, extra := 0.0) -> void:
		_paint = color.srgb_to_linear()
		_kind = float(kind)
		_print = extra

	## A new piece of the armour: what follows moves together when it closes or breaks.
	func begin() -> void:
		_close()
		_from = v.size()

	func _close() -> void:
		if v.size() == _from:
			return
		var mid := Vector3.ZERO
		for i in range(_from, v.size()):
			mid += v[i]
		mid /= float(v.size() - _from)
		var chance := dice.randf()
		for i in range(_from, v.size()):
			c1.append_array([mid.x, mid.y, mid.z, chance])

	func pt(pos: Vector3, nor: Vector3, tex: Vector2, shade: float, wind := 0.0) -> int:
		v.append(xf * pos)
		n.append((xf.basis.inverse().transposed() * nor).normalized())
		c.append(Color(_paint.r, _paint.g, _paint.b, shade))
		uv.append(tex)
		uv2.append(Vector2(_kind, _print))
		c0.append_array([float(_bone) + float(_second) * 32.0, _share, wind, phase])
		return v.size() - 1

	## A triangle, wound to face the way its corners' normals do (front faces are clockwise).
	func tri(a: int, b: int, d: int) -> void:
		var face := (v[b] - v[a]).cross(v[d] - v[a])
		if face.length_squared() < 0.00000001:
			return
		if face.dot(n[a] + n[b] + n[d]) > 0.0:
			idx.append_array([a, d, b])
		else:
			idx.append_array([a, b, d])

	## A skin over rings of points (each closed: its last point repeats the first).
	func loft(rings: Array, cap := false) -> void:
		var base := v.size()
		var sides: int = (rings[0] as PackedVector3Array).size() - 1
		var last := rings.size() - 1
		var run := 0.0
		for i in rings.size():
			var ring: PackedVector3Array = rings[i]
			var before: PackedVector3Array = rings[maxi(i - 1, 0)]
			var after: PackedVector3Array = rings[mini(i + 1, last)]
			var mid := Vector3.ZERO
			for j in sides:
				mid += ring[j]
			mid /= float(sides)
			var girth := (ring[0] - mid).length()
			if i > 0:
				run += (ring[sides / 4] - before[sides / 4]).length()
			for j in sides + 1:
				var round := ring[(j + 1) % sides] - ring[(j - 1 + sides) % sides]
				if round.length_squared() < 0.000001:
					var near: PackedVector3Array = after if i == 0 else before
					round = near[(j + 1) % sides] - near[(j - 1 + sides) % sides]
				var nor := (after[j] - before[j]).cross(round).normalized()
				var ref := ring[j] - mid
				if ref.length_squared() < 0.000001:
					ref = (after[j] if i == 0 else before[j]) - mid
				if nor.dot(ref) < 0.0:
					nor = -nor
				pt(ring[j], nor, Vector2(TAU * girth * float(j) / sides, run), 1.0)
		for i in last:
			for j in sides:
				var a := base + i * (sides + 1) + j
				var b := a + sides + 1
				tri(a, a + 1, b + 1)
				tri(a, b + 1, b)
		if cap:
			for end in 2:
				var ring: PackedVector3Array = rings[0 if end == 0 else last]
				var near: PackedVector3Array = rings[1 if end == 0 else last - 1]
				var mid := Vector3.ZERO
				var inner := Vector3.ZERO
				for j in sides:
					mid += ring[j]
					inner += near[j]
				var out := (mid - inner).normalized()
				mid /= float(sides)
				var hub := pt(mid, out, Vector2.ZERO, 1.0)
				var prev := pt(ring[0], out, Vector2.ZERO, 1.0)
				for j in range(1, sides + 1):
					var next := pt(ring[j], out, Vector2.ZERO, 1.0)
					tri(hub, prev, next)
					prev = next

	## [[radius, height], ...] turned round Y.
	func lathe(profile: Array, sides: int, squash := Vector2.ONE) -> void:
		var rings := []
		for p: Array in profile:
			var ring := PackedVector3Array()
			for j in sides + 1:
				var a := TAU * j / sides
				ring.append(Vector3(cos(a) * float(p[0]) * squash.x, float(p[1]), sin(a) * float(p[0]) * squash.y))
			rings.append(ring)
		loft(rings)

	## A round band lying level: a trim.
	func hoop(y: float, rx: float, zf: float, zb: float, thick: float, sides: int, z := 0.0) -> void:
		var way := []
		for j in sides + 1:
			var a := TAU * j / sides
			var c_ := cos(a)
			var s_ := sin(a)
			way.append(Vector3(signf(c_) * pow(absf(c_), 0.88) * rx, y, z + signf(s_) * pow(absf(s_), 0.94) * (zf if s_ >= 0.0 else zb)))
		tube(way, [thick], 5 if fine else 4)

	func tube(path: Array, radii: Array, sides: int) -> void:
		var rings := []
		var last := path.size() - 1
		var x := Vector3.ZERO
		for i in path.size():
			var here: Vector3 = path[i]
			var ahead: Vector3 = path[mini(i + 1, last)]
			var back: Vector3 = path[maxi(i - 1, 0)]
			if (path[0] as Vector3).is_equal_approx(path[last]):
				ahead = path[1] if i == last else ahead
				back = path[last - 1] if i == 0 else back
			var dir := (ahead - back).normalized()
			if x == Vector3.ZERO:
				var ref := Vector3.UP if absf(dir.y) < 0.9 else Vector3.BACK
				x = ref.cross(dir).normalized()
			else:
				# Carried along the path: the tube never twists.
				x = (x - dir * x.dot(dir)).normalized()
			var y := dir.cross(x)
			var r := float(radii[mini(i, radii.size() - 1)])
			var ring := PackedVector3Array()
			for j in sides + 1:
				var a := TAU * j / sides
				ring.append(here + (x * cos(a) + y * sin(a)) * r)
			rings.append(ring)
		loft(rings)

	func ball(at: Vector3, r: Vector3, lon: int, lat: int, turn := Vector3.ZERO) -> void:
		var base := v.size()
		var tilt := Basis.from_euler(turn)
		for i in lat + 1:
			var th := PI * i / lat
			for j in lon + 1:
				var ph := TAU * j / lon
				var d := Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph))
				pt(at + tilt * (d * r), tilt * (d / r).normalized(), Vector2(ph * r.x, th * r.y), 1.0)
		for i in lat:
			for j in lon:
				var a := base + i * (lon + 1) + j
				var b := a + lon + 1
				tri(a, a + 1, b + 1)
				tri(a, b + 1, b)

	static func _smooth(way: Array, t: float) -> Vector3:
		var last := way.size() - 1
		var p := t * last
		var k := mini(int(p), last - 1)
		var f := p - k
		var p0: Vector3 = way[maxi(k - 1, 0)]
		var p1: Vector3 = way[k]
		var p2: Vector3 = way[k + 1]
		var p3: Vector3 = way[mini(k + 2, last)]
		return 0.5 * ((2.0 * p1) + (p2 - p0) * f + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * f * f + (3.0 * p1 - p0 - 3.0 * p2 + p3) * f * f * f)

	static func _along(list: Array, t: float) -> float:
		var p := t * (list.size() - 1)
		var k := mini(int(p), list.size() - 2)
		return lerpf(float(list[k]), float(list[k + 1]), smoothstep(0.0, 1.0, p - k))

	## A plate or a piece of cloth along [param way], its face towards [param facing]: a
	## raised hem of [param trim] round a field of [param color]. widths: half widths.
	func plate(way: Array, facing: Vector3, widths: Array, hem: float, color: Color, kind: int, trim: Color, steps := 4) -> void:
		if not fine:
			steps = maxi(2, steps * 2 / 3)
		var bend := sway
		var prev := []
		var run := 0.0
		var rows := []
		for i in steps + 1:
			var t := float(i) / steps
			var here := Clay._smooth(way, t)
			var dir := (Clay._smooth(way, minf(t + 0.04, 1.0)) - Clay._smooth(way, maxf(t - 0.04, 0.0))).normalized()
			var side := dir.cross(facing).normalized()
			var up := side.cross(dir).normalized()
			if i > 0:
				run += (here - (rows[i - 1][0] as Vector3)).length()
			rows.append([here, side, up, maxf(_along(widths, t), 0.0), run, bend * pow(t, 1.5)])
		var field := color
		for i in steps + 1:
			var row: Array = rows[i]
			var here: Vector3 = row[0]
			var side: Vector3 = row[1]
			var up: Vector3 = row[2]
			var half: float = row[3]
			var inner := maxf(half - hem, half * 0.3)
			var lift := hem * 0.4
			var puff := half * 0.22
			var y: float = row[4]
			var w: float = row[5]
			use(trim, METAL)
			var a := pt(here - side * half, (up - side * 1.2).normalized(), Vector2(0, y), 0.9, w)
			var b := pt(here - side * inner + up * lift, (up * 1.4 - side * 0.3).normalized(), Vector2(0.05, y), 1.0, w)
			var g := pt(here + side * inner + up * lift, (up * 1.4 + side * 0.3).normalized(), Vector2(0.05, y), 1.0, w)
			var h := pt(here + side * half, (up + side * 1.2).normalized(), Vector2(0, y), 0.9, w)
			use(field, kind)
			var p := pt(here - side * inner + up * lift * 0.7, (up - side * 0.45).normalized(), Vector2(-inner, y), 0.72, w)
			var q := pt(here + up * (puff + lift * 0.4), up, Vector2(0, y), 1.0, w)
			var r := pt(here + side * inner + up * lift * 0.7, (up + side * 0.45).normalized(), Vector2(inner, y), 0.72, w)
			# Behind: one skin, plain gold behind an enamelled plate.
			use(field.darkened(0.25) if kind == CLOTH else (field if kind == METAL else GOLD), CLOTH if kind == CLOTH else METAL)
			var e := pt(here - side * half, (-up - side * 0.5).normalized(), Vector2(0, y), 0.7, w)
			var f := pt(here + side * half, (-up + side * 0.5).normalized(), Vector2(0, y), 0.7, w)
			var now := [a, b, g, h, p, q, r, e, f]
			if i > 0:
				for s: Array in [[0, 1], [2, 3], [4, 5], [5, 6], [7, 8]]:
					tri(prev[s[0]], prev[s[1]], now[s[1]])
					tri(prev[s[0]], now[s[1]], now[s[0]])
			prev = now

	## A blade along [param way]: two edges and a ridge on each face. UV.x is 0 on the edges
	## and 1 on the ridge, UV.y runs from its root to its point. [param steps] 0: its
	## corners stay sharp (a bolt).
	func blade(way: Array, facing: Vector3, widths: Array, thick: float, steps: int) -> void:
		var sharp := steps == 0
		if sharp:
			steps = way.size() - 1
		elif not fine:
			steps = maxi(3, steps * 2 / 3)
		var prev := []
		for i in steps + 1:
			var t := float(i) / steps
			var here: Vector3 = way[i] if sharp else Clay._smooth(way, t)
			var dir: Vector3
			if sharp:
				dir = ((way[mini(i + 1, steps)] as Vector3) - (way[maxi(i - 1, 0)] as Vector3)).normalized()
			else:
				dir = (Clay._smooth(way, minf(t + 0.03, 1.0)) - Clay._smooth(way, maxf(t - 0.03, 0.0))).normalized()
			var side := dir.cross(facing).normalized()
			var up := side.cross(dir).normalized()
			var half := float(widths[i]) if sharp else maxf(_along(widths, t), 0.0)
			var ridge := thick * clampf(half / 0.12, 0.0, 1.0)
			var w := sway * pow(t, 1.4)
			var now := []
			for u: float in [1.0, -1.0]:
				now.append(pt(here - side * half, (up * u - side * 0.8).normalized(), Vector2(0, t), 0.85, w))
				now.append(pt(here + up * u * ridge, (up * u - side * 0.35).normalized(), Vector2(1, t), 1.0, w))
				now.append(pt(here + up * u * ridge, (up * u + side * 0.35).normalized(), Vector2(1, t), 1.0, w))
				now.append(pt(here + side * half, (up * u + side * 0.8).normalized(), Vector2(0, t), 0.85, w))
			if i > 0:
				for s: Array in [[0, 1], [2, 3], [4, 5], [6, 7]]:
					tri(prev[s[0]], prev[s[1]], now[s[1]])
					tri(prev[s[0]], now[s[1]], now[s[0]])
			prev = now

	## A six-sided crystal with flat faces. UV.x: the face's own light, UV.y: root to point.
	func crystal(from: Vector3, to: Vector3, r: float) -> void:
		var dir := (to - from).normalized()
		var ref := Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT
		var x := ref.cross(dir).normalized()
		var y := dir.cross(x)
		var stops := [[0.0, 0.62], [0.3, 1.0], [0.72, 0.72], [1.0, 0.0]]
		for j in 6:
			var a0 := TAU * j / 6.0
			var a1 := TAU * (j + 1) / 6.0
			var tone := 0.35 + 0.65 * fposmod(float(j) * 0.618 + r * 3.0, 1.0)
			for i in 3:
				var p := []
				for e: Array in [[i, a0], [i, a1], [i + 1, a1], [i + 1, a0]]:
					var stop: Array = stops[e[0]]
					p.append(from.lerp(to, float(stop[0])) + (x * cos(e[1]) + y * sin(e[1])) * r * float(stop[1]))
				var nor: Vector3 = (x * cos((a0 + a1) * 0.5) + y * sin((a0 + a1) * 0.5) + dir * float([-0.3, 0.15, 0.35][i])).normalized()
				var q := []
				for e in 4:
					q.append(pt(p[e], nor, Vector2(tone, float((stops[i if e < 2 else i + 1] as Array)[0])), 1.0))
				tri(q[0], q[1], q[2])
				if i < 2:
					tri(q[0], q[2], q[3])

	func mesh() -> ArrayMesh:
		_close()
		_from = v.size()
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = v
		arrays[Mesh.ARRAY_NORMAL] = n
		arrays[Mesh.ARRAY_COLOR] = c
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_TEX_UV2] = uv2
		arrays[Mesh.ARRAY_CUSTOM0] = c0
		arrays[Mesh.ARRAY_CUSTOM1] = c1
		arrays[Mesh.ARRAY_INDEX] = idx
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
		return out
