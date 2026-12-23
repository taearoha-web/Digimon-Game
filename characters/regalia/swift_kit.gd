extends RefCounted
## What the light classes wear and wield is cut from (archer, assassin, gunslinger), on top
## of Tailor and HeavyKit: curved leaves of plate or cloth with their border worked in, long
## coats with piping, an embroidered band and a lining, branches and straps laid on the body's
## own skin, cut stones in a setting. basis: x across, y up, z out; a piece hangs along -y.
const K := preload("res://characters/regalia/heavy_kit.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")

## Half widths down a cut, of a unit half width.
const CUTS := {
	"leaf": [0.28, 0.66, 0.9, 1.0, 0.96, 0.82, 0.58, 0.3, 0.0],
	"petal": [0.5, 0.74, 0.9, 0.98, 1.0, 0.92, 0.72, 0.4, 0.0],
	"ogee": [0.86, 0.95, 1.0, 0.99, 0.92, 0.77, 0.52, 0.24, 0.0],
	"shield": [0.84, 0.92, 0.97, 1.0, 1.0, 0.95, 0.82, 0.54, 0.0],
	"blade": [0.55, 0.78, 0.94, 1.0, 0.95, 0.82, 0.62, 0.36, 0.0],
	"feather": [0.3, 0.62, 0.84, 0.95, 1.0, 0.98, 0.88, 0.62, 0.0],
	"tail": [0.72, 0.8, 0.87, 0.93, 0.98, 1.0, 0.9, 0.55, 0.0],
	"vine": [0.55, 0.85, 1.0, 1.0, 0.92, 0.8, 0.64, 0.42, 0.0],
	"horn": [1.0, 0.94, 0.86, 0.77, 0.67, 0.55, 0.41, 0.24, 0.0],
	"strap": [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0],
	"limb": [0.66, 0.9, 1.0, 0.98, 0.88, 0.74, 0.58, 0.42, 0.26],
	"spindle": [0.0, 0.5, 0.82, 0.97, 1.0, 0.97, 0.82, 0.5, 0.0],
}


static func wide(cut: String, u: float) -> float:
	var t: Array = CUTS[cut]
	var f := clampf(u, 0.0, 1.0) * (t.size() - 1)
	var i := mini(int(f), t.size() - 2)
	return lerpf(t[i], t[i + 1], f - i)


