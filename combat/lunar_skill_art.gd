class_name LunarSkillArt
extends RefCounted

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Fx := preload("res://combat/lunar_art/moon_fx.gd")
const Meshes := preload("res://combat/lunar_art/moon_meshes.gd")
const FULL := 0
const NEW := 1
const BOTH := 2

const LIGHT := [
	{"c_core": Color("f4f8ff"), "c_mid": Color("8fb4ff"), "c_edge": Color("3a5ab8")},
	{"c_core": Color("f2eaff"), "c_mid": Color("a07aff"), "c_edge": Color("3a1a80")},
	{"c_core": Color("fffbe8"), "c_mid": Color("c0a8ff"), "c_edge": Color("6a4a2a")},
]

const DEEP := [
	{"c_core": Color("c8dcff"), "c_mid": Color("4a7aff"), "c_edge": Color("10287a")},
	{"c_core": Color("d8c4ff"), "c_mid": Color("7a3aff"), "c_edge": Color("1a0650")},
	{"c_core": Color("ffeec0"), "c_mid": Color("9a6aff"), "c_edge": Color("2a1060")},
]

const ACCENT := [
	{"c_core": Color("fffbe6"), "c_mid": Color("ffe39a"), "c_edge": Color("9a6a2a")},
	{"c_core": Color("ffe8ff"), "c_mid": Color("e06aff"), "c_edge": Color("4a0a5a")},
	{"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("8a4a1a")},
]

const BLADE := [
	{"glow": Color("9cc0ff"), "rim": 0.8, "shadow": Color("3a5ab8"), "tint": Color("e8f0ff"), "ember": Color("ffffff")},
	{"glow": Color("c8a0ff"), "rim": 1.2, "shadow": Color("1a0a40"), "tint": Color("6a4ac0"), "ember": Color("eadfff")},
	{"glow": Color("ffd86a"), "rim": 1.0, "shadow": Color("3a3070"), "tint": Color("ece6ff"), "ember": Color("fff6dc")},
]

const MOON := [
	{"glow": Color("c8dcff"), "rim": 0.9, "shadow": Color("6a7ab8"), "tint": Color("ffffff"), "ember": Color("f4f8ff")},
	{"glow": Color("b48aff"), "rim": 1.8, "shadow": Color("06030f"), "tint": Color("2a1f4a"), "ember": Color("3a2a6a")},
	{"glow": Color("ffd86a"), "rim": 1.3, "shadow": Color("6a5aa8"), "tint": Color("fff6e8"), "ember": Color("ece4ff")},
]

const DARK_MOON := [
	{"glow": Color("b8d0ff"), "rim": 1.8, "shadow": Color("04030c"), "tint": Color("241a44"), "ember": Color("2e2458")},
	{"glow": Color("c08aff"), "rim": 2.0, "shadow": Color("04030c"), "tint": Color("1e1438"), "ember": Color("2a1a52")},
	{"glow": Color("ffd86a"), "rim": 1.9, "shadow": Color("04030c"), "tint": Color("241a44"), "ember": Color("2e2458")},
]

const FEATHER := [
	{"glow": Color("c8dcff"), "rim": 0.7, "shadow": Color("6a7ab8"), "tint": Color("ffffff"), "ember": Color("eef4ff")},
	{"glow": Color("c8a8ff"), "rim": 0.9, "shadow": Color("3a2a7a"), "tint": Color("ece4ff"), "ember": Color("dccfff")},
	{"glow": Color("ffe39a"), "rim": 0.8, "shadow": Color("5a4a8a"), "tint": Color("fffaf0"), "ember": Color("fff2c8")},
]

const MOTH := [
	{"glow": Color("b8d4ff"), "rim": 0.9, "shadow": Color("4a6ab8"), "tint": Color("ffffff"), "ember": Color("f0f6ff"), "flap": 0.9, "flap_rate": 16.0},
	{"glow": Color("d0a8ff"), "rim": 1.1, "shadow": Color("2a1460"), "tint": Color("d8c8ff"), "ember": Color("c8b0ff"), "flap": 0.9, "flap_rate": 16.0},
	{"glow": Color("ffe39a"), "rim": 1.0, "shadow": Color("4a3a80"), "tint": Color("fff8ec"), "ember": Color("f0e6ff"), "flap": 0.9, "flap_rate": 16.0},
]

const GODDESS := [
	{"glow": Color("c8dcff"), "rim": 0.9, "shadow": Color("4a5ab8"), "tint": Color("d8e4ff"), "ember": Color("8fb0ff"), "flap": 0.25, "flap_rate": 2.5},
	{"glow": Color("d0b0ff"), "rim": 1.0, "shadow": Color("2a1460"), "tint": Color("d8c8ff"), "ember": Color("a07aff"), "flap": 0.25, "flap_rate": 2.5},
	{"glow": Color("ffe39a"), "rim": 0.9, "shadow": Color("4a3a80"), "tint": Color("fff4e0"), "ember": Color("c0a8ff"), "flap": 0.25, "flap_rate": 2.5},
]

const SHADE := {"c_core": Color("2a2460"), "c_mid": Color("161040"), "c_edge": Color("0a0820")}
const NIGHT_SKY := [
	{"c_core": Color("e8f0ff"), "c_mid": Color("4a5ab8"), "c_edge": Color("0e1440")},
	{"c_core": Color("f0e0ff"), "c_mid": Color("6a3ab8"), "c_edge": Color("120830")},
	{"c_core": Color("fff4d8"), "c_mid": Color("5a4aa8"), "c_edge": Color("140c38")},
]

const LAMP := [Color("c8dcff"), Color("b08aff"), Color("ffe8b8")]

const HAND_Y := 1.3
const HAND_AHEAD := 0.55

const STAR_HEADROOM := [30, 16, 30]

const STARS := ["thousand_crescents", "triple_moon_beam", "moonveil_aegis", "sea_of_stars"]

static var _link_frame := -1
static var _link_index := 0
static var _arts := {}

static var _throws := 0


## True while a regular skill (or a basic attack) builds its pieces: its light cards wear the
## painted toon face instead of adding up over the field. Star and god art keep the light.
static var _toon := false


static func _lit() -> Shader:
	return Fx.TOON if _toon else K.GLOW


static func _fx(root: K) -> Fx:
	var fx := Fx.new(root)
	fx.toon = _toon
	return fx


static func owns(skill: Dictionary) -> bool:
	return not skill.is_empty() and _family(skill) == "lunar"


static func owns_line(skill: Dictionary) -> bool:
	return owns(skill) and not skill.has("star")


static func owns_star(skill: Dictionary) -> bool:
	return owns(skill) and skill.has("star") and String(skill.get("id", "")) in STARS


static func _family(skill: Dictionary) -> String:
	if String(skill.get("class", "")) == "lunar":
		return "lunar"
	var id := String(skill.get("id", ""))
	if id in ["moon_goddess_descent", "lunar_eclipse_stasis", "twin_moon_blessing"] or id in STARS:
		return "lunar"
	return SkillShow.family_of(skill)


static func side_of(skill: Dictionary) -> int:
	return clampi(int(skill.get("moon_side", FULL)), FULL, BOTH)


## The crescents and moths of the painted skills, a shade deeper than the star art's: pale
## silver would vanish over a sunlit field.
const PAINTED_BLADE := [Color("a9c4ff"), Color("6a4ac0"), Color("d8c8ff")]
const PAINTED_MOTH := [Color("9dbcff"), Color("a884ff"), Color("ffdf9a")]


static func pal(side: int) -> Dictionary:
	var s := clampi(side, FULL, BOTH)
	if _toon:
		return _pal(s, (BLADE[s] as Dictionary).merged({"tint": PAINTED_BLADE[s]}, true), (MOTH[s] as Dictionary).merged({"tint": PAINTED_MOTH[s], "shadow": (MOTH[s].shadow as Color).darkened(0.25)}, true))
	return _pal(s, BLADE[s], MOTH[s])


static func _pal(s: int, blade: Dictionary, moth: Dictionary) -> Dictionary:
	return {"side": s, "light": LIGHT[s], "deep": DEEP[s], "accent": ACCENT[s], "blade": blade, "moon": MOON[s],
		"dark": DARK_MOON[s], "feather": FEATHER[s], "moth": moth, "goddess": GODDESS[s], "sky": NIGHT_SKY[s], "lamp": LAMP[s]}


static func has_art(fn: String) -> bool:
	if _arts.is_empty():
		for m in (LunarSkillArt as Script).get_script_method_list():
			_arts[String(m.name)] = true
	return _arts.has(fn)


static func _root(parent: Node3D, at: Vector3, source: Vector3, seconds: float, label: String) -> K:
	return K.open(parent, at, seconds, "Lunar_" + label, source)


static func _world(parent: Node3D, at: Vector3, seconds: float, label: String) -> K:
	var root := K.open(parent, at, seconds, "Lunar_" + label, at)
	if root:
		root.rotation = Vector3.ZERO
	return root


static func _on_caster(parent: Node3D, origin: Vector3, aim: Vector3, seconds: float, label: String) -> K:
	var d := aim - origin
	d.y = 0.0
	return _root(parent, origin, origin - (d if d.length() > 0.05 else Vector3(0, 0, 1)), seconds, label)


static func _forward(origin: Vector3, center: Vector3) -> Vector3:
	var d := center - origin
	d.y = 0.0
	return d.normalized() if d.length() > 0.3 else Vector3(0, 0, 1)


static func _facing(direction: Vector3) -> Vector3:
	var z := direction.normalized()
	var ref := Vector3.UP if absf(z.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var x := ref.cross(z).normalized()
	var y := z.cross(x).normalized()
	return Basis(x, y, z).get_euler()


static func _sigil(root: K, at: Vector3, radius: float, p: Dictionary, start: float, seconds: float, phases := 8, spin := 0.45, shade := 0.55) -> void:
	if shade > 0.0:
		root.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "p1": 0.7, "gain": shade}), at + Vector3.UP * 0.035, Vector3.ONE * radius * 1.08, K.FLAT, start, seconds,
			{"grow": 0.25, "from": 0.4, "fin": 0.12, "fout": 0.35, "priority": -2})
	root.add(K.mesh("quad"), _lit(), (p.deep as Dictionary).merged({"mode": 17, "p1": float(phases), "p2": 3.0, "gain": 1.0}), at + Vector3.UP * 0.06, Vector3.ONE * radius, K.FLAT, start, seconds,
		{"grow": 0.22, "from": 0.4, "fin": 0.05, "fout": 0.3, "spin": Vector3(0, spin, 0)})
	root.add(K.mesh("quad"), _lit(), (p.light as Dictionary).merged({"mode": 5, "p1": float(phases * 3), "gain": 0.9}), at + Vector3.UP * 0.07, Vector3.ONE * radius * 1.03, K.FLAT, start, seconds,
		{"grow": 0.3, "from": 0.3, "fin": 0.05, "fout": 0.3, "spin": Vector3(0, -spin * 0.5, 0)})
	if K.lean():
		return
	var xforms := []
	var customs := []
	for k in phases:
		var a := TAU * float(k) / float(phases)
		var spot := Vector3(sin(a), 0, cos(a)) * radius * 0.87 + Vector3.UP * 0.1
		var basis := Basis(Vector3.UP, a + float(k) * TAU / float(phases) * 0.5) * Basis(Vector3.RIGHT, -PI / 2)
		xforms.append(Transform3D(basis.scaled(Vector3.ONE * radius * 0.085), spot))
		customs.append(Color(0.03 * float(k), K.rand(float(k)), 0, 0))
	root.swarm(Meshes.get_mesh("blade"), K.SOLID, p.blade, xforms, customs, start, seconds,
		{"at": at, "spin": Vector3(0, spin, 0), "fin": 0.12, "fout": 0.3})


