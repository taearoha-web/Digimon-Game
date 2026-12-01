extends RefCounted
## Gunslinger god skill "พิพากษาลำกล้องสวรรค์" (Heaven's Barrel Judgment). Cosmetic only:
## StarSkillSequence owns the four waves and the finale (StarSkillData.GOD_BEATS).
## The sky over the field fills with spectral pistols: a crown of guns hovers in a dome
## round the mark, every barrel turned on its centre over a great glyph circle that writes
## itself on the ground. Each wave the dome fires a converging volley of rune tracers
## (cyan and gold, a muzzle star at every gun) that lands on the beat; before the finale a
## colossal barrel lowers out of the sky over the centre with three accelerator glyphs
## stacked under its muzzle, and the finale is its one judgment shot: a pillar of white-blue
## rail light, a shock ring rolling to the rim, the guns of the dome firing once more as
## they fade. Built on GodRangedKit (one draw per piece, one clock per root).
const K := preload("res://combat/god_art/_kit_ranged.gd")
const ID := "heavens_barrel_judgment"
const RUNE := {"c_core": Color("f2ffff"), "c_mid": Color("5ae8f0"), "c_edge": Color("1a5aa8")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("c0601a")}
const RAIL := {"c_core": Color("ffffff"), "c_mid": Color("b8f4ff"), "c_edge": Color("2a7aff")}
## How high the dome of guns hangs over the ground, and its reach (share of the radius).
const DOME_UP := 4.2
const DOME_OUT := 0.85
## The colossal barrel's muzzle height and its size.
const BARREL_UP := 5.4
const BARREL_SIZE := 5.0
## Flight of a volley's rounds (each volley is drawn this long before its contact).
const FLIGHT := 0.16


static func _radius(skill: Dictionary) -> float:
	return clampf(float(skill.get("radius", 9.0)), 4.0, 10.0)


## Gun k of n of the dome (root space), and its barrel's way (to the centre).
static func _gun_at(k: int, n: int, r: float) -> Vector3:
	var a := TAU * float(k) / float(n) + 0.3
	var ring := 0.55 + 0.45 * float(k % 2)
	return Vector3(sin(a) * r * DOME_OUT * ring, DOME_UP + 0.9 * float(k % 2) + 0.3 * sin(float(k) * 1.7), cos(a) * r * DOME_OUT * ring)


static func _guns(q: int) -> int:
	return [8, 12, 16][q]


## The dome of guns (one swarm): each pistol hovering, its barrel on the centre.
static func _dome(root: K, r: float, start: float, seconds: float) -> void:
	var n := _guns(K.quality())
	var xforms := []
	var customs := []
	for k in n:
		var at := _gun_at(k, n, r)
		var aim := (Vector3.UP * 0.8 - at).normalized()
		xforms.append(K.falling(at, -aim, 1.7, 0.0))
		customs.append(Color(0.04 * float(k), K.rand(float(k)), 0, 0))
	root.swarm(GunslingerSkillArt.gun_mesh(), K.SOLID, GunslingerSkillArt.GUN_LOOK.merged({"motion": 0}), xforms, customs, start, seconds, {"fin": 0.15, "fout": 0.4})


