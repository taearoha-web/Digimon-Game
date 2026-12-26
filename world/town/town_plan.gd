class_name TownPlan
extends RefCounted
## The plan of Mistwood, the town under the Tree of Light: where everything stands. Every
## system that needs a place in the town (the villagers, the world players' stalls and
## errands, the chat, the minimap and the town map, the guide arrow, the festival's
## decorations) reads it here; the scripts in world/town build it (TownBuild).
##
##   centre  ลานพฤกษาแสง: the Tree of Light, a stream round its foot, and the services used
##           every day in four pavilions: the village head (NW), the healer's spring (NE),
##           the vault (SW), the reward shop (SE)
##   E       ถนนตลาดโคมรุ้ง: shop, forge, registry, inn, alchemist, sweets, every stall
##   W       สถาบันเวทและยุทธ์: the academy closes the street; job, skill, the celestial sage
##   N       วิหารดวงดาว: the star temple under its waterfall; the star scholar
##   NE      ลานประตูมิติ: four great gates: tower, raid, dungeon, maze
##   SE      ลานประลองและปราสาทกิลด์: the arena ring, the guild castle and its door
##   SW      หมู่บ้านเห็ดริมทะเลสาบ: mushroom cottages round the lake
##   NW      ป่าเรืองแสง: the glowing wood, its crystal spring, the pet pen
##   S       ถนนประตูเมือง: the flower avenue to the great gate and the meadow
##   and between them, on the rim: ท่าเรือเหาะ (E-NE), ทุ่งลาเวนเดอร์ (E-SE),
##   สวนผลไม้ (S-SE), ทุ่งดอกไม้สายรุ้ง (S-SW)
##
## x runs east, z south, metres; the walkable ground is flat (y 0) everywhere.

## Three times the old village's ground (its radius was 80 m).
const RADIUS := 140.0
const START := Vector3(0, 0, 19)
const GATE := Vector3(0, 0, 126)
## Where someone coming in from the meadow stands: inside the great gate, its portal (outside,
## at GATE.z + 4) behind them and the avenue ahead.
const ARRIVAL := Vector3(0, 0, 114)

# --- The plaza ------------------------------------------------------------------------------
const PLAZA_RADIUS := 26.0
## The tree's round terrace (solid) and the shallow stream round it (walked through).
const TERRACE := 7.2
## The warp crystal and the daily notice board, either side of the plaza's south entry.
const WARP := Vector3(-10, 0, 14)
const NOTICE := Vector3(10, 0, 14)
## The four pavilions; each keeper stands before its own, facing the tree.
const ELDER_HOUSE := Vector3(-21, 0, -21)
const HEAL_SPRING := Vector3(21, 0, -21)
const VAULT := Vector3(-21, 0, 21)
const REWARD_HOUSE := Vector3(21, 0, 21)

# --- Streets --------------------------------------------------------------------------------
## The ring road round the plaza, its gardens between.
const RING_ROAD := 38.0
## Half the paved width of the streets.
const STREET_HALF := 3.2

# --- The market (E) -------------------------------------------------------------------------
const SHOP := Vector3(54, 0, -15)
const FORGE := Vector3(74, 0, -15)
const ALCHEMY := Vector3(94, 0, -15)
const REGISTRY := Vector3(54, 0, 15)
const INN := Vector3(74, 0, 15)
const SWEETS := Vector3(94, 0, 15)
## The market's stall rows stand this far either side of the street's middle: a 10 m
## walkway between the keepers, booths behind them, then room to reach the shop doors.
const STALL_ROW := 5.0

# --- The academy (W) ------------------------------------------------------------------------
const ACADEMY := Vector3(-100, 0, 0)
## The middle and radius of its forecourt.
const ACADEMY_COURT := Vector3(-78, 0, 0)
const ACADEMY_COURT_R := 13.0

# --- The star temple (N) --------------------------------------------------------------------
const TEMPLE := Vector3(0, 0, -108)
const TEMPLE_COURT := Vector3(0, 0, -84)
const TEMPLE_COURT_R := 12.0

