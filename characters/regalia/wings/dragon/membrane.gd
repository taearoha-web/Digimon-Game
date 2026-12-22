extends RefCounted
## A dragon's membrane stretched from the wrist over curved spars, and from the last spar
## along the arm to the hip (mage_dragon.gd, lunar_dragon.gd). Seen in play from -z.
## [param w]: {arm: [shoulder, elbow, wrist], hip, tips: [..], bow: [..] (how far each spar
## bends sideways), billow, hem: [..] (how far down the hem hangs, a value a column)}

const ROWS := [0.0, 0.2, 0.42, 0.64, 0.84, 0.845, 0.915, 0.92, 1.0]


static func spar(w: Dictionary, i: int, u: float) -> Vector3:
	var hub: Vector3 = w.arm[2]
	var tip: Vector3 = w.tips[i]
	var way := tip - hub
	return hub + way * u + Vector3(-way.y, way.x, 0).normalized() * float(w.bow[i]) * sin(PI * u)


## Down the arm from the wrist (0) to the shoulder (1).
static func bone(w: Dictionary, t: float) -> Vector3:
	return (w.arm[2] as Vector3).lerp(w.arm[1], t * 2.0) if t < 0.5 else (w.arm[1] as Vector3).lerp(w.arm[0], t * 2.0 - 1.0)


## A point of panel [param i] (the last one hangs from the arm): [param u] down it, [param t] across.
static func on(w: Dictionary, i: int, u: float, t: float, lift := 0.0) -> Vector3:
	var hem: Array = w.hem
	var f := clampf(t, 0.0, 1.0) * (hem.size() - 1)
	var k := mini(int(f), hem.size() - 2)
	var deep := u * lerpf(1.0, lerpf(hem[k], hem[k + 1], f - k), u)
	var at: Vector3
	if i < w.tips.size() - 1:
		at = spar(w, i, deep).lerp(spar(w, i + 1, deep), t)
		# The chord of two spars, pushed back out to the arc they stand on.
		at += (at - (w.arm[2] as Vector3)) * 0.1 * sin(PI * t) * u
	else:
		var foot: Vector3 = (w.tips[i] as Vector3).lerp(w.hip, t)
		at = bone(w, t).lerp(foot, deep) + (spar(w, i, deep) - (w.arm[2] as Vector3).lerp(w.tips[i], deep)) * (1.0 - t)
	return at + Vector3(0, 0, float(w.billow) * sin(PI * t) * sin(PI * minf(u * 0.8 + 0.1, 1.0)) + lift)


## [param ramp] from the wrist to the hem, [param haze] the colour of the cloud drifting
## across every panel, [param rim] the bound edge, [param ink] the line outside it.
static func stretch(b: Dictionary, w: Dictionary, ramp: Array, haze: Color, rim: Color, ink: Color) -> void:
	var n: int = (w.hem as Array).size()
	for i in (w.tips as Array).size():
		var pts := []
		var cols := []
		for r in ROWS.size():
			var line := []
			var tint := []
			for k in n:
				var t := float(k) / (n - 1)
				line.append(on(w, i, ROWS[r], t))
				var c := Tailor.shade(ramp, ROWS[r] / 0.84)
				c = c.lerp(haze, 0.62 * maxf(0.0, 1.0 - absf(ROWS[r] - 0.34 - 0.3 * t) * 3.2))
				tint.append(rim if r in [5, 6] else (ink if r > 6 else c.darkened(0.22 * absf(t * 2.0 - 1.0) * ROWS[r])))
			pts.append(line)
			cols.append(tint)
		Tailor.sheet(b, pts, cols, (w.arm[2] as Vector3) + Vector3(0, 0, 5.0))


## The spars, thick at the wrist, a knuckle in each.
static func bones(b: Dictionary, w: Dictionary, fat: float, metal: Color) -> void:
	for i in (w.tips as Array).size():
		var path := []
		for u: float in [0.0, 0.26, 0.52, 0.56, 0.6, 0.8, 1.0]:
			path.append(spar(w, i, u))
		Tailor.horn(b, path, [fat, fat * 0.8, fat * 0.66, fat * 1.05, fat * 0.64, fat * 0.55, fat * 0.6], [metal.darkened(0.12), metal, metal.lightened(0.3)], false, 6)


## The way spar [param i] points at its tip.
static func way(w: Dictionary, i: int) -> Vector3:
	return (spar(w, i, 1.0) - spar(w, i, 0.9)).normalized()