## One converging volley from the dome, landing [param start] + FLIGHT after the root opens.
static func _volley(root: K, r: float, j: int, start: float) -> void:
	var q := K.quality()
	var n := _guns(q)
	var shots: int = [5, 8, 12][q]
	if MemoryGuard.pressure > 0:
		shots = mini(shots, 5)
	for s in shots:
		var k := (s * 3 + j * 5) % n
		var from := _gun_at(k, n, r)
		var spot := K.scatter(s + j * 7, shots, r * 0.6, float(j))
		var pal := RUNE if (s + j) % 2 == 0 else GOLD
		root.add(K.mesh("beam"), K.GLOW, pal.merged({"mode": 16, "p1": 7.0, "p2": 1.0, "gain": 1.1}), from, Vector3(0.22, from.distance_to(spot), 0.22), GunslingerSkillArt._along(spot - from), start, FLIGHT * 4.0 + 0.1, {"fin": 0.01, "fout": 0.1})
		root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "gain": 1.0}), from, Vector3.ONE * 0.7, Vector3.ZERO, start, 0.16, {"fin": 0.01, "fout": 0.1})
		root.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 1, "p1": 1.0, "gain": 0.8}), spot + Vector3.UP * 0.08, Vector3.ONE * 1.3, K.FLAT, start + FLIGHT, 0.4, {"fin": 0.01})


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
	var g := K.open(parent, Vector3(point.x, 0, point.z), total, "StarGodGround_" + ID, origin)
	if not g:
		return true
	g.bind(caster, ID, cast, time)
	# The great glyph circle writes itself round the mark, a second one turning inside it.
	g.add(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 17, "p1": 6.0, "p2": 1.6, "gain": 0.95}), Vector3.UP * 0.06, Vector3.ONE * r, K.FLAT, 0.0, total, {"grow": 0.4, "from": 0.6, "fin": 0.1, "fout": 0.5, "spin": Vector3(0, 0.4, 0)})
	g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 12.0, "p2": 2.5, "gain": 0.8}), Vector3.UP * 0.07, Vector3.ONE * r * 0.55, K.FLAT, 0.2, total - 0.2, {"grow": 0.3, "from": 0.4, "fin": 0.1, "fout": 0.5, "spin": Vector3(0, -0.9, 0)})
	g.add(K.mesh("quad"), K.GLOW, {"mode": 5, "p1": 30.0, "gain": 0.9, "c_core": Color("f2ffff"), "c_mid": Color("5ae8f0"), "c_edge": Color("1a5aa8")}, Vector3.UP * 0.07, Vector3.ONE * r, K.FLAT, 0.0, total, {"grow": 0.5, "from": 0.3, "fout": 0.5})
	# The dome of guns rises into place over the wind-up and stays to the end.
	_dome(g, r, time * 0.25, total - time * 0.25 - 0.1)
	_volley(g, r, 0, time - FLIGHT)
	if GodSkillArt.extra_roots(1) < 1:
		return true
	var s := K.open(parent, Vector3(point.x, 0, point.z), total, "StarGodSky_" + ID, origin)
	if not s:
		return true
	s.bind(caster, ID, cast, time)
	# Rune motes rising off the glyph, a faint column of sky light over the centre.
	var motes := []
	var mote_data := []
	for k in VfxBudget.count(22, 8):
		var seed := K.rand(float(k) * 5.7)
		motes.append(K.card(K.scatter(k, 22, r * 0.9) + Vector3.UP * (0.2 + seed), 0.12 + 0.1 * seed))
		mote_data.append(Color(seed * (time + 1.0), seed, 0, 0))
	s.swarm(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 9, "billboard": true, "life": 1.6, "drift": Vector3(0, 1.4, 0), "sway": 0.4}), motes, mote_data, 0.2, total - 0.3)
	s.add(K.mesh("shaft"), K.GLOW, RAIL.merged({"mode": 3, "p1": 0.5, "p2": 0.3, "gain": 0.16}), Vector3.ZERO, Vector3(r * 0.5, BARREL_UP + 1.0, r * 0.5), Vector3.ZERO, time * 0.5, total - time * 0.5 - 0.3, {"fin": 0.5, "fout": 0.4})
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
			_volley(next, r, index + 1, maxf(0.0, gap - FLIGHT))
		return true
	# The held breath before the finale: the colossal barrel lowers over the centre, three
	# accelerator glyphs stacking under its muzzle.
	var d := K.open(parent, point, gap + 1.2, "GodBarrel_" + ID, source)
	if not d:
		return true
	d.rotation = Vector3.ZERO
	var top := Vector3.UP * (BARREL_UP + 3.0)
	d.add(GunslingerSkillArt.gun_mesh(), K.SOLID, GunslingerSkillArt.GUN_LOOK.merged({"motion": 0, "rim": 0.9}), top + Vector3.UP * 3.0 * 0.0, Vector3.ONE * BARREL_SIZE, Vector3(PI, 0, 0), 0.0, gap + 0.9,
		{"grow": gap * 0.6, "from": 0.2, "travel": Vector3.DOWN * 3.0, "tw": Vector2(0.0, gap * 0.8), "ease": 2, "fin": 0.08, "fout": 0.5})
	for k in 3:
		d.add(K.mesh("quad"), K.GLOW, (RAIL if k % 2 == 0 else RUNE).merged({"mode": 17, "p1": float(6 + k * 2), "p2": 5.0, "gain": 1.0}), Vector3.UP * (BARREL_UP - 0.6 - 0.9 * float(k)), Vector3.ONE * (1.4 + 0.5 * float(k)), K.FLAT, gap * 0.4 + 0.08 * float(k), gap * 0.6 + 0.5,
			{"grow": 0.15, "from": 0.2, "fin": 0.03, "fout": 0.3, "spin": Vector3(0, 3.0 * (1.0 if k % 2 == 0 else -1.0), 0)})
	return true


