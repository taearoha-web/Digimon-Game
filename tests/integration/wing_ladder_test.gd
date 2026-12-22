extends Node
## Every class's wings climb: from Lv.100 to 100 stars, the Dragon God's (★300), the
## heavenly pair (★500) and Chatur's, each pair reaches farther (corner to corner) and covers more
## of the picture from behind than the one before it, and no two classes share a Dragon God pair.
##   XDG_DATA_HOME=$(mktemp -d) godot --headless --path . res://tests/integration/wing_ladder_test.tscn [-- class,class]
## Prints a line a class: width x height in metres on the hero and the silhouette in m2.
const TIERS := ["lv100", "star100", "dragon", "heaven", "chatur"]
## A pair's silhouette is at least this many times the last tier's, its reach too.
const GROWS := 1.08
const REACHES := 1.02
## Metres on the hero to a unit of the chibi's model space, and the grid the shape is drawn on.
const HERO := 2.45
const CELL := 0.04
const GRID := 200

var checks := 0
var failures := 0


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("  FAIL ", what)


static func pair(cls: String, tier: String) -> Node3D:
	match tier:
		"lv100": return GearKit.wings(cls)
		"star100": return StarWingData.build(cls)
		"dragon": return DragonWingArt.build(cls, true)
		"heaven": return Star500WingArt.build(cls, true)
	return ChaturWingArt.build(cls, true)


## {"w", "h", "area"} of the pair standing open, seen from behind.
static func shape(root: Node3D) -> Dictionary:
	var hits := PackedByteArray()
	hits.resize(GRID * GRID)
	var lo := Vector2.INF
	var hi := -Vector2.INF
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if not mi.visible or not mi.mesh is ArrayMesh:
			continue
		var xf := Transform3D.IDENTITY
		var up: Node = mi
		while up != root and up is Node3D:
			xf = (up as Node3D).transform * xf
			up = up.get_parent()
		for s in mi.mesh.get_surface_count():
			var arrays := mi.mesh.surface_get_arrays(s)
			var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var flat := PackedVector2Array()
			for v in at:
				var p := xf * v * HERO
				flat.append(Vector2(p.x, p.y))
				lo = lo.min(flat[-1])
				hi = hi.max(flat[-1])
			var order: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(at.size()))
			for t in range(0, order.size() - 2, 3):
				_fill(hits, flat[order[t]], flat[order[t + 1]], flat[order[t + 2]])
	return {"w": hi.x - lo.x, "h": hi.y - lo.y, "area": hits.count(1) * CELL * CELL}


static func _fill(hits: PackedByteArray, a: Vector2, b: Vector2, c: Vector2) -> void:
	var off := Vector2(GRID * 0.5, GRID * 0.3)
	a = a / CELL + off
	b = b / CELL + off
	c = c / CELL + off
	var lo := a.min(b).min(c).floor()
	var hi := a.max(b).max(c).ceil()
	for y in range(maxi(int(lo.y), 0), mini(int(hi.y), GRID - 1) + 1):
		for x in range(maxi(int(lo.x), 0), mini(int(hi.x), GRID - 1) + 1):
			if hits[y * GRID + x] == 0 and Geometry2D.point_is_inside_triangle(Vector2(x + 0.5, y + 0.5), a, b, c):
				hits[y * GRID + x] = 1


func _ready() -> void:
	Game.set_process(false)
	var only := OS.get_cmdline_user_args()
	var dragons := {}
	for id in ClassData.IDS:
		var cls := String(id)
		if only.size() > 0 and not cls in only[0].split(","):
			continue
		var line := "%-10s" % cls
		var last := {}
		for tier in TIERS:
			var art := pair(cls, tier)
			add_child(art)
			await get_tree().process_frame
			var player := art.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if player != null and player.has_animation("Idle"):
				player.play("Idle")
				player.seek(0.0, true)
				player.pause()
			var now := shape(art)
			line += " | %s %.2fx%.2f %.2f" % [tier, now.w, now.h, now.area]
			if not last.is_empty():
				check(now.area >= last.area * GROWS, "%s: %s covers more than the tier below (%.2f after %.2f m2)" % [cls, tier, now.area, last.area])
				var far := Vector2(now.w, now.h).length()
				var was := Vector2(last.w, last.h).length()
				check(far >= was * REACHES, "%s: %s reaches farther than the tier below (%.2f after %.2f m)" % [cls, tier, far, was])
			last = now
			if tier == "dragon":
				var key := "%.2f %.2f %.2f" % [now.w, now.h, now.area]
				check(not dragons.has(key), "%s: a Dragon God pair of its own, not the %s's" % [cls, dragons.get(key, "")])
				dragons[key] = cls
			art.queue_free()
		print(line)
	print("WING LADDER: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(1 if failures else 0)
