extends RefCounted
## The moonlit duelist's wings, drawn for GunslingerWingArt: a white wing and a black one on
## gold spars that end in bayonets, the arm a gun barrel, a clockwork joint at the wrist (a
## gear, a revolver's cylinder with its six lit chambers, a crescent moon).
##   lv100    four spars; a broad feather over every panel, a row of coverts
##   star100  five spars, wider; two rows of feathers, a moon in every panel, tail blades
##   dragon   jade: horn spines on arm and spar, scale coverts, flame blades behind
##   heaven   six spars; long feathers of light fan out behind the membrane, a great moon
##            behind the wrist
## All in StarGearArt's builder: a solid surface in its shared material and a glow surface
## that GunslingerWingArt dresses in its rune shader (UV.y the kind of light).

const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const REAR := Vector3(0, 0, -1)
const GOLD := Color("f7c64c")
const NIGHT := Color("120e20")
## By tier: [white wing, black wing]. "fill" the great membrane from the wrist out, "over"
## the feathers laid on it, "ink" the outermost edge, "plume" the coverts and tail blades.
const LOOKS := {
	"lv100": [
		{"fill": ["f6f2ea", "ffffff", "c3cdee"], "over": ["ffffff", "a9b8e6"], "ink": "33407e", "plume": ["8fa2dc", "ffffff"], "barrel": "e9ecfa", "glow": "28a8f0"},
		{"fill": ["1a1622", "2a1a38", "7c1c40"], "over": ["120e20", "4a1c40"], "ink": "ff3a5c", "plume": ["1c1630", "c22a4c"], "barrel": "2c2640", "glow": "ff5a78"},
	],
	"star100": [
		{"fill": ["f6f2ea", "ffffff", "8cc4f6"], "over": ["ffffff", "7db4f2"], "ink": "2450b4", "plume": ["5a96e6", "ffffff"], "barrel": "f4f7ff", "glow": "18b4ff"},
		{"fill": ["1a1622", "3c1440", "c81e48"], "over": ["120e20", "8a1a48"], "ink": "ff4a62", "plume": ["2a1238", "ff4a62"], "barrel": "2c2244", "glow": "ff7a92"},
	],
	"dragon": [
		{"fill": ["f6f2ea", "f4fffa", "8ee8c6"], "over": ["ffffff", "3ccc98"], "ink": "0c7a5c", "plume": ["1fa880", "e6fff2"], "barrel": "effff6", "glow": "10d8a0"},
		{"fill": ["10201c", "0c3c34", "12a070"], "over": ["0a1c18", "0e6e54"], "ink": "4dffb0", "plume": ["0a3a30", "2cd896"], "barrel": "123c34", "glow": "7dffd0"},
	],
	"heaven": [
		{"fill": ["f6f2ea", "ffffff", "d4c4ff"], "over": ["ffffff", "ffcf6a"], "ink": "7a54d8", "plume": ["ffc85a", "ffffff"], "barrel": "fffaf0", "glow": "20c0f0"},
		{"fill": ["1a1622", "34186e", "8a3cf0"], "over": ["140c2c", "5c2cc0"], "ink": "d09aff", "plume": ["2a1460", "b478ff"], "barrel": "2a1c50", "glow": "e6b4ff"},
	],
}

## Along a panel from its root to its hem: four of cloth, two of gold, two of ink.
const ROWS := [0.0, 0.4, 0.72, 0.9, 0.905, 0.955, 0.96, 1.0]


## One wing (+x out, the camera behind it at -z).
static func draw(b: Dictionary, tier: String, white: bool) -> void:
	var look := _paint(LOOKS[tier][0 if white else 1])
	var rank := GunslingerWingArt.TIERS.find(tier)
	var tips := GunslingerWingArt._tips(tier)
	_light(b)
	_fan(b, tips, look.fill, look.ink)
	_webbing(b, look)
	_behind(b, tips, rank, look)
	_petals(b, tips, rank, look)
	_spars(b, tips, rank, look)
	_runes(b, tips, rank, look)
	_coverts(b, rank, look)
	_arm(b, rank, look)
	_joint(b, GunslingerWingArt.WRIST + Vector3(0, 0, -0.03), [0.21, 0.23, 0.245, 0.26][rank], rank, look)
	if rank > 0:
		_motes(b, tips, rank, look)


