extends RefCounted
## The walking fortress (WalkingFort) as one mesh: every rigid part is sculpted round its own
## pivot and carries its number in UV.x, and the shader (shaders/walking_fort*) sets it on its
## place out of one array of matrices (_fort_rig.gd). So the whole citadel is one draw.
## UV.y is the paint: 0 steel, 1 brass, 2 glowing, 3 cloth, 4 dark iron. The blueprint of light
## is a second mesh, ribbons along the creases (ink) of the same parts.

enum {CORE, HULL_F, HULL_R, HULL_B, HULL_L, LEDGE, KEEP, DECK, WHEEL, CANNON,
	GUN_0, GUN_1, GUN_2, GUN_3, THIGH_0, THIGH_1, THIGH_2, THIGH_3, SHIN_0, SHIN_1, SHIN_2, SHIN_3,
	FOOT_0, FOOT_1, FOOT_2, FOOT_3, GEAR_R, PINION_R, GEAR_L, PINION_L, GEAR_B, TOWERS, STACKS, PARTS}

const STEEL := 0.0
const BRASS := 1.0
const GLOW := 2.0
const CLOTH := 3.0
const IRON := 4.0

const C_STEEL := Color("2f869c")
const C_STEEL_HI := Color("47a7ba")
const C_STEEL_LO := Color("235f76")
const C_BRASS := Color("e8a93a")
const C_BRASS_HI := Color("ffd473")
const C_COPPER := Color("c9713c")
const C_IRON := Color("414a5c")
const C_GLOW := Color("ffa63a")
const C_GLOW_HI := Color("ffe08a")
const C_CLOTH := Color("cf2f3c")
const C_CLOTH_LO := Color("8f1a2c")

## The legs in order: front right, front left, back right, back left (+Z is the front).
const HIPS := [Vector3(1.12, 2.12, 0.98), Vector3(-1.12, 2.12, 0.98), Vector3(1.12, 2.12, -0.98), Vector3(-1.12, 2.12, -0.98)]
const HOMES := [Vector3(1.62, 0, 1.5), Vector3(-1.62, 0, 1.5), Vector3(1.62, 0, -1.5), Vector3(-1.62, 0, -1.5)]
const THIGH := 1.12
const SHIN := 1.28
const ANKLE := 0.3
## The commander's floor, and the rail round it.
const FLOOR := 4.22
const RAIL := 4.86
const MUZZLE := 1.75
const GUN_MUZZLE := 1.05
const GUNS := [Vector3(1.58, 3.36, 0.62), Vector3(-1.58, 3.36, 0.62), Vector3(1.58, 3.36, -0.66), Vector3(-1.58, 3.36, -0.66)]
const CANNON_AT := Vector3(0, 2.12, 1.38)

static var _mesh: ArrayMesh
static var _ink: ArrayMesh
static var _cog: ArrayMesh
static var _crater: ArrayMesh

var part := 0
var kind := STEEL
var at := Transform3D.IDENTITY
var ink := false

var verts := PackedVector3Array()
var norms := PackedVector3Array()
var cols := PackedColorArray()
var uvs := PackedVector2Array()
var uv2s := PackedVector2Array()
var idx := PackedInt32Array()
var lines: Array = []


static func body() -> ArrayMesh:
	if _mesh == null:
		_build()
	return _mesh


static func blueprint() -> ArrayMesh:
	if _ink == null:
		_build()
	return _ink


## A loose brass gear, its axle along Y, one metre across.
static func cog() -> ArrayMesh:
	if _cog == null:
		var s := new()
		s._use(0, BRASS)
		s.gear(0.5, 0.37, 8, 0.07, 0.2, C_BRASS)
		s._spokes(3, 0.24, C_BRASS)
		_cog = s._commit()
	return _cog


## The ground broken by the stamp: tilted slabs in a ring, cracks running out of it.
static func crater() -> ArrayMesh:
	if _crater == null:
		var s := new()
		for i in 13:
			var a := TAU * (float(i) + 0.35 * sin(i * 5.1)) / 13.0
			var r := 3.5 + 0.6 * sin(i * 3.7)
			var out := Basis(Vector3.UP, a)
			s._use(0, STEEL, Transform3D(out * Basis(Vector3.RIGHT, -0.75 - 0.25 * sin(i * 2.3)) * Basis(Vector3.BACK, 0.25 * sin(i * 4.4)), out * Vector3(0, 0.2, r)))
			s.box(Vector3.ZERO, Vector3(0.68 + 0.2 * sin(i * 1.9), 0.2, 0.56 + 0.16 * sin(i * 2.9)), Color("8a6a4e") if i % 3 != 0 else Color("a5835f"), 0.08)
		for i in 9:
			var a := TAU * (float(i) + 0.3 * sin(i * 3.3)) / 9.0
			var path := []
			for k in 6:
				var t := float(k) / 5.0
				path.append(s._around(a + 0.12 * sin(k * 2.7 + i * 1.3), lerpf(1.4, 5.4 + 1.1 * sin(i * 2.1), t), 0.0, 1.0))
			s._use(0, IRON)
			s._crack(path, 0.36, 0.10, Color("4a2c20"))
			s._crack(path, 0.13, 0.115, Color("ff8a2a"))
		_crater = s._commit()
	return _crater


## A flat strip along `path`, thinning out to nothing.
func _crack(path: Array, wide: float, y: float, col: Color) -> void:
	for i in path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		var side := (b - a).cross(Vector3.UP).normalized()
		var w0 := wide * (1.0 - float(i) / float(path.size() - 1))
		var w1 := wide * (1.0 - float(i + 1) / float(path.size() - 1))
		var up := Vector3.UP * y
		tri(a + side * w0 + up, a - side * w0 + up, b - side * w1 + up, Vector3.UP, col, col, col)
		tri(a + side * w0 + up, b - side * w1 + up, b + side * w1 + up, Vector3.UP, col, col, col)


static func tris() -> int:
	return (body().surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3


## Where each part's pivot sits on the standing fortress (body space).
static func rest(p: int) -> Transform3D:
	match p:
		WHEEL:
			return Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-62.0)), Vector3(0, FLOOR + 0.62, 0.7))
		CANNON:
			return Transform3D(Basis.IDENTITY, CANNON_AT)
		GUN_0, GUN_1, GUN_2, GUN_3:
			var g: Vector3 = GUNS[p - GUN_0]
			return Transform3D(Basis(Vector3.UP, atan2(g.x, g.z * 0.55)), g)
		GEAR_R:
			return Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3(1.53, 2.3, -0.1))
		PINION_R:
			return Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3(1.5, 2.94, 0.62))
		GEAR_L:
			return Transform3D(Basis(Vector3.FORWARD, -PI / 2), Vector3(-1.53, 2.3, -0.1))
		PINION_L:
			return Transform3D(Basis(Vector3.FORWARD, -PI / 2), Vector3(-1.5, 2.94, 0.62))
		GEAR_B:
			return Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, 2.34, -1.62))
	return Transform3D.IDENTITY


