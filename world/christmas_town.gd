class_name ChristmasTown
extends Node3D
## The village during the Christmas and New Year festival (Christmas.decor_on):
##   - a big Christmas tree on the plaza's terrace (the great sakura steps aside for it):
##     tiers of fir with snow on the tips, baubles, a gold tinsel spiral, a ribbon of
##     twinkling bulbs, a glowing star on top and gift boxes round its foot; strands of
##     bulbs run from its top down to the plaza's stone lanterns;
##   - strings of coloured bulbs along every lantern line over the streets;
##   - snowmen at the plaza's east and west entries, candy-cane lamps and gifts down the
##     avenue, little firs and gift stacks on the plaza, a gift-laden sleigh by the start,
##     lights and icicles along the eaves;
##   - snow falling round the camera (one mesh of quads moved by its shader: SNOW flakes by
##     the quality setting, none while memory is strict);
##   - snow lying in the town, growing with Christmas.snow_cover (a tenth on 5 Dec, the whole
##     town on 20 Dec): one world-space field (shaders/town_snow.gdshaderinc) whitens the
##     ground, the roofs and the tops of walls, lanterns and fences, the trees' crowns and the
##     rocks wherever it lies below the global `snow_line`; soft drifts (one mesh, DRIFTS by
##     quality, none while memory is strict) rise where the ground has gone white. The line
##     only rises, so what has appeared stays and the town fills in day by day;
##   - in the New Year countdown (Christmas.fireworks_on) fireworks over the town (one mesh
##     of sparks moved by its shader, FIREWORKS bursts by the quality setting), a countdown
##     sign over the tree, and at midnight a big burst, "สวัสดีปีใหม่ 2027" over the plaza
##     and on the screen (the zone's banner).
## Everything is code-built: one merged mesh for the static pieces, one mesh of twinkling
## glow quads for every bulb, no lights, no particles, no shadows from the glows; the
## script only looks at the clock once a second.

const TREE_AT := Vector3(0, 1.03, 0)
const TREE_HEIGHT := 9.6
const TREE_BASE := 2.75
## Flakes by quality (0 low .. 2 high) and the box round the camera they fall in.
const SNOW: Array[int] = [220, 520, 1000]
const SNOW_BOX := Vector3(46.0, 26.0, 46.0)
## Snow drifts by quality, and how far out from the plaza they lie.
const DRIFTS: Array[int] = [120, 240, 400]
const DRIFT_RADIUS := 76.0
## A drift rises once the ground under it is this far into the snow (field units).
const DRIFT_LAG := 0.04
## Firework bursts by quality, sparks a burst.
const FIREWORKS: Array[int] = [3, 5, 8]
const SPARKS: Array[int] = [28, 40, 48]
const FIREWORK_CENTER := Vector3(0, 0, -6)
const SNOWMEN: Array[Vector3] = [Vector3(12.0, 0, 5.0), Vector3(-12.0, 0, 5.0), Vector3(12.0, 0, -5.0), Vector3(-12.0, 0, -5.0)]
## The sleigh full of gifts, west of the start.
const SLEIGH := Vector3(-6.9, 0, 18.7)
const SLEIGH_YAW := 0.75
## Candy-cane lamps down the gate avenue (z, both sides) and their distance from its middle.
const CANES: Array[float] = [26.2, 34.6, 48.2, 52.4, 60.4]
const CANE_X := 3.35
## The little firs on the plaza, and the gift stacks (x, z).
const FIRS: Array[Vector3] = [Vector3(6.3, 0, 11.5), Vector3(-6.3, 0, 11.5), Vector3(6.3, 0, -11.5), Vector3(-6.3, 0, -11.5)]
const BULB_COLORS := [Color("ff3a4a"), Color("3aff6a"), Color("ffd23a"), Color("4aa8ff"), Color("ff8ad8"), Color("fff6e0")]

static var current: ChristmasTown = null
static var _twinkle_mat: ShaderMaterial
static var _snow_mat: ShaderMaterial
static var _fire_mat: ShaderMaterial
static var _drift_mat: ShaderMaterial
static var _wire_mat: StandardMaterial3D
## The snow field's values over the town, sorted (snow_line's quantiles).
static var _field_sorted: PackedFloat32Array
## The global `snow_line` as last set (0: none; the headless renderer keeps no globals).
static var shown_line := 0.0

var zone: Node3D
var snow: MeshInstance3D
var fireworks: MeshInstance3D
var lights: MeshInstance3D
var drifts: MeshInstance3D
var drift_count := 0
## The cover fraction last shown (-1: not yet).
var cover := -1.0
var sign_label: Label3D
var bulb_count := 0
var _tick := 0.0
## The bulb strings' wires (_string): their own mesh, faded out near the camera.
var _wires: JapanKit.Batch
var _night := -1.0
var _told_new := false


## Dresses the village zone (only while Christmas.decor_on).
static func build(p_zone: Node3D) -> ChristmasTown:
	var node := ChristmasTown.new()
	node.name = "ChristmasTown"
	node.zone = p_zone
	p_zone.add_child(node)
	node._build()
	return node


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null
		# The lying snow belongs to this village only.
		_set_line(0.0)


## World spots the random trees and rocks keep off while the town is dressed: (x, z, r).
static func clear_spots() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for p in SNOWMEN:
		out.append(Vector3(p.x, p.z, 1.6))
	out.append(Vector3(SLEIGH.x, SLEIGH.z, 2.4))
	for z in CANES:
		for x in [-CANE_X, CANE_X]:
			out.append(Vector3(x, z, 0.8))
	return out


# --- Building -------------------------------------------------------------------------------

func _build() -> void:
	# The great sakura steps aside for the tree (it comes back when the festival is over and
	# the town is built again).
	var sakura := zone.find_child("GreatSakura", true, false) as Node3D
	if sakura != null:
		sakura.visible = false
	var b := DecorKit.Brush.new()
	_wires = JapanKit.Batch.new()
	var bulbs: Array = []
	_tree(b, bulbs)
	_strands(b, bulbs)
	_street_strings(b, bulbs)
	for p in SNOWMEN:
		_snowman(b, p)
		JapanKit.collider(self, p + Vector3(0, 0.8, 0), Vector3(1.2, 1.6, 1.2))
	for p in FIRS:
		_little_fir(b, bulbs, p, 2.3)
	for z in CANES:
		for x in [-CANE_X, CANE_X]:
			_candy_cane(b, bulbs, Vector3(x, 0, z))
	_sleigh(b, bulbs)
	JapanKit.collider(self, SLEIGH + Vector3(0, 0.6, 0), Vector3(1.5, 1.2, 3.0), SLEIGH_YAW)
	_eaves(b, bulbs)
	var mi := b.commit(self, "ChristmasDecor", false)
	# The town's lying snow is not drawn on it (it carries its own): the firs stay green.
	mi.set_surface_override_material(0, _decor_material())
	mi.visibility_range_end = 120.0 * GameSettings.view_scale()
	var wires := _wires.commit(self, "ChristmasWires", false)
	wires.visibility_range_end = 120.0 * GameSettings.view_scale()
	wires.material_override = wire_material()
	_wires = null
	_twinkles(bulbs)
	_build_snow()
	_build_drifts()
	_build_fireworks()
	_build_sign()
	_update(Christmas.now())