static func _paint(raw: Dictionary) -> Dictionary:
	var out := {}
	for key: String in raw:
		out[key] = raw[key].map(func(c: String) -> Color: return Color(c)) if raw[key] is Array else Color(raw[key])
	return out


## The kind of light the glow surface's next pieces carry (GunslingerWingArt.GLOW_SHADER).
static func _light(b: Dictionary, phase := 0.0, kind := 0.0) -> void:
	(b.glow as SurfaceTool).set_uv(Vector2(phase, kind))
	(b.glow as SurfaceTool).set_uv2(Vector2.ZERO)


## The membrane stretched over the spars and down to the hip: its colours deepen to the hem,
## which is bound in gold and inked outside. Each panel shares its seams on the spars.
static func _fan(b: Dictionary, tips: Array, ramp: Array, ink: Color) -> void:
	const COLS := [0.0, 0.22, 0.5, 0.78, 1.0]
	for i in tips.size():
		var last := i == tips.size() - 1
		var far: Vector3 = GunslingerWingArt.HIP if last else tips[i + 1]
		# Folded down its middle: one side to the light, one away, darkest at the spars.
		var dim: Array = [0.2, 0.0, 0.0, 0.0, 0.0] if last else [0.2, 0.0, 0.0, 0.13, 0.2]
		var pts := []
		var cols := []
		for r in ROWS.size():
			var line := []
			var tint := []
			for k in COLS.size():
				line.append(GunslingerWingArt._panel(tips[i], far, true, not last, ROWS[r], COLS[k]))
				tint.append(_hem(r, ramp, ink, dim[k]))
			pts.append(line)
			cols.append(tint)
		Tailor.sheet(b, pts, cols, GunslingerWingArt.WRIST + Vector3(0, 0, 4.0))


static func _hem(r: int, ramp: Array, ink: Color, dim: float) -> Color:
	if r >= 4:
		return GOLD if r < 6 else ink
	return Tailor.shade(ramp, ROWS[r] / 0.9).darkened(dim * minf(1.0, ROWS[r] * 2.0))


## The great membrane's last piece, from the arm down to the back and the hip.
static func _webbing(b: Dictionary, look: Dictionary) -> void:
	var pts := []
	var cols := []
	for r in ROWS.size():
		var line := []
		var tint := []
		for k in 6:
			line.append(GunslingerWingArt._root(k / 5.0, ROWS[r]))
			tint.append(_hem(r, look.fill, look.ink, 0.0))
		pts.append(line)
		cols.append(tint)
	Tailor.sheet(b, pts, cols, Vector3(0.4, 0, 4.0))


## Broad feathers fanned from the wrist over the panels, on both faces; a second, shorter
## row from ★100. They lie on the membrane's own curve, so none sinks into it.
static func _petals(b: Dictionary, tips: Array, rank: int, look: Dictionary) -> void:
	for i in tips.size() - 1:
		_petal(b, tips, i, [0.68, 0.74, 0.74, 0.78][rank], 0.84, -0.035, look.over, GOLD)
		_petal(b, tips, i, [0.68, 0.74, 0.74, 0.78][rank], 0.84, 0.035, look.over, GOLD)
		if rank > 0:
			_petal(b, tips, i, 0.48, 0.72, -0.06, look.plume, look.ink)


static func _petal(b: Dictionary, tips: Array, i: int, reach: float, wide: float, shift: float, ramp: Array, rim: Color) -> void:
	const WIDE := [0.9, 1.0, 0.95, 0.62, 0.0]
	const DOWN := [0.0, 0.35, 0.62, 0.84, 1.0]
	var pts := []
	var cols := []
	for r in DOWN.size():
		var u: float = DOWN[r]
		var fill := Tailor.shade(ramp, u)
		var line := []
		for x: float in [-1.0, -0.76, 0.0, 0.76, 1.0]:
			var crease := signf(shift) * 0.03 * (1.0 - absf(x)) * sin(PI * minf(0.2 + u, 1.0))
			line.append(_on(tips, i, lerpf(0.08 if shift < 0.0 else 0.17, reach, u), 0.5 + x * 0.5 * wide * WIDE[r]) + Vector3(0, 0, shift + crease))
		pts.append(line)
		cols.append([rim, fill.darkened(0.14), fill.lightened(0.1), fill, rim])
	Tailor.sheet(b, pts, cols, pts[2][2] - Vector3(0, 0, signf(shift) * 4.0))


