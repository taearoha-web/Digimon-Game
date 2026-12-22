class_name MechanicSkillArt
extends RefCounted

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Fx := preload("res://combat/mechanic_art/mech_fx.gd")
const Meshes := preload("res://combat/mechanic_art/mech_meshes.gd")
const Emblems := preload("res://combat/skill_art/_emblems.gd")
## The painted stroke and star of the basic attack (the arcana kits' ink and toon).
const Strokes := preload("res://combat/skill_art/_shade.gd")
const BRASS_CUT := {"c_core": Color("fff8dc"), "c_body": Color("ff9a1e"), "c_edge": Color("5a2408"), "core": 0.32, "ink": 0.14, "brush": 0.55}
const VOLT_CUT := {"c_core": Color.WHITE, "c_body": Color("2a9aff"), "c_edge": Color("0e2468"), "core": 0.34, "ink": 0.14, "brush": 0.7}

const SPARK := {"c_core": Color("fff6d0"), "c_mid": Color("ffc23a"), "c_edge": Color("a0501a")}
const FIRE := {"c_core": Color("fff0b0"), "c_mid": Color("ff7a1a"), "c_edge": Color("8a1a0a")}
const ELEC := {"c_core": Color("f0fbff"), "c_mid": Color("4ac8ff"), "c_edge": Color("1a4aa8")}

const ELEC_DEEP := {"c_core": Color("9ae0ff"), "c_mid": Color("2a8aff"), "c_edge": Color("0a2a8a")}
const BRASS := {"c_core": Color("ffe9b0"), "c_mid": Color("e0a050"), "c_edge": Color("6a3a10")}
const STEEL := {"c_core": Color("ffffff"), "c_mid": Color("a8c8e8"), "c_edge": Color("3a5a8a")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("8a4a1a")}
const REDLINE := {"c_core": Color("ffe0d0"), "c_mid": Color("ff4a2a"), "c_edge": Color("6a0a0a")}
const HEAL := {"c_core": Color("f4fff4"), "c_mid": Color("7aef9a"), "c_edge": Color("1a6a3a")}

const SHADE := {"c_core": Color("3a2a1a"), "c_mid": Color("241a10"), "c_edge": Color("100a06")}

const BRASS_LOOK := {"glow": Color("ffd890"), "rim": 0.7, "shadow": Color("4a2a10"), "tint": Color("ffffff"), "ember": Color("ffb050")}
const HOT_LOOK := {"glow": Color("ffb060"), "rim": 1.1, "shadow": Color("5a1a08"), "tint": Color("ffa070"), "ember": Color("ff7a2a")}
const GOLD_LOOK := {"glow": Color("fff0a0"), "rim": 1.1, "shadow": Color("6a3a10"), "tint": Color("ffe39a"), "ember": Color("ffd25a")}
const STEEL_LOOK := {"glow": Color("d8ecff"), "rim": 0.8, "shadow": Color("2a3a5a"), "tint": Color("ffffff"), "ember": Color("a8d8ff")}
const ELEC_LOOK := {"glow": Color("8ae0ff"), "rim": 1.3, "shadow": Color("1a2a5a"), "tint": Color("d8ecff"), "ember": Color("6ad0ff")}

const LAMP_FIRE := Color("ffb060")
const LAMP_ELEC := Color("8ad8ff")
const LAMP_GOLD := Color("ffe0a0")

const HAND := Vector3(0.3, 1.25, 0.45)

const STAR_HEADROOM := [10, 16, 30]

const STARS := ["bomb_barrage", "piston_crusher", "war_machine_frame", "sky_turret"]
const OWN := ["forge_god_hammer", "iron_titan_judgment", "eternal_engine"]
static var _link_frame := -1
static var _link_index := 0
static var _arts := {}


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
	return not skill.is_empty() and _family(skill) == "mechanic"


static func owns_line(skill: Dictionary) -> bool:
	return owns(skill) and not skill.has("star")


static func owns_star(skill: Dictionary) -> bool:
	return owns(skill) and skill.has("star") and String(skill.get("id", "")) in STARS


static func _family(skill: Dictionary) -> String:
	if String(skill.get("class", "")) == "mechanic":
		return "mechanic"
	var id := String(skill.get("id", ""))
	if id in OWN or id in STARS:
		return "mechanic"
	return SkillShow.family_of(skill)


static func has_art(fn: String) -> bool:
	if _arts.is_empty():
		for m in (MechanicSkillArt as Script).get_script_method_list():
			_arts[String(m.name)] = true
	return _arts.has(fn)


static func pal_of(skill: Dictionary) -> Array:
	match String(skill.get("id", "")):
		"spark_hammer", "god_engine", "titan_golem", "world_forge", "bomb_barrage":
			return [SPARK, GOLD, GOLD_LOOK, LAMP_GOLD]
		"thunder_hammer", "magnet_spark", "magnetic_storm", "sky_turret":
			return [ELEC, ELEC, ELEC_LOOK, LAMP_ELEC]
		"forge_breaker", "gear_bomb", "cluster_bomb", "furnace_blast", "redline_engine":
			return [FIRE, FIRE, HOT_LOOK, LAMP_FIRE]
		"steel_plating", "titan_plating", "war_machine_frame":
			return [STEEL, STEEL, STEEL_LOOK, Color("d8ecff")]
	return [BRASS, BRASS, BRASS_LOOK, LAMP_GOLD]


static func _root(parent: Node3D, at: Vector3, source: Vector3, seconds: float, label: String) -> K:
	return K.open(parent, at, seconds, "Mech_" + label, source)


static func _world(parent: Node3D, at: Vector3, seconds: float, label: String) -> K:
	var root := K.open(parent, at, seconds, "Mech_" + label, at)
	if root:
		root.rotation = Vector3.ZERO
	return root


static func _on_caster(parent: Node3D, origin: Vector3, aim: Vector3, seconds: float, label: String) -> K:
	var d := aim - origin
	d.y = 0.0
	return _root(parent, Vector3(origin.x, origin.y, origin.z), origin - (d if d.length() > 0.05 else Vector3(0, 0, 1)), seconds, label)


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


static func _chop(fwd: Vector3, roll := 0.0) -> Vector3:
	var f := Vector3(fwd.x, 0, fwd.z).normalized() if Vector2(fwd.x, fwd.z).length() > 0.01 else Vector3(0, 0, 1)
	var basis := Basis(f, Vector3.DOWN, f.cross(Vector3.DOWN)).rotated(f, roll)
	return basis.get_euler()


static func _seal(root: K, at: Vector3, radius: float, pal: Dictionary, look: Dictionary, start: float, seconds: float, spin := 0.6, shade := 0.5) -> void:
	if shade > 0.0:
		root.add(K.mesh("quad"), K.VEIL, SHADE.merged({"mode": 0, "p1": 0.7, "gain": shade}), at + Vector3.UP * 0.03, Vector3.ONE * radius * 1.1, K.FLAT, start, seconds,
			{"grow": 0.25, "from": 0.4, "fin": 0.12, "fout": 0.35, "priority": -2})
	root.add(Meshes.get_mesh("gear"), K.SOLID, look, at + Vector3.UP * 0.05, Vector3(radius * 0.62, radius * 0.62, 0.35), K.FLAT, start, seconds,
		{"grow": 0.25, "from": 0.3, "fin": 0.1, "fout": 0.3, "spin": Vector3(0, spin, 0)})
	root.add(K.mesh("quad"), _lit(), pal.merged({"mode": 5, "p1": 24.0, "gain": 0.9}), at + Vector3.UP * 0.07, Vector3.ONE * radius, K.FLAT, start, seconds,
		{"grow": 0.3, "from": 0.3, "fin": 0.05, "fout": 0.3, "spin": Vector3(0, -spin * 0.5, 0)})


static func _swoosh(root: K, at: Vector3, size: float, pal: Dictionary, fwd: Vector3, start: float, seconds := 0.4, gain := 1.1, roll := 0.0) -> void:
	root.add(Meshes.get_mesh("swoosh"), _lit(), pal.merged({"mode": 16, "p1": 6.0, "p2": 1.0, "gain": gain}), at, Vector3.ONE * size, _chop(fwd, roll), start, seconds,
		{"fin": 0.01, "fout": seconds * 0.5})


static func _hammer(root: K, at: Vector3, size: float, look: Dictionary, yaw: float, swing: Array, start: float, seconds: float, o := {}) -> void:
	root.add(Meshes.get_mesh("hammer"), K.SOLID, look, at, Vector3.ONE * size, Vector3(0, yaw, 0), start, seconds,
		{"rot_curve": swing, "fin": 0.04, "fout": 0.15}.merged(o, true))


## The skill's great sign (combat/skill_art/_emblems.gd) facing the camera.
static func _sign(root: K, kind: String, at: Vector3, size: float, start: float, seconds: float, o := {}) -> void:
	root.add(Emblems.get_mesh(kind), K.SOLID, Emblems.LOOK, at, Vector3.ONE * size, Vector3.ZERO, start, seconds,
		{"grow": 0.14, "from": 0.35, "fin": 0.03, "fout": 0.22, "yaw_cam": true}.merged(o, true))