# --- The gates (NE) -------------------------------------------------------------------------
const PORTALS := Vector3(66, 0, -66)
const PORTALS_R := 20.0
## role -> where its gate stands, on the far side of the round square; the keeper stands
## 5 m before it, toward the middle.
const PORTAL_GATES := {
	"tower": Vector3(61.1, 0, -84.4), "raid": Vector3(74.0, 0, -83.2),
	"dungeon": Vector3(83.2, 0, -74.0), "maze": Vector3(84.4, 0, -61.1),
}

# --- The arena and the guild castle (SE) ----------------------------------------------------
const RING := Vector3(56, 0, 56)
const RING_R := 9.0
const GUILD_HALL := Vector3(90, 0, 90)
## The door to the guild halls (HallDoor) at the castle's foot, between the registrars.
const HALL_DOOR := Vector3(80, 0, 80)

# --- The lake village (SW) ------------------------------------------------------------------
const LAKE := Vector3(-66, 0, 66)
const LAKE_R := 13.0

# --- The glowing wood (NW) ------------------------------------------------------------------
const SPRING := Vector3(-62, 0, -68)
const PET_PEN := Vector3(-66, 0, -42)

# --- The rim --------------------------------------------------------------------------------
const HARBOUR := Vector3(106, 0, -44)
const LAVENDER := Vector3(104, 0, 44)
const ORCHARD := Vector3(44, 0, 104)
const FLOWERS := Vector3(-44, 0, 104)

