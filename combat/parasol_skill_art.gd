class_name ParasolSkillArt
extends RefCounted
## จอมเวทย์ร่ม's own show (data/skill_lines/parasol.gd): painted umbrellas, petals and
## rainbow silk (combat/parasol_art). Every line has its own idea and its stages grow it:
## petal bolt > rainbow arrow > giant blossom lance; umbrella > silk curtains > nine-tier
## ฉัตร; whirl > tempest > vortex of a hundred blossoms; umbrellas that fly foe to foe and
## home (1, 2, 9); petal rain > star rain; rain dance > waltz > sky dance; the great
## umbrella dropped on the pack > the whole sky an umbrella. The two beams are ParasolBeam's.
## Cosmetic only: a wind-up lands at the skill's hit_delay, areas are drawn at their real
## radius, everything frees with its GodRangedKit root.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const Fx := preload("res://combat/parasol_art/parasol_fx.gd")
const Meshes := preload("res://combat/parasol_art/parasol_meshes.gd")

## Light (god_glow) palettes.
const ROSE := {"c_core": Color("fff2f6"), "c_mid": Color("ff86ac"), "c_edge": Color("c02a5c")}
const EMBER := {"c_core": Color("ffe6d8"), "c_mid": Color("ff5a68"), "c_edge": Color("9a1434")}
const GOLD := {"c_core": Color("fffbe2"), "c_mid": Color("ffd25a"), "c_edge": Color("c0641a")}
const AQUA := {"c_core": Color("f2fcff"), "c_mid": Color("6ad0ff"), "c_edge": Color("2a62c8")}
const LILAC := {"c_core": Color("faf0ff"), "c_mid": Color("b68aff"), "c_edge": Color("5a2ac0")}
## Umbrella papers (parasol_paper).
const RED_PAPER := {"canopy_a": Color("f0485a"), "canopy_b": Color("c0203e")}
const PINK_PAPER := {"canopy_a": Color("ff94b4"), "canopy_b": Color("ea5a88"), "flower": Color("fffafc")}
const SKY_PAPER := {"canopy_a": Color("58b8fa"), "canopy_b": Color("2a6ad8"), "flower": Color("ffeaf4"), "rim_light": Color("c0ecff")}
const LILAC_PAPER := {"canopy_a": Color("ae86ff"), "canopy_b": Color("6a40cc"), "flower": Color("fff0fa"), "rim_light": Color("e8d4ff")}
const GOLD_PAPER := {"canopy_a": Color("ffcf5a"), "canopy_b": Color("f08a2a"), "flower": Color("fffaf0"), "rim_light": Color("fff0b8")}
const CRYSTAL := {"canopy_a": Color("ff9ec4"), "canopy_b": Color("7cc8ff"), "trim": Color("ffd25a"), "rim_light": Color("ffffff"), "rim": 0.7}

const LAMP_ROSE := Color("ffb0c8")
const LAMP_GOLD := Color("ffe4a0")
const HAND := Vector3(0.3, 1.35, 0.55)
## The god and Ascension skills keep their own ids when a sequence hands them over bare.
const OWN := ["petal_blizzard", "thousand_petal_lance", "jade_canopy", "sky_of_umbrellas", "rain_goddess_parasol", "myriad_parasol_heaven", "undying_blossom"]

static var _arts := {}
static var _chains := {}


static func owns(skill: Dictionary) -> bool:
	return not skill.is_empty() and _family(skill) == "parasol"


## The ordinary skills (the two beams included: nothing generic may cover ParasolBeam).
static func owns_line(skill: Dictionary) -> bool:
	return owns(skill) and not skill.has("star")


static func _family(skill: Dictionary) -> String:
	if String(skill.get("class", "")) == "parasol" or String(skill.get("id", "")) in OWN:
		return "parasol"
	return SkillShow.family_of(skill)


static func has_art(fn: String) -> bool:
	if _arts.is_empty():
		for m in (ParasolSkillArt as Script).get_script_method_list():
			_arts[String(m.name)] = true
	return _arts.has(fn)


# ---------------------------------------------------------------------------
# Roots and pieces (star skills and others may use these too)
# ---------------------------------------------------------------------------
## A root at [param at] with the world's own axes.
static func _world(parent: Node3D, at: Vector3, seconds: float, label: String) -> K:
	var root := K.open(parent, at, seconds, "Parasol_" + label, at)
	if root:
		root.rotation = Vector3.ZERO
	return root


## A root at the caster's feet, +Z towards [param aim].
static func _on_caster(parent: Node3D, origin: Vector3, aim: Vector3, seconds: float, label: String) -> K:
	var d := aim - origin
	d.y = 0.0
	return K.open(parent, origin, seconds, "Parasol_" + label, origin - (d if d.length() > 0.05 else Vector3(0, 0, 1)))


## Angles that point a mesh's +Y along [param dir].
static func _along(dir: Vector3) -> Vector3:
	var y := dir.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y).normalized()).get_euler()


## A painted umbrella, spinning on its own handle whatever its [param tilt].
static func _umbrella(root: K, at: Vector3, size: float, paper: Dictionary, tilt: Vector3, spin: float, start: float, seconds: float, o := {}, look := {}, kind := "parasol") -> MultiMeshInstance3D:
	return root.swarm(Meshes.get_mesh(kind), Meshes.PAPER, paper.merged(look), [Transform3D(Basis.from_euler(tilt).scaled(Vector3.ONE * size), Vector3.ZERO)], [Color(0, 0, spin, 0)], start, seconds,
		{"at": at, "fin": 0.05, "fout": 0.25}.merged(o, true))


## The class's seal: an open umbrella printed on the ground, spreading in [param spread] s.
static func _print(root: K, at: Vector3, radius: float, a: Color, b: Color, start: float, seconds: float, spread := 0.25, prism := 0.0, gain := 1.0, spin := 0.35) -> void:
	root.add(K.mesh("quad"), Meshes.SILK, {"mode": 2, "c_a": a, "c_b": b, "prism": prism, "gain": gain}, at + Vector3.UP * 0.045, Vector3.ONE * radius, K.FLAT, start, seconds,
		{"fin": 0.05, "fout": 0.35, "spin": Vector3(0, spin, 0), "priority": -1, "curves": {"p1": [0.0, 0.05, spread, 1.0]}})


static func _ribbon(root: K, points: Array, width: float, start: float, draw: float, linger: float, silk := {}) -> void:
	var life := draw + linger
	root.add(Meshes.strip(points, width, Vector3.ZERO, _eye(root)), Meshes.SILK, {"mode": 0, "p1": draw / life, "life": life}.merged(silk, true), Vector3.ZERO, Vector3.ONE, Vector3.ZERO, start, life, {"fin": 0.01, "fout": 0.08})


static func _spiral(root: K, at: Vector3, radius: float, height: float, turn: float, start: float, draw: float, linger: float, silk := {}, o := {}) -> void:
	var life := draw + linger
	root.add(Meshes.get_mesh("spiral"), Meshes.SILK, {"mode": 0, "p1": draw / life, "life": life}.merged(silk, true), at, Vector3(radius, height, radius), Vector3(0, turn, 0), start, life, {"fin": 0.01, "fout": 0.1}.merged(o, true))


static func _glow(root: K, at: Vector3, size: float, pal: Dictionary, start: float, seconds: float, gain := 0.7, o := {}) -> void:
	root.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 0, "billboard": true, "p1": 1.7, "gain": gain}), at, Vector3.ONE * size, Vector3.ZERO, start, seconds, {"fin": 0.05, "fout": 0.2, "priority": -1}.merged(o, true))


static func _light(root: K, at: Vector3, color: Color, energy: float, reach: float, start: float, seconds := 0.5) -> void:
	if not root or not VfxBudget.can_light():
		return
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 0.0
	light.omni_range = reach
	light.position = at
	VfxBudget.track_light(light)
	root.add_child(light)
	var tween := root.create_tween()
	tween.tween_interval(maxf(start, 0.0))
	tween.tween_property(light, "light_energy", energy, 0.05)
	tween.tween_property(light, "light_energy", 0.0, seconds)


