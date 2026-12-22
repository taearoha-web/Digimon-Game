class_name GunslingerSkillArt
extends RefCounted
## The gunslinger's (นักแม่นปืน) art: its basic shots and every skill of its 8 lines and its
## four lower star skills, each drawn by ONE function of its own (art_<skill id> /
## star_<skill id>), so each can be reworked alone. The class reads as rune gunnery:
## muzzle glyph circles open before every shot, rune rounds fly as cyan-gold tracers with
## a white core, rails spiral with rune rings and scorch the ground, glyph circles hang in
## the sky and rain real rounds, spectral pistols turn round the shooter, the Rune Chamber
## loads its six rounds into a spinning cylinder, and bullet time greys the world, hangs
## its rounds in the air and lets them go. Black / crimson accents (scorch, the cylinder's
## hub, the eye's slit, the second shock rings) set it apart from the white / gold of the
## priest and the cyan of the mage. A skill that spent the Rune Chamber
## (RuneChamber.prime: "rune_spent") also bursts that many rune rounds out of the
## shooter's cylinder (discharge).
##
## Every skill is drawn in layers: the cast (muzzle glyphs, flashes, sparks), the travel
## (tracers, rails, falling rounds), the impact (flashes, shock rings, spark sprays, a
## light), the ground (glyph circles, scorch, pocks) and an after-glow of motes. The small
## pieces are gathered by GunFx (combat/gunslinger_art/gun_fx.gd) into one MultiMesh per
## kind, so a skill of a hundred pieces costs about a dozen draws and VfxBudget
## decorations; the spray densities follow the quality. The hero objects (a rune round, a
## revolver cylinder, the deadeye's eye, the clock's hands, phantom afterimages, wings of
## light) are GunMeshes (combat/gunslinger_art/gun_meshes.gd).
##
## Built on GodRangedKit roots (combat/god_art/_kit_ranged.gd): every piece is animated in
## its shader on the root's clock and freed with the root. Cosmetic only: it never selects
## victims, deals damage or changes timing (the hero, Companion and Rival own every hit).

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Fx := preload("res://combat/gunslinger_art/gun_fx.gd")
const Meshes := preload("res://combat/gunslinger_art/gun_meshes.gd")
## Palettes (god_glow's core / mid / edge).
const RUNE := {"c_core": Color("f2ffff"), "c_mid": Color("5ae8f0"), "c_edge": Color("1a5aa8")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("c0601a")}
const TIME := {"c_core": Color("fbf6ff"), "c_mid": Color("a88bff"), "c_edge": Color("3a1a8a")}
const RAIL := {"c_core": Color("ffffff"), "c_mid": Color("b8f4ff"), "c_edge": Color("2a7aff")}
const GLYPH := {"c_core": Color("f0fbff"), "c_mid": Color("7ad8ff"), "c_edge": Color("1a3a9a")}
## Saturated variants for the big glyph circles, which would otherwise burn out to white.
const RUNE_DEEP := {"c_core": Color("b8fbff"), "c_mid": Color("2ad0ea"), "c_edge": Color("0a3a8a")}
const GOLD_DEEP := {"c_core": Color("fff0a8"), "c_mid": Color("ffb42a"), "c_edge": Color("9a3a0a")}
const TIME_DEEP := {"c_core": Color("e8dcff"), "c_mid": Color("8a62ff"), "c_edge": Color("2a0a6a")}
## The class's dark accent: crimson rings and sparks.
const CRIMSON := {"c_core": Color("ffe0e0"), "c_mid": Color("ff3a4a"), "c_edge": Color("5a0818")}
## The bullet-time veil: a grey that drains the colour round the mark (god_veil).
const STILL := {"c_core": Color("eeeaf6"), "c_mid": Color("a9a4b8"), "c_edge": Color("4a4660")}
## The space inside the astral rail.
const ASTRAL := {"c_core": Color("ffffff"), "c_mid": Color("6a8aff"), "c_edge": Color("0a0a3a")}
## The spectral pistol's paint (god_solid).
const GUN_LOOK := {"glow": Color("8ff4ff"), "rim": 0.6, "shadow": Color("1a3a6a"), "tint": Color("cfefff"), "ember": Color("5ae8f0")}
## The rune round's paint (god_solid; GunMeshes paints the brass and the rune band).
const ROUND_LOOK := {"glow": Color("ffe7a0"), "rim": 0.7, "shadow": Color("5a3a1a"), "tint": Color("ffffff"), "ember": Color("ffffff")}
## A phantom of the kata (god_solid, half see-through).
const PHANTOM_LOOK := {"glow": Color("c8b4ff"), "rim": 1.0, "shadow": Color("6a4ac8"), "tint": Color("f2ecff"), "ember": Color("b89cff")}
## Self-lit hero objects (the eye, the clock's hands, the cylinder): their own paint.
const LIT_LOOK := {"glow": Color("ffffff"), "rim": 0.5, "shadow": Color("3a2a1a"), "tint": Color("ffffff"), "ember": Color("ffffff")}
## Height of the pistols' muzzles, and how far ahead / aside of the body they sit.
const MUZZLE_Y := 1.2
const MUZZLE_AHEAD := 0.55
const MUZZLE_SIDE := 0.3
## Bullet speed of the tracers (m/s): the flight time the shots land on.
const BULLET_SPEED := 36.0
static var _gun_mesh: Mesh
## The links of one chain arrive in one frame: each later link starts a beat after the
## last, so the round is seen bouncing from foe to foe.
static var _link_frame := -1
static var _link_index := 0


## True while a regular skill (or a basic attack) builds its pieces: its light cards wear the
## painted toon face instead of adding up over the field. Star and god art keep the light.
static var _toon := false


static func _lit() -> Shader:
	return Fx.TOON if _toon else K.GLOW


static func _fx(root: K) -> Fx:
	var fx := Fx.new(root)
	fx.toon = _toon
	return fx


## A regular gunslinger skill (its lines' stages): this art draws its whole show.
static func owns(skill: Dictionary) -> bool:
	return not skill.is_empty() and not skill.has("star") and SkillShow.family_of(skill) == "gunslinger"


## One of the gunslinger's lower star skills (★50-★200; the god skill and the Ascension
## have their own scripts).
static func owns_star(skill: Dictionary) -> bool:
	return not skill.is_empty() and skill.has("star") and not StarSkillData.is_god(skill) and not AscendSkillData.is_ascend(skill) and SkillShow.family_of(skill) == "gunslinger"


# ---------------------------------------------------------------------------
# Shared pieces
# ---------------------------------------------------------------------------

## A root at [param at] whose +Z points from [param source] to it.
static func _root(parent: Node3D, at: Vector3, source: Vector3, seconds: float, label: String) -> K:
	return K.open(parent, at, seconds, "Gunslinger_" + label, source)


## A root at [param at] lined up with the world (offsets are world directions).
static func _world(parent: Node3D, at: Vector3, seconds: float, label: String) -> K:
	return K.open(parent, at, seconds, "Gunslinger_" + label, at)


## A root on the shooter at [param origin] whose +Z points at [param aim].
static func _on_shooter(parent: Node3D, origin: Vector3, aim: Vector3, seconds: float, label: String) -> K:
	var d := aim - origin
	d.y = 0.0
	return _root(parent, origin, origin - (d if d.length() > 0.05 else Vector3(0, 0, 1)), seconds, label)


## The flat way from [param origin] to [param center] (+Z when they meet).
static func _forward(origin: Vector3, center: Vector3) -> Vector3:
	var d := center - origin
	d.y = 0.0
	return d.normalized() if d.length() > 0.3 else Vector3(0, 0, 1)


