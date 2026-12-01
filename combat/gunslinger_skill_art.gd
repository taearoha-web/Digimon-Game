class_name GunslingerSkillArt
extends RefCounted
## The gunslinger's (นักแม่นปืน) art: its basic shots and every skill of its 8 lines and its
## four lower star skills, each drawn by ONE function of its own (art_<skill id> /
## star_<skill id>), so each can be reworked alone. The class reads as rune gunnery:
## muzzle glyph circles open before every shot, rune rounds fly as cyan-gold tracers,
## glyph circles hang in the sky and rain bullets, spectral pistols turn round the shooter,
## and bullet time paints a violet clock face over its mark. A skill that spent the Rune
## Chamber (RuneChamber.prime: "rune_spent") also bursts that many rune rounds out of the
## shooter's cylinder (discharge).
##
## Built on GodRangedKit roots (combat/god_art/_kit_ranged.gd): every piece one draw call
## and one VfxBudget decoration, animated in its shader on the root's clock, freed with
## the root. Cosmetic only: it never selects victims, deals damage or changes timing
## (the hero, Companion and Rival own every hit).

const K := preload("res://combat/god_art/_kit_ranged.gd")
## Palettes (god_glow's core / mid / edge).
const RUNE := {"c_core": Color("f2ffff"), "c_mid": Color("5ae8f0"), "c_edge": Color("1a5aa8")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("c0601a")}
const TIME := {"c_core": Color("fbf6ff"), "c_mid": Color("a88bff"), "c_edge": Color("3a1a8a")}
const RAIL := {"c_core": Color("ffffff"), "c_mid": Color("b8f4ff"), "c_edge": Color("2a7aff")}
const GLYPH := {"c_core": Color("f0fbff"), "c_mid": Color("7ad8ff"), "c_edge": Color("1a3a9a")}
## The spectral pistol's paint (god_solid).
const GUN_LOOK := {"glow": Color("8ff4ff"), "rim": 0.6, "shadow": Color("1a3a6a"), "tint": Color("cfefff"), "ember": Color("5ae8f0")}
## Height of the pistols' muzzles, and how far ahead / aside of the body they sit.
const MUZZLE_Y := 1.2
const MUZZLE_AHEAD := 0.55
const MUZZLE_SIDE := 0.3
## Bullet speed of the tracers (m/s): the flight time the shots land on.
const BULLET_SPEED := 36.0
static var _gun_mesh: Mesh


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


## A root on the shooter at [param origin] whose +Z points at [param aim].
static func _on_shooter(parent: Node3D, origin: Vector3, aim: Vector3, seconds: float, label: String) -> K:
	var d := aim - origin
	d.y = 0.0
	return _root(parent, origin, origin - (d if d.length() > 0.05 else Vector3(0, 0, 1)), seconds, label)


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
	root.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 17, "p1": float(points), "p2": 3.0, "gain": 0.95}), at + Vector3.UP * 0.06, Vector3.ONE * radius, K.FLAT, start, seconds,
		{"grow": 0.18, "from": 0.35, "fin": 0.05, "fout": 0.3, "spin": Vector3(0, spin, 0)})


## A glyph circle standing in the air, its face along [param direction] (a muzzle glyph,
## the sky glyphs).
static func _air_glyph(root: K, at: Vector3, direction: Vector3, radius: float, pal: Dictionary, start: float, seconds: float, points := 6) -> void:
	root.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 17, "p1": float(points), "p2": 5.0, "gain": 1.0}), at, Vector3.ONE * radius, _facing(direction), start, seconds,
		{"grow": 0.1, "from": 0.2, "fin": 0.03, "fout": 0.2})


## A tracer of light (god_glow mode 16 on the beam mesh) drawn out from [param from] to
## [param to], reaching it in [param reach] seconds.
static func _tracer(root: K, from: Vector3, to: Vector3, width: float, pal: Dictionary, start: float, reach: float, linger := 0.12) -> void:
	var d := to - from
	if d.length() < 0.05:
		return
	root.add(K.mesh("beam"), K.GLOW, pal.merged({"mode": 16, "p1": 6.0, "p2": 1.0, "gain": 1.1}), from, Vector3(width, d.length(), width), _along(d), start, reach * 4.0 + linger,
		{"fin": 0.01, "fout": linger})


