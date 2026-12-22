extends Node3D
## The ranger's hawk wings: a gold-bound wing arm, long primaries fanned from the wrist,
## secondaries falling from the forearm and rows of leaf-shaped coverts over their roots.
##   lv100    forest green to lime, gold edges, ivory coverts, a leaf brooch at the wrist
##   star100  emerald and sky crystal: longer feathers over a second pair, a hawk's head at
##            the wrist, tips and quill lines of light, a tail of long plumes
## One mesh a wing (a solid and a glow surface) in StarGearArt's shared materials; the wing
## clips (DragonWingArt._clips) drive beat, fold and air as they do every pair.
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const FIT := GunslingerWingArt.FIT
const BACK := GunslingerWingArt.BACK
const PIVOT := GunslingerWingArt.PIVOT
const SIZE := {"lv100": 0.68, "star100": 0.76}
const BEAT := {"lv100": 15.0, "star100": 17.0}
const REAR := Vector3(0, 0, -1)
const GOLD := Color("f2c04a")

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


static func build(p_tier: String) -> Node3D:
	var art: Node3D = load("res://characters/regalia/wings/archer_wings.gd").new()
	art.tier = p_tier if SIZE.has(p_tier) else "lv100"
	art.name = "Wings_archer" if art.tier == "lv100" else "Wings_star_archer"
	art._make()
	return art


func _make() -> void:
	_fit = Node3D.new()
	_fit.name = "Fit"
	_fit.scale = Vector3.ONE * FIT
	_fit.position = BACK
	add_child(_fit)
	var key := "archer_wing_" + tier
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		_draw(b, tier == "star100")
		StarGearArt._store(key, b)
	for side in ["L", "R"]:
		var mi := MeshInstance3D.new()
		mi.name = "Wing" + side
		mi.mesh = StarGearArt._cache[key]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("no_outline", true)
		_fit.add_child(mi)
		_wings.append(mi)
	_place()
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	add_child(player)
	player.add_animation_library("", DragonWingArt._clips())
	player.play("Idle")


func _place() -> void:
	if _wings.size() < 2:
		return
	var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold - 8.0 * air), deg_to_rad(22.0 + 32.0 * fold), deg_to_rad(beat * float(BEAT[tier]) - 6.0 - 74.0 * fold)))
	# Folding draws the feathers together along the arm.
	var across := Basis(Vector3.BACK, PI * 0.25) * Basis.from_scale(Vector3(1.0, lerpf(1.0, 0.55, fold), 1.0)) * Basis(Vector3.BACK, -PI * 0.25)
	open = open * across * Basis.from_scale(Vector3.ONE * float(SIZE[tier]) * lerpf(1.0, 0.7, fold))
	_wings[0].transform = Transform3D(open, PIVOT)
	_wings[1].transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, PIVOT * Vector3(-1, 1, 1))


