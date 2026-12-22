extends RefCounted
## The hero pieces of the จอมเวทย์ร่ม's greatest skills (star, god, ★500 and จตุรเทพ art) for
## god_solid: the two goddesses, the crystal ฉัตร, the jewel and the sea of clouds. Umbrellas,
## petals and silk come from ParasolMeshes. Built once and cached.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const P := preload("res://combat/parasol_art/parasol_meshes.gd")
const Goddess := preload("res://combat/parasol_art/thai_goddess.gd")
const HOT := Color(1, 1, 1, 0)
const GOLD := Color("ffc94a")
const PALE := Color("fff0b8")
## The rainbow the class paints with: soft enough to stay pretty on grass in daylight.
const RAINBOW: Array[Color] = [Color("ff5a6e"), Color("ff9a5a"), Color("ffd866"), Color("7fe89a"), Color("6fd0ff"), Color("8f9cff"), Color("d08aff")]

static var _meshes := {}


static func get_mesh(kind: String) -> ArrayMesh:
	if not _meshes.has(kind):
		_meshes[kind] = _build(kind)
	return _meshes[kind]


static func _build(kind: String) -> ArrayMesh:
	if kind.begins_with("fork"):
		return _fork(int(kind.substr(4, 1)), kind.ends_with("c"))
	var b := K.Build.new()
	match kind:
		"crystal_chatra":  # faceted crystal, seven tiers
			_chatra(b, 7)
		"cloud":
			_cloud(b)
		"jewel":
			_jewel(b)
		"rain_goddess":
			Goddess.build(b, Goddess.RAIN)
		"mekhala":
			Goddess.build(b, Goddess.MEKHALA)
	return b.commit()