static func _moon(root: K, at: Vector3, size: float, look: Dictionary, corona: Dictionary, start: float, seconds: float, o := {}) -> void:
	var base := {"grow": 0.35, "from": 0.15, "fin": 0.08, "fout": 0.35}
	var core: Color = (corona.c_mid as Color).lerp(Color.WHITE, 0.35)
	root.add(K.mesh("quad"), _lit(), corona.merged({"mode": 32 if _toon else 2, "p1": 14.0, "p2": 0.42, "gain": 0.6, "c_core": core}), at, Vector3.ONE * size * 2.1, Vector3(-0.45, 0, 0), start, seconds,
		base.merged({"yaw_cam": true}).merged(o, true))
	root.add(Meshes.get_mesh("moon"), K.SOLID, look, at, Vector3.ONE * size, Vector3(0.35, 0.0, 0.0), start, seconds,
		base.merged({"spin": Vector3(0, 0.3, 0)}).merged(o, true))


static func _column(root: K, at: Vector3, radius: float, height: float, pal_: Dictionary, start: float, seconds: float, gain := 0.6, o := {}) -> void:
	root.add(K.mesh("column"), _lit(), pal_.merged({"mode": 3, "p1": 2.5, "p2": 0.5, "gain": gain}), at, Vector3(radius, height, radius), Vector3.ZERO, start, seconds,
		{"fin": 0.03, "fout": 0.35}.merged(o, true))


static func _slash(root: K, at: Vector3, size: float, pal_: Dictionary, normal: Vector3, roll: float, start: float, seconds := 0.45, gain := 1.1) -> void:
	var basis := Basis.from_euler(_facing(normal)) * Basis(Vector3.BACK, roll)
	root.add(Meshes.get_mesh("slash"), _lit(), pal_.merged({"mode": 16, "p1": 6.0, "p2": 1.0, "gain": gain}), at, Vector3.ONE * size, basis.get_euler(), start, seconds,
		{"fin": 0.01, "fout": seconds * 0.5})


static func _blade(root: K, at: Vector3, size: float, look: Dictionary, angles: Vector3, start: float, seconds: float, o := {}) -> void:
	root.add(Meshes.get_mesh("blade"), K.SOLID, look, at, Vector3.ONE * size, angles, start, seconds, {"grow": 0.12, "from": 0.2, "fin": 0.03, "fout": 0.15}.merged(o, true))


static func _light(root: K, at: Vector3, color: Color, energy: float, reach: float, start: float, seconds := 0.5) -> void:
	if not root or not VfxBudget.can_light():
		return
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 0.0
	if _toon:
		energy *= 0.3 # painted art carries itself: the lamp only warms the ground
	light.omni_range = reach
	light.position = at
	VfxBudget.track_light(light)
	root.add_child(light)
	var tween := root.create_tween()
	tween.tween_interval(maxf(start, 0.0))
	tween.tween_property(light, "light_energy", energy, 0.05)
	tween.tween_property(light, "light_energy", 0.0, seconds)


static func _afterglow(fx: Fx, at: Vector3, radius: float, p: Dictionary, delay: float, life := 1.4) -> void:
	fx.pool(at, radius, p.deep, delay, life)
	fx.motes(at, radius * 0.8, 10, p.light, delay + 0.1, life, 1.1)


static func _dazed(fx: Fx, at: Vector3, p: Dictionary, delay: float) -> void:
	for k in 4:
		var a := TAU * float(k) / 4.0
		fx.sparks(at + Vector3(sin(a) * 0.45, 0.2, cos(a) * 0.45), 1, p.accent, delay + 0.05 * float(k), 0.6, 0.7, 0.26, Vector3.UP, 0.2)


static func loop_point(from: Vector3, far: Vector3, bulge: float, theta: float) -> Vector3:
	var mid := (from + far) * 0.5
	var axis := (far - from) * 0.5
	var flat := Vector3(axis.x, 0, axis.z)
	var side := (flat.cross(Vector3.UP).normalized() if flat.length() > 0.01 else Vector3.RIGHT) * bulge
	return mid - axis * cos(theta) + side * sin(theta) + Vector3.UP * 0.35 * sin(theta * 0.5)


static func loop_theta(t: float, out: float, back: float) -> float:
	if t <= out:
		return PI * t / maxf(out, 0.01)
	return PI + PI * clampf((t - out) / maxf(back, 0.01), 0.0, 1.0)


static func boomerang(parent: Node3D, from: Vector3, to: Vector3, arrive: float, size: float, p: Dictionary, bulge: float, label: String, reach := 1.5, start := 0.0) -> float:
	var flat := Vector3(to.x - from.x, 0, to.z - from.z)
	var dir := flat.normalized() if flat.length() > 0.05 else Vector3(0, 0, 1)
	var far := to + dir * reach
	var dist := maxf(from.distance_to(to), 0.3)
	var out := maxf(arrive, 0.05) * from.distance_to(far) / dist
	var back := out * 1.1 + 0.08
	var total := out + back
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return total
	var mover := _world(parent, from, start + total + 0.1, label)
	if not mover:
		return total
	var yaw := atan2(dir.x, dir.z)
	var lean := Vector3(-PI / 2 + 0.32, yaw, 0)
	if _toon:
		# Flat to the eye, not edge on: the spinning crescent is the whole idea of the throw.
		size *= 1.5
		lean = _facing(Vector3.UP * 0.75 + mover.toward_camera())
	_blade(mover, Vector3.ZERO, size, p.blade, lean, start, total, {"spin": Vector3(0, 0, -15.0), "grow": 0.0, "fin": 0.02, "fout": 0.08})
	mover.add(K.mesh("quad"), _lit(), (p.deep as Dictionary).merged({"mode": 0, "billboard": true, "p1": 1.6, "gain": 0.5}), Vector3.ZERO, Vector3.ONE * size * 1.3, Vector3.ZERO, start, total, {"fin": 0.02, "fout": 0.08, "priority": -1})
	mover.add(K.mesh("quad"), _lit(), (p.deep as Dictionary).merged({"mode": 31 if _toon else 5, "p1": 4.4 if _toon else 6.0, "p2": 0.3, "gain": 0.8}), Vector3.ZERO, Vector3.ONE * size * 1.05, lean, start, total, {"spin": Vector3(0, 0, -15.0), "fin": 0.02, "fout": 0.08})
	var move := func(t: float) -> void:
		if is_instance_valid(mover):
			mover.global_position = loop_point(from, far, bulge, loop_theta(t, out, back))
	var tween := mover.create_tween()
	if start > 0.0:
		tween.tween_interval(start)
	tween.tween_method(move, 0.0, total, total)
	var trail := _world(parent, Vector3.ZERO, start + total + 0.6, label + "Trail")
	if trail:
		var fx := _fx(trail)
		var points := []
		var times := []
		var n := fx.n_of(16, 6)
		for i in n:
			var t := total * (float(i) + 0.5) / float(n)
			points.append(loop_point(from, far, bulge, loop_theta(t, out, back)))
			times.append(start + t)
		fx.trail(points, times, p.light, 0.45, 0.34 * size + 0.12)
		fx.flush()
	return total


static func basic_throw(parent: Node3D, thrower: Node3D, at: Vector3, yaw: float, to: Vector3, side: int) -> float:
	_toon = true
	var out := _do_basic_throw(parent, thrower, at, yaw, to, side)
	_toon = false
	return out


static func _do_basic_throw(parent: Node3D, thrower: Node3D, at: Vector3, yaw: float, to: Vector3, side: int) -> float:
	var from := at + Vector3(0, HAND_Y, 0) + Vector3(sin(yaw), 0, cos(yaw)) * HAND_AHEAD
	var flight := clampf(from.distance_to(to) / 20.0, 0.1, 0.45)
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return flight
	var p := pal(side)
	_throws += 1
	var hand := 1.0 if (_throws + (thrower.get_instance_id() if is_instance_valid(thrower) else 0)) % 2 == 0 else -1.0
	boomerang(parent, from, to, flight, 0.78, p, 0.9 * hand, "Throw", 1.2)
	var hit := _world(parent, to, flight + 0.5, "ThrowHit")
	if hit:
		var fx := _fx(hit)
		fx.flash(Vector3.ZERO, 0.9, p.light, flight, 0.24)
		fx.sparks(Vector3.ZERO, 5, p.light, flight, 6.0, 0.35, 0.13, Vector3.UP, 0.9)
		fx.flush()
		_slash(hit, hit.toward_camera() * 0.6, 1.05, p.light, hit.toward_camera() + Vector3.UP * 0.4, 0.6 * hand, flight - 0.03, 0.3)
	return flight


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, duration: float, visual: Node) -> void:
	_toon = not skill.has("star")
	_do_anticipate(parent, skill, origin, aim, duration, visual)
	_toon = false


