extends RefCounted
## The spirit bird of ฝูงนกล่าเหยื่อ (chatur_emerald_garuda.gd). A kit, never a skill's own
## script (its name starts with "_").
##
## A bird of prey sculpted here in code once and kept: a flat-crowned head with a hooked beak
## and a swept crest, a slender keeled body, long wings that break at the wrist into spread
## primaries, a deep fork of a tail, talons that swing forward for the strike. Emerald glass
## with bright gold edges, so it reads on a sunlit meadow and nothing hides behind it.
##
## The mesh looks along -Z, y up, about 2.5 m from wing tip to wing tip. Its joints live in the
## vertices (CUSTOM0: the feather's root x and z, how far it turns in as the wing folds, which
## bone carries it) and shaders/spirit_bird.gdshader poses it: the beat, the fold of the stoop,
## the claws, how much of it is light. So a whole flock is one draw (_spirit_flock.gd) and the
## great hawk is the same creature, sculpted finer. A bird of the flock is some eighty pixels
## wide on the screen: it has few, broad feathers and a dark line round every part (the same
## shape a little larger, which the shader sets behind it).

const Dragon := preload("res://combat/ascend_ult/_sky_dragon.gd")

## The parts, as the shader knows them (COLOR.g, in eighths).
enum {BODY, GOLD, FEATHER, HORN, LIGHT, INK}
## The bones (CUSTOM0.w).
enum {TRUNK, ARM, HAND, TAIL, LEG, HEAD}

const SHOULDER := Vector3(0.07, 0.055, -0.13)
const WRIST := Vector3(0.45, 0.075, -0.27)
const FINGERS := Vector3(0.66, 0.07, -0.225)
const HIP := Vector3(0.045, -0.055, 0.1)

## The dark line round a bird of the flock, metres (the great hawk's is finer: it is far larger).
const LINE := 0.032

static var _meshes := {}


## The bird: [param fine] for the great hawk, else one of the flock.
static func mesh(fine := false) -> ArrayMesh:
	if not _meshes.has(fine):
		var k := Form.new()
		k.line = LINE * 0.5 if fine else LINE
		_trunk(k, fine)
		_head(k, fine)
		_tail(k, fine)
		for side: float in [-1.0, 1.0]:
			_wing(k, side, fine)
			_leg(k, side, fine)
		_meshes[fine] = k.mesh()
	return _meshes[fine]


## The arrow the flock hides in, along the bird's own -Z: a barbed head (the bird folds itself
## round it), a gold shaft, three vanes.
static func arrow() -> ArrayMesh:
	if not _meshes.has("arrow"):
		var k := Form.new()
		k.line = LINE * 0.7
		k.on(TRUNK, GOLD)
		k.tube([Vector3(0, 0, -0.55), Vector3(0, 0, 2.1)], [0.026, 0.026], 6, 0.9)
		k.on(TRUNK, HORN)
		k.tube([Vector3(0, 0, -0.95), Vector3(0, 0, -0.72), Vector3(0, 0, -0.55)], [0.0, 0.075, 0.03], 4, 1.0)
		for i in 3:
			var a := TAU * float(i) / 3.0 + PI / 2
			var out := Vector3(cos(a), sin(a), 0)
			k.on(TRUNK, FEATHER)
			for j in 3:
				k.tone = 0.55 + 0.2 * float(j)
				k.plume(Vector3(0, 0, 1.45 + 0.17 * float(j)), out * 0.24 + Vector3(0, 0, 0.5), 0.13, out.cross(Vector3.BACK), 2)
		_meshes["arrow"] = k.mesh()
	return _meshes["arrow"]


