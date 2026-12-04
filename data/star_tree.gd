class_name StarTree
extends RefCounted
## The star tree (ต้นไม้ดาว, the owner's MU-style master tree): every star past Lv.100
## gives one point (★500: 500 points), spent on the nodes of three paths. The tree holds
## TOTAL_ROOM points, almost twice what a ★500 hero earns, so a hero fills about half of
## it: whatever path it goes deep into is what it is good at.
##
## Each path has five ranks. A node of rank 2..5 opens once one node of the rank before
## it in the same path has OPEN_AT points (rank 1 is always open). A node holds up to its
## max (40, the rank-5 nodes 20). The points are kept in the profile's paragon "tree"
## ({node id: points}); the whole tree is given back for gold (reset_cost).

const PATHS := ["เส้นทางนักรบ", "เส้นทางผู้พิทักษ์", "เส้นทางปรมาจารย์"]
const PATH_NOTES := ["โจมตี คริติคอล เจาะเกราะ", "HP ป้องกัน ลดความเสียหาย ดูดเลือด", "คูลดาวน์ ความเร็วสกิล คริติคอล"]
const OPEN_AT := 10
const RANKS := 5

## id: [path, rank, name, share key, share per point, max points].
## The share keys are the ones HeroStats.compute adds up (see StatBuild.EFFECTS).
const NODES := {
	"a1": [0, 1, "พลังโจมตี", "atk", 0.0027, 40],
	"a2": [0, 2, "คริติคอล", "crit", 0.0012, 40],
	"a3": [0, 2, "ความเร็วสกิล", "haste", 0.0012, 40],
	"a4": [0, 3, "ดาเมจคริติคอล", "cdmg", 0.0036, 40],
	"a5": [0, 3, "เจาะเกราะ", "pierce", 0.003, 40],
	"a6": [0, 4, "พลังทำลาย", "atk", 0.0015, 40],
	"a7": [0, 4, "สายตาเหยี่ยว", "crit", 0.0009, 40],
	"a8": [0, 5, "ผู้พิฆาต", "atk", 0.003, 20],
	"d1": [1, 1, "พลังชีวิต", "hp", 0.006, 40],
	"d2": [1, 2, "พลังป้องกัน", "def", 0.0036, 40],
	"d3": [1, 2, "หลบหลีก", "dodge", 0.0009, 40],
	"d4": [1, 3, "ลดความเสียหาย", "guard", 0.0009, 40],
	"d5": [1, 3, "ดูดเลือด", "leech", 0.0003, 40],
	"d6": [1, 4, "กายเหล็ก", "hp", 0.0036, 40],
	"d7": [1, 4, "เกราะหนา", "def", 0.003, 40],
	"d8": [1, 5, "ผู้ไม่มีวันล้ม", "guard", 0.0012, 20],
	"m1": [2, 1, "ลดคูลดาวน์", "cdr", 0.0012, 40],
	"m2": [2, 2, "จังหวะแม่นยำ", "crit", 0.0012, 40],
	"m3": [2, 2, "เร่งจังหวะ", "haste", 0.0012, 40],
	"m4": [2, 3, "คูลดาวน์ขั้นสูง", "cdr", 0.0009, 40],
	"m5": [2, 3, "จุดอ่อน", "cdmg", 0.0036, 40],
	"m6": [2, 4, "พลังแฝง", "atk", 0.0027, 40],
	"m7": [2, 4, "ฟื้นพลัง", "leech", 0.0003, 40],
	"m8": [2, 5, "ปรมาจารย์", "cdr", 0.0018, 20],
}
const SHARE_NAMES := {"atk": "พลังโจมตี", "def": "พลังป้องกัน", "hp": "HP สูงสุด", "mp": "MP สูงสุด", "crit": "คริติคอล",
	"haste": "ความเร็วสกิล", "dodge": "หลบหลีก", "cdmg": "ดาเมจคริติคอล", "pierce": "เจาะเกราะ", "guard": "ลดความเสียหาย",
	"leech": "ดูดเลือด", "cdr": "ลดคูลดาวน์"}
const TOTAL_ROOM := 900
## Gold to give every point back.
const RESET_BASE := 20000
const RESET_PER_POINT := 1000


## The points the tree holds ({id: points}, only known ids, each 0..its max).
static func clean(raw: Variant) -> Dictionary:
	var out := {}
	for id in NODES:
		var v: Variant = (raw as Dictionary).get(id, 0) if raw is Dictionary else 0
		out[id] = clampi(int(v) if (v is int or v is float) else 0, 0, int(NODES[id][5]))
	return out


static func tree_of(profile: Dictionary) -> Dictionary:
	var para: Variant = profile.get("paragon")
	return clean((para as Dictionary).get("tree") if para is Dictionary else null)


static func spent_of(tree: Dictionary) -> int:
	var n := 0
	for id in tree:
		n += maxi(0, int(tree[id]))
	return n


## Points earned at ★`stars`: one a star.
static func earned(stars: int) -> int:
	return clampi(stars, 0, Game.PARAGON_MAX)


## Whether node `id` is open in `tree`.
static func is_open(tree: Dictionary, id: String) -> bool:
	var node: Array = NODES[id]
	if int(node[1]) <= 1:
		return true
	for other in NODES:
		var o: Array = NODES[other]
		if int(o[0]) == int(node[0]) and int(o[1]) == int(node[1]) - 1 and int(tree.get(other, 0)) >= OPEN_AT:
			return true
	return false