static func _build() -> void:
	var s := new()
	s._core()
	s._hull()
	s._ledge()
	s._keep()
	s._deck()
	s._cannon()
	s._guns()
	s._legs()
	s._gears()
	s._towers()
	s._stacks()
	_mesh = s._commit()
	_ink = s._commit_ink()


# ---------------------------------------------------------------------------
# The parts
# ---------------------------------------------------------------------------

func _use(p: int, k := STEEL, t := Transform3D.IDENTITY) -> void:
	part = p
	kind = k
	at = t


static func _to(p: Vector3, b := Basis.IDENTITY) -> Transform3D:
	return Transform3D(b, p)


## A basis whose Y points along `n` (a lathe laid on a wall).
static func _out(n: Vector3) -> Basis:
	n = n.normalized()
	var x := Vector3.UP.cross(n)
	if x.length() < 0.05:
		x = Vector3.RIGHT
	x = x.normalized()
	return Basis(x, n, x.cross(n))


## The boiler inside: what the hull closes over.
func _core() -> void:
	_use(CORE, IRON)
	lathe([[0.2, 1.42], [0.85, 1.55], [1.18, 1.9], [1.24, 2.3], [1.2, 2.8], [0.9, 3.05]], 12, C_IRON, {"sz": 1.12})
	kind = GLOW
	lathe([[1.27, 2.08], [1.27, 2.16]], 12, C_GLOW, {"sz": 1.12})
	lathe([[1.25, 2.6], [1.25, 2.68]], 12, C_GLOW, {"sz": 1.12})
	# The hips: a brass ball in a socket at each corner.
	for h: Vector3 in HIPS:
		var out := Vector3(h.x, 0, h.z).normalized()
		_use(CORE, IRON, _to(h - out * 0.34, _out(out)))
		lathe([[0.44, -0.2], [0.46, 0.12], [0.36, 0.2]], 10, C_IRON)
		kind = BRASS
		lathe([[0.47, 0.02], [0.5, 0.05], [0.5, 0.13], [0.47, 0.16]], 10, C_BRASS)


## The rounded tub in four plates, the seams at the corners where the legs come out.
func _hull() -> void:
	var rows := [[0.5, 1.36, C_STEEL_LO], [1.0, 1.5, C_STEEL_LO], [1.3, 1.8, C_STEEL], [1.42, 2.12, C_STEEL], [1.45, 2.44, C_STEEL],
		[1.43, 2.74, C_STEEL_HI], [1.38, 2.92, C_STEEL_HI]]
	for q in 4:
		var mid := PI / 2 * float(q)
		var a0 := mid - PI / 4 + 0.025
		var a1 := mid + PI / 4 - 0.025
		_use(HULL_F + q, STEEL)
		ink = true
		lathe(rows, 7, C_STEEL, {"sz": 1.14, "a0": a0, "a1": a1})
		ink = false
		# Brass bands round the belly, a rib down each seam, rivets along both.
		kind = BRASS
		lathe([[1.27, 1.7], [1.34, 1.7], [1.38, 1.82], [1.32, 1.84]], 7, C_BRASS, {"sz": 1.14, "a0": a0, "a1": a1})
		lathe([[1.42, 2.72], [1.49, 2.73], [1.47, 2.86], [1.39, 2.88]], 7, C_BRASS, {"sz": 1.14, "a0": a0, "a1": a1})
		for e in 2:
			var a: float = [a0 + 0.02, a1 - 0.02][e]
			var path := []
			for row in rows:
				path.append(_around(a, float(row[0]) + 0.02, float(row[1]), 1.14))
			tube(path, 0.055, C_BRASS, 5)
		for i in 5:
			var a := lerpf(a0 + 0.17, a1 - 0.17, float(i) / 4.0)
			rivet(_around(a, 1.375, 1.765, 1.14), _around(a, 1.0, 0.0, 1.0), 0.04, C_BRASS_HI)
			rivet(_around(a, 1.495, 2.795, 1.14), _around(a, 1.0, 0.0, 1.0), 0.04, C_BRASS_HI)
	_face()
	_furnace()
	# The sides: the housing the great gear turns on.
	for side in [1.0, -1.0]:
		_use(HULL_R if side > 0.0 else HULL_L, IRON, _to(Vector3(1.33 * side, 2.3, -0.1), _out(Vector3(side, 0, 0))))
		lathe([[0.62, 0.0], [0.62, 0.12], [0.5, 0.14], [0.0, 0.14]], 14, C_IRON)
		kind = GLOW
		lathe([[0.44, 0.145], [0.3, 0.145]], 14, C_GLOW)


