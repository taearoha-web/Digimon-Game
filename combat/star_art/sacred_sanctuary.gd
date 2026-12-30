extends RefCounted
## Priest 150-star "Sacred Sanctuary" (วิหารศักดิ์สิทธิ์). Cosmetic only.
## The angel's pillar. While he prays the sky opens over him, a wreath of small clouds round
## a halo, and the light of a rose window writes itself on the grass. At the release a tall
## pillar of light drops through the halo and lands on him; four gilded wing clasps close
## round his feet and hold him there. For the ten seconds the pillar stands, holy script winds
## down it and white feathers ride round the ring; every two seconds (each healing contact) a
## breath of light runs down it and out to the rim, the feathers lift, and light rises on
## everyone it healed. A push on him only makes the clasps flash (held()). On the last breath
## they open, the pillar is drawn up into the sky, the feathers burst outward and fall: all
## of it is over when the channel is.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const S := preload("res://combat/star_art/_kit_star.gd")
const Kit := preload("res://combat/star_art/_sanctum_kit.gd")
const ID := "sacred_sanctuary"

const HOLD := SacredSanctuary.HOLD
const PULSE := SacredSanctuary.PULSE
const LAST := SacredSanctuary.FINALE
const LEAD := SacredSanctuary.FINALE_LEAD
## The pillar's fall, and the moment it is drawn up again.
const LAND := 0.16
const LEAVE := HOLD - LEAD

const WINDUP := "StarWindup_Sigil_" + ID
const DUST := {"c_core": Color("f6deb0"), "c_mid": Color("d9b57c"), "c_edge": Color("9a7040")}
const HEAL := {"c_core": Color("fffbe0"), "c_mid": Color("b8f0b4"), "c_edge": Color("e8b84a")}
const SPARK := {"c_core": Color("fff4cc"), "c_mid": Color("ffc24a"), "c_edge": Color("b8640e")}

## The sanctuaries standing now: past the first, another caster's is drawn lean.
static var _standing: Array[WeakRef] = []


static func _radius(skill: Dictionary) -> float:
	return clampf(float(skill.get("radius", 8.0)), 3.0, 11.0)


## How high the sky opens: the halo stays in the picture whatever the camera's tilt.
static func _sky(root: K) -> float:
	return clampf(GodSkillArt.headroom(root, root.global_position, 0.04) - 1.0, 4.6, 7.0)


static func _rich() -> bool:
	if S.lean():
		return false
	_standing = _standing.filter(func(ref: WeakRef) -> bool: return is_instance_valid(ref.get_ref()))
	return VfxBudget.for_hero() or _standing.is_empty()


# ---------------------------------------------------------------------------
# The wind-up: the sky opens, the window is written, the clasps come out of the ground
# ---------------------------------------------------------------------------
static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D
	var feet := caster.global_position * Vector3(1, 0, 1)
	# (A little longer than the wind-up: the release takes it away as it takes over.)
	var span := time + 0.3
	var w := S.root(parent, feet, span, WINDUP, feet + Vector3.BACK, caster, time)
	if not w:
		return true
	w.rotation.y += S.face_camera(w)
	var rich := _rich()
	var sky := _sky(w)
	w.set_meta(&"sky", sky)
	w.set_meta(&"rich", rich)
	_floor(w, _radius(skill), span, {"beats": 0.0}, {"curves": {"drawn": [0.0, 0.0, time * 0.85, 1.02], "core": [0.0, 0.0, time * 0.4, 1.0]}, "fin": 0.01, "fout": 0.02})
	_gilded(w, rich, sky, span, {"shut": 0.0}, {"curves": {"open": [time * 0.1, 0.0, time * 0.8, 1.0], "risen": [time * 0.35, 0.0, time * 0.9, 1.0]}, "fin": 0.01, "fout": 0.02})
	return true


