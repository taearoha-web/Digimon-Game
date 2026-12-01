extends RefCounted
## Gunslinger god skill "พิพากษาลำกล้องสวรรค์" (Heaven's Barrel Judgment). Cosmetic only:
## StarSkillSequence owns the four waves and the finale (StarSkillData.GOD_BEATS).
##
## The layers, in the order they come:
##  1. The sky splits: a rift of deep space tears open high behind the mark, its rim
##     burning cyan, shafts of sky light falling from it onto a great glyph circle that
##     writes itself on the ground round the mark (a gold hexagram turning inside it).
##  2. The armoury of heaven: up to a hundred spectral pistols pour out of the rift into
##     tiers of rune rings (each ring a turning glyph circle in the air), barrels up.
##  3. They take aim: gun by gun, in a spiral running round the rings, every barrel snaps
##     down onto the centre (a converging helix of steel and light).
##  4. Synchronised volleys: on each beat the rings fire together, one MultiMesh of rune
##     tracers (cyan and gold) converging on the mark, a muzzle star at every gun and a
##     ring of light where each round lands.
##  5. Before the finale a colossal barrel lowers out of the rift, three accelerator
##     glyphs stacked under its muzzle.
##  6. The judgment: a pillar of white-blue rail light; a colossal rune sigil slams down
##     out of the sky and stamps the ground; shock rings (one prismatic) roll to the rim;
##     a blinding flash and a real light at high quality; a scorched crater with cooling
##     rune cracks is left in the ground; the rings fire one last converging salvo as they
##     fade; embers and rune motes linger over the crater.
## Built on GodRangedKit (one draw per piece or per swarm, one clock per root); counts
## follow VfxBudget.quality() and MemoryGuard; every node frees with its root.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const ID := "heavens_barrel_judgment"
const RUNE := {"c_core": Color("f2ffff"), "c_mid": Color("5ae8f0"), "c_edge": Color("1a5aa8")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("c0601a")}
const RAIL := {"c_core": Color("ffffff"), "c_mid": Color("b8f4ff"), "c_edge": Color("2a7aff")}
const VOID := {"c_core": Color("e8fbff"), "c_mid": Color("3a6ad8"), "c_edge": Color("0a0a2a")}
const CRATER := {"c_core": Color("fff6d0"), "c_mid": Color("5ae8f0"), "c_edge": Color("10141e")}
const GUN_SIZE := 1.45
## The tiers of rune rings the guns hang in: height over the ground and reach (share of the radius).
const TIER_UP := [3.6, 4.8, 6.0]
const TIER_OUT := [0.92, 0.74, 0.56]
## The rift in the sky: how high, and how far behind the mark (away from the camera).
const RIFT_UP := 6.4
const RIFT_BACK := 0.3
## The colossal barrel's muzzle height and its size.
const BARREL_UP := 5.4
const BARREL_SIZE := 5.0
## Flight of a volley's rounds (each volley is drawn this long before its contact).
const FLIGHT := 0.16
## The barrels turn onto the centre this far into the wind-up.
const AIM_AT := 0.5


static func _radius(skill: Dictionary) -> float:
	return clampf(float(skill.get("radius", 9.0)), 4.0, 10.0)


static func _tiers(q: int) -> int:
	return 1 if MemoryGuard.pressure > 0 else [1, 2, 3][q]


## Guns on one tier of rune rings.
static func _per_tier(q: int) -> int:
	return 12 if MemoryGuard.pressure > 0 else [14, 24, 36][q]


## Gun k of a tier (root space, the root unturned): a helix round the ring, so the
## whole armoury reads as one converging spiral.
static func _gun_at(tier: int, k: int, n: int, r: float) -> Vector3:
	var a := TAU * float(k) / float(n) + 0.45 * float(tier)
	var out := r * float(TIER_OUT[tier]) * (0.92 + 0.08 * sin(a * 3.0))
	return Vector3(sin(a) * out, float(TIER_UP[tier]) + 0.55 * sin(a * 2.0 + float(tier)), cos(a) * out)


## Where every barrel points: a little over the centre of the mark.
static func _aim_point() -> Vector3:
	return Vector3.UP * 0.6


## Order of the spiral: the guns come in and take aim by this delay (0..1).
static func _spiral(tier: int, k: int, n: int, tiers: int) -> float:
	return (float(k) / float(n) + float(tier)) / float(tiers)


