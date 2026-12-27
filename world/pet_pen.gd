class_name PetPen
extends Node3D
## The pet pen (คอกสัตว์เลี้ยง) in the glowing wood: a low flowering fence round a patch of
## clover, a blossom arch over its gate, three little houses shaped like a fox, a frog and a
## bear, a trough, a water bowl and toys, and PEN_PETS of the three pets (PetData) wandering
## inside. The pet keeper (ผู้ดูแลสัตว์เลี้ยง, role "pet", Zone._villagers) stands at the gate.
##
## The pen's pets are cheap on purpose: no AI, no physics, no health bar; one loop here
## walks each to a random spot inside the fence, idles, then picks another. They are
## smaller than the pets that fight, join the zone's animation LOD ("anim_lod": far from
## the camera their skeletons stop) and are not drawn past VIEW_RANGE.

## Middle of the pen and its half size (x, z) in village coordinates.
const CENTER := TownPlan.PET_PEN
const HALF := Vector2(7.5, 5.5)
## The gate: a gap in the east fence (toward the street and the keeper).
const GATE_HALF := 1.1
## Where the keeper stands (outside the gate) and the spot it faces.
const KEEPER := CENTER + Vector3(HALF.x + 2.0, 0.0, 0.0)
const KEEPER_FACE := CENTER + Vector3(HALF.x + 20.0, 0.0, 0.0)
## How many pets wander in the pen, in this order of kinds (4 fire, 3 water, 3 earth).
const KINDS: Array[String] = ["fire", "water", "earth", "fire", "water", "earth", "fire", "earth", "water", "fire"]
const PEN_PETS := 10
## The pen's pets stand at this share of a fighting pet's height.
const SIZE := 0.75
const WALK_SPEED := 1.1
const VIEW_RANGE := 46.0
## Where the pets wander: before their houses (the pen's own coordinates, x and z).
const YARD := Rect2(-6.4, -1.9, 12.8, 5.7)

const Wild := preload("res://world/town/quarters/wild_kit.gd")
const House := preload("res://world/town/quarters/mushroom_house.gd")

var critters: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


## Builds the pen into [param zone] (the village) and returns it. [param clear] gets the
## circle random rocks and trees keep off.
static func build(zone: Node3D, rng: RandomNumberGenerator, clear: Array[Vector3] = []) -> PetPen:
	var pen := PetPen.new()
	pen.name = "PetPen"
	pen.position = CENTER
	pen._rng.seed = rng.randi()
	zone.add_child(pen)
	pen._build_fence()
	pen._spawn_pets()
	clear.append(Vector3(CENTER.x, CENTER.z, maxf(HALF.x, HALF.y) + 2.0))
	return pen


## The pen's footprint in village x / z, with [param margin] metres more on each side.
static func footprint(margin := 0.0) -> Rect2:
	return Rect2(CENTER.x - HALF.x - margin, CENTER.z - HALF.y - margin, (HALF.x + margin) * 2.0, (HALF.y + margin) * 2.0)


func _build_fence() -> void:
	var kit := TownKit.new()
	_draw_fence(kit)
	_draw_house(kit, Vector3(-5.0, 0, -3.9), 0.16, "fox")
	_draw_house(kit, Vector3(-0.3, 0, -4.1), 0.0, "frog")
	_draw_house(kit, Vector3(4.6, 0, -3.9), -0.16, "bear")
	_draw_things(kit)
	_put_up("PenFence", kit, TownBuild.NEAR)
	# The arch over the gate opens where it would hide the hero walking in.
	kit = TownKit.new()
	_draw_arch(kit)
	_put_up("PenArch", kit, TownBuild.NEAR).material_override = TownKit.material(true)
	# Colliders along the rails (the gate stays open), so heroes walk round or through it.
	var corners := [Vector3(-HALF.x, 0, -HALF.y), Vector3(HALF.x, 0, -HALF.y), Vector3(HALF.x, 0, HALF.y), Vector3(-HALF.x, 0, HALF.y)]
	for i in 4:
		var from: Vector3 = corners[i]
		var to: Vector3 = corners[(i + 1) % 4]
		if i == 1:
			_wall(from, Vector3(HALF.x, 0, -GATE_HALF))
			_wall(Vector3(HALF.x, 0, GATE_HALF), to)
		else:
			_wall(from, to)
	for x: float in [-5.0, -0.3, 4.6]:
		JapanKit.collider(self, Vector3(x, 1.0, -4.1), Vector3(2.3, 2.0, 2.0))
	var sign := Label3D.new()
	sign.name = "PenSign"
	sign.text = "คอกสัตว์เลี้ยง"
	sign.font_size = 64
	sign.pixel_size = 0.0065
	sign.outline_size = 10
	sign.modulate = Color("fff6e0")
	sign.outline_modulate = Color("3a2448")
	sign.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sign.position = Vector3(HALF.x, 4.35, 0)
	sign.visibility_range_end = 42.0
	add_child(sign)