static func _do_anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, duration: float, visual: Node) -> void:
	if not owns_line(skill) or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var time := maxf(duration, 0.1)
	var p := pal(side_of(skill))
	var root := _on_caster(parent, origin, aim, time + 0.15, "Windup_" + String(skill.id))
	if root:
		var tier := mini(int(skill.get("level", 1)) / 20, 5)
		_sigil(root, Vector3.ZERO, 1.1 + 0.12 * float(tier), p, 0.0, time + 0.15, 6 if tier < 3 else 8, 1.6, 0.35)
		for side in [1.0, -1.0]:
			var hand := Vector3(float(side) * 0.35, HAND_Y, HAND_AHEAD * 0.6)
			root.add(K.mesh("quad"), _lit(), (p.light as Dictionary).merged({"mode": 0, "billboard": true, "p1": 2.0, "gain": 0.85}), hand, Vector3.ONE * 0.4, Vector3.ZERO, time * 0.2, time * 0.8,
				{"grow": time * 0.5, "from": 0.2, "fin": 0.05, "fout": 0.08})
		var fx := _fx(root)
		fx.gather(Vector3(0, HAND_Y, HAND_AHEAD * 0.6), 1.4, 10, p.light, 0.0, minf(time, 0.5))
		fx.flush()
	var fn := "windup_" + String(skill.id)
	if has_art(fn):
		(LunarSkillArt as Script).callv(fn, [parent, skill, origin, aim, time])


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, landing: float) -> void:
	_toon = not skill.has("star")
	_do_play(parent, skill, center, origin, landing)
	_toon = false


static func _do_play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, landing: float) -> void:
	if not owns_line(skill) or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var art := "art_" + String(skill.id)
	if has_art(art):
		(LunarSkillArt as Script).callv(art, [parent, skill, center, origin, maxf(landing, 0.0)])


static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size := 1.0) -> Node3D:
	_toon = not skill.has("star")
	var out := _do_flight(parent, skill, from, to, seconds, size)
	_toon = false
	return out


static func _do_flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size := 1.0) -> Node3D:
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return null
	var p := pal(side_of(skill))
	var reach := float((skill.get("pierce", {}) as Dictionary).get("len", 6.0)) * 0.3
	var id := String(skill.get("id", ""))
	if id == "twin_crescent":
		boomerang(parent, from, to, seconds, 0.9 * size, p, 1.6, "TwinA", reach)
		boomerang(parent, from, to, seconds, 0.9 * size, p, -1.6, "TwinB", reach)
	else:
		boomerang(parent, from, to, seconds, 1.0 * size, p, 1.2, "Crescent", reach)
	var hit := _world(parent, to, seconds + 0.7, "Cut_" + id)
	if not hit:
		return null
	var cam := hit.toward_camera() + Vector3.UP * 0.35
	var fx := _fx(hit)
	fx.flash(Vector3.ZERO, 1.3 * size, p.light, seconds, 0.26)
	fx.sparks(Vector3.ZERO, 8, p.light, seconds, 7.0, 0.4, 0.14, Vector3.UP, 0.9)
	fx.stardust(Vector3.DOWN * 0.6, 0.8, 6, p.accent, seconds, 0.8, 1.2, 0.2)
	fx.flush()
	if id == "twin_crescent":
		_slash(hit, hit.toward_camera() * 0.7, 1.8, p.light, cam, 0.75, seconds - 0.04, 0.4)
		_slash(hit, hit.toward_camera() * 0.7, 1.8, p.accent, cam, PI - 0.75, seconds, 0.4)
	else:
		_slash(hit, hit.toward_camera() * 0.7, 1.55, p.light, cam, 0.5, seconds - 0.03, 0.36)
	return hit


static func contact(parent: Node3D, skill: Dictionary, at: Vector3) -> void:
	_toon = not skill.has("star")
	_do_contact(parent, skill, at)
	_toon = false


static func _do_contact(parent: Node3D, skill: Dictionary, at: Vector3) -> void:
	if not owns(skill):
		return
	var root := _world(parent, at, 0.6, "Hit_" + String(skill.get("id", "")))
	if not root:
		return
	var p := pal(side_of(skill))
	var fx := _fx(root)
	fx.flash(Vector3.ZERO, 1.0, p.light, 0.0, 0.24)
	fx.sparks(Vector3.ZERO, 6, p.light, 0.0, 6.0, 0.4, 0.13, Vector3.UP, 1.0)
	if VfxBudget.quality() >= 2:
		fx.ring(Vector3.DOWN * 0.9, 0.8, p.deep, 0.0, 0.35)
	fx.flush()


static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	_toon = not skill.has("star")
	_do_link(parent, skill, from, to)
	_toon = false


static func _do_link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	var frame := Engine.get_process_frames()
	_link_index = _link_index + 1 if frame == _link_frame else 0
	_link_frame = frame
	var delay := 0.1 * float(mini(_link_index, 10))
	var swarm := String(skill.get("id", "")) == "night_moth_swarm"
	var p := pal(side_of(skill))
	var d := to - from
	var flight := clampf(d.length() / 16.0, 0.12, 0.4)
	var root := _world(parent, from, delay + flight + 0.9, "Moth_" + String(skill.get("id", "")))
	if not root:
		return
	var moths := 3 if swarm and not K.lean() else 1
	var face := _facing(Vector3(d.x, 0, d.z) if Vector2(d.x, d.z).length() > 0.05 else Vector3(0, 0, 1))
	for m in moths:
		var off := Vector3(sin(float(m) * 2.1), 0.25 * float(m), cos(float(m) * 2.1)) * (0.45 if m > 0 else 0.0)
		var t0 := delay + 0.05 * float(m)
		root.add(Meshes.get_mesh("moth"), K.SOLID, p.moth, off, Vector3.ONE * (1.5 if m == 0 else 0.95), face + Vector3(-0.25, 0, 0), t0, flight + 0.12,
			{"travel": d, "tw": Vector2(t0, t0 + flight), "ease": 2, "fin": 0.03, "fout": 0.1, "bob": 0.15})
	var fx := _fx(root)
	var points := []
	var times := []
	for i in 8:
		var f := (float(i) + 0.5) / 8.0
		points.append(d * f + Vector3.UP * sin(f * PI) * 0.3)
		times.append(delay + flight * (1.0 - (1.0 - f) * (1.0 - f)))
	fx.trail(points, times, p.light if not swarm else p.accent, 0.5, 0.28)
	fx.flash(d, 1.2, p.light, delay + flight, 0.28)
	fx.sparks(d, 8, p.accent, delay + flight, 5.0, 0.5, 0.14, Vector3.UP, 1.0)
	fx.stardust(d + Vector3.DOWN * 0.5, 0.7, 6, p.light, delay + flight, 0.9, 1.2, 0.2)
	fx.ring(Vector3(d.x, d.y - 1.0, d.z), 1.0, p.deep, delay + flight, 0.4)
	fx.flush()
	var cam := root.toward_camera() + Vector3.UP * 0.3
	_slash(root, d + root.toward_camera() * 0.6, 1.1, p.light, cam, 0.0, delay + flight - 0.02, 0.32, 0.9)
	_slash(root, d + root.toward_camera() * 0.6, 1.1, p.light, cam, PI, delay + flight - 0.02, 0.32, 0.9)


static func _throw_release(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, sweeps: int) -> void:
	var p := pal(side_of(skill))
	var root := _on_caster(parent, origin, center, 0.9, "Release_" + String(skill.id))
	if not root:
		return
	_sigil(root, Vector3.ZERO, 1.3, p, 0.0, 0.8, 6, 2.0, 0.35)
	for k in sweeps:
		var side := 1.0 if k == 0 else -1.0
		_slash(root, Vector3(side * 0.3, HAND_Y, 0.5), 0.8, p.light if k == 0 else p.accent, Vector3(0.25 * side, 1.0, 0.3), side * 0.4 + PI * 0.5, 0.0, 0.28)
	var fx := _fx(root)
	fx.flash(Vector3(0, HAND_Y, HAND_AHEAD), 0.9, p.light, 0.0, 0.2)
	fx.flush()


