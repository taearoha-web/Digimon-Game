extends RefCounted
## Priest 150-star "Sacred Sanctuary" (วิหารศักดิ์สิทธิ์). Cosmetic only.
## A holy sigil writes itself round the priest while slender pillars of light rise on its
## rim. The consecration: a dome of mint glass rises over the circle and melts away, a
## column of light stands at its heart and a ring of light rolls to the rim. For the ten
## seconds the sanctuary stands, its sigil glows and turns on the ground between its
## pillars, and every two seconds (each healing contact) it breathes: a soft ring runs
## out to the rim, the pillars flare and healing motes rise all over it. On the last
## breath the pillars climb into the sky and the sigil fades.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const S := preload("res://combat/star_art/_kit_star.gd")
const ID := "sacred_sanctuary"

const HOLD := SacredSanctuary.HOLD
const PULSE := SacredSanctuary.PULSE
const LAST := SacredSanctuary.FINALE
const LEAD := SacredSanctuary.FINALE_LEAD

const JADE_INK := {"c_core": Color("5cf0bc"), "c_mid": Color("14b584"), "c_edge": Color("0a6654")}
const GOLD_INK := {"c_core": Color("ffe9a0"), "c_mid": Color("f0aa2c"), "c_edge": Color("a05e10")}
const JADE := {"c_core": Color("7ff0c4"), "c_mid": Color("2fe0a0"), "c_edge": Color("1a8a7a")}
const MINT := {"c_core": Color("dcffe8"), "c_mid": Color("7ff0bf"), "c_edge": Color("2fb08a")}
const GOLD := {"c_core": Color("fff2c0"), "c_mid": Color("ffc85a"), "c_edge": Color("c8781e")}
const HEAL := {"c_core": Color("e6ffd0"), "c_mid": Color("6fe890"), "c_edge": Color("c8d860")}

const POINTS := 8.0
const TURN := 0.1

const SPIRE := 4.6
const SPIRE_FINALE := 11.0


static func _radius(skill: Dictionary) -> float:
	return clampf(float(skill.get("radius", 8.0)), 3.0, 11.0)


static func _spire_count() -> int:
	return [4, 6, 8][S.q()]


static func _swell(base: float, peak: float, finale: float) -> Array:
	var out := [0.0, peak, 0.7, base]
	var beat := PULSE
	while beat < HOLD - PULSE * 0.5:
		out.append_array([beat - 0.12, base, beat + 0.08, peak, beat + 0.8, base])
		beat += PULSE
	out.append_array([HOLD - LEAD, base, HOLD, finale])
	return out


static func _spires(r: K, radius: float, start: float, seconds: float, height: float, colours: Dictionary, shader: Shader, gain: float, life: float, salt: float, o := {}) -> void:
	var count := _spire_count()
	var cols := []
	var data := []
	for k in count:
		var a := TAU * (float(k) + 0.5) / float(count)
		cols.append(K.standing(Vector3(sin(a), 0, cos(a)) * radius * 0.94, Vector3(0.34, height, 0.34), a))
		data.append(Color(0.03 * float(k), K.rand(float(k) + salt), 0, 0))
	r.swarm(K.mesh("shaft"), shader, colours.merged({"mode": 3, "p1": 2.4, "p2": 0.45, "gain": gain, "life": life}), cols, data, start, seconds, {"fin": 0.2, "fout": 0.45}.merged(o, true))


static func _ring(r: K, shader: Shader, size: float, colours: Dictionary, start: float, seconds: float, gain: float, priority := 0) -> void:
	r.add(K.mesh("quad"), shader, colours.merged({"mode": 1, "p1": 0.9, "p2": 1.0, "gain": gain}), Vector3.UP * (0.09 + 0.01 * float(priority)), Vector3.ONE * size, K.FLAT, start, seconds, {"fin": 0.01, "priority": priority})


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D
	var r := _radius(skill)
	var feet := caster.global_position * Vector3(1, 0, 1)
	var w := S.root(parent, feet, time + 0.25, "StarWindup_Sigil_" + ID, feet + Vector3.BACK, caster, time)
	if not w:
		return true
	var span := time + 0.25
	var write := 1.0 / maxf(time * 0.9 / span, 0.05)
	w.add(K.mesh("quad"), K.VEIL, JADE_INK.merged({"mode": 17, "p1": POINTS, "p2": write, "gain": 0.8, "life": span}), Vector3.UP * 0.05, Vector3.ONE * r, K.FLAT, 0.0, span, {"grow": time * 0.5, "from": 0.5, "spin": Vector3(0, 0, TURN), "fin": 0.05, "fout": 0.15})
	w.add(K.mesh("quad"), K.VEIL, GOLD_INK.merged({"mode": 5, "p1": 48.0, "gain": 0.85}), Vector3.UP * 0.06, Vector3.ONE * r, K.FLAT, time * 0.25, span - time * 0.25, {"grow": time * 0.6, "from": 0.4, "fout": 0.15})
	if not S.lean():
		w.add(K.mesh("quad"), K.GLOW, JADE.merged({"mode": 17, "p1": POINTS, "p2": write, "gain": 0.45, "life": span}), Vector3.UP * 0.07, Vector3.ONE * r, K.FLAT, 0.0, span, {"grow": time * 0.5, "from": 0.5, "spin": Vector3(0, 0, TURN), "fin": 0.05, "fout": 0.15, "priority": 1})
	S.flash(w, w.to_local(S.hand(caster)), 1.2, GOLD, 0.0, time + 0.1, 0.5, {"grow": time, "from": 0.2})
	return true