## The drawn `kit` as one mesh in the pen.
func _put_up(node_name: String, kit: TownKit, view: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = kit.mesh()
	mi.visibility_range_end = view * GameSettings.view_scale()
	add_child(mi)
	return mi


## Clover inside and a low fence of ivory pickets between posts with golden balls and small
## mushrooms, creepers in flower along it.
func _draw_fence(k: TownKit) -> void:
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 0.02, 0), Vector3(HALF.x * 2.0 + 0.5, 0.05, HALF.y * 2.0 + 0.5), Color("a6dc88"), Basis.IDENTITY, 0.0)
		for i in 26:
			var p := Vector3(-HALF.x + 0.8 + 13.4 * Wild.dice(i, 1.0), 0.055, -HALF.y + 0.8 + 9.4 * Wild.dice(i, 2.0))
			var r := 0.5 + 0.7 * Wild.dice(i, 3.0)
			k.lathe(p, [[r, -0.004], [0.0, 0.006 + 0.0006 * i]], Color("96d07a") if i % 2 else Color("bcea9c"), 9))
	var corners := [Vector3(-HALF.x, 0, -HALF.y), Vector3(HALF.x, 0, -HALF.y), Vector3(HALF.x, 0, HALF.y), Vector3(-HALF.x, 0, HALF.y)]
	for i in 4:
		var from: Vector3 = corners[i]
		var to: Vector3 = corners[(i + 1) % 4]
		# The east side (from (x, -z) to (x, +z)) leaves the gate open in its middle.
		var runs: Array = [[from, to]]
		if i == 1:
			runs = [[from, Vector3(HALF.x, 0, -GATE_HALF - 0.25)], [Vector3(HALF.x, 0, GATE_HALF + 0.25), to]]
		for run: Array in runs:
			_rail(k, run[0], run[1], i)


## One straight run of the fence.
func _rail(k: TownKit, from: Vector3, to: Vector3, side: int) -> void:
	var length := from.distance_to(to)
	if length < 0.05:
		return
	var dir := (to - from) / length
	var turn := Basis(Vector3.UP, atan2(-dir.z, dir.x))
	var n := maxi(1, int(round(length / 1.9)))
	k.of(TownKit.PAINT, func() -> void:
		for j in n:
			var a := from + dir * length * float(j) / n
			var b := from + dir * length * float(j + 1) / n
			var mid := a.lerp(b, 0.5)
			# Two rails, the upper one swinging, and pickets that follow it.
			k.tube([a + Vector3(0, 0.80, 0), mid + Vector3(0, 0.62, 0), b + Vector3(0, 0.80, 0)], [0.05, 0.05, 0.05], TownKit.IVORY, 5)
			k.tube([a + Vector3(0, 0.30, 0), b + Vector3(0, 0.30, 0)], [0.045, 0.045], TownKit.IVORY, 4)
			for m in 4:
				var t := (m + 1) / 5.0
				var p := a.lerp(b, t)
				var top := 0.92 - 0.72 * t * (1.0 - t)
				var col: Color = [Color("ffd3e2"), Color("fff6e4"), Color("cdeffa"), Color("fff6e4")][m]
				_picket(k, p, turn, top, col)
		for j in n + 1:
			var p := from + dir * length * float(j) / n
			k.lathe(p, [[0.15, 0.0], [0.11, 0.16], [0.13, 0.8], [0.15, 1.02], [0.05, 1.08]], Color("c59566"), 7, Color("e0b888")))
	for j in n + 1:
		var p := from + dir * length * float(j) / n + Vector3(0, 1.08, 0)
		if (j + side) % 2 == 0:
			k.of(TownKit.GOLD, func() -> void: k.ball(p + Vector3(0, 0.10, 0), Vector3.ONE * 0.26, TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 7, 5))
		else:
			k.of(TownKit.CRYSTAL, func() -> void: k.lathe(p + Vector3(0, 0.02, 0), [[0.24, 0.0], [0.20, 0.12], [0.0, 0.22]], Color("ff9fd0") if j % 4 == 1 else Color("8fe4f4"), 8, Color("ffe6f4")))
		# Every other post carries a creeper in flower.
		if (j + side) % 2:
			continue
		k.foliage(p - Vector3(0, 0.35, 0) + dir * 0.2, Vector3(0.62, 0.55, 0.45), Color("9be88a"), Color("4aa870"), 3.0, j, 6, 4)
		k.of(TownKit.PAINT, func() -> void:
			for m in 3:
				k.ball(p + dir * (0.22 * m - 0.02) + Vector3(0, -0.28 + 0.14 * sin(m * 2.0 + j), 0) + turn * Vector3(0, 0, 0.20 if m % 2 else -0.20), Vector3.ONE * 0.16, [Color("ff9fcf"), Color("ffffff"), Color("ffe27a")][(m + j) % 3], Color(0, 0, 0, 0), 5, 3))


