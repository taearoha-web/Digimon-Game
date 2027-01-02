extends RefCounted
## The assassin's Chatur set (ClassSuit): a blade in the dark, in violet black and blackened
## steel with one magenta thread. He: a close hood with a steel point on its brow. She: a
## circlet of steel with a wing of three blades at her temple. Both: a mask over mouth and nose, a magenta
## scarf wound about the neck, its ends trailing behind, and a pair of shadow blades.

const T := preload("res://characters/regalia/tailor.gd")
const K := preload("res://characters/regalia/regal_kit.gd")
const S := preload("res://characters/regalia/swift_kit.gd")
const H := preload("res://characters/regalia/heavy_kit.gd")
const C := preload("res://characters/regalia/couture.gd")
const F := preload("res://characters/regalia/gear_finish.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")

const PALETTE := {"metal": Color("5d586c"), "edge": Color("b4aec8"), "cloth": Color("2a2336"), "gem": Color("ff3aa4"),
	"dark": Color("14101b"), "glow": Color("ff2f9c"), "silk": Color("e0218a"), "wine": Color("7a1050"), "deep": Color("45092e")}
const PARTS := {"armor": ["chest", "belt"], "helm": ["helm"], "boots": [], "amulet": [], "ring": []}
const ARMS := {"dagger": 2.05}


static func draw(b: Dictionary, part: String, p: Dictionary, _side: float, girl: bool) -> void:
	match part:
		"helm":
			_veil(b, p, girl)
			if girl:
				_circlet(b, p)
			else:
				_hood(b, p)
		"chest":
			_mask(b, p, girl)
			_scarf(b, p, girl)
		"belt": _sheaths(b, p, girl)


# --- His hood ---------------------------------------------------------------------------------

## The middle of the head, and how far the hood stands from it (mm), over the hair of every
## body: a row every 10 degrees from straight down to straight up, a place every 15 from the
## nape round by the brow.
const MID := Vector3(0, 0.13, 0)
const HOOD := [
	[130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130],
	[130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130],
	[130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130, 130],
	[148, 149, 148, 147, 145, 144, 142, 141, 139, 135, 130, 130, 130, 130, 130, 138, 145, 143, 142, 141, 142, 143, 146, 148, 148],
	[178, 175, 169, 163, 160, 162, 154, 151, 154, 139, 130, 130, 130, 130, 130, 146, 161, 158, 154, 152, 154, 156, 161, 166, 178],
	[193, 185, 177, 169, 166, 166, 160, 156, 152, 141, 130, 130, 130, 130, 130, 143, 159, 158, 160, 163, 166, 169, 176, 184, 193],
	[189, 185, 179, 174, 172, 169, 166, 160, 150, 139, 130, 130, 130, 130, 130, 140, 150, 157, 162, 167, 170, 173, 179, 184, 189],
	[186, 184, 182, 179, 177, 175, 173, 165, 151, 136, 130, 130, 130, 130, 130, 137, 147, 156, 162, 168, 173, 178, 183, 185, 186],
	[186, 186, 185, 184, 183, 181, 182, 176, 152, 134, 130, 130, 130, 130, 130, 134, 145, 156, 162, 169, 176, 183, 187, 187, 186],
	[188, 187, 188, 189, 190, 187, 184, 168, 150, 131, 130, 130, 130, 130, 130, 131, 143, 154, 164, 172, 180, 188, 191, 189, 188],
	[189, 190, 192, 194, 196, 193, 190, 169, 148, 130, 130, 130, 130, 130, 130, 130, 141, 155, 170, 181, 187, 193, 200, 192, 189],
	[190, 193, 196, 199, 202, 199, 195, 179, 162, 145, 138, 131, 130, 131, 137, 143, 155, 166, 178, 189, 198, 199, 200, 195, 190],
	[191, 196, 201, 206, 208, 204, 201, 194, 186, 175, 163, 150, 143, 150, 160, 171, 179, 183, 187, 198, 208, 204, 200, 195, 191],
	[191, 199, 207, 214, 211, 208, 208, 209, 210, 206, 187, 168, 161, 168, 184, 199, 203, 199, 196, 202, 208, 204, 200, 195, 191],
	[187, 194, 201, 208, 210, 212, 215, 218, 221, 222, 208, 187, 180, 187, 201, 215, 214, 210, 205, 207, 208, 202, 197, 191, 187],
	[182, 189, 195, 202, 209, 217, 214, 212, 218, 223, 215, 206, 198, 204, 210, 216, 211, 205, 200, 203, 206, 199, 193, 187, 182],
	[178, 184, 189, 197, 209, 216, 209, 203, 207, 211, 210, 210, 208, 207, 206, 205, 201, 197, 195, 197, 199, 194, 189, 183, 178],
	[176, 179, 185, 191, 197, 200, 197, 194, 196, 198, 203, 205, 204, 203, 198, 194, 191, 188, 189, 191, 192, 189, 184, 180, 176],
	[185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185, 185]]


