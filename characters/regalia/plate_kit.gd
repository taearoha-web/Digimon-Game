extends RefCounted
## The goldsmith's tools of the plate classes (warrior, defender, lancer) on top of the
## plate-smith's heavy_kit: boards with a border of even width on ground that bends round
## the body, curved locks (mane, flame, feather, fin), raised scrolls of filigree, cut
## stones, big cloaks and skirts with a double border and a lining, layered shoulder
## lames, ornate blades and circlets, and a sculpted lion's head.
## "Ground" is a Callable: a point (x across, y up, z out) to the builder's space.
const K := preload("res://characters/regalia/heavy_kit.gd")


## Ground at [param at] with the axes of [param basis], rolled round a cylinder of radius
## [param bend] across and [param roll] up and down (0: flat).
static func on(at: Vector3, basis: Basis, bend := 0.0, roll := 0.0) -> Callable:
	return func(p: Vector3) -> Vector3:
		var q := p
		if roll != 0.0:
			var t := p.y / roll
			q = Vector3(p.x, sin(t) * (roll + p.z), cos(t) * (roll + p.z) - roll)
		if bend != 0.0:
			var a := q.x / bend
			q = Vector3(sin(a) * (bend + q.z), q.y, cos(a) * (bend + q.z) - bend)
		return at + basis * q


## An outline moved inward by [param d] everywhere (a border of even width).
static func inset(line: Array, d: float) -> Array:
	if absf(d) < 0.00001:
		return line
	var n := line.size()
	var area := 0.0
	for i in n:
		var a: Vector2 = line[i]
		var c: Vector2 = line[(i + 1) % n]
		area += a.x * c.y - c.x * a.y
	var turn := 1.0 if area > 0.0 else -1.0
	var out := []
	for i in n:
		var p: Vector2 = line[i]
		var before: Vector2 = p - line[(i + n - 1) % n]
		var after: Vector2 = line[(i + 1) % n] - p
		if before.length_squared() < 1.0e-12:
			before = after
		if after.length_squared() < 1.0e-12:
			after = before
		var n0 := Vector2(-before.y, before.x).normalized() * turn
		var n1 := Vector2(-after.y, after.x).normalized() * turn
		var mid := n0 + n1
		mid = n0 if mid.length_squared() < 0.0001 else mid.normalized()
		out.append(p + mid * d / clampf(mid.dot(n0), 0.42, 1.0))
	return out


## An outline scaled by [param s] (a number, or a Vector2).
static func sized(line: Array, s: Variant) -> Array:
	var k: Vector2 = s if s is Vector2 else Vector2(s, s)
	var out := []
	for p in line:
		out.append((p as Vector2) * k)
	return out


## A plate on [param line] over [param map]: [param layers] from the rim inward are [inset in
## metres, height, colour, share of the way kept from the middle (1)].
static func board(b: Dictionary, map: Callable, line: Array, layers: Array, middle := Vector2.ZERO, glow := false) -> void:
	var pts := []
	var cols := []
	var outs := []
	var n := line.size()
	for l in layers:
		var ring := inset(line, float(l[0]))
		var s: float = l[3] if l.size() > 3 else 1.0
		var row := []
		var tint := []
		var out := []
		for k in n + 1:
			var p: Vector2 = middle + ((ring[k % n] as Vector2) - middle) * s
			var at: Vector3 = map.call(Vector3(p.x, p.y, float(l[1])))
			row.append(at)
			tint.append((l[2] as Color).darkened(0.0 if p.x < 0.0 else 0.06))
			out.append((map.call(Vector3(p.x, p.y, float(l[1]) + 0.01)) as Vector3) - at)
		pts.append(row)
		cols.append(tint)
		outs.append(out)
	K.grid(b, pts, cols, outs, glow)


## The usual framed plate: a rounded rim [param band] wide, a groove, a domed field.
static func framed(b: Dictionary, map: Callable, line: Array, band: float, high: float, trim: Color, field: Color, middle := Vector2.ZERO, rise := 0.6) -> void:
	board(b, map, line, [[0.0, 0.0, trim.darkened(0.16)], [band * 0.36, high * 1.25, trim.lightened(0.16)], [band, high * 0.8, trim.darkened(0.06)], [band, high * 0.8, field.darkened(0.16)], [band, high * (1.0 + rise), field.lightened(0.1), 0.0]], middle)


## The back of a shield on [param line] over [param map]: a rolled rim, a dished lining and
## two straps across it at the heights [param straps].
static func back(b: Dictionary, map: Callable, line: Array, rim: Color, lining: Color, strap: Color, straps := [0.24, -0.14], reach := 0.34) -> void:
	var n := line.size()
	var pts := []
	var cols := []
	var outs := []
	for l in [[0.0, 0.004, rim.darkened(0.2), 1.0], [0.03, -0.02, rim, 1.0], [0.06, -0.006, rim.darkened(0.1), 1.0], [0.06, -0.006, lining.darkened(0.3), 1.0], [0.1, 0.02, lining, 0.0]]:
		var ring := inset(line, float(l[0]))
		var row := []
		var tint := []
		var out := []
		for k in n + 1:
			var p: Vector2 = (ring[k % n] as Vector2) * float(l[3])
			var at: Vector3 = map.call(Vector3(p.x, p.y, l[1]))
			row.append(at)
			tint.append(l[2])
			out.append((map.call(Vector3(p.x, p.y, float(l[1]) - 0.01)) as Vector3) - at)
		pts.append(row)
		cols.append(tint)
		outs.append(out)
	K.grid(b, pts, cols, outs)
	for y in straps:
		var sheet := []
		var tone := []
		for k in 5:
			var x := lerpf(-reach, reach, k / 4.0)
			var z := -0.028 - 0.03 * sin(PI * k / 4.0)
			sheet.append([map.call(Vector3(x, float(y) + 0.035, z)), map.call(Vector3(x, float(y) - 0.035, z))])
			tone.append([strap.lightened(0.05), strap.darkened(0.1)])
		K.grid(b, sheet, tone, (map.call(Vector3(0, 0, -1)) as Vector3) - (map.call(Vector3.ZERO) as Vector3))


