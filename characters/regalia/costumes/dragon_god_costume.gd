extends RefCounted
## ชุดคอสตูมมังกรหยก, the jade dragon god of the sky islands: a coat of jade scales tipped in
## gold under a cloud collar of white silk, the dragon's pearl on the chest, carved jade
## dragons on the shoulders, branching golden antlers over a crest and ear fins, silk panels
## with cloud borders; behind him a jade dragon rises out of the clouds and looks over his
## shoulder. Its long tail and its ribbons are CostumeArt's.
const C := preload("res://characters/regalia/court_kit.gd")
const R := preload("res://characters/regalia/regal_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")
const L := preload("res://characters/regalia/costumes/loong_kit.gd")
const Fort := preload("res://characters/regalia/fort_kit.gd")
const F := preload("res://characters/regalia/gear_finish.gd")

const PALETTE := {"metal": Color("f0b23a"), "edge": Color("ffe9a8"), "cloth": Color("12997c"), "gem": Color("7dffd8"), "dark": Color("0a4a50"),
	"silk": Color("f1fff6"), "mint": Color("a9f2d4"), "teal": Color("0c6a70"), "light": Color("4fe8b8")}
const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
const MOTIF := "dragon_god"
const I := Basis.IDENTITY
const CZ := -0.008


static func dress(p: Dictionary) -> Dictionary:
	var q := p.duplicate()
	q["plain"] = F.satin(p.cloth)
	q["rich"] = F.brocade(p.cloth)
	q["deep"] = F.satin(p.dark)
	q["sea"] = F.satin(p.teal)
	q["night"] = F.brocade(p.teal)
	q["white"] = F.satin(p.silk)
	q["snow"] = F.brocade(p.silk)
	q["foam"] = F.brocade(p.mint)
	q["wave"] = F.satin(p.mint)
	q["plate"] = F.metal(Color("1fb492"))
	q["low"] = F.metal(Color("0b6670"))
	q["mailed"] = F.scale(Color("1aa88a"))
	q["pearl"] = F.pearl(Color("e9fff6"))
	# The living dragon: jade scales, a cream belly, a mane from teal to mint.
	q["dragon"] = {"hide": F.gem(Color("1ca585")), "coat": [F.scale(Color("0f8f86")), F.scale(Color("22b48e")), F.scale(Color("16907c"))], "belly": Color("f3f0cf"), "horn": p.metal, "mane": F.feather(Color("0d7f86")), "tip": F.feather(Color("b4ffe2")), "gem": F.gem(Color("ffd23c"))}
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void:
	var q := dress(p)
	match part:
		"chest": _coat(b, q)
		"pauldron": _arm(b, q, side)
		"belt": _skirts(b, q)
		"helm": _antlers(b, q)
		"boots": _greave(b, q, side)
		"shoe": _shoe(b, q, side)
		"back": _dragon(b, q)