## One limb of the great bow of light, a wing with its arm bent: from the grip (the origin)
## out along +X; the arrow leaves along +Y, the feathers trail behind it.
static func limb(side: float) -> ArrayMesh:
	var key := "limb%d" % int(side)
	if not _meshes.has(key):
		var k := Form.new()
		k.line = LINE * 0.7
		var bone := [Vector3(0, 0, 0), Vector3(0.5, 0.2, 0), Vector3(1.15, 0.5, 0), Vector3(1.85, 0.5, 0), Vector3(2.4, 0.1, 0), Vector3(2.62, -0.02, 0), Vector3(2.8, 0.14, 0)]
		var flip := Vector3(side, 1, 1)
		k.on(TRUNK, FEATHER)
		for row in 2:
			for i in 11 - row * 3:
				var u := (float(i) + 0.6) / (11.0 - row * 3.0)
				var at := _along(bone, 0.2 + 0.62 * u) + Vector3(0, -0.02, -0.02 + 0.04 * row)
				var turn := lerpf(-0.15, 0.95, u * u)
				k.tone = lerpf(0.9, 1.0, u) if row == 0 else 0.5
				k.plume(at * flip, Vector3(sin(turn) * side, -cos(turn), 0.0) * (lerpf(0.55, 1.05, sin(u * PI * 0.62)) if row == 0 else 0.34), 0.2, Vector3.BACK, 3, side * 0.12 * u)
		k.on(TRUNK, GOLD)
		k.tube(bone.map(func(p: Vector3) -> Vector3: return p * flip), [0.085, 0.075, 0.07, 0.055, 0.04, 0.03, 0.0], 7, 1.0)
		_meshes[key] = k.mesh()
	return _meshes[key]


static func _along(path: Array, u: float) -> Vector3:
	var p := clampf(u, 0.0, 0.9999) * float(path.size() - 1)
	return (path[int(p)] as Vector3).lerp(path[int(p) + 1], p - floorf(p))


## A loose feather, its quill at the origin.
static func feather() -> ArrayMesh:
	if not _meshes.has("feather"):
		var k := Form.new()
		k.on(TRUNK, FEATHER)
		k.tone = 0.6
		k.plume(Vector3(0, -0.5, 0), Vector3(0, 1.0, 0), 0.32, Vector3.BACK, 3, 0.14)
		_meshes["feather"] = k.mesh()
	return _meshes["feather"]


static func _trunk(k: Form, fine: bool) -> void:
	k.on(TRUNK, BODY)
	# [z, half width, top, bottom]: no neck to speak of, broad shoulders, the keel, the waist
	# under the tail.
	_skin(k, [[-0.28, 0.076, 0.118, -0.02], [-0.2, 0.1, 0.112, -0.068], [-0.09, 0.13, 0.1, -0.108], [0.03, 0.13, 0.086, -0.124],
			[0.16, 0.098, 0.07, -0.094], [0.29, 0.056, 0.05, -0.042], [0.42, 0.02, 0.03, 0.0]], 16 if fine else 6, Vector2(0.3, 0.85))