static func _on(tips: Array, i: int, u: float, t: float) -> Vector3:
	return GunslingerWingArt._panel(tips[i], tips[i + 1], true, true, u, t)


static func _way(tip: Vector3) -> Vector3:
	return (tip - GunslingerWingArt.WRIST).normalized()


## What stands out behind the great membrane: tail blades, jade flames, feathers of light.
static func _behind(b: Dictionary, tips: Array, rank: int, look: Dictionary) -> void:
	if rank == 0:
		return
	var back := Vector3(0, 0, 0.05)
	if rank >= 2:
		for i in tips.size() - 1:
			var mid := (tips[i] as Vector3).lerp(tips[i + 1], 0.5)
			var span := mid.distance_to(GunslingerWingArt.WRIST)
			var dir := _way(mid)
			Cuts.quill(b, GunslingerWingArt.WRIST + dir * span * 0.62 + back, Cuts.aim(dir, REAR), span * (0.58 if rank == 2 else 0.66), 0.34 if rank == 2 else 0.42, [look.fill[1], look.plume[0], look.plume[1]], GOLD, 0.0, 0.0, false, 4)
	# The tail blades under the hip.
	var n: int = [0, 3, 3, 4][rank]
	for k in n:
		var a := deg_to_rad(-62.0 - 17.0 * k)
		var dir := Vector3(cos(a), sin(a), 0)
		var root := Vector3(0.34 - 0.1 * k, -0.02 - 0.04 * k, 0.045 + 0.01 * k)
		var long: float = [0.0, 1.22, 1.3, 1.5][rank] - 0.13 * k
		Cuts.quill(b, root, Cuts.aim(dir, REAR), long, 0.25, [look.fill[1], look.plume[0], look.plume[1]], GOLD, 0.0, 0.1, false, 4)


## The gold spars: ridged, and beyond the hem a bayonet.
static func _spars(b: Dictionary, tips: Array, rank: int, look: Dictionary) -> void:
	var wide: float = [0.85, 1.0, 1.05, 1.1][rank]
	for i in tips.size():
		var tip: Vector3 = tips[i]
		var path := []
		for u: float in [0.0, 0.3, 0.6, 0.86, 0.95]:
			path.append(GunslingerWingArt._finger(tip, u))
		var dir := _way(tip)
		var hook := Vector3(-dir.y, dir.x, 0) * (0.05 if i < tips.size() / 2 else -0.05)
		path.append(tip + dir * 0.06 + hook * 0.4)
		path.append(tip + dir * (0.3 if i == 0 else 0.22) + hook * 1.8)
		var side := [0.045, 0.05, 0.042, 0.034, 0.03, 0.08, 0.0].map(func(w: float) -> float: return w * wide)
		Cuts.blade(b, path, side, side, 0.085 * wide, [GOLD.lightened(0.42), GOLD.lightened(0.3), Color("fff8dc")], [GOLD.darkened(0.16), GOLD.darkened(0.06), GOLD], REAR)
		if rank == 2 and i == 0:
			for k in 4:
				var at := GunslingerWingArt._finger(tip, 0.24 + 0.19 * k)
				var up := (hook.normalized() + dir * 0.7).normalized()
				Tailor.horn(b, [at, at + up * 0.13, at + up * 0.2 + dir * 0.07], [0.045, 0.028, 0.0], [GOLD, Color("fff2c0")], false, 4)


## The light in the panels: a line down each feather, and from ★100 a moon by the hem.
static func _runes(b: Dictionary, tips: Array, rank: int, look: Dictionary) -> void:
	for i in tips.size() - 1:
		_light(b, 0.45 + 0.1 * i, 0.0 if look.barrel.v > 0.5 else 1.0)
		for face: float in [-1.0, 1.0]:
			var from := 0.5 if rank > 0 and face < 0.0 else 0.32
			var line := []
			for u: float in [from, lerpf(from, 0.68, 0.45), 0.68]:
				line.append(_on(tips, i, u, 0.5) + Vector3(0, 0, face * (0.078 - 0.02 * u)))
			var side := [0.0, 0.03, 0.0]
			Cuts.blade(b, line, side, side, 0.01, [look.glow], [look.glow], REAR, true)
			if rank > 0 and face < 0.0:
				Weaver.moon(b, _on(tips, i, 0.84, 0.5) + Vector3(0, 0, face * 0.02), Cuts.aim(-_way(_on(tips, i, 1.0, 0.5)), REAR), 0.095, 0.5, look.glow, true, 120.0, 0.1, null, 6)
	_light(b)


