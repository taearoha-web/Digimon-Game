extends RefCounted
## The star dragon's pair (★300, the archmage): a membrane cut from the night sky, its
## constellations lit, its hem cut to star points and bound in gold; every spar ends in a
## paw of crystal claws, crystals stand along the jade-scaled arm for horns, and a ringed
## star burns at the wrist.

const Weaver := preload("res://characters/regalia/weaver.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const Veil := preload("res://characters/regalia/wings/dragon/membrane.gd")
const REAR := Vector3(0, 0, -1)
const GOLD := Color("ffcf5c")
const VIOLET := Color("8a4cf5")
const LIGHT := Color("9ff0ff")
const PALE := Color("e8dcff")
const JADE := Color("1fb88a")
const SIZE := 0.705
const WING := {
	"arm": [Vector3.ZERO, Vector3(0.46, 0.44, -0.02), Vector3(0.86, 1.06, -0.04)],
	"hip": Vector3(0.3, -0.78, 0.0),
	"tips": [Vector3(1.42, 2.02, 0.0), Vector3(2.12, 1.5, 0.02), Vector3(2.3, 0.62, 0.03), Vector3(1.98, -0.22, 0.03), Vector3(1.3, -0.84, 0.02)],
	"bow": [0.1, 0.08, 0.02, -0.05, -0.08],
	"billow": 0.12,
	"hem": [1.0, 0.86, 0.79, 0.95, 0.79, 0.86, 1.0],
}
## A constellation a panel: its stars as Vector3(across, down, size), strung in order.
const SIGNS := [
	[Vector3(0.5, 0.42, 0.055), Vector3(0.3, 0.6, 0.075), Vector3(0.68, 0.68, 0.06)],
	[Vector3(0.28, 0.4, 0.06), Vector3(0.6, 0.5, 0.05), Vector3(0.36, 0.68, 0.085), Vector3(0.74, 0.72, 0.055)],
	[Vector3(0.7, 0.38, 0.055), Vector3(0.36, 0.5, 0.075), Vector3(0.66, 0.66, 0.055), Vector3(0.3, 0.74, 0.06)],
	[Vector3(0.36, 0.42, 0.055), Vector3(0.66, 0.56, 0.08), Vector3(0.34, 0.7, 0.06)],
	[Vector3(0.18, 0.5, 0.06), Vector3(0.38, 0.72, 0.08), Vector3(0.6, 0.56, 0.055), Vector3(0.76, 0.76, 0.06)],
]


static func draw(b: Dictionary) -> void:
	Veil.stretch(b, WING, [Color("4a2bb4"), Color("231c84"), Color("15124e"), Color("1c2288"), Color("4a4cf0")], Color("a44cf0"), GOLD, Color("0d0a30"))
	Veil.bones(b, WING, 0.066, GOLD)
	for i in WING.tips.size():
		_paw(b, Veil.spar(WING, i, 0.97), Veil.way(WING, i), [0.66, 0.7, 0.66, 0.58, 0.5][i])
		_sign(b, i)
		# A crystal hangs from the star point in the middle of the hem.
		var at := Veil.on(WING, i, 0.95, 0.5)
		var down := (Veil.on(WING, i, 1.0, 0.5) - Veil.on(WING, i, 0.7, 0.5)).normalized()
		Weaver.crystal(b, at, _along(down), 0.12, 0.3, LIGHT if i % 2 == 0 else Color("c79aff"), true, 5, 0.35)
	_arm(b)
	_star(b, WING.arm[2] + Vector3(0, 0, -0.1))


static func _along(dir: Vector3) -> Basis:
	return Basis(Vector3.BACK, atan2(-dir.x, dir.y))


## Three crystal claws in a gold socket.
static func _paw(b: Dictionary, at: Vector3, dir: Vector3, long: float) -> void:
	for k: float in [-1.0, 1.0, 0.0]:
		var lie := _along(dir) * Basis(Vector3.BACK, 0.62 * k)
		var size := long * (1.0 if k == 0.0 else 0.6)
		Weaver.crystal(b, at, lie, size * 0.37, size, VIOLET if k == 0.0 else Color("6a35d8"), false, 6, 0.4)
		for z: float in [-1.0, 1.0]:
			Weaver.crystal(b, at + lie * Vector3(0, size * 0.2, 0) + Vector3(0, 0, z * size * 0.12), lie, size * 0.15, size * 0.62, LIGHT if k == 0.0 else PALE, true, 4, 0.4)
	Tailor.horn(b, [at - dir * 0.1, at - dir * 0.03, at + dir * 0.06], [0.055, 0.12, 0.09], [GOLD.darkened(0.1), GOLD.lightened(0.3), GOLD], false, 6)


static func _sign(b: Dictionary, i: int) -> void:
	var last: Variant = null
	for s: Vector3 in SIGNS[i]:
		var at := Veil.on(WING, i, s.y, s.x, -0.035)
		Weaver.star(b, at + Vector3(0, 0, 0.02), Basis.IDENTITY, s.z * 1.35, 4, Color("fff6d0") if s.z > 0.07 else LIGHT, true, 0.34, 0.5, 1.0, 1.35)
		if last != null:
			Star500WingArt._stroke(b, last, at, 0.03, Color("b9c4ff"), 0.0)
		last = at


## The gold arm under jade scales, crystals along its brow for horns.
static func _arm(b: Dictionary) -> void:
	var arm: Array = WING.arm
	var path := Tailor.curve([arm[0], arm[1], arm[2]], 5)
	var radii := []
	for k in path.size():
		radii.append(lerpf(0.1, 0.085, float(k) / (path.size() - 1)))
	Tailor.horn(b, path, radii, [GOLD.darkened(0.15), GOLD], false, 7)
	for face: float in [-1.0, 1.0]:
		for k in 7:
			var u := 0.04 + 0.84 * k / 6.0
			var at := Veil.bone(WING, 1.0 - u) + Vector3(0, 0, face * (0.1 + 0.006 * k))
			var deg := lerpf(-150.0, -58.0, u)
			var dir := Vector3(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)), 0)
			Cuts.quill(b, at, Cuts.aim(dir, Vector3(0, 0, face)), 0.44, 0.27, [JADE.darkened(0.35), JADE, Color("a8f5d4")], GOLD, 0.0, 0.0, false, 3)
	for k in 5:
		var u := 0.2 + 0.18 * k
		var at := Veil.bone(WING, 1.0 - u)
		var lie := Basis(Vector3.BACK, 0.95 - 0.12 * k)
		var long := 0.24 + 0.07 * k
		Weaver.crystal(b, at, lie, long * 0.38, long, VIOLET, false, 5, 0.35)
		Weaver.crystal(b, at + lie * Vector3(0, long * 0.1, 0) + Vector3(0, 0, -long * 0.14), lie, long * 0.16, long * 0.7, LIGHT, true, 4, 0.35)