## A small ball of few faces (the hundreds of bulbs and baubles), and a fir's skirt: a cone
## whose rim runs in points that droop, `points` of them.
static var _parts: Dictionary = {}


static func _part(key: String) -> Array:
	if _parts.has(key):
		return _parts[key]
	var out: Array
	if key.begins_with("ball"):
		var m := SphereMesh.new()
		m.radius = 0.5
		m.height = 1.0
		m.radial_segments = 5 if key == "ball5" else 8
		m.rings = 2 if key == "ball5" else 4
		out = m.get_mesh_arrays()
	else:
		var points := int(key.trim_prefix("skirt"))
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in points * 2:
			var row: Array = []
			for k in 2:
				var a := TAU * float(i + k) / float(points * 2)
				var tip := posmod(i + k, 2) == 0
				var r := 0.5 if tip else 0.37
				row.append(Vector3(cos(a) * r, -0.5 if tip else -0.36, sin(a) * r))
			for f in [[Vector3(0, 0.5, 0), row[0], row[1]], [Vector3(0, -0.2, 0), row[1], row[0]]]:
				var n: Vector3 = (f[2] - f[0]).cross(f[1] - f[0]).normalized()
				if n.y * (1.0 if f[0].y > 0.0 else -1.0) < 0.0:
					n = -n
				for v in f:
					st.set_normal(n)
					st.add_vertex(v)
		st.index()
		out = st.commit_to_arrays()
	_parts[key] = out
	return out


static var _decor_mat: ShaderMaterial


## The festival pieces' own paint: vertex colours, no textures and none of the town's snow.
static func _decor_material() -> ShaderMaterial:
	if _decor_mat == null:
		var shader := Shader.new()
		shader.code = """
shader_type spatial;
render_mode diffuse_toon, specular_disabled, cull_disabled;
void fragment() {
	vec3 c = COLOR.rgb;
	if (!OUTPUT_IS_SRGB) {
		c = pow(c, vec3(2.2));
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
"""
		_decor_mat = ShaderMaterial.new()
		_decor_mat.shader = shader
	return _decor_mat


static func _ball(b: JapanKit.Batch, pos: Vector3, size: Vector3, color: Color, glow := false, fine := false) -> void:
	b.add(_part("ball8" if fine else "ball5"), JapanKit.place(pos, size, Vector3.ZERO), color, glow)


## A wrapped gift on `at` (its foot) with a ribbon and a bow.
static func _gift(b: JapanKit.Batch, at: Vector3, size: Vector3, paper: Color, ribbon: Color, yaw: float) -> void:
	var mid := at + Vector3(0, size.y * 0.5, 0)
	var turn := Vector3(0, yaw, 0)
	b.box(mid, size, paper, turn)
	b.box(mid + Vector3(0, size.y * 0.42, 0), Vector3(size.x * 1.07, size.y * 0.2, size.z * 1.07), paper.lightened(0.12), turn)
	b.box(mid + Vector3(0, 0.01, 0), Vector3(size.x * 1.1, size.y * 1.03, size.z * 0.18), ribbon, turn)
	b.box(mid + Vector3(0, 0.01, 0), Vector3(size.x * 0.18, size.y * 1.03, size.z * 1.1), ribbon, turn)
	for s in [-1.0, 1.0]:
		b.box(at + Vector3(0, size.y * 1.12, 0) + Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(s * size.x * 0.17, 0, 0), Vector3(size.x * 0.34, size.y * 0.16, size.z * 0.2), ribbon, Vector3(0, yaw, s * 28.0))


const PAPERS := [[Color("d81f35"), Color("ffd84a")], [Color("1f8a46"), Color("f6f2e6")], [Color("2f63d8"), Color("ffd84a")], [Color("f4efe2"), Color("d81f35")], [Color("8a3ad0"), Color("ffd84a")], [Color("f0a82a"), Color("b81a3a")]]


## The fir: tiers of pointed skirts narrowing up, snow on every point, baubles, a gold
## tinsel spiral, a spiral of bulbs, the star and gift boxes at its foot.
func _tree(b: JapanKit.Batch, bulbs: Array) -> void:
	var base := TREE_AT
	b.cyl(base + Vector3(0, 0.45, 0), 0.32, 0.9, Color("6a4428"), Vector3.ZERO, 8)
	var tiers := 8
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var greens := [Color("14582e"), Color("1d7a3e"), Color("186a36")]
	for k in tiers:
		var u := float(k) / float(tiers - 1)
		var r := lerpf(TREE_BASE * 1.12, 0.75, u)
		var y := lerpf(0.55, TREE_HEIGHT - 2.3, u)
		var h := lerpf(2.7, 2.1, u)
		var points := int(lerpf(13.0, 7.0, u))
		var turn := 40.0 * float(k)
		b.add(_part("skirt%d" % points), JapanKit.place(base + Vector3(0, y + h * 0.5, 0), Vector3(r * 2.0, h, r * 2.0), Vector3(0, turn, 0)), greens[k % 3], false, Callable(), SurfaceKit.KIND_NONE)
		for i in points:
			var a := TAU * float(i) / float(points) - deg_to_rad(turn)
			_ball(b, base + Vector3(cos(a) * r * 0.86, y + h * 0.1, sin(a) * r * 0.86), Vector3(0.52, 0.2, 0.52) * lerpf(1.0, 0.6, u), Color("eef5ff"))
			if i % 2 == k % 2:
				# Baubles hanging from the points.
				var col: Color = [Color("e8142e"), Color("ffc21f"), Color("2f6bff"), Color("f2f2fa"), Color("e8142e")][(i / 2 + k) % 5]
				_ball(b, base + Vector3(cos(a) * r * 0.99, y - 0.12, sin(a) * r * 0.99), Vector3.ONE * lerpf(0.4, 0.24, u), col, false, true)
	# A gold tinsel spiral and a spiral of bulbs (offset half a turn).
	var turns := 4.5
	var steps := 90
	for s in steps:
		var u := float(s) / float(steps)
		var y := lerpf(0.9, TREE_HEIGHT - 1.0, u)
		var r := _radius_at(y) + 0.06
		var a := u * turns * TAU
		_ball(b, base + Vector3(cos(a) * r, y, sin(a) * r), Vector3(0.17, 0.13, 0.17), Color("ffd84a"), true)
		if s % 2 == 0:
			var a2 := a + PI
			var r2 := _radius_at(y) + 0.1
			var col: Color = BULB_COLORS[(s / 2) % BULB_COLORS.size()]
			var at := base + Vector3(cos(a2) * r2, y, sin(a2) * r2)
			_ball(b, at, Vector3.ONE * 0.18, col.lightened(0.3), true)
			bulbs.append([at, col, 0.95])
	# The star: five gold rays round a bright heart, facing the south entry and the north.
	var top := base + Vector3(0, TREE_HEIGHT + 0.25, 0)
	for k in 5:
		var a := TAU * float(k) / 5.0
		var dir := Vector3(sin(a), cos(a), 0)
		b.cone(top + dir * 0.36, 0.22, 0.75, Color("ffe066"), Vector3(0, 0, -rad_to_deg(a)))
	b.ball(top, Vector3(0.5, 0.5, 0.3), Color("fff3a8"), true)
	for k in 5:
		var a := TAU * float(k) / 5.0
		_ball(b, top + Vector3(sin(a), cos(a), 0) * 0.62, Vector3.ONE * 0.16, Color("fff8d0"), true)
	bulbs.append([top, Color("ffe066"), 5.0])
	bulbs.append([top, Color("fff6d0"), 2.2])
	# Gift boxes round the foot on the terrace, and a ring of them on its lower step.
	for i in 7:
		var a := TAU * (float(i) + 0.3) / 7.0
		var size := Vector3.ONE * rng.randf_range(0.5, 0.85)
		var pair: Array = PAPERS[i % PAPERS.size()]
		_gift(b, base + Vector3(cos(a) * 2.2, 0, sin(a) * 2.2), size, pair[0], pair[1], rng.randf() * 360.0)
	for i in 18:
		var a := TAU * (float(i) + rng.randf_range(-0.15, 0.15)) / 18.0
		var size := Vector3(rng.randf_range(0.5, 0.8), rng.randf_range(0.4, 0.85), rng.randf_range(0.45, 0.7))
		var pair: Array = PAPERS[(i * 5 + 1) % PAPERS.size()]
		_gift(b, Vector3(cos(a) * 3.85, 0.52, sin(a) * 3.85), size, pair[0], pair[1], -rad_to_deg(a) + rng.randf_range(-20.0, 20.0))


