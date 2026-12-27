class_name TownFolk
extends Node3D
## The townsfolk: eight people who only live here. Four stroll along the streets away from
## the plaza, four stand at what they do: the baker by the sweet shop, the flower girl on the
## avenue, the musician before the lantern tree's fountain, the fisherman at the lake. No
## names, nothing to say, no colliders (Villager).
##
## They cost next to nothing from afar: this one node looks round a few times a second and
## puts everyone farther than SEEN from the camera away, neither drawn nor processed.

const SEEN := 45.0
## Back into view a little nearer than out of it, so that nobody flickers at the edge.
const EDGE := 3.0
const LOOK_EVERY := 0.3

## The strollers: clothes (characters/npc/<id>.gd), metres a second, the loop they walk.
## Straight on along the streets; round what is solid by TownPlan.route.
const WALKS := [
	["folk_3", 2.1, [Vector2(-1.8, 46), Vector2(-1.8, 66), Vector2(-1.8, 88), Vector2(0.8, 88), Vector2(0.8, 66), Vector2(0.8, 46)]],
	["folk_4", 0.8, [Vector2(-28.5, 26.0), Vector2(-39.0, 36.5), Vector2(-49.5, 47.0), Vector2(-47.0, 49.5), Vector2(-36.5, 39.0), Vector2(-26.0, 28.5)]],
	["folk_5", 1.2, [Vector2(37.4, 6.6), Vector2(32.9, 19.0), Vector2(26.9, 26.9), Vector2(19.0, 32.9), Vector2(6.6, 37.4), Vector2(19.0, 32.9), Vector2(26.9, 26.9), Vector2(32.9, 19.0)]],
	["folk_7", 1.1, [Vector2(45.0, -1.8), Vector2(64.0, -1.8), Vector2(84.0, -1.8), Vector2(97.0, -1.8), Vector2(97.0, 1.8), Vector2(84.0, 1.8), Vector2(64.0, 1.8), Vector2(45.0, 1.8)]],
]
## Those who stay: clothes, where, what they face.
const STANDS := [
	["folk_1", Vector3(99.0, 0, 8.6), Vector3(90, 0, -2)],
	["folk_2", Vector3(2.9, 0, 57.0), Vector3(-5, 0, 64)],
	["folk_6", Vector3(99.4, 0, -4.4), Vector3(84, 0, 1)],
	["folk_8", Vector3(-52.0, 0, 69.6), TownPlan.LAKE],
]

var _next := 0.0


## Puts the townsfolk of `t` up, once its quarters stand (await it: one body a frame).
static func build(t: TownBuild) -> TownFolk:
	var folk := begin(t)
	for w: Array in WALKS:
		folk._stroller(w, t.rng)
		await t.pace()
	for s: Array in STANDS:
		folk._stander(s)
		await t.pace()
	return folk


## The same while the hero already plays: nobody yet, and in `steps` what is left to do, a
## frame each (Zone._wardrobe).
static func begin(t: TownBuild, steps: Array[Callable] = []) -> TownFolk:
	var folk := TownFolk.new()
	folk.name = "TownFolk"
	t.root.add_child(folk)
	for w: Array in WALKS:
		steps.append_array(Npc.steps(w[0], func() -> void: folk._stroller(w, t.rng)))
	for s: Array in STANDS:
		steps.append_array(Npc.steps(s[0], func() -> void: folk._stander(s)))
	return folk


func _stroller(w: Array, rng: RandomNumberGenerator) -> void:
	var one := _person(w[0])
	one.setup_person(w[0], loop_of(w[2]), w[1], rng)
	_look(one)


func _stander(s: Array) -> void:
	var one := _person(s[0])
	var spot := free_spot(s[1])
	var way: Vector3 = (s[2] as Vector3) - spot
	one.setup_standing(s[0], spot, atan2(way.x, way.z))
	_look(one)


func _person(id: String) -> Villager:
	var one := Villager.new()
	one.name = id.capitalize().replace(" ", "")
	add_child(one)
	return one


## The loop through `points`, led round whatever stands on it.
static func loop_of(points: Array) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in points.size():
		var from: Vector2 = points[i]
		var to: Vector2 = points[(i + 1) % points.size()]
		out.append(from)
		if TownPlan.blocked(from, to):
			for p in TownPlan.route(Vector3(from.x, 0, from.y), Vector3(to.x, 0, to.y)):
				if Vector2(p.x, p.z).distance_to(to) > 0.3:
					out.append(Vector2(p.x, p.z))
	return out


## `want`, or the nearest place to it where a person has room to stand.
static func free_spot(want: Vector3) -> Vector3:
	for ring in 12:
		for k in (1 if ring == 0 else 12):
			var at := want + Vector3(0.5 * ring, 0, 0).rotated(Vector3.UP, TAU * k / 12.0)
			if not _taken(Vector2(at.x, at.z)):
				return at
	return want


static func _taken(p: Vector2) -> bool:
	for s: Array in TownPlan.solids:
		if s.size() == 2:
			if p.distance_to(s[0]) < float(s[1]) + 0.6:
				return true
		else:
			var half: Vector2 = s[1]
			var at := (p - (s[0] as Vector2)).rotated(s[2]).abs()
			if at.x < half.x + 0.6 and at.y < half.y + 0.6:
				return true
	return false


func _process(delta: float) -> void:
	_next -= delta
	if _next > 0.0:
		return
	_next = LOOK_EVERY
	for one in get_children():
		_look(one as Node3D)


## Near the camera: drawn and alive. Far: put away.
func _look(one: Node3D) -> void:
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	var far := camera == null or one.global_position.distance_to(camera.global_position) > (SEEN if one.visible else SEEN - EDGE)
	if one.visible == far:
		one.visible = not far
		one.process_mode = Node.PROCESS_MODE_DISABLED if far else Node.PROCESS_MODE_INHERIT
		if one is Villager and (one as Villager).visual is HeroVisual:
			((one as Villager).visual as HeroVisual).rest(far)
