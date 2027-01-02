extends RefCounted
## What the Lancer's war god leaves in the air and on the ground (chatur_indra_vajra.gd):
## the change, the stamp, the four thrusts, the last fourfold thrust and the armour's gold
## flakes. Cosmetic only. Everything hangs on GodRangedKit roots on the field (one clock a
## root, one draw a piece), so nothing outlives its seconds; meshes are built once.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const WAVE := preload("res://shaders/war_god_wave.gdshader")
const STREAK := preload("res://shaders/war_god_streak.gdshader")
const GOLD := {"c_core": Color("fffbe0"), "c_mid": Color("ffc93c"), "c_edge": Color("b05a08")}
const HUES: Array[Color] = [Color("ff7a1e"), Color("5fd0ff"), Color("a06cff"), Color("ffd84a")]
const HITS := [{"c_core": Color("fff2b0"), "c_mid": Color("ff7a1e"), "c_edge": Color("c81800")}, {"c_core": Color("ffffff"), "c_mid": Color("7fdcff"), "c_edge": Color("1f78e8")},
	{"c_core": Color("ffffff"), "c_mid": Color("b48cff"), "c_edge": Color("5a1ee0")}, {"c_core": Color("ffffff"), "c_mid": Color("ffe27a"), "c_edge": Color("e08a10")}]
## The fan of a thrust (half its angle) as the rules strike it.
const ARC := 1.05

static var _meshes := {}


static func warm(slicer: SceneTree = null) -> void:
	for kind in ["fan", "disc", "pierce", "spiral", "whirl", "arc", "flake", "tongue", "lance"]:
		mesh(kind)
		await FrameSlicer.pace(slicer)
	for kind in ["quad", "ice"]:
		K.mesh(kind)
		await FrameSlicer.pace(slicer)


static func mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		_meshes[kind] = _build(kind)
	return _meshes[kind]


static func _build(kind: String) -> Mesh:
	match kind:
		"fan": return _sheet(ARC + 0.1, 20)
		"disc": return _sheet(PI, 40)
		"pierce": return _pierce()
		"spiral": return _spiral()
		"whirl": return _whirl()
		"arc": return _arc()
		"tongue": return _tongue()
		"lance": return _lance()
	return _flake()


## A sector of radius 1 on the ground round +Z (a whole disc at PI), UV = its x and z.
static func _sheet(half: float, segs: int) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segs:
		var a0 := lerpf(-half, half, float(i) / segs)
		var a1 := lerpf(-half, half, float(i + 1) / segs)
		for p: Vector2 in [Vector2.ZERO, Vector2(sin(a1), cos(a1)), Vector2(sin(a0), cos(a0))]:
			st.set_normal(Vector3.UP)
			st.set_uv(p)
			st.add_vertex(Vector3(p.x, 0, p.y))
	return st.commit()


static func _strip(st: SurfaceTool, way: Array, sides: Array, el: float, no: float) -> void:
	var n := way.size() - 1
	for i in n:
		for c: Array in [[i, 0.0], [i, 1.0], [i + 1, 1.0], [i, 0.0], [i + 1, 1.0], [i + 1, 0.0]]:
			var at: int = c[0]
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(c[1], float(at) / n))
			st.set_uv2(Vector2(el, no))
			st.add_vertex((way[at] as Vector3) + (sides[at] as Vector3) * (float(c[1]) * 2.0 - 1.0))


## A spear head and its trail along +Z, 1 long and 1 wide: three cards round one axis
## (war_god_streak mode 0 cuts each element's own shape out of them).
static func _pierce() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for turn in 3:
		var a := PI * turn / 3.0
		var side := Vector3(cos(a), sin(a), 0) * 0.5
		_strip(st, [Vector3.ZERO, Vector3(0, 0, 0.5), Vector3(0, 0, 1)], [side, side, side], 0.0, turn)
	return st.commit()