## Why node `id` is closed ("" when open).
static func lock_text(tree: Dictionary, id: String) -> String:
	if is_open(tree, id):
		return ""
	var node: Array = NODES[id]
	return "ต้องใส่แต้มสกิลขั้น %d ของเส้นทางนี้ให้ถึง %d ก่อน" % [int(node[1]) - 1, OPEN_AT]


## Spends up to `count` points on `id` within `free`; returns how many went in.
static func spend(tree: Dictionary, id: String, count: int, free: int) -> int:
	if not NODES.has(id) or count <= 0 or not is_open(tree, id):
		return 0
	var put := mini(count, mini(free, int(NODES[id][5]) - int(tree.get(id, 0))))
	if put <= 0:
		return 0
	tree[id] = int(tree.get(id, 0)) + put
	return put


## A rule-abiding tree (repair): points over a node's max, on a closed node, or past what
## `stars` earned come off, the highest ranks first. Idempotent.
static func repair(raw: Variant, stars: int, reserved := 0) -> Dictionary:
	var tree := clean(raw)
	# Closed nodes, from rank 2 up (a node closed by a lower rank's loss goes too).
	for rank in range(2, RANKS + 1):
		for id in NODES:
			if int(NODES[id][1]) == rank and not is_open(tree, id):
				tree[id] = 0
	var over := spent_of(tree) - maxi(0, earned(stars) - reserved)
	for rank in range(RANKS, 0, -1):
		for id in NODES:
			if over <= 0:
				break
			if int(NODES[id][1]) == rank:
				var take := mini(over, int(tree[id]))
				tree[id] = int(tree[id]) - take
				over -= take
	# Taking points can close a node above (rank 1 stays open).
	for rank in range(2, RANKS + 1):
		for id in NODES:
			if int(NODES[id][1]) == rank and not is_open(tree, id):
				tree[id] = 0
	return tree


## The shares a tree gives: {atk, def, hp, ...}.
static func bonus_of(tree: Dictionary) -> Dictionary:
	var out := {}
	for id in NODES:
		var pts := clampi(int(tree.get(id, 0)), 0, int(NODES[id][5]))
		if pts > 0:
			var key := String(NODES[id][3])
			out[key] = float(out.get(key, 0.0)) + float(NODES[id][4]) * pts
	return out


static func bonus(profile: Dictionary) -> Dictionary:
	return bonus_of(tree_of(profile))


static func reset_cost(tree: Dictionary) -> int:
	return RESET_BASE + RESET_PER_POINT * spent_of(tree)


## "พลังโจมตี +0.45% ต่อแต้ม (สูงสุด +18%)".
static func node_text(id: String) -> String:
	var node: Array = NODES[id]
	var per := float(node[4]) * 100.0
	return "%s +%s%% ต่อแต้ม (สูงสุด +%s%%)" % [SHARE_NAMES[node[3]], String.num(per, 3), String.num(per * float(node[5]), 2)]


# --- A world player's or companion's tree ------------------------------------------------

## The order a style fills the tree in: the paths, deepest first, then the next path.
## Inside a path, rank by rank, each rank's nodes in the listed order, each to its max.
const STYLE_PATHS := {
	"บุก": [["a1", "a2", "a3", "a5", "a4", "a6", "a7", "a8"], ["d1", "d2", "d4", "d3", "d5", "d6", "d7", "d8"], ["m1", "m3", "m2", "m5", "m4", "m6", "m7", "m8"]],
	"ถึก": [["d1", "d2", "d4", "d3", "d5", "d6", "d7", "d8"], ["a1", "a2", "a3", "a5", "a4", "a6", "a7", "a8"], ["m1", "m3", "m2", "m5", "m4", "m6", "m7", "m8"]],
	"คริ": [["a1", "a2", "a3", "a4", "a5", "a7", "a6", "a8"], ["m1", "m3", "m2", "m5", "m4", "m6", "m7", "m8"], ["d1", "d2", "d3", "d4", "d5", "d6", "d7", "d8"]],
	"ชำนาญ": [["m1", "m3", "m2", "m5", "m4", "m6", "m7", "m8"], ["a1", "a2", "a3", "a5", "a4", "a6", "a7", "a8"], ["d1", "d2", "d4", "d3", "d5", "d6", "d7", "d8"]],
}


## The tree and skill path a player of `style` and class `cls` has at ★`stars`: the
## skill style (ชำนาญ) grows its SKILL_STYLE_LINES strongest skills first (strength then
## mastery, SkillPath), the rest of the points go down its paths (auto). Every point
## spent, deterministic: {"tree": {...}, "skills": {...}}.
const SKILL_STYLE_LINES := 4


static func auto_all(stars: int, style: String, cls: Variant) -> Dictionary:
	var skills := {}
	var free := earned(stars)
	if style == "ชำนาญ":
		for line in SkillPath.favourite_lines(cls, SKILL_STYLE_LINES):
			free -= SkillPath.spend(skills, cls, String(line), false, SkillPath.STRENGTH_MAX, free)
			free -= SkillPath.spend(skills, cls, String(line), true, SkillPath.MASTERY_MAX, free)
	return {"tree": auto(stars, style, earned(stars) - free), "skills": skills}


## The tree a player of `style` has at ★`stars` (every point spent, less `reserved`
## for its skill path). Deterministic.
static func auto(stars: int, style: String, reserved := 0) -> Dictionary:
	var tree := clean({})
	var free := maxi(0, earned(stars) - reserved)
	for path in STYLE_PATHS.get(style, STYLE_PATHS["บุก"]):
		for id in path:
			free -= spend(tree, String(id), int(NODES[id][5]), free)
			if free <= 0:
				return tree
	return tree