## A transform laying a beam (its +Y, 1 m) from [param from] to [param to], [param width] wide.
static func _beam_xf(from: Vector3, to: Vector3, width: float) -> Transform3D:
	var d := to - from
	var basis := Basis.from_euler(GunslingerSkillArt._along(d)) * Basis.from_scale(Vector3(width, maxf(0.05, d.length()), width))
	return Transform3D(basis, from)


## Layers 2 and 3: the armoury pours out of the rift barrels up, then, gun by gun in the
## spiral's order, the barrels snap down onto the centre. Two swarms (one draw each).
static func _armoury(root: K, r: float, start: float, aim: float, until: float) -> void:
	var q := K.quality()
	var tiers := _tiers(q)
	var n := _per_tier(q)
	var spread := minf(0.5, (aim - start) * 0.6)
	var idle := []
	var idle_data := []
	var aimed := []
	var aimed_data := []
	for t in tiers:
		for k in n:
			var at := _gun_at(t, k, n, r)
			var order := _spiral(t, k, n, tiers)
			var seed := K.rand(float(k * 7 + t))
			idle.append(K.falling(at, Vector3.DOWN, GUN_SIZE * (0.85 + 0.2 * seed), seed * TAU))
			idle_data.append(Color(order * spread, seed, 0, 0))
			aimed.append(K.falling(at, -(_aim_point() - at).normalized(), GUN_SIZE, 0.0))
			aimed_data.append(Color(order * spread, seed, 0, 0))
	var look := GunslingerSkillArt.GUN_LOOK.merged({"motion": 2, "rim": 0.9})
	root.swarm(GunslingerSkillArt.gun_mesh(), K.SOLID, look.merged({"hold": aim - start - 0.12}), idle, idle_data, start, aim - start + spread + 0.3, {"fin": 0.01, "fout": 0.01})
	root.swarm(GunslingerSkillArt.gun_mesh(), K.SOLID, look.merged({"hold": until}), aimed, aimed_data, aim, until - aim, {"fin": 0.01, "fout": 0.4})


## The rune rings the guns hang in: a glyph circle lying in the air at every tier,
## alternate tiers turning against each other.
static func _rings(root: K, r: float, start: float, seconds: float) -> void:
	var tiers := _tiers(K.quality())
	for t in tiers:
		var pal := RUNE if t % 2 == 0 else GOLD
		root.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 5, "p1": float(24 + 8 * t), "gain": 0.6}), Vector3.UP * float(TIER_UP[t]), Vector3.ONE * r * float(TIER_OUT[t]) * 1.04, K.FLAT,
			start + 0.12 * float(t), seconds - 0.12 * float(t), {"grow": 0.4, "from": 0.2, "fin": 0.1, "fout": 0.5, "spin": Vector3(0, 0.7 * (1.0 if t % 2 == 0 else -1.0), 0)})


## Layer 1: the rift in the sky behind the mark (deep space, alpha-blended), its burning
## rim and the shafts of sky light it lets down.
static func _rift(root: K, r: float, start: float, seconds: float) -> void:
	var back := -root.toward_camera() * r * RIFT_BACK
	var at := back + Vector3.UP * RIFT_UP
	var size := Vector3(r * 0.8, r * 0.2, 1.0)
	root.add(K.mesh("quad"), K.VEIL, VOID.merged({"mode": 4, "p1": 0.92, "gain": 1.0}), at, size, Vector3(-0.35, 0, 0), start, seconds,
		{"grow": 0.45, "from": 0.05, "fin": 0.15, "fout": 0.5, "yaw_cam": true, "priority": -1})
	root.add(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 2, "p1": 14.0, "p2": 0.72, "gain": 0.7}), at, size * 1.22, Vector3(-0.35, 0, 0), start + 0.05, seconds - 0.05,
		{"grow": 0.5, "from": 0.05, "fin": 0.15, "fout": 0.5, "yaw_cam": true})
	if K.lean():
		return
	# Shafts of sky light from the rift onto the glyph.
	root.add(K.mesh("shaft"), K.GLOW, RAIL.merged({"mode": 3, "p1": 0.6, "p2": 0.3, "gain": 0.12}), back * 0.5, Vector3(r * 0.35, RIFT_UP, r * 0.35), Vector3.ZERO, start + 0.3, seconds - 0.3, {"fin": 0.5, "fout": 0.5})


