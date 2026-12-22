extends RefCounted
## The great figures of the Muay Thai fighter and the mechanic: one big outlined sign per
## skill, cut out of flat toon card (dark ink plate, coloured face, a paler highlight),
## drawn with shaders/god_solid.gdshader. Every figure is about 2 m tall round its origin,
## faces +Z, is built once and cached: one mesh, one draw.
##   Muay Thai  khru (the seated ไหว้ครู), archer (พระรามแผลงศร of รำมวย), garuda, yaksha,
##              hanuman, tiger, erawan, fan (กนก), gong
##   mechanic   sledge / sledge_volt / sledge_hot, shield, engine_shield, titan_helm

const SOLID := preload("res://shaders/god_solid.gdshader")
## The look of a sign on the solid shader: its own flat colours, whole, no rim light.
const LOOK := {"tint": Color.WHITE, "ember": Color.WHITE, "glow": Color("fff2d0"), "shadow": Color("5a2a3a"), "rim": 0.0,
	"heat": 0.0, "spread": 1.0, "whole": 1.0, "flap": 0.0, "motion": 0}
const RED := Color("d8281c")
const RED_DK := Color("8e1410")
const RED_HI := Color("ff6a48")
const GOLD := Color("ffbe2c")
const GOLD_DK := Color("d07a10")
const GOLD_HI := Color("fff0a4")
const SKIN := Color("e09a5c")
const SKIN_DK := Color("bc6c38")
const SKIN_HI := Color("ffd2a0")
const IVORY := Color("fff6e0")
const INK := Color("3a0a08")
const STEEL := Color("9fb0c6")
const STEEL_DK := Color("5f6f88")
const STEEL_HI := Color("eaf4ff")
const STEEL_INK := Color("151c2c")
const WOOD := Color("a8622c")
static var _cache := {}
static var _z := 0.0
static var _ink := INK


static func get_mesh(kind: String) -> ArrayMesh:
	if _cache.has(kind):
		return _cache[kind]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_z = 0.0
	_ink = INK
	match kind:
		"khru": _khru(st)
		"archer": _archer(st)
		"garuda": _garuda(st)
		"yaksha": _yaksha(st)
		"hanuman": _hanuman(st)
		"tiger": _tiger(st)
		"erawan": _erawan(st)
		"fan": _fan(st, [RED_DK, RED, GOLD_DK, GOLD])
		"fan_gold": _fan(st, [GOLD_DK, Color("f08a18"), RED_DK, GOLD])
		"gong": _gong(st)
		"sledge": _sledge(st, "spark")
		"sledge_volt": _sledge(st, "volt")
		"sledge_hot": _sledge(st, "hot")
		"sledge_wake": _wake(st, GOLD_DK, GOLD, GOLD_HI)
		"sledge_volt_wake": _wake(st, Color("1f6ae0"), Color("4cc4ff"), Color.WHITE)
		"sledge_hot_wake": _wake(st, RED, Color("ff8a1e"), GOLD_HI)
		"shield": _shield(st, false)
		"engine_shield": _shield(st, true)
		"titan_helm": _titan_helm(st)
		_: return null
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays())
	_cache[kind] = mesh
	return mesh


static func release() -> void:
	_cache.clear()


# --- cutting card -----------------------------------------------------------

static func _v(st: SurfaceTool, p: Vector2, z: float, col: Color) -> void:
	st.set_color(col)
	st.set_uv(Vector2(1.0, 1.0))
	st.set_uv2(Vector2.ZERO)
	st.set_normal(Vector3.BACK)
	st.add_vertex(Vector3(p.x, p.y, z))


## A flat polygon shaded from [param lo] at its foot to [param hi] at its head.
static func _poly(st: SurfaceTool, pts: PackedVector2Array, lo: Color, hi: Color) -> void:
	var tris := Geometry2D.triangulate_polygon(pts)
	var low := INF
	var high := -INF
	for p in pts:
		low = minf(low, p.y)
		high = maxf(high, p.y)
	_z += 0.006
	for i in tris:
		_v(st, pts[i], _z, lo.lerp(hi, clampf((pts[i].y - low) / maxf(high - low, 0.001), 0.0, 1.0)))


## A shape on its dark plate.
static func _cut(st: SurfaceTool, pts: PackedVector2Array, lo: Color, hi: Color, edge := 0.05) -> void:
	if Geometry2D.is_polygon_clockwise(pts):
		pts = pts.duplicate()
		pts.reverse()
	for plate in Geometry2D.offset_polygon(pts, edge, Geometry2D.JOIN_ROUND):
		if not Geometry2D.is_polygon_clockwise(plate):
			_poly(st, plate, _ink, _ink)
	_poly(st, pts, lo, hi)


## A smooth closed outline through [param pts] (x, y pairs).
static func _loop(flat: Array, steps := 5) -> PackedVector2Array:
	var pts := []
	for i in range(0, flat.size(), 2):
		pts.append(Vector2(flat[i], flat[i + 1]))
	var out := PackedVector2Array()
	var n := pts.size()
	for i in n:
		for s in steps:
			out.append((pts[i] as Vector2).cubic_interpolate(pts[(i + 1) % n], pts[(i - 1 + n) % n], pts[(i + 2) % n], float(s) / float(steps)))
	return out


## The same from a right half running from the top of the axis to its foot.
static func _both(flat: Array, steps := 5) -> PackedVector2Array:
	var all := flat.duplicate()
	for i in range(flat.size() - 2, -1, -2):
		if absf(flat[i]) > 0.001:
			all.append(-float(flat[i]))
			all.append(flat[i + 1])
	return _loop(all, steps)


## A sharp-cornered outline.
static func _sharp(flat: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, flat.size(), 2):
		out.append(Vector2(flat[i], flat[i + 1]))
	return out