## The districts: name, colour, and the area (a circle, else a rect in x / z). The minimap
## and the town map outline them, the signs carry the names; the first one a spot is in
## counts. "spot" is where the way in stands (the town map's quick walk ends there).
const DISTRICTS := [
	{"id": "plaza", "name": "ลานพฤกษาแสง", "center": Vector2(0, 0), "radius": 26.0, "color": Color("ffd977"), "spot": Vector3(0, 0, 19)},
	{"id": "market", "name": "ถนนตลาดโคมรุ้ง", "center": Vector2(76, 0), "rect": Rect2(42, -24, 70, 48), "color": Color("ffb04a"), "spot": Vector3(46, 0, 0)},
	{"id": "academy", "name": "สถาบันเวทและยุทธ์", "center": Vector2(-76, 0), "rect": Rect2(-114, -24, 72, 48), "color": Color("6f8cff"), "spot": Vector3(-68, 0, 0)},
	{"id": "temple", "name": "วิหารดวงดาว", "center": Vector2(0, -82), "rect": Rect2(-24, -124, 48, 80), "color": Color("b58cff"), "spot": Vector3(0, 0, -76)},
	{"id": "portals", "name": "ลานประตูมิติ", "center": Vector2(66, -66), "radius": 26.0, "color": Color("4fe0ff"), "spot": Vector3(56, 0, -56)},
	{"id": "arena", "name": "ลานประลองและปราสาทกิลด์", "center": Vector2(72, 72), "radius": 32.0, "color": Color("ff6a7a"), "spot": Vector3(43, 0, 43)},
	{"id": "lake", "name": "หมู่บ้านเห็ดริมทะเลสาบ", "center": Vector2(-66, 66), "radius": 30.0, "color": Color("63d6c4"), "spot": Vector3(-48, 0, 48)},
	{"id": "forest", "name": "ป่าเรืองแสง", "center": Vector2(-64, -58), "radius": 30.0, "color": Color("7fe07a"), "spot": Vector3(-46, 0, -46)},
	{"id": "avenue", "name": "ถนนประตูเมือง", "center": Vector2(0, 84), "rect": Rect2(-18, 42, 36, 90), "color": Color("ff9ac8"), "spot": Vector3(0, 0, 112)},
	{"id": "harbour", "name": "ท่าเรือเหาะ", "center": Vector2(106, -44), "radius": 17.0, "color": Color("9ad4ff"), "spot": Vector3(98, 0, -40)},
	{"id": "lavender", "name": "ทุ่งลาเวนเดอร์", "center": Vector2(104, 44), "radius": 17.0, "color": Color("b79aff"), "spot": Vector3(96, 0, 40)},
	{"id": "orchard", "name": "สวนผลไม้ทองคำ", "center": Vector2(44, 104), "radius": 17.0, "color": Color("ffc25a"), "spot": Vector3(38, 0, 96)},
	{"id": "flowers", "name": "ทุ่งดอกไม้สายรุ้ง", "center": Vector2(-44, 104), "radius": 17.0, "color": Color("ff8ab8"), "spot": Vector3(-38, 0, 96)},
]
## Where world players keep their stalls (WorldPresence): only on the market street, two
## rows facing the walkway, each in front of its own booth, clear of the shop doors.
const STALLS: Array[Vector3] = [
	Vector3(46.4, 0, -STALL_ROW), Vector3(49.2, 0, -STALL_ROW), Vector3(59.0, 0, -STALL_ROW), Vector3(61.8, 0, -STALL_ROW), Vector3(66.2, 0, -STALL_ROW),
	Vector3(69.0, 0, -STALL_ROW), Vector3(79.0, 0, -STALL_ROW), Vector3(81.8, 0, -STALL_ROW), Vector3(86.2, 0, -STALL_ROW), Vector3(89.0, 0, -STALL_ROW),
	Vector3(46.4, 0, STALL_ROW), Vector3(49.2, 0, STALL_ROW), Vector3(59.0, 0, STALL_ROW), Vector3(61.8, 0, STALL_ROW), Vector3(66.2, 0, STALL_ROW),
	Vector3(69.0, 0, STALL_ROW), Vector3(79.0, 0, STALL_ROW), Vector3(81.8, 0, STALL_ROW), Vector3(86.2, 0, STALL_ROW), Vector3(89.0, 0, STALL_ROW),
]
## The promenade round the outer districts (closed): from one to the next without going back
## to the plaza.
const PROMENADE: Array[Vector2] = [
	Vector2(0, -84), Vector2(34, -92), Vector2(56, -72), Vector2(66, -66), Vector2(84, -50), Vector2(98, -40), Vector2(108, -20), Vector2(108, 0),
	Vector2(108, 20), Vector2(96, 40), Vector2(84, 58), Vector2(72, 72), Vector2(58, 84), Vector2(38, 96), Vector2(18, 100), Vector2(0, 100),
	Vector2(-18, 100), Vector2(-38, 96), Vector2(-52, 90), Vector2(-68, 86), Vector2(-86, 68), Vector2(-88, 46), Vector2(-82, 22), Vector2(-78, 0),
	Vector2(-82, -22), Vector2(-90, -40), Vector2(-86, -62), Vector2(-70, -80), Vector2(-52, -82), Vector2(-34, -92), Vector2(0, -84),
]


## The way a stall at `spot` faces: across the market street, onto the walkway.
static func stall_face(spot: Vector3) -> Vector3:
	return Vector3(0, 0, -signf(spot.z) if spot.z != 0.0 else 1.0)


## The district `spot` stands in (its DISTRICTS entry), or {} between them.
static func district_at(spot: Vector3) -> Dictionary:
	var p := Vector2(spot.x, spot.z)
	for d in DISTRICTS:
		if d.has("radius"):
			if p.distance_to(d.center) <= float(d.radius):
				return d
		elif (d.rect as Rect2).has_point(p):
			return d
	return {}


static func district(id: String) -> Dictionary:
	for d in DISTRICTS:
		if d.id == id:
			return d
	return {}


## Where a pavilion's keeper stands: before it, toward the tree.
static func before(house: Vector3, metres := 8.5) -> Vector3:
	return house - house.normalized() * metres


## Where the keeper of a gate of the round square stands (PORTAL_GATES).
static func gate_keeper(role: String) -> Vector3:
	var gate: Vector3 = PORTAL_GATES[role]
	return gate + (PORTALS - gate).normalized() * 5.0


