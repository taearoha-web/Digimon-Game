extends Node3D
## The priest's Lv.100 and ★100 wings (the later pairs have their own art): an angel's
## feathered pair, ivory falling to azure, on a gold arm with a stained-glass rose at the
## wrist; at ★100 the seraph's six, the great pair burning to gold at the tips over two
## lesser azure ones, with a rose window of light between the shoulders.
## Feathers wear the bard's feather shader (gold rims and shafts, SongWingArt), arms and
## glass ParasolWingArt's painted one; DragonWingArt's clips drive beat, fold and air.

const G := preload("res://characters/gunslinger_wing_art.gd")
const FIT := G.FIT
const BACK := G.BACK
const PIVOT := G.PIVOT
const GOLD := Color("f4c65a")
const GOLD_LIGHT := Color("ffe9a8")
const GLASS := [Color("4a9cff"), Color("ffd25a"), Color("ff7a9a"), Color("62e0d0")]
## Per tier: size, beat, and each pair as [turn, scale, forward sweep, share of the beat].
const TIERS := {
	"lv100": {"size": 0.7, "beat": 15.0, "pairs": [[0.0, 1.0, 24.0, 1.0]]},
	"star100": {"size": 0.78, "beat": 16.0, "pairs": [[10.0, 1.0, 24.0, 1.0], [-40.0, 0.84, 32.0, 0.7], [-80.0, 0.68, 44.0, 0.45]]},
}

@export var beat := 0.0:
	set(value):
		beat = value
		_place()
@export var fold := 0.0:
	set(value):
		fold = value
		_place()
@export var air := 0.0:
	set(value):
		air = value
		_place()

var tier := "lv100"
var _fit: Node3D
var _wings: Array[Node3D] = []
static var _meshes := {}
static var _mats := {}


static func build(p_tier: String, light := false) -> Node3D:
	var art := (load("res://characters/regalia/wings/priest_wings.gd") as GDScript).new() as Node3D
	art.set("tier", p_tier if TIERS.has(p_tier) else "lv100")
	art.name = "Wings_priest" if p_tier == "lv100" else "Wings_star_priest"
	art.call("_make", light)
	return art


func _make(light: bool) -> void:
	var still := light or GameSettings.quality == 0
	_fit = Node3D.new()
	_fit.name = "Fit"
	_fit.scale = Vector3.ONE * FIT
	_fit.position = BACK
	add_child(_fit)
	var pairs: Array = TIERS[tier].pairs
	for k in pairs.size():
		for side in [1.0, -1.0]:
			var mi := _part("Wing%s%s" % ["L" if side > 0.0 else "R", "" if k == 0 else str(k + 1)], wing_mesh(tier, mini(k, 1)), feather_material(tier, mini(k, 1), still), still)
			mi.set_meta("side", side)
			_wings.append(mi)
	var harness := _part("Harness", harness_mesh(tier), null, still)
	harness.position = Vector3(0, PIVOT.y - 0.02, PIVOT.z + 0.01)
	_place()
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	add_child(player)
	player.add_animation_library("", DragonWingArt._clips())
	player.play("Idle")


func _part(part: String, mesh: ArrayMesh, feathers: Material, still: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = part
	mi.mesh = mesh
	mi.set_surface_override_material(0, ParasolWingArt.silk_material("lv100", still))
	if feathers != null:
		mi.set_surface_override_material(1, feathers)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("no_outline", true)
	_fit.add_child(mi)
	return mi


func _place() -> void:
	var spec: Dictionary = TIERS[tier]
	var pairs: Array = spec.pairs
	if _fit == null or _wings.size() < pairs.size() * 2:
		return
	for k in pairs.size():
		var row: Array = pairs[k]
		var size: float = float(spec.size) * float(row[1]) * lerpf(1.0, 0.66, fold)
		# Raised they fan out; folded every pair hangs down the back, one over another.
		var turn := lerpf(float(row[0]) + beat * float(spec.beat) * float(row[3]) - 4.0, -84.0 - 7.0 * k, fold)
		var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold - 8.0 * air), deg_to_rad(float(row[2]) + (54.0 - float(row[2])) * fold), deg_to_rad(turn)))
		var across := Basis(Vector3.BACK, PI * 0.28) * Basis.from_scale(Vector3(1.0, lerpf(1.0, 0.55, fold), 1.0)) * Basis(Vector3.BACK, -PI * 0.28)
		open = open * across * Basis.from_scale(Vector3.ONE * size)
		var at := PIVOT + Vector3(0.0, -0.07 * k, 0.025 * k)
		_wings[k * 2].transform = Transform3D(open, at)
		_wings[k * 2 + 1].transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, at * Vector3(-1, 1, 1))


