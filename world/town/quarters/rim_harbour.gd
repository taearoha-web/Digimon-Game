extends RefCounted
## ท่าเรือเหาะ: a quay of planks and brass at the edge of the town, where the clouds begin; the
## control tower with its glass room, the crane, the ticket kiosk, and over the clouds the
## great airship in cream, sky blue and gold.

const Kit := preload("res://world/town/quarters/rim_kit.gd")
const IVORY := TownKit.IVORY
const GOLD_TRIM := TownKit.TRIM_GOLD
const DECK := Color("dcae7c")
const HULL := Color("c98a58")
const BEAM := Color("c08a5a")


static func build(t: TownBuild) -> void:
	var c := TownPlan.HARBOUR
	var yaw := Kit.inward(c)
	t.piece("HarbourClouds", c, yaw, _clouds, {"view": 150.0, "shadow": false})
	t.piece("HarbourQuay", c, yaw, _quay, {"view": 80.0})
	t.piece("HarbourGate", Kit.spot(c, yaw, 0, -9.2), yaw, _gate, {"open": true, "view": 95.0})
	t.piece("ControlTower", Kit.spot(c, yaw, -10.6, -9.0), yaw + 0.35, _tower, {"view": 170.0})
	t.piece("HarbourCrane", Kit.spot(c, yaw, 10.2, -10.0), yaw, _crane, {"view": 95.0})
	t.piece("TicketKiosk", Kit.spot(c, yaw, 12.6, -0.6), yaw - 1.0, _kiosk, {"view": 80.0})
	await t.pace()
	t.piece("Airship", Kit.spot(c, yaw, -1.0, -22.5, 1.8), yaw - 0.12, _airship, {"view": TownBuild.SKYLINE})
	await t.pace()
	t.piece("SkyBalloon", Kit.spot(c, yaw, -17.0, -29.0, 6.0), yaw, _balloon, {"view": TownBuild.SKYLINE, "shadow": false})
	t.sign("ท่าเรือเหาะ", Kit.spot(c, yaw, 0, -9.0, 5.55), yaw, 1.35)
	t.sign("ตั๋วเรือเหาะ", Kit.spot(Kit.spot(c, yaw, 12.6, -0.6), yaw - 1.0, 0, 1.2, 0.66), yaw - 1.0, 0.62)
	t.solid_round(Kit.spot(c, yaw, -10.6, -9.0), 2.5)
	t.solid(Kit.spot(c, yaw, 10.2, -10.0), Vector3(2.8, 4.0, 2.8), yaw)
	t.solid(Kit.spot(c, yaw, 12.6, -0.6), Vector3(3.2, 3.0, 2.4), yaw - 1.0)
	t.solid(Kit.spot(c, yaw, 3.8, -17.0), Vector3(6.4, 4.0, 1.7), yaw)
	for x: float in [-4.7, 4.7]:
		t.solid_round(Kit.spot(c, yaw, x, -9.2), 0.45)
	t.solid(Kit.spot(c, yaw, -11.6, 0.4), Vector3(3.0, 1.4, 1.8), yaw + 0.5)
	for r in [Vector3(0, -14, 12), Vector3(0, -26, 20), Vector3(12, -2, 4), Vector3(-12, -4, 6)]:
		var p := Kit.spot(c, yaw, r.x, r.y)
		t.keep(p.x, p.z, r.z)


static func life(t: TownBuild) -> void:
	var ship := t.root.get_node_or_null("Airship") as Node3D
	if ship != null:
		var turn := Kit.inward(TownPlan.HARBOUR) - 0.12
		var screw := t.piece("Propeller", Vector3(6.75, 1.25, 0).rotated(Vector3.UP, turn), 0.0, _propeller, {"parent": ship, "view": 110.0, "shadow": false})
		screw.basis = Basis(Vector3.UP, turn)
		var spin := screw.create_tween().set_loops()
		spin.tween_method(func(a: float) -> void: screw.basis = Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, a), 0.0, TAU, 3.2)
		_bob(ship, 0.45, 4.2)
	var far := t.root.get_node_or_null("SkyBalloon") as Node3D
	if far != null:
		_bob(far, 0.9, 6.5)


## Rises and sinks for ever by `metres`.
static func _bob(node: Node3D, metres: float, seconds: float) -> void:
	var y := node.position.y
	var tween := node.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node, "position:y", y + metres, seconds)
	tween.tween_property(node, "position:y", y, seconds)


# --- The ships --------------------------------------------------------------------------------

## Half the airship's envelope at `u` (0 the nose, 1 the tail): [x, radius].
static func _envelope(u: float) -> Vector2:
	var x := -11.5 * cos(PI * u)
	return Vector2(x, 4.3 * pow(sin(PI * u), 0.72) * (1.0 - 0.30 * pow(u, 3.0)))


## The place on the envelope's skin at (x, y) from its middle, on the side of +z.
static func _on_skin(x: float, y: float, lift := 0.05) -> Vector3:
	var u := acos(clampf(-x / 11.5, -1.0, 1.0)) / PI
	var r := _envelope(u).y
	return Vector3(x, y, sqrt(maxf(0.0, r * r - y * y)) + lift)


