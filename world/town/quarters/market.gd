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
	_entry(t)
	_stalls(t)
	_posts(t)
	await t.pace()
	_lanterns(t)
	_square(t)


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
		["Inn", TownPlan.INN, PI, Shops.inn_body, Shops.inn_front, "โรงเตี๊ยม", Vector3(-1.95, 6.05, 4.32)],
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
		t.piece(h[0], at, yaw, _side(h[3], yaw))
		t.solid(at, Vector3(h[4], 7.0, 7.6), yaw)
		await t.pace()


## The rainbow at the plaza's end with the market's name, read from both sides.
static func _entry(t: TownBuild) -> void:
	var at := Vector3(41.2, 0, 0)
	t.piece("RainbowGate", at, -PI * 0.5, Street.rainbow_gate, {"open": true, "view": TownBuild.SKYLINE})
	for s: float in [-1.0, 1.0]:
		t.sign("ตลาดโคมรุ้ง", at + Vector3(s * (0.1 if s > 0.0 else 0.29), 5.35, 0), s * PI * 0.5, 1.9)
		t.solid_round(at + Vector3(0, 0, s * 7.1), 1.3)


## A carpet for every stall, red at the plaza to violet at the far end.
static func _stalls(t: TownBuild) -> void:
	for half in 2:
		var middle := Vector3(57.7 if half == 0 else 84.0, 0, 0)
		t.piece("StallCarpets", middle, 0.0, func(k: TownKit) -> void:
			for p in TownPlan.STALLS:
				if (p.x > 72.0) == (half == 1):
					Street.carpet(k, p - middle, M.rainbow((p.x - 46.4) / 42.6), p.x), {"view": TownBuild.NEAR, "shadow": false})
	for p in TownPlan.STALLS:
		t.keep(p.x, p.z, 1.6)


## Lantern posts between the stalls, out of the walkway.
static func _posts(t: TownBuild) -> void:
	for pair: Array in [["PostsWest", 64.0], ["PostsEast", 84.0], ["PostsEnd", 97.6]]:
		t.piece(pair[0], Vector3(pair[1], 0, 0), 0.0, func(k: TownKit) -> void:
			var tone := (float(pair[1]) - 46.4) / 51.0
			for s: float in [-1.0, 1.0]:
				Street.lantern_post(k, Vector3(0, 0, s * 6.35), -s, [M.rainbow(tone), M.rainbow(tone + 0.17), M.rainbow(tone - 0.17)]), {"view": TownBuild.NEAR})
		for s: float in [-1.0, 1.0]:
			t.solid_round(Vector3(pair[1], 0, s * 6.35), 0.6, 2.0)


## Strings of lanterns zigzag from roof to roof, each in its own colour of the rainbow, and
## the paper dragon under them.
static func _lanterns(t: TownBuild) -> void:
	var strings := 12
	for part in 3:
		var middle := Vector3(46.0 + (part * 4 + 2) * 4.3, 0, 0)
		t.piece("Lanterns", middle, 0.0, func(k: TownKit) -> void:
			for i in range(part * 4, part * 4 + 4):
				var side := -1.0 if i % 2 == 0 else 1.0
				var a := Vector3(46.0 + i * 4.3, 7.1, side * 11.2) - middle
				var b := Vector3(46.0 + (i + 1) * 4.3, 7.1, -side * 11.2) - middle
				var col := M.rainbow(float(i) / (strings - 1))
				M.garland(k, a, b, 0.75, 10, [col, col.lightened(0.35)], 1.05, 4), {"open": true, "shadow": false})
	t.piece("PaperDragon", Vector3(70.0, 8.0, 0), 0.0, Street.dragon, {"open": true})


## The round square at the street's end: the lantern tree in its fountain.
static func _square(t: TownBuild) -> void:
	var at := Vector3(104.0, 0, 0)
	t.piece("LanternTree", at, 0.0, Street.tree_foot, {"view": TownBuild.SKYLINE})
	t.piece("LanternTreeCrown", at, 0.0, Street.tree_crown, {"view": TownBuild.SKYLINE, "open": true})
	t.solid_round(at, 2.9, 3.0)
	for s: float in [-1.0, 1.0]:
		var bed := Vector3(101.9, 0, s * 13.0)
		t.piece("FlowerCorner", bed, 0.0, Street.corner, {"view": TownBuild.NEAR})
		t.solid_round(bed, 2.5, 1.0)


## `draw` as it is on the sunny side; on the shady one its paint is lifted.
static func _side(draw: Callable, yaw: float) -> Callable:
	if yaw == 0.0:
		return draw
	return func(k: TownKit) -> void:
		draw.call(k)
		M.lift(k)