## The front: two round windows for eyes under brass lids, two ram horns, the gun's mantlet.
func _face() -> void:
	for side in [1.0, -1.0]:
		var c := Vector3(0.62 * side, 2.52, 1.5)
		var n := Vector3(0.36 * side, 0.05, 1.0).normalized()
		_use(HULL_F, IRON, _to(c, _out(n)))
		lathe([[0.31, -0.12], [0.31, 0.03]], 14, C_IRON)
		kind = GLOW
		lathe([[0.25, 0.05], [0.13, 0.08], [0.0, 0.09]], 14, C_GLOW, {"cols": [C_GLOW, C_GLOW_HI, Color("fff6d8")]})
		kind = BRASS
		ink = true
		lathe([[0.35, -0.08], [0.35, 0.07], [0.3, 0.12], [0.25, 0.09], [0.25, 0.03]], 14, C_BRASS)
		ink = false
		# The window's cross bar and its lid, slanting in: a stern little face.
		box(Vector3(0, 0.085, 0), Vector3(0.018, 0.02, 0.25), C_BRASS)
		var lid := _out(n) * Basis(Vector3.UP, 0.42 * side)
		_use(HULL_F, BRASS, _to(c + n * 0.06, lid))
		lathe([[0.42, -0.1], [0.43, 0.08], [0.36, 0.2], [0.28, 0.2]], 8, C_BRASS, {"a0": -PI / 2 + PI, "a1": PI / 2 + PI})
		# A curved horn low on each side of the gun: the ram.
		_use(HULL_F, BRASS)
		var path := []
		var radii := []
		for i in 7:
			var t := float(i) / 6.0
			path.append(Vector3((0.68 + 0.3 * sin(t * PI * 0.8)) * side, 1.72 - 0.16 * sin(t * PI) + 0.34 * t * t, 1.18 + 1.12 * t))
			radii.append(lerpf(0.16, 0.02, pow(t, 1.4)))
		tube(path, radii, C_BRASS_HI, 7)
		_use(HULL_F, IRON, _to(Vector3(0.68 * side, 1.72, 1.2), _out(Vector3(0.1 * side, 0, 1))))
		lathe([[0.22, -0.1], [0.24, 0.06], [0.19, 0.1]], 9, C_COPPER)
	_use(HULL_F, IRON, _to(CANNON_AT - Vector3(0, 0, 0.12), _out(Vector3(0, 0, 1))))
	lathe([[0.62, -0.1], [0.62, 0.1], [0.5, 0.16]], 8, C_IRON)
	kind = BRASS
	ink = true
	lathe([[0.63, 0.02], [0.67, 0.04], [0.67, 0.12], [0.6, 0.17], [0.52, 0.17]], 8, C_BRASS)
	ink = false
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		rivet(Vector3(sin(a) * 0.6, 0.18, cos(a) * 0.6), Vector3.UP, 0.035, C_BRASS_HI)


## The back, what the player looks at: the round furnace door inside the great ring gear.
func _furnace() -> void:
	_use(HULL_B, IRON, _to(Vector3(0, 2.34, -1.5), _out(Vector3(0, 0, -1))))
	lathe([[0.78, -0.1], [0.78, 0.1], [0.56, 0.12]], 16, C_IRON)
	kind = GLOW
	lathe([[0.5, 0.15], [0.26, 0.17], [0.0, 0.18]], 16, C_GLOW, {"cols": [C_GLOW.darkened(0.1), C_GLOW, C_GLOW_HI]})
	kind = BRASS
	ink = true
	lathe([[0.58, 0.08], [0.58, 0.28], [0.52, 0.34], [0.46, 0.3], [0.46, 0.13]], 16, C_BRASS)
	ink = false
	# The grate: four spokes round a hub.
	for i in 4:
		var a := PI * float(i) / 4.0
		var t := at
		at = t * Transform3D(Basis(Vector3.UP, a), Vector3(0, 0.22, 0))
		box(Vector3.ZERO, Vector3(0.028, 0.035, 0.48), C_COPPER)
		at = t
	lathe([[0.15, 0.2], [0.15, 0.28], [0.08, 0.32], [0.0, 0.32]], 8, C_BRASS_HI)
	# Two pipes climb from the boiler to the stacks.
	for side in [1.0, -1.0]:
		_use(HULL_B, BRASS)
		tube([Vector3(0.72 * side, 1.78, -1.42), Vector3(0.95 * side, 1.86, -1.56), Vector3(1.02 * side, 2.2, -1.5), Vector3(0.99 * side, 2.7, -1.42), Vector3(0.9 * side, 3.05, -1.24)], 0.085, C_COPPER, 6)
		_use(HULL_B, BRASS, _to(Vector3(1.01 * side, 2.34, -1.49)))
		lathe([[0.12, -0.05], [0.12, 0.05]], 7, C_BRASS)


## The ledge between the hull and the keep, its battlements and the four gun tubs.
func _ledge() -> void:
	_use(LEDGE, STEEL)
	ink = true
	lathe([[1.36, 2.86], [1.56, 3.0], [1.62, 3.0], [1.62, 3.14]], 24, C_STEEL_LO, {"sz": 1.1})
	ink = false
	kind = IRON
	lathe([[1.56, 3.14], [0.9, 3.15]], 24, C_IRON.lightened(0.12), {"sz": 1.1})
	kind = BRASS
	lathe([[1.62, 3.08], [1.67, 3.09], [1.67, 3.17], [1.55, 3.18]], 24, C_BRASS, {"sz": 1.1})
	# Corbels under the lip.
	for i in 16:
		var a := TAU * (float(i) + 0.5) / 16.0
		var t := _to(_around(a, 1.47, 2.96, 1.1), Basis(Vector3.UP, a))
		_use(LEDGE, BRASS, t)
		box(Vector3.ZERO, Vector3(0.05, 0.08, 0.09), C_BRASS)
	# Merlons, but where a gun, a tower or a stack stands.
	for a: float in [0.0, 0.28, -0.28, PI - 0.27, PI + 0.27, PI]:
		_merlon(a)
	for side in [1.0, -1.0]:
		_merlon(side * PI * 0.5 + 0.02)
	for g: Vector3 in GUNS:
		_use(LEDGE, STEEL, _to(Vector3(g.x, 0, g.z)))
		ink = true
		lathe([[0.1, 2.66], [0.25, 2.84], [0.35, 3.02], [0.37, 3.18]], 10, C_STEEL)
		ink = false
		kind = BRASS
		lathe([[0.37, 3.13], [0.42, 3.15], [0.42, 3.26], [0.34, 3.28]], 10, C_BRASS)
		lathe([[0.0, 2.54], [0.09, 2.6], [0.12, 2.68]], 8, C_BRASS_HI)


func _merlon(a: float) -> void:
	_use(LEDGE, STEEL, _to(_around(a, 1.55, 3.3, 1.1), Basis(Vector3.UP, a)))
	box(Vector3.ZERO, Vector3(0.15, 0.15, 0.075), C_STEEL_HI, 0.03)
	kind = BRASS
	box(Vector3(0, 0.165, 0), Vector3(0.175, 0.035, 0.1), C_BRASS, 0.02)