static func art_crescent_throw(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	_throw_release(parent, skill, center, origin, 1)


static func art_twin_crescent(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	_throw_release(parent, skill, center, origin, 2)


static func windup_crescent_reaper(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var p := pal(side_of(skill))
	var root := _on_caster(parent, origin, aim, time + 0.2, "ReaperCharge")
	if not root:
		return
	for side in [1.0, -1.0]:
		_blade(root, Vector3(float(side) * 0.45, HAND_Y, 0.3), 0.45, p.blade, Vector3(0, 0, PI * 0.5), 0.0, time * 0.5,
			{"travel": Vector3(-float(side) * 0.45, 1.4, -0.1), "tw": Vector2(0.0, time * 0.5), "ease": 1, "spin": Vector3(0, 0, 9.0 * float(side))})
	_blade(root, Vector3(0, HAND_Y + 1.4, 0.2), 1.4, p.blade, Vector3(0, 0, PI * 0.5), time * 0.45, time * 0.55 + 0.15,
		{"grow": time * 0.5, "from": 0.3, "spin": Vector3(0, 0, 3.0)})
	var back := -root.toward_camera() * 1.2 + Vector3(0, 0, 1.6)
	_moon(root, back + Vector3.UP * 3.8, 0.9, p.moon, p.deep, 0.0, time + 0.2)
	var fx := _fx(root)
	fx.gather(Vector3(0, HAND_Y + 1.4, 0.2), 2.0, 16, p.light, time * 0.3, time * 0.7)
	fx.flush()


static func art_crescent_reaper(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var reach := float((skill.get("pierce", {}) as Dictionary).get("len", 16.0))
	var root := _on_caster(parent, origin, center, 2.2, "Reaper")
	if not root:
		return
	var dt := Vector2(center.x - origin.x, center.z - origin.z).length()
	var go := 0.22
	var length := minf(reach, dt + 5.0)
	_sigil(root, Vector3.ZERO, 2.4, p, 0.0, 1.4, 8, 1.2, 0.5)
	var big := Vector3(0, 1.35, 0.6)
	_blade(root, big, 1.9, p.blade, Vector3(0, PI * 0.5, 0), 0.0, go * 2.4 + 0.1,
		{"travel": Vector3(0, 0, length), "tw": Vector2(0.0, go), "ease": 2, "spin": Vector3(0, 0, -18.0), "grow": 0.06, "from": 0.6})
	_blade(root, big + Vector3(0, 0, length), 1.9, p.blade, Vector3(0, PI * 0.5, 0), go + 0.08, go * 1.4,
		{"travel": Vector3(0, 0, -length), "tw": Vector2(go + 0.08, go * 2.4), "ease": 1, "spin": Vector3(0, 0, 18.0), "grow": 0.0})
	root.add(K.mesh("quad"), _lit(), (p.light as Dictionary).merged({"mode": 1, "p1": 0.7, "p2": 0.0, "gain": 0.9}), big, Vector3.ONE * 2.0, Vector3(0, PI * 0.5, 0), 0.0, go,
		{"travel": Vector3(0, 0, length), "tw": Vector2(0.0, go), "ease": 2, "fin": 0.01, "fout": 0.05})
	var fx := _fx(root)
	fx.tracer(big, big + Vector3(0, 0, length), 0.5, p.light, 0.0, go * 0.25, 0.3, 1.0)
	fx.tracer(Vector3(0, 0.2, 0.6), Vector3(0, 0.2, length), 2.6, p.deep, 0.02, go * 0.25, 0.4, 0.55)
	var target := Vector3(0, 1.1, dt)
	var cam := root.toward_camera() + Vector3.UP * 0.4
	_slash(root, target, 2.2, p.light, cam, 0.35, go * dt / length, 0.45, 1.2)
	_slash(root, target, 1.7, p.accent, cam, PI + 0.35, go * dt / length + 0.05, 0.4)
	fx.flash(target, 2.4, p.light, go * dt / length, 0.3)
	fx.sparks(target, 14, p.light, go * dt / length, 8.0, 0.5, 0.16, Vector3(0, 0.6, 1.0), 0.8)
	_moon(root, Vector3(0, 4.4, minf(dt, length) * 0.5) - root.toward_camera() * 1.5, 1.1, p.moon, p.deep, 0.0, 1.6, {"grow": 0.25})
	fx.feathers(Vector3(0, 0, length * 0.55), 1.8, 7, p.feather, 0.1, 1.5, 0.8, 2.4)
	fx.stardust(Vector3(0, 0, length * 0.5), 1.4, 14, p.accent, 0.05, 1.0, 1.6)
	fx.flush()
	_slash(root, Vector3(0, 0.08, length * 0.5), length * 0.5, p.deep, Vector3.UP, PI * 0.5, 0.02, 1.6, 0.9)
	var after := _fx(root)
	_afterglow(after, Vector3(0, 0, dt), 2.0, p, 0.3, 1.3)
	after.flush()
	_light(root, target, p.lamp, 2.2, 7.0, go * dt / length, 0.4)


static func art_moonlight_balm(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var root := _world(parent, origin, 1.8, "Balm")
	if not root:
		return
	_moon(root, Vector3.UP * 4.4, 0.55, p.moon, p.accent, 0.0, 1.4, {"grow": 0.25})
	_column(root, Vector3.ZERO, 1.0, 4.4, p.deep, 0.05, 1.2, 0.45)
	_sigil(root, Vector3.ZERO, 1.6, p, 0.0, 1.3, 6, 0.8, 0.35)
	var fx := _fx(root)
	fx.ring(Vector3.ZERO, 5.0, p.light, 0.1, 0.8, Vector3.UP, 0.0)
	fx.pool(Vector3.ZERO, 3.0, p.deep, 0.05, 1.0)
	fx.motes(Vector3.ZERO, 1.6, 14, p.accent, 0.1, 1.2, 1.4)
	fx.stardust(Vector3.ZERO, 1.2, 8, p.light, 0.2, 1.0, 2.6)
	fx.flush()


static func art_lunar_dew(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var root := _world(parent, origin, 2.2, "Dew")
	if not root:
		return
	_blade(root, Vector3.UP * 4.8, 1.3, p.blade, Vector3(-1.1, 0.4, 0.3), 0.0, 1.6, {"grow": 0.3, "spin": Vector3(0, 0.6, 0)})
	root.add(K.mesh("quad"), _lit(), (p.light as Dictionary).merged({"mode": 0, "billboard": true, "p1": 1.4, "gain": 0.6}), Vector3.UP * 4.8, Vector3.ONE * 2.2, Vector3.ZERO, 0.0, 1.5, {"fin": 0.1, "fout": 0.4})
	_sigil(root, Vector3.ZERO, 3.0, p, 0.0, 1.8, 8, 0.6, 0.4)
	var fx := _fx(root)
	var n := fx.n_of(22, 8)
	for k in n:
		var spot := K.scatter(k, n, 4.2, 2.0)
		var t := 0.05 + 0.5 * K.rand(float(k) * 1.9)
		fx.tracer(spot + Vector3.UP * 1.5, spot, 0.2, p.deep, t, 0.06, 0.16, 1.2) # one long drop
		fx.ring(spot, 0.6, p.deep if k % 2 == 0 else p.accent, t + 0.24, 0.45)
	fx.stardust(Vector3.ZERO, 3.5, 12, p.light, 0.1, 1.2, 3.5, 0.18)
	fx.flush()
	if not K.lean():
		root.add(K.mesh("sphere"), _lit(), (p.light as Dictionary).merged({"mode": 15, "p1": 2.2, "gain": 0.45}), Vector3.ZERO, Vector3(4.2, 2.4, 4.2), Vector3.ZERO, 0.5, 1.4,
			{"grow": 0.4, "from": 0.6, "fin": 0.2, "fout": 0.6})


static func art_fullmoon_revival(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var root := _world(parent, origin, 2.8, "Revival")
	if not root:
		return
	_sigil(root, Vector3.ZERO, 5.2, p, 0.0, 2.4, 12, 0.35, 0.55)
	_column(root, Vector3.ZERO, 1.2, 6.5, p.deep, 0.05, 1.6, 0.45)
	for k in 6:
		var a := TAU * float(k) / 6.0 + 0.3
		_column(root, Vector3(sin(a), 0, cos(a)) * 3.2, 0.6, 6.0, p.accent if k % 2 == 0 else p.deep, 0.15 + 0.08 * float(k), 1.1, 0.4)
	var fx := _fx(root)
	for k in 6:
		var a := TAU * float(k) / 6.0 + 0.3
		fx.ring(Vector3(sin(a), 0, cos(a)) * 3.2, 1.3, p.deep, 0.2 + 0.08 * float(k), 0.5)
	fx.ring(Vector3.ZERO, 6.0, p.accent, 0.7, 0.8, Vector3.UP, 0.6)
	var cam := root.toward_camera()
	_moon(root, -cam * 1.5 + Vector3.UP * 4.8, 1.3, p.moon, p.deep, 0.0, 2.4, {"grow": 0.5, "travel": Vector3.UP * 0.6, "tw": Vector2(0.0, 1.0), "ease": 2})
	fx.feathers(Vector3.ZERO, 3.5, 14, p.feather, 0.2, 2.0, 1.0, 3.6)
	fx.stardust(Vector3.ZERO, 4.0, 22, p.light, 0.1, 1.4, 4.0)
	_afterglow(fx, Vector3.ZERO, 4.0, p, 0.8, 1.6)
	fx.flush()
	_light(root, Vector3.UP * 3.0, p.lamp, 1.4, 9.0, 0.1, 0.9)


static func _orbit(root: K, p: Dictionary, rings: Array, go: float, start := 0.0) -> void:
	for r in rings:
		var count: int = r[0]
		var r0: float = r[1]
		var r1: float = r[2]
		var up: float = r[3]
		var tilt: float = r[4]
		var spin: float = r[5]
		var xforms := []
		var customs := []
		var trails := []
		var trail_data := []
		for k in count:
			var a := TAU * float(k) / float(count)
			var spot := Vector3(sin(a), 0, cos(a))
			var basis := Basis(Vector3.UP, a + PI * 0.5) * Basis(Vector3.BACK, -PI * 0.5 * signf(spin)) * Basis(Vector3.RIGHT, PI * 0.5)
			xforms.append(Transform3D(basis.scaled(Vector3.ONE * 1.1 / r1), spot))
			customs.append(Color(0.0, K.rand(float(k)), 0, 0))
			trails.append(Transform3D(Basis(Vector3.UP, a + (PI if spin > 0.0 else 0.0)) * Basis(Vector3.RIGHT, -PI * 0.5) * Basis.from_scale(Vector3.ONE * 1.0), Vector3.ZERO))
			trail_data.append(Color(0.0, K.rand(float(k) + 3.0), 0, 0))
		var o := {"at": Vector3.UP * up, "spin": Vector3(0, spin, 0), "fin": 0.04, "fout": 0.25, "to": Vector3.ONE * (r1 / r0)}
		if root.swarm(Meshes.get_mesh("blade"), K.SOLID, p.blade, xforms, customs, start, go + 0.2, o):
			_widen(root, r0, tilt)
		if r.size() > 6 and not r[6]:
			continue # this ring turns without its painted wake
		if root.swarm(Meshes.get_mesh("slash"), _lit(), (p.light as Dictionary).merged({"mode": 16, "p1": 5.0, "p2": 1.0, "gain": 0.9, "life": go + 0.2}), trails, trail_data, start, go + 0.2, o):
			_widen(root, r0, tilt)


static func _widen(root: K, r0: float, tilt: float) -> void:
	var piece: Dictionary = root.pieces.back()
	piece["size"] = Vector3.ONE * r0
	piece["angles"] = Vector3(tilt, 0, 0)


static func art_crescent_dance(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 4.5))
	var root := _world(parent, origin, 1.4, "Dance")
	if not root:
		return
	_orbit(root, p, [[3, 1.1, radius * 0.85, 1.0, 0.0, 9.0]], 0.6)
	_sigil(root, Vector3.ZERO, 1.6, p, 0.0, 0.9, 6, 2.0, 0.3)
	var fx := _fx(root)
	fx.ring(Vector3.ZERO, radius, p.light, 0.3, 0.5, Vector3.UP, 0.0)
	fx.stardust(Vector3.ZERO, radius * 0.7, 10, p.light, 0.2, 0.8, 1.6)
	fx.flush()


static func art_lunar_orbit(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 6.0))
	var root := _world(parent, origin, 1.6, "Orbit")
	if not root:
		return
	_orbit(root, p, [[2, 1.0, radius * 0.55, 1.2, 0.25, 10.0, false], [3, 1.5, radius * 0.88, 0.9, -0.18, -7.5]], 0.7)
	_sigil(root, Vector3.ZERO, 2.2, p, 0.0, 1.1, 8, 1.5, 0.4)
	var fx := _fx(root)
	fx.ring(Vector3.ZERO, radius * 0.6, p.accent, 0.3, 0.55, Vector3.UP, 0.0)
	fx.ring(Vector3.ZERO, radius, p.light, 0.45, 0.6, Vector3.UP, 0.6)
	fx.pool(Vector3.ZERO, radius * 0.9, p.deep, 0.4, 0.8)
	fx.stardust(Vector3.ZERO, radius * 0.8, 14, p.light, 0.25, 1.0, 1.6)
	fx.flush()
	root.add(K.mesh("quad"), _lit(), (p.light as Dictionary).merged({"mode": 5, "p1": 24.0, "gain": 0.8}), Vector3.UP * 0.07, Vector3.ONE * radius * 0.55, K.FLAT, 0.3, 1.1, {"grow": 0.4, "from": 0.4, "fin": 0.05, "fout": 0.4, "spin": Vector3(0, 1.0, 0)})


static func art_satellite_waltz(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 7.0))
	var root := _world(parent, origin, 2.2, "Waltz")
	if not root:
		return
	_sigil(root, Vector3.ZERO, radius * 0.75, p, 0.0, 1.8, 12, 0.6, 0.5)
	root.add(K.mesh("quad"), _lit(), (p.accent as Dictionary).merged({"mode": 17, "p1": 6.0, "p2": 4.0, "gain": 0.8, "c_edge": Color("1c1a5a")}, true), Vector3.UP * 0.08, Vector3.ONE * radius * 0.38, K.FLAT, 0.05, 1.6,
		{"grow": 0.2, "from": 0.4, "fin": 0.05, "fout": 0.4, "spin": Vector3(0, -1.2, 0)})
	for pulse in 2:
		var t := 0.32 * float(pulse)
		_orbit(root, p, [[2, 1.0, radius * 0.5, 1.5, 0.35, 11.0, false], [2, 1.3, radius * 0.72, 1.0, -0.3, -9.0, pulse == 1], [2, 1.6, radius * 0.95, 0.6, 0.12, 7.0, pulse == 0]], 0.6, t)
	if not K.lean():
		var moons := []
		var moon_data := []
		for k in 3:
			var a := TAU * float(k) / 3.0
			moons.append(Transform3D(Basis().scaled(Vector3.ONE * 0.12), Vector3(sin(a), 0, cos(a))))
			moon_data.append(Color(0, K.rand(float(k)), 0, 0))
		if root.swarm(Meshes.get_mesh("moon"), K.SOLID, p.moon, moons, moon_data, 0.0, 1.1, {"at": Vector3.UP * 1.3, "spin": Vector3(0, 5.0, 0), "fin": 0.05, "fout": 0.3, "to": Vector3.ONE * (radius * 0.6 / 1.2)}):
			_widen(root, 1.2, 0.0)
	_moon(root, Vector3.UP * 4.6 - root.toward_camera() * 1.2, 0.75, p.moon, p.deep, 0.0, 1.8)
	var fx := _fx(root)
	fx.ring(Vector3.ZERO, radius, p.light, 0.3, 0.6, Vector3.UP, 0.6)
	fx.ring(Vector3.ZERO, radius * 1.05, p.accent, 0.62, 0.6, Vector3.UP, 0.0)
	fx.stardust(Vector3.ZERO, radius * 0.85, 24, p.light, 0.1, 1.2, 2.4)
	fx.feathers(Vector3.ZERO, radius * 0.6, 8, p.feather, 0.3, 1.5, 0.8, 2.6)
	_afterglow(fx, Vector3.ZERO, radius * 0.8, p, 0.7, 1.3)
	fx.flush()
	_light(root, Vector3.UP * 1.5, p.lamp, 1.8, radius + 2.0, 0.1, 0.6)


static func _sky(root: K, up: float, back := 1.2) -> Vector3:
	return -root.toward_camera() * back + Vector3.UP * up


static func windup_moonbeam(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var p := pal(side_of(skill))
	var root := _world(parent, Vector3(aim.x, 0, aim.z), time + 0.4, "BeamCharge")
	if not root:
		return
	_moon(root, _sky(root, 6.2), 0.9, p.moon, p.light, 0.0, time + 0.35)
	root.add(K.mesh("quad"), _lit(), (p.deep as Dictionary).merged({"mode": 17, "p1": 6.0, "p2": 2.0, "gain": 0.8}), Vector3.UP * 0.06, Vector3.ONE * float(skill.get("radius", 4.5)) * 0.8, K.FLAT, time * 0.3, time * 0.7 + 0.3,
		{"grow": 0.2, "from": 0.5, "fin": 0.05, "fout": 0.2, "spin": Vector3(0, 1.4, 0)})


static func art_moonbeam(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, landing: float) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 4.5))
	var root := _world(parent, center, landing + 1.6, "Moonbeam")
	if not root:
		return
	var t := landing
	_moon(root, _sky(root, 6.2), 0.9, p.moon, p.light, 0.0, t + 0.9, {"grow": 0.01, "from": 1.0})
	_column(root, Vector3.ZERO, radius * 0.42, 7.0, p.deep, t, 0.9, 0.55)
	_column(root, Vector3.ZERO, radius * 0.18, 7.0, p.accent, t, 0.7, 0.6)
	_sigil(root, Vector3.ZERO, radius * 0.9, p, t, 1.2, 8, 0.8, 0.45)
	var fx := _fx(root)
	fx.flash(Vector3.UP * 0.9 - root.toward_camera() * 1.2, 3.0, p.deep, t, 0.32)
	fx.ring(Vector3.ZERO, radius, p.light, t + 0.02, 0.55, Vector3.UP, 0.6)
	fx.sparks(Vector3.UP * 0.3, 14, p.light, t + 0.02, 7.0, 0.55, 0.16, Vector3.UP, 0.7)
	fx.stardust(Vector3.ZERO, radius * 0.6, 12, p.accent, t + 0.1, 1.0, 2.0)
	_afterglow(fx, Vector3.ZERO, radius * 0.6, p, t + 0.3, 1.0)
	fx.flush()
	_light(root, Vector3.UP * 2.0, p.lamp, 2.2, radius + 3.0, t, 0.5)


static func windup_moonlight_rain(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var p := pal(side_of(skill))
	var root := _world(parent, Vector3(aim.x, 0, aim.z), time + 0.7, "RainCharge")
	if not root:
		return
	_blade(root, _sky(root, 6.6), 2.6, p.blade, Vector3(-1.2, 0.5, 0.0), 0.0, time + 0.7, {"grow": time * 0.6, "from": 0.2, "spin": Vector3(0, 0.4, 0)})
	root.add(K.mesh("quad"), _lit(), (p.light as Dictionary).merged({"mode": 0, "billboard": true, "p1": 1.3, "gain": 0.65}), _sky(root, 6.6), Vector3.ONE * 4.0, Vector3.ZERO, 0.0, time + 0.7, {"grow": time, "from": 0.2, "fin": 0.1, "fout": 0.3})


static func art_moonlight_rain(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, landing: float) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 8.0))
	var root := _world(parent, center, landing + 1.8, "Rain")
	if not root:
		return
	var sky := _sky(root, 6.6)
	_blade(root, sky, 2.6, p.blade, Vector3(-1.2, 0.5, 0.0), 0.0, landing + 0.9, {"grow": 0.01, "from": 1.0, "spin": Vector3(0, 0.4, 0)})
	_sigil(root, Vector3.ZERO, radius * 0.95, p, landing - 0.2, 1.6, 12, 0.4, 0.55)
	var fx := _fx(root)
	var n := fx.n_of(20, 8)
	for k in n:
		var spot := K.scatter(k, n, radius * 0.88, 5.0)
		var t := landing - 0.12 + 0.55 * float(k) / float(n)
		fx.tracer(spot + Vector3(1.4, 6.0, 0.0), spot, 0.3, p.deep, t, 0.04, 0.22, 1.2) # slanting side by side, as rain does
		fx.flash(spot + Vector3.UP * 0.2, 1.0, p.light, t + 0.16, 0.22)
		fx.ring(spot, 1.1, p.accent if k % 3 == 0 else p.light, t + 0.16, 0.4)
	fx.stardust(Vector3.ZERO, radius * 0.8, 16, p.light, landing, 1.2, 2.0)
	_afterglow(fx, Vector3.ZERO, radius * 0.7, p, landing + 0.6, 1.0)
	fx.flush()
	_light(root, Vector3.UP * 2.0, p.lamp, 1.6, radius + 2.0, landing, 0.8)


static func windup_moonfall(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 8.5))
	var root := _world(parent, Vector3(aim.x, 0, aim.z), time + 0.2, "FallCharge")
	if not root:
		return
	_moon(root, _sky(root, 10.0, 3.0), 2.4, p.moon, p.deep, 0.0, time + 0.2, {"grow": time * 0.8, "from": 0.2})
	_sigil(root, Vector3.ZERO, radius, p, time * 0.3, time * 0.7 + 0.2, 12, 0.7, 0.4)


static func art_moonfall(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, landing: float) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 8.5))
	var root := _world(parent, center, landing + 2.4, "Moonfall")
	if not root:
		return
	var t := maxf(landing, 0.3)
	var top := _sky(root, 10.0, 3.0)
	_sigil(root, Vector3.ZERO, radius, p, 0.0, t + 1.6, 12, 0.7, 0.55)
	_moon(root, top, 2.4, p.moon, p.deep, 0.0, t + 0.04, {"grow": 0.01, "from": 1.0, "travel": Vector3.UP * 1.2 - top, "tw": Vector2(0.0, t), "ease": 1, "fout": 0.04})
	var fx := _fx(root)
	fx.flash(Vector3.UP * 1.0, 3.0, p.deep, t, 0.4)
	fx.flash(Vector3.UP * 1.0, 1.8, p.accent, t + 0.04, 0.3)
	fx.ring(Vector3.ZERO, radius * 1.1, p.deep, t, 0.7, Vector3.UP, 0.6)
	fx.ring(Vector3.ZERO, radius * 1.4, p.accent, t + 0.1, 0.8, Vector3.UP, 0.0)
	fx.sparks(Vector3.UP * 0.6, 26, p.light, t, 10.0, 0.7, 0.2, Vector3.UP, 1.0)
	var spots := []
	var delays := []
	var n := fx.n_of(10, 5)
	for k in n:
		var a := TAU * float(k) / float(n) + 0.3
		var at := Vector3(sin(a), 0, cos(a)) * radius * (0.35 + 0.2 * K.rand(float(k)))
		var basis := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.5) * Basis(Vector3.BACK, PI * 0.5)
		spots.append(Transform3D(basis.scaled(Vector3.ONE * (0.7 + 0.4 * K.rand(float(k) + 2.0))), at))
		delays.append(t + 0.03 * float(k))
	fx.shards(spots, delays, p.blade, 1.2)
	fx.feathers(Vector3.ZERO, radius * 0.6, 12, p.feather, t + 0.1, 1.8, 1.0, 3.2)
	fx.stardust(Vector3.ZERO, radius * 0.8, 22, p.accent, t + 0.05, 1.3, 3.0)
	_afterglow(fx, Vector3.ZERO, radius * 0.7, p, t + 0.5, 1.4)
	_dazed(fx, Vector3.UP * 2.2, p, t + 0.3)
	fx.flush()
	root.add(K.mesh("quad"), K.VEIL, (p.sky as Dictionary).merged({"mode": 7, "gain": 1.0}), Vector3.UP * 0.05, Vector3.ONE * radius * 0.55, K.FLAT, t, 2.0, {"fin": 0.03, "fout": 0.6, "priority": -1})
	_column(root, Vector3.ZERO, radius * 0.32, 5.0, p.deep, t, 0.6, 0.5)
	_light(root, Vector3.UP * 2.5, p.lamp, 1.2, radius + 4.0, t, 0.6)