## The great airship, its keel at y 0, its bow toward -x, its side to the town.
static func _airship(k: TownKit) -> void:
	var up := Vector3(0, 9.1, 0)
	var gores := 16
	var cream := Color("fff3d6")
	# The envelope: gores of cream and sky blue, puffed between gold ribs.
	for g in gores:
		var rings := []
		for r in 15:
			var at := _envelope(r / 14.0)
			var ring := []
			for i in 3:
				var a := TAU * (g + i * 0.5) / gores + PI / gores
				var rad := at.y * (1.035 if i == 1 else 1.0)
				ring.append(up + Vector3(at.x, sin(a) * rad, cos(a) * rad))
			rings.append(ring)
		var col := cream if g % 2 == 0 else (Kit.SKY_BLUE if g % 4 == 1 else Kit.SKY_DEEP.lightened(0.12))
		var mid := TAU * (g + 0.5) / gores + PI / gores
		Kit.skin(k, rings, func(_r: int, i: int) -> Color: return col.lightened(0.10) if i == 1 else col.darkened(0.06), Callable(), Vector3(0, sin(mid), cos(mid)))
	k.of(TownKit.GOLD, func() -> void:
		for g in range(0, gores, 2):
			var a := TAU * g / gores + PI / gores
			var pts := []
			var rad := []
			for r in 11:
				var at := _envelope(0.03 + 0.94 * r / 10.0)
				pts.append(up + Vector3(at.x, sin(a) * at.y, cos(a) * at.y))
				rad.append(0.07)
			k.tube(pts, rad, GOLD_TRIM, 3)
		var along := Basis(Vector3(0, 0, 1), PI * 0.5)
		for u: float in [0.2, 0.42, 0.63, 0.8]:
			var at := _envelope(u)
			k.lathe(up + Vector3(at.x, 0, 0), [[at.y * 1.02, -0.17], [at.y * 1.035 + 0.10, 0.0], [at.y * 1.02, 0.17]], GOLD_TRIM, 28, Color(0, 0, 0, 0), false, along)
		k.lathe(up + Vector3(-10.6, 0, 0), [[1.75, -0.25], [1.5, 0.35], [0.85, 0.85], [0.3, 1.1], [0.16, 1.7], [0.0, 2.5]], GOLD_TRIM, 14, Color("fff0b0"), false, along)
		k.lathe(up + Vector3(11.0, 0, 0), [[0.9, 0.35], [0.7, -0.3], [0.2, -0.75], [0.0, -1.3]], GOLD_TRIM, 10, Color(0, 0, 0, 0), false, along))
	# Its crest on both sides: a gold star in a crescent on deep blue.
	for side: float in [1.0, -1.0]:
		k.on(up, 0.0 if side > 0.0 else PI, func() -> void: _crest(k, Vector2(-1.2 * side, 0.55)))
	_fins(k, up)
	_gondola(k)
	# The net's ropes down to the rail.
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			for i in 7:
				var x := -4.6 + i * 1.5
				var at := _envelope(acos(clampf(-x * 1.25 / 11.5, -1.0, 1.0)) / PI)
				k.post(Vector3(x, _rail(x), s * _beam(x)), up + Vector3(x * 1.25, -at.y * 0.80, s * at.y * 0.6), 0.035, 0.035, Color("e6cf9a"), 3)
			for i in 3:
				var x := -4.0 + i * 3.6
				var at := _envelope(acos(clampf(-(x + 1.6) / 11.5, -1.0, 1.0)) / PI)
				k.post(Vector3(x, _rail(x), s * _beam(x)), up + Vector3(x + 1.6, -at.y * 0.80, s * at.y * 0.6), 0.028, 0.028, Color("d9bd84"), 3))
	k.bunting(Vector3(-6.3, 3.9, 0), up + Vector3(-11.4, -1.0, 0), [Color("ff8aa8"), GOLD_TRIM, Kit.SKY_BLUE, cream], 0.7)
	k.bunting(Vector3(5.6, 5.3, 0), up + Vector3(10.6, -1.0, 0), [Kit.SKY_BLUE, cream, Color("ff8aa8"), GOLD_TRIM], 0.6)
	Kit.ribbon(k, up + Vector3(12.0, 0, 0), Vector3(5.2, -0.5, 0.4), 0.8, Color("ff7f9e"), Color("ffd98a"), 5.0)
	# The rope ladder and the anchor line.
	Kit.ladder(k, Vector3(-3.4, -1.9, 1.75), Vector3(-3.4, 2.2, 1.7), 0.55, Color("c99a5c"), true)
	Kit.rope(k, Vector3(-5.6, 2.7, 0.6), Vector3(-10.4, -1.2, 5.2), 0.5, 0.05)
	Kit.rope(k, Vector3(4.8, 2.6, 1.3), Vector3(2.6, -1.2, 5.4), 0.3, 0.05)


## The disc on the envelope, conforming to its curve.
static func _crest(k: TownKit, mid: Vector2) -> void:
	var fan := func(r: float, lift: float, col: Color, kind: float, from: float, inner: float) -> void:
		k.of(kind, func() -> void:
			var ring := []
			var core := []
			for i in 25:
				var a := TAU * i / 24.0
				ring.append(_on_skin(mid.x + cos(a) * r, mid.y + sin(a) * r, lift))
				core.append(_on_skin(mid.x + from + cos(a) * inner, mid.y + sin(a) * inner, lift))
			Kit.skin(k, [core, ring], func(_r: int, _i: int) -> Color: return col, Callable(), Vector3(0, 0, 1)))
	fan.call(1.95, 0.16, GOLD_TRIM, TownKit.GOLD, 0.0, 0.02)
	fan.call(1.72, 0.20, Color("3a62c4"), TownKit.PAINT, 0.0, 0.02)
	fan.call(1.42, 0.24, Color("ffe9a0"), TownKit.GOLD, 0.42, 1.0)
	k.of(TownKit.MAGIC, func() -> void:
		for i in 10:
			var a := PI * 0.5 + PI * i / 5.0
			var b := PI * 0.5 + PI * (i + 1) / 5.0
			var ra := 0.78 if i % 2 == 0 else 0.34
			var rb := 0.34 if i % 2 == 0 else 0.78
			k.tri(_on_skin(mid.x + 0.42, mid.y, 0.34), _on_skin(mid.x + 0.42 + cos(b) * rb, mid.y + sin(b) * rb, 0.3), _on_skin(mid.x + 0.42 + cos(a) * ra, mid.y + sin(a) * ra, 0.3), Color("fff6c8"), Color("ffd766"), Color("ffd766")))


## Four tail fins like a fish's, blue at the root and cream at the edge, ribbed with gold.
static func _fins(k: TownKit, up: Vector3) -> void:
	for f in 4:
		k.on(up, Basis(Vector3.RIGHT, PI * 0.5 * f), func() -> void:
			var rings := []
			var lines := []
			for i in 7:
				var w := i / 6.0
				var root := Vector3(lerpf(6.0, 10.6, w), 0, 0)
				root.y = _envelope(acos(clampf(-root.x / 11.5, -1.0, 1.0)) / PI).y * 0.9
				var a := lerpf(1.05, 0.02, w)
				var long := 3.6 + 1.5 * sin(w * PI) + (0.35 if i % 2 == 0 else -0.25)
				var tip := root + Vector3(cos(a), sin(a), 0) * long * lerpf(0.75, 1.0, w)
				rings.append([root, root.lerp(tip, 0.55) + Vector3(0, 0, 0.12 if i % 2 else -0.12), tip])
				if i % 2 == 0:
					lines.append([root, tip])
			Kit.skin(k, rings, func(r: int, i: int) -> Color: return [Kit.SKY_DEEP, Kit.SKY_BLUE, Color("fff3d6")][i] if r % 2 else [Kit.SKY_DEEP, Kit.SKY_BLUE.lightened(0.12), Color("fff3d6")][i], Callable(), Vector3(0, 0, 1))
			k.of(TownKit.GOLD, func() -> void:
				for l in lines:
					k.post(l[0], l[1], 0.10, 0.03, GOLD_TRIM, 4)))


## Half the gondola's width, and its rail's height, at `x`.
static func _beam(x: float) -> float:
	var u := clampf((x + 6.2) / 11.6, 0.0, 1.0)
	return 0.04 + 1.7 * pow(minf(1.0, u / 0.42), 0.6) * (1.0 - 0.28 * pow(maxf(0.0, (u - 0.6) / 0.4), 1.5))


