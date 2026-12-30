extends RefCounted
## The wind-up of ฝูงนกล่าเหยื่อ (the Archer's จตุรเทพ skill): over the archer a great bow of
## light opens, its limbs two wings; feathers of light stream in from all round to the arrow on
## its string; the spirit bird that hovers over the arrow's head folds itself round it as the
## string is drawn. The release is the skill's own (combat/chatur_ult/chatur_emerald_garuda.gd).

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Bird := preload("res://combat/chatur_ult/_spirit_bird.gd")
const Flock := preload("res://combat/chatur_ult/_spirit_flock.gd")
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffcf4a"), "c_edge": Color("b07a14")}


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, _point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var id := String(skill.get("id", ""))
	var feet := Vector3(caster.global_position.x, 0.0, caster.global_position.z)
	var cam := caster.get_viewport().get_camera_3d() if caster.is_inside_tree() else null
	var toward := Vector3(cam.global_position.x - feet.x, 0.0, cam.global_position.z - feet.z) if cam else Vector3.BACK
	var over := K.open(parent, feet + Vector3.UP * Flock.BOW, time + 0.4, "StarGodChatur_" + id, feet + Vector3.UP * Flock.BOW)
	if over == null:
		return true
	over.rotation = Vector3(-0.12, atan2(toward.x, toward.z), 0.0)
	over.bind(caster, id, time + 0.4, time)
	var lean := K.lean() or not caster is Hero
	var drawn := time * 0.86
	var full := time + 0.3
	# The bow: its wings open, bend back with the string, spring forward as it is let go.
	for side: float in [-1.0, 1.0]:
		over.add(Bird.limb(side), Flock.BIRD, {"fine": 1.0, "glass": 0.05}, Vector3.ZERO, Vector3.ONE * 1.12, Vector3.ZERO, 0.0, full,
				{"fin": 0.02, "fout": 0.16, "priority": 1, "rot_axis": Vector3(0, 0, side), "rot_curve": [0.0, -1.05, time * 0.24, 0.1, time * 0.4, 0.0, drawn, -0.2, time, -0.22, time + 0.05, 0.16, time + 0.16, 0.04],
				"curves": {"light": [0.0, 1.9, time * 0.2, 0.8, time * 0.42, 0.06, time, 0.0, time + 0.02, 0.7, full, 1.6]}})
	over.add(_string(), Flock.FX, {"mode": 4}, Vector3.ZERO, Vector3.ONE * 1.12, Vector3.ZERO, time * 0.24, full - time * 0.24,
			{"fin": 0.1, "fout": 0.12, "priority": 1, "curves": {"draw": [time * 0.14, 0.0, drawn - time * 0.24, 1.0, time * 0.76, 1.0, time * 0.76 + 0.04, -0.12, time * 0.76 + 0.12, 0.05]}})
	# The arrow on it, the bird over its head.
	var nose := Vector3(PI / 2, 0, 0)
	var rest := Vector3(0, Flock.NOCKED + 1.5, 0)
	var pulled := {"travel": Vector3.DOWN * 1.5, "tw": Vector2(time * 0.14, drawn - time * 0.24)}
	over.add(Bird.arrow(), Flock.BIRD, {}, rest, Vector3.ONE * Flock.ARROW, nose, time * 0.24, time * 0.76,
			pulled.merged({"fin": 0.12, "fout": 0.01, "priority": 2, "curves": {"light": [0.0, 1.6, time * 0.2, 0.3]}}))
	over.add(Bird.mesh(not lean), Flock.BIRD, {"fine": 0.0 if lean else 1.0}, rest, Vector3.ONE * Flock.ARROW, nose, time * 0.24, time * 0.76,
			pulled.merged({"fin": 0.02, "fout": 0.01, "priority": 2, "scale_curve": [0.0, 1.9, time * 0.3, 1.7, time * 0.6, 1.0],
			"curves": {"light": [0.0, 1.95, time * 0.12, 0.5, time * 0.3, 0.05, time * 0.76, 0.35], "fold": [time * 0.32, 0.0, time * 0.6, 1.0],
			"beat": [0.0, -0.4, time * 0.14, 0.9, time * 0.27, -0.5, time * 0.42, 0.7, time * 0.6, 0.0], "claw": [0.0, 1.0, time * 0.4, 0.6, time * 0.56, 0.0]}}))
	over.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "gain": 1.2}), Vector3(0, Flock.NOCKED + 1.05, 0.1), Vector3.ONE * 1.7, Vector3.ZERO, time * 0.62, time * 0.44,
			{"grow": time * 0.34, "from": 0.15, "fin": 0.05, "fout": 0.1, "priority": 3})
	# Feathers of light drawn in from all round.
	var xforms: Array = []
	var customs: Array = []
	var n := 9 if lean else 30
	for i in n:
		var a := float(i) * K.GOLDEN
		var r := 2.6 + 2.6 * K.rand(float(i))
		xforms.append(Transform3D(Basis.from_scale(Vector3.ONE * (0.65 + 0.35 * K.rand(float(i) + 5.0))), Vector3(sin(a) * r, -2.4 + 4.0 * K.rand(float(i) + 2.0), cos(a) * r)))
		customs.append(Color(time * 0.55 * float(i) / float(n), time * 0.42, K.rand(float(i) + 9.0), 1.0))
	over.swarm(Bird.feather(), Flock.FX, {"mode": 2, "pull": over.global_transform * Vector3(0, Flock.NOCKED + 0.6, 0)}, xforms, customs, 0.0, time, {"fin": 0.02, "fout": 0.05, "priority": 3})
	return true


static var _cord: ArrayMesh
static func _string() -> ArrayMesh:
	if _cord == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for half: float in [-1.0, 1.0]:
			for c: Vector2 in [Vector2(0.001, -1), Vector2(1, -1), Vector2(1, 1), Vector2(0.001, -1), Vector2(1, 1), Vector2(0.001, 1)]:
				st.add_vertex(Vector3(c.x * half, c.y, 0))
		_cord = st.commit()
	return _cord