## The scale coat, the cloud collar and the pearl.
static func _coat(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var bodice := [Vector4(0.086, 0.074, 0.072, CZ), Vector4(0.045, 0.109, 0.101, CZ), Vector4(-0.02, 0.124, 0.122, CZ), Vector4(-0.075, 0.13, 0.13, CZ), Vector4(-0.13, 0.133, 0.139, CZ)]
	C.robe(b, Vector3.ZERO, I, bodice, [q.mailed, q.mailed, F.scale(Color("0f7f80"))], {"n": 20, "steps": 5})
	# The under-collar, crossed left over right, and a low standing one round the nape.
	for s: float in [-1.0, 1.0]:
		var lift := 0.003 if s > 0.0 else 0.0
		var path := Tailor.curve([Vector3(s * 0.05, 0.13, -0.06), Vector3(s * 0.076, 0.112, 0.024), Vector3(s * 0.046, 0.076, 0.088 + lift), Vector3(-s * 0.02, 0.022, 0.125 + lift)], 3)
		C.strip(b, path, [Vector3(s, 0.4, -0.2), Vector3(s, 0.5, 0.4), Vector3(s * 0.5, 0.4, 1), Vector3(0, 0.1, 1)], 0.036, [q.white, q.wave], {"trim": gold, "edge": 0.005, "bulge": 0.12})
	C.robe(b, Vector3(0, 0, -0.01), I, [Vector4(0.07, 0.108, 0.102, 0), Vector4(0.112, 0.101, 0.098, 0), Vector4(0.138, 0.108, 0.106, 0)], [q.rich, q.rich], {"from": 58.0, "to": 302.0, "n": 14, "steps": 2, "trim": gold, "band": 0.007, "lining": q.white})
	# The cloud collar: eight lobes over the shoulders, a second line of jade inside the gold.
	var lobes := func(f: float, _a: float) -> float:
		var x := fposmod(f * 7.0, 1.0) * 2.0 - 1.0
		return 0.62 * sqrt(maxf(0.0, 1.0 - x * x)) + 0.38 * maxf(0.0, 1.0 - absf(x) * 2.6)
	C.robe(b, Vector3.ZERO, I, [Vector4(0.096, 0.092, 0.086, CZ), Vector4(0.068, 0.134, 0.114, CZ), Vector4(0.03, 0.158, 0.136, CZ)], [q.snow, q.snow], {"from": 24.0, "to": 336.0, "n": 42, "steps": 2, "cut": lobes, "drop": 0.036, "bite": 1.0, "trim": gold, "band": 0.007, "line": [q.plain, 0.008], "lining": q.wave})
	# The dragon's pearl in a wreath of golden clouds.
	var at := Vector3(0, 0.0, 0.134)
	for s: float in [-1.0, 1.0]:
		C.scroll(b, at + Vector3(0, 0.0, -0.002), I, [Vector2(s * 0.012, -0.034), Vector2(s * 0.04, -0.026), Vector2(s * 0.052, 0.004), Vector2(s * 0.034, 0.024), Vector2(s * 0.022, 0.008)], 0.0075, gold, true, 3, 5)
		R.blade(b, at + Vector3(s * 0.03, -0.006, -0.004), Vector3(s, 0.32, -0.25), Vector3(s * 0.2, 0, 1), 0.062, 0.024, [gold, q.edge], null, {"shape": "flame", "rows": 4, "bend": Vector3(0, 0.25, -0.1), "ridge": 0.25})
	R.kanok(b, at + Vector3(0, 0.016, -0.004), Vector3(0, 1, -0.1), Vector3(0, 0.1, 1), 0.052, 0.036, [gold, q.edge], null, 0.0)
	C.ball(b, at + Vector3(0, -0.004, 0.012), 0.027, q.gem, 12)
	for s: float in [-1.0, 0.0, 1.0]:
		Tailor.horn(b, [at + Vector3(s * 0.012, -0.044, 0.004), at + Vector3(s * 0.03, -0.024, 0.026), at + Vector3(s * 0.02, -0.006, 0.037)], [0.006, 0.0055, 0.0006], [gold, q.edge], false, 5)
	C.tassel(b, at + Vector3(0, -0.044, 0.004), I, 0.06, q.wave, gold)


# --- Shoulders: a carved jade dragon on each, over scales and a silk sleeve ----------------

static func _arm(b: Dictionary, q: Dictionary, side: float) -> void:
	var gold: Color = q.metal
	var along := Basis(Vector3.BACK, side * 0.5)
	var root := Vector3(side * 0.004, 0.004, -0.02)
	# The sleeve: white silk, its wide cuff bordered in clouds.
	C.robe(b, root, along, [Vector4(0.02, 0.05, 0.052, 0), Vector4(-0.03, 0.062, 0.064, 0), Vector4(-0.09, 0.066, 0.07, 0), Vector4(-0.135, 0.086, 0.09, 0)], [q.snow, q.snow, q.foam], {"n": 18, "steps": 3, "folds": 6.0, "deep": 0.04, "trim": gold, "band": 0.009, "line": [q.plain, 0.012], "lining": q.wave, "cut": "scallop", "teeth": 6.0, "drop": 0.014})
	# Two courses of scales under the dragon.
	var shoulder := Basis(Vector3.BACK, -side * 0.34) * Basis(Vector3.UP, side * PI * 0.5)
	for k in 2:
		C.cap(b, Vector3(side * (0.018 - 0.008 * k), -0.012 + 0.012 * k, -0.016), shoulder, Vector3(0.096 - 0.012 * k, 0.088 - 0.008 * k, 0.098 - 0.012 * k), 112.0, 80.0, [-26.0, 0.0][k], [q.mailed, q.mailed], gold, 16.0, {"band": 0.12, "rows": 3, "n": 12})
	var look := Basis(Vector3.UP, side * 0.62) * Basis(Vector3.RIGHT, 0.16)
	L.head(b, Vector3(side * 0.034, 0.1, 0.012), look, 0.098, q.dragon, {"jaw": 0.55})


# --- Hips: the belt, silk panels with cloud borders, tassets of scales ------------------------

const HZ := -0.018


static func _skirts(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var clouds := func(f: float, _a: float) -> float:
		var x := fposmod(f * 7.0, 1.0) * 2.0 - 1.0
		return sqrt(maxf(0.0, 1.0 - x * x))
	# The long silk, white into sea green, open in front.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.13, 0.116, 0.112, HZ), Vector4(0.08, 0.132, 0.126, HZ), Vector4(0.0, 0.152, 0.146, HZ), Vector4(-0.13, 0.184, 0.182, HZ), Vector4(-0.236, 0.21, 0.212, HZ)], [q.snow, q.snow, q.snow, F.brocade(Color("7fe6c4")), F.brocade(Color("27b592"))], {"from": 30.0, "to": 330.0, "n": 42, "steps": 4, "folds": 7.0, "deep": 0.05, "cut": clouds, "drop": 0.022, "bite": 4.0, "trim": gold, "band": 0.011, "side": 0.009, "line": [q.deep, 0.02], "lining": q.wave, "inset": 0.012})
	# The coat's tail behind: a panel of deep jade with golden clouds.
	C.strip(b, C.lay([Vector4(0.13, 0.116, 0.112, HZ), Vector4(0.08, 0.132, 0.126, HZ), Vector4(0.0, 0.152, 0.146, HZ), Vector4(-0.13, 0.184, 0.182, HZ), Vector4(-0.236, 0.21, 0.212, HZ)], 180.0, 0.1, 0.27, 0.014, 7), Vector3(0, 0.1, -1), func(u: float) -> float: return lerpf(0.1, 0.15, u), [q.night, q.rich], {"trim": gold, "edge": 0.009, "bulge": 0.1, "end": "round", "tip": 0.04, "cols": 4})
	# Tassets of scales over each hip, two deep.
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var deg: float = [58.0, 96.0, 134.0][k]
			var a := deg_to_rad(s * deg)
			for row in 2:
				var out := 0.012 + 0.006 * row
				var at := Vector3(sin(a) * (0.132 + out), 0.094 - 0.058 * (1 - row), cos(a) * (0.126 + out) + HZ)
				C.petal(b, at, C.down(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.2)), 0.086, 0.088, "lotus", [F.scale(Color("0f7f80"))] if row == 0 else [q.mailed], gold, {"edge": 0.007, "bulge": 0.2, "rows": 5})
	# The front panel, embroidered, a jade pendant over it.
	C.strip(b, C.fall(Vector3(0, 0.09, 0.118), I, 0.27, 0.105, 0.0, 7), Vector3(0, 0.1, 1), func(u: float) -> float: return lerpf(0.078, 0.1, u), [q.snow, q.snow, F.brocade(Color("5fdcb4"))], {"trim": gold, "edge": 0.009, "bulge": 0.12, "end": "round", "tip": 0.03, "cols": 4, "weave": 1.3})
	# The belt: jade between gold, a wheel of clouds for its buckle.
	C.robe(b, Vector3.ZERO, I, [Vector4(0.134, 0.133, 0.137, HZ + 0.004), Vector4(0.1, 0.141, 0.142, HZ + 0.002), Vector4(0.07, 0.14, 0.138, HZ)], [q.deep, q.plain, q.deep], {"n": 22, "steps": 2})
	for y in [0.132, 0.072]:
		C.circlet(b, Vector3(0, y, HZ + 0.003), I, Vector2(0.137, 0.138), 0.008, gold, null, 22)
	C.studs(b, Vector3(0, 0.102, HZ + 0.002), I, Vector2(0.141, 0.142), [44.0, 82.0, 122.0, -44.0, -82.0, -122.0], Vector3(0.024, 0.03, 0.012), F.gem(Color("39d6a6")), gold, "square")
	var hub := Vector3(0, 0.1, 0.132)
	for s: float in [-1.0, 1.0]:
		C.scroll(b, hub, I, [Vector2(s * 0.018, -0.022), Vector2(s * 0.05, -0.02), Vector2(s * 0.066, 0.006), Vector2(s * 0.05, 0.024), Vector2(s * 0.038, 0.008)], 0.0085, gold, true, 3, 5)
	C.brooch(b, hub + Vector3(0, 0, -0.002), I, 0.036, gold, q.gem, 8, F.gem(Color("0f8f78")))
	C.tassel(b, hub + Vector3(0, -0.036, 0.004), I, 0.085, F.satin(Color("1fae8f")), gold)


# --- Head: antlers, crest, ear fins and the brow pearl ------------------------------------------

## The antler's tines: the point of the horn each leaves, where to (on the left), how long.
const TINES := [[4, Vector3(0.12, 0.5, 0.85), 0.12], [8, Vector3(0.95, 0.34, 0.12), 0.15], [12, Vector3(0.9, 0.7, -0.3), 0.1]]


static func _antlers(b: Dictionary, q: Dictionary) -> void:
	var gold: Color = q.metal
	var lean := Basis(Vector3.RIGHT, deg_to_rad(-9.0))
	var brow := Vector3(0, 0.215, -0.002)
	C.circlet(b, brow, lean, Vector2(0.178, 0.175), 0.015, gold, q.plate, 26)
	for side: float in [-1.0, 1.0]:
		# The antler: up and back, then in again over the head, with three tines.
		var path := [Vector3(side * 0.074, 0.262, 0.024), Vector3(side * 0.142, 0.395, 0.002), Vector3(side * 0.232, 0.5, -0.05), Vector3(side * 0.258, 0.625, -0.07), Vector3(side * 0.205, 0.745, -0.04)]
		var smooth := Tailor.curve(path, 4)
		R.tube(b, smooth, _horn(smooth.size(), 0.027), [gold.darkened(0.22), gold, gold, q.edge], 8, {"ring": 0.05})
		for t in TINES:
			var root: Vector3 = smooth[t[0]]
			var dir := (t[1] as Vector3 * Vector3(side, 1, 1)).normalized()
			var long: float = t[2]
			var line := Tailor.curve([root - dir * 0.008, root + dir * long * 0.55 + Vector3(0, 0.01, 0), root + dir * long * 0.9 + Vector3(0, long * 0.46, 0)], 3)
			R.tube(b, line, R.taper(line.size(), 0.022 * (1.0 - 0.05 * float(t[0])), 0.75, 0.0008), [gold, gold, q.edge], 7)
		C.hoop(b, Vector3(side * 0.112, 0.335, 0.016), Basis(Vector3.BACK, -side * 0.42) * Basis(Vector3.RIGHT, PI * 0.5), 0.03, 0.008, q.edge, 0.0, 360.0, 12)
		# Ear fins behind the temples.
		var ear := Vector3(side * 0.194, 0.19, -0.03)
		D.web(b, ear, Vector3(side * 0.35, 0.1, 0.9), [[Vector3(side * 0.62, 0.95, -0.35), 0.17], [Vector3(side * 0.95, 0.55, -0.4), 0.2], [Vector3(side * 1.0, 0.1, -0.5), 0.17], [Vector3(side * 0.8, -0.35, -0.55), 0.11]], F.pearl(Color("35c9a2")), F.pearl(Color("c8ffe8")), gold, {"r": 0.007, "sag": 0.22, "cells": 4, "cup": 0.1})
		C.gem(b, ear + Vector3(side * 0.008, 0, 0.014), Basis(Vector3.UP, side * 1.0), Vector3(0.036, 0.036, 0.018), q.gem, gold)
		# Golden flames laid back along the band, from the pearl to the fins.
		for k in 4:
			var a := side * deg_to_rad(20.0 + 17.0 * k)
			var out := lean * Vector3(sin(a), 0, cos(a))
			var back := lean * Vector3(cos(a) * side, 0, -sin(a) * side)
			R.blade(b, brow + lean * Vector3(sin(a) * 0.181, 0.008, cos(a) * 0.178), back + Vector3(0, 0.62, 0), out, 0.125 - 0.012 * k, 0.038, [gold, q.edge], null, {"shape": "flame", "rows": 4, "bend": back * 0.25 - out * 0.2, "ridge": 0.25})
	# The crest: a fan of jade fins between the antlers.
	var ribs := []
	for k in 7:
		var a := deg_to_rad((k - 3.0) * 21.0)
		ribs.append([Vector3(sin(a), cos(a), -0.16), 0.255 - 0.024 * absf(k - 3.0)])
	D.web(b, Vector3(0, 0.27, -0.03), Vector3(0, 0.16, 1), ribs, F.pearl(Color("1fae8c")), F.pearl(Color("c8ffe8")), gold, {"r": 0.0085, "sag": 0.16, "cells": 4, "cup": 0.05})
	# The brow: a flame of gold round the smaller pearl.
	var front := brow + lean * Vector3(0, 0.014, 0.18)
	R.kanok(b, front + Vector3(0, 0.004, -0.004), Vector3(0, 1, -0.28), Vector3(0, 0.28, 1), 0.12, 0.06, [gold, q.edge], null, 0.0)
	C.gem(b, front + Vector3(0, 0.014, 0.008), Basis(Vector3.RIGHT, -0.25), Vector3(0.04, 0.05, 0.022), q.gem, gold, "drop")


static func _horn(n: int, thick: float) -> Array:
	var out := []
	for k in n:
		out.append(thick * (1.0 - 0.86 * pow(float(k) / (n - 1), 1.5)) + 0.001)
	return out


# --- Legs ----------------------------------------------------------------------------------------

static func _greave(b: Dictionary, q: Dictionary, side: float) -> void:
	var gold: Color = q.metal
	var mid := Vector3(0, -0.03, -0.008)
	C.robe(b, mid, I, [Vector4(0.03, 0.054, 0.06, 0), Vector4(-0.01, 0.061, 0.067, 0), Vector4(-0.05, 0.058, 0.064, 0), Vector4(-0.08, 0.055, 0.061, 0)], [q.plate, q.low], {"n": 14, "steps": 3})
	C.circlet(b, mid + Vector3(0, 0.028, 0), I, Vector2(0.056, 0.062), 0.009, gold, null, 16)
	C.petal(b, mid + Vector3(0, 0.03, 0.07), C.down(Basis(Vector3.RIGHT, 0.05)), 0.09, 0.07, "lotus", [q.white, q.wave], gold, {"edge": 0.007, "bulge": 0.3})
	C.gem(b, mid + Vector3(0, 0.0, 0.086), I, Vector3(0.022, 0.028, 0.013), q.gem, gold, "oval", 6)
	# A small fin behind the ankle.
	D.web(b, mid + Vector3(side * 0.05, 0.0, -0.02), Vector3(side * 0.5, 0, 0.8), [[Vector3(side * 0.7, 0.9, -0.5), 0.085], [Vector3(side * 0.95, 0.35, -0.6), 0.09], [Vector3(side * 0.8, -0.2, -0.6), 0.06]], F.pearl(Color("35c9a2")), F.pearl(Color("c8ffe8")), gold, {"r": 0.005, "sag": 0.2, "cells": 3})


static func _shoe(b: Dictionary, q: Dictionary, side: float) -> void:
	Fort.shoe(b, side, q.plate, q.low, q.metal, {"sole": q.teal})
	# The cloud toe.
	C.scroll(b, Vector3(side * 0.012, -0.055, 0.132), Basis(Vector3.UP, PI * 0.5 * side), [Vector2(-side * 0.0, 0.0), Vector2(-side * 0.022, 0.012), Vector2(-side * 0.026, 0.036), Vector2(-side * 0.008, 0.044), Vector2(side * 0.0, 0.03)], 0.009, q.metal, true, 3, 6)


# --- The jade dragon behind him ---------------------------------------------------------------------

## It rises out of the cloud his own tail (CostumeArt) comes from, sweeps wide on the left
## and looks ahead over the shoulder: one dragon round him. Points are the model's.
static func _dragon(b: Dictionary, q: Dictionary) -> void:
	var dragon: Dictionary = q.dragon
	var o := Vector3(0, 0.51, 0.04)
	var ctrl := [Vector3(-0.1, 0.37, -0.2), Vector3(0.0, 0.42, -0.25), Vector3(0.16, 0.47, -0.25), Vector3(0.35, 0.51, -0.21), Vector3(0.49, 0.62, -0.16), Vector3(0.485, 0.78, -0.14), Vector3(0.375, 0.875, -0.14), Vector3(0.325, 0.98, -0.1), Vector3(0.375, 1.07, -0.03)]
	var path := Tailor.curve(ctrl.map(func(v: Vector3) -> Vector3: return v - o), 5)
	var n := path.size()
	var radii := []
	for i in n:
		var u := float(i) / (n - 1)
		radii.append(lerpf(0.05, 0.037, smoothstep(0.3, 1.0, u)))
	L.body(b, path, radii, dragon, L.bends(path, Vector3(0, -0.2, 0.3)), 12, 1.8, 8)
	var look := Basis(Vector3.UP, 0.2) * Basis(Vector3.RIGHT, 0.14)
	L.head(b, (path[n - 1] as Vector3) + look * Vector3(0, 0.0, 0.05), look, 0.112, dragon, {"fine": true})
	L.cloud(b, Vector3(-0.07, 0.35, -0.29) - o, Basis(Vector3.UP, PI), 0.095, [q.white, q.white], q.metal, 1.0)
	L.cloud(b, Vector3(0.44, 0.45, -0.2) - o, Basis(Vector3.UP, 0.2), 0.06, [q.white, q.white], q.metal, 1.0, true)
