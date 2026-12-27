extends RefCounted
## ถนนตลาดโคมรุ้ง, the Rainbow Lantern Market: six shops, houses between them, a place for
## every stall, lanterns overhead from red at the plaza to violet at the lantern tree.

const M := preload("res://world/town/quarters/market_kit.gd")
const Shops := preload("res://world/town/quarters/market_shops.gd")
const Street := preload("res://world/town/quarters/market_street.gd")
const Houses := preload("res://world/town/quarters/market_houses.gd")


static func build(t: TownBuild) -> void:
	await _shops(t)
	await _houses(t)
	_backs(t)
	var papers := []
	_entry(t, papers)
	_stalls(t)
	_posts(t, papers)
	await t.pace()
	_strings(t, papers)
	_square(t, papers)
	_papers(t, papers)


## The dragon breathes: up and down, slowly.
static func life(t: TownBuild) -> void:
	var dragon := t.root.get_node_or_null("PaperDragon") as Node3D
	if dragon == null or not dragon.is_inside_tree():
		return
	var y := dragon.position.y
	var swim := dragon.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	swim.tween_property(dragon, "position:y", y + 0.45, 3.2)
	swim.tween_property(dragon, "position:y", y, 3.2)


static func _shops(t: TownBuild) -> void:
	for s: Array in [
		["Store", TownPlan.SHOP, 0.0, Shops.store_body, Shops.store_front, "ร้านค้า", Vector3(1.35, 4.0, 5.16)],
		["Forge", TownPlan.FORGE, 0.0, Shops.forge_body, Shops.forge_front, "โรงตีเหล็ก", Vector3(-0.1, 5.12, 4.7)],
		["Alchemy", TownPlan.ALCHEMY, 0.0, Shops.alchemy_body, Shops.alchemy_front, "ร้านปรุงยา", Vector3(-0.9, 4.75, 3.96)],
		["Registry", TownPlan.REGISTRY, PI, Shops.registry_body, Shops.registry_front, "สำนักทะเบียน", Vector3(0, 5.05, 4.86)],
		["Inn", TownPlan.INN, PI, Shops.inn_body, Shops.inn_front, "โรงเตี๊ยม", Vector3(-1.95, 6.02, 4.98)],
		["Sweets", TownPlan.SWEETS, PI, Shops.sweets_body, Shops.sweets_front, "ร้านขนมหวาน", Vector3(0, 4.15, 4.9)],
	]:
		var at: Vector3 = s[1]
		var yaw: float = s[2]
		t.piece(s[0], at, yaw, _side(s[3], yaw))
		t.piece(s[0] + "Front", at, yaw, _side(s[4], yaw), {"view": TownBuild.NEAR, "open": true})
		t.sign(s[5], at + Basis(Vector3.UP, yaw) * (s[6] as Vector3), yaw, 1.25)
		t.solid(at, Vector3(9.8, 7.0, 7.6), yaw)
		await t.pace()


static func _houses(t: TownBuild) -> void:
	for h: Array in [
		["NorthWest", 45.5, -15.0, Houses.north_west, 6.8], ["NorthMiddle", 64.0, -15.0, Houses.north_middle, 9.9], ["NorthEast", 84.0, -15.0, Houses.north_east, 9.7],
		["SouthWest", 45.5, 15.0, Houses.south_west, 6.8], ["SouthMiddle", 64.0, 15.0, Houses.south_middle, 9.9], ["SouthEast", 84.0, 15.0, Houses.south_east, 9.7],
	]:
		var yaw := PI if float(h[2]) > 0.0 else 0.0
		var at := Vector3(h[1], 0, h[2])
		t.piece(h[0], at, yaw, _side(h[3], yaw), {"open": true})
		t.solid(at, Vector3(h[4], 7.0, 7.6), yaw)
		await t.pace()


## The backs of both rows, toward the meadow: timber, windows with flowers, ivy.
static func _backs(t: TownBuild) -> void:
	var windows: Array[Transform3D] = []
	var timber: Array[Transform3D] = []
	var ivy: Array[Transform3D] = []
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var turn := Basis(Vector3.UP, PI if i == 0 else 0.0)
		for w: Array in Houses.BACK_WINDOWS[i]:
			windows.append(Transform3D(turn, Vector3(w[0], w[1], s * (15.0 + float(w[2])))))
		for w: Array in Houses.BACK_TIMBER[i]:
			timber.append(Transform3D(turn.scaled(Vector3(float(w[3]) / 4.0, float(w[4]) / 2.6, 1.0)), Vector3(w[0], w[1], s * (15.0 + float(w[2])))))
		for x: float in Houses.BACK_IVY[i]:
			ivy.append(Transform3D(turn.scaled(Vector3.ONE * (0.92 + 0.16 * absf(sin(x * 3.0)))), Vector3(x, 0, s * 18.65)))
	_many(t, "BackWindows", Houses.back_window, windows, [], TownBuild.FAR)
	_many(t, "BackTimber", Houses.back_timber, timber, [], TownBuild.FAR)
	_many(t, "BackIvy", Houses.back_ivy, ivy, [], TownBuild.FAR)