## Feathers (on the dragon's, scales) over the arm and the roots of the spars.
static func _coverts(b: Dictionary, rank: int, look: Dictionary) -> void:
	for row in [1, 2, 2, 2][rank]:
		var n: int = [6, 7, 8, 8][rank] - row
		for k in n:
			var u := float(k) / (n - 1)
			var at := GunslingerWingArt._arm(lerpf(0.98, 0.06, u))
			var a := deg_to_rad(lerpf(6.0, -96.0, pow(u, 0.75)))
			var dir := Vector3(cos(a), sin(a), 0)
			var long: float = [0.62, 0.7, 0.66, 0.76][rank] * (1.0 if row == 0 else 0.6) * (1.0 - 0.2 * u)
			var ramp: Array = look.plume if row == 0 else [look.barrel, look.over[0]]
			var wide := long * (0.42 if rank != 2 else 0.52)
			Cuts.quill(b, at + Vector3(0, 0, -0.075 - 0.035 * row - 0.005 * k), Cuts.aim(dir, REAR), long, wide, ramp, GOLD if row == 0 else look.ink, 0.0, 0.0, false, 4)
			if row == 0:
				if k == 0:
					continue
				Cuts.quill(b, at + Vector3(0, 0, 0.055 + 0.004 * k), Cuts.aim(dir, Vector3.BACK), long * 0.85, wide, look.plume, GOLD, 0.0, 0.0, false, 3)


## The arm: two lengths of gun barrel in gold bands, a claw at the thumb.
static func _arm(b: Dictionary, rank: int, look: Dictionary) -> void:
	var fat: float = [0.085, 0.095, 0.1, 0.105][rank]
	var lift := Vector3(0, 0, -0.05)
	var joints := [GunslingerWingArt.SHOULDER + lift, GunslingerWingArt.ELBOW + lift, GunslingerWingArt.WRIST + lift]
	var body: Color = look.barrel
	for k in 2:
		var from: Vector3 = joints[k]
		var to: Vector3 = joints[k + 1]
		Tailor.horn(b, [from, from.lerp(to, 0.5), to], [fat, fat * 0.9, fat], [body.darkened(0.08), body, body.lightened(0.12)], false, 8)
		for u: float in ([0.12, 0.62] if k == 0 else [0.24, 0.6]):
			var at := from.lerp(to, u)
			var along := (to - from).normalized() * 0.05
			Tailor.horn(b, [at - along, at - along * 0.7, at + along * 0.7, at + along], [fat, fat * 1.32, fat * 1.32, fat], [GOLD.darkened(0.1), GOLD.lightened(0.25), GOLD], false, 6)
	Cuts.orb(b, joints[1], fat * 1.45, GOLD, false)
	Tailor.jewel(b, joints[1] + Vector3(0, 0, -fat * 1.2), Cuts.facing(180.0), Vector3(fat * 1.5, fat * 1.5, 0.05), look.glow, GOLD, "round")
	# The thumb: a hooked blade over the joint.
	var hub: Vector3 = joints[2]
	var tall: float = [0.42, 0.5, 0.6, 0.66][rank]
	var hook := Tailor.curve([hub, hub + Vector3(-0.05, 0.5, 0) * tall, hub + Vector3(0.12, 1.05, 0) * tall], 3)
	var side := Cuts.spread([0.07, 0.085, 0.0], hook.size(), 1.0)
	Cuts.blade(b, hook, side, side, 0.06, [GOLD.lightened(0.45)], [GOLD.darkened(0.1)], REAR)
	if rank == 2:
		for k in 5:
			var u := 0.16 + 0.17 * k
			var at := GunslingerWingArt._arm(u) + lift
			var up := Vector3(-0.72, 0.7, 0) if u < 0.5 else Vector3(-0.85, 0.5, 0)
			Tailor.horn(b, [at, at + up * 0.17, at + up * 0.24 + Vector3(0.02, 0.09, 0)], [0.055, 0.035, 0.0], [GOLD, Color("fff2c0")], false, 5)