static func _head(k: Form, fine: bool) -> void:
	k.on(HEAD, BODY)
	var w := 1.0 if fine else 1.2
	_skin(k, [[-0.432, 0.034 * w, 0.09, 0.022], [-0.4, 0.062 * w, 0.124, 0.0], [-0.35, 0.081 * w, 0.15, -0.014], [-0.29, 0.085 * w, 0.152, -0.018], [-0.23, 0.078 * w, 0.128, -0.02]],
			16 if fine else 6, Vector2(0.6, 1.0))
	# The beak: short, deep, narrow, hooked down past the lower jaw.
	k.on(HEAD, HORN)
	if fine:
		_horn(k, [Vector3(0, 0.062, -0.405), Vector3(0, 0.068, -0.45), Vector3(0, 0.056, -0.493), Vector3(0, 0.022, -0.52), Vector3(0, -0.014, -0.522), Vector3(0, -0.052, -0.502)],
				[Vector2(0.044, 0.05), Vector2(0.036, 0.045), Vector2(0.026, 0.036), Vector2(0.017, 0.025), Vector2(0.01, 0.014), Vector2.ZERO], 10)
		_horn(k, [Vector3(0, 0.012, -0.405), Vector3(0, 0.004, -0.445), Vector3(0, 0.002, -0.478)], [Vector2(0.034, 0.018), Vector2(0.024, 0.013), Vector2.ZERO], 8, 0.35)
	else:
		_horn(k, [Vector3(0, 0.055, -0.4), Vector3(0, 0.05, -0.5), Vector3(0, -0.075, -0.55)], [Vector2(0.06, 0.062), Vector2(0.044, 0.055), Vector2.ZERO], 4)
	for side: float in [-1.0, 1.0]:
		# The eye under its brow.
		k.on(HEAD, LIGHT)
		if fine:
			k.ball(Vector3(side * 0.062, 0.09, -0.382), Vector3(0.026, 0.028, 0.05), 0.04, 9, 6, 0.3, side * 0.2)
			k.ball(Vector3(side * 0.077, 0.088, -0.383), Vector3(0.02, 0.021, 0.037), 0.6, 9, 6, 0.3, side * 0.2)
			k.ball(Vector3(side * 0.094, 0.088, -0.39), Vector3(0.006, 0.017, 0.009), 0.0, 5, 4)
		else:
			k.face([Vector3(side * 0.07, 0.12, -0.42), Vector3(side * 0.105, 0.08, -0.385), Vector3(side * 0.11, 0.105, -0.315)], Vector3(side, 0.3, -0.3).normalized(), 1.0)
		k.on(HEAD, GOLD)
		if fine:
			k.tube([Vector3(side * 0.026, 0.092, -0.448), Vector3(side * 0.07, 0.106, -0.412), Vector3(side * 0.097, 0.128, -0.355), Vector3(side * 0.096, 0.152, -0.27)], [0.008, 0.022, 0.019, 0.0], 6, 1.0)
		# The crest, swept back off the crown.
		k.on(HEAD, FEATHER)
		k.tone = 1.0
		k.plume(Vector3(side * 0.03, 0.135, -0.36), Vector3(side * 0.05, 0.13, 0.3), 0.07 if fine else 0.1, Vector3(side * 0.8, 0.6, 0), 3 if fine else 1, 0.05)
		if fine:
			k.tone = 0.85
			k.plume(Vector3(side * 0.055, 0.12, -0.34), Vector3(side * 0.085, 0.075, 0.25), 0.055, Vector3(side * 0.8, 0.6, 0), 3, 0.04)
			k.plume(Vector3(side * 0.07, 0.08, -0.3), Vector3(side * 0.08, 0.02, 0.2), 0.05, Vector3(side * 0.9, 0.3, 0), 3, 0.03)
	if fine:
		k.tone = 1.0
		k.plume(Vector3(0, 0.145, -0.37), Vector3(0, 0.19, 0.29), 0.07, Vector3(1, 0, 0), 4, 0.07)


## A fork: the outer feathers are the longest.
static func _tail(k: Form, fine: bool) -> void:
	var count := 5 if fine else 2
	for side: float in [-1.0, 1.0]:
		for i in count:
			var u := float(i) / float(count - 1)
			k.tone = lerpf(0.45, 0.75, u) if fine else 0.6
			var root := Vector3(side * lerpf(0.008, 0.026, u), 0.02 - 0.004 * u, 0.36)
			var turn := side * lerpf(0.06, 0.4, u)
			k.on(TAIL, FEATHER, root, turn * 0.75)
			k.plume(root, Vector3(sin(turn), -0.02, cos(turn)) * lerpf(0.32 if fine else 0.42, 0.7, u * u), 0.085 if fine else 0.13, Vector3.UP, 4 if fine else 2, side * 0.05 * u)
	if fine:
		for i in 5:
			var turn := (float(i) - 2.0) * 0.13
			k.tone = 0.9
			k.on(TAIL, FEATHER, Vector3(0, 0, 0.3), turn * 0.7)
			k.plume(Vector3(turn * 0.12, 0.045, 0.3), Vector3(sin(turn), 0.0, cos(turn)) * 0.25, 0.07, Vector3.UP, 3)