## A little fir in a red pot, hung with baubles and bulbs, a star on top.
func _little_fir(b: JapanKit.Batch, bulbs: Array, p: Vector3, h: float) -> void:
	b.cyl(p + Vector3(0, 0.2, 0), 0.42, 0.4, Color("b8202f"), Vector3.ZERO, 8)
	b.cyl(p + Vector3(0, 0.4, 0), 0.47, 0.1, Color("ffd84a"), Vector3.ZERO, 8)
	for k in 4:
		var u := float(k) / 3.0
		var r := lerpf(0.95, 0.36, u)
		var y := lerpf(0.5, h - 0.75, u)
		b.add(_part("skirt8"), JapanKit.place(p + Vector3(0, y + 0.42, 0), Vector3(r * 2.0, 0.9, r * 2.0), Vector3(0, 23.0 * k, 0)), Color("1d7a3e") if k % 2 else Color("14582e"), false, Callable(), SurfaceKit.KIND_NONE)
		for i in 4:
			var a := TAU * (float(i) + 0.5 * float(k % 2)) / 4.0
			var at := p + Vector3(cos(a) * r * 0.9, y + 0.08, sin(a) * r * 0.9)
			if (i + k) % 2 == 0:
				_ball(b, at, Vector3.ONE * 0.2, Color("e8142e") if k % 2 else Color("ffc21f"))
			else:
				var col: Color = BULB_COLORS[(i + k * 3) % BULB_COLORS.size()]
				_ball(b, at, Vector3.ONE * 0.14, col.lightened(0.3), true)
				bulbs.append([at, col, 0.7])
	_ball(b, p + Vector3(0, h + 0.14, 0), Vector3.ONE * 0.26, Color("ffe066"), true)
	bulbs.append([p + Vector3(0, h + 0.14, 0), Color("ffe066"), 1.5])
	# A few gifts beside it.
	for i in 3:
		var a := atan2(-p.z, -p.x) + (float(i) - 1.0) * 0.95
		var pair: Array = PAPERS[(i + int(absf(p.x + p.z))) % PAPERS.size()]
		_gift(b, p + Vector3(cos(a) * 1.05, 0, sin(a) * 1.05), Vector3(0.5, 0.36 + 0.14 * float(i), 0.46), pair[0], pair[1], float(i) * 37.0)


## A tall candy-cane lamp: red and white turns round a bent post, a lantern at its crook, a
## green bow and a gift at its foot.
func _candy_cane(b: DecorKit.Brush, bulbs: Array, p: Vector3) -> void:
	var inward := -signf(p.x)
	var points: Array = []
	for i in 9:
		points.append(p + Vector3(0, 0.1 + 0.3 * float(i), 0))
	for i in 6:
		var a := PI * (float(i) + 1.0) / 6.6
		points.append(p + Vector3(inward * 0.42 * (1.0 - cos(a)), 2.5 + 0.44 * sin(a), 0))
	for i in points.size() - 1:
		b.limb([points[i], points[i + 1]], 0.115, 0.115, Color("d81f35") if i % 2 else Color("fbf8f2"), false, 6)
	b.cyl(p + Vector3(0, 0.08, 0), 0.32, 0.16, Color("dfe8f5"), Vector3.ZERO, 8)
	var lamp: Vector3 = points[-1] - Vector3(0, 0.34, 0)
	b.cone(lamp + Vector3(0, 0.26, 0), 0.24, 0.2, Color("1d7a3e"))
	_ball(b, lamp, Vector3(0.34, 0.4, 0.34), Color("ffd98a"), true, true)
	bulbs.append([lamp, Color("ffb648"), 2.0])
	for s in [-1.0, 1.0]:
		b.box(p + Vector3(s * 0.17, 1.72, 0.13), Vector3(0.32, 0.2, 0.08), Color("1d7a3e"), Vector3(0, 0, s * 24.0))
	_ball(b, p + Vector3(0, 1.7, 0.16), Vector3.ONE * 0.15, Color("ffd84a"))
	var pair: Array = PAPERS[int(absf(p.z) + (3.0 if p.x > 0.0 else 0.0)) % PAPERS.size()]
	_gift(b, p + Vector3(-inward * 0.5, 0, 0.34), Vector3(0.46, 0.4, 0.46), pair[0], pair[1], p.z * 11.0)


