extends Node3D
## The tutorial's gold arrow on the ground (Tutorial): it lies before a new hero's feet and
## points to the villager, or the camp, the step in progress sends it to; close to it, it
## goes away. A flat unshaded arrow with a dark rim, no shadow, freed with its zone; longer
## than it is wide, so it still points when the camera sees it from low behind the hero.

## How far before the hero it lies, and how near the goal it is no longer needed (metres).
const AHEAD := 2.0
const ARRIVED := 4.0
const GOLD := Color("ffc93c")
const RIM := Color("4a2c08")


func _ready() -> void:
	name = "GuideArrow"
	# [colour, height, head (width, from, to), shaft (width, from, to)], metres along +Z.
	for part in [[RIM, 0.05, Vector3(1.26, 0.0, 1.06), Vector3(0.54, -0.8, 0.2)], [GOLD, 0.075, Vector3(0.94, 0.08, 0.88), Vector3(0.36, -0.71, 0.2)]]:
		var head := PrismMesh.new()
		head.size = Vector3(part[2].x, part[2].z - part[2].y, 0.03)
		var shaft := BoxMesh.new()
		shaft.size = Vector3(part[3].x, part[3].z - part[3].y, 0.03)
		for piece in [[head, part[2]], [shaft, part[3]]]:
			var mi := MeshInstance3D.new()
			mi.mesh = piece[0]
			mi.material_override = MeshKit.toon(part[0], {"unshaded": true})
			mi.rotation_degrees = Vector3(90, 0, 0)
			mi.position = Vector3(0, part[1], (piece[1].y + piece[1].z) * 0.5)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
	visible = false


## Lies before [param from], pointing to [param goal]; on the way through a gate
## ([param passing]) it stays however near that is.
func point(from: Vector3, goal: Vector3, passing := false) -> void:
	var line := goal - from
	line.y = 0.0
	visible = line.length() > (0.3 if passing else ARRIVED)
	if visible:
		line = line.normalized()
		var beat := sin(Time.get_ticks_msec() * 0.006) * 0.12
		global_position = from + line * (AHEAD + beat)
		rotation.y = atan2(line.x, line.z)


# --- The way through the village -----------------------------------------------------------

## The openings between the districts (JapanVillage.wall_runs) and the four sides of the
## plaza's tree: from one to the next the village is walked in straight lines.
const CORNERS: Array[Vector2] = [
	Vector2(-18, 0), Vector2(18, 0), Vector2(0, -22), Vector2(-18, JapanVillage.CROSS_Z), Vector2(18, JapanVillage.CROSS_Z),
	Vector2(-24, -34), Vector2(24, -34), Vector2(0, -9), Vector2(0, 9),
	Vector2(-10, 0), Vector2(10, 0),
]
## Half the plaza's terrace, and how far past a wall's end a line has to pass (metres).
const TERRACE := 4.6
const CLEAR := 0.9
## The warp stone and the notice board stand on the plaza: a line passes them this far off.
const STONES: Array[Vector3] = [JapanVillage.WARP, JapanVillage.NOTICE]
const STONE := 2.1


## The next point to walk straight to on the shortest way from [param from] to [param to]
## through the village: a district's gate, or [param to] itself once nothing stands between.
static func way(from: Vector3, to: Vector3) -> Vector3:
	var points: Array[Vector2] = [Vector2(to.x, to.z)]
	points.append_array(CORNERS)
	var here := Vector2(from.x, from.z)
	if not blocked(here, points[0]):
		return to
	# From the goal backwards (Dijkstra over a dozen points): each one's way to it.
	var far: Array[float] = []
	far.resize(points.size())
	far.fill(INF)
	far[0] = 0.0
	var open := range(points.size())
	while not open.is_empty():
		var k: int = open[0]
		for i: int in open:
			if far[i] < far[k]:
				k = i
		open.erase(k)
		if far[k] == INF:
			break
		for i: int in open:
			var d := far[k] + points[k].distance_to(points[i])
			if d < far[i] and not blocked(points[k], points[i]):
				far[i] = d
	var best := -1
	for i in range(1, points.size()):
		if far[i] == INF or blocked(here, points[i]):
			continue
		if best < 0 or here.distance_to(points[i]) + far[i] < here.distance_to(points[best]) + far[best]:
			best = i
	return to if best < 0 else Vector3(points[best].x, to.y, points[best].y)


## A district wall, the plaza's terrace or one of its stones (unless it is the line's own
## end) stands on the straight line from a to b.
static func blocked(a: Vector2, b: Vector2) -> bool:
	for run in JapanVillage.wall_runs():
		var p: Vector2 = run[0]
		var q: Vector2 = run[1]
		var more := (q - p).normalized() * CLEAR
		if Geometry2D.segment_intersects_segment(a, b, p - more, q + more) != null:
			return true
	for side in [[Vector2(-1, -1), Vector2(1, 1)], [Vector2(-1, 1), Vector2(1, -1)]]:
		if Geometry2D.segment_intersects_segment(a, b, side[0] * TERRACE, side[1] * TERRACE) != null:
			return true
	for stone in STONES:
		var c := Vector2(stone.x, stone.z)
		if a.distance_to(c) > STONE and b.distance_to(c) > STONE and Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c) < STONE:
			return true
	return false