static func finale(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, source: Vector3) -> bool:
	var r := _radius(skill)
	var q := K.quality()
	K.layer(art, K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 1, "p1": 1.3, "p2": 1.0, "gain": 0.7}), Vector3.UP * 0.1, Vector3.ONE * r * 1.15, K.FLAT, 1.0, {"initial": 1.0, "grow_time": 0.01, "fade_in": 0.01, "decay": 0.8})
	var f := K.open(parent, point, 1.0, "GodFinale_" + ID, source)
	if f:
		f.rotation = Vector3.ZERO
		# The judgment shot: a pillar of white-blue rail light from the barrel to the ground.
		f.add(K.mesh("column"), K.GLOW, RAIL.merged({"mode": 3, "p1": 8.0, "p2": 0.3, "gain": 0.6}), Vector3.ZERO, Vector3(1.6, BARREL_UP, 1.6), Vector3.ZERO, 0.0, 0.9, {"to": Vector3(0.3, 1.0, 0.3), "fin": 0.02, "fout": 0.4})
		f.add(K.mesh("column"), K.GLOW, RUNE.merged({"mode": 3, "p1": 5.0, "p2": 0.6, "gain": 0.35}), Vector3.ZERO, Vector3(r * 0.55, 2.2, r * 0.55), Vector3.ZERO, 0.02, 0.8, {"grow": 0.5, "from": 0.2, "fin": 0.02, "fout": 0.4})
		f.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 1, "p1": 1.2, "p2": 1.0, "gain": 0.6}), Vector3.UP * 0.1, Vector3.ONE * r * 1.3, K.FLAT, 0.0, 0.85, {"fin": 0.01})
		f.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 0, "billboard": true, "p1": 2.4, "gain": 0.4}), Vector3.UP * 1.4, Vector3.ONE * 4.6, Vector3.ZERO, 0.0, 0.3, {"fin": 0.02, "fout": 0.22})
		var sparks := []
		var spark_data := []
		var count: int = [14, 30, 46][q]
		for k in count:
			var seed := K.rand(float(k) * 2.3)
			var out := K.scatter(k, count, r * 0.85)
			sparks.append(K.card(out * 0.35 + Vector3.UP * (0.3 + seed * 1.4), 0.14 + 0.14 * seed, (out.normalized() + Vector3.UP * (0.6 + seed)).normalized()))
			spark_data.append(Color(seed * 0.4, seed, 0, 0))
		f.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "life": 1.2, "burst": 8.0, "grow": Vector2(1.0, 0.4)}), sparks, spark_data, 0.0, 1.6, {"fin": 0.01})
	var extras := GodSkillArt.extra_roots(2)
	if extras < 1:
		return true
	# The dome answers: every gun fires one last converging shot as it fades.
	var avatar := K.open(parent, point, 1.0, "StarGodAvatar_" + ID, source)
	if avatar:
		avatar.rotation = Vector3.ZERO
		var n := _guns(q)
		for k in n:
			var from := _gun_at(k, n, r)
			avatar.add(K.mesh("beam"), K.GLOW, GOLD.merged({"mode": 16, "p1": 9.0, "p2": 1.0, "gain": 1.0}), from, Vector3(0.18, from.length(), 0.18), GunslingerSkillArt._along(-from), 0.02 * float(k), 0.45, {"fin": 0.01, "fout": 0.12})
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