static func _way(deg: float, rise: float) -> Vector3:
	var a := deg_to_rad(deg)
	var e := deg_to_rad(rise)
	return Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e))


## Where the hood lies in the direction [param d] from the middle of the head.
static func _on_hood(d: Vector3) -> Vector3:
	var e := clampf(rad_to_deg(asin(clampf(d.y, -1.0, 1.0))) / 10.0 + 9.0, 0.0, 17.999)
	var a := clampf(rad_to_deg(atan2(d.x, d.z)) / 15.0 + 12.0, 0.0, 23.999)
	var i := int(e)
	var k := int(a)
	var u := smoothstep(0.0, 1.0, e - i)
	var v := smoothstep(0.0, 1.0, a - k)
	var r := lerpf(lerpf(HOOD[i][k], HOOD[i][k + 1], v), lerpf(HOOD[i + 1][k], HOOD[i + 1][k + 1], v), u) * 0.001
	# Creased along the middle, to a soft peak at the crown.
	r += (0.003 + 0.02 * smoothstep(0.3, 0.95, d.y)) * pow(maxf(0.0, 1.0 - absf(d.x) / 0.6), 1.25) * smoothstep(-0.5, 0.0, d.y)
	# Behind the crown it runs out into a point that droops.
	var far := acos(clampf(d.dot(Vector3(0, 0.55, -0.835)), -1.0, 1.0))
	var tip := exp(-pow(far / 0.36, 1.5))
	return MID + d * r + Vector3(0, -0.03 * tip, -0.066) * tip


## Directions mirrored from the left jaw up to the middle: [degrees round, degrees up].
static func _arch(half: Array) -> Array:
	var line := []
	for q: Array in half:
		line.append(_way(q[0], q[1]))
	for k in range(half.size() - 2, -1, -1):
		line.append((line[k] as Vector3) * Vector3(-1, 1, 1))
	return T.curve(line, 4)