static func _floor(r: K, radius: float, seconds: float, params: Dictionary, o: Dictionary) -> MeshInstance3D:
	return r.add(K.mesh("quad"), Kit.SEAL, params.merged({"metres": radius}), Vector3.UP * 0.05, Vector3.ONE * radius * 1.12, K.FLAT, 0.0, seconds, o.merged({"priority": -1}))


static func _gilded(r: K, rich: bool, sky: float, seconds: float, params: Dictionary, o: Dictionary) -> MeshInstance3D:
	return r.add(Kit.mesh("gild" if rich else "clasps"), Kit.GILD, params.merged({"sky": sky}), Vector3.ZERO, Vector3.ONE, Vector3.ZERO, 0.0, seconds, o)


# ---------------------------------------------------------------------------
# The pillar stands: one root for the whole channel
# ---------------------------------------------------------------------------
static func _stand(parent: Node3D, centre: Vector3, radius: float) -> void:
	var z := K.open(parent, centre, HOLD, "StarContact_Sanctum_" + ID, centre + Vector3.BACK)
	if not z:
		return
	# Out of its own wind-up (a cast seen from another game has none: it opens as it falls).
	var before: K = null
	for node in parent.get_children():
		if node is K and String(node.name).begins_with(WINDUP) and not node.is_queued_for_deletion() and (node as K).global_position.distance_to(centre) < 0.6:
			before = node
	var rich := _rich()
	if before:
		z.rotation.y = before.rotation.y
		rich = bool(before.get_meta(&"rich", rich))
		before.visible = false
		before.queue_free()
	else:
		z.rotation.y += S.face_camera(z)
	var sky := float(before.get_meta(&"sky")) if before else _sky(z)
	_standing.append(weakref(z))
	var floor_ := _floor(z, radius, HOLD, {"beats": PULSE, "land": LAND, "last": LEAVE}, {"fin": 0.01 if before else 0.2, "fout": 0.45})
	var light := z.add(Kit.mesh("pillar" if rich else "pillar_lean"), Kit.LIGHT, {"sky": sky}, Vector3.UP * 0.02, Vector3(1, sky, 1), Vector3.ZERO, 0.0, HOLD - 0.2, {"fin": 0.01, "fout": 0.12, "priority": 1,
		"curves": {"foot": [0.0, 1.05, LAND, 0.0, LEAVE + 0.22, 0.0, HOLD - 0.24, 1.45], "pulse": _breaths(0.0, 1.0, -0.55, 0.0, 0.7)}})
	var gilded := _gilded(z, rich, sky, HOLD, {}, {"fin": 0.01, "fout": 0.06, "curves": {
		"shut": [LAND * 0.5, 0.0, LAND + 0.08, 1.12, LAND + 0.16, 0.95, LAND + 0.24, 1.0, LEAVE, 1.0, LEAVE + 0.28, 0.0],
		"risen": [0.0, 1.0 if before else 0.0, LAND * 0.6, 1.0, HOLD - 0.45, 1.0, HOLD - 0.1, 0.0],
		"open": [0.0, 1.0 if before else 0.0, LAND, 1.0, HOLD - 0.55, 1.0, HOLD - 0.05, 0.0],
		"glow": [LAND * 0.5, 0.0, LAND, 0.9, LAND + 0.5, 0.0]}})
	z.set_meta(&"answers", [floor_, light, gilded].filter(func(n: Variant) -> bool: return n != null))
	var count := S.n(32, 12) if rich else 12
	var places := []
	for k in count:
		places.append(Transform3D.IDENTITY)
	z.swarm(K.mesh("quad"), Kit.FEATHER, {"free_at": LEAVE + 0.12}, places, Kit.feather_places(count), 0.0, HOLD, {"fin": 0.2, "fout": 0.3, "priority": 2,
		"curves": {"lift": _breaths(0.0, 1.0, -0.1, 0.35, 1.5), "turned": _turns()}})
	_thud(z, rich)
	# The wind-up is gone with this frame: its place is taken at once.
	z.age = 0.02
	z._draw()
	var fall := z.create_tween()
	fall.tween_interval(LAND)
	fall.tween_callback(_land.bind(z, _own()))


