extends RefCounted
## The Mage's two greatest shows after their wind-ups, painted: Armageddon's sky, falling skull of fire and ten
## fragments, and the Judgment Ray's golden column. ArmageddonSequence (through MeteorArt for its two essential
## bodies) and JudgmentRaySequence (through JudgmentRayArt) own every clock and hit; these only draw their beats,
## on roots that belong to the sequence and go with it.
const G := preload("res://combat/skill_art/_mage_kit.gd")
const P := G.P
const A := G.A
const K := G.K
## The burning clouds of the end, and the ash its landing throws up.
const DOOM := [Color("2e0a14"), Color("5c1420"), Color("a02a22"), Color("f07028"), Color("ffe08a")]
const ASH := [Color("2c1614"), Color("4a2a26"), Color("7a4636"), Color("c87c4c"), Color("ffd890")]
## How far behind the area the gate of hellfire stands (from the camera), and how high.
const GATE_BACK := 21.0
const GATE_HIGH := 5.4


static func _open(parent: Node3D, id: String, at: Vector3, seconds: float, part: String) -> Array:
	var c := A.cast(parent, {"id": id}, at, 0.0, null, false)
	return [c, c.root(at, seconds, part, at + Vector3.BACK)]


# ---------------------------------------------------------------------------
# Armageddon
# ---------------------------------------------------------------------------
## Where the meteor and its fragments come out of the sky, from the centre of [param root].
static func gate(root: Node3D) -> Vector3:
	var camera := root.get_viewport().get_camera_3d() if root.is_inside_tree() else null
	var away := Vector3(-0.5, 0, -0.85)
	if camera:
		var d := A.flat(root.global_position - camera.global_position)
		if d.length_squared() > 0.01:
			away = d.normalized()
	return away * GATE_BACK + Vector3.UP * GATE_HIGH


## The sky of the end over [param seconds]: a gate of hellfire stands open behind the field under a bank of
## burning clouds, small stars of fire cross it, and the ground counts down to the landing at [param land].
static func doom_sky(parent: Node3D, center: Vector3, radius: float, land: float, seconds: float) -> void:
	var made := _open(parent, "armageddon", center, seconds, "Sky")
	var c: A.Cast = made[0]
	var r: K = made[1]
	if not r:
		return
	var from := r.global_basis.inverse() * gate(r)
	var away := A.flat(from).normalized()
	var side := away.cross(Vector3.UP)
	var yaw := atan2(-away.x, -away.z)
	P.card(r, G.rune(G.FIRE, 9, 4, 0.05, 0.5), from + away * 1.5, 4.9, 0.0, seconds, {"roll": -0.5}, {"grow": 0.45, "from": 0.05, "fout": 0.6, "priority": -3}, Vector3(PI / 2, yaw, 0))
	P.card(r, P.ring(G.FIRE, 0.05, 18, 0.16, 0.2, false), from + away * 1.7, 6.3, 0.08, seconds - 0.08, {"roll": 0.35}, {"grow": 0.5, "from": 0.05, "fout": 0.6, "priority": -4}, Vector3(PI / 2, yaw, 0))
	var xf := []
	var data := []
	var n := c.n(6, 11, 17)
	for i in n:
		var t := float(i) / float(n - 1) * 2.0 - 1.0
		var s := K.rand(float(i) * 2.3)
		xf.append(K.card(from + side * t * 19.0 + away * (2.5 + 2.0 * s) + Vector3.UP * (3.0 - 3.6 * absf(t) + 1.6 * s), 3.4 + 1.6 * K.rand(float(i) * 4.1)))
		data.append(Color(0.3 * absf(t), s, 0, 0))
	P.many(r, P.puff(DOOM), xf, data, 0.0, seconds - 0.4, {"face": 2, "pop": 0.35, "shrink": 0.08, "scatter": 0.25, "sway": 0.8}, {"priority": -2})
	# Far stars of fire crossing the sky behind the field; none of them comes down on it.
	xf = []
	data = []
	n = c.n(0, 7, 12)
	for i in n:
		var s := float(i) * 1.9
		xf.append(K.card(from + side * (K.rand(s) * 30.0 - 11.0) + Vector3.UP * (2.0 + 2.5 * K.rand(s + 2.0)), 1.6 + 1.6 * K.rand(s + 3.0), side * -1.0 + Vector3.DOWN * 0.55))
		data.append(Color((seconds - 1.4) * float(i) / float(maxi(n, 1)), K.rand(s + 4.0), 0, 0))
	P.many(r, P.comet(G.FIRE), xf, data, 0.1, 0.8, {"face": 2, "align": true, "burst": 13.0, "brake": 0.7, "pop": 0.08, "shrink": 0.4}, {"priority": -1})
	# The countdown on the ground: a second ring closes on the edge as the meteor lands.
	P.card(r, P.ring(G.FIRE, 0.06, 0, 0.0, 0.0, false), Vector3.UP * 0.06, radius * 0.98, 0.0, land, {}, {"scale_curve": [0.0, 0.05, land, 1.0], "fout": 0.02, "priority": -1})
	P.card(r, G.rune(G.FIRE, 9, 4), Vector3.UP * 0.05, radius * 0.55, 0.0, land, {}, {"grow": land * 0.5, "from": 0.2, "spin": Vector3(0, 1.4, 0), "fout": 0.05, "priority": -1})