## A flash at a point: a soft disc and a four-point star.
static func _flash(root: K, at: Vector3, size: float, pal: Dictionary, start: float, seconds := 0.22) -> void:
	root.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 0, "billboard": true, "p1": 1.6, "gain": 0.9}), at, Vector3.ONE * size, Vector3.ZERO, start, seconds, {"grow": seconds * 0.4, "from": 0.4, "fin": 0.01, "fout": seconds * 0.6})
	root.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 10, "billboard": true, "gain": 1.0}), at, Vector3.ONE * size * 0.8, Vector3.ZERO, start, seconds * 0.8, {"fin": 0.01, "fout": seconds * 0.5})


## A shock ring on the ground.
static func _shock(root: K, at: Vector3, radius: float, pal: Dictionary, start: float, seconds := 0.5) -> void:
	root.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 1, "p1": 1.0, "p2": 0.6, "gain": 0.9}), at + Vector3.UP * 0.08, Vector3.ONE * radius, K.FLAT, start, seconds, {"fin": 0.01})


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
	root.swarm(K.mesh("quad"), K.GLOW, pal.merged({"mode": 9, "billboard": true, "life": 1.0, "drift": Vector3(0, 1.4, 0), "sway": 0.3}), xforms, customs, start, seconds, {"fin": 0.01})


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
	root.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "life": 0.7, "burst": 4.0, "grow": Vector2(1.0, 0.4)}), xforms, customs, 0.0, 0.85, {"fin": 0.01})
	root.add(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 1, "p1": 0.8, "gain": 0.8}), Vector3.UP * RuneChamberPips.HEIGHT, Vector3.ONE * (0.6 + 0.15 * float(rounds)), K.FLAT, 0.0, 0.45, {"fin": 0.01})


# ---------------------------------------------------------------------------
# Basic shots
# ---------------------------------------------------------------------------

## A basic shot: the [param side] pistol (1 right, -1 left) of a body at [param at] facing
## [param yaw] fires at [param to]: a small glyph opens at the muzzle, a flash, and a rune
## tracer flies to the target (two side by side when [param twin]: the ★500 eternal
## chamber's twin round). Returns the flight time the hit lands on.
static func basic_shot(parent: Node3D, shooter: Node3D, at: Vector3, yaw: float, to: Vector3, side: float, twin := false) -> float:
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

## The wind-up: a glyph opens under the shooter and its twin muzzles glow.
static func anticipate(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, duration: float, _visual: HeroVisual = null) -> void:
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
		root.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 0, "billboard": true, "p1": 2.0, "gain": 0.8}), m, Vector3.ONE * 0.35, Vector3.ZERO, time * 0.3, time * 0.75, {"grow": time * 0.5, "from": 0.2, "fin": 0.05, "fout": 0.08})


## The release: the skill's own art function draws it.
static func play(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, wait := 0.0) -> void:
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


## A ricochet's link: the round snaps from foe to foe with a glyph spark where it bounces.
static func link(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3) -> void:
	var root := _root(parent, from, from, 0.5, "Ricochet_" + String(skill.id))
	if not root:
		return
	root.rotation = Vector3.ZERO
	var pal := palette(skill)
	_tracer(root, Vector3.ZERO, to - from, 0.13, pal, 0.0, 0.06, 0.12)
	_air_glyph(root, to - from, from - to, 0.45, RUNE, 0.04, 0.3, 5)
	_flash(root, to - from, 0.6, GOLD, 0.04, 0.18)


## A projectile skill's flight: a rune round (a hot tracer and its muzzle glyph). The hit
## lands on the caller's own clock.
static func flight(parent: Node3D, skill: Dictionary, from: Vector3, to: Vector3, seconds: float, size := 1.0) -> Node3D:
	var root := _root(parent, from, from, seconds + 0.35, "Round_" + String(skill.id))
	if not root:
		return null
	root.rotation = Vector3.ZERO
	var pal := palette(skill)
	_air_glyph(root, Vector3.ZERO, to - from, 0.45 * size, pal, 0.0, 0.3, 6)
	_tracer(root, Vector3.ZERO, to - from, 0.16 * size, pal, 0.0, seconds, 0.1)
	_flash(root, Vector3.ZERO, 0.6 * size, GOLD, 0.0, 0.16)
	return root


