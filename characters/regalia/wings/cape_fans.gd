extends RefCounted
## What rises over the shoulders behind the two capes (CapeArt), so a cape spreads as a
## pair of wings does: the Dark Lord's raven pinions, half opened, and the Muay Thai
## champion's fan of kanok flames round the mongkhon's ring. In the cape's own space
## (CapeArt.TOP_Y, BACK_Z: the shoulders at y 0.79, the hero's back to -z).
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")


static func draw(b: Dictionary, cls: String, star: bool) -> void:
	if cls == "muaythai":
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
		# The wing's bone of gold and its talon at the wrist.
		var bone := T.curve([root + Vector3(-x * 0.05, -0.1, -0.02), root + Vector3(x * 0.03, 0.0, -0.05), root + turn * Vector3(0.11, 0.17, 0.05)], 3)
		var radii := []
		for k in bone.size():
			radii.append(0.034 - 0.024 * k / (bone.size() - 1))
		T.horn(b, bone, radii, [gold.darkened(0.15), gold, gold.lightened(0.4)], false, 6)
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
