extends RefCounted
## What rises over the shoulders behind the two capes (CapeArt), so a cape spreads as a
## pair of wings does: the Dark Lord's raven pinions, half opened, and the Muay Thai
## champion's fan of kanok flames round the mongkhon's ring. In the cape's own space
## (CapeArt.TOP_Y, BACK_Z: the shoulders at y 0.79, the hero's back to -z).
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
## The fighter's fans past 100 stars, each wider and fuller than the last: flames (count,
## fan in degrees, reach), their silk from root to tip, rim, hearts of light, and what stands
## between them.
const GRAND := {
	"dragon": {"n": 14, "span": 250.0, "r": 0.4, "long": 0.64, "silk": [Color("06382c"), Color("12886a"), Color("5fe0b0")], "rim": Color("ffc84a"),
		"heart": [Color("ffb02e"), Color("fff2ac")], "low": [Color("b8741a"), Color("ffc84a"), Color("ffe9a0")], "gem": Color("ff5a2a"), "rays": 0},
	"sky": {"n": 16, "span": 262.0, "r": 0.41, "long": 0.72, "silk": [Color("0c2a7a"), Color("2a78e0"), Color("a8e4ff")], "rim": Color("eef6ff"),
		"heart": [Color("6fd8ff"), Color("ffffff")], "low": [Color("8fa4c4"), Color("d4e2f4"), Color("ffffff")], "gem": Color("4affea"), "rays": 7},
	"heaven": {"n": 18, "span": 274.0, "r": 0.42, "long": 0.8, "silk": [Color("e8b04a"), Color("fff0c8"), Color("ffffff")], "rim": Color("ffc23a"),
		"heart": [Color("ffd45a"), Color("fffbe0")], "low": [Color("c8841e"), Color("ffc23a"), Color("fff0a8")], "gem": Color("2fe0a8"), "rays": 11},
}


## [param look]: "" the Lv.100 and 100-star capes' own, or GRAND's name for the fighter's
## higher robes.
static func draw(b: Dictionary, cls: String, star: bool, look := "") -> void:
	if GRAND.has(look):
		_grand(b, GRAND[look])
	elif cls == "muaythai":
		_flames(b, star)
	else:
		_pinions(b, star)


static func _pinions(b: Dictionary, star: bool) -> void:
	var gold := Color("ffce62") if star else Color("f0b848")
	var plume := [Color("1a1030"), Color("4a2a9a"), Color("8a5cf0")] if star else [Color("140c12"), Color("2a1720"), Color("8a1c30")]
	for x: float in [-1.0, 1.0]:
		var root := Vector3(x * 0.2, 0.74, -0.15)
		var turn := Basis(Vector3(x, 0, 0), Vector3.UP, Vector3(0, 0, -1)) * Basis(Vector3.UP, 0.3)
		# The long flight feathers, then a shorter row over them.
		T.wing(b, root, turn, 1.02 if star else 0.76, 8 if star else 6, plume, gold, 66.0, -22.0)
		T.wing(b, root + Vector3(0, 0.01, -0.03), turn, 0.6 if star else 0.44, 6 if star else 5, [plume[0], plume[0], plume[1]], gold, 72.0, -26.0)
		# The jewel that pins the wing to the mantle.
		T.jewel(b, root + Vector3(0, 0, -0.07), Basis(Vector3.UP, PI), Vector3(0.05, 0.05, 0.03), Color("c48aff") if star else Color("ff2c48"), gold)