## The eight-sided keep: arched windows, a gear crest on the back wall under a banner.
func _keep() -> void:
	_use(KEEP, STEEL)
	ink = true
	lathe([[1.14, 3.12], [1.12, 3.3], [1.02, 3.36], [0.98, 3.98]], 8, C_STEEL, {"facet": true, "cols": [C_STEEL_LO, C_STEEL_LO, C_STEEL, C_STEEL_HI], "turn": PI / 8})
	lathe([[0.98, 3.94], [1.2, 4.1], [1.2, 4.2]], 8, C_STEEL_LO, {"facet": true, "turn": PI / 8})
	ink = false
	kind = BRASS
	lathe([[1.04, 3.32], [1.1, 3.33], [1.08, 3.41], [1.0, 3.42]], 8, C_BRASS, {"facet": true, "turn": PI / 8})
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		tube([_around(a, 1.06, 3.36, 1.0), _around(a, 1.01, 3.96, 1.0)], 0.045, C_BRASS, 5)
	for i in [0, 1, 7, 2, 6, 3, 5]:
		_arch(TAU * float(i) / 8.0, 0.955, 3.66)
	# The banner on the back wall, a brass gear on red.
	_use(KEEP, CLOTH)
	var top := Vector3(0, 4.02, -1.06)
	for i in 4:
		var y0 := -0.24 * float(i)
		var y1 := -0.24 * float(i + 1)
		var w0 := 0.34
		var w1 := 0.34 if i < 3 else 0.34
		var tone := C_CLOTH.lerp(C_CLOTH_LO, float(i) / 4.0)
		var z0 := -0.05 - 0.03 * float(i)
		var z1 := -0.05 - 0.03 * float(i + 1)
		_cloth(top + Vector3(w0, y0, z0), top + Vector3(-w0, y0, z0), top + Vector3(-w1, y1, z1), top + Vector3(w1, y1, z1), tone, float(i) / 4.0, float(i + 1) / 4.0)
	var z4 := -0.17
	_cloth(top + Vector3(0.34, -0.96, z4), top + Vector3(0.0, -0.96, z4), top + Vector3(0.0, -0.98, z4), top + Vector3(0.34, -1.2, z4), C_CLOTH_LO, 1.0, 1.1)
	_cloth(top + Vector3(0.0, -0.96, z4), top + Vector3(-0.34, -0.96, z4), top + Vector3(-0.34, -1.2, z4), top + Vector3(0.0, -0.98, z4), C_CLOTH_LO, 1.0, 1.1)
	_use(KEEP, BRASS, _to(top + Vector3(0, 0.0, -0.06), Basis(Vector3.FORWARD, PI / 2)))
	lathe([[0.0, -0.44], [0.05, -0.42], [0.04, -0.38], [0.035, 0.38], [0.05, 0.42], [0.0, 0.44]], 6, C_BRASS_HI)
	_use(KEEP, BRASS, _to(top + Vector3(0, -0.46, -0.13), _out(Vector3(0, 0.1, -1))))
	gear(0.2, 0.145, 8, 0.02, 0.07, C_BRASS_HI)


func _arch(a: float, r: float, y: float) -> void:
	var n := _around(a, 1.0, 0.0, 1.0).normalized()
	_use(KEEP, GLOW, _to(_around(a, r + 0.01, y, 1.0), _out(n)))
	# (x across, -z up on the wall: see _out.)
	var pane := []
	var frame := []
	for i in 9:
		var t := PI * float(i) / 8.0
		pane.append(Vector3(cos(t) * 0.13, 0.02, -0.06 - sin(t) * 0.13))
		frame.append(Vector3(cos(t) * 0.155, 0.03, -0.06 - sin(t) * 0.155))
	pane.push_front(Vector3(0.13, 0.02, 0.16))
	pane.append(Vector3(-0.13, 0.02, 0.16))
	frame.push_front(Vector3(0.155, 0.03, 0.18))
	frame.append(Vector3(-0.155, 0.03, 0.18))
	var c := Vector3(0, 0.02, 0.04)
	for i in pane.size():
		tri(c, pane[i], pane[(i + 1) % pane.size()], Vector3.UP, C_GLOW_HI, C_GLOW, C_GLOW)
	kind = BRASS
	tube(frame, 0.035, C_BRASS, 4)
	box(Vector3(0, 0.03, 0.03), Vector3(0.014, 0.015, 0.2), C_BRASS)
	box(Vector3(0, 0.03, 0.19), Vector3(0.19, 0.035, 0.025), C_BRASS)


## The commander's floor, its railing, the console with levers and the wheel.
func _deck() -> void:
	_use(DECK, IRON)
	lathe([[1.26, FLOOR - 0.02], [0.0, FLOOR]], 16, C_IRON.lightened(0.2))
	kind = BRASS
	ink = true
	lathe([[1.2, FLOOR - 0.13], [1.31, FLOOR - 0.1], [1.31, FLOOR + 0.03], [1.2, FLOOR + 0.05]], 16, C_BRASS)
	ink = false
	lathe([[0.62, FLOOR + 0.004], [0.55, FLOOR + 0.006]], 16, C_BRASS)
	var rail := []
	var low := []
	for i in 25:
		var a := TAU * float(i) / 24.0
		rail.append(_around(a, 1.22, RAIL, 1.0))
		low.append(_around(a, 1.22, FLOOR + 0.34, 1.0))
	ink = true
	tube(rail, 0.055, C_BRASS_HI, 6)
	ink = false
	tube(low, 0.026, C_COPPER, 4)
	for i in 12:
		var a := TAU * float(i) / 12.0
		tube([_around(a, 1.22, FLOOR, 1.0), _around(a, 1.22, RAIL, 1.0)], 0.032, C_BRASS, 5)
		if i % 3 == 0:
			_use(DECK, BRASS, _to(_around(a, 1.22, RAIL + 0.08, 1.0)))
			lathe([[0.03, -0.06], [0.085, 0.0], [0.05, 0.08], [0.0, 0.12]], 7, C_BRASS_HI)
			_use(DECK, BRASS)
	# The console before the commander.
	_use(DECK, STEEL, _to(Vector3(0, FLOOR, 0.86)))
	lathe([[0.24, 0.0], [0.17, 0.1], [0.15, 0.42], [0.22, 0.5]], 8, C_STEEL)
	kind = BRASS
	lathe([[0.23, 0.48], [0.26, 0.5], [0.24, 0.58], [0.0, 0.6]], 8, C_BRASS)
	for side in [1.0, -1.0]:
		_use(DECK, BRASS)
		tube([Vector3(0.36 * side, FLOOR, 0.82), Vector3(0.4 * side, FLOOR + 0.46, 0.68)], 0.022, C_BRASS, 5)
		blob(Vector3(0.4 * side, FLOOR + 0.5, 0.67), 0.055, C_CLOTH, CLOTH - 3.0)
	# The wheel, round its own hub.
	_use(WHEEL, BRASS)
	var ring := []
	for i in 13:
		var a := TAU * float(i) / 12.0
		ring.append(Vector3(sin(a) * 0.24, 0.05, cos(a) * 0.24))
	tube(ring, 0.026, C_COPPER, 5)
	for i in 6:
		var a := TAU * float(i) / 6.0
		tube([Vector3(0, 0.05, 0), Vector3(sin(a) * 0.33, 0.05, cos(a) * 0.33)], 0.018, C_BRASS_HI, 4)
	lathe([[0.06, -0.06], [0.07, 0.07], [0.0, 0.1]], 7, C_BRASS)


