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
## The door to the guild halls (HallDoor) at the castle's foot, between the registrars; it
## looks at the plaza.
const HALL_DOOR := Vector3(80, 0, 80)
const HALL_DOOR_YAW := -PI * 0.75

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

## Where someone out for a stroll stops to look (WorldPresence's strolling players, the chat's
## "which place is pretty"): the spot and what it looks at. The plaza and the market come more
## than once, so more people stand there.
const SIGHTS := [
	{"id": "plaza", "at": Vector3(14, 0, 4), "face": Vector3(0, 0, 0)},
	{"id": "plaza", "at": Vector3(-14, 0, 4), "face": Vector3(0, 0, 0)},
	{"id": "plaza", "at": Vector3(4, 0, -16), "face": Vector3(0, 0, 0)},
	{"id": "market", "at": Vector3(43, 0, -1.5), "face": Vector3(76, 0, 0)},
	{"id": "market", "at": Vector3(98, 0, 1.5), "face": Vector3(76, 0, 0)},
	{"id": "academy", "at": Vector3(-69, 0, 3), "face": ACADEMY},
	{"id": "temple", "at": Vector3(4, 0, -77), "face": TEMPLE},
	{"id": "portals", "at": Vector3(57, 0, -60), "face": Vector3(74.0, 0, -83.2)},
	{"id": "arena", "at": Vector3(68, 0, 66), "face": RING},
	{"id": "lake", "at": Vector3(-48, 0, 48), "face": LAKE},
	{"id": "forest", "at": Vector3(-52, 0, -52), "face": SPRING},
	{"id": "avenue", "at": Vector3(1.5, 0, 98), "face": Vector3(0, 0, 0)},
	{"id": "harbour", "at": Vector3(98, 0, -40), "face": HARBOUR},
	{"id": "lavender", "at": Vector3(96, 0, 40), "face": LAVENDER},
	{"id": "orchard", "at": Vector3(38, 0, 96), "face": ORCHARD},
	{"id": "flowers", "at": Vector3(-38, 0, 96), "face": FLOWERS},
]


## Where somebody stands at sight `k` of SIGHTS (`salt`: whoever it is, so two never share one
## spot), and the way they look.
static func sight_spot(k: int, salt := 0) -> Vector3:
	var s: Dictionary = SIGHTS[posmod(k, SIGHTS.size())]
	var at: Vector3 = s.at
	var ahead := (s.face as Vector3 - at).normalized()
	var side := Vector3(ahead.z, 0, -ahead.x)
	return free_near(at + side * (float(posmod(salt, 5)) - 2.0) * 0.8 - ahead * float(posmod(salt / 5, 2)) * 1.2, 0.5)


static func sight_face(k: int) -> Vector3:
	var s: Dictionary = SIGHTS[posmod(k, SIGHTS.size())]
	return (s.face as Vector3 - s.at as Vector3).normalized()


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


## What else is solid under `root`, in the form of `solids`: every shape a walker bumps into
## that TownBuild did not put there itself (`but`, its own body): the board, the warp crystal,
## the pet pen's fence, the festival's snowmen, a planted tree. A thing overhead and the floor
## are none.
static func standing(root: Node, but: Node = null) -> Array:
	var out: Array = []
	for node in root.find_children("*", "CollisionShape3D", true, false):
		var at := node as CollisionShape3D
		var body := at.get_parent() as StaticBody3D
		if body == null or body == but or body.collision_layer & 1 == 0 or at.disabled:
			continue
		var where := at.global_transform
		var c := Vector2(where.origin.x, where.origin.z)
		var size := where.basis.get_scale()
		var tall := 0.0
		var found: Array = []
		if at.shape is BoxShape3D:
			var whole := (at.shape as BoxShape3D).size * size
			tall = whole.y
			found = [c, Vector2(whole.x, whole.z) * 0.5, where.basis.get_euler().y]
		elif at.shape is CylinderShape3D:
			tall = (at.shape as CylinderShape3D).height * size.y
			found = [c, (at.shape as CylinderShape3D).radius * size.x]
		elif at.shape is CapsuleShape3D:
			tall = (at.shape as CapsuleShape3D).height * size.y
			found = [c, (at.shape as CapsuleShape3D).radius * size.x]
		elif at.shape is SphereShape3D:
			tall = (at.shape as SphereShape3D).radius * 2.0 * size.y
			found = [c, (at.shape as SphereShape3D).radius * size.x]
		if not found.is_empty() and where.origin.y - tall * 0.5 < 1.6:
			out.append(found)
	return out