static func _rail(x: float) -> float:
	var u := clampf((x + 6.2) / 11.6, 0.0, 1.0)
	return 2.05 + 1.5 * pow(maxf(0.0, 1.0 - u / 0.34), 1.6) + 0.9 * pow(maxf(0.0, (u - 0.6) / 0.4), 1.4)


## The carved gondola: a planked hull with a blue band, gold wales, lit portholes, a cabin at
## the stern under a blue roof, lanterns, and a crystal star for its figurehead.
static func _gondola(k: TownKit) -> void:
	var rings := []
	for r in 13:
		var u := r / 12.0
		var x := -6.2 + 11.6 * u
		var top := _rail(x)
		var keel := 2.2 * pow(maxf(0.0, 1.0 - u / 0.4), 1.8) + 0.9 * pow(maxf(0.0, (u - 0.7) / 0.3), 1.6)
		var w := _beam(x)
		var ring := []
		for i in 9:
			var a := PI * i / 8.0
			ring.append(Vector3(x, top - (top - keel) * pow(sin(a), 0.62), cos(a) * w * (1.0 + 0.10 * sin(a * 2.0) * signf(cos(a)))))
		rings.append(ring)
	k.of(TownKit.WOOD, func() -> void:
		Kit.skin(k, rings, func(_r: int, i: int) -> Color: return [Kit.SKY_BLUE, Color("f4dfb4"), HULL.lightened(0.16), HULL, HULL.darkened(0.2), HULL, HULL.lightened(0.16), Color("f4dfb4"), Kit.SKY_BLUE][i], func(r: int, i: int) -> Vector2: return Vector2(i * 2.0, r)))
	# The deck, a little under the rail.
	var floor_rings := []
	for r in 11:
		var x := -5.4 + 10.6 * r / 10.0
		floor_rings.append([Vector3(x, _rail(x) - 0.32, _beam(x) * 0.96), Vector3(x, _rail(x) - 0.32, -_beam(x) * 0.96)])
	k.of(TownKit.WOOD, func() -> void:
		Kit.skin(k, floor_rings, func(_r: int, _i: int) -> Color: return DECK, func(r: int, i: int) -> Vector2: return Vector2(i * 9.0, r), Vector3.UP))
	# The stern's flat end.
	k.of(TownKit.PAINT, func() -> void:
		var last: Array = rings[12]
		for i in 8:
			k.tri(Vector3(5.42, 2.2, 0), last[i], last[i + 1], Color("f4dfb4"), HULL, HULL))
	k.of(TownKit.GOLD, func() -> void:
		for s in [0, 1, 2, 8, 7, 6]:
			var pts := []
			var rad := []
			for r in 13:
				var p: Vector3 = rings[r][s]
				pts.append(p + Vector3(0, 0.02, 0.03 * signf(p.z)))
				rad.append(0.10 if s == 0 or s == 8 else 0.05)
			k.tube(pts, rad, GOLD_TRIM, 4)
		# Scrolls at the bow and the figurehead's rays.
		for s: float in [-1.0, 1.0]:
			var curl := []
			var thin := []
			for i in 9:
				var a := i * 0.62
				curl.append(Vector3(-5.0 - 0.1 * i, 2.55 + sin(a) * (0.75 - i * 0.07), s * (0.95 - 0.06 * i) + cos(a) * 0.05))
				thin.append(0.09 - i * 0.006)
			k.tube(curl, thin, GOLD_TRIM, 4)
		k.tube([Vector3(-5.9, 2.9, 0), Vector3(-6.7, 3.5, 0), Vector3(-7.3, 4.4, 0), Vector3(-6.9, 5.0, 0)], [0.17, 0.14, 0.09, 0.03], GOLD_TRIM, 6))
	k.shard(Vector3(-7.35, 3.3, 0), 0.42, 1.5, Color("6fe4ff"), Basis(Vector3(0, 0, 1), 0.5))
	k.light(Vector3(-7.35, 3.3, 0), Color("8fe8ff"), 1.4)
	# Portholes.
	for s: float in [-1.0, 1.0]:
		for i in 5:
			var x := -2.9 + i * 1.55
			var p := Vector3(x, 1.42, s * _beam(x) * 0.985)
			var turn := Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI)
			k.of(TownKit.GOLD, func() -> void: k.lathe(p, [[0.33, -0.04], [0.33, 0.12], [0.23, 0.12]], GOLD_TRIM, 10, Color(0, 0, 0, 0), true, turn * Basis(Vector3.RIGHT, PI * 0.5)))
			k.of(TownKit.WINDOW, func() -> void: k.lathe(p, [[0.24, 0.09], [0.0, 0.10]], Color("ffdf94"), 10, Color(0, 0, 0, 0), true, turn * Basis(Vector3.RIGHT, PI * 0.5)))
	# The rail over the waist.
	k.of(TownKit.PAINT, func() -> void:
		for s: float in [-1.0, 1.0]:
			var pts := []
			var rad := []
			for i in 6:
				var x := -4.2 + i * 1.2
				pts.append(Vector3(x, _rail(x) + 0.55, s * _beam(x)))
				rad.append(0.05)
				k.post(Vector3(x, _rail(x), s * _beam(x)), Vector3(x, _rail(x) + 0.55, s * _beam(x)), 0.05, 0.035, IVORY, 4)
			k.tube(pts, rad, IVORY, 4))
	# The cabin.
	k.block(Vector3(3.55, 3.2, 0), Vector3(2.9, 2.3, 2.3), IVORY, TownKit.PAINT)
	k.of(TownKit.PAINT, func() -> void:
		for x: float in [2.12, 3.55, 4.98]:
			for s: float in [-1.0, 1.0]:
				k.box(Vector3(x, 3.2, s * 1.16), Vector3(0.14, 2.3, 0.08), BEAM)
		k.box(Vector3(3.55, 4.32, 0), Vector3(3.05, 0.14, 2.45), BEAM))
	for s: float in [-1.0, 1.0]:
		var turn := Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI)
		for x: float in [2.84, 4.26]:
			k.window(Vector3(x, 2.95, s * 1.16), turn, 0.72, 1.05, BEAM)
	k.window(Vector3(5.01, 2.9, 0), Basis(Vector3.UP, PI * 0.5), 1.1, 1.2, BEAM)
	k.door(Vector3(2.09, 2.0, 0), Basis(Vector3.UP, -PI * 0.5), 0.85, 1.7)
	k.on(Vector3(3.55, 4.38, 0), PI * 0.5, func() -> void: k.gable(Vector3.ZERO, 2.3, 2.9, 1.0, TownKit.ROOFS.azure, GOLD_TRIM, 0.3, 0.35))
	# The wheel, a chest and sacks on deck.
	k.of(TownKit.GOLD, func() -> void:
		for i in 8:
			var a := TAU * i / 8.0
			k.post(Vector3(1.2, 2.75, 0), Vector3(1.2, 2.75 + sin(a) * 0.62, cos(a) * 0.62), 0.03, 0.03, GOLD_TRIM, 3))
	k.crate(Vector3(-1.2, 1.75, 0.5), 0.75, 0.3)
	k.barrel(Vector3(-2.2, 1.75, 0.5), 0.36, 0.85)
	k.lantern(Vector3(-5.6, 4.4, 0.0), TownKit.WARM_LIGHT, 1.5)
	for x: float in [-4.2, 0.4]:
		k.lantern(Vector3(x, _rail(x) + 0.1, _beam(x) + 0.2), TownKit.WARM_LIGHT, 1.2)
	k.lantern(Vector3(5.7, 4.6, 0.0), TownKit.WARM_LIGHT, 1.5)
	# The screw's housing.
	k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(5.3, 1.25, 0), [[0.0, 0.0], [0.45, 0.15], [0.4, 0.8], [0.18, 1.4]], Kit.BRASS, 8, Color(0, 0, 0, 0), false, Basis(Vector3(0, 0, 1), -PI * 0.5)))
	# Wing sails, half open.
	for s: float in [-1.0, 1.0]:
		var sail := []
		var ribs := []
		for i in 6:
			var w := i / 5.0
			var root := Vector3(lerpf(-0.8, 1.6, w), 1.0, s * 1.72)
			var a := lerpf(2.35, 0.35, w)
			var tip := root + Vector3(-cos(a) * -2.9 * 0.9, 0.6 - 1.4 * w * 0.4, s * (1.4 + 2.4 * sin(a)))
			sail.append([root, root.lerp(tip, 0.6) + Vector3(0, 0.28, 0), tip])
			ribs.append([root, tip])
		Kit.skin(k, sail, func(r: int, i: int) -> Color: return [Kit.SKY_DEEP, Color("fff3d6") if r % 2 else Kit.SKY_BLUE, Color("fff3d6")][i], Callable(), Vector3.UP)
		k.of(TownKit.GOLD, func() -> void:
			for l in ribs:
				k.post(l[0], l[1], 0.07, 0.03, GOLD_TRIM, 4))