## The four elements leave the four spears and wind into one: along +Z, 1 long; x and y in
## metres (they start where the spears of the "release" pose point).
static func _spiral() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 36
	for e in 4:
		var a0: float = [PI * 1.14, -PI * 0.14, PI * 0.8, PI * 0.2][e]
		var way := []
		for i in n + 1:
			var t := float(i) / n
			var a := a0 + t * t * 13.0
			# Wide of the giant's shoulders first, so that they show from behind it too.
			var r := (0.95 + 0.5 * smoothstep(0.0, 0.2, t) - 1.13 * smoothstep(0.2, 0.62, t)) * (1.0 - 0.8 * smoothstep(0.88, 1.0, t))
			way.append(Vector3(cos(a) * r, sin(a) * r, t))
		# Two crossed strips each: a body from every side.
		for turn in 2:
			var sides := []
			for i in n + 1:
				var t := float(i) / n
				var a := a0 + t * t * 13.0 + (0.0 if turn == 0 else PI * 0.5)
				var w := lerpf(0.2, 0.44, smoothstep(0.0, 0.3, t)) * (1.0 - 0.6 * smoothstep(0.88, 1.0, t))
				sides.append(Vector3(cos(a) * w, sin(a) * w, 0))
			_strip(st, way, sides, e, float(e) + turn * 0.5)
	return st.commit()


## Eight ribbons, two of each element, that wind up and out from the origin like an opening
## flower: radius 1, height about 0.7.
static func _whirl() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 18
	for i in 8:
		var a0 := TAU * i / 8.0
		var way := []
		var sides := []
		for j in n + 1:
			var t := float(j) / n
			var a := a0 + t * 2.5
			var r := 0.08 + 0.92 * pow(t, 0.8)
			var up := 0.06 + 0.72 * pow(t, 1.5) * (1.0 - 0.25 * t)
			way.append(Vector3(cos(a) * r, up, sin(a) * r))
			var w := 0.17 * sin(PI * clampf(t * 0.9 + 0.1, 0.0, 1.0)) + 0.015
			sides.append(Vector3(-cos(a) * 0.55, 0.84, -sin(a) * 0.55) * w)
		_strip(st, way, sides, i % 4, i)
	return st.commit()


## A link of lightning along +Z, 1 long, two crossed strips 1 wide.
static func _arc() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for turn in 2:
		var side := Vector3.RIGHT if turn == 0 else Vector3.UP
		_strip(st, [Vector3.ZERO, Vector3(0, 0, 0.5), Vector3(0, 0, 1)], [side * 0.5, side * 0.5, side * 0.5], 2.0, turn)
	return st.commit()


## A tongue of flame standing on the ground (god_solid): a curved leaf, two crossed.
static func _tongue() -> Mesh:
	var b := K.Build.new()
	b.emit = 1.0
	for turn in 3:
		b.xf = Transform3D(Basis(Vector3.UP, TAU * turn / 3.0), Vector3.ZERO)
		var way := [Vector3(0, 0, 0.1), Vector3(0, 0.34, 0.26), Vector3(0, 0.72, 0.16), Vector3(0, 1.2 - 0.18 * turn, 0.34)]
		var wide := [0.16, 0.25, 0.15, 0.0]
		for layer in 2:
			var s := 1.0 - 0.45 * layer
			var tone: Color = [Color("f0350a"), Color("ffb020")][layer]
			var top: Color = [Color("ff7a14"), Color("fff0a0")][layer]
			for i in 3:
				var p0: Vector3 = way[i] * Vector3(1, 0.4 + 0.6 * s, 1)
				var p1: Vector3 = way[i + 1] * Vector3(1, 0.4 + 0.6 * s, 1)
				var off := Vector3(0, 0, 0.012 * layer)
				var w0 := Vector3(float(wide[i]) * s, 0, 0)
				var w1 := Vector3(float(wide[i + 1]) * s, 0, 0)
				for side: float in ([1.0, -1.0] if layer == 1 else [1.0]):
					b.quad(p0 - w0 + off * side, p0 + w0 + off * side, p1 + w1 + off * side, p1 - w1 + off * side, tone.lerp(top, i / 3.0), tone.lerp(top, (i + 1) / 3.0))
	return b.commit()