static func _hood(b: Dictionary, p: Dictionary) -> void:
	var brow := _arch([[62, -56], [70, -40], [80, -20], [85, 0], [80, 22], [60, 39], [30, 48], [0, 50]])
	var mid := _arch([[82, -52], [97, -34], [112, -12], [125, 12], [137, 36], [151, 56], [167, 68], [180, 72]])
	var hem := _arch([[96, -46], [107, -48], [119, -50], [131, -46], [144, -42], [157, -37], [169, -34], [180, -34]])
	var n := brow.size()
	var pts := []
	var cols := []
	var outs := []
	var lip := [[], [], []]
	var cloth: Color = p.cloth
	var dark: Color = p.dark
	for j in n:
		var x := 1.0 - absf(float(j) / (n - 1) * 2.0 - 1.0)  # (1 at the middle)
		var peak := pow(x, 6.0)
		# How deep each of its folds lies here: two a side, drawn up out of the scarf.
		var folds := []
		for f: Array in [[0.5, 0.52], [0.78, 0.3]]:
			folds.append([exp(-pow((x - float(f[0]) - (0.05 if j < n / 2 else 0.0)) / 0.055, 2.0)), float(f[1])])
		var way := T.curve([brow[j], mid[j], hem[j]], 8)
		var line := []
		for k in way.size():
			var u := float(k) / (way.size() - 1)
			var d: Vector3 = (way[k] as Vector3).normalized()
			var q := _on_hood(d)
			# Its edge is drawn forward over the brow, and hangs free of the cheek.
			q += (Vector3(0, -0.008, 0.012) * peak + d * 0.004) * maxf(0.0, 1.0 - u * 5.0)
			# It hangs straight from the temples to the scarf, and close to the nape.
			q = MID + (q - MID) * (1.0 - 0.045 * smoothstep(0.3, 0.9, -d.z) * smoothstep(0.35, 0.6, -d.y))
			q += Vector3(d.x, 0, 0) * absf(d.x) * 0.03 * smoothstep(0.0, 0.5, -d.y)
			for f: Array in folds:
				q += Vector3(d.x, 0, d.z) * (0.002 - 0.01 * float(f[0])) * smoothstep(float(f[1]), 1.0, u)
			line.append(q)
		# Drawn in at the neck, under the scarf.
		var foot: Vector3 = line[-1]
		var wide := Vector2(foot.x, foot.z).length()
		for s: Array in [[0.3, -0.016], [0.0, -0.07]]:
			var r := lerpf(0.104, wide, s[0])
			line.append(Vector3(foot.x / wide * r, s[1], foot.z / wide * r))
		var run := [0.0]
		for k in range(1, line.size()):
			run.append(float(run[-1]) + (line[k] as Vector3).distance_to(line[k - 1]))
		var long: float = run[-1]
		var spot := func(at: float) -> Vector3:
			var k := 0
			while k < run.size() - 2 and float(run[k + 1]) < at:
				k += 1
			return (line[k] as Vector3).lerp(line[k + 1], clampf((at - float(run[k])) / maxf(float(run[k + 1]) - float(run[k]), 0.0001), 0.0, 1.0))
		var row := []
		var tint := []
		var out := []
		# The border: steel, a black band, the magenta thread; then the cloth.
		for s: Array in [[0.0, p.edge], [0.005, p.metal], [0.005, dark], [0.02, dark], [0.02, p.silk], [0.0245, p.silk], [0.0245, cloth]]:
			row.append(spot.call(s[0]))
			tint.append(s[1])
		for k in range(1, 18):
			var u := k / 17.0
			row.append(spot.call(lerpf(0.0245, long, u)))
			var tone := cloth.lightened(0.1 * (1.0 - absf(u * 2.0 - 0.5))).lerp(dark, 0.4 * smoothstep(0.7, 1.0, u)).lightened(0.07 * pow(x, 6.0)).darkened(0.3 * (1.0 - x) * smoothstep(0.0, 0.3, u))
			for f: Array in folds:
				tone = tone.darkened(0.55 * float(f[0]) * smoothstep(float(f[1]) - 0.06, float(f[1]) + 0.3, u))
			tint.append(tone)
		for q: Vector3 in row:
			out.append(Vector3(q.x, maxf(q.y - MID.y, -0.03), q.z))
		pts.append(row)
		cols.append(tint)
		outs.append(out)
		var inner: Vector3 = (row[0] as Vector3) - MID
		lip[0].append(row[0])
		lip[1].append(MID + inner * 0.95 - Vector3(0, 0, 0.004))
		lip[2].append(MID + inner * 0.8 - Vector3(0, 0, 0.03))
	H.grid(b, pts, cols, outs)
	var shade := [[], [], []]
	for j in n:
		shade[0].append(p.wine)
		shade[1].append(p.deep)
		shade[2].append(dark)
	H.grid(b, lip, shade, Vector3(0, -0.3, 1))
	# The seam along its middle.
	var seam := []
	for k in range(8, pts[0].size() - 4):
		var q: Vector3 = pts[n / 2][k]
		if q.z > -0.03:
			continue
		seam.append(q + (q - MID).normalized() * 0.001)
	K.piping(b, seam, 0.0026, p.wine, 4)
	# And the seams of its side panels.
	for s: int in [-1, 1]:
		var side := []
		for k in range(13, pts[0].size() - 3):
			var q: Vector3 = pts[n / 2 + s * 10][k]
			side.append(q + (q - MID).normalized() * 0.0008)
		K.piping(b, side, 0.0019, p.metal, 3)
	_brow(b, p, pts)
	# A crescent and a blade behind, worked in steel.
	var hub := _on_hood(_way(180, 2)) + Vector3(0, 0, -0.002)
	var lean := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.12)
	for s: float in [-1.0, 1.0]:
		Cuts.blade(b, T.curve([hub + lean * Vector3(0, -0.03, 0), hub + lean * Vector3(s * 0.026, -0.022, -0.003), hub + lean * Vector3(s * 0.04, 0.004, -0.007), hub + lean * Vector3(s * 0.03, 0.036, -0.005)], 3), Cuts.spread([0.9, 1.0, 0.7, 0.0], 10, 0.0062), Cuts.spread([0.9, 1.0, 0.7, 0.0], 10, 0.0062), 0.004, [p.metal, p.metal], [p.edge, p.edge], Vector3.FORWARD)
	H.board(b, hub, lean, H.outline([Vector2(0, 0.03), Vector2(0.009, 0.006), Vector2(0.006, -0.012), Vector2(0, -0.062)]), [[1.0, -0.004, p.dark], [0.98, 0.003, p.edge], [0.5, 0.006, p.metal], [0.0, 0.007, p.metal]])
	K.stone(b, hub + lean * Vector3(0, 0.002, 0.006), lean, Vector3(0.0065, 0.01, 0.006), p.gem, p.edge, "kite")


