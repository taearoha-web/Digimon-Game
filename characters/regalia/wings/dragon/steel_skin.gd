extends RefCounted
## The dragon membrane of the heavy classes' ★300 wings (warrior, lancer): skin stretched
## between two spars, its trailing edge cut to any outline and bordered in clean bands.
const K := preload("res://characters/regalia/heavy_kit.gd")


## The point [param t] across and [param v] down the skin between the spars [param from] and
## [param to] (Callables: how far along the spar, 0..1 -> Vector3), hollowed by [param bow].
static func at(from: Callable, to: Callable, t: float, v: float, bow: float) -> Vector3:
	return (from.call(v) as Vector3).lerp(to.call(v), t) + Vector3(0, 0, bow * sin(PI * t) * v)


## The skin: [param cut] is its outline from one spar to the other, Vector2(across, how far
## down); [param ramp] its colours from the root to the edge; [param bands] the borders
## added outside the edge, [colour, width] from the inside out, tapered to the spars.
static func web(b: Dictionary, from: Callable, to: Callable, cut: Array, ramp: Array, bands := [], bow := 0.07, start := 0.0, rows := 6, glow := false, lift := 0.0) -> void:
	var pts := []
	var cols := []
	for i in rows + 1:
		var u := float(i) / rows
		var line := []
		var tint := []
		for c: Vector2 in cut:
			var v := lerpf(start, c.y, u)
			line.append(at(from, to, c.x, v, bow) + Vector3(0, 0, lift))
			# Shaded by where it lies between spar and edge, with a soft fold in the middle.
			var tone := Tailor.shade(ramp, pow(v / maxf(c.y, 0.001) * lerpf(1.0, c.y, 0.35), 1.2))
			tint.append(tone.lightened(0.1 * absf(c.x * 2.0 - 1.0)))
		pts.append(line)
		cols.append(tint)
	K.grid(b, pts, cols, Vector3(0, 0, -1 if lift <= 0.0 else 1), glow)
	var far := 0.0
	for band in bands:
		var inner := []
		var outer := []
		var tone := []
		for c: Vector2 in cut:
			var foot := at(from, to, c.x, c.y, bow)
			var out := (foot - at(from, to, c.x, c.y - 0.08, bow)).normalized()
			inner.append(foot + out * far)
			outer.append(foot + out * (far + float(band[1])))
			tone.append(band[0])
		K.grid(b, [inner, outer], [tone, tone], Vector3(0, 0, -1))
		far += float(band[1])


## [param n] tongues of flame for an outline: every tongue swells to a point leaning to the
## far spar; [param low] the notches' depth, [param high] the points'.
static func flames(n: int, low: float, high: float) -> Array:
	var out := [Vector2(0.0, high * 0.94)]
	for k in n:
		var x := (k + 0.1) / n
		var w := 0.9 / n
		var tall := high - (high - low) * 0.25 * float(k % 2)
		for q in [[0.06, 0.0], [0.34, 0.14], [0.56, 0.42], [0.76, 1.0], [0.88, 0.44]]:
			out.append(Vector2(x + w * float(q[0]), lerpf(low, tall, q[1])))
	out.append(Vector2(1.0, high * 0.92))
	return out


## An edge torn by lightning: two long straight cuts with a barb thrown back at each step.
static func jags(deep: float, high: float) -> Array:
	return [Vector2(0.0, high), Vector2(0.17, high - deep * 0.52), Vector2(0.33, high - deep), Vector2(0.41, high - deep * 0.46), Vector2(0.56, high - deep * 0.78), Vector2(0.7, high - deep * 1.04), Vector2(0.79, high - deep * 0.5), Vector2(1.0, high * 0.97)]