## A great outlined sledge comes down across the picture onto the shoulder of the foe at the
## root's origin: from the caster's side, so its body and its bar stay in sight. Its head
## paints a crescent behind it.
static func _sledge(root: K, kind: String, size: float, seconds := 0.6) -> void:
	var cam := root.toward_camera()
	var right := (-cam).cross(Vector3.UP)
	var turn := PI / 4.0
	var head := Vector2(-0.35, 1.25) - Vector2(cos(turn), -sin(turn)) * 0.86 * size
	var grip := head - Vector2(sin(turn), cos(turn)) * 2.13 * size
	var at := right * grip.x + Vector3.UP * grip.y + cam * 0.8
	var swing := {"grow": 0.05, "from": 0.8, "rot_axis": Vector3.BACK, "rot_curve": [0.0, 0.75, 0.06, -turn - 0.12, 0.12, -turn + 0.1, 0.2, -turn, seconds, -turn], "fin": 0.01, "fout": 0.16}
	_sign(root, kind + "_wake", at - cam * 0.05, size, 0.0, 0.34, swing)
	_sign(root, kind, at, size, 0.0, seconds, swing)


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


static func _crater(fx: Fx, at: Vector3, radius: float, pal: Dictionary, delay: float) -> void:
	fx.ring(at, radius, pal, delay, 0.55, Vector3.UP, 0.6)
	fx.scorch(at, radius * 0.55, delay, 1.8)
	fx.steam_ring(at, radius * 0.55, delay + 0.02, 0.8, Fx.SMOKE)


static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, duration: float, visual: Node) -> void:
	_toon = not skill.has("star")
	_do_anticipate(parent, skill, origin, aim, duration, visual)
	_toon = false


static func _do_anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, duration: float, visual: Node) -> void:
	if not owns_line(skill) or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var time := maxf(duration, 0.1)
	var p := pal_of(skill)
	var root := _on_caster(parent, origin, aim, time + 0.15, "Windup_" + String(skill.id))
	if root:
		if is_instance_valid(visual) and visual is Node3D:
			root.bind(visual as Node3D, String(skill.id), time + 0.15, time)
		var tier := mini(int(skill.get("level", 1)) / 20, 5)
		_seal(root, Vector3.ZERO, 1.0 + 0.12 * float(tier), p[1], p[2], 0.0, time + 0.15, 1.4, 0.35)
		var fx := _fx(root)
		fx.gather(HAND, 1.3, 8, p[0], 0.0, minf(time, 0.45))
		fx.flush()
	var fn := "windup_" + String(skill.id)
	if has_art(fn):
		(MechanicSkillArt as Script).callv(fn, [parent, skill, origin, aim, time, visual])


static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, landing: float) -> void:
	_toon = not skill.has("star")
	_do_play(parent, skill, center, origin, landing)
	_toon = false


static func _do_play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, landing: float) -> void:
	if not owns_line(skill) or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var art := "art_" + String(skill.id)
	if has_art(art):
		(MechanicSkillArt as Script).callv(art, [parent, skill, center, origin, maxf(landing, 0.0)])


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
	var p := pal_of(skill)
	var fx := _fx(root)
	fx.flash(Vector3.ZERO, 0.9, p[0], 0.0, 0.22)
	fx.sparks(Vector3.ZERO, 6, p[0], 0.0, 6.0, 0.4, 0.13, Vector3.UP, 1.0)
	fx.flush()


## The basic attack: a hot brass stroke knocks a cog loose, a great cog bites through the foe,
## then a charged blue stroke. Drawn at the foe ([param to]); three pieces, no lamp.
static func basic(parent: Node3D, to: Vector3, combo: int) -> void:
	var look := posmod(combo, 3)
	var art := Strokes.beat(parent, {"id": "mechanic_basic"}, to, 0.44, "Blow")
	if art == null:
		return
	var eye := Strokes.eye(art)
	var right := Vector3.UP.cross(eye)
	var mid := eye * 0.6
	var bite := look == 1
	var size := 0.52 if bite else 0.3
	var hop := right * (1.0 if bite else 0.9) + Vector3.UP * (0.0 if bite else 0.35)
	if not bite:
		Strokes.slash(art, VOLT_CUT if look == 2 else BRASS_CUT, mid, 1.0, 0.75 if look == 2 else -0.6, 0.38, {"draw": 0.06, "hold": 0.12, "wipe": 0.18}, 0.42)
	K.layer(art, Meshes.get_mesh("gear"), K.SOLID, STEEL_LOOK if look == 2 else GOLD_LOOK, mid * 1.15 - (right * 0.5 if bite else Vector3.ZERO), Vector3.ONE * size, Vector3(-0.3, Strokes.yaw_to_eye(art), 0), 0.36, {"initial": 0.7, "grow_time": 0.2, "fade_in": 0.001, "decay": 0.75, "travel": hop, "turn": Vector3(0, 0, -4.5)})
	Strokes.toon(art, Strokes.pow_star("mech%d" % int(look == 2), Color.WHITE, Color("4ac8ff") if look == 2 else Color("ffc23a"), Color("123a8a") if look == 2 else Color("7a2e0a"), 7, 0.4), mid * 1.05, 0.6, Vector3(-0.35, Strokes.yaw_to_eye(art), 0.4 * look), 0.2, {"pop": 0.05, "decay": 0.5})
	Strokes.M.show(art)


static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	_toon = not skill.has("star")
	_do_link(parent, skill, from, to)
	_toon = false


static func _do_link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	var frame := Engine.get_process_frames()
	_link_index = _link_index + 1 if frame == _link_frame else 0
	_link_frame = frame
	var delay := 0.07 * float(mini(_link_index, 10))
	var storm := String(skill.get("id", "")) == "magnetic_storm"
	var d := to - from
	var flight := clampf(d.length() / 22.0, 0.08, 0.3)
	var root := _world(parent, from, delay + flight + 0.8, "Spark_" + String(skill.get("id", "")))
	if not root:
		return
	root.add(K.mesh("sphere"), _lit(), ELEC.merged({"mode": 15, "gain": 0.6}), Vector3.ZERO, Vector3.ONE * (0.42 if storm else 0.3), Vector3.ZERO, delay, flight + 0.05,
		{"travel": d, "tw": Vector2(delay, delay + flight), "ease": 2, "fin": 0.02, "fout": 0.05})
	root.add(K.mesh("quad"), _lit(), ELEC.merged({"mode": 9, "billboard": true, "gain": 1.1}), Vector3.ZERO, Vector3.ONE * (0.9 if storm else 0.65), Vector3.ZERO, delay, flight + 0.05,
		{"travel": d, "tw": Vector2(delay, delay + flight), "ease": 2, "fin": 0.02, "fout": 0.05})
	var fx := _fx(root)
	fx.arc(Vector3.ZERO, d, ELEC, delay + flight * 0.5, 0.22, 0.5 if storm else 0.4, 1.2)
	if storm:
		fx.arc(Vector3.UP * 0.3, d + Vector3.UP * 0.2, STEEL, delay + flight * 0.6, 0.2, 0.35, 1.0)
		fx.ring(Vector3(d.x, d.y - 1.0, d.z), 1.2, ELEC, delay + flight, 0.4)
		fx.dazed(d + Vector3.UP * 0.9, SPARK, delay + flight + 0.05)
	fx.flash(d, 1.1 if storm else 0.85, ELEC_DEEP, delay + flight, 0.24)
	fx.sparks(d, 8, ELEC_DEEP, delay + flight, 6.0, 0.45, 0.13, Vector3.UP, 1.0)
	fx.flush()


static func art_spark_hammer(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, center, 1.3, "SparkHammer")
	if not root:
		return
	var fwd := _forward(origin, center)
	_sledge(root, "sledge", 1.0)
	var fx := _fx(root)
	fx.flash(Vector3.UP * 0.9, 1.4, SPARK, 0.04, 0.26)
	fx.sparks(Vector3.UP * 0.8, 14, SPARK, 0.04, 8.0, 0.5, 0.16, Vector3.UP + fwd * 0.4, 0.9)
	fx.ring(Vector3.UP * 0.05, 1.3, BRASS, 0.04, 0.4)
	fx.debris(Vector3.UP * 0.8, 3, BRASS_LOOK, 0.04, 1.6, 0.18, 0.4)
	fx.flush()
	_light(root, Vector3.UP * 1.0, LAMP_GOLD, 1.6, 5.0, 0.04, 0.3)


static func windup_thunder_hammer(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.12, "ThunderCharge")
	if not root:
		return
	var at := HAND + Vector3(0, 0.95, -0.1)
	root.add(Meshes.get_mesh("gear"), K.SOLID, ELEC_LOOK, at, Vector3.ONE * 0.42, Vector3(0, 0.5, 0), 0.0, time + 0.1,
		{"grow": time * 0.5, "from": 0.2, "spin": Vector3(0, 0, 14.0), "fin": 0.04, "fout": 0.08})
	root.add(K.mesh("quad"), _lit(), ELEC.merged({"mode": 0, "billboard": true, "p1": 1.6, "gain": 0.8}), at, Vector3.ONE * 0.8, Vector3.ZERO, time * 0.2, time * 0.9,
		{"grow": time * 0.6, "from": 0.2, "fin": 0.04, "fout": 0.06})
	var fx := _fx(root)
	fx.arc(at, HAND, ELEC, time * 0.35, 0.16, 0.25, 1.1)
	fx.arc(at + Vector3(0.2, 0.1, 0), HAND + Vector3(0, 0.1, 0.1), ELEC, time * 0.7, 0.16, 0.25, 1.1)
	fx.flush()