## One pointed board of the fence, `top` high, its face along `turn`'s x.
func _picket(k: TownKit, foot: Vector3, turn: Basis, top: float, col: Color) -> void:
	var low := col.darkened(0.12)
	for s: float in [1.0, -1.0]:
		var x := turn.x * 0.09 * s
		var z := turn.z * 0.03 * s
		var up := Vector3(0, top, 0)
		k.quad(foot - x + z, foot + x + z, foot + x + z + up, foot - x + z + up, low, col)
		k.tri(foot - x + z + up, foot + x + z + up, foot + z + up + Vector3(0, 0.13, 0), col, col, col)
		k.quad(foot + x + z, foot + x - z, foot + x - z + up, foot + x + z + up, low, col)


## A little house shaped like an animal's head, its door the mouth.
func _draw_house(k: TownKit, foot: Vector3, yaw: float, beast: String) -> void:
	var skins := {"fox": [Color("ffb070"), Color("f08848"), Color("fff4e2")], "frog": [Color("a4ecb0"), Color("5cc896"), Color("effff0")], "bear": [Color("eec08c"), Color("cf9560"), Color("fff0d8")]}
	var coat: Color = skins[beast][0]
	var low: Color = skins[beast][1]
	var pale: Color = skins[beast][2]
	var dark := Color("4a3654")
	k.on(foot, yaw, func() -> void:
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3.ZERO, [[1.30, 0.0], [1.32, 0.12], [1.15, 0.16]], Wild.STONE_LOW, 16, Wild.STONE_COL.lightened(0.2))
			k.ball(Vector3(0, 1.10, 0), Vector3(2.5, 2.15, 2.2), coat, low, 16, 11)
			# The muzzle over the doorway, a dark round door in a pale frame.
			k.ball(Vector3(0, 1.16, 0.62), Vector3(1.50, 0.84, 1.10), pale, pale.darkened(0.06), 13, 8)
			k.lathe(Vector3(0, 0.66, 1.18), [[0.0, 0.0], [0.46, 0.02], [0.49, 0.08], [0.57, 0.05], [0.60, -0.45]], Color("c59566"), 14, Color(0, 0, 0, 0), false, Basis(Vector3.RIGHT, PI * 0.5))
			k.lathe(Vector3(0, 0.66, 1.21), [[0.0, 0.0], [0.45, -0.01]], dark, 14, Color(0, 0, 0, 0), true, Basis(Vector3.RIGHT, PI * 0.5))
			for s: float in [-1.0, 1.0]:
				k.ball(Vector3(s * 0.86, 0.98, 0.70), Vector3(0.36, 0.24, 0.16), Color("ff9fb4"), Color("ff9fb4"), 7, 4, Basis(Vector3.UP, s * 0.75))
				if beast == "fox":
					k.lathe(Vector3(s * 0.74, 1.72, 0.0), [[0.46, 0.0], [0.27, 0.46], [0.0, 0.98]], low, 7, coat, false, Basis(Vector3.BACK, -s * 0.24))
					k.lathe(Vector3(s * 0.72, 1.76, 0.20), [[0.27, 0.0], [0.0, 0.70]], pale, 6, pale, false, Basis(Vector3.BACK, -s * 0.24))
					k.ball(Vector3(s * 0.56, 1.58, 0.84), Vector3(0.21, 0.30, 0.12), dark, dark, 8, 5, Basis(Vector3.UP, s * 0.5))
					k.ball(Vector3(s * 0.56 - 0.03, 1.65, 0.91), Vector3.ONE * 0.08, Color.WHITE, Color.WHITE, 5, 3)
				elif beast == "frog":
					k.ball(Vector3(s * 0.66, 2.08, 0.30), Vector3(0.74, 0.74, 0.70), coat, low, 10, 7)
					k.ball(Vector3(s * 0.69, 2.12, 0.50), Vector3(0.52, 0.54, 0.40), Color.WHITE, Color.WHITE, 9, 6)
					k.ball(Vector3(s * 0.69, 2.12, 0.66), Vector3(0.27, 0.34, 0.14), dark, dark, 8, 5)
					k.ball(Vector3(s * 0.69 - 0.05, 2.20, 0.73), Vector3.ONE * 0.09, Color.WHITE, Color.WHITE, 5, 3)
				else:
					k.ball(Vector3(s * 0.88, 1.98, -0.02), Vector3(0.72, 0.72, 0.36), coat, low, 10, 7)
					k.ball(Vector3(s * 0.88, 1.98, 0.13), Vector3(0.44, 0.44, 0.20), Color("ffb8b0"), Color("ffb8b0"), 8, 5)
					k.ball(Vector3(s * 0.50, 1.58, 0.88), Vector3(0.20, 0.25, 0.12), dark, dark, 8, 5, Basis(Vector3.UP, s * 0.5))
					k.ball(Vector3(s * 0.50 - 0.03, 1.64, 0.95), Vector3.ONE * 0.075, Color.WHITE, Color.WHITE, 5, 3)
			k.ball(Vector3(0, 1.45, 1.10), Vector3(0.26, 0.19, 0.18), dark, dark, 8, 5))
		if beast == "fox":
			k.of(TownKit.PAINT, func() -> void: k.tube([Vector3(1.0, 0.30, -0.7), Vector3(1.55, 0.45, -0.5), Vector3(1.75, 0.95, -0.35), Vector3(1.60, 1.40, -0.3)], [0.18, 0.32, 0.30, 0.04], low, 8, pale))
		# A lamp on a small post by the door.
		k.of(TownKit.PAINT, func() -> void: k.tube([Vector3(1.25, 0, 1.15), Vector3(1.32, 1.1, 1.18), Vector3(1.12, 1.45, 1.22)], [0.06, 0.045, 0.03], Color("c59566"), 5))
		k.of(TownKit.MAGIC, func() -> void: k.ball(Vector3(1.10, 1.26, 1.22), Vector3(0.24, 0.28, 0.24), TownKit.WARM_LIGHT.lightened(0.2), TownKit.WARM_LIGHT, 7, 4)))