## Whether the cast on show is the player's own.
static func _own() -> bool:
	var ref: WeakRef = GodSkillArt._casts.get(ID)
	var cast: Node = ref.get_ref() if ref else null
	return is_instance_valid(cast) and cast.get_parent() is Hero


## The weight of it: a low drum, and a short dip of the player's own view.
static func _land(z: K, own: bool) -> void:
	if not is_instance_valid(z) or not z.is_inside_tree():
		return
	AudioManager.play_sfx_at(z.global_position, &"drum_boom", -7.0 if own else -13.0)
	var rig: Variant = z.get_parent().get("camera_rig")
	if own and rig is ThirdPersonCamera:
		(rig as ThirdPersonCamera).feel_shake(Vector3(0.1, 0, 1), 0.07, 0.3, 0.09)


## A curve that swells at each breath: from [param low] to [param high], starting
## [param from], at its height [param top] and gone [param off] seconds after the contact.
static func _breaths(low: float, high: float, from: float, top: float, off: float) -> Array:
	var out := []
	for k in SacredSanctuary.BEATS.size():
		var at := float(SacredSanctuary.BEATS[k])
		if at + from > 0.0:
			out.append_array([at + from, low])
		out.append_array([at + top, high, minf(at + off, at + PULSE + minf(from, 0.0) - 0.01), low])
	return out


## The turns the breaths have given the feathers.
static func _turns() -> Array:
	var out := [0.0, 0.0]
	for k in SacredSanctuary.BEATS.size():
		var at := float(SacredSanctuary.BEATS[k])
		out.append_array([at + 0.02, 0.05 * float(k), at + 1.3, 0.05 * float(k + 1)])
	out.append_array([LEAVE, 0.25, HOLD, 0.36])
	return out


## The landing: dust thrown out round his feet.
static func _thud(z: K, rich: bool) -> void:
	var n := S.n(16, 7) if rich else 7
	var cards := []
	var data := []
	for k in n:
		var a := TAU * (float(k) + 0.4 * K.rand(float(k) + 3.0)) / float(n)
		var out := Vector3(sin(a), 0.10, cos(a)).normalized()
		cards.append(K.card(out * 1.3 + Vector3.UP * 0.25, 0.50 + 0.30 * K.rand(float(k) * 2.0), out))
		data.append(Color(0.02 * K.rand(float(k) * 5.0), K.rand(float(k) * 1.7), 0, 0))
	z.swarm(K.mesh("quad"), K.VEIL, DUST.merged({"mode": 8, "billboard": true, "life": 0.75, "burst": 9.0, "gravity": -0.5, "grow": Vector2(0.6, 1.5), "gain": 0.75}), cards, data, LAND, 0.8, {"fin": 0.01, "fout": 0.3})