## The great gun of the front, round its trunnion, the bore along +Z.
func _cannon() -> void:
	var lay := Transform3D(_out(Vector3(0, 0, 1)), Vector3.ZERO)
	_use(CANNON, STEEL, lay)
	ink = true
	lathe([[0.0, -0.3], [0.3, -0.22], [0.46, 0.05], [0.47, 0.2], [0.4, 0.42]], 14, C_STEEL)
	kind = BRASS
	lathe([[0.42, 0.3], [0.46, 0.32], [0.46, 0.46], [0.36, 0.5]], 14, C_BRASS)
	kind = IRON
	lathe([[0.33, 0.45], [0.27, 1.32]], 14, C_IRON.lightened(0.1))
	kind = BRASS
	lathe([[0.31, 0.72], [0.36, 0.74], [0.36, 0.86], [0.3, 0.88]], 14, C_BRASS)
	lathe([[0.29, 1.02], [0.33, 1.04], [0.33, 1.12], [0.28, 1.14]], 14, C_BRASS)
	# The muzzle flares like a trumpet.
	lathe([[0.27, 1.28], [0.3, 1.4], [0.4, 1.6], [0.46, 1.68], [0.46, MUZZLE], [0.33, MUZZLE + 0.01]], 14, C_BRASS, {"cols": [C_BRASS, C_BRASS, C_BRASS_HI, C_BRASS_HI, C_BRASS_HI, C_BRASS]})
	ink = false
	kind = IRON
	lathe([[0.33, MUZZLE], [0.25, 1.5], [0.24, 1.3]], 14, Color("15161c"))
	kind = GLOW
	lathe([[0.24, 1.36], [0.0, 1.34]], 14, C_GLOW.darkened(0.25))


## The side guns: a steel dome with a slit, a brass barrel; they turn on their tubs.
func _guns() -> void:
	for i in 4:
		_use(GUN_0 + i, STEEL)
		ink = true
		lathe([[0.34, -0.1], [0.35, 0.05], [0.28, 0.23], [0.15, 0.32], [0.0, 0.35]], 10, C_STEEL_HI)
		ink = false
		kind = BRASS
		lathe([[0.06, 0.32], [0.08, 0.37], [0.0, 0.47]], 6, C_BRASS_HI)
		_use(GUN_0 + i, BRASS, _to(Vector3(0, 0.08, 0.2), _out(Vector3(0, 0.1, 1))))
		ink = true
		lathe([[0.2, 0.0], [0.2, 0.2], [0.13, 0.24]], 9, C_BRASS)
		lathe([[0.12, 0.7], [0.2, 0.8], [0.2, 0.88], [0.13, 0.89]], 9, C_BRASS_HI)
		ink = false
		kind = IRON
		lathe([[0.13, 0.2], [0.115, 0.74]], 9, C_IRON.lightened(0.12))
		lathe([[0.13, 0.885], [0.0, 0.8]], 9, Color("15161c"))


## Four strong legs: the thigh hangs from the hip along -Y with its shield on +Z, the shin
## from the knee, the foot stands round its ankle with its toes to +Z.
func _legs() -> void:
	for i in 4:
		_use(THIGH_0 + i, STEEL)
		ink = true
		lathe([[0.2, 0.3], [0.42, 0.12], [0.48, -0.2], [0.42, -0.64], [0.3, -1.02]], 12, C_STEEL, {"cols": [C_STEEL_HI, C_STEEL_HI, C_STEEL, C_STEEL, C_STEEL_LO]})
		ink = false
		kind = BRASS
		lathe([[0.4, -0.6], [0.46, -0.62], [0.44, -0.74], [0.36, -0.76]], 12, C_BRASS, {"down": true})
		# The shoulder shield.
		_use(THIGH_0 + i, STEEL, _to(Vector3(0, -0.12, 0.26), _out(Vector3(0, -0.12, 1))))
		ink = true
		lathe([[0.56, 0.0], [0.5, 0.14], [0.34, 0.25], [0.2, 0.29]], 14, C_STEEL_HI, {"cols": [C_STEEL, C_STEEL_HI, C_STEEL_HI, C_STEEL_HI]})
		kind = BRASS
		lathe([[0.5, -0.1], [0.6, -0.06], [0.63, 0.03], [0.55, 0.1], [0.5, 0.09]], 14, C_BRASS)
		ink = false
		lathe([[0.22, 0.26], [0.2, 0.34], [0.1, 0.38], [0.0, 0.38]], 8, C_BRASS_HI)
		for k in 7:
			var a := TAU * float(k) / 7.0
			rivet(Vector3(sin(a) * 0.4, 0.225, cos(a) * 0.4), Vector3(sin(a) * 0.5, 1, cos(a) * 0.5), 0.04, C_BRASS_HI)
		# The rams behind it.
		_use(THIGH_0 + i, IRON)
		for side in [1.0, -1.0]:
			tube([Vector3(0.26 * side, -0.1, -0.3), Vector3(0.24 * side, -1.05, -0.2)], 0.06, C_IRON.lightened(0.35), 5)

		_use(SHIN_0 + i, BRASS, Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3.ZERO))
		ink = true
		lathe([[0.0, -0.4], [0.2, -0.4], [0.24, -0.34], [0.32, -0.3], [0.32, 0.3], [0.24, 0.34], [0.2, 0.4], [0.0, 0.4]], 12, C_BRASS)
		_use(SHIN_0 + i, STEEL)
		lathe([[0.24, -0.1], [0.31, -0.32], [0.37, -0.62], [0.47, -0.92], [0.53, -1.08]], 12, C_STEEL, {"cols": [C_STEEL_LO, C_STEEL, C_STEEL, C_STEEL_HI, C_STEEL_HI]})
		kind = BRASS
		lathe([[0.5, -1.02], [0.59, -1.04], [0.59, -1.16], [0.46, -1.17], [0.28, -1.1]], 12, C_BRASS, {"down": true})
		ink = false
		# The knee guard and the greave's ridge.
		_use(SHIN_0 + i, BRASS, _to(Vector3(0, -0.02, 0.24), _out(Vector3(0, 0.15, 1))))
		lathe([[0.34, 0.0], [0.3, 0.12], [0.14, 0.2], [0.0, 0.22]], 6, C_BRASS_HI, {"facet": true})
		_use(SHIN_0 + i, BRASS)
		tube([Vector3(0, -0.24, 0.29), Vector3(0, -0.62, 0.38), Vector3(0, -1.02, 0.52)], [0.07, 0.055, 0.05], C_BRASS, 5)

		_use(FOOT_0 + i, STEEL)
		ink = true
		lathe([[0.3, 0.16], [0.44, 0.06], [0.6, -0.1], [0.66, -0.2]], 12, C_STEEL_LO, {"down": true, "cols": [C_IRON, C_STEEL, C_STEEL, C_STEEL_LO]})
		kind = BRASS
		lathe([[0.64, -0.17], [0.71, -0.19], [0.71, -ANKLE]], 12, C_BRASS, {"down": true})
		ink = false
		for k in 3:
			var a := 0.75 * float(k - 1)
			_use(FOOT_0 + i, BRASS, _to(Vector3(sin(a) * 0.62, -0.17, cos(a) * 0.62), Basis(Vector3.UP, a)))
			_claw()