## [param low] 1 for the lesser pairs.
static func feather_material(p_tier: String, low: int, still := false) -> ShaderMaterial:
	var key := "%s_%d_%s" % [p_tier, low, still]
	if not _mats.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = SongWingArt.WING_SHADER
		var star := p_tier == "star100"
		var look := {"root_color": Color("dcd6cc"), "tip_color": Color("b4d0f2"), "deep_color": Color(0.3, 0.52, 0.92, 0.7), "edge_color": GOLD, "tip_from": 0.45, "edge_width": 0.13, "glow": 0.12, "lift": 0.2}
		if star:
			look = {"root_color": Color("e0d6c6"), "tip_color": Color("ffcc7c"), "deep_color": Color(0.98, 0.5, 0.3, 0.75), "edge_color": Color("ffd878"), "tip_from": 0.4, "edge_width": 0.13, "glow": 0.2, "lift": 0.2, "sparkle": 0.8, "filigree": 1.0} if low == 0 else \
				{"root_color": Color("dad6da"), "tip_color": Color("86b8f4"), "deep_color": Color(0.28, 0.36, 0.88, 0.8), "edge_color": Color("ffd878"), "tip_from": 0.38, "edge_width": 0.13, "glow": 0.18, "lift": 0.2, "sparkle": 0.6, "filigree": 1.0}
		for param in look:
			mat.set_shader_parameter(param, look[param])
		mat.set_shader_parameter("motion", 0.0 if still else 1.0)
		MaterialKeeper.keep(mat)
		_mats[key] = mat
	return _mats[key]


## The arm: shoulder, elbow, wrist, and on to the leading tip.
static func _arm(s: float) -> Vector3:
	var pts := [Vector3(-0.02, -0.02, 0.0), Vector3(0.3, 0.3, -0.02), Vector3(0.52, 0.78, -0.05), Vector3(0.86, 1.06, -0.07), Vector3(1.12, 1.2, -0.08)]
	var f := clampf(s, 0.0, 1.0) * (pts.size() - 1)
	var i := mini(int(f), pts.size() - 2)
	return (pts[i] as Vector3).cubic_interpolate(pts[i + 1], pts[maxi(i - 1, 0)], pts[mini(i + 2, pts.size() - 1)], f - i)


## One feather from [param at] along [param deg], its vane cupped and swept a little back.
static func _feather(st: SurfaceTool, at: Vector3, deg: float, length: float, width: float, curl: float, number: int) -> void:
	var n := 6
	var rows := []
	var a := deg_to_rad(deg)
	var pos := at
	for i in n + 1:
		var t := float(i) / n
		var d := Vector3(cos(a + curl * t), sin(a + curl * t), 0)
		if i > 0:
			pos += d * length / n
		var half: float = width * 0.5 * float([0.34, 0.8, 0.98, 1.0, 0.9, 0.62, 0.02][i])
		var side := Vector3(-d.y, d.x, 0)
		rows.append([pos + side * half + Vector3(0, 0, 0.018), pos, pos - side * half + Vector3(0, 0, 0.018), t])
	for i in n:
		for half in 2:
			var quad := [[i, half], [i + 1, half], [i + 1, half + 1], [i, half], [i + 1, half + 1], [i, half + 1]]
			for q in quad:
				var row: Array = rows[q[0]]
				# Turned to the sky, so both wings take the sun alike.
				var normal := Vector3((-0.35 if q[1] == 0 else (0.35 if q[1] == 2 else 0.0)), 0.95, -0.55).normalized()
				G._vx(st, row[q[1]], normal, Color.WHITE, Vector2(row[3], 0.5 * q[1] + 2.0 * number))