## The dress of the falling giant on its own [param body] (MeteorArt moves it): a mane of fire behind it and
## the burning skull on its face.
static func doom_body(body: Node3D, way: Vector3, size: float, seconds: float) -> void:
	_pin(body, P.comet(G.FIRE), {}, Vector3.UP * size * 0.2, Vector3(size * 5.0, size * 6.0, size * 5.0), A.along(way), seconds, 0)
	_pin(body, G.skull(G.FIRE), {"face": 2, "near": size * 1.3}, Vector3.ZERO, Vector3.ONE * size * 0.9, Vector3.ZERO, seconds, 2)


## One painted piece fixed to a moving body.
static func _pin(body: Node3D, mesh: Mesh, params: Dictionary, at: Vector3, size: Vector3, angles: Vector3, seconds: float, priority: int) -> void:
	if not VfxBudget.can_decorate():
		return
	var node := MeshInstance3D.new()
	node.mesh = mesh
	var mat := K.material(P.PAINT, params.merged({"life": seconds + 1.0}))
	mat.render_priority = priority
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 18.0
	VfxBudget.track_decoration(node)
	body.add_child(node)
	node.position = at
	node.rotation = angles
	node.scale = size


## A landing: the giant itself ([param giant]) or a fragment; [param last]: the one that ends it all.
static func doom_strike(parent: Node3D, at: Vector3, radius: float, giant: bool, last := false, burn := 1.2) -> void:
	var made := _open(parent, "armageddon", at, burn if giant else 0.9, "Doom")
	var c: A.Cast = made[0]
	var r: K = made[1]
	if not r:
		return
	if giant:
		_doom_crater(c, r, radius, burn)
		return
	var big := 1.45 if last else 1.0
	P.card(r, P.hit_star(G.FIRE, 11), Vector3(0, 1.0, 0), 2.3 * big, 0.0, 0.28, {"face": 2, "pop": 0.06, "shrink": 0.5, "life": 0.28, "near": 0.5}, {"priority": 3, "fout": 0.04})
	P.shock(r, Vector3.ZERO, radius, G.FIRE, 0.0, 0.5, 0.07, 18, 0.16, 0.14)
	_tower(r, Vector3.ZERO, Vector3(2.4, 3.6, 2.4) * big, 0.0, 0.6)
	P.fires(r, P.circle(c.n(3, 6, 9), radius * 0.55, 0.0, at.x), A.delays(9, 0.06), 1.3 * big, G.FIRE, 0.03, 0.6)
	P.dust(r, Vector3.ZERO, radius * 0.3, c.n(0, 4, 6), ASH, 0.05, 0.6 * big, 0.7, 4.5)
	if c.has(1):
		_rubble(r, 0.75 * big)
	if last:
		G.spirits(r, Vector3.UP * 0.8, c.n(5, 8, 12), G.FIRE, 0.0, 1.5, radius * 0.7, 0.7)