## A fork of lightning along +Y (from the origin to 1), crossed ribbons for SILK's mode 0:
## the path wanders 1 m sideways at scale 1, two branches leave it. [param core] the thin
## white heart of the same path.
static func _fork(variant: int, core: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var path := []
	var n := 12
	for i in n + 1:
		var t := float(i) / float(n)
		var wide := sin(t * PI) * 0.7 + 0.15
		path.append(Vector3((K.rand(float(i) * 3.7 + variant * 11.0) - 0.5) * wide, t, (K.rand(float(i) * 5.3 + variant * 7.0) - 0.5) * wide) if i > 0 and i < n else Vector3(0, t, 0))
	var width := 0.065 if core else 0.24
	for up: Vector3 in [Vector3.RIGHT, Vector3.BACK]:
		P.add_strip(st, path, width, up)
	# The bolt is stretched some ten times along Y: a branch leans out by little steps.
	for k in 3:
		var side := Vector3(-1.0 if k % 2 == variant % 2 else 1.0, 0, 0.5 - 0.5 * k)
		var branch: Array = [path[3 + k * 3]]
		for i in 3:
			branch.append((branch[i] as Vector3) + side * (0.12 + 0.2 * K.rand(float(i + k) * 1.7 + variant)) + Vector3(0, 0.05 + 0.03 * K.rand(float(i * 2 + k)), 0))
		for up: Vector3 in [Vector3.RIGHT, Vector3.BACK]:
			P.add_strip(st, branch, width * 0.55, up)
	return st.commit()


## ฉัตรแก้ว: tiers of cut crystal growing smaller towards a spire, each with a deep valance,
## gold hems and a fringe of leaves. The foot at the origin, the widest tier of radius 1.
static func _chatra(b: K.Build, tiers: int) -> void:
	var silk := Color.WHITE
	var shade := Color(0.66, 0.86, 0.92)
	var sides := 12
	var y := 1.55
	b.emit = 0.75
	b.tube([Vector3.ZERO, Vector3(0, 0.1, 0), Vector3(0, 0.16, 0), Vector3(0, 1.6, 0)], [0.1, 0.08, 0.045, 0.045], 8, GOLD, PALE)
	for t in tiers:
		var f := float(t) / float(tiers)
		var r := lerpf(1.0, 0.26, pow(f, 0.85))
		var roof := r * 0.34
		var drop := r * 0.2 + 0.04
		var next := lerpf(1.0, 0.26, pow(float(t + 1) / float(tiers), 0.85)) * 0.5 if t < tiers - 1 else 0.05
		for j in sides:
			var a0 := TAU * float(j) / float(sides)
			var a1 := TAU * float(j + 1) / float(sides)
			var o0 := Vector3(sin(a0), 0, cos(a0))
			var o1 := Vector3(sin(a1), 0, cos(a1))
			var c := silk if j % 2 == 0 else shade.lerp(silk, 0.5)
			var top := Vector3.UP * (y + roof)
			var rim := Vector3.UP * y
			var low := Vector3.UP * (y - drop)
			b.emit = 0.3
			# The roof of the tier, concave, and the valance hanging from it.
			var mid_r := lerpf(next, r, 0.5)
			var mid := Vector3.UP * (y + roof * 0.34)
			b.quad(o0 * next + top, o0 * mid_r + mid, o1 * mid_r + mid, o1 * next + top, shade, c)
			b.quad(o0 * mid_r + mid, o0 * r + rim, o1 * r + rim, o1 * mid_r + mid, c, c)
			b.emit = 0.45
			b.quad(o0 * r + rim, o0 * r * 0.99 + low, o1 * r * 0.99 + low, o1 * r + rim, c, shade)
			b.emit = 0.9
			var h := 0.028 + 0.02 * r
			b.quad(o0 * r * 1.015 + rim + Vector3.UP * h * 0.5, o0 * r * 1.015 + rim - Vector3.UP * h * 0.5, o1 * r * 1.015 + rim - Vector3.UP * h * 0.5, o1 * r * 1.015 + rim + Vector3.UP * h * 0.5, PALE, GOLD)
			b.quad(o0 * r * 1.01 + low + Vector3.UP * h, o0 * r * 1.01 + low, o1 * r * 1.01 + low, o1 * r * 1.01 + low + Vector3.UP * h, PALE, GOLD)
			# A leaf of the fringe under each panel.
			var m := (o0 + o1).normalized() * r + low
			var w := (o1 - o0) * r * 0.24
			b.quad(m, m + w + Vector3.DOWN * 0.06, m + Vector3.DOWN * (0.13 + 0.05 * r), m - w + Vector3.DOWN * 0.06, GOLD, PALE)
			# A shard of light standing on the rim.
			b.emit = 1.0
			b.tri(o0 * r + rim + w * 0.5, o0 * r + rim - w * 0.5, o0 * r * 1.06 + rim + Vector3.UP * (0.1 + 0.14 * r), Color(1, 1, 1, 0.3), Color(1, 1, 1, 0.3), HOT)
		y += roof + drop + 0.05
	b.emit = 0.95
	var s := y - 0.12
	b.tube([Vector3(0, s - 0.1, 0), Vector3(0, s, 0), Vector3(0, s + 0.06, 0), Vector3(0, s + 0.12, 0), Vector3(0, s + 0.2, 0), Vector3(0, s + 0.85, 0)], [0.05, 0.11, 0.05, 0.08, 0.04, 0.0], 8, GOLD, PALE)
	b.emit = 1.0
	b.ball(Vector3(0, s + 0.3, 0), Vector3.ONE * 0.07, HOT, Color.WHITE, 6, 4)


## A toon cloud: a bank of round billows, bright on top and coloured under (radius ~1.6).
static func _cloud(b: K.Build) -> void:
	b.emit = 0.45
	var billows := [[0.0, 0.0, 0.0, 0.72], [-0.75, -0.08, 0.12, 0.55], [0.8, -0.06, 0.08, 0.58], [-1.35, -0.2, 0.02, 0.36], [1.4, -0.18, 0.0, 0.38], [0.35, 0.18, -0.35, 0.55], [-0.4, 0.1, -0.35, 0.5], [0.25, -0.18, 0.5, 0.42], [-0.45, -0.2, 0.48, 0.36]]
	for c in billows:
		var r := float(c[3])
		b.ball(Vector3(c[0], c[1], c[2]), Vector3(r, r * 0.78, r), Color.WHITE, Color(0.62, 0.86, 0.9), 9, 6)


## ดวงแก้วมณี: a cut jewel on a cup of gold petals, centred on the origin, radius ~1.
static func _jewel(b: K.Build) -> void:
	var rows := [[1.0, 0.0], [0.72, 0.55], [0.18, 0.95], [-0.42, 0.72], [-0.95, 0.0]]
	for i in rows.size() - 1:
		for j in 8:
			var o := 0.5 if i % 2 == 1 else 0.0
			var a0 := TAU * (float(j) + o * 0.0) / 8.0
			var a1 := TAU * float(j + 1) / 8.0
			var y0 := float(rows[i][0])
			var y1 := float(rows[i + 1][0])
			var r0 := float(rows[i][1])
			var r1 := float(rows[i + 1][1])
			var tone := 0.0 if (i + j) % 3 == 0 else (0.75 if (i + j) % 3 == 1 else 1.0)
			b.emit = 0.95
			var c := Color(0.75, 1.0, 0.96, tone)
			b.quad(Vector3(sin(a0) * r0, y0, cos(a0) * r0), Vector3(sin(a0) * r1, y1, cos(a0) * r1), Vector3(sin(a1) * r1, y1, cos(a1) * r1), Vector3(sin(a1) * r0, y0, cos(a1) * r0), c, c)
	b.emit = 0.8
	for k in 7:
		var a := TAU * float(k) / 7.0
		var out := Vector3(sin(a), 0, cos(a))
		var side := Vector3(cos(a), 0, -sin(a)) * 0.34
		b.quad(Vector3(0, -1.15, 0), out * 0.8 + side + Vector3.DOWN * 0.7, out * 1.18 + Vector3.DOWN * 0.1, out * 0.8 - side + Vector3.DOWN * 0.7, GOLD, PALE)