## Where a sky piece hangs so the field camera (behind the hero, looking a little down)
## still frames it: [param up] high, [param back] metres away from the camera.
static func _sky(root: K, up: float, back := 0.8) -> Vector3:
	return -root.toward_camera() * back + Vector3.UP * up


## Towards the camera, looking down on the field as it does.
static func _eye(root: K) -> Vector3:
	return (root.toward_camera() + Vector3.UP * 0.5).normalized()


static func _dazed(fx: Fx, at: Vector3, delay: float) -> void:
	for k in 4:
		var a := TAU * float(k) / 4.0
		fx.sparks(at + Vector3(sin(a) * 0.45, 0.2, cos(a) * 0.45), 1, GOLD, delay + 0.05 * float(k), 0.6, 0.7, 0.26, Vector3.UP, 0.2)


# ---------------------------------------------------------------------------
# Entry points
# ---------------------------------------------------------------------------
## The basic attack: a small blossom of light flicked off the umbrella's tip.
static func basic_bolt(parent: Node3D, caster: Node3D, at: Vector3, yaw: float, to: Vector3) -> float:
	var from := at + Vector3(0, HAND.y, 0) + Vector3(sin(yaw), 0, cos(yaw)) * HAND.z
	var visual = caster.get("visual") if is_instance_valid(caster) else null
	if visual is HeroVisual:
		from = (visual as HeroVisual).skill_emission_position()
	var flight := clampf(from.distance_to(to) / 22.0, 0.1, 0.45)
	var root := _world(parent, from, flight + 0.6, "Basic")
	if not root:
		return flight
	var d := to - from
	root.add(Meshes.get_mesh("sakura"), Meshes.PETAL, Fx.PINK, Vector3.ZERO, Vector3.ONE * 0.3, _along(d), 0.0, flight, {"travel": d, "tw": Vector2(0, flight), "fin": 0.02, "fout": 0.02})
	_glow(root, Vector3.ZERO, 0.55, ROSE, 0.0, flight, 0.75, {"travel": d, "tw": Vector2(0, flight), "fin": 0.02, "fout": 0.02})
	_ribbon(root, _arc(Vector3.ZERO, d, 0.0, 10), 0.16, 0.0, flight, 0.18, {"prism": 0.0, "c_a": Color("ff7aa0"), "c_b": Color("ffd0de")})
	var fx := Fx.new(root)
	fx.flash(d, 0.75, ROSE, flight, 0.22)
	fx.flower(d + root.toward_camera() * 0.3, 0.42, Fx.PINK, flight, 0.34, root.toward_camera() + Vector3.UP * 0.5)
	fx.petal_burst(d, 6, Fx.PINK, flight, 5.0, 0.55, 0.17, Vector3.UP, 1.0)
	fx.flush()
	return flight


static func _arc(from: Vector3, to: Vector3, bulge: float, n: int, lift := 0.0) -> Array:
	var d := to - from
	var side := d.cross(Vector3.UP).normalized() * bulge if absf(d.normalized().y) < 0.98 else Vector3.ZERO
	var out := []
	for i in n + 1:
		var f := float(i) / float(n)
		out.append(from + d * f + side * sin(f * PI) + Vector3.UP * lift * sin(f * PI))
	return out


## The wind-up every skill shares: the umbrella printed underfoot and petals drawn to the
## tip; then the skill's own (windup_<id>).
static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, duration: float, _visual: Node) -> void:
	if not owns_line(skill) or not is_instance_valid(parent) or not parent.is_inside_tree() or String(skill.get("shape", "")) == "beam":
		return
	var time := maxf(duration, 0.1)
	var root := _on_caster(parent, origin, aim, time + 0.3, "Windup_" + String(skill.id))
	if root:
		var tier := mini(int(skill.get("level", 1)) / 20, 5)
		var tone: Color = skill.get("color", Color("f0485a"))
		_print(root, Vector3.ZERO, 1.15 + 0.13 * float(tier), tone, Color("ff9ab8"), 0.0, time + 0.3, time * 0.7, 0.5 if tier >= 3 else 0.0, 0.85, 1.6)
		var fx := Fx.new(root)
		fx.petal_gather(HAND, 1.5, 7 + 2 * tier, Fx.PINK, 0.0, minf(time, 0.5))
		fx.flush()
	var fn := "windup_" + String(skill.id)
	if has_art(fn):
		(ParasolSkillArt as Script).callv(fn, [parent, skill, origin, aim, time])


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, landing: float) -> void:
	if not owns_line(skill) or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var art := "art_" + String(skill.id)
	if has_art(art):
		(ParasolSkillArt as Script).callv(art, [parent, skill, center, origin, maxf(landing, 0.0)])


## A hit: a little flower opens on the foe. A chain's umbrellas draw their own.
static func contact(parent: Node3D, skill: Dictionary, at: Vector3) -> void:
	if not owns(skill) or String(skill.get("shape", "")) in ["chain", "single"]:
		return
	var root := _world(parent, at, 0.6, "Hit_" + String(skill.get("id", "")))
	if not root:
		return
	var fx := Fx.new(root)
	fx.flower(root.toward_camera() * 0.35, 0.5, Fx.PINK, 0.0, 0.4, root.toward_camera() + Vector3.UP * 0.5)
	fx.petal_burst(Vector3.ZERO, 6, Fx.PINK, 0.0, 5.0, 0.6, 0.2, Vector3.UP, 1.0)
	if VfxBudget.quality() >= 1:
		fx.flash(Vector3.ZERO, 0.9, ROSE, 0.0, 0.22)
	fx.flush()


# ---------------------------------------------------------------------------
# Line 1: petal bolt > rainbow arrow > giant blossom lance
# ---------------------------------------------------------------------------
static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size := 1.0) -> Node3D:
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return null
	match String(skill.get("id", "")):
		"rainbow_bolt": return _fly_rainbow(parent, from, to, seconds, size)
		"celestial_petal": return _fly_blossom(parent, from, to, seconds, size)
	var root := _world(parent, from, seconds + 0.8, "Bolt")
	if not root:
		return null
	var d := to - from
	var go := {"travel": d, "tw": Vector2(0, seconds), "fin": 0.02, "fout": 0.02}
	root.add(Meshes.get_mesh("blossom"), Meshes.PETAL, Fx.PINK, Vector3.ZERO, Vector3.ONE * 0.48 * size, _along(d), 0.0, seconds, go)
	_glow(root, Vector3.ZERO, 0.95 * size, ROSE, 0.0, seconds, 0.8, go)
	for s in [1.0, -1.0]:
		_ribbon(root, _arc(Vector3.ZERO, d, 0.28 * s, 14), 0.2 * size, 0.0, seconds, 0.25, {"prism": 0.0, "c_a": Color("f0486a"), "c_b": Color("ffc0d2")})
	var fx := Fx.new(root)
	_shed(fx, d, seconds, 8, Fx.PINK)
	fx.flash(d, 1.25 * size, ROSE, seconds, 0.26)
	fx.flower(d + root.toward_camera() * 0.4, 0.8 * size, Fx.PINK, seconds, 0.45, root.toward_camera() + Vector3.UP * 0.45, "blossom")
	fx.petal_burst(d, 12, Fx.PINK, seconds, 6.5, 0.75, 0.22, Vector3.UP, 1.0)
	fx.flush()
	return root


## Petals shed along a flight of [param seconds].
static func _shed(fx: Fx, d: Vector3, seconds: float, n: int, look: Dictionary, size := 0.2) -> void:
	var count := fx.n_of(n, 3)
	for i in count:
		var f := (float(i) + 0.5) / float(count)
		var s := K.rand(float(i) * 3.7 + d.x)
		fx._petals("petal", look, {"motion": 1, "drift": Vector3(0, -0.7, 0), "sway": 0.3, "tumble": 5.0}, Fx._any(s, size * (0.8 + 0.5 * s), d * f + Vector3(s - 0.5, 0.2 - 0.4 * s, 0.5 - s) * 0.4), seconds * f, 0.7)