static func art_thunder_hammer(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, center, 1.4, "ThunderHammer")
	if not root:
		return
	var fwd := _forward(origin, center)
	_sledge(root, "sledge_volt", 1.2)
	root.add(K.mesh("bolt"), _lit(), ELEC_DEEP.merged({"mode": 13, "gain": 1.4}), Vector3.UP * 0.2, Vector3(1.5, 0.85, 1.5), Vector3.ZERO, 0.02, 0.36, {"fin": 0.01, "fout": 0.12})
	var fx := _fx(root)
	fx.flash(Vector3.UP * 1.0, 1.8, ELEC_DEEP, 0.03, 0.3)
	fx.pool(Vector3.ZERO, 1.6, ELEC_DEEP, 0.03, 0.5)
	for k in 4:
		var a := TAU * float(k) / 4.0 + 0.4
		var out := Vector3(sin(a), 0, cos(a))
		fx.arc(Vector3.UP * 0.15, out * 1.9 + Vector3.UP * 0.1, ELEC, 0.05 + 0.03 * float(k), 0.2, 0.3, 1.0)
	fx.sparks(Vector3.UP * 0.9, 12, ELEC_DEEP, 0.03, 7.5, 0.45, 0.15, Vector3.UP, 1.0)
	fx.dazed(Vector3.UP * 2.0, SPARK, 0.1)
	fx.flush()
	_light(root, Vector3.UP * 1.5, LAMP_ELEC, 2.2, 6.0, 0.02, 0.3)


static func windup_forge_breaker(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.1, "BreakerCharge")
	if not root:
		return
	_hammer(root, Vector3(0.2, 0.9, -0.2), 0.75, HOT_LOOK, 0.0, [0.0, -0.2, time, -0.9], 0.0, time + 0.08, {"grow": time * 0.6, "from": 0.3})
	var fx := _fx(root)
	fx.steam(Vector3(0.2, 2.6, -0.6), 3, time * 0.3, 0.5, 0.5, 1.4, 0.3, Fx.SMOKE)
	fx.sparks(Vector3(0.2, 2.8, -0.7), 6, FIRE, time * 0.4, 3.0, 0.4, 0.12, Vector3.UP, 0.8)
	fx.flush()


static func art_forge_breaker(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, center, 1.9, "ForgeBreaker")
	if not root:
		return
	var fwd := _forward(origin, center)
	_sledge(root, "sledge_hot", 1.4, 0.7)
	var fx := _fx(root)
	fx.fireball(Vector3.UP * 0.6, 1.2, 0.06, 0.0, 4)
	fx.ring(Vector3.UP * 0.05, 2.2, FIRE, 0.06, 0.5, Vector3.UP, 0.5)
	fx.sparks(Vector3.UP * 0.5, 16, FIRE, 0.06, 9.0, 0.6, 0.17, Vector3.UP, 1.0)
	fx.steam(Vector3.ZERO, 4, 0.35, 0.9, 0.7, 1.2, 0.8)
	_shards(fx, Vector3.UP * 0.9, 4, 0.08)
	fx.flush()
	_light(root, Vector3.UP * 1.0, LAMP_FIRE, 2.4, 6.0, 0.06, 0.4)


static func _shards(fx: Fx, at: Vector3, n: int, delay: float) -> void:
	var count := fx.n_of(n, 2)
	for k in count:
		var a := TAU * float(k) / float(count) + 0.7
		var out := Vector3(sin(a), 0, cos(a))
		var land := Vector3(at.x, 0.1, at.z) + out * 1.6
		var dir := (land - at).normalized()
		var factor := land.distance_to(at) / (10.0 * 0.3)
		fx._put("shred", Meshes.get_mesh("plate"), K.SOLID, STEEL_LOOK.merged({"motion": 1, "travel": 10.0, "flight": 0.3, "stick": 1.0, "hold": 0.5}),
			K.falling(land, dir, 0.3, float(k)), delay, 0.95, factor)


static func _clamp_plates(root: K, rings: Array, per: int, look: Dictionary, start: float) -> float:
	var go := 0.24
	for r in rings.size():
		var y := float(rings[r])
		for k in per:
			var a := TAU * float(k) / float(per) + float(r) * PI / float(per)
			var out := Vector3(sin(a), 0, cos(a))
			var t := start + 0.03 * float(k) + 0.08 * float(r)
			root.add(Meshes.get_mesh("plate"), K.SOLID, look, out * 2.2 + Vector3.UP * (y + 0.6), Vector3.ONE * 0.75, Vector3(0, a, 0), t, 0.75,
				{"travel": out * -1.65 + Vector3.DOWN * 0.6, "tw": Vector2(t, t + go), "ease": 1, "fin": 0.04, "fout": 0.25})
	return start + go + 0.08 * float(rings.size() - 1)


static func art_steel_plating(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 1.5, "SteelPlating")
	if not root:
		return
	_seal(root, Vector3.ZERO, 1.6, STEEL, STEEL_LOOK, 0.0, 1.2, 0.8, 0.4)
	var lock := _clamp_plates(root, [1.0], 5, STEEL_LOOK, 0.0)
	_sign(root, "shield", Vector3.UP * 3.1 - root.toward_camera() * 0.9, 0.95, 0.0, 1.2)
	var fx := _fx(root)
	fx.ring(Vector3.UP * 1.0, 1.1, SPARK, lock, 0.35)
	fx.sparks(Vector3.UP * 1.0, 10, SPARK, lock, 5.0, 0.4, 0.13, Vector3.UP, 1.0)
	fx.steam(Vector3.UP * 0.4, 4, lock + 0.05, 0.8, 0.6, 1.1, 0.7)
	fx.flush()


static func windup_reinforced_frame(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.12, "FrameCharge")
	if not root:
		return
	for k in 3:
		var a := TAU * float(k) / 3.0
		var out := Vector3(sin(a), 0, cos(a))
		root.add(Meshes.get_mesh("gear"), K.SOLID, BRASS_LOOK, out * 1.15 + Vector3.UP * 0.4, Vector3.ONE * 0.38, Vector3(0, a, 0), 0.0, time + 0.1,
			{"travel": Vector3.UP * 0.9, "tw": Vector2(0.0, time), "ease": 2, "spin": Vector3(0, 0, 6.0 * (1.0 if k % 2 == 0 else -1.0)), "grow": time * 0.5, "from": 0.2, "fout": 0.05})


static func art_reinforced_frame(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 1.6, "ReinforcedFrame")
	if not root:
		return
	_seal(root, Vector3.ZERO, 1.9, BRASS, BRASS_LOOK, 0.0, 1.4, 0.6, 0.45)
	var fx := _fx(root)
	var cam := root.toward_camera()
	for k in 3:
		var a := TAU * float(k) / 3.0 + atan2(cam.x, cam.z) + PI / 3.0
		var out := Vector3(sin(a), 0, cos(a))
		var at := out * 1.15 + Vector3.UP * 1.3
		root.add(Meshes.get_mesh("gear"), K.SOLID, BRASS_LOOK, at, Vector3.ONE * 0.38, Vector3(0, a, 0), 0.0, 1.0,
			{"travel": -out * 0.35, "tw": Vector2(0.0, 0.12), "ease": 1, "fin": 0.01, "fout": 0.3})
		fx.sparks(at - out * 0.35, 5, SPARK, 0.12, 4.5, 0.35, 0.12, out, 0.7)
	var lock := _clamp_plates(root, [0.7, 1.3], 4, BRASS_LOOK, 0.05)
	_sign(root, "engine_shield", Vector3.UP * 3.1 - cam * 0.9, 0.98, 0.0, 1.3)
	fx.ring(Vector3.UP * 0.06, 1.9, BRASS, lock, 0.45)
	fx.steam(Vector3.UP * 0.3, 5, lock + 0.05, 0.9, 0.7, 1.2, 0.9)
	fx.flush()


static func windup_titan_plating(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.15, "TitanPlatingCharge")
	if not root:
		return
	root.add(K.mesh("column"), _lit(), STEEL.merged({"mode": 3, "p1": 2.5, "p2": 0.5, "gain": 0.45}), Vector3.ZERO, Vector3(1.0, 4.5, 1.0), Vector3.ZERO, 0.0, time + 0.15,
		{"grow": time * 0.5, "from": 0.3, "fin": 0.04, "fout": 0.12})


static func art_titan_plating(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 1.8, "TitanPlating")
	if not root:
		return
	_seal(root, Vector3.ZERO, 2.2, STEEL, STEEL_LOOK, 0.0, 1.6, 0.6, 0.45)
	var look := STEEL_LOOK.merged({"tint": Color("f6f9ff"), "rim": 1.1, "glow": Color("f0f8ff")})
	var lock := _clamp_plates(root, [0.6, 1.25], 5, look, 0.0)
	_sign(root, "titan_helm", Vector3.UP * 3.15 - root.toward_camera() * 0.9, 1.05, 0.0, 1.5)
	root.add(K.mesh("column"), _lit(), STEEL.merged({"mode": 3, "p1": 2.5, "p2": 0.5, "gain": 0.4}), Vector3.ZERO, Vector3(0.9, 5.0, 0.9), Vector3.ZERO, lock, 0.9,
		{"to": Vector3(0.4, 1.0, 0.4), "fin": 0.02, "fout": 0.4})
	var fx := _fx(root)
	for k in fx.n_of(6, 3):
		var a := TAU * float(k) / 6.0
		fx._put("heal", K.mesh("quad"), _lit(), HEAL.merged({"mode": 12, "billboard": true, "gain": 1.1, "life": 1.0, "drift": Vector3(0, 1.2, 0)}),
			K.card(Vector3(sin(a) * 0.8, 0.6 + 0.3 * float(k % 2), cos(a) * 0.8), 0.28), lock + 0.05 * float(k), 1.0)
	fx.ring(Vector3.UP * 0.06, 2.2, STEEL, lock, 0.5, Vector3.UP, 0.6)
	fx.sparks(Vector3.UP * 1.2, 12, SPARK, lock, 5.5, 0.45, 0.13, Vector3.UP, 1.0)
	fx.steam(Vector3.UP * 0.3, 5, lock + 0.05, 0.9, 0.7, 1.2, 0.9)
	fx.flush()
	_light(root, Vector3.UP * 1.5, Color("e8f2ff"), 1.8, 6.0, lock, 0.5)


