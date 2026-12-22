class_name Couture
extends RefCounted
## The cloth, glass and trims the priest's, the bard's and the umbrella mage's wardrobes
## share, on top of Tailor: robes and sleeves cut as one folded sheet round the body,
## stained-glass windows, flared crosses, plumes, ruffles, tassels.
## Same builder and frames as Tailor ([param basis]: x across, y up, z out).


## Cloth (or metal) hung round the basis' y axis: [param rows] from the top down, each
## Vector3(y, half width, half depth), between the angles [param from] and [param to]
## (degrees, 0 is the front). [param folds] soft folds deepen by [param deep] towards the
## hem; [param cutting] shapes the hem by [param drop]: "back" (longer behind), "points",
## "scallop", "tails" (longest at the two ends). Trimmed in [param rim] at the hem and,
## when open, down both edges.
static func loft(b: Dictionary, at: Vector3, basis: Basis, rows: Array, ramp: Array, rim: Variant = null, from := -180.0, to := 180.0, folds := 0, deep := 0.0, n := 22, cutting := "", drop := 0.0, glow := false, edge := 0.22) -> void:
	var last := rows.size() - 1
	var top: float = rows[0].x
	var tall := absf(rows[last].x - top) + 0.0001
	var pts := []
	var cols := []
	for i in last + 1:
		var row: Vector3 = rows[i]
		var u := absf(row.x - top) / tall
		if tall < 0.03:
			u = float(i) / last
		var line := []
		var tint := []
		for j in n + 1:
			var f := float(j) / n
			var a := deg_to_rad(lerpf(from, to, f))
			var wave := cos(folds * TAU * f) if folds > 0 else 0.0
			var out := 1.0 + deep * wave * (0.25 + 0.75 * u)
			var y := row.x - drop * u * u * _hem(cutting, f, a, folds)
			line.append(at + basis * Vector3(sin(a) * row.y * out, y, cos(a) * row.z * out))
			tint.append(shade_of(ramp, u, 0.09 - 0.09 * wave if folds > 0 else 0.0))
		pts.append(line)
		cols.append(tint)
	for i in last:
		var y: float = (rows[i].x + rows[i + 1].x) * 0.5
		var lean: float = (rows[i + 1].y - rows[i].y)
		Tailor.sheet(b, [pts[i], pts[i + 1]], [cols[i], cols[i + 1]], at + basis * Vector3(0, y - lean * 0.6, 0), glow)
	if not rim is Color:
		return
	var axis := at + basis * Vector3(0, rows[last].x, 0)
	var up := basis * Vector3(0, tall * 0.004 + 0.001, 0)
	var hem := [[], []]
	var tints := [[], []]
	for j in n + 1:
		var foot: Vector3 = pts[last][j]
		var above: Vector3 = pts[last - 1][j]
		var out := (foot - axis).normalized() * 0.0035
		hem[0].append(foot.lerp(above, edge) + out)
		hem[1].append(foot + (foot - above).normalized() * 0.004 + out * 0.6)
		tints[0].append((rim as Color).lightened(0.12))
		tints[1].append(rim)
	Tailor.sheet(b, hem, tints, axis - up * 4.0)
	if to - from < 359.0:
		for side in 2:
			var j := 0 if side == 0 else n
			var k := 1 if side == 0 else n - 1
			var strip := []
			var paint := []
			for i in last + 1:
				var p0: Vector3 = pts[i][j]
				var p1: Vector3 = pts[i][k]
				var out := (p0 - (at + basis * Vector3(0, rows[i].x, 0))).normalized() * 0.0035
				strip.append([p0 + (p0 - p1).normalized() * 0.003 + out, p0 + (p1 - p0).normalized() * 0.011 + out])
				paint.append([rim, rim])
			Tailor.sheet(b, strip, paint, at + basis * Vector3(0, -tall * 0.5, 0))


static func _hem(cutting: String, f: float, a: float, folds: int) -> float:
	match cutting:
		"back": return 0.5 - 0.5 * cos(a)
		"front": return 0.5 + 0.5 * cos(a)
		"tails": return absf(f * 2.0 - 1.0)
		"slope": return f
		"rise": return 1.0 - f
		"points": return 1.0 - absf(fposmod(f * folds + 0.5, 1.0) * 2.0 - 1.0) if folds > 0 else 0.0
		"scallop": return absf(sin(PI * f * maxi(folds, 1)))
	return 0.0