## The one shape everything is made of: a creased band along [param path] with its face to
## [param outs] (a direction, or one a point), [param width] at its widest, coloured by
## [param fill] from root to tip and bordered in [param rim].
## [param o]: band (the border's width), round (how far its middle stands up, of its width),
## vein (a colour: a raised rib down the middle), lit (on the glow surface).
static func lay(b: Dictionary, path: Array, outs: Variant, width: float, cut: String, fill: Array, rim: Variant = null, o := {}) -> void:
	var n := path.size() - 1
	var band: float = o.get("band", 0.006)
	var high: float = o.get("round", 0.16)
	var vein: Variant = o.get("vein")
	var pts := []
	var cols := []
	var hints := []
	for i in n + 1:
		var u := float(i) / n
		var along: Vector3 = ((path[mini(i + 1, n)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
		var out: Vector3 = outs if outs is Vector3 else outs[i]
		var side := along.cross(out).normalized()
		out = side.cross(along).normalized()
		var half := wide(cut, u) * width * 0.5
		var mid := half * 2.0 * high
		var c := Tailor.shade(fill, u)
		var row := []
		var tint := []
		var spots := []
		if rim is Color:
			var k := maxf(half - band, 0.0)
			var lift := mid * (1.0 - (k / maxf(half, 0.0001))) + band * 0.3
			spots = [[-half, 0.0, (rim as Color).darkened(0.12)], [-k, lift, rim], [-k, lift, c.darkened(0.16)], [0.0, mid + band * 0.1, c.lightened(0.07)], [k, lift, c.darkened(0.08)], [k, lift, (rim as Color).lightened(0.1)], [half, 0.0, rim]]
		else:
			spots = [[-half, 0.0, c.darkened(0.14)], [0.0, mid, c.lightened(0.07)], [half, 0.0, c.darkened(0.06)]]
		if vein is Color:
			var v := half * float(o.get("rib", 0.13))
			var at := spots.size() / 2
			var top: float = spots[at][1]
			spots[at] = [0.0, top + v * 0.8, (vein as Color).lightened(0.12)]
			spots.insert(at + 1, [v, top - v * 0.2, vein])
			spots.insert(at + 2, [v, top - v * 0.2, c])
			spots.insert(at, [-v, top - v * 0.2, vein])
			spots.insert(at, [-v, top - v * 0.2, c])
		for s in spots:
			row.append((path[i] as Vector3) + side * float(s[0]) + out * float(s[1]))
			tint.append(s[2])
		pts.append(row)
		cols.append(tint)
		var line := []
		line.resize(row.size())
		line.fill(out)
		hints.append(line)
	K.grid(b, pts, cols, hints, bool(o.get("lit", false)))


## A leaf, plate, feather or tasset hanging from [param at]. [param o] as in [method lay],
## and: cut, bend (radians its tip turns outward, minus: back in), sway (its tip's drift
## sideways), rows.
static func petal(b: Dictionary, at: Vector3, basis: Basis, length: float, width: float, fill: Array, rim: Variant = null, o := {}) -> void:
	var bend: float = o.get("bend", 0.0)
	var sway: float = o.get("sway", 0.0)
	var rows: int = o.get("rows", 6)
	var path := []
	var outs := []
	for i in rows + 1:
		var u := float(i) / rows
		var a := bend * u
		var down := length * (sin(a) / bend if absf(bend) > 0.01 else u)
		var out := length * ((1.0 - cos(a)) / bend if absf(bend) > 0.01 else 0.0)
		path.append(at + basis * Vector3(sway * u * u, -down, out))
		outs.append(basis * Vector3(0, sin(a), cos(a)))
	lay(b, path, outs, width, o.get("cut", "leaf"), fill, rim, o)


## Hanging along [param dir] with its face to [param face]: a basis for [method petal].
static func aim(dir: Vector3, face := Vector3.BACK) -> Basis:
	var y := -dir.normalized()
	var x := y.cross(face).normalized()
	return Basis(x, y, x.cross(y))


## Facing [param yaw] degrees round the body (0 the front, 90 its left), hem out by
## [param lean] degrees, turned in its own plane by [param roll].
static func facing(yaw: float, lean := 0.0, roll := 0.0) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(yaw)) * Basis(Vector3.RIGHT, -deg_to_rad(lean)) * Basis(Vector3.BACK, deg_to_rad(roll))


static func round_at(yaw: float, r: Vector2, y: float) -> Vector3:
	var a := deg_to_rad(yaw)
	return Vector3(sin(a) * r.x, y, cos(a) * r.y)


## A panel let into both faces of a [method Cuts.blade] (the same [param path], widths and
## [param thick]): [param shape] is how far it reaches of the blade's half widths, root to
## tip, [param rim] its border, standing off by [param lift].
static func inlay(b: Dictionary, path: Array, left: Array, right: Array, thick: float, shape: Array, fill: Array, rim: Variant = null, band := 0.012, lift := 0.004, glow := false) -> void:
	var n := path.size()
	var most: float = maxf(left.max() + right.max(), 0.0001)
	for face: float in [1.0, -1.0]:
		var pts := []
		var cols := []
		for i in n:
			var along: Vector3 = ((path[mini(i + 1, n - 1)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
			var side := Vector3.BACK.cross(along).normalized()
			var deep := thick * minf(1.0, 0.25 + 2.0 * (left[i] + right[i]) / most)
			var u := float(i) / (n - 1) * (shape.size() - 1)
			var k := mini(int(u), shape.size() - 2)
			var f := lerpf(shape[k], shape[k + 1], u - k)
			var c := Tailor.shade(fill, float(i) / (n - 1))
			var row := []
			var tint := []
			var xs := [[-1.0, 2], [-1.0, 1], [-1.0, 0], [0.0, 0], [1.0, 0], [1.0, 1], [1.0, 2]] if rim is Color else [[-1.0, 0], [0.0, 0], [1.0, 0]]
			for x in xs:
				var half: float = left[i] if float(x[0]) < 0.0 else right[i]
				var out := absf(x[0]) * f * half
				if rim is Color and int(x[1]) != 2:
					out = maxf(out - band * absf(x[0]), 0.0)
				row.append((path[i] as Vector3) - side * out * signf(x[0]) + Vector3(0, 0, face * (deep * (1.0 - out / maxf(half, 0.0001)) + lift)))
				tint.append((rim as Color) if rim is Color and int(x[1]) >= 1 else c.lightened(0.08 if float(x[0]) == 0.0 else 0.0))
			pts.append(row)
			cols.append(tint)
		K.grid(b, pts, cols, Vector3(0, 0, face), glow)


## [method lay] on both faces of something flat: a bow's limb, a blade, a guard.
static func twice(b: Dictionary, path: Array, face: Vector3, width: float, cut: String, fill: Array, rim: Variant = null, o := {}) -> void:
	lay(b, path, face, width, cut, fill, rim, o)
	lay(b, path, -face, width, cut, fill, rim, o)


# --- Skins: Callable(Vector2(yaw, y or latitude), lift) -> Vector3 --------------------

const TORSO := [[0.1, 0.084, 0.075], [0.088, 0.094, 0.082], [0.07, 0.117, 0.1], [0.03, 0.131, 0.113], [-0.01, 0.131, 0.114], [-0.05, 0.128, 0.112], [-0.13, 0.136, 0.121]]


## The dressed chest: [param q] is (yaw, y) in the chest's frame.
static func torso(q: Vector2, lift := 0.0) -> Vector3:
	var k := 0
	while k < TORSO.size() - 2 and q.y < TORSO[k + 1][0]:
		k += 1
	var u := inverse_lerp(TORSO[k][0], TORSO[k + 1][0], q.y)
	var a := deg_to_rad(q.x)
	return Vector3(sin(a) * (lerpf(TORSO[k][1], TORSO[k + 1][1], u) + lift), q.y, cos(a) * (lerpf(TORSO[k][2], TORSO[k + 1][2], u) + lift) - 0.007)


## A waistcoat under the coat, from the belt up to the ribs (the belt's frame): when he
## draws or bends, the coat slides off it and no gap opens.
static func waistcoat(b: Dictionary, cloth: Color, edge: Color, top := 0.216) -> void:
	var at := Vector3(0, top, 0.005)
	var r := Vector2(0.104, 0.076)  # (flat, as the chest is when he bends)
	Cuts.band(b, at, Basis.IDENTITY, r, [Vector2(-0.004, 0.003), Vector2(0.004, 0.0), Vector2(0.002, -0.008)], [edge.lightened(0.12), edge, edge.darkened(0.12)], -180.0, 180.0, 14)
	coat(b, at - Vector3(0, 0.008, 0), r + Vector2(0.001, 0.001), Vector2(0.133, 0.118), top - 0.092, -180.0, 180.0, [cloth], {"n": 14, "rows": 3, "bow": 2.0})


## How far the padded shoulder of the hero's own coat and the back of his vest stand out behind
## the arm, whatever the body and the arm's swing (the bow arm raised brings it round to the
## shoulder blade): the height, then the reach in millimetres at yaw 60, 70 ... 180.
const SHOULDER := [[0.15, 98, 98, 98, 98, 98, 98, 98, 98, 98, 98, 98, 98, 98], [0.125, 112, 118, 128, 134, 134, 134, 137, 136, 126, 119, 117, 113, 110],
	[0.105, 114, 122, 134, 143, 148, 149, 145, 137, 127, 121, 119, 114, 109], [0.085, 118, 132, 147, 156, 161, 162, 154, 145, 134, 125, 118, 113, 108],
	[0.065, 121, 134, 150, 161, 168, 170, 163, 154, 143, 133, 123, 115, 112], [0.045, 124, 135, 151, 162, 171, 176, 172, 158, 149, 142, 129, 118, 116],
	[0.025, 127, 137, 149, 158, 166, 171, 168, 160, 155, 151, 135, 120, 118], [0.005, 129, 138, 144, 150, 156, 158, 159, 160, 159, 154, 137, 121, 118],
	[-0.025, 129, 133, 135, 138, 142, 146, 150, 153, 153, 147, 132, 120, 117], [-0.055, 126, 127, 127, 126, 125, 124, 123, 121, 119, 118, 117, 116, 116]]


## The dressed chest where a mantle lies over its shoulders: [method torso], and behind the
## arms the mantle ([method yoke]).
static func mantled(q: Vector2, lift := 0.0) -> Vector3:
	var low := torso(q, lift)
	var yaw := absf(wrapf(q.x, -180.0, 180.0))
	if yaw <= 50.0 or q.y <= SHOULDER[-1][0]:
		return low
	var y := minf(q.y, SHOULDER[0][0])
	var k := 0
	while k < SHOULDER.size() - 2 and y < SHOULDER[k + 1][0]:
		k += 1
	var u := inverse_lerp(SHOULDER[k][0], SHOULDER[k + 1][0], y)
	var f := clampf((yaw - 60.0) / 10.0, 0.0, 12.0)
	var i := mini(int(f), 11)
	var reach := lerpf(lerpf(SHOULDER[k][i + 1], SHOULDER[k][i + 2], f - i), lerpf(SHOULDER[k + 1][i + 1], SHOULDER[k + 1][i + 2], f - i), u) * 0.001 + lift
	var a := deg_to_rad(q.x)
	var out := Vector3(sin(a) * reach, q.y, cos(a) * reach - 0.007)
	return low.lerp(out, smoothstep(50.0, 60.0, yaw)) if q.y < 0.1 else out


## A mantle of cloth over each shoulder and its blade, from [param from] degrees (before the
## arm) to [param to] (beside the spine), bordered in [param rim]: the padded shoulders of the
## hero's own coat never show, however the arms are raised. A scarf may lie over its [param top].
static func yoke(b: Dictionary, fill: Array, rim: Variant = null, from := 62.0, to := 164.0, band := 0.007, foot := -0.02, top := 0.148) -> void:
	for s: float in [-1.0, 1.0]:
		var rows := []
		for row: Vector3 in [Vector3(0.148, 8, -4), Vector3(0.12, 2, 0), Vector3(0.085, 0, 0), Vector3(0.045, 0, 0), Vector3(0.005, 3, -2), Vector3(foot, 9, -8)]:
			if row.x > top:
				continue
			rows.append(Vector3(row.x, s * (from + row.y), s * (to + row.z)))
		patch(b, mantled, rows, fill, rim, 0.002, band, 6)


## The back of the coat between the two halves of the [method yoke], a finger's breadth off the
## chest: the hero's own vest stays beneath it on every body.
static func spine(b: Dictionary, fill: Array, top := 0.1, from := 138.0, foot := -0.054) -> void:
	var rows := []
	for y: float in [0.1, 0.075, 0.05, 0.025, 0.0, -0.025, -0.054]:
		if y <= top and y >= foot:
			rows.append(Vector3(y, from, 360.0 - from))
	patch(b, mantled, rows, fill, null, 0.0005, 0.0, 9)


## A small bag on the belt behind the right hip (the belt's frame), over the one that a hero
## may carry there himself.
static func purse(b: Dictionary, hide: Color, rim: Color, stone: Color) -> void:
	var mid := Vector2(221.0, 0.143)
	var skin := func(q: Vector2, lift := 0.0) -> Vector3:
		var a := deg_to_rad(q.x)
		# (outside the coat's back, which hangs over the belt here)
		var r := 0.166 + lift - 0.04 * maxf(pow(absf(q.x - mid.x) / 25.0, 6.0), pow(absf(q.y - mid.y) / 0.046, 6.0))
		return Vector3(sin(a) * r, q.y, cos(a) * r - 0.005)
	var rows := [Vector2(0.189, 19), Vector2(0.183, 23), Vector2(0.162, 25), Vector2(0.126, 25), Vector2(0.104, 23), Vector2(0.097, 19)].map(func(v: Vector2) -> Vector3: return Vector3(v.x, mid.x - v.y, mid.x + v.y))
	patch(b, skin, rows, [hide.lightened(0.14), hide, hide.darkened(0.18)], null, 0.0, 0.0, 9)
	on(b, skin, [Vector2(mid.x, 0.187), Vector2(mid.x, 0.168), Vector2(mid.x, 0.13)], 0.112, "shield", [hide.lightened(0.24), hide.lightened(0.08)], rim, 0.0035, {"band": 0.0045, "round": 0.1})
	stud(b, skin.call(Vector2(mid.x, 0.143), 0.009), facing(mid.x), 0.0105, stone, 0.6, 6)


## A ball or an egg, for caps and cops: (yaw, latitude), both in degrees.
static func ball(at: Vector3, basis: Basis, r: Vector3) -> Callable:
	return func(q: Vector2, lift := 0.0) -> Vector3:
		var a := deg_to_rad(q.x)
		var l := deg_to_rad(q.y)
		var d := Vector3(sin(a) * cos(l), sin(l), cos(a) * cos(l))
		return at + basis * (d * r + d * lift)


## A straight tube (a greave's shin, a barrel): (yaw, y).
static func tube(at: Vector3, basis: Basis, r: Vector2, foot: Vector2, tall: float) -> Callable:
	return func(q: Vector2, lift := 0.0) -> Vector3:
		var a := deg_to_rad(q.x)
		var s := r.lerp(foot, clampf(-q.y / tall, 0.0, 1.0))
		return at + basis * Vector3(sin(a) * (s.x + lift), q.y, cos(a) * (s.y + lift))


## A branch, strap or leaf lying on [param skin] through the points [param line]
## (smoothed, [param steps] pieces a stretch), standing off it by [param lift].
static func on(b: Dictionary, skin: Callable, line: Array, width: float, cut: String, fill: Array, rim: Variant = null, lift := 0.004, o := {}) -> void:
	var smooth := Tailor.curve(line.map(func(p: Vector2) -> Vector3: return Vector3(p.x, p.y, 0)), int(o.get("steps", 3)))
	var path := []
	var outs := []
	for p: Vector3 in smooth:
		var q := Vector2(p.x, p.y)
		var low: Vector3 = skin.call(q, lift)
		path.append(low)
		outs.append(((skin.call(q, lift + 0.01) as Vector3) - low).normalized())
	lay(b, path, outs, width, cut, fill, rim, o)


## A branch on [param skin] with [param n] leaves growing along it, right and left in turn.
static func sprig(b: Dictionary, skin: Callable, line: Array, thick: float, n: int, long: float, wood: Color, leaf: Array, rim: Variant = null, lift := 0.004, o := {}) -> void:
	on(b, skin, line, thick, "vine", [wood], null, lift, {"round": 0.4, "steps": o.get("steps", 3)})
	var smooth := Tailor.curve(line.map(func(p: Vector2) -> Vector3: return Vector3(p.x, p.y, 0)), 6)
	for k in n:
		var u := lerpf(float(o.get("first", 0.22)), 1.0, float(k) / maxi(n - 1, 1))
		var i := clampi(int(u * (smooth.size() - 1)), 1, smooth.size() - 2)
		var at := Vector2(smooth[i].x, smooth[i].y)
		var here: Vector3 = skin.call(at, lift + 0.003)
		var out := ((skin.call(at, lift + 0.013) as Vector3) - here).normalized()
		var along: Vector3 = ((skin.call(Vector2(smooth[i + 1].x, smooth[i + 1].y), lift + 0.003) as Vector3) - skin.call(Vector2(smooth[i - 1].x, smooth[i - 1].y), lift + 0.003)).normalized()
		var side: Vector3 = along.cross(out) * (1.0 if k % 2 == 0 else -1.0) * float(o.get("hand", 1.0))
		var dir: Vector3 = along if k == n - 1 else (along * 0.8 + side * 0.75 + out * 0.12).normalized()
		petal(b, here, aim(dir, out), long * (1.0 - 0.3 * absf(u * 2.0 - 1.0)), long * float(o.get("fat", 0.42)), leaf, rim, {"rows": 4, "band": long * 0.07, "round": 0.2, "bend": 0.25})


## A panel of cloth or plate laid on [param skin]: [param rows] hold Vector3(y, from yaw,
## to yaw) from the top down, bordered in [param rim] by [param band] metres at its sides
## and its foot.
static func patch(b: Dictionary, skin: Callable, rows: Array, fill: Array, rim: Variant = null, lift := 0.003, band := 0.007, n := 6) -> void:
	var pts := []
	var cols := []
	var hints := []
	var last := rows.size() - 1
	for i in last + 1:
		var row: Vector3 = rows[i]
		var u := float(i) / last
		var c := Tailor.shade(fill, u)
		var xs := []
		if rim is Color:
			var arc := maxf(((skin.call(Vector2(row.y, row.x), lift) as Vector3) - skin.call(Vector2(lerpf(row.y, row.z, 0.5), row.x), lift)).length() * 2.0, 0.0001)
			var e := clampf(band / arc, 0.0, 0.5)
			xs = [[0.0, 0.0, 1], [e, 0.0025, 1], [e, 0.0025, 0]]
			for k in range(1, n):
				xs.append([lerpf(e, 1.0 - e, float(k) / n), 0.002, 0])
			xs.append_array([[1.0 - e, 0.0025, 0], [1.0 - e, 0.0025, 1], [1.0, 0.0, 1]])
		else:
			for k in n + 1:
				xs.append([float(k) / n, 0.0, 0])
		var line := []
		var tint := []
		var out := []
		for x in xs:
			var q := Vector2(lerpf(row.y, row.z, x[0]), row.x)
			var here: Vector3 = skin.call(q, lift + float(x[1]))
			line.append(here)
			out.append(((skin.call(q, lift + 0.02) as Vector3) - skin.call(q, lift)).normalized())
			tint.append((rim as Color).lightened(0.06) if int(x[2]) == 1 else c.darkened(0.12 * absf(float(x[0]) * 2.0 - 1.0)))
		pts.append(line)
		cols.append(tint)
		hints.append(out)
	K.grid(b, pts, cols, hints)


# --- Cloth ------------------------------------------------------------------------------

## A coat's skirt (or a mantle, a cape collar) round the y axis from [param from] to
## [param to] degrees, [param top] and [param hem] its half widths (x, z). [param o]:
## rim (piping) and pipe (its width), band and wide (an embroidered border inside it), lining,
## folds and deep (their depth at the hem), bow (below 1 it flares early), cut (Callable(x
## from -1 to 1) -> its length there, of [param length]), wind (Vector3, where the hem is
## blown), n and rows (its fineness), open (false: no borders up the sides).
static func coat(b: Dictionary, at: Vector3, top: Vector2, hem: Vector2, length: float, from: float, to: float, fill: Array, o := {}) -> void:
	var rim: Variant = o.get("rim")
	var band: Variant = o.get("band")
	var pipe: float = o.get("pipe", 0.0065) if rim is Color else 0.0
	var strip: float = o.get("wide", 0.02) if band is Color else 0.0
	var folds: float = o.get("folds", 4.0)
	var deep: float = o.get("deep", 0.008)
	var bow: float = o.get("bow", 0.8)
	var wind: Vector3 = o.get("wind", Vector3.ZERO)
	var cut: Callable = o.get("cut", Callable())
	var n: int = o.get("n", int(folds * 3.0))
	var rows: int = o.get("rows", 4)
	var sides: bool = o.get("open", to - from < 355.0)
	var basis: Basis = o.get("basis", Basis.IDENTITY)
	var span := deg_to_rad(to - from)
	var spot := func(u: float, x: float, lift: float) -> Vector3:
		var a := deg_to_rad(lerpf(from, to, x))
		var g := pow(u, bow)
		var out := cos(TAU * folds * x) * deep * (0.12 + u) + lift
		var long := length * (float(cut.call(x * 2.0 - 1.0)) if cut.is_valid() else 1.0)
		return at + basis * (Vector3(sin(a) * (lerpf(top.x, hem.x, g) + out), -long * u, cos(a) * (lerpf(top.y, hem.y, g) + out)) + wind * u * u)
	var us := []
	var e0 := (pipe + strip) / length
	for i in rows + 1:
		us.append([lerpf(0.0, 1.0 - e0, float(i) / rows), 0])
	if band is Color:
		us.append_array([[1.0 - e0, 1], [1.0 - pipe / length, 1]])
	if rim is Color:
		us.append_array([[1.0 - pipe / length, 2], [1.0, 2]])
	var pts := []
	var cols := []
	var hints := []
	for row in us:
		var u: float = row[0]
		var g := pow(u, bow)
		var arc := span * (lerpf(top.x, hem.x, g) + lerpf(top.y, hem.y, g)) * 0.5
		var e1 := pipe / arc if sides else 0.0
		var e2 := (pipe + strip) / arc if sides else 0.0
		var xs := []
		if sides and rim is Color:
			xs.append_array([[0.0, 2], [e1, 2]])
		if sides and band is Color:
			xs.append_array([[e1, 1], [e2, 1]])
		for k in n + 1:
			xs.append([lerpf(e2, 1.0 - e2, float(k) / n), 0])
		if sides and band is Color:
			xs.append_array([[1.0 - e2, 1], [1.0 - e1, 1]])
		if sides and rim is Color:
			xs.append_array([[1.0 - e1, 2], [1.0, 2]])
		var line := []
		var tint := []
		var out := []
		for col in xs:
			var x: float = col[0]
			var kind := maxi(int(row[1]), int(col[1]))
			line.append(spot.call(u, x, 0.0012 * kind))
			var shade := 0.10 - 0.10 * cos(TAU * folds * x)
			tint.append((rim as Color).darkened(shade * 0.4) if kind == 2 else ((band as Color).darkened(shade * 0.7) if kind == 1 else Tailor.shade(fill, u / (1.0 - e0)).darkened(shade)))
			var a := deg_to_rad(lerpf(from, to, x))
			out.append(basis * Vector3(sin(a), 0.1, cos(a)))
		pts.append(line)
		cols.append(tint)
		hints.append(out)
	K.grid(b, pts, cols, hints)
	var lining: Variant = o.get("lining")
	if lining is Color:
		var inner := []
		var dye := []
		var back := []
		for i in 4:
			var u := i / 3.0
			var line := []
			var tint := []
			var out := []
			for k in n + 1:
				var x := float(k) / n
				line.append(spot.call(u * 0.995, x, -float(o.get("gap", 0.005))))
				tint.append((lining as Color).darkened(0.25 - 0.25 * u))
				var a := deg_to_rad(lerpf(from, to, x))
				out.append(basis * Vector3(-sin(a), -0.1, -cos(a)))
			inner.append(line)
			dye.append(tint)
			back.append(out)
		K.grid(b, inner, dye, back)


## A collar standing round the neck from [param gap] degrees at the throat to the nape and
## back: [param tips] high at its open ends, [param nape] high behind, leaning out by
## [param flare]; lined, with a border.
static func collar(b: Dictionary, at: Vector3, r: Vector2, gap: float, tips: float, nape: float, flare: float, fill: Array, rim: Variant = null, lining: Variant = null, o := {}) -> void:
	var n: int = o.get("n", 16)
	var band: float = o.get("band", 0.007)
	var low: float = o.get("side", minf(tips, nape))
	for face in (2 if lining is Color else 1):
		var pts := []
		var cols := []
		var hints := []
		var us := [[0.0, 0], [0.5, 0], [1.0, 0]]
		if rim is Color:
			us = [[0.0, 0], [0.5, 0], [-1.0, 0], [-1.0, 1], [1.0, 1]]
		for row in us:
			var line := []
			var tint := []
			var out := []
			for j in n + 1:
				var x := float(j) / n
				var a := deg_to_rad(lerpf(gap, 360.0 - gap, x))
				var end := absf(x * 2.0 - 1.0)
				var tall := lerpf(nape, low, smoothstep(0.0, 0.62, end)) + (tips - low) * smoothstep(0.62, 1.0, end)
				var u: float = row[0] if float(row[0]) >= 0.0 else 1.0 - band / tall
				var lean := flare * u * u + (-0.004 if face == 1 else 0.0)
				line.append(at + Vector3(sin(a) * (r.x + lean), tall * u, cos(a) * (r.y + lean)))
				tint.append(rim if int(row[1]) == 1 else (Tailor.shade(fill, 1.0 - u) if face == 0 else (lining as Color).darkened(0.3 * (1.0 - u))))
				out.append(Vector3(sin(a), 0.1, cos(a)) * (1.0 if face == 0 else -1.0))
			pts.append(line)
			cols.append(tint)
			hints.append(out)
		K.grid(b, pts, cols, hints)


## A soft roll of cloth or fur round an ellipse, thicker by [param heavy] in front (minus:
## behind), its middle dipping by [param dip] in front.
static func roll(b: Dictionary, at: Vector3, r: Vector2, thick: float, ramp: Array, heavy := 0.0, dip := 0.0, n := 14, sides := 6) -> void:
	var pts := []
	var cols := []
	var hints := []
	for s in sides + 1:
		var t := TAU * s / sides
		var line := []
		var tint := []
		var out := []
		for k in n + 1:
			var a := TAU * k / n
			var front := maxf(0.0, cos(a))
			var fat := thick * (1.0 + heavy * cos(a)) * (1.0 + 0.07 * cos(a * 5.0))
			var d := Vector3(sin(a) * cos(t), sin(t), cos(a) * cos(t))
			line.append(at + Vector3(sin(a) * r.x, -dip * front * front, cos(a) * r.y) + d * fat)
			tint.append(Tailor.shade(ramp, 0.5 - 0.5 * sin(t)))
			out.append(d)
		pts.append(line)
		cols.append(tint)
		hints.append(out)
	K.grid(b, pts, cols, hints)


## A sash through [param points] (smoothed), its face to [param face], from [param w0] to
## [param w1] wide, its end cut to a swallow's tail.
static func sash(b: Dictionary, points: Array, face: Variant, w0: float, w1: float, fill: Array, rim: Variant = null, lining: Variant = null, steps := 4, band := 0.005) -> void:
	var path := Tailor.curve(points, steps)
	var n := path.size() - 1
	var pts := []
	var cols := []
	var hints := []
	for i in n + 1:
		var u := float(i) / n
		var along: Vector3 = ((path[mini(i + 1, n)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
		var out: Vector3 = face if face is Vector3 else Tailor.curve(face, steps)[i]
		var side := along.cross(out).normalized()
		out = side.cross(along).normalized()
		var half := lerpf(w0, w1, u) * 0.5
		var c := Tailor.shade(fill, u)
		var edge: Color = rim if rim is Color else c.darkened(0.1)
		var k := maxf(half - band, 0.0)
		var row := []
		var tint := []
		var line := []
		for s in [[-half, 0.0, edge], [-k, 0.0, edge], [-k, 0.0, c.darkened(0.1)], [0.0, half * 0.24, c.lightened(0.06)], [k, 0.0, c.darkened(0.05)], [k, 0.0, edge], [half, 0.0, edge]]:
			var notch: float = half * 0.9 * (1.0 - absf(float(s[0])) / half) if i == n else 0.0
			row.append((path[i] as Vector3) + side * float(s[0]) + out * float(s[1]) - along * notch)
			tint.append(s[2])
			line.append(out)
		pts.append(row)
		cols.append(tint)
		hints.append(line)
	K.grid(b, pts, cols, hints)


# --- Stones and small metal ---------------------------------------------------------------

## A cut stone facing +z in a raised setting of [param metal]: [param size] wide, high and
## deep; [param shape]: "oval", "drop", "square", "leaf" (pointed at both ends).
static func stone(b: Dictionary, at: Vector3, basis: Basis, size: Vector3, color: Color, metal: Variant = null, shape := "oval", setting := 0.2) -> void:
	var n := {"drop": 10, "oval": 8, "square": 4, "leaf": 8}.get(shape, 8) as int
	var spot := func(k: int, s: float, z: float) -> Vector3:
		var a := TAU * k / n + (PI * 0.25 if shape == "square" else 0.0)
		var x := sin(a) * 0.5
		var y := cos(a) * 0.5
		if shape == "drop" and y > 0.0:
			y *= 1.5
			x *= 1.0 - 0.45 * cos(a)
		elif shape == "leaf":
			x *= 1.0 - 0.42 * absf(cos(a))
			y *= 1.15
		return at + basis * Vector3(x * size.x * s, y * size.y * s, z * size.z)
	var light := color.lightened(0.28)
	for k in n:
		var out: Vector3 = (((spot.call(k, 1.0, 0.0) as Vector3) + spot.call(k + 1, 1.0, 0.0)) * 0.5 - at).normalized()
		K.grid(b, [[spot.call(k, 0.56, 1.0), spot.call(k + 1, 0.56, 1.0)], [spot.call(k, 1.0, 0.35), spot.call(k + 1, 1.0, 0.35)]], [[light, light], [color, color]], out * 0.8 + basis.z)
	var table := [[], []]
	var tint := [[], []]
	for k in n + 1:
		table[0].append(at + basis * Vector3(0, 0, size.z * 1.02))
		table[1].append(spot.call(k, 0.56, 1.0))
		tint[0].append(light.lightened(0.2))
		tint[1].append(light)
	K.grid(b, table, tint, basis.z)
	if metal is Color:
		var ring := [[], [], []]
		var gold := [[], [], []]
		var outs := [[], [], []]
		for k in n + 1:
			var out := ((spot.call(k, 1.0, 0.0) as Vector3) - at).normalized()
			for e in 3:
				ring[e].append(spot.call(k, [0.98, 1.0 + setting * 0.55, 1.0 + setting][e], [0.42, 0.62, 0.0][e]))
				gold[e].append([(metal as Color).darkened(0.3), (metal as Color).lightened(0.2), metal][e])
				outs[e].append(basis.z + out * [-0.3, 0.4, 1.4][e])
		K.grid(b, ring, gold, outs)


## A dome of metal: rivets, bosses, buttons.
static func stud(b: Dictionary, at: Vector3, basis: Basis, r: float, color: Color, high := 0.6, sides := 7) -> void:
	K.boss(b, at, basis, r, r * high, color, sides)


## A round, tapering limb with branches: antlers, boughs. [param path] is smoothed;
## [param tines]: [where along it, direction, length] each.
static func bough(b: Dictionary, path: Array, thick: float, ramp: Array, tines: Array = [], steps := 3, sides := 5) -> void:
	var smooth := Tailor.curve(path, steps)
	var radii := []
	for i in smooth.size():
		radii.append(thick * (1.0 - 0.9 * pow(float(i) / (smooth.size() - 1), 1.4)))
	Tailor.horn(b, smooth, radii, ramp, false, sides)
	for t in tines:
		var i := clampi(int(float(t[0]) * (smooth.size() - 1)), 0, smooth.size() - 2)
		var root: Vector3 = smooth[i]
		var dir: Vector3 = (t[1] as Vector3).normalized()
		var long: float = t[2]
		var along: Vector3 = ((smooth[i + 1] as Vector3) - root).normalized()
		Tailor.horn(b, [root, root + (dir * 0.8 + along * 0.4).normalized() * long * 0.55, root + dir * long + along * long * 0.15], [radii[i] * 0.72, radii[i] * 0.5, 0.0], [Tailor.shade(ramp, float(i) / smooth.size()), ramp[-1]], false, sides)


## A puff of cloud facing +z: a dome bordered in [param rim] with a scroll wound over it.
static func cloud(b: Dictionary, at: Vector3, basis: Basis, r: float, fill: Array, rim: Color, hand := 1.0, from := 0.0, n := 10) -> void:
	var pts := []
	var cols := []
	var hints := []
	for i in 5:
		var u: float = [0.0, 0.5, 0.86, 0.86, 1.0][i]
		var line := []
		var tint := []
		var out := []
		for k in n + 1:
			var a := TAU * k / n
			line.append(at + basis * Vector3(cos(a) * r * u, sin(a) * r * u, r * 0.5 * (1.0 - u * u) + (r * 0.05 if i == 3 else 0.0)))
			tint.append(rim if i >= 3 else Tailor.shade(fill, 1.0 - u))
			out.append(basis * Vector3(cos(a) * u, sin(a) * u, 1.0))
		pts.append(line)
		cols.append(tint)
		hints.append(out)
	K.grid(b, pts, cols, hints)
	var path := []
	for i in 10:
		var u := i / 9.0
		var a := from + hand * TAU * 1.2 * u
		var q := r * lerpf(0.88, 0.1, pow(u, 0.85))
		path.append(at + basis * Vector3(cos(a) * q, sin(a) * q, r * 0.5 * (1.0 - q * q / r / r) + r * 0.04))
	lay(b, path, basis.z, r * 0.26, "vine", [rim], null, {"round": 0.35})


## A scroll (cloud, wind, wave): a band rolling up in the basis' xy plane, from
## [param r] wide, [param turns] round, turning by [param hand].
static func scroll(b: Dictionary, at: Vector3, basis: Basis, r: float, width: float, fill: Array, rim: Variant = null, turns := 1.25, hand := 1.0, from := 0.0, o := {}) -> void:
	var path := []
	var n := int(9.0 * turns) + 2
	for i in n + 1:
		var u := float(i) / n
		var a := from + hand * TAU * turns * u
		var q := r * (1.0 - 0.86 * pow(u, 0.8))
		path.append(at + basis * Vector3(cos(a) * q, sin(a) * q, r * 0.12 * u))
	lay(b, path, basis.z, width, "vine", fill, rim, o)


## A great feather along [param path], curling over its own face: the blade keeps one axis,
## [param across], all the way (rolled by [param roll] degrees at the root, less towards the
## tip), so that it never twists where the path turns down. [param ramp] root to tip; [param shaft] its quill.
static func plume(b: Dictionary, path: Array, wide: float, ramp: Array, across: Vector3, shaft: Variant = null, roll := 24.0) -> void:
	var n := path.size() - 1
	var pts := []
	var cols := []
	var up := []
	var under := []
	var strip := []
	var gold := []
	var lift := []
	for i in n + 1:
		var u := float(i) / n
		var along: Vector3 = ((path[mini(i + 1, n)] as Vector3) - path[maxi(i - 1, 0)]).normalized()
		var flat := (across - along * across.dot(along)).normalized()
		var side := flat.rotated(along, deg_to_rad(roll * (1.0 - u)))
		var face := side.cross(along).normalized()
		var half := wide * 0.5 * (0.2 + 0.8 * smoothstep(0.0, 0.38, u)) * sqrt(maxf(0.0, 1.0 - pow(u, 3.4)))
		var barb := 1.1 if i % 2 == 0 else 0.88
		var tint := Tailor.shade(ramp, u)
		var row := []
		var paint := []
		var hint := []
		var back := []
		for x: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			var out := half * (barb if absf(x) == 1.0 and i < n else 1.0)
			row.append((path[i] as Vector3) + side * x * out - face * wide * 0.16 * x * x * minf(1.0, half / (wide * 0.3)) + along * half * 0.42 * absf(x) * (1.0 - u * u))
			paint.append([tint, tint.darkened(0.05), tint.lightened(0.3)][int(absf(x) * 2.0)])
			hint.append(face)
			back.append(-face)
		pts.append(row)
		cols.append(paint)
		up.append(hint)
		under.append(back)
		if shaft is Color:
			var thin := side * wide * 0.032 * (1.0 - 0.8 * u)
			strip.append([(path[i] as Vector3) - thin + face * 0.002, (path[i] as Vector3) + thin + face * 0.002])
			gold.append([shaft, shaft])
			lift.append([face, face])
	K.grid(b, pts, cols, up)
	K.grid(b, pts, cols, under)
	if shaft is Color:
		K.grid(b, strip, gold, lift)