static func _flames(b: Dictionary, star: bool) -> void:
	var gold := Color("f4ac34")
	var edge := Color("ffe49a")
	var c := Vector3(0, 0.6, -0.19)
	var n := 13 if star else 7
	var span := 236.0 if star else 176.0
	var r := 0.4 if star else 0.27
	var back := Basis(Vector3.UP, PI)
	for k in n:
		if star and k == n / 2:
			# The head is in front of the middle one.
			continue
		var u := absf(k - (n - 1) * 0.5) / ((n - 1) * 0.5)
		var a := deg_to_rad(lerpf(-span * 0.5, span * 0.5, float(k) / (n - 1)))
		var long := (0.5 if star else 0.34) * (1.0 - 0.3 * u) * (1.0 if k % 2 == 0 else 0.7)
		var turn := back * Basis(Vector3.BACK, -a)
		var root := c + turn * Vector3(0, r, 0)
		var sway := (0.0 if a == 0.0 else -signf(a)) * 0.24 * long
		if star:
			# Tongues of red fire edged in gold, a heart of light in each.
			A.flame(b, root, turn, 0.0, 0.14, long, 0.17, [Color("8a0c1a"), Color("d8301a"), Color("ff8a24")], gold, 0.0, sway, "flame", false, 6, 0.012)
			A.flame(b, root + turn * Vector3(0, long * 0.05, 0.05), turn, 0.0, 0.14, long * 0.62, 0.075, [Color("ff9a2a"), Color("fff0a8")], null, 0.0, sway * 0.55, "flame", true, 4)
		else:
			A.flame(b, root, turn, 0.0, 0.14, long, 0.17, [gold.darkened(0.12), gold, edge], null, 0.0, sway, "flame", false, 6)
			A.flame(b, root + turn * Vector3(0, long * 0.05, 0.03), turn, 0.0, 0.14, long * 0.66, 0.09, [Color("a81c1a"), Color("e8442a")], null, 0.0, sway * 0.6, "flame", false, 4)
	if not star:
		# The ring the flames stand on; the star robe has its ring of mantras there.
		A.halo(b, c, back * Basis(Vector3.RIGHT, PI * 0.5), Vector2(r, r), 0.03, gold, false, 24)


static func _grand(b: Dictionary, d: Dictionary) -> void:
	var c := Vector3(0, 0.6, -0.2)
	var back := Basis(Vector3.UP, PI)
	var n: int = d.n
	var span: float = d.span
	var r: float = d.r
	for k in n:
		var a := deg_to_rad(lerpf(-span * 0.5, span * 0.5, float(k) / (n - 1)))
		var u := absf(a) / deg_to_rad(span * 0.5)
		# Tall over the shoulders, long to the sides, shorter below: a pair of wings.
		var long := float(d.long) * (1.0 - 0.42 * u * u) * (1.0 if k % 2 == (0 if k < n / 2 else 1) else 0.8)
		var turn := back * Basis(Vector3.BACK, -a)
		var root := c + turn * Vector3(0, r, 0)
		var sway := -signf(a) * 0.26 * long
		A.flame(b, root, turn, 0.0, 0.12, long, 0.185, d.silk, d.rim, 0.0, sway, "flame", false, 6, 0.013)
		A.flame(b, root + turn * Vector3(0, long * 0.05, 0.05), turn, 0.0, 0.12, long * 0.6, 0.07, d.heart, null, 0.0, sway * 0.55, "flame", true, 4)
		# A short row of metal flames over the roots, a gem in every other one.
		if k < n - 1:
			var half := a + deg_to_rad(span / (n - 1)) * 0.5
			if absf(half) < 0.12:
				continue
			var low := back * Basis(Vector3.BACK, -half)
			var foot := c + low * Vector3(0, r - 0.02, 0.07)
			A.flame(b, foot, low, 0.0, 0.2, 0.23, 0.12, d.low, null, 0.0, -signf(half) * 0.05, "flame", false, 4)
			if k % 2 == 0:
				T.jewel(b, foot + low * Vector3(0, 0.05, 0.03), low, Vector3(0.026, 0.034, 0.02), d.gem, d.rim)
	# Rays of light between the longest flames.
	var rays: int = d.rays
	for k in rays:
		var a := deg_to_rad(lerpf(-span * 0.4, span * 0.4, float(k) / (rays - 1)))
		if absf(a) < 0.15:
			continue
		var turn := back * Basis(Vector3.BACK, -a)
		T.panel(b, c + turn * Vector3(0, r + 0.1, -0.03), turn * Basis(Vector3.RIGHT, PI) * Basis(Vector3.UP, PI), float(d.long) * 1.12, 0.05, [d.heart[0], d.heart[1]], null, "leaf", 0.0, 0.0, 0.0, 0.0, 0.0, true, 3)
