extends RefCounted
## Blades, spars and membranes with a crisp metal edge, for the great pairs of the Dark
## Lord and the mechanic: the right-hand wing, out along +x, its lit side to the back (-z).
const REAR := Vector3(0, 0, -1)


static func way(deg: float) -> Vector3:
	return Vector3(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)), 0)


## A line bowed from [param from] to [param to]: [param bow] of its length, to its left.
static func bent(from: Vector3, to: Vector3, bow: float, u: float) -> Vector3:
	var d := to - from
	var mid := from.lerp(to, 0.5) + Vector3(-d.y, d.x, 0) * bow
	return from.lerp(mid, u).lerp(mid.lerp(to, u), u)


## A feather or blade from [param at] along [param dir]: [param half] its half width at even
## steps, [param ramp] its colours to the tip, [param rim] the edge [param edge] wide.
static func vane(b: Dictionary, at: Vector3, dir: Vector3, long: float, half: Array, ramp: Array, rim: Variant = null, edge := 0.03, ridge := 0.05, sway := 0.0, glow := false) -> void:
	var side := Vector3(dir.y, -dir.x, 0)
	var n := half.size()
	var pts := []
	var cols := []
	var rims := [[], []]
	var gilt := []
	for i in n:
		var u := float(i) / (n - 1)
		var mid := at + dir * long * u + side * sway * u * u
		var w: float = half[i]
		var fill := Tailor.shade(ramp, u)
		pts.append([mid - side * w, mid + REAR * ridge * minf(1.0, w / maxf(half.max(), 0.001) + 0.15), mid + side * w])
		cols.append([fill.darkened(0.14), fill.lightened(0.1), fill])
		if rim is Color:
			var far := mid + (dir * edge * 1.8 if i == n - 1 else Vector3.ZERO)
			var out := edge if i < n - 1 else 0.0
			rims[0].append([mid - side * w, far - side * (w + out)])
			rims[1].append([mid + side * w, far + side * (w + out)])
			gilt.append([rim, (rim as Color).darkened(0.12)])
	var inside := at + dir * long * 0.4 - REAR * 4.0
	Tailor.sheet(b, pts, cols, inside, glow)
	if rim is Color:
		for strip: Array in rims:
			Tailor.sheet(b, strip, gilt, inside, glow)


## A skin between two lines (each an Array of points, equal in number), its hem drawn in by
## [param scoop] (out by it, negative) and bound in [param hem] and [param ink].
static func skin(b: Dictionary, one: Array, two: Array, ramp: Array, hem: Color, ink: Color, scoop: float, sag := 0.09, from := 0.0, to := 1.0, lift := 0.0) -> void:
	const DOWN := [0.0, 0.42, 0.88, 0.885, 0.955, 0.96, 1.0]
	const ACROSS := [0.0, 0.25, 0.5, 0.75, 1.0]
	var pts := []
	var cols := []
	for r in DOWN.size():
		var line := []
		var tint := []
		for t: float in ACROSS:
			var arc := sin(PI * t)
			var u: float = lerpf(from, to, DOWN[r]) * (1.0 - scoop * arc * DOWN[r])
			line.append(on(one, u).lerp(on(two, u), t) - REAR * sag * arc * (0.3 + 0.7 * u) + REAR * lift)
			var fill := Tailor.shade(ramp, DOWN[r] / 0.885).darkened(0.24 * (1.0 - arc) + (0.1 if t > 0.5 else 0.0))
			tint.append(fill if r < 3 else (hem if r < 5 else ink))
		pts.append(line)
		cols.append(tint)
	Tailor.sheet(b, pts, cols, (pts[2][2] as Vector3) - REAR * 4.0)


## A point at [param u] along a line of points (past its end, on beyond it).
static func on(line: Array, u: float) -> Vector3:
	var f := u * (line.size() - 1)
	var i := clampi(int(f), 0, line.size() - 2)
	return (line[i] as Vector3) + ((line[i + 1] as Vector3) - line[i]) * (f - i)