## A red sleigh on golden runners, heaped with gifts.
func _sleigh(b: DecorKit.Brush, bulbs: Array) -> void:
	b.xform = Transform3D(Basis(Vector3.UP, SLEIGH_YAW), SLEIGH)
	var red := Color("c81a2c")
	var gold := Color("f2c23a")
	for s in [-1.0, 1.0]:
		b.limb([Vector3(s * 0.62, 0.12, -1.5), Vector3(s * 0.62, 0.08, -0.6), Vector3(s * 0.62, 0.08, 0.9), Vector3(s * 0.62, 0.2, 1.5), Vector3(s * 0.62, 0.6, 1.85), Vector3(s * 0.62, 0.95, 1.7), Vector3(s * 0.62, 0.9, 1.45)], 0.055, 0.055, gold, false, 5)
		for z in [-0.9, 0.0, 0.9]:
			b.box(Vector3(s * 0.6, 0.26, z), Vector3(0.07, 0.36, 0.07), gold)
		b.box(Vector3(s * 0.7, 0.86, -0.1), Vector3(0.1, 0.72, 2.5), red)
		b.box(Vector3(s * 0.71, 1.24, -0.1), Vector3(0.15, 0.09, 2.6), gold)
		b.box(Vector3(s * 0.76, 0.86, -0.1), Vector3(0.03, 0.34, 1.9), red.lightened(0.16))
		for z in [-1.1, -0.45, 0.2, 0.85]:
			var at := Vector3(s * 0.82, 1.16, z)
			_ball(b, at, Vector3.ONE * 0.12, Color("fff0b0"), true)
			bulbs.append([b.xform * at, Color("ffd23a"), 0.7])
	b.box(Vector3(0, 0.5, -0.1), Vector3(1.4, 0.12, 2.5), Color("8a1220"))
	b.box(Vector3(0, 1.1, -1.35), Vector3(1.45, 1.25, 0.12), red, Vector3(-12, 0, 0))
	b.box(Vector3(0, 1.72, -1.49), Vector3(1.6, 0.1, 0.18), gold, Vector3(-12, 0, 0))
	b.box(Vector3(0, 0.82, 1.2), Vector3(1.4, 0.72, 0.12), red, Vector3(16, 0, 0))
	b.box(Vector3(0, 1.2, 1.3), Vector3(1.5, 0.09, 0.18), gold, Vector3(16, 0, 0))
	for spec in [[Vector3(-0.32, 0.56, -0.75), Vector3(0.62, 0.7, 0.6), 0], [Vector3(0.34, 0.56, -0.8), Vector3(0.56, 0.95, 0.5), 2], [Vector3(-0.3, 0.56, 0.0), Vector3(0.6, 0.5, 0.6), 1],
			[Vector3(0.32, 0.56, -0.1), Vector3(0.5, 0.62, 0.56), 3], [Vector3(0.0, 0.56, 0.62), Vector3(0.8, 0.44, 0.5), 5], [Vector3(-0.22, 1.1, -0.2), Vector3(0.44, 0.4, 0.44), 4], [Vector3(-0.3, 1.27, -0.75), Vector3(0.4, 0.36, 0.4), 5]]:
		_gift(b, spec[0], spec[1], PAPERS[spec[2]][0], PAPERS[spec[2]][1], float(spec[2]) * 13.0 - 25.0)
	b.xform = Transform3D.IDENTITY


## The buildings whose front eaves carry lights: [place, yaw, half the eave's length, its
## height, how far it stands out].
static func _eave_list() -> Array:
	var V := JapanVillage
	var out: Array = []
	for spec in [[V.SHOP, 0.0, 5.0, 3.1, 4.05], [V.FORGE, 0.0, 4.8, 3.1, 4.15], [V.TEA_HOUSE, 0.0, 5.0, 3.1, 4.05], [V.IZAKAYA, PI, 4.8, 3.1, 4.15], [V.SWEETS, PI, 5.3, 3.1, 4.15],
			[V.KURA, PI, 4.1, 4.62, 3.45], [V.DOJO, 0.0, 8.0, 4.42, 5.45], [V.ELDER_HOUSE, PI, 5.2, 3.55, 4.3],
			[Vector3(-11, 0, 26), PI * 0.5, 4.6, 3.32, 3.9], [Vector3(-11, 0, 54), PI * 0.5, 4.5, 3.32, 3.8], [Vector3(11, 0, 26), -PI * 0.5, 4.5, 3.32, 3.8], [Vector3(11, 0, 54), -PI * 0.5, 4.6, 3.32, 3.9],
			[Vector3(-28, 0, 28), 0.0, 4.3, 3.32, 3.6], [Vector3(-46, 0, 28), 0.0, 4.3, 3.32, 3.6]]:
		out.append(spec)
	return out


## Warm lights along the front eaves, icicles between them.
func _eaves(b: JapanKit.Batch, bulbs: Array) -> void:
	for spec in _eave_list():
		b.xform = Transform3D(Basis(Vector3.UP, spec[1]), spec[0])
		var half: float = spec[2]
		var count := int(half * 2.0 / 0.62)
		for i in count + 1:
			var x := lerpf(-half, half, float(i) / float(count))
			var at := Vector3(x, float(spec[3]) - 0.1 - 0.09 * float(i % 2), float(spec[4]))
			var col: Color = BULB_COLORS[(i / 2) % BULB_COLORS.size()] if i % 2 else Color("ffd98a")
			_ball(b, at, Vector3(0.13, 0.17, 0.13), col.lightened(0.25), true)
			if i % 2 == 0:
				bulbs.append([b.xform * at, Color("ffc868"), 0.75])
			var long := 0.22 + 0.2 * float((i * 7) % 5) / 4.0
			b.add(JapanKit.arrays("roof0"), JapanKit.place(at + Vector3(0.3, 0.1 - long * 0.5, 0), Vector3(0.1, long, 0.1), Vector3(180, 0, 0)), Color("d8ecff"), false, Callable(), SurfaceKit.KIND_NONE)
	b.xform = Transform3D.IDENTITY


## The fir's radius at height y above its foot (the tiers' outline).
static func _radius_at(y: float) -> float:
	var u := clampf((y - 0.7) / (TREE_HEIGHT - 0.7), 0.0, 1.0)
	return lerpf(TREE_BASE * 0.88, 0.1, u)


## Strands of bulbs from the tree's top down to the plaza's eight stone lanterns.
func _strands(b: JapanKit.Batch, bulbs: Array) -> void:
	var top := TREE_AT + Vector3(0, TREE_HEIGHT - 1.2, 0)
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var end := Vector3(cos(a) * 7.0, 2.45, sin(a) * 7.0)
		_string(b, bulbs, top + Vector3(cos(a), 0, sin(a)) * 0.6, end, 12, 0.6, i)


## Bulbs along every lantern line over the streets (JapanVillage's _overhead_line posts).
func _street_strings(b: JapanKit.Batch, bulbs: Array) -> void:
	var lines: Array = []
	for dir in [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]:
		var across := Vector3(dir.z, 0, -dir.x)
		var at: Vector3 = dir * (JapanVillage.PLAZA_RADIUS + 1.2)
		lines.append([at - across * 6.6, at + across * 6.6])
	for x in [24.0, 41.5, 65.5]:
		lines.append([Vector3(x, 0, -JapanVillage.STALL_ROW - 0.6), Vector3(x, 0, JapanVillage.STALL_ROW + 0.6)])
	for x in [-26.0, -44.0, -58.0]:
		lines.append([Vector3(x, 0, -4.7), Vector3(x, 0, 4.7)])
	for x in [26.0, 54.0, -26.0, -42.0, -54.0]:
		lines.append([Vector3(x, 0, JapanVillage.CROSS_Z - 4.7), Vector3(x, 0, JapanVillage.CROSS_Z + 4.7)])
	for z in [22.0, 30.0, 45.5, 56.0, 64.0]:
		lines.append([Vector3(-4.3, 0, z), Vector3(4.3, 0, z)])
	for z in [-28.0, -40.0, -52.0]:
		lines.append([Vector3(-5.6, 0, z), Vector3(5.6, 0, z)])
	for i in lines.size():
		var pair: Array = lines[i]
		var a: Vector3 = pair[0]
		var c: Vector3 = pair[1]
		# Looped along the lantern arch's bowed beam (JapanVillage.arch_y).
		_string(b, bulbs, a, c, int(clampf(a.distance_to(c) / 0.95, 6.0, 14.0)), -1.0, i)