## The arch over the gate: two bent stems under a cloud of blossom, a golden paw on it.
func _draw_arch(k: TownKit) -> void:
	k.on(Vector3(HALF.x, 0, 0), PI * 0.5, func() -> void:
		var w := GATE_HALF + 0.35
		var line := []
		var rad := []
		for i in 11:
			var a := PI * i / 10.0
			line.append(Vector3(cos(a) * w, 1.75 + sin(a) * 1.45 if i > 0 and i < 10 else 0.0, 0))
			rad.append(0.15)
		k.of(TownKit.PAINT, func() -> void: k.tube(line, rad, Color("c59566"), 7, Color("e0b888")))
		for i in 9:
			var a := PI * (i + 1) / 10.0
			var p := Vector3(cos(a) * (w + 0.05), 1.75 + sin(a) * 1.52, 0)
			k.foliage(p, Vector3(1.0, 0.78, 0.86), Color("ffd6e8"), Color("f59cc8"), 4.2, i, 7, 5)
			k.flower(p + Vector3(cos(a) * 0.1, 0.15, 0.38), 0.18, [Color("ffffff"), Color("ffe08a"), Color("ff9fd0")][i % 3], Color("ffe27a"), Basis(Vector3.RIGHT, 1.2))
		for s: float in [-1.0, 1.0]:
			k.foliage(Vector3(s * (w + 0.1), 0.42, 0), Vector3(0.95, 0.9, 0.9), Color("9be88a"), Color("4aa870"), 3.0, s, 7, 5)
			k.wisteria(Vector3(s * (w - 0.25), 2.55, 0.1), Vector3(s * (w - 0.8), 2.95, 0.1), 0.8, Color("ffb4da"), Color("fff0f8"), 2)
			k.lantern(Vector3(s * (w + 0.55), 2.55, 0.25), TownKit.WARM_LIGHT, 0.95)
		k.of(TownKit.GOLD, func() -> void:
			k.ball(Vector3(0, 3.62, 0.12), Vector3(0.52, 0.44, 0.24), TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 9, 6)
			for i in 4:
				var a := PI * (0.18 + 0.213 * i)
				k.ball(Vector3(cos(a) * 0.42, 3.66 + sin(a) * 0.38, 0.12), Vector3(0.19, 0.24, 0.18), TownKit.TRIM_GOLD, Color(0, 0, 0, 0), 7, 5)))