## ศรสายรุ้ง: the umbrella shut to an arrow of light, a broad rainbow drawn behind it.
static func _fly_rainbow(parent: Node3D, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var root := _world(parent, from, seconds + 1.0, "RainbowArrow")
	if not root:
		return null
	var d := to - from
	var go := {"travel": d, "tw": Vector2(0, seconds), "fin": 0.02, "fout": 0.03}
	_umbrella(root, Vector3.ZERO, 1.05 * size, RED_PAPER, _along(d), 22.0, 0.0, seconds, go, {"open": 0.06, "glow": 1.0})
	_glow(root, Vector3.ZERO, 1.2 * size, AQUA, 0.0, seconds, 0.85, go)
	_ribbon(root, _arc(Vector3.ZERO, d, 0.0, 20, 0.35), 1.15 * size, 0.0, seconds, 0.55)
	var cam := root.toward_camera()
	var fx := Fx.new(root)
	fx.flash(Vector3.ZERO, 1.0, AQUA, 0.0, 0.2)
	fx.flash(d, 1.7 * size, AQUA, seconds, 0.28)
	fx.bloom_ring(d + cam * 0.4, 2.0 * size, seconds, 0.6, {}, 1.2, cam + Vector3.UP * 0.35)
	fx.petal_burst(d, 18, Fx.HUES, seconds, 8.0, 0.8, 0.22, Vector3.UP, 1.0)
	fx.sparks(d, 8, GOLD, seconds, 7.0, 0.45, 0.16, Vector3.UP, 1.0)
	fx.bloom_ring(Vector3(d.x, d.y - 1.0, d.z), 1.8, seconds + 0.04, 0.55, {}, 1.0)
	fx.flush()
	_light(root, d, Color("c8e8ff"), 1.6, 5.0, seconds, 0.35)
	return root


## Hundreds of petals close into one great bud over the caster.
static func windup_celestial_petal(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.15, "BlossomCharge")
	if not root:
		return
	var at := Vector3(0.2, 2.5, 0.5)
	root.add(Meshes.get_mesh("peony"), Meshes.PETAL, Fx.RED, at, Vector3.ONE * 0.75, Vector3(1.2, 0, 0), time * 0.15, time * 0.85 + 0.04,
		{"grow": time * 0.7, "from": 0.1, "fin": 0.02, "fout": 0.02, "curves": {"bloom": [0.0, 0.0, time, 0.3]}, "spin": Vector3(0, 0, 5.0)})
	_glow(root, at, 1.9, EMBER, 0.0, time + 0.1, 0.8, {"grow": time, "from": 0.2})
	var fx := Fx.new(root)
	fx.petal_gather(at, 2.6, 34, Fx.RED, 0.0, time * 0.9, 0.24)
	fx.flush()


static func _fly_blossom(parent: Node3D, from: Vector3, to: Vector3, seconds: float, size: float) -> Node3D:
	var root := _world(parent, from, seconds + 1.5, "BlossomLance")
	if not root:
		return null
	var d := to - from
	var go := {"travel": d, "tw": Vector2(0, seconds), "fin": 0.01, "fout": 0.02}
	root.add(Meshes.get_mesh("peony"), Meshes.PETAL, Fx.RED, Vector3.ZERO, Vector3.ONE * 1.0 * size, _along(d), 0.0, seconds, go.merged({"curves": {"bloom": [0.0, 0.3, seconds, 0.62]}}))
	root.add(K.mesh("light_arrow"), K.SOLID, {"tint": Color("ffd878"), "ember": Color("ffe9a8"), "glow": Color("fff4c8"), "rim": 1.0}, d.normalized() * 1.7, Vector3.ONE * 1.25 * size, _along(-d), 0.0, seconds, go)
	_glow(root, Vector3.ZERO, 2.1 * size, EMBER, 0.0, seconds, 0.85, go)
	for k in 2:
		_ribbon(root, _helix(d, 0.55, 2.0, PI * float(k), 26), 0.3 * size, 0.0, seconds, 0.5, {"prism": 0.0, "c_a": Color("e83252") if k == 0 else Color("ffb62a"), "c_b": Color("ff9ab8") if k == 0 else Color("fff0b0")})
	var cam := root.toward_camera()
	var face := _along(cam + Vector3.UP * 0.4)
	# The great flower opens on the foe, holds a breath and blows away.
	root.add(Meshes.get_mesh("peony"), Meshes.PETAL, Fx.RED, d + cam * 0.5, Vector3.ONE * 2.0 * size, face, seconds, 0.62,
		{"scale_curve": [0.0, 0.35, 0.16, 1.0, 0.42, 1.08, 0.62, 0.0], "fin": 0.01, "fout": 0.02, "curves": {"bloom": [0.0, 0.2, 0.22, 1.0]}})
	root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 2, "p1": 14.0, "p2": 0.3, "gain": 0.75}), d, Vector3.ONE * 3.0 * size, Vector3(-0.4, 0, 0), seconds, 0.6, {"yaw_cam": true, "grow": 0.2, "from": 0.4, "fin": 0.02, "fout": 0.3})
	var fx := Fx.new(root)
	_shed(fx, d, seconds, 14, Fx.RED, 0.26)
	fx.flash(d, 2.6 * size, EMBER, seconds, 0.3)
	fx.bloom_ring(Vector3(d.x, d.y - 1.0, d.z), 3.0, seconds + 0.03, 0.6, {"prism": 0.0, "c_a": Color("ffd25a"), "c_b": Color("f0485a")}, 1.1)
	fx.petal_burst(d, 34, Fx.RED, seconds + 0.02, 9.5, 1.05, 0.3, Vector3.UP, 1.0)
	fx.petal_burst(d, 16, Fx.GILT, seconds + 0.36, 6.0, 0.9, 0.3, Vector3.UP, 1.0)
	fx.sparks(d, 12, GOLD, seconds, 9.0, 0.5, 0.18, Vector3.UP, 1.0)
	fx.flush()
	_light(root, d + Vector3.UP * 0.6, LAMP_GOLD, 2.4, 7.0, seconds, 0.5)
	return root


## Points winding round the line 0 .. [param d].
static func _helix(d: Vector3, radius: float, turns: float, phase: float, n: int) -> Array:
	var y := d.normalized()
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	var z := x.cross(y).normalized()
	var out := []
	for i in n + 1:
		var f := float(i) / float(n)
		var a := phase + TAU * turns * f
		out.append(d * f + (x * cos(a) + z * sin(a)) * radius * sin(clampf(f * 1.15, 0.0, 1.0) * PI))
	return out