## A chip of the golden armour.
static func _flake() -> Mesh:
	var b := K.Build.new()
	var hi := Color("ffe48a")
	var lo := Color("f0a020")
	var tip := Vector3(0, 0.5, 0)
	var foot := Vector3(0, -0.5, 0)
	for z: float in [0.08, -0.08]:
		b.tri(tip, Vector3(-0.26, 0.05, 0), Vector3(0, 0, z), hi, hi, hi)
		b.tri(tip, Vector3(0, 0, z), Vector3(0.26, 0.05, 0), lo, lo, lo)
		b.tri(foot, Vector3(0, 0, z), Vector3(-0.26, 0.05, 0), lo, lo, lo)
		b.tri(foot, Vector3(0.26, 0.05, 0), Vector3(0, 0, z), hi, hi, hi)
	return b.commit()


## The lancer's own spear in gold, point down at the origin, 3.4 m tall.
static func _lance() -> Mesh:
	var b := K.Build.new()
	var gold := Color("ffc93c")
	var pale := Color("fff0b0")
	b.tube([Vector3(0, 0.8, 0), Vector3(0, 3.3, 0)], [0.055, 0.055], 6, Color("2358e0"), Color("2358e0"))
	for y: float in [0.86, 1.5, 2.5, 3.3]:
		b.ball(Vector3(0, y, 0), Vector3(0.11, 0.09, 0.11), gold, gold, 8, 4)
	for turn in 2:
		b.xf = Transform3D(Basis(Vector3.UP, PI * 0.5 * turn), Vector3.ZERO)
		for s: float in [1.0, -1.0]:
			b.tri(Vector3(0, 0, 0), Vector3(0.2 * s, 0.55, 0), Vector3(0, 0.6, 0.05), pale, gold, pale)
			b.tri(Vector3(0.2 * s, 0.55, 0), Vector3(0, 0.95, 0), Vector3(0, 0.6, 0.05), gold, gold, pale)
			b.tri(Vector3(0, 0, 0), Vector3(0, 0.6, -0.05), Vector3(0.2 * s, 0.55, 0), pale, pale, gold)
			b.tri(Vector3(0.2 * s, 0.55, 0), Vector3(0, 0.6, -0.05), Vector3(0, 0.95, 0), gold, pale, gold)
			b.tri(Vector3(0.05 * s, 0.85, 0), Vector3(0.34 * s, 0.62, 0), Vector3(0.12 * s, 1.0, 0), gold, pale, gold)
	return b.commit()


# ---------------------------------------------------------------------------
# Roots
# ---------------------------------------------------------------------------
static func root(field: Node3D, at: Vector3, yaw: float, seconds: float, label: String) -> GodRangedKit:
	if not is_instance_valid(field):
		return null
	var g := K.open(field, at, seconds, "WarGod" + label, at)
	if g:
		g.rotation = Vector3(0, yaw, 0)
	return g


## Gold flakes thrown up round the giant: [param up] how fast they rise.
static func flakes(g: GodRangedKit, many: int, wide: float, tall: float, up: float, start: float, seconds: float, inward := false) -> void:
	var xf := []
	var cd := []
	for i in many:
		var a := i * K.GOLDEN
		var r := wide * sqrt((i + 0.5) / many)
		var y := tall * K.rand(i + 0.3)
		xf.append(Transform3D(Basis.from_euler(Vector3(K.rand(i) * TAU, a, 0)).scaled(Vector3.ONE * lerpf(0.22, 0.6, K.rand(i + 7.0))), Vector3(sin(a) * r, y, cos(a) * r)))
		cd.append(Color(seconds * 0.35 * K.rand(i + 3.0), K.rand(i + 11.0), 0, 0))
	g.swarm(mesh("flake"), K.SOLID, {"motion": 3, "hold": seconds * 0.65, "drift": Vector3(0, up, 0), "sway": -0.7 if inward else 0.7, "tumble": 7.0, "rim": 0.4, "glow": Color("fff2c0"), "shadow": Color("8a4a10")},
		xf, cd, start, seconds, {"fin": 0.05, "fout": 0.3})