static func _doom_crater(c: A.Cast, r: K, radius: float, burn: float) -> void:
	P.card(r, P.hit_star(G.FIRE, 15), Vector3(0, 1.4, 0), 4.7, 0.0, 0.34, {"face": 2, "pop": 0.07, "shrink": 0.5, "life": 0.34, "near": 0.6}, {"priority": 3, "fout": 0.04})
	P.shock(r, Vector3.ZERO, radius, G.FIRE, 0.0, 0.85, 0.06, 28, 0.13, 0.14)
	P.shock(r, Vector3.UP * 0.02, radius * 0.72, DOOM, 0.12, 0.75, 0.06, 20, 0.14, -0.14)
	# The ground stays split and glowing for as long as the sky keeps falling.
	P.card(r, P.cracks(G.FIRE, 13, 4, 0.07), Vector3.UP * 0.045, radius * 0.94, 0.0, burn, {}, {"grow": 0.12, "from": 0.3, "fout": 0.6, "priority": -2})
	# The tower of fire behind the struck, its cap of ash and embers rolling out above.
	_tower(r, r.toward_camera() * -1.0, Vector3(6.0, 8.0, 6.0), 0.02, 1.1)
	# Open towards the player, where his hero stands.
	P.fires(r, P.halo(r, c.n(6, 11, 17), radius * 0.66, 0.6), A.delays(17, 0.08), 1.7, G.FIRE, 0.05, 1.0)
	P.fires(r, P.circle(c.n(4, 6, 8), radius * 0.32, 0.0, 0.3), A.delays(8, 0.05), 2.4, G.FIRE, 0.0, 0.85)
	var xf := []
	var data := []
	var n := c.n(4, 8, 12)
	for i in n:
		var a := TAU * float(i) / float(n)
		var out := Vector3(sin(a), 0.28, cos(a)).normalized()
		xf.append(K.card(r.toward_camera() * -1.5 + Vector3.UP * 5.4 + out * 0.9, 1.7 + 0.7 * K.rand(float(i) * 1.7), out))
		data.append(Color(0.1 + 0.08 * K.rand(float(i)), K.rand(float(i) * 2.9), 0, 0))
	P.many(r, P.puff(ASH), xf, data, 0.05, 1.5, {"face": 2, "burst": 7.0, "brake": 2.4, "pop": 0.2, "shrink": 0.5, "scatter": 0.3, "drift": Vector3(0, 0.9, 0)}, {"priority": 0})
	P.dust(r, Vector3.ZERO, radius * 0.45, c.n(0, 9, 14), ASH, 0.08, 1.0, 1.0, 7.0)
	_rubble(r, 1.6)


static func _tower(r: K, at: Vector3, size: Vector3, start: float, seconds: float) -> void:
	P.card(r, P.flame(G.FIRE), at, size, start, seconds, {"face": 1, "lick": 0.1, "near": -1.2}, {"scale_curve": [0.0, 0.2, 0.1, 1.12, 0.2, 1.0, seconds * 0.6, 0.95, seconds, 0.25], "fout": 0.06, "priority": 0})


static func _rubble(r: K, size: float) -> void:
	r.add(P.debris("m_doom", "rock", 20, 0.3, 1.8, 4.5, 9.0, [Color("6a3a2c"), Color("9a5a40"), Color("ff8a1e")], 0.42, 9), P.BITS, {"life": 0.95, "gravity": 15.0, "piece": 0.4, "floor_y": 0.05, "shrink": 0.75, "spin": 7.0}, Vector3.ZERO, Vector3.ONE * size, Vector3.ZERO, 0.0, 1.0, {"fin": 0.01})


## The next fragment on its way: its mark at its true radius for [param seconds], then the burning rock down
## the sky from the gate's side, landing as they end.
static func doom_fragment(parent: Node3D, at: Vector3, radius: float, seconds: float, last := false) -> void:
	if seconds < 0.05:
		return
	var r: K = _open(parent, "armageddon", at, seconds + 0.03, "Fragment")[1]
	if not r:
		return
	var from := r.global_basis.inverse() * ((A.flat(gate(r)) * 0.42 + Vector3.UP * 10.5))
	P.card(r, P.zone(G.FIRE, 14), Vector3.UP * 0.07, radius, 0.0, seconds, {}, {"grow": 0.12, "from": 0.5, "fin": 0.05, "fout": 0.02, "priority": -1})
	G.fall(r, Vector3.ZERO, 1.7 if last else 1.15, seconds, minf(0.44, seconds), from)