## Euler angles turning a beam (its +Y) along [param direction].
static func _along(direction: Vector3) -> Vector3:
	var y := direction.normalized()
	var ref := Vector3.UP if absf(y.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var x := ref.cross(y).normalized()
	var z := x.cross(y).normalized()
	return Basis(x, y, z).get_euler()


## Euler angles turning a quad's face (+Z) to look along [param direction].
static func _facing(direction: Vector3) -> Vector3:
	var z := direction.normalized()
	var ref := Vector3.UP if absf(z.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var x := ref.cross(z).normalized()
	var y := z.cross(x).normalized()
	return Basis(x, y, z).get_euler()


## A glyph circle (god_glow mode 17) of [param radius] lying on the ground at [param at].
static func _ground_glyph(root: K, at: Vector3, radius: float, pal: Dictionary, start: float, seconds: float, points := 6, spin := 0.6) -> void:
	root.add(K.mesh("quad"), _lit(), pal.merged({"mode": 17, "p1": float(points), "p2": 3.0, "gain": 0.95}), at + Vector3.UP * 0.06, Vector3.ONE * radius, K.FLAT, start, seconds,
		{"grow": 0.18, "from": 0.35, "fin": 0.05, "fout": 0.3, "spin": Vector3(0, spin, 0)})


## A glyph circle standing in the air, its face along [param direction] (a muzzle glyph,
## the sky glyphs).
static func _air_glyph(root: K, at: Vector3, direction: Vector3, radius: float, pal: Dictionary, start: float, seconds: float, points := 6) -> void:
	root.add(K.mesh("quad"), _lit(), pal.merged({"mode": 17, "p1": float(points), "p2": 5.0, "gain": 1.0}), at, Vector3.ONE * radius, _facing(direction), start, seconds,
		{"grow": 0.1, "from": 0.2, "fin": 0.03, "fout": 0.2})


## A tracer of light (god_glow mode 16 on the beam mesh) drawn out from [param from] to
## [param to], reaching it in [param reach] seconds.
static func _tracer(root: K, from: Vector3, to: Vector3, width: float, pal: Dictionary, start: float, reach: float, linger := 0.12) -> void:
	var d := to - from
	if d.length() < 0.05:
		return
	root.add(K.mesh("beam"), _lit(), pal.merged({"mode": 16, "p1": 6.0, "p2": 1.0, "gain": 1.1}), from, Vector3(width, d.length(), width), _along(d), start, reach * 4.0 + linger,
		{"fin": 0.01, "fout": linger})


## A flash at a point: a soft disc and a four-point star.
static func _flash(root: K, at: Vector3, size: float, pal: Dictionary, start: float, seconds := 0.22) -> void:
	if _toon:
		root.add(K.mesh("quad"), _lit(), pal.merged({"mode": 30, "p1": 11.0, "billboard": true}), at, Vector3.ONE * size * 0.8, Vector3.ZERO, start, seconds, {"grow": seconds * 0.4, "from": 0.4, "fin": 0.01, "fout": 0.02})
		return
	root.add(K.mesh("quad"), _lit(), pal.merged({"mode": 0, "billboard": true, "p1": 1.6, "gain": 0.9}), at, Vector3.ONE * size, Vector3.ZERO, start, seconds, {"grow": seconds * 0.4, "from": 0.4, "fin": 0.01, "fout": seconds * 0.6})
	root.add(K.mesh("quad"), _lit(), pal.merged({"mode": 10, "billboard": true, "gain": 1.0}), at, Vector3.ONE * size * 0.8, Vector3.ZERO, start, seconds * 0.8, {"fin": 0.01, "fout": seconds * 0.5})


## A shock ring on the ground.
static func _shock(root: K, at: Vector3, radius: float, pal: Dictionary, start: float, seconds := 0.5) -> void:
	root.add(K.mesh("quad"), _lit(), pal.merged({"mode": 1, "p1": 1.0, "p2": 0.6, "gain": 0.9}), at + Vector3.UP * 0.08, Vector3.ONE * radius, K.FLAT, start, seconds, {"fin": 0.01})


## A spectral pistol (a solid cartoon body lit by its rim) at [param at], its barrel along
## [param direction].
static func _gun(root: K, at: Vector3, direction: Vector3, size: float, start: float, seconds: float, o := {}) -> void:
	root.add(gun_mesh(), K.SOLID, GUN_LOOK, at, Vector3.ONE * size, _along(direction), start, seconds, {"grow": 0.12, "from": 0.2, "fin": 0.04, "fout": 0.2}.merged(o, true))


## Motes of rune light drifting up round [param at].
static func _motes(root: K, at: Vector3, radius: float, count: int, pal: Dictionary, start: float, seconds: float) -> void:
	var xforms := []
	var customs := []
	for k in VfxBudget.count(count, 4):
		var seed := K.rand(float(k) * 3.7 + radius)
		xforms.append(K.card(at + K.scatter(k, count, radius) + Vector3.UP * (0.2 + seed), 0.1 + 0.08 * seed))
		customs.append(Color(seed * 0.3, seed, 0, 0))
	root.swarm(K.mesh("quad"), _lit(), pal.merged({"mode": 9, "billboard": true, "life": 1.0, "drift": Vector3(0, 1.4, 0), "sway": 0.3}), xforms, customs, start, seconds, {"fin": 0.01})


## A flash of real light at [param at] (high quality only, at most three at once).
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


## The cast of a shot: at each pistol's muzzle a small glyph opens along [param fwd], a
## flash and a cone of sparks (gold right, cyan left). Offsets are the root's.
static func _muzzles(fx: Fx, feet: Vector3, fwd: Vector3, size: float, delay: float, sides := [1.0, -1.0]) -> void:
	var yaw := atan2(fwd.x, fwd.z)
	for side in sides:
		var pal: Dictionary = GOLD if float(side) > 0.0 else RUNE
		var m := muzzle(feet, yaw, float(side))
		fx.glyph(m + fwd * 0.12, 0.42 * size, pal, delay, 0.4, 6, fwd, 6.0)
		fx.flash(m + fwd * 0.22, 0.85 * size, GOLD, delay, 0.24)
		fx.sparks(m + fwd * 0.25, 6, pal, delay, 7.0, 0.35, 0.13 * size, fwd, 0.5)


## A pock where a round strikes the ground: a flash, a shock ring, sparks and a scorch.
static func _pock(fx: Fx, at: Vector3, size: float, pal: Dictionary, delay: float, sparks := 5) -> void:
	fx.flash(at + Vector3.UP * 0.25, 1.0 * size, pal, delay, 0.26)
	fx.ring(at, 0.9 * size, pal, delay, 0.42)
	fx.sparks(at + Vector3.UP * 0.1, sparks, pal, delay, 6.0, 0.45, 0.13, Vector3.UP, 0.8)
	fx.scorch(at, 0.75 * size, delay, 1.6)


## A round's burst on a body (or in the air): flash, sparks, a standing and a lying ring.
static func _burst(fx: Fx, at: Vector3, size: float, pal: Dictionary, delay: float, facing := Vector3.ZERO, sparks := 10) -> void:
	fx.flash(at, 1.4 * size, pal, delay, 0.3)
	fx.flash(at, 0.7 * size, GOLD, delay + 0.03, 0.2)
	fx.sparks(at, sparks, pal, delay, 8.0, 0.5, 0.16, facing if facing != Vector3.ZERO else Vector3.UP, 0.9)
	fx.ring(Vector3(at.x, at.y - 1.0, at.z), 1.5 * size, pal, delay, 0.5)
	if facing != Vector3.ZERO:
		fx.ring(at, 1.0 * size, CRIMSON, delay + 0.02, 0.4, facing, 0.0)


## A swarm of rune rounds (god_solid motion 1): each flies [param travel] metres nose
## first along -(its +Y) and lands on its spot; [param drops] are [spot, direction, delay,
## size] (direction is the way it flies).
static func _rounds(root: K, drops: Array, travel: float, flight: float, stick := false, hold := 0.4) -> void:
	if drops.is_empty():
		return
	var xforms := []
	var customs := []
	var end := 0.0
	for d in drops:
		xforms.append(K.falling(d[0], d[1], float(d[3])))
		customs.append(Color(float(d[2]), K.rand(float(xforms.size())), 0, 0))
		end = maxf(end, float(d[2]))
	root.swarm(Meshes.get_mesh("bullet"), K.SOLID, ROUND_LOOK.merged({"motion": 1, "travel": travel, "flight": flight, "stick": 1.0 if stick else 0.0, "hold": hold, "accelerate": 0.3}),
		xforms, customs, 0.0, end + flight + hold + 0.1, {"fin": 0.005, "fout": 0.05})


## Rune rounds hanging still in the air (god_solid motion 3 without drift): [param spots]
## are [spot, the way the nose points, delay, size]; each shows for [param hold] seconds.
static func _hanging(root: K, spots: Array, hold: float) -> void:
	if spots.is_empty():
		return
	var xforms := []
	var customs := []
	var end := 0.0
	for d in spots:
		xforms.append(K.falling(d[0], d[1], float(d[3])))
		customs.append(Color(float(d[2]), 0.0, 0, 0))
		end = maxf(end, float(d[2]))
	root.swarm(Meshes.get_mesh("bullet"), K.SOLID, ROUND_LOOK.merged({"motion": 3, "hold": hold, "drift": Vector3.ZERO, "sway": 0.0, "tumble": 0.0}),
		xforms, customs, 0.0, end + hold + 0.05, {"fin": 0.005, "fout": 0.05})


## Where a pistol's muzzle is (world), [param side] 1 / -1, for a body at [param at]
## facing [param yaw].
static func muzzle(at: Vector3, yaw: float, side: float) -> Vector3:
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	var right := Vector3(-fwd.z, 0, fwd.x)
	return at + Vector3.UP * MUZZLE_Y + fwd * MUZZLE_AHEAD + right * side * MUZZLE_SIDE


## The rounds a cast spent burst out of the shooter's cylinder: [param rounds] rune
## diamonds spinning out from the chest and fading.
static func discharge(parent: Node3D, origin: Vector3, rounds: int) -> void:
	if rounds <= 0:
		return
	var root := _root(parent, origin, origin, 0.9, "Discharge")
	if not root:
		return
	var xforms := []
	var customs := []
	for k in rounds:
		var a := TAU * float(k) / float(RuneChamber.MAX)
		var out := Vector3(cos(a), 0.25, sin(a)).normalized()
		xforms.append(K.card(Vector3.UP * RuneChamberPips.HEIGHT, 0.22, out))
		customs.append(Color(0.02 * float(k), K.rand(float(k)), 0, 0))
	root.swarm(K.mesh("quad"), _lit(), GOLD.merged({"mode": 10, "billboard": true, "life": 0.7, "burst": 4.0, "grow": Vector2(1.0, 0.4)}), xforms, customs, 0.0, 0.85, {"fin": 0.01})
	root.add(K.mesh("quad"), _lit(), RUNE.merged({"mode": 1, "p1": 0.8, "gain": 0.8}), Vector3.UP * RuneChamberPips.HEIGHT, Vector3.ONE * (0.6 + 0.15 * float(rounds)), K.FLAT, 0.0, 0.45, {"fin": 0.01})


# ---------------------------------------------------------------------------
# Basic shots
# ---------------------------------------------------------------------------

## A basic shot: the [param side] pistol (1 right, -1 left) of a body at [param at] facing
## [param yaw] fires at [param to]: a small glyph opens at the muzzle, a flash, and a rune
## tracer flies to the target (two side by side when [param twin]: the ★500 eternal
## chamber's twin round). Returns the flight time the hit lands on.
static func basic_shot(parent: Node3D, shooter: Node3D, at: Vector3, yaw: float, to: Vector3, side: float, twin := false) -> float:
	_toon = true
	var out := _do_basic_shot(parent, shooter, at, yaw, to, side, twin)
	_toon = false
	return out


static func _do_basic_shot(parent: Node3D, shooter: Node3D, at: Vector3, yaw: float, to: Vector3, side: float, twin := false) -> float:
	var from := muzzle(at, yaw, side)
	var flight := clampf(from.distance_to(to) / BULLET_SPEED, 0.05, 0.28)
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return flight
	var root := _root(parent, from, from, flight + 0.4, "Shot")
	if not root:
		return flight
	var dir := to - from
	root.rotation = Vector3.ZERO
	_air_glyph(root, Vector3.ZERO, dir, 0.32, RUNE, 0.0, 0.3, 6)
	_flash(root, dir.normalized() * 0.1, 0.45, GOLD, 0.0, 0.14)
	_tracer(root, Vector3.ZERO, dir, 0.11, GOLD if side > 0.0 else RUNE, 0.0, flight, 0.06)
	if twin:
		var off := dir.cross(Vector3.UP).normalized() * 0.18
		_tracer(root, off, dir, 0.09, RUNE, 0.03, flight, 0.06)
	return flight


# ---------------------------------------------------------------------------
# The show's entry points (SkillShow, SkillTableau)
# ---------------------------------------------------------------------------

## The wind-up: a glyph opens under the shooter and its twin muzzles glow; a skill with a
## windup_<id> function also builds its charge there (the rail's sigil, the sky glyph, the
## stopped time, the hexagon, the giant cylinder).
static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, duration: float, _visual: HeroVisual = null) -> void:
	_toon = not skill.has("star")
	_do_anticipate(parent, skill, origin, aim, duration, _visual)
	_toon = false


static func _do_anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, duration: float, _visual: HeroVisual = null) -> void:
	if not owns(skill) or not is_instance_valid(parent):
		return
	var time := maxf(duration, 0.1)
	var root := _on_shooter(parent, origin, aim, time + 0.15, "Windup_" + String(skill.id))
	if not root:
		return
	var pal := palette(skill)
	_ground_glyph(root, Vector3.ZERO, 1.2 + 0.1 * float(mini(int(skill.get("level", 1)) / 20, 5)), pal, 0.0, time + 0.15, 6, 1.6)
	for side in [1.0, -1.0]:
		var m := Vector3(side * MUZZLE_SIDE, MUZZLE_Y, MUZZLE_AHEAD)
		root.add(K.mesh("quad"), _lit(), pal.merged({"mode": 0, "billboard": true, "p1": 2.0, "gain": 0.8}), m, Vector3.ONE * 0.35, Vector3.ZERO, time * 0.3, time * 0.75, {"grow": time * 0.5, "from": 0.2, "fin": 0.05, "fout": 0.08})
	var fx := _fx(root)
	fx.gather(Vector3(0, MUZZLE_Y, MUZZLE_AHEAD), 1.3, 10, pal, 0.0, minf(time, 0.5))
	fx.flush()
	var fn := "windup_" + String(skill.id)
	if has_art(fn) and parent.is_inside_tree():
		(GunslingerSkillArt as Script).callv(fn, [parent, skill, origin, aim, time])


## The release: the skill's own art function draws it.
static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, wait := 0.0) -> void:
	_toon = not skill.has("star")
	_do_play(parent, skill, center, origin, wait)
	_toon = false


static func _do_play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, wait := 0.0) -> void:
	if not owns(skill) or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	discharge(parent, origin, int(skill.get("rune_spent", 0)))
	var art := "art_" + String(skill.id)
	if has_art(art):
		(GunslingerSkillArt as Script).callv(art, [parent, skill, center, origin, wait])


static var _arts := {}


## Whether this art has a function named [param fn] (looked up once).
static func has_art(fn: String) -> bool:
	if _arts.is_empty():
		for m in (GunslingerSkillArt as Script).get_script_method_list():
			_arts[String(m.name)] = true
	return _arts.has(fn)


## A ricochet's link: the round snaps from foe to foe, a white-hot core in a gold glow, a
## rune round riding it, and where it bounces a burst of sparks, a shock ring and a glyph.
## The links of one chain come in one frame; each starts a beat after the one before.
static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	_toon = not skill.has("star")
	_do_link(parent, skill, from, to)
	_toon = false


static func _do_link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	var frame := Engine.get_process_frames()
	_link_index = _link_index + 1 if frame == _link_frame else 0
	_link_frame = frame
	var delay := 0.08 * float(mini(_link_index, 10))
	var root := _world(parent, from, delay + 0.8, "Ricochet_" + String(skill.id))
	if not root:
		return
	var pal := palette(skill)
	var d := to - from
	var fx := _fx(root)
	fx.tracer(Vector3.ZERO, d, 0.09, RAIL, delay, 0.05, 0.3, 1.4)
	fx.tracer(Vector3.ZERO, d, 0.34, pal, delay, 0.05, 0.36, 0.9)
	var up := Vector3.UP if _link_index % 2 == 0 else Vector3(0, 0.6, 0)
	_burst(fx, d, 0.85, pal, delay + 0.05, (-d.normalized() + up).normalized(), 9)
	if VfxBudget.quality() >= 2:
		fx.glyph(d - d.normalized() * 0.3, 0.6, GOLD_DEEP, delay + 0.04, 0.4, 5, -d, 6.0)
		fx.motes(d * 0.5, d.length() * 0.3, 4, pal, delay + 0.05, 0.7, 0.8)
	fx.flush()
	if not K.lean():
		root.add(Meshes.get_mesh("bullet"), K.SOLID, ROUND_LOOK, Vector3.ZERO, Vector3.ONE * 0.9, _along(-d), delay, 0.12,
			{"travel": d, "tw": Vector2(delay, delay + 0.06), "fin": 0.005, "fout": 0.03})


## A projectile skill's flight: a rune round riding a white core in its line's glow, a
## muzzle glyph, rune rings spinning off the path as it passes. The hit lands on the
## caller's own clock.
static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size := 1.0) -> Node3D:
	_toon = not skill.has("star")
	var out := _do_flight(parent, skill, from, to, seconds, size)
	_toon = false
	return out


static func _do_flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size := 1.0) -> Node3D:
	var root := _root(parent, from, from, seconds + 0.5, "Round_" + String(skill.id))
	if not root:
		return null
	root.rotation = Vector3.ZERO
	var pal := palette(skill)
	var d := to - from
	_air_glyph(root, Vector3.ZERO, d, 0.5 * size, pal, 0.0, 0.32, 6)
	var fx := _fx(root)
	fx.tracer(Vector3.ZERO, d, 0.07 * size, RAIL, 0.0, seconds, 0.12, 1.4)
	fx.tracer(Vector3.ZERO, d, 0.26 * size, pal, 0.0, seconds, 0.18, 0.9)
	fx.flash(d.normalized() * 0.2, 0.7 * size, GOLD, 0.0, 0.2)
	var rings := 2 if seconds < 0.25 else 3
	for k in rings:
		var f := (float(k) + 1.0) / (float(rings) + 1.0)
		fx.ring(d * f, 0.45 * size, pal, seconds * f, 0.32, d, 0.0)
	fx.flush()
	root.add(Meshes.get_mesh("bullet"), K.SOLID, ROUND_LOOK, Vector3.ZERO, Vector3.ONE * size, _along(-d), 0.0, seconds + 0.02,
		{"travel": d, "tw": Vector2(0.0, seconds), "fin": 0.005, "fout": 0.02})
	return root


