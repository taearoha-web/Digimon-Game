extends RefCounted
## พายุกลีบโลหิต's wind-up (the storm itself: combat/chatur_ult/chatur_shadow_reaper.gd): one
## great red petal falls past the face of the crouching assassin, the ground round it goes
## dark, and as that petal lands the others lift from the ground and wind up round the body.

const K := preload("res://combat/god_art/_kit_ranged.gd")
const W := preload("res://combat/chatur_ult/_chatur_windup.gd")
const Petals := preload("res://combat/chatur_ult/_blood_petals.gd")
const OMEN := preload("res://shaders/chatur_petals_omen.gdshader")


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, _point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var id := String(skill.get("id", ""))
	var g := K.open(parent, caster.global_position, time + 0.3, "StarGodChatur_" + id, caster.global_position)
	if not g:
		return true
	g.bind(caster, id, time + 0.3, time)
	var main: Dictionary = W.palette(skill)[0]
	var dusk := {"c_core": Color("2a0610"), "c_mid": Color("1a030a"), "c_edge": Color("0a0104")}
	g.add(K.mesh("quad"), K.VEIL, dusk.merged({"mode": 0, "p1": 1.1, "gain": 0.8}), Vector3.UP * 0.05, Vector3.ONE * 3.6, K.FLAT, 0.0, time + 0.25,
		{"grow": time * 0.8, "from": 0.25, "fin": 0.35, "fout": 0.25, "priority": -2})
	# The ripple where the great petal lands.
	var fall := minf(1.05, time * 0.7)
	var before := _before(g)
	g.add(K.mesh("quad"), K.GLOW, main.merged({"mode": 1, "p1": 0.35, "gain": 1.0}), before + Vector3.UP * 0.08, Vector3.ONE * 2.4, K.FLAT, fall, 0.45,
		{"grow": 0.4, "from": 0.1, "fin": 0.02, "fout": 0.25})
	var count := 18 if K.lean() else 56
	var places: Array = []
	var customs: Array = []
	for i in count + 1:
		places.append(Transform3D.IDENTITY)
		customs.append(Color(0.05, 0.5, 0.0, 1.0) if i == 0 else Color(fall - 0.25 + 0.4 * K.rand(float(i)), K.rand(float(i) + 3.0), K.rand(float(i) + 7.0), 0.0))
	g.swarm(Petals.petal_mesh(), OMEN, {"life": time + 0.1, "before": before}, places, customs, 0.0, time + 0.2, {"fin": 0.01, "fout": 0.12})
	return true


## Before the face, on the camera's side.
static func _before(g: GodRangedKit) -> Vector3:
	var cam := g.toward_camera()
	return cam * 2.3 + cam.cross(Vector3.UP) * 0.5