static func art_moon_moth(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var root := _on_caster(parent, origin, center, 1.0, "MothCall")
	if not root:
		return
	_sigil(root, Vector3.ZERO, 1.4, p, 0.0, 0.8, 6, 1.6, 0.3)
	var fx := _fx(root)
	fx.flash(Vector3(0, HAND_Y, HAND_AHEAD), 1.2, p.light, 0.0, 0.25)
	fx.stardust(Vector3(0, HAND_Y - 0.6, HAND_AHEAD), 0.6, 10, p.accent, 0.0, 0.8, 1.2, 0.2)
	fx.flush()


static func art_night_moth_swarm(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var root := _on_caster(parent, origin, center, 1.4, "MothSwarm")
	if not root:
		return
	_sigil(root, Vector3.ZERO, 2.0, p, 0.0, 1.1, 8, 1.4, 0.45)
	if not K.lean():
		var moths := []
		var data := []
		for k in 6:
			var a := TAU * float(k) / 6.0
			moths.append(Transform3D(Basis(Vector3.UP, a + PI * 0.5).scaled(Vector3.ONE * 0.5), Vector3(sin(a), 0.4 + 0.3 * float(k % 3), cos(a)) * Vector3(1.55, 1.0, 1.55)))
			data.append(Color(0.03 * float(k), K.rand(float(k)), 0, 0))
		root.swarm(Meshes.get_mesh("moth"), K.SOLID, p.moth, moths, data, 0.0, 0.9, {"at": Vector3.UP * 0.6, "spin": Vector3(0, 4.5, 0), "fin": 0.05, "fout": 0.3, "to": Vector3(1.8, 1.6, 1.8)})
	var fx := _fx(root)
	fx.stardust(Vector3.ZERO, 1.6, 16, p.accent, 0.0, 1.0, 2.2)
	fx.flush()


static func _flip(parent: Node3D, skill: Dictionary, origin: Vector3, size: float, up: float, label: String, seconds := 1.4) -> K:
	var side := side_of(skill)
	var p := pal(side)
	var root := _world(parent, origin, seconds + 0.3, label)
	if not root:
		return null
	var cam := root.toward_camera()
	var yaw := atan2(cam.x, cam.z)
	var at := Vector3.UP * up
	var turn := 0.55
	if side == BOTH:
		root.add(Meshes.get_mesh("flip"), K.SOLID, p.moon.merged({"tint": Color("ffffff"), "ember": Color("ffffff")}), at, Vector3.ONE * size, Vector3(-0.3, yaw, 0), 0.0, seconds,
			{"grow": 0.2, "from": 0.2, "spin": Vector3(0, 6.0, 0), "fin": 0.05, "fout": 0.3})
	else:
		var end := yaw if side == FULL else yaw + PI
		root.add(Meshes.get_mesh("flip"), K.SOLID, p.moon.merged({"tint": Color("ffffff"), "ember": Color("ffffff")}), at, Vector3.ONE * size, Vector3(-0.3, end - PI, 0), 0.0, turn,
			{"grow": 0.15, "from": 0.2, "spin": Vector3(0, PI / turn, 0), "fin": 0.04, "fout": 0.01})
		root.add(Meshes.get_mesh("flip"), K.SOLID, p.moon.merged({"tint": Color("ffffff"), "ember": Color("ffffff")}), at, Vector3.ONE * size, Vector3(-0.3, end, 0), turn, seconds - turn,
			{"fin": 0.01, "fout": 0.35, "scale_curve": [0.0, 1.0, 0.08, 1.18, 0.2, 1.0]})
	root.add(K.mesh("quad"), _lit(), (p.light as Dictionary).merged({"mode": 2, "p1": 12.0, "p2": 0.45, "gain": 0.8}), at, Vector3.ONE * size * 2.4, Vector3(-0.3, 0, 0), turn - 0.05, seconds - turn + 0.05,
		{"grow": 0.15, "from": 0.4, "fin": 0.03, "fout": 0.35, "yaw_cam": true})
	var fx := _fx(root)
	fx.flash(at, size * 3.0, p.light, turn, 0.3)
	fx.sparks(at, 12, p.accent, turn, 6.0, 0.5, 0.16, Vector3.UP, 1.0)
	fx.flush()
	return root


static func art_moon_flip(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var root := _flip(parent, skill, origin, 0.75, 3.0, "Flip")
	if not root:
		return
	_sigil(root, Vector3.ZERO, 1.8, p, 0.0, 1.3, 8, 1.2, 0.4)
	_column(root, Vector3.ZERO, 0.8, 2.6, p.deep, 0.5, 0.8, 0.45)
	var fx := _fx(root)
	fx.ring(Vector3.ZERO, 3.0, p.accent, 0.55, 0.55, Vector3.UP, 0.6)
	fx.stardust(Vector3.ZERO, 1.0, 10, p.light, 0.55, 0.9, 2.4)
	fx.flush()


static func art_eternal_night(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var root := _flip(parent, skill, origin, 0.95, 3.4, "Night", 1.8)
	if not root:
		return
	root.add(K.mesh("quad"), K.VEIL, (p.sky as Dictionary).merged({"mode": 4, "p1": 0.95, "gain": 1.0}), Vector3.UP * 0.05, Vector3.ONE * 3.6, K.FLAT, 0.0, 1.8,
		{"grow": 0.35, "from": 0.2, "fin": 0.1, "fout": 0.5, "priority": -1})
	_sigil(root, Vector3.ZERO, 3.0, p, 0.1, 1.6, 8, 0.8, 0.0)
	if not K.lean():
		var phases := []
		var data := []
		for k in 8:
			var a := TAU * float(k) / 8.0
			phases.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * 0.24), Vector3(sin(a), 0, cos(a)) * 1.5))
			data.append(Color(0.04 * float(k), K.rand(float(k)), 0, 0))
		root.swarm(Meshes.get_mesh("flip"), K.SOLID, p.moon.merged({"tint": Color("ffffff"), "ember": Color("ffffff")}), phases, data, 0.1, 1.5, {"at": Vector3.UP * 1.6, "spin": Vector3(0, 2.4, 0), "fin": 0.1, "fout": 0.4})
	_column(root, Vector3.ZERO, 1.0, 3.6, p.deep, 0.4, 1.2, 0.65)
	var fx := _fx(root)
	fx.stardust(Vector3.ZERO, 2.6, 22, p.light, 0.2, 1.2, 3.0)
	fx.ring(Vector3.ZERO, 3.8, p.accent, 0.55, 0.6, Vector3.UP, 0.6)
	fx.flush()


static func windup_moon_goddess_form(parent: Node3D, skill: Dictionary, origin: Vector3, _aim: Vector3, time: float) -> void:
	var p := pal(side_of(skill))
	var root := _world(parent, origin, time + 0.3, "FormCharge")
	if not root:
		return
	_column(root, Vector3.ZERO, 1.4, 7.0, p.deep, 0.0, time + 0.25, 0.35, {"grow": time, "from": 0.3})
	var fx := _fx(root)
	fx.gather(Vector3.UP * 1.4, 3.0, 22, p.accent, 0.0, time)
	fx.flush()


static func art_moon_goddess_form(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var root := _world(parent, origin, 2.8, "GoddessForm")
	if not root:
		return
	var cam := root.toward_camera()
	_sigil(root, Vector3.ZERO, 4.0, p, 0.0, 2.4, 12, 0.5, 0.55)
	root.add(K.mesh("quad"), _lit(), (p.accent as Dictionary).merged({"mode": 17, "p1": 8.0, "p2": 3.0, "gain": 0.85}), Vector3.UP * 0.08, Vector3.ONE * 2.2, K.FLAT, 0.1, 2.2,
		{"grow": 0.3, "from": 0.4, "fin": 0.05, "fout": 0.5, "spin": Vector3(0, -1.4, 0)})
	_column(root, Vector3.ZERO, 1.1, 8.0, p.deep, 0.0, 1.6, 0.35)
	var face := atan2(cam.x, cam.z)
	root.add(Meshes.get_mesh("goddess"), K.SOLID, p.goddess, -cam * 0.6 + Vector3.UP * 1.6, Vector3.ONE * 0.62, Vector3(0, face, 0), 0.0, 1.5,
		{"grow": 0.4, "from": 0.5, "travel": Vector3.DOWN * 1.6, "tw": Vector2(0.2, 1.3), "ease": 2, "to": Vector3.ONE * 0.75, "fin": 0.25, "fout": 0.45})
	_blade(root, Vector3.UP * 2.55, 0.42, p.blade, Vector3(0, face, PI * 0.5), 0.9, 1.6, {"grow": 0.25, "from": 0.2, "fout": 0.5})
	_moon(root, -cam * 1.2 + Vector3.UP * 4.4, 1.0, p.moon, p.accent, 0.2, 2.2)
	var fx := _fx(root)
	fx.flash(Vector3.UP * 1.6, 4.0, p.light, 1.2, 0.35)
	fx.ring(Vector3.ZERO, 5.5, p.accent, 1.2, 0.7, Vector3.UP, 0.6)
	fx.feathers(Vector3.ZERO, 2.6, 16, p.feather, 0.3, 2.0, 1.0, 4.0)
	fx.stardust(Vector3.ZERO, 2.4, 26, p.light, 0.0, 1.4, 4.5)
	_afterglow(fx, Vector3.ZERO, 2.4, p, 1.2, 1.4)
	fx.flush()
	_light(root, Vector3.UP * 2.0, p.lamp, 2.5, 8.0, 1.2, 0.8)


static func _night(root: K, radius: float, p: Dictionary, start: float, seconds: float) -> void:
	root.add(K.mesh("quad"), K.VEIL, (p.sky as Dictionary).merged({"mode": 4, "p1": 0.92, "gain": 1.0}), Vector3.UP * 0.05, Vector3.ONE * radius * 1.2, K.FLAT, start, seconds,
		{"grow": 0.35, "from": 0.15, "fin": 0.12, "fout": 0.5, "priority": -1, "spin": Vector3(0, 0.15, 0)})
	root.add(K.mesh("quad"), _lit(), (p.light as Dictionary).merged({"mode": 5, "p1": 36.0, "gain": 1.0}), Vector3.UP * 0.07, Vector3.ONE * radius, K.FLAT, start + 0.1, seconds - 0.1,
		{"grow": 0.3, "from": 0.2, "fin": 0.05, "fout": 0.45, "spin": Vector3(0, -0.3, 0)})


static func windup_night_field(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var p := pal(side_of(skill))
	var root := _world(parent, Vector3(aim.x, 0, aim.z), time + 0.3, "NightCharge")
	if root:
		root.add(K.mesh("quad"), _lit(), (p.deep as Dictionary).merged({"mode": 17, "p1": 8.0, "p2": 2.0, "gain": 0.8}), Vector3.UP * 0.06, Vector3.ONE * float(skill.get("radius", 6.5)), K.FLAT, 0.0, time + 0.3,
			{"grow": time, "from": 0.2, "fin": 0.05, "fout": 0.2, "spin": Vector3(0, 0.8, 0)})


static func art_night_field(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 6.5))
	var root := _world(parent, center, 2.4, "NightField")
	if not root:
		return
	_night(root, radius, p, 0.0, 2.2)
	root.add(K.mesh("quad"), _lit(), (p.deep as Dictionary).merged({"mode": 17, "p1": 8.0, "p2": 3.0, "gain": 0.8}), Vector3.UP * 0.08, Vector3.ONE * radius * 0.55, K.FLAT, 0.1, 2.0,
		{"grow": 0.3, "from": 0.3, "fin": 0.05, "fout": 0.5, "spin": Vector3(0, 0.6, 0)})
	var fx := _fx(root)
	fx.stardust(Vector3.ZERO, radius * 0.85, 26, p.light, 0.1, 1.4, 2.2, 0.26)
	fx.ring(Vector3.ZERO, radius * 1.1, p.light, 0.05, 0.6, Vector3.UP, 0.6)
	fx.sparks(Vector3.UP * 0.2, 10, p.accent, 0.1, 4.0, 0.6, 0.14, Vector3.UP, 0.8)
	fx.flush()


static func windup_new_moon_dominion(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var p := pal(side_of(skill))
	var root := _world(parent, Vector3(aim.x, 0, aim.z), time + 0.3, "DominionCharge")
	if not root:
		return
	_moon(root, _sky(root, 7.0, 1.5), 1.6, p.dark, p.light, 0.0, time + 0.3, {"grow": time, "from": 0.1})
	_night(root, float(skill.get("radius", 9.0)) * 0.5, p, time * 0.3, time * 0.7 + 0.3)


static func art_new_moon_dominion(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 9.0))
	var root := _world(parent, center, 2.8, "Dominion")
	if not root:
		return
	_night(root, radius, p, 0.0, 2.6)
	_sigil(root, Vector3.ZERO, radius * 0.6, p, 0.05, 2.4, 12, -0.5, 0.0)
	var sky := _sky(root, 7.0, 1.5)
	var fx := _fx(root)
	for k in 8:
		var a := TAU * float(k) / 8.0 + 0.2
		var spot := Vector3(sin(a), 0, cos(a)) * radius * 0.8
		fx.tracer(spot + Vector3.UP * 5.0, spot, 0.42, p.deep, 0.05 * float(k), 0.08, 0.4, 1.1) # a colonnade of moonlight
		fx.ring(spot, 1.4, p.accent, 0.05 * float(k) + 0.3, 0.5)
	_column(root, Vector3.ZERO, radius * 0.25, 7.0, p.deep, 0.0, 1.0, 0.6)
	_moon(root, sky, 1.6, p.dark, p.light, 0.0, 2.4, {"grow": 0.01, "from": 1.0})
	fx.stardust(Vector3.ZERO, radius * 0.85, 30, p.light, 0.1, 1.5, 2.6, 0.26)
	_dazed(fx, Vector3.UP * 2.2, p, 0.2)
	fx.ring(Vector3.ZERO, radius * 1.15, p.light, 0.0, 0.7, Vector3.UP, 0.6)
	_afterglow(fx, Vector3.ZERO, radius * 0.7, p, 0.8, 1.6)
	fx.flush()
	_light(root, Vector3.UP * 3.0, p.lamp, 1.8, radius + 3.0, 0.0, 1.0)


static func windup_dark_moon_slash(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var p := pal(side_of(skill))
	var dir := _forward(origin, aim)
	var root := _world(parent, Vector3(aim.x, 0, aim.z), time + 0.9, "DarkMoonRise")
	if not root:
		return
	var at := dir * 3.5 + Vector3.UP * 1.8
	_moon(root, at, 0.8, p.dark, p.deep, 0.0, time + 0.85, {"grow": time * 0.7, "from": 0.1, "travel": Vector3.UP * 0.8, "tw": Vector2(0.0, time), "ease": 2})
	var fx := _fx(root)
	fx.gather(Vector3.UP * 1.2, 2.5, 18, p.deep, time * 0.3, time * 0.7)
	fx.flush()


static func art_dark_moon_slash(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var p := pal(side_of(skill))
	var dir := _forward(origin, center)
	var root := _world(parent, center, 1.8, "DarkMoonSlash")
	if not root:
		return
	var cam := root.toward_camera() + Vector3.UP * 0.3
	var target := Vector3.UP * 1.1
	_moon(root, dir * 3.5 + Vector3.UP * 2.6, 0.8, p.dark, p.deep, 0.0, 0.5, {"grow": 0.01, "from": 1.0, "fout": 0.3})
	_slash(root, target, 3.2, p.deep, cam, -0.6, 0.0, 0.5, 1.0)
	_slash(root, target, 2.9, p.light, cam, -0.6, 0.02, 0.45, 1.3)
	_slash(root, target, 2.2, p.accent, cam, PI - 0.9, 0.1, 0.4, 1.1)
	_blade(root, target - dir * 2.0, 1.6, p.blade, Vector3(0, atan2(dir.x, dir.z) + PI * 0.5, -0.6), 0.0, 0.22,
		{"travel": dir * 4.0, "tw": Vector2(0.0, 0.18), "ease": 2, "spin": Vector3(0, 0, -14.0), "grow": 0.0})
	var fx := _fx(root)
	var behind := target - root.toward_camera() * 1.1 # the cut foe stands dark against the burst
	fx.flash(behind, 3.4, p.deep, 0.02, 0.32)
	fx.flash(target + root.toward_camera() * 0.8, 1.3, p.accent, 0.06, 0.24)
	fx.sparks(target, 20, p.light, 0.02, 9.0, 0.6, 0.18, dir + Vector3.UP * 0.3, 0.8)
	fx.ring(Vector3.ZERO, 3.5, p.deep, 0.05, 0.6, Vector3.UP, 0.6)
	fx.stardust(Vector3.ZERO, 1.5, 12, p.accent, 0.1, 1.0, 2.0)
	_dazed(fx, Vector3.UP * 2.2, p, 0.25)
	fx.flush()
	_slash(root, Vector3.UP * 0.07, 2.6, p.deep, Vector3.UP, atan2(dir.x, dir.z), 0.05, 1.4, 0.9)
	_light(root, target, p.lamp, 2.6, 7.0, 0.02, 0.4)


static func windup_lunar_cataclysm(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 10.0))
	var root := _world(parent, Vector3(aim.x, 0, aim.z), time + 0.2, "CataclysmCharge")
	if not root:
		return
	var top := _sky(root, 12.0, 2.0)
	_moon(root, top, 2.8, p.moon, p.accent, 0.0, time + 0.2, {"grow": time * 0.6, "from": 0.2, "travel": Vector3.UP * 7.0 - top, "tw": Vector2(0.0, time), "ease": 2})
	_sigil(root, Vector3.ZERO, radius, p, time * 0.2, time * 0.8 + 0.2, 12, 0.5, 0.5)


static func art_lunar_cataclysm(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, landing: float) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 10.0))
	var root := _world(parent, center, landing + 2.8, "Cataclysm")
	if not root:
		return
	var t := maxf(landing, 0.3)
	_sigil(root, Vector3.ZERO, radius, p, 0.0, t + 2.0, 12, 0.5, 0.6)
	var hold := Vector3.UP * 7.0
	_moon(root, hold, 2.8, p.moon, p.accent, 0.0, t + 0.06, {"grow": 0.01, "from": 1.0, "travel": Vector3.UP * 2.4 - hold, "tw": Vector2(0.0, t), "ease": 1, "fout": 0.05})
	var fx := _fx(root)
	fx.flash(Vector3.UP * 2.4, 6.0, p.deep, t, 0.45)
	fx.flash(Vector3.UP * 2.4, 3.6, p.accent, t + 0.05, 0.35)
	_column(root, Vector3.ZERO, 1.8, 9.0, p.deep, t, 0.7, 0.55)
	if not K.lean():
		var drops := []
		var data := []
		var n: int = [16, 34, 56][VfxBudget.quality()]
		for k in n:
			var spot := K.scatter(k, n, radius * 0.95, 11.0)
			var from := Vector3.UP * 2.4 + spot * 0.1
			var way := (spot - from).normalized()
			drops.append(K.falling(spot + Vector3.UP * 0.3, way, 0.7 + 0.35 * K.rand(float(k) * 1.3), K.rand(float(k)) * TAU))
			data.append(Color(t + 0.05 + 0.5 * K.rand(float(k) * 2.7), K.rand(float(k)), 0, 0))
		var travel := 6.0
		root.swarm(Meshes.get_mesh("blade"), K.SOLID, (p.blade as Dictionary).merged({"motion": 1, "travel": travel, "flight": 0.22, "stick": 1.0, "hold": 0.5, "accelerate": 0.4}), drops, data, 0.0, t + 1.5, {"fin": 0.005, "fout": 0.1})
	for k in fx.n_of(18, 8):
		var spot := K.scatter(k, 18, radius * 0.9, 4.0)
		var at := t + 0.1 + 0.45 * K.rand(float(k) * 3.1)
		fx.flash(spot + Vector3.UP * 0.3, 1.0, p.accent, at + 0.2, 0.22)
		fx.ring(spot, 1.0, p.deep, at + 0.2, 0.35)
	fx.ring(Vector3.ZERO, radius * 1.1, p.deep, t, 0.8, Vector3.UP, 0.6)
	fx.ring(Vector3.ZERO, radius * 1.5, p.accent, t + 0.12, 0.9, Vector3.UP, 0.0)
	fx.sparks(Vector3.UP * 1.5, 30, p.light, t, 11.0, 0.8, 0.22, Vector3.UP, 1.0)
	fx.feathers(Vector3.ZERO, radius * 0.7, 16, p.feather, t + 0.15, 2.0, 1.1, 4.0)
	fx.stardust(Vector3.ZERO, radius * 0.9, 30, p.accent, t + 0.1, 1.5, 3.5, 0.26)
	_afterglow(fx, Vector3.ZERO, radius * 0.8, p, t + 0.7, 1.6)
	_dazed(fx, Vector3.UP * 2.3, p, t + 0.4)
	fx.flush()
	root.add(K.mesh("quad"), K.VEIL, (p.sky as Dictionary).merged({"mode": 7, "gain": 1.0}), Vector3.UP * 0.05, Vector3.ONE * radius * 0.6, K.FLAT, t, 2.4, {"fin": 0.03, "fout": 0.7, "priority": -1})
	_light(root, Vector3.UP * 3.0, p.lamp, 2.0, radius + 5.0, t, 0.8)


static func star(parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	if not owns_star(skill) or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	if not VfxBudget.can_decorate(STAR_HEADROOM[VfxBudget.quality()]):
		return
	var fn := "star_" + String(skill.id)
	if has_art(fn):
		(LunarSkillArt as Script).callv(fn, [parent, skill, point, index, source])


static func star_thousand_crescents(parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 6.5))
	var root := _world(parent, Vector3(point.x, 0, point.z), 1.8, "Thousand%d" % index)
	if not root:
		return
	var back := Vector3(source.x - point.x, 0, source.z - point.z)
	var dir := -back.normalized() if back.length() > 0.3 else Vector3(0, 0, 1)
	var side := dir.cross(Vector3.UP).normalized()
	if index == 0:
		_sigil(root, Vector3.ZERO, radius, p, 0.0, 1.6, 12, 0.6, 0.5)
	var fx := _fx(root)
	var n := fx.n_of(9, 5)
	var drops := []
	var data := []
	for k in n:
		var f := float(k) / float(maxi(n - 1, 1)) - 0.5
		var spot := side * f * radius * 1.4 + dir * (radius * 0.25 * (float(index) - 1.0) + 0.6 * sin(f * PI * 2.0))
		var from := back + Vector3.UP * 4.5 + side * f * 2.0
		var t := 0.025 * float(k)
		drops.append(K.falling(spot + Vector3.UP * 0.4, (spot - from).normalized(), 0.85, f * 2.0))
		data.append(Color(t, K.rand(float(k + index * 9)), 0, 0))
		fx.tracer(from.lerp(spot, 0.35), spot + Vector3.UP * 0.3, 0.3, p.light, t + 0.04, 0.03, 0.2, 1.0)
		fx.flash(spot + Vector3.UP * 0.3, 1.0, p.light, t + 0.14, 0.22)
		fx.ring(spot, 0.9, p.deep, t + 0.14, 0.35)
	if not K.lean():
		root.swarm(Meshes.get_mesh("blade"), K.SOLID, (p.blade as Dictionary).merged({"motion": 1, "travel": 5.0, "flight": 0.14, "stick": 1.0, "hold": 0.35, "accelerate": 0.3}), drops, data, 0.0, 1.0, {"fin": 0.005, "fout": 0.05})
	fx.ring(Vector3.ZERO, radius * (0.7 + 0.15 * float(index)), p.light, 0.12, 0.5, Vector3.UP, 0.6)
	fx.stardust(Vector3.ZERO, radius * 0.7, 10, p.accent, 0.1, 0.9, 1.8)
	if index >= 2:
		fx.feathers(Vector3.ZERO, radius * 0.6, 10, p.feather, 0.15, 1.6, 0.9, 3.0)
		_afterglow(fx, Vector3.ZERO, radius * 0.7, p, 0.4, 1.2)
	fx.flush()
	_slash(root, Vector3.UP * 0.07, radius * 0.6, p.deep, Vector3.UP, atan2(dir.x, dir.z) + (0.4 if index % 2 == 0 else -0.4), 0.12, 0.9, 0.8)


static func triple_moons(source: Vector3, point: Vector3) -> Array:
	var d := Vector3(point.x - source.x, 0, point.z - source.z)
	var dir := d.normalized() if d.length() > 0.3 else Vector3(0, 0, 1)
	var out := []
	for k in 3:
		out.append(Vector3(source.x, 0, source.z) - dir * 0.6 + dir * 1.3 * float(k) + Vector3.UP * (3.6 + 0.45 * float(k)))
	return out


static func star_triple_moon_beam(parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	var p := pal(side_of(skill))
	var moons := triple_moons(source, point)
	var root := _world(parent, Vector3(source.x, 0, source.z), 2.0, "TripleMoon%d" % index)
	if not root:
		return
	var base := Vector3(source.x, 0, source.z)
	var hit := point + Vector3.UP * 1.1 - base
	var last := index >= 5
	if index == 0:
		for k in 3:
			var at: Vector3 = moons[k] - base
			_moon(root, at, 0.55 + 0.08 * float(k), p.moon, p.light if k != 1 else p.accent, 0.05 * float(k), 1.5, {"grow": 0.2, "from": 0.1})
	var fx := _fx(root)
	if last:
		var fuse: Vector3 = moons[1] - base
		for k in 3:
			var at: Vector3 = moons[k] - base
			fx.tracer(at, fuse, 0.25, p.accent, 0.0, 0.03, 0.2, 1.2)
			fx.flash(at, 2.2, p.light, 0.0, 0.3)
		fx.tracer(fuse, hit, 0.4, p.light, 0.04, 0.04, 0.45, 1.6)
		fx.tracer(fuse, hit, 1.3, p.deep, 0.04, 0.04, 0.5, 0.9)
		fx.flash(hit, 3.6, p.light, 0.08, 0.36)
		fx.sparks(hit, 22, p.accent, 0.08, 9.0, 0.6, 0.18, Vector3.UP, 1.0)
		fx.ring(Vector3(hit.x, 0, hit.z), 3.2, p.light, 0.08, 0.6, Vector3.UP, 0.6)
		fx.stardust(Vector3(hit.x, 0, hit.z), 1.6, 14, p.accent, 0.1, 1.0, 2.2)
		_afterglow(fx, Vector3(hit.x, 0, hit.z), 1.8, p, 0.3, 1.2)
		_light(root, hit, p.lamp, 2.8, 7.0, 0.08, 0.5)
	else:
		var at: Vector3 = moons[index % 3] - base
		var pal_: Dictionary = p.light if index % 2 == 0 else p.accent
		fx.flash(at, 1.4, pal_, 0.0, 0.22)
		fx.tracer(at, hit, 0.16, pal_, 0.0, 0.03, 0.22, 1.4)
		fx.tracer(at, hit, 0.5, p.deep, 0.0, 0.03, 0.24, 0.8)
		fx.flash(hit, 1.4, pal_, 0.04, 0.24)
		fx.sparks(hit, 8, pal_, 0.04, 7.0, 0.4, 0.14, Vector3.UP, 0.9)
	fx.flush()


static func star_moonveil_aegis(parent: Node3D, skill: Dictionary, point: Vector3, _index: int, _source: Vector3) -> void:
	var p := pal(side_of(skill))
	var radius := clampf(float(skill.get("radius", 8.0)) * 0.55, 3.0, 5.0)
	var root := _world(parent, Vector3(point.x, 0, point.z), 2.6, "Moonveil")
	if not root:
		return
	_sigil(root, Vector3.ZERO, radius, p, 0.0, 2.4, 12, 0.4, 0.45)
	var xforms := []
	var data := []
	var n := 8 if K.lean() else 14
	for k in n:
		var a := TAU * float(k) / float(n)
		var basis := Basis(Vector3.UP, a) * Basis(Vector3.BACK, PI * 0.5)
		xforms.append(Transform3D(basis.scaled(Vector3.ONE * 0.75), Vector3(sin(a), 0, cos(a)) * radius + Vector3.UP * 1.0))
		data.append(Color(0.03 * float(k), K.rand(float(k)), 0, 0))
	root.swarm(Meshes.get_mesh("blade"), K.SOLID, (p.blade as Dictionary).merged({"motion": 2, "hold": 2.0}), xforms, data, 0.0, 2.4, {"spin": Vector3(0, 0.5, 0), "fin": 0.05, "fout": 0.4})
	root.add(K.mesh("sphere"), _lit(), (p.light as Dictionary).merged({"mode": 15, "p1": 2.0, "gain": 0.55}), Vector3.ZERO, Vector3(radius, radius * 0.62, radius), Vector3.ZERO, 0.2, 2.2,
		{"grow": 0.45, "from": 0.4, "fin": 0.15, "fout": 0.6})
	_moon(root, _sky(root, 5.6, 1.0), 0.9, p.moon, p.accent, 0.0, 2.2)
	var fx := _fx(root)
	fx.ring(Vector3.ZERO, radius * 1.15, p.light, 0.25, 0.7, Vector3.UP, 0.6)
	fx.feathers(Vector3.ZERO, radius * 0.7, 12, p.feather, 0.3, 2.0, 0.9, 3.4)
	fx.stardust(Vector3.ZERO, radius * 0.9, 18, p.light, 0.2, 1.4, 2.8)
	fx.flush()


static func star_sea_of_stars(parent: Node3D, skill: Dictionary, point: Vector3, index: int, _source: Vector3) -> void:
	var p := pal(side_of(skill))
	var radius := float(skill.get("radius", 7.5))
	var root := _world(parent, Vector3(point.x, 0, point.z), 2.6, "StarSea%d" % index)
	if not root:
		return
	var last := index >= 4
	if index == 0:
		_night(root, radius, p, 0.0, 2.4)
		_sigil(root, Vector3.ZERO, radius * 0.6, p, 0.1, 2.2, 12, 0.3, 0.0)
	var fx := _fx(root)
	var n := fx.n_of(10 if not last else 16, 4)
	for k in n:
		var spot := K.scatter(k + index * 5, n, radius * 0.85, float(index))
		var from := spot + Vector3(-2.5, 7.0, -1.5)
		var t := 0.02 * float(k)
		fx.tracer(from, spot, 0.14, p.light, t, 0.05, 0.2, 1.5)
		fx.tracer(from, spot, 0.5, p.deep, t, 0.05, 0.24, 0.8)
		fx.flash(spot + Vector3.UP * 0.3, 1.2, p.accent if k % 2 == 0 else p.light, t + 0.2, 0.25)
		fx.ring(spot, 1.0, p.light, t + 0.2, 0.4)
	fx.stardust(Vector3.ZERO, radius * 0.85, 12, p.light, 0.1, 1.0, 2.0)
	if last:
		fx.flash(Vector3.UP * 1.0, 6.0, p.light, 0.25, 0.4)
		fx.ring(Vector3.ZERO, radius * 1.25, p.accent, 0.25, 0.8, Vector3.UP, 0.6)
		fx.sparks(Vector3.UP * 0.6, 24, p.light, 0.25, 9.0, 0.7, 0.2, Vector3.UP, 1.0)
		_afterglow(fx, Vector3.ZERO, radius * 0.8, p, 0.5, 1.4)
		_light(root, Vector3.UP * 2.0, p.lamp, 2.6, radius + 4.0, 0.25, 0.6)
	fx.flush()