## A blunt brass toe.
func _claw() -> void:
	lathe([[0.17, -0.13], [0.19, 0.0], [0.13, 0.12], [0.0, 0.15]], 7, C_BRASS_HI, {"sz": 1.5})


func _gears() -> void:
	for p in [GEAR_R, GEAR_L]:
		_use(p, BRASS)
		ink = true
		gear(0.74, 0.6, 14, 0.085, 0.42, C_BRASS)
		ink = false
		_spokes(5, 0.44, C_BRASS)
	for p in [PINION_R, PINION_L]:
		_use(p, BRASS)
		gear(0.34, 0.25, 8, 0.07, 0.0, C_COPPER)
		lathe([[0.1, 0.07], [0.09, 0.13], [0.0, 0.15]], 7, C_BRASS_HI)
	_use(GEAR_B, BRASS)
	ink = true
	gear(0.98, 0.82, 18, 0.08, 0.68, C_BRASS_HI)
	ink = false


func _spokes(n: int, r: float, col: Color) -> void:
	var t := at
	for i in n:
		at = t * Transform3D(Basis(Vector3.UP, TAU * float(i) / float(n)), Vector3.ZERO)
		box(Vector3(0, 0, r * 0.55), Vector3(0.055, 0.055, r * 0.5), col)
	at = t
	lathe([[0.17, -0.1], [0.17, 0.1], [0.1, 0.15], [0.0, 0.16]], 9, C_BRASS_HI)


## Two slim turrets with golden spires at the front corners, a pennant on each.
func _towers() -> void:
	for side in [1.0, -1.0]:
		var c := Vector3(1.02 * side, 0, 1.18)
		_use(TOWERS, STEEL, _to(c))
		ink = true
		lathe([[0.27, 3.0], [0.25, 3.72]], 9, C_STEEL, {"cols": [C_STEEL_LO, C_STEEL_HI]})
		lathe([[0.25, 3.7], [0.35, 3.8], [0.35, 3.94]], 9, C_STEEL_LO)
		ink = false
		kind = GLOW
		for k in 3:
			var a := 1.9 * float(k - 1)
			at = _to(c + Vector3(sin(a) * 0.255, 3.5, cos(a) * 0.255), _out(Vector3(sin(a), 0, cos(a))))
			box(Vector3.ZERO, Vector3(0.045, 0.012, 0.11), C_GLOW)
		_use(TOWERS, BRASS, _to(c))
		lathe([[0.27, 3.1], [0.3, 3.12], [0.3, 3.2], [0.26, 3.22]], 9, C_BRASS)
		ink = true
		# The spire: stepped and slender, as on a palace roof.
		lathe([[0.4, 3.92], [0.41, 3.98], [0.28, 4.08], [0.27, 4.16], [0.17, 4.26], [0.16, 4.34], [0.07, 4.5], [0.03, 4.78], [0.0, 4.96]], 9, C_BRASS,
			{"cols": [C_BRASS, C_BRASS_HI, C_BRASS, C_BRASS_HI, C_BRASS, C_BRASS_HI, C_BRASS_HI, C_BRASS_HI, C_BRASS_HI]})
		ink = false
		# The pennant streams backwards from the spire's tip.
		_use(TOWERS, CLOTH)
		var top := c + Vector3(0, 4.86, 0)
		var steps := 5
		for i in steps:
			var t0 := float(i) / float(steps)
			var t1 := float(i + 1) / float(steps)
			var h0 := 0.17 * (1.0 - t0 * 0.96)
			var h1 := 0.17 * (1.0 - t1 * 0.96)
			var z0 := -0.95 * t0
			var z1 := -0.95 * t1
			_cloth(top + Vector3(0, h0, z0), top + Vector3(0, -h0, z0), top + Vector3(0, -h1, z1), top + Vector3(0, h1, z1), C_CLOTH.lerp(C_CLOTH_LO, t0 * 0.6), t0 * 1.6, t1 * 1.6)


## Two stout smoke stacks at the back corners, leaning out.
func _stacks() -> void:
	for side in [1.0, -1.0]:
		_use(STACKS, IRON, _to(Vector3(0.92 * side, 3.05, -1.2), Basis(Vector3.FORWARD, 0.16 * side) * Basis(Vector3.RIGHT, -0.14)))
		ink = true
		lathe([[0.25, 0.0], [0.22, 0.75], [0.2, 1.25]], 10, C_IRON.lightened(0.08))
		kind = BRASS
		lathe([[0.25, 0.1], [0.3, 0.12], [0.29, 0.24], [0.23, 0.26]], 10, C_BRASS)
		lathe([[0.22, 0.72], [0.26, 0.74], [0.26, 0.82], [0.21, 0.84]], 10, C_COPPER)
		lathe([[0.2, 1.16], [0.24, 1.22], [0.35, 1.36], [0.35, 1.46], [0.26, 1.47]], 10, C_BRASS)
		ink = false
		kind = IRON
		lathe([[0.26, 1.47], [0.2, 1.25]], 10, Color("15161c"))
		kind = GLOW
		lathe([[0.2, 1.3], [0.0, 1.28]], 10, C_GLOW.darkened(0.3))


# ---------------------------------------------------------------------------
# The chisel
# ---------------------------------------------------------------------------

## A point round the axis: a = 0 the front, `sz` stretches it along Z.
static func _around(a: float, r: float, y: float, sz: float) -> Vector3:
	return Vector3(sin(a) * r, y, cos(a) * r * sz)