# ---------------------------------------------------------------------------
# A breath: light on everyone healed
# ---------------------------------------------------------------------------
static func _healed(parent: Node3D, centre: Vector3, radius: float, index: int) -> void:
	var ref: WeakRef = GodSkillArt._casts.get(ID)
	var cast: Node = ref.get_ref() if ref else null
	var caster := cast.get_parent() as Node3D if is_instance_valid(cast) else null
	if caster == null:
		return
	var people: Array = [caster]
	for mate in SacredSanctuary.mates(caster):
		if SacredSanctuary._alive(mate) and SacredSanctuary._flat((mate as Node3D).global_position, centre) <= radius:
			people.append(mate)
	people = people.slice(0, 6 if S.lean() else 14)
	var h := K.open(parent, centre, 1.15, "StarContact_Breath_%s_%d" % [ID, index], centre + Vector3.BACK)
	if not h:
		return
	h.rotation.y = 0.0
	var spots := []
	var data := []
	for k in people.size():
		spots.append(Transform3D(Basis.IDENTITY, h.to_local((people[k] as Node3D).global_position)))
		data.append(Color(0.05 * float(k % 4), K.rand(float(k) * 3.3), 0, 0))
	var rays := h.swarm(Kit.mesh("ray"), Kit.LIGHT, {"life": 1.0, "sky": 2.5}, spots, data, 0.0, 1.15, {"fin": 0.02, "fout": 0.25, "priority": 1})
	var marks: MultiMeshInstance3D = null
	var each := 1 if S.lean() else 3
	var cards := []
	var seeds := []
	for k in people.size() * each:
		var s := K.rand(float(k) * 5.3 + float(index))
		var a := float(k) * K.GOLDEN + float(index)
		var spot: Vector3 = (spots[k / each] as Transform3D).origin + Vector3(sin(a) * 0.8, 0.9 + 0.7 * s, cos(a) * 0.8)
		cards.append(K.card(spot, 0.26 + 0.12 * s))
		seeds.append(Color(0.05 + 0.25 * s, s, 0, 0))
	marks = h.swarm(K.mesh("quad"), K.GLOW, HEAL.merged({"mode": 12, "billboard": true, "life": 0.8, "drift": Vector3(0, 1.7, 0), "sway": 0.12}), cards, seeds, 0.0, 1.12, {"fin": 0.01, "priority": 2})
	var follow := Follow.new()
	follow.people = people.map(func(n: Node3D) -> WeakRef: return weakref(n))
	follow.swarms = [rays, marks]
	h.add_child(follow)


## Keeps the light on the people it rises from while they walk.
class Follow:
	extends Node
	var people := []
	var swarms := []
	var _was := []

	func _process(_delta: float) -> void:
		var here := []
		for ref: WeakRef in people:
			var who := ref.get_ref() as Node3D
			here.append(who.global_position if is_instance_valid(who) and who.is_inside_tree() else Vector3.INF)
		if _was.is_empty():
			_was = here
			return
		for swarm: MultiMeshInstance3D in swarms:
			if swarm == null:
				continue
			var multi := swarm.multimesh
			var each := multi.instance_count / maxi(people.size(), 1)
			for k in multi.instance_count:
				var i := k / maxi(each, 1)
				if (here[i] as Vector3).is_finite() and (_was[i] as Vector3).is_finite() and here[i] != _was[i]:
					multi.set_instance_transform(k, multi.get_instance_transform(k).translated(here[i] - _was[i]))
		_was = here


# ---------------------------------------------------------------------------
# A push that fails: the clasps flash and give a hair's breadth, sparks fly off them
# ---------------------------------------------------------------------------
static func held(parent: Node3D, cast: Node, centre: Vector3, push: Vector3) -> bool:
	var z: K = null
	for ref in _standing:
		var root: Variant = ref.get_ref()
		if is_instance_valid(root) and (root as K).get_parent() == parent and (root as K).global_position.distance_to(centre) < 0.6:
			z = root
	if z == null or z.age < LAND or z.age > LEAVE:
		return false
	var way := z.global_basis.inverse() * push
	for node: MeshInstance3D in z.get_meta(&"answers", []):
		var mat := node.material_override as ShaderMaterial
		mat.set_shader_parameter("jolt_at", z.age)
		mat.set_shader_parameter("jolt", Vector2(way.x, way.z))
	if S.lean():
		return true
	var f := K.open(parent, centre, 0.6, "StarContact_Held_" + ID, centre + Vector3.BACK)
	if f:
		f.rotation = Vector3.ZERO
		S.sparks(f, Vector3.UP * 0.55 - push * 1.05, S.n(10, 4), SPARK, 0.28, 0.0, 0.45, 6.5, 9.0, 10, 1.0, z.age)
		GodSkillArt._casts[ID] = weakref(cast)
		StarSignature._bind(parent, ID)
	return true


static func strike(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> bool:
	var radius := _radius(skill)
	var centre := Vector3(point.x, 0, point.z)
	if index <= 0:
		_stand(parent, centre, radius)
	if index < LAST:
		_healed(parent, centre, radius, index)
	return true