## A contact: a rune star and a small shock ring on the struck body.
static func contact(parent: Node3D, skill: Dictionary, at: Vector3) -> void:
	if not owns(skill):
		return
	var root := _root(parent, at, at, 0.5, "Hit_" + String(skill.id))
	if not root:
		return
	_flash(root, Vector3.ZERO, 0.9, palette(skill), 0.0, 0.22)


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

## กระสุนมนตรา: a quick rune round; its muzzle glyph and a small glyph under the feet.
static func art_rune_shot(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	var root := _on_shooter(parent, origin, center, 0.6, "RuneShot")
	if root:
		_ground_glyph(root, Vector3.ZERO, 1.0, RUNE, 0.0, 0.55, 6, 2.0)
		_motes(root, Vector3.ZERO, 0.8, 6, RUNE, 0.0, 0.6)


## Shared by the two rails: [param rings] accelerator glyphs along the barrel axis, the
## rail itself from the muzzle through the target and on (the pierce), and its afterglow.
static func _rail(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, rings: int, width: float, label: String) -> void:
	var dir := center - origin
	dir.y = 0.0
	if dir.length() < 0.5:
		dir = Vector3(0, 0, 1)
	var reach := float((skill.get("pierce", {}) as Dictionary).get("len", 14.0))
	var root := _on_shooter(parent, origin, center, 1.2, label)
	if not root:
		return
	# The root's +Z is the barrel's way.
	var fwd := Vector3(0, 0, 1)
	var start := Vector3.UP * MUZZLE_Y + fwd * MUZZLE_AHEAD
	for k in rings:
		_air_glyph(root, start + fwd * (0.45 * float(k)), fwd, 0.55 + 0.18 * float(k), RAIL if k % 2 == 0 else RUNE, 0.02 * float(k), 0.6, 6 + k)
	_tracer(root, start, start + fwd * reach, width, RAIL, 0.0, 0.05, 0.35)
	_tracer(root, start, start + fwd * reach, width * 2.6, RUNE, 0.0, 0.05, 0.25)
	_flash(root, start, 1.2, RAIL, 0.0, 0.25)
	root.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 5, "p1": 30.0, "gain": 0.5}), fwd * reach * 0.5 + Vector3.UP * 0.07, Vector3(width * 2.5, reach * 0.5, 1.0), K.FLAT, 0.0, 0.7, {"fin": 0.01, "fout": 0.5})
	_motes(root, start + fwd * reach * 0.5, reach * 0.4, 12, RAIL, 0.05, 0.9)