func _vert(p: Vector3, n: Vector3, c: Color, wave := 0.0) -> int:
	var out := (at.basis * n).normalized()
	verts.append(at * p)
	norms.append(out)
	var tone := c
	if kind != GLOW:
		# The undersides lie in their own shade.
		tone = c.darkened(clampf(0.22 - 0.36 * (out.y + 0.5), 0.0, 0.32))
	cols.append(tone)
	uvs.append(Vector2(float(part), kind))
	uv2s.append(Vector2(wave, 0.0))
	return verts.size() - 1


## A triangle, turned to the side its normals point to (Godot's front faces run clockwise).
func _face3(a: int, b: int, c: int) -> void:
	if (verts[b] - verts[a]).cross(verts[c] - verts[a]).dot(norms[a] + norms[b] + norms[c]) > 0.0:
		idx.append_array([a, c, b])
	else:
		idx.append_array([a, b, c])


func tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	_face3(_vert(a, n, ca), _vert(b, n, cb), _vert(c, n, cc))


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	var i := _vert(a, n, col)
	_vert(b, n, col)
	_vert(c, n, col)
	_vert(d, n, col)
	_face3(i, i + 1, i + 2)
	_face3(i, i + 2, i + 3)


## Cloth: both sides, each corner knowing how far it hangs from its rod.
func _cloth(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, w0: float, w1: float) -> void:
	var n := (b - a).cross(d - a)
	if n.length() < 0.00001:
		n = (c - b).cross(d - b)
	n = n.normalized()
	for side in [1.0, -1.0]:
		var i := _vert(a, n * side, col, w0)
		_vert(b, n * side, col, w0)
		_vert(c, n * side, col, w1)
		_vert(d, n * side, col, w1)
		_face3(i, i + 1, i + 2)
		_face3(i, i + 2, i + 3)


## Rows of [radius, height] turned round Y, crisp between the rows, smooth round (or in
## facets). Options: a0, a1, sz (stretch along Z), cols (a colour for each row), facet, turn
## (radians the first corner is turned), down. The rows climb the outside, go over the top and
## down the inside; an outside listed from the top down is `down` (a long one is known by itself).
func lathe(rows: Array, sides: int, col: Color, o := {}) -> void:
	var a0 := float(o.get("a0", 0.0)) + float(o.get("turn", 0.0))
	var a1 := float(o.get("a1", TAU)) + float(o.get("turn", 0.0))
	var sz := float(o.get("sz", 1.0))
	var tones: Array = o.get("cols", [])
	var facet: bool = o.get("facet", false)
	var flip := -1.0 if float(rows[-1][1]) < float(rows[0][1]) - 0.3 or o.get("down", false) else 1.0
	for i in rows.size() - 1:
		var r0 := float(rows[i][0])
		var y0 := float(rows[i][1])
		var r1 := float(rows[i + 1][0])
		var y1 := float(rows[i + 1][1])
		var c0: Color = tones[i] if not tones.is_empty() else (rows[i][2] if (rows[i] as Array).size() > 2 else col)
		var c1: Color = tones[i + 1] if not tones.is_empty() else (rows[i + 1][2] if (rows[i + 1] as Array).size() > 2 else col)
		# Out of the row's own slope.
		var nr := y1 - y0
		var ny := r0 - r1
		var base := verts.size()
		for j in (sides if facet else sides + 1):
			var a := lerpf(a0, a1, float(j) / float(sides))
			if facet:
				var b := lerpf(a0, a1, float(j + 1) / float(sides))
				var m := (a + b) * 0.5
				var n := Vector3(sin(m) * nr, ny * cos((b - a) * 0.5), cos(m) * nr / sz) * flip
				_vert(_around(a, r0, y0, sz), n, c0)
				_vert(_around(b, r0, y0, sz), n, c0)
				_vert(_around(b, r1, y1, sz), n, c1)
				_vert(_around(a, r1, y1, sz), n, c1)
			else:
				var n := Vector3(sin(a) * nr, ny, cos(a) * nr / sz) * flip
				_vert(_around(a, r0, y0, sz), n, c0)
				_vert(_around(a, r1, y1, sz), n, c1)
		for j in sides:
			if facet:
				var k := base + j * 4
				if r0 > 0.0005:
					_face3(k, k + 1, k + 2)
				if r1 > 0.0005:
					_face3(k, k + 2, k + 3)
			else:
				var k := base + j * 2
				if r0 > 0.0005:
					_face3(k, k + 2, k + 1)
				if r1 > 0.0005:
					_face3(k + 1, k + 2, k + 3)
	if ink:
		# Only the rings that make the shape: a draughtsman leaves out the mouldings.
		var last := Vector2(-9.0, -9.0)
		for i in rows.size():
			var r := float(rows[i][0])
			var here := Vector2(r, float(rows[i][1]))
			if r < 0.2 or here.distance_to(last) < 0.34:
				continue
			last = here
			var step := maxi(1, sides / 12)
			for j in range(0, sides, step):
				lines.append([at * _around(lerpf(a0, a1, float(j) / float(sides)), r, float(rows[i][1]), sz),
					at * _around(lerpf(a0, a1, float(mini(j + step, sides)) / float(sides)), r, float(rows[i][1]), sz), part])
		for j in range(0, sides, maxi(1, sides / 4)):
			var a := lerpf(a0, a1, float(j) / float(sides))
			for i in rows.size() - 1:
				lines.append([at * _around(a, rows[i][0], rows[i][1], sz), at * _around(a, rows[i + 1][0], rows[i + 1][1], sz), part])