## The left wing (+x), its back to -z where the camera sits.
static func _draw(b: Dictionary, star: bool) -> void:
	var dark := Color("0c4a44") if star else Color("1d5a34")
	var main := Color("12957a") if star else Color("3c9a4c")
	var tip := Color("a8fff0") if star else Color("d8ee8c")
	var down: Array = [Color("ffffff"), Color("bff4ff"), Color("58c8e8")] if star else [Color("fffbe6"), Color("eef2b8"), Color("8cc860")]
	var glow := Color("7dfff0") if star else Color("e8ffa0")
	var metal := GOLD
	var arm := Tailor.curve([Vector3(0, 0, 0), Vector3(0.22, 0.24, -0.03), Vector3(0.5, 0.42, -0.06), Vector3(0.74, 0.72, -0.09)], 4)
	var wrist: Vector3 = arm[-1]
	# The primaries, from the leading edge round to the trailing one.
	var n := 9 if star else 7
	for k in n:
		var u := float(k) / (n - 1)
		var a := deg_to_rad(lerpf(74.0, -34.0, u))
		var dir := Vector3(cos(a), sin(a), 0)
		var long := (1.28 if star else 1.05) * (1.0 - 0.34 * u * u) * (0.9 if k == 0 else 1.0)
		var root := wrist + Vector3(0.02, -0.1, 0) * u + Vector3(0, 0, -0.012 * k)
		_feather(b, root, dir, long, 0.205, [dark, main, tip], metal, 0.10 * (1.0 - u))
		if star:
			_vein(b, root + dir * long * 0.3 + Vector3(0, 0, -0.026), dir, long * 0.5, glow)
	# The secondaries along the forearm.
	var m := 7 if star else 5
	for k in m:
		var u := float(k) / (m - 1)
		var a := deg_to_rad(lerpf(-46.0, -84.0, u))
		var root: Vector3 = _along(arm, lerpf(0.94, 0.2, u)) + Vector3(0, -0.02, -0.012 * (n + k))
		_feather(b, root, Vector3(cos(a), sin(a), 0), (0.86 if star else 0.72) * (1.0 - 0.28 * u), 0.2, [dark, main, tip.lerp(main, 0.25)], metal, -0.04)
	if star:
		# The lower pair: long tail plumes under the wing.
		for k in 3:
			var a := deg_to_rad(-52.0 - 15.0 * k)
			var dir := Vector3(cos(a), sin(a), 0)
			var root := Vector3(0.1, -0.02 - 0.03 * k, 0.02)
			var long := 1.12 - 0.12 * k
			_feather(b, root, dir, long, 0.18, [Color("123f78"), Color("2f86d0"), Color("c8f6ff")], metal, 0.16)
			# On the plume where it has bent (Cuts.quill: bend and sway grow with the square).
			var eye := root + Cuts.aim(dir, REAR) * Vector3(0.16 * 0.64, -long * 0.8, 0.03 * 0.64 + 0.035)
			Tailor.jewel(b, eye, Cuts.aim(dir, REAR), Vector3(0.09, 0.13, 0.03), glow, metal, "drop")
	# Two rows of coverts laid over the roots, seen from behind and from before.
	for row in 2:
		var count := (7 if star else 6) - row
		for k in count:
			var u := float(k) / (count - 1)
			var at: Vector3 = _along(arm, lerpf(1.0, 0.16, u))
			var a := deg_to_rad(lerpf(52.0, -80.0, pow(u, 0.7)))
			var dir := Vector3(cos(a), sin(a), 0)
			var long := (0.46 if row == 0 else 0.27) * (1.12 if star else 1.0) * (1.0 - 0.2 * u)
			var fill := [main, tip.lerp(main, 0.35)] if row == 0 else [down[2], down[0]]
			_feather(b, at + Vector3(0, 0, -0.15 - 0.04 * row - 0.006 * k), dir, long, long * 0.42, fill, metal if row == 0 else Color("fff4c8"), 0.0, 5)
			if row == 0:
				_feather(b, at + Vector3(0, 0, 0.03 + 0.004 * k), dir, long * 0.86, long * 0.4, [down[1], down[2]], metal, 0.0, 4)
	# The arm: green sinew bound in gold, a claw at the wrist.
	var side := Cuts.spread([0.075, 0.07, 0.06, 0.085], arm.size(), 1.0)
	var thick: Array = arm.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, -0.1))
	Cuts.blade(b, thick, side, side, 0.115, [metal.lightened(0.3)], [metal.darkened(0.12)], REAR)
	for u: float in [0.3, 0.62]:
		var at: Vector3 = _along(thick, u)
		var along: Vector3 = (_along(thick, u + 0.06) - at).normalized()
		Tailor.horn(b, [at - along * 0.05, at, at + along * 0.05], [0.07, 0.12, 0.07], [dark, main, dark], false, 6)
	var hub := wrist + Vector3(0, 0, -0.12)
	Tailor.horn(b, Tailor.curve([hub, hub + Vector3(0.0, 0.2, -0.02), hub + Vector3(0.12, 0.36, -0.02)], 3), Cuts.spread([0.075, 0.055, 0.0], 7, 1.0), [metal, metal.lightened(0.4)], false, 6)
	if star:
		Cuts.hawk(b, hub + Vector3(-0.02, 0.05, -0.04), Basis(Vector3.UP, -PI * 0.5 + 0.35), 0.26, Color("f4fffa"), metal, glow, 5, [main, tip])
		Tailor.jewel(b, hub + Vector3(-0.09, -0.12, -0.1), Cuts.facing(180.0), Vector3(0.13, 0.17, 0.06), glow, metal, "oval")
	else:
		for k in 3:
			var a := deg_to_rad(20.0 + 50.0 * k)
			_feather(b, hub + Vector3(0, 0, -0.07), Vector3(cos(a), sin(a), 0), 0.2, 0.1, [main, tip], metal, 0.0, 4)
		Tailor.jewel(b, hub + Vector3(0, 0, -0.08), Cuts.facing(180.0), Vector3(0.13, 0.13, 0.06), glow, metal, "round")
	# The clasp that holds the wing to the back.
	Tailor.jewel(b, Vector3(0.02, 0.0, -0.13), Cuts.facing(180.0), Vector3(0.12, 0.16, 0.06), glow, metal, "oval")


static func _feather(b: Dictionary, root: Vector3, dir: Vector3, long: float, wide: float, ramp: Array, rim: Color, bend := 0.0, rows := 7) -> void:
	Cuts.quill(b, root, Cuts.aim(dir, REAR), long, wide, ramp, rim, 0.03, bend, false, rows)


## A quill line of light.
static func _vein(b: Dictionary, root: Vector3, dir: Vector3, long: float, glow: Color) -> void:
	Cuts.blade(b, [root, root + dir * long * 0.5, root + dir * long], [0.0, 0.016, 0.0], [0.0, 0.016, 0.0], 0.008, [glow], [glow], REAR, true)


static func _along(path: Array, u: float) -> Vector3:
	var f := clampf(u, 0.0, 1.0) * (path.size() - 1)
	var i := mini(int(f), path.size() - 2)
	return (path[i] as Vector3).lerp(path[i + 1], f - i)