static func _wing(k: Form, side: float, fine: bool) -> void:
	var flip := Vector3(side, 1, 1)
	if not fine:
		_small_wing(k, side, flip)
		return
	# The flight feathers first, the coverts over them, the gold bone last.
	# Secondaries: along the arm, trailing.
	var arm := 8
	for i in arm:
		var u := (float(i) + 0.4) / float(arm)
		var root := SHOULDER.lerp(WRIST, u) + Vector3(0, -0.012, 0.01)
		var turn := lerpf(0.02, 0.2, u)
		k.tone = lerpf(0.25, 0.45, u)
		k.on(ARM, FEATHER, root * flip, -0.5 * side)
		k.plume(root * flip, Vector3(sin(turn) * side, -0.01, cos(turn)) * lerpf(0.36, 0.45, u), 0.13, Vector3.UP, 4, side * 0.02)
	# Primaries: fanned from the hand, their ends spread like fingers.
	var hand := 8
	for i in hand:
		var u := float(i) / float(hand - 1)
		var root := WRIST.lerp(FINGERS, pow(u, 0.8)) + Vector3(0, -0.004 + 0.004 * u, 0.012 * (1.0 - u))
		# From trailing (0.42 from +Z) out to a little ahead of straight out.
		var turn := lerpf(0.42, 1.62, pow(u, 0.86))
		var length := lerpf(0.46, 0.66, sin(minf(u * 1.25, 1.0) * PI * 0.5)) * (0.9 if i == hand - 1 else 1.0)
		k.tone = lerpf(0.45, 0.7, u)
		k.on(HAND, FEATHER, root * flip, (1.62 - turn) * 0.93 * side)
		k.plume(root * flip, Vector3(sin(turn) * side, 0.0, cos(turn)) * length, 0.082, Vector3.UP, 5, side * -0.07, 0.0, 0.6)
	# Coverts: a short bright row over the roots.
	for row in 2:
		var n := 9 - row
		for i in n:
			var u := (float(i) + 0.35) / float(n)
			var root := SHOULDER.lerp(WRIST, u) + Vector3(0, 0.012 + 0.008 * row, -0.004)
			k.tone = 0.62 if row == 0 else 0.95
			k.on(ARM, FEATHER, root * flip, -0.35 * side)
			k.plume(root * flip, Vector3(0.16 * side, 0.0, 0.98) * (0.23 if row == 0 else 0.13), 0.09, Vector3.UP, 3)
	for i in 5:
		var u := (float(i) + 0.3) / 5.0
		var root := WRIST.lerp(FINGERS, u) + Vector3(0, 0.012, 0.0)
		var turn := lerpf(0.5, 1.45, u)
		k.tone = 0.95
		k.on(HAND, FEATHER, root * flip, (1.62 - turn) * 0.93 * side)
		k.plume(root * flip, Vector3(sin(turn) * side, 0.0, cos(turn)) * 0.2, 0.06, Vector3.UP, 3)
	k.on(ARM, GOLD)
	k.tube([SHOULDER * flip, SHOULDER.lerp(WRIST, 0.55) * flip + Vector3(0, 0.012, -0.022), WRIST * flip], [0.036, 0.028, 0.022], 7, 0.9)
	k.on(HAND, GOLD)
	k.tube([WRIST * flip, FINGERS * flip, (FINGERS + Vector3(0.16, 0, 0.02)) * flip], [0.024, 0.016, 0.0], 7, 1.0)