## One wire from `from` to `to` sagging `sag`, `count` bulbs on it (`sag` < 0: in three loops
## under the lantern arch between the two feet).
func _string(b: JapanKit.Batch, bulbs: Array, from: Vector3, to: Vector3, count: int, sag: float, shift: int) -> void:
	var seg := count + 1
	var prev := from if sag >= 0.0 else from + Vector3(0, JapanVillage.arch_y(0.0, 1.0) - 0.2, 0)
	for s in range(1, seg + 1):
		var t := float(s) / float(seg)
		var at := from.lerp(to, t) - Vector3(0, sin(t * PI) * sag, 0)
		if sag < 0.0:
			at = from.lerp(to, t)
			at.y = JapanVillage.arch_y(t, from.distance_to(to)) - 0.2 - 0.2 * absf(sin(t * PI * 3.0))
		var d := at - prev
		_wires.box((at + prev) * 0.5, Vector3(0.025, 0.025, d.length()), Color("1e2a22"), Vector3(-rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length())), rad_to_deg(atan2(d.x, d.z)), 0))
		if s < seg:
			var col: Color = BULB_COLORS[(s + shift) % BULB_COLORS.size()]
			var bulb := at - Vector3(0, 0.1, 0)
			_ball(b, bulb, Vector3(0.11, 0.15, 0.11), col.lightened(0.3), true, sag < 0.0)
			bulbs.append([bulb, col, 0.75])
		prev = at


## The wires' look: dark, unshaded, and dithered away within a few metres of the camera.
## The street strings hang at 3.3-3.8 m and the village camera sits about 4.5 m up, 8 m
## behind the hero: walking under a string put its wire just in front of the lens, a hard
## black line across the whole screen through the hero.
static func wire_material() -> StandardMaterial3D:
	if _wire_mat == null:
		_wire_mat = StandardMaterial3D.new()
		_wire_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_wire_mat.vertex_color_use_as_albedo = true
		_wire_mat.vertex_color_is_srgb = true
		_wire_mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
		_wire_mat.distance_fade_min_distance = 4.5
		_wire_mat.distance_fade_max_distance = 9.0
		MaterialKeeper.keep(_wire_mat)
	return _wire_mat


## A snowman: three snowballs, coal eyes and buttons, a carrot nose, a red scarf, a top hat
## and twig arms, facing the plaza's middle.
func _snowman(b: JapanKit.Batch, p: Vector3) -> void:
	var yaw := atan2(-p.x, -p.z)
	var basis := Basis(Vector3.UP, yaw)
	var at := func(v: Vector3) -> Vector3: return p + basis * v
	var white := Color("f4f8ff")
	b.ball(at.call(Vector3(0, 0.45, 0)), Vector3(1.0, 0.9, 1.0), white)
	b.ball(at.call(Vector3(0, 1.12, 0)), Vector3(0.72, 0.66, 0.72), white)
	b.ball(at.call(Vector3(0, 1.62, 0)), Vector3(0.52, 0.5, 0.52), white)
	var coal := Color("1e1a1c")
	for x in [-0.09, 0.09]:
		b.ball(at.call(Vector3(x, 1.68, 0.23)), Vector3.ONE * 0.075, coal)
	for k in 3:
		b.ball(at.call(Vector3(0, 1.28 - 0.17 * float(k), 0.33 - 0.02 * float(k))), Vector3.ONE * 0.07, coal)
	b.cone(at.call(Vector3(0, 1.6, 0.34)), 0.045, 0.24, Color("ff8a1a"), Vector3(rad_to_deg(PI * 0.5), rad_to_deg(yaw), 0))
	b.cyl(at.call(Vector3(0, 1.4, 0)), 0.27, 0.1, Color("d8202f"), Vector3.ZERO, 10)
	b.box(at.call(Vector3(0.12, 1.22, 0.26)), Vector3(0.12, 0.3, 0.05), Color("d8202f"), Vector3(10, rad_to_deg(yaw), 0))
	b.cyl(at.call(Vector3(0, 1.86, 0)), 0.3, 0.04, coal, Vector3.ZERO, 10)
	b.cyl(at.call(Vector3(0, 2.02, 0)), 0.19, 0.3, coal, Vector3.ZERO, 10)
	b.cyl(at.call(Vector3(0, 1.91, 0)), 0.195, 0.06, Color("d8202f"), Vector3.ZERO, 10)
	for side in [-1.0, 1.0]:
		var arm_at: Vector3 = at.call(Vector3(side * 0.5, 1.22, 0))
		b.box(arm_at, Vector3(0.05, 0.05, 0.6), Color("5a3a22"), Vector3(-25, rad_to_deg(yaw) + side * 90.0, 0))


# --- Twinkling bulbs --------------------------------------------------------------------------

const TWINKLE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled, fog_disabled;
uniform float night = 1.0;
varying vec4 tint;
void vertex() {
	float ph = UV2.x;
	float tw = 0.5 + 0.5 * sin(TIME * (1.4 + fract(ph * 7.13) * 2.6) + ph * 6.2832);
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view.xy += (UV - 0.5) * UV2.y * (0.8 + 0.35 * tw);
	VERTEX = view.xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
	tint = vec4(pow(COLOR.rgb, vec3(2.2)), COLOR.a * mix(0.3, 1.0, night) * (0.3 + 0.7 * tw));
}
void fragment() {
	float d = length(UV - 0.5);
	float a = pow(smoothstep(0.5, 0.0, d), 1.7) * tint.a;
	ALBEDO = mix(tint.rgb, vec3(1.0), smoothstep(0.12, 0.0, d)) * a;
	ALPHA = a;
}
"""


static func twinkle_material() -> ShaderMaterial:
	if _twinkle_mat == null:
		var shader := Shader.new()
		shader.code = TWINKLE_SHADER
		_twinkle_mat = ShaderMaterial.new()
		_twinkle_mat.shader = shader
	return _twinkle_mat


## One quad per bulb, each on its own twinkle (UV2 = phase, size).
func _twinkles(bulbs: Array) -> void:
	bulb_count = bulbs.size()
	if bulbs.is_empty() or GameSettings.safe_picture:
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k in bulbs.size():
		var e: Array = bulbs[k]
		var phase := float(absi(hash(k * 7919 + 13)) % 1000) / 1000.0
		for c in corners:
			st.set_color(Color((e[1] as Color).lightened(0.15), 0.8))
			st.set_uv(c)
			st.set_uv2(Vector2(phase, float(e[2])))
			st.set_normal(Vector3.BACK)
			st.add_vertex(e[0])
		var i := k * 4
		for j in [0, 1, 2, 0, 2, 3]:
			st.add_index(i + j)
	lights = MeshInstance3D.new()
	lights.name = "ChristmasLights"
	lights.mesh = st.commit()
	# Its own copy: its strength follows this village's night.
	lights.material_override = twinkle_material().duplicate()
	lights.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lights.extra_cull_margin = 6.0
	lights.visibility_range_end = 110.0 * GameSettings.view_scale()
	lights.set_meta("visual_only", true)
	add_child(lights)


# --- Snow ---------------------------------------------------------------------------------------

const SNOW_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled, fog_disabled;
uniform vec3 box = vec3(46.0, 26.0, 46.0);
uniform float fall = 1.3;
uniform float wind = 0.35;
varying float fade;
void vertex() {
	float ph = UV2.x;
	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	vec3 p = VERTEX * box;
	p.y -= TIME * fall * (0.7 + 0.6 * ph);
	p.x += TIME * wind + sin(TIME * 0.9 + ph * 40.0) * 0.7;
	p.z += cos(TIME * 0.7 + ph * 30.0) * 0.5;
	vec3 rel = mod(p - cam + box * 0.5, box) - box * 0.5;
	vec3 world = cam + rel;
	vec3 e = abs(rel) / (box * 0.5);
	fade = (1.0 - smoothstep(0.7, 1.0, max(max(e.x, e.y), e.z))) * smoothstep(0.8, 2.5, length(rel)) * step(0.0, world.y);
	vec4 view = VIEW_MATRIX * vec4(world, 1.0);
	view.xy += (UV - 0.5) * UV2.y;
	VERTEX = view.xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float d = length(UV - 0.5);
	float a = smoothstep(0.5, 0.25, d) * 0.9 * fade;
	ALBEDO = vec3(1.0, 1.0, 1.0);
	ALPHA = a;
}
"""


