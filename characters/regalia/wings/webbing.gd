extends RefCounted
## What the drawn wings of the priest and the bard share: a membrane stretched between two
## curved bones, bands and panes laid on it, clawed bones, horned arms and feather fans.
## Lines are Arrays of Vector3 from the root to the tip; the camera is behind, at -z.

const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const REAR := Vector3(0, 0, -1)


## A bone from [param from] to [param to], bowed to its left by [param bow] of its length.
static func bone(from: Vector3, to: Vector3, bow := 0.08, steps := 3) -> Array:
	var d := to - from
	var side := Vector3(-d.y, d.x, 0) * bow
	return Tailor.curve([from, from.lerp(to, 0.35) + side, from.lerp(to, 0.7) + side * 0.8, to], steps)


static func along(line: Array, u: float) -> Vector3:
	var f := clampf(u, 0.0, 1.0) * (line.size() - 1)
	var i := mini(int(f), line.size() - 2)
	return (line[i] as Vector3).lerp(line[i + 1], f - i)


## On the membrane between two bones: [param u] down them, [param t] across; the hem is
## drawn in by [param sag] and the cloth bellies out by [param belly].
static func on(one: Array, two: Array, u: float, t: float, sag := 0.2, belly := 0.08) -> Vector3:
	var at := along(one, u).lerp(along(two, u), t)
	var hub: Vector3 = (one[0] + two[0]) * 0.5
	var dip := sin(PI * t)
	at += (hub - at) * sag * dip * u * u
	at.z += belly * dip * sin(PI * minf(u * 0.85, 1.0))
	return at


## A piece of that membrane, its rows at [param stops] in [param tints], darker by the bones.
static func web(b: Dictionary, one: Array, two: Array, stops: Array, tints: Array, sag := 0.2, belly := 0.08, dim := 0.14, from := 0.0, to := 1.0, lift := 0.0, glow := false, cols_n := 4) -> void:
	var pts := []
	var cols := []
	for r in stops.size():
		var line := []
		var tint := []
		for k in cols_n + 1:
			var t := float(k) / cols_n
			line.append(on(one, two, stops[r], lerpf(from, to, t), sag, belly) + Vector3(0, 0, lift))
			tint.append((tints[r] as Color).darkened(dim * absf(t * 2.0 - 1.0)))
		pts.append(line)
		cols.append(tint)
	Tailor.sheet(b, pts, cols, (one[0] as Vector3) + Vector3(0, 0, 4.0), glow)


## A strip [param wide] across along [param line], standing [param lift] off both faces.
static func strip(b: Dictionary, line: Array, wide: float, color: Color, lift := 0.014, glow := false, both := true) -> void:
	for face: float in ([-1.0, 1.0] if both else [-1.0]):
		var pts := []
		var cols := []
		for i in line.size():
			var d: Vector3 = line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]
			var side := Vector3(-d.y, d.x, 0).normalized() * wide * 0.5
			var at: Vector3 = line[i] + Vector3(0, 0, face * lift)
			pts.append([at + side, at - side])
			cols.append([color.lightened(0.12), color.darkened(0.08)])
		Tailor.sheet(b, pts, cols, (line[0] as Vector3) - Vector3(0, 0, face * 4.0), glow)


## A clawed bone: round and knuckled along [param line], its last stretch a hooked claw.
static func spar(b: Dictionary, line: Array, thick: float, metal: Color, claw: Color, reach := 0.24, hook := 0.4) -> void:
	var fat := []
	for i in line.size():
		var u := float(i) / (line.size() - 1)
		fat.append(thick * lerpf(1.0, 0.5, u) * (1.25 if i == 0 else 1.0))
	Tailor.horn(b, line, fat, [metal.lightened(0.18), metal, metal.lightened(0.1)], false, 6)
	var tip: Vector3 = line[-1]
	var d := (tip - (line[-2] as Vector3)).normalized()
	var side := Vector3(d.y, -d.x, 0) * hook
	Tailor.horn(b, [tip - d * 0.06, tip + d * 0.02, tip + d * reach * 0.5 + side * reach * 0.16, tip + d * reach + side * reach * 0.62], [thick * 0.5, thick * 1.05, thick * 0.66, 0.0], [metal, claw, claw.lightened(0.3)], false, 6)


## A horn from [param at] along [param dir], curving towards [param bend].
static func tusk(b: Dictionary, at: Vector3, dir: Vector3, bend: Vector3, long: float, thick: float, ramp: Array, sides := 6) -> void:
	var line := Tailor.curve([at, at + dir * long * 0.4, at + dir * long * 0.72 + bend * long * 0.14, at + dir * long * 0.92 + bend * long * 0.42], 2)
	Tailor.horn(b, line, Cuts.spread([1.0, 0.82, 0.52, 0.0], line.size(), thick), ramp, false, sides)


## The arm, thick and gold, with a ring at each of [param bands].
static func arm(b: Dictionary, line: Array, thick: float, metal: Color, bands: Array, ring: Color) -> void:
	Tailor.horn(b, line, Cuts.spread([0.8, 1.0, 0.95, 1.1, 0.9], line.size(), thick), [metal.darkened(0.08), metal, metal.lightened(0.2)], false, 8)
	for u: float in bands:
		var at := along(line, u)
		var d := (along(line, u + 0.03) - along(line, u - 0.03)).normalized() * 0.045
		Tailor.horn(b, [at - d, at - d * 0.6, at + d * 0.6, at + d], [thick, thick * 1.36, thick * 1.36, thick], [ring.darkened(0.1), ring.lightened(0.2), ring], false, 8)


## [param n] feathers rooted along [param line] between [param u0] and [param u1], turning
## from [param a0] to [param a1] degrees (0 out, 90 up, -90 down).
static func fan(b: Dictionary, line: Array, n: int, u0: float, u1: float, a0: float, a1: float, l0: float, l1: float, wide: float, ramp: Array, rim: Color, z: float, face := REAR, sway := 0.0, rows := 4, bulge := 0.0) -> void:
	for k in n:
		var f := float(k) / maxi(n - 1, 1)
		var a := deg_to_rad(lerpf(a0, a1, f))
		var long := lerpf(l0, l1, f) * (1.0 + bulge * sin(PI * f))
		Cuts.quill(b, along(line, lerpf(u0, u1, f)) + Vector3(0, 0, z + signf(face.z) * 0.006 * k), Cuts.aim(Vector3(cos(a), sin(a), 0), face), long, wide, ramp, rim, 0.0, long * sway, false, rows)