# ---------------------------------------------------------------------------
# The change
# ---------------------------------------------------------------------------
## From the release: light drawn in to the lancer, plates of gold whirling up ([param before]
## seconds until the stamp).
static func change(field: Node3D, at: Vector3, yaw: float, before: float, lean: bool) -> void:
	var g := root(field, at, yaw, before + 0.3, "Change")
	if not g:
		return
	g.add(mesh("disc"), WAVE, {"kind": 6, "arc": 3.2, "seed": 3.0}, Vector3.UP * 0.07, Vector3.ONE * 6.5, Vector3.ZERO, 0.0, before + 0.1, {"fin": 0.05, "fout": 0.1})
	if lean:
		return
	g.add(K.mesh("helix"), K.VEIL, GOLD.merged({"mode": 16, "p1": 3.0, "p2": 1.0, "gain": 0.9}), Vector3.UP * 0.1, Vector3(2.6, 2.7, 2.6), Vector3.ZERO, 0.0, before + 0.1,
		{"fin": 0.05, "fout": 0.2, "spin": Vector3(0, -5.0, 0), "to": Vector3(1.25, 1.1, 1.25)})
	flakes(g, 22, 3.2, 1.6, 7.5, 0.0, before + 0.25, true)


static func stamp(field: Node3D, at: Vector3, yaw: float, foes: Array, lean: bool) -> void:
	var g := root(field, at, yaw, 1.3, "Stamp")
	if not g:
		return
	g.add(mesh("disc"), WAVE, {"kind": 4, "arc": 3.2, "span": 7.0, "seed": 1.0}, Vector3.UP * 0.08, Vector3.ONE * 7.0, Vector3.ZERO, 0.0, 1.2, {"fin": 0.01, "fout": 0.2})
	if not lean:
		var xf := []
		var cd := []
		for i in 12:
			var a := TAU * i / 12.0
			xf.append(K.card(Vector3(sin(a), 0.12, cos(a)) * Vector3(3.0, 1, 3.0), 0.95, Vector3(sin(a), 0.35, cos(a))))
			cd.append(Color(0.0, K.rand(i), 0.7 + 0.6 * K.rand(i + 5.0), 0))
		g.swarm(K.mesh("quad"), K.VEIL, {"mode": 8, "billboard": true, "burst": 5.0, "grow": Vector2(0.6, 1.5), "life": 0.6, "c_core": Color("fff3cf"), "c_mid": Color("e8c88a"), "c_edge": Color("9a7440"), "gain": 0.75}, xf, cd, 0.0, 0.6, {"fin": 0.01, "fout": 0.3})
	hits(field, foes, 3, 0.0, lean)


