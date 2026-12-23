extends RefCounted
## The shaman's book of pacts, held against the left arm (the hand at the origin, the cover
## to +Z): boards of hide laced with cord, then gilt corners, a clasp and the sign of the
## antlers; the fox's mask, leaves, frost and flame, each after its regalia.

const R := preload("res://characters/regalia/robe_kit.gd")
const Weaver := preload("res://characters/regalia/weaver.gd")
const Shaman := preload("res://characters/regalia/summoner_regalia.gd")
const FACE := Basis.IDENTITY


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := Shaman.dress(p, rank)
	if rank == Regalia.DRAGON:
		q.merge({"main": GearFinish.scale(Color("16946c")), "metal": GearFinish.metal(Color("ecae34")), "second": GearFinish.satin(Color("b0283a")), "gem": GearFinish.gem(Color("35e0b0"))}, true)
	var g: int = q.g
	var w := 0.4 + 0.006 * g
	var h := 0.52 + 0.008 * g
	var c := Vector3(0, 0.05, 0.075)
	var cover: Color = q.main if g != Shaman.NAGA else q.hide
	var rim: Color = q.metal if g > 0 else (q.second as Color).darkened(0.1)
	# Two boards round a block of leaves, the spine a roll with raised bands.
	for z: float in [-0.066, 0.066]:
		StarGearArt._part(b, MeshKit.box(), rim, c + Vector3(0, 0, z), Vector3(w + 0.012, h + 0.012, 0.02))
		StarGearArt._part(b, MeshKit.box(), cover, c + Vector3(0, 0, z), Vector3(w - 0.026, h - 0.026, 0.032))
	StarGearArt._part(b, MeshKit.box(), Color("f6e8c8"), c + Vector3(0.008, 0, 0), Vector3(w - 0.03, h - 0.045, 0.104))
	R.lathe(b, c + Vector3(-w * 0.5, 0, 0), FACE, [[h * 0.5 + 0.004, 0.05, rim], [h * 0.5 - 0.012, 0.08, rim], [h * 0.5 - 0.04, 0.08, rim], [h * 0.5 - 0.04, 0.076, cover], [-h * 0.5 + 0.04, 0.076, cover], [-h * 0.5 + 0.04, 0.08, rim], [-h * 0.5 + 0.012, 0.08, rim], [-h * 0.5 - 0.004, 0.05, rim]], 9)
	for k in 3:
		R.lathe(b, c + Vector3(-w * 0.5, (k - 1) * h * 0.22, 0), FACE, [[0.018, 0.076, rim], [0.01, 0.09, rim], [-0.01, 0.09, rim], [-0.018, 0.076, rim]], 9)
	var front := c + Vector3(0.016, 0, 0.083)
	if g > 0:
		var cut: String = {Shaman.GROVE: "leaf", Shaman.NAGA: "flame", Shaman.SPECTRE: "flame", Shaman.ELK: "flame", Shaman.RAVEN: "flame"}.get(g, "shield")
		for x: float in [-1.0, 1.0]:
			for y: float in [-1.0, 1.0]:
				R.leaf(b, front + Vector3(x * w * 0.49, y * h * 0.49, -0.004), R.spun(rad_to_deg(atan2(-x, -y))), 0.15, 0.13, cut, rim, [q.second, q.second] if g >= Shaman.GROVE else [rim, rim], 0.0, 0.12, 0.0, 0.0, 3, 0.18)
	# The seal of the pact.
	if g in [Shaman.FOX, Shaman.SPECTRE]:
		R.mask(b, front + Vector3(0, 0.0, 0.004), FACE, 0.14, GearFinish.pearl(Color("fbf6ea")), q.second if g == Shaman.FOX else q.main, rim, q.gem)
	else:
		if g >= Shaman.STAG:
			R.ring(b, front, FACE, 0.128, 0.012, 0.014, rim, null, false, 20)
		Shaman._totem(b, front + Vector3(0, -0.03, 0.002), FACE, 0.09, q)
	if g >= Shaman.GROVE:
		for s: float in [-1.0, 1.0]:
			R.stone(b, front + Vector3(0, s * h * 0.36, 0.002), FACE, Vector3(0.045, 0.045, 0.02), q.gem2, rim)
	# The clasp over the fore edge, the ribbon that marks the page.
	if g > 0:
		R.strap(b, [c + Vector3(w * 0.36, 0, 0.086), c + Vector3(w * 0.5, 0, 0.088), c + Vector3(w * 0.5 + 0.02, 0, 0.06), c + Vector3(w * 0.5 + 0.02, 0, -0.06), c + Vector3(w * 0.5, 0, -0.088)], [Vector3.BACK, Vector3(0.4, 0, 1), Vector3(1, 0, 0.4), Vector3(1, 0, -0.4), Vector3(0.4, 0, -1)], [0.03, 0.036, 0.036, 0.036, 0.03], 0.014, rim, null, false)
		R.stone(b, c + Vector3(w * 0.5 + 0.026, 0, 0), R.turned(90.0), Vector3(0.05, 0.06, 0.026), q.gem, rim, "drop")
	R.sash(b, Tailor.curve([c + Vector3(0.06, -h * 0.5, 0.0), c + Vector3(0.075, -h * 0.5 - 0.08, 0.01), c + Vector3(0.06, -h * 0.5 - 0.17 - 0.004 * g, 0.0)], 3), Vector3.RIGHT, 0.04, [q.second, q.second], rim, 1.2, Vector3(0, 0, 1))
	if g in [Shaman.STAG, Shaman.ELK, Shaman.RAVEN, Shaman.ORACLE, Shaman.MOONSTAG, Shaman.NAGA] or rank == Regalia.DRAGON:
		for k in 3:
			var turn := R.spun((k - 1) * 30.0)
			R.leaf(b, c + Vector3((k - 1) * 0.09, h * 0.5 - 0.01, 0), turn, 0.13 if k == 1 else 0.1, 0.075, "flame", rim, [q.second, q.gem2 if g == Shaman.NAGA else q.second], 0.0, 0.2, 0.0, 0.0, 3, 0.22, rim)
	elif g in [Shaman.WOLF, Shaman.SPECTRE]:
		for k in 3:
			Weaver.crystal(b, c + Vector3((k - 1) * 0.09, h * 0.5 - 0.02, 0), R.spun((k - 1) * 24.0), 0.06, 0.17 if k == 1 else 0.12, q.gem, false, 6, 0.4)
	elif g == Shaman.MIST:
		for s: float in [-1.0, 1.0]:
			R.scroll(b, c + Vector3(s * 0.09, h * 0.5 + 0.05, 0), FACE, 0.075, 1.35, 0.02, 0.03, GearFinish.pearl(q.pale), null, 180.0, s, true, 12)
	elif g == Shaman.GROVE:
		Shaman._blossom(b, c + Vector3(-w * 0.36, h * 0.5 + 0.0, 0.07), FACE, 0.075, q)