## The trough and the water bowl by the south fence, hay, and what pets play with.
func _draw_things(k: TownKit) -> void:
	k.on(Vector3(-4.4, 0, HALF.y - 0.65), 0.0, func() -> void:
		k.block(Vector3(0, 0.30, 0), Vector3(2.4, 0.36, 0.72), Color("c59566"), TownKit.WOOD, 1.08)
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-0.85, 0.85]:
				k.box(Vector3(s, 0.10, 0), Vector3(0.18, 0.24, 0.8), Color("8a5f42"))
			for i in 17:
				k.ball(Vector3(-1.05 + 0.13 * i, 0.48 + 0.05 * Wild.dice(i, 1.0), 0.20 * sin(i * 2.4)), Vector3.ONE * 0.24, [Color("ffb45a"), Color("ff7f8f"), Color("9be07a"), Color("ffe08a")][i % 4], Color(0, 0, 0, 0), 5, 3)))
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3(-1.9, 0.05, HALF.y - 0.75), [[0.42, 0.0], [0.58, 0.28], [0.50, 0.32], [0.44, 0.22]], Color("ff9fb8"), 13, Color("ffd6e2"))
		k.lathe(Vector3(-1.9, 0.27, HALF.y - 0.75), [[0.47, 0.0], [0.0, 0.01]], Color("8fe0ff"), 12, Color("d8f8ff"))
		# A striped ball, a ring on a stand, a bone, blocks.
		for i in 6:
			k.on(Vector3(2.0, 0.42, HALF.y - 0.9), TAU * i / 6.0, func() -> void:
				var col: Color = [Color("ff7f8f"), Color("fff6e4"), Color("6fc4f4"), Color("fff6e4"), Color("ffd05a"), Color("fff6e4")][i]
				for j in 5:
					var a := PI * j / 5.0
					var b := PI * (j + 1) / 5.0
					var spot := func(up: float, s: float) -> Vector3: return Vector3(sin(up) * sin(s * PI / 6.0), cos(up), sin(up) * cos(s * PI / 6.0)) * 0.42
					k.quad(spot.call(a, -1.0), spot.call(a, 1.0), spot.call(b, 1.0), spot.call(b, -1.0), col))
		var hoop := []
		var thick := []
		for i in 15:
			hoop.append(Vector3(5.0, 1.0 + sin(TAU * i / 14.0) * 0.62, 3.9 + cos(TAU * i / 14.0) * 0.62))
			thick.append(0.075)
		k.tube(hoop, thick, Color("ffb45a"), 6)
		for i in 5:
			k.tube([hoop[i * 3 - 1 if i > 0 else 0], hoop[i * 3]] if i > 0 else [hoop[0], hoop[1]], [0.085, 0.085], Color("ff7f8f"), 6)
		k.post(Vector3(5.0, 0.05, 3.9), Vector3(5.0, 0.42, 3.9), 0.10, 0.07, Color("c59566"), 6)
		k.lathe(Vector3(5.0, 0.05, 3.9), [[0.45, 0.0], [0.36, 0.10], [0.0, 0.12]], Color("c59566"), 9)
		k.post(Vector3(0.35, 0.16, 4.5), Vector3(0.95, 0.16, 4.3), 0.08, 0.08, Color("fffaf0"), 6)
		for e: Vector3 in [Vector3(0.30, 0.16, 4.42), Vector3(0.34, 0.16, 4.60), Vector3(1.00, 0.16, 4.38), Vector3(0.95, 0.16, 4.20)]:
			k.ball(e, Vector3.ONE * 0.24, Color("fffaf0"), Color(0, 0, 0, 0), 6, 4))
	k.foliage(Vector3(-6.6, 0.35, -2.2), Vector3(1.3, 0.9, 1.3), Color("ffe79a"), Color("e0b04a"), 5.0, 0.0, 9, 5)
	k.flowers(Vector3(6.6, 0.05, -2.4), 0.6, [Color("ff9fcf"), Color("ffffff"), Color("ffe27a")], 7, 0.5, 4)
	k.flowers(Vector3(-2.7, 0.05, -4.6), 0.5, [Color("8fd0ff"), Color("ffffff")], 5, 0.6, 2)
	k.flowers(Vector3(2.1, 0.05, -4.6), 0.5, [Color("ffb45a"), Color("ffffff")], 5, 0.6, 7)