## The rainbow at the plaza's end with the market's name, read from both sides.
static func _entry(t: TownBuild, papers: Array) -> void:
	var at := Vector3(41.2, 0, 0)
	t.piece("RainbowGate", at, -PI * 0.5, Street.rainbow_gate, {"open": true, "view": TownBuild.SKYLINE})
	for s: float in [-1.0, 1.0]:
		t.sign("ตลาดโคมรุ้ง", at + Vector3(s * (0.1 if s > 0.0 else 0.29), 5.75, 0), s * PI * 0.5, 1.8)
		t.solid_round(at + Vector3(0, 0, s * 7.1), 1.3)
		papers.append([at + Vector3(-0.1, 5.2, s * 3.45), 0.85, (M.RAINBOW[0] if s < 0.0 else M.RAINBOW[4]).lightened(0.2), 0])
		# A row of lanterns along the flank of the first house, for the plaza to see.
		for i in 6:
			papers.append([Vector3(43.75, 6.05 - 0.12 * sin(PI * i / 5.0), s * (13.6 + i * 0.95)), 0.62, M.RAINBOW[i if s < 0.0 else 6 - i].lightened(0.25), i % 3])


## A carpet for every stall, red at the plaza to violet at the far end.
static func _stalls(t: TownBuild) -> void:
	var places: Array[Transform3D] = []
	var tints: Array[Color] = []
	for p in TownPlan.STALLS:
		places.append(TownBuild.put(p.x, p.z, 1.0, p.x))
		tints.append(M.rainbow((p.x - 46.4) / 42.6).lightened(0.24))
		t.keep(p.x, p.z, 1.6)
	_many(t, "StallCarpets", Street.carpet, places, tints, TownBuild.FAR)
	_many(t, "StallCarpetTrims", Street.carpet_trim, places, [], TownBuild.NEAR)


## Lantern posts between the stalls, out of the walkway; their lanterns go into `papers`.
static func _posts(t: TownBuild, papers: Array) -> void:
	var places: Array[Transform3D] = []
	for spot: Vector2 in [Vector2(64.0, 6.35), Vector2(84.0, 6.35), Vector2(99.6, 8.2)]:
		for s: float in [-1.0, 1.0]:
			var x := spot.x
			var at := TownBuild.put(x, s * spot.y, 1.0, PI if s > 0.0 else 0.0)
			places.append(at)
			t.solid_round(at.origin, 0.6, 2.0)
			for i in 3:
				var hook: Array = Street.POST_HOOKS[i]
				papers.append([at * (hook[0] as Vector3), float(hook[1]), M.rainbow((x - 46.4) / 51.0 + [0.0, 0.17, -0.17][i]).lightened(0.2), 0 if i == 0 else 1])
	_many(t, "LanternPosts", Street.lantern_post, places, [], TownBuild.NEAR + 16.0)


## Strings of lanterns zigzag from roof to roof, each in its own colour of the rainbow, and
## the paper dragon under them; `papers` gets the lanterns.
static func _strings(t: TownBuild, papers: Array) -> void:
	var strings := 12
	var middle := Vector3(71.8, 0, 0)
	t.piece("LanternStrings", middle, 0.0, func(k: TownKit) -> void:
		for i in strings:
			var side := -1.0 if i % 2 == 0 else 1.0
			var a := Vector3(46.0 + i * 4.3, 7.6, side * 11.2)
			var b := Vector3(46.0 + (i + 1) * 4.3, 7.6, -side * 11.2)
			var col := M.rainbow(float(i) / (strings - 1))
			var spot := func(u: float) -> Vector3: return a.lerp(b, u) - Vector3(0, 0.75 * 4.0 * u * (1.0 - u), 0)
			var line := []
			var thick := []
			for j in 9:
				line.append((spot.call(j / 8.0) as Vector3) - middle)
				thick.append(0.028)
			k.of(TownKit.PAINT, func() -> void: k.tube(line, thick, M.WOOD_LOW, 3))
			for j in 11:
				papers.append([(spot.call((j + 0.5) / 11.0) as Vector3) - Vector3(0, 0.45, 0), 0.72 + 0.1 * sin(j * 2.6 + i), col.lightened(0.45 if j % 2 else 0.2), [0, 1, 0, 2][j % 4]])
				# Two lit ones a string, never two in a row along the street: their pools of
				# light on the ground at night lie scattered.
				if j == (i * 4 + 1) % 5 or j == 6 + (i * 3 + 2) % 5:
					k.light((papers[-1][0] as Vector3) - middle, col.lerp(TownKit.WARM_LIGHT, 0.35), 0.8), {"open": true, "shadow": false})
	t.piece("PaperDragon", Vector3(70.0, 8.2, 1.4), 0.0, Street.dragon, {"open": true})


