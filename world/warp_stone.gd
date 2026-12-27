class_name WarpStone
extends Npc
## A warp crystal: a cluster of sky-blue and violet shards floating over a round marble dais,
## held by four golden claws, two rune rings turning about it. Talking to it opens the warp
## list: back to the town or straight to any field the hero's level allows.

const SKY := Color("6fd8ff")
const VIOLET := Color("b48cff")

var _crystal: Node3D
var _rings: Array[Node3D] = []
var _t := 0.0


func setup(p_role: String, p_name: String, _p_class: StringName, p_title := "", _p_model := "", _p_look := {}) -> void:
	role = p_role
	display_name = p_name
	add_child(_piece(_dais, "Dais"))
	_crystal = _piece(_heart, "Heart")
	_crystal.position = Vector3(0, 2.4, 0)
	add_child(_crystal)
	for i in 2:
		var ring := _piece(_hoop.bind(1.02 - 0.22 * i, i), "Ring%d" % i)
		ring.position = Vector3(0, 2.4, 0)
		ring.rotation_degrees = Vector3(18 - 40 * i, 0, 14 + 20 * i)
		add_child(ring)
		_rings.append(ring)
	if GameSettings.quality >= 2:
		var light := OmniLight3D.new()
		light.light_color = SKY
		light.light_energy = 0.18
		light.omni_range = 3.8
		light.position = Vector3(0, 2.3, 0)
		add_child(light)
	for entry in [[p_name, 4.5, 54, Color("d8f6ff")], [p_title, 3.95, 38, Color("9fd8ff")]]:
		if String(entry[0]) == "":
			continue
		var label := Label3D.new()
		label.text = String(entry[0])
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.pixel_size = 0.0052
		label.font_size = int(entry[2]) - 8
		label.outline_size = 9
		label.modulate = entry[3]
		label.position = Vector3(0, float(entry[1]), 0)
		label.visibility_range_begin = 3.5
		label.visibility_range_end = 22.0
		label.no_depth_test = false
		add_child(label)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 1.2
	cyl.height = 1.6
	shape.shape = cyl
	shape.position = Vector3(0, 0.8, 0)
	body.add_child(shape)
	add_child(body)


static func _piece(draw: Callable, piece_name: String) -> MeshInstance3D:
	var k := TownKit.new()
	draw.call(k)
	var mi := MeshInstance3D.new()
	mi.name = piece_name
	mi.mesh = k.mesh()
	return mi


static func _dais(k: TownKit) -> void:
	k.tower(Vector3.ZERO, [[1.34, 0.0], [1.34, 0.14], [1.24, 0.2], [1.08, 0.2], [1.08, 0.4], [1.0, 0.46], [0.86, 0.46], [0.86, 0.58], [0.0, 0.58]], TownKit.MARBLE, TownKit.PAINT, 16, Color("e2daf0"))
	for ring in [[1.29, 0.2, 0.045], [1.04, 0.46, 0.04]]:
		k.tube(_circle(ring[0], ring[1], 24), _even(ring[2], 25), TownKit.TRIM_GOLD, 5)
	k.of(TownKit.MAGIC, func() -> void:
		k.tube(_circle(0.72, 0.6, 24), _even(0.045, 25), SKY, 4)
		for i in 8:
			var a := TAU * i / 8.0
			k.box(Vector3(cos(a) * 1.16, 0.31, sin(a) * 1.16), Vector3(0.05, 0.1, 0.16), VIOLET if i % 2 else SKY, Basis(Vector3.UP, -a)))
	# Golden claws curving up round the crystal, a small crystal in each tip.
	for i in 4:
		var a := TAU * i / 4.0 + PI * 0.25
		var out := Vector3(cos(a), 0, sin(a))
		k.tube([out * 0.92 + Vector3(0, 0.4, 0), out * 1.16 + Vector3(0, 0.95, 0), out * 1.12 + Vector3(0, 1.5, 0), out * 0.86 + Vector3(0, 1.98, 0)], [0.13, 0.1, 0.075, 0.04], TownKit.TRIM_GOLD, 7)
		k.ball(out * 0.98 + Vector3(0, 0.55, 0), Vector3.ONE * 0.34, TownKit.TRIM_GOLD)
		k.shard(out * 0.84 + Vector3(0, 2.16, 0), 0.085, 0.36, VIOLET if i % 2 else SKY)


static func _heart(k: TownKit) -> void:
	k.shard(Vector3(0, 0.05, 0), 0.34, 1.7, SKY)
	for i in 5:
		var a := TAU * i / 5.0
		var lean := Basis(Vector3(sin(a), 0, -cos(a)), -0.42)
		k.shard(Vector3(cos(a) * 0.3, -0.18 + 0.12 * (i % 2), sin(a) * 0.3), 0.15, 0.82, VIOLET if i % 2 else Color("8fe6ff"), lean)


static func _hoop(k: TownKit, r: float, i: int) -> void:
	k.tube(_circle(r, 0.0, 30), _even(0.045, 31), TownKit.TRIM_GOLD, 5)
	k.of(TownKit.MAGIC, func() -> void:
		for n in 6:
			var a := TAU * n / 6.0
			k.ball(Vector3(cos(a) * r, 0, sin(a) * r), Vector3.ONE * 0.13, VIOLET if i else SKY, Color(0, 0, 0, 0), 6, 4))


static func _even(thick: float, n: int) -> Array:
	var out := []
	out.resize(n)
	out.fill(thick)
	return out


static func _circle(r: float, y: float, n: int) -> Array:
	var out := []
	for i in n + 1:
		out.append(Vector3(cos(TAU * i / n) * r, y, sin(TAU * i / n) * r))
	return out


func _process(delta: float) -> void:
	_t += delta
	if _crystal:
		_crystal.rotation.y += delta * 1.2
		_crystal.position.y = 2.4 + sin(_t * 1.6) * 0.15
	for i in _rings.size():
		_rings[i].rotate_y(delta * (0.7 if i == 0 else -1.0))


func face(_point: Vector3) -> void:
	pass