static func snow_count() -> int:
	if MemoryGuard.pressure >= 2:
		return 0
	return int(float(SNOW[VfxBudget.quality()]) * MemoryGuard.effect_scale())


func _build_snow() -> void:
	var n := snow_count()
	if n <= 0:
		return
	if _snow_mat == null:
		var shader := Shader.new()
		shader.code = SNOW_SHADER
		_snow_mat = ShaderMaterial.new()
		_snow_mat.shader = shader
		_snow_mat.set_shader_parameter("box", SNOW_BOX)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1225
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k in n:
		var home := Vector3(rng.randf(), rng.randf(), rng.randf())
		var phase := rng.randf()
		var size := rng.randf_range(0.07, 0.16)
		for c in corners:
			st.set_uv(c)
			st.set_uv2(Vector2(phase, size))
			st.set_normal(Vector3.BACK)
			st.add_vertex(home)
		var i := k * 4
		for j in [0, 1, 2, 0, 2, 3]:
			st.add_index(i + j)
	snow = MeshInstance3D.new()
	snow.name = "Snowfall"
	snow.mesh = st.commit()
	snow.material_override = _snow_mat
	snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The flakes follow the camera in the shader: never culled while in the village.
	snow.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 300, 800))
	snow.set_meta("visual_only", true)
	add_child(snow)


# --- Lying snow ---------------------------------------------------------------------------------

## The snow field at world (x, z), 0..1: shaders/town_snow.gdshaderinc's ts_field.
static func snow_field(x: float, z: float) -> float:
	return _value(x * 0.09, z * 0.09) * 0.55 + _value(x * 0.23 + 17.0, z * 0.23 + 5.0) * 0.3 + _value(x * 0.62 + 41.0, z * 0.62 + 23.0) * 0.15


static func _hash(x: float, y: float) -> float:
	var q := Vector3(x * 0.1031, y * 0.1030, x * 0.0973)
	q -= q.floor()
	var d := q.dot(Vector3(q.y, q.z, q.x) + Vector3(33.33, 33.33, 33.33))
	q += Vector3(d, d, d)
	var v := (q.x + q.y) * q.z
	return v - floorf(v)


static func _value(x: float, y: float) -> float:
	var cx := floorf(x)
	var cy := floorf(y)
	var fx := x - cx
	var fy := y - cy
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	return lerpf(lerpf(_hash(cx, cy), _hash(cx + 1.0, cy), fx), lerpf(_hash(cx, cy + 1.0), _hash(cx + 1.0, cy + 1.0), fx), fy)


## The field over the town (every 2 m inside the village), sorted: its quantiles turn a
## cover fraction into the shaders' snow line.
static func _field_values() -> PackedFloat32Array:
	if _field_sorted.is_empty():
		var out := PackedFloat32Array()
		var r := JapanVillage.RADIUS
		var x := -r
		while x <= r:
			var z := -r
			while z <= r:
				if x * x + z * z <= r * r:
					out.append(snow_field(x, z))
				z += 2.0
			x += 2.0
		out.sort()
		_field_sorted = out
	return _field_sorted


## The field value below which snow lies when `fraction` of the town is white (0: none;
## 1: above the whole field, the streets and the drifts' lag included).
static func snow_line(fraction: float) -> float:
	if fraction <= 0.0:
		return 0.0
	var values := _field_values()
	if fraction >= 1.0:
		return values[values.size() - 1] + 0.1
	var at := fraction * float(values.size() - 1)
	var i := int(at)
	return lerpf(values[i], values[mini(i + 1, values.size() - 1)], at - float(i))


## The cover fraction at which field value `v` turns white (snow_line's inverse).
static func cover_at(v: float) -> float:
	var values := _field_values()
	if v > values[values.size() - 1]:
		return 1.0
	return float(values.bsearch(v)) / float(values.size() - 1)


static func drift_target() -> int:
	if MemoryGuard.pressure >= 2:
		return 0
	return int(float(DRIFTS[VfxBudget.quality()]) * MemoryGuard.effect_scale())


const DRIFT_SHADER := """
shader_type spatial;
render_mode diffuse_burley, specular_disabled, cull_back;
#include "res://shaders/town_snow.gdshaderinc"
uniform float cover = 0.0;
varying float crest;
varying vec2 spot;
void vertex() {
	// UV2.x: the cover a drift rises at; UV: the vertex's offset from its lobe's middle.
	float g = smoothstep(UV2.x, UV2.x + 0.05, cover);
	vec3 mid = vec3(VERTEX.x - UV.x, 0.0, VERTEX.z - UV.y);
	float s = mix(0.45, 1.0, g);
	if (g <= 0.0) {
		VERTEX = mid - vec3(0.0, 1.0, 0.0);
	} else {
		VERTEX = mid + vec3(UV.x * s, VERTEX.y * g, UV.y * s);
	}
	NORMAL = normalize(vec3(NORMAL.x * g, NORMAL.y * s, NORMAL.z * g) + vec3(0.0, 0.001, 0.0));
	crest = UV2.y;
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
void fragment() {
	ALBEDO = ts_color(spot, 0.012 + crest * 0.05);
	ROUGHNESS = 1.0;
}
"""


## Spots the drifts keep off: (x, z, radius) — where villagers stand and where the hero
## walks up to them, the start, the gate's portal, the warp, the notice board, the stalls,
## the guild door, the snowmen, the tree's gifts and the koi pond's water.
func _drift_clear() -> Array[Vector3]:
	var out: Array[Vector3] = []
	if zone != null and zone.has_method("_villagers"):
		for v in zone.call("_villagers"):
			var spot: Vector3 = v[4]
			out.append(Vector3(spot.x, spot.z, 2.0))
			var yard: Vector3 = spot + (v[6] - spot).normalized() * 2.0
			out.append(Vector3(yard.x, yard.z, 2.0))
	var V := JapanVillage
	for p in [V.START, V.WARP, V.NOTICE]:
		out.append(Vector3(p.x, p.z, 2.6))
	out.append(Vector3(V.GATE.x, V.GATE.z + 4.0, 5.0))
	out.append(Vector3(V.HALL_DOOR.x, V.HALL_DOOR.z, 3.0))
	for p in V.STALLS:
		out.append(Vector3(p.x, p.z, 1.5))
	for p in SNOWMEN:
		out.append(Vector3(p.x, p.z, 1.6))
	out.append(Vector3(SLEIGH.x, SLEIGH.z, 1.8))
	out.append(Vector3(TREE_AT.x, TREE_AT.z, 3.2))
	out.append(Vector3(V.POND.x, V.POND.z, 9.5))
	return out