## Layer 4: one synchronised volley (three draws: the tracers, the muzzle stars, the rings
## where the rounds land), landing [param start] + FLIGHT after the root opens.
## [param all]: every gun of the rings fires (the last volley before the finale).
static func _volley(root: K, r: float, j: int, start: float, all := false) -> void:
	var q := K.quality()
	var tiers := _tiers(q)
	var n := _per_tier(q)
	var shots: int = [8, 18, 30][q]
	if all:
		shots = tiers * n
	if MemoryGuard.pressure > 0:
		shots = mini(shots, 8)
	var beams := []
	var beam_data := []
	var stars := []
	var star_data := []
	var lands := []
	var land_data := []
	for s in shots:
		var t := s % tiers
		var k := (s / tiers * 7 + j * 5) % n if not all else s / tiers
		var from := _gun_at(t, k, n, r)
		from += (_aim_point() - from).normalized() * GUN_SIZE * 0.5
		var spot := K.scatter(s + j * 7, shots, r * (0.55 if not all else 0.75), float(j)) + Vector3.UP * 0.1
		var seed := K.rand(float(s) * 1.3 + float(j))
		var jitter := seed * 0.035
		beams.append(_beam_xf(from, spot, 0.2 + 0.08 * seed))
		beam_data.append(Color(jitter, seed, 0, 0))
		stars.append(K.card(from, 0.6 + 0.3 * seed))
		star_data.append(Color(jitter, seed, 0, 0))
		if s < 24:
			lands.append(K.lying(spot, 0.6 + 0.4 * seed, seed * TAU))
			land_data.append(Color(FLIGHT + jitter, seed, 0, 0))
	var pal := RUNE if j % 2 == 0 else GOLD
	var other := GOLD if j % 2 == 0 else RUNE
	root.swarm(K.mesh("beam"), K.GLOW, pal.merged({"mode": 16, "p1": 7.0, "p2": 1.0, "gain": 0.75 if all else 0.95, "life": FLIGHT * 4.0 + 0.12}), beams, beam_data, start, FLIGHT * 4.0 + 0.2, {"fin": 0.01, "fout": 0.08})
	root.swarm(K.mesh("quad"), K.GLOW, other.merged({"mode": 10, "billboard": true, "gain": 0.8, "life": 0.2}), stars, star_data, start, 0.26, {"fin": 0.01, "fout": 0.05})
	root.swarm(K.mesh("quad"), K.GLOW, pal.merged({"mode": 1, "p1": 0.8, "gain": 0.4 if all else 0.6, "life": 0.4}), lands, land_data, start, FLIGHT + 0.55, {"fin": 0.01, "fout": 0.05})


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D
	var r := _radius(skill)
	var beats: Array = StarSkillData.GOD_BEATS
	var total := time + float(beats.back()) + 1.3
	var cast := time + float(beats.back()) + 0.45
	var origin := caster.global_position
	# The shooter: a rune glyph under the feet and its twin pistols raised (a muzzle glyph each).
	var me := K.open(parent, origin, time + 0.4, "StarGodShooter_" + ID, origin - (point - origin))
	if me:
		me.bind(caster, ID, cast, time)
		me.add(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 17, "p1": 6.0, "p2": 2.0, "gain": 0.9}), Vector3.UP * 0.06, Vector3.ONE * 1.8, K.FLAT, 0.0, time + 0.35, {"grow": 0.3, "from": 0.3, "fin": 0.1, "fout": 0.3, "spin": Vector3(0, 1.5, 0)})
		for side in [1.0, -1.0]:
			me.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 6.0, "p2": 4.0, "gain": 1.0}), Vector3(side * 0.4, 1.5, 0.7), Vector3.ONE * 0.5, Vector3.ZERO, 0.1, time + 0.2, {"grow": 0.2, "from": 0.2, "fin": 0.05, "fout": 0.2})
		# A beam of the shooter's own aim rises into the rift.
		me.add(K.mesh("column"), K.GLOW, GOLD.merged({"mode": 3, "p1": 4.0, "p2": 0.5, "gain": 0.35}), Vector3.ZERO, Vector3(0.45, 6.0, 0.45), Vector3.ZERO, 0.0, time * 0.6, {"grow": 0.2, "from": 0.3, "fin": 0.05, "fout": 0.3})
	var g := K.open(parent, Vector3(point.x, 0, point.z), total, "StarGodGround_" + ID, origin)
	if not g:
		return true
	g.rotation = Vector3.ZERO
	g.bind(caster, ID, cast, time)
	# The great glyph circle writes itself round the mark, a gold hexagram turning inside it.
	g.add(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 17, "p1": 6.0, "p2": 1.6, "gain": 0.95}), Vector3.UP * 0.06, Vector3.ONE * r, K.FLAT, 0.0, total, {"grow": 0.4, "from": 0.6, "fin": 0.1, "fout": 0.5, "spin": Vector3(0, 0.4, 0)})
	g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 12.0, "p2": 2.5, "gain": 0.8}), Vector3.UP * 0.07, Vector3.ONE * r * 0.55, K.FLAT, 0.2, total - 0.2, {"grow": 0.3, "from": 0.4, "fin": 0.1, "fout": 0.5, "spin": Vector3(0, -0.9, 0)})
	g.add(K.mesh("quad"), K.GLOW, {"mode": 5, "p1": 30.0, "gain": 0.9, "c_core": Color("f2ffff"), "c_mid": Color("5ae8f0"), "c_edge": Color("1a5aa8")}, Vector3.UP * 0.07, Vector3.ONE * r, K.FLAT, 0.0, total, {"grow": 0.5, "from": 0.3, "fout": 0.5})
	# The armoury of heaven: it pours out of the rift, then takes aim in a spiral.
	var come := time * 0.15
	var aim := maxf(come + 0.3, time * AIM_AT)
	_armoury(g, r, come, aim, total - 0.1)
	_rings(g, r, come * 0.5, total - come * 0.5 - 0.1)
	_volley(g, r, 0, time - FLIGHT)
	if GodSkillArt.extra_roots(1) < 1:
		return true
	var s := K.open(parent, Vector3(point.x, 0, point.z), total, "StarGodSky_" + ID, origin)
	if not s:
		return true
	s.rotation = Vector3.ZERO
	s.bind(caster, ID, cast, time)
	# The sky splits open first of all.
	_rift(s, r, 0.0, total - 0.1)
	# Rune motes rising off the glyph.
	var motes := []
	var mote_data := []
	for k in VfxBudget.count(22, 8):
		var seed := K.rand(float(k) * 5.7)
		motes.append(K.card(K.scatter(k, 22, r * 0.9) + Vector3.UP * (0.2 + seed), 0.12 + 0.1 * seed))
		mote_data.append(Color(seed * (time + 1.0), seed, 0, 0))
	s.swarm(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 9, "billboard": true, "life": 1.6, "drift": Vector3(0, 1.4, 0), "sway": 0.4}), motes, mote_data, 0.2, total - 0.3)
	return true