## The steel on his brow: a point let down between two slim blades laid along the edge.
static func _brow(b: Dictionary, p: Dictionary, pts: Array) -> void:
	var m := pts.size() / 2
	for s: int in [-1, 1]:
		var path := []
		for k in range(0, 7):
			var row: Array = pts[m + s * k]
			path.append((row[2] as Vector3).lerp(row[3], 0.45) + ((row[3] as Vector3) - MID).normalized() * 0.002)
		var face := ((path[3] as Vector3) - MID).normalized()
		Cuts.blade(b, path, Cuts.spread([0.5, 1.0, 0.8, 0.5, 0.0], 7, 0.0075), Cuts.spread([0.5, 1.0, 0.8, 0.5, 0.0], 7, 0.0075), 0.004, [p.metal, p.metal], [p.edge, p.edge], face)
	var at: Vector3 = (pts[m][1] as Vector3) + Vector3(0, 0.003, -0.001)
	var line := H.outline([Vector2(0, 0.036), Vector2(0.008, 0.016), Vector2(0.021, 0.004), Vector2(0.01, -0.012), Vector2(0, -0.032)])
	H.board(b, at, Basis(Vector3.RIGHT, -0.25), line, [[1.0, -0.005, p.dark], [0.98, 0.003, p.edge], [0.72, 0.007, p.metal], [0.0, 0.009, p.metal]])
	K.stone(b, at + Vector3(0, 0.003, 0.0085), Basis(Vector3.RIGHT, -0.25), Vector3(0.0075, 0.012, 0.007), p.gem, p.edge, "kite")


# --- Her circlet ------------------------------------------------------------------------------