## Soft drifts over the town: each one to three low lobes, a ragged oval mound sunk a
## little at its rim, rising (UV2.x) once the ground under it has gone white.
func _build_drifts() -> void:
	var want := drift_target()
	if want <= 0:
		return
	if _drift_mat == null:
		var shader := Shader.new()
		shader.code = DRIFT_SHADER
		_drift_mat = ShaderMaterial.new()
		_drift_mat.shader = shader
	var clear := _drift_clear()
	var streets := JapanVillage.paths()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2412
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var all: Array = []
	var seg := 12
	# [radius, height] of each ring (a (1 - r²)^1.5 mound), the rim sunk under the ground.
	var rings := [[0.5, 0.65], [0.84, 0.2], [1.0, -1.0]]
	var verts := 0
	var tries := 0
	while drift_count < want and tries < want * 8:
		tries += 1
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * DRIFT_RADIUS
		var c := Vector2(cos(a), sin(a)) * r
		if not _drift_room(c, 0.0, clear, streets):
			continue
		var rise := cover_at(snow_field(c.x, c.y) + DRIFT_LAG)
		var lobes := 1 + rng.randi() % 3
		var added := 0
		var yaw := rng.randf() * TAU
		var size := rng.randf_range(0.6, 1.5)
		for l in lobes:
			var off := Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-0.4, 0.4)).rotated(yaw) * size * float(l)
			var mid := c + off
			var rx := size * rng.randf_range(0.8, 1.4) / (1.0 + 0.3 * float(l))
			var rz := rx * rng.randf_range(0.45, 0.75)
			if not _drift_room(mid, rx * 0.7, clear, streets):
				continue
			added += 1
			var h := clampf(rx * rng.randf_range(0.14, 0.22), 0.08, 0.32)
			var turn := yaw + rng.randf_range(-0.4, 0.4)
			var p1 := rng.randf() * TAU
			var p2 := rng.randf() * TAU
			var base := verts
			# The crest, then the rings outward.
			st.set_uv(Vector2.ZERO)
			st.set_uv2(Vector2(rise, 1.0))
			st.add_vertex(Vector3(mid.x, h, mid.y))
			for ring in rings:
				for i in seg:
					var t := TAU * float(i) / float(seg)
					var wob := 1.0 + 0.16 * sin(3.0 * t + p1) + 0.08 * sin(5.0 * t + p2)
					var o := Vector2(cos(t) * rx, sin(t) * rz).rotated(turn) * float(ring[0]) * wob
					var y := h * float(ring[1]) if float(ring[1]) >= 0.0 else -0.03
					st.set_uv(o)
					st.set_uv2(Vector2(rise, clampf(y / h, 0.0, 1.0)))
					st.add_vertex(Vector3(mid.x + o.x, y, mid.y + o.y))
			for i in seg:
				var j := (i + 1) % seg
				st.add_index(base)
				st.add_index(base + 1 + i)
				st.add_index(base + 1 + j)
				for k in rings.size() - 1:
					var a0 := base + 1 + k * seg
					var a1 := a0 + seg
					st.add_index(a0 + i)
					st.add_index(a1 + i)
					st.add_index(a0 + j)
					st.add_index(a0 + j)
					st.add_index(a1 + i)
					st.add_index(a1 + j)
			verts += 1 + seg * rings.size()
		if added > 0:
			drift_count += 1
		if verts >= DRIFT_PART:
			_add_drifts(all, st)
			verts = 0
	if drift_count == 0:
		return
	if verts > 0:
		_add_drifts(all, st)
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)
	drifts = MeshInstance3D.new()
	drifts.name = "SnowDrifts"
	drifts.mesh = mesh
	drifts.material_override = _drift_mat.duplicate()
	drifts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drifts.set_meta("visual_only", true)
	add_child(drifts)


## The drifts are one mesh, worked out this many vertices at a time: a SurfaceTool unfolds
## what it finds the normals of into 168 bytes a corner, all in one piece. For the whole town
## at once those pieces were the largest the game asked for (29 MB of a phone's page, which
## never gets smaller again).
const DRIFT_PART := 1000