static func wave(art: StarSkillArt, parent: Node3D, skill: Dictionary, index: int, point: Vector3, source: Vector3) -> bool:
	var r := _radius(skill)
	var beats: Array = StarSkillData.GOD_BEATS
	# This beat's volley has just landed: the glyph flashes under it.
	K.layer(art, K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 1, "p1": 1.1, "gain": 0.6}), Vector3.UP * 0.09, Vector3.ONE * r * 0.9, K.FLAT, 0.6, {"initial": 1.0, "grow_time": 0.01, "fade_in": 0.01, "decay": 0.75})
	var gap := float(beats[index + 1]) - float(beats[index])
	if index + 1 < beats.size() - 1:
		var next := K.open(parent, point, 1.0, "GodVolley_" + ID, source)
		if next:
			next.rotation = Vector3.ZERO
			_volley(next, r, index + 1, maxf(0.0, gap - FLIGHT), index + 2 == beats.size() - 1)
		return true
	# The held breath before the finale: the colossal barrel lowers out of the rift, three
	# accelerator glyphs stacking under its muzzle.
	var d := K.open(parent, point, gap + 1.2, "GodBarrel_" + ID, source)
	if not d:
		return true
	d.rotation = Vector3.ZERO
	var top := Vector3.UP * (BARREL_UP + 3.0)
	d.add(GunslingerSkillArt.gun_mesh(), K.SOLID, GunslingerSkillArt.GUN_LOOK.merged({"motion": 0, "rim": 0.9}), top, Vector3.ONE * BARREL_SIZE, Vector3(PI, 0, 0), 0.0, gap + 0.9,
		{"grow": gap * 0.6, "from": 0.2, "travel": Vector3.DOWN * 3.0, "tw": Vector2(0.0, gap * 0.8), "ease": 2, "fin": 0.08, "fout": 0.5})
	for k in 3:
		d.add(K.mesh("quad"), K.GLOW, (RAIL if k % 2 == 0 else RUNE).merged({"mode": 17, "p1": float(6 + k * 2), "p2": 5.0, "gain": 1.0}), Vector3.UP * (BARREL_UP - 0.6 - 0.9 * float(k)), Vector3.ONE * (1.4 + 0.5 * float(k)), K.FLAT, gap * 0.4 + 0.08 * float(k), gap * 0.6 + 0.5,
			{"grow": 0.15, "from": 0.2, "fin": 0.03, "fout": 0.3, "spin": Vector3(0, 3.0 * (1.0 if k % 2 == 0 else -1.0), 0)})
	# The colossal sigil gathers in the sky over the centre, waiting to fall.
	d.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 6.0, "p2": 3.0, "gain": 0.8}), Vector3.UP * (BARREL_UP + 1.2), Vector3.ONE * r * 0.75, K.FLAT, gap * 0.2, gap * 0.8 + 0.02,
		{"grow": gap * 0.6, "from": 0.2, "fin": 0.1, "fout": 0.02, "spin": Vector3(0, 2.4, 0)})
	return true