## A box; with a bevel its upper and side edges are cut.
func box(c: Vector3, h: Vector3, col: Color, bevel := 0.0) -> void:
	if bevel <= 0.0:
		for axis in 3:
			for side in [1.0, -1.0]:
				var n := Vector3.ZERO
				n[axis] = side
				var u := Vector3.ZERO
				u[(axis + 1) % 3] = h[(axis + 1) % 3]
				var v := Vector3.ZERO
				v[(axis + 2) % 3] = h[(axis + 2) % 3]
				var m := c + n * h[axis]
				quad(m - u - v, m + u - v, m + u + v, m - u + v, n, col)
		return
	var b := bevel
	quad(c + Vector3(-h.x + b, h.y, -h.z + b), c + Vector3(h.x - b, h.y, -h.z + b), c + Vector3(h.x - b, h.y, h.z - b), c + Vector3(-h.x + b, h.y, h.z - b), Vector3.UP, col)
	for i in 4:
		var t := Basis(Vector3.UP, PI / 2 * float(i))
		var wide := h.x if i % 2 == 0 else h.z
		var deep := h.z if i % 2 == 0 else h.x
		quad(c + t * Vector3(-wide + b, -h.y, deep), c + t * Vector3(wide - b, -h.y, deep), c + t * Vector3(wide - b, h.y - b, deep), c + t * Vector3(-wide + b, h.y - b, deep), t * Vector3(0, 0, 1), col)
		quad(c + t * Vector3(-wide + b, h.y - b, deep), c + t * Vector3(wide - b, h.y - b, deep), c + t * Vector3(wide - b, h.y, deep - b), c + t * Vector3(-wide + b, h.y, deep - b), t * Vector3(0, 1, 1), col.lightened(0.12))
		quad(c + t * Vector3(wide - b, -h.y, deep), c + t * Vector3(wide, -h.y, deep - b), c + t * Vector3(wide, h.y - b, deep - b), c + t * Vector3(wide - b, h.y - b, deep), t * Vector3(1, 0, 1), col.lightened(0.08))
		tri(c + t * Vector3(wide - b, h.y - b, deep), c + t * Vector3(wide, h.y - b, deep - b), c + t * Vector3(wide - b, h.y, deep - b), t * Vector3(1, 1, 1), col.lightened(0.12), col.lightened(0.12), col.lightened(0.12))


## A tube along a path; `radius` one number, or one for each point.
func tube(path: Array, radius: Variant, col: Color, sides := 6) -> void:
	var base := verts.size()
	var side := Vector3.ZERO
	for i in path.size():
		var t: Vector3 = ((path[mini(i + 1, path.size() - 1)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		if i == 0:
			side = t.cross(Vector3.UP if absf(t.y) < 0.9 else Vector3.RIGHT).normalized()
		side = (side - t * side.dot(t)).normalized()
		var up := side.cross(t)
		var r: float = radius[i] if radius is Array else float(radius)
		for j in sides + 1:
			var a := TAU * float(j) / float(sides)
			var n := side * cos(a) + up * sin(a)
			_vert((path[i] as Vector3) + n * r, n, col)
	for i in path.size() - 1:
		for j in sides:
			var k := base + i * (sides + 1) + j
			_face3(k, k + 1, k + sides + 1)
			_face3(k + 1, k + sides + 2, k + sides + 1)
	if ink:
		for i in path.size() - 1:
			lines.append([at * (path[i] as Vector3), at * (path[i + 1] as Vector3), part])


func blob(c: Vector3, r: float, col: Color, k := STEEL) -> void:
	var was := at
	var paint := kind
	kind = k
	at = at * Transform3D(Basis.IDENTITY, c)
	lathe([[0.0, -r], [r * 0.7, -r * 0.7], [r, 0.0], [r * 0.7, r * 0.7], [0.0, r]], 7, col)
	at = was
	kind = paint


## A rivet: five faces.
func rivet(p: Vector3, n: Vector3, r: float, col: Color) -> void:
	n = n.normalized()
	var x := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(n)
	var tip := _vert(p + n * r * 0.8, n, col.lightened(0.15))
	for j in 5:
		var a := TAU * float(j) / 5.0
		var d := x * cos(a) + z * sin(a)
		_vert(p + d * r, (d + n * 0.4).normalized(), col.darkened(0.15))
	for j in 5:
		_face3(tip, tip + 1 + j, tip + 1 + (j + 1) % 5)


## A gear round Y: `r` to the teeth's tips, `root` between them, half as thick as `half`
## twice, a round hole `bore`.
func gear(r: float, root: float, teeth: int, half: float, bore: float, col: Color) -> void:
	var out := []
	for i in teeth:
		var a := TAU * float(i) / float(teeth)
		var w := TAU / float(teeth)
		for k in [[-0.36, root], [-0.2, r], [0.2, r], [0.36, root]]:
			out.append(Vector3(sin(a + w * float(k[0])) * float(k[1]), 0.0, cos(a + w * float(k[0])) * float(k[1])))
	var n := out.size()
	var up := Vector3.UP * half
	for i in n:
		var a: Vector3 = out[i]
		var b: Vector3 = out[(i + 1) % n]
		var side := (b - a).cross(Vector3.UP)
		if side.dot(a + b) < 0.0:
			side = -side
		quad(a - up, b - up, b + up, a + up, side, col.darkened(0.22))
		var ia := a.normalized() * bore
		var ib := b.normalized() * bore
		for f in [1.0, -1.0]:
			if bore > 0.0:
				quad(a + up * f, b + up * f, ib + up * f, ia + up * f, Vector3.UP * f, col)
			else:
				tri(Vector3.ZERO + up * f, a + up * f, b + up * f, Vector3.UP * f, col, col, col)
		if bore > 0.0:
			quad(ia - up, ib - up, ib + up, ia + up, -(ia + ib), col.darkened(0.3))
		if ink:
			lines.append([at * (a + up), at * (b + up), part])


func _commit() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	arrays[Mesh.ARRAY_INDEX] = idx
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


## The creases as ribbons that turn to the camera in the shader: NORMAL is the other end,
## UV2.x the side, UV2.y when it is drawn (0 at the ground .. 1 at the spires).
func _commit_ink() -> ArrayMesh:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var ids := PackedInt32Array()
	for seg in lines:
		var p: int = seg[2]
		var a: Vector3 = seg[0]
		var b: Vector3 = seg[1]
		if a.distance_to(b) < 0.01:
			continue
		var lift := 0.0
		if p >= THIGH_0 and p <= THIGH_3:
			lift = 1.7
		elif p >= SHIN_0 and p <= SHIN_3:
			lift = 1.3
		var y := (rest(p) * ((a + b) * 0.5)).y + lift
		var when := clampf(y / 5.0, 0.0, 1.0)
		var base := v.size()
		for k in 4:
			var here := a if k < 2 else b
			var there := b if k < 2 else a
			v.append(here)
			n.append(there - here)
			uv.append(Vector2(float(p), 0.0 if k < 2 else 1.0))
			uv2.append(Vector2((-1.0 if k % 2 == 0 else 1.0) * (1.0 if k < 2 else -1.0), when))
		ids.append_array([base, base + 1, base + 2, base + 1, base + 3, base + 2])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	var c0 := PackedFloat32Array()
	for d in n:
		c0.append_array([d.x, d.y, d.z])
	arrays[Mesh.ARRAY_CUSTOM0] = c0
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = ids
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return out