static func _propeller(k: TownKit) -> void:
	k.of(TownKit.GOLD, func() -> void: k.ball(Vector3.ZERO, Vector3(0.7, 0.5, 0.5), GOLD_TRIM, Color(0, 0, 0, 0), 8, 5))
	for i in 4:
		k.on(Vector3.ZERO, Basis(Vector3.RIGHT, PI * 0.5 * i), func() -> void:
			Kit.skin(k, [[Vector3(-0.06, 0.15, -0.12), Vector3(0.06, 0.15, 0.12)], [Vector3(-0.18, 0.9, -0.3), Vector3(0.18, 0.9, 0.3)], [Vector3(-0.12, 1.7, -0.22), Vector3(0.1, 1.7, 0.3)], [Vector3(-0.02, 1.95, -0.04), Vector3(0.02, 1.95, 0.12)]],
				func(r: int, _i: int) -> Color: return [DECK, DECK.lightened(0.1), DECK.lightened(0.2), GOLD_TRIM][r], Callable(), Vector3.LEFT))


## A hot-air balloon further off: rose, cream and gold, its basket at y 0.
static func _balloon(k: TownKit) -> void:
	var gores := 14
	for g in gores:
		var rings := []
		for r in 12:
			var w := r / 11.0
			var rad := 3.5 * pow(sin(PI * pow(w, 0.72) * 0.985 + 0.015), 0.85) if w > 0.0 else 0.55
			var ring := []
			for i in 3:
				var a := TAU * (g + i * 0.5) / gores
				ring.append(Vector3(sin(a) * maxf(rad, 0.02) * (1.04 if i == 1 else 1.0), 3.0 + 7.6 * w, cos(a) * maxf(rad, 0.02) * (1.04 if i == 1 else 1.0)))
			rings.append(ring)
		var col: Color = [Color("ff8fae"), Color("fff3d6"), Color("ffc95c"), Color("fff3d6"), Color("b79aff"), Color("fff3d6"), Color("ffc95c")][g % 7]
		var mid := TAU * (g + 0.5) / gores
		Kit.skin(k, rings, func(_r: int, i: int) -> Color: return col.lightened(0.08) if i == 1 else col.darkened(0.08), Callable(), Vector3(sin(mid), 0, cos(mid)))
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(Vector3(0, 3.0, 0), [[0.55, -0.1], [0.7, 0.05], [0.75, 0.3]], GOLD_TRIM, 10)
		k.ball(Vector3(0, 10.7, 0), Vector3.ONE * 0.5, GOLD_TRIM, Color(0, 0, 0, 0), 7, 5))
	k.of(TownKit.MAGIC, func() -> void: k.ball(Vector3(0, 2.3, 0), Vector3(0.4, 0.8, 0.4), Color("fff0b0"), Color("ff9a4a"), 6, 4))
	k.light(Vector3(0, 2.3, 0), Color("ffb060"), 1.6)
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[0.0, 0.0], [0.62, 0.02], [0.8, 0.95], [0.86, 1.02], [0.7, 1.0]], Color("b98448"), 10, Color("dcae6c"), false, Basis.IDENTITY, Vector2(6.0, 0.3))
		for i in 6:
			var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 6.0)
			k.post(out * 0.78 + Vector3(0, 1.0, 0), out * 0.6 + Vector3(0, 3.0, 0), 0.025, 0.025, Color("e6cf9a"), 3))
	k.bunting(Vector3(-0.85, 1.0, 0.1), Vector3(0.85, 1.0, 0.1), [Color("ff8fae"), GOLD_TRIM], 0.25)


# --- The quay ---------------------------------------------------------------------------------

## The sea of clouds the quay looks over.
static func _clouds(k: TownKit) -> void:
	var puffs := [
		[-26, -20, 7.0], [-21, -24, 9.0], [-15, -21.5, 6.5], [-10, -25, 8.5], [-4, -22.5, 6.0], [2, -26.5, 9.0], [8, -23, 6.5], [14, -25.5, 9.0], [20, -21.5, 7.5], [25, -17, 7.0],
		[-29, -27, 11.0], [-17, -31, 12.0], [-5, -32, 11.0], [8, -32, 12.0], [20, -29, 11.0], [15.5, -19.0, 4.5], [-13.5, -18.0, 4.0]]
	var i := 0
	for p in puffs:
		var s: float = p[2]
		k.ball(Vector3(p[0], 0.1 + 0.05 * s, p[1]), Vector3(s, s * 0.42, s * 0.8), Color("ffffff"), Color("c3d3f2"), 9, 5, Basis(Vector3.UP, i), 0.06, i)
		if i % 2 == 0:
			k.ball(Vector3(p[0] + s * 0.3, 0.22 * s, p[1] + s * 0.05), Vector3(s, s * 0.7, s * 0.8) * 0.5, Color("ffffff"), Color("d8e2f8"), 7, 5, Basis(Vector3.UP, i), 0.06, i)
		i += 1