static func _circlet(b: Dictionary, p: Dictionary) -> void:
	# A band of steel low on the brow, a point at its middle, small blades to either side.
	for s: float in [-1.0, 1.0]:
		var path := []
		for k in 15:
			var deg := lerpf(3.0, 112.0, k / 14.0)
			path.append(ClassSuit.skull(s * deg, 0.204 - 0.012 * cos(deg_to_rad(deg)) + 0.014 * smoothstep(40.0, 120.0, deg), 0.0 - 0.03 * smoothstep(80.0, 112.0, deg)))
		K.tube(b, path, [0.0048, 0.0042, 0.0036], [p.edge, p.metal, p.metal], 5)
		for k in 3:
			var deg := 12.0 + 13.0 * k
			var root := ClassSuit.skull(s * deg, 0.196 + 0.002 * k, 0.003)
			S.petal(b, root, S.aim(Vector3(s * 0.95, 0.5 + 0.1 * k, -0.35 - 0.2 * k), root * Vector3(1, 0, 1)), 0.044 - 0.007 * k, 0.013, [p.metal, p.edge], null, {"cut": "blade", "rows": 4, "sway": s * 0.006})
	var at := ClassSuit.skull(0, 0.19, -0.002)
	var line := H.outline([Vector2(0, 0.03), Vector2(0.007, 0.012), Vector2(0.018, 0.002), Vector2(0.008, -0.01), Vector2(0, -0.028)])
	H.board(b, at, Basis.IDENTITY, line, [[1.0, -0.005, p.dark], [0.98, 0.002, p.edge], [0.72, 0.006, p.metal], [0.0, 0.008, p.metal]])
	K.stone(b, at + Vector3(0, 0.002, 0.0075), Basis.IDENTITY, Vector3(0.0068, 0.011, 0.0065), p.gem, p.edge, "kite")
	# The wing at her left temple, swept back; two threads of silk under it.
	var root := ClassSuit.skull(64, 0.196, 0.008)
	var out := Vector3(0.9, 0.1, 0.42).normalized()
	for s: int in 2:
		var hang := root + Vector3(0.002, -0.01, -0.004)
		K.sash(b, T.curve([hang, hang + Vector3(0.005, -0.03, -0.012 - 0.01 * s), hang + Vector3(0.002, -0.07, -0.026 - 0.016 * s), hang + Vector3(0.007, -0.115 + 0.024 * s, -0.036 - 0.026 * s)], 3), 0.006, 0.013, [p.silk, p.silk, p.wine], p.wine, out, 0.0015, 0.01)
	for k in 4:
		var long: float = [0.135, 0.118, 0.095, 0.066][k]
		var dir := Vector3(0.22, 0.86 - 0.34 * k, -0.52 - 0.14 * k).normalized()
		var path := []
		for i in 8:
			var u := i / 7.0
			path.append(root + out * 0.002 * (3 - k) + dir * long * u + Vector3(0.008, -0.016, -0.012) * u * u)
		var w := 0.0125 - 0.0012 * k
		Cuts.blade(b, path, Cuts.spread([0.5, 1.0, 0.95, 0.6, 0.0], 8, w), Cuts.spread([0.5, 1.0, 0.95, 0.6, 0.0], 8, w), 0.0035, [p.metal, p.cloth, p.silk] if k % 2 == 0 else [p.metal, p.cloth, p.metal], [p.edge, p.edge], out)
	K.stone(b, root + out * 0.008, Basis(Vector3.UP.cross(out).normalized(), Vector3.UP, out), Vector3(0.012, 0.015, 0.01), p.gem, p.edge, "kite")


# --- The mask and the scarf -------------------------------------------------------------------

## Round the neck and the jaw: [param deg] round it, [param out] off the cheek.
static func _round(deg: float, y: float, out: float) -> Vector3:
	var a := deg_to_rad(deg)
	var back := 0.5 - 0.5 * cos(a)
	return Vector3(sin(a) * (0.104 + 0.01 * smoothstep(0.35, 0.6, back) + out), y, cos(a) * (lerpf(0.116, 0.122, back) + out) - 0.008)