## Something solid stands on the straight line from a to b, or closer to it than CLEAR. An
## end of the line may stand closer than that (somebody leaning on a wall): then only the
## solid itself is in the way; one that holds an end of the line never is.
static func blocked(a: Vector2, b: Vector2) -> bool:
	for s in solids:
		var c: Vector2 = s[0]
		var near := Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c)
		if s.size() == 2:
			var r: float = s[1]
			if near >= r + CLEAR:
				continue
			var end := minf(a.distance_to(c), b.distance_to(c))
			if end > r + CLEAR or (end > r and near < r):
				return true
			continue
		var solid: Vector2 = s[1]
		if near > solid.length() + CLEAR * 1.5:
			continue
		var turn: float = s[2]
		var p := (a - c).rotated(turn)
		var q := (b - c).rotated(turn)
		var half := solid + Vector2(CLEAR, CLEAR)
		var box := Rect2(-half, half * 2.0)
		if box.has_point(p) or box.has_point(q):
			half = solid
			box = Rect2(-half, half * 2.0)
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
		if ok and not _inside(p, CLEAR):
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
	# Corners shut in somewhere, that nobody comes to from the plaza, lead nowhere.
	var start := Vector2(START.x, START.z)
	var open: Array[int] = []
	var seen := {}
	for i in _nodes.size():
		if _nodes[i].distance_to(start) < 25.0 and not blocked(start, _nodes[i]):
			open.append(i)
			seen[i] = true
	while not open.is_empty():
		for link in _links[open.pop_back()]:
			if not seen.has(link[0]):
				seen[link[0]] = true
				open.append(link[0])
	for i in _nodes.size():
		if not seen.has(i):
			_links[i] = []


static func _inside(p: Vector2, room := 0.4) -> bool:
	for s in solids:
		if s.size() == 2:
			if p.distance_to(s[0]) < float(s[1]) + room:
				return true
		elif Rect2(-(s[1] as Vector2) - Vector2(room, room), (s[1] as Vector2) * 2.0 + Vector2(room, room) * 2.0).has_point((p - (s[0] as Vector2)).rotated(s[2])):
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


## The next point to walk straight to on the way from `from` to `to` (someone who walks it
## keeps a TownWalk instead: that looks the way up now and then, not at every step).
static func way(from: Vector3, to: Vector3) -> Vector3:
	return route(from, to)[0]


## Works out the streets' corners now (Zone, once everything stands) rather than at the
## first way asked for in play.
static func learn_ways() -> void:
	if _nodes.is_empty():
		_survey()


## Metres to walk from `from` to `to`.
static func walk_length(from: Vector3, to: Vector3) -> float:
	var total := 0.0
	var here := Vector2(from.x, from.z)
	for p in route(from, to):
		total += here.distance_to(Vector2(p.x, p.z))
		here = Vector2(p.x, p.z)
	return total


## Free ground at `spot` or the nearest to it: nothing solid within `room` metres, and no
## closed corner (behind a counter, inside a ring of stands): the streets can be walked to
## from it.
static func free_near(spot: Vector3, room := 0.8) -> Vector3:
	var at := Vector2(spot.x, spot.z)
	for ring in 12:
		for k in (1 if ring == 0 else 12):
			var p := at + Vector2.from_angle(TAU * k / 12.0) * float(ring)
			if p.length() < RADIUS - 4.0 and not _inside(p, room) and _on_a_way(p):
				return Vector3(p.x, spot.y, p.y)
	return START


## A corner of the streets (_survey) can be walked straight to from `p`.
static func _on_a_way(p: Vector2) -> bool:
	return _nodes.is_empty() or range(_nodes.size()).any(func(i: int) -> bool: return not _links[i].is_empty() and _nodes[i].distance_to(p) < 40.0 and not blocked(p, _nodes[i]))


## The spot before villager `npc` where one stands to talk to it, looking back at it. `face`:
## the way it looks (radians).
static func talk_spot(npc: Vector3, face: float, metres := 2.2) -> Vector3:
	return free_near(npc + Vector3(sin(face), 0, cos(face)) * metres)
