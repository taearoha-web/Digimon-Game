extends RefCounted
## Gunslinger Ascension ultimate (★500): หกนัดหยุดกาล (AscendUlt plays it: combat/ascend_ult/
## chrono_six_judgment.gd owns the marks, the six rounds and the shattering of time). This
## is its wind-up only, cosmetic: time slows round the gunslinger. A great violet clock face
## turns behind it, a rune glyph writes itself under its feet and six rune rounds wheel round
## it like a revolver's cylinder, while a time ripple runs out to the reach of its marks.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const ID := "chrono_six_judgment"
const TIME := {"c_core": Color("fbf6ff"), "c_mid": Color("a88bff"), "c_edge": Color("3a1a8a")}
const RUNE := {"c_core": Color("f2ffff"), "c_mid": Color("5ae8f0"), "c_edge": Color("1a5aa8")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("c0601a")}


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var origin := caster.global_position
	var me := K.open(parent, Vector3(origin.x, 0, origin.z), time + 0.4, "StarGodShooter_" + ID, origin - (point - origin))
	if not me:
		return true
	me.bind(caster, ID, time + 0.4, time)
	# The clock of bullet time behind the shooter, its hand sweeping back.
	me.add(K.mesh("quad"), K.GLOW, TIME.merged({"mode": 17, "p1": 12.0, "p2": 2.0, "gain": 0.95}), Vector3(0, 2.0, -0.8), Vector3.ONE * 2.0, Vector3.ZERO, 0.0, time + 0.35,
		{"grow": 0.4, "from": 0.2, "fin": 0.1, "fout": 0.25, "yaw_cam": true})
	me.add(K.mesh("reticle"), K.SOLID, {"glow": Color("d8c8ff"), "rim": 0.8, "shadow": Color("2a1a5a"), "tint": Color("efe8ff"), "ember": Color("a88bff")}, Vector3(0, 2.0, -0.8), Vector3.ONE * 1.1, Vector3.ZERO, 0.0, time + 0.35,
		{"grow": 0.3, "from": 0.4, "fin": 0.1, "fout": 0.25, "spin": Vector3(0, 0, 1.5), "yaw_cam": true})
	me.add(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 17, "p1": 6.0, "p2": 1.5, "gain": 0.9}), Vector3.UP * 0.06, Vector3.ONE * 2.2, K.FLAT, 0.0, time + 0.35, {"grow": 0.3, "from": 0.3, "fin": 0.1, "fout": 0.3, "spin": Vector3(0, -1.2, 0)})
	# Six rune rounds wheel round the shooter like a revolver's cylinder.
	var rounds := []
	var data := []
	for k in 6:
		var a := TAU * float(k) / 6.0
		rounds.append(K.card(Vector3(sin(a), 1.3, cos(a)) * Vector3(1.3, 1.0, 1.3), 0.35))
		data.append(Color(0.08 * float(k), K.rand(float(k)), 0, 0))
	me.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "life": time + 0.3}), rounds, data, 0.0, time + 0.3, {"fin": 0.05, "spin": Vector3(0, 3.0, 0)})
	me.add(K.mesh("quad"), K.GLOW, TIME.merged({"mode": 1, "p1": 0.8, "p2": 0.6, "gain": 0.6}), Vector3.UP * 0.07, Vector3.ONE * 13.0, K.FLAT, time * 0.5, time * 0.5 + 0.3, {"fin": 0.01})
	return true


## The rounds and the shattering are the script's (AscendUlt): nothing shared draws them.
static func wave(_art: StarSkillArt, _parent: Node3D, _skill: Dictionary, _index: int, _point: Vector3, _source: Vector3) -> bool:
	return true


static func finale(_art: StarSkillArt, _parent: Node3D, _skill: Dictionary, _point: Vector3, _source: Vector3) -> bool:
	return true
