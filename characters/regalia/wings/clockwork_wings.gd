extends RefCounted
## The mechanic's great pairs above 100 stars, for MechanicWingArt:
##   dragon   a clockwork dragon's: jointed spars of steel and gold ending in claws, plated
##            between with three rows of jade armour, driven by pistons on geared joints, jade
##            fire from the exhausts along the arm
##   heaven   the heavenly clock's (★500): a great open wheel at the wrist
##            driving a lesser one, blades of gold and pearl over jade ones standing out of it
##            through an arc of cogs
## Each draws the right-hand wing: the shoulder at the origin, out along +x, the rear -z.
## The glow surface wears GunslingerWingArt's rune shader (UV.y the kind of light).
const V := preload("res://characters/regalia/wings/vane.gd")
const A := preload("res://characters/regalia/atelier.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const REAR := Vector3(0, 0, -1)
const GOLD := Color("f2b93c")
const PALE := Color("fff0b8")
const STEEL := Color("3c4650")
const CHROME := Color("dfe8f0")
const ELBOW := Vector3(0.52, 0.28, -0.03)
const WRIST := Vector3(0.86, 0.94, -0.07)
const TIPS := [Vector3(1.36, 2.5, -0.06), Vector3(2.36, 2.06, -0.08), Vector3(2.86, 1.04, -0.08), Vector3(2.5, -0.06, -0.06), Vector3(1.66, -0.84, -0.02)]
const HIP := Vector3(0.2, -0.66, 0.02)


static func _light(b: Dictionary, phase := 0.0, kind := 0.0) -> void:
	(b.glow as SurfaceTool).set_uv(Vector2(phase, kind))
	(b.glow as SurfaceTool).set_uv2(Vector2.ZERO)


static func dragon(b: Dictionary) -> void:
	_light(b)
	var lines := []
	for tip: Vector3 in TIPS:
		lines.append([WRIST, WRIST.lerp(tip, 0.5) + Vector3(-(tip - WRIST).y, (tip - WRIST).x, 0) * 0.045, tip])
	lines.append([WRIST, ELBOW + Vector3(0.04, -0.2, 0.02), HIP])
	var jade := [Color("0b5a46"), Color("16966e"), Color("5fe0b0")]
	for k in lines.size() - 1:
		# Three plates down each panel, the outer under the inner, each hem a toothed point.
		for row in 3:
			var from: float = [0.1, 0.36, 0.62][row]
			var to: float = [0.42, 0.68, 0.95][row]
			_plate(b, lines[k], lines[k + 1], from, to, [jade[2 - row] if row < 2 else jade[0], (jade[2 - row] as Color).lightened(0.2)], 0.09 - 0.045 * row, [0.12, 0.1, -0.2][row] if k < lines.size() - 2 else -0.08)
		if k < lines.size() - 2:
			_light(b, 0.14 * k, 1.0)
			var mid: Vector3 = (V.on(lines[k], 0.5) + V.on(lines[k + 1], 0.5)) * 0.5
			var dir := (mid - WRIST).normalized()
			var span := mid.distance_to(WRIST)
			V.vane(b, WRIST + dir * span * 0.5 + REAR * 0.1, dir, span * 1.05, [0.0, 0.04, 0.04, 0.0], [Color("8fffd8"), Color("e6fff6")], null, 0.0, 0.03, 0.0, true)
			_light(b)
	for k in TIPS.size():
		_spar(b, lines[k], 1.0 if k == 0 else 0.88)
	# Tail blades, linked under the hip.
	for k in 2:
		V.vane(b, Vector3(0.36 - 0.14 * k, -0.2, 0.05), V.way(-64.0 - 20.0 * k), 1.06 - 0.14 * k, [0.09, 0.15, 0.15, 0.13, 0.0], [jade[0], jade[1], jade[2]], GOLD, 0.03, 0.04)
	_arm(b, 0.085, STEEL)
	_piston(b, Vector3(0.1, -0.08, -0.17), ELBOW + Vector3(0.12, 0.1, -0.16), 0.062)
	_piston(b, ELBOW + Vector3(-0.08, 0.12, -0.16), WRIST + Vector3(-0.1, 0.06, -0.16), 0.055)
	# Exhausts on the leading edge, jade fire blown back out of them; gold spines between.
	for k in 3:
		var u := 0.42 + 0.21 * k
		var at := V.on([Vector3.ZERO, ELBOW, WRIST], u)
		var up := Vector3(-0.72, 0.7, 0).normalized()
		Tailor.horn(b, [at, at + up * 0.17, at + up * 0.18, at + up * 0.23], [0.05, 0.05, 0.075, 0.075], [STEEL, STEEL.lightened(0.15), GOLD, GOLD.lightened(0.2)], false, 7)
		for face: float in [-1.0, 1.0]:
			V.vane(b, at + up * 0.21 + Vector3(0, 0, face * 0.02), up, 0.34 + 0.07 * k, [0.05, 0.08, 0.05, 0.0], [Color("f2fff8"), Color("5dffc0"), Color("16c88e")], null, 0.0, 0.05, 0.1, true)
	A.gear(b, ELBOW + REAR * 0.15, Cuts.facing(180.0), 0.2, 0.08, 9, GOLD.darkened(0.08))
	_gear(b, WRIST + REAR * 0.17, 0.32, 12, Color("5dffc0"))
	# The thumb: a great hooked claw.
	var hook := Tailor.curve([WRIST, WRIST + Vector3(-0.14, 0.34, 0), WRIST + Vector3(0.02, 0.74, 0)], 3)
	var side := Cuts.spread([0.08, 0.1, 0.0], hook.size(), 1.0)
	Cuts.blade(b, hook, side, side, 0.07, [GOLD.lightened(0.4), PALE], [GOLD.darkened(0.15)], REAR)


## An armour plate between two spars, edged in gold: its hem drawn out to a tooth in the
## middle by [param tooth], or scooped in (negative) as a dragon's skin is.
static func _plate(b: Dictionary, one: Array, two: Array, from: float, to: float, ramp: Array, lift: float, tooth: float) -> void:
	const DOWN := [0.0, 0.84, 0.845, 1.0]
	const ACROSS := [0.0, 0.3, 0.5, 0.7, 1.0]
	var pts := []
	var cols := []
	for r in DOWN.size():
		var line := []
		var tint := []
		for t: float in ACROSS:
			var peak := 1.0 - absf(t * 2.0 - 1.0)
			var u: float = lerpf(from, to + tooth * (peak if tooth > 0.0 else sin(PI * t)), DOWN[r])
			line.append(V.on(one, u).lerp(V.on(two, u), t) + REAR * (lift + 0.05 * peak))
			tint.append(GOLD.darkened(0.1 * t) if r >= 2 else Tailor.shade(ramp, DOWN[r]).darkened(0.14 if t > 0.5 else 0.0))
		pts.append(line)
		cols.append(tint)
	Tailor.sheet(b, pts, cols, (pts[1][2] as Vector3) - REAR * 4.0)


## A jointed spar: a steel barrel to its knuckle, a bright rod beyond, a gold claw.
static func _spar(b: Dictionary, line: Array, wide: float) -> void:
	var up := REAR * 0.1
	var knee := V.on(line, 0.5) + up
	var hand := V.on(line, 0.9) + up
	Tailor.horn(b, [WRIST + up, knee], [0.062 * wide, 0.054 * wide], [GOLD.darkened(0.12), GOLD], false, 6)
	Tailor.horn(b, [knee, hand], [0.036 * wide, 0.034 * wide], [CHROME.darkened(0.1), CHROME], false, 6)
	# The rib seen from the front.
	Tailor.horn(b, [WRIST - REAR * 0.04, V.on(line, 0.5) - REAR * 0.04, V.on(line, 0.95)], [0.05 * wide, 0.045 * wide, 0.02], [GOLD.darkened(0.2), GOLD], false, 4)
	Cuts.orb(b, knee, 0.085 * wide, GOLD.darkened(0.05), false)
	var dir := (V.on(line, 1.0) - V.on(line, 0.9)).normalized()
	var end := V.on(line, 1.0) + up * 0.5
	Cuts.blade(b, [hand - dir * 0.05, hand + dir * 0.02, end, end + dir * 0.2], [0.05 * wide, 0.095 * wide, 0.06 * wide, 0.0], [0.05 * wide, 0.095 * wide, 0.06 * wide, 0.0], 0.06 * wide, [GOLD.lightened(0.4), PALE], [GOLD.darkened(0.18), GOLD], REAR)


static func _arm(b: Dictionary, fat: float, body: Color) -> void:
	var joints := [Vector3(-0.04, -0.02, 0.02), ELBOW, WRIST]
	for k in 2:
		var from: Vector3 = joints[k]
		var to: Vector3 = joints[k + 1]
		Tailor.horn(b, [from, to], [fat, fat], [body, body.lightened(0.18)], false, 8)
		for u: float in [0.3, 0.68]:
			var at := from.lerp(to, u)
			var along := (to - from).normalized() * 0.04
			Tailor.horn(b, [at - along, at - along * 0.8, at + along * 0.8, at + along], [fat, fat * 1.28, fat * 1.28, fat], [GOLD.darkened(0.15), GOLD.lightened(0.2), GOLD], false, 8)


static func _piston(b: Dictionary, from: Vector3, to: Vector3, r: float) -> void:
	var mid := from.lerp(to, 0.56)
	var along := (to - from).normalized() * 0.05
	Tailor.horn(b, [from, mid], [r, r], [STEEL.darkened(0.1), STEEL.lightened(0.25)], false, 7)
	Tailor.horn(b, [mid - along, mid], [r * 1.3, r * 1.3], [GOLD, GOLD.lightened(0.2)], false, 7)
	Tailor.horn(b, [mid, to], [r * 0.5, r * 0.5], [CHROME, CHROME.lightened(0.3)], false, 6)
	Cuts.orb(b, to, r * 1.05, GOLD, false)


static func _gear(b: Dictionary, at: Vector3, r: float, teeth: int, core: Color) -> void:
	A.gear(b, at, Cuts.facing(180.0), r, 0.08, teeth, GOLD, STEEL, core)


## The heavenly clock's wing.
static func heaven(b: Dictionary) -> void:
	_light(b)
	var hub := Vector3(0.92, 0.8, -0.08)
	var enamel := [Color("b87420"), Color("f2b640"), Color("ffecb4"), Color("fffdf4")]
	var light := [Color("12c896"), Color("d8fff0")]
	# The blades: gold paling out to pearl, jade light down each; jade ones between, behind.
	for k in 9:
		var u := k / 8.0
		var deg := lerpf(86.0, -56.0, u)
		var dir := V.way(deg)
		var long := lerpf(2.0, 1.2, u) + 0.2 * sin(PI * u)
		V.vane(b, hub + dir * 0.3 - REAR * (0.03 + 0.012 * k), dir, long, [0.08, 0.12, 0.14, 0.155, 0.125, 0.0], enamel, GOLD.darkened(0.08), 0.034, 0.06)
		_light(b, 0.11 * k, 1.0)
		for face: float in [-1.0, 1.0]:
			V.vane(b, hub + dir * 0.86 + REAR * (0.045 * -face - 0.03 - 0.012 * k), dir, long * 0.5, [0.0, 0.034, 0.034, 0.0], light, null, 0.0, 0.02 * -face, 0.0, true)
		_light(b)
		if k < 8:
			var half := V.way(deg - 8.9)
			V.vane(b, hub + half * 0.4 - REAR * 0.18, half, long * 0.84, [0.1, 0.12, 0.14, 0.11, 0.0], [Color("0b5a4c"), Color("1fae8c"), Color("b4ffe6")], PALE, 0.026, 0.03)
	# Blades trailing under the arm.
	for k in 4:
		var u := k / 3.0
		V.vane(b, hub.lerp(Vector3(0.12, 0.02, 0), 0.3 + 0.62 * u) + REAR * 0.02 * k, V.way(lerpf(-68.0, -93.0, u)), lerpf(1.24, 0.94, u), [0.11, 0.15, 0.16, 0.14, 0.0], enamel, GOLD, 0.034, 0.05)
	# The arc of cogs the blades run through.
	_arc(b, hub + REAR * 0.1, 0.98, 0.15, 100.0, -66.0, 15)
	_arm(b, 0.085, Color("f4ead2"))
	_piston(b, Vector3(0.12, -0.06, -0.17), hub + Vector3(-0.26, -0.34, -0.12), 0.06)
	# The great wheel, open on its spokes, and the lesser one it drives.
	var rear := Cuts.facing(180.0)
	var at := hub + REAR * 0.16
	A.cog_ring(b, at, rear, 0.42, 0.11, 0.12, 14, 0.09, GOLD)
	for k in 6:
		var dir := V.way(60.0 * k + 12.0)
		V.vane(b, at + dir * 0.08, dir, 0.27, [0.045, 0.03, 0.045], [GOLD.darkened(0.1), PALE], null, 0.0, 0.04)
	_gear(b, at + REAR * 0.03, 0.17, 8, Color("ffb84a"))
	A.gear(b, hub.lerp(Vector3.ZERO, 0.52) + REAR * 0.2, Cuts.facing(180.0), 0.22, 0.08, 9, GOLD.darkened(0.08))


## Part of a toothed ring, from [param from] to [param to] degrees.
static func _arc(b: Dictionary, at: Vector3, r: float, wide: float, from: float, to: float, teeth: int) -> void:
	var n := teeth * 4
	var pts := [[], [], []]
	var cols := [[], [], []]
	for k in n + 1:
		var dir := V.way(lerpf(from, to, float(k) / n))
		var out := r + (0.075 if k % 4 in [1, 2] else 0.0)
		for e in 3:
			pts[e].append(at + dir * float([out, r - wide * 0.5, r - wide][e]) + REAR * float([0.0, 0.04, 0.0][e]))
			cols[e].append([GOLD.darkened(0.12), GOLD.lightened(0.25), GOLD.darkened(0.05)][e])
	Tailor.sheet(b, pts, cols, at - REAR * 4.0)


## The engine between the shoulder blades that drives the pair.
static func clasp(b: Dictionary, tier: String) -> void:
	_light(b)
	var glow := Color("5dffc0") if tier == "dragon" else Color("ffb84a")
	var body := STEEL if tier == "dragon" else Color("f4ead2")
	A.ball(b, Vector3.ZERO, Basis.IDENTITY, Vector3(0.16, 0.16, 0.09), [body.lightened(0.15), body], false, 8, 4)
	for x: float in [-1.0, 1.0]:
		Tailor.horn(b, [Vector3(x * 0.13, -0.12, -0.06), Vector3(x * 0.16, 0.2, -0.08), Vector3(x * 0.17, 0.27, -0.08)], [0.05, 0.05, 0.07], [STEEL, STEEL.lightened(0.2), GOLD], false, 7)
		V.vane(b, Vector3(x * 0.17, 0.27, -0.08), V.way(90.0 - x * 14.0), 0.26, [0.05, 0.07, 0.0], [Color.WHITE, glow, glow.darkened(0.1)], null, 0.0, 0.04, 0.0, true)
	_gear(b, REAR * 0.15, 0.24, 12, glow)