## The clockwork joint, seen from both faces: a crescent round a gear round a revolver's
## cylinder, its six chambers loaded with light.
static func _joint(b: Dictionary, at: Vector3, r: float, rank: int, look: Dictionary) -> void:
	var rear := Cuts.facing(180.0)
	if rank > 0:
		var grand: float = [0.0, 1.95, 2.0, 2.3][rank]
		Weaver.moon(b, at + Vector3(0, 0, 0.0), rear * Basis(Vector3.BACK, 0.62), r * grand, 0.3, GOLD, false, 128.0, 0.12, Color("fff6d2"), 12)
	else:
		Weaver.moon(b, at, rear * Basis(Vector3.BACK, 0.62), r * 1.7, 0.3, GOLD, false, 140.0, 0.14, Color("fff6d2"), 12)
	cylinder(b, at, r, 0.17, look.glow, NIGHT if look.barrel.v > 0.5 else Color("fff6dc"), rank > 0)


## A revolver's cylinder lying across z, [param deep] to each side of [param at].
static func cylinder(b: Dictionary, at: Vector3, r: float, deep: float, glow: Color, face: Color, teeth: bool, both := true) -> void:
	if teeth:
		Weaver.star(b, at, Basis.IDENTITY, r * 1.3, 12, GOLD.darkened(0.08), false, 0.78, 0.2)
	for side: float in ([-1.0, 1.0] if both else [-1.0]):
		var lie := Basis(Vector3.RIGHT, side * PI * 0.5)
		var top := deep
		Tailor.turn(b, at, lie, [Vector2(0.0, top), Vector2(r * 0.86, top)], [face], 12)
		Tailor.turn(b, at, lie, [Vector2(r * 0.84, top + 0.02), Vector2(r, top), Vector2(r, 0.0)], [GOLD.lightened(0.45), GOLD, GOLD.darkened(0.2)], 12)
		for k in 6:
			var a := TAU * k / 6.0 + PI / 6.0
			var seat := at + lie * Vector3(cos(a) * r * 0.55, top + 0.004, sin(a) * r * 0.55)
			if side < 0.0:
				Tailor.turn(b, seat, lie, [Vector2(0.0, 0.012), Vector2(r * 0.235, 0.004)], [GOLD.lightened(0.2), GOLD], 6)
			_light(b, float(k) / 6.0, 1.0)
			Tailor.turn(b, seat, lie, [Vector2(0.0, 0.03), Vector2(r * 0.17, 0.016)], [glow.lightened(0.85), glow.lightened(0.35)], 6, true)
		_light(b)
		Tailor.turn(b, at, lie, [Vector2(0.0, top + 0.05), Vector2(r * 0.2, top)], [GOLD.lightened(0.5), GOLD], 6)


## Sparks that drift from the hem (the shader moves them), rising as embers on the dragon's.
static func _motes(b: Dictionary, tips: Array, rank: int, look: Dictionary) -> void:
	for i in tips.size() - 1:
		for k in rank:
			var at := GunslingerWingArt._panel(tips[i], tips[i + 1], true, true, 0.9 - 0.2 * k, 0.3 + 0.4 * (k % 2)) + Vector3(0, 0, -0.1)
			GunslingerWingArt._diamond(b.glow, at, 0.03, look.glow if (i + k) % 2 == 0 else GOLD.lightened(0.3), fmod(0.37 * i + 0.21 * k, 1.0), 3.0 if rank == 2 else 2.0)
			b.glow_count += 24
	_light(b)


## The clasp between the shoulder blades: a cylinder in a crescent, half white, half black.
static func clasp(b: Dictionary, tier: String) -> void:
	var rank := GunslingerWingArt.TIERS.find(tier)
	var glow := Color(LOOKS[tier][0].glow)
	_light(b)
	var r: float = [0.17, 0.19, 0.2, 0.21][rank]
	Weaver.moon(b, Vector3(0, 0, 0.0), Cuts.facing(180.0), r * 1.75, 0.34, GOLD, false, 130.0, 0.14, Color("fff6d2"), 12)
	for side: float in [-1.0, 1.0]:
		var look := _paint(LOOKS[tier][0 if side > 0.0 else 1])
		for k in 2:
			var a := deg_to_rad(-58.0 - 22.0 * k)
			var dir := Vector3(cos(a) * side, sin(a), 0)
			Cuts.quill(b, Vector3(side * 0.05, -0.08, -0.02 - 0.01 * k), Cuts.aim(dir, REAR), 0.4 + 0.05 * rank, 0.15, look.plume, GOLD, 0.0, 0.0, false, 4)
	cylinder(b, Vector3.ZERO, r, 0.1, glow, NIGHT, rank > 0, false)
