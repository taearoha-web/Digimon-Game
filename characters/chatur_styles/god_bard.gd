extends RefCounted

const NAME := "พิณสุพรรณหงส์ทิพย์"

const GOLD := Color("ffc93c")
const GOLD_DK := Color("c98a12")
const ROSE: Dictionary = ChaturDivineBard.ROSE
const ROSE_DEEP: Dictionary = ChaturDivineBard.ROSE_DEEP

const BREAST := [0.0, -0.04, 0.13, -0.06, 0.25, -0.14, 0.32, -0.27, 0.31, -0.41, 0.22, -0.55, 0.0, -0.7]

const NECK := [0.0, 0.34, 0.085, -0.05, 0.47, 0.08, -0.085, 0.6, 0.07, -0.05, 0.73, 0.078, 0.05, 0.815, 0.1, 0.17, 0.815, 0.128, 0.285, 0.73, 0.07, 0.37, 0.6, 0.0]


static func build(b: Dictionary, p: Dictionary, kind: String) -> bool:
	if kind != "lute":
		return false
	var body := BREAST + _mirror(BREAST).slice(2, BREAST.size() - 2)
	for s: float in [-1.0, 1.0]:
		ChaturGearArt._mw_slab(b, ChaturDivineBard._leaf(Vector2(s * 0.13, -0.54), -s * 2.12, 0.36, 0.15, 0.4, -s * 0.12, 5), Vector3(0, 0, -0.1), 0.05, 0.015, GOLD)
	ChaturDivineBard._gilt(b, ROSE, ChaturDivineBard._leaf(Vector2(0, -0.58), PI, 0.52, 0.25, 0.4, 0.0, 5), -0.08, 0.028, 0.06)
	for s: float in [-1.0, 1.0]:
		for i in range(2, -1, -1):
			var root := Vector2(s * (0.2 + 0.02 * i), -0.2 - 0.05 * i)
			var leaf := ChaturDivineBard._leaf(root, -s * (0.68 + 0.25 * i), [0.8, 0.66, 0.5][i], [0.25, 0.23, 0.21][i], 0.45, -s * 0.12, 5)
			ChaturDivineBard._gilt(b, ROSE if i != 1 else ROSE_DEEP, leaf, -0.13 + 0.016 * (2 - i), 0.024)
		ChaturGearArt._mw_slab(b, [s * 0.16, -0.1, s * 0.33, -0.06, s * 0.43, -0.14, s * 0.4, -0.3, s * 0.3, -0.42, s * 0.2, -0.3], Vector3(0, 0, -0.03), 0.08, 0.02, GOLD)
	ChaturDivineBard._body(b, body, 0.04, 0.055)
	ChaturDivineBard._neck(b, p)
	for i in 2:
		var crest := ChaturDivineBard._leaf(Vector2(0.1 - 0.12 * i, 0.86 - 0.08 * i), 1.05 + 0.45 * i, 0.44 - 0.14 * i, 0.19 - 0.04 * i, 0.4, -0.07, 5)
		ChaturDivineBard._gilt(b, ROSE if i == 0 else ROSE_DEEP, crest, -0.05, 0.02, 0.04)
	var neck := _ribbon(NECK)
	ChaturGearArt._mw_slab(b, neck, Vector3.ZERO, 0.12, 0.03, GOLD)
	ChaturGearArt._mw_slab(b, _ribbon([-0.02, 0.4, 0.04, -0.055, 0.5, 0.038, -0.085, 0.6, 0.034, -0.055, 0.71, 0.0]), Vector3.ZERO, 0.17, 0.012, ChaturDivineBard.PINK)
	ChaturGearArt._mw_star(b, Vector3(0.16, 0.82, 0.0), 0.065, (p.glow as Color).lerp(Color.WHITE, 0.6), true, 0.62, 0.2, 0.0, 0.26)
	ChaturGearArt._p(b, MeshKit.sphere_low(), GOLD, Vector3(0.37, 0.55, 0.0), Vector3(0.055, 0.055, 0.055))
	ChaturDivineBard._cgem(b, ROSE, Vector3(0.37, 0.42, 0.0), 0.075, 0.24, Basis(Vector3.RIGHT, PI), 4, 0.68)
	ChaturDivineBard._rosette(b, p, 0.105, 0.12)
	ChaturDivineBard._strings(b, p, -0.58, 0.105)
	return true


static func _ribbon(path: Array) -> Array:
	var pts: Array[Vector2] = []
	var half: Array[float] = []
	for i in range(0, path.size() - 2, 3):
		pts.append(Vector2(float(path[i]), float(path[i + 1])))
		half.append(float(path[i + 2]))
	var n := pts.size()
	var left := []
	var right := []
	for i in n:
		var t := (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-t.y, t.x) * half[i]
		left.append_array([pts[i].x + side.x, pts[i].y + side.y])
		if half[i] > 0.0001:
			right = [pts[i].x - side.x, pts[i].y - side.y] + right
	return left + right


static func _mirror(flat: Array) -> Array:
	var out := []
	for i in range(flat.size() - 2, -1, -2):
		out.append_array([-float(flat[i]), float(flat[i + 1])])
	return out
