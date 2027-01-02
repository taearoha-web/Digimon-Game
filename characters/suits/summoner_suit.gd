extends RefCounted
## The summoner's Chatur set (ClassSuit): lord and lady of the naga, in deep teal, black
## pearl and silver-aqua. Both wear small horns of coral swept back from a thin circlet and
## a fin behind each ear. He: a slim naga over his left shoulder, fins along his bracers,
## two narrow tails to his vest. She: pearls on her brow, and a fish's long tail fins behind.
## In the hand the spirit lantern, a naga of light coiled round it; on the arm the scaled tome.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const C := preload("res://characters/regalia/couture.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")

const PALETTE := {"metal": Color("a9dcd6"), "edge": Color("dcfbf4"), "cloth": Color("12272e"), "gem": Color("49e6cf"),
	"dark": Color("0d1e22"), "glow": Color("7ff0d8"), "teal": Color("0e7a73"), "deep": Color("0a4a4c"), "foam": Color("e2fbf5"), "sheen": Color("2b4a55")}
const PARTS := {"armor": ["chest", "belt", "bracer"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"lantern": 0.76, "tome": 1.0}


static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void:
	match part:
		"helm": _circlet(b, p, girl)
		"chest": _shoulder(b, p, girl)
		"belt": _fishtail(b, p) if girl else _tails(b, p)
		"bracer":
			if not girl:
				_arm_fin(b, p, side)


static func arm(b: Dictionary, kind: String, p: Dictionary) -> void:
	match kind:
		"lantern": _lantern(b, p)
		"tome": _tome(b, p)


# --- Pieces both share ----------------------------------------------------------------

## The hair where a circlet lies: a little inside the headgear's skull, more so on the side
## the hair is parted to, and sunk in behind the ears.
static func _hair(deg: float, y: float, out := 0.0) -> Vector3:
	return ClassSuit.skull(deg, y, out - 0.006 - 0.008 * smoothstep(-15.0, 35.0, deg) - 0.022 * smoothstep(95.0, 130.0, absf(deg)))


## A band round the head from [param from] to [param to] degrees, dipping to the brow.
static func _band(b: Dictionary, p: Dictionary, from: float, to: float, y: float, dip: float, r: float) -> void:
	var line := []
	for k in 25:
		var deg := lerpf(from, to, k / 24.0)
		line.append(_hair(deg, y - dip * pow(maxf(0.0, cos(deg_to_rad(deg))), 3.0)))
	K.tube(b, line, K.taper(line.size(), r, 0.0, r), [p.metal, p.edge, p.metal], 6)
	# Its lining, in to the hair, for the heads that lie further in.
	var rows := [[], []]
	var tint := []
	for at: Vector3 in line:
		rows[0].append(at)
		rows[1].append(Vector3(at.x * 0.84, at.y - 0.002, at.z * 0.84))
		tint.append(p.sheen)
	H.grid(b, rows, [tint, tint], Vector3.UP)


## A branch of coral through [param points], smaller ones leaving it: [how far up, way, length].
static func _coral(b: Dictionary, points: Array, thick: float, ramp: Array, twigs: Array, ring := 0.0) -> void:
	var path := T.curve(points, 3)
	var last := path.size() - 1
	var radii := []
	for i in path.size():
		radii.append(thick * (1.0 - 0.72 * pow(float(i) / last, 1.3)))
	K.tube(b, path, radii, ramp, 7, {"ring": ring})
	C.ball(b, path[last], radii[last] * 1.25, ramp[-1], false, 6)
	for t in twigs:
		var i := clampi(roundi(float(t[0]) * last), 0, last)
		var at: Vector3 = path[i]
		var way: Vector3 = (t[1] as Vector3).normalized()
		var long: float = t[2]
		var tone := T.shade(ramp, float(t[0]))
		var r: float = radii[i]
		K.tube(b, [at, at + way * long * 0.55, at + way * long + Vector3.UP * long * 0.18], [r * 0.8, r * 0.66, r * 0.5], [tone, ramp[-1]], 6)
		C.ball(b, at + way * long + Vector3.UP * long * 0.18, r * 0.62, ramp[-1], false, 6)


## A naga's head looking along the basis' +z, its crown to +y, [param s] about half as long:
## a long smooth skull, its mouth closed, lit eyes, a crest of fins laid back.
static func _naga(b: Dictionary, at: Vector3, basis: Basis, s: float, hide: Color, belly: Color, fin: Color, rim: Color, eye: Color) -> void:
	D.hull(b, at, basis, [[-0.7, 0.24, 0.26, 0.02, -0.24], [-0.3, 0.38, 0.36, 0.06, -0.24], [0.1, 0.38, 0.34, 0.06, -0.2], [0.5, 0.26, 0.2, 0.02, -0.16], [0.9, 0.2, 0.13, 0.0, -0.13], [1.12, 0.12, 0.08, -0.01, -0.09], [1.2, 0.02, 0.0, -0.01, -0.04]], s, hide, belly)
	for side: float in [-1.0, 1.0]:
		K.stone(b, at + basis * Vector3(side * 0.31, 0.16, 0.32) * s, basis * Basis(Vector3.UP, side * 1.05) * Basis(Vector3.BACK, side * 0.35), Vector3(0.14, 0.085, 0.08) * s, eye, rim, "eye")
		# The brow runs back into a horn.
		K.blade(b, at + basis * Vector3(side * 0.2, 0.26, 0.42) * s, basis * Vector3(side * 0.34, 0.42, -1), basis * Vector3(side * 0.7, 1, 0.1), 1.25 * s, 0.22 * s, [rim, fin, rim], null, {"shape": "flame", "rows": 4, "ridge": 0.3, "bend": basis * Vector3(0, 0.12, 0), "back": true})
		D.web(b, at + basis * Vector3(side * 0.3, 0.02, -0.3) * s, basis * Vector3(side * 0.6, 0.1, 0.8), [[basis * Vector3(side * 0.7, 0.75, -0.8), 0.95 * s], [basis * Vector3(side * 0.95, 0.15, -0.8), 0.95 * s], [basis * Vector3(side * 0.7, -0.45, -0.8), 0.75 * s]], fin.darkened(0.1), rim, rim, {"r": 0.035 * s, "sag": 0.24, "cells": 2})
	K.blade(b, at + basis * Vector3(0, 0.3, 0.1) * s, basis * Vector3(0, 0.62, -0.8), basis * Vector3(0, 0.8, 0.62), 1.15 * s, 0.34 * s, [fin, fin], rim, {"shape": "flame", "rows": 4, "ridge": 0.22, "edge": 0.05 * s, "bend": basis * Vector3(0, 0.2, 0.05), "back": true})


## A naga's body along [param path], its belly to [param low] (Callable(i) -> way).
static func _body(b: Dictionary, path: Array, radii: Array, ramp: Array, belly: Color, fin: Color, low: Callable, fins: int) -> void:
	K.serpent(b, path, radii, ramp, belly, fin, low, fins, 1.0, 8)


# --- The head -------------------------------------------------------------------------

static func _circlet(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var coral := [(p.teal as Color).lerp(p.glow, 0.35), (p.teal as Color).lerp(p.glow, 0.85), p.foam]
	_band(b, p, -126.0, 126.0, 0.226 if girl else 0.222, 0.03, 0.0044 if girl else 0.0054)
	for s: float in [1.0, -1.0]:
		if girl:
			# Two sprays of coral at her temples, laid back along her hair.
			_coral(b, [_hair(s * 50.0, 0.22), _hair(s * 60.0, 0.246, 0.016), _hair(s * 76.0, 0.264, 0.026), _hair(s * 92.0, 0.284, 0.046)], 0.0108, coral,
				[[0.28, Vector3(s * 0.3, 1.0, 0.1), 0.02], [0.5, Vector3(s * 0.9, 0.55, 0.1), 0.02], [0.74, Vector3(s * 0.35, 1.0, -0.5), 0.02]])
		else:
			# His: thicker, ringed like a naga's, swept back past his ears.
			_coral(b, [_hair(s * 46.0, 0.216), _hair(s * 56.0, 0.244, 0.016), _hair(s * 74.0, 0.264, 0.026), _hair(s * 94.0, 0.276, 0.04), _hair(s * 110.0, 0.298, 0.072)], 0.0155, coral,
				[[0.34, Vector3(s * 0.5, 1.0, -0.45), 0.02], [0.56, Vector3(s * 0.8, 0.8, -0.6), 0.024], [0.78, Vector3(s * 1.0, 0.25, -0.6), 0.018]], 0.1)
		# The fin behind the ear.
		var at := ClassSuit.skull(s * 94.0, 0.15, 0.002)
		var long := 0.106 if girl else 0.092
		D.web(b, at, Vector3(s * 0.62, 0.0, 0.78), [[Vector3(s * 0.5, 0.95, -0.62), long * 0.92], [Vector3(s * 0.74, 0.5, -0.85), long * 1.1], [Vector3(s * 0.74, 0.0, -0.9), long], [Vector3(s * 0.62, -0.5, -0.78), long * 0.74]],
			(p.teal as Color).lerp(p.glow, 0.25), p.edge, p.metal, {"r": 0.0032, "sag": 0.26, "claw": 0.14, "cells": 3, "tip": (p.teal as Color).lerp(p.glow, 0.75)})
		K.stone(b, at + Vector3(s * 0.003, 0, 0.004), Basis(Vector3.UP, s * 1.3), Vector3(0.009, 0.014, 0.008), p.gem, p.metal, "drop")
	var brow := _hair(0, 0.196, 0.004)
	if girl:
		for k in 9:
			if k != 4:
				C.ball(b, _hair((k - 4) * 11.0, 0.232 - 0.03 * pow(cos(deg_to_rad((k - 4) * 11.0)), 3.0), 0.002), 0.0062, GearFinish.pearl(p.foam), false, 6)
		K.stone(b, brow + Vector3(0, -0.004, 0), Basis.IDENTITY, Vector3(0.01, 0.014, 0.009), p.gem, p.metal, "drop")
	else:
		# Three small fins of silver at the brow.
		for k in 3:
			var a := (k - 1) * 0.62
			K.blade(b, brow + Vector3(sin(a) * 0.006, 0, 0), Vector3(sin(a), cos(a), -0.12), Vector3(0, 0.1, 1), 0.05 if k == 1 else 0.036, 0.018, [p.metal, p.edge], p.edge, {"shape": "flame", "rows": 4, "ridge": 0.3, "edge": 0.002})
		K.stone(b, brow + Vector3(0, 0, 0.006), Basis.IDENTITY, Vector3(0.0105, 0.014, 0.01), p.gem, p.metal, "drop")


# --- The body -------------------------------------------------------------------------

## The naga that lies over the left shoulder: up across the back, its head on the breast.
static func _shoulder(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var path: Array
	if girl:
		path = T.curve([Vector3(-0.04, -0.03, -0.078), Vector3(0.03, 0.01, -0.082), Vector3(0.084, 0.062, -0.078), Vector3(0.1, 0.112, -0.052), Vector3(0.096, 0.128, -0.012), Vector3(0.084, 0.104, 0.036), Vector3(0.062, 0.07, 0.07), Vector3(0.036, 0.054, 0.084)], 3)
	else:
		path = T.curve([Vector3(-0.076, -0.06, -0.076), Vector3(-0.02, -0.03, -0.1), Vector3(0.05, 0.03, -0.108), Vector3(0.096, 0.088, -0.092), Vector3(0.106, 0.132, -0.046), Vector3(0.1, 0.136, -0.004), Vector3(0.086, 0.1, 0.044), Vector3(0.062, 0.062, 0.072), Vector3(0.036, 0.05, 0.088)], 3)
	var thick := 0.0135 if girl else 0.0185
	var radii := []
	for i in path.size():
		var u := float(i) / (path.size() - 1)
		radii.append(thick * (0.2 + 0.8 * smoothstep(0.0, 0.5, u)) * (1.0 - 0.3 * smoothstep(0.75, 1.0, u)))
	var hide := GearFinish.scale((p.teal as Color).lerp(p.glow, 0.8 if girl else 0.4))
	var fin := (p.teal as Color).lerp(p.glow, 0.8)
	var inner := Vector3(0.03, 0.03, -0.01)
	_body(b, path, radii, [GearFinish.scale(p.teal), hide, hide], p.foam, p.edge if girl else fin, func(i: int) -> Vector3: return inner - path[i], 9 if girl else 12)
	var z := Vector3(-0.38, -0.12, 1.0).normalized()
	var x := Vector3.UP.cross(z).normalized()
	_naga(b, (path[-1] as Vector3) + z * 0.014, Basis(x, z.cross(x), z), 0.03 if girl else 0.038, hide, p.foam, fin, p.edge, Color("ffe9a6"))


## The vest's two tails behind, each parting into a fin.
static func _tails(b: Dictionary, p: Dictionary) -> void:
	for s: float in [1.0, -1.0]:
		var root := Vector3(s * 0.048, 0.116, -0.07)
		var line := T.curve([root, root + Vector3(s * 0.008, -0.06, -0.018), root + Vector3(s * 0.016, -0.108, -0.042), root + Vector3(s * 0.023, -0.142, -0.064)], 2)
		for face: float in [1.0, -1.0]:
			K.sash(b, line, 0.088, 0.064, [p.sheen, p.cloth, p.cloth] if face < 0.0 else [p.deep, p.teal], p.metal, Vector3(s * 0.25, 0, -1) * -face, 0.0038, 0.0)
		var foot: Vector3 = line[-1] + Vector3(0, 0.016, 0.004)
		D.web(b, foot, Vector3(s * 0.2, 0.25, -1), [[Vector3(s * 0.75, -0.8, -0.1), 0.07], [Vector3(s * 0.36, -1, -0.24), 0.088], [Vector3(-s * 0.08, -1, -0.24), 0.094], [Vector3(-s * 0.5, -0.9, -0.1), 0.074]], p.teal, p.edge, p.metal, {"r": 0.003, "sag": 0.2, "claw": 0.1, "cells": 3, "tip": (p.teal as Color).lerp(p.glow, 0.7)})
		K.stone(b, foot + Vector3(0, 0.002, -0.006), Basis(Vector3.UP, PI), Vector3(0.011, 0.015, 0.009), p.gem, p.metal, "drop")


## Her train: a fish's long tail, two fins spread from the back of her waist.
static func _fishtail(b: Dictionary, p: Dictionary) -> void:
	var at := Vector3(0, 0.165, -0.1)
	for s: float in [1.0, -1.0]:
		D.web(b, at + Vector3(s * 0.012, 0, 0), Vector3(s * 0.25, 0.3, -1), [[Vector3(s * 0.95, -0.95, -0.14), 0.16], [Vector3(s * 0.66, -1, -0.28), 0.215], [Vector3(s * 0.4, -1, -0.35), 0.25], [Vector3(s * 0.16, -1, -0.35), 0.25], [Vector3(-s * 0.02, -1, -0.3), 0.19]],
			p.teal, p.edge, p.metal, {"r": 0.0042, "sag": 0.16, "claw": 0.07, "cells": 4, "tip": (p.teal as Color).lerp(p.glow, 0.85), "band": 0.05})
	K.stone(b, at + Vector3(0, 0, -0.008), Basis(Vector3.UP, PI), Vector3(0.018, 0.024, 0.014), p.gem, p.metal, "drop")


## The fin along the outside of his forearm.
static func _arm_fin(b: Dictionary, p: Dictionary, side: float) -> void:
	var at := Vector3(side * 0.036, -0.045, 0.012)
	D.web(b, at, Vector3(0, 0.2, 1), [[Vector3(side * 0.55, 1.0, -0.1), 0.062], [Vector3(side * 0.95, 0.7, -0.14), 0.052], [Vector3(side * 1.0, 0.15, -0.1), 0.034]], p.teal, p.edge, p.metal, {"r": 0.0032, "sag": 0.22, "claw": 0.16, "cells": 2, "tip": (p.teal as Color).lerp(p.glow, 0.6)})


# --- The arms -------------------------------------------------------------------------

## The spirit lantern: an open lamp on a short black haft, a spirit burning in it; a naga of
## light winds up round the bars and looks out over the top, ahead of whoever carries it.
static func _lantern(b: Dictionary, p: Dictionary) -> void:
	var m: Color = p.metal
	var e: Color = p.edge
	var black: Color = p.cloth
	var ahead := Basis(Vector3.UP, deg_to_rad(-72.0))
	K.lathe(b, Vector3.ZERO, Basis.IDENTITY, [[0.18, 0.05, m], [0.165, 0.068, e], [0.14, 0.064, m], [0.125, 0.044, m], [0.125, 0.042, black], [0.06, 0.05, p.sheen], [0.0, 0.046, black], [-0.08, 0.05, p.sheen], [-0.14, 0.042, black], [-0.14, 0.05, m], [-0.16, 0.06, e], [-0.19, 0.05, m], [-0.22, 0.026, m]], 9)
	K.crystal(b, Vector3(0, -0.2, 0), Vector3.DOWN, 0.13, 0.07, p.gem, 0.3, 5)
	# A cup of fins under the light.
	for k in 6:
		var a := TAU * k / 6.0
		var out := Vector3(sin(a), 0, cos(a))
		K.blade(b, out * 0.04 + Vector3(0, 0.16, 0), out * 0.95 + Vector3.UP * 0.6, out * 0.6 - Vector3.UP * 0.75, 0.2, 0.15, [p.deep, p.teal, p.teal], m, {"shape": "petal", "rows": 4, "ridge": 0.2, "edge": 0.012, "bend": Vector3.UP * 0.4, "back": true})
	# The spirit: a light with a flame's tail.
	var mid := Vector3(0, 0.44, 0)
	K.tube(b, [mid + Vector3(0, -0.125, 0), mid + Vector3(0, -0.105, 0), mid + Vector3(0, -0.06, 0), mid, mid + Vector3(0, 0.065, 0), mid + Vector3(0.012, 0.13, 0), mid + Vector3(-0.006, 0.2, 0.006)], [0.004, 0.056, 0.094, 0.108, 0.084, 0.04, 0.0], [(p.gem as Color).darkened(0.1), p.gem, Color("c9fff2"), Color("f6fffc"), p.glow, p.gem], 9, {"glow": true})
	# Four bars and the cap: a shell of black pearl with a silver lip and a coral finial.
	for k in 4:
		var turn := Basis(Vector3.UP, TAU * k / 4.0 + 0.3)
		var bar := []
		for v: Vector2 in [Vector2(0.135, 0.22), Vector2(0.168, 0.33), Vector2(0.176, 0.44), Vector2(0.162, 0.56), Vector2(0.13, 0.655)]:
			bar.append(turn * Vector3(0, v.y, v.x))
		K.tube(b, bar, [0.011, 0.0095, 0.009, 0.0095, 0.011], [m, e, m], 5)
	K.lathe(b, Vector3(0, 0.66, 0), Basis.IDENTITY, [[0.17, 0.012, m], [0.155, 0.03, e], [0.135, 0.028, m], [0.13, 0.024, black], [0.085, 0.06, p.sheen], [0.035, 0.12, black], [0.0, 0.17, p.sheen], [0.0, 0.188, m], [-0.014, 0.194, e], [-0.03, 0.176, m], [-0.032, 0.05, m]], 12)
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		var out := Vector3(sin(a), 0, cos(a))
		K.blade(b, out * 0.178 + Vector3(0, 0.655, 0), out * 0.75 - Vector3.UP * 0.25, Vector3.UP * 0.8 + out * 0.3, 0.07, 0.07, [p.teal, (p.teal as Color).lerp(p.glow, 0.5)], m, {"shape": "petal", "rows": 3, "ridge": 0.2, "edge": 0.008, "back": true})
	# The naga: up round the bars one turn and three quarters.
	var path := []
	var heart := []
	var n := 36
	for i in n + 1:
		var u := float(i) / n
		var a := TAU * (1.9 * u - 1.9 + 0.08)
		var r := lerpf(0.07, 0.235, smoothstep(0.0, 0.34, u)) * (1.0 - 0.34 * smoothstep(0.76, 1.0, u))
		path.append(ahead * Vector3(sin(a) * r, lerpf(0.04, 0.82, u), cos(a) * r))
		heart.append(Vector3(0, lerpf(0.04, 0.82, u), 0))
	for v: Vector3 in [Vector3(0.05, 0.9, 0.16), Vector3(0.02, 0.965, 0.19), Vector3(0.0, 0.985, 0.25)]:
		path.append(ahead * v)
		heart.append(ahead * Vector3(0, 0.86, 0.34))
	var radii := []
	for i in path.size():
		var u := float(i) / (path.size() - 1)
		radii.append(0.043 * (0.12 + 0.88 * smoothstep(0.0, 0.45, u)) * (1.0 - 0.24 * smoothstep(0.84, 1.0, u)))
	var hide := GearFinish.gem((p.gem as Color).lerp(p.teal, 0.25))
	_body(b, path, radii, [GearFinish.gem(p.deep), GearFinish.gem(p.teal), hide, hide], GearFinish.gem(p.foam), e, func(i: int) -> Vector3: return (heart[i] as Vector3) - path[i], 17)
	_naga(b, ahead * Vector3(0.0, 0.99, 0.29), ahead * Basis(Vector3.RIGHT, 0.1), 0.115, hide, GearFinish.gem(p.foam), (p.teal as Color).lerp(p.glow, 0.55), e, Color("fff0b0"))


## The tome of pacts: scaled boards between silver rims, a naga's eye awake on its cover.
static func _tome(b: Dictionary, p: Dictionary) -> void:
	var m: Color = p.metal
	var e: Color = p.edge
	var w := 0.4
	var h := 0.54
	var c := Vector3(0, 0.05, 0.075)
	for z: float in [-0.058, 0.058]:
		StarGearArt._part(b, MeshKit.box(), m, c + Vector3(0, 0, z), Vector3(w + 0.014, h + 0.014, 0.018))
		var f := signf(z)
		var at := c + Vector3(0, 0, z + f * 0.014)
		var x := w * 0.5 - 0.018
		var y := h * 0.5 - 0.018
		H.grid(b, [[at + Vector3(-x, y, 0), at + Vector3(0, y, f * 0.006), at + Vector3(x, y, 0)], [at + Vector3(-x, -y, 0), at + Vector3(0, -y, f * 0.006), at + Vector3(x, -y, 0)]], [[GearFinish.scale(p.teal), GearFinish.scale(p.teal), GearFinish.scale(p.teal)], [GearFinish.scale(p.deep), GearFinish.scale(p.deep), GearFinish.scale(p.deep)]], Vector3(0, 0, f))
	StarGearArt._part(b, MeshKit.box(), p.foam, c + Vector3(0.01, 0, 0), Vector3(w - 0.03, h - 0.04, 0.1))
	# The spine: black pearl, ribbed in silver.
	var back := c + Vector3(-w * 0.5, 0, 0)
	K.lathe(b, back, Basis.IDENTITY, [[h * 0.5 + 0.008, 0.03, m], [h * 0.5 + 0.004, 0.07, e], [h * 0.5 - 0.03, 0.07, m], [h * 0.5 - 0.03, 0.064, p.cloth], [0.0, 0.068, p.sheen], [-h * 0.5 + 0.03, 0.064, p.cloth], [-h * 0.5 + 0.03, 0.07, m], [-h * 0.5 - 0.004, 0.07, e], [-h * 0.5 - 0.008, 0.03, m]], 10)
	for k in 3:
		K.lathe(b, back + Vector3(0, (k - 1) * 0.13, 0), Basis.IDENTITY, [[0.014, 0.064, m], [0.0, 0.078, e], [-0.014, 0.064, m]], 10)
	var front := c + Vector3(0.012, 0, 0.078)
	# Fins at the corners.
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			D.web(b, front + Vector3(x * (w * 0.5 - 0.004) - 0.01, y * (h * 0.5 - 0.004), 0), Vector3(0, 0, 1), [[Vector3(-x, 0.06 * y, 0), 0.12], [Vector3(-x, -y, 0), 0.105], [Vector3(-0.06 * x, -y, 0), 0.12]], p.deep, e, m, {"r": 0.006, "sag": 0.2, "claw": 0.06, "cells": 2, "tip": p.teal})
	# The eye.
	K.blade(b, front + Vector3(-0.14, 0, 0.0), Vector3(1, 0, 0), Vector3(0, 0, 1), 0.28, 0.17, [p.cloth, p.cloth], m, {"shape": "spear", "rows": 6, "ridge": 0.1, "edge": 0.014})
	K.stone(b, front + Vector3(0, 0, 0.016), Basis.IDENTITY, Vector3(0.06, 0.06, 0.034), p.gem, e, "round")
	K.blade(b, front + Vector3(0, -0.05, 0.05), Vector3.UP, Vector3(0, 0, 1), 0.1, 0.02, [p.dark, p.dark], null, {"shape": "spear", "rows": 4, "ridge": 0.1})
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var a := (k - 1) * 0.55
			K.blade(b, front + Vector3(sin(a) * 0.1, s * (0.055 + 0.03 * cos(a)), 0.002), Vector3(sin(a) * 0.9, s * cos(a), 0), Vector3(0, 0, 1), 0.088 if k == 1 else 0.06, 0.036, [m, e], null, {"shape": "flame", "rows": 4, "ridge": 0.25})
	# The clasp and the ribbon that marks the page.
	for y: float in [-0.13, 0.13]:
		StarGearArt._part(b, MeshKit.box(), m, c + Vector3(w * 0.5 + 0.004, y, 0), Vector3(0.022, 0.04, 0.15))
		K.stone(b, c + Vector3(w * 0.5 + 0.014, y, 0), Basis(Vector3.UP, PI * 0.5), Vector3(0.018, 0.018, 0.014), p.gem, e, "round")
	for face: float in [1.0, -1.0]:
		K.sash(b, [c + Vector3(0.07, -h * 0.5, 0), c + Vector3(0.08, -h * 0.5 - 0.06, 0.01), c + Vector3(0.07, -h * 0.5 - 0.13, 0.0)], 0.036, 0.036, [p.teal, p.glow], m, Vector3(0, 0, face), 0.006, 0.02)