func _wall(from: Vector3, to: Vector3) -> void:
	var length := from.distance_to(to)
	if length < 0.05:
		return
	var yaw := atan2(to.x - from.x, to.z - from.z)
	JapanKit.collider(self, (from + to) * 0.5 + Vector3(0, 0.6, 0), Vector3(0.3, 1.2, length), yaw)


func _spawn_pets() -> void:
	for i in PEN_PETS:
		var id: String = KINDS[i % KINDS.size()]
		var data := PetData.get_pet(id)
		var body := Node3D.new()
		body.name = "PenPet_%s_%d" % [id, i]
		add_child(body)
		body.position = _random_spot()
		body.rotation.y = _rng.randf() * TAU
		var visual := MonsterVisual.new()
		body.add_child(visual)
		var skin: Texture2D = load(String(data.skin)) as Texture2D if String(data.get("skin", "")) != "" else null
		visual.setup(String(data.model), float(data.height) * SIZE, 0.0, data.tint, skin)
		visual.add_to_group("anim_lod")
		for mi in visual.find_children("*", "MeshInstance3D", true, false):
			(mi as GeometryInstance3D).visibility_range_end = VIEW_RANGE
			(mi as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var shadow := MeshKit.blob_shadow(body, 0.42)
		shadow.visibility_range_end = VIEW_RANGE
		critters.append({"id": id, "body": body, "visual": visual, "goal": body.position, "wait": _rng.randf_range(0.2, 3.0)})


## A spot in the yard, clear of the fence, the houses and the trough.
func _random_spot() -> Vector3:
	return Vector3(_rng.randf_range(YARD.position.x, YARD.end.x), 0.05, _rng.randf_range(YARD.position.y, YARD.end.y))


func _process(delta: float) -> void:
	for c in critters:
		var body: Node3D = c.body
		var visual: MonsterVisual = c.visual
		if float(c.wait) > 0.0:
			c.wait = float(c.wait) - delta
			visual.play("idle")
			if float(c.wait) <= 0.0:
				c.goal = _random_spot()
			continue
		var to: Vector3 = c.goal - body.position
		to.y = 0.0
		if to.length() < 0.15:
			c.wait = _rng.randf_range(1.5, 5.0)
			continue
		body.position += to.normalized() * minf(to.length(), WALK_SPEED * delta)
		body.rotation.y = lerp_angle(body.rotation.y, atan2(to.x, to.z), 1.0 - exp(-8.0 * delta))
		visual.play("walk", 0.8)


## How many of the pen's pets are of kind [param id] (tests).
func count_of(id: String) -> int:
	return critters.filter(func(c): return String(c.id) == id).size()