# ---------------------------------------------------------------------------
# Judgment Ray
# ---------------------------------------------------------------------------
## The column of judgement, 1 wide and 1 high on the origin: inked and fluted, banded with jewelled collars,
## its foot flaring where it strikes. Turned to the camera (face 1).
static func column() -> Mesh:
	return P.keep("m_verdict", func() -> Mesh:
		var c := G.HOLY
		var k := P.Ink.new()
		for layer in [[1.0, c[0]], [0.92, c[1]], [0.8, c[2]], [0.56, c[3]], [0.34, c[4]]]:
			var a := PackedVector3Array()
			var b := PackedVector3Array()
			for i in 49:
				var t := pow(float(i) / 48.0, 1.8)
				var hw := 0.5 * float(layer[0]) * (1.0 + 0.75 * exp(-t * 34.0))
				a.append(Vector3(hw, t, 0))
				b.append(Vector3(-hw, t, 0))
			k.band(a, b, layer[1], layer[1])
		for s in [-1.0, 1.0]:
			k.fill(G._ccw(P.pts([s * 0.33, 0.07, s * 0.355, 0.07, s * 0.355, 1.0, s * 0.33, 1.0])), c[1])
		# Collars, widest over the foe; one unit of height is about seven of width.
		for y in [0.3, 0.46, 0.62, 0.8]:
			k.inked(P.pts([-0.6, y - 0.008, 0.6, y - 0.008, 0.64, y + 0.012, -0.64, y + 0.012]), c[0], 0.006, c[2])
			for layer in [[1.0, c[0]], [0.72, c[4]]]:
				var g: float = layer[0]
				k.fill(P.pts([0.0, y - 0.034 * g, 0.2 * g, y, 0.0, y + 0.034 * g, -0.2 * g, y]), layer[1])
		return k.done())


## A shard of holy glass standing on the origin, 1 tall.
static func shard() -> Mesh:
	return P.solid("m_verdict_shard", func() -> Variant:
		var p := P.MK.Part.new()
		p.ink(Color("e8a01c"), 0.45)
		p.tube(Vector3(0, -0.1, 0), Vector3(0, 0.42, 0), 0.07, 0.15, 5, 1.0, false)
		p.ink(Color("ffd860"), 0.6)
		p.tube(Vector3(0, 0.42, 0), Vector3(0, 0.62, 0), 0.15, 0.12, 5, 1.0, false)
		p.ink(Color("fff6c8"), 0.8, 0.2)
		p.tube(Vector3(0, 0.62, 0), Vector3(0, 1.0, 0), 0.12, 0.0, 5, 1.0, false)
		return p)


## Power running in on the marked foe until the ray comes; rides on [param art], which follows him.
static func verdict_gather(art: Node3D, seconds: float) -> void:
	var made := _open(art, "judgment_ray", art.global_position, seconds, "Gather")
	var c: A.Cast = made[0]
	if made[1]:
		P.gather(made[1], Vector3.UP * 4.2, 2.6, G.HOLY, 0.0, seconds, c.n(4, 9, 14), 0.34)


## The ray lands on [param at]: the star, the split ground, and shards of holy glass thrown up round the foe.
static func verdict_strike(parent: Node3D, at: Vector3) -> void:
	var made := _open(parent, "judgment_ray", at, 1.2, "Verdict")
	var c: A.Cast = made[0]
	var r: K = made[1]
	if not r:
		return
	P.hit(r, Vector3.UP * 1.0, 1.9, G.HOLY, 0.0, c.n(4, 8, 13))
	P.shock(r, Vector3.ZERO, 3.4, G.HOLY, 0.0, 0.55, 0.06, 16, 0.18, 0.0)
	P.card(r, P.cracks(G.HOLY, 9, 3), Vector3.UP * 0.05, 2.6, 0.0, 1.1, {}, {"grow": 0.06, "from": 0.4, "fout": 0.4, "priority": -1})
	var xf := []
	var data := []
	var n := c.n(5, 8, 11)
	for i in n:
		var a := TAU * (float(i) + 0.3 * K.rand(float(i))) / float(n)
		var out := Vector3(sin(a), 0, cos(a))
		var tall := 1.15 * (0.7 + 0.6 * K.rand(float(i) * 2.7))
		xf.append(Transform3D(Basis(Vector3.UP.cross(out).normalized(), 0.42) * Basis.from_scale(Vector3(1.25, 1.0, 1.25) * tall), out * 1.75))
		data.append(Color(0.03 * float(i % 3), 0, 0, 0))
	P.things(r, shard(), xf, data, 0.0, 1.1, {"motion": 2, "hold": 0.7, "shadow": Color("c07a1c"), "glow": Color("fffbe0"), "rim": 0.6})
	if c.has(0):
		r.add(P.debris("m_verdict", "shard", 18, 0.3, 1.2, 3.6, 8.0, [Color("ffd048"), Color("fff0a4"), Color("dc9a1c")], 0.34, 4), P.BITS, {"life": 0.9, "gravity": 13.0, "piece": 0.34, "floor_y": 0.05, "shrink": 0.7, "spin": 9.0}, Vector3.UP * 0.4, Vector3.ONE, Vector3.ZERO, 0.0, 0.95, {"fin": 0.01})