## A wing of the flock's birds: three broad feathers on the arm, four fingers on the hand, a
## gold leading edge.
static func _small_wing(k: Form, side: float, flip: Vector3) -> void:
	for i in 3:
		var u := (float(i) + 0.45) / 3.0
		var root := (SHOULDER.lerp(WRIST, u) + Vector3(0, -0.01, 0.0)) * flip
		k.tone = 0.3
		k.on(ARM, FEATHER, root, -0.45 * side)
		k.plume(root, Vector3(lerpf(0.0, 0.2, u) * side, -0.01, 1.0) * lerpf(0.42, 0.52, u), 0.25, Vector3.UP, 1, side * 0.02)
	for i in 4:
		var u := float(i) / 3.0
		var root := (WRIST.lerp(FINGERS, u * 0.8) + Vector3(0, 0.004 * u, 0.01)) * flip
		var turn := lerpf(0.42, 1.6, pow(u, 0.9))
		k.tone = 0.6
		k.on(HAND, FEATHER, root, (1.62 - turn) * 0.93 * side)
		k.plume(root, Vector3(sin(turn) * side, 0.0, cos(turn)) * lerpf(0.54, 0.8, sin(u * 2.2)), 0.23, Vector3.UP, 2, side * -0.08, 0.0, 0.6)
	k.tone = 1.0
	k.on(ARM, FEATHER, SHOULDER * flip)
	k.plume((SHOULDER + Vector3(-0.03, 0.02, 0.035)) * flip, (WRIST - SHOULDER) * flip * 1.08, 0.14, Vector3.UP, 1, side * 0.0)
	k.on(HAND, FEATHER, WRIST * flip)
	k.plume((WRIST + Vector3(-0.05, 0.02, 0.03)) * flip, Vector3(0.42 * side, 0, 0.03), 0.11, Vector3.UP, 1)


## A thigh, a shank, three claws before and one behind, sculpted as they strike: down and forward.
static func _leg(k: Form, side: float, fine: bool) -> void:
	var hip := HIP * Vector3(side, 1, 1)
	var foot := hip + Vector3(side * 0.02, -0.17, -0.13)
	k.on(LEG, BODY)
	k.tube([hip, hip.lerp(foot, 0.5) + Vector3(0, -0.01, 0.02), foot], [0.05, 0.034, 0.014], 6 if fine else 3, 0.7)
	k.on(LEG, HORN)
	var toes := [Vector3(side * 0.05, -0.06, -0.09), Vector3(0, -0.055, -0.115), Vector3(side * -0.045, -0.06, -0.09), Vector3(0, -0.075, 0.04)]
	for i in toes.size() if fine else 3:
		var tip: Vector3 = foot + toes[i]
		if fine:
			k.tube([foot, foot.lerp(tip, 0.6) + Vector3(0, 0.03, 0), tip], [0.014, 0.013, 0.0], 5, 1.0)
		else:
			k.spike(foot, tip, 0.016, 3, 1.0)