static func shade_of(ramp: Array, u: float, dim: float) -> Color:
	return Tailor.shade(ramp, u).darkened(maxf(dim, 0.0))


## A flat hoop facing the basis' +z, [param half] wide either side of the radius
## [param r], bevelled to [param thick] in front, plain behind; [param tall] squashes it.
static func hoop(b: Dictionary, at: Vector3, basis: Basis, r: float, half: float, thick: float, color: Color, from := 0.0, to := 360.0, n := 22, tall := 1.0, glow := false) -> void:
	for face: float in [1.0, -1.0]:
		var pts := [[], [], []] if face > 0.0 else [[], []]
		var cols := [[], [], []] if face > 0.0 else [[], []]
		for j in n + 1:
			var a := deg_to_rad(lerpf(from, to, float(j) / n))
			for e in pts.size():
				var out := r + ((e - 1) * half if face > 0.0 else (e * 2 - 1) * half)
				pts[e].append(at + basis * Vector3(sin(a) * out, cos(a) * out * tall, face * (thick if e == 1 and face > 0.0 else 0.0)))
				cols[e].append([color.darkened(0.16), color.lightened(0.14), color][e])
		Tailor.sheet(b, pts, cols, at - basis.z * face * 10.0, glow)


## A collar standing round the neck, open at the throat by [param gap] degrees either
## side: [param front] high at its ends, [param back] behind, leaning out by [param flare].
static func collar(b: Dictionary, at: Vector3, r: Vector2, front: float, back: float, flare: float, gap: float, ramp: Array, rim: Variant = null, n := 18) -> void:
	var pts := [[], [], []]
	var cols := [[], [], []]
	var lip := [[], []]
	var gold := [[], []]
	for j in n + 1:
		var a := deg_to_rad(lerpf(gap, 360.0 - gap, float(j) / n))
		var behind := 0.5 - 0.5 * cos(a)
		var tall := lerpf(front, back, behind)
		for e in 3:
			var u := 1.0 - e * 0.5
			var out := 1.0 + flare * u * u * (0.5 + 0.5 * behind) / r.x
			pts[e].append(at + Vector3(sin(a) * r.x * out, tall * u, cos(a) * r.y * out))
			cols[e].append(Tailor.shade(ramp, e * 0.5))
		if rim is Color:
			for e in 2:
				var out := 1.0 + (flare * (0.5 + 0.5 * behind) + 0.002 + e * 0.005) / r.x
				lip[e].append(at + Vector3(sin(a) * r.x * out, tall * (0.9 if e == 0 else 1.02), cos(a) * r.y * out))
				gold[e].append(rim)
	Tailor.sheet(b, pts, cols, at)
	if rim is Color:
		Tailor.sheet(b, lip, gold, at - Vector3(0, 0.05, 0))