static func _bomb_spots(n: int, radius: float, phase := 0.3) -> Array:
	var out := []
	for k in n:
		var a := TAU * float(k) / float(n) + phase
		out.append(Vector3(sin(a), 0, cos(a)) * radius * (0.55 + 0.12 * float(k % 2)))
	return out


static func _lob_bombs(root: K, from: Vector3, spots: Array, size: float, start: float, land: float, lob := 2.2) -> void:
	for k in spots.size():
		var spot: Vector3 = spots[k]
		var t0 := start + 0.025 * float(k)
		root.add(Meshes.get_mesh("bomb"), K.SOLID, BRASS_LOOK, from, Vector3.ONE * size, Vector3(0, float(k), 0), t0, land - t0 + 0.02,
			{"travel": spot + Vector3.UP * 0.3 - from, "tw": Vector2(t0, land), "lob": lob, "spin": Vector3(5.0, 0, 3.0), "fin": 0.02, "fout": 0.02})


static func windup_gear_bomb(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.1, "BombThrow")
	if not root:
		return
	_lob_bombs(root, HAND, _bomb_spots(6 if not K.lean() else 4, float(skill.get("radius", 4.5))), 0.55, time * 0.15, time)


static func art_gear_bomb(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var radius := float(skill.get("radius", 4.5))
	var root := _world(parent, origin, 1.8, "GearBomb")
	if not root:
		return
	var fx := _fx(root)
	var spots := _bomb_spots(6 if not K.lean() else 4, radius)
	for k in spots.size():
		fx.fireball((spots[k] as Vector3) + Vector3.UP * 0.5, 1.0, 0.0, 0.0, 3)
	fx.ring(Vector3.UP * 0.06, radius, FIRE, 0.02, 0.5, Vector3.UP, 0.6)
	fx.debris(Vector3.UP * 0.6, 4, BRASS_LOOK, 0.02, radius * 0.7, 0.2, 0.5)
	fx.flush()
	_light(root, Vector3.UP * 1.2, LAMP_FIRE, 2.2, radius + 3.0, 0.0, 0.35)


static func windup_cluster_bomb(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var radius := float(skill.get("radius", 6.0))
	var root := _on_caster(parent, origin, aim, time + 0.1, "ClusterThrow")
	if not root:
		return
	var top := Vector3(0, 3.6, 0.4)
	var split := time * 0.5
	root.add(Meshes.get_mesh("bomb"), K.SOLID, BRASS_LOOK, HAND, Vector3.ONE * 1.0, Vector3.ZERO, 0.0, split + 0.02,
		{"travel": top - HAND, "tw": Vector2(0.0, split), "ease": 2, "spin": Vector3(3.0, 0, 2.0), "fin": 0.02, "fout": 0.02})
	var fx := _fx(root)
	fx.flash(top, 1.6, FIRE, split, 0.25)
	fx.sparks(top, 10, SPARK, split, 6.0, 0.4, 0.14, Vector3.UP, 1.0)
	fx.flush()
	_lob_bombs(root, top, _bomb_spots(8 if not K.lean() else 5, radius, 0.0), 0.45, split, time, 0.8)


static func art_cluster_bomb(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var radius := float(skill.get("radius", 6.0))
	var root := _world(parent, origin, 2.0, "ClusterBomb")
	if not root:
		return
	var fx := _fx(root)
	var spots := _bomb_spots(8 if not K.lean() else 5, radius, 0.0)
	for k in spots.size():
		fx.fireball((spots[k] as Vector3) + Vector3.UP * 0.45, 0.85, 0.01 * float(k), 0.0, 3)
	fx.ring(Vector3.UP * 0.06, radius, FIRE, 0.02, 0.55, Vector3.UP, 0.6)
	fx.steam_ring(Vector3.ZERO, radius * 0.6, 0.15, 1.1)
	fx.flush()
	_light(root, Vector3.UP * 1.2, LAMP_FIRE, 2.4, radius + 3.0, 0.0, 0.4)


static func windup_furnace_blast(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.1, "FurnaceCharge")
	if not root:
		return
	var at := Vector3(0, 2.4, 0.2)
	root.add(Meshes.get_mesh("ball"), K.SOLID, HOT_LOOK.merged({"heat": 0.0}), Vector3(0, 1.3, 0.3), Vector3.ONE * 0.4, Vector3.ZERO, 0.0, time + 0.06,
		{"travel": at - Vector3(0, 1.3, 0.3), "tw": Vector2(0.0, time * 0.6), "ease": 2, "spin": Vector3(0, 3.0, 0), "fin": 0.03, "fout": 0.03,
		"curves": {"heat": [0.0, 0.0, time, 0.7]}})
	root.add(K.mesh("quad"), _lit(), FIRE.merged({"mode": 2, "p1": 10.0, "p2": 0.4, "gain": 0.7}), at, Vector3.ONE * 1.3, Vector3.ZERO, time * 0.4, time * 0.62,
		{"grow": time * 0.5, "from": 0.3, "yaw_cam": true, "fin": 0.04, "fout": 0.04})
	var fx := _fx(root)
	fx.gather(at, 2.0, 12, FIRE, time * 0.2, time * 0.8)
	fx.flush()


static func art_furnace_blast(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var radius := float(skill.get("radius", 7.0))
	var root := _world(parent, origin, 2.2, "FurnaceBlast")
	if not root:
		return
	var fx := _fx(root)
	# The furnace goes up behind its smith: he stands black against it.
	fx.fireball(Vector3.UP * 1.9 - root.toward_camera() * 1.9, 2.3, 0.0, 0.0, 6)
	var n := fx.n_of(8, 5)
	for k in n:
		var a := TAU * float(k) / float(n)
		fx.fireball(Vector3(sin(a), 0, cos(a)) * radius * 0.7 + Vector3.UP * 0.5, 1.0, 0.08 + 0.015 * float(k), 0.0, 3)
	fx.ring(Vector3.UP * 0.06, radius, FIRE, 0.05, 0.6, Vector3.UP, 0.7)
	fx.ring(Vector3.UP * 0.07, radius * 0.6, SPARK, 0.0, 0.45)
	fx.scorch(Vector3.ZERO, radius * 0.38, 0.02, 1.4)
	fx.debris(Vector3.UP * 1.0, 6, BRASS_LOOK, 0.02, radius * 0.7, 0.22, 0.6)
	fx.flush()
	_light(root, Vector3.UP * 2.0, LAMP_FIRE, 3.0, radius + 4.0, 0.0, 0.5)


static func _cannon(parent: Node3D, origin: Vector3, aim: Vector3, time: float, label: String, mount: Vector3, size: float, lands: Array, times: Array, ball: String, ball_size: float, lob: float) -> K:
	var root := _on_caster(parent, origin, aim, time + 0.25, label)
	if not root:
		return null
	var dist := Vector2(aim.x - origin.x, aim.z - origin.z).length()
	var pitch := -clampf(0.25 + dist * 0.025, 0.25, 0.6)
	root.add(Meshes.get_mesh("cannon"), K.SOLID, BRASS_LOOK, mount, Vector3.ONE * size, Vector3(pitch, 0, 0), 0.0, time + 0.22,
		{"grow": 0.12, "from": 0.2, "fin": 0.04, "fout": 0.12})
	var muzzle := mount + Vector3(0, -sin(pitch) * 1.42, cos(pitch) * 1.42) * size
	var fx := _fx(root)
	fx.steam(mount + Vector3(0, 0.4 * size, -0.2 * size), 2, 0.05, 0.6, 0.45 * size, 1.4, 0.15)
	var inv := root.global_basis.inverse()
	for i in lands.size():
		var land: Vector3 = inv * ((lands[i] as Vector3) - root.global_position)
		var arrive := float(times[i])
		var flight := minf(0.42, arrive * 0.8)
		var fire := arrive - flight
		fx.flash(muzzle, 0.9 * size, FIRE, fire, 0.2)
		fx.jet(muzzle, Vector3(0, -sin(pitch), cos(pitch)), 1.2, fire, 0.6, 0.55 * size)
		root.add(Meshes.get_mesh(ball), K.SOLID, BRASS_LOOK.merged({"tint": Color("dddddd")}), muzzle, Vector3.ONE * ball_size, Vector3(pitch, 0, 0), fire, flight + 0.02,
			{"travel": land + Vector3.UP * 0.3 - muzzle, "tw": Vector2(fire, arrive), "lob": lob, "fin": 0.01, "fout": 0.02, "spin": Vector3(0, 0, 4.0) if ball == "ball" else Vector3.ZERO})
	fx.flush()
	return root


static func windup_steam_cannon(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	_cannon(parent, origin, aim, time, "SteamCannon", Vector3(0.5, 1.95, -0.1), 0.85, [aim], [time], "ball", 0.32, 2.4)


static func art_steam_cannon(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, _landing: float) -> void:
	var radius := float(skill.get("radius", 4.5))
	var root := _world(parent, Vector3(center.x, 0, center.z), 1.8, "SteamBlast")
	if not root:
		return
	var fx := _fx(root)
	fx.fireball(Vector3.UP * 0.6, 1.4, 0.0, 0.0, 5)
	fx.steam_ring(Vector3.ZERO, radius * 0.6, 0.04, 0.9)
	fx.ring(Vector3.UP * 0.06, radius, BRASS, 0.02, 0.5, Vector3.UP, 0.6)
	fx.debris(Vector3.UP * 0.6, 3, BRASS_LOOK, 0.02, radius * 0.6, 0.2, 0.5)
	fx.flush()
	_light(root, Vector3.UP * 1.0, LAMP_FIRE, 2.0, radius + 3.0, 0.0, 0.35)


static func pressure_spots(origin: Vector3, center: Vector3, radius: float) -> Array:
	var fwd := _forward(origin, center)
	var side := fwd.cross(Vector3.UP).normalized()
	var c := Vector3(center.x, 0, center.z)
	return [c + side * radius * 0.42 - fwd * radius * 0.15, c - side * radius * 0.42 + fwd * radius * 0.2, c]


static func windup_pressure_cannon(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var radius := float(skill.get("radius", 7.0))
	var root := _cannon(parent, origin, aim, time, "PressureCannon", Vector3(0.55, 2.0, -0.1), 1.0, pressure_spots(origin, aim, radius), [time - 0.12, time - 0.06, time], "ball", 0.36, 2.8)
	if not root:
		return
	root.add(Meshes.get_mesh("gauge"), K.SOLID, BRASS_LOOK, Vector3(-0.35, 2.6, -0.2), Vector3.ONE * 0.28, Vector3(0, 0, 0), 0.0, time + 0.2,
		{"grow": 0.12, "from": 0.2, "yaw_cam": true})
	root.add(Meshes.get_mesh("needle"), K.SOLID, BRASS_LOOK, Vector3(-0.35, 2.6, -0.2), Vector3.ONE * 0.28, Vector3.ZERO, 0.0, time + 0.2,
		{"grow": 0.12, "from": 0.2, "yaw_cam": true, "rot_curve": [0.0, 2.2, time, -1.4], "rot_axis": Vector3(0, 0, 1)})


static func art_pressure_cannon(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var radius := float(skill.get("radius", 7.0))
	var root := _world(parent, Vector3(center.x, 0, center.z), 2.2, "PressureBlast")
	if not root:
		return
	var fx := _fx(root)
	var spots := pressure_spots(origin, center, radius)
	for i in spots.size():
		var at: Vector3 = (spots[i] as Vector3) - root.global_position
		var lag := 0.06 * float(i) - 0.12
		fx.fireball(Vector3(at.x, 0.6, at.z), 1.25, maxf(lag, 0.0), 0.0, 4)
	fx.ring(Vector3.UP * 0.06, radius, STEEL, 0.02, 0.55, Vector3.UP, 0.6)
	fx.steam(Vector3.ZERO, 8, 0.15, 1.6, 1.4, 0.35, radius * 0.6)
	fx.flush()
	_light(root, Vector3.UP * 1.0, LAMP_FIRE, 2.2, radius + 3.0, 0.0, 0.4)


static func windup_siege_cannon(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _cannon(parent, origin, aim, time, "SiegeCannon", Vector3(-0.9, 1.6, -1.2), 2.1, [aim], [time], "shell", 0.85, 4.0)
	if not root:
		return
	_seal(root, Vector3(-0.9, 0, -1.2), 1.4, BRASS, BRASS_LOOK, 0.0, time + 0.2, 1.0, 0.4)
	var fx := _fx(root)
	fx.steam(Vector3(-0.9, 0.3, -1.2), 4, 0.0, 0.7, 0.8, 1.2, 0.8)
	fx.flush()


static func art_siege_cannon(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, _landing: float) -> void:
	var radius := float(skill.get("radius", 8.0))
	var root := _world(parent, Vector3(center.x, 0, center.z), 2.4, "SiegeBlast")
	if not root:
		return
	var fx := _fx(root)
	fx.fireball(Vector3.UP * 1.0, 2.6, 0.0, 0.0, 6)
	_crater(fx, Vector3.ZERO, radius, FIRE, 0.02)
	fx.ring(Vector3.UP * 0.08, radius * 0.6, BRASS, 0.12, 0.5)
	fx.smoke(Vector3.UP * 1.5, 1.2, 5, 0.3, 1.6, 2.0)
	fx.debris(Vector3.UP * 0.8, 6, BRASS_LOOK, 0.02, radius * 0.6, 0.24, 0.6)
	_shards(fx, Vector3.UP * 1.0, 5, 0.04)
	fx.dazed(Vector3.UP * 2.6, SPARK, 0.15)
	fx.flush()
	_light(root, Vector3.UP * 1.5, LAMP_FIRE, 3.0, radius + 4.0, 0.0, 0.5)


static func windup_magnet_spark(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.12, "MagnetCharge")
	if not root:
		return
	var at := Vector3(0.0, 2.75, 0.3)
	root.add(Meshes.get_mesh("magnet"), K.SOLID, BRASS_LOOK.merged({"tint": Color("ffffff"), "ember": Color("8ae0ff")}), at, Vector3.ONE * 0.8, Vector3(0, 0, 0), 0.0, time + 0.1,
		{"grow": time * 0.4, "from": 0.2, "yaw_cam": true, "fin": 0.04, "fout": 0.06})
	var fx := _fx(root)
	fx.arc(at + Vector3(-0.28, -0.35, 0), at + Vector3(0.28, -0.35, 0), ELEC, time * 0.3, 0.2, 0.2, 1.1)
	fx.arc(at + Vector3(-0.28, -0.35, 0), at + Vector3(0.28, -0.35, 0), ELEC, time * 0.65, 0.2, 0.2, 1.1)
	fx.flush()


static func art_magnet_spark(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _on_caster(parent, origin, center, 0.7, "MagnetSpark")
	if not root:
		return
	var at := Vector3(0.0, 2.75, 0.3)
	root.add(Meshes.get_mesh("magnet"), K.SOLID, BRASS_LOOK.merged({"tint": Color("ffffff"), "ember": Color("8ae0ff")}), at, Vector3.ONE * 0.8, Vector3.ZERO, 0.0, 0.6,
		{"yaw_cam": true, "fin": 0.01, "fout": 0.25})
	var fx := _fx(root)
	fx.flash(at + Vector3.DOWN * 0.4 - root.toward_camera() * 0.3, 1.3, ELEC_DEEP, 0.0, 0.26)
	fx.ring(Vector3.UP * 0.06, 1.3, ELEC, 0.0, 0.35)
	fx.flush()


static func windup_magnetic_storm(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.2, "StormCharge")
	if not root:
		return
	var at := Vector3(0, 3.2, 0.2)
	root.add(Meshes.get_mesh("magnet"), K.SOLID, BRASS_LOOK.merged({"tint": Color("ffffff"), "ember": Color("8ae0ff")}), at, Vector3.ONE * 1.15, Vector3.ZERO, 0.0, time + 0.18,
		{"grow": time * 0.4, "from": 0.2, "yaw_cam": true, "travel": Vector3.UP * 0.4, "tw": Vector2(0.0, time), "ease": 2, "fin": 0.04, "fout": 0.1})
	var ball := at + Vector3(0, -0.4, 0)
	root.add(K.mesh("sphere"), _lit(), ELEC.merged({"mode": 15, "gain": 0.6}), ball, Vector3.ONE * 0.5, Vector3.ZERO, time * 0.3, time * 0.85,
		{"grow": time * 0.6, "from": 0.2, "travel": Vector3.UP * 0.4, "tw": Vector2(0.0, time), "ease": 2, "fin": 0.04, "fout": 0.1})
	var fx := _fx(root)
	fx.gather(ball, 2.4, 14, ELEC, time * 0.2, time * 0.8)
	fx.arc(at + Vector3(-0.5, -0.6, 0), at + Vector3(0.5, -0.6, 0), ELEC, time * 0.45, 0.2, 0.3, 1.1)
	fx.arc(at + Vector3(-0.5, -0.6, 0), at + Vector3(0.5, -0.6, 0), ELEC, time * 0.8, 0.2, 0.3, 1.1)
	fx.flush()


static func art_magnetic_storm(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _on_caster(parent, origin, center, 1.0, "MagneticStorm")
	if not root:
		return
	var at := Vector3(0, 3.6, 0.2)
	root.add(Meshes.get_mesh("magnet"), K.SOLID, BRASS_LOOK.merged({"tint": Color("ffffff"), "ember": Color("8ae0ff")}), at, Vector3.ONE * 1.15, Vector3.ZERO, 0.0, 0.7,
		{"yaw_cam": true, "fin": 0.01, "fout": 0.3})
	var fx := _fx(root)
	fx.flash(at + Vector3.DOWN * 0.45 - root.toward_camera() * 0.4, 2.0, ELEC_DEEP, 0.0, 0.3)
	for k in 5:
		var a := TAU * float(k) / 5.0
		fx.arc(at + Vector3.DOWN * 0.4, Vector3(sin(a) * 2.2, 0.1, cos(a) * 2.2), ELEC, 0.02 * float(k), 0.22, 0.3, 1.0)
	fx.ring(Vector3.UP * 0.06, 2.4, ELEC, 0.02, 0.45, Vector3.UP, 0.6)
	fx.flush()
	_light(root, at, LAMP_ELEC, 2.0, 7.0, 0.0, 0.35)


static func _engine(root: K, look: Dictionary, jet: Dictionary, gear_size: float, start: float, seconds: float, puffs := 3) -> void:
	var cam := root.toward_camera()
	var back := -cam
	var side := cam.cross(Vector3.UP).normalized()
	for s in [-1.0, 1.0]:
		var at: Vector3 = back * 0.35 + side * s * 0.38 + Vector3.UP * 1.55
		root.add(Meshes.get_mesh("pipe"), K.SOLID, look, at, Vector3(0.8, 0.9, 0.8), Vector3(0, 0, -s * 0.2), start, seconds,
			{"grow": 0.15, "from": 0.2, "fin": 0.03, "fout": 0.25})
	root.add(Meshes.get_mesh("gear"), K.SOLID, look, back * 0.6 + Vector3.UP * 1.75, Vector3.ONE * gear_size, Vector3(0, atan2(back.x, back.z), 0), start, seconds,
		{"grow": 0.2, "from": 0.2, "spin": Vector3(0, 0, 4.0), "fin": 0.03, "fout": 0.25})
	var fx := _fx(root)
	for k in puffs:
		for s in [-1.0, 1.0]:
			var mouth: Vector3 = back * 0.35 + side * s * 0.38 + Vector3(0, 2.5, 0) + side * s * 0.18
			fx.jet(mouth, Vector3(s * 0.25, 1.0, 0), 1.2, start + 0.12 + 0.22 * float(k), 0.55, 0.45, jet)
	fx.flush()


static func windup_overdrive(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.12, "OverdriveCharge")
	if root:
		_engine(root, BRASS_LOOK, Fx.STEAM, 0.9, 0.0, time + 0.1, 1)


static func art_overdrive(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 1.6, "Overdrive")
	if not root:
		return
	_engine(root, BRASS_LOOK, Fx.STEAM, 1.05, 0.0, 1.2, 3) # a great cog turns behind the driver
	var fx := _fx(root)
	fx.ring(Vector3.UP * 0.06, 1.8, BRASS, 0.0, 0.4, Vector3.UP, 0.6)
	fx.steam_ring(Vector3.ZERO, 1.7, 0.0, 0.5)
	fx.sparks(Vector3.UP * 1.3, 10, SPARK, 0.05, 5.0, 0.4, 0.13, Vector3.UP, 1.0)
	fx.flush()


static func _gauge(root: K, at: Vector3, size: float, from: float, to: float, swing: float, start: float, seconds: float) -> void:
	var o := {"grow": 0.12, "from": 0.2, "yaw_cam": true, "fin": 0.03, "fout": 0.2}
	root.add(Meshes.get_mesh("gauge"), K.SOLID, BRASS_LOOK, at, Vector3.ONE * size, Vector3.ZERO, start, seconds, o)
	root.add(Meshes.get_mesh("needle"), K.SOLID, BRASS_LOOK, at, Vector3.ONE * size, Vector3.ZERO, start, seconds,
		o.merged({"rot_curve": [0.0, from, swing, to, swing + 0.06, to + 0.12, swing + 0.12, to], "rot_axis": Vector3(0, 0, 1)}))


static func windup_redline_engine(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.12, "RedlineCharge")
	if root:
		_gauge(root, Vector3(0, 2.9, 0), 0.5, 2.2, 0.0, time, 0.0, time + 0.1)


static func art_redline_engine(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 1.6, "RedlineEngine")
	if not root:
		return
	_gauge(root, Vector3(0, 2.9, 0), 0.5, 0.0, -1.5, 0.15, 0.0, 1.0)
	_engine(root, HOT_LOOK, Fx.FIRE, 1.2, 0.0, 1.2, 3)
	var fx := _fx(root)
	fx.flash(Vector3.UP * 1.3 - root.toward_camera() * 0.9, 2.6, REDLINE, 0.12, 0.3)
	fx.ring(Vector3.UP * 0.06, 2.0, REDLINE, 0.12, 0.45, Vector3.UP, 0.6)
	fx.sparks(Vector3.UP * 1.3, 12, FIRE, 0.12, 6.0, 0.45, 0.14, Vector3.UP, 1.0)
	fx.flush()
	_light(root, Vector3.UP * 1.5, Color("ff7a5a"), 1.8, 5.0, 0.12, 0.4)


static func windup_god_engine(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	var root := _on_caster(parent, origin, aim, time + 0.12, "GodEngineCharge")
	if not root:
		return
	var core := Vector3(0, 1.35, 0.42)
	root.add(K.mesh("quad"), _lit(), GOLD.merged({"mode": 2, "p1": 12.0, "p2": 0.35, "gain": 0.7}), core, Vector3.ONE * 1.0, Vector3.ZERO, 0.0, time + 0.1,
		{"grow": time * 0.7, "from": 0.2, "yaw_cam": true, "fin": 0.04, "fout": 0.05})
	root.add(Meshes.get_mesh("gear"), K.SOLID, GOLD_LOOK, core, Vector3.ONE * 0.25, Vector3.ZERO, 0.0, time + 0.1,
		{"grow": time * 0.6, "from": 0.2, "yaw_cam": true, "spin": Vector3(0, 0, 8.0), "fin": 0.04, "fout": 0.05})
	var fx := _fx(root)
	fx.gather(core, 1.8, 12, GOLD, 0.0, time)
	fx.flush()


static func art_god_engine(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var root := _world(parent, origin, 2.0, "GodEngine")
	if not root:
		return
	_seal(root, Vector3.ZERO, 2.2, GOLD, GOLD_LOOK, 0.0, 1.8, 0.7, 0.45)
	root.add(K.mesh("column"), _lit(), GOLD.merged({"mode": 3, "p1": 2.5, "p2": 0.5, "gain": 0.4}), Vector3.ZERO, Vector3(1.0, 5.5, 1.0), Vector3.ZERO, 0.0, 1.2,
		{"grow": 0.25, "from": 0.3, "fin": 0.02, "fout": 0.5})
	var orbit := _world(parent, origin + Vector3.UP * 1.4, 1.8, "GodEngineOrbit")
	if orbit:
		orbit.rotation = Vector3(0.3, 0, 0.15)
		for k in 3:
			var a := TAU * float(k) / 3.0
			orbit.add(Meshes.get_mesh("gear"), K.SOLID, GOLD_LOOK, Vector3(sin(a), 0, cos(a)) * 1.3, Vector3.ONE * 0.36, Vector3(0, a, 0), 0.0, 1.7,
				{"grow": 0.3, "from": 0.2, "spin": Vector3(0, 0, 6.0), "fin": 0.04, "fout": 0.4})
		orbit.create_tween().tween_property(orbit, "rotation:y", TAU * 1.2, 1.8)
	var fx := _fx(root)
	fx.flash(Vector3(0, 1.35, 0) - root.toward_camera() * 0.9, 3.0, GOLD, 0.0, 0.4)
	fx.ring(Vector3.UP * 0.06, 2.4, GOLD, 0.0, 0.5, Vector3.UP, 0.6)
	fx.motes(Vector3.ZERO, 1.6, 12, GOLD, 0.1, 1.3, 1.6)
	fx.flush()
	_light(root, Vector3.UP * 1.6, LAMP_GOLD, 2.2, 6.0, 0.0, 0.6)


static func _workshop(parent: Node3D, origin: Vector3, center: Vector3, count: int, big: bool, label: String) -> void:
	var root := _on_caster(parent, origin, center, 1.8, label)
	if not root:
		return
	var light: Dictionary = GOLD if big else BRASS
	var look: Dictionary = GOLD_LOOK if big else BRASS_LOOK
	_seal(root, Vector3.ZERO, 1.8 if big else 1.4, light, look, 0.0, 1.4, 0.9, 0.45)
	var fx := _fx(root)
	var spots := [Vector3(1.6, 0, 0.6)] if count < 2 else [Vector3(1.7, 0, 0.5), Vector3(-1.7, 0, 0.5)]
	for spot in spots:
		var s: Vector3 = spot
		root.add(K.mesh("column"), _lit(), light.merged({"mode": 3, "p1": 2.5, "p2": 0.5, "gain": 0.45}), s, Vector3(0.7, 4.0, 0.7) * (1.2 if big else 1.0), Vector3.ZERO, 0.0, 0.7,
			{"fin": 0.02, "fout": 0.3, "to": Vector3(0.4, 1.0, 0.4)})
		for k in 3:
			fx.flash(s + Vector3(0.3 * float(k - 1), 0.6 + 0.5 * float(k), 0.2), 0.7, ELEC if k % 2 == 0 else SPARK, 0.15 + 0.12 * float(k), 0.16)
			fx.sparks(s + Vector3(0.3 * float(k - 1), 0.6 + 0.5 * float(k), 0.2), 5, SPARK, 0.15 + 0.12 * float(k), 4.0, 0.35, 0.11, Vector3.UP, 1.0)
		fx.steam(s, 4, 0.1, 0.9, 0.8, 1.0, 0.6)
		fx.ring(s + Vector3.UP * 0.05, 1.5 if big else 1.2, light, 0.05, 0.45)
	fx.flush()
	_light(root, Vector3.UP * 1.5, LAMP_GOLD, 1.8, 6.0, 0.05, 0.5)


static func art_iron_golem(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	_workshop(parent, origin, center, 1, false, "IronGolem")


static func art_titan_golem(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _landing: float) -> void:
	_workshop(parent, origin, center, 2, true, "TitanGolem")


static func _giant_swing(parent: Node3D, origin: Vector3, aim: Vector3, time: float, look: Dictionary, size: float, light: Dictionary, label: String, linger: float) -> void:
	var fwd := _forward(origin, aim)
	var target := Vector3(aim.x, 0, aim.z)
	var reach := 2.75 * size
	var down := acos(clampf((0.53 * size - 0.35) / reach, -1.0, 1.0))
	var grip := target - fwd * reach * sin(down) + Vector3.UP * 0.35
	var root := _world(parent, grip, time + linger + 0.1, label)
	if not root:
		return
	var yaw := atan2(fwd.x, fwd.z)
	var rise := time * 0.62
	_hammer(root, Vector3.ZERO, size, look, yaw, [0.0, -0.2, rise, -0.75, time, down + 0.12, time + 0.08, down], 0.0, time + linger,
		{"grow": rise, "from": 0.25, "fout": 0.3})
	_swoosh(root, Vector3.ZERO, reach * 1.02, light, fwd, time - 0.16, 0.36, 1.0)
	var fx := _fx(root)
	fx.gather(Vector3.UP * reach, 2.4, 12, light, rise * 0.5, rise)
	fx.flush()


static func windup_grand_hammer(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float, _visual: Node) -> void:
	_giant_swing(parent, origin, aim, time, BRASS_LOOK, 1.9, BRASS, "GrandSwing", 0.45)


static func art_grand_hammer(parent: Node3D, skill: Dictionary, center: Vector3, _origin: Vector3, _landing: float) -> void:
	var radius := float(skill.get("radius", 7.0))
	var root := _world(parent, Vector3(center.x, 0, center.z), 2.2, "GrandHammer")
	if not root:
		return
	var fx := _fx(root)
	_crater(fx, Vector3.ZERO, radius, BRASS, 0.0)
	fx.flash(Vector3.UP * 0.8, 2.4, SPARK, 0.0, 0.3)
	fx.sparks(Vector3.UP * 0.6, 18, SPARK, 0.0, 9.0, 0.55, 0.17, Vector3.UP, 1.0)
	fx.debris(Vector3.UP * 0.8, 6, BRASS_LOOK, 0.0, radius * 0.6, 0.24, 0.6)
	fx.dazed(Vector3.UP * 2.4, SPARK, 0.12)
	fx.flush()
	_light(root, Vector3.UP * 1.0, LAMP_GOLD, 2.6, radius + 3.0, 0.0, 0.45)


static func grooves(fx: Fx, at: Vector3, n: int, reach: float, delay: float, life := 1.6) -> void:
	for k in n:
		var a := TAU * float(k) / float(n) + 0.25
		var out := Vector3(sin(a), 0, cos(a))
		var long := reach * (0.75 + 0.25 * K.rand(float(k) * 3.3))
		var mid := at + out * long * 0.5 + Vector3.UP * 0.06
		var xf := Transform3D(Basis.from_euler(Vector3(-PI / 2, a + PI, 0)) * Basis.from_scale(Vector3(0.32, long * 0.5, 1.0)), mid)
		fx._put("gv|%.2f" % life, K.mesh("quad"), _lit(), FIRE.merged({"mode": 16, "p1": 3.0, "p2": 1.0, "gain": 1.1, "life": life}), xf, delay + 0.02 * float(k), life)
		fx.scorch(at + out * long * 0.5, long * 0.5, delay + 0.02 * float(k), life, Vector2(0.28, 1.0), a)
		fx.fireball(at + out * long + Vector3.UP * 0.4, 0.7, delay + 0.12 + 0.02 * float(k), 0.0, 2)


static func windup_world_forge(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float, visual: Node) -> void:
	var fwd := _forward(origin, aim)
	var slam := Vector3(origin.x, 0, origin.z) + fwd * 1.8
	_giant_swing(parent, origin, slam, time, GOLD_LOOK, 1.5, GOLD, "WorldSwing", 0.5)
	var root := _on_caster(parent, origin, aim, time + 0.1, "WorldHalo")
	if not root:
		return
	var back := -root.toward_camera()
	root.add(Meshes.get_mesh("gear"), K.SOLID, GOLD_LOOK, back * 0.5 + Vector3.UP * 2.9, Vector3.ONE * 0.8, Vector3(0, atan2(back.x, back.z), 0), 0.0, time + 0.08,
		{"grow": time * 0.5, "from": 0.2, "spin": Vector3(0, 0, 3.0), "fin": 0.04, "fout": 0.08})
	root.add(K.mesh("quad"), _lit(), GOLD.merged({"mode": 2, "p1": 16.0, "p2": 0.45, "gain": 0.55}), back * 0.55 + Vector3.UP * 2.9, Vector3.ONE * 2.0, Vector3.ZERO, 0.0, time + 0.08,
		{"grow": time * 0.5, "from": 0.2, "yaw_cam": true, "fin": 0.04, "fout": 0.08})


static func art_world_forge(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _landing: float) -> void:
	var radius := float(skill.get("radius", 9.0))
	var root := _world(parent, Vector3(origin.x, 0, origin.z), 2.6, "WorldForge")
	if not root:
		return
	_seal(root, Vector3.ZERO, radius * 0.5, GOLD, GOLD_LOOK, 0.0, 2.0, 0.4, 0.45)
	var fx := _fx(root)
	grooves(fx, Vector3.ZERO, 6 if K.lean() else 8, radius * 0.95, 0.0)
	fx.ring(Vector3.UP * 0.08, radius, GOLD, 0.0, 0.6, Vector3.UP, 0.7)
	fx.ring(Vector3.UP * 0.09, radius * 0.6, FIRE, 0.08, 0.5)
	fx.flash(Vector3.UP * 1.2 - root.toward_camera() * 1.0, 3.6, GOLD, 0.0, 0.38)
	fx.sparks(Vector3.UP * 0.8, 22, SPARK, 0.0, 10.0, 0.6, 0.18, Vector3.UP, 1.0)
	fx.steam(Vector3.ZERO, 8, 0.4, 1.3, 1.0, 1.0, radius * 0.6)
	fx.flush()
	root.add(K.mesh("column"), _lit(), GOLD.merged({"mode": 3, "p1": 2.5, "p2": 0.5, "gain": 0.45}), Vector3.ZERO, Vector3(1.6, 7.0, 1.6), Vector3.ZERO, 0.0, 1.0,
		{"to": Vector3(0.4, 1.0, 0.4), "fin": 0.02, "fout": 0.4})
	_light(root, Vector3.UP * 1.5, LAMP_FIRE, 3.0, radius + 4.0, 0.0, 0.6)


static func star_windup(parent: Node3D, skill: Dictionary, origin: Vector3, point: Vector3, time: float, visual: Node) -> void:
	if not owns_star(skill) or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var p := pal_of(skill)
	var root := _on_caster(parent, origin, point, time + 0.2, "StarWindup_" + String(skill.id))
	if not root:
		return
	if is_instance_valid(visual) and visual is Node3D:
		root.bind(visual as Node3D, String(skill.id), time + 0.2, time)
	_seal(root, Vector3.ZERO, 2.0, p[1], p[2], 0.0, time + 0.2, 1.2, 0.45)
	var fx := _fx(root)
	fx.gather(HAND, 1.8, 12, p[0], 0.0, time)
	fx.steam(Vector3(0, 1.5, -0.45), 3, 0.0, 0.7, 0.5, 1.6, 0.25)
	match String(skill.id):
		"bomb_barrage":
			for k in 3:
				root.add(Meshes.get_mesh("bomb"), K.SOLID, BRASS_LOOK, Vector3(-0.6 + 0.6 * float(k), 2.6 + 0.2 * float(k % 2), -0.2), Vector3.ONE * 0.6, Vector3.ZERO, 0.05 * float(k), time + 0.1,
					{"grow": 0.2, "from": 0.2, "bob": 0.1, "spin": Vector3(0, 2.0, 0)})
		"piston_crusher":
			root.add(Meshes.get_mesh("piston"), K.SOLID, STEEL_LOOK, Vector3(0, 3.4, 0.6), Vector3.ONE * 0.55, Vector3.ZERO, 0.0, time + 0.1,
				{"grow": time * 0.5, "from": 0.2, "travel": Vector3.UP * 0.5, "tw": Vector2(0.0, time), "ease": 2})
		"war_machine_frame":
			var back := -root.toward_camera()
			root.add(Meshes.get_mesh("gear"), K.SOLID, BRASS_LOOK, back * 0.6 + Vector3.UP * 1.6, Vector3.ONE * 0.6, Vector3(0, atan2(back.x, back.z), 0), 0.0, time + 0.1,
				{"grow": time * 0.6, "from": 0.2, "spin": Vector3(0, 0, 5.0), "fout": 0.05})
		"sky_turret":
			root.add(Meshes.get_mesh("turret"), K.SOLID, STEEL_LOOK, Vector3(0, 1.2, 0), Vector3.ONE * 0.6, Vector3.ZERO, 0.0, time + 0.1,
				{"grow": 0.2, "from": 0.2, "travel": Vector3.UP * 2.6, "tw": Vector2(0.0, time), "ease": 2, "spin": Vector3(0, 1.5, 0)})
	fx.flush()


static func star(parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	if not owns_star(skill) or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	if not VfxBudget.can_decorate(STAR_HEADROOM[VfxBudget.quality()]):
		return
	var fn := "star_" + String(skill.id)
	if has_art(fn):
		(MechanicSkillArt as Script).callv(fn, [parent, skill, point, index, source])


static func star_bomb_barrage(parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	var radius := float(skill.get("radius", 6.5))
	var root := _world(parent, Vector3(point.x, 0, point.z), 1.8, "Barrage%d" % index)
	if not root:
		return
	if index == 0:
		_seal(root, Vector3.ZERO, radius, FIRE, BRASS_LOOK, 0.0, 1.6, 0.4, 0.45)
	var fx := _fx(root)
	var n := fx.n_of(6, 4)
	var drops := []
	var data := []
	var flight := 0.12
	for k in n:
		var spot := K.scatter(k, n, radius * 0.75, float(index) * 1.7)
		var t := 0.02 * float(k)
		drops.append(K.falling(spot + Vector3.UP * 0.3, Vector3(0.15, -1.0, 0.1), 0.7, float(k)))
		data.append(Color(t, K.rand(float(k + index * 7)), 0, 0))
		fx.fireball(spot + Vector3.UP * 0.5, 1.0, t + flight, 0.0, 3)
	if not K.lean():
		root.swarm(Meshes.get_mesh("bomb"), K.SOLID, BRASS_LOOK.merged({"motion": 1, "travel": 7.0, "flight": flight, "stick": 0.0, "accelerate": 0.6}), drops, data, 0.0, 0.6, {"fin": 0.005, "fout": 0.05})
	fx.ring(Vector3.UP * 0.06, radius * (0.7 + 0.15 * float(index)), FIRE, flight, 0.5, Vector3.UP, 0.6)
	if index >= 2:
		fx.smoke(Vector3.UP * 0.8, radius * 0.5, 6, flight + 0.25, 1.4, 1.5)
		fx.debris(Vector3.UP * 0.6, 6, BRASS_LOOK, flight, radius * 0.6, 0.22, 0.6)
	fx.flush()
	_light(root, Vector3.UP * 1.0, LAMP_FIRE, 2.0, radius + 3.0, flight, 0.35)


static func star_piston_crusher(parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	var final := index >= 5
	var root := _world(parent, Vector3(point.x, 0, point.z), 1.4, "Piston%d" % index)
	if not root:
		return
	var size := 1.5 if final else 0.85
	var drop := 0.07
	root.add(Meshes.get_mesh("piston"), K.SOLID, STEEL_LOOK, Vector3.UP * (2.2 * size + 0.05), Vector3.ONE * size, Vector3.ZERO, 0.0, 0.5 if final else 0.32,
		{"travel": Vector3.DOWN * 2.2 * size, "tw": Vector2(0.0, drop), "ease": 1, "fin": 0.01, "fout": 0.15})
	var fx := _fx(root)
	fx.flash(Vector3.UP * 0.5, 1.4 * size, SPARK, drop, 0.22)
	fx.ring(Vector3.UP * 0.06, 1.6 * size, STEEL, drop, 0.4)
	fx.sparks(Vector3.UP * 0.4, 8 if not final else 16, SPARK, drop, 6.0 * size, 0.45, 0.14, Vector3.UP, 1.0)
	fx.jet(Vector3(0.5 * size, 0.2, 0), Vector3(1, 0.3, 0), 1.0, drop, 0.5, 0.4 * size)
	fx.jet(Vector3(-0.5 * size, 0.2, 0), Vector3(-1, 0.3, 0), 1.0, drop, 0.5, 0.4 * size)
	if final:
		fx.fireball(Vector3.UP * 0.6, 1.6, drop, 0.0, 4)
		_shards(fx, Vector3.UP * 1.0, 5, drop)
		fx.scorch(Vector3.ZERO, 1.8, drop, 1.6)
	fx.flush()
	_light(root, Vector3.UP * 1.0, LAMP_GOLD, 1.6 if not final else 2.6, 5.0, drop, 0.3)


static func star_war_machine_frame(parent: Node3D, skill: Dictionary, point: Vector3, _index: int, _source: Vector3) -> void:
	var root := _world(parent, Vector3(point.x, point.y, point.z), 2.0, "WarMachine")
	if not root:
		return
	_seal(root, Vector3.ZERO, 2.4, STEEL, STEEL_LOOK, 0.0, 1.8, 0.6, 0.45)
	var lock := _clamp_plates(root, [0.6, 1.25], 5, STEEL_LOOK, 0.0)
	var cam := root.toward_camera()
	var side := cam.cross(Vector3.UP).normalized()
	for s in [-1.0, 1.0]:
		root.add(Meshes.get_mesh("cannon"), K.SOLID, BRASS_LOOK, side * s * 0.55 + Vector3.UP * 2.0 - cam * 0.1, Vector3.ONE * 0.6, Vector3(-0.3, atan2(cam.x, cam.z), 0), lock, 1.4,
			{"grow": 0.15, "from": 0.2, "fin": 0.04, "fout": 0.3})
	root.add(Meshes.get_mesh("gear"), K.SOLID, BRASS_LOOK, -cam * 0.6 + Vector3.UP * 1.6, Vector3.ONE * 0.75, Vector3(0, atan2(-cam.x, -cam.z), 0), lock, 1.4,
		{"grow": 0.2, "from": 0.2, "spin": Vector3(0, 0, 2.5), "fin": 0.04, "fout": 0.3})
	var fx := _fx(root)
	fx.ring(Vector3.UP * 1.0, 1.3, SPARK, lock, 0.35)
	fx.sparks(Vector3.UP * 1.2, 14, SPARK, lock, 5.5, 0.45, 0.13, Vector3.UP, 1.0)
	fx.steam(Vector3.UP * 0.4, 6, lock + 0.05, 1.0, 0.7, 1.2, 0.9)
	fx.flush()
	_light(root, Vector3.UP * 1.5, Color("e8f2ff"), 1.8, 6.0, lock, 0.4)


static func turret_spot(point: Vector3, source: Vector3) -> Vector3:
	var back := Vector3(source.x - point.x, 0, source.z - point.z)
	var d := back.normalized() if back.length() > 0.3 else Vector3(0, 0, -1)
	return Vector3(point.x, 0, point.z) + d * 1.5 + Vector3.UP * 5.2


static func star_sky_turret(parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	var radius := float(skill.get("radius", 8.0))
	var top := turret_spot(point, source)
	var final := index >= 4
	if index == 0:
		var hang := _world(parent, top, 1.95, "TurretHang")
		if hang:
			hang.add(Meshes.get_mesh("turret"), K.SOLID, STEEL_LOOK, Vector3.ZERO, Vector3.ONE * 1.1, Vector3.ZERO, 0.0, 1.9,
				{"grow": 0.15, "from": 0.4, "spin": Vector3(0, 1.2, 0), "bob": 0.12, "fin": 0.03, "fout": 0.3})
			var steam := _fx(hang)
			steam.steam(Vector3(0, 0.6, 0), 3, 0.0, 0.8, 0.6, 1.0, 0.4)
			steam.flush()
	var root := _world(parent, Vector3(point.x, 0, point.z), 1.2, "TurretWave%d" % index)
	if not root:
		return
	var fx := _fx(root)
	var from := top - root.global_position
	var n := fx.n_of(4 if not final else 6, 3)
	for k in n:
		var spot := Vector3.ZERO if final and k == 0 else K.scatter(k, n, radius * 0.7, float(index) * 2.3)
		var t := 0.03 * float(k)
		var a := TAU * float(k) / 4.0 + PI / 4.0
		var muzzle := from + Vector3(cos(a) * 0.68, -0.9, sin(a) * 0.68) * 1.1
		fx.flash(muzzle, 0.6, ELEC, t, 0.14)
		fx.tracer(muzzle, spot + Vector3.UP * 0.2, 0.22, ELEC, t, 0.05, 0.14, 1.2)
		fx.flash(spot + Vector3.UP * 0.4, 0.9, SPARK, t + 0.06, 0.2)
		fx.ring(spot, 0.9, ELEC, t + 0.06, 0.32)
		fx.sparks(spot + Vector3.UP * 0.3, 4, SPARK, t + 0.06, 4.0, 0.35, 0.12, Vector3.UP, 1.0)
	if final:
		fx.fireball(Vector3.UP * 0.7, 1.8, 0.1, 0.0, 5)
		fx.ring(Vector3.UP * 0.06, radius, ELEC, 0.1, 0.55, Vector3.UP, 0.6)
		fx.dazed(Vector3.UP * 2.0, SPARK, 0.2)
	fx.flush()
	_light(root, Vector3.UP * 1.0, LAMP_ELEC, 1.6 if not final else 2.4, radius + 2.0, 0.05, 0.3)