static func _quay(k: TownKit) -> void:
	# Two wings of planking and the brass edge.
	Kit.deck(k, Vector3(0, 0.07, -13.6), 15.0, 8.4, DECK)
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 0.09, -9.35), Vector3(15.4, 0.18, 0.3), BEAM)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(s * 7.55, 0.09, -13.6), Vector3(0.3, 0.18, 8.6), BEAM)
		k.box(Vector3(0, 0.1, -17.9), Vector3(15.4, 0.22, 0.34), BEAM.darkened(0.22)))
	k.of(TownKit.GOLD, func() -> void: k.box(Vector3(0, 0.2, -17.9), Vector3(15.4, 0.05, 0.36), Kit.BRASS))
	# Bollards joined by ropes: along the sides and the end.
	var posts := [Vector3(-7.6, 0, -11.6), Vector3(-7.6, 0, -14.8), Vector3(-7.6, 0, -18.0), Vector3(-5.0, 0, -18.0), Vector3(6.0, 0, -18.0), Vector3(7.6, 0, -18.0), Vector3(7.6, 0, -14.8), Vector3(7.6, 0, -12.4)]
	for i in posts.size():
		var p: Vector3 = posts[i]
		var tall := 3.3 if i in [2, 5] else 1.05
		k.of(TownKit.PAINT, func() -> void: k.lathe(p, [[0.26, 0.0], [0.24, tall * 0.7], [0.27, tall]], BEAM, 8, BEAM.lightened(0.15)))
		k.of(TownKit.GOLD, func() -> void:
			k.lathe(p + Vector3(0, tall, 0), [[0.31, 0.0], [0.31, 0.1], [0.0, 0.3]], GOLD_TRIM, 8)
			k.lathe(p, [[0.28, tall * 0.4], [0.28, tall * 0.4 + 0.12]], Kit.BRASS, 8))
		if tall > 2.0:
			k.lantern(p + Vector3(0, tall + 0.05, 0) + Vector3(0.42 * signf(p.x) * -1.0, 0, 0), TownKit.WARM_LIGHT, 1.3)
			k.of(TownKit.GOLD, func() -> void: k.post(p + Vector3(0, tall, 0), p + Vector3(-0.5 * signf(p.x), tall + 0.08, 0), 0.04, 0.04, GOLD_TRIM, 4))
		if i < posts.size() - 1 and i != 3:
			Kit.rope(k, p + Vector3(0, 0.85, 0), posts[i + 1] + Vector3(0, 0.85, 0), 0.28, 0.06)
	# The boarding stair: it climbs along the edge to the airship's rail.
	k.on(Vector3(4.0, 0, -17.0), PI, func() -> void:
		for i in 10:
			k.block(Vector3(-2.7 + i * 0.44, 0.2 + i * 0.4, 0), Vector3(0.46, 0.1, 1.3), DECK.lightened(0.1), TownKit.WOOD)
		k.block(Vector3(2.3, 3.98, 0.4), Vector3(1.7, 0.14, 2.2), DECK.lightened(0.1), TownKit.WOOD)
		k.of(TownKit.PAINT, func() -> void:
			for s: float in [-0.68, 0.68]:
				k.post(Vector3(-3.0, 0.0, s), Vector3(1.5, 4.0, s), 0.09, 0.09, BEAM, 5)
			for x: float in [-0.9, 0.8, 1.6, 3.0]:
				for s: float in [-0.62, 0.62]:
					k.post(Vector3(x, 0, s), Vector3(x, minf(3.95, (x + 3.0) * 0.89), s), 0.09, 0.08, BEAM, 5)
			k.post(Vector3(-0.9, 0.2, 0.62), Vector3(0.8, 3.0, 0.62), 0.06, 0.06, BEAM.darkened(0.22), 4)
			k.post(Vector3(1.6, 0.2, 0.62), Vector3(3.0, 3.8, 0.62), 0.06, 0.06, BEAM.darkened(0.22), 4)
			k.post(Vector3(3.0, 0.2, 0.62), Vector3(1.6, 3.8, 0.62), 0.06, 0.06, BEAM.darkened(0.22), 4))
		k.of(TownKit.GOLD, func() -> void:
			for s: float in [-0.68, 0.68]:
				k.tube([Vector3(-3.0, 1.0, s), Vector3(1.5, 5.0, s), Vector3(3.1, 5.0, s)], [0.05, 0.05, 0.05], Kit.BRASS, 5)
				for i in 6:
					var x := -3.0 + i * 0.9
					k.post(Vector3(x, (x + 3.0) * 0.89, s), Vector3(x, (x + 3.0) * 0.89 + 1.0, s), 0.035, 0.035, Kit.BRASS, 4)))
	# Cargo.
	for cargo in [[-6.2, -15.6, 1.1, 0.2], [-5.0, -16.0, 0.9, -0.3], [-5.7, -15.7, 0.8, 0.6], [6.2, -13.6, 1.1, 0.3], [6.5, -15.0, 0.85, -0.2]]:
		k.crate(Vector3(cargo[0], 1.15 if cargo[2] == 0.8 else 0.07, cargo[1]), cargo[2], cargo[3], BEAM if cargo[2] > 1.0 else Color("a8744a"))
	k.barrel(Vector3(-6.4, 0.07, -13.9), 0.45, 1.0)
	k.barrel(Vector3(5.2, 0.07, -16.4), 0.42, 0.95, Color("5a86b8"))
	Kit.basket(k, Vector3(-5.1, 0.07, -14.4), 0.42, [Color("ff9a3a"), Color("ffc24a")])
	# Windsocks at the corners.
	for s: float in [-1.0, 1.0]:
		var foot := Vector3(s * 9.4, 0, -16.6)
		k.of(TownKit.PAINT, func() -> void: k.post(foot, foot + Vector3(0, 6.4, 0), 0.1, 0.06, IVORY, 6))
		k.of(TownKit.GOLD, func() -> void: k.ball(foot + Vector3(0, 6.5, 0), Vector3.ONE * 0.3, GOLD_TRIM, Color(0, 0, 0, 0), 6, 4))
		var rings := []
		for i in 7:
			var w := i / 6.0
			var ring := []
			for j in 7:
				var a := TAU * (j % 6) / 6.0
				ring.append(foot + Vector3(0.15 + w * 2.6, 6.0 - w * w * 0.7 + sin(a) * (0.42 - 0.24 * w), cos(a) * (0.42 - 0.24 * w)))
			rings.append(ring)
		for i in 6:
			var col: Color = [Color("ff7a4a"), Color("fff3d6")][i % 2]
			Kit.skin(k, [rings[i], rings[i + 1]], func(_r: int, _j: int) -> Color: return col, Callable(), Vector3.ZERO, func(r: int, _j: int) -> float: return (i + r) * 0.7)
	_luggage(k)