## A contact: a burst of the line's light on the struck body (sparks, a flash, a ring).
static func contact(parent: Node3D, skill: Dictionary, at: Vector3) -> void:
	_toon = not skill.has("star")
	_do_contact(parent, skill, at)
	_toon = false


static func _do_contact(parent: Node3D, skill: Dictionary, at: Vector3) -> void:
	if not owns(skill):
		return
	var root := _world(parent, at, 0.6, "Hit_" + String(skill.id))
	if not root:
		return
	var pal := palette(skill)
	var fx := _fx(root)
	fx.flash(Vector3.ZERO, 1.1, pal, 0.0, 0.26)
	fx.sparks(Vector3.ZERO, 7, pal, 0.0, 7.0, 0.42, 0.14, Vector3.UP, 1.0)
	if VfxBudget.quality() >= 2:
		fx.ring(Vector3.ZERO, 0.9, pal, 0.0, 0.35)
	fx.flush()


## The skill's palette by line.
static func palette(skill: Dictionary) -> Dictionary:
	match String(skill.get("skill_line", skill.get("id", ""))):
		"rune_shot": return RAIL if int(skill.get("stage", 0)) > 0 else RUNE
		"ricochet_shot", "quick_draw": return GOLD
		"glyph_rain": return GLYPH
		"gun_kata", "time_mark": return TIME
	return RUNE


# ---------------------------------------------------------------------------
# Line 1: the rail (single)
# ---------------------------------------------------------------------------

