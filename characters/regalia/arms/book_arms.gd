extends RefCounted
## The priest's book: a gospel in cloth and gold. Corners and a wooden cross, then a rose
## window of stained glass let into the cover, clasps, ribbons, and wings of gold at the
## spine for the great ones.
const Dress := preload("res://characters/regalia/priest_regalia.gd")


static func draw(b: Dictionary, p: Dictionary, rank: int, _cls: String) -> void:
	var q := Dress.dress(p, rank)
	var t: int = q.t
	if rank == Regalia.DRAGON:
		q.metal = p.metal
		q.accent = p.dark
		q.gem = p.gem
		q.glass = [Color("4ae0b0"), Color("ffe9a0"), Color("ff9a5a"), Color("ffe9a0")]
	var metal: Color = q.metal
	var cover: Color = q.accent if t >= 2 else (q.accent as Color).darkened(0.1)
	var w := 0.56 + 0.006 * t
	var h := 0.7 + 0.008 * t
	var deep := 0.15 + 0.003 * t
	var c := Vector3(0, 0.05, 0.03)
	StarGearArt._part(b, MeshKit.box(), Color("fff2d6"), c + Vector3(0.012, 0, 0), Vector3(w - 0.05, h - 0.06, deep))
	for face: float in [1.0, -1.0]:
		var turn := Basis(Vector3.UP, 0.0 if face > 0.0 else PI)
		var at := c + Vector3(0, 0, face * (deep * 0.5 + 0.012))
		_board(b, at, turn, w, h, 0.03, cover)
		# Gilt corners and a border.
		for sx: float in [-1.0, 1.0]:
			for sy: float in [-1.0, 1.0]:
				var tip := at + turn * Vector3(sx * w * 0.5, sy * h * 0.5, 0.018)
				var size := 0.12 + 0.004 * t
				var inward := tip + turn * Vector3(-sx * size * 0.42, -sy * size * 0.42, 0.012)
				Couture.tri(b, tip, tip + turn * Vector3(-sx * size, 0, 0), inward, metal.lightened(0.12), turn.z)
				Couture.tri(b, tip, tip + turn * Vector3(0, -sy * size, 0), inward, metal.darkened(0.06), turn.z)
		if face < 0.0:
			continue
		var heart := at + Vector3(0, 0, 0.02)
		if t < 4:
			Couture.cross(b, heart, turn, 0.13, metal.lightened(0.1), q.gem if t >= 2 else null, 1.3)
		else:
			var r := 0.15 + 0.0045 * t
			var n := 8 if t < 11 else 12
			Couture.window(b, heart, turn, r * 0.45, r, n, q.glass, metal, 0.0, 360.0, 0.0 if t < 9 else 0.035, 0.011)
			Couture.cross(b, heart + Vector3(0, 0, 0.012), turn, r * 0.5, metal.lightened(0.16), q.gem, 1.2)
			if t >= 12:
				for k in 12:
					Couture.ray(b, heart, turn, TAU * k / 12.0, r + 0.045, 0.1 if k % 2 == 0 else 0.06, 0.04, metal.lightened(0.14))
	# The spine, ribbed in gold.
	var spine := c + Vector3(-w * 0.5 - 0.005, 0, 0)
	Couture.loft(b, spine, Basis(Vector3.UP, -PI * 0.5), [Vector3(h * 0.5, deep * 0.62, 0.045), Vector3(-h * 0.5, deep * 0.62, 0.045)], [cover.darkened(0.2)], null, -90.0, 90.0, 0, 0.0, 6)
	for k in 3:
		Couture.loft(b, spine + Vector3(0, (k - 1) * h * 0.3, 0), Basis(Vector3.UP, -PI * 0.5), [Vector3(0.022, deep * 0.64, 0.05), Vector3(0, deep * 0.68, 0.062), Vector3(-0.022, deep * 0.64, 0.05)], [metal.lightened(0.15), metal], null, -90.0, 90.0, 0, 0.0, 6)
	if t >= 5:
		# The clasps.
		for s: float in [-1.0, 1.0]:
			StarGearArt._part(b, MeshKit.box(), metal, c + Vector3(w * 0.5 - 0.01, s * h * 0.2, 0), Vector3(0.05, 0.055, deep + 0.075))
	if t >= 3:
		for k in (1 if t < 10 else 2):
			Tailor.panel(b, c + Vector3(0.06 + 0.09 * k, -h * 0.5 + 0.03, 0.0), Basis(Vector3.BACK, 0.08 - 0.2 * k), 0.17 + 0.006 * t, 0.055, [(q.gem as Color) if k == 1 else metal, (q.gem as Color).lightened(0.2) if k == 1 else metal.lightened(0.2)], null, "straight", 0.03, 0.05, 0.0, 0.0, 0.0, false, 4)
	if t >= 13:
		for s: float in [-1.0, 1.0]:
			Couture.wing(b, spine + Vector3(0.03, h * 0.12, s * (deep * 0.5 + 0.045)), Basis(Vector3.UP, PI) if s > 0.0 else Basis(Vector3.UP, PI), 0.24 + 0.012 * (t - 13), 4, [q.white, (q.white as Color).darkened(0.05)], metal, 62.0, -10.0)


## A bevelled board facing the basis' +z.
static func _board(b: Dictionary, at: Vector3, basis: Basis, w: float, h: float, thick: float, color: Color) -> void:
	var rims := [[1.0, -0.5], [1.0, 0.2], [0.93, 0.5]]
	var pts := []
	var cols := []
	for row in rims:
		var line := []
		var tint := []
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]:
			line.append(at + basis * Vector3(corner.x * w * 0.5 * row[0], corner.y * h * 0.5 * row[0], thick * row[1]))
			tint.append(color.lightened(0.1) if row[1] > 0.3 else color.darkened(0.12))
		pts.append(line)
		cols.append(tint)
	for i in 2:
		Tailor.sheet(b, [pts[i], pts[i + 1]], [cols[i], cols[i + 1]], at - basis.z * 0.1)
	var top: Array = pts[2]
	Tailor.sheet(b, [[top[0], top[1]], [top[3], top[2]]], [[color, color], [color.lightened(0.08), color.lightened(0.08)]], at - basis.z * 10.0)
