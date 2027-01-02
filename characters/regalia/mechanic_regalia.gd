extends RefCounted
## The mechanic's regalia, the grand engineer of a steam empire, a cut of its own at every
## rank. An apprentice in canvas and leather bib (Lv.1-30), the railway foreman in his
## buttoned uniform and kepi (40-60), the engine officer under steel, reactor and smoke
## stacks (70-90), the champion of the works (100); then the locomotive baron (star 50),
## the airship admiral with his propellers (100), the black colossus in his top hat (150),
## the clockwork emperor (200), the orrery-keeper in white and copper (divine), the forge
## furnace (250), the storm aviator (350), the clockwork of heaven in pearl (500) and
## Vishvakarman, the four-armed maker of the gods (Chatur).
## Two things never leave him: goggles on the brow, and a greater engine on one shoulder.
const T := preload("res://characters/regalia/tailor.gd")
const A := preload("res://characters/regalia/atelier.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const D := preload("res://characters/regalia/drake_kit.gd")

const I := Basis.IDENTITY
const MID := Vector3(0, 0, -0.008)
const HIP := Vector3(0, 0, -0.004)
## The band's middle and half axes on the head bone, and its lean.
const BROW := Vector3(-0.004, 0.22, -0.011)
const HEAD := Vector2(0.177, 0.178)
## A ring round the whole head: as near the brow, further out behind.
const RING := Vector2(0.183, 0.194)
const LEAN := Basis(Vector3(1, 0, 0), Vector3(0, 0.98723, -0.15932), Vector3(0, 0.15932, 0.98723))
const DEEP := Vector3(0, 0.00255, 0.0158)
## The shoulder that carries the engine: his right, clear of the hammer on the left.
const ENGINE := -1.0
const TURN := 1.15

## The plain tiers: coat, leather, steel, brass, glow, second cloth.
const PLAIN := [
	[Color("54707e"), Color("9c6230"), Color("8c939a"), Color("b48c50"), Color("ffb860"), Color("d8c8a0")],
	[Color("6e6a3a"), Color("7e4222"), Color("9ca4ac"), Color("c08e3c"), Color("ffa040"), Color("e4d4ac")],
	[Color("2c5488"), Color("7a4626"), Color("aab8c6"), Color("d4a242"), Color("ffb84a"), Color("e8dcc0")],
	[Color("2e6440"), Color("5e3820"), Color("b0b6ba"), Color("dca840"), Color("ffcc60"), Color("f0e2bc")],
	[Color("9a2a18"), Color("33201a"), Color("a8a4a4"), Color("e09c3c"), Color("ff7a20"), Color("f2dcb4")],
	[Color("55308a"), Color("30202a"), Color("bcbccc"), Color("e4ae48"), Color("8ae8ff"), Color("ece0f0")],
	[Color("1e3a78"), Color("6a3a20"), Color("b4c0d4"), Color("e8b040"), Color("7ad8ff"), Color("f0f2f4")],
	[Color("a8541c"), Color("33231e"), Color("e2dccc"), Color("ecb644"), Color("ffd868"), Color("22333a")],
	[Color("701a20"), Color("221a1c"), Color("7c7c88"), Color("f0ae3c"), Color("ff8a30"), Color("e8d8c4")],
	[Color("1c5a62"), Color("2a1a16"), Color("d4dae2"), Color("f4b63c"), Color("ff9428"), Color("f6e8cc")],
]
## The ranks above: coat, second cloth, plate, brass, glow, lining, enamel.
const HOUSES := {
	0: [Color("17583a"), Color("f2e2bc"), Color("3a4a46"), Color("f0b03c"), Color("8affc8"), Color("7a2014"), Color("cc3a1e")],
	1: [Color("173a96"), Color("f2f7ff"), Color("e2ebf6"), Color("c6d3e8"), Color("4ccaff"), Color("0c1c50"), Color("f0b840")],
	2: [Color("86150f"), Color("17151b"), Color("34343e"), Color("f4aa34"), Color("ff7a1e"), Color("2c0806"), Color("c4c6d2")],
	3: [Color("481686"), Color("fff0d6"), Color("2c1256"), Color("f8ba42"), Color("f48aff"), Color("1c0838"), Color("ffe9c4")],
	8: [Color("fff6e6"), Color("b24a1c"), Color("f4e6cc"), Color("e89a56"), Color("ff9a2a"), Color("a43c14"), Color("1f8a80")],
	4: [Color("1b1412"), Color("38190f"), Color("474751"), Color("d8803a"), Color("ffb42c"), Color("ff6414"), Color("ff5a10")],
	5: [Color("1f86d2"), Color("f8fcff"), Color("e6f1fb"), Color("f2d68c"), Color("6afff0"), Color("134a90"), Color("bfe6ff")],
	6: [Color("fcf7ee"), Color("138f70"), Color("fffaf2"), Color("fac24a"), Color("2cf0a8"), Color("d09a3c"), Color("138f70")],
	7: [Color("6a3410"), Color("1c0e07"), Color("0f8a84"), Color("ffc22e"), Color("ffa21e"), Color("8c260a"), Color("fff0cc")],
	9: [Color("0e6a56"), Color("0a3f3a"), Color("1fae88"), Color("f6c24a"), Color("ff5a3a"), Color("0a3f3a"), Color("8af5d2")],
}
## How low the coat's skirts hang at a stage; the ground lies 0.3 under the hips.
const HEMS := [-0.02, -0.04, -0.06, -0.09, -0.1, -0.11, -0.13, -0.145, -0.155, -0.17, -0.155, -0.19, -0.115, -0.25, -0.245, -0.14, 0.0, -0.2, -0.245, -0.215]


static func dress(_p: Dictionary, rank: int) -> Dictionary:
	var plain := rank >= Regalia.PLAIN
	var row: Array = PLAIN[rank - Regalia.PLAIN] if plain else HOUSES[rank]
	var s := A.stage(rank)
	var q := {"s": s, "rank": rank, "steel": GearFinish.metal(row[2]), "metal": GearFinish.metal(row[3]), "gem": row[4]}
	q["hide"] = row[1] if plain else Color("2c1a14")
	q["second"] = row[5] if plain else row[1]
	q["lining"] = (row[0] as Color).darkened(0.5) if plain else row[5]
	q["enamel"] = row[0] if plain else row[6]
	q["coat"] = row[0]
	if s >= 3:
		q["coat"] = GearFinish.satin(row[0])
		q["second"] = GearFinish.satin(q.second)
		q["enamel"] = GearFinish.satin(q.enamel)
	if s >= 9:
		q["coat"] = GearFinish.brocade(row[0])
	match rank:
		Regalia.HEAVEN:
			q["coat"] = GearFinish.pearl(row[0])
			q["steel"] = GearFinish.pearl(row[2])
			q["hide"] = GearFinish.satin(row[1])
		Regalia.CHATUR:
			q["steel"] = GearFinish.satin(row[2])
		Regalia.DRAGON:
			q["steel"] = GearFinish.scale(row[2])
		Regalia.DIVINE:
			q["hide"] = GearFinish.satin(row[1])
			q["steel"] = GearFinish.satin(row[2])
		3:
			q["steel"] = GearFinish.satin(row[2])
	q["edge"] = (q.metal as Color).lightened(0.3)
	q["dark"] = (q.metal as Color).darkened(0.35)
	q["deep"] = (q.coat as Color).darkened(0.22)
	q["shade"] = (q.steel as Color).darkened(0.25)
	q["iron"] = GearFinish.metal(Color("2c2a30") if rank != Regalia.HEAVEN else row[3])
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _pauldron(b, q, side)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


# --- The works: pieces of engine ---------------------------------------------------------------

## A frame whose +y runs along [param d].
static func along(d: Vector3) -> Basis:
	var y := d.normalized()
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))


## A frame whose +y faces out of [param basis]' front, for turning discs.
static func face(basis: Basis) -> Basis:
	return basis * Basis(Vector3.RIGHT, PI * 0.5)


## A smoke stack along [param path] with a flared mouth, fire in it when [param lit] > 0.
static func stack(b: Dictionary, path: Array, r: float, skin: Color, q: Dictionary, lit := 0.0, flare := 1.55) -> void:
	K.tube(b, path, [r], [skin, skin, skin], 7)
	var end: Vector3 = path[-1]
	var B := along(end - (path[-2] as Vector3))
	K.lathe(b, end, B, [[r * 0.6, r * 0.5, q.iron], [r * 1.15, r * flare * 0.86, q.iron], [r * 1.35, r * flare, q.edge], [r * 0.7, r * flare * 1.03, q.metal], [-r * 0.6, r * 1.05, q.metal]], 8)
	if lit > 0.0:
		K.fire(b, end + B.y * r * 0.7, B.y, Vector3(0, 0, 1), lit, r * 2.7, q.gem, 0.1)
		K.fire(b, end + B.y * r * 0.7, B.y, Vector3(1, 0, 0.2), lit * 0.8, r * 2.4, q.gem, -0.1)


## A piston: its cylinder from [param from], the polished rod run out to [param to].
static func piston(b: Dictionary, from: Vector3, to: Vector3, r: float, q: Dictionary, skin: Variant = null) -> void:
	var m := from.lerp(to, 0.56)
	var c: Color = skin if skin is Color else q.steel
	K.tube(b, [from, m, m, to], [r, r, r * 0.5, r * 0.5], [c, c, q.edge, q.edge], 6)
	var B := along(to - from)
	K.lathe(b, m, B, [[r * 0.6, r * 0.5, q.edge], [r * 0.4, r * 1.3, q.metal], [-r * 0.5, r * 1.25, q.metal]], 6)
	K.lathe(b, to, B, [[r * 0.8, 0.0, q.edge], [r * 0.2, r * 0.95, q.metal], [-r * 0.7, r * 0.5, q.metal]], 6)
	

## A propeller of [param n] blades, turning about the basis' +z.
static func propeller(b: Dictionary, at: Vector3, basis: Basis, r: float, n: int, ramp: Array, q: Dictionary, wide := 0.42, turn := 0.0) -> void:
	for k in n:
		var a := TAU * k / n + turn
		var d := basis * Vector3(sin(a), cos(a), 0)
		var x := basis * Vector3(cos(a), -sin(a), 0)
		K.blade(b, at + d * r * 0.1, d, basis.z + x * 0.38, r * 0.92, r * wide, ramp, q.metal, {"shape": "tongue", "rows": 4, "ridge": 0.1, "edge": 0.0045})
	K.lathe(b, at, face(basis), [[r * 0.26, 0.0, q.gem if q.s >= 10 else q.edge], [r * 0.18, r * 0.13, q.edge], [r * 0.06, r * 0.21, q.metal], [-r * 0.06, r * 0.21, q.metal]], 8)


## A clock's face: ring, field, hour marks and two hands.
static func dial(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, field: Color, marks := 8) -> void:
	var t := r * 0.12
	K.lathe(b, at, face(basis), [[t * 0.5, 0.0, field.lightened(0.05)], [t * 0.4, r * 0.8, field], [t * 0.4, r * 0.81, q.metal], [t, r * 0.9, q.edge], [t * 0.6, r, q.metal], [-t * 0.6, r, q.dark], [-t * 0.6, 0.0, q.dark]], 14)
	var ink: Color = q.dark if field.get_luminance() > 0.45 else q.edge
	for k in marks:
		var a := TAU * k / marks
		var d := basis * Vector3(sin(a), cos(a), 0)
		K.blade(b, at + d * r * 0.76 + basis.z * t * 0.6, -d, basis.z, r * (0.22 if k % 3 == 0 else 0.13), r * (0.09 if k % 3 == 0 else 0.05), [ink], null, {"shape": "sword", "rows": 3, "ridge": 0.1})
	for h: Array in [[-0.95, 0.46, 0.13], [0.55, 0.64, 0.1]]:
		K.blade(b, at + basis.z * t * 0.8, basis * Vector3(sin(h[0]), cos(h[0]), 0), basis.z, r * float(h[1]), r * float(h[2]), [ink], null, {"shape": "spear", "rows": 3, "ridge": 0.15})
	

## A furnace's mouth: an iron ring, the fire within, a grille of [param bars].
static func furnace(b: Dictionary, at: Vector3, basis: Basis, r: float, q: Dictionary, bars := 3) -> void:
	var F := face(basis)
	A.ball(b, at, basis, Vector3(r * 0.82, r * 0.82, r * 0.24), [(q.gem as Color).lightened(0.35), q.gem, (q.gem as Color).lerp(Color("ff4a0a"), 0.7)], true, 10, 4)
	K.lathe(b, at, F, [[r * 0.2, r * 0.76, q.iron], [r * 0.4, r * 0.88, q.metal], [r * 0.26, r * 1.06, q.metal], [-r * 0.2, r * 1.12, q.steel]], 12)
	for k in bars:
		var x := (k - (bars - 1) * 0.5) * r * 1.3 / bars
		var y := sqrt(maxf(0.0, 0.7 - pow(x / r, 2.0))) * r
		K.tube(b, [at + basis * Vector3(x, y, r * 0.3), at + basis * Vector3(x, 0, r * 0.42), at + basis * Vector3(x, -y, r * 0.3)], [r * 0.075], [q.steel], 5)