## A porter's cart of trunks and hat boxes by the way in.
static func _luggage(k: TownKit) -> void:
	k.on(Vector3(-11.6, 0, 0.4), 0.5, func() -> void:
		k.block(Vector3(0, 0.5, 0), Vector3(2.4, 0.12, 1.2), DECK, TownKit.WOOD)
		k.of(TownKit.GOLD, func() -> void:
			for x: float in [-0.8, 0.8]:
				for s: float in [-0.62, 0.62]:
					k.lathe(Vector3(x, 0.32, s), [[0.32, -0.05], [0.32, 0.05]], Kit.BRASS, 10, Color(0, 0, 0, 0), true, Basis(Vector3.RIGHT, PI * 0.5))
					k.lathe(Vector3(x, 0.32, s), [[0.0, 0.05], [0.32, 0.05]], Kit.BRASS.darkened(0.25), 10, Color(0, 0, 0, 0), true, Basis(Vector3.RIGHT, PI * 0.5))
			k.tube([Vector3(1.2, 0.55, -0.5), Vector3(1.35, 1.9, -0.5), Vector3(1.35, 2.0, 0), Vector3(1.35, 1.9, 0.5), Vector3(1.2, 0.55, 0.5)], [0.045, 0.045, 0.045, 0.045, 0.045], Kit.BRASS, 5))
		var cases := [[Vector3(-0.5, 0.56, 0.1), Vector3(1.2, 0.62, 0.85), Color("c0504a")], [Vector3(0.6, 0.56, 0), Vector3(0.8, 0.85, 0.8), Color("3f78b8")], [Vector3(-0.45, 1.18, 0.05), Vector3(0.95, 0.46, 0.7), Color("e0a04a")], [Vector3(-0.5, 1.64, 0), Vector3(0.6, 0.34, 0.5), Color("5aa08a")]]
		for c in cases:
			var s: Vector3 = c[1]
			var at: Vector3 = (c[0] as Vector3) + Vector3(0, s.y * 0.5, 0)
			k.of(TownKit.PAINT, func() -> void:
				k.box(at, s, c[2])
				for x: float in [-0.28, 0.28]:
					k.box(at + Vector3(x * s.x, 0, 0), s * Vector3(0, 1.02, 1.03) + Vector3(0.07, 0, 0), (c[2] as Color).darkened(0.4)))
			k.of(TownKit.GOLD, func() -> void: k.box(at + Vector3(0, s.y * 0.1, s.z * 0.52), Vector3(0.14, 0.14, 0.04), GOLD_TRIM))
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3(0.6, 1.41, 0), [[0.3, 0.0], [0.3, 0.3], [0.34, 0.3], [0.34, 0.4], [0.0, 0.42]], Color("ffd0dc"), 10)
			k.box(Vector3(0.6, 1.62, 0), Vector3(0.7, 0.05, 0.08), Color("d2487e"))))


## The way onto the quay: two carved masts, a winged board between them, flags to the tower.
static func _gate(k: TownKit) -> void:
	for s: float in [-1.0, 1.0]:
		var foot := Vector3(s * 4.7, 0, 0)
		k.of(TownKit.STONE, func() -> void: k.tower(foot, [[0.62, 0.0], [0.62, 0.7], [0.5, 0.85]], TownKit.MARBLE, TownKit.STONE, 8))
		k.of(TownKit.PAINT, func() -> void: k.lathe(foot, [[0.34, 0.8], [0.26, 1.4], [0.24, 5.8], [0.32, 6.2]], BEAM, 8, BEAM.lightened(0.2)))
		k.of(TownKit.GOLD, func() -> void:
			for y: float in [1.4, 3.4, 4.2, 6.2]:
				k.lathe(foot, [[0.33, y - 0.08], [0.38, y], [0.33, y + 0.08]], GOLD_TRIM, 8)
			k.ball(foot + Vector3(0, 6.5, 0), Vector3(0.45, 0.6, 0.45), GOLD_TRIM, Color(0, 0, 0, 0), 7, 5)
			k.post(foot + Vector3(0, 3.8, 0), foot + Vector3(-s * 0.95, 4.0, 0.0), 0.05, 0.05, GOLD_TRIM, 4))
		k.lantern(foot + Vector3(-s * 0.9, 4.0, 0.0), TownKit.WARM_LIGHT, 1.5)
		k.banner(foot + Vector3(s * 0.0, 3.5, 0.42), Basis.IDENTITY, 0.8, 2.2, Kit.SKY_DEEP)
		# Wings over the board, feather by feather.
		for i in 6:
			var a := 0.12 + i * 0.17
			var root := Vector3(s * (0.75 + i * 0.12), 6.25 + i * 0.05, 0.1)
			var tip := root + Vector3(s * cos(a) * (3.3 - i * 0.3), sin(a) * (3.0 - i * 0.12), 0)
			var side := Vector3(-sin(a) * s, cos(a), 0) * 0.24
			Kit.skin(k, [[root - side * 0.6, root + side * 0.6], [root.lerp(tip, 0.6) - side, root.lerp(tip, 0.6) + side * 1.2], [tip - side * 0.1, tip + side * 0.3]],
				func(r: int, _i: int) -> Color: return [Color("bfe2ff"), Color("fffaf0"), Color("ffffff")][r], Callable(), Vector3(0, 0, 1))
	Kit.board(k, Vector3(0, 5.55, 0.1), Basis.IDENTITY, 4.4, 1.0, Color("4a86dc"))
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 6.05, 0), Vector3(9.6, 0.24, 0.3), BEAM)
		for s: float in [-1.0, 1.0]:
			k.tube([Vector3(s * 4.6, 4.5, 0), Vector3(s * 3.6, 5.1, 0), Vector3(s * 3.1, 6.0, 0)], [0.13, 0.12, 0.1], BEAM, 5))
	k.of(TownKit.GOLD, func() -> void: k.lathe(Vector3(0, 6.6, 0.0), [[0.62, -0.1], [0.72, 0.0], [0.62, 0.12], [0.5, 0.14]], GOLD_TRIM, 14, Color(0, 0, 0, 0), false, Basis(Vector3.RIGHT, PI * 0.5)))
	k.shard(Vector3(0, 6.6, 0.1), 0.4, 1.1, Color("6fe4ff"))
	k.light(Vector3(0, 6.6, 0.2), Color("8fe8ff"), 1.3)