## Finishes the lobes in `st` (none shares a vertex with another), puts them behind those in
## `all` (Mesh.ARRAY_*) and empties `st` for the next.
static func _add_drifts(all: Array, st: SurfaceTool) -> void:
	st.generate_normals()
	var part := st.commit_to_arrays()
	st.clear()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if all.is_empty():
		all.assign(part)
		return
	var base := (all[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var corners: PackedInt32Array = part[Mesh.ARRAY_INDEX]
	for k in corners.size():
		corners[k] += base
	part[Mesh.ARRAY_INDEX] = corners
	for kind in Mesh.ARRAY_MAX:
		if part[kind] != null:
			var grown: Variant = all[kind]
			grown.append_array(part[kind])
			all[kind] = grown


## Whether a drift lobe at `c` reaching `reach` m stays off the clear spots and the
## streets' walkable middles (the drifts lie along the kerbs).
static func _drift_room(c: Vector2, reach: float, clear: Array[Vector3], streets: Array[PackedVector2Array]) -> bool:
	for k in clear:
		if c.distance_to(Vector2(k.x, k.y)) < k.z + reach:
			return false
	return VillageGround._street(c, streets).x >= 1.4 + reach


## Shows `fraction` of the town under snow: the drifts' cover and the shaders' snow line.
func _set_cover(fraction: float) -> void:
	if absf(fraction - cover) < 0.0005:
		return
	cover = fraction
	if drifts != null:
		(drifts.material_override as ShaderMaterial).set_shader_parameter("cover", fraction)
	if current == self:
		_set_line(snow_line(fraction))


static func _set_line(value: float) -> void:
	shown_line = value
	RenderingServer.global_shader_parameter_set("snow_line", value)


# --- Fireworks ----------------------------------------------------------------------------------

const FIRE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled, fog_disabled;
uniform vec3 center = vec3(0.0, 0.0, -6.0);
uniform float spread = 30.0;
uniform float h_lo = 22.0;
uniform float h_hi = 34.0;
uniform float radius = 13.0;
uniform float period = 3.6;
uniform float active = 8.0;
uniform float boost = 0.0;
varying vec3 col;
varying float alpha;
vec3 hash3(float n) {
	return fract(sin(vec3(n, n + 1.31, n + 2.77)) * vec3(43758.5453, 22578.1459, 19642.349));
}
vec3 hue(float h) {
	return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
}
void vertex() {
	float k = floor(UV2.x);
	float per = mix(period, period * 0.55, boost) * (0.85 + 0.3 * fract(k * 0.618));
	float t = TIME / per + fract(k * 0.371);
	float cyc = floor(t);
	float f = fract(t);
	vec3 h = hash3(k * 17.0 + cyc * 3.1);
	vec3 c = center + vec3((h.x - 0.5) * 2.0 * spread, mix(h_lo, h_hi, h.y), (h.z - 0.5) * spread);
	float rad = radius * (0.7 + 0.6 * fract(h.x * 7.0)) * (1.0 + 0.6 * boost);
	vec3 pos;
	float s = UV2.y;
	float lift = 0.22;
	if (f < lift) {
		float u = f / lift;
		pos = vec3(c.x, mix(3.0, c.y, 1.0 - (1.0 - u) * (1.0 - u)), c.z);
		alpha = COLOR.r;
		s *= 0.7;
		col = vec3(1.0, 0.8, 0.5);
	} else {
		// A trail quad (COLOR.b) follows its spark a little behind, fainter and smaller.
		float u = max(0.0, (f - lift) / (1.0 - lift) - COLOR.b * 0.045);
		float e = 1.0 - pow(1.0 - u, 3.0);
		s *= 1.0 - COLOR.b * 0.35;
		pos = c + VERTEX * rad * e + vec3(0.0, -5.0 * u * u, 0.0);
		alpha = pow(1.0 - u, 1.3) * (0.7 + 0.3 * sin(TIME * 31.0 + COLOR.g * 60.0));
		col = mix(hue(h.z), hue(fract(h.z + 0.45)), step(0.62, COLOR.g));
		col = mix(col, vec3(1.0), smoothstep(0.12, 0.0, u) * 0.8);
		alpha *= 1.0 - COLOR.b * 0.5;
	}
	alpha *= step(k + 0.5, active);
	vec4 view = VIEW_MATRIX * vec4(pos, 1.0);
	view.xy += (UV - 0.5) * s;
	VERTEX = view.xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float d = length(UV - 0.5);
	float a = pow(smoothstep(0.5, 0.0, d), 1.5) * alpha;
	ALBEDO = mix(col, vec3(1.0), smoothstep(0.15, 0.0, d)) * a;
	ALPHA = a;
}
"""


static func burst_count() -> int:
	if MemoryGuard.pressure >= 2:
		return 2
	return FIREWORKS[VfxBudget.quality()]


func _build_fireworks() -> void:
	if GameSettings.safe_picture:
		return
	var bursts := burst_count()
	var sparks: int = SPARKS[VfxBudget.quality()]
	if _fire_mat == null:
		var shader := Shader.new()
		shader.code = FIRE_SHADER
		_fire_mat = ShaderMaterial.new()
		_fire_mat.shader = shader
	var rng := RandomNumberGenerator.new()
	rng.seed = Christmas.YEAR
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	var q := 0
	for k in bursts:
		for s in sparks:
			# Evenly round a sphere (a Fibonacci spiral), a little jitter.
			var y := 1.0 - 2.0 * (float(s) + 0.5) / float(sparks)
			var r := sqrt(maxf(0.0, 1.0 - y * y))
			var a := float(s) * 2.39996 + float(k)
			var dir := Vector3(cos(a) * r, y, sin(a) * r) * rng.randf_range(0.85, 1.05)
			var tone := rng.randf()
			var size := rng.randf_range(1.4, 2.1)
			# The spark, then its trail quad.
			for trail in 2:
				for c in corners:
					st.set_color(Color(1.0 if s == 0 and trail == 0 else 0.0, tone, float(trail), 1.0))
					st.set_uv(c)
					st.set_uv2(Vector2(float(k) + 0.5, size))
					st.set_normal(Vector3.BACK)
					st.add_vertex(dir)
				for j in [0, 1, 2, 0, 2, 3]:
					st.add_index(q * 4 + j)
				q += 1
	fireworks = MeshInstance3D.new()
	fireworks.name = "Fireworks"
	fireworks.mesh = st.commit()
	fireworks.material_override = _fire_mat.duplicate()
	(fireworks.material_override as ShaderMaterial).set_shader_parameter("center", FIREWORK_CENTER)
	(fireworks.material_override as ShaderMaterial).set_shader_parameter("active", float(bursts))
	fireworks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fireworks.custom_aabb = AABB(Vector3(-80, -10, -80), Vector3(160, 90, 160))
	fireworks.set_meta("visual_only", true)
	fireworks.visible = false
	add_child(fireworks)


func _build_sign() -> void:
	sign_label = Label3D.new()
	sign_label.name = "NewYearSign"
	sign_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign_label.font_size = 110
	sign_label.pixel_size = 0.02
	sign_label.outline_size = 24
	sign_label.modulate = Color("ffe066")
	sign_label.outline_modulate = Color("7a1020")
	sign_label.position = TREE_AT + Vector3(0, TREE_HEIGHT + 3.4, 0)
	sign_label.visibility_range_end = 140.0
	sign_label.no_depth_test = false
	sign_label.visible = false
	add_child(sign_label)


# --- Every second -----------------------------------------------------------------------------

func _process(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 1.0
	_update(Christmas.now())


## The bulbs follow the night, the fireworks and the sign the countdown; at midnight the
## banner and the big burst.
func _update(now: float) -> void:
	var night := 0.0
	var dn: Variant = zone.get("day_night") if zone != null else null
	if dn is DayNight and is_instance_valid(dn):
		night = clampf((dn as DayNight).now.night, 0.0, 1.0)
	elif not is_nan(DayNight.fixed_hour):
		night = clampf(DayNight.night_light(DayNight.fixed_hour), 0.0, 1.0)
	if Christmas.bonus_on(now):
		night = 1.0
	if lights != null and absf(night - _night) > 0.01:
		_night = night
		(lights.material_override as ShaderMaterial).set_shader_parameter("night", night)
	_set_cover(Christmas.snow_cover(now))
	var on_now := Christmas.fireworks_on(now)
	if fireworks != null:
		fireworks.visible = on_now
		if on_now:
			var burst := Christmas.burst(now)
			var mat := fireworks.material_override as ShaderMaterial
			mat.set_shader_parameter("boost", burst)
	sign_label.visible = on_now
	if on_now:
		if now < float(Christmas.NEW_YEAR):
			var left := int(ceil(float(Christmas.NEW_YEAR) - now))
			sign_label.text = "นับถอยหลังสู่ปี %d\n%02d:%02d:%02d" % [Christmas.YEAR, left / 3600, (left % 3600) / 60, left % 60]
			sign_label.modulate = Color("e8f4ff")
		else:
			sign_label.text = "%s!" % Christmas.NEW_YEAR_TEXT
			sign_label.modulate = Color("ffe066")
			if not _told_new and now - float(Christmas.NEW_YEAR) < Christmas.BURST_LENGTH:
				_told_new = true
				if zone != null and zone.has_signal("banner_requested"):
					zone.emit_signal("banner_requested", "%s!" % Christmas.NEW_YEAR_TEXT)
				if not GameSettings.safe_picture:
					Game.screen_flash.emit(Color("ffe066"), 0.25)