static func wing_mesh(p_tier: String, low := 0) -> ArrayMesh:
	var key := "%s_%d" % [p_tier, low]
	if _meshes.has(key):
		return _meshes[key]
	var star := p_tier == "star100"
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vane := SurfaceTool.new()
	vane.begin(Mesh.PRIMITIVE_TRIANGLES)
	var id := 0
	# The flight feathers: fanned from the leading tip down to the shoulder.
	var flight := 15 if low == 0 else 11
	for k in flight:
		var u := float(k) / (flight - 1)
		var s := lerpf(1.0, 0.12, pow(u, 0.9))
		var deg := lerpf(66.0, -98.0, pow(u, 0.86))
		var length := lerpf(1.3, 0.8, smoothstep(0.0, 1.0, u)) * (1.0 + 0.16 * sin(PI * minf(u * 2.6, 1.0)))
		_feather(vane, _arm(s) + Vector3(0, 0, 0.004 * k), deg, length, 0.34 if low == 0 else 0.42, -0.2, id)
		id += 1
	# Two rows of coverts over them, on both faces.
	for face: float in [-1.0, 1.0]:
		for row in (2 if low == 0 else 1):
			var count := (11 if row == 0 else 9) if low == 0 else 8
			for k in count:
				var u := (float(k) + 0.5 * (row % 2)) / count
				var s := lerpf(1.0, 0.1, u)
				var deg := lerpf(58.0, -96.0, pow(u, 0.88))
				_feather(vane, _arm(s) + Vector3(0, 0, face * (0.032 + 0.022 * row)), deg, lerpf(0.72, 0.52, u) * (1.0 - 0.4 * row), 0.3 - 0.03 * row, -0.16, id)
				id += 1
	# The gold arm, its knuckles, and glass along it.
	var path := []
	for k in 11:
		path.append(_arm(k / 10.0))
	var thick := 1.0 if not star else 1.12
	G._tube(body, path, [0.075 * thick, 0.07 * thick, 0.062 * thick, 0.06 * thick, 0.062 * thick, 0.064 * thick, 0.056 * thick, 0.048 * thick, 0.04 * thick, 0.03 * thick, 0.012], GOLD, 7)
	for k in 5:
		var s := 0.14 + 0.18 * k
		for face: float in [-1.0, 1.0]:
			_gem(body, _arm(s) + Vector3(0, 0, face * 0.075), 0.044 - 0.003 * k, GLASS[k % 4], face)
	# The scrolled tip and a rose window at the wrist.
	var tip := _arm(1.0)
	G._tube(body, [tip, tip + Vector3(0.12, 0.09, 0), tip + Vector3(0.13, 0.22, 0), tip + Vector3(0.02, 0.25, 0), tip + Vector3(-0.01, 0.17, 0)], [0.03, 0.026, 0.022, 0.016, 0.01], GOLD_LIGHT, 5)
	for face: float in [-1.0, 1.0]:
		_rose(body, _arm(0.5) + Vector3(0, 0, face * 0.1), (0.15 if low == 0 else 0.12) * (1.25 if star else 1.0), 8, face, star and low == 0)
	if star and low == 0:
		# Rays of gold standing off the leading edge.
		for k in 5:
			var s := 0.56 + 0.1 * k
			var a := deg_to_rad(132.0 - 12.0 * k)
			_spike(body, _arm(s), Vector3(cos(a), sin(a), 0), 0.24 + 0.03 * (k % 2), 0.045, GOLD_LIGHT if k % 2 == 0 else GOLD)
	body.index()
	vane.index()
	var mesh := body.commit()
	vane.commit(mesh)
	_meshes[key] = mesh
	return mesh