## A wall of square cog teeth standing on the band, [param n] of them over the span.
static func _teeth(b: Dictionary, at: Vector3, r: Vector2, span: float, n: int, low: float, tall: float, out: float, ramp: Array, lining: Color, rim: Color, peak := 0.5) -> void:
	K.standing(b, at, LEAN, r, -span, span, 6, out, func(d: float) -> float:
		var u := (d + span) / (span * 2.0) * n
		var tooth := clampf((0.5 - absf(fposmod(u, 1.0) - 0.5) - 0.15) * 9.0, 0.0, 1.0)
		var top := tall * (1.0 - peak + peak * pow(maxf(0.0, cos(deg_to_rad(d * 80.0 / span))), 1.4))
		return low + (top - low) * tooth, ramp, lining, rim, 0.006, n * 5, 1)


# --- The body -----------------------------------------------------------------------------------

## The body's outline, [param lift] over the skin.
static func _rows(lift: float) -> Array:
	return [Vector3(0.09, 0.078 + lift, 0.07 + lift), Vector3(0.056, 0.123 + lift, 0.097 + lift), Vector3(0.0, 0.135 + lift, 0.111 + lift), Vector3(-0.06, 0.131 + lift, 0.111 + lift), Vector3(-0.1, 0.13 + lift, 0.105 + lift), Vector3(-0.165, 0.12 + lift, 0.094 + lift), Vector3(-0.22, 0.112 + lift, 0.088 + lift)]


## A spot on the body [param deg] round from the front at a height, [param lift] off it.
static func _on(y: float, deg: float, lift := 0.0) -> Vector3:
	var a := deg_to_rad(deg)
	var r := Vector2(0.133, 0.111) if y < 0.02 else Vector2(lerpf(0.135, 0.123, (y - 0.0) / 0.056), lerpf(0.111, 0.097, y / 0.056))
	return MID + Vector3(sin(a) * (r.x + lift), y, cos(a) * (r.y + lift))