## A stained-glass window: [param n] panes of light in the colours [param glass] between
## the radii [param r0] and [param r1], leaded in [param metal], seen from both sides.
## [param from] and [param to] (degrees, 0 is up) cut it to an arch. [param lancet] > 0
## draws every pane out into a pointed arch of that height beyond the rim.
static func window(b: Dictionary, at: Vector3, basis: Basis, r0: float, r1: float, n: int, glass: Array, metal: Color, from := 0.0, to := 360.0, lancet := 0.0, bar := 0.0065) -> void:
	var step := (to - from) / n
	for k in n:
		var color: Color = glass[k % glass.size()]
		var a0 := from + step * k
		var steps := 4 if n < 12 or lancet > 0.0 else 2
		var pts := [[], [], []]
		var cols := [[], [], []]
		for j in steps + 1:
			var f := float(j) / steps
			var a := deg_to_rad(a0 + step * f)
			var tip := lancet * (1.0 - pow(absf(f * 2.0 - 1.0), 1.5))
			for e in 3:
				var r := [r0, lerpf(r0, r1, 0.5), r1 + tip][e] as float
				pts[e].append(at + basis * Vector3(sin(a) * r, cos(a) * r, 0))
				cols[e].append([color.lightened(0.5), color.lightened(0.12), color.darkened(0.1)][e])
		Tailor.sheet(b, pts, cols, at - basis.z * 10.0, true)
		if lancet > 0.0:
			var lead := [[], []]
			var tint := [[], []]
			for j in steps + 1:
				var f := float(j) / steps
				var a := deg_to_rad(a0 + step * f)
				var tip := lancet * (1.0 - pow(absf(f * 2.0 - 1.0), 1.5))
				for e in 2:
					var r := r1 + tip + (e * 2.0 - 0.6) * bar
					lead[e].append(at + basis * Vector3(sin(a) * r, cos(a) * r, 0.0))
					tint[e].append(metal.lightened(0.1) if e == 0 else metal)
			Tailor.sheet(b, lead, tint, at - basis.z * 10.0)
	for k in (n if to - from >= 359.0 else n + 1):
		var a := deg_to_rad(from + step * k)
		var mid := (r0 + r1) * 0.5
		var turned := basis * Basis(Vector3.BACK, -a)
		var spoke := at + turned * Vector3(0, mid, 0)
		for face: float in [1.0, -1.0]:
			Tailor.sheet(b, [[spoke + turned * Vector3(-bar * 0.6, (r1 - r0) * 0.5, face * bar * 0.7), spoke + turned * Vector3(bar * 0.6, (r1 - r0) * 0.5, face * bar * 0.7)], [spoke + turned * Vector3(-bar * 0.6, (r0 - r1) * 0.5, face * bar * 0.7), spoke + turned * Vector3(bar * 0.6, (r0 - r1) * 0.5, face * bar * 0.7)]], [[metal, metal], [metal, metal]], at - turned.z * face * 10.0)
	hoop(b, at, basis, r0, bar, bar * 1.2, metal, from, to, clampi(n * 2, 10, 20))
	hoop(b, at, basis, r1, bar, bar * 1.2, metal, from, to, clampi(n * 2, 10, 24))


## A flared cross facing +z, [param s] from its heart to an arm's end; [param foot]
## lengthens the lower arm.
static func cross(b: Dictionary, at: Vector3, basis: Basis, s: float, color: Color, gem: Variant = null, foot := 1.0, glow := false) -> void:
	for k in 4:
		var turned := basis * Basis(Vector3.BACK, PI * 0.5 * k)
		var long := s * (foot if k == 2 else 1.0)
		var w := s * 0.42
		var pts := [[-w * 0.3, 0.0], [-w, long], [w, long], [w * 0.3, 0.0]]
		var peak := at + turned * Vector3(0, long * 0.5, s * 0.22)
		for face: float in [1.0, -1.0]:
			for i in 4:
				var p0: Array = pts[i]
				var p1: Array = pts[(i + 1) % 4]
				tri(b, at + turned * Vector3(p0[0], p0[1], 0), at + turned * Vector3(p1[0], p1[1], 0), at + turned * Vector3(0, long * 0.55, face * s * 0.2), color.lightened(0.12) if i < 2 else color.darkened(0.06), basis.z * face, glow)
	if gem is Color:
		Tailor.jewel(b, at + basis * Vector3(0, 0, s * 0.12), basis, Vector3(s * 0.62, s * 0.62, s * 0.24), gem, color.lightened(0.2))


## One flat triangle whose lit side looks along [param hint].
static func tri(b: Dictionary, a: Vector3, c: Vector3, d: Vector3, color: Color, hint: Vector3, glow := false) -> void:
	ParasolGearArt._tri(b, a, c, d, color, color, color, hint, glow)


## A long soft plume along [param path] (Tailor.curve's points), [param wide] at its
## fullest, its vanes lying across [param flat]; pale shaft, curling tip.
static func plume(b: Dictionary, path: Array, wide: float, ramp: Array, flat: Vector3, shaft: Variant = null) -> void:
	var n := path.size() - 1
	var pts := []
	var cols := []
	for i in n + 1:
		var u := float(i) / n
		var along: Vector3 = (path[mini(i + 1, n)] - path[maxi(i - 1, 0)]).normalized()
		var side := along.cross(flat).normalized()
		var up := side.cross(along).normalized()
		var half := wide * 0.5 * pow(sin(PI * clampf(0.1 + u * 0.88, 0.0, 1.0)), 0.7) * (0.84 if i % 2 == 0 else 1.1)
		var tint := Tailor.shade(ramp, u)
		pts.append([path[i] - side * half - up * wide * 0.1 - along * wide * 0.12, path[i] - side * half * 0.5 + up * wide * 0.06, path[i] + up * wide * 0.03, path[i] + side * half * 0.5 + up * wide * 0.06, path[i] + side * half - up * wide * 0.1 - along * wide * 0.12])
		cols.append([tint.lightened(0.2), tint, tint.darkened(0.12), tint, tint.lightened(0.2)])
	var mid: Vector3 = path[n / 2]
	Tailor.sheet(b, pts, cols, mid - flat.normalized() * 10.0)
	if shaft is Color:
		var radii := []
		for i in n + 1:
			radii.append(wide * 0.045 * (1.0 - 0.8 * float(i) / n))
		Tailor.horn(b, path.map(func(p: Vector3) -> Vector3: return p + flat.normalized() * wide * 0.05), radii, [shaft], false, 4)