## The control tower: ivory stone, a gallery and a room of glass under a tall blue hat, a
## great compass on its face.
static func _tower(k: TownKit) -> void:
	k.tower(Vector3.ZERO, [[2.55, 0.0], [2.45, 0.5], [2.1, 0.75], [1.85, 2.2], [1.7, 6.4], [2.0, 7.3]], IVORY, TownKit.STONE, 16)
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(Vector3.ZERO, [[2.12, 0.72], [2.2, 0.82], [2.08, 0.94]], GOLD_TRIM, 16)
		k.lathe(Vector3.ZERO, [[1.74, 6.2], [1.84, 6.3], [1.74, 6.42]], GOLD_TRIM, 16))
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[1.9, 7.25], [3.05, 7.4], [3.05, 7.6], [0.0, 7.62]], BEAM, 16, BEAM.lightened(0.15), true)
		for i in 8:
			var out := Vector3(sin(TAU * (i + 0.5) / 8.0), 0, cos(TAU * (i + 0.5) / 8.0))
			k.tube([out * 1.75 + Vector3(0, 6.3, 0), out * 2.2 + Vector3(0, 6.6, 0), out * 2.9 + Vector3(0, 7.4, 0)], [0.09, 0.1, 0.08], BEAM.darkened(0.22), 4)
			k.post(out * 1.98 + Vector3(0, 7.6, 0), out * 1.98 + Vector3(0, 10.0, 0), 0.09, 0.09, BEAM, 5))
	k.of(TownKit.GOLD, func() -> void:
		k.lathe(Vector3.ZERO, [[3.06, 7.55], [3.12, 7.62], [3.0, 7.7]], GOLD_TRIM, 16)
		k.lathe(Vector3.ZERO, [[2.9, 8.5], [2.97, 8.56], [2.9, 8.62]], Kit.BRASS, 16)
		for i in 16:
			var out := Vector3(sin(TAU * i / 16.0), 0, cos(TAU * i / 16.0)) * 2.93
			k.post(out + Vector3(0, 7.6, 0), out + Vector3(0, 8.55, 0), 0.03, 0.03, Kit.BRASS, 3)
		k.lathe(Vector3.ZERO, [[2.02, 8.62], [2.06, 8.68], [2.02, 8.74]], GOLD_TRIM, 16))
	k.of(TownKit.WINDOW, func() -> void: k.lathe(Vector3.ZERO, [[1.9, 7.6], [1.9, 10.0]], Color("ffe2a0"), 16, Color("bfeeff")))
	k.hat(Vector3(0, 9.95, 0), 2.75, 4.8, TownKit.ROOFS.azure, 0.5, 0.4, 16)
	# The vane: an arrow with wings.
	k.of(TownKit.GOLD, func() -> void:
		var top := Vector3(cos(0.4), 0, sin(0.4)) * 0.5 + Vector3(0, 14.95, 0)
		k.post(top, top + Vector3(0, 1.4, 0), 0.05, 0.03, GOLD_TRIM, 4)
		k.post(top + Vector3(-1.0, 1.0, 0), top + Vector3(1.0, 1.0, 0), 0.04, 0.04, GOLD_TRIM, 4)
		k.tri(top + Vector3(1.0, 1.3, 0), top + Vector3(1.6, 1.0, 0), top + Vector3(1.0, 0.7, 0), GOLD_TRIM, GOLD_TRIM, GOLD_TRIM)
		k.tri(top + Vector3(-1.3, 1.45, 0), top + Vector3(-0.6, 1.0, 0), top + Vector3(-1.3, 0.55, 0), GOLD_TRIM, GOLD_TRIM, GOLD_TRIM))
	k.door(Vector3(0, 0.0, 2.42), Basis.IDENTITY, 1.3, 2.4, Kit.SKY_DEEP.darkened(0.1), GOLD_TRIM, TownKit.MARBLE_LOW)
	# The compass over the door.
	var c := Vector3(0, 4.65, 1.72)
	var face := Basis(Vector3.RIGHT, PI * 0.5)
	k.of(TownKit.GOLD, func() -> void: k.lathe(c, [[1.05, -0.2], [1.12, 0.14], [0.96, 0.18]], GOLD_TRIM, 18, Color(0, 0, 0, 0), false, face))
	k.of(TownKit.WINDOW, func() -> void: k.lathe(c, [[0.98, 0.12], [0.0, 0.13]], Color("fff6dc"), 18, Color(0, 0, 0, 0), true, face))
	Kit.star(k, c + Vector3(0, 0, 0.16), Basis.IDENTITY, 0.9, Kit.SKY_DEEP, TownKit.PAINT, 4)
	Kit.star(k, c + Vector3(0, 0, 0.14), Basis(Vector3(0, 0, 1), PI * 0.25), 0.55, GOLD_TRIM, TownKit.GOLD, 4)
	for w in [[1.15, 2.3, 2.0], [1.15, 4.6, 1.78], [-1.15, 2.6, 1.98], [-1.15, 5.0, 1.75], [2.6, 3.6, 1.86], [-2.6, 3.6, 1.86]]:
		var turn := Basis(Vector3.UP, float(w[0]))
		k.window(turn * Vector3(0, w[1], float(w[2]) * 0.99), turn, 0.62, 1.05, BEAM)
	# Climbing roses, a flower tub, barrels at the foot.
	Kit.roses(k, [Vector3(-1.9, 0.5, 1.9), Vector3(-1.95, 1.3, 1.45), Vector3(-1.75, 2.1, 1.2)], 1.1, [Kit.ROSE, Color("fff0f4")], Vector3(-0.6, 0, 0.8))
	k.foliage(Vector3(1.9, 0.35, 1.9), Vector3(1.3, 0.9, 1.1), Kit.LEAF, Kit.LEAF_LOW, 3.0, 0.6, 8, 4)
	k.barrel(Vector3(2.75, 0, 0.6), 0.42, 0.95)
	# The telescope on the gallery.
	k.of(TownKit.GOLD, func() -> void: k.tube([Vector3(1.6, 8.8, 2.1), Vector3(2.0, 9.2, 2.6), Vector3(2.5, 9.7, 3.2)], [0.12, 0.17, 0.24], Kit.BRASS, 7))
	# Signal flags to the gate's mast.
	k.bunting(Vector3(2.6, 8.6, 1.4), Vector3(5.3, 6.4, 2.6), [Color("ff7f9e"), Color("fff3d6"), Kit.SKY_BLUE, GOLD_TRIM], 0.35)