static func _chest(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	if s < 3:
		_chest_apprentice(b, q)
		return
	var trim := [[0.007, q.metal]] if s < 9 else [[0.0065, q.metal], [0.011, q.second], [0.004, q.metal]]
	var gap := 13.0 if s < 6 else 33.0
	match int(q.rank):
		2, 4: gap = 60.0
		3, 8: gap = 27.0
		6, 7: gap = 40.0
	# What the coat opens on: a waistcoat, or a cuirass of plate.
	var plate: bool = s >= 6 and not (q.rank in [1, 3, 8])
	var under := [q.steel, q.steel, q.shade] if plate else [q.second, q.second]
	K.coat(b, MID, I, _rows(-0.003), -gap - 12.0, gap + 12.0, under, [], {"n": 8, "sides": false})
	K.coat(b, MID, I, _rows(0.003), gap, 360.0 - gap, [(q.coat as Color).lightened(0.08), q.coat, q.coat, q.deep], trim, {"n": 13})
	_back(b, q)
	match int(q.rank):
		0: _chest_baron(b, q)
		1: _chest_admiral(b, q)
		2: _chest_colossus(b, q)
		3: _chest_emperor(b, q)
		8: _chest_orrery(b, q)
		4: _chest_furnace(b, q)
		5: _chest_aviator(b, q)
		6: _chest_heaven(b, q)
		7: _chest_maker(b, q)
		_: _chest_plain(b, q)
	_boiler(b, q)


## The back of the coat, cut wide over the shoulder blades for whatever hood, blouse, straps or
## bedroll is worn under it.
static func _back(b: Dictionary, q: Dictionary) -> void:
	K.coat(b, MID, I, [Vector3(0.13, 0.096, 0.094), Vector3(0.116, 0.146, 0.122), Vector3(0.09, 0.164, 0.135), Vector3(0.045, 0.178, 0.142), Vector3(-0.012, 0.168, 0.137), Vector3(-0.05, 0.154, 0.13), Vector3(-0.08, 0.141, 0.119), Vector3(-0.112, 0.134, 0.109), Vector3(-0.165, 0.124, 0.098), Vector3(-0.22, 0.116, 0.092)], 98.0, 262.0, [(q.coat as Color).lightened(0.08), q.coat, q.coat, q.coat, q.deep], [], {"n": 8, "sides": false})


## Canvas shirt, leather bib, braces and a pocket of pencils.
static func _chest_apprentice(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	K.coat(b, MID, I, _rows(0.0), 0.0, 360.0, [(q.coat as Color).lightened(0.08), q.coat, q.deep], [], {"n": 16, "sides": false})
	_back(b, q)
	var bib := [Vector3(0.036, 0.13, 0.108), Vector3(-0.03, 0.137, 0.116), Vector3(-0.09, 0.138, 0.118), Vector3(-0.16, 0.135, 0.115)]
	K.coat(b, MID, I, bib, -38, 38, [(q.hide as Color).lightened(0.12), q.hide], [[0.007, (q.hide as Color).darkened(0.35) if s < 1 else q.metal]], {"n": 6})
	for x: float in [-1.0, 1.0]:
		K.sash(b, T.curve([_on(0.03, x * 27.0, 0.006), Vector3(x * 0.072, 0.07, 0.085), Vector3(x * 0.07, 0.11, 0.03), Vector3(x * 0.068, 0.137, -0.045), Vector3(x * 0.066, 0.129, -0.104), Vector3(x * 0.062, 0.088, -0.146), Vector3(x * 0.055, 0.03, -0.151), Vector3(x * 0.04, -0.07, -0.138)], 2), 0.024, 0.022, [q.hide], (q.hide as Color).darkened(0.3), null, 0.003)
		K.stone(b, _on(0.026, x * 27.0, 0.012), Basis(Vector3.UP, x * 0.45), Vector3(0.013, 0.013, 0.007), q.metal, q.metal, "round", 0.5)
	# A pocket and what sticks out of it.
	K.coat(b, MID, I, [Vector3(-0.05, 0.142, 0.124), Vector3(-0.1, 0.143, 0.125)], -20, 20, [(q.hide as Color).lightened(0.2)], [[0.005, (q.hide as Color).darkened(0.3)]], {"n": 3})
	for k in 2 + s:
		K.blade(b, _on(-0.062, -14.0 + 11.0 * k, 0.008), Vector3(0.12 * (k - 1), 1, 0.05), Vector3(0, 0, 1), 0.05 - 0.007 * (k % 2), 0.013, [[q.metal, q.steel, q.second, q.metal][k]], null, {"shape": "sword", "rows": 3, "ridge": 0.4})
	if s >= 2:
		# A neckerchief.
		K.standing(b, Vector3(0, 0.066, -0.01), I, Vector2(0.09, 0.08), 18, 342, 30, 0.3, func(_d: float) -> float: return 0.03, [q.second], q.second, q.metal, 0.004, 14, 1)
		K.blade(b, Vector3(0, 0.066, 0.092), Vector3(0, -1, 0.2), Vector3(0, 0.2, 1), 0.055, 0.046, [q.second, q.second], q.metal, {"shape": "petal", "rows": 4, "ridge": 0.2})


## Two rows of buttons down a coat's front.
static func _buttons(b: Dictionary, q: Dictionary, deg: float, n: int, top := 0.036, foot := -0.1, size := 0.011) -> void:
	for x: float in [-1.0, 1.0]:
		for k in n:
			var y := lerpf(top, foot, float(k) / maxi(n - 1, 1))
			var at := _on(y, x * lerpf(deg, deg * 0.74, float(k) / maxi(n - 1, 1)), 0.004)
			K.lathe(b, at, face(Basis(Vector3.UP, x * deg_to_rad(deg))), [[size * 0.6, 0.0, q.edge], [size * 0.5, size * 0.6, q.edge], [0.0, size, q.metal]], 6)


## Broad lapels turned back from the neck to the belt.
static func _lapels(b: Dictionary, q: Dictionary, cloth: Color, wide: float, foot := -0.08) -> void:
	for x: float in [-1.0, 1.0]:
		K.sash(b, T.curve([Vector3(x * 0.082, 0.092, 0.05), _on(0.045, x * 34.0, 0.012), _on(-0.01, x * 28.0, 0.014), _on(foot, x * 13.0, 0.012)], 2), wide, wide * 0.3, [cloth, cloth], q.metal, null, 0.0055)


## The high collar behind the neck, cut in square teeth or plain.
static func _collar(b: Dictionary, q: Dictionary, tall: float, from := 56.0, teeth := 0, lean := 20.0) -> void:
	K.standing(b, Vector3(0, 0.07, -0.012), I, Vector2(0.094, 0.082), from, 360.0 - from, lean, 0.32, func(d: float) -> float:
		var ear := exp(-pow((absf(d - 180.0) - 86.0) / 36.0, 2.0))
		var high := tall * (0.62 + 0.38 * ear)
		if teeth == 0:
			return high
		var u := (d - from) / (360.0 - from * 2.0) * teeth
		return high * (0.68 + 0.32 * clampf((0.5 - absf(fposmod(u, 1.0) - 0.5) - 0.15) * 9.0, 0.0, 1.0)), [q.coat, q.coat] if q.rank != 4 else [q.steel, q.steel], q.lining if q.s >= 10 else q.second, q.metal, 0.0065, 16 if teeth == 0 else teeth * 5, 1)


## The reactor on the breast: a cog, its heart alight, pipes run over the shoulders.
static func _reactor(b: Dictionary, q: Dictionary, r: float, pipes := true, teeth := 9) -> void:
	var c := Vector3(0, -0.008, 0.13)
	A.gear(b, c, Basis(Vector3.RIGHT, -0.06), r, 0.018, teeth, q.metal, q.iron, null)
	K.lathe(b, c + Vector3(0, 0, 0.008), face(I), [[r * 0.3, r * 0.42, q.edge], [r * 0.28, r * 0.56, q.metal], [0.0, r * 0.62, q.metal]], 10)
	A.ball(b, c + Vector3(0, 0, 0.01), I, Vector3(r * 0.42, r * 0.42, r * 0.34), [(q.gem as Color).lightened(0.4), q.gem], true, 8, 4)
	if pipes:
		for x: float in [-1.0, 1.0]:
			K.tube(b, T.curve([c + Vector3(x * r * 0.8, r * 0.4, -0.002), _on(0.034, x * 32.0, 0.018), Vector3(x * 0.088, 0.1, 0.03), Vector3(x * 0.07, 0.07, -0.106)], 2), [0.0115], [q.metal, q.dark, q.metal], 6)


static func _chest_plain(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	if s < 6:
		_buttons(b, q, 27.0, 4)
		_collar(b, q, 0.052, 34.0)
		if s >= 4:
			_lapels(b, q, q.second, 0.05, 0.0)
		if s == 5:
			K.chain(b, T.curve([_on(0.0, 27.0, 0.012), _on(-0.045, 10.0, 0.016), _on(-0.02, -27.0, 0.012)], 3), 0.0055, q.metal)
			_reactor(b, q, 0.03, false, 8)
		return
	_lapels(b, q, q.second, 0.052 + 0.003 * (s - 6))
	_collar(b, q, 0.07 + 0.012 * (s - 6), 52.0, 0 if s < 9 else 9)
	_reactor(b, q, 0.042 + 0.003 * (s - 6), s >= 7)


## The tank on the back that feeds it all, low enough for wings to pass.
## His drawings, rolled and tucked in the back of the belt (over the bedroll some carry there).
static func _drawings(b: Dictionary, q: Dictionary) -> void:
	var from := Vector3(-0.03, 0.124, -0.15)
	var to := Vector3(-0.158, 0.128, -0.052)
	var up := (to - from).normalized()
	var out := Vector3.UP.cross(up).normalized()
	var half := from.distance_to(to) * 0.5
	var roll: Color = q.second if q.s >= 3 else (q.hide as Color).lightened(0.1)
	K.lathe(b, (from + to) * 0.5, Basis(out, up, out.cross(up)), [[half, 0.0, roll.darkened(0.3)], [half, 0.031, roll], [0.03, 0.033, roll], [0.03, 0.036, q.metal], [0.014, 0.036, q.metal], [0.014, 0.033, roll], [-half, 0.031, roll], [-half, 0.0, roll.darkened(0.3)]], 10)


static func _boiler(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	if s < 5 or q.rank in [3, 8]:
		return
	var at := Vector3(0, 0.0, -0.146)
	var R := 0.034 + 0.0006 * s
	var lie := Basis(Vector3.BACK, PI * 0.5)
	var hull: Color = q.steel if q.rank != 7 else q.enamel
	K.lathe(b, at, lie, [[0.094, 0.0, q.metal], [0.084, R * 0.8, q.metal], [0.066, R, q.metal], [0.066, R - 0.002, hull], [0.0, R + 0.001, hull], [-0.066, R - 0.002, hull], [-0.066, R, q.metal], [-0.084, R * 0.8, q.metal], [-0.094, 0.0, q.metal]], 9)
	if s >= 7:
		A.gear(b, at + Vector3(0, 0, -R + 0.002), Basis(Vector3.UP, PI), 0.042, 0.016, 8, q.metal, q.iron, q.gem)


# (the houses)

## The nose of a locomotive on the breast: smokebox door, bolts and the great lamp.
static func _chest_baron(b: Dictionary, q: Dictionary) -> void:
	_lapels(b, q, q.second, 0.066)
	_collar(b, q, 0.105, 52.0)
	var c := Vector3(0, -0.012, 0.128)
	K.lathe(b, c, face(I), [[0.02, 0.0, q.enamel], [0.018, 0.042, q.enamel], [0.018, 0.043, q.metal], [0.026, 0.052, q.edge], [0.018, 0.062, q.metal], [-0.012, 0.066, q.steel]], 14)
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		K.blade(b, c + Vector3(sin(a), cos(a), 0) * 0.012 + Vector3(0, 0, 0.022), Vector3(sin(a), cos(a), 0), Vector3(0, 0, 1), 0.032, 0.012, [q.metal, q.edge], null, {"shape": "sword", "rows": 3, "ridge": 0.4})
	K.lathe(b, c + Vector3(0, 0, 0.02), face(I), [[0.016, 0.016, q.edge], [0.018, 0.021, q.metal], [0.0, 0.025, q.metal]], 10)
	A.ball(b, c + Vector3(0, 0, 0.028), I, Vector3(0.017, 0.017, 0.014), [(q.gem as Color).lightened(0.5), q.gem], true, 8, 4)
	_buttons(b, q, 46.0, 3, 0.03, -0.1, 0.013)


## White frogging across navy, a propeller for a badge.
static func _chest_admiral(b: Dictionary, q: Dictionary) -> void:
	_lapels(b, q, q.second, 0.072)
	_collar(b, q, 0.14, 50.0, 0, 22.0)
	for k in 3:
		var y := -0.022 - 0.036 * k
		K.sash(b, [_on(y + 0.012, -44.0, 0.01), _on(y, -22.0, 0.012), _on(y - 0.005, 0.0, 0.013), _on(y, 22.0, 0.012), _on(y + 0.012, 44.0, 0.01)], 0.017, 0.017, [q.enamel], q.metal, null, 0.004)
	_buttons(b, q, 45.0, 3, -0.01, -0.082, 0.014)
	propeller(b, Vector3(0, 0.0, 0.142), I, 0.052, 4, [q.second, q.second], q, 0.5, PI * 0.25)
	K.chain(b, T.curve([Vector3(-0.1, 0.07, 0.05), _on(0.0, -40.0, 0.024), _on(-0.03, -16.0, 0.024), Vector3(0, 0.0, 0.14)], 3), 0.0065, q.enamel)


## Black iron, two pistons braced over it, a gauge under full pressure.
static func _chest_colossus(b: Dictionary, q: Dictionary) -> void:
	_collar(b, q, 0.15, 58.0, 9, 24.0)
	var c := Vector3(0, -0.01, 0.13)
	for x: float in [-1.0, 1.0]:
		piston(b, _on(0.052, x * 42.0, 0.012), _on(-0.02, x * 12.0, 0.016), 0.0165, q, q.enamel)
		piston(b, _on(-0.105, x * 44.0, 0.01), _on(-0.04, x * 13.0, 0.014), 0.0145, q, q.enamel)
		K.sash(b, T.curve([Vector3(x * 0.092, 0.092, 0.04), _on(0.03, x * 56.0, 0.012), _on(-0.05, x * 58.0, 0.012), _on(-0.12, x * 56.0, 0.01)], 2), 0.03, 0.026, [q.second], q.metal, null, 0.006)
	A.gear(b, c, I, 0.062, 0.02, 11, q.metal, q.iron, null)
	dial(b, c + Vector3(0, 0, 0.016), I, 0.036, q, Color("f4ead0"), 6)


## An ivory stock, the hours on his breast, chains from lapel to lapel.
static func _chest_emperor(b: Dictionary, q: Dictionary) -> void:
	_lapels(b, q, (q.coat as Color).lightened(0.1), 0.074)
	_collar(b, q, 0.17, 54.0, 7, 20.0)
	for k in 3:
		K.blade(b, Vector3(0, 0.072 - 0.022 * k, 0.09 + 0.013 * k), Vector3(0, -1, 0.3), Vector3(0, 0.2, 1), 0.056, 0.066 - 0.008 * k, [q.second, q.second], q.metal, {"shape": "petal", "rows": 4, "ridge": 0.2, "edge": 0.004})
	dial(b, Vector3(0, -0.034, 0.132), I, 0.05, q, Color("fff4dc"))
	for x: float in [-1.0, 1.0]:
		for k in 2:
			K.chain(b, T.curve([_on(0.02 - 0.03 * k, x * 42.0, 0.016), _on(-0.03 - 0.03 * k, x * 30.0, 0.018), Vector3(x * 0.036, -0.034 - 0.012 * k, 0.138)], 3), 0.0055, q.metal)
		K.blade(b, Vector3(x * 0.034, -0.05, 0.13), Vector3(x * 0.8, -0.9, -0.1), Vector3(x * 0.2, 0, 1), 0.056, 0.026, [q.metal, q.edge], null, {"shape": "flame", "rows": 4, "bend": Vector3(0, 0.3, 0), "ridge": 0.24})


## White over copper, a capelet, and the sun of the orrery on its rings.
static func _chest_orrery(b: Dictionary, q: Dictionary) -> void:
	K.coat(b, Vector3(0, 0, -0.01), I, [Vector3(0.09, 0.09, 0.08), Vector3(0.062, 0.146, 0.122), Vector3(0.03, 0.17, 0.14), Vector3(0.0, 0.178, 0.148)], 30, 330, [q.coat, q.coat], [[0.006, q.metal], [0.015, q.hide], [0.005, q.metal]], {"n": 14, "lining": q.lining, "hem": func(j: float) -> float: return 0.03 * exp(-pow((j - 0.5) / 0.2, 2.0))})
	_collar(b, q, 0.12, 48.0, 0, 16.0)
	var c := Vector3(0, -0.03, 0.136)
	H.arc(b, c, Basis(Vector3.UP, 0.35), 0.05, 0.009, 0.004, 0, 360, q.metal, 16)
	H.arc(b, c, Basis(Vector3.BACK, 0.6) * Basis(Vector3.RIGHT, 0.7), 0.041, 0.008, 0.004, 0, 360, q.enamel, 14)
	K.badge(b, c, I, 0.038, [q.metal, q.edge], q.gem, 3, "round")
	for k in 3:
		var a := deg_to_rad([30.0, 150.0, 265.0][k])
		K.stone(b, c + Vector3(sin(a), cos(a), 0.05) * 0.05, I, Vector3.ONE * 0.011, [q.enamel, q.gem, q.metal][k], q.metal, "round")


## The furnace door in his breast, molten seams running from it.
static func _chest_furnace(b: Dictionary, q: Dictionary) -> void:
	_collar(b, q, 0.15, 60.0, 7, 24.0)
	var c := Vector3(0, -0.018, 0.122)
	for x: float in [-1.0, 1.0]:
		for k in 3:
			var y: float = [0.03, -0.03, -0.085][k]
			K.sash(b, [Vector3(x * 0.03, lerpf(c.y, y, 0.4), 0.121), _on(y + 0.006, x * 26.0, 0.002), _on(y + [0.022, 0.0, -0.014][k], x * 52.0, 0.002)], 0.014, 0.004, [q.enamel], q.gem, null, 0.0035)
		# Iron slabs over the collarbones.
		K.blade(b, Vector3(x * 0.03, 0.05, 0.098), Vector3(x, 0.16, -0.22), Vector3(x * 0.25, 0.75, 1), 0.106, 0.06, [q.steel, q.steel], q.metal, {"shape": "tongue", "rows": 4, "ridge": 0.2})
	furnace(b, c, I, 0.056, q, 3)
	for k in 5:
		var a := deg_to_rad(-76.0 + 38.0 * k)
		K.blade(b, c + Vector3(sin(a), cos(a), 0) * 0.056, Vector3(sin(a), cos(a), 0.0), Vector3(0, 0, 1), 0.03, 0.03, [q.steel, q.metal], null, {"shape": "tongue", "rows": 3, "ridge": 0.2})


## Fleece at the neck and the aviator's long scarf streaming behind.
static func _chest_aviator(b: Dictionary, q: Dictionary) -> void:
	_lapels(b, q, q.second, 0.07)
	var white := GearFinish.feather(Color("ffffff"))
	var ring := []
	for k in 13:
		var a := TAU * k / 12.0
		ring.append(Vector3(sin(a) * 0.108, 0.074 + 0.016 * -cos(a), cos(a) * 0.094 - 0.012))
	K.tube(b, ring, [0.034, 0.029], [white, q.enamel, white, q.enamel, white], 7)
	for x: float in [-1.0, 1.0]:
		K.sash(b, T.curve([Vector3(x * 0.07, 0.078, -0.104), Vector3(x * 0.16, 0.07, -0.17), Vector3(x * 0.24, -0.02, -0.17), Vector3(x * 0.32, -0.06, -0.22), Vector3(x * 0.4, -0.18, -0.2)], 3), 0.066, 0.1, [q.second, q.second, q.coat], q.metal, Vector3(x * 0.5, 0.1, -1), 0.006, 0.05)
	_reactor(b, q, 0.05, false, 10)
	D.bolt(b, Vector3(0, -0.085, 0.128), I, 0.045, q.metal, q.gem)
	_buttons(b, q, 46.0, 3, 0.02, -0.1, 0.013)


## The clock of heaven: pearl, a golden dial over a heart of jade.
static func _chest_heaven(b: Dictionary, q: Dictionary) -> void:
	_lapels(b, q, q.second, 0.066)
	_collar(b, q, 0.16, 52.0, 9, 20.0)
	var c := Vector3(0, -0.014, 0.13)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		K.blade(b, c + Vector3(sin(a), cos(a), 0) * 0.036, Vector3(sin(a), cos(a), -0.16 * absf(sin(a))), Vector3(sin(a) * 0.2, 0, 1), 0.055 if k % 2 == 0 else 0.044, 0.03, [q.metal, q.edge], null, {"shape": "spear", "rows": 3, "ridge": 0.26})
	dial(b, c + Vector3(0, 0, 0.008), I, 0.048, q, Color(1, 1, 1, (q.coat as Color).a))
	for x: float in [-1.0, 1.0]:
		K.scroll(b, c + Vector3(x * 0.05, -0.066, -0.004), Vector3(x, 0.1, -0.35).normalized(), Vector3(0, 1, 0), 0.022, 1.2, 0.0085, [q.metal, q.edge], 10, 5, 0.03)


## Turquoise enamel under gold scrolls, a sun-cog; the harness of two more arms.
static func _chest_maker(b: Dictionary, q: Dictionary) -> void:
	_collar(b, q, 0.12, 60.0, 9, 24.0)
	var c := Vector3(0, -0.012, 0.13)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		K.blade(b, c + Vector3(sin(a), cos(a), 0) * 0.04, Vector3(sin(a), cos(a), -0.2 * absf(sin(a))), Vector3(sin(a) * 0.2, 0, 1), 0.05, 0.03, [q.metal, q.edge], null, {"shape": "flame", "rows": 3, "bend": Vector3(cos(a), -sin(a), 0) * 0.3, "ridge": 0.24})
	for x: float in [-1.0, 1.0]:
		K.scroll(b, _on(0.03, x * 26.0, 0.008), Vector3(x, 0.4, -0.35).normalized(), Vector3(-x * 0.4, 1, 0).normalized(), 0.022, 1.2, 0.0085, [q.metal, q.edge], 9, 4, 0.03)
	_reactor(b, q, 0.05, false, 10)
	for x: float in [-1.0, 1.0]:
		_maker_arm(b, q, x)


## One of the maker's own arms of brass, risen behind the shoulder with a tool in its claw:
## the smith's sledge at his right, the great compasses at his left.
static func _maker_arm(b: Dictionary, q: Dictionary, x: float) -> void:
	# (Held well out and leaning away: the head turns and rocks in every blow, and neither tool
	# may brush the hair.)
	var root := Vector3(x * 0.085, 0.03, -0.142)
	var elbow := Vector3(x * 0.29, 0.03, -0.18)
	var wrist := Vector3(x * 0.375, 0.185, -0.13)
	var up := Vector3(x * 0.34, 1, -0.06).normalized()
	K.tube(b, [root, root.lerp(elbow, 0.5) + Vector3(0, 0.012, -0.012), elbow], [0.025, 0.029, 0.022], [q.steel, q.steel, q.steel], 7)
	piston(b, root + Vector3(0, -0.034, 0), elbow + Vector3(-x * 0.03, -0.026, 0), 0.012, q, q.metal)
	A.gear(b, elbow, Basis(Vector3.UP, x * 0.5), 0.042, 0.036, 7, q.metal, q.iron, q.gem)
	K.lathe(b, elbow.lerp(wrist, 0.5), along(wrist - elbow), [[0.082, 0.018, q.metal], [0.072, 0.03, q.edge], [0.058, 0.026, q.metal], [0.058, 0.025, q.steel], [-0.02, 0.031, q.steel], [-0.06, 0.021, q.steel]], 7)
	var B := along(wrist - elbow) * Basis(Vector3.UP, 0.6)
	for k in 3:
		var a := TAU * k / 3.0
		var d := B * Vector3(sin(a), 0, cos(a))
		K.tube(b, [wrist + d * 0.012, wrist + B.y * 0.024 + d * 0.032, wrist + B.y * 0.054 + d * 0.022], [0.011, 0.01, 0.0], [q.metal, q.edge, q.edge], 5)
	var grip := wrist + B.y * 0.036
	if x < 0.0:
		K.tube(b, [grip - up * 0.075, grip + up * 0.12], [0.011], [q.hide], 6)
		var h := grip + up * 0.13
		K.lathe(b, h, along(up) * Basis(Vector3.BACK, PI * 0.5), [[0.076, 0.0, q.metal], [0.072, 0.036, q.edge], [0.05, 0.036, q.metal], [0.05, 0.028, q.steel], [-0.05, 0.028, q.steel], [-0.05, 0.036, q.metal], [-0.072, 0.036, q.edge], [-0.076, 0.0, q.metal]], 7)
		K.stone(b, h + Vector3(0, 0, 0.028), I, Vector3(0.015, 0.015, 0.009), q.gem, q.metal, "round")
	else:
		var top := grip + up * 0.15
		for y: float in [-1.0, 1.0]:
			K.blade(b, top, -up + up.cross(Vector3.BACK) * y * 0.34, Vector3(0, 0, 1), 0.21, 0.03, [q.metal, q.metal, q.edge], null, {"shape": "sword", "rows": 4, "ridge": 0.3})
		K.lathe(b, top, face(I), [[0.018, 0.0, q.gem], [0.016, 0.014, q.edge], [0.0, 0.026, q.metal], [-0.014, 0.024, q.metal]], 10)
		H.arc(b, grip + up * 0.05, Basis(Vector3.BACK, -x * 0.33), 0.066, 0.012, 0.006, 118, 242, q.edge, 8)


# --- The waist and the skirts --------------------------------------------------------------------

## The half axes of the coat's skirts at a height, [param lift] over the breeches.
static func _at(y: float, lift: float) -> Vector3:
	var u := 0.1 - y
	var out := 0.42 * minf(u, 0.05) + 0.32 * clampf(u - 0.05, 0.0, 0.12) + 0.16 * maxf(0.0, u - 0.17)
	return Vector3(y, 0.139 + out + lift, 0.113 + out + lift)


## A panel hanging round [param deg], [param half] degrees each way, down to [param foot].
static func _fall(b: Dictionary, q: Dictionary, deg: float, half: float, foot: float, lift: float, field: Color, border: Array, point := 0.0, kick := 0.0) -> void:
	K.coat(b, HIP, I, [_at(0.092, lift), _at(0.045, lift + kick * 0.3), _at(lerpf(0.045, foot, 0.5), lift + kick), _at(foot, lift + 0.01 + kick * 1.3)], deg - half, deg + half, [field.lightened(0.05), field, field.darkened(0.12)], border, {"n": 4 if half > 12.0 else 2, "lining": q.lining, "hem": func(j: float) -> float: return point * pow(1.0 - absf(j * 2.0 - 1.0), 1.2)})


static func _border(q: Dictionary, two: Color) -> Array:
	return [[0.0065, q.metal], [0.016, two], [0.0045, q.metal]] if q.s >= 6 else [[0.007, q.metal]]


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var foot: float = HEMS[s]
	var rank: int = q.rank
	# The greatcoat's skirts, open before and slit behind.
	var from := 50.0 if s < 10 else 40.0
	if rank == 4:
		from = 62.0
	var trim := [[0.008, (q.hide as Color).darkened(0.1)]] if s < 3 else _border(q, q.second if rank != 8 else q.hide)
	# (The long robe hangs clear of the heels behind.)
	var heel := 0.056 if rank == 8 else 0.0
	for x: float in [-1.0, 1.0]:
		var a := from if x > 0.0 else 178.5
		K.coat(b, HIP, I, [_at(0.1, 0.0), _at(0.045, 0.0), _at(lerpf(0.045, foot, 0.5), 0.004) + Vector3(0, 0, heel * 0.62), _at(foot, 0.012) + Vector3(0, 0, heel)], a, a + 178.5 - from + 3.0, [(q.coat as Color).lightened(0.06), q.coat, q.coat, q.deep], trim, {"n": 9 if s < 10 else 11, "folds": 2.5, "deep": 0.004 + 0.0006 * s, "lining": q.lining})
	# The apron of the forge.
	var long := lerpf(-0.07, foot, 0.55) if s < 10 else foot * 0.86
	var apron: Color = q.hide if s < 10 else (q.second if rank != 7 else q.steel)
	if rank in [2, 4]:
		apron = GearFinish.satin(HOUSES[rank][1])
	_fall(b, q, 0.0, 21.0, long, 0.01, apron, [[0.007, q.metal if s >= 1 else (q.hide as Color).darkened(0.3)]] if s < 9 else [[0.0065, q.metal], [0.013, q.coat], [0.0045, q.metal]], 0.012 if s < 6 else 0.036, 0.026)
	if s >= 6:
		A.gear(b, Vector3(0, lerpf(0.045, long, 0.52), _at(lerpf(0.045, long, 0.52), 0.05).z + HIP.z), Basis(Vector3.RIGHT, -0.3), 0.031, 0.01, 8, q.metal, q.coat if rank != 6 else q.second, null)
	match rank:
		0: _hips_plates(b, q, [q.steel, q.shade], 3, 0.105, 0.1, "tongue")
		1: _hips_plates(b, q, [q.second, q.steel], 4, 0.15, 0.082, "feather")
		2:
			_hips_plates(b, q, [q.steel, q.steel], 4, 0.125, 0.115, "tongue")
			_hips_plates(b, q, [q.second, q.second], 4, 0.075, 0.1, "tongue", 0.013)
			for x: float in [-1.0, 1.0]:
				A.gear(b, Vector3(x * 0.168, 0.05, 0.03), Basis(Vector3.UP, x * 1.35), 0.058, 0.022, 9, q.metal, q.iron, q.gem)
				K.chain(b, T.curve([Vector3(x * 0.05, 0.085, 0.135), Vector3(x * 0.1, 0.01, 0.17), Vector3(x * 0.165, 0.04, 0.06)], 3), 0.0075, q.enamel)
		3:
			_hips_plates(b, q, [q.steel, q.steel], 3, 0.12, 0.09, "petal")
			for x: float in [-1.0, 1.0]:
				_fall(b, q, x * 34.0, 10.0, foot + 0.05, 0.014, q.second, [[0.006, q.metal]], 0.03)
		4:
			for x: float in [-1.0, 1.0]:
				for k in 3:
					# Fire between the plates.
					var a := deg_to_rad(44.0 + 34.0 * k)
					K.fire(b, Vector3(x * sin(a) * 0.155, 0.07, cos(a) * 0.13), Vector3(x * sin(a) * 0.75, -1, cos(a) * 0.75), Vector3(x * sin(a), 0.4, cos(a)), 0.18, 0.07, q.enamel)
			_hips_plates(b, q, [q.steel, q.steel], 4, 0.135, 0.098, "tongue", 0.008)
		5:
			_hips_plates(b, q, [q.second, q.steel], 3, 0.125, 0.1, "petal")
			for x: float in [-1.0, 1.0]:
				K.sash(b, T.curve([Vector3(x * 0.13, 0.08, -0.05), Vector3(x * 0.2, 0.0, -0.09), Vector3(x * 0.25, -0.1, -0.07), Vector3(x * 0.33, -0.2, -0.11)], 3), 0.05, 0.085, [q.second, q.enamel], q.metal, Vector3(x, 0.1, -0.4), 0.0055, 0.05)
		6:
			var white := Color(1, 1, 1, (q.coat as Color).a)
			_hips_plates(b, q, [q.coat, white], 4, 0.14, 0.1, "petal")
			_hips_plates(b, q, [q.second, q.second], 4, 0.085, 0.076, "petal", 0.012)
		7:
			_hips_plates(b, q, [q.steel, q.steel], 4, 0.14, 0.1, "petal")
			_hips_plates(b, q, [q.enamel, q.enamel], 4, 0.08, 0.074, "petal", 0.012)
		8:
			for x: float in [-1.0, 1.0]:
				_fall(b, q, x * 33.0, 9.0, foot + 0.03, 0.013, q.hide, [[0.006, q.metal]], 0.03)
		_:
			if s >= 6:
				_hips_plates(b, q, [q.steel, q.shade], 2 if s < 8 else 3, 0.085 + 0.006 * (s - 6), 0.096, "tongue")
	_girdle(b, q)
	_tools(b, q)
	_drawings(b, q)


## Plates hung round the hips, open where the apron falls.
static func _hips_plates(b: Dictionary, q: Dictionary, ramp: Array, n: int, long: float, wide: float, shape: String, lift := 0.0) -> void:
	for x: float in [-1.0, 1.0]:
		for k in range(n - 1, -1, -1):
			var a := deg_to_rad(38.0 + (102.0 if n > 2 else 44.0) * float(k) / maxi(n - 1, 1))
			var out := Vector3(x * sin(a), 0, cos(a))
			K.blade(b, Vector3(x * sin(a) * (0.153 + lift), 0.09, cos(a) * (0.127 + lift) - 0.004), out * 0.52 - Vector3.UP, out + Vector3.UP * 0.5, long, wide, ramp, q.metal, {"shape": shape, "rows": 4 if n < 4 else 3, "ridge": 0.12, "bend": out * 0.05, "edge": 0.0065})


static func _girdle(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var r := Vector2(0.143, 0.116)
	if s < 6:
		var leather: Color = q.hide
		H.shell(b, HIP, I, [Vector4(0.122, r.x, r.y, 0), Vector4(0.114, r.x + 0.01, r.y + 0.01, 0), Vector4(0.07, r.x + 0.013, r.y + 0.013, 0), Vector4(0.062, r.x, r.y, 0)], [leather.darkened(0.2), leather.lightened(0.14), leather, leather.darkened(0.25)], -180, 180, 14)
	else:
		var field: Color = q.hide if q.rank != 7 else q.enamel
		H.shell(b, HIP, I, [Vector4(0.128, r.x - 0.002, r.y - 0.002, 0), Vector4(0.12, r.x + 0.013, r.y + 0.013, 0), Vector4(0.111, r.x + 0.007, r.y + 0.007, 0), Vector4(0.111, r.x + 0.006, r.y + 0.006, 0), Vector4(0.076, r.x + 0.009, r.y + 0.009, 0), Vector4(0.076, r.x + 0.01, r.y + 0.01, 0), Vector4(0.068, r.x + 0.017, r.y + 0.017, 0), Vector4(0.06, r.x, r.y, 0)],
			[q.metal, q.edge, q.metal, field, field, q.metal, q.edge, q.metal], -180, 180, 14)
	var at := Vector3(0, 0.094, 0.13)
	if s < 3:
		K.stone(b, at, I, Vector3(0.027, 0.022, 0.01), q.metal, q.metal, "square", 0.5)
		return
	A.gear(b, at, I, 0.032 + 0.0013 * s, 0.02, 8, q.metal, q.iron, q.gem if s >= 5 else null)


## What hangs at the belt: pouches, a spanner, a rolled plan.
static func _tools(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var leather: Color = Color("8a5228") if s >= 10 and not (q.rank in [6, 8]) else (q.hide as Color).lightened(0.14)
	for x: float in [-1.0, 1.0]:
		if s == 0 and x > 0.0:
			continue
		var out := Basis(Vector3.UP, x * 1.42)
		var bag := Vector3(x * 0.166, 0.064, 0.016)
		K.lathe(b, bag, Basis(Vector3.UP, x * 1.42) * Basis.from_scale(Vector3(1.0, 1.0, 0.72)), [[0.032, 0.0, leather.lightened(0.12)], [0.028, 0.034, leather.lightened(0.12)], [-0.004, 0.041, leather], [-0.034, 0.034, leather.darkened(0.15)], [-0.042, 0.0, leather.darkened(0.3)]], 8)
		K.blade(b, bag + out * Vector3(0, 0.03, 0.012), out * Vector3(0, -1, 0.36), out * Vector3(0, 0.4, 1), 0.05, 0.07, [leather.lightened(0.22), leather.lightened(0.1)], q.metal, {"shape": "tongue", "rows": 3, "ridge": 0.1, "edge": 0.0045})
	if s >= 2 and s < 10:
		# The spanner at his left hip.
		var at := Vector3(0.115, 0.074, 0.112)
		var B := Basis(Vector3.UP, 0.75) * Basis(Vector3.BACK, 0.32)
		K.tube(b, [at + B * Vector3(0, 0.02, 0), at + B * Vector3(0, -0.085, 0)], [0.0095], [q.steel, q.steel], 6)
		H.arc(b, at + B * Vector3(0, 0.038, 0), B, 0.018, 0.014, 0.008, 40, 320, q.steel, 8)
		H.arc(b, at + B * Vector3(0, -0.1, 0), B, 0.014, 0.012, 0.007, 0, 360, q.steel, 8)
	if s >= 1 and s < 6:
		var c := Vector3(-0.09, 0.05, 0.125)
		K.tube(b, [c + Vector3(-0.03, 0.05, 0.0), c + Vector3(0.022, -0.04, 0.02)], [0.0145], [Color("efe2c0"), Color("e0cda0")], 7)
		A.band(b, c + Vector3(-0.004, 0.005, 0.01), along(Vector3(-0.05, 0.09, -0.02)), Vector2(0.0155, 0.0155), 0.013, Color("b8321e"), 7, 0.002)


# --- The shoulders ----------------------------------------------------------------------------------

static func _out(side: float, tilt: float) -> Basis:
	return Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, tilt)


## Facing the world from the shoulder: [param yaw] outward, [param tilt] up.
static func _show(side: float, yaw: float, tilt: float) -> Basis:
	return Basis(Vector3.UP, side * yaw) * Basis(Vector3.RIGHT, tilt)


## A cap of plate over the shoulder, [param lower] lames peering out from under it.
static func _cap(b: Dictionary, q: Dictionary, side: float, k: float, over: Array, under: Array, lower := 1, bolts := true) -> void:
	for i in range(lower, 0, -1):
		H.dome(b, Vector3(side * 0.018, -0.032, 0) * i, _out(side, -0.36), Vector3(0.078, 0.072, 0.078) * k * (1.0 - 0.05 * i), 108, 46, -6, under, q.metal, 5.0, 0.16, 11, 2, 0.17, 0.0)
	H.dome(b, Vector3(side * 0.004, 0.0, 0), _out(side, -0.46), Vector3(0.076, 0.071, 0.076) * k, 112, 88, 4, over, q.metal, 4.0, 0.1, 12, 3, 0.16, 0.0)
	if bolts:
		for i in 3:
			var a := deg_to_rad(-52.0 + 52.0 * i)
			var d := _out(side, -0.46) * Vector3(sin(a) * 0.93, 0.36, cos(a) * 0.93)
			K.lathe(b, Vector3(side * 0.004, 0, 0) + d * 0.077 * k, along(d), [[0.01, 0.0, q.edge], [0.007, 0.008, q.edge], [0.0, 0.0105, q.metal]], 6)


## A cuff of leather or brass on the upper arm.
static func _armlet(b: Dictionary, q: Dictionary, side: float) -> void:
	var B := Basis(Vector3(0.866, 0.5 * side, 0), Vector3(-0.5 * side, 0.866, 0), Vector3.BACK)
	var at := Vector3(side * 0.041, -0.078, 0.004)
	A.band(b, at, B, Vector2(0.05, 0.053), 0.034, q.hide if q.rank != 7 else q.enamel, 11, 0.006)
	A.band(b, at + B.y * 0.02, B, Vector2(0.052, 0.055), 0.011, q.metal, 11, 0.006)


## (With both hands on the haft his upper arms are turned inward by TURN: what stands on a
## shoulder is drawn as the world should see it, then turned back by as much.)
static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var own := StarGearArt._builder()
	own["motif"] = b.get("motif", "mechanic")
	_shoulder(b, own, q, side)
	H.add(b, own, Transform3D(Basis(Vector3.UP, side * TURN), Vector3.ZERO))


static func _shoulder(b: Dictionary, e: Dictionary, q: Dictionary, side: float) -> void:
	var s: int = q.s
	var engine := side == ENGINE
	var plate := [(q.steel as Color).lightened(0.1), q.steel, q.shade]
	var gold := [q.edge, q.metal, (q.metal as Color).darkened(0.16)]
	var cloth := [(q.coat as Color).lightened(0.08), q.coat, q.deep]
	if q.rank != 8:
		_armlet(b, q, side)
	match int(q.rank):
		0:
			_cap(b, q, side, 1.4, cloth, [q.second, q.second], 2)
			if engine:
				_locomotive(e, q, side)
			else:
				A.gear(e, Vector3(side * 0.06, 0.056, 0.048), _show(side, 0.6, -0.55), 0.054, 0.024, 9, q.metal, q.iron, q.gem)
				piston(e, Vector3(side * 0.02, 0.086, -0.045), Vector3(side * 0.13, 0.03, -0.045), 0.016, q)
		1:
			for k in 4:
				# Fins of polished steel, swept up and back.
				var u := k / 3.0
				var a := deg_to_rad(lerpf(66.0, 0.0, u))
				K.blade(e, Vector3(side * (0.02 + 0.035 * u), 0.054 - 0.03 * u, -0.045 + 0.012 * k), Vector3(side * cos(a), sin(a), -0.34), Vector3(side * 0.3, 0.3, 1), 0.25 * (1.0 - 0.32 * u), 0.085, [q.second, q.steel, q.coat], q.metal, {"rows": 5, "bend": Vector3(-side * 0.08, 0.16, 0), "ridge": 0.12, "edge": 0.0055})
			_cap(b, q, side, 1.38, cloth, [q.steel, q.shade], 2)
			var B := _show(side, 0.5, -0.3)
			var c := Vector3(side * 0.088, 0.046, 0.058)
			if engine:
				# The nacelle and its turning screw.
				K.lathe(e, c, face(B), [[0.03, 0.062, q.iron], [0.036, 0.082, q.edge], [0.02, 0.09, q.metal], [0.012, 0.086, q.coat], [-0.04, 0.066, q.coat], [-0.06, 0.03, q.metal]], 14)
				A.ball(e, c + B.z * 0.008, B, Vector3(0.066, 0.066, 0.014), [q.gem, q.gem], true, 8, 3)
				propeller(e, c + B.z * 0.024, B, 0.074, 5, [q.second, q.second], q, 0.5, 0.2)
			else:
				K.badge(e, c + B.z * 0.018, B, 0.055, [q.enamel, q.enamel], q.gem, 3, "round")
		2:
			_cap(b, q, side, 1.52, plate, [q.coat, q.coat], 2)
			if engine:
				# The great wheel, two rams driving it.
				A.gear(e, Vector3(side * 0.125, 0.105, -0.055), _show(side, 0.3, 0.0), 0.128, 0.034, 12, q.metal, q.iron, q.gem)
				piston(e, Vector3(side * 0.165, -0.045, 0.02), Vector3(side * 0.175, 0.125, -0.024), 0.02, q, q.enamel)
				piston(e, Vector3(side * 0.05, -0.02, 0.085), Vector3(side * 0.085, 0.125, -0.024), 0.018, q, q.enamel)
				A.gear(e, Vector3(side * 0.112, 0.0, 0.085), _show(side, 0.4, -0.2), 0.054, 0.024, 8, q.enamel, q.iron, null)
			else:
				for k in 3:
					# A comb of black iron.
					var a := deg_to_rad(72.0 - 32.0 * k)
					K.blade(e, Vector3(side * (0.03 + 0.03 * k), 0.07 - 0.02 * k, -0.02), Vector3(side * cos(a), sin(a), -0.1), Vector3(side * 0.3, 0.2, 1), 0.13 - 0.02 * k, 0.09, [q.steel, q.shade], q.metal, {"shape": "tongue", "rows": 4, "ridge": 0.2, "edge": 0.007})
		3:
			_cap(b, q, side, 1.42, plate, [q.second, q.second], 2, false)
			for k in 3:
				# Spires of the palace, the midmost tallest.
				var u: float = [-1.0, 1.0, 0.0][k]
				var tall: float = [0.15, 0.13, 0.22][k]
				if not engine:
					tall *= 0.8
				var foot := Vector3(side * (0.085 + 0.034 * u), 0.058 - 0.018 * u, -0.02 + 0.012 * absf(u))
				var B := Basis(Vector3.BACK, -side * (0.16 + 0.2 * u))
				K.lathe(e, foot, B, [[tall, 0.0, q.edge], [tall * 0.62, 0.011, q.metal], [tall * 0.58, 0.026, q.edge], [tall * 0.52, 0.02, q.metal], [tall * 0.52, 0.0195, q.coat], [tall * 0.2, 0.023, q.coat], [tall * 0.2, 0.024, q.metal], [tall * 0.12, 0.036, q.edge], [-0.02, 0.028, q.metal]], 8)
			if engine:
				dial(e, Vector3(side * 0.08, 0.026, 0.075), _show(side, 0.45, -0.35), 0.058, q, Color("fff4dc"))
			else:
				A.gear(e, Vector3(side * 0.08, 0.026, 0.07), _show(side, 0.45, -0.35), 0.05, 0.02, 10, q.metal, q.coat, q.gem)
		8:
			K.sleeve(b, side, 0.058, 0.096, 0.15, [q.coat, q.coat], [[0.0065, q.metal], [0.022, q.hide], [0.005, q.metal]], q.lining)
			_cap(b, q, side, 1.3, gold, [q.hide, q.hide], 1, false)
			# Planets on their rings, more of them over the greater shoulder.
			var c := Vector3(side * 0.112, 0.078, 0.0)
			H.arc(e, c, Basis(Vector3.BACK, -side * 0.35) * Basis(Vector3.RIGHT, PI * 0.42), 0.096 if engine else 0.08, 0.013, 0.006, 0, 360, q.metal, 20)
			H.arc(e, c, Basis(Vector3.BACK, side * 0.5) * Basis(Vector3.RIGHT, PI * 0.6), 0.076 if engine else 0.06, 0.011, 0.005, 0, 360, q.enamel, 18)
			A.ball(e, c, I, Vector3.ONE * (0.036 if engine else 0.03), [(q.gem as Color).lightened(0.4), q.gem], true, 10, 6)
			for k in 2:
				A.ball(e, c + Basis(Vector3.BACK, -side * 0.35) * Vector3([0.8, -0.55][k], 0, [0.6, 0.83][k]) * (0.096 if engine else 0.08), I, Vector3.ONE * (0.021 - 0.005 * k), [q.enamel if k == 0 else q.edge], false, 7, 5)
		4:
			_cap(b, q, side, 1.56, plate, plate, 2)
			furnace(e, Vector3(side * 0.08, 0.018, 0.092), _show(side, 0.4, -0.25), 0.052 if engine else 0.04, q, 3)
			var n := 3 if engine else 1
			for k in n:
				# Chimneys at full draught.
				var root := Vector3(side * (0.04 + 0.042 * k), 0.052 - 0.018 * k, -0.025)
				var tall := (0.17 - 0.032 * k) if engine else 0.115
				K.lathe(e, root + Vector3(side * 0.003, tall * 0.2, -0.004), Basis(Vector3.BACK, -side * 0.1), [[0.012, 0.024, q.metal], [0.006, 0.036, q.edge], [-0.016, 0.034, q.metal]], 8)
				stack(e, [root, root + Vector3(side * 0.012, tall * 0.5, -0.012), root + Vector3(side * 0.036, tall, -0.022)], 0.025 - 0.002 * k, q.steel, q, 0.17 - 0.03 * k)
		5:
			_cap(b, q, side, 1.38, cloth, [q.second, q.second], 2, false)
			var B := _show(side, 0.4, -0.3)
			propeller(e, Vector3(side * 0.13, 0.085, 0.02), B, 0.135 if engine else 0.1, 3, [q.second, q.steel, q.coat], q, 0.36, 0.0)
			for k in 2:
				var r: float = [0.05, 0.036][k]
				var a := deg_to_rad([38.0, -10.0][k])
				K.scroll(e, Vector3(side * (0.07 + 0.02 * k), 0.0 - 0.02 * k, -0.03 + 0.045 * k), Vector3(side * cos(a), sin(a), 0.1).normalized(), Vector3(-side * sin(a), cos(a), 0).normalized(), r, 1.25, r * 0.36, [q.metal, q.second, q.edge], 12, 6, r)
			K.crystal(e, Vector3(side * 0.06, 0.05, -0.05), Vector3(side * 0.35, 1, -0.3), 0.21 if engine else 0.15, 0.056, q.gem, 0.4, 5)
		6:
			var white := Color(1, 1, 1, (q.coat as Color).a)
			for k in 3:
				# Pearl vanes rising from the shoulder.
				var a := deg_to_rad(66.0 - 28.0 * k)
				K.blade(e, Vector3(side * (0.03 + 0.026 * k), 0.06 - 0.024 * k, -0.045 + 0.018 * k), Vector3(side * cos(a), sin(a), -0.2), Vector3(side * 0.34, 0.28, 1), 0.27 - 0.045 * k, 0.092, [q.coat, white], q.metal, {"shape": "petal", "rows": 5, "bend": Vector3(-side * 0.18, 0.3, 0), "ridge": 0.12, "edge": 0.006})
			_cap(b, q, side, 1.42, [white, q.coat, q.coat], [q.second, q.second], 2, false)
			var B := _show(side, 0.45, -0.35)
			var c := Vector3(side * 0.08, 0.032, 0.078)
			if engine:
				A.gear(e, c, B, 0.074, 0.02, 12, q.metal, q.second, null)
				dial(e, c + B.z * 0.014, B, 0.05, q, white)
			else:
				A.gear(e, c, B, 0.056, 0.022, 10, q.metal, q.second, q.gem)
		7:
			_cap(b, q, side, 1.46, plate, [q.enamel, q.enamel], 2, false)
			# A half sun of brass standing over the shoulder.
			var B := _show(side, 0.35, -0.12)
			var c := Vector3(side * 0.1, 0.046, 0.045)
			for k in 7:
				var a := side * deg_to_rad(-14.0 + 24.0 * k)
				K.blade(e, c + B * Vector3(sin(a), cos(a), -0.1) * 0.05, B * Vector3(sin(a), cos(a), -0.06), B * Vector3(0, 0, 1), (0.13 if k % 2 == 0 else 0.095) * (1.1 if engine else 0.95), 0.05, [q.metal, q.edge] if k % 2 == 0 else [q.steel, q.steel], null if k % 2 == 0 else q.metal, {"shape": "flame", "rows": 4, "bend": B * Vector3(cos(a), -sin(a), 0) * side * 0.25, "ridge": 0.2, "edge": 0.005})
			A.gear(e, c, B, 0.074 if engine else 0.064, 0.026, 11, q.metal, q.enamel, q.gem)
			if engine:
				stack(e, [Vector3(side * 0.12, 0.0, -0.05), Vector3(side * 0.15, 0.06, -0.06), Vector3(side * 0.16, 0.12, -0.06)], 0.018, q.metal, q, 0.1)
		_:
			_pauldron_plain(b, e, q, side, plate, cloth, engine)


static func _pauldron_plain(b: Dictionary, e: Dictionary, q: Dictionary, side: float, plate: Array, cloth: Array, engine: bool) -> void:
	var s: int = q.s
	if s < 3:
		# A cap of stitched leather, on the working arm a second one.
		H.dome(b, Vector3(side * 0.004, 0.0, 0), _out(side, -0.5), Vector3(0.082, 0.074, 0.082) * (1.1 if engine and s >= 1 else 0.98), 100, 88, 10, [(q.hide as Color).lightened(0.16), q.hide], (q.hide as Color).darkened(0.35) if s < 1 else q.metal, 6.0, 0.1, 10, 2, 0.16)
		if s >= 2 and engine:
			A.gear(e, Vector3(side * 0.05, 0.052, 0.042), _show(side, 0.6, -0.6), 0.034, 0.018, 8, q.metal, q.iron, null)
		return
	if s < 6:
		_cap(b, q, side, 1.2 + 0.03 * (s - 3), cloth if not engine else plate, [q.second, q.second], 1, s >= 4)
		if engine:
			A.gear(e, Vector3(side * 0.055, 0.052, 0.052), _show(side, 0.6, -0.5), 0.042 + 0.004 * (s - 3), 0.022, 9, q.metal, q.iron, q.gem if s == 5 else null)
			if s >= 4:
				piston(e, Vector3(side * 0.02, 0.078, -0.045), Vector3(side * 0.115, 0.02, -0.04), 0.014, q)
		return
	_cap(b, q, side, 1.3 + 0.025 * (s - 6), plate, cloth, 1 if s < 8 else 2)
	if engine:
		A.gear(e, Vector3(side * 0.07, 0.048, 0.06), _show(side, 0.5, -0.45), 0.058 + 0.004 * (s - 6), 0.026, 10, q.metal, q.iron, q.gem)
		for k in 1 if s < 8 else 2:
			var root := Vector3(side * (0.06 + 0.044 * k), 0.056 - 0.018 * k, -0.04)
			var tall := 0.09 + 0.013 * (s - 6) - 0.024 * k
			stack(e, [root, root + Vector3(side * 0.012, tall * 0.5, -0.012), root + Vector3(side * 0.034, tall, -0.016)], 0.0185, q.dark, q, 0.0 if s < 7 else 0.09 + 0.012 * (s - 7))
	else:
		A.gear(e, Vector3(side * 0.06, 0.046, 0.058), _show(side, 0.5, -0.45), 0.036, 0.018, 8, q.metal, q.iron, null)
		if s >= 8:
			piston(e, Vector3(side * 0.02, 0.084, -0.045), Vector3(side * 0.13, 0.028, -0.045), 0.0155, q)


## The baron's engine: the drive wheel and rod on his arm, the funnel over his shoulder.
static func _locomotive(b: Dictionary, q: Dictionary, side: float) -> void:
	var B := _show(side, 0.45, -0.16)
	var c := Vector3(side * 0.105, 0.012, 0.075)
	H.arc(b, c, B, 0.082, 0.02, 0.012, 0, 360, q.metal, 18)
	H.arc(b, c, B, 0.066, 0.014, 0.008, 0, 360, q.enamel, 16)
	for k in 8:
		var a := TAU * k / 8.0
		K.blade(b, c + B * Vector3(sin(a), cos(a), 0) * 0.014, B * Vector3(sin(a), cos(a), 0), B.z, 0.054, 0.012, [q.enamel], null, {"shape": "tongue", "rows": 3, "ridge": 0.4})
	A.ball(b, c + B.z * 0.006, B, Vector3(0.024, 0.024, 0.02), [q.edge, q.metal], false, 8, 5)
	piston(b, c + B * Vector3(-0.09, -0.052, 0.022), c + B * Vector3(0.036, -0.03, 0.022), 0.0145, q)
	var root := Vector3(side * 0.098, 0.055, -0.04)
	K.lathe(b, root, Basis(Vector3.BACK, -side * 0.14), [[0.13, 0.03, q.iron], [0.165, 0.052, q.edge], [0.152, 0.058, q.metal], [0.12, 0.05, q.enamel], [0.09, 0.026, q.enamel], [0.09, 0.03, q.metal], [0.076, 0.03, q.metal], [0.076, 0.024, q.steel], [0.012, 0.025, q.steel], [-0.02, 0.05, q.metal]], 12)


# --- The head -----------------------------------------------------------------------------------------

## The goggles pushed up on the brow, [param lens] the radius of their glass.
static func _goggles(b: Dictionary, q: Dictionary, lens: float, up := 0.006, out := 0.0) -> void:
	for x: float in [-1.0, 1.0]:
		var B := LEAN * Basis(Vector3.UP, x * 0.27) * Basis(Vector3.RIGHT, -0.12)
		var c := BROW + LEAN * Vector3(x * (lens + 0.012), up, HEAD.y + 0.006 + out)
		K.lathe(b, c, face(B), [[0.024, lens * 0.7, q.iron], [0.036, lens * 0.84, q.edge], [0.032, lens * 1.06, q.metal], [0.016, lens * 1.1, q.metal], [-0.02, lens * 0.98, q.hide]], 10)
		K.stone(b, c + B.z * 0.022, B, Vector3(lens * 0.76, lens * 0.76, 0.014), q.gem, null, "round")
	K.tube(b, [BROW + LEAN * Vector3(-0.014, up, HEAD.y + 0.024 + out), BROW + LEAN * Vector3(0.014, up, HEAD.y + 0.024 + out)], [0.009], [q.metal], 6)


## The crown of a cap, deep enough behind for a head of curls.
static func _crown(c: Color) -> Array:
	return [[0.148, 0.0, c], [0.142, 0.085, c], [0.118, 0.14, c], [0.08, 0.174, c], [0.024, 0.199, c]]


static func _band(b: Dictionary, q: Dictionary, field: Color, fat := 0.007) -> void:
	# (Deep behind: it holds every head of hair, the curls too.)
	var back := -0.009
	var r := RING + Vector2(fat + 0.006, fat - back)
	H.shell(b, BROW - DEEP, LEAN, [Vector4(0.03, r.x, r.y, back), Vector4(0.024, r.x + 0.013, r.y + 0.013, back), Vector4(0.015, r.x + 0.007, r.y + 0.007, back), Vector4(0.015, r.x + 0.006, r.y + 0.006, back), Vector4(-0.013, r.x + 0.006, r.y + 0.006, back), Vector4(-0.013, r.x + 0.007, r.y + 0.007, back), Vector4(-0.021, r.x + 0.013, r.y + 0.013, back), Vector4(-0.027, r.x, r.y, back)],
		[q.metal, q.edge, q.metal, field, field, q.metal, q.edge, q.metal], -180, 180, 18)


## The cups over the ears: a cog each side, vanes swept up behind it.
static func _cups(b: Dictionary, q: Dictionary, r: float, vanes: int, long: float, ramp := [], shape := "") -> void:
	for x: float in [-1.0, 1.0]:
		var c := BROW + LEAN * Vector3(x * (HEAD.x + 0.016), 0.0, 0.004)
		for k in range(vanes - 1, -1, -1):
			K.blade(b, c + Vector3(-x * 0.003 * k, 0.0, -0.012 * k), Vector3(x * (0.3 + 0.2 * k), 0.95 - 0.3 * k, -0.36 - 0.24 * k), Vector3(x * 0.8, 0.1, 0.62), long * (1.0 - 0.15 * k), 0.066, ramp if not ramp.is_empty() else [q.steel, q.steel], q.metal, {"shape": shape, "rows": 5, "bend": Vector3(-x * 0.06, 0.1, -0.16), "ridge": 0.14, "edge": 0.0055})
		A.gear(b, c, Basis(Vector3.UP, x * PI * 0.5), r, 0.026, 8, q.metal, q.iron, q.gem if q.s >= 7 else null)


static func _helm(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	match int(q.rank):
		0:
			_band(b, q, q.second)
			# The stationmaster's kepi, the engine's headlamp over its peak.
			K.lathe(b, BROW - DEEP * 1.3, LEAN, [[0.142, 0.0, q.coat], [0.146, 0.132, q.coat], [0.146, 0.134, q.metal], [0.138, 0.149, q.edge], [0.126, 0.144, q.metal], [0.126, 0.143, q.coat], [0.075, 0.178, q.coat], [0.024, 0.199, q.coat]], 18)
			var c := BROW + LEAN * Vector3(0, 0.1, 0.172)
			for k in 7:
				var a := deg_to_rad(-84.0 + 28.0 * k)
				K.blade(b, c + LEAN * Vector3(sin(a) * 0.028, cos(a) * 0.028, -0.006), LEAN * Vector3(sin(a), cos(a), 0), LEAN * Vector3(0, 0, 1), 0.105 - 0.028 * absf(k - 3) / 3.0, 0.04, [q.metal, q.edge], null, {"shape": "sword", "rows": 4, "ridge": 0.26})
			K.lathe(b, c, face(LEAN), [[0.022, 0.026, q.iron], [0.034, 0.034, q.edge], [0.02, 0.043, q.metal], [-0.02, 0.04, q.enamel]], 12)
			A.ball(b, c + LEAN * Vector3(0, 0, 0.02), LEAN, Vector3(0.028, 0.028, 0.018), [(q.gem as Color).lightened(0.6), q.gem], true, 9, 4)
			_cups(b, q, 0.046, 1, 0.17, [q.enamel, q.enamel], "sword")
			_goggles(b, q, 0.041)
		1:
			_band(b, q, q.coat)
			K.lathe(b, BROW - DEEP * 1.3, LEAN, _crown(q.coat), 16)
			for x: float in [-1.0, 0.0, 1.0]:
				# Ribs of silver over the leather.
				K.sash(b, T.curve([BROW + LEAN * Vector3(x * 0.1, 0.03, 0.166), BROW + LEAN * Vector3(x * 0.076, 0.124, 0.116), BROW + LEAN * Vector3(x * 0.06, 0.162, 0.02), BROW + LEAN * Vector3(x * 0.06, 0.158, -0.09), BROW + LEAN * Vector3(x * 0.066, 0.124, -0.156), BROW + LEAN * Vector3(x * 0.072, 0.084, -0.192), BROW + LEAN * Vector3(x * 0.08, 0.034, -0.216)], 2), 0.026, 0.02, [q.steel], q.metal, Vector3(x * 0.3, 1, 0.1), 0.006)
			for x: float in [-1.0, 1.0]:
				var c := BROW + LEAN * Vector3(x * (HEAD.x + 0.012), 0.012, 0.01)
				for k in range(4, -1, -1):
					# The admiral's wings.
					var a := deg_to_rad(74.0 - 17.0 * k)
					K.blade(b, c + Vector3(-x * 0.002 * k, 0.0, -0.01 * k), Vector3(x * cos(a), sin(a) + 0.1, -0.34), Vector3(x * 0.5, 0.0, 0.85), 0.27 - 0.028 * k, 0.07, [q.steel, q.second, q.second], q.metal, {"rows": 5, "bend": Vector3(-x * 0.06, 0.2, 0), "ridge": 0.12, "edge": 0.0055})
				A.gear(b, c + Vector3(x * 0.012, 0, 0), Basis(Vector3.UP, x * PI * 0.42), 0.04, 0.024, 8, q.enamel, q.coat, q.gem)
			propeller(b, BROW + LEAN * Vector3(0, 0.1, 0.156), LEAN * Basis(Vector3.RIGHT, -0.25), 0.092, 3, [q.enamel, q.enamel], q, 0.4, 0.0)
			_goggles(b, q, 0.041)
		2:
			_top_hat(b, q)
		3:
			_band(b, q, q.coat)
			_teeth(b, BROW - DEEP + LEAN * Vector3(0, 0.022, 0), RING, 150, 11, 0.055, 0.15, 0.08, [q.metal, q.metal], q.lining, q.edge)
			for k in 5:
				var a := deg_to_rad((k - 2) * 27.3)
				K.stone(b, BROW + LEAN * Vector3(sin(a) * (HEAD.x + 0.012), 0.075, cos(a) * (HEAD.y + 0.012)), LEAN * Basis(Vector3.UP, a), Vector3(0.014, 0.026, 0.01), q.coat if k % 2 == 1 else q.gem, q.edge, "drop")
			# The hours behind his head, two spires for its towers.
			var c := BROW + LEAN * Vector3(0, 0.235, -0.07)
			dial(b, c, LEAN, 0.14, q, Color("fff2d6"), 12)
			K.lathe(b, c, face(LEAN * Basis(Vector3.UP, PI)), [[0.032, 0.0, q.gem], [0.024, 0.026, q.gem], [0.022, 0.034, q.edge], [0.012, 0.044, q.metal], [0.012, 0.05, q.coat], [0.012, 0.104, q.coat], [0.02, 0.112, q.edge], [0.012, 0.136, q.metal]], 14)
			for x: float in [-1.0, 1.0]:
				K.lathe(b, BROW + LEAN * Vector3(x * 0.168, 0.05, -0.05), LEAN * Basis(Vector3.BACK, -x * 0.13), [[0.33, 0.0, q.edge], [0.21, 0.014, q.metal], [0.2, 0.032, q.edge], [0.185, 0.026, q.metal], [0.185, 0.025, q.coat], [0.07, 0.029, q.coat], [0.07, 0.03, q.metal], [0.055, 0.042, q.edge], [0.0, 0.034, q.metal]], 8)
			_cups(b, q, 0.044, 0, 0.0)
			_goggles(b, q, 0.041)
		8:
			_orrery(b, q)
		4:
			_furnace_crown(b, q)
		5:
			_band(b, q, q.second)
			K.lathe(b, BROW - DEEP * 1.3, LEAN, _crown(q.coat), 16)
			var c := BROW + LEAN * Vector3(0, 0.205, -0.075)
			propeller(b, c, LEAN, 0.205, 8, [q.second, q.steel, q.enamel], q, 0.24, PI / 8.0)
			H.arc(b, c, LEAN, 0.118, 0.018, 0.008, 0, 360, q.metal, 22)
			K.crystal(b, BROW + LEAN * Vector3(0, 0.055, 0.17), LEAN * Vector3(0, 1, 0.02), 0.2, 0.062, q.gem, 0.38, 6)
			for x: float in [-1.0, 1.0]:
				K.scroll(b, BROW + LEAN * Vector3(x * 0.05, 0.05, 0.166), LEAN * Vector3(x, 0.15, -0.35).normalized(), LEAN * Vector3(0, 1, 0), 0.034, 1.25, 0.0125, [q.metal, q.second, q.edge], 12, 6, 0.03)
				K.scroll(b, BROW + LEAN * Vector3(x * 0.128, 0.045, 0.115), LEAN * Vector3(x * 0.62, 0.15, -0.8).normalized(), LEAN * Vector3(0, 1, 0), 0.026, 1.2, 0.0105, [q.metal, q.second, q.edge], 10, 5, 0.03)
			_cups(b, q, 0.046, 3, 0.25, [q.second, q.second, q.enamel])
			_goggles(b, q, 0.042)
		6:
			_heaven_crown(b, q)
		7:
			_maker_crown(b, q)
		_:
			_helm_plain(b, q)


static func _helm_plain(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	if s < 3:
		var strap: Color = q.hide
		H.shell(b, BROW - DEEP, LEAN, [Vector4(0.018, RING.x + 0.012, RING.y + 0.009, -0.009), Vector4(0.012, RING.x + 0.021, RING.y + 0.018, -0.009), Vector4(-0.012, RING.x + 0.021, RING.y + 0.018, -0.009), Vector4(-0.018, RING.x + 0.012, RING.y + 0.009, -0.009)], [strap.darkened(0.2), strap.lightened(0.12), strap, strap.darkened(0.25)], -180, 180, 18)
		if s >= 1:
			# A soft leather cap, seamed.
			K.lathe(b, BROW - DEEP * 1.3, LEAN, [[0.15, 0.0, strap.lightened(0.1)], [0.145, 0.078, strap.lightened(0.1)], [0.12, 0.143, strap.lightened(0.05)], [0.078, 0.182, strap], [0.036, 0.199, strap], [0.01, 0.2, strap.darkened(0.2)]], 14)
			K.stone(b, BROW + LEAN * Vector3(0, 0.15, 0.0), LEAN * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.018, 0.018, 0.012), q.metal, q.metal, "round", 0.5)
		if s >= 2:
			_cups(b, q, 0.032, 0, 0.0)
		_goggles(b, q, 0.036 + 0.001 * s)
		return
	if s < 6:
		# The foreman's kepi, its badge a cog.
		_band(b, q, q.second if s >= 4 else q.hide)
		K.lathe(b, BROW - DEEP * 1.3, LEAN, [[0.118, 0.0, q.coat], [0.122, 0.132, q.coat], [0.122, 0.134, q.metal], [0.112, 0.147, q.edge], [0.104, 0.142, q.metal], [0.104, 0.148, q.coat], [0.075, 0.178, q.coat], [0.024, 0.199, q.coat]], 16)
		A.gear(b, BROW + LEAN * Vector3(0, 0.092, 0.166), LEAN, 0.04 + 0.003 * (s - 3), 0.02, 9, q.metal, q.iron, q.gem if s >= 4 else null)
		_cups(b, q, 0.036, 0 if s < 5 else 1, 0.14)
		_goggles(b, q, 0.038)
		return
	_band(b, q, q.hide)
	_teeth(b, BROW - DEEP + LEAN * Vector3(0, 0.022, 0), RING, 96.0 if s < 8 else 140.0, 7 if s < 8 else 9, 0.034, 0.085 + 0.011 * (s - 6), 0.08, [q.metal, q.metal], q.hide, q.edge)
	A.gear(b, BROW + LEAN * Vector3(0, 0.082 + 0.004 * (s - 6), HEAD.y + 0.014), LEAN, 0.04 + 0.004 * (s - 6), 0.022, 9, q.edge, q.coat, q.gem)
	_cups(b, q, 0.042, 1 if s < 8 else 2, 0.16 + 0.016 * (s - 6), [q.steel, q.steel] if s < 9 else [q.coat, q.coat])
	_goggles(b, q, 0.039)


## The colossus' hat: black iron, a crimson ribbon, the works showing at its side.
static func _top_hat(b: Dictionary, q: Dictionary) -> void:
	var foot := BROW + LEAN * Vector3(0, 0.022, 0)
	var felt: Color = GearFinish.satin(HOUSES[2][1])
	K.lathe(b, foot, LEAN, [[0.262, 0.0, felt], [0.266, 0.162, felt], [0.266, 0.166, q.metal], [0.254, 0.178, q.edge], [0.242, 0.17, q.metal], [0.242, 0.168, felt], [0.13, 0.147, felt], [0.13, 0.15, q.metal], [0.12, 0.157, q.edge], [0.11, 0.151, q.metal], [0.11, 0.15, q.coat], [0.048, 0.158, q.coat], [0.048, 0.161, q.metal], [0.04, 0.168, q.edge], [0.03, 0.166, q.metal], [0.02, 0.18, felt], [0.012, 0.222, felt], [0.012, 0.224, q.metal], [0.002, 0.234, q.edge], [-0.01, 0.224, q.metal], [-0.01, 0.222, felt], [0.0, 0.172, felt]], 20)
	# The cog wheels at the hat's left, a stack behind them.
	A.gear(b, foot + LEAN * Vector3(0.115, 0.115, 0.108), LEAN * Basis(Vector3.UP, 0.8), 0.07, 0.026, 11, q.metal, q.iron, q.gem)
	A.gear(b, foot + LEAN * Vector3(0.152, 0.186, 0.052), LEAN * Basis(Vector3.UP, 1.2), 0.043, 0.022, 8, q.enamel, q.iron, null)
	for k in 2:
		var root := foot + LEAN * Vector3(-0.142 - 0.006 * k, 0.05, 0.05 - 0.07 * k)
		stack(b, [root, root + LEAN * Vector3(-0.026, 0.05, 0), root + LEAN * Vector3(-0.032, 0.2 - 0.03 * k, 0)], 0.0195, q.enamel, q, 0.13)
	_goggles(b, q, 0.047, 0.082, -0.022)


## The heavens in little, turning round the wearer of the white coat.
static func _orrery(b: Dictionary, q: Dictionary) -> void:
	_band(b, q, q.hide)
	for k in 9:
		# A low wall of petals in white enamel.
		var a := deg_to_rad((k - 4) * 30.0)
		var out := LEAN * Vector3(sin(a), 0, cos(a))
		K.blade(b, BROW + LEAN * Vector3(sin(a) * (HEAD.x + 0.003), 0.02, cos(a) * (HEAD.y + 0.003)), LEAN * Vector3.UP + out * 0.16, out, 0.105 - 0.03 * absf(k - 4) / 4.0, 0.078, [q.coat, q.coat], q.metal, {"shape": "petal", "rows": 4, "ridge": 0.14, "edge": 0.0055})
	var c := BROW + LEAN * Vector3(0, 0.2, -0.02)
	var r := 0.162
	H.arc(b, c, LEAN, r, 0.02, 0.009, 0, 360, q.metal, 26)
	H.arc(b, c, LEAN * Basis(Vector3.UP, 1.05), r * 0.94, 0.016, 0.008, 0, 360, q.metal, 24)
	H.arc(b, c, LEAN * Basis(Vector3.BACK, 0.42) * Basis(Vector3.RIGHT, PI * 0.5), r * 1.16, 0.024, 0.008, 0, 360, q.enamel, 26)
	A.ball(b, c, LEAN, Vector3.ONE * 0.06, [(q.gem as Color).lightened(0.5), q.gem, (q.gem as Color).lerp(Color("ff5a14"), 0.4)], true, 12, 7)
	for k in 4:
		var a := deg_to_rad([20.0, 118.0, 205.0, 300.0][k])
		A.ball(b, c + LEAN * Basis(Vector3.BACK, 0.42) * Vector3(sin(a), 0, cos(a)) * r * 1.16, LEAN, Vector3.ONE * [0.03, 0.021, 0.026, 0.018][k], [[q.enamel, q.metal, q.hide, q.edge][k]], false, 8, 6)
	K.lathe(b, c + LEAN * Vector3(0, r, 0), LEAN, [[0.075, 0.0, q.edge], [0.03, 0.009, q.metal], [0.018, 0.018, q.edge], [0.0, 0.008, q.metal]], 8)
	_goggles(b, q, 0.041)


## The furnace wears its chimneys like horns, its grate over the brow.
static func _furnace_crown(b: Dictionary, q: Dictionary) -> void:
	_band(b, q, q.steel)
	for k in 7:
		# The fire behind the grate.
		var a := deg_to_rad((k - 3) * 24.0)
		var out := LEAN * Vector3(sin(a), 0, cos(a))
		K.fire(b, BROW + LEAN * Vector3(sin(a) * (HEAD.x - 0.014), 0.024, cos(a) * (HEAD.y - 0.014)), LEAN * Vector3.UP + out * 0.06, out, 0.2 - 0.022 * absf(k - 3), 0.09, q.enamel, 0.08 * (1 if k % 2 == 0 else -1))
	for k in 8:
		# Its bars of black iron.
		var a := deg_to_rad((k - 3.5) * 21.0)
		var out := LEAN * Vector3(sin(a), 0, cos(a))
		var root := BROW + LEAN * Vector3(sin(a) * (HEAD.x + 0.006), 0.018, cos(a) * (HEAD.y + 0.006))
		K.blade(b, root, LEAN * Vector3.UP + out * 0.1, out, 0.155 - 0.018 * absf(k - 3.5), 0.046, [q.steel, q.steel, q.shade], q.metal, {"shape": "sword", "rows": 4, "ridge": 0.24, "edge": 0.006})
	for x: float in [-1.0, 1.0]:
		var c := BROW + LEAN * Vector3(x * (HEAD.x + 0.014), 0.004, 0.0)
		stack(b, T.curve([c, c + Vector3(x * 0.075, 0.035, -0.012), c + Vector3(x * 0.1, 0.12, -0.02), c + Vector3(x * 0.085, 0.215, -0.024)], 2), 0.029, q.steel, q, 0.19)
		A.band(b, c + Vector3(x * 0.1, 0.118, -0.02), I, Vector2(0.032, 0.032), 0.018, q.metal, 8, 0.004)
		A.gear(b, c + Vector3(x * 0.012, 0, 0.012), Basis(Vector3.UP, x * PI * 0.42), 0.052, 0.03, 9, q.metal, q.iron, q.gem)
	_goggles(b, q, 0.044)


## The dome of an observatory in pearl, the clock of heaven for a halo.
static func _heaven_crown(b: Dictionary, q: Dictionary) -> void:
	var white := Color(1, 1, 1, (q.coat as Color).a)
	_band(b, q, q.second)
	K.lathe(b, BROW - DEEP * 1.3, LEAN, [[0.3, 0.0, q.edge], [0.245, 0.01, q.metal], [0.228, 0.024, q.edge], [0.212, 0.018, q.metal], [0.21, 0.034, q.metal], [0.19, 0.04, q.edge], [0.182, 0.036, q.metal], [0.182, 0.035, white], [0.164, 0.088, white], [0.124, 0.139, q.coat], [0.078, 0.174, q.coat], [0.078, 0.178, q.metal], [0.068, 0.188, q.edge], [0.058, 0.184, q.metal], [0.026, 0.2, q.second]], 16)
	for k in 7:
		var a := deg_to_rad((k - 3) * 30.0)
		var out := LEAN * Vector3(sin(a), 0, cos(a))
		K.blade(b, BROW + LEAN * Vector3(sin(a) * (HEAD.x + 0.004), 0.018, cos(a) * (HEAD.y + 0.004)), LEAN * Vector3.UP + out * 0.14, out, 0.125 - 0.012 * absf(k - 3), 0.086, [q.coat, white], q.metal, {"shape": "petal", "rows": 5, "ridge": 0.14, "edge": 0.006, "bend": out * 0.1})
	var c := BROW + LEAN * Vector3(0, 0.15, -0.155)
	A.cog_ring(b, c, LEAN, 0.232, 0.03, 0.018, 12, 0.022, q.metal)
	H.arc(b, c, LEAN, 0.176, 0.014, 0.007, -140, 140, q.metal, 18)
	for k in 12:
		var a := TAU * k / 12.0
		if k in [5, 6, 7]:
			continue
		var d := LEAN * Vector3(sin(a), cos(a), 0)
		K.blade(b, c + d * 0.2, -d, LEAN * Vector3(0, 0, 1), 0.06 if k % 3 == 0 else 0.034, 0.02, [q.second], null, {"shape": "sword", "rows": 3, "ridge": 0.3})
		K.blade(b, c + d * 0.25, d, LEAN * Vector3(0, 0, 1), 0.11 if k % 3 == 0 else 0.066, 0.042, [q.coat, white] if k % 3 == 0 else [q.metal, q.edge], q.metal if k % 3 == 0 else null, {"shape": "spear", "rows": 4, "ridge": 0.2, "edge": 0.005})
	_cups(b, q, 0.044, 2, 0.2, [q.second, q.second], "petal")
	_goggles(b, q, 0.041)


## The maker's crown: a tower of cogs in brass and enamel, the wheel of the sun behind it.
static func _maker_crown(b: Dictionary, q: Dictionary) -> void:
	_band(b, q, q.steel)
	_teeth(b, BROW - DEEP + LEAN * Vector3(0, 0.022, 0), RING, 128, 9, 0.05, 0.115, 0.08, [q.metal, q.metal], q.lining, q.edge)
	var y := 0.068
	for k in 3:
		# Three cogs lying one on another, enamel between.
		var r: float = [0.135, 0.1, 0.068][k]
		var at := BROW + LEAN * Vector3(0, y, -0.01)
		K.lathe(b, at, LEAN, [[0.052, r * 0.62, q.steel], [0.018, r * 0.86, q.steel], [0.018, r * 0.9, q.metal], [0.012, r, q.edge], [-0.02, r * 0.92, q.dark]], 12)
		for j in 8 - k:
			var a := TAU * j / (8 - k)
			K.blade(b, at + LEAN * Vector3(sin(a) * r * 0.94, 0.002, cos(a) * r * 0.94), LEAN * Vector3(sin(a), 0, cos(a)), LEAN * Vector3.UP, 0.03, 0.036, [q.metal, q.edge], null, {"shape": "tongue", "rows": 3, "ridge": 0.3})
		y += 0.045
	var top := BROW + LEAN * Vector3(0, y, -0.01)
	K.lathe(b, top, LEAN, [[0.115, 0.0, q.edge], [0.072, 0.013, q.metal], [0.062, 0.028, q.edge], [0.05, 0.019, q.metal], [0.045, 0.036, q.enamel], [0.0, 0.046, q.metal]], 10)
	# The third glass, that sees how a thing is made.
	var c := BROW + LEAN * Vector3(0, 0.105, HEAD.y + 0.012)
	K.lathe(b, c, face(LEAN), [[0.018, 0.03, q.iron], [0.03, 0.037, q.edge], [0.018, 0.047, q.metal], [-0.02, 0.044, q.steel]], 12)
	A.ball(b, c + LEAN * Vector3(0, 0, 0.014), LEAN, Vector3(0.032, 0.032, 0.02), [(q.gem as Color).lightened(0.5), q.gem], true, 10, 4)
	var hub := BROW + LEAN * Vector3(0, 0.13, -0.15)
	H.arc(b, hub, LEAN, 0.19, 0.032, 0.012, -140, 140, q.metal, 20)
	H.arc(b, hub, LEAN, 0.164, 0.016, 0.008, -140, 140, q.steel, 18)
	for k in 9:
		var a := deg_to_rad(-124.0 + 31.0 * k)
		var d := LEAN * Vector3(sin(a), cos(a), 0)
		var x := LEAN * Vector3(cos(a), -sin(a), 0)
		K.blade(b, hub + d * 0.201, d, LEAN * Vector3(0, 0, 1), 0.095 if k % 2 == 1 else 0.068, 0.054, [q.metal, q.edge] if k % 2 == 1 else [q.steel, q.steel], null if k % 2 == 1 else q.metal, {"shape": "flame", "rows": 4, "bend": x * 0.24, "ridge": 0.2, "edge": 0.005})
	_cups(b, q, 0.05, 0, 0.0)
	_goggles(b, q, 0.042)


# --- The legs -------------------------------------------------------------------------------------------

static func _boots(b: Dictionary, q: Dictionary) -> void:
	var s: int = q.s
	var leather: Color = q.hide if q.rank != 7 else q.coat
	K.lathe(b, Vector3(0, 0, 0.004), Basis.from_scale(Vector3(1.0, 1.0, 1.08)), [[0.012, 0.062, leather.lightened(0.15)], [0.008, 0.073, leather.lightened(0.15)], [-0.024, 0.07, leather], [-0.03, 0.061, leather], [-0.09, 0.06, leather], [-0.12, 0.066, leather.darkened(0.2)]], 9)
	for y: float in [-0.052, -0.094]:
		A.band(b, Vector3(0, y, 0.004), I, Vector2(0.0615, 0.0665), 0.013, q.metal if s >= 3 else leather.darkened(0.35), 9, 0.006)
	if s < 3:
		if s >= 1:
			K.stone(b, Vector3(0, -0.052, 0.078), I, Vector3(0.015, 0.013, 0.008), q.metal, q.metal, "square", 0.5)
		return
	var plate := [(q.steel as Color).lightened(0.1), q.steel, q.shade]
	# The greave, a toecap, and a cog for a kneecap.
	H.dome(b, Vector3(0, -0.055, 0.006), I, Vector3(0.071, 0.092, 0.08), 64, 42, -42, plate, q.metal, 4.0, 0.06, 6, 2, 0.16, 0.12)
	H.dome(b, Vector3(0, -0.146, 0.036), I, Vector3(0.053, 0.05, 0.08), 84, 74, 0, plate, q.metal, 0.0, 0.0, 7, 2, 0.2)
	if s < 5:
		return
	A.gear(b, Vector3(0, -0.006, 0.09), Basis(Vector3.RIGHT, -0.12), 0.032 + 0.0008 * s, 0.018, 7, q.metal, q.iron, q.gem if s >= 7 else null)
	if s >= 7:
		for x: float in [-1.0, 1.0]:
			# Rams down either side of the leg.
			piston(b, Vector3(x * 0.077, 0.0, 0.006), Vector3(x * 0.07, -0.122, 0.0), 0.0135, q, q.steel if q.rank != 2 else q.enamel)
	if s >= 10:
		K.blade(b, Vector3(0, 0.0, 0.084), Vector3(0, 1, 0.16), Vector3(0, -0.1, 1), 0.07, 0.066, [q.steel, q.steel] if q.rank != 7 else [q.metal, q.edge], q.metal, {"shape": "petal" if q.rank in [6, 8, 1, 5] else "tongue", "rows": 4, "ridge": 0.18, "edge": 0.006})
	if q.rank in [4, 5]:
		# (Only under the short skirts: a long one would be torn by them.)
		for x: float in [-1.0, 1.0]:
			var root := Vector3(x * 0.05, -0.1, -0.044)
			if q.rank == 4:
				stack(b, [root, root + Vector3(x * 0.01, 0.014, -0.018), root + Vector3(x * 0.016, 0.036, -0.026)], 0.0125, q.steel, q, 0.0)
			else:
				K.blade(b, root + Vector3(0, 0.01, 0.01), Vector3(x * 0.5, 0.45, -0.8), Vector3(x, 0, 0.4), 0.075, 0.042, [q.second, q.second], q.metal, {"rows": 4, "bend": Vector3(0, 0.3, 0), "edge": 0.0045})


static func _ring(b: Dictionary, q: Dictionary) -> void:
	A.band(b, Vector3.ZERO, Basis(Vector3.BACK, PI * 0.5), Vector2(0.021, 0.021), 0.015, q.steel if q.rank != 6 else q.metal, 10, 0.004)
	A.gear(b, Vector3(0, 0, 0.026), I, 0.02, 0.01, 6, q.metal, q.iron, q.gem)


## A pocket watch on its chain.
static func _amulet(b: Dictionary, q: Dictionary) -> void:
	K.chain(b, T.curve([Vector3(-0.07, 0.094, 0.066), Vector3(-0.042, 0.066, 0.112), Vector3(0, 0.05, 0.128), Vector3(0.042, 0.066, 0.112), Vector3(0.07, 0.094, 0.066)], 2), 0.0052, q.metal)
	var c := Vector3(0, 0.034, 0.133)
	K.lathe(b, c, face(Basis(Vector3.RIGHT, -0.15)), [[0.006, 0.0, Color("fff4dc")], [0.006, 0.014, Color("fff4dc")], [0.006, 0.0145, q.metal], [0.01, 0.018, q.edge], [0.0, 0.021, q.metal]], 10)
	K.stone(b, c + Vector3(0, 0, 0.007), I, Vector3(0.0065, 0.0065, 0.005), q.gem, q.metal, "round")