## A horn bent along [param path], its half width and half depth at each point.
static func _horn(k: Form, path: Array, thick: Array, sides: int, tone := 1.0) -> void:
	var rings := []
	var turns := PackedFloat32Array()
	for i in path.size():
		var dir := ((path[mini(i + 1, path.size() - 1)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var over := Vector3.RIGHT.cross(dir).normalized()
		var ring := PackedVector3Array()
		for j in sides + 1:
			var a := TAU * j / sides
			ring.append((path[i] as Vector3) + Vector3.RIGHT * cos(a) * (thick[i] as Vector2).x + over * sin(a) * (thick[i] as Vector2).y)
		rings.append(ring)
		turns.append(float(i))
	k.loft(rings, [Vector2(tone * 0.5, tone)], turns)


## A skin over oval rings [z, half width, top, bottom].
static func _skin(k: Form, rows: Array, sides: int, tones: Vector2) -> void:
	var rings := []
	var turns := PackedFloat32Array()
	for r: Array in rows:
		var mid := (float(r[2]) + float(r[3])) * 0.5
		var tall := (float(r[2]) - float(r[3])) * 0.5
		var ring := PackedVector3Array()
		for j in sides + 1:
			var a := TAU * j / sides + PI / 2
			ring.append(Vector3(cos(a) * float(r[1]), mid + sin(a) * tall, float(r[0])))
		rings.append(ring)
		turns.append(float(r[0]) * 16.0)
	k.loft(rings, [tones], turns, true)


## The dragon's clay, with a joint in every vertex.
class Form:
	extends Dragon.Clay
	var bone := 0
	var root := Vector2.ZERO
	var turn := 0.0
	var tone := 0.5
	var line := 0.0

	## What follows hangs on [param on_bone]; a feather turns by [param fan] about its root as
	## its wing (or the tail) folds.
	func on(on_bone: int, as_part: int, at := Vector3.ZERO, fan := 0.0) -> void:
		bone = on_bone
		part = as_part
		root = Vector2(at.x, at.z)
		turn = fan

	func pt(pos: Vector3, nor: Vector3, shade: float, tex: Vector2, _sway := 0.0) -> int:
		v.append(pos)
		n.append(nor)
		c.append(Color(shade, float(part) / 8.0, 0.0, opacity))
		uv.append(tex)
		move.append_array(PackedFloat32Array([root.x, root.y, turn, float(bone)]))
		return v.size() - 1

	## As the dragon's, but a bird's smallest triangles are far smaller than its own.
	func tri(a: int, b: int, d: int) -> void:
		var across := (v[b] - v[a]).cross(v[d] - v[a])
		if across.length_squared() < 0.0000000000001:
			return
		if across.dot(n[a] + n[b] + n[d]) > 0.0:
			solid.append_array(PackedInt32Array([a, d, b]))
		else:
			solid.append_array(PackedInt32Array([a, b, d]))

	## (With the dark line, unless it is a claw or an eye.)
	func loft(rings: Array, tones: Array, turns: PackedFloat32Array, cap := false, sways := []) -> void:
		super(rings, tones, turns, cap, sways)
		if line <= 0.0 or bone == LEG or part == INK:
			return
		var wide := []
		for ring: PackedVector3Array in rings:
			var mid := Vector3.ZERO
			for j in ring.size() - 1:
				mid += ring[j] / float(ring.size() - 1)
			var out := PackedVector3Array()
			for p in ring:
				out.append(p + (p - mid).normalized() * line)
			wide.append(out)
		var was := part
		part = INK
		super(wide, tones, turns, cap, sways)
		part = was

	## A feather from [param from] along [param along], a low ridge down its upper face (one
	## skin, seen from both sides). UV.x: 0 on its edges, 1 on the ridge; UV.y: root to tip.
	## [param bow]: metres it curves sideways; [param slim]: its vane narrows to a finger.
	func plume(from: Vector3, along: Vector3, width: float, facing: Vector3, steps := 2, bow := 0.0, lift := 0.0, slim := 1.0) -> void:
		if line > 0.0 and part != INK:
			var was := part
			part = INK
			var on_ := along.normalized()
			plume(from - on_ * line, along + on_ * line * 2.6, width + line * 2.0, facing, steps, bow, lift, slim)
			part = was
		var side := along.cross(facing).normalized()
		var up := side.cross(along).normalized()
		var prev := PackedInt32Array()
		for i in steps + 2:
			var t := float(i) / float(steps + 1)
			var here := from + along * t + side * bow * t * t + up * lift * t * t
			if i == 0 or i == steps + 1:
				var end := pt(here, up, tone, Vector2(0.35 if i == 0 else 0.0, t))
				if i > 0:
					tri(prev[0], prev[1], end)
					tri(prev[1], prev[2], end)
				prev = PackedInt32Array([end, end, end])
				continue
			var half := width * 0.5 * (lerpf(0.55, 1.0, minf(t / 0.3, 1.0)) if t < 0.55 else lerpf(1.0, slim, smoothstep(0.55, 0.75, t)) * pow(maxf(1.0 - maxf(t - 0.7, 0.0) / 0.3, 0.05), 0.6))
			var now := PackedInt32Array([pt(here + side * half, (up + side * 0.7).normalized(), tone, Vector2(0.0, t)),
					pt(here + up * width * 0.14, up, tone, Vector2(1.0, t)), pt(here - side * half, (up - side * 0.7).normalized(), tone, Vector2(0.0, t))])
			if i == 1:
				tri(prev[0], now[0], now[1])
				tri(prev[0], now[1], now[2])
			else:
				for h in 2:
					tri(prev[h], prev[h + 1], now[h + 1])
					tri(prev[h], now[h + 1], now[h])
			prev = now