## The caster's side of a shot: the tip's flash; the arrow's rainbow hoop.
static func art_petal_bolt(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _on_caster(parent, origin, center, 0.7, "Release_petal_bolt")
	if root:
		var fx := Fx.new(root)
		fx.flash(HAND, 0.8, ROSE, 0.0, 0.2)
		fx.petal_burst(HAND, 5, Fx.PINK, 0.0, 4.0, 0.55, 0.17, Vector3(0, 0.3, 1), 0.7)
		fx.flush()


static func art_rainbow_bolt(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _on_caster(parent, origin, center, 0.9, "Release_rainbow_bolt")
	if root:
		var fx := Fx.new(root)
		fx.bloom_ring(HAND + Vector3(0, 0, 0.3), 1.15, 0.0, 0.4, {}, 1.3, Vector3(0, 0.15, -1))
		fx.bloom_ring(HAND + Vector3(0, 0, 1.0), 0.8, 0.05, 0.38, {}, 1.3, Vector3(0, 0.15, -1))
		fx.flash(HAND, 1.1, AQUA, 0.0, 0.22)
		fx.flush()


static func art_celestial_petal(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _on_caster(parent, origin, center, 1.0, "Release_celestial_petal")
	if root:
		var fx := Fx.new(root)
		fx.flash(HAND + Vector3.UP * 0.5, 1.6, EMBER, 0.0, 0.24)
		fx.petal_wave(Vector3.ZERO, 2.2, 14, Fx.RED, 0.0, 0.6, 0.24)
		fx.bloom_ring(Vector3.ZERO, 2.2, 0.0, 0.45, {"prism": 0.0, "c_a": Color("ffd25a"), "c_b": Color("f0485a")})
		fx.flush()


# ---------------------------------------------------------------------------
# Line 2: umbrella shade > silk curtains > nine-tier ฉัตร
# ---------------------------------------------------------------------------
static func art_umbrella_shade(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 2.0, "Shade")
	if not root:
		return
	_umbrella(root, Vector3.UP * 2.75, 1.35, RED_PAPER, Vector3(0.1, 0, 0), 2.4, 0.0, 1.75,
		{"curves": {"open": [0.0, 0.0, 0.16, 1.14, 0.28, 1.0, 1.5, 1.0, 1.75, 0.3]}, "bob": 0.06})
	_print(root, Vector3.ZERO, 1.6, Color("58b8fa"), Color("ff9ab8"), 0.0, 1.7, 0.2)
	var fx := Fx.new(root)
	fx.bloom_ring(Vector3.UP * 2.3, 2.0, 0.1, 0.45, {"prism": 0.0, "c_a": Color("ffd0de"), "c_b": Color("58b8fa")})
	fx.petal_whirl(1.45, 1.6, 14, Fx.PINK, 0.12, 1.3, 0.2, 3.2, -0.5, Vector2(0.9, 1.0))
	fx.flush()
	root.add(K.mesh("sphere"), K.GLOW, AQUA.merged({"mode": 15, "p1": 2.4, "gain": 0.5}), Vector3.UP * 1.0, Vector3(1.3, 1.5, 1.3), Vector3.ZERO, 0.14, 1.3, {"grow": 0.2, "from": 0.5, "fin": 0.1, "fout": 0.5})


static func art_silken_canopy(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 2.5, "Silk")
	if not root:
		return
	var top := Vector3.UP * 3.05
	_umbrella(root, top, 1.7, LILAC_PAPER, Vector3(0.06, 0, 0), 1.4, 0.0, 2.2,
		{"curves": {"open": [0.0, 0.0, 0.18, 1.12, 0.3, 1.0, 1.95, 1.0, 2.2, 0.35]}})
	# The curtains fall from the hem to the ground, sway, and draw up again.
	root.add(Meshes.get_mesh("curtain"), Meshes.SILK, {"mode": 1, "prism": 0.25, "c_a": Color("9a6cff"), "c_b": Color("ffb0d8"), "gain": 0.95}, Vector3.UP * 0.06, Vector3(1.55, 2.78, 1.55), Vector3.ZERO, 0.16, 2.0,
		{"fin": 0.05, "fout": 0.3, "spin": Vector3(0, 0.5, 0), "curves": {"p1": [0.0, 0.0, 0.42, 1.06, 1.5, 1.06, 2.0, 0.2]}})
	_print(root, Vector3.ZERO, 2.0, Color("9a6cff"), Color("ffb0d8"), 0.0, 2.2, 0.25)
	var fx := Fx.new(root)
	fx.bloom_ring(Vector3.ZERO, 2.4, 0.4, 0.5, {"prism": 0.0, "c_a": Color("ffd878"), "c_b": Color("b48aff")})
	fx.petal_whirl(2.0, 2.4, 20, Fx.VIOLET, 0.2, 1.6, 0.22, 2.6, 0.2, Vector2(0.8, 1.0))
	fx.motes(Vector3.ZERO, 1.6, 10, LILAC, 0.4, 1.3, 1.2)
	fx.flush()


static func art_heavenly_canopy(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 2.9, "Chatr")
	if not root:
		return
	root.add(Meshes.get_mesh("chatr"), Meshes.PAPER, CRYSTAL.merged({"glow": 0.06}), Vector3.UP * 2.25, Vector3.ONE * 0.78, Vector3.ZERO, 0.0, 2.6,
		{"fin": 0.05, "fout": 0.5, "spin": Vector3(0, 0.7, 0), "bob": 0.05, "curves": {"open": [0.0, 0.0, 0.75, 1.0]}})
	root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 2, "p1": 18.0, "p2": 0.55, "gain": 0.13}), _sky(root, 3.1, 0.9), Vector3.ONE * 2.6, Vector3(-0.3, 0, 0), 0.15, 2.3, {"yaw_cam": true, "grow": 0.5, "from": 0.3, "fin": 0.1, "fout": 0.5, "priority": -1})
	root.add(K.mesh("column"), Meshes.SILK, {"mode": 6, "p1": 0.45, "gain": 0.75, "panels": 9.0}, Vector3.ZERO, Vector3(1.25, 3.0, 1.25), Vector3.ZERO, 0.35, 2.0, {"fin": 0.2, "fout": 0.5, "spin": Vector3(0, 0.6, 0)})
	_print(root, Vector3.ZERO, 2.5, Color("ffc24a"), Color("ff9ab8"), 0.0, 2.6, 0.35, 0.6)
	var fx := Fx.new(root)
	for k in 3:
		fx.bloom_ring(Vector3.UP * 0.02 * float(k), 1.6 + 0.6 * float(k), 0.2 + 0.18 * float(k), 0.6, {} if k == 1 else {"prism": 0.0, "c_a": Color("fff0b0"), "c_b": Color("ffc24a")})
	fx.petal_whirl(1.7, 1.0, 22, Fx.GILT, 0.25, 1.7, 0.2, 2.6, 1.3, Vector2(1.0, 0.7))
	fx.motes(Vector3.ZERO, 1.4, 14, GOLD, 0.3, 1.5, 1.4)
	fx.flush()
	_light(root, Vector3.UP * 2.6, LAMP_GOLD, 1.6, 6.0, 0.3, 1.2)