## All the paper lanterns of the street, [middle, size, colour, shape] each, two draws a half.
static func _papers(t: TownBuild, papers: Array) -> void:
	for half in 2:
		var places: Array[Transform3D] = []
		var tints: Array[Color] = []
		for p: Array in papers:
			var at: Vector3 = p[0]
			if (at.x > 70.0) != (half == 1):
				continue
			var shape: Vector3 = [Vector3(1.0, 0.94, 1.0), Vector3(0.74, 1.25, 0.74), Vector3(1.28, 0.78, 1.28)][p[3]]
			places.append(Transform3D(Basis(Vector3.UP, at.x + at.z).scaled(shape * float(p[1])), at))
			tints.append(p[2])
		_many(t, "LanternPaper", M.lantern_skin, places, tints, TownBuild.FAR, true)
		_many(t, "LanternGold", M.lantern_gold, places, [], TownBuild.NEAR + 16.0, true)


## One mesh at many places as one draw, each with its own colour (`tints`, empty: none).
static func _many(t: TownBuild, node_name: String, draw: Callable, places: Array[Transform3D], tints: Array, view: float, open := false) -> void:
	var kit := TownKit.new()
	draw.call(kit)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not tints.is_empty()
	mm.mesh = kit.mesh()
	mm.instance_count = places.size()
	var middle := (places[0].origin + places[-1].origin) * 0.5
	for i in places.size():
		mm.set_instance_transform(i, Transform3D(places[i].basis, places[i].origin - middle))
		if mm.use_colors:
			mm.set_instance_color(i, tints[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.position = middle
	if open:
		mmi.material_override = TownKit.material(true)
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = view * GameSettings.view_scale()
	t.root.add_child(mmi)


## The round square at the street's end: the lantern tree in its fountain.
static func _square(t: TownBuild, papers: Array) -> void:
	var at := Vector3(104.0, 0, 0)
	t.piece("LanternTree", at, 0.0, Street.tree_foot, {"view": TownBuild.SKYLINE, "open": true})
	t.piece("LanternTreeCrown", at, 0.0, Street.tree_crown, {"view": TownBuild.SKYLINE, "open": true})
	t.solid_round(at, 2.8, 3.0)
	# Lanterns under its branches, round it in the rainbow's order.
	for i in 16:
		var a := TAU * i / 16.0 + PI
		var r := 4.4 if i % 2 else 2.9
		papers.append([at + Vector3(cos(a) * r, 6.4 - 0.45 * absf(sin(i * 1.7)), sin(a) * r), 0.95 if i % 2 else 0.75, M.rainbow(1.0 - absf(i - 8.0) / 8.0).lightened(0.25), i % 3])
	# Strands of small lanterns over the basin, where nobody walks.
	for i in 7:
		var a := TAU * i / 7.0 + 0.45
		for j in 3:
			var r := 1.9 + 0.35 * (i % 2)
			papers.append([at + Vector3(cos(a) * r, 5.7 - j * 0.95 - 0.3 * (i % 2), sin(a) * r), 0.55 - j * 0.05, M.RAINBOW[(i + j) % 7].lightened(0.3), [1, 0, 2][j]])
	var beds: Array[Transform3D] = []
	for s: float in [-1.0, 1.0]:
		beds.append(TownBuild.put(101.5, s * 13.8, 0.84, PI if s > 0.0 else 0.0))
		t.solid_round(beds[-1].origin, 2.1, 1.0)
	t.scatter("FlowerCorner", Street.corner, beds)


## `draw` with the paint that lies in shade lifted: the south side's fronts, the north side's
## backs.
static func _side(draw: Callable, yaw: float) -> Callable:
	return func(k: TownKit) -> void:
		draw.call(k)
		M.lift(k, yaw == 0.0)