static func _flip(pts: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(pts.size() - 1, -1, -1):
		out.append(Vector2(-pts[i].x, pts[i].y))
	return out


static func _oval(x: float, y: float, rx: float, ry: float, tilt := 0.0, n := 20) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		out.append(Vector2(x, y) + Vector2(cos(a) * rx, sin(a) * ry).rotated(tilt))
	return out


static func _box(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return _sharp([x0, y0, x1, y0, x1, y1, x0, y1])


## A tapering limb or stroke along [param flat] points, [param w0] to [param w1] half wide,
## round at both ends.
static func _limb(flat: Array, w0: float, w1: float) -> PackedVector2Array:
	var pts := []
	for i in range(0, flat.size(), 2):
		pts.append(Vector2(flat[i], flat[i + 1]))
	var path := []
	var n := pts.size()
	for i in n - 1:
		for s in 5:
			path.append((pts[i] as Vector2).cubic_interpolate(pts[i + 1], pts[maxi(i - 1, 0)], pts[mini(i + 2, n - 1)], float(s) / 5.0))
	path.append(pts[n - 1])
	var left := []
	var right := []
	var m := path.size()
	for i in m:
		var along: Vector2 = ((path[mini(i + 1, m - 1)] as Vector2) - (path[maxi(i - 1, 0)] as Vector2)).normalized()
		var side := Vector2(-along.y, along.x) * lerpf(w0, w1, float(i) / float(m - 1))
		left.append((path[i] as Vector2) + side)
		right.append((path[i] as Vector2) - side)
	var out := PackedVector2Array()
	for p: Vector2 in right:
		out.append(p)
	for c in 5: # the far cap
		var d := ((path[m - 1] as Vector2) - (path[m - 2] as Vector2)).normalized()
		out.append((path[m - 1] as Vector2) + d.rotated(-PI * 0.5 + PI * float(c + 1) / 6.0) * w1)
	for i in range(m - 1, -1, -1):
		out.append(left[i])
	for c in 5:
		var d := ((path[0] as Vector2) - (path[1] as Vector2)).normalized()
		out.append((path[0] as Vector2) + d.rotated(-PI * 0.5 + PI * float(c + 1) / 6.0) * w0)
	return out


## A line of ink (or of any colour) without a plate.
static func _line(st: SurfaceTool, flat: Array, w0: float, w1: float, col: Color) -> void:
	_poly(st, _limb(flat, w0, w1), col, col)


## A กนก tongue: swells from its base, hooks over at the tip.
static func _kanok(bx: float, by: float, length: float, angle: float, width: float, curl: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var spine := []
	for i in 13:
		var t := float(i) / 12.0
		spine.append(Vector2(curl * length * (0.16 * sin(PI * t) + 0.34 * pow(maxf(t - 0.5, 0.0) * 2.0, 2.0)), length * t))
	for i in 13:
		var t := float(i) / 12.0
		var along: Vector2 = ((spine[mini(i + 1, 12)] as Vector2) - (spine[maxi(i - 1, 0)] as Vector2)).normalized()
		out.append((spine[i] as Vector2) + Vector2(along.y, -along.x) * width * (pow(sin(PI * (0.18 + 0.82 * t)), 0.8) + 0.01))
	for i in range(11, -1, -1):
		var t := float(i) / 12.0
		var along: Vector2 = ((spine[mini(i + 1, 12)] as Vector2) - (spine[maxi(i - 1, 0)] as Vector2)).normalized()
		out.append((spine[i] as Vector2) - Vector2(along.y, -along.x) * width * (pow(sin(PI * (0.18 + 0.82 * t)), 0.8) + 0.01))
	var turned := PackedVector2Array()
	for p in out:
		turned.append(p.rotated(angle) + Vector2(bx, by))
	return turned


static func _tongue(st: SurfaceTool, bx: float, by: float, length: float, angle: float, width: float, curl: float, lo: Color, hi: Color, inner := Color(0, 0, 0, 0), edge := 0.045) -> void:
	_cut(st, _kanok(bx, by, length, angle, width, curl), lo, hi, edge)
	if inner.a > 0.0:
		_poly(st, _kanok(bx, by, length * 0.62, angle, width * 0.42, curl * 0.8), inner, inner)


static func _pair(st: SurfaceTool, pts: PackedVector2Array, lo: Color, hi: Color, edge := 0.05) -> void:
	_cut(st, pts, lo, hi, edge)
	_cut(st, _flip(pts), lo, hi, edge)


static func _pair_flat(st: SurfaceTool, pts: PackedVector2Array, col: Color) -> void:
	_poly(st, pts, col, col)
	_poly(st, _flip(pts), col, col)


# --- the fighter's figures ---------------------------------------------------

## A fan of กนก flame, 2.6 wide, opening upward from the origin.
static func _fan(st: SurfaceTool, c: Array) -> void:
	for k in [0, 6, 1, 5, 2, 4, 3]:
		var a := (float(k) - 3.0) * -0.46
		_tongue(st, sin(-a) * 0.2, cos(a) * 0.1, 1.55 - 0.08 * absf(float(k) - 3.0), a, 0.27, 0.55 * signf(a) if k != 3 else 0.0, c[1], c[1].lerp(c[3], 0.35), c[3])
	for k in [0, 4, 1, 3, 2]:
		var a := (float(k) - 2.0) * -0.5
		_tongue(st, sin(-a) * 0.1, 0.0, 0.85, a, 0.17, 0.4 * signf(a), c[2], c[3], GOLD_HI)
	_cut(st, _oval(0, 0.02, 0.24, 0.2), c[0], c[1])
	_poly(st, _oval(0, 0.04, 0.11, 0.09), c[3], GOLD_HI)


## The crown of a khon mask: a brow band and tiers tapering to a spire, its foot at
## [param y], [param w] half wide.
static func _crown(st: SurfaceTool, y: float, w: float, lo := GOLD_DK, hi := GOLD) -> void:
	_cut(st, _both([0, y + 1.02, 0.05, y + 0.72, 0.13, y + 0.56, w * 0.42, y + 0.36, w * 0.8, y + 0.2, w, y + 0.02, 0, y - 0.04], 4), lo, hi)
	_poly(st, _both([0, y + 0.5, w * 0.26, y + 0.36, w * 0.18, y + 0.26, 0, y + 0.22], 3), GOLD_HI, GOLD_HI)
	_cut(st, _limb([-w, y + 0.03, 0, y + 0.1, w, y + 0.03], 0.085, 0.085), RED_DK, RED, 0.04)
	for k in 5:
		var x := (float(k) - 2.0) * w * 0.42
		_poly(st, _oval(x, y + 0.1 - 0.03 * absf(float(k) - 2.0), 0.045, 0.05, 0.0, 10), GOLD_HI, GOLD_HI)


## The teacher's pupil at ไหว้ครู: kneeling, palms pressed at the chest, eyes closed, the
## มงคล on the brow and ประเจียด on both arms.
static func _khru(st: SurfaceTool) -> void:
	# The legs folded wide, red shorts with a gold hem.
	_pair(st, _limb([0.25, -0.62, 0.95, -0.74, 0.35, -0.95], 0.23, 0.15), SKIN_DK, SKIN)
	_cut(st, _both([0, -0.28, 0.4, -0.34, 0.86, -0.56, 0.78, -0.92, 0.3, -0.86, 0, -0.95]), RED_DK, RED)
	_pair_flat(st, _limb([0.88, -0.56, 0.79, -0.92], 0.055, 0.055), GOLD)
	_poly(st, _both([0, -0.42, 0.1, -0.5, 0.13, -0.88, 0, -0.9], 3), GOLD_DK, GOLD)
	_cut(st, _both([0, 0.5, 0.4, 0.5, 0.56, 0.3, 0.42, -0.02, 0.38, -0.34, 0, -0.38]), SKIN_DK, SKIN)
	_cut(st, _limb([-0.38, -0.33, 0, -0.38, 0.38, -0.33], 0.07, 0.07), GOLD_DK, GOLD, 0.035)
	# The arms bent into the wai.
	_pair(st, _limb([0.54, 0.32, 0.8, -0.14], 0.17, 0.14), SKIN_DK, SKIN)
	_pair(st, _limb([0.8, -0.14, 0.12, 0.14], 0.15, 0.1), SKIN_DK, SKIN)
	_pair(st, _limb([0.55, 0.16, 0.79, 0.26], 0.07, 0.07), RED_DK, RED, 0.035)
	_tongue(st, 0.8, 0.2, 0.4, -2.2, 0.06, 0.5, RED_DK, RED, Color(0, 0, 0, 0), 0.03)
	_tongue(st, -0.8, 0.2, 0.4, 2.2, 0.06, -0.5, RED_DK, RED, Color(0, 0, 0, 0), 0.03)
	# The head, bowed a little, black hair and the มงคล with its tail standing up.
	_cut(st, _oval(0, 0.92, 0.4, 0.42), SKIN, SKIN_HI)
	_pair(st, _oval(0.41, 0.88, 0.07, 0.1), SKIN_DK, SKIN, 0.03)
	_poly(st, _both([0, 1.38, 0.3, 1.28, 0.42, 1.02, 0.34, 1.02, 0.2, 1.1, 0, 1.12]), Color("2a1420"), Color("5a3038"))
	_cut(st, _kanok(0.0, 1.16, 0.72, 0.0, 0.1, 0.0), GOLD_DK, GOLD, 0.04)
	_cut(st, _limb([-0.42, 1.02, 0, 1.17, 0.42, 1.02], 0.085, 0.085), RED_DK, RED, 0.04)
	_line(st, [-0.38, 1.04, 0, 1.18, 0.38, 1.04], 0.022, 0.022, GOLD)
	_pair_flat(st, _limb([0.08, 0.89, 0.17, 0.84, 0.26, 0.9], 0.022, 0.022), INK)
	_pair_flat(st, _limb([0.07, 1.0, 0.17, 1.02, 0.27, 0.98], 0.02, 0.012), INK)
	_line(st, [-0.09, 0.67, 0, 0.64, 0.09, 0.67], 0.018, 0.018, INK)
	# The pressed palms, over all.
	_cut(st, _both([0, 0.62, 0.09, 0.44, 0.15, 0.2, 0.12, 0.02, 0, 0.0]), SKIN, SKIN_HI)
	_line(st, [0, 0.56, 0, 0.05], 0.014, 0.014, INK)


## พระรามแผลงศร of the รำมวย: a deep lunge, a great gold bow drawn to the ear.
static func _archer(st: SurfaceTool) -> void:
	# The bow behind the hands: a crescent of gold with กนก tips.
	_cut(st, _loop([0.82, 1.42, 1.2, 1.05, 1.34, 0.55, 1.2, 0.02, 0.8, -0.38, 1.06, 0.08, 1.14, 0.55, 1.06, 1.0]), GOLD_DK, GOLD)
	_tongue(st, 0.84, 1.36, 0.45, 0.25, 0.09, -0.7, GOLD_DK, GOLD, GOLD_HI, 0.04)
	_tongue(st, 0.82, -0.32, 0.45, 2.9, 0.09, 0.7, GOLD_DK, GOLD, GOLD_HI, 0.04)
	_line(st, [0.84, 1.36, -0.3, 0.62], 0.018, 0.018, IVORY)
	_line(st, [0.82, -0.32, -0.3, 0.62], 0.018, 0.018, IVORY)
	# The legs: one stretched back, one bent under him.
	_cut(st, _limb([-0.05, -0.3, -0.62, -0.62, -1.2, -0.98], 0.2, 0.1), SKIN_DK, SKIN)
	_cut(st, _limb([-1.2, -0.98, -1.42, -0.94], 0.09, 0.07), SKIN_DK, SKIN)
	_cut(st, _limb([0.62, -0.34, 0.62, -0.92], 0.15, 0.1), SKIN_DK, SKIN)
	_cut(st, _limb([0.58, -0.99, 0.86, -1.0], 0.09, 0.07), SKIN_DK, SKIN)
	_cut(st, _limb([0.08, -0.26, 0.62, -0.32], 0.24, 0.19), SKIN_DK, SKIN)
	_cut(st, _loop([-0.3, 0.0, 0.3, 0.0, 0.62, -0.1, 0.5, -0.56, 0.1, -0.52, -0.42, -0.74, -0.58, -0.38]), RED_DK, RED)
	_line(st, [0.6, -0.1, 0.5, -0.54], 0.045, 0.045, GOLD)
	_line(st, [-0.58, -0.38, -0.43, -0.73], 0.045, 0.045, GOLD)
	_tongue(st, 0.02, -0.1, 0.72, 3.1, 0.13, 0.4, GOLD_DK, GOLD, RED, 0.04)
	# The body and both arms: the bow arm straight, the other drawn to the ear.
	_cut(st, _loop([-0.36, 0.62, 0.34, 0.64, 0.44, 0.44, 0.3, 0.1, 0.28, -0.06, -0.28, -0.06, -0.3, 0.12, -0.44, 0.42]), SKIN_DK, SKIN)
	_cut(st, _limb([-0.28, -0.04, 0.28, -0.04], 0.075, 0.075), GOLD_DK, GOLD, 0.035)
	_cut(st, _limb([0.36, 0.52, 0.8, 0.56, 1.14, 0.56], 0.15, 0.1), SKIN_DK, SKIN)
	_cut(st, _oval(1.2, 0.56, 0.14, 0.14), RED_DK, RED)
	_cut(st, _limb([-0.36, 0.5, -0.92, 0.6], 0.15, 0.13), SKIN_DK, SKIN)
	_cut(st, _limb([-0.92, 0.6, -0.36, 0.64], 0.13, 0.1), SKIN_DK, SKIN)
	_cut(st, _oval(-0.3, 0.64, 0.14, 0.14), RED_DK, RED)
	_cut(st, _limb([0.6, 0.4, 0.62, 0.7], 0.06, 0.06), RED_DK, RED, 0.035)
	_cut(st, _limb([-0.66, 0.42, -0.64, 0.7], 0.06, 0.06), RED_DK, RED, 0.035)
	# The arrow of light laid over the bow.
	_line(st, [-0.24, 0.6, 1.5, 0.6], 0.03, 0.03, INK)
	_line(st, [-0.24, 0.6, 1.5, 0.6], 0.016, 0.016, GOLD_HI)
	_cut(st, _sharp([1.44, 0.44, 1.86, 0.6, 1.44, 0.76, 1.54, 0.6]), GOLD_DK, GOLD, 0.04)
	# The head turned to the mark.
	_cut(st, _oval(0.03, 1.0, 0.33, 0.35), SKIN, SKIN_HI)
	_poly(st, _loop([-0.32, 1.0, -0.26, 1.26, 0.02, 1.37, 0.28, 1.26, 0.35, 1.1, 0.0, 1.14, -0.18, 0.86]), Color("2a1420"), Color("5a3038"))
	_cut(st, _kanok(-0.22, 1.12, 0.62, 0.75, 0.08, 0.3), GOLD_DK, GOLD, 0.035)
	_cut(st, _limb([-0.32, 1.06, 0.02, 1.17, 0.36, 1.08], 0.07, 0.07), RED_DK, RED, 0.035)
	_line(st, [-0.28, 1.08, 0.02, 1.18, 0.33, 1.09], 0.018, 0.018, GOLD)
	_line(st, [0.06, 0.98, 0.06, 0.9], 0.026, 0.026, INK)
	_line(st, [0.25, 0.98, 0.25, 0.9], 0.026, 0.026, INK)
	_line(st, [0.1, 0.78, 0.22, 0.79], 0.016, 0.016, INK)


## A glaring eye with its painted lid.
static func _glare(st: SurfaceTool, x: float, y: float, r: float, iris: Color, brow: Color) -> void:
	_pair(st, _oval(x, y, r, r * 0.9), IVORY, Color.WHITE, 0.035)
	_pair_flat(st, _oval(x - r * 0.12, y, r * 0.55, r * 0.55, 0.0, 14), iris)
	_pair_flat(st, _oval(x - r * 0.12, y, r * 0.28, r * 0.28, 0.0, 12), INK)
	_pair(st, _limb([x - r * 1.05, y + r * 0.62, x + r * 0.2, y + r * 1.12, x + r * 1.5, y + r * 1.5], r * 0.34, r * 0.12), brow, brow, 0.03)


## The guardian garuda: a crowned beak between two spread wings of red and gold.
static func _garuda(st: SurfaceTool) -> void:
	for tier in 2:
		for k in 5:
			var a := -1.95 + 0.34 * float(k) if tier == 0 else -1.75 + 0.32 * float(k)
			var length := (1.62 - 0.1 * float(k)) if tier == 0 else (1.0 - 0.05 * float(k))
			var lo := RED_DK if tier == 0 else GOLD_DK
			var hi := RED if tier == 0 else GOLD
			var inner := GOLD if tier == 0 else GOLD_HI
			var feather := _kanok(0.24, -0.12, length, a, 0.19 if tier == 0 else 0.14, -0.28)
			_pair(st, feather, lo, hi)
			_pair_flat(st, _kanok(0.24, -0.12, length * 0.72, a, 0.055, -0.24), inner)
	# The breast and its collar.
	_cut(st, _both([0, -0.1, 0.42, -0.18, 0.4, -0.6, 0.16, -0.98, 0, -1.08]), RED_DK, RED)
	for k in 3:
		_cut(st, _limb([-0.36 + 0.1 * float(k), -0.42 - 0.17 * float(k), 0, -0.54 - 0.17 * float(k), 0.36 - 0.1 * float(k), -0.42 - 0.17 * float(k)], 0.05, 0.05), GOLD_DK, GOLD, 0.03)
	# The head, the glare, the hooked beak.
	_cut(st, _both([0, 0.62, 0.36, 0.56, 0.52, 0.28, 0.42, -0.02, 0.2, -0.22, 0, -0.26]), RED, RED_HI)
	_pair(st, _kanok(0.44, 0.14, 0.62, -0.75, 0.13, -0.6), GOLD_DK, GOLD)
	_crown(st, 0.52, 0.46)
	_glare(st, 0.24, 0.3, 0.135, GOLD, IVORY)
	_cut(st, _both([0, 0.26, 0.15, 0.16, 0.24, 0.0, 0.14, -0.14, 0.06, -0.3, 0, -0.46]), GOLD_DK, GOLD_HI)
	_line(st, [-0.21, -0.02, 0, 0.03, 0.21, -0.02], 0.02, 0.02, INK)


## The iron yaksha who keeps the temple gate: steel face, rolling eyes, tusks, gold crown.
static func _yaksha(st: SurfaceTool) -> void:
	for k in 3:
		_pair(st, _kanok(0.6, -0.2 + 0.3 * float(k), 0.85 - 0.1 * float(k), -1.15 + 0.35 * float(k), 0.19, -0.6), GOLD_DK, GOLD)
	_cut(st, _both([0, 0.66, 0.5, 0.62, 0.78, 0.3, 0.76, -0.25, 0.56, -0.72, 0.25, -0.95, 0, -1.0]), STEEL_DK, STEEL)
	_pair_flat(st, _loop([0.42, 0.52, 0.66, 0.3, 0.68, 0.0, 0.58, 0.2]), STEEL_HI)
	_crown(st, 0.56, 0.72)
	_glare(st, 0.33, 0.27, 0.21, RED, GOLD)
	_cut(st, _both([0, 0.24, 0.1, 0.12, 0.24, -0.04, 0.2, -0.16, 0, -0.18]), STEEL, STEEL_HI, 0.04)
	_pair_flat(st, _oval(0.1, -0.09, 0.05, 0.035, 0.0, 10), INK)
	# The grin: red lips, white teeth, curling tusks.
	_cut(st, _both([0, -0.26, 0.3, -0.22, 0.56, -0.14, 0.52, -0.48, 0.26, -0.7, 0, -0.74]), RED_DK, RED)
	_poly(st, _both([0, -0.34, 0.28, -0.31, 0.46, -0.26, 0.4, -0.46, 0.22, -0.6, 0, -0.63]), INK, INK)
	for k in 6:
		var x := (float(k) - 2.5) * 0.145
		_poly(st, _box(x - 0.062, -0.44 + 0.02 * absf(float(k) - 2.5), x + 0.062, -0.34 + 0.02 * absf(float(k) - 2.5)), IVORY, Color.WHITE)
		if k > 0 and k < 5:
			_poly(st, _box(x - 0.058, -0.6, x + 0.058, -0.5), IVORY, IVORY)
	_pair(st, _kanok(0.42, -0.52, 0.58, -0.35, 0.085, 0.4), IVORY, Color.WHITE, 0.04)
	for k in 3:
		_pair(st, _oval(0.16 + 0.17 * float(k), 0.56 + 0.0 * float(k), 0.03, 0.03, 0.0, 8), GOLD, GOLD_HI, 0.015)


## Hanuman, the white monkey: crown, round eyes, a laughing muzzle with fangs.
static func _hanuman(st: SurfaceTool) -> void:
	var fur := Color("fffaf0")
	var fur_dk := Color("cfd8ea")
	_pair(st, _oval(0.76, 0.12, 0.25, 0.3), fur_dk, fur)
	_pair_flat(st, _oval(0.78, 0.12, 0.13, 0.17), Color("ff9a8a"))
	for k in 3:
		_pair(st, _kanok(0.6, -0.5 + 0.08 * float(k), 0.6, -2.0 + 0.42 * float(k), 0.13, -0.5), fur_dk, fur)
	_cut(st, _both([0, 0.68, 0.46, 0.62, 0.74, 0.3, 0.7, -0.2, 0.5, -0.66, 0.22, -0.9, 0, -0.94]), fur_dk, fur)
	# The painted mask round the eyes: red swirls.
	_pair_flat(st, _loop([0.08, 0.36, 0.34, 0.52, 0.62, 0.36, 0.56, 0.02, 0.32, -0.04, 0.12, 0.08]), Color("ff8a5a"))
	_crown(st, 0.56, 0.66)
	_glare(st, 0.31, 0.23, 0.17, GOLD, RED)
	_cut(st, _both([0, 0.06, 0.26, 0.0, 0.5, -0.24, 0.46, -0.6, 0.2, -0.82, 0, -0.84]), Color("ffd8b0"), Color("fff0dc"), 0.04)
	_cut(st, _both([0, 0.06, 0.13, 0.0, 0.1, -0.12, 0, -0.14], 4), RED_DK, RED, 0.03)
	_cut(st, _both([0, -0.26, 0.24, -0.24, 0.42, -0.28, 0.34, -0.56, 0.14, -0.7, 0, -0.71]), Color("7a0c18"), Color("4a0610"), 0.04)
	_poly(st, _both([0, -0.52, 0.16, -0.55, 0.12, -0.67, 0, -0.69]), Color("ff7a7a"), Color("ff9a8a"))
	_poly(st, _both([0, -0.27, 0.2, -0.26, 0.32, -0.28, 0.28, -0.36, 0, -0.38], 3), IVORY, Color.WHITE)
	_pair(st, _sharp([0.2, -0.3, 0.33, -0.3, 0.27, -0.52]), IVORY, Color.WHITE, 0.022)


## The burning tiger of the ยันต์: stripes, a flame mane, a roaring mouth.
static func _tiger(st: SurfaceTool) -> void:
	var fur := Color("ff8a1e")
	var fur_dk := Color("d84e0c")
	for k in 7:
		var a := (float(k) - 3.0) * -0.5
		_tongue(st, sin(-a) * 0.4, cos(a) * 0.42, 0.95, a, 0.24, 0.5 * signf(a) if k != 3 else 0.0, RED_DK, RED, GOLD)
	_pair(st, _oval(0.56, 0.62, 0.23, 0.23), fur_dk, fur)
	_pair_flat(st, _oval(0.56, 0.61, 0.11, 0.11), Color("5a1c10"))
	_cut(st, _both([0, 0.74, 0.44, 0.68, 0.76, 0.34, 0.84, -0.1, 0.64, -0.55, 0.3, -0.85, 0, -0.9]), fur_dk, fur)
	_pair_flat(st, _loop([0.5, 0.0, 0.8, 0.02, 0.76, -0.24, 0.6, -0.5, 0.36, -0.7, 0.4, -0.3]), IVORY)
	for s in [[0.0, 0.72, 0.0, 0.42, 0.06], [0.16, 0.7, 0.11, 0.46, 0.045], [0.3, 0.68, 0.22, 0.5, 0.04]]:
		_pair_flat(st, _limb([s[0], s[1], s[2], s[3]], s[4], 0.012), INK)
	for k in 3:
		_pair_flat(st, _limb([0.8 - 0.04 * float(k), 0.18 - 0.2 * float(k), 0.52, 0.12 - 0.17 * float(k)], 0.045, 0.012), INK)
	_glare(st, 0.31, 0.22, 0.15, Color("ffd428"), IVORY)
	_cut(st, _both([0, 0.02, 0.24, 0.02, 0.42, -0.16, 0.36, -0.34, 0.14, -0.38, 0, -0.32]), IVORY, Color.WHITE, 0.04)
	_cut(st, _both([0, 0.12, 0.16, 0.1, 0.1, -0.04, 0, -0.1], 4), Color("b02838"), Color("ff7a7a"), 0.03)
	_cut(st, _both([0, -0.34, 0.16, -0.38, 0.36, -0.34, 0.34, -0.6, 0.18, -0.76, 0, -0.78]), Color("8a0c14"), Color("4a0610"), 0.04)
	_poly(st, _both([0, -0.58, 0.16, -0.6, 0.12, -0.72, 0, -0.74]), Color("ff7a7a"), Color("ff9a8a"))
	_pair(st, _sharp([0.17, -0.37, 0.32, -0.35, 0.25, -0.6]), IVORY, Color.WHITE, 0.022)
	_pair(st, _sharp([0.14, -0.74, 0.25, -0.69, 0.19, -0.56]), IVORY, Color.WHITE, 0.02)


## Erawan, the war elephant: great ears, gold brow plate, tusks, the trunk flung up.
static func _erawan(st: SurfaceTool) -> void:
	var hide := Color("a8b8d8")
	var hide_dk := Color("6a78a6")
	_pair(st, _loop([0.42, 0.55, 0.9, 0.78, 1.3, 0.5, 1.32, 0.0, 1.04, -0.5, 0.72, -0.6, 0.5, -0.2]), hide_dk, hide)
	_pair_flat(st, _loop([0.6, 0.42, 0.92, 0.58, 1.16, 0.38, 1.16, 0.02, 0.96, -0.34, 0.76, -0.38, 0.62, -0.05]), Color("ffb0a0"))
	_cut(st, _both([0, 0.86, 0.36, 0.84, 0.6, 0.52, 0.6, 0.1, 0.46, -0.3, 0.3, -0.52, 0, -0.56]), hide_dk, hide)
	_crown(st, 0.74, 0.42)
	# The gold plate on the brow.
	_cut(st, _both([0, 0.8, 0.34, 0.74, 0.22, 0.46, 0.1, 0.32, 0, 0.12]), GOLD_DK, GOLD, 0.04)
	_cut(st, _both([0, 0.62, 0.1, 0.52, 0, 0.38], 3), RED_DK, RED, 0.03)
	_glare(st, 0.36, 0.2, 0.1, Color("8a4a1c"), hide_dk)
	_pair(st, _limb([0.28, -0.3, 0.52, -0.62, 0.86, -0.6, 1.02, -0.3], 0.1, 0.025), Color("ffe8c0"), Color.WHITE)
	_pair_flat(st, _limb([0.3, -0.33, 0.38, -0.46], 0.085, 0.09), GOLD)
	# The trunk: down, then thrown up to the side.
	_cut(st, _limb([0, 0.1, 0.0, -0.45, 0.12, -0.92, 0.5, -1.05, 0.66, -0.74], 0.24, 0.11), hide_dk, hide)
	for k in 4:
		var y := -0.08 - 0.19 * float(k)
		_line(st, [-0.18 + 0.02 * float(k), y, 0.02, y - 0.05, 0.19, y], 0.016, 0.016, hide_dk.darkened(0.3))


## The temple gong on its red frame.
static func _gong(st: SurfaceTool) -> void:
	_pair(st, _box(1.0, -1.05, 1.16, 1.12), RED_DK, RED)
	_cut(st, _limb([-1.3, 1.1, 0, 1.24, 1.3, 1.1], 0.1, 0.1), RED_DK, RED)
	_pair(st, _kanok(1.26, 1.08, 0.5, -0.7, 0.11, 0.8), GOLD_DK, GOLD, 0.04)
	_tongue(st, 0, 1.28, 0.55, 0.0, 0.14, 0.0, GOLD_DK, GOLD, GOLD_HI, 0.04)
	_pair(st, _box(0.86, -1.14, 1.3, -1.0), GOLD_DK, GOLD, 0.04)
	_pair_flat(st, _limb([0.5, 1.1, 0.44, 0.7], 0.03, 0.03), INK)
	_cut(st, _oval(0, 0, 0.92, 0.92, 0.0, 36), GOLD_DK, GOLD, 0.06)
	_poly(st, _oval(0, 0, 0.74, 0.74, 0.0, 32), Color("a8560e"), Color("a8560e"))
	_poly(st, _oval(0, 0, 0.69, 0.69, 0.0, 32), GOLD_DK, Color("ffd050"))
	_poly(st, _oval(0, 0, 0.42, 0.42, 0.0, 28), Color("a8560e"), Color("a8560e"))
	_poly(st, _oval(0, 0, 0.36, 0.36, 0.0, 28), GOLD, GOLD_HI)
	for k in 12:
		var d := Vector2.from_angle(TAU * float(k) / 12.0) * 0.56
		_poly(st, _oval(d.x, d.y, 0.045, 0.045, 0.0, 8), Color("a8560e"), Color("a8560e"))


# --- the mechanic's figures --------------------------------------------------

static func _rivets(st: SurfaceTool, spots: Array, r := 0.05) -> void:
	for p: Vector2 in spots:
		_cut(st, _oval(p.x, p.y, r, r, 0.0, 10), GOLD, GOLD_HI, 0.02)


static func _cog(x: float, y: float, r: float, teeth := 10, depth := 0.2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in teeth:
		for f in [[-0.3, 1.0 - depth], [-0.2, 1.0], [0.2, 1.0], [0.3, 1.0 - depth]]:
			out.append(Vector2(x, y) + Vector2.from_angle(TAU * (float(i) + float(f[0])) / float(teeth) + PI * 0.5) * r * float(f[1]))
	return out


## A sledge as long as a man (its grip at the origin, its head at y 2.1, striking to +X):
## [param kind] spark (brass and steel), volt (blue coils), hot (glowing iron).
static func _sledge(st: SurfaceTool, kind: String) -> void:
	_ink = STEEL_INK if kind == "volt" else INK
	var lo := STEEL_DK
	var hi := STEEL_HI
	var band := GOLD
	var band_dk := GOLD_DK
	if kind == "volt":
		lo = Color("2a5ac8")
		hi = Color("9ae8ff")
	elif kind == "hot":
		lo = Color("e03a08")
		hi = Color("ffb42c")
		band = Color("5a6070")
		band_dk = Color("343a4a")
		for k in 5:
			_tongue(st, -0.62 + 0.3 * float(k), 2.5, 0.62 + 0.18 * float(k % 2), 0.3 - 0.06 * float(k), 0.17, 0.5, RED, Color("ff8a1e"), GOLD_HI)
	elif kind == "volt":
		pass
	_cut(st, _limb([0, -0.3, 0, 1.9], 0.085, 0.085), WOOD.darkened(0.25), WOOD, 0.045)
	_cut(st, _limb([0, -0.38, 0, 0.32], 0.11, 0.1), RED_DK, RED, 0.04)
	for k in 3:
		_line(st, [-0.1, -0.22 + 0.18 * float(k), 0.1, -0.14 + 0.18 * float(k)], 0.018, 0.018, _ink)
	_cut(st, _oval(0, -0.44, 0.13, 0.1), band_dk, band, 0.04)
	# The head: a barrel with flared faces, bound in two bands, a cog on its cheek.
	_cut(st, _sharp([-0.78, 1.68, -0.62, 1.76, 0.62, 1.76, 0.78, 1.68, 0.86, 1.68, 0.86, 2.58, 0.78, 2.58, 0.62, 2.5, -0.62, 2.5, -0.78, 2.58, -0.86, 2.58, -0.86, 1.68]), lo, hi, 0.06)
	_poly(st, _sharp([-0.58, 2.32, 0.58, 2.32, 0.58, 2.42, -0.58, 2.42]), Color.WHITE, Color.WHITE)
	_poly(st, _box(-0.6, 1.76, 0.6, 1.88), lo.darkened(0.2), lo.darkened(0.2))
	_pair(st, _box(0.44, 1.7, 0.6, 2.56), band_dk, band, 0.035)
	_cut(st, _cog(0, 2.13, 0.34, 9), band_dk, band, 0.04)
	if kind == "volt":
		_cut(st, _sharp([0.06, 2.42, -0.17, 2.08, -0.01, 2.08, -0.08, 1.82, 0.18, 2.2, 0.02, 2.2]), GOLD, GOLD_HI, 0.03)
	else:
		_cut(st, _oval(0, 2.13, 0.14, 0.14, 0.0, 14), lo, hi, 0.03)
	_rivets(st, [Vector2(0.52, 1.82), Vector2(0.52, 2.13), Vector2(0.52, 2.44), Vector2(-0.52, 1.82), Vector2(-0.52, 2.13), Vector2(-0.52, 2.44)], 0.04)


## The crescent a sledge's head paints behind itself (round the grip, trailing to -X).
static func _wake(st: SurfaceTool, lo: Color, hi: Color, heart: Color) -> void:
	_ink = STEEL_INK if heart == Color.WHITE else INK
	for pass_i in 2:
		var outer := PackedVector2Array()
		var inner := []
		for k in 19:
			var t := float(k) / 18.0
			var d := Vector2.from_angle(PI * 0.5 + 0.2 + (1.35 if pass_i == 0 else 1.05) * t)
			var top := 2.5 - 0.1 * float(pass_i)
			outer.append(d * top)
			inner.append(d * (top - (0.78 if pass_i == 0 else 0.22) * pow(1.0 - t, 0.8) - 0.012))
		inner.reverse()
		for p: Vector2 in inner:
			outer.append(p)
		if pass_i == 0:
			_cut(st, outer, lo, hi, 0.05)
		else:
			_poly(st, outer, heart, heart)


static func _heater(k: float) -> PackedVector2Array:
	return _both([0, 1.02 * k, 0.42 * k, 0.94 * k, 0.84 * k, 0.98 * k, 0.88 * k, 0.3 * k, 0.72 * k, -0.42 * k, 0.38 * k, -0.94 * k, 0, -1.2 * k])


## The riveted plate shield: steel and a brass cog; [param engine] sets it between two
## pistons under a crown of gear teeth, all brass.
static func _shield(st: SurfaceTool, engine: bool) -> void:
	_ink = STEEL_INK if not engine else INK
	var rim_lo := GOLD_DK if engine else STEEL_DK
	var rim_hi := GOLD if engine else STEEL_HI
	if engine:
		_cut(st, _cog(0, 0.42, 1.24, 14, 0.17), Color("8a4a14"), Color("d8822a"))
		_pair(st, _box(1.0, -0.9, 1.3, 0.1), STEEL_DK, STEEL)
		_pair(st, _box(1.08, 0.1, 1.22, 0.62), STEEL, STEEL_HI, 0.04)
		_pair(st, _box(0.96, 0.58, 1.34, 0.76), RED_DK, RED, 0.045)
		_pair(st, _box(0.94, -0.36, 1.36, -0.22), GOLD_DK, GOLD, 0.04)
	_cut(st, _heater(1.0), rim_lo, rim_hi, 0.07)
	_poly(st, _heater(0.8), _ink, _ink)
	_poly(st, _heater(0.765), Color("8e1c14") if engine else Color("3a64a8"), Color("e8482c") if engine else Color("7ab4ee"))
	_poly(st, _box(-0.07, -0.86, 0.07, 0.74), rim_hi, rim_hi)
	_poly(st, _box(-0.64, 0.14, 0.64, 0.28), rim_hi, rim_hi)
	_cut(st, _cog(0, 0.2, 0.46, 10), GOLD_DK, GOLD, 0.05)
	_cut(st, _oval(0, 0.2, 0.2, 0.2), STEEL_DK, STEEL_HI, 0.04)
	_rivets(st, [Vector2(0.76, 0.84), Vector2(0.79, 0.3), Vector2(0.66, -0.34), Vector2(0.36, -0.84), Vector2(-0.76, 0.84), Vector2(-0.79, 0.3), Vector2(-0.66, -0.34), Vector2(-0.36, -0.84), Vector2(0, 0.92), Vector2(0, -1.06)], 0.052)


## The titan's helm: a steel great-helm with burning eye slits, a gear for a crown, a gold
## cross-guard and steam pipes for horns.
static func _titan_helm(st: SurfaceTool) -> void:
	_ink = STEEL_INK
	_cut(st, _cog(0, 0.62, 1.02, 12, 0.18), GOLD_DK, GOLD)
	_poly(st, _oval(0, 0.62, 0.7, 0.7, 0.0, 28), Color("8a4a14"), GOLD_DK)
	_pair(st, _limb([0.62, 0.2, 1.12, 0.34, 1.22, 0.98], 0.19, 0.13), STEEL_DK, STEEL)
	_pair(st, _limb([1.06, 0.98, 1.38, 0.98], 0.07, 0.07), GOLD_DK, GOLD, 0.04)
	_cut(st, _both([0, 0.92, 0.4, 0.84, 0.72, 0.5, 0.78, -0.1, 0.7, -0.66, 0.36, -1.02, 0, -1.12]), STEEL_DK, STEEL_HI, 0.065)
	_pair_flat(st, _loop([0.34, 0.74, 0.6, 0.5, 0.66, 0.2, 0.5, 0.42]), Color.WHITE)
	# The visor: a dark slit with burning eyes, the gold ridge down the face.
	_cut(st, _both([0, 0.24, 0.36, 0.28, 0.72, 0.36, 0.7, 0.04, 0.4, -0.04, 0, -0.08], 4), Color("0c1020"), Color("1c2438"), 0.035)
	_pair_flat(st, _sharp([0.16, 0.03, 0.56, 0.11, 0.6, 0.25, 0.22, 0.16]), Color("ff5a1e"))
	_pair_flat(st, _sharp([0.26, 0.07, 0.5, 0.13, 0.52, 0.19, 0.3, 0.13]), GOLD_HI)
	_cut(st, _both([0, 1.0, 0.12, 0.82, 0.08, 0.3, 0.13, -0.1, 0.08, -0.6, 0, -1.06], 4), GOLD_DK, GOLD, 0.04)
	for k in 3:
		_pair_flat(st, _limb([0.26, -0.3 - 0.18 * float(k), 0.56 - 0.07 * float(k), -0.26 - 0.18 * float(k)], 0.035, 0.035), STEEL_INK)
	_rivets(st, [Vector2(0.66, 0.42), Vector2(-0.66, 0.42), Vector2(0.62, -0.62), Vector2(-0.62, -0.62), Vector2(0.4, 0.78), Vector2(-0.4, 0.78)], 0.05)