static func finale(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, source: Vector3) -> bool:
	var r := _radius(skill)
	var q := K.quality()
	K.layer(art, K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 1, "p1": 1.3, "p2": 1.0, "gain": 0.7}), Vector3.UP * 0.1, Vector3.ONE * r * 1.15, K.FLAT, 1.0, {"initial": 1.0, "grow_time": 0.01, "fade_in": 0.01, "decay": 0.8})
	var f := K.open(parent, point, 1.0, "GodFinale_" + ID, source)
	if f:
		f.rotation = Vector3.ZERO
		# The judgment shot: a pillar of white-blue rail light from the barrel to the ground.
		f.add(K.mesh("column"), K.GLOW, RAIL.merged({"mode": 3, "p1": 8.0, "p2": 0.3, "gain": 0.7}), Vector3.ZERO, Vector3(1.8, BARREL_UP + 2.0, 1.8), Vector3.ZERO, 0.0, 0.9, {"to": Vector3(0.3, 1.0, 0.3), "fin": 0.02, "fout": 0.4})
		f.add(K.mesh("column"), K.GLOW, RUNE.merged({"mode": 3, "p1": 5.0, "p2": 0.6, "gain": 0.4}), Vector3.ZERO, Vector3(r * 0.55, 3.0, r * 0.55), Vector3.ZERO, 0.02, 0.8, {"grow": 0.5, "from": 0.2, "fin": 0.02, "fout": 0.4})
		# The colossal rune sigil slams down out of the sky and stamps the ground.
		f.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 6.0, "p2": 0.0, "gain": 1.1}), Vector3.UP * (BARREL_UP + 1.2), Vector3.ONE * r * 1.2, K.FLAT, 0.0, 2.4,
			{"grow": 0.12, "from": 0.6, "travel": Vector3.DOWN * (BARREL_UP + 1.1), "tw": Vector2(0.0, 0.1), "ease": 1, "fin": 0.01, "fout": 1.2, "spin": Vector3(0, 0.25, 0)})
		f.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 17, "p1": 12.0, "p2": 0.0, "gain": 0.9}), Vector3.UP * 0.12, Vector3.ONE * r * 0.7, K.FLAT, 0.1, 2.2,
			{"grow": 0.15, "from": 1.6, "fin": 0.01, "fout": 1.0, "spin": Vector3(0, -0.6, 0)})
		# Shock rings rolling out to the rim (the second one prismatic).
		f.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 1, "p1": 1.4, "p2": 1.0, "gain": 0.8}), Vector3.UP * 0.1, Vector3.ONE * r * 1.35, K.FLAT, 0.08, 0.8, {"fin": 0.01})
		f.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 1, "p1": 0.9, "gain": 0.75, "prism": 0.7}), Vector3.UP * 0.11, Vector3.ONE * r * 2.0, K.FLAT, 0.16, 1.0, {"fin": 0.01})
		# The blinding flash.
		f.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 0, "billboard": true, "p1": 2.0, "gain": 0.55}), Vector3.UP * 1.6, Vector3.ONE * 7.0, Vector3.ZERO, 0.0, 0.35, {"fin": 0.01, "fout": 0.28})
		# The crater: a scorch with cooling rune cracks left in the ground (alpha-blended).
		f.add(K.mesh("quad"), K.VEIL, CRATER.merged({"mode": 7, "gain": 1.0}), Vector3.UP * 0.05, Vector3.ONE * r * 0.62, K.FLAT, 0.1, 3.2, {"fin": 0.05, "fout": 0.8, "priority": -1})
		var sparks := []
		var spark_data := []
		var count: int = [14, 30, 46][q]
		for k in count:
			var seed := K.rand(float(k) * 2.3)
			var out := K.scatter(k, count, r * 0.85)
			sparks.append(K.card(out * 0.35 + Vector3.UP * (0.3 + seed * 1.4), 0.14 + 0.14 * seed, (out.normalized() + Vector3.UP * (0.6 + seed)).normalized()))
			spark_data.append(Color(seed * 0.4, seed, 0, 0))
		f.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "life": 1.2, "burst": 8.0, "grow": Vector2(1.0, 0.4)}), sparks, spark_data, 0.0, 1.6, {"fin": 0.01})
		_flare(f)
	var extras := GodSkillArt.extra_roots(2)
	if extras < 1:
		return true
	# The armoury answers: every gun fires one last converging shot as it fades.
	var avatar := K.open(parent, point, 1.0, "StarGodAvatar_" + ID, source)
	if avatar:
		avatar.rotation = Vector3.ZERO
		_volley(avatar, r, 5, 0.3, true)
		# Embers drifting up off the crater for a while after.
		var embers := []
		var ember_data := []
		var n := VfxBudget.count(36, 10)
		for k in n:
			var seed := K.rand(float(k) * 4.1 + 1.0)
			embers.append(K.card(K.scatter(k, n, r * 0.6) + Vector3.UP * (0.1 + 0.3 * seed), 0.1 + 0.1 * seed))
			ember_data.append(Color(0.2 + seed * 1.4, seed, 0, 0))
		avatar.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 9, "billboard": true, "life": 1.5, "drift": Vector3(0.1, 1.1, 0), "sway": 0.5}), embers, ember_data, 0.1, 3.0, {"fin": 0.01})
	if extras < 2:
		return true
	# Rune scars cooling on the ground round the centre, and a second breath of motes.
	var temple := K.open(parent, point, 1.0, "StarGodTemple_" + ID, source)
	if temple:
		var marks := []
		var mark_data := []
		for k in 6:
			var a := TAU * float(k) / 6.0 + 0.3
			marks.append(K.lying(Vector3(sin(a), 0, cos(a)) * r * 0.62 + Vector3.UP * (0.045 + 0.002 * k), r * 0.22, a))
			mark_data.append(Color(0.25 + 0.05 * float(k), K.rand(float(k)), 0, 0))
		temple.swarm(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 17, "p1": 6.0, "life": 1.8}), marks, mark_data, 0.0, 2.2, {"fin": 0.01})
		var motes := []
		var mote_data := []
		for k in 24:
			var seed := K.rand(float(k) * 3.9 + 2.0)
			motes.append(K.card(K.scatter(k, 24, r) + Vector3.UP * 0.3, 0.12 + 0.12 * seed))
			mote_data.append(Color(0.4 + seed * 0.8, seed, 0, 0))
		temple.swarm(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 9, "billboard": true, "life": 1.3, "drift": Vector3(0.2, 1.8, 0), "sway": 0.5}), motes, mote_data, 0.0, 2.4, {"fin": 0.01})
	return true


## A real light over the stamp at high quality: the field and every body round it flare
## white-blue for a moment (one of the scene's few effect lights, freed by its tween).
static func _flare(root: K) -> void:
	if not VfxBudget.can_light():
		return
	var light := OmniLight3D.new()
	light.light_color = Color("cfeeff")
	light.light_energy = 0.0
	light.omni_range = 16.0
	light.position = Vector3.UP * 2.5
	root.add_child(light)
	VfxBudget.track_light(light)
	var tw := light.create_tween()
	tw.tween_property(light, "light_energy", 6.0, 0.05)
	tw.tween_property(light, "light_energy", 0.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(light.queue_free)