## The ringed star, and the great crystal of the thumb behind it.
static func _star(b: Dictionary, at: Vector3) -> void:
	var thumb := _along(Vector3(-0.12, 1.0, 0))
	Weaver.crystal(b, at + Vector3(0, 0.1, 0.1), thumb, 0.24, 0.86, VIOLET, false, 6, 0.4)
	Weaver.crystal(b, at + Vector3(-0.03, 0.3, 0.0), thumb, 0.1, 0.52, LIGHT, true, 4, 0.4)
	Weaver.star(b, at + Vector3(0, 0, 0.05), Basis.IDENTITY, 0.36, 8, GOLD, false, 0.42, 0.24, 1.35)
	Weaver.orb(b, at, 0.2, Color("c9a2ff"), true, 12)
	Weaver.orb(b, at + Vector3(-0.05, 0.05, -0.1), 0.115, Color("fff6e0"), true, 8)
	Weaver.ring(b, at, Basis.from_euler(Vector3(1.05, 0.35, 0.3)), 0.38, 0.05, GOLD.lightened(0.25), false, 0.0, 360.0, 22)
	Weaver.ring(b, at, Basis.from_euler(Vector3(1.05, 0.35, 0.3)), 0.47, 0.028, Color("5ff0bc"), true, 0.0, 360.0, 22)


static func clasp(b: Dictionary) -> void:
	Weaver.star(b, Vector3(0, 0.02, -0.08), Basis(Vector3.UP, PI), 0.27, 8, GOLD, false, 0.42, 0.2, 1.3)
	Tailor.jewel(b, Vector3(0, 0.02, -0.13), Basis(Vector3.UP, PI), Vector3(0.12, 0.12, 0.07), Color("5ff0bc"), GOLD.lightened(0.3), "oval")
	for s: float in [-1.0, 1.0]:
		Tailor.horn(b, Tailor.curve([Vector3(0, 0, -0.03), Vector3(s * 0.18, 0.08, 0.0), Vector3(s * 0.3, 0.04, 0.02)], 3), [0.06, 0.07, 0.075, 0.075, 0.07, 0.065, 0.06], [GOLD.darkened(0.1), GOLD], false, 6)