# ---------------------------------------------------------------------------
# The four thrusts
# ---------------------------------------------------------------------------
## The spear [param el] goes through from [param neck] to [param tip] (world), the ground
## before the giant answers. [param foes] those it struck, nearest first.
static func thrust(field: Node3D, el: int, at: Vector3, yaw: float, neck: Vector3, tip: Vector3, reach: float, foes: Array, lean: bool) -> void:
	var g := root(field, at, yaw, 1.05, "Thrust%d" % el)
	if not g:
		return
	var seed := randf() * 40.0
	var seconds: float = [0.72, 0.95, 0.6, 0.62][el]
	g.add(mesh("fan"), WAVE, {"kind": el, "arc": ARC, "span": reach, "seed": seed}, Vector3.UP * (0.07 + 0.01 * el), Vector3.ONE * reach, Vector3.ZERO, 0.0, seconds, {"fin": 0.01, "fout": 0.12})
	# A spear of the element shoots out of the giant's own, down over the foes to the end of
	# its reach.
	var back := Transform3D(Basis(Vector3.UP, yaw), at).affine_inverse()
	var from := (back * neck).lerp(back * tip, 0.35)
	from.z = minf(from.z, 1.6)
	var way := Vector3(0, 0.7, reach + 1.0) - from
	g.add(mesh("pierce"), STREAK, {"mode": 0, "element": float(el), "seed": seed, "life": 0.42}, from, Vector3(2.5, 2.5, way.length()), Vector3(-asin(clampf(way.normalized().y, -1.0, 1.0)), atan2(way.x, way.z), 0), 0.0, 0.42, {"fin": 0.005, "fout": 0.06, "priority": 1})
	if not lean:
		match el:
			0: _flames(g, reach, seed)
			1: _crystals(g, reach, seed)
			3: _lances(g, reach)
	if el == 2 and not foes.is_empty():
		_links(g, back, tip, foes)
	hits(field, foes, el, 0.03, lean)


## Tongues of fire spring up along the fan, near to far.
static func _flames(g: GodRangedKit, reach: float, seed: float) -> void:
	var xf := []
	var cd := []
	for i in 13:
		var t := (i + 0.5) / 13.0
		var a := (fposmod(i * 0.618 + seed, 1.0) * 2.0 - 1.0) * ARC * 0.82
		var r := reach * lerpf(0.3, 0.93, sqrt(t))
		var s := lerpf(1.0, 1.9, K.rand(i + seed)) * lerpf(0.8, 1.1, t)
		xf.append(K.standing(Vector3(sin(a) * r, 0, cos(a) * r), Vector3(s * 0.85, s * 1.5, s * 0.85), a))
		cd.append(Color(0.16 * r / reach, K.rand(i), 0, 0))
	g.swarm(mesh("tongue"), K.SOLID, {"motion": 2, "hold": 0.3, "rim": 0.0}, xf, cd, 0.0, 0.8, {"fin": 0.01, "fout": 0.2})


## Ice bursts out of the ground in ranks that grow with the distance.
static func _crystals(g: GodRangedKit, reach: float, seed: float) -> void:
	var xf := []
	var cd := []
	var i := 0
	for row: Array in [[0.36, 3, 0.6], [0.6, 4, 0.82], [0.86, 5, 1.05]]:
		for j in int(row[1]):
			var a := (float(j) / (int(row[1]) - 1) * 2.0 - 1.0) * ARC * 0.8 + (K.rand(i + seed) - 0.5) * 0.2
			var r := reach * float(row[0]) * lerpf(0.94, 1.06, K.rand(i + 2.0))
			var s := float(row[2]) * lerpf(0.75, 1.1, K.rand(i + 9.0))
			xf.append(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.42) * Basis(Vector3.UP, i * 1.3) * Basis.from_scale(Vector3.ONE * s), Vector3(sin(a) * r, 0, cos(a) * r)))
			cd.append(Color(0.15 * r / reach, K.rand(i), 0, 0))
			i += 1
	g.swarm(K.mesh("ice"), K.SOLID, {"motion": 2, "hold": 0.5, "tint": Color("a8e6ff"), "glow": Color("ffffff"), "shadow": Color("2a78d8"), "rim": 0.7}, xf, cd, 0.0, 1.0, {"fin": 0.01, "fout": 0.25})


## Points of light thrown up where the lances of light run out.
static func _lances(g: GodRangedKit, reach: float) -> void:
	var xf := []
	var cd := []
	for i in 7:
		var a := (i - 3.0) / 3.25 * ARC
		var r := reach * (0.96 - absf(i - 3.0) * 0.035)
		xf.append(K.card(Vector3(sin(a) * r, 0.5, cos(a) * r), 1.25))
		cd.append(Color(0.14 + absf(i - 3.0) * 0.03, K.rand(i), 0, 0))
	g.swarm(K.mesh("quad"), K.VEIL, (HITS[3] as Dictionary).merged({"mode": 10, "billboard": true, "life": 0.42, "gain": 1.3}), xf, cd, 0.0, 0.7, {"fin": 0.01, "fout": 0.1})