## The streets' middles: the first four run out of the plaza to the gate, the temple, the
## market's end and the academy; then the diagonals, the ring road and the promenade.
static func paths() -> Array[PackedVector2Array]:
	var ring := PackedVector2Array()
	for i in 49:
		ring.append(Vector2.from_angle(TAU * i / 48.0) * RING_ROAD)
	return [
		PackedVector2Array([Vector2(0, GATE.z + 8.0), Vector2(0, 20)]),
		PackedVector2Array([Vector2(0, -20), Vector2(0, TEMPLE.z + 12.0)]),
		PackedVector2Array([Vector2(20, 0), Vector2(116, 0)]),
		PackedVector2Array([Vector2(-20, 0), Vector2(ACADEMY.x + 12.0, 0)]),
		PackedVector2Array([Vector2(27, -27), Vector2(PORTALS.x, PORTALS.z)]),
		PackedVector2Array([Vector2(27, 27), Vector2(48, 48)]),
		PackedVector2Array([Vector2(66, 66), Vector2(82, 82)]),
		PackedVector2Array([Vector2(-27, 27), Vector2(-54, 54)]),
		PackedVector2Array([Vector2(-27, -27), Vector2(-54, -54), Vector2(-60, -60)]),
		ring,
		PackedVector2Array(PROMENADE),
	]


## The squares paved round: [x, z, radius].
static func squares() -> Array[Vector3]:
	return [Vector3(0, 0, PLAZA_RADIUS), Vector3(ACADEMY_COURT.x, ACADEMY_COURT.z, ACADEMY_COURT_R), Vector3(TEMPLE_COURT.x, TEMPLE_COURT.z, TEMPLE_COURT_R),
		Vector3(PORTALS.x, PORTALS.z, PORTALS_R), Vector3(RING.x, RING.z, 14.0), Vector3(HALL_DOOR.x, HALL_DOOR.z, 9.0),
		Vector3(HARBOUR.x, HARBOUR.z, 11.0)]


## Distance from `p` to the nearest street's middle, less the street's half width: below 0
## on a street or a square.
static func off_street(p: Vector2) -> float:
	var best := INF
	for s in squares():
		best = minf(best, p.distance_to(Vector2(s.x, s.y)) - s.z)
	# The market street is paved from booth to booth.
	if p.x > 40.0 and p.x < 114.0:
		best = minf(best, absf(p.y) - 10.5)
	for path in paths():
		for i in path.size() - 1:
			best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, path[i], path[i + 1])) - STREET_HALF)
	return best


# --- Finding the way --------------------------------------------------------------------------

## What is solid in the town, as TownBuild put it there: [centre (x, z), half size, yaw] of a
## box, or [centre, radius] of a round one. Empty until the town is built.
static var solids: Array = []
## How far past a solid thing a line has to pass (metres).
const CLEAR := 0.75
static var _nodes: Array[Vector2] = []
static var _links: Array = []


## Something solid stands on the straight line from a to b (one that holds an end of the
## line, or stands closer to it than CLEAR, is not in the way there).
static func blocked(a: Vector2, b: Vector2) -> bool:
	for s in solids:
		var c: Vector2 = s[0]
		if s.size() == 2:
			var r: float = float(s[1]) + CLEAR
			if a.distance_to(c) > r and b.distance_to(c) > r and Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c) < r:
				return true
			continue
		var half: Vector2 = s[1] + Vector2(CLEAR, CLEAR)
		if Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c) > half.length():
			continue
		var turn: float = s[2]
		var p := (a - c).rotated(turn)
		var q := (b - c).rotated(turn)
		var box := Rect2(-half, half * 2.0)
		if box.has_point(p) or box.has_point(q):
			continue
		for e in [[Vector2(-1, -1), Vector2(1, -1)], [Vector2(1, -1), Vector2(1, 1)], [Vector2(1, 1), Vector2(-1, 1)], [Vector2(-1, 1), Vector2(-1, -1)]]:
			if Geometry2D.segment_intersects_segment(p, q, e[0] * half, e[1] * half) != null:
				return true
	return false