static func _stand(parent: Node3D, centre: Vector3, r: float) -> void:
	var span := HOLD + 0.3
	var z := K.open(parent, centre, span, "StarContact_Sanctum_" + ID, centre + Vector3.BACK)
	if not z:
		return
	var q := S.q()
	var floor_o := {"spin": Vector3(0, 0, TURN), "fin": 0.15, "fout": 0.5}
	z.add(K.mesh("quad"), K.VEIL, JADE_INK.merged({"mode": 17, "p1": POINTS, "p2": 0.0, "gain": 0.8, "life": span + 4.0}), Vector3.UP * 0.05, Vector3.ONE * r, K.FLAT, 0.0, span,
		floor_o.merged({"curves": {"gain": _swell(0.62, 0.95, 1.0)}}))
	z.add(K.mesh("quad"), K.VEIL, GOLD_INK.merged({"mode": 5, "p1": 48.0, "gain": 0.9}), Vector3.UP * 0.06, Vector3.ONE * r, K.FLAT, 0.0, span, {"fin": 0.15, "fout": 0.5})
	_spires(z, r, 0.0, span, SPIRE, JADE_INK.merged({"c_core": Color("c8ffe6")}), K.VEIL, 0.5, span * 1.38, 3.0, {"curves": {"gain": _swell(0.42, 0.8, 0.9)}})
	z.add(K.mesh("shaft"), K.GLOW, GOLD.merged({"mode": 3, "p1": 3.2, "p2": 0.5, "gain": 0.6, "life": span * 1.38}), Vector3.UP * 2.4, Vector3(0.4, 4.4, 0.4), Vector3.ZERO, 0.25, span - 0.25,
		{"fin": 0.4, "fout": 0.5, "curves": {"gain": _swell(0.45, 0.95, 1.0)}, "priority": 1})
	if q >= 1:
		z.add(K.mesh("quad"), K.GLOW, JADE.merged({"mode": 17, "p1": POINTS, "p2": 0.0, "gain": 0.3, "life": span + 4.0}), Vector3.UP * 0.07, Vector3.ONE * r, K.FLAT, 0.0, span,
			floor_o.merged({"curves": {"gain": _swell(0.2, 0.55, 0.7)}, "priority": 1}))
		z.add(K.mesh("quad"), K.VEIL, GOLD_INK.merged({"mode": 5, "p1": 24.0, "gain": 0.8}), Vector3.UP * (SPIRE * 0.86), Vector3.ONE * r * 0.955, K.FLAT, 0.35, span - 0.35,
			{"grow": 0.6, "from": 0.8, "spin": Vector3(0, 0, -TURN), "fin": 0.4, "fout": 0.5})
		z.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "gain": 0.9, "life": span * 1.6}), Vector3.UP * 7.0, Vector3.ONE * 1.4, Vector3.ZERO, 0.5, span - 0.5,
			{"fin": 0.4, "fout": 0.5, "bob": 0.12, "curves": {"gain": _swell(0.6, 1.0, 1.0)}, "priority": 1})
	if q >= 2:
		z.add(K.mesh("quad"), K.VEIL, GOLD_INK.merged({"mode": 5, "p1": 12.0, "gain": 0.85}), Vector3.UP * 0.08, Vector3.ONE * 1.5, K.FLAT, 0.2, span - 0.2, {"grow": 0.4, "from": 0.3, "spin": Vector3(0, 0, -0.5), "fin": 0.2, "fout": 0.5})
		_spires(z, r, 0.0, span, SPIRE, MINT, K.GLOW, 0.3, span * 1.38, 7.0, {"curves": {"gain": _swell(0.22, 0.6, 0.8)}, "priority": 1})