## กระสุนรางมนตรา: three accelerator glyphs and a white-blue rail through the line.
static func art_rune_railshot(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_rail(parent, skill, center, origin, 3, 0.35, "Railshot")


## ปืนรางดารา: five accelerator glyphs, a wider rail and a star at its end.
static func art_astral_railgun(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_rail(parent, skill, center, origin, 5, 0.55, "Railgun")
	var root := _root(parent, center, origin, 0.9, "RailgunStar")
	if root:
		_flash(root, Vector3.UP * 1.0, 2.6, RAIL, 0.0, 0.4)
		_shock(root, Vector3.ZERO, 3.2, RAIL, 0.0, 0.6)


# ---------------------------------------------------------------------------
# Line 2: ricochet (chain; the links draw each bounce)
# ---------------------------------------------------------------------------

static func _ricochet_open(parent: Node3D, center: Vector3, origin: Vector3, size: float, label: String) -> void:
	var root := _on_shooter(parent, origin, center, 0.6, label)
	if root:
		_ground_glyph(root, Vector3.ZERO, size, GOLD, 0.0, 0.55, 5, 2.4)
		_flash(root, Vector3(0, MUZZLE_Y, MUZZLE_AHEAD), 0.8 * size, GOLD, 0.0, 0.2)


## กระสุนสะท้อน: a gold glyph and the opening shot; the links draw every bounce.
static func art_ricochet_shot(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_ricochet_open(parent, center, origin, 1.0, "Ricochet")


## พายุกระสุนสะท้อน: both guns open the storm.
static func art_ricochet_storm(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_ricochet_open(parent, center, origin, 1.4, "RicochetStorm")


## กระสุนสะท้อนไร้สิ้นสุด: a ring of gold glyphs round the first foe as the round starts its
## endless bounce.
static func art_infinite_ricochet(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_ricochet_open(parent, center, origin, 1.8, "InfiniteRicochet")
	var root := _root(parent, center, origin, 0.9, "InfiniteRing")
	if root:
		for k in 5:
			var a := TAU * float(k) / 5.0
			_air_glyph(root, Vector3(sin(a) * 2.2, 1.1, cos(a) * 2.2), Vector3(-sin(a), 0, -cos(a)), 0.5, GOLD, 0.05 * float(k), 0.6, 5)


# ---------------------------------------------------------------------------
# Line 3: the spinning twin-gun barrage (burst round the shooter)
# ---------------------------------------------------------------------------

## The barrage: a glyph under the shooter, [param shots] tracers fanning out all round in a
## spiral (both guns), spectral pistols orbiting when [param guns] > 0.
static func _barrage(parent: Node3D, skill: Dictionary, origin: Vector3, shots: int, guns: int, label: String) -> void:
	var radius := float(skill.get("radius", 4.5))
	var root := _root(parent, origin, origin, 1.1, label)
	if not root:
		return
	_ground_glyph(root, Vector3.ZERO, radius, RUNE, 0.0, 0.9, 6, 3.0)
	_shock(root, Vector3.ZERO, radius * 1.05, GOLD, 0.15, 0.55)
	var n := VfxBudget.count(shots, 6)
	for k in n:
		var a := TAU * float(k) / float(n) * 1.5
		var out := Vector3(sin(a), 0, cos(a))
		var from := Vector3.UP * MUZZLE_Y + out * 0.4
		_tracer(root, from, out * radius + Vector3.UP * 0.6, 0.12, GOLD if k % 2 == 0 else RUNE, 0.35 * float(k) / float(n), 0.05, 0.12)
	for g in guns:
		var a := TAU * float(g) / float(maxi(guns, 1))
		_gun(root, Vector3(sin(a), 1.4, cos(a)) * 1.3, Vector3(sin(a), 0, cos(a)), 0.9, 0.0, 0.9, {"spin": Vector3(0, 0, 0)})
	_motes(root, Vector3.ZERO, radius * 0.7, 10, RUNE, 0.1, 0.9)


## ระบำปืนคู่: a quick spin, twelve rounds round the shooter.
static func art_twin_spin(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	_barrage(parent, skill, origin, 12, 0, "TwinSpin")


## วอลทซ์ห่ากระสุน: twenty rounds and two spectral pistols waltzing round the shooter.
static func art_barrage_waltz(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	_barrage(parent, skill, origin, 20, 2, "BarrageWaltz")


## เรเควียมพายุลูกโม่: thirty rounds, six pistols round a revolver glyph, and a gold cyclone ring.
static func art_cyclone_requiem(parent: Node3D, skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	_barrage(parent, skill, origin, 30, 6, "CycloneRequiem")
	var root := _root(parent, origin, origin, 1.0, "CycloneRing")
	if root:
		root.add(K.mesh("column"), K.GLOW, RUNE.merged({"mode": 3, "p1": 3.0, "p2": 0.4, "gain": 0.25}), Vector3.ZERO, Vector3(float(skill.radius) * 0.6, 3.0, float(skill.radius) * 0.6), Vector3.ZERO, 0.0, 0.9, {"grow": 0.3, "from": 0.4, "fin": 0.05, "fout": 0.4, "spin": Vector3(0, 6.0, 0)})


# ---------------------------------------------------------------------------
# Line 4: glyph rain (blast, "rain": lands 0.55 s after the release)
# ---------------------------------------------------------------------------

## The rain: [param tiers] glyph circles stacked in the sky over the area, [param drops]
## rune rounds falling out of them onto the area until the landing, a ground glyph.
static func _glyph_rain(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, wait: float, tiers: int, drops: int, label: String) -> void:
	var radius := float(skill.get("radius", 4.5))
	var land := maxf(wait, 0.55)
	var root := _root(parent, center, origin, land + 1.0, label)
	if not root:
		return
	for t in tiers:
		var h := 5.0 + 0.9 * float(t)
		root.add(K.mesh("quad"), K.GLOW, GLYPH.merged({"mode": 17, "p1": float(5 + t), "p2": 4.0, "gain": 0.9}), Vector3.UP * h, Vector3.ONE * radius * (0.75 - 0.15 * float(t)), K.FLAT, 0.0, land + 0.6,
			{"grow": 0.25, "from": 0.3, "fin": 0.05, "fout": 0.4, "spin": Vector3(0, 1.2 * (1.0 if t % 2 == 0 else -1.0), 0)})
	_ground_glyph(root, Vector3.ZERO, radius, GLYPH, 0.0, land + 0.7, 6, 0.8)
	var n := VfxBudget.count(drops, 6)
	for k in n:
		var spot := K.scatter(k, n, radius * 0.9, float(tiers))
		var at := land * 0.3 + (land * 0.7) * float(k) / float(n)
		_tracer(root, spot + Vector3.UP * 5.0, spot, 0.1, RUNE if k % 3 else GOLD, at - 0.08, 0.06, 0.08)
	_shock(root, Vector3.ZERO, radius, GLYPH, land, 0.6)
	_motes(root, Vector3.ZERO, radius * 0.8, 14, GLYPH, land, 0.9)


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
## a violet dash trail, a glyph flashing at each stop; the shots draw by their flights.
static func _kata(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, phantoms: int, label: String) -> void:
	var dir := center - origin
	dir.y = 0.0
	var reach := clampf(dir.length() + 2.0, 4.0, float(skill.get("range", 10.0)))
	var root := _on_shooter(parent, origin, center, 1.0, label)
	if not root:
		return
	var fwd := Vector3(0, 0, 1)
	for p in phantoms:
		var side := (float(p) - float(phantoms - 1) * 0.5) * 1.2
		var lane := Vector3(side, 0, 0)
		var trail_from := lane + Vector3.UP * 1.0
		var trail_to := lane + fwd * reach + Vector3.UP * 1.0
		_tracer(root, trail_from, trail_to, 0.5, TIME, 0.04 * float(p), 0.07, 0.3)
		_gun(root, trail_from, fwd, 1.0, 0.04 * float(p), 0.4, {"travel": trail_to - trail_from, "tw": Vector2(0.0, 0.28), "ease": 2})
		for stop in 3:
			_air_glyph(root, lane + fwd * reach * (0.3 + 0.3 * float(stop)) + Vector3.UP * 1.0, fwd, 0.5, TIME, 0.08 * float(stop) + 0.04 * float(p), 0.35, 4)
	_ground_glyph(root, Vector3.ZERO, 1.3, TIME, 0.0, 0.6, 4, 3.0)


## ปืนกาตะ: one phantom dashes through the pack.
static func art_gun_kata(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_kata(parent, skill, center, origin, 1, "GunKata")


## กาตะเงามนตรา: three phantoms side by side.
static func art_phantom_kata(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_kata(parent, skill, center, origin, 3, "PhantomKata")


# ---------------------------------------------------------------------------
# Line 6: the draw (self buff, fills the chamber)
# ---------------------------------------------------------------------------

## The draw: [param guns] spectral pistols twirl round the shooter and snap into its hands,
## a gold glyph rises up its body and the six chambers light one by one.
static func _draw(parent: Node3D, origin: Vector3, guns: int, size: float, label: String) -> void:
	var root := _root(parent, origin, origin, 1.3, label)
	if not root:
		return
	_ground_glyph(root, Vector3.ZERO, 1.6 * size, GOLD, 0.0, 1.2, 6, 2.2)
	root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 6.0, "p2": 4.0, "gain": 0.8}), Vector3.UP * 0.1, Vector3.ONE * 1.1 * size, K.FLAT, 0.0, 1.1,
		{"travel": Vector3.UP * 2.0, "tw": Vector2(0.0, 0.9), "ease": 2, "fin": 0.05, "fout": 0.35, "spin": Vector3(0, 3.0, 0)})
	for g in guns:
		var a := TAU * float(g) / float(guns)
		var at := Vector3(sin(a), 1.2, cos(a)) * 1.1
		_gun(root, at, Vector3(cos(a), 0, -sin(a)), 0.9 * size, 0.0, 0.7, {"spin": Vector3(0, 9.0, 0), "travel": -Vector3(at.x, 0, at.z) * 0.7, "tw": Vector2(0.3, 0.65), "ease": 1})
	var xforms := []
	var customs := []
	for k in RuneChamber.MAX:
		var a := TAU * float(k) / float(RuneChamber.MAX)
		xforms.append(K.card(Vector3(cos(a) * 0.5, RuneChamberPips.HEIGHT, sin(a) * 0.5), 0.3))
		customs.append(Color(0.08 * float(k), 0.0, 0, 0))
	root.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "life": 0.7}), xforms, customs, 0.15, 1.1, {"fin": 0.01})
	_motes(root, Vector3.ZERO, 1.2, 12, GOLD, 0.0, 1.2)


## ลูกโม่นิรันดร์ (the ★500 buff, combat/star_art/eternal_chamber.gd): six pistols twirl
## round the shooter and a gold cylinder of six lit chambers settles over its head.
static func chamber_crown(parent: Node3D, origin: Vector3) -> void:
	_draw(parent, origin, 6, 1.6, "EternalChamber")
	var root := _root(parent, origin, origin, 1.8, "EternalCrown")
	if root:
		root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 6.0, "p2": 3.0, "gain": 1.0}), Vector3.UP * (RuneChamberPips.HEIGHT + 0.3), Vector3.ONE * 1.1, K.FLAT, 0.1, 1.6,
			{"grow": 0.3, "from": 0.2, "fin": 0.05, "fout": 0.5, "spin": Vector3(0, 2.0, 0)})
		root.add(K.mesh("column"), K.GLOW, RUNE.merged({"mode": 3, "p1": 3.0, "p2": 0.3, "gain": 0.3}), Vector3.ZERO, Vector3(0.9, 4.0, 0.9), Vector3.ZERO, 0.0, 1.4, {"grow": 0.3, "from": 0.2, "fin": 0.05, "fout": 0.6})


## ชักปืนไว: two pistols twirl into the hands.
static func art_quick_draw(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	_draw(parent, origin, 2, 1.0, "QuickDraw")


## สมาธิตาเหยี่ยว: four pistols and a wider glyph.
static func art_deadeye_focus(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	_draw(parent, origin, 4, 1.2, "DeadeyeFocus")


## วิญญาณนักแม่นปืน: six pistols, the soul's pillar of rune light.
static func art_gunslinger_soul(parent: Node3D, _skill: Dictionary, _center: Vector3, origin: Vector3, _wait: float) -> void:
	_draw(parent, origin, 6, 1.4, "GunslingerSoul")
	var root := _root(parent, origin, origin, 1.2, "SoulPillar")
	if root:
		root.add(K.mesh("column"), K.GLOW, GOLD.merged({"mode": 3, "p1": 4.0, "p2": 0.3, "gain": 0.35}), Vector3.ZERO, Vector3(1.0, 5.0, 1.0), Vector3.ZERO, 0.05, 1.0, {"grow": 0.25, "from": 0.2, "fin": 0.05, "fout": 0.5})


# ---------------------------------------------------------------------------
# Line 7: bullet time (single)
# ---------------------------------------------------------------------------

## A violet clock face of bullet time over [param center]: a standing glyph with twelve
## ticks, a time ripple on the ground.
static func _clock(parent: Node3D, center: Vector3, origin: Vector3, size: float, seconds: float, label: String) -> void:
	var root := _root(parent, center, origin, seconds + 0.2, label)
	if not root:
		return
	root.add(K.mesh("quad"), K.GLOW, TIME.merged({"mode": 17, "p1": 12.0, "p2": 3.0, "gain": 1.0}), Vector3.UP * 1.3, Vector3.ONE * size, Vector3.ZERO, 0.0, seconds,
		{"grow": 0.15, "from": 0.3, "fin": 0.04, "fout": 0.3, "yaw_cam": true})
	root.add(K.mesh("reticle"), K.SOLID, {"glow": Color("d8c8ff"), "rim": 0.8, "shadow": Color("2a1a5a"), "tint": Color("efe8ff"), "ember": Color("a88bff")}, Vector3.UP * 1.3, Vector3.ONE * size * 0.55, Vector3.ZERO, 0.0, seconds,
		{"grow": 0.12, "from": 0.5, "fin": 0.04, "fout": 0.25, "spin": Vector3(0, 0, -2.0), "yaw_cam": true})
	_shock(root, Vector3.ZERO, size * 2.0, TIME, 0.05, 0.7)


## ตราหยุดเวลา: the clock stamps its mark on the foe.
static func art_time_mark(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_clock(parent, center, origin, 1.3, 0.9, "TimeMark")


## ประหารกาลเวลา: time stops (a great clock), then one rail of violet light executes.
static func art_bullet_time_execution(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	_clock(parent, center, origin, 2.2, 1.2, "TimeExecution")
	var root := _root(parent, origin, origin, 0.9, "ExecutionRail")
	if root:
		root.rotation = Vector3.ZERO
		var from := Vector3.UP * MUZZLE_Y
		var to := center - origin + Vector3.UP * 1.1
		_tracer(root, from, to, 0.4, TIME, 0.0, 0.04, 0.4)
		_tracer(root, from, to, 0.15, RAIL, 0.0, 0.04, 0.3)
		_flash(root, to, 2.2, TIME, 0.05, 0.35)


# ---------------------------------------------------------------------------
# Line 8: the six rounds (ultimate)
# ---------------------------------------------------------------------------

## พิพากษาหกนัด: six glyphs open in a hexagon before the shooter and fire one after another,
## converging on the foe.
static func art_six_rune_judgment(parent: Node3D, _skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	var root := _root(parent, origin, origin, 1.2, "SixRune")
	if not root:
		return
	root.rotation = Vector3.ZERO
	var dir := center - origin
	dir.y = 0.0
	var fwd := dir.normalized() if dir.length() > 0.3 else Vector3(0, 0, 1)
	var right := fwd.cross(Vector3.UP).normalized()
	var target := dir + Vector3.UP * 1.1
	for k in 6:
		var a := TAU * float(k) / 6.0
		var at := Vector3.UP * (MUZZLE_Y + 0.4) + fwd * 0.9 + (right * cos(a) + Vector3.UP * sin(a)) * 1.0
		_air_glyph(root, at, fwd, 0.55, RUNE if k % 2 == 0 else GOLD, 0.0, 0.25 + 0.08 * float(k), 6)
		_tracer(root, at, target, 0.16, GOLD if k % 2 == 0 else RUNE, 0.08 * float(k), 0.04, 0.12)
	_flash(root, target, 2.0, GOLD, 0.45, 0.35)
	_ground_glyph(root, Vector3.ZERO, 1.8, RUNE, 0.0, 0.9, 6, 2.0)


## ลูกโม่วันสิ้นโลก: a giant revolver cylinder of six glyph chambers turns in the sky over
## the area and fires its six rounds down, then the ground glyph bursts.
static func art_revolver_apocalypse(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3, _wait: float) -> void:
	var radius := float(skill.get("radius", 10.0))
	var root := _root(parent, center, origin, 1.6, "RevolverApocalypse")
	if not root:
		return
	var sky := Vector3.UP * 6.0
	root.add(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 17, "p1": 6.0, "p2": 4.0, "gain": 0.9}), sky, Vector3.ONE * radius * 0.55, K.FLAT, 0.0, 1.4, {"grow": 0.2, "from": 0.3, "fin": 0.05, "fout": 0.4, "spin": Vector3(0, 2.4, 0)})
	for k in 6:
		var a := TAU * float(k) / 6.0
		var chamber := sky + Vector3(sin(a), 0, cos(a)) * radius * 0.32
		root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 5.0, "p2": 6.0, "gain": 1.0}), chamber, Vector3.ONE * 1.0, K.FLAT, 0.05 * float(k), 1.2, {"grow": 0.15, "from": 0.3, "fin": 0.03, "fout": 0.3})
		var spot := Vector3(sin(a + 0.5), 0, cos(a + 0.5)) * radius * 0.45
		_tracer(root, chamber, spot, 0.45, RAIL, 0.15 + 0.06 * float(k), 0.05, 0.3)
		_flash(root, spot + Vector3.UP * 0.5, 2.2, GOLD, 0.2 + 0.06 * float(k), 0.3)
	_ground_glyph(root, Vector3.ZERO, radius, RUNE, 0.0, 1.5, 6, 0.6)
	_shock(root, Vector3.ZERO, radius, RAIL, 0.55, 0.7)
	_motes(root, Vector3.ZERO, radius * 0.8, 20, RUNE, 0.5, 1.0)


# ---------------------------------------------------------------------------
# The lower star skills (StarSkillArt.strike hands each contact beat here)
# ---------------------------------------------------------------------------

## A contact beat [param index] of a lower star skill at [param point] from [param source].
static func star(parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	if not owns_star(skill) or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var fn := "star_" + String(skill.id)
	if has_art(fn):
		(GunslingerSkillArt as Script).callv(fn, [parent, skill, point, index, source])


## ดาวตกกระสุนรูน: each beat a sky glyph bursts into rune meteors on the area.
static func star_rune_meteor_salvo(parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	var radius := float(skill.get("radius", 6.5))
	var root := _root(parent, point, source, 1.0, "RuneMeteor%d" % index)
	if not root:
		return
	root.add(K.mesh("quad"), K.GLOW, GLYPH.merged({"mode": 17, "p1": 6.0, "p2": 6.0, "gain": 0.9}), Vector3.UP * 5.5, Vector3.ONE * radius * 0.5, K.FLAT, 0.0, 0.7, {"grow": 0.1, "from": 0.4, "fin": 0.02, "fout": 0.3})
	for k in VfxBudget.count(7, 3):
		var spot := K.scatter(k, 7, radius * 0.8, float(index))
		_tracer(root, Vector3.UP * 5.5 + spot * 0.3, spot, 0.28, GOLD, 0.02 * float(k), 0.05, 0.2)
		_flash(root, spot + Vector3.UP * 0.4, 1.4, RUNE, 0.06 + 0.02 * float(k), 0.25)
	_shock(root, Vector3.ZERO, radius, GLYPH, 0.05, 0.5)


## หกนัดประหาร: each of the six beats a round from alternate pistols; the last a rail.
static func star_hexa_execution(parent: Node3D, _skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	var root := _root(parent, source, source, 0.8, "HexaShot%d" % index)
	if not root:
		return
	root.rotation = Vector3.ZERO
	var dir := point - source
	dir.y = 0.0
	var yaw := atan2(dir.x, dir.z)
	var last := index >= 5
	var from := muzzle(Vector3.ZERO, yaw, 1.0 if index % 2 == 0 else -1.0)
	var to := dir + Vector3.UP * 1.1
	_air_glyph(root, from, to - from, 0.7 if last else 0.45, GOLD if last else RUNE, 0.0, 0.3, 6)
	_tracer(root, from, to, 0.5 if last else 0.16, RAIL if last else GOLD, 0.0, 0.04, 0.2)
	_flash(root, to, 2.4 if last else 1.0, GOLD, 0.03, 0.25)


## ลูกโม่เกินพิกัด: the six chambers overheat round the shooter (the buff's own beat).
static func star_chamber_overdrive(parent: Node3D, _skill: Dictionary, point: Vector3, _index: int, _source: Vector3) -> void:
	_draw(parent, point, 6, 1.5, "Overdrive")


## วอลทซ์ปืนเหนือเมฆา: each wave the airborne shooter's ring of rounds rains on the area.
static func star_sky_gun_waltz(parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> void:
	var radius := float(skill.get("radius", 7.5))
	var root := _root(parent, point, source, 0.9, "SkyWaltz%d" % index)
	if not root:
		return
	var n := VfxBudget.count(10, 4)
	for k in n:
		var a := TAU * float(k) / float(n) + float(index) * 0.4
		var spot := Vector3(sin(a), 0, cos(a)) * radius * (0.35 + 0.15 * float(index % 3))
		_tracer(root, Vector3.UP * 5.0 + spot * 0.2, spot, 0.18, RUNE if k % 2 else GOLD, 0.02 * float(k), 0.05, 0.15)
	_ground_glyph(root, Vector3.ZERO, radius * 0.8, RUNE, 0.0, 0.8, 6, 1.5)
	_shock(root, Vector3.ZERO, radius, GOLD, 0.1, 0.5)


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