## Lightning from the spear's point to the first foe and on from foe to foe.
static func _links(g: GodRangedKit, back: Transform3D, tip: Vector3, foes: Array) -> void:
	var xf := []
	var cd := []
	var from := back * tip
	for i in mini(foes.size(), 7):
		var foe: Node3D = foes[i]
		if not is_instance_valid(foe):
			continue
		var to: Vector3 = back * _chest(foe)
		var way := to - from
		if way.length() > 0.2:
			var basis := Basis.looking_at(way, Vector3.UP if absf(way.normalized().y) < 0.95 else Vector3.RIGHT, true)
			xf.append(Transform3D(basis * Basis.from_scale(Vector3(1.1, 1.1, way.length())), from))
			cd.append(Color(0.03 * i, K.rand(i), 0, 0))
		from = to
	if not xf.is_empty():
		g.swarm(mesh("arc"), STREAK, {"mode": 3, "element": 2.0, "life": 0.36, "seed": randf() * 9.0}, xf, cd, 0.0, 0.6, {"fin": 0.005, "fout": 0.1})


static func _chest(foe: Node3D) -> Vector3:
	return (foe as Mob).hit_point() if foe is Mob else foe.global_position + Vector3.UP * 1.1


## A clear star on everyone struck: one draw for all of them.
static func hits(field: Node3D, foes: Array, el: int, start: float, lean: bool) -> void:
	if foes.is_empty():
		return
	var g: GodRangedKit = null
	var xf := []
	var cd := []
	for i in mini(foes.size(), 6 if lean else 12):
		var foe: Node3D = foes[i]
		if not is_instance_valid(foe):
			continue
		if g == null:
			g = root(field, Vector3.ZERO, 0.0, 0.5, "Hits")
			if g == null:
				return
		xf.append(K.card(_chest(foe), 1.9))
		cd.append(Color(0.0, K.rand(i), 0, 0))
	if g:
		g.swarm(K.mesh("quad"), K.VEIL, (HITS[el] as Dictionary).merged({"mode": 10, "billboard": true, "life": 0.34, "gain": 1.4, "grow": Vector2(0.5, 1.25)}), xf, cd, start, 0.36, {"fin": 0.005, "fout": 0.1, "priority": 1})


# ---------------------------------------------------------------------------
# The last thrust
# ---------------------------------------------------------------------------
## The held breath: the light of the field runs to the giant's feet.
static func breath(field: Node3D, at: Vector3, yaw: float, seconds: float) -> void:
	var g := root(field, at, yaw, seconds + 0.1, "Breath")
	if g:
		g.add(mesh("disc"), WAVE, {"kind": 7, "arc": 3.2, "seed": 8.0}, Vector3.UP * 0.07, Vector3.ONE * 9.0, Vector3.ZERO, 0.0, seconds, {"fin": 0.1, "fout": 0.1})


## The four beams from the spears' middle [param from] to where they burst, [param wait]
## seconds from now.
static func beams(field: Node3D, from: Vector3, to: Vector3, wait: float, seconds: float) -> void:
	var way := to - from
	var g := root(field, from, 0.0, wait + seconds + 0.1, "Beams")
	if not g:
		return
	g.basis = Basis.looking_at(way, Vector3.UP, true)
	g.add(mesh("spiral"), STREAK, {"mode": 1}, Vector3.ZERO, Vector3(2.7, 2.7, way.length()), Vector3.ZERO, wait, seconds, {"fin": 0.005, "fout": 0.08, "priority": 2})


