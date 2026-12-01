extends RefCounted
## Gunslinger Ascension ultimate (★500): หกนัดหยุดกาล (AscendUlt plays it: combat/ascend_ult/
## chrono_six_judgment.gd owns the marks, the six rounds and the shattering of time). This
## is its wind-up only, cosmetic: time winds down round the gunslinger.
##  - A rune glyph writes itself under its feet and six rune rounds wheel round it like a
##    revolver's cylinder, slowing as they go.
##  - Rings of frost light close in from the reach of its marks onto it: time drawn in.
##  - The giant clock of the ultimate writes itself in the sky (the very place the
##    ultimate's clock takes over, Ult.clock_frame): its rings and twelve hours come in
##    one by one while its hands race backwards and slow to a stop at twelve.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const Ult := preload("res://combat/ascend_ult/chrono_six_judgment.gd")
const ID := "chrono_six_judgment"
const TIME := {"c_core": Color("fbf6ff"), "c_mid": Color("a88bff"), "c_edge": Color("3a1a8a")}
const RUNE := {"c_core": Color("f2ffff"), "c_mid": Color("5ae8f0"), "c_edge": Color("1a5aa8")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("c0601a")}
const RAIL := {"c_core": Color("ffffff"), "c_mid": Color("b8f4ff"), "c_edge": Color("2a7aff")}
const FROST := {"c_core": Color("f4fbff"), "c_mid": Color("9cc8ff"), "c_edge": Color("2a4aa0")}
const GLASS := {"c_core": Color("0a1430"), "c_mid": Color("0a1430"), "c_edge": Color("0a1430")}


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var origin := caster.global_position
	var me := K.open(parent, Vector3(origin.x, 0, origin.z), time + 0.4, "StarGodShooter_" + ID, origin - (point - origin))
	if not me:
		return true
	me.bind(caster, ID, time + 0.4, time)
	me.add(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 17, "p1": 6.0, "p2": 1.5, "gain": 0.9}), Vector3.UP * 0.06, Vector3.ONE * 2.2, K.FLAT, 0.0, time + 0.35, {"grow": 0.3, "from": 0.3, "fin": 0.1, "fout": 0.3, "spin": Vector3(0, -1.2, 0)})
	# Six rune rounds wheel round the shooter like a revolver's cylinder.
	var rounds := []
	var data := []
	for k in 6:
		var a := TAU * float(k) / 6.0
		rounds.append(K.card(Vector3(sin(a), 1.3, cos(a)) * Vector3(1.3, 1.0, 1.3), 0.35))
		data.append(Color(0.08 * float(k), K.rand(float(k)), 0, 0))
	me.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "life": time + 0.3}), rounds, data, 0.0, time + 0.3, {"fin": 0.05, "spin": Vector3(0, 3.0, 0)})
	# Time drawn in: rings of frost close from the reach of the marks onto the shooter.
	for k in (2 if K.lean() else 3):
		var start := time * (0.1 + 0.25 * float(k))
		me.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 5, "p1": 36.0, "gain": 0.8}), Vector3.UP * (0.07 + 0.005 * k), Vector3.ONE * Ult.REACH, K.FLAT, start, time * 0.45,
			{"to": Vector3.ONE * 0.12, "fin": 0.1, "fout": 0.1, "spin": Vector3(0, 0.8, 0)})
	_clock(parent, caster, time)
	return true


## The ultimate's clock writing itself in the sky, its hands racing back to twelve.
static func _clock(parent: Node3D, caster: Node3D, time: float) -> void:
	var frame := Ult.clock_frame(caster, caster is Hero)
	var at: Vector3 = frame[0]
	var s: float = frame[2]
	var c := K.open(parent, at, time + 0.15, "StarGodClock_" + ID, at)
	if not c:
		return
	c.global_basis = frame[1]
	c.bind(caster, ID, time + 0.15, time)
	var life := time + 0.12
	var ease := {"grow": time * 0.5, "from": 0.4, "fin": 0.2, "fout": 0.05}
	c.add(K.mesh("quad"), K.VEIL, GLASS.merged({"mode": 0, "p1": 0.35, "gain": 0.55}), Vector3(0, 0, 0.05), Vector3.ONE * s * 1.08, Vector3.ZERO, 0.0, life, ease.merged({"priority": -1}))
	c.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 17, "p1": 12.0, "p2": 1.4, "gain": 1.0}), Vector3.ZERO, Vector3.ONE * s, Vector3.ZERO, 0.0, life, ease)
	c.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 5, "p1": 60.0, "gain": 0.9}), Vector3(0, 0, -0.01), Vector3.ONE * s * 1.07, Vector3.ZERO, time * 0.3, life - time * 0.3, ease)
	c.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 4.0, "p2": 2.0, "gain": 0.75}), Vector3(0, 0, -0.02), Vector3.ONE * s * 0.42, Vector3.ZERO, time * 0.2, life - time * 0.2, ease.merged({"spin": Vector3(0, 0, 0.6)}))
	var hours := []
	var hour_data := []
	for k in 12:
		var a := TAU * float(k) / 12.0
		hours.append(Transform3D(Basis.from_scale(Vector3.ONE * s * (0.11 if k % 3 == 0 else 0.065)), Vector3(sin(a), cos(a), 0) * s * 0.86 + Vector3(0, 0, -0.03)))
		hour_data.append(Color(0, K.rand(float(k)), 0, 0))
	c.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 0, "p1": 1.3, "gain": 1.0}), hours, hour_data, time * 0.35, life - time * 0.35, {"fin": time * 0.4, "fout": 0.05})
	c.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 0, "p1": 1.5, "gain": 1.0}), Vector3(0, 0, -0.08), Vector3.ONE * 0.28, Vector3.ZERO, 0.1, life - 0.1, {"fin": 0.1, "fout": 0.05})
	# The hands race backwards and slow to a stop at twelve: time stops.
	_hand(c, s * 0.82, 0.09, GOLD, life, TAU * 4.0)
	_hand(c, s * 0.55, 0.16, RAIL, life, TAU * 1.0)


static func _hand(clock: K, length: float, width: float, pal: Dictionary, seconds: float, turns: float) -> void:
	var hand := K.open(clock, clock.global_position, seconds, "StarGodHand_" + ID, clock.global_position)
	if not hand:
		return
	hand.basis = Basis.IDENTITY
	hand.position = Vector3(0, 0, -0.06)
	hand.rotation.z = -turns
	hand.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 0, "p1": 0.7, "gain": 1.0}), Vector3(0, length * 0.5, 0), Vector3(width, length * 0.55, 1.0), Vector3.ZERO, 0.0, seconds, {"fin": 0.3, "fout": 0.05})
	var tw := hand.create_tween()
	tw.tween_property(hand, "rotation:z", 0.0, maxf(0.2, seconds - 0.25)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## The rounds and the shattering are the script's (AscendUlt): nothing shared draws them.
static func wave(_art: StarSkillArt, _parent: Node3D, _skill: Dictionary, _index: int, _point: Vector3, _source: Vector3) -> bool:
	return true


static func finale(_art: StarSkillArt, _parent: Node3D, _skill: Dictionary, _point: Vector3, _source: Vector3) -> bool:
	return true