## A flat cut stone facing z.
static func _gem(st: SurfaceTool, at: Vector3, r: float, color: Color, face: float) -> void:
	for k in 6:
		var a0 := TAU * k / 6.0
		var a1 := TAU * (k + 1) / 6.0
		for v in [[Vector3(0, 0, face * r * 0.4), color.lightened(0.45)], [Vector3(cos(a0), sin(a0), 0) * r, color.lightened(0.1 * (k % 3))], [Vector3(cos(a1), sin(a1), 0) * r, color]]:
			G._vx(st, at + (v[0] as Vector3), Vector3(0, 0, face), v[1])


## A two-sided spike of light from [param at].
static func _spike(st: SurfaceTool, at: Vector3, d: Vector3, length: float, half: float, color: Color) -> void:
	var side := Vector3(-d.y, d.x, 0) * half
	for s: float in [-1.0, 1.0]:
		for v in [at, at + d * length * 0.3 + side * s, at + d * length]:
			G._vx(st, v, Vector3.BACK, color.lightened(0.18) if s > 0.0 else color)


## A little rose window: petals of coloured glass in gold.
static func _rose(st: SurfaceTool, at: Vector3, r: float, n: int, face: float, rays: bool) -> void:
	for k in n:
		var a := TAU * k / n
		var d := Vector3(cos(a), sin(a), 0)
		var side := Vector3(-d.y, d.x, 0)
		var tint: Color = GLASS[k % 4]
		var out := [d * r * 0.24, d * r * 0.62 + side * r * 0.27, d * r * 0.88 + side * r * 0.2, d * r * 0.96, d * r * 0.88 - side * r * 0.2, d * r * 0.62 - side * r * 0.27]
		var mid := d * r * 0.62
		for j in 6:
			for v in [[mid, tint.lightened(0.45)], [out[j], tint], [out[(j + 1) % 6], tint.darkened(0.06)]]:
				G._vx(st, at + (v[0] as Vector3) + Vector3(0, 0, face * 0.012), Vector3(0, 0, face), v[1])
		if rays:
			_spike(st, at + d.rotated(Vector3.BACK, PI / n) * r * 0.98, d.rotated(Vector3.BACK, PI / n), r * 0.5, r * 0.12, GOLD_LIGHT)
	# The gold plate behind and the ring round it.
	for k in 16:
		var a0 := TAU * k / 16.0
		var a1 := TAU * (k + 1) / 16.0
		for v in [Vector3.ZERO, Vector3(cos(a0), sin(a0), 0) * r, Vector3(cos(a1), sin(a1), 0) * r]:
			G._vx(st, at + v, Vector3(0, 0, face), Color("9a6a2a"))
	G._ring(st, at + Vector3(0, 0, face * 0.012), r * 1.02, r * 0.09, GOLD, 0.0, 0.0, 18)
	_gem(st, at + Vector3(0, 0, face * 0.02), r * 0.24, Color("fff2c0"), face)


static func harness_mesh(p_tier: String) -> ArrayMesh:
	var key := "harness_" + p_tier
	if _meshes.has(key):
		return _meshes[key]
	var body := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var star := p_tier == "star100"
	G._tube(body, [Vector3(-0.16, 0, 0), Vector3(0.16, 0, 0)], [0.07], GOLD, 7)
	_rose(body, Vector3(0, 0, -0.09), 0.17 if not star else 0.27, 8 if not star else 12, -1.0, star)
	# A cross under it.
	for d in [[Vector3.DOWN, 0.4 if not star else 0.56], [Vector3.LEFT, 0.24], [Vector3.RIGHT, 0.24]]:
		var from := Vector3(0, -0.14 if not star else -0.24, -0.08)
		if d[0] != Vector3.DOWN:
			from.y -= 0.12
		_spike(body, from, d[0], d[1], 0.05, GOLD_LIGHT)
	body.index()
	var mesh := body.commit()
	_meshes[key] = mesh
	return mesh