## A gathered frill round the basis' y axis: [param r] at its root, [param out] wide.
static func ruffle(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, out: float, fall: float, color: Color, rim: Variant = null, waves := 9, from := -180.0, to := 180.0) -> void:
	var n := waves * 4
	loft(b, at, basis, [Vector3(0, r.x, r.y), Vector3(-fall * 0.35, r.x + out * 0.65, r.y + out * 0.65), Vector3(-fall, r.x + out, r.y + out)], [color.darkened(0.1), color, color.lightened(0.1)], rim, from, to, waves, 0.12, n, "", 0.0, false, 0.2)


## A tassel: a gold knob and a bell of thread.
static func tassel(b: Dictionary, at: Vector3, basis: Basis, length: float, color: Color, cap: Color) -> void:
	Tailor.turn(b, at, basis, [Vector2(0.001, 0), Vector2(length * 0.1, -length * 0.1), Vector2(length * 0.06, -length * 0.24)], [cap.lightened(0.2), cap], 6)
	Tailor.turn(b, at, basis, [Vector2(length * 0.07, -length * 0.22), Vector2(length * 0.15, -length * 0.45), Vector2(length * 0.17, -length)], [color.darkened(0.12), color, color.lightened(0.2)], 6)


## A ball, smooth: pearls, bells, orbs.
static func ball(b: Dictionary, at: Vector3, r: float, color: Color, glow := false, sides := 8) -> void:
	Tailor.turn(b, at, Basis.IDENTITY, [Vector2(0.0005, r), Vector2(r * 0.72, r * 0.7), Vector2(r, 0), Vector2(r * 0.72, -r * 0.7), Vector2(0.0005, -r)], [color.lightened(0.35), color, color.darkened(0.2)], sides, glow)


## A cut ray standing out of [param at] along [param angle] (radians from +y, clockwise)
## in the basis' xy plane.
static func ray(b: Dictionary, at: Vector3, basis: Basis, angle: float, from: float, length: float, wide: float, color: Color, glow := false) -> void:
	var turned := basis * Basis(Vector3.BACK, -angle)
	var root := at + turned * Vector3(0, from, 0)
	var tip := root + turned * Vector3(0, length, 0)
	for face: float in [1.0, -1.0]:
		var ridge := root + turned * Vector3(0, length * 0.22, face * wide * 0.3)
		for s: float in [1.0, -1.0]:
			var side := root + turned * Vector3(s * wide * 0.5, length * 0.22, 0)
			var tone := color.lightened(0.14) if s > 0.0 else color.darkened(0.1)
			tri(b, root, side, ridge, tone, basis.z * face + turned.x * s * 0.3, glow)
			tri(b, side, tip, ridge, tone, basis.z * face + turned.x * s * 0.3, glow)


## A cloth band hanging from the neck or the belt (stoles, sashes, banners): straight,
## bordered, with a gold hem, a fringe and, when given, a cross on it.
static func band(b: Dictionary, at: Vector3, basis: Basis, length: float, width: float, ramp: Array, rim: Color, sign: Variant = null, kick := 0.02, foot := "straight", fringe := true) -> void:
	Tailor.panel(b, at, basis, length, width, ramp, rim, foot, kick, 0.06, 0.0, 0.0, width * 0.09, false, 6)
	var slope := Basis(Vector3.RIGHT, -atan2(1.7 * kick, length))
	if sign is Color:
		var u := 0.72
		cross(b, at + basis * Vector3(0, -length * u, kick * u * u + width * 0.075), basis * slope, width * 0.26, sign)
	if fringe and foot == "straight":
		var half := width * 0.5
		var u := 0.93
		Tailor.panel(b, at + basis * Vector3(0, -length * u, kick * u * u + 0.003), basis * slope, length * 0.07 + width * 0.16, width * 1.02, [rim, rim.lightened(0.25)], null, "straight", 0.0, 0.05, 0.0, 0.0, 0.0, false, 1)