static func _consecrate(parent: Node3D, centre: Vector3, r: float) -> void:
	var c := K.open(parent, centre, 1.3, "StarContact_Consecrate_" + ID, centre + Vector3.BACK)
	if not c:
		return
	_ring(c, K.VEIL, r * 1.04, JADE_INK, 0.0, 0.8, 0.9)
	c.add(K.mesh("column"), K.GLOW, GOLD.merged({"mode": 3, "p1": -5.0, "p2": 0.35, "gain": 0.8}), Vector3.ZERO, Vector3(0.8, 10.0, 0.8), Vector3.ZERO, 0.0, 0.9, {"to": Vector3(0.3, 1.0, 0.3), "fin": 0.01, "fout": 0.45, "priority": 1})
	if not S.lean():
		c.add(K.mesh("sphere"), K.GLOW, MINT.merged({"mode": 15, "p1": 2.6, "gain": 0.4}), Vector3.ZERO, Vector3(r * 0.95, r * 0.5, r * 0.95), Vector3.ZERO, 0.0, 1.1,
			{"grow": 0.4, "from": 0.3, "spin": Vector3(0, 0.5, 0), "fin": 0.02, "fout": 0.7, "priority": 1})
		_ring(c, K.GLOW, r * 1.04, GOLD, 0.05, 0.8, 0.55, 1)
	S.motes(c, Vector3.ZERO, r * 0.85, S.n(16, 6), HEAL, 0.34, 0.0, 0.5, 1.0, 1.5, 12, 0.0)


static func _breath(parent: Node3D, centre: Vector3, r: float, index: int) -> void:
	var b := K.open(parent, centre, 1.3, "StarContact_Breath_%s_%d" % [ID, index], centre + Vector3.BACK)
	if not b:
		return
	_ring(b, K.VEIL, r * 1.03, JADE_INK, 0.0, 1.0, 0.85)
	if not S.lean():
		_ring(b, K.GLOW, r * 1.03, GOLD, 0.06, 1.0, 0.45, 1)
		S.flash(b, Vector3.UP * 1.3, 2.6, GOLD, 0.0, 0.5, 0.3, {"priority": 1})
	S.motes(b, Vector3.ZERO, r * 0.85, S.n(12, 4), HEAL, 0.32, 0.05, 0.5, 1.0, 1.5, 12, float(index))


static func _finale(parent: Node3D, centre: Vector3, r: float) -> void:
	var f := K.open(parent, centre, LEAD + 1.4, "StarContact_Finale_" + ID, centre + Vector3.BACK)
	if not f:
		return
	S.flash(f, Vector3.UP * 2.2, 4.2, GOLD, 0.0, LEAD + 0.5, 0.5, {"grow": LEAD, "from": 0.25, "fout": 0.5, "priority": 1})
	_spires(f, r, LEAD - 0.1, 1.3, SPIRE_FINALE, GOLD, K.GLOW, 0.75, 1.3, 11.0, {"fin": 0.08, "fout": 0.7, "priority": 1})
	_ring(f, K.VEIL, r * 1.4, GOLD_INK, LEAD, 0.95, 0.9)
	if not S.lean():
		_spires(f, r, LEAD - 0.1, 1.2, SPIRE_FINALE, GOLD_INK.merged({"c_core": Color("fff6d2")}), K.VEIL, 0.55, 1.2, 12.0, {"fin": 0.08, "fout": 0.7})
		f.add(K.mesh("quad"), K.VEIL, GOLD_INK.merged({"mode": 5, "p1": 24.0, "gain": 0.9}), Vector3.UP * (SPIRE * 0.86), Vector3.ONE * r * 0.955, K.FLAT, LEAD - 0.3, 1.5,
			{"travel": Vector3.UP * 6.0, "tw": Vector2(0.3, 1.5), "ease": 1, "to": Vector3.ONE * 1.25, "spin": Vector3(0, 0, -0.4), "fin": 0.3, "fout": 0.9})
		_ring(f, K.GLOW, r * 1.4, MINT, LEAD + 0.05, 0.95, 0.55, 1)
	S.motes(f, Vector3.ZERO, r * 0.9, S.n(22, 8), GOLD, 0.36, LEAD, 0.35, 1.0, 3.2, 10, 5.0)


static func strike(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> bool:
	var r := _radius(skill)
	var centre := Vector3(point.x, 0, point.z)
	if index <= 0:
		_stand(parent, centre, r)
		_consecrate(parent, centre, r)
	elif index >= LAST:
		_finale(parent, centre, r)
	else:
		_breath(parent, centre, r, index)
	return true