## The cloth under the mask, on the head itself: mouth and nose stay hidden when the head
## lifts out of the scarf (running, looking up).
static func _veil(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var cloth: Color = (p.cloth as Color).lightened(0.06)
	var pts := []
	var cols := []
	var outs := []
	for row: Array in [[0.0, -0.035, -0.012, p.dark], [0.0, -0.002, 0.0, p.silk], [0.0, 0.0, -0.001, p.silk], [0.0, 0.0012, -0.005, p.silk], [0.0, 0.0012, -0.005, cloth], [0.14, 0.0045, 0.0, cloth], [0.4, 0.004, 0.0, cloth], [1.0, -0.012, 0.0, p.dark]]:
		var line := []
		var tint := []
		var out := []
		for j in 25:
			var deg := lerpf(-104.0, 104.0, j / 24.0)
			var a := deg_to_rad(deg)
			var high := 0.045 + (0.013 if girl else 0.008) * exp(-pow(deg / 22.0, 2.0)) + 0.008 * smoothstep(50.0, 95.0, absf(deg))
			# Full at the nose and close at the cheeks.
			var r := lerpf(0.1225, 0.112, smoothstep(50.0, 90.0, absf(deg))) + (0.0125 + 0.008 * smoothstep(0.0, 0.14, row[0])) * exp(-pow(deg / 13.0, 2.0)) + 0.0095 * exp(-pow((absf(deg) - 40.0) / 15.0, 2.0)) + float(row[1])
			line.append(Vector3(sin(a) * r, lerpf(high, -0.035, row[0]) + float(row[2]), cos(a) * r))
			tint.append(row[3])
			out.append(Vector3(sin(a), 0.1, cos(a)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)


static func _mask(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var pts := []
	var cols := []
	var outs := []
	var n := 24
	var cloth: Color = (p.cloth as Color).lightened(0.06)
	var top := 0.2 if girl else 0.198
	var near := -0.005 if girl else 0.0
	for row: Array in [[0.0, -0.034, -0.014, p.dark], [0.0, -0.004, 0.0, p.metal], [0.0, 0.0, -0.001, p.metal], [0.0, 0.0006, -0.0035, p.metal], [0.0, 0.0006, -0.0035, cloth], [0.35, 0.003, 0.0, cloth], [0.7, 0.002, 0.0, p.cloth], [1.0, -0.006, 0.0, p.dark]]:
		var line := []
		var tint := []
		var out := []
		for j in n + 1:
			var deg := lerpf(-112.0, 112.0, float(j) / n)
			var a := deg_to_rad(deg)
			# It rides up over the nose, dips under the eyes and climbs to the ears.
			var high := top + (0.014 if girl else 0.007) * exp(-pow(deg / 21.0, 2.0)) - 0.004 * exp(-pow((absf(deg) - 38.0) / 20.0, 2.0)) + 0.008 * smoothstep(50.0, 95.0, absf(deg))
			var nose := 0.007 * pow(maxf(0.0, cos(a)), 30.0) * (1.0 - float(row[0]))
			var crease := 0.0022 * sin(deg_to_rad(absf(deg) * 7.0) + float(row[0]) * 5.0) * sin(PI * float(row[0]))
			line.append(_round(deg, lerpf(high, 0.118, row[0]) + float(row[2]), float(row[1]) + near * (1.0 + maxf(0.0, cos(a))) + nose + crease))
			tint.append((row[3] as Color).darkened(0.16 * (0.5 - 0.5 * cos(deg_to_rad(absf(deg) * 14.0))) * sin(PI * float(row[0]))))
			out.append(Vector3(sin(a), 0.1, cos(a)))
		pts.append(line)
		cols.append(tint)
		outs.append(out)
	H.grid(b, pts, cols, outs)


## The scarf: two turns crossing in front, each of three soft folds, and its trailing ends.
static func _scarf(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var fat := 0.82 if girl else 1.0
	for turn: Array in [[0.113, 0.016, -40.0, 0.012, 0.052], [0.137, 0.008, 140.0, 0.01, 0.044]]:
		var pts := []
		var cols := []
		var outs := []
		var n := 30
		var rows := [[0.5, -0.02, p.deep]]
		for k in 3:
			for q: Array in [[0.0, 0.0, p.wine], [0.2, 0.0085, p.silk], [0.6, 0.0105, p.silk], [1.0, 0.0, p.wine]]:
				rows.append([0.5 - (k + float(q[0])) / 3.0, float(q[1]) + 0.007 * sin(PI * (k + float(q[0])) / 3.0), q[2]])
		rows.append([-0.5, -0.02, p.deep])
		for row: Array in rows:
			var line := []
			var tint := []
			var out := []
			for j in n + 1:
				var deg := 360.0 * j / n
				var a := deg_to_rad(deg)
				var slant := cos(deg_to_rad(deg - float(turn[2])))
				var wide := float(turn[4]) * fat * (1.0 + 0.16 * sin(a * 2.0 + float(turn[2])))
				var y := float(turn[0]) + float(turn[3]) * slant + float(row[0]) * wide + 0.0025 * sin(a * 3.0 + float(row[0]) * 9.0)
				var q := _round(deg, y, float(turn[1]) * fat + float(row[1]) * fat + 0.002 * sin(a * 5.0 + float(row[0]) * 6.0))
				line.append(q)
				tint.append((row[2] as Color).darkened(0.1 + 0.1 * sin(a * 4.0 + float(row[0]) * 7.0)))
				out.append(Vector3(sin(a), float(row[0]) * 1.2, cos(a)))
			pts.append(line)
			cols.append(tint)
			outs.append(out)
		H.grid(b, pts, cols, outs)
	# The ends, from behind the left shoulder.
	var s := -1.0 if girl else 1.0
	var root := Vector3(s * 0.062, 0.108, -0.112)
	for k in 2:
		var long: float = [1.0, 0.76][k] * (0.9 if girl else 1.0)
		var path := T.curve([root, root + Vector3(s * 0.026, -0.012 - 0.02 * k, -0.04) * long, root + Vector3(s * (0.05 + 0.02 * k), -0.085, -0.082 + 0.02 * k) * long, root + Vector3(s * (0.085 + 0.02 * k), -0.18, -0.088 + 0.03 * k) * long, root + Vector3(s * (0.1 + 0.035 * k), -0.28, -0.13 + 0.04 * k) * long], 4)
		K.sash(b, path, 0.026, 0.058 if not girl else 0.044, [p.silk, p.silk, p.wine], p.deep, Vector3(s * 0.5, 0.25, -0.85), 0.004, 0.03)


# --- On the belt ------------------------------------------------------------------------------

## The buckle, and the two sheaths crossed at the small of the back.
static func _sheaths(b: Dictionary, p: Dictionary, girl: bool) -> void:
	var at := Vector3(0, 0.148 if girl else 0.136, 0.1)
	var g := 0.8 if girl else 1.0
	var line := H.outline([Vector2(0, 0.03) * g, Vector2(0.022, 0.018) * g, Vector2(0.044, 0.0) * g, Vector2(0.022, -0.018) * g, Vector2(0, -0.03) * g])
	H.board(b, at, Basis.IDENTITY, line, [[1.0, -0.008, p.dark], [0.98, 0.003, p.edge], [0.78, 0.0065, p.metal], [0.62, 0.005, p.dark], [0.0, 0.006, p.dark]])
	K.stone(b, at + Vector3(0, 0, 0.0085), Basis.IDENTITY, Vector3(0.011, 0.014, 0.009) * g, p.gem, p.edge, "kite")
	for s: float in [-1.0, 1.0]:
		var dir := Vector3(s * 0.82, -0.57, 0.1).normalized()
		var hub := Vector3(0, 0.125, -0.108 - 0.008 * s)
		var way := Basis(dir.cross(Vector3.BACK).normalized(), dir, dir.cross(Vector3.BACK).normalized().cross(dir))
		var path := []
		for k in 8:
			var u := k / 7.0
			path.append(hub + dir * lerpf(-0.085, 0.105, u) + way.x * s * 0.018 * sin(PI * u))
		Cuts.blade(b, path, Cuts.spread([0.9, 1.0, 1.0, 0.85, 0.5, 0.0], 8, 0.0145), Cuts.spread([0.9, 1.0, 1.0, 0.85, 0.5, 0.0], 8, 0.0145), 0.009, [p.cloth, p.dark], [p.metal, p.metal])
		for u: float in [-0.085, -0.03]:
			K.lathe(b, hub + dir * u + way.x * s * 0.018 * sin(PI * (u + 0.085) / 0.19), way * Basis.from_scale(Vector3(1, 1, 0.66)), [[0.007, 0.0155, p.edge], [0.005, 0.0172, p.metal], [-0.005, 0.0172, p.metal], [-0.007, 0.0155, p.edge]], 8)


# --- The shadow blades ------------------------------------------------------------------------

static func arm(b: Dictionary, _kind: String, p: Dictionary) -> void:
	# The grip, bound in silk over black, a ring at its butt.
	K.lathe(b, Vector3.ZERO, Basis.from_scale(Vector3(1, 1, 0.8)), [[0.056, 0.014, p.edge], [0.052, 0.019, p.metal], [0.044, 0.019, p.metal], [0.044, 0.0145, p.dark], [0.03, 0.016, p.silk], [0.016, 0.0145, p.dark], [0.002, 0.016, p.silk], [-0.012, 0.0145, p.dark], [-0.026, 0.016, p.silk], [-0.04, 0.0145, p.dark], [-0.048, 0.0145, p.dark], [-0.048, 0.018, p.metal], [-0.056, 0.018, p.metal], [-0.06, 0.011, p.edge]], 9)
	var hub := Vector3(0, -0.08, 0)
	var ring := []
	for k in 13:
		var a := TAU * k / 12.0 + PI * 0.5
		ring.append(hub + Vector3(cos(a), sin(a), 0) * 0.021)
	K.tube(b, ring, [0.0055], [p.edge, p.metal, p.edge], 6)
	K.sash(b, T.curve([hub + Vector3(0, -0.02, 0), hub + Vector3(-0.012, -0.05, 0.004), hub + Vector3(-0.006, -0.085, 0), hub + Vector3(-0.022, -0.12, 0.004)], 3), 0.01, 0.022, [p.silk, p.silk, p.wine], p.deep, Vector3.BACK, 0.002, 0.014)
	# The guard: a crescent, its horns to the blade.
	for s: float in [-1.0, 1.0]:
		var horn := T.curve([Vector3(0, 0.056, 0), Vector3(s * 0.034, 0.056, 0), Vector3(s * 0.056, 0.076, 0), Vector3(s * 0.058, 0.112, 0)], 3)
		Cuts.blade(b, horn, Cuts.spread([0.9, 1.0, 0.8, 0.5, 0.0], 10, 0.0125), Cuts.spread([0.9, 1.0, 0.8, 0.5, 0.0], 10, 0.0125), 0.011, [p.metal, p.metal], [p.edge, p.edge])
	# The blade: black steel, swept, hooked at the back, its edge alight.
	var n := 15
	var path := []
	for i in n:
		var u := float(i) / (n - 1)
		path.append(Vector3(-0.045 * sin(u * PI * 0.95) + 0.05 * u * u, 0.06 + 0.285 * u, 0))
	var left := Cuts.spread([0.8, 0.9, 1.0, 0.9, 0.95, 1.5, 0.55, 0.5, 0.3, 0.0], n, 0.024)
	var right := Cuts.spread([0.7, 0.95, 1.2, 1.3, 1.25, 1.1, 0.85, 0.5, 0.0], n, 0.026)
	Cuts.blade(b, path, left, right, 0.0105, [p.dark, p.cloth, p.metal], [p.metal, p.edge])
	S.inlay(b, path.slice(0, 13), left.slice(0, 13), right.slice(0, 13), 0.0105, [0.62, 0.66, 0.6, 0.45, 0.0], [p.dark, (p.wine as Color)], p.edge, 0.0028, 0.0012)
	S.inlay(b, path.slice(1, 12), left.slice(1, 12), right.slice(1, 12), 0.0105, [0.0, 0.2, 0.18, 0.1, 0.0], [p.silk], null, 0.0, 0.0024, true)
	# The light along its edge.
	var rim := []
	for i in range(1, n):
		rim.append((path[i] as Vector3) + Vector3(float(right[i]) * 0.96, 0, 0))
	K.piping(b, rim, 0.0024, p.silk, 4)
	for f: float in [1.0, -1.0]:
		K.stone(b, Vector3(0, 0.06, f * 0.011), Basis(Vector3.UP, 0.0 if f > 0.0 else PI), Vector3(0.0105, 0.015, 0.008), p.gem, p.edge, "kite")