## A light leaf standing up from [param at] in [param basis]: a feather, a crown's
## petal, an arch. [param shape] as in Tailor.cut; [param lean] tips it back or out,
## [param bulge] rounds it.
static func leaf(b: Dictionary, at: Vector3, basis: Basis, h: float, w: float, ramp: Array, shape := "leaf", lean := 0.0, bulge := 0.14, rows := 4, glow := false) -> void:
	var pts := []
	var cols := []
	for i in rows + 1:
		var u := float(i) / rows
		if shape in ["round", "shield"]:
			u = sin(PI * 0.5 * u)
		var half := Tailor.cut(shape, u) * w
		var y := h * u
		var tint := Tailor.shade(ramp, u)
		pts.append([at + basis * Vector3(-half, y, lean * u * u), at + basis * Vector3(0, y, lean * u * u + w * bulge * sin(PI * minf(0.15 + u, 1.0))), at + basis * Vector3(half, y, lean * u * u)])
		cols.append([tint.darkened(0.06), tint.lightened(0.06), tint.darkened(0.1)])
	Tailor.sheet(b, pts, cols, at + basis * Vector3(0, h * 0.4, -10.0), glow)


## A small wing of [param n] feathers fanned from [param at] towards the basis' +x, gold
## showing at the feathers' tips: shoulders, temples, ankles, weapon guards.
static func wing(b: Dictionary, at: Vector3, basis: Basis, length: float, n: int, ramp: Array, tip: Color, from := 70.0, to := 0.0, wide := 0.28) -> void:
	for k in n:
		var u := float(k) / maxi(n - 1, 1)
		var turned := basis * Basis(Vector3.BACK, deg_to_rad(lerpf(from, to, u) - 90.0))
		var long := length * (1.0 - 0.42 * u)
		leaf(b, at + basis * Vector3(0, -u * length * 0.1, u * length * 0.07), turned, long, length * wide * (1.0 - 0.3 * u), [ramp[0], ramp[-1], ramp[-1], tip], "leaf", 0.0, 0.12, 5)


## A crown: a band of half widths [param r] with [param n] leaves standing on it between
## the angles [param from] and [param to] (0 is the brow), the tallest in front; every
## leaf metal with an inlay.
static func crown(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, band: float, n: int, height: float, metal: Color, inlay: Color, shape := "point", from := -180.0, to := 180.0, lean := 0.012, glow := false, narrow := 1.0) -> void:
	loft(b, at, basis, [Vector3(band * 0.5, r.x * 0.985, r.y * 0.985), Vector3(0, r.x * 1.03, r.y * 1.03), Vector3(-band * 0.5, r.x * 0.985, r.y * 0.985)], [metal.lightened(0.2), metal, metal.darkened(0.18)], null, from, to, 0, 0.0, 20)
	var span := deg_to_rad(to - from) / n * (r.x + r.y) * 0.5
	for k in n:
		var a := deg_to_rad(lerpf(from, to, (k + 0.5) / n))
		var tall := height * (0.66 + 0.34 * cos(a))
		var turned := basis * Basis(Vector3.UP, a)
		var root := at + basis * Vector3(sin(a) * r.x, band * 0.3, cos(a) * r.y)
		leaf(b, root, turned, tall, span * 1.02 * narrow, [metal.darkened(0.08), metal, metal.lightened(0.2)], shape, lean, 0.1)
		leaf(b, root + turned * Vector3(0, tall * 0.1, span * 0.05), turned, tall * 0.68, span * 0.6 * narrow, [inlay.darkened(0.08), inlay.lightened(0.15)], shape, lean * 0.7, 0.14, 3, glow)


## A smooth hoop of metal round the basis' y axis (belts, bangles, rings).
static func bangle(b: Dictionary, at: Vector3, basis: Basis, r: Vector2, half: float, metal: Color, n := 18) -> void:
	loft(b, at, basis, [Vector3(half, r.x - half * 0.5, r.y - half * 0.5), Vector3(0, r.x + half * 0.6, r.y + half * 0.6), Vector3(-half, r.x - half * 0.5, r.y - half * 0.5)], [metal.lightened(0.2), metal, metal.darkened(0.16)], null, -180.0, 180.0, 0, 0.0, n)