# ---------------------------------------------------------------------------
# Line 3: the spinning umbrella > blossom tempest > vortex of a hundred blossoms
# ---------------------------------------------------------------------------
static func windup_petal_whirl(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	_twirl_up(parent, origin, aim, time, RED_PAPER, 1.0, "WhirlUp")


static func windup_blossom_tempest(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	_twirl_up(parent, origin, aim, time, RED_PAPER, 1.35, "TempestUp")


static func windup_hundred_blossom_vortex(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	_twirl_up(parent, origin, aim, time, LILAC_PAPER, 1.5, "VortexUp")


## The umbrella thrown open over the caster's head, winding up to speed.
static func _twirl_up(parent: Node3D, origin: Vector3, aim: Vector3, time: float, paper: Dictionary, size: float, label: String) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.05, label)
	if root:
		_umbrella(root, Vector3.UP * 2.35, size, paper, Vector3.ZERO, 11.0, 0.0, time + 0.03, {"grow": time, "from": 0.5, "fout": 0.02, "curves": {"open": [0.0, 0.0, time * 0.8, 1.0]}})


static func art_petal_whirl(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var r := float(skill.get("radius", 4.5))
	var root := _world(parent, origin, 1.5, "Whirl")
	if not root:
		return
	_umbrella(root, Vector3.UP * 2.35, 1.0, RED_PAPER, Vector3.ZERO, 17.0, 0.0, 0.85, {"to": Vector3.ONE * 1.5, "fin": 0.01, "fout": 0.2})
	var fx := Fx.new(root)
	fx.petal_wave(Vector3.UP * 0.6, r, 32, Fx.PINK, 0.0, 0.8, 0.46)
	fx.petal_whirl(r * 0.95, 1.5, 52, Fx.PINK, 0.0, 0.95, 0.42, 6.5, 0.1, Vector2(0.3, 1.0))
	fx.bloom_ring(Vector3.ZERO, r, 0.0, 0.55, {"prism": 0.0, "c_a": Color("ffd0de"), "c_b": Color("f0486a")})
	fx.flash(Vector3.UP * 2.2, 1.6, ROSE, 0.0, 0.25)
	fx.flush()


static func art_blossom_tempest(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var r := float(skill.get("radius", 6.0))
	var root := _world(parent, origin, 1.9, "Tempest")
	if not root:
		return
	_umbrella(root, Vector3.UP * 2.35, 1.35, RED_PAPER, Vector3.ZERO, 19.0, 0.0, 1.2, {"to": Vector3.ONE * 1.5, "fin": 0.01, "fout": 0.25})
	# Three bands of silk wind the storm outwards.
	for k in 3:
		_spiral(root, Vector3.UP * (0.15 + 0.1 * float(k)), r * (0.45 + 0.2 * float(k)), 2.6, TAU * float(k) / 3.0, 0.03 * float(k), 0.3, 0.45,
			{"prism": 0.0, "c_a": Color("f0384e"), "c_b": Color("ffb6cc"), "gain": 0.85}, {"spin": Vector3(0, 5.0, 0)})
	var fx := Fx.new(root)
	fx.petal_wave(Vector3.UP * 0.5, r, 30, Fx.RED, 0.0, 0.85, 0.38)
	fx.petal_whirl(r * 0.95, 2.4, 76, Fx.RED, 0.0, 1.2, 0.46, 6.0, 0.5, Vector2(0.3, 1.0))
	fx.petal_whirl(r * 0.6, 2.8, 32, Fx.PINK, 0.1, 1.2, 0.4, 8.0, 0.7, Vector2(0.4, 1.0))
	fx.bloom_ring(Vector3.ZERO, r * 0.7, 0.0, 0.5, {"prism": 0.0, "c_a": Color("ffe0b0"), "c_b": Color("f0384e")})
	fx.bloom_ring(Vector3.ZERO, r, 0.12, 0.6, {"prism": 0.0, "c_a": Color("ffc8d8"), "c_b": Color("e02a4a")})
	fx.flash(Vector3.UP * 2.2, 2.0, EMBER, 0.0, 0.28)
	fx.flush()
	_light(root, Vector3.UP * 1.6, LAMP_ROSE, 1.6, r + 1.0, 0.0, 0.5)


static func art_hundred_blossom_vortex(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var r := float(skill.get("radius", 7.0))
	var root := _world(parent, origin, 2.5, "Vortex")
	if not root:
		return
	_print(root, Vector3.ZERO, r, Color("8a50ff"), Color("ff70b0"), 0.0, 1.9, 0.28, 0.3, 0.9, 1.4)
	_umbrella(root, Vector3.UP * 2.35, 1.5, LILAC_PAPER, Vector3.ZERO, 21.0, 0.0, 1.7, {"travel": Vector3.UP * 1.7, "tw": Vector2(0.0, 0.9), "ease": 2, "to": Vector3.ONE * 1.3, "fin": 0.01, "fout": 0.3})
	for k in 3:
		_spiral(root, Vector3.UP * 0.1, 2.2 + 0.9 * float(k), 4.4, TAU * float(k) / 3.0, 0.04 * float(k), 0.55, 0.65, {"gain": 0.95}, {"spin": Vector3(0, 4.2, 0)})
	var fx := Fx.new(root)
	fx.petal_wave(Vector3.UP * 0.5, r, 32, Fx.VIOLET, 0.0, 0.9, 0.4)
	fx.petal_whirl(r * 0.95, 1.6, 44, Fx.HUES, 0.0, 1.35, 0.36, 4.6, 0.4, Vector2(0.25, 1.0), "sakura")
	fx.petal_whirl(r * 0.5, 2.6, 40, Fx.HUES, 0.08, 1.5, 0.34, 7.0, 1.7, Vector2(1.0, 0.55), "sakura")
	fx.petal_whirl(r * 0.8, 3.2, 50, Fx.VIOLET, 0.05, 1.5, 0.28, 5.5, 1.0, Vector2(0.4, 1.0))
	fx.bloom_ring(Vector3.ZERO, r * 0.7, 0.0, 0.5)
	fx.bloom_ring(Vector3.ZERO, r, 0.14, 0.65)
	fx.flash(Vector3.UP * 2.2, 2.4, LILAC, 0.0, 0.3)
	_dazed(fx, Vector3.UP * 3.0, 0.2)
	fx.flush()
	_light(root, Vector3.UP * 2.0, Color("e0c0ff"), 2.0, r + 2.0, 0.0, 0.7)


# ---------------------------------------------------------------------------
# Line 4: umbrellas that fly from foe to foe and home
# ---------------------------------------------------------------------------
## The links of one cast come in one frame, each from the last foe to the next: gathered
## here, they are flown as one journey (foe 1, 2, ... and back to the hand).
static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var key := "%d|%s" % [parent.get_instance_id(), String(skill.get("id", ""))]
	var chain: Dictionary = _chains.get(key, {})
	if not chain.is_empty() and (chain.points.back() as Vector3).distance_to(from) < 0.05:
		chain.points.append(to)
		return
	chain = {"points": [from, to]}
	_chains[key] = chain
	var parent_ref: WeakRef = weakref(parent)
	VfxBudget.carry(func():
		if _chains.get(key, {}) == chain:
			_chains.erase(key)
		var field := parent_ref.get_ref() as Node3D
		if is_instance_valid(field) and field.is_inside_tree():
			_fly_chain(field, skill, chain.points)).call_deferred()


static func _fly_chain(parent: Node3D, skill: Dictionary, points: Array) -> void:
	var home: Vector3 = points[0]
	var foes: Array = points.slice(1)
	match String(skill.get("id", "")):
		"twin_parasols":
			# Red takes the odd foes, blue the even, their paths crossing.
			var red := []
			var blue := []
			for i in foes.size():
				(red if i % 2 == 0 else blue).append(foes[i])
			if blue.is_empty():
				blue = red.duplicate()
			_flock(parent, home, [_journey(home, red, 0.9, 0.0), _journey(home, blue, -0.9, 0.03)], 1.25, [1.0, 6.0], "Twin")
		"nine_parasols":
			var paths := []
			var hues := []
			var count := 9 if not K.lean() else 5
			for k in count:
				var out := foes[k % foes.size()] as Vector3
				paths.append(_journey(home + _fan_spot(home, foes[0], k, count), [out], 0.8 * (float(k % 2) * 2.0 - 1.0), 0.02 * float(k) + (0.1 if k >= foes.size() else 0.0), home))
				hues.append(float(k + 1) if count == 9 else float(k * 2 + 1))
			_flock(parent, home, paths, 1.0, hues, "Nine")
		_:
			_flock(parent, home, [_journey(home, foes, 0.7, 0.0)], 1.45, [1.0], "Flying")


## One umbrella's journey: {t: times, p: places, hits: how many of them are foes}.
static func _journey(home: Vector3, foes: Array, bulge: float, start: float, back := Vector3.INF) -> Dictionary:
	var end := home if back == Vector3.INF else back
	var times := [start]
	var places := [home]
	var hits := []
	var clock := start
	var last := home
	for i in foes.size():
		var foe: Vector3 = foes[i] + Vector3.UP * 0.25
		var d := last.distance_to(foe)
		var hop := clampf(d / 24.0, 0.1, 0.32) if i == 0 else clampf(d / 22.0, 0.11, 0.17)
		var side := (foe - last).cross(Vector3.UP).normalized() * bulge * (1.0 if i % 2 == 0 else -1.0) * minf(d * 0.2, 1.0)
		times.append(clock + hop * 0.5)
		places.append(last.lerp(foe, 0.5) + side + Vector3.UP * 0.3)
		clock += hop
		times.append(clock)
		places.append(foe)
		hits.append([clock, foe])
		last = foe
	var way := clampf(last.distance_to(end) / 22.0, 0.18, 0.42)
	var wide := (end - last).cross(Vector3.UP).normalized() * bulge * 1.4
	times.append(clock + way * 0.45)
	places.append(last.lerp(end, 0.4) + wide + Vector3.UP * 0.9)
	times.append(clock + way)
	places.append(end + Vector3.UP * 0.2)
	return {"t": times, "p": places, "hits": hits, "end": clock + way}


static func _place(journey: Dictionary, t: float) -> Vector3:
	var times: Array = journey.t
	var p: Array = journey.p
	var n := times.size()
	if t <= float(times[0]):
		return p[0]
	for i in range(1, n):
		if t <= float(times[i]):
			var f := (t - float(times[i - 1])) / maxf(float(times[i]) - float(times[i - 1]), 0.001)
			return (p[i - 1] as Vector3).cubic_interpolate(p[i], p[maxi(i - 2, 0)], p[mini(i + 1, n - 1)], f)
	return p[n - 1]


## Umbrellas flying their journeys as one MultiMesh, a silk trail each in one mesh, and a
## flower where each of them strikes.
static func _flock(parent: Node3D, home: Vector3, journeys: Array, size: float, hues: Array, label: String) -> void:
	var total := 0.0
	for j in journeys:
		total = maxf(total, float(j.end))
	var root := _world(parent, home, total + 0.9, label)
	if not root:
		return
	var xforms := []
	var customs := []
	for i in journeys.size():
		xforms.append(Transform3D(Basis.from_scale(Vector3.ONE * size), (journeys[i].p[0] as Vector3) - home))
		customs.append(Color(0, 0, 20.0 if i % 2 == 0 else -20.0, hues[i]))
	var node := root.swarm(Meshes.get_mesh("parasol" if journeys.size() < 3 else "parasol_lite"), Meshes.PAPER, {"glow": 0.35, "rim": 0.8}, xforms, customs, 0.0, total + 0.02, {"fin": 0.02, "fout": 0.06})
	if node:
		var multi := node.multimesh
		var lean := Vector3.UP + root.toward_camera() * 0.75
		var move := func(t: float) -> void:
			for i in journeys.size():
				var at := _place(journeys[i], t)
				var ahead := _place(journeys[i], t + 0.03) - at
				var up := (lean + ahead.normalized() * 0.4).normalized() if ahead.length_squared() > 0.0001 else lean.normalized()
				var x := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
				var gone := clampf((t - float(journeys[i].end)) / 0.14 + 0.85, 0.0, 1.0)
				multi.set_instance_transform(i, Transform3D(Basis(x, up, x.cross(up)).scaled(Vector3.ONE * size * maxf(1.0 - gone, 0.001)), at - home))
		root.create_tween().tween_method(move, 0.0, total, total)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const PAINT := [Color("ff5a70"), Color("ff9440"), Color("ffd04a"), Color("86dc6a"), Color("3ed8c4"), Color("5ab8ff"), Color("7a7aff"), Color("b87aff"), Color("ff8abc")]
	for i in journeys.size():
		var points := []
		for s in 25 if journeys.size() > 2 else 41:
			points.append(_place(journeys[i], total * float(s) / (24.0 if journeys.size() > 2 else 40.0)) - home)
		Meshes.add_strip(st, points, size * 0.42, Vector3.ZERO, PAINT[clampi(int(hues[i]) - 1, 0, 8)], _eye(root))
	var life := total + 0.4
	root.add(st.commit(), Meshes.SILK, {"mode": 0, "prism": 0.0, "c_a": Color.WHITE, "c_b": Color.WHITE, "p1": total / life, "life": life, "gain": 0.8}, Vector3.ZERO, Vector3.ONE, Vector3.ZERO, 0.0, life, {"fin": 0.01, "fout": 0.08})
	var cam := root.toward_camera()
	var fx := Fx.new(root)
	for i in journeys.size():
		var look: Dictionary = Fx.PINK if journeys.size() == 1 else (Fx.RED if i == 0 else Fx.SKY) if journeys.size() == 2 else Fx.HUES
		for hit in journeys[i].hits:
			var at: Vector3 = (hit[1] as Vector3) - home
			fx.flower(at + cam * 0.45, 0.55, look, hit[0], 0.4, cam + Vector3.UP * 0.5)
			fx.petal_burst(at, 7 if journeys.size() < 3 else 5, look, hit[0], 6.0, 0.65, 0.2, Vector3.UP, 1.0)
			fx.flash(at, 1.0, ROSE if journeys.size() == 1 else GOLD, hit[0], 0.2)
		if journeys.size() < 3:
			fx.flash((journeys[i].p.back() as Vector3) - home, 0.8, ROSE, journeys[i].end, 0.2)
	fx.flush()


## The nine umbrellas' places behind the caster, an open fan like a peacock's tail.
static func _fan_spot(home: Vector3, aim: Vector3, k: int, count: int) -> Vector3:
	var d := aim - home
	d.y = 0.0
	var z := d.normalized() if d.length() > 0.05 else Vector3(0, 0, 1)
	var x := Vector3.UP.cross(z)
	var a := lerpf(-1.75, 1.75, float(k) / float(maxi(count - 1, 1)))
	return x * sin(a) * 1.75 + Vector3.UP * (0.45 + cos(a) * 1.55) - z * 0.75


static func windup_twin_parasols(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.05, "TwinUp")
	if not root:
		return
	for s in [1.0, -1.0]:
		_umbrella(root, Vector3(1.0 * s, 1.7, 0.2), 0.78, RED_PAPER if s > 0.0 else SKY_PAPER, Vector3(0.3, 0, -0.35 * s), 13.0 * s, 0.0, time + 0.03,
			{"travel": Vector3(-0.8 * s, -0.1, 0.35), "tw": Vector2(time * 0.5, time), "ease": 1, "fout": 0.02, "grow": time * 0.5, "from": 0.2, "curves": {"open": [0.0, 0.0, time * 0.55, 1.0]}})


static func windup_nine_parasols(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var root := _world(parent, origin, time + 0.05, "NineUp")
	if not root:
		return
	var home := origin + Vector3.UP * HAND.y
	var back := origin - aim
	back.y = 0.0
	back = back.normalized() if back.length() > 0.05 else Vector3(0, 0, -1)
	var xforms := []
	var customs := []
	var count := 9 if not K.lean() else 5
	for k in count:
		var spot := _fan_spot(home, aim + Vector3.UP * HAND.y, k, count)
		var up := (spot.normalized() * 0.8 + back * 0.75).normalized()
		var x := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
		xforms.append(Transform3D(Basis(x, up, x.cross(up)).scaled(Vector3.ONE * 0.62), spot))
		customs.append(Color(time * 0.05 * float(k), 0, 5.0 if k % 2 == 0 else -5.0, float(k + 1) if count == 9 else float(k * 2 + 1)))
	root.swarm(Meshes.get_mesh("parasol_lite"), Meshes.PAPER, {"glow": 0.3, "rim": 0.8}, xforms, customs, 0.0, time + 0.03,
		{"at": Vector3.UP * HAND.y, "fin": 0.02, "fout": 0.02, "grow": time * 0.6, "from": 0.3, "curves": {"open": [0.0, 0.0, time * 0.7, 1.0]}})


# ---------------------------------------------------------------------------
# Line 5: petal rain > rain of stars and petals
# ---------------------------------------------------------------------------
## The umbrella thrown up from the hand to [param top] over the target, opening there and
## turning over the rain until [param stay] after the release.
static func _throw_up(parent: Node3D, origin: Vector3, aim: Vector3, time: float, stay: float, up: float, size: float, paper: Dictionary, label: String) -> K:
	var root := _world(parent, Vector3(aim.x, origin.y, aim.z), time + stay, label)
	if not root:
		return null
	var top := _sky(root, up, 0.6)
	var dir := aim - origin
	dir.y = 0.0
	var hand := origin + Vector3.UP * HAND.y + (dir.normalized() if dir.length() > 0.05 else Vector3(0, 0, 1)) * HAND.z - root.global_position
	var rise := time * 0.62
	_umbrella(root, hand, size, paper, Vector3(0.12, 0, 0), 5.0, 0.0, time + stay,
		{"travel": top - hand, "tw": Vector2(0.0, rise), "ease": 2, "lob": 0.8, "grow": rise, "from": 0.35, "fout": 0.35, "curves": {"open": [0.0, 0.05, rise * 0.8, 0.1, time, 1.12, time + 0.12, 1.0]}}, {"glow": 0.25})
	return root


static func windup_petal_rain(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var r := float(skill.get("radius", 5.0))
	var root := _throw_up(parent, origin, aim, time, 1.1, 3.95, 1.8, PINK_PAPER, "RainUp")
	if not root:
		return
	_print(root, Vector3.ZERO, r, Color("ff5a88"), Color("ff9cba"), time * 0.4, time * 0.6 + 0.9, time * 0.5, 0.0, 0.8)
	var fx := Fx.new(root)
	fx.petal_rain(Vector3.ZERO, r * 0.95, 30, Fx.PINK, maxf(time - 0.42, 0.0), 0.3, 4.4, 0.4, 0.8, 0.48)
	fx.flush()


static func art_petal_rain(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, landing: float) -> void:
	var r := float(skill.get("radius", 5.0))
	var root := _world(parent, center, landing + 1.8, "PetalRain")
	if not root:
		return
	var fx := Fx.new(root)
	fx.bloom_ring(Vector3.ZERO, r, landing, 0.6, {"prism": 0.0, "c_a": Color("ffe0ea"), "c_b": Color("ff6a94")})
	fx.petal_rain(Vector3.ZERO, r * 0.95, 72, Fx.PINK, landing, 0.65, 4.4, 0.42, 0.75, 0.5)
	var n := fx.n_of(9, 4)
	for k in n:
		fx.flower(K.scatter(k, n, r * 0.85, 1.0) + Vector3.UP * 0.08, 0.75, Fx.PINK, landing + 0.05 * float(k), 0.9)
	fx.rain(Vector3.ZERO, r * 0.9, 14, ROSE, landing, 0.55, 4.0, 0.06)
	fx.flush()


static func windup_star_petal_rain(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var r := float(skill.get("radius", 7.5))
	var root := _throw_up(parent, origin, aim, time, 1.3, 4.25, 2.6, LILAC_PAPER, "StarRainUp")
	if not root:
		return
	_print(root, Vector3.ZERO, r, Color("7a40f0"), Color("b070ff"), time * 0.35, time * 0.65 + 1.1, time * 0.5, 0.12, 0.95)
	_glow(root, _sky(root, 4.0, 1.2), 3.8, GOLD, time * 0.6, time * 0.4 + 1.0, 0.4, {"grow": 0.3, "from": 0.3})
	var fx := Fx.new(root)
	fx.petal_rain(Vector3.ZERO, r * 0.95, 30, Fx.VIOLET, maxf(time - 0.42, 0.0), 0.3, 5.0, 0.4, 0.8, 0.36)
	fx.flush()


static func art_star_petal_rain(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, landing: float) -> void:
	var r := float(skill.get("radius", 7.5))
	var root := _world(parent, center, landing + 2.2, "StarRain")
	if not root:
		return
	var fx := Fx.new(root)
	var n := fx.n_of(15, 7)
	for k in n:
		# A golden blossom-star falls on its own streak, blooms and rings where it lands.
		var spot := K.scatter(k, n, r * 0.88, 4.0) + Vector3.UP * 0.1
		var t := landing + (0.0 if k < 5 else 0.07 * float(k - 4))
		fx.tracer(spot + Vector3(-1.3, 6.0, 0.0), spot, 0.42, GOLD, maxf(t - 0.12, 0.0), 0.05, 0.22, 1.2)
		fx.flash(spot + Vector3.UP * 0.35, 1.3, GOLD, t + 0.04, 0.3)
		fx.flower(spot, 1.1, Fx.GILT, t + 0.05, 0.9, Vector3.UP, "blossom")
		fx.ring(spot, 1.3, GOLD, t + 0.05, 0.4)
	fx.petal_rain(Vector3.ZERO, r * 0.95, 90, Fx.VIOLET, landing, 0.8, 5.0, 0.45, 0.8, 0.5)
	fx.petal_burst(Vector3.UP * 0.3, 20, Fx.GILT, landing, 9.0, 0.9, 0.28, Vector3.UP, 1.0)
	fx.bloom_ring(Vector3.ZERO, r, landing, 0.7)
	_dazed(fx, Vector3.UP * 2.3, landing + 0.2)
	fx.flush()
	_light(root, Vector3.UP * 2.0, LAMP_GOLD, 1.8, r + 1.0, landing, 0.7)


# ---------------------------------------------------------------------------
# Line 6: rain dance > rainbow waltz > the dance above the clouds
# ---------------------------------------------------------------------------
static func art_rain_dance(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 2.1, "RainDance")
	if not root:
		return
	_umbrella(root, Vector3.UP * 2.7, 1.05, SKY_PAPER, Vector3(0.22, 0, 0.16), 8.0, 0.0, 1.6, {"spin": Vector3(0, 3.0, 0), "curves": {"open": [0.0, 0.2, 0.16, 1.1, 0.26, 1.0]}, "bob": 0.08})
	_print(root, Vector3.ZERO, 1.9, Color("4ab0f8"), Color("a8e4ff"), 0.0, 1.7, 0.22)
	var fx := Fx.new(root)
	fx.rain(Vector3.ZERO, 2.0, 26, AQUA, 0.0, 1.0, 3.8, 0.06)
	fx.petal_whirl(1.5, 1.8, 12, Fx.SKY, 0.1, 1.3, 0.2, 4.5, 0.5, Vector2(0.6, 1.0))
	fx.ring(Vector3.ZERO, 2.2, AQUA, 0.1, 0.7)
	fx.motes(Vector3.ZERO, 1.1, 10, AQUA, 0.5, 1.1, 2.0)
	fx.flush()


static func art_rainbow_waltz(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 2.4, "Waltz")
	if not root:
		return
	_umbrella(root, Vector3.UP * 2.9, 1.2, PINK_PAPER, Vector3(0.18, 0, 0.12), 7.0, 0.0, 1.95, {"spin": Vector3(0, 2.6, 0), "curves": {"open": [0.0, 0.2, 0.16, 1.1, 0.26, 1.0]}, "bob": 0.08}, {"glow": 0.2})
	# Two rainbows wind up round the dancer to the umbrella.
	for k in 2:
		_spiral(root, Vector3.UP * 0.1, 1.35, 2.7, PI * float(k), 0.05, 0.6, 0.95, {}, {"spin": Vector3(0, 2.2, 0)})
	_print(root, Vector3.ZERO, 2.2, Color("ff8ab0"), Color("ffd0de"), 0.0, 2.0, 0.25, 0.7)
	var fx := Fx.new(root)
	fx.bloom_ring(Vector3.ZERO, 2.6, 0.05, 0.6)
	fx.petal_whirl(1.7, 2.0, 24, Fx.HUES, 0.1, 1.6, 0.22, 3.6, 0.6, Vector2(0.6, 1.0))
	fx.sparks(Vector3.UP * 2.6, 8, GOLD, 0.55, 4.0, 0.6, 0.18, Vector3.UP, 1.0)
	fx.flush()


static func art_sky_dancer(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 2.9, "SkyDancer")
	if not root:
		return
	var cam := root.toward_camera()
	# Sun and rainbow behind her, a sea of cloud at her feet, three umbrellas in the round.
	root.add(K.mesh("quad"), Meshes.SILK, {"mode": 4, "p1": 0.28}, -cam * 1.3 + Vector3.UP * 0.7, Vector3.ONE * 3.5, Vector3.ZERO, 0.0, 2.4, {"yaw_cam": true, "fin": 0.02, "fout": 0.5, "priority": -1})
	root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 2, "p1": 16.0, "p2": 0.45, "gain": 0.32}), -cam * 1.0 + Vector3.UP * 1.7, Vector3.ONE * 2.6, Vector3(-0.3, 0, 0), 0.05, 2.2, {"yaw_cam": true, "grow": 0.35, "from": 0.3, "fin": 0.1, "fout": 0.5, "priority": -1})
	var xforms := []
	var customs := []
	for k in 3:
		var a := TAU * float(k) / 3.0
		xforms.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * 0.6) * Basis(Vector3.RIGHT, 0.4), Vector3(sin(a), 0, cos(a)) * 1.75))
		customs.append(Color(0.06 * float(k), 0, 9.0, [1.0, 3.0, 6.0][k]))
	root.swarm(Meshes.get_mesh("parasol"), Meshes.PAPER, {"glow": 0.25, "rim": 0.7}, xforms, customs, 0.0, 2.3, {"at": Vector3.UP * 2.0, "spin": Vector3(0, 2.6, 0), "bob": 0.12, "fin": 0.05, "fout": 0.35, "grow": 0.35, "from": 0.3, "curves": {"open": [0.0, 0.0, 0.35, 1.0]}})
	_spiral(root, Vector3.UP * 0.4, 1.15, 2.6, 0.0, 0.1, 0.6, 1.0, {"prism": 0.0, "c_a": Color("ffb62a"), "c_b": Color("fff0b0")}, {"spin": Vector3(0, 2.0, 0)})
	var fx := Fx.new(root)
	fx.clouds(Vector3.UP * 0.35, 1.75, 20, 0.0, 2.2, 0.85, 0.35)
	fx.petal_whirl(1.9, 2.4, 26, Fx.GILT, 0.1, 1.9, 0.22, 3.0, 0.7, Vector2(0.6, 1.0))
	fx.motes(Vector3.ZERO, 1.5, 10, GOLD, 0.3, 1.6, 1.5)
	fx.flush()
	_light(root, Vector3.UP * 2.2, LAMP_GOLD, 1.3, 6.0, 0.1, 1.2)


# ---------------------------------------------------------------------------
# Line 8: the great umbrella dropped from the sky > the sky itself an umbrella
# ---------------------------------------------------------------------------
static func windup_grand_parasol(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var r := float(skill.get("radius", 7.0))
	var root := _world(parent, Vector3(aim.x, origin.y, aim.z), time + 1.15, "GrandFall")
	if not root:
		return
	var rest := Vector3.UP * r * 0.155
	var from := Vector3.UP * 13.0
	_print(root, Vector3.ZERO, r, Color("f0485a"), Color("ff9ab8"), 0.0, time + 0.9, time * 0.8, 0.0, 0.9, 0.5)
	# It falls half shut, throws itself open over the pack and lands on its hem at the
	# release; then the paper turns to light so the foes under it stay in sight.
	_umbrella(root, from, r * 0.99, RED_PAPER, Vector3.ZERO, 1.2, 0.0, time + 1.05,
		{"travel": rest - from, "tw": Vector2(0.0, time), "ease": 1, "fin": 0.02, "fout": 0.45,
		"curves": {"open": [0.0, 0.15, time * 0.45, 0.35, time * 0.9, 1.06, time + 0.1, 0.94, time + 0.25, 1.0], "alpha": [0.0, 1.0, time * 0.9, 0.95, time + 0.16, 0.5, time + 1.0, 0.4], "glow": [0.0, 0.1, time, 0.5]}})
	var fx := Fx.new(root)
	fx.petal_rain(Vector3.ZERO, r * 0.95, 20, Fx.RED, time * 0.4, time * 0.4, 7.0, 0.4, 0.7, 0.4)
	fx.flush()


static func art_grand_parasol(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, landing: float) -> void:
	var r := float(skill.get("radius", 7.0))
	var root := _world(parent, center, landing + 1.7, "GrandLand")
	if not root:
		return
	var fx := Fx.new(root)
	fx.bloom_ring(Vector3.ZERO, r, landing, 0.6, {"prism": 0.0, "c_a": Color("fff0c0"), "c_b": Color("f0384e")}, 1.4)
	fx.bloom_ring(Vector3.ZERO, r * 0.7, landing + 0.1, 0.6, {"prism": 0.0, "c_a": Color("ffd0de"), "c_b": Color("ff6a94")})
	# Dust of petals driven out from under the hem all round.
	fx.petal_wave(Vector3.UP * 0.2, r, 40, Fx.RED, landing, 0.85, 0.42)
	fx.petal_burst(Vector3.UP * r * 0.42, 34, Fx.PINK, landing + 0.05, 10.0, 1.2, 0.34, Vector3.UP, 1.0)
	fx.petal_rain(Vector3.ZERO, r * 0.95, 34, Fx.PINK, landing + 0.3, 0.5, 4.0, 0.5, 0.5, 0.34)
	fx.clouds(Vector3.UP * 0.2, r * 0.8, 14, landing, 0.7, 1.0, 4.0)
	fx.flash(Vector3.UP * r * 0.35, 3.4, EMBER, landing, 0.3)
	_dazed(fx, Vector3.UP * 2.3, landing + 0.2)
	fx.flush()
	_light(root, Vector3.UP * 2.0, LAMP_ROSE, 2.2, r + 2.0, landing, 0.6)


static func windup_blossom_heaven(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var r := float(skill.get("radius", 10.0))
	var root := _world(parent, Vector3(aim.x, origin.y, aim.z), time + 1.9, "HeavenOpen")
	if not root:
		return
	# The sky opens like an umbrella: a canopy wider than the view behind the field, seen
	# from under it, unfolding over the wind-up and turning slowly.
	var cam := root.toward_camera()
	var axis := (-cam * 0.86 + Vector3.UP * 0.5).normalized()
	_umbrella(root, -cam * (r * 1.0) + Vector3.UP * r * 0.34, r * 2.2, {"canopy_a": Color("ff86a8"), "canopy_b": Color("f0485a"), "flower": Color("fffafc"), "rim_light": Color("ffe8b0")}, _along(axis), 0.28, 0.0, time + 1.85,
		{"fin": 0.12, "fout": 0.7, "grow": time * 0.9, "from": 0.5, "priority": -2, "curves": {"open": [0.0, 0.05, time * 0.85, 1.05, time, 1.0], "alpha": [0.0, 0.5, time, 0.86], "glow": [0.0, 0.2, time * 0.9, 0.3, time, 1.0, time + 0.5, 0.45]}}, {}, "canopy")
	_print(root, Vector3.ZERO, r, Color("ff5a90"), Color("ff86b4"), time * 0.15, time * 0.85 + 1.6, time * 0.75, 0.22, 0.95, 0.28)
	var fx := Fx.new(root)
	fx.petal_rain(Vector3.ZERO, r * 0.95, 36, Fx.HUES, time * 0.35, time * 0.5, 7.0, 0.5, 0.8, 0.38)
	fx.flush()


static func art_blossom_heaven(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, landing: float) -> void:
	var r := float(skill.get("radius", 10.0))
	var root := _world(parent, center, landing + 2.8, "Heaven")
	if not root:
		return
	# Rainbow light through the paper, a cloudburst of petals, and flowers opening
	# wherever they fall, the greatest where the skill was aimed.
	root.add(K.mesh("column"), Meshes.SILK, {"mode": 6, "p1": 0.5, "gain": 0.4, "panels": 14.0}, Vector3.ZERO, Vector3(r * 0.92, 8.0, r * 0.92), Vector3.ZERO, landing, 1.5, {"fin": 0.05, "fout": 0.7, "spin": Vector3(0, 0.35, 0)})
	var blooms := []
	var customs := []
	var n := 7 if not K.lean() else 4
	for k in n:
		var a := TAU * float(k) / float(n - 1)
		var spot := Vector3.ZERO if k == 0 else Vector3(sin(a), 0, cos(a)) * r * 0.62
		blooms.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (2.3 if k == 0 else 1.35)), spot + Vector3.UP * 0.1))
		customs.append(Color(0, 0.0 if k % 2 == 0 else 0.07, 0, 0))
	root.swarm(Meshes.get_mesh("peony"), Meshes.PETAL, Fx.PINK.merged({"life": 3.0}), blooms, customs, landing, 1.9, {"fin": 0.12, "fout": 0.35, "curves": {"bloom": [0.0, 0.0, 0.35, 1.0]}})
	var fx := Fx.new(root)
	fx.petal_rain(Vector3.ZERO, r * 0.96, 130, Fx.HUES, landing, 1.0, 7.0, 0.45, 0.9, 0.52)
	fx.petal_rain(Vector3.ZERO, r * 0.9, 30, Fx.PINK, landing, 0.8, 7.0, 0.55, 1.0, 0.75, "sakura")
	fx.petal_wave(Vector3.UP * 0.3, r, 44, Fx.PINK, landing, 0.95, 0.46)
	fx.bloom_ring(Vector3.ZERO, r, landing, 0.75, {}, 1.3)
	fx.bloom_ring(Vector3.ZERO, r * 0.65, landing + 0.12, 0.7, {"prism": 0.0, "c_a": Color("fff4c8"), "c_b": Color("ffc24a")})
	fx.flash(Vector3.UP * 1.4, 4.2, GOLD, landing, 0.35)
	var m := fx.n_of(12, 5)
	for k in m:
		var spot := K.scatter(k, m, r * 0.85, 6.0)
		fx.tracer(spot + Vector3(-1.0, 7.5, 0), spot, 0.5, [ROSE, GOLD, AQUA, LILAC][k % 4], landing + 0.06 * float(k), 0.05, 0.25, 1.0)
	_dazed(fx, Vector3.UP * 2.4, landing + 0.25)
	fx.flush()
	_light(root, Vector3.UP * 3.0, LAMP_GOLD, 2.6, r + 3.0, landing, 0.9)