## The crane: a turning post on a stone drum, a braced arm over the quay, a brass wheel.
static func _crane(k: TownKit) -> void:
	k.tower(Vector3.ZERO, [[1.5, 0.0], [1.4, 0.9], [1.25, 1.1]], TownKit.MARBLE_LOW, TownKit.STONE, 10)
	k.of(TownKit.PAINT, func() -> void:
		k.lathe(Vector3.ZERO, [[1.3, 1.1], [1.3, 1.25], [0.0, 1.26]], BEAM, 10)
		k.box(Vector3(0, 3.9, 0), Vector3(0.5, 5.4, 0.5), BEAM, Basis.IDENTITY, 0.2, 0.8)
		var tip := Vector3(-5.6, 7.9, -2.4)
		var heel := Vector3(1.9, 4.6, 0.8)
		k.tube([heel, Vector3(0, 5.6, 0), tip], [0.24, 0.24, 0.14], BEAM.lightened(0.08), 6)
		k.post(Vector3(0, 2.6, 0), tip.lerp(Vector3(0, 5.6, 0), 0.45), 0.14, 0.12, BEAM.darkened(0.22), 5)
		k.post(Vector3(0, 6.6, 0), tip, 0.03, 0.03, Color("e6cf9a"), 3)
		k.post(tip, tip + Vector3(0, -3.9, 0), 0.035, 0.035, Color("e6cf9a"), 3)
		k.block(Vector3(1.9, 4.2, 0.8), Vector3(0.9, 1.0, 0.9), TownKit.ROCK_LOW, TownKit.STONE))
	k.of(TownKit.GOLD, func() -> void:
		k.ball(Vector3(-5.6, 7.9, -2.4), Vector3.ONE * 0.55, Kit.BRASS, Color(0, 0, 0, 0), 7, 5)
		k.ball(Vector3(0, 6.75, 0), Vector3(0.7, 0.5, 0.7), GOLD_TRIM, Color(0, 0, 0, 0), 7, 5)
		for y: float in [2.0, 5.6]:
			k.box(Vector3(0, y, 0), Vector3(0.62, 0.22, 0.62), Kit.BRASS)
		# The wheel that winds it.
		var wheel := Vector3(0, 2.6, 0.55)
		k.lathe(wheel, [[1.15, -0.12], [1.25, 0.0], [1.15, 0.12], [1.05, 0.0], [1.15, -0.12]], Kit.BRASS, 18, Color(0, 0, 0, 0), false, Basis(Vector3.RIGHT, PI * 0.5))
		for i in 4:
			var d := Vector3(cos(PI * i / 4.0), sin(PI * i / 4.0), 0) * 1.3
			k.post(wheel - d, wheel + d, 0.045, 0.045, Kit.BRASS, 4))
	# What hangs on it: a net of crates.
	k.on(Vector3(-5.6, 2.6, -2.4), 0.4, func() -> void:
		k.crate(Vector3(-0.45, 0, 0), 0.95)
		k.crate(Vector3(0.5, 0, 0.1), 0.8, 0.2, Color("a8744a"))
		k.crate(Vector3(0, 0.9, 0), 0.7, 0.5)
		for d: Vector3 in [Vector3(-0.9, 0.1, 0.45), Vector3(0.9, 0.1, 0.45), Vector3(-0.9, 0.1, -0.45), Vector3(0.9, 0.1, -0.45)]:
			Kit.rope(k, d, Vector3(0, 1.9, 0), -0.12, 0.04))


## The ticket kiosk: a striped awning, a counter, and a golden ship on its roof.
static func _kiosk(k: TownKit) -> void:
	k.block(Vector3(0, 0.6, 0), Vector3(3.0, 1.2, 2.2), Color("4f8fd8"), TownKit.WOOD)
	k.block(Vector3(0, 2.2, -0.4), Vector3(2.9, 2.0, 1.4), IVORY, TownKit.PAINT)
	k.of(TownKit.WINDOW, func() -> void: k.panel(Vector3(0, 1.3, 0.32), Basis.IDENTITY, 1.9, 1.6, Color("fff2d0"), Color("ffdca0")))
	k.rim(Vector3(0, 1.3, 0.3), Basis.IDENTITY, 1.9, 1.6, 0.08, 0.1, BEAM)
	for s: float in [-1.0, 1.0]:
		k.window(Vector3(s * 1.46, 1.6, -0.4), Basis(Vector3.UP, s * PI * 0.5), 0.8, 1.1, BEAM)
	k.of(TownKit.PAINT, func() -> void:
		k.box(Vector3(0, 1.25, 0.9), Vector3(3.2, 0.12, 1.0), BEAM.lightened(0.15))
		for x: float in [-1.4, 1.4]:
			k.post(Vector3(x, 0, 1.25), Vector3(x, 3.0, 1.25), 0.07, 0.07, IVORY, 6)
		k.box(Vector3(0, 0.66, 1.12), Vector3(2.3, 0.62, 0.05), Color("3f78c8")))
	# The awning, stripe by stripe, scalloped.
	for i in 10:
		var x0 := -1.8 + i * 0.36
		var col := Color("fff6e4") if i % 2 else Kit.SKY_BLUE
		k.of(TownKit.PAINT, func() -> void:
			k.quad(Vector3(x0, 4.1, -1.2), Vector3(x0 + 0.36, 4.1, -1.2), Vector3(x0 + 0.36, 3.2, 1.6), Vector3(x0, 3.2, 1.6), col.lightened(0.1), col)
			k.quad(Vector3(x0, 3.2, 1.6), Vector3(x0 + 0.36, 3.2, 1.6), Vector3(x0 + 0.3, 2.92, 1.6), Vector3(x0 + 0.06, 2.92, 1.6), col, col.darkened(0.1)))
	k.of(TownKit.GOLD, func() -> void:
		k.post(Vector3(-1.85, 3.2, 1.6), Vector3(1.85, 3.2, 1.6), 0.05, 0.05, GOLD_TRIM, 5)
		k.post(Vector3(-1.85, 4.12, -1.2), Vector3(1.85, 4.12, -1.2), 0.07, 0.07, GOLD_TRIM, 5)
		k.ball(Vector3(0, 5.05, -0.3), Vector3(2.0, 0.85, 0.85), GOLD_TRIM, Color(0, 0, 0, 0), 10, 6)
		k.box(Vector3(0, 4.45, -0.3), Vector3(0.8, 0.2, 0.3), GOLD_TRIM)
		k.post(Vector3(0, 3.8, -0.3), Vector3(0, 4.7, -0.3), 0.05, 0.05, GOLD_TRIM, 4)
		k.tri(Vector3(0.7, 5.05, -0.3), Vector3(1.35, 5.45, -0.3), Vector3(1.35, 4.65, -0.3), GOLD_TRIM, GOLD_TRIM, GOLD_TRIM))
	Kit.tuft(k, Vector3(-1.2, 1.3, 1.1), 0.22, [Kit.ROSE, Color("fff0a0")], 4, 0.32, 1)
	k.lantern(Vector3(1.4, 3.0, 1.35), TownKit.WARM_LIGHT, 1.0)