## The burst: the four elements open over [param reach] metres round the caster, their
## flower standing where the beams met.
static func burst(field: Node3D, at: Vector3, yaw: float, heart: Vector3, reach: float, foes: Array, lean: bool) -> void:
	var g := root(field, at, yaw, 1.9, "Burst")
	if not g:
		return
	var hub := Transform3D(Basis(Vector3.UP, yaw), at).affine_inverse() * heart
	hub.y = 0.0
	g.add(mesh("disc"), WAVE, {"kind": 5, "arc": 3.2, "span": reach, "seed": 5.0}, hub * 0.4 + Vector3.UP * 0.08, Vector3.ONE * reach, Vector3.ZERO, 0.0, 1.15, {"fin": 0.01, "fout": 0.2})
	g.add(mesh("whirl"), STREAK, {"mode": 2}, hub + Vector3.UP * 0.1, Vector3(7.2, 9.0, 7.2), Vector3.ZERO, 0.0, 0.95, {"grow": 0.22, "from": 0.2, "spin": Vector3(0, -2.6, 0), "to": Vector3(1.2, 1.1, 1.2), "fin": 0.01, "fout": 0.15, "priority": 1})
	g.add(K.mesh("quad"), K.VEIL, {"mode": 0, "billboard": true, "p1": 1.3, "gain": 0.85, "c_core": Color("ffffff"), "c_mid": Color("fff0b8"), "c_edge": Color("ffc23c")}, hub + Vector3.UP * 2.4, Vector3.ONE * 3.6, Vector3.ZERO, 0.0, 0.26, {"fin": 0.005, "fout": 0.2, "to": Vector3.ONE * 1.4, "priority": 2})
	if not lean:
		var xf := []
		var cd := []
		for i in 14:
			var a := TAU * i / 14.0 + 0.2
			var r := lerpf(4.6, 6.4, K.rand(i + 1.0))
			var s := lerpf(0.8, 1.35, K.rand(i + 4.0))
			xf.append(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.5) * Basis(Vector3.UP, i * 1.3) * Basis.from_scale(Vector3.ONE * s), hub + Vector3(sin(a) * r, 0, cos(a) * r)))
			cd.append(Color(0.05 + 0.08 * K.rand(i), K.rand(i), 0, 0))
		var ice := [[], []]
		var fire := [[], []]
		for i in xf.size():
			var to: Array = ice if i % 2 == 0 else fire
			(to[0] as Array).append(xf[i] if i % 2 == 0 else (xf[i] as Transform3D) * Transform3D(Basis.from_scale(Vector3.ONE * 1.8), Vector3.ZERO))
			(to[1] as Array).append(cd[i])
		g.swarm(K.mesh("ice"), K.SOLID, {"motion": 2, "hold": 0.75, "tint": Color("a8e6ff"), "glow": Color("ffffff"), "shadow": Color("2a78d8"), "rim": 0.7}, ice[0], ice[1], 0.0, 1.35, {"fin": 0.01, "fout": 0.3})
		g.swarm(mesh("tongue"), K.SOLID, {"motion": 2, "hold": 0.5, "rim": 0.0}, fire[0], fire[1], 0.0, 1.1, {"fin": 0.01, "fout": 0.3})
	if not foes.is_empty():
		_links(g, Transform3D(Basis(Vector3.UP, yaw), at).affine_inverse(), heart + Vector3.UP * 1.5, foes)
	hits(field, foes, 3, 0.02, lean)


## The armour gives way: chips of gold rise from where the giant stood.
static func shed(field: Node3D, at: Vector3, yaw: float, lean: bool) -> void:
	var g := root(field, at, yaw, 1.7, "Shed")
	if not g:
		return
	flakes(g, 12 if lean else 30, 2.4, 5.6, 2.6, 0.0, 1.6)
	g.add(mesh("disc"), WAVE, {"kind": 4, "arc": 3.2, "span": 5.0, "seed": 2.0}, Vector3.UP * 0.08, Vector3.ONE * 3.6, Vector3.ZERO, 0.45, 0.8, {"fin": 0.02, "fout": 0.2})