## กระสุนมนตรา: both pistols open their glyphs and fire; rune rings spin off the round's
## path (its flight draws the round), it bursts through the foe and scorches the ground.
static func art_rune_shot(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	var root := _world(parent, origin, 1.4, "RuneShot")
	if not root:
		return
	var fwd := _forward(origin, center)
	var target := center - origin + Vector3.UP * 1.0
	var land := clampf((origin + Vector3.UP * MUZZLE_Y).distance_to(center + Vector3.UP) / 20.0, 0.12, 0.6)
	_ground_glyph(root, Vector3.ZERO, 1.1, RUNE_DEEP, 0.0, 0.7, 6, 2.0)
	var fx := _fx(root)
	_muzzles(fx, Vector3.ZERO, fwd, 1.0, 0.0)
	var from := muzzle(Vector3.ZERO, atan2(fwd.x, fwd.z), -1.0)
	fx.tracer(from, target, 0.5, RUNE, 0.0, land, 0.15, 0.45)
	# The exit: the round tears through and sprays out behind the foe.
	_burst(fx, target, 0.9, RUNE, land, fwd, 10)
	fx.tracer(target, target + fwd * 2.2 + Vector3.UP * 0.2, 0.2, RAIL, land, 0.04, 0.2, 1.2)
	fx.scorch(center - origin, 1.1, land, 1.6)
	fx.motes(target - Vector3.UP * 0.8, 0.8, 8, RUNE, land, 0.9, 1.2)
	fx.flush()
	_light(root, target, Color("7ae8ff"), 2.0, 5.0, land, 0.35)


## The rail's charge: the muzzle sigil swells as rune light streams into it, accelerator
## glyphs open one by one down the barrel's line and a crimson sight line marks the lane.
static func _rail_charge(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float, rings: int, size: float) -> void:
	var root := _on_shooter(parent, origin, aim, time + 0.1, "RailCharge_" + String(skill.id))
	if not root:
		return
	var fwd := Vector3(0, 0, 1)
	var start := Vector3.UP * MUZZLE_Y + fwd * MUZZLE_AHEAD
	var reach := float((skill.get("pierce", {}) as Dictionary).get("len", 14.0))
	root.add(K.mesh("quad"), _lit(), RUNE_DEEP.merged({"mode": 17, "p1": 6.0, "p2": 3.0, "gain": 1.0}), start, Vector3.ONE * size, Vector3.ZERO, 0.0, time + 0.1,
		{"grow": time, "from": 0.15, "fin": 0.04, "fout": 0.05, "spin": Vector3(0, 0, 2.5)})
	root.add(K.mesh("quad"), _lit(), RAIL.merged({"mode": 2, "p1": 10.0, "p2": 0.25, "gain": 0.9}), start, Vector3.ONE * size * 0.8, Vector3.ZERO, time * 0.4, time * 0.6 + 0.1,
		{"grow": time * 0.6, "from": 0.1, "fin": 0.04, "fout": 0.05, "yaw_cam": true})
	var fx := _fx(root)
	fx.gather(start, 1.8 * size, 16, RAIL, 0.0, time * 0.8)
	fx.tracer(start, start + fwd * reach, 0.05, CRIMSON, 0.0, 0.1, time, 0.8)
	for k in rings:
		fx.glyph(start + fwd * (0.5 + 0.5 * float(k)), 0.5 + 0.12 * float(k), RAIL if k % 2 == 0 else GOLD, time * float(k) / float(rings + 1), time - time * float(k) / float(rings + 1) + 0.1, 6 + k % 3 * 2, fwd, 5.0)
	fx.flush()


static func windup_rune_railshot(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	_rail_charge(parent, skill, origin, aim, time, 3, 1.0)


static func windup_astral_railgun(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	_rail_charge(parent, skill, origin, aim, time, 5, 1.8)


## Shared by the two rails: the muzzle sigil, accelerator glyphs along the barrel axis,
## the rail itself (a white core, a rune glow and a haze) from the muzzle through the
## target and on (the pierce), rune ribbons spiralling round it, rings running down it,
## the exit burst behind the foe, a scorched lane, and its afterglow. Returns the root.
static func _rail(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, rings: int, width: float, label: String) -> K:
	var reach := float((skill.get("pierce", {}) as Dictionary).get("len", 14.0))
	var root := _on_shooter(parent, origin, center, 1.6, label)
	if not root:
		return null
	# The root's +Z is the barrel's way.
	var fwd := Vector3(0, 0, 1)
	var start := Vector3.UP * MUZZLE_Y + fwd * MUZZLE_AHEAD
	var end := start + fwd * reach
	var dt := Vector2(center.x - origin.x, center.z - origin.z).length()
	var target := Vector3(0, 1.1, dt)
	var big := width > 0.45
	# The cast: the sigil at the muzzle and the accelerators.
	root.add(K.mesh("quad"), _lit(), RUNE_DEEP.merged({"mode": 17, "p1": 6.0, "p2": 0.0, "gain": 1.0}), start, Vector3.ONE * (1.1 if not big else 2.0), Vector3.ZERO, 0.0, 0.7,
		{"grow": 0.1, "from": 0.6, "fin": 0.01, "fout": 0.35, "spin": Vector3(0, 0, 3.0)})
	for k in rings:
		root.add(K.mesh("quad"), _lit(), (RAIL if k % 2 == 0 else GOLD_DEEP).merged({"mode": 17, "p1": float(6 + k % 3 * 2), "p2": 0.0, "gain": 1.0}), start + fwd * (0.5 + 0.5 * float(k)),
			Vector3.ONE * (0.55 + 0.15 * float(k)), Vector3.ZERO, 0.02 * float(k), 0.6, {"grow": 0.08, "from": 0.4, "fin": 0.01, "fout": 0.3, "spin": Vector3(0, 0, 4.0 * (1.0 if k % 2 == 0 else -1.0))})
	# The travel: the rail in three layers and the rune ribbons round it.
	var fx := _fx(root)
	fx.tracer(start, end, width * 0.45, RAIL, 0.0, 0.05, 0.75, 1.6)
	fx.tracer(start, end, width * 1.5, RUNE, 0.0, 0.05, 0.7, 1.0)
	fx.tracer(start, end, width * 3.6, RAIL, 0.0, 0.06, 0.8, 0.4)
	fx.flash(start + fwd * 0.3, 1.6 if not big else 2.2, RAIL, 0.0, 0.3)
	fx.sparks(start + fwd * 0.4, 12, RUNE, 0.0, 9.0, 0.4, 0.18, fwd, 0.35)
	root.add(K.mesh("helix"), _lit(), GOLD.merged({"mode": 16, "p1": 9.0, "p2": 3.0, "gain": 0.95}), start, Vector3(width * 0.9, reach / 2.6, width * 0.9), _along(fwd), 0.0, 0.6, {"fin": 0.01, "fout": 0.25})
	# Rings running down the rail, glyphs turning off it.
	var steps := int(reach / 1.5)
	for k in steps:
		var at := start + fwd * (1.2 + 1.5 * float(k))
		fx.ring(at, width * 2.6, RUNE if k % 2 == 0 else GOLD, 0.01 * float(k), 0.4, fwd, 0.5)
		if k % 2 == 1:
			fx.glyph(at, width * 2.0, RUNE_DEEP, 0.012 * float(k), 0.35, 6, fwd, 0.0)
	# The impact: the foe and the exit behind it.
	_burst(fx, target, 1.1 if not big else 1.4, RUNE, 0.03, fwd, 14)
	fx.flash(end, 1.4, RUNE, 0.08, 0.3)
	fx.ring(end, 1.6, RAIL, 0.08, 0.45, fwd, 0.6)
	# The ground: a scorched lane and the glow along it.
	var lane := Vector3(0, 0, (dt + reach) * 0.5)
	fx.scorch(Vector3(0, 0, dt), 1.6 if not big else 2.4, 0.02, 1.8)
	fx.scorch(lane, 1.0, 0.04, 1.6, Vector2(width * 1.6, (reach - dt) * 0.5))
	root.add(K.mesh("quad"), _lit(), RAIL.merged({"mode": 5, "p1": 30.0, "gain": 0.5}), fwd * reach * 0.5 + Vector3.UP * 0.07, Vector3(width * 2.5, reach * 0.5, 1.0), K.FLAT, 0.0, 0.9, {"fin": 0.01, "fout": 0.6})
	# The afterglow.
	fx.motes(start + fwd * reach * 0.5 - Vector3.UP * 0.8, reach * 0.4, 14, RAIL, 0.1, 1.1, 1.0)
	fx.flush()
	_light(root, target, Color("bff4ff"), 2.5 if not big else 4.0, 7.0, 0.0, 0.45)
	return root


## กระสุนรางมนตรา: three accelerator glyphs and a white-blue rail through the line.
static func art_rune_railshot(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_rail(parent, skill, center, origin, 3, 0.35, "Railshot")


## ปืนรางดารา: five accelerator glyphs, a wide rail with a field of stars inside it, a
## great muzzle sigil, the recoil's shockwave and a burst of starlight on the foe.
static func art_astral_railgun(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	var root := _rail(parent, skill, center, origin, 5, 0.6, "Railgun")
	if not root:
		return
	var reach := float((skill.get("pierce", {}) as Dictionary).get("len", 18.0))
	var fwd := Vector3(0, 0, 1)
	var start := Vector3.UP * MUZZLE_Y + fwd * MUZZLE_AHEAD
	var dt := Vector2(center.x - origin.x, center.z - origin.z).length()
	# The star-field rail and a second, counter-turning sigil of twelve.
	root.add(K.mesh("beam"), K.VEIL, ASTRAL.merged({"mode": 4, "p1": 0.55, "gain": 1.0}), start, Vector3(2.6, reach, 2.6), _along(fwd), 0.0, 0.9,
		{"grow": 0.08, "from": 0.3, "fin": 0.02, "fout": 0.4, "priority": -2})
	root.add(K.mesh("quad"), _lit(), GOLD_DEEP.merged({"mode": 17, "p1": 12.0, "p2": 0.0, "gain": 1.0}), start - fwd * 0.1, Vector3.ONE * 2.8, Vector3.ZERO, 0.0, 0.8,
		{"grow": 0.12, "from": 0.4, "fin": 0.01, "fout": 0.4, "spin": Vector3(0, 0, -2.0)})
	# The muzzle's blast opens past the shooter, a sun of twelve points.
	root.add(K.mesh("quad"), _lit(), GOLD.merged({"mode": 30, "p1": 12.0, "p2": 0.2, "gain": 1.0}), start + fwd * 0.6, Vector3.ONE * 1.7, Vector3.ZERO, 0.0, 0.45,
		{"grow": 0.1, "from": 0.3, "fin": 0.01, "fout": 0.3, "yaw_cam": true})
	var fx := _fx(root)
	# The recoil's shockwave under the shooter, the great burst on the foe.
	fx.ring(Vector3.ZERO, 4.5, RAIL, 0.0, 0.6, Vector3.UP, 0.7)
	fx.ring(Vector3.ZERO, 3.0, CRIMSON, 0.06, 0.5, Vector3.UP, 0.0)
	fx.ring(Vector3(0, 0, dt), 6.0, RAIL, 0.05, 0.7, Vector3.UP, 0.6)
	fx.glyph(Vector3(0, 0.08, dt), 3.4, RUNE_DEEP, 0.0, 1.1, 8, Vector3.UP, 3.0)
	fx.flash(Vector3(0, 1.2, dt), 2.6, RUNE, 0.02, 0.45)
	fx.sparks(Vector3(0, 1.2, dt), 22, GOLD, 0.04, 10.0, 0.6, 0.22, Vector3.UP, 1.0)
	fx.flush()


# ---------------------------------------------------------------------------
# Line 2: ricochet (chain; the links draw each bounce)
# ---------------------------------------------------------------------------

## The ricochet's show round its first foe: the opening cast at the pistols, then the
## round glances on from the foe, [param bounces] times off the ground (pocks of sparks and
## scorch) and back, in [param rounds] coloured rounds, and a last burst; [param mirrors] gold
## glyphs round the foe turn the round between them (a pentagram of ricochets).
static func _ricochet(parent: Node3D, center: Vector3, origin: Vector3, size: float, bounces: int, rounds: int, mirrors: int, label: String) -> void:
	var root := _world(parent, center, 1.9, label)
	if not root:
		return
	var fwd := _forward(origin, center)
	var feet := origin - center
	var target := Vector3.UP * 1.0
	var fx := _fx(root)
	# The cast.
	_ground_glyph(root, feet, size, GOLD_DEEP, 0.0, 0.7, 5, 2.4)
	_muzzles(fx, feet, fwd, 1.0, 0.0, [1.0, -1.0] if rounds > 1 else [1.0])
	# The glancing bounces.
	var step := 0.06
	var t0 := 0.07
	var pals := [GOLD, RUNE]
	for r in rounds:
		var pal: Dictionary = pals[r % 2]
		var at := target
		var t := t0 + 0.04 * float(r)
		for b in bounces:
			var a := atan2(fwd.x, fwd.z) + PI * 0.5 + float(b) * 2.3 + float(r) * 1.1
			var spot := Vector3(sin(a), 0.05, cos(a)) * (2.4 + 0.8 * K.rand(float(b) + float(r) * 7.0)) * (1.0 + 0.1 * float(b))
			fx.tracer(at, spot, 0.1, RAIL, t, step * 0.5, 0.4, 1.4)
			fx.tracer(at, spot, 0.36, pal, t, step * 0.5, 0.26, 1.0)
			t += step
			_pock(fx, spot, 1.1, pal, t, 7)
			at = spot
		fx.tracer(at, target, 0.1, RAIL, t, step * 0.5, 0.4, 1.4)
		fx.tracer(at, target, 0.36, pal, t, step * 0.5, 0.26, 1.0)
		t0 = maxf(t0, t + step)
	# The mirrors: a ring of glyphs the round bounces round in a star.
	if mirrors > 0:
		var spots := []
		for k in mirrors:
			var a := TAU * float(k) / float(mirrors)
			spots.append(Vector3(sin(a) * 3.2, 1.2, cos(a) * 3.2))
			root.add(K.mesh("quad"), _lit(), GOLD_DEEP.merged({"mode": 17, "p1": 5.0, "p2": 5.0, "gain": 1.0}), spots[k], Vector3.ONE * 1.0, _facing(-spots[k]), 0.03 * float(k), 1.3,
				{"grow": 0.12, "from": 0.2, "fin": 0.03, "fout": 0.3})
		var t := t0
		for k in mirrors * 2:
			var a: Vector3 = spots[(k * 2) % mirrors]
			var b: Vector3 = spots[(k * 2 + 2) % mirrors]
			fx.tracer(a, b, 0.1, RAIL, t, 0.03, 0.45, 1.4)
			fx.tracer(a, b, 0.3, GOLD if k % 2 == 0 else CRIMSON, t, 0.03, 0.22, 1.0)
			fx.flash(b, 0.9, GOLD, t + 0.03, 0.22)
			fx.sparks(b, 4, GOLD, t + 0.03, 5.0, 0.35, 0.12, -b, 0.8)
			t += 0.05
		t0 = t
	# The last burst on the foe.
	_burst(fx, target, size * 0.9, GOLD, t0, fwd, 16)
	fx.ring(Vector3.ZERO, 2.0 * size, CRIMSON, t0 + 0.05, 0.5, Vector3.UP, 0.0)
	fx.glyph(Vector3(0, 0.07, 0), 1.6 * size, GOLD_DEEP, t0 - 0.1, 0.8, 5, Vector3.UP, 4.0)
	fx.motes(Vector3.ZERO, 1.6 * size, 10, GOLD, t0, 1.0, 1.2)
	fx.flush()
	_light(root, target, Color("ffd890"), 1.5 + size, 6.0, t0, 0.4)


## กระสุนสะท้อน: one gold round; it glances twice off the ground round the foe.
static func art_ricochet_shot(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_ricochet(parent, center, origin, 1.0, 2, 1, 0, "Ricochet")


## พายุกระสุนสะท้อน: both guns; a gold and a cyan round glance three times each.
static func art_ricochet_storm(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_ricochet(parent, center, origin, 1.4, 3, 2, 0, "RicochetStorm")


## กระสุนสะท้อนไร้สิ้นสุด: two rounds glance off the ground, then five gold glyphs round the
## foe turn one round between them twice round a star before the last burst.
static func art_infinite_ricochet(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_ricochet(parent, center, origin, 1.8, 2, 2, 5, "InfiniteRicochet")


# ---------------------------------------------------------------------------
# Line 3: the spinning twin-gun barrage (burst round the shooter)
# ---------------------------------------------------------------------------

## The barrage: a glyph under the shooter, [param shots] tracers fanning out all round in a
## spiral (both guns) with a flash at each muzzle and a pock where each lands, a spinning
## ribbon cyclone, brass flying, and spectral pistols orbiting when [param guns] > 0.
static func _barrage(parent: Node3D, skill: Dictionary, origin: Vector3, shots: int, guns: int, label: String) -> K:
	var radius := float(skill.get("radius", 4.5))
	var root := _root(parent, origin, origin, 1.5, label)
	if not root:
		return null
	_ground_glyph(root, Vector3.ZERO, radius, RUNE_DEEP, 0.0, 1.1, 6, 3.0)
	root.add(K.mesh("quad"), _lit(), GOLD_DEEP.merged({"mode": 17, "p1": 12.0, "p2": 3.0, "gain": 0.9}), Vector3.UP * 0.1, Vector3.ONE * radius * 0.45, K.FLAT, 0.0, 1.0,
		{"grow": 0.15, "from": 0.3, "fin": 0.04, "fout": 0.3, "spin": Vector3(0, -4.0, 0)})
	root.add(K.mesh("helix"), _lit(), RUNE.merged({"mode": 16, "p1": 8.0, "p2": 1.5, "gain": 0.9}), Vector3.ZERO, Vector3(0.9, 0.75, 0.9) * (1.0 + 0.1 * float(guns)), Vector3.ZERO, 0.0, 0.75,
		{"grow": 0.15, "from": 0.4, "fin": 0.01, "fout": 0.3, "spin": Vector3(0, 9.0, 0)})
	var fx := _fx(root)
	fx.ring(Vector3.ZERO, radius * 1.05, GOLD, 0.15, 0.6, Vector3.UP, 0.6)
	fx.ring(Vector3.ZERO, radius * 0.7, CRIMSON, 0.3, 0.5, Vector3.UP, 0.0)
	var n := fx.n_of(shots, 6)
	for k in n:
		var a := TAU * float(k) / float(n) * 1.5
		var out := Vector3(sin(a), 0, cos(a))
		var from := Vector3.UP * MUZZLE_Y + out * 0.45
		var spot := out * radius * (0.75 + 0.25 * K.rand(float(k)))
		var t := 0.4 * float(k) / float(n)
		var pal: Dictionary = GOLD if k % 2 == 0 else RUNE
		fx.tracer(from, spot + Vector3.UP * 0.1, 0.08, RAIL, t, 0.04, 0.25, 1.3)
		fx.tracer(from, spot + Vector3.UP * 0.1, 0.28, pal, t, 0.04, 0.1, 1.0)
		if k % 3 == 0:
			fx.flash(from + out * 0.3, 0.45, pal, t, 0.14)
		_pock(fx, spot, 0.8, pal, t + 0.05, 4)
	# Brass thrown out of the spin.
	fx.sparks(Vector3.UP * 1.1, 16, GOLD, 0.05, 4.5, 0.7, 0.1, Vector3.UP, 1.4)
	fx.motes(Vector3.ZERO, radius * 0.7, 12, RUNE, 0.2, 1.1, 1.3)
	fx.flush()
	_light(root, Vector3.UP * 1.2, Color("8ff4ff"), 1.5 + 0.3 * float(guns), radius + 2.0, 0.05, 0.6)
	if guns > 0:
		# The pistols orbit on a root of their own that turns.
		var orbit := _root(parent, origin, origin, 1.0, label + "Guns")
		if orbit:
			orbit.rotation = Vector3.ZERO
			for g in guns:
				var a := TAU * float(g) / float(guns)
				var out := Vector3(sin(a), 0, cos(a))
				_gun(orbit, out * 1.4 + Vector3.UP * 1.4, out, 0.95, 0.0, 0.95)
			var ofx := _fx(orbit)
			for g in guns:
				var a := TAU * float(g) / float(guns)
				var out := Vector3(sin(a), 0, cos(a))
				for s in 3:
					ofx.flash(out * 1.9 + Vector3.UP * 1.4, 0.5, GOLD, 0.15 + 0.18 * float(s) + 0.03 * float(g), 0.14)
			ofx.flush()
			orbit.create_tween().tween_property(orbit, "rotation:y", TAU * 1.4, 1.0)
	return root


## ระบำปืนคู่: a quick spin, twelve rounds round the shooter.
static func art_twin_spin(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	_barrage(parent, skill, origin, 12, 0, "TwinSpin")


## วอลทซ์ห่ากระสุน: twenty rounds and two spectral pistols waltzing round the shooter.
static func art_barrage_waltz(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	_barrage(parent, skill, origin, 20, 2, "BarrageWaltz")


## เรเควียมพายุลูกโม่: thirty rounds, six pistols round a revolver cylinder, a cyclone of
## rune light and a crimson edge.
static func art_cyclone_requiem(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	var root := _barrage(parent, skill, origin, 30, 6, "CycloneRequiem")
	if not root:
		return
	var radius := float(skill.radius)
	root.add(K.mesh("column"), _lit(), RUNE.merged({"mode": 3, "p1": 3.0, "p2": 0.4, "gain": 0.3}), Vector3.ZERO, Vector3(radius * 0.6, 3.2, radius * 0.6), Vector3.ZERO, 0.0, 1.0,
		{"grow": 0.3, "from": 0.4, "fin": 0.05, "fout": 0.4, "spin": Vector3(0, 6.0, 0)})
	root.add(Meshes.get_mesh("cylinder"), K.SOLID, LIT_LOOK, Vector3.UP * 3.2, Vector3.ONE * 1.1, Vector3.ZERO, 0.0, 1.0,
		{"grow": 0.15, "from": 0.2, "fin": 0.04, "fout": 0.3, "spin": Vector3(0, 7.0, 0)})
	var fx := _fx(root)
	fx.ring(Vector3.ZERO, radius * 1.15, CRIMSON, 0.45, 0.6, Vector3.UP, 0.5)
	fx.glyph(Vector3.UP * 0.12, radius * 1.15, CRIMSON, 0.0, 1.1, 6, Vector3.UP, 2.0)
	fx.flush()


# ---------------------------------------------------------------------------
# Line 4: glyph rain (blast, "rain": lands 0.55 s after the release)
# ---------------------------------------------------------------------------

## The rain's wind-up: one shot straight up from the pistols and the sky glyph begins to
## write itself over the area.
static func _rain_charge(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float, size: float) -> void:
	var radius := float(skill.get("radius", 4.5))
	var root := _world(parent, Vector3(aim.x, origin.y, aim.z), time + 0.1, "RainCharge_" + String(skill.id))
	if not root:
		return
	var sky := Vector3.UP * 5.2
	root.add(K.mesh("quad"), _lit(), GLYPH.merged({"mode": 17, "p1": 6.0, "p2": 1.0, "gain": 0.9}), sky, Vector3.ONE * radius * 0.75 * size, K.FLAT, 0.0, time + 0.1,
		{"grow": time, "from": 0.3, "fin": 0.05, "fout": 0.05, "spin": Vector3(0, 1.2, 0)})
	var fx := _fx(root)
	var feet := Vector3(origin.x - aim.x, 0, origin.z - aim.z)
	for side in [1.0, -1.0]:
		var m := feet + Vector3(side * 0.3, MUZZLE_Y + 0.3, 0)
		fx.tracer(m, sky + Vector3(side * 0.6, 0, 0), 0.12, GOLD if side > 0.0 else RUNE, time * 0.2, 0.06, 0.3, 1.1)
		fx.flash(m, 0.8, GOLD, time * 0.2, 0.2)
	fx.flash(sky, 2.0, GLYPH, time * 0.45, 0.35)
	fx.gather(sky, radius * 0.5, 14, GLYPH, 0.0, time)
	fx.flush()


static func windup_glyph_rain(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	_rain_charge(parent, skill, origin, aim, time, 1.0)


static func windup_glyph_downpour(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	_rain_charge(parent, skill, origin, aim, time, 1.0)


static func windup_triple_glyph(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	_rain_charge(parent, skill, origin, aim, time, 1.0)


## The rain: [param tiers] glyph circles stacked in the sky over the area, [param drops]
## real rune rounds streaking down out of them in white-cored tracers, a pock (flash,
## ring, sparks, scorch) where each lands, a ground glyph, a shock at the landing and
## rounds still falling after it.
static func _glyph_rain(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, wait: float, tiers: int, drops: int, label: String) -> void:
	var radius := float(skill.get("radius", 4.5))
	var land := maxf(wait, 0.55)
	var root := _world(parent, center, land + 1.4, label)
	if not root:
		return
	var tier_pals := [GLYPH, GOLD_DEEP, RUNE_DEEP]
	for t in tiers:
		var h := 5.2 + 0.9 * float(t)
		root.add(K.mesh("quad"), _lit(), (tier_pals[t] as Dictionary).merged({"mode": 17, "p1": float(5 + t), "p2": 0.0, "gain": 0.95}), Vector3.UP * h, Vector3.ONE * radius * (0.75 - 0.13 * float(t)), K.FLAT, 0.0, land + 0.8,
			{"grow": 0.25, "from": 0.6, "fin": 0.05, "fout": 0.4, "spin": Vector3(0, 1.2 * (1.0 if t % 2 == 0 else -1.0), 0)})
	root.add(K.mesh("quad"), _lit(), GLYPH.merged({"mode": 0, "p1": 1.4, "gain": 0.35}), Vector3.UP * 5.1, Vector3.ONE * radius * 0.8, K.FLAT, 0.0, land + 0.7, {"fin": 0.1, "fout": 0.4})
	_ground_glyph(root, Vector3.ZERO, radius, RUNE_DEEP, 0.0, land + 0.9, 6, 0.8)
	root.add(K.mesh("quad"), _lit(), GOLD_DEEP.merged({"mode": 17, "p1": 12.0, "p2": 2.0, "gain": 0.85}), Vector3.UP * 0.1, Vector3.ONE * radius * 0.5, K.FLAT, 0.1, land + 0.7,
		{"grow": 0.2, "from": 0.3, "fin": 0.05, "fout": 0.3, "spin": Vector3(0, -1.6, 0)})
	var fx := _fx(root)
	var n := fx.n_of(drops, 6)
	var fall := 0.12
	var rounds := []
	for k in n:
		var spot := K.scatter(k, n, radius * 0.92, float(tiers))
		var arrive := 0.15 + (land + 0.45) * float(k) / float(n)
		var top := spot * 0.7 + Vector3.UP * (5.0 + 0.9 * float(k % tiers))
		var pal: Dictionary = GOLD if k % 3 == 0 else RUNE
		fx.tracer(top, spot, 0.06, RAIL, arrive - fall, fall * 0.6, 0.12, 1.3)
		fx.tracer(top, spot, 0.2, pal, arrive - fall, fall * 0.6, 0.16, 0.9)
		fx.flash(top, 0.6, GLYPH, arrive - fall, 0.16)
		_pock(fx, spot, 0.75, pal, arrive, 4)
		if k % 2 == 0:
			rounds.append([spot, spot - top, arrive - fall, 1.1])
	fx.ring(Vector3.ZERO, radius * 1.05, GLYPH, land, 0.65, Vector3.UP, 0.6)
	fx.ring(Vector3.ZERO, radius * 0.75, CRIMSON, land + 0.06, 0.5, Vector3.UP, 0.0)
	fx.flash(Vector3.UP * 0.6, radius * 0.42, GLYPH, land, 0.35)
	fx.motes(Vector3.ZERO, radius * 0.8, 16, GLYPH, land, 1.0, 1.3)
	fx.flush()
	if not K.lean():
		var fall_len := 5.5
		var drops_now := []
		for r in rounds:
			drops_now.append([r[0], (r[1] as Vector3).normalized(), r[2], r[3]])
		_rounds(root, drops_now, fall_len, fall, false)
	_light(root, Vector3.UP * 1.5, Color("9ae4ff"), 1.5 + 0.5 * float(tiers), radius + 3.0, land, 0.5)


## ฝนกระสุนวงเวท: one sky glyph, a light rain.
static func art_glyph_rain(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, wait: float) -> void:
	_glyph_rain(parent, skill, center, origin, wait, 1, 14, "GlyphRain")


## วงเวทห่ากระสุน: two sky glyphs and a downpour.
static func art_glyph_downpour(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, wait: float) -> void:
	_glyph_rain(parent, skill, center, origin, wait, 2, 26, "GlyphDownpour")


## สามวงเวทถล่ม: three sky glyphs turning against each other, a storm of rounds.
static func art_triple_glyph(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, wait: float) -> void:
	_glyph_rain(parent, skill, center, origin, wait, 3, 36, "TripleGlyph")


# ---------------------------------------------------------------------------
# Line 5: gun kata, the dash (fan)
# ---------------------------------------------------------------------------

## The kata: [param phantoms] spectral pistols streak from the shooter through the pack in
## a violet dash trail, phantom afterimages of the shooter left along it; at each of three
## stops a glyph opens, the muzzles flash and a fan of tracers spits out; the shots on
## the foes draw by their flights.
static func _kata(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, phantoms: int, label: String) -> void:
	var dir := center - origin
	dir.y = 0.0
	var reach := clampf(dir.length() + 3.0, 6.5, float(skill.get("range", 10.0)))
	var root := _on_shooter(parent, origin, center, 1.3, label)
	if not root:
		return
	var fwd := Vector3(0, 0, 1)
	var fx := _fx(root)
	var ghosts := []
	for p in phantoms:
		var side := (float(p) - float(phantoms - 1) * 0.5) * 1.3
		var lane := Vector3(side, 0, 0)
		var trail_from := lane + Vector3.UP * 1.0
		var trail_to := lane + fwd * reach + Vector3.UP * 1.0
		var t0 := 0.04 * float(p)
		fx.tracer(trail_from, trail_to, 0.6, TIME_DEEP, t0, 0.07, 0.24, 0.6)
		fx.tracer(trail_from, trail_to, 0.1, TIME, t0, 0.07, 0.5, 1.3)
		_gun(root, trail_from, fwd, 1.0, t0, 0.4, {"travel": trail_to - trail_from, "tw": Vector2(0.0, 0.28), "ease": 2})
		if not _toon:
			fx.scorch(lane + fwd * reach * 0.5, 1.0, t0 + 0.05, 1.3, Vector2(0.5, reach * 0.5))
		for g in 3:
			ghosts.append([lane + fwd * reach * (0.3 + 0.3 * float(g)), t0 + 0.08 * float(g)])
		for stop in 3:
			var at := lane + fwd * reach * (0.3 + 0.3 * float(stop)) + Vector3.UP * 1.0
			var t := t0 + 0.08 * float(stop)
			fx.glyph(at, 0.8, TIME_DEEP, t, 0.6, 4, fwd, 6.0)
			fx.flash(at, 0.55, TIME, t + 0.02, 0.18)
			for f in 3:
				var a := (float(f) - 1.0) * 0.6 + (0.3 if stop % 2 == 0 else -0.3)
				var out := Vector3(sin(a), -0.15, cos(a)) * 4.2
				fx.tracer(at, at + out, 0.06, TIME, t + 0.02, 0.03, 0.4, 1.3)
				fx.tracer(at, at + out, 0.22, TIME if f % 2 == 0 else GOLD, t + 0.02, 0.03, 0.14, 1.0)
				fx.sparks(at + out, 3, TIME, t + 0.06, 5.0, 0.35, 0.12, out, 0.8)
		fx.ring(lane + fwd * reach, 1.6, TIME, t0 + 0.26, 0.45, Vector3.UP, 0.6)
	_ground_glyph(root, Vector3.ZERO, 1.5, TIME_DEEP, 0.0, 0.7, 4, 3.0)
	fx.ring(Vector3.ZERO, 1.8, CRIMSON, 0.0, 0.4, Vector3.UP, 0.0)
	fx.motes(fwd * reach * 0.5, reach * 0.35, 10, TIME, 0.2, 0.9, 1.0)
	fx.flush()
	# The afterimages: half see-through phantoms of the shooter fading along the lanes.
	if not K.lean() and not ghosts.is_empty():
		var xforms := []
		var customs := []
		for g in ghosts:
			xforms.append(Transform3D(Basis().scaled(Vector3.ONE * 1.05), g[0]))
			customs.append(Color(float(g[1]), K.rand(float(xforms.size())), 0, 0))
		root.swarm(Meshes.get_mesh("phantom"), K.SOLID, PHANTOM_LOOK.merged({"motion": 3, "hold": 0.7, "drift": Vector3.ZERO, "sway": 0.0, "tumble": 0.0}), xforms, customs, 0.0, 1.2, {"fin": 0.005, "fout": 0.05})
	_light(root, Vector3(0, 1.2, reach * 0.5), Color("b8a0ff"), 1.6, reach, 0.05, 0.45)


## ปืนกาตะ: one phantom dashes through the pack.
static func art_gun_kata(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_kata(parent, skill, center, origin, 1, "GunKata")


## กาตะเงามนตรา: three phantoms side by side.
static func art_phantom_kata(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_kata(parent, skill, center, origin, 3, "PhantomKata")


# ---------------------------------------------------------------------------
# Line 6: the draw (self buff, fills the chamber)
# ---------------------------------------------------------------------------

## The draw: [param guns] spectral pistols twirl round the shooter and snap into its hands
## (two more twirl at the hands), a gold glyph rises up its body inside a column of light,
## and a revolver cylinder turns over its head while six rune rounds drop into its
## chambers one by one, each lighting with a flash; then the loaded chamber snaps shut in
## a shock ring. Returns the root.
static func _draw(parent: Node3D, origin: Vector3, guns: int, size: float, label: String) -> K:
	var root := _root(parent, origin, origin, 1.6, label)
	if not root:
		return null
	_ground_glyph(root, Vector3.ZERO, 2.2 * size, GOLD_DEEP, 0.0, 1.4, 6, 2.2)
	root.add(K.mesh("quad"), _lit(), RUNE_DEEP.merged({"mode": 17, "p1": 12.0, "p2": 3.0, "gain": 0.8}), Vector3.UP * 0.08, Vector3.ONE * 1.0 * size, K.FLAT, 0.0, 1.3,
		{"grow": 0.2, "from": 0.3, "fin": 0.05, "fout": 0.35, "spin": Vector3(0, -3.0, 0)})
	root.add(K.mesh("quad"), _lit(), GOLD.merged({"mode": 17, "p1": 6.0, "p2": 5.0 if _toon else 4.0, "gain": 0.8}), Vector3.UP * 0.1, Vector3.ONE * 1.1 * size, K.FLAT, 0.0, 1.1,
		{"travel": Vector3.UP * 2.2, "tw": Vector2(0.0, 0.9), "ease": 2, "fin": 0.05, "fout": 0.35, "spin": Vector3(0, 3.0, 0)})
	# The aura: a column of gold light round the body.
	root.add(K.mesh("column"), _lit(), GOLD.merged({"mode": 3, "p1": 3.0, "p2": 0.4, "gain": 0.32}), Vector3.ZERO, Vector3(0.85 * size, 2.8, 0.85 * size), Vector3.ZERO, 0.0, 1.3,
		{"grow": 0.25, "from": 0.3, "fin": 0.05, "fout": 0.5, "spin": Vector3(0, 2.0, 0)})
	# The orbiting pistols snap into the hands.
	for g in guns:
		var a := TAU * float(g) / float(guns)
		var at := Vector3(sin(a), 1.2, cos(a)) * 1.2
		_gun(root, at, Vector3(cos(a), 0, -sin(a)), 0.9 * size, 0.0, 0.7, {"spin": Vector3(0, 9.0, 0), "travel": -Vector3(at.x, 0, at.z) * 0.7, "tw": Vector2(0.3, 0.65), "ease": 1})
	# The twirl at the hands: two pistols spinning on their trigger guards.
	var fx := _fx(root)
	for side in [1.0, -1.0]:
		var hand := Vector3(side * 0.5, 1.05, 0.15)
		_gun(root, hand, Vector3.UP, 0.85, 0.0, 0.75, {"spin": Vector3(16.0 * side, 0, 0), "grow": 0.08})
		for s in 3:
			fx.ring(hand, 0.75, GOLD if s % 2 == 0 else RUNE, 0.08 + 0.18 * float(s), 0.3, Vector3(1, 0, 0), 0.0)
	# The cylinder over the head and its six rounds.
	var crown := Vector3.UP * (RuneChamberPips.HEIGHT + 1.0)
	var spin := 2.2
	var csize := 0.85 * size
	root.add(Meshes.get_mesh("cylinder"), K.SOLID, LIT_LOOK, crown, Vector3.ONE * csize, Vector3.ZERO, 0.05, 1.45,
		{"grow": 0.2, "from": 0.2, "fin": 0.04, "fout": 0.35, "spin": Vector3(0, spin, 0)})
	var load_at := 0.22
	var gap := 0.1
	for k in RuneChamber.MAX:
		var a := TAU * float(k) / float(RuneChamber.MAX)
		var t := load_at + gap * float(k) + 0.14
		var b := a - spin * (t - 0.05)
		var chamber := crown + Vector3(cos(b), 0, sin(b)) * 0.6 * csize
		fx.flash(chamber + Vector3.UP * 0.05, 0.5, GOLD if k % 2 == 0 else RUNE, t, 0.22)
		fx.sparks(chamber, 3, GOLD, t, 3.5, 0.3, 0.1, Vector3.UP, 0.9)
	var snap := load_at + gap * 6.0 + 0.16
	fx.ring(crown, 1.5 * size, GOLD, snap, 0.45, Vector3.UP, 0.6)
	fx.ring(Vector3.ZERO, 2.4 * size, GOLD, snap, 0.55, Vector3.UP, 0.6)
	fx.ring(Vector3.ZERO, 1.7 * size, CRIMSON, snap + 0.05, 0.45, Vector3.UP, 0.0)
	fx.flash(crown, 1.4 * size, GOLD, snap, 0.3)
	fx.sparks(Vector3.UP * 1.1, 14, GOLD, snap, 6.5, 0.55, 0.16, Vector3.UP, 1.0)
	fx.motes(Vector3.ZERO, 1.3 * size, 14, GOLD, 0.0, 1.3, 1.6)
	fx.flush()
	# The rounds drop into the turning chambers (a swarm turning with the cylinder).
	if not K.lean():
		var xforms := []
		var customs := []
		for k in RuneChamber.MAX:
			var a := TAU * float(k) / float(RuneChamber.MAX)
			xforms.append(K.falling(Vector3(cos(a), 0.0, sin(a)) * 0.6 * csize, Vector3.DOWN, 1.0 * size))
			customs.append(Color(load_at + gap * float(k) - 0.05, 0.0, 0, 0))
		root.swarm(Meshes.get_mesh("bullet"), K.SOLID, ROUND_LOOK.merged({"motion": 1, "travel": 1.4, "flight": 0.19, "stick": 1.0, "hold": 0.9, "accelerate": 0.5}),
			xforms, customs, 0.0, 1.45, {"at": crown, "spin": Vector3(0, spin, 0), "fin": 0.005, "fout": 0.2})
	_light(root, crown, Color("ffd98a"), 1.8, 5.0, snap, 0.5)
	return root


## ลูกโม่นิรันดร์ (the ★500 buff, combat/star_art/eternal_chamber.gd): six pistols twirl
## round the shooter and a gold cylinder of six lit chambers settles over its head.
static func chamber_crown(parent: Node3D, origin: Vector3) -> void:
	_draw(parent, origin, 6, 1.6, "EternalChamber")
	var root := _root(parent, origin, origin, 1.8, "EternalCrown")
	if root:
		root.add(K.mesh("quad"), _lit(), GOLD.merged({"mode": 17, "p1": 6.0, "p2": 3.0, "gain": 1.0}), Vector3.UP * (RuneChamberPips.HEIGHT + 0.3), Vector3.ONE * 1.1, K.FLAT, 0.1, 1.6,
			{"grow": 0.3, "from": 0.2, "fin": 0.05, "fout": 0.5, "spin": Vector3(0, 2.0, 0)})
		root.add(K.mesh("column"), _lit(), RUNE.merged({"mode": 3, "p1": 3.0, "p2": 0.3, "gain": 0.3}), Vector3.ZERO, Vector3(0.9, 4.0, 0.9), Vector3.ZERO, 0.0, 1.4, {"grow": 0.3, "from": 0.2, "fin": 0.05, "fout": 0.6})


## ชักปืนไว: two pistols twirl into the hands and the chamber loads.
static func art_quick_draw(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	_draw(parent, origin, 2, 1.0, "QuickDraw")


## สมาธิตาเหยี่ยว: four pistols, the chamber loads, and the hawk's eye opens over the
## shooter inside a turning reticle, cyan sight lines sweeping out.
static func art_deadeye_focus(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	var root := _draw(parent, origin, 4, 1.2, "DeadeyeFocus")
	if not root:
		return
	var eye := Vector3.UP * 4.9
	root.add(K.mesh("quad"), _lit(), RUNE.merged({"mode": 0, "billboard": true, "p1": 1.6, "gain": 0.7}), eye, Vector3.ONE * 2.0, Vector3.ZERO, 0.1, 1.3, {"grow": 0.25, "from": 0.2, "fin": 0.05, "fout": 0.4})
	root.add(Meshes.get_mesh("eye"), K.SOLID, LIT_LOOK, eye, Vector3.ONE * 0.8, Vector3.ZERO, 0.08, 1.3,
		{"grow": 0.18, "from": 0.1, "fin": 0.04, "fout": 0.35, "yaw_cam": true})
	root.add(K.mesh("reticle"), K.SOLID, {"glow": Color("8ff4ff"), "rim": 0.8, "shadow": Color("1a3a6a"), "tint": Color("cff8ff"), "ember": Color("5ae8f0")}, eye, Vector3.ONE * 1.1, Vector3.ZERO, 0.1, 1.3,
		{"grow": 0.3, "from": 2.0, "fin": 0.05, "fout": 0.35, "spin": Vector3(0, 0, 1.8), "yaw_cam": true})
	var fx := _fx(root)
	for k in 4:
		var a := TAU * float(k) / 4.0 + 0.4
		var out := Vector3(sin(a), 0, cos(a))
		fx.tracer(eye, out * 4.0 + Vector3.UP * 0.2, 0.06, RUNE, 0.35 + 0.05 * float(k), 0.08, 0.3, 1.0)
	fx.flash(eye, 1.8, RUNE, 0.35, 0.35)
	fx.ring(Vector3.ZERO, 3.2, RUNE, 0.4, 0.6, Vector3.UP, 0.6)
	fx.flush()


## วิญญาณนักแม่นปืน: six pistols, the chamber loads, the soul's pillar of gold and rune
## light rises, wings of light open behind the shooter and a crown glyph turns overhead.
static func art_gunslinger_soul(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	var root := _draw(parent, origin, 6, 1.4, "GunslingerSoul")
	if not root:
		return
	root.add(K.mesh("column"), _lit(), GOLD_DEEP.merged({"mode": 3, "p1": 4.0, "p2": 0.3, "gain": 0.28}), Vector3.ZERO, Vector3(1.4, 7.0, 1.4), Vector3.ZERO, 0.05, 1.3, {"grow": 0.25, "from": 0.2, "fin": 0.05, "fout": 0.5})
	root.add(K.mesh("column"), _lit(), RUNE_DEEP.merged({"mode": 3, "p1": 5.0, "p2": 0.5, "gain": 0.25}), Vector3.ZERO, Vector3(0.6, 8.0, 0.6), Vector3.ZERO, 0.1, 1.2, {"grow": 0.2, "from": 0.2, "fin": 0.05, "fout": 0.5, "spin": Vector3(0, -3.0, 0)})
	var cam := root.toward_camera()
	root.add(Meshes.get_mesh("wings"), K.SOLID, {"glow": Color("ffe7a0"), "rim": 0.9, "shadow": Color("8a6a3a"), "tint": Color("fff8e4"), "ember": Color("fff0b8"),
		"motion": 0, "spread": 1.0, "flap": 0.3, "flap_rate": 4.0}, Vector3.UP * 1.6 - cam * 0.45, Vector3.ONE * 1.15, Vector3.ZERO, 0.15, 1.4,
		{"grow": 0.3, "from": 0.1, "fin": 0.05, "fout": 0.4, "yaw_cam": true})
	root.add(K.mesh("quad"), _lit(), GOLD_DEEP.merged({"mode": 17, "p1": 8.0, "p2": 3.0, "gain": 1.0}), Vector3.UP * 4.2, Vector3.ONE * 1.4, K.FLAT, 0.2, 1.2,
		{"grow": 0.25, "from": 0.2, "fin": 0.05, "fout": 0.4, "spin": Vector3(0, 2.5, 0)})
	var fx := _fx(root)
	fx.ring(Vector3.ZERO, 4.5, GOLD, 0.2, 0.7, Vector3.UP, 0.7)
	fx.ring(Vector3.ZERO, 3.2, CRIMSON, 0.3, 0.6, Vector3.UP, 0.0)
	fx.flash(Vector3.UP * 4.2, 2.4, GOLD, 0.25, 0.35)
	fx.motes(Vector3.ZERO, 2.2, 18, GOLD, 0.1, 1.3, 2.4)
	fx.flush()


# ---------------------------------------------------------------------------
# Line 7: bullet time (single)
# ---------------------------------------------------------------------------

## A violet clock face of bullet time over [param center]: a standing glyph with twelve
## ticks, a turning reticle, two hands racing backwards, a grey veil that drains the
## colour round it and a time ripple on the ground. Returns the root (world-aligned).
static func _clock(parent: Node3D, center: Vector3, origin: Vector3, size: float, seconds: float, label: String) -> K:
	var root := _world(parent, center, seconds + 0.2, label)
	if not root:
		return null
	var face := Vector3.UP * 1.3 + root.toward_camera() * 0.4
	root.add(K.mesh("quad"), _lit(), TIME_DEEP.merged({"mode": 17, "p1": 12.0, "p2": 3.0, "gain": 1.0}), face, Vector3.ONE * size, Vector3.ZERO, 0.0, seconds,
		{"grow": 0.15, "from": 0.3, "fin": 0.04, "fout": 0.3, "yaw_cam": true})
	root.add(K.mesh("reticle"), K.SOLID, {"glow": Color("d8c8ff"), "rim": 0.8, "shadow": Color("2a1a5a"), "tint": Color("efe8ff"), "ember": Color("a88bff")}, face, Vector3.ONE * size * 0.55, Vector3.ZERO, 0.0, seconds,
		{"grow": 0.12, "from": 0.5, "fin": 0.04, "fout": 0.25, "spin": Vector3(0, 0, -2.0), "yaw_cam": true})
	root.add(Meshes.get_mesh("hand_long"), K.SOLID, LIT_LOOK.merged({"tint": Color("f4eeff"), "ember": Color("f4eeff")}), face, Vector3.ONE * size * 0.8, Vector3.ZERO, 0.05, seconds - 0.05,
		{"grow": 0.1, "from": 0.3, "fin": 0.04, "fout": 0.25, "spin": Vector3(0, 0, 9.0), "yaw_cam": true})
	root.add(Meshes.get_mesh("hand_short"), K.SOLID, LIT_LOOK.merged({"tint": Color("ffd25a"), "ember": Color("ffd25a")}), face, Vector3.ONE * size * 0.8, Vector3(0, 0, 1.0), 0.05, seconds - 0.05,
		{"grow": 0.1, "from": 0.3, "fin": 0.04, "fout": 0.25, "spin": Vector3(0, 0, 2.5), "yaw_cam": true})
	root.add(K.mesh("sphere"), K.VEIL, STILL.merged({"mode": 15, "p1": 1.6, "gain": 0.4}), Vector3.UP * 0.6, Vector3.ONE * size * 1.6, Vector3.ZERO, 0.0, seconds,
		{"grow": 0.2, "from": 0.2, "fin": 0.04, "fout": 0.3})
	root.add(K.mesh("quad"), K.VEIL, STILL.merged({"mode": 0, "p1": 0.7, "gain": 0.45}), Vector3.UP * 0.05, Vector3.ONE * size * 2.4, K.FLAT, 0.0, seconds, {"grow": 0.2, "from": 0.2, "fin": 0.04, "fout": 0.3})
	var fx := _fx(root)
	fx.ring(Vector3.ZERO, size * 2.0, TIME, 0.05, 0.7, Vector3.UP, 0.6)
	fx.glyph(Vector3.UP * 0.08, size * 1.3, TIME_DEEP, 0.0, seconds, 4, Vector3.UP, 3.0)
	fx.flush()
	return root


## The time mark's cast at the pistols and the slow violet motes of stopped time.
static func art_time_mark(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	var land := clampf((origin + Vector3.UP * MUZZLE_Y).distance_to(center + Vector3.UP) / 20.0, 0.12, 0.6)
	var cast := _world(parent, origin, 0.6, "TimeMarkCast")
	if cast:
		var cfx := _fx(cast)
		_muzzles(cfx, Vector3.ZERO, _forward(origin, center), 1.0, 0.0)
		cfx.flush()
	var root := _clock(parent, center, origin, 1.4, 1.2, "TimeMark")
	if not root:
		return
	var fx := _fx(root)
	# The round hangs a moment in stopped time behind the mark: three still copies.
	var back := _forward(center, origin)
	var spots := []
	for k in 3:
		spots.append([Vector3.UP * 1.0 + back * (0.9 + 0.7 * float(k)), -back, land + 0.03 * float(k), 0.8 - 0.15 * float(k)])
	fx.flash(Vector3.UP * 1.0, 1.4, TIME, land, 0.3)
	fx.sparks(Vector3.UP * 1.0, 10, TIME, land, 6.0, 0.5, 0.14, Vector3.UP, 1.0)
	fx.motes(Vector3.ZERO, 1.4, 12, TIME, 0.0, 1.2, 0.5)
	fx.flush()
	if not K.lean():
		_hanging(root, spots, 0.7)
	_light(root, Vector3.UP * 1.3, Color("b8a0ff"), 1.6, 5.0, land, 0.4)


## The rounds of bullet time, hanging round the mark: [spot, nose, delay, size].
static func _frozen_spots(center: Vector3, origin: Vector3, n: int) -> Array:
	var back := _forward(center, origin)
	var yaw := atan2(back.x, back.z)
	var out := []
	for k in n:
		var a := yaw + (float(k) - float(n - 1) * 0.5) * 0.42
		var dir := Vector3(sin(a), 0.12 * sin(float(k) * 2.1), cos(a)).normalized()
		out.append([Vector3.UP * 1.1 + dir * (1.9 + 0.35 * float(k % 2)), -dir])
	return out


## The stop of time: the world round the mark goes grey under a veil, the great clock
## opens over the foe and the rounds of the execution hang still in a fan behind it.
static func windup_bullet_time_execution(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var center := Vector3(aim.x, origin.y, aim.z)
	var root := _clock(parent, center, origin, 2.2, time + 0.1, "TimeStop")
	if not root:
		return
	var mid := (origin - center) * 0.5
	root.add(K.mesh("sphere"), K.VEIL, STILL.merged({"mode": 15, "p1": 1.2, "gain": 0.35}), mid, Vector3.ONE * (mid.length() + 3.0), Vector3.ZERO, 0.0, time + 0.1,
		{"grow": 0.18, "from": 0.05, "fin": 0.02, "fout": 0.05})
	var spots := []
	var frozen := _frozen_spots(center, origin, 7)
	for k in frozen.size():
		spots.append([frozen[k][0], frozen[k][1], time * 0.2 + 0.04 * float(k), 1.5])
	var fx := _fx(root)
	for s in spots:
		fx.flash(s[0], 0.6, TIME, s[2], 0.2)
	fx.flush()
	if not K.lean():
		_hanging(root, spots, time * 0.8 + 0.15)


## ประหารกาลเวลา: time starts again. The hanging rounds slam into the foe, one rail of
## violet light executes it, the clock bursts into shards and the ground is scorched.
static func art_bullet_time_execution(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	var root := _world(parent, center, 1.5, "TimeExecution")
	if not root:
		return
	var target := Vector3.UP * 1.1
	var feet := origin - center
	var fwd := _forward(origin, center)
	var from := muzzle(feet, atan2(fwd.x, fwd.z), 1.0)
	# The veil collapses into the foe.
	root.add(K.mesh("sphere"), K.VEIL, STILL.merged({"mode": 15, "p1": 1.2, "gain": 0.35}), target, Vector3.ONE * 3.2, Vector3.ZERO, 0.0, 0.25, {"to": Vector3.ONE * 0.05, "fin": 0.01, "fout": 0.1})
	var fx := _fx(root)
	_muzzles(fx, feet, fwd, 1.3, 0.0, [1.0])
	fx.tracer(from, target + fwd * 2.5, 0.18, RAIL, 0.0, 0.04, 0.45, 1.6)
	fx.tracer(from, target + fwd * 2.5, 0.7, TIME, 0.0, 0.04, 0.5, 1.0)
	fx.tracer(from, target + fwd * 2.5, 1.4, TIME_DEEP, 0.0, 0.05, 0.5, 0.4)
	var flight := 0.1
	var released := []
	for s in _frozen_spots(center, origin, 7):
		var spot: Vector3 = s[0]
		var d := (target - spot)
		released.append([target, d.normalized(), 0.02 * float(released.size()), 1.5])
		fx.tracer(spot, target, 0.12, TIME, 0.02 * float(released.size()), 0.03, 0.2, 1.0)
	# The burst: the clock shatters.
	_burst(fx, target, 1.2, TIME, flight + 0.05, fwd, 22)
	fx.sparks(Vector3.UP * 1.3, 20, RAIL, flight + 0.05, 9.0, 0.6, 0.2, Vector3.UP, 1.2)
	fx.flash(target, 2.0, TIME, flight + 0.08, 0.35)
	fx.ring(Vector3.ZERO, 3.4, TIME, flight + 0.05, 0.6, Vector3.UP, 0.6)
	fx.ring(Vector3.ZERO, 2.4, CRIMSON, flight + 0.1, 0.5, Vector3.UP, 0.0)
	fx.glyph(Vector3.UP * 0.08, 2.6, TIME_DEEP, 0.0, 1.2, 12, Vector3.UP, 3.0)
	fx.scorch(Vector3.ZERO, 1.8, flight + 0.05, 1.6)
	fx.motes(Vector3.ZERO, 1.8, 14, TIME, flight, 1.1, 0.6)
	fx.flush()
	if not K.lean():
		_rounds(root, released, 2.0, flight, false)
	_light(root, target, Color("c0a8ff"), 3.0, 7.0, flight, 0.5)


# ---------------------------------------------------------------------------
# Line 8: the six rounds (ultimate)
# ---------------------------------------------------------------------------

## Where the six glyphs of the judgment hang (offsets from the shooter's feet).
## [param face] is the way the hexagon faces: the aim, tilted a little towards the camera
## side so the field camera sees it open.
static func _hexagon(fwd: Vector3, face: Vector3) -> Array:
	var right := face.cross(Vector3.UP).normalized()
	var out := []
	for k in 6:
		var a := TAU * float(k) / 6.0
		out.append(Vector3.UP * (MUZZLE_Y + 0.7) + fwd * 0.9 + (right * cos(a) + Vector3.UP * sin(a)) * 1.4)
	return out


## The judgment's charge: the six glyphs open one by one in a hexagon before the shooter,
## each lit by a rune round.
static func windup_six_rune_judgment(parent: Node3D, _skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var root := _world(parent, origin, time + 0.1, "SixCharge")
	if not root:
		return
	var fwd := _forward(origin, aim)
	var fx := _fx(root)
	var face := (fwd + root.toward_camera() * 0.9).normalized()
	var hex := _hexagon(fwd, face)
	for k in 6:
		var t := time * 0.8 * float(k) / 6.0
		fx.glyph(hex[k], 0.9, RUNE_DEEP if k % 2 == 0 else GOLD_DEEP, t, time - t + 0.1, 6, face, 6.0)
		fx.flash(hex[k], 0.7, GOLD, t, 0.2)
	fx.gather(Vector3.UP * (MUZZLE_Y + 0.5) + fwd * 0.9, 2.2, 16, RUNE, 0.0, time)
	fx.flush()


## พิพากษาหกนัด: six glyphs fire one after another, each a white-cored rune tracer with a
## muzzle flash, converging on the foe; a hexagram burns under it and the last round
## bursts in gold and crimson.
static func art_six_rune_judgment(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	var root := _world(parent, origin, 1.6, "SixRune")
	if not root:
		return
	var fwd := _forward(origin, center)
	var dir := center - origin
	dir.y = 0.0
	var target := dir + Vector3.UP * 1.1
	var face := (fwd + root.toward_camera() * 0.9).normalized()
	var hex := _hexagon(fwd, face)
	var fx := _fx(root)
	for k in 6:
		var at: Vector3 = hex[k]
		var t := 0.07 * float(k)
		var pal: Dictionary = GOLD if k % 2 == 0 else RUNE
		_air_glyph(root, at, face, 0.85, RUNE_DEEP if k % 2 == 0 else GOLD_DEEP, 0.0, 0.25 + t)
		fx.flash(at, 0.9, GOLD, t, 0.2)
		fx.sparks(at, 4, pal, t, 6.0, 0.3, 0.12, fwd, 0.5)
		fx.tracer(at, target, 0.07, RAIL, t, 0.04, 0.18, 1.4)
		fx.tracer(at, target, 0.24, pal, t, 0.04, 0.22, 0.9)
		fx.flash(target, 1.2, pal, t + 0.05, 0.2)
		fx.ring(target, 1.1 + 0.15 * float(k), pal, t + 0.05, 0.3, fwd, 0.0)
	var end := 0.45
	_burst(fx, target, 1.4, GOLD, end, fwd, 24)
	fx.ring(dir, 3.6, CRIMSON, end + 0.05, 0.6, Vector3.UP, 0.0)
	fx.glyph(dir + Vector3.UP * 0.08, 2.6, GOLD_DEEP, 0.1, 1.1, 6, Vector3.UP, 3.0)
	fx.scorch(dir, 1.8, end, 1.6)
	fx.motes(dir, 1.8, 12, GOLD, end, 1.0, 1.4)
	fx.flush()
	_ground_glyph(root, Vector3.ZERO, 1.9, RUNE_DEEP, 0.0, 1.0, 6, 2.0)
	_light(root, target, Color("ffe0a0"), 3.0, 7.0, end, 0.5)


## Where the giant cylinder turns over the area.
const REVOLVER_UP := 6.2


## The apocalypse's charge: the giant cylinder gathers over the area, its sky glyph
## writing itself and its six chambers lighting one by one.
static func windup_revolver_apocalypse(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, time: float) -> void:
	var radius := float(skill.get("radius", 10.0))
	var root := _world(parent, Vector3(aim.x, origin.y, aim.z), time + 0.1, "RevolverCharge")
	if not root:
		return
	var sky := Vector3.UP * REVOLVER_UP
	root.add(K.mesh("quad"), _lit(), RUNE_DEEP.merged({"mode": 17, "p1": 6.0, "p2": 1.1, "gain": 0.9}), sky, Vector3.ONE * radius * 0.55, K.FLAT, 0.0, time + 0.1,
		{"grow": time, "from": 0.4, "fin": 0.05, "fout": 0.05, "spin": Vector3(0, 1.0, 0)})
	root.add(Meshes.get_mesh("cylinder"), K.SOLID, LIT_LOOK, sky, Vector3.ONE * radius * 0.34, Vector3.ZERO, 0.0, time + 0.1,
		{"grow": time * 0.8, "from": 0.1, "fin": 0.05, "fout": 0.05, "spin": Vector3(0, 1.5, 0)})
	var fx := _fx(root)
	fx.gather(sky, radius * 0.5, 20, RUNE, 0.0, time)
	for k in 6:
		var a := TAU * float(k) / 6.0
		fx.flash(sky + Vector3(cos(a), 0, sin(a)) * radius * 0.2, 1.4, GOLD, time * float(k) / 7.0, 0.3)
	fx.flush()


## ลูกโม่วันสิ้นโลก: a giant revolver cylinder of six glyph chambers turns in the sky over
## the area under a field of stars and fires its six rounds down as rails; each lands in
## a burst, a ring and a crater of scorch, then the ground glyph bursts in gold and crimson.
static func art_revolver_apocalypse(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	var radius := float(skill.get("radius", 10.0))
	var root := _root(parent, center, origin, 1.9, "RevolverApocalypse")
	if not root:
		return
	var sky := Vector3.UP * REVOLVER_UP
	root.add(K.mesh("quad"), _lit(), RUNE_DEEP.merged({"mode": 17, "p1": 6.0, "p2": 0.0, "gain": 0.95}), sky, Vector3.ONE * radius * 0.55, K.FLAT, 0.0, 1.5, {"grow": 0.1, "from": 0.9, "fin": 0.02, "fout": 0.4, "spin": Vector3(0, 2.4, 0)})
	root.add(K.mesh("quad"), _lit(), ASTRAL.merged({"mode": 4, "p1": 0.6, "gain": 1.0}), sky + Vector3.UP * 0.1, Vector3.ONE * radius * 0.5, K.FLAT, 0.0, 1.4, {"grow": 0.15, "from": 0.5, "fin": 0.03, "fout": 0.4})
	root.add(Meshes.get_mesh("cylinder"), K.SOLID, LIT_LOOK, sky - Vector3.UP * 0.2, Vector3.ONE * radius * 0.34, Vector3.ZERO, 0.0, 1.4,
		{"fin": 0.02, "fout": 0.4, "spin": Vector3(0, 6.0, 0)})
	_ground_glyph(root, Vector3.ZERO, radius, RUNE_DEEP, 0.0, 1.7, 6, 0.6)
	root.add(K.mesh("quad"), _lit(), CRIMSON.merged({"mode": 17, "p1": 12.0, "p2": 2.0, "gain": 0.8}), Vector3.UP * 0.1, Vector3.ONE * radius * 0.6, K.FLAT, 0.1, 1.5,
		{"grow": 0.2, "from": 0.3, "fin": 0.05, "fout": 0.4, "spin": Vector3(0, -1.0, 0)})
	var fx := _fx(root)
	var drops := []
	for k in 6:
		var a := TAU * float(k) / 6.0
		var chamber := sky + Vector3(sin(a), 0, cos(a)) * radius * 0.2
		var spot := Vector3(sin(a + 0.5), 0, cos(a + 0.5)) * radius * 0.45
		var t := 0.12 + 0.07 * float(k)
		fx.glyph(chamber - Vector3.UP * 0.15, 1.6, GOLD_DEEP, 0.0, t + 0.2, 5, Vector3.UP, 6.0)
		fx.flash(chamber, 2.0, GOLD, t, 0.25)
		fx.tracer(chamber, spot, 0.22, RAIL, t, 0.04, 0.4, 1.5)
		fx.tracer(chamber, spot, 0.7, RUNE, t, 0.04, 0.45, 1.0)
		_burst(fx, spot + Vector3.UP * 0.9, 1.2, GOLD, t + 0.05, Vector3.UP, 12)
		fx.ring(spot, 3.0, RUNE, t + 0.05, 0.55, Vector3.UP, 0.6)
		fx.glyph(spot + Vector3.UP * 0.07, 2.0, GOLD_DEEP, t + 0.04, 0.9, 6, Vector3.UP, 4.0)
		fx.scorch(spot, 2.4, t + 0.05, 1.7)
		drops.append([spot, spot - chamber, t - 0.08, 2.4])
	fx.ring(Vector3.ZERO, radius, RAIL, 0.6, 0.75, Vector3.UP, 0.7)
	fx.ring(Vector3.ZERO, radius * 0.8, CRIMSON, 0.66, 0.65, Vector3.UP, 0.0)
	fx.flash(Vector3.UP * 1.0, radius * 0.35, RUNE, 0.6, 0.4)
	fx.sparks(Vector3.UP * 0.5, 26, GOLD, 0.6, 11.0, 0.7, 0.22, Vector3.UP, 1.1)
	fx.motes(Vector3.ZERO, radius * 0.8, 22, RUNE, 0.55, 1.2, 1.6)
	fx.flush()
	if not K.lean():
		var ds := []
		for d in drops:
			ds.append([d[0], (d[1] as Vector3).normalized(), d[2], d[3]])
		_rounds(root, ds, REVOLVER_UP, 0.08, false)
	_light(root, Vector3.UP * 2.0, Color("9ae8ff"), 4.0, radius + 4.0, 0.15, 0.8)


# ---------------------------------------------------------------------------
# The lower star skills (StarSkillArt.strike hands each contact beat here)
# ---------------------------------------------------------------------------

## Decorations a lower star beat leaves free for the star's own silhouette and hits
## (low / medium / high quality).
const STAR_HEADROOM := [30, 16, 30]


## A contact beat [param index] of a lower star skill at [param point] from [param source].
static func star(parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	if not owns_star(skill) or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	# The star skill's own silhouette (StarSkillArt, drawn after this) keeps its room.
	if not VfxBudget.can_decorate(STAR_HEADROOM[VfxBudget.quality()]):
		return
	var fn := "star_" + String(skill.id)
	if has_art(fn):
		(GunslingerSkillArt as Script).callv(fn, [parent, skill, point, index, source])


## ดาวตกกระสุนรูน: each beat a sky glyph opens and big rune rounds fall out of it like
## meteors, each in a rail of light, landing in a crater of sparks and scorch.
static func star_rune_meteor_salvo(parent: Node3D, skill: Dictionary, point: Vector3, index: int, _source: Vector3) -> void:
	var radius := float(skill.get("radius", 6.5))
	var root := _world(parent, point, 1.3, "RuneMeteor%d" % index)
	if not root:
		return
	var sky := Vector3.UP * 5.5
	root.add(K.mesh("quad"), _lit(), GLYPH.merged({"mode": 17, "p1": 6.0, "p2": 6.0, "gain": 0.95}), sky, Vector3.ONE * radius * 0.5, K.FLAT, 0.0, 0.8, {"grow": 0.1, "from": 0.4, "fin": 0.02, "fout": 0.3, "spin": Vector3(0, 2.0, 0)})
	root.add(K.mesh("quad"), _lit(), GOLD_DEEP.merged({"mode": 17, "p1": 12.0, "p2": 4.0, "gain": 0.9}), sky - Vector3.UP * 0.3, Vector3.ONE * radius * 0.3, K.FLAT, 0.0, 0.7, {"grow": 0.1, "from": 0.4, "fin": 0.02, "fout": 0.3, "spin": Vector3(0, -3.0, 0)})
	var fx := _fx(root)
	var n := fx.n_of(7, 3)
	var drops := []
	for k in n:
		var spot := K.scatter(k, n, radius * 0.8, float(index))
		var top := sky + spot * 0.3
		var t := 0.03 * float(k)
		fx.tracer(top, spot, 0.12, RAIL, t, 0.05, 0.25, 1.4)
		fx.tracer(top, spot, 0.42, GOLD if k % 2 == 0 else RUNE, t, 0.05, 0.3, 0.95)
		_pock(fx, spot, 1.5, RUNE if k % 2 == 0 else GOLD, t + 0.1, 8)
		drops.append([spot, (spot - top).normalized(), t, 1.8])
	fx.ring(Vector3.ZERO, radius, GLYPH, 0.1, 0.55, Vector3.UP, 0.6)
	fx.ring(Vector3.ZERO, radius * 0.7, CRIMSON, 0.15, 0.5, Vector3.UP, 0.0)
	fx.motes(Vector3.ZERO, radius * 0.7, 10, GLYPH, 0.15, 0.9, 1.3)
	fx.flush()
	if not K.lean():
		_rounds(root, drops, 5.5, 0.1, false)
	_light(root, Vector3.UP * 1.5, Color("9ae4ff"), 2.5, radius + 2.0, 0.1, 0.45)


## หกนัดประหาร: each of the six beats a round from alternate pistols (a muzzle glyph, a
## white-cored tracer, a burst on the foe); the last a rail wrapped in rune ribbons that
## bursts through in gold and crimson.
static func star_hexa_execution(parent: Node3D, _skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	var root := _world(parent, source, 1.0, "HexaShot%d" % index)
	if not root:
		return
	var dir := point - source
	dir.y = 0.0
	var fwd := dir.normalized() if dir.length() > 0.3 else Vector3(0, 0, 1)
	var yaw := atan2(dir.x, dir.z)
	var last := index >= 5
	var from := muzzle(Vector3.ZERO, yaw, 1.0 if index % 2 == 0 else -1.0)
	var to := dir + Vector3.UP * 1.1
	_air_glyph(root, from, to - from, 0.9 if last else 0.5, GOLD_DEEP if last else RUNE_DEEP, 0.0, 0.35, 6)
	var fx := _fx(root)
	fx.flash(from, 1.4 if last else 0.8, GOLD, 0.0, 0.2)
	fx.sparks(from, 6, GOLD, 0.0, 7.0, 0.35, 0.13, to - from, 0.5)
	var past := to + fwd * (4.0 if last else 0.0)
	fx.tracer(from, past, 0.2 if last else 0.07, RAIL, 0.0, 0.04, 0.3, 1.5)
	fx.tracer(from, past, 0.7 if last else 0.24, RAIL if last else (GOLD if index % 2 == 0 else RUNE), 0.0, 0.04, 0.32, 1.0)
	_burst(fx, to, 1.8 if last else 0.9, GOLD if last else RUNE, 0.04, fwd, 18 if last else 8)
	if last:
		root.add(K.mesh("helix"), _lit(), GOLD.merged({"mode": 16, "p1": 9.0, "p2": 3.0, "gain": 0.95}), from, Vector3(0.5, from.distance_to(past) / 2.6, 0.5), _along(past - from), 0.0, 0.5, {"fin": 0.01, "fout": 0.25})
		fx.ring(dir, 3.5, CRIMSON, 0.08, 0.55, Vector3.UP, 0.0)
		fx.glyph(dir + Vector3.UP * 0.08, 2.4, GOLD_DEEP, 0.0, 0.9, 6, Vector3.UP, 4.0)
		fx.scorch(dir, 1.8, 0.05, 1.5)
		_light(root, to, Color("ffe0a0"), 3.0, 7.0, 0.04, 0.4)
	fx.flush()


## ลูกโม่เกินพิกัด: the six chambers overheat round the shooter (the buff's own beat): the
## draw with its cylinder, ringed by crimson heat.
static func star_chamber_overdrive(parent: Node3D, _skill: Dictionary, point: Vector3, _index: int, _source: Vector3) -> void:
	var root := _draw(parent, point, 6, 1.5, "Overdrive")
	if not root:
		return
	root.add(K.mesh("column"), _lit(), CRIMSON.merged({"mode": 14, "p1": 2.5, "p2": 2.0, "gain": 0.55}), Vector3.ZERO, Vector3(1.4, 2.2, 1.4), Vector3.ZERO, 0.1, 1.1, {"grow": 0.2, "from": 0.3, "fin": 0.05, "fout": 0.4})
	var fx := _fx(root)
	fx.ring(Vector3.ZERO, 4.0, CRIMSON, 0.1, 0.6, Vector3.UP, 0.6)
	fx.glyph(Vector3.UP * 0.1, 2.8, CRIMSON, 0.0, 1.2, 6, Vector3.UP, 3.0)
	fx.sparks(Vector3.UP * 1.2, 16, CRIMSON, 0.2, 6.0, 0.6, 0.16, Vector3.UP, 1.0)
	fx.flush()


## วอลทซ์ปืนเหนือเมฆา: each wave the airborne shooter's ring of rounds rains on the area:
## rounds in white-cored tracers, pocks where they land, the ground glyph and its shock.
static func star_sky_gun_waltz(parent: Node3D, skill: Dictionary, point: Vector3, index: int, _source: Vector3) -> void:
	var radius := float(skill.get("radius", 7.5))
	var root := _world(parent, point, 1.1, "SkyWaltz%d" % index)
	if not root:
		return
	var fx := _fx(root)
	var n := fx.n_of(10, 4)
	var drops := []
	for k in n:
		var a := TAU * float(k) / float(n) + float(index) * 0.4
		var spot := Vector3(sin(a), 0, cos(a)) * radius * (0.35 + 0.15 * float(index % 3))
		var top := Vector3.UP * 5.5 + spot * 0.2
		var t := 0.02 * float(k)
		var pal: Dictionary = RUNE if k % 2 else GOLD
		fx.tracer(top, spot, 0.06, RAIL, t, 0.05, 0.2, 1.3)
		fx.tracer(top, spot, 0.22, pal, t, 0.05, 0.22, 0.9)
		_pock(fx, spot, 1.0, pal, t + 0.08, 5)
		if k % 2 == 0:
			drops.append([spot, (spot - top).normalized(), t, 1.2])
	_ground_glyph(root, Vector3.ZERO, radius * 0.8, RUNE_DEEP, 0.0, 0.9, 6, 1.5)
	fx.ring(Vector3.ZERO, radius, GOLD, 0.1, 0.55, Vector3.UP, 0.6)
	fx.ring(Vector3.ZERO, radius * 0.6, CRIMSON, 0.15, 0.45, Vector3.UP, 0.0)
	fx.motes(Vector3.ZERO, radius * 0.6, 8, RUNE, 0.1, 0.9, 1.2)
	fx.flush()
	if not K.lean():
		_rounds(root, drops, 5.0, 0.1, false)


# ---------------------------------------------------------------------------
# The spectral pistol
# ---------------------------------------------------------------------------

## A spectral pistol for god_solid, its barrel along +Y from the grip at the origin:
## barrel, the six-chamber cylinder, the frame, a rune-lit grip and the front sight
## (COLOR the paint, UV.x how self-lit). Built once.
static func gun_mesh() -> Mesh:
	if _gun_mesh != null:
		return _gun_mesh
	var b := K.Build.new()
	var steel := Color("dff4ff")
	var dark := Color("2a4a7a")
	var glow := Color("8ff4ff")
	b.emit = 0.2
	# Barrel: a long tube up +Y with a muzzle ring.
	b.tube([Vector3(0, 0.05, 0.05), Vector3(0, 0.55, 0.05)], [0.045, 0.04], 8, steel, steel)
	b.emit = 1.0
	b.tube([Vector3(0, 0.53, 0.05), Vector3(0, 0.58, 0.05)], [0.06, 0.06], 8, glow, glow)
	b.emit = 0.3
	# Cylinder of six chambers.
	b.tube([Vector3(0, -0.02, 0.05), Vector3(0, 0.12, 0.05)], [0.085, 0.085], 10, dark, steel)
	b.emit = 1.0
	for k in 6:
		var a := TAU * float(k) / 6.0
		b.ball(Vector3(cos(a) * 0.06, 0.122, 0.05 + sin(a) * 0.06), Vector3.ONE * 0.016, glow, glow, 5, 3)
	b.emit = 0.25
	# Frame and grip, angled back down from the cylinder.
	b.tube([Vector3(0, -0.04, 0.02), Vector3(0, -0.12, -0.12), Vector3(0, -0.2, -0.2)], [0.05, 0.055, 0.05], 6, dark, dark)
	b.emit = 0.8
	b.tube([Vector3(0, -0.1, -0.1), Vector3(0, -0.18, -0.17)], [0.02, 0.02], 4, glow, glow)
	b.emit = 0.3
	b.cone(Vector3(0, 0.5, 0.1), Vector3(0, 0.52, 0.14), 0.015, 4, steel, steel)
	_gun_mesh = b.commit()
	return _gun_mesh