## The corners the ways through the town turn at (points along the streets), and which see
## each other; worked out once for a built town ([method survey] starts again).
static func _survey() -> void:
	var raw: Array[Vector2] = [Vector2(-10.5, 0), Vector2(10.5, 0), Vector2(0, -10.5), Vector2(0, 10.5)]
	for k in 8:
		raw.append(Vector2.from_angle(TAU * (k + 0.5) / 8.0) * 13.0)
		raw.append(Vector2.from_angle(TAU * k / 8.0) * (RING_ROAD if k % 2 else 30.0))
	for k in 16:
		raw.append(Vector2.from_angle(TAU * (k + 0.5) / 16.0) * RING_ROAD)
	for path in paths():
		if path.size() > 40:
			continue
		for i in path.size() - 1:
			var steps := maxi(1, int(ceil(path[i].distance_to(path[i + 1]) / 16.0)))
			for j in steps + 1:
				raw.append(path[i].lerp(path[i + 1], float(j) / steps))
	_nodes = []
	for p in raw:
		var ok := true
		for q in _nodes:
			if q.distance_to(p) < 3.0:
				ok = false
				break
		if ok and not _inside(p):
			_nodes.append(p)
	_links = []
	for i in _nodes.size():
		_links.append([])
	for i in _nodes.size():
		for j in range(i + 1, _nodes.size()):
			var d := _nodes[i].distance_to(_nodes[j])
			if d < 34.0 and not blocked(_nodes[i], _nodes[j]):
				_links[i].append([j, d])
				_links[j].append([i, d])


static func _inside(p: Vector2) -> bool:
	for s in solids:
		if s.size() == 2:
			if p.distance_to(s[0]) < float(s[1]) + 0.4:
				return true
		elif Rect2(-(s[1] as Vector2) - Vector2(0.4, 0.4), (s[1] as Vector2) * 2.0 + Vector2(0.8, 0.8)).has_point((p - (s[0] as Vector2)).rotated(s[2])):
			return true
	return false


## Forgets the last town's ways (TownBuild, when a new town is done).
static func survey(p_solids: Array) -> void:
	solids = p_solids
	_nodes = []
	_links = []


## The points to walk through from `from` to `to`, the last one `to` itself.
static func route(from: Vector3, to: Vector3) -> Array[Vector3]:
	var a := Vector2(from.x, from.z)
	var b := Vector2(to.x, to.z)
	if not blocked(a, b):
		return [to]
	if _nodes.is_empty():
		_survey()
	# From the goal backwards (Dijkstra): each corner's way to it.
	var n := _nodes.size()
	var far := PackedFloat32Array()
	var next := PackedInt32Array()
	far.resize(n)
	far.fill(INF)
	next.resize(n)
	next.fill(-1)
	for i in n:
		var d := _nodes[i].distance_to(b)
		if d < 40.0 and not blocked(_nodes[i], b):
			far[i] = d
	var open := {}
	for i in n:
		if far[i] < INF:
			open[i] = true
	while not open.is_empty():
		var k := -1
		for i: int in open:
			if k < 0 or far[i] < far[k]:
				k = i
		open.erase(k)
		for link in _links[k]:
			var d: float = far[k] + link[1]
			if d < far[link[0]] - 0.001:
				far[link[0]] = d
				next[link[0]] = k
				open[link[0]] = true
	var best := -1
	for i in n:
		if far[i] == INF or a.distance_to(_nodes[i]) > 45.0:
			continue
		if (best < 0 or a.distance_to(_nodes[i]) + far[i] < a.distance_to(_nodes[best]) + far[best]) and not blocked(a, _nodes[i]):
			best = i
	if best < 0:
		return [to]
	var points: Array[Vector2] = [_nodes[best]]
	while next[best] >= 0:
		best = next[best]
		points.append(_nodes[best])
	points.append(b)
	# Pull the string tight: skip a corner whenever the one after it can be seen.
	var out: Array[Vector3] = []
	var here := a
	var i := 0
	while i < points.size():
		var j := points.size() - 1
		while j > i and blocked(here, points[j]):
			j -= 1
		here = points[j]
		out.append(Vector3(here.x, to.y, here.y))
		i = j + 1
	return out


## The next point to walk straight to on the way from `from` to `to`.
static func way(from: Vector3, to: Vector3) -> Vector3:
	return route(from, to)[0]