## A curved lock along [param path]: a leaf with a crease down its middle. Options: belly
## (where it is widest), start (its root's share of the width), taper (above 1 a flame's
## hollow tip, below a feather's full one), crease, rim (a border's colour), edge (its share),
## glow.
static func lock(b: Dictionary, path: Array, width: float, normal: Vector3, root: Color, tip: Color, o := {}) -> void:
	var belly: float = o.get("belly", 0.36)
	var start: float = o.get("start", 0.5)
	var taper: float = o.get("taper", 0.8)
	var crease: float = o.get("crease", 0.3)
	var rim: Variant = o.get("rim")
	var glow: bool = o.get("glow", false)
	var edge: float = o.get("edge", 0.26)
	var n := path.size() - 1
	var halves := [[[], []], [[], []]]
	for i in n + 1:
		var u := float(i) / n
		var along: Vector3 = ((path[mini(i + 1, n)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var side := along.cross(normal).normalized()
		var face := side.cross(along).normalized()
		var half := width * 0.5 * (lerpf(start, 1.0, sin(minf(u / belly, 1.0) * PI * 0.5)) if u < belly else pow(maxf(0.0, 1.0 - (u - belly) / (1.0 - belly)), taper))
		var p: Vector3 = path[i]
		var c := root.lerp(tip, u)
		for s in 2:
			var way := side * (-half if s == 0 else half)
			var tone := c.lightened(0.09) if s == 0 else c.darkened(0.1)
			var mid := p + face * half * crease * 2.0
			var row := [p + way, mid]
			var tint := [tone, tone]
			if rim is Color:
				var line: Color = (rim as Color).lightened(0.05) if s == 0 else (rim as Color).darkened(0.08)
				var q := (p + way).lerp(mid, edge)
				row = [p + way, q + face * half * 0.08, q, mid]
				tint = [line.darkened(0.12), line, tone, tone]
			halves[s][0].append(row)
			halves[s][1].append(tint)
	var across: Vector3 = ((path[1] as Vector3) - (path[0] as Vector3)).normalized().cross(normal).normalized()
	K.grid(b, halves[0][0], halves[0][1], normal - across * 0.5, glow)
	K.grid(b, halves[1][0], halves[1][1], normal + across * 0.5, glow)


## A lock that leaves [param at] along [param dir] and bends: [param curl] sideways, [param
## lift] towards its face.
static func tress(b: Dictionary, at: Vector3, dir: Vector3, normal: Vector3, length: float, width: float, root: Color, tip: Color, curl := 0.0, lift := 0.0, o := {}) -> void:
	var side := dir.cross(normal).normalized()
	var rows: int = o.get("rows", 4)
	var path := []
	for i in rows + 1:
		var u := float(i) / rows
		path.append(at + dir * length * u * (1.0 - 0.18 * absf(curl) * u) + side * curl * length * u * u + normal * lift * length * u * u)
	lock(b, path, width, normal, root, tip, o)


## A raised gold line over [param map] through the flat points [param pts], [param width]
## wide in the middle and thin at its ends.
static func scroll(b: Dictionary, map: Callable, pts: Array, width: float, z: float, color: Color, steps := 3, both := true, glow := false) -> void:
	var line := []
	for p in pts:
		line.append(Vector3(p.x, p.y, 0))
	line = Tailor.curve(line, steps)
	var n := line.size() - 1
	var rows := []
	var cols := []
	var outs := []
	for i in n + 1:
		var u := float(i) / n
		var along: Vector3 = ((line[mini(i + 1, n)] as Vector3) - (line[maxi(i - 1, 0)] as Vector3)).normalized()
		var side := Vector3(-along.y, along.x, 0)
		var half := width * 0.5 * (sin(PI * clampf(0.08 + 0.84 * u, 0.0, 1.0)) if both else pow(1.0 - u, 0.6) + 0.05)
		var p: Vector3 = line[i]
		var row := []
		for k in 3:
			var q := p + side * half * float(k - 1) + Vector3(0, 0, z + (width * 0.4 if k == 1 else 0.0))
			row.append(map.call(q))
		rows.append(row)
		cols.append([color.darkened(0.08), color.lightened(0.16), color.darkened(0.12)])
		var out: Vector3 = (map.call(p + Vector3(0, 0, z + 0.01)) as Vector3) - (map.call(p + Vector3(0, 0, z)) as Vector3)
		outs.append([out, out, out])
	K.grid(b, rows, cols, outs, glow)


## A pair of filigree scrolls growing up from [param at] either side of the middle, [param
## s] tall: a long curl with a leaf off its back.
static func filigree(b: Dictionary, map: Callable, at: Vector2, s: float, z: float, color: Color, spread := 1.0, width := 0.13) -> void:
	for side in [-1.0, 1.0]:
		var spot := func(x: float, y: float) -> Vector2: return at + Vector2(x * side * spread, y) * s
		scroll(b, map, [spot.call(0.03, 0.0), spot.call(0.3, 0.24), spot.call(0.32, 0.6), spot.call(0.12, 0.72), spot.call(0.06, 0.54), spot.call(0.18, 0.48)], width * s, z, color, 2)
		scroll(b, map, [spot.call(0.3, 0.26), spot.call(0.52, 0.42), spot.call(0.5, 0.78), spot.call(0.36, 1.0)], width * s, z, color, 2)
		scroll(b, map, [spot.call(0.1, 0.08), spot.call(0.42, 0.06), spot.call(0.6, 0.26)], width * 0.9 * s, z, color, 2)


## A crack of light over [param map]: a jagged line, wide at its root.
static func crack(b: Dictionary, map: Callable, pts: Array, width: float, z: float, hot: Color, core: Color) -> void:
	for layer in 2:
		var rows := []
		var cols := []
		var n := pts.size() - 1
		var outs := []
		for i in n + 1:
			var p: Vector2 = pts[i]
			var along := ((pts[mini(i + 1, n)] as Vector2) - (pts[maxi(i - 1, 0)] as Vector2)).normalized()
			var side := Vector2(-along.y, along.x)
			var half := width * 0.5 * (1.0 - 0.92 * float(i) / n) * (1.0 if layer == 0 else 0.45)
			var lift := z + 0.0012 * layer
			rows.append([map.call(Vector3(p.x - side.x * half, p.y - side.y * half, lift)), map.call(Vector3(p.x + side.x * half, p.y + side.y * half, lift))])
			var c := hot if layer == 0 else core
			cols.append([c, c])
			var out: Vector3 = (map.call(Vector3(p.x, p.y, lift + 0.01)) as Vector3) - (map.call(Vector3(p.x, p.y, lift)) as Vector3)
			outs.append([out, out])
		K.grid(b, rows, cols, outs, true)


## A cut stone on [param map] in a rounded gold setting. [param size]: half width, half
## height, height. [param shape]: oval, drop (point up), kite or square.
static func stone(b: Dictionary, map: Callable, at: Vector2, size: Vector3, color: Color, metal: Variant = null, shape := "oval") -> void:
	var gem := GearFinish.gem(color)
	# A small one is cut in fewer planes.
	var lite := size.x < 0.0125 and size.y < 0.02
	var n: int = {"kite": 4, "square": 4, "drop": 8}.get(shape, 6 if lite else 8)
	var spot := func(k: int, s: float, z: float) -> Vector3:
		var a := TAU * k / n + (PI * 0.25 if shape == "square" else 0.0)
		var x := sin(a) * (1.25 if shape == "square" else 1.0)
		var y := cos(a) * (1.25 if shape == "square" else 1.0)
		if shape == "drop" and y > 0.0:
			y *= 1.45
			x *= 0.86
		return map.call(Vector3(at.x + x * size.x * s, at.y + y * size.y * s, z))
	var out: Vector3 = (map.call(Vector3(at.x, at.y, 0.01)) as Vector3) - (map.call(Vector3(at.x, at.y, 0.0)) as Vector3)
	for k in n:
		var bright := gem.lightened(0.34) if k in [0, n - 1] else (gem.lightened(0.1) if k % 2 == 0 else gem.darkened(0.1))
		K.grid(b, [[spot.call(k, 0.55, size.z), spot.call(k + 1, 0.55, size.z)], [spot.call(k, 1.0, size.z * 0.3), spot.call(k + 1, 1.0, size.z * 0.3)]], [[bright, bright], [bright.darkened(0.12), bright.darkened(0.12)]], out)
	var fan := [[], []]
	var tint := [[], []]
	for k in n + 1:
		fan[0].append(map.call(Vector3(at.x, at.y, size.z * 1.02)))
		fan[1].append(spot.call(k, 0.55, size.z))
		tint[0].append(gem.lightened(0.2))
		tint[1].append(gem.lightened(0.06))
	K.grid(b, fan, tint, out)
	if metal is Color:
		var m: Color = metal
		var ring := []
		var tone := []
		for e in ([[1.0, 0.5, m.lightened(0.16)], [1.42, 0.0, m.darkened(0.12)]] if lite else [[1.0, 0.34, m.darkened(0.15)], [1.18, 0.6, m.lightened(0.18)], [1.42, 0.0, m.darkened(0.1)]]):
			var row := []
			var hue := []
			for k in n + 1:
				row.append(spot.call(k, e[0], size.z * float(e[1])))
				hue.append(e[2])
			ring.append(row)
			tone.append(hue)
		K.grid(b, ring, tone, out)


## How far a hem falls at [param x] (-1..1 across it), as a share of the length.
static func hem(cutting: String, x: float, points := 5.0) -> float:
	match cutting:
		"round": return 1.0 - 0.13 * x * x
		"point": return 1.0 - 0.3 * absf(x)
		"shield": return 1.0 - 0.34 * pow(absf(x), 2.4)
		"banner": return 1.0 - 0.16 * (1.0 - absf(x))
		"swallow": return 0.72 + 0.28 * pow(sin(PI * minf(absf(x) * 0.5 + 0.18, 0.5)), 2.0)
		"points": return 1.0 - 0.13 * absf(fposmod((x + 1.0) * 0.5 * points, 1.0) * 2.0 - 1.0)
		"petal": return 0.87 + 0.13 * sqrt(maxf(0.0, 1.0 - pow(fposmod((x + 1.0) * 0.5 * points, 1.0) * 2.0 - 1.0, 2.0)))
		"flame": return 1.0 - 0.27 * pow(absf(fposmod((x + 1.0) * 0.5 * points, 1.0) * 2.0 - 1.0), 0.75) * (0.72 + 0.28 * cos(x * 7.0))
		"wave": return 0.95 + 0.05 * cos(x * PI * points)
	return 1.0


## A length of cloth hanging from [param at] (cloaks, trains, tabards, coat tails), z out:
## bordered at its sides and foot, a second fine line inside the border, a lining behind.
## Options: folds, deep, back (how far the foot stands out), curve (how late it swings out),
## band, line (false: no inner line), lining (a colour), cut, points, x0/x1 (a part of its
## width), wrap (its sides come round), sway (its foot drifts aside), rows, cols, mid (narrows
## its waist).
static func cloth(b: Dictionary, at: Vector3, basis: Basis, length: float, top: float, foot: float, ramp: Array, trim: Color, o := {}) -> void:
	var folds: float = o.get("folds", 4.0)
	var deep: float = o.get("deep", 0.01)
	var back: float = o.get("back", 0.08)
	var curve: float = o.get("curve", 2.0)
	var band: float = o.get("band", 0.012)
	var x0: float = o.get("x0", -1.0)
	var x1: float = o.get("x1", 1.0)
	var wrap: float = o.get("wrap", 0.0)
	var sway: float = o.get("sway", 0.0)
	var cutting: String = o.get("cut", "round")
	var points: float = o.get("points", 5.0)
	var fine: bool = o.get("line", true)
	var rows: int = o.get("rows", 6)
	var mid: float = o.get("mid", 0.0)
	var n: int = o.get("cols", maxi(3, roundi(folds * 3.0 * (x1 - x0) * 0.5)))
	var wide := (top + foot) * 0.25 * (x1 - x0)
	var bx := band / maxf(foot * 0.5, 0.0001)
	var by := band / length
	# Columns and rows: [position, 1 on the trim].
	var xs := [[x0, 1], [x0 + bx, 1], [x0 + bx, 0]]
	var close := [[x1 - bx, 0], [x1 - bx, 1], [x1, 1]]
	var us := []
	for i in rows + 1:
		us.append([float(i) / rows * (1.0 - by * (2.0 if fine else 1.0)), 0])
	if fine:
		xs.append_array([[x0 + bx * 1.7, 0], [x0 + bx * 1.7, 1], [x0 + bx * 2.1, 1], [x0 + bx * 2.1, 0]])
		close = [[x1 - bx * 2.1, 0], [x1 - bx * 2.1, 1], [x1 - bx * 1.7, 1], [x1 - bx * 1.7, 0]] + close
		us[rows][0] = 1.0 - by * 2.1
		us.append_array([[1.0 - by * 2.1, 2], [1.0 - by * 1.7, 2], [1.0 - by * 1.7, 0]])
	us.append_array([[1.0 - by, 0], [1.0 - by, 1], [1.0, 1]])
	var from: float = xs[-1][0]
	var to: float = close[0][0]
	for k in range(1, n):
		xs.append([lerpf(from, to, float(k) / n), 0])
	xs.append_array(close)
	var spot := func(x: float, u: float, lift: float) -> Vector3:
		var long := hem(cutting, x if x0 == -1.0 and x1 == 1.0 else (x - x0) / (x1 - x0) * 2.0 - 1.0, points)
		var w := lerpf(top, foot, pow(u, 0.85)) * (1.0 - mid * sin(PI * minf(u * 1.6, 1.0)))
		var fold := cos(PI * folds * (x + 1.0)) * deep * (0.25 + 0.95 * u)
		return at + basis * Vector3(x * 0.5 * w + sway * u * u, -length * u * long, back * pow(u, curve) - wrap * top * x * x * (1.0 - 0.45 * u) + fold + lift)
	var pts := []
	var cols := []
	for row in us:
		var u: float = row[0]
		var line := []
		var tint := []
		for col in xs:
			var x: float = col[0]
			var dip := 0.5 - 0.5 * cos(PI * folds * (x + 1.0))
			line.append(spot.call(x, u, 0.0))
			# The fine line runs only as far as its corner; the border goes all the way round.
			var outer: bool = int(row[1]) == 1 or x <= x0 + bx * 1.001 and int(col[1]) == 1 or x >= x1 - bx * 1.001 and int(col[1]) == 1
			var inner: bool = int(row[1]) == 2 and x >= x0 + bx * 1.69 and x <= x1 - bx * 1.69 or int(row[1]) != 1 and int(col[1]) == 1 and u <= 1.0 - by * 1.69
			tint.append(trim.darkened(0.16 * dip) if outer or inner else Tailor.shade(ramp, u).darkened(0.05 + 0.2 * dip))
		pts.append(line)
		cols.append(tint)
	K.grid(b, pts, cols, basis * Vector3(0, 0.1, 1))
	if o.has("lining"):
		var lining: Color = o.lining
		var sheet := []
		var tone := []
		var m := maxi(4, roundi(n * 0.6))
		for i in 4:
			var u := i / 3.0
			var line := []
			var tint := []
			for k in m + 1:
				line.append(spot.call(lerpf(x0, x1, float(k) / m), u * 0.995, -0.006 - deep * 0.5))
				tint.append(lining.darkened(0.25 * (1.0 - u)))
			sheet.append(line)
			tone.append(tint)
		K.grid(b, sheet, tone, basis * Vector3(0, 0.1, -1))


## A flared skirt or coat round the hips between two angles (degrees, 0 in front):
## [param r0] its waist and [param r1] its foot (x, z), pleated, cut and bordered like cloth.
static func skirt(b: Dictionary, from: float, to: float, y: float, length: float, r0: Vector2, r1: Vector2, ramp: Array, trim: Color, o := {}) -> void:
	var folds: float = o.get("folds", 8.0)
	var deep: float = o.get("deep", 0.008)
	var band: float = o.get("band", 0.011)
	var cutting: String = o.get("cut", "round")
	var points: float = o.get("points", 5.0)
	var curve: float = o.get("curve", 1.3)
	var cz: float = o.get("cz", -0.008)
	var rows: int = o.get("rows", 5)
	var behind: float = o.get("behind", 0.0)
	var train: float = o.get("train", 0.0)  # stands off behind, for the heels of a long stride
	var n: int = o.get("cols", maxi(6, roundi(folds * 3.0)))
	var span := deg_to_rad(absf(to - from)) * (r1.x + r1.y) * 0.5
	var bx := band / span * 2.0
	var by := band / length
	var closed := absf(to - from) > 359.0
	var xs := [[-1.0, 0 if closed else 1]] + ([] if closed else [[-1.0 + bx, 1], [-1.0 + bx, 0]])
	for k in range(1, n):
		xs.append([lerpf(-1.0 + (0.0 if closed else bx), 1.0 - (0.0 if closed else bx), float(k) / n), 0])
	xs.append_array([[1.0, 0]] if closed else [[1.0 - bx, 0], [1.0 - bx, 1], [1.0, 1]])
	var us := []
	for i in rows + 1:
		us.append([float(i) / rows * (1.0 - by), 0])
	us.append_array([[1.0 - by, 1], [1.0, 1]])
	var pts := []
	var cols := []
	var outs := []
	for row in us:
		var u: float = row[0]
		var line := []
		var tint := []
		var out := []
		for col in xs:
			var x: float = col[0]
			var a := deg_to_rad(lerpf(from, to, x * 0.5 + 0.5))
			var long := length * hem(cutting, x, points) * (1.0 + behind * maxf(0.0, -cos(a)))
			var wave := cos(PI * folds * (x + 1.0))
			var off := wave * deep * (0.15 + 1.0 * u)
			var k := pow(u, curve)
			line.append(Vector3(sin(a) * (lerpf(r0.x, r1.x, k) + off), y - long * u, cos(a) * (lerpf(r0.y, r1.y, k) + off) + cz - train * maxf(0.0, -cos(a)) * k))
			tint.append(trim.darkened(0.08 - 0.08 * wave) if int(row[1]) == 1 or int(col[1]) == 1 else Tailor.shade(ramp, u).darkened(0.13 - 0.13 * wave))
			out.append(Vector3(sin(a), 0.15, cos(a)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	K.grid(b, pts, cols, outs)


## A ribbon of cloth along [param path], bordered; [param faces]: its lit side along it (one
## direction or one a point).
static func sash(b: Dictionary, path: Array, widths: Array, faces: Variant, ramp: Array, trim: Color, band := 0.2) -> void:
	var n := path.size() - 1
	var pts := []
	var cols := []
	var outs := []
	for i in n + 1:
		var u := float(i) / n
		var along: Vector3 = ((path[mini(i + 1, n)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var face: Vector3 = faces if faces is Vector3 else faces[i]
		var side := along.cross(face).normalized()
		var half: float = lerpf(widths[mini(int(u * (widths.size() - 1)), widths.size() - 2)], widths[mini(int(u * (widths.size() - 1)) + 1, widths.size() - 1)], fposmod(u * (widths.size() - 1), 1.0) if u < 1.0 else 1.0) * 0.5
		var c := Tailor.shade(ramp, u)
		var p: Vector3 = path[i]
		var q := 1.0 - band
		pts.append([p - side * half, p - side * half * q, p - side * half * q, p + face * half * 0.2, p + side * half * q, p + side * half * q, p + side * half])
		cols.append([trim, trim.lightened(0.08), c, c.lightened(0.06), c.darkened(0.1), trim.darkened(0.05), trim.darkened(0.12)])
		var out := []
		for k in 7:
			out.append(face)
		outs.append(out)
	K.grid(b, pts, cols, outs)


## One lame of a big shoulder: a patch of an ellipsoid [param r] facing the basis' +z over
## [param lon] degrees either side, from latitude [param top] to [param low], its foot cut
## (hem's cuts, [param points]) and turned out by [param flare], with a rolled border [param
## band] of its height wide and a fine second line above it. [param drop]: degrees the cut
## reaches lower than [param low].
static func lame(b: Dictionary, at: Vector3, basis: Basis, r: Vector3, lon: float, top: float, low: float, ramp: Array, trim: Color, o := {}) -> void:
	var cutting: String = o.get("cut", "")
	var points: float = o.get("points", 5.0)
	var drop: float = o.get("drop", 0.0)
	var flare: float = o.get("flare", 0.1)
	var band: float = o.get("band", 0.16)
	var n: int = o.get("n", 12)
	var rows: int = o.get("rows", 3)
	var fine: bool = o.get("line", false)
	var ridge: float = o.get("ridge", 0.0)
	var lift: float = o.get("lift", 0.0)   # the middle of the foot swings up and out like a brim
	var us := []
	var stop := 1.0 - band * (1.75 if fine else 1.0)
	for i in rows + 1:
		us.append([float(i) / rows * stop, 0, 0.0])
	if fine:
		us.append_array([[stop, 1, 0.012], [stop + band * 0.28, 1, 0.012], [stop + band * 0.28, 0, 0.0], [1.0 - band, 0, 0.0]])
	us.append_array([[1.0 - band, 1, 0.022], [1.0 - band * 0.5, 2, 0.05], [1.0, 1, 0.012]])
	var pts := []
	var cols := []
	var outs := []
	for row in us:
		var u: float = row[0]
		var line := []
		var tint := []
		var out := []
		for j in n + 1:
			var x := float(j) / n * 2.0 - 1.0
			var cut := 0.0 if cutting == "" else (hem(cutting, x, points) - 1.0) * 100.0 / 13.0
			var lat := deg_to_rad(lerpf(top, low - drop * (1.0 + cut), u))
			var a := deg_to_rad(x * lon)
			var d := Vector3(sin(a) * cos(lat), sin(lat), cos(a) * cos(lat))
			var bow := maxf(0.0, 1.0 - x * x)
			var big := 1.0 + flare * u * u + ridge * maxf(0.0, 1.0 - absf(x) * 4.0) * (1.0 - 0.4 * u) + float(row[2]) + lift * u * u * u * bow
			line.append(at + basis * (d * r * big + Vector3(0, lift * r.y * u * u * u * bow, 0)))
			var c: Color = Tailor.shade(ramp, u) if int(row[1]) == 0 else (trim.lightened(0.14) if int(row[1]) == 2 else trim.darkened(0.08))
			tint.append(c.darkened(0.12 * absf(x)))
			out.append(basis * (d + Vector3(0, 0.1, 0)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	K.grid(b, pts, cols, outs)


## A circlet round the head: [param low] and [param high] give its lower and upper edge (in
## metres) for the angle in degrees, 0 at the brow; a rolled border and an enamel field.
static func circlet(b: Dictionary, at: Vector3, tilt: Basis, r: Vector2, low: Callable, high: Callable, trim: Color, field: Color, band := 0.006, n := 26, lean := 0.0) -> void:
	var pts := [[], [], [], [], [], []]
	var cols := [[], [], [], [], [], []]
	var outs := [[], [], [], [], [], []]
	for j in n + 1:
		# Closer together in front, where the crown stands.
		var x := float(j) / n * 2.0 - 1.0
		var deg := 180.0 * signf(x) * (absf(x) * 0.62 + 0.38 * x * x * absf(x))
		var a := deg_to_rad(deg)
		var lo: float = low.call(deg)
		var hi: float = high.call(deg)
		var rows := [[hi, 0.002], [hi - band, 0.0065], [hi - band, 0.0035], [lo + band, 0.0045], [lo + band, 0.0075], [lo, 0.002]]
		for e in 6:
			var y: float = rows[e][0]
			var w: float = float(rows[e][1]) + lean * maxf(0.0, y)
			pts[e].append(at + tilt * Vector3(sin(a) * (r.x + w), y, cos(a) * (r.y + w)))
			cols[e].append([trim.lightened(0.18), trim, field.lightened(0.08), field.darkened(0.06), trim.lightened(0.05), trim.darkened(0.2)][e])
			outs[e].append(tilt * Vector3(sin(a), 0.1, cos(a)))
	K.grid(b, pts, cols, outs)


## The upper edge of a crown for [method circlet]: [param base] high, with pointed leaves
## [param tips] of [degrees from the brow, height, half width in degrees], mirrored; [param
## bow] below 1 makes them round, above 1 hollow like flames.
static func leaves(base: float, tips: Array, bow := 1.25) -> Callable:
	return func(deg: float) -> float:
		var up := 0.0
		for t in tips:
			var d := absf(absf(deg) - float(t[0])) / float(t[2])
			if d < 1.0:
				up = maxf(up, float(t[1]) * pow(1.0 - d, bow))
		return base + up


## A thick crest of hair, flame or feathers standing on a line of [root, way up, height]:
## full at its foot, its edge cut into [param teeth] sweeping locks, leaning along the line.
static func crest(b: Dictionary, line: Array, thick: float, root: Color, tip: Color, sweep := 0.5, notch := 0.3, side := Vector3.RIGHT) -> void:
	var n := line.size() - 1
	for s in [-1.0, 1.0]:
		var pts := [[], [], [], []]
		var cols := [[], [], [], []]
		for i in n + 1:
			var q: Array = line[i]
			var next: Array = line[mini(i + 1, n)]
			var last: Array = line[maxi(i - 1, 0)]
			var along := ((next[0] as Vector3) - (last[0] as Vector3)).normalized()
			var up: Vector3 = q[1]
			var h: float = q[2]
			var tall := h * (1.0 if i % 2 == 1 else 1.0 - notch)
			for e in 4:
				var u: float = [0.0, 0.34, 0.7, 1.0][e]
				var w: float = [0.8, 1.0, 0.62, 0.04][e]
				var high := lerpf(h * u, tall * u, u)
				pts[e].append((q[0] as Vector3) + up * high + along * sweep * h * u * u + side * s * thick * w * (0.55 + 0.45 * minf(1.0, h / 0.08)))
				var c := root.lerp(tip, pow(u, 1.4))
				cols[e].append(c.darkened(0.0 if i % 2 == 1 else 0.14).lightened(0.05 if s < 0.0 else 0.0))
		K.grid(b, pts, cols, side * s + Vector3(0, 0.25, 0))


## A blade of the great weapons in the basis' xy plane, both faces: [param rows] of [y, left
## x, right x, thickness] and its cut from the middle out, [param section] of [share of the
## half width, share of the thickness, colour, 1 to darken towards the point].
static func blade(b: Dictionary, at: Vector3, basis: Basis, rows: Array, section: Array) -> void:
	for face in [1.0, -1.0]:
		for side in [-1.0, 1.0]:
			var pts := []
			var cols := []
			for i in rows.size():
				var r: Array = rows[i]
				var mid := (float(r[1]) + float(r[2])) * 0.5
				var half := (float(r[2]) - float(r[1])) * 0.5
				# A point is a point: no thickness is left where there is no width.
				var deep := float(r[3]) * (0.1 if half < 0.0005 else 1.0)
				var line := []
				var tint := []
				for q in section:
					line.append(at + basis * Vector3(mid + side * half * float(q[0]), r[0], deep * float(q[1]) * face))
					var c: Color = q[2]
					tint.append(c.darkened(0.14) if side * face > 0.0 else c.lightened(0.04))
				pts.append(line)
				cols.append(tint)
			# Hard edges between bevels: a strip of its own for each.
			for s in section.size() - 1:
				if absf(float(section[s][0]) - float(section[s + 1][0])) < 0.0001 and absf(float(section[s][1]) - float(section[s + 1][1])) < 0.0001:
					continue
				var strip := []
				var tone := []
				for i in rows.size():
					strip.append([pts[i][s], pts[i][s + 1]])
					tone.append([cols[i][s], cols[i][s + 1]])
				K.grid(b, strip, tone, basis * Vector3(side * 0.5, 0, face))


## A sculpted plate over a breast or a hip: [param r] the radii (x, z) of the ground there,
## its middle at the height [param y]; z out of it.
static func wrap(r: Vector2, y := 0.0, cz := -0.008, turn := 0.0) -> Callable:
	return func(p: Vector3) -> Vector3:
		var a := p.x / ((r.x + r.y) * 0.5) + turn
		return Vector3(sin(a) * (r.x + p.z), y + p.y, cos(a) * (r.y + p.z) + cz)


# --- The lion --------------------------------------------------------------------

## Half a lion's face, from the crown to the chin: [height, [across, out] five times from
## the middle], in halves of its height. SHUT looks out calmly, ROAR opens its jaws (the
## rows at -0.3 and -0.79 are the dark of the mouth).
const SHUT := [
	[0.98, [0.0, 0.12], [0.14, 0.11], [0.28, 0.08], [0.4, 0.02], [0.5, -0.12]],
	[0.7, [0.0, 0.36], [0.17, 0.36], [0.36, 0.3], [0.54, 0.16], [0.68, -0.1]],
	[0.42, [0.0, 0.48], [0.15, 0.56], [0.36, 0.55], [0.58, 0.32], [0.78, -0.08]],
	[0.24, [0.0, 0.54], [0.12, 0.44], [0.3, 0.33], [0.52, 0.3], [0.82, -0.08]],
	[0.04, [0.0, 0.68], [0.13, 0.52], [0.3, 0.38], [0.54, 0.34], [0.83, -0.08]],
	[-0.16, [0.0, 0.88], [0.18, 0.74], [0.36, 0.5], [0.56, 0.32], [0.8, -0.1]],
	[-0.32, [0.0, 0.9], [0.22, 0.86], [0.4, 0.62], [0.56, 0.3], [0.74, -0.1]],
	[-0.52, [0.0, 0.7], [0.2, 0.78], [0.38, 0.56], [0.52, 0.24], [0.66, -0.12]],
	[-0.64, [0.0, 0.5], [0.17, 0.54], [0.32, 0.4], [0.44, 0.18], [0.56, -0.12]],
	[-0.82, [0.0, 0.62], [0.13, 0.56], [0.24, 0.4], [0.33, 0.16], [0.42, -0.14]],
	[-1.02, [0.0, 0.3], [0.08, 0.26], [0.14, 0.16], [0.2, 0.04], [0.26, -0.16]]]
const ROAR := [
	[0.98, [0.0, 0.12], [0.14, 0.11], [0.28, 0.08], [0.4, 0.02], [0.5, -0.12]],
	[0.7, [0.0, 0.34], [0.17, 0.35], [0.36, 0.3], [0.54, 0.16], [0.68, -0.1]],
	[0.44, [0.0, 0.5], [0.15, 0.6], [0.36, 0.56], [0.58, 0.32], [0.78, -0.08]],
	[0.26, [0.0, 0.62], [0.12, 0.5], [0.3, 0.34], [0.52, 0.3], [0.82, -0.08]],
	[0.08, [0.0, 0.8], [0.14, 0.66], [0.3, 0.42], [0.54, 0.36], [0.83, -0.08]],
	[-0.08, [0.0, 0.98], [0.2, 0.88], [0.38, 0.58], [0.58, 0.36], [0.8, -0.1]],
	[-0.26, [0.0, 0.92], [0.2, 0.92], [0.4, 0.66], [0.56, 0.34], [0.74, -0.1]],
	[-0.3, [0.0, 0.4], [0.16, 0.38], [0.3, 0.34], [0.46, 0.3], [0.7, -0.1]],
	[-0.79, [0.0, 0.36], [0.14, 0.34], [0.26, 0.3], [0.4, 0.24], [0.6, -0.12]],
	[-0.8, [0.0, 0.72], [0.14, 0.68], [0.26, 0.52], [0.38, 0.28], [0.54, -0.12]],
	[-1.0, [0.0, 0.7], [0.12, 0.62], [0.22, 0.44], [0.32, 0.18], [0.42, -0.14]],
	[-1.16, [0.0, 0.34], [0.08, 0.3], [0.14, 0.2], [0.2, 0.04], [0.26, -0.18]]]


## The lion's head in the round, looking along the basis' +z, [param s] from its middle to
## its crown. [param q]: fur, mane, tip, gem, dark. [param o]: roar, mane (rings of locks: 0-3),
## long (the mane's reach), glow (every other lock burns), rim (the locks' border), spread
## (degrees the mane covers either side of the crown), fall (how much it hangs).
static func lion(b: Dictionary, at: Vector3, basis: Basis, s: float, q: Dictionary, o := {}) -> void:
	var fur: Color = q.get("fur", Color("e0a03a"))
	var dark: Color = GearFinish.tag((q.dark as Color).darkened(0.35), GearFinish.CLOTH)
	var roar: bool = o.get("roar", false)
	var rings: int = o.get("mane", 2)
	var reach: float = o.get("long", 1.0)
	var spread: float = o.get("spread", 158.0)
	var fall: float = o.get("fall", 0.4)
	var sweep: float = o.get("sweep", 0.26)
	var lite: bool = o.get("lite", s < 0.04)
	var rows: Array = ROAR if roar else SHUT
	if lite:
		var few := []
		for i in ([0, 2, 3, 5, 6, 7, 8, 9, 11] if roar else [0, 2, 3, 5, 6, 8, 10]):
			few.append(rows[i])
		rows = few
	# The mane first: rings of locks that leave the face and bend down and back.
	for r in rings:
		var back := rings - 1 - r
		var n: int = [9, 13, 15][back] if lite else [11, 13, 15][back]
		var long: float = s * float([0.72, 1.02, 1.36][back]) * reach
		for k in n:
			var a := deg_to_rad(lerpf(-spread, spread, (k + 0.5) / n))
			var out := basis * Vector3(sin(a), cos(a), 0.12 - 0.16 * back)
			var way := signf(sin(a)) if absf(sin(a)) > 0.05 else 0.0
			var along := basis * Vector3(cos(a), -sin(a), 0) * way
			var face := (basis * Vector3(sin(a) * 0.35, cos(a) * 0.35, 1.0)).normalized()
			var root := at + basis * Vector3(sin(a) * 0.56, cos(a) * 0.68 - 0.04, 0.04 - 0.07 * back) * s
			var l: float = long * (1.0 if k % 2 == 0 else 0.84) * (1.0 - 0.16 * maxf(0.0, -cos(a)))
			var path := []
			for i in (4 if lite else 5):
				var u := i / (3.0 if lite else 4.0)
				path.append(root + out * l * u * (1.0 - 0.14 * u) + along * l * fall * u * u * u + basis.z * s * (0.2 * sin(PI * u) - sweep * u * u))
			var tone: Color = (q.mane as Color).darkened(0.16 * back).lightened(0.05 * float(k % 2))
			lock(b, path, s * ([0.56, 0.6, 0.6][back] if lite else [0.5, 0.54, 0.58][back]), face, tone, (q.tip as Color).darkened(0.1 * back), {"rim": o.get("rim"), "crease": 0.26, "glow": bool(o.get("glow", false)) and back == rings - 1 and k % 2 == 1})
	# Ears, half hidden in it.
	for side in ([] if lite else [-1.0, 1.0]):
		tress(b, at + basis * Vector3(side * 0.44, 0.66, 0.02) * s, (basis * Vector3(side * 0.62, 1.0, 0.1)).normalized(), basis.z, 0.44 * s, 0.4 * s, fur.darkened(0.1), fur.lightened(0.1), 0.0, 0.0, {"rows": 2, "start": 0.8})
	var pts := []
	var cols := []
	var outs := []
	for i in rows.size():
		var row: Array = rows[i]
		var line := []
		var tint := []
		var out := []
		for j in 9:
			var c := absi(j - 4)
			var q2: Array = row[c + 1]
			line.append(at + basis * Vector3(float(q2[0]) * signf(j - 4.0), row[0], q2[1]) * s)
			var tone := fur
			var y: float = row[0]
			if roar and (y == -0.3 or y == -0.79):
				tone = dark
			elif y < 0.3 and y > 0.1 and c in [1, 2]:
				tone = fur.darkened(0.3)
			elif y < -0.04 and c <= 2:
				tone = fur.lightened(0.16)
			elif c == 4:
				tone = fur.darkened(0.18)
			elif c == 0 and y > 0.0:
				tone = fur.lightened(0.1)
			tint.append(tone)
			out.append(basis * Vector3(signf(j - 4.0) * 0.25 * c, 0.0, 1.0))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	K.grid(b, pts, cols, outs)
	var lift := 0.16 if roar else 0.0
	# The nose, the eyes under their brows, the fangs.
	var nose := [Vector3(-0.12, -0.12, 0.86), Vector3(0, -0.08, 0.93), Vector3(0.12, -0.12, 0.86)]
	var low := Vector3(0, -0.28, 0.93)
	var plane := []
	for v in nose:
		plane.append(at + basis * ((v as Vector3) + Vector3(0, lift, lift * 0.62)) * s)
	var tip := at + basis * (low + Vector3(0, lift, lift * 0.4)) * s
	K.grid(b, [plane, [tip, tip, tip]], [[dark, dark.lightened(0.15), dark], [dark, dark, dark]], basis.z)
	for side in [-1.0, 1.0]:
		var c: Color = q.gem
		var hot := GearFinish.tag(c, 1.0).lightened(0.35)
		K.grid(b, [[at + basis * Vector3(side * 0.13, 0.17 + lift * 0.1, 0.52) * s, at + basis * Vector3(side * 0.44, 0.33 + lift * 0.1, 0.4) * s], [at + basis * Vector3(side * 0.2, 0.07 + lift * 0.1, 0.53) * s, at + basis * Vector3(side * 0.4, 0.14 + lift * 0.1, 0.43) * s]], [[hot, hot], [hot.darkened(0.15), hot.darkened(0.15)]], basis.z, true)
		tress(b, at + basis * Vector3(side * 0.05, 0.27 + lift * 0.1, 0.58) * s, (basis * Vector3(side * 0.88, 0.5, -0.12)).normalized(), (basis * Vector3(0, -0.15, 1)).normalized(), 0.56 * s, 0.24 * s, fur.darkened(0.12), fur.lightened(0.1), 0.12 * side, -0.25, {"rows": 2 if lite else 3, "start": 0.7})
		if roar:
			var ivory := Color("fff6df")
			for f in [[0.17, -0.24, 0.84, -1.0, 0.34], [0.19, -0.82, 0.6, 1.0, 0.24]]:
				K.tuft(b, at + basis * Vector3(side * float(f[0]), f[1], f[2]) * s, basis * Vector3(0, f[3], 0.08), basis.z, float(f[4]) * s, 0.14 * s, ivory, ivory, 0.0, 0.0, false, 2)


# --- The dragon ---------------------------------------------------------------------

## A dragon's head looking along the basis' +z with its crown to +y, [param s] about its
## half length: a hooked muzzle over an open jaw, a heavy brow, antlers swept back and a mane
## of fins. [param q]: hide, belly, horn, fin, tip, gem, dark. Options: grand 0 (small, few
## planes) to 2 (branched antlers, a full mane), jaw (how far it opens), glow (its fins burn).
static func dragon(b: Dictionary, at: Vector3, basis: Basis, s: float, q: Dictionary, o := {}) -> void:
	var grand: int = o.get("grand", 1)
	var hide: Color = q.hide
	var belly: Color = q.get("belly", hide.lightened(0.3))
	var horn: Color = q.horn
	var fin: Color = q.fin
	var tip: Color = q.get("tip", fin.lightened(0.25))
	var open: float = o.get("jaw", 0.42)
	var skin := func(place: Vector3, turn: Basis, secs: Array, back: Color, under: Color) -> void:
		var pts := []
		var cols := []
		var outs := []
		for z in secs:
			var line := []
			var tint := []
			var out := []
			for v in [[0.0, z[4], under, Vector3(0, -1, 0)], [-0.72, lerpf(z[4], z[3], 0.4), under, Vector3(-0.5, -0.8, 0)], [-1.0, z[3], back.darkened(0.08), Vector3(-1, 0.1, 0)], [-0.58, lerpf(z[3], z[2], 0.78), back, Vector3(-0.6, 0.8, 0)], [0.0, z[2], back.lightened(0.14), Vector3(0, 1, 0)], [0.58, lerpf(z[3], z[2], 0.78), back, Vector3(0.6, 0.8, 0)], [1.0, z[3], back.darkened(0.08), Vector3(1, 0.1, 0)], [0.72, lerpf(z[4], z[3], 0.4), under, Vector3(0.5, -0.8, 0)], [0.0, z[4], under, Vector3(0, -1, 0)]]:
				line.append(place + turn * Vector3(float(v[0]) * float(z[1]), v[1], z[0]) * s)
				tint.append(v[2])
				out.append(turn * (v[3] as Vector3))
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		K.grid(b, pts, cols, outs)
	var dark: Color = GearFinish.tag(Color("4a0a14"), GearFinish.CLOTH)
	if grand > 0:
		skin.call(at, basis, [[-0.72, 0.28, 0.24, 0.02, -0.2], [-0.32, 0.46, 0.46, 0.08, -0.22], [0.06, 0.46, 0.5, 0.1, -0.14], [0.3, 0.34, 0.34, 0.06, -0.08], [0.62, 0.23, 0.22, 0.03, -0.06], [0.9, 0.28, 0.29, 0.06, -0.06], [1.08, 0.2, 0.24, 0.04, -0.14], [1.16, 0.05, 0.05, 0.0, -0.1]], hide, dark)
	else:
		skin.call(at, basis, [[-0.6, 0.3, 0.26, 0.02, -0.2], [0.0, 0.46, 0.5, 0.1, -0.16], [0.6, 0.23, 0.22, 0.03, -0.06], [0.92, 0.28, 0.28, 0.06, -0.06], [1.14, 0.06, 0.06, 0.0, -0.1]], hide, dark)
	# The lower jaw, dropped open, and the tongue.
	var jaw := basis * Basis(Vector3.RIGHT, open)
	skin.call(at + basis * Vector3(0, -0.16, -0.06) * s, jaw, [[-0.36, 0.3, 0.04, -0.06, -0.2], [0.3, 0.27, 0.0, -0.02, -0.2], [0.74, 0.21, 0.02, 0.0, -0.15], [0.98, 0.05, 0.06, 0.02, -0.04]], belly, belly.darkened(0.2))
	tress(b, at + basis * Vector3(0, -0.14, 0.06) * s, (basis * Vector3(0, -0.28, 1)).normalized(), (basis * Vector3(0, 1, 0.3)).normalized(), 0.86 * s, 0.24 * s, dark.lightened(0.2), Color("e8434a"), 0.0, 0.24, {"rows": 3, "taper": 0.6})
	var ivory := Color("fff6df")
	for side in [-1.0, 1.0]:
		var spot := func(x: float, y: float, z: float) -> Vector3: return at + basis * Vector3(x * side, y, z) * s
		# The eye under a heavy brow of gold.
		var c: Color = GearFinish.tag(q.gem, 1.0)
		K.grid(b, [[spot.call(0.46, 0.3, -0.02), spot.call(0.33, 0.24, 0.36)], [spot.call(0.5, 0.14, 0.0), spot.call(0.36, 0.12, 0.33)]], [[c.lightened(0.45), c.lightened(0.45)], [c, c]], basis * Vector3(side, 0.2, 0.4), true)
		tress(b, spot.call(0.24, 0.26, 0.48), (basis * Vector3(side * 0.34, 0.34, -1)).normalized(), (basis * Vector3(side * 0.8, 1, 0.25)).normalized(), 0.86 * s, 0.3 * s, horn.darkened(0.12), horn.lightened(0.12), 0.14 * side, 0.12, {"rows": 3, "start": 0.7})
		# A curled nostril and the fangs.
		K.boss(b, spot.call(0.19, 0.22, 0.98), basis * Basis(Vector3.UP, side * 0.6) * Basis(Vector3.RIGHT, -0.7), 0.13 * s, 0.09 * s, horn, 6)
		tress(b, spot.call(0.17, -0.06, 0.98), (basis * Vector3(0, -1, 0.1)).normalized(), (basis * Vector3(side * 0.8, 0, 0.7)).normalized(), 0.26 * s, 0.14 * s, ivory, ivory, 0.0, 0.0, {"rows": 2, "start": 0.9})
		if grand > 0:
			tress(b, at + basis * Vector3(0, -0.16, -0.06) * s + jaw * Vector3(side * 0.16, 0.0, 0.74) * s, (jaw * Vector3(0, 1, 0.1)).normalized(), (jaw * Vector3(side * 0.8, 0, 0.7)).normalized(), 0.22 * s, 0.12 * s, ivory, ivory, 0.0, 0.0, {"rows": 2, "start": 0.9})
		# The antler, a tine on it.
		var path := Tailor.curve([spot.call(0.24, 0.38, -0.12), spot.call(0.36, 0.62, -0.5), spot.call(0.46, 0.74, -0.98), spot.call(0.4, 1.12, -1.34)], 1 if grand == 0 else 2)
		var radii := []
		for k in path.size():
			radii.append(0.12 * s * (1.0 - pow(float(k) / (path.size() - 1), 1.6)) + 0.002)
		Tailor.horn(b, path, radii, [horn.darkened(0.15), horn, horn.lightened(0.25)], false, 5)
		if grand > 1:
			Tailor.horn(b, Tailor.curve([path[3], (path[3] as Vector3) + basis * Vector3(side * 0.14, 0.24, -0.12) * s, (path[3] as Vector3) + basis * Vector3(side * 0.2, 0.52, -0.1) * s], 1), [0.08 * s, 0.05 * s, 0.002], [horn, horn.lightened(0.25)], false, 5)
		# The mane of fins over the cheek.
		for k in ([1] if grand == 0 else ([0, 1, 2] if grand == 1 else [0, 1, 2, 3])):
			var burn: bool = bool(o.get("glow", false)) and k % 2 == 1
			tress(b, spot.call(0.4 - 0.03 * k, 0.26 - 0.14 * k, -0.24), (basis * Vector3(side * (0.62 + 0.06 * k), 0.62 - 0.38 * k, -0.86)).normalized(), (basis * Vector3(side * 0.8, 0.25, 0.75)).normalized(), (0.98 - 0.1 * k) * s, 0.36 * s, fin, tip, -0.2 * side, 0.1, {"rows": 3, "rim": horn if grand > 0 and not burn else null, "edge": 0.2, "taper": 1.0, "belly": 0.36, "glow": burn})
	if grand > 0:
		for k in 3:
			for side in [-1.0, 1.0]:
				tress(b, at + basis * Vector3(0, 0.46 - 0.08 * k, -0.1 - 0.24 * k) * s, (basis * Vector3(0, 1.0 - 0.2 * k, -0.8)).normalized(), basis.x * side, (0.42 - 0.04 * k) * s, 0.26 * s, fin, tip, -0.2 * side, 0.0, {"rows": 2, "taper": 1.0})


## A dragon's body along [param path] ([method Tailor.curve]): plated belly on the side of
## [param inner] (one point a point of the path: what it is wound round), scaled hide and a
## finned ridge outside. [param thick]: Callable(u) -> radius.
static func serpent(b: Dictionary, path: Array, inner: Array, thick: Callable, hide: Color, belly: Color, fin: Color, tip: Color, spines := 2) -> void:
	var n := path.size() - 1
	var pts := []
	var cols := []
	var outs := []
	var ridge := []
	for i in n + 1:
		var u := float(i) / n
		var along := ((path[mini(i + 1, n)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var up := (path[i] as Vector3) - (inner[i] as Vector3)
		up = (up - along * up.dot(along)).normalized()
		var side := along.cross(up).normalized()
		var r: float = thick.call(u)
		var line := []
		var tint := []
		var out := []
		for v in [[180.0, belly.darkened(0.15), 0.8], [118.0, belly, 0.95], [118.0, hide.darkened(0.2), 0.98], [58.0, hide, 1.02], [0.0, hide.lightened(0.16), 1.1], [-58.0, hide, 1.02], [-118.0, hide.darkened(0.2), 0.98], [-118.0, belly, 0.95], [-180.0, belly.darkened(0.15), 0.8]]:
			var a := deg_to_rad(float(v[0]))
			var d := up * cos(a) + side * sin(a)
			line.append((path[i] as Vector3) + d * r * float(v[2]))
			tint.append(v[1])
			out.append(d)
		pts.append(line)
		cols.append(tint)
		outs.append(out)
		ridge.append([(path[i] as Vector3) + up * r * 1.04, up, along, side, r])
	K.grid(b, pts, cols, outs)
	if spines > 0:
		for i in range(1, n, spines):
			var q: Array = ridge[i]
			for s in [-1.0, 1.0]:
				tress(b, q[0], ((q[1] as Vector3) * 0.8 - (q[2] as Vector3) * 0.75).normalized(), (q[3] as Vector3) * s, float(q[4]) * 1.5, float(q[4]) * 1.1, fin, tip, 0.0, 0.0, {"rows": 2, "taper": 1.0})


## The rings a serpent winds round a straight axis from [param from] to [param to]: [path,
## the axis' points] with [param turns] turns at the radii [param rx], [param rz] (times
## [param swell]: Callable(u)).
static func winding(from: Vector3, to: Vector3, rx: float, rz: float, turns: float, n: int, start := 0.0, swell := Callable()) -> Array:
	var path := []
	var inner := []
	for i in n + 1:
		var u := float(i) / n
		var a := start + TAU * turns * u
		var c := from.lerp(to, u)
		var w: float = swell.call(u) if swell.is_valid() else 1.0
		path.append(c + Vector3(sin(a) * rx, 0, cos(a) * rz) * w)
		inner.append(c)
	return [path, inner]


# --- The gods' own weapons -------------------------------------------------------

## Hangs a held weapon under [param root], drawn once by [param paint] (a Callable that takes
## the builder) and kept with the other weapons' meshes.
static func forge(root: Node3D, key: String, motif: String, paint: Callable) -> void:
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		b["motif"] = motif
		paint.call(b)
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	var made := root.get_child(-1) as MeshInstance3D
	made.set_meta("divine_gear", true)
	made.set_meta("polished", true)


## A spray of laurel over [param map] along the flat points [param pts]: [param pairs] of
## leaves [param leaf] long, growing smaller to a single one at the end.
static func laurel(b: Dictionary, map: Callable, pts: Array, leaf: float, pairs: int, z: float, color: Color, tip: Color) -> void:
	var line := []
	for p in pts:
		line.append(Vector3(p.x, p.y, 0))
	line = Tailor.curve(line, 4)
	var n := line.size() - 1
	for k in pairs:
		var u := (k + 0.3) / float(pairs)
		var i := mini(int(u * n), n - 1)
		var at: Vector3 = (line[i] as Vector3).lerp(line[i + 1], u * n - i)
		var along: Vector3 = ((line[i + 1] as Vector3) - (line[i] as Vector3)).normalized()
		var side := Vector3(-along.y, along.x, 0)
		var s := leaf * (1.0 - 0.3 * u)
		for way in [-1.0, 1.0]:
			_leaf(b, map, at, (along + side * way * 0.75).normalized(), s, z, color, tip)
	var last: Vector3 = line[n]
	_leaf(b, map, last - ((last - (line[n - 1] as Vector3)).normalized() * leaf * 0.3), (last - (line[n - 1] as Vector3)).normalized(), leaf * 0.8, z, color, tip)


## One leaf of it: two facets over a raised rib.
static func _leaf(b: Dictionary, map: Callable, at: Vector3, dir: Vector3, s: float, z: float, color: Color, tip: Color) -> void:
	var side := Vector3(-dir.y, dir.x, 0)
	var spine := []
	var edge := [[], []]
	for e in [[0.0, 0.05, 0.0], [0.42, 0.23, 0.12], [1.0, 0.0, 0.03]]:
		var c := at + dir * s * float(e[0])
		spine.append(map.call(c + Vector3(0, 0, z + s * float(e[2]) + s * 0.05)))
		for w in 2:
			edge[w].append(map.call(c + side * s * float(e[1]) * (1.0 if w == 0 else -1.0) + Vector3(0, 0, z)))
	var out: Vector3 = (map.call(at + Vector3(0, 0, z + 0.01)) as Vector3) - (map.call(at + Vector3(0, 0, z)) as Vector3)
	for w in 2:
		var tone := color.lightened(0.14) if w == 0 else color.darkened(0.1)
		K.grid(b, [edge[w], spine], [[tone.darkened(0.12), tone, tip], [tone, tone.lightened(0.1), tip]], out)
