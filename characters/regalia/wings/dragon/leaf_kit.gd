extends RefCounted
## Leaves, blades and petal-hemmed membranes for the Dragon God pairs of the summoner and
## the archer: every piece carries a metal rim and a dark ink line inside it, its ridge
## towards the hero's rear (-z), where the camera sits.
const REAR := Vector3(0, 0, -1)


## A curved leaf or blade along [param path], [param left] and [param right] its half
## widths at each point; [param rim] metal wide enough to read from the camera.
static func leaf(b: Dictionary, path: Array, left: Array, right: Array, ramp: Array, rim: Color, ink: Color, edge := 0.022, bulge := 0.05) -> void:
	var pts := []
	var cols := []
	var n := path.size()
	for i in n:
		var along: Vector3 = (path[mini(i + 1, n - 1)] - path[maxi(i - 1, 0)]).normalized()
		var side := REAR.cross(along).normalized()
		var u := float(i) / (n - 1)
		var fill := Tailor.shade(ramp, u)
		var line := []
		for q in [[-1.0, 1.0], [-1.0, 0.0], [-1.0, -0.7], [0.0, 0.0], [1.0, -0.7], [1.0, 0.0], [1.0, 1.0]]:
			var half: float = right[i] if q[0] < 0.0 else left[i]
			var m := minf(edge, half * 0.4)
			var x: float = half - m * (1.0 - float(q[1])) if q[0] != 0.0 else 0.0
			var high := bulge * minf(1.0, half * 9.0) if q[0] == 0.0 else 0.0
			line.append(path[i] + side * float(q[0]) * x + REAR * high)
		pts.append(line)
		cols.append([rim, rim.darkened(0.1), ink, fill.lightened(0.14), ink, rim.darkened(0.1), rim])
		cols[-1][2] = fill.lerp(ink, 0.55 * (1.0 - 0.7 * u))
		cols[-1][4] = fill.lerp(ink, 0.3 * (1.0 - 0.7 * u))
	Tailor.sheet(b, pts, cols, path[n / 2] - REAR * 2.0)


## A straight leaf from [param at] along [param dir], widest a third of the way down.
static func quill(b: Dictionary, at: Vector3, dir: Vector3, length: float, width: float, ramp: Array, rim: Color, ink: Color, bend := 0.0, rows := 5, edge := 0.02) -> void:
	var side := REAR.cross(dir).normalized()
	var path := []
	var half := []
	for i in rows + 1:
		var u := float(i) / rows
		path.append(at + dir * length * u + side * bend * u * u)
		half.append(width * 0.5 * pow(sin(PI * pow(lerpf(0.16, 1.0, u), 0.8)), 0.75))
	leaf(b, path, half, half, ramp, rim, ink, edge, width * 0.16)


## The point [param u] of the way along [param path]; past its end it goes on straight.
static func along(path: Array, u: float) -> Vector3:
	var f := maxf(u, 0.0) * (path.size() - 1)
	var i := mini(int(f), path.size() - 2)
	return (path[i] as Vector3) + ((path[i + 1] as Vector3) - path[i]) * (f - i)


## The skin between two spars, its hem drawn out to a petal's tip: [param short] of the
## spars' length at the spars, [param long] at the tip.
static func petal(b: Dictionary, one: Array, two: Array, ramp: Array, rim: Color, ink: Color, short := 0.9, long := 1.25, from := 0.1, sag := 0.05) -> void:
	var pts := []
	var cols := []
	const ACROSS := [0.0, 0.1, 0.3, 0.52, 0.72, 0.9, 1.0]
	const HEM := [0.0, 0.26, 0.62, 1.0, 0.7, 0.32, 0.0]
	const TINT := [-0.5, -0.12, 0.1, 0.24, 0.0, -0.18, -0.5]
	for u: float in [0.0, 0.25, 0.5, 0.72, 0.88, 0.93, 0.945, 1.0]:
		var line := []
		var tint := []
		for j in ACROSS.size():
			var v: float = ACROSS[j]
			var reach := lerpf(from, lerpf(short, long, HEM[j]), u)
			line.append(along(one, reach).lerp(along(two, reach), v) + REAR * (sag * sin(PI * v) * u - 0.012))
			var fill := Tailor.shade(ramp, u)
			var t: float = TINT[j]
			fill = fill.lerp(ink, -t) if t < 0.0 else fill.lightened(t)
			if u > 0.94:
				fill = rim
			elif u > 0.9:
				fill = ink
			tint.append(fill)
		pts.append(line)
		cols.append(tint)
	Tailor.sheet(b, pts, cols, along(one, 0.6).lerp(along(two, 0.6), 0.5) - REAR * 3.0)


## A line of light along [param path], thickest in its middle.
static func vein(b: Dictionary, path: Array, wide: float, color: Color) -> void:
	var half := []
	for i in path.size():
		half.append(wide * sin(PI * lerpf(0.12, 1.0, float(i) / (path.size() - 1))))
	var pts := []
	var cols := []
	for i in path.size():
		var way: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var side := REAR.cross(way).normalized()
		pts.append([path[i] - side * half[i], path[i] + REAR * wide * 0.5, path[i] + side * half[i]])
		cols.append([color, color.lightened(0.4), color])
	Tailor.sheet(b, pts, cols, path[0] - REAR * 2.0, true)


## A tapering spar (antler, horn) through [param points].
static func spar(b: Dictionary, points: Array, thick: float, ramp: Array, steps := 3, sides := 6, root := 0.75) -> Array:
	var path := Tailor.curve(points, steps)
	var radii := []
	for i in path.size():
		var u := float(i) / (path.size() - 1)
		radii.append(thick * lerpf(root, 1.0, minf(u * 4.0, 1.0)) * (1.0 - pow(u, 1.7)) + 0.003)
	Tailor.horn(b, path, radii, ramp, false, sides)
	return path


## A ring of metal round a spar at [param u] of its way.
static func band(b: Dictionary, path: Array, u: float, r: float, color: Color) -> void:
	var at := along(path, u)
	var way := (along(path, u + 0.04) - at).normalized()
	Tailor.horn(b, [at - way * r * 0.5, at, at + way * r * 0.5], [r * 0.8, r, r * 0.8], [color.darkened(0.15), color.lightened(0.25), color.darkened(0.15)], false, 6)
