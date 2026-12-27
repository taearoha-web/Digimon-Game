class_name TownKit
extends "res://world/fox_shrine_kit.gd"
## Storybook building pieces for the town (TownBuild.piece hands one to each draw call).
## Everything added becomes ONE mesh with one material (shaders/town.gdshader), so a whole
## house is one draw. From the parent: quad, tri, box, lathe, post, tube, ball, `at` (where
## the next shapes stand), `kind` (what they are made of), `sway`. Colours are plain sRGB.
## Fronts face +z, y is up, metres. `light` marks a lamp's flame (TownBuild adds its halo).

const PAINT := 0.0
const WINDOW := 1.0
## Magic light: runes, flames, glowing water, orbs.
const MAGIC := 2.0
const SHINGLE := 5.0
const STONE := 6.0
const WOOD := 7.0
const CRYSTAL := 8.0

# --- The town's colours: every district mixes its own accent into these ---------------------
const IVORY := Color("fff4e0")
const CREAM := Color("f6e3c3")
const MARBLE := Color("f1ecf4")
const MARBLE_LOW := Color("c9bfd8")
const ROCK := Color("a8a2b4")
const ROCK_LOW := Color("7d7690")
const TIMBER := Color("8a5a3c")
const TIMBER_LOW := Color("5b3a2c")
const BARK := Color("8d6a52")
const TRIM_GOLD := Color("ffcf5c")
const WARM_LIGHT := Color("ffd98a")
const GRASS := Color("8ed06a")
const GRASS_LOW := Color("4f9a52")
const MOON_LEAF := Color("ffe9a0")
## Roofs, dark at the foot, light at the top.
const ROOFS := {
	"rose": [Color("e2607f"), Color("ff9fb0")], "teal": [Color("2f9fa6"), Color("7fe0d2")], "plum": [Color("7a56c8"), Color("bd9aff")],
	"azure": [Color("3f78d6"), Color("8fc4ff")], "amber": [Color("e88a3a"), Color("ffc873")], "moss": [Color("5a9f56"), Color("a8dc7c")],
	"wine": [Color("a83a5a"), Color("e8798c")], "slate": [Color("5a6796"), Color("9aa8d8")],
}

## Flames: [place, colour, size].
var lights: Array = []


## Runs `draw` with the shapes made of `k`, then goes back to what was used before.
func of(k: float, draw: Callable) -> void:
	var was := kind
	kind = k
	draw.call()
	kind = was


## Runs `draw` standing at `pos`, turned by `turn` (radians round y, or a Basis).
func on(pos: Vector3, turn: Variant, draw: Callable, size := 1.0) -> void:
	var was := at
	var basis: Basis = turn if turn is Basis else Basis(Vector3.UP, float(turn))
	at = at * Transform3D(basis.scaled(Vector3.ONE * size), pos)
	draw.call()
	at = was


func light(pos: Vector3, col := WARM_LIGHT, size := 1.0) -> void:
	lights.append([at * pos, col, size])


# --- Walls and roofs --------------------------------------------------------------------------

## A straight wall block with its texture in metres (`k` STONE, WOOD or PAINT).
func block(centre: Vector3, size: Vector3, col: Color, k := STONE, taper := 1.0, shade := 0.16) -> void:
	var was := kind
	kind = k
	var h := size * 0.5
	var low := col.darkened(shade)
	for f in 4:
		var turn := Basis(Vector3.UP, f * PI * 0.5)
		var w := h.x if f % 2 == 0 else h.z
		var d := h.z if f % 2 == 0 else h.x
		var normal: Vector3 = turn * Vector3(0, (1.0 - taper) * d / size.y, 1).normalized()
		var base := v.size()
		for y in 2:
			for x in 2:
				var s := (x * 2 - 1.0) * w * (taper if y else 1.0)
				var u := (s + w) if k != WOOD else (s + w) / 0.32
				_p(centre + turn * Vector3(s, (y * 2 - 1.0) * h.y, d * (taper if y else 1.0)), normal, col if y else low, Vector2(u, (y * 2 - 1.0) * h.y + h.y) if k != PAINT else Vector2.ZERO)
		ix.append_array(PackedInt32Array([base, base + 2, base + 3, base, base + 3, base + 1]))
	kind = PAINT
	var t := centre + Vector3(0, h.y, 0)
	quad(t + Vector3(-h.x, 0, -h.z) * taper, t + Vector3(h.x, 0, -h.z) * taper, t + Vector3(h.x, 0, h.z) * taper, t + Vector3(-h.x, 0, h.z) * taper, col.lightened(0.08))
	kind = was


## A round wall: `profile` [radius, height] from the foot up, textured like `block`.
func tower(centre: Vector3, profile: Array, col: Color, k := STONE, sides := 14, top := Color(0, 0, 0, 0)) -> void:
	var was := kind
	kind = k
	var rows := profile.size()
	var span := maxf(0.001, float(profile[rows - 1][1]) - float(profile[0][1]))
	var tip := col.lightened(0.06) if top.a == 0.0 else top
	var base := v.size()
	var foot := col.darkened(0.16)
	for r in rows:
		var rad: float = profile[r][0]
		var y: float = profile[r][1]
		var up: Array = profile[mini(r + 1, rows - 1)]
		var down: Array = profile[maxi(r - 1, 0)]
		var slope := Vector2(float(up[1]) - float(down[1]), float(down[0]) - float(up[0])).normalized()
		var mean := maxf(0.4, float(profile[0][0]))
		for i in sides + 1:
			var a := TAU * float(i) / float(sides)
			var out := Vector3(sin(a), 0, cos(a))
			var u := roundf(TAU * mean / 0.78) * 0.78 * float(i) / float(sides)
			if k == WOOD:
				u = roundf(TAU * mean / 0.32) * float(i) / float(sides)
			_p(centre + out * rad + Vector3(0, y, 0), out * slope.x + Vector3(0, slope.y, 0), foot.lerp(tip, (y - float(profile[0][1])) / span), Vector2(u, y) if k != PAINT else Vector2.ZERO)
	for r in rows - 1:
		for i in sides:
			var q := base + r * (sides + 1) + i
			ix.append_array(PackedInt32Array([q, q + sides + 1, q + sides + 2, q, q + sides + 2, q + 1]))
	kind = was


## A round shingled roof, a witch's hat: from radius `r` at y 0 of `centre` up to its tip at
## `h`, swooping in, its tip bent sideways by `bend` (metres); a gold rim and finial.
func hat(centre: Vector3, r: float, h: float, cols: Array, bend := 0.0, turn := 0.0, sides := 14, trim := TRIM_GOLD) -> void:
	var rows := 7
	var was := kind
	kind = SHINGLE
	var base := v.size()
	var tiles := maxf(6.0, roundf(TAU * r / 0.62))
	var lean := Vector3(cos(turn), 0, sin(turn)) * bend
	var spot := func(t: float) -> Array:
		# Radius and height at t (0 the eave, 1 the tip): flared at the foot, slender above.
		return [r * (pow(1.0 - t, 1.55) * 0.86 + 0.14 * pow(1.0 - t, 6.0)) + 0.02, h * t]
	for j in rows + 1:
		var t := float(j) / float(rows)
		var here: Array = spot.call(t)
		var more: Array = spot.call(minf(t + 0.06, 1.0))
		var less: Array = spot.call(maxf(t - 0.06, 0.0))
		var slope := Vector2(float(more[1]) - float(less[1]), float(less[0]) - float(more[0])).normalized()
		var off := lean * pow(t, 2.6)
		for i in sides + 1:
			var a := TAU * float(i) / float(sides)
			var out := Vector3(sin(a), 0, cos(a))
			_p(centre + off + out * float(here[0]) + Vector3(0, here[1], 0), out * slope.x + Vector3(0, slope.y, 0), (cols[0] as Color).lerp(cols[1], t), Vector2(tiles * float(i) / float(sides), (1.0 - t) * h / 0.5))
	for j in rows:
		for i in sides:
			var q := base + j * (sides + 1) + i
			ix.append_array(PackedInt32Array([q, q + sides + 1, q + sides + 2, q, q + sides + 2, q + 1]))
	kind = GOLD
	lathe(centre, [[r * 1.0, -0.12], [r * 1.05, -0.05], [r * 1.0, 0.06]], trim, sides)
	kind = PAINT
	lathe(centre, [[r * 0.6, -0.1], [r * 1.0, -0.12]], (cols[0] as Color).darkened(0.45), sides)
	kind = GOLD
	var tip := centre + lean + Vector3(0, h, 0)
	ball(tip + Vector3(0, 0.12, 0), Vector3.ONE * maxf(0.2, r * 0.13), trim, Color(0, 0, 0, 0), 7, 5)
	kind = was


## A gabled shingle roof over `w` (x) by `d` (z, the ridge runs along z... the gable faces
## the front): swooping eaves, a sagging ridge, gold-edged gable boards.
func gable(centre: Vector3, w: float, d: float, h: float, cols: Array, trim := TRIM_GOLD, swoop := 0.32, over := 0.45) -> void:
	var was := kind
	var hw := w * 0.5 + over
	var hd := d * 0.5 + over
	var steps := 5
	var along := 4
	var spot := func(s: float, t: float, u: float) -> Vector3:
		# s the side (-1, 1), t 0..1 from the eave to the ridge, u -1..1 along the ridge.
		var out := hw * (1.0 - t)
		var y := h * (t - swoop * sin(t * PI) * 0.5) + 0.10 * h * u * u + swoop * 0.5 * pow(1.0 - t, 4.0)
		return Vector3(s * out, y, u * hd * (1.0 + 0.06 * t))
	for s: float in [-1.0, 1.0]:
		kind = SHINGLE
		var base := v.size()
		var tiles := 2.0 * hd / 0.6
		var down := Vector2(hw, h).length() / 0.5
		for j in steps + 1:
			var t := float(j) / steps
			for i in along + 1:
				var u := float(i) / along * 2.0 - 1.0
				var p: Vector3 = spot.call(s, t, u)
				var pt: Vector3 = (spot.call(s, minf(t + 0.05, 1.0), u) as Vector3) - (spot.call(s, maxf(t - 0.05, 0.0), u) as Vector3)
				var normal: Vector3 = Vector3(0, 0, 1).cross(pt) * s
				if normal.y < 0.0:
					normal = -normal
				_p(centre + p, normal, (cols[0] as Color).lerp(cols[1], t), Vector2(u * tiles * 0.5, (1.0 - t) * down))
		for j in steps:
			for i in along:
				var q := base + j * (along + 1) + i
				_face(q, q + along + 1, q + along + 2, q + 1)
		# The gable boards and the eave line.
		kind = GOLD
		for u: float in [-1.0, 1.0]:
			var pts := []
			var rad := []
			for j in steps + 1:
				pts.append(centre + (spot.call(s, float(j) / steps, u) as Vector3) + Vector3(0, -0.03, 0))
				rad.append(0.085)
			tube(pts, rad, trim, 5)
		tube([centre + (spot.call(s, 0.0, -1.0) as Vector3), centre + (spot.call(s, 0.0, 0.0) as Vector3), centre + (spot.call(s, 0.0, 1.0) as Vector3)], [0.06, 0.06, 0.06], trim, 5)
	kind = PAINT
	var ridge := []
	var thick := []
	for i in 5:
		ridge.append(centre + (spot.call(1.0, 1.0, float(i) * 0.5 - 1.0) as Vector3) + Vector3(0, 0.05, 0))
		thick.append(0.13)
	tube(ridge, thick, (cols[0] as Color).darkened(0.2), 6)
	kind = GOLD
	for u in [-1.0, 1.0]:
		ball(centre + (spot.call(1.0, 1.0, u) as Vector3) + Vector3(0, 0.16, 0), Vector3.ONE * 0.3, trim, Color(0, 0, 0, 0), 7, 5)
	kind = was


## The three-cornered wall under a `gable` of the same measures, at z `z`.
func gable_wall(centre: Vector3, w: float, h: float, z: float, col: Color, k := PAINT) -> void:
	of(k, func() -> void:
		var a := centre + Vector3(-w * 0.5, 0, z)
		var b := centre + Vector3(w * 0.5, 0, z)
		var c := centre + Vector3(0, h * 0.94, z)
		var normal := Vector3(0, 0, signf(z) if z != 0.0 else 1.0)
		var i := _p(a, normal, col.darkened(0.08))
		_p(b, normal, col.darkened(0.08))
		_p(c, normal, col.lightened(0.05))
		ix.append_array(PackedInt32Array([i, i + 2, i + 1])))


# --- Openings ---------------------------------------------------------------------------------

## An arched outline `w` x `h` (its foot at y 0) as points from the right foot over the top.
static func arch_line(w: float, h: float, steps := 8, pointed := 0.0) -> Array[Vector2]:
	var out: Array[Vector2] = [Vector2(w * 0.5, 0)]
	var spring := h - w * 0.5
	for i in steps + 1:
		var a := PI * float(i) / float(steps)
		out.append(Vector2(cos(a) * w * 0.5, spring + sin(a) * w * 0.5 * (1.0 + pointed * sin(a))))
	out.append(Vector2(-w * 0.5, 0))
	return out


## A filled arched panel facing +z at `centre` (its foot's middle).
func panel(centre: Vector3, turn: Basis, w: float, h: float, col: Color, low := Color(0, 0, 0, 0), pointed := 0.0) -> void:
	var line := arch_line(w, h, 8, pointed)
	var foot := col if low.a == 0.0 else low
	var normal := turn * Vector3(0, 0, 1)
	var hub := _p(centre + turn * Vector3(0, h * 0.45, 0), normal, foot.lerp(col, 0.45))
	for p in line:
		_p(centre + turn * Vector3(p.x, p.y, 0), normal, foot.lerp(col, p.y / h))
	for i in line.size():
		ix.append_array(PackedInt32Array([hub, hub + 1 + (i + 1) % line.size(), hub + 1 + i]))


## A round-topped lit window with its frame, bars and sill.
func window(centre: Vector3, turn: Basis, w: float, h: float, frame := TIMBER, glass := WARM_LIGHT, sill := true) -> void:
	of(WINDOW, func() -> void: panel(centre + turn * Vector3(0, 0, 0.02), turn, w, h, glass.lightened(0.12), glass.darkened(0.12)))
	of(PAINT, func() -> void:
		rim(centre, turn, w, h, 0.07, 0.10, frame)
		box(centre + turn * Vector3(0, h * 0.48, 0.05), Vector3(0.05, h * 0.92, 0.05), frame, turn, 0.0)
		box(centre + turn * Vector3(0, h * 0.42, 0.05), Vector3(w, 0.05, 0.05), frame, turn, 0.0)
		if sill:
			box(centre + turn * Vector3(0, -0.06, 0.10), Vector3(w + 0.3, 0.11, 0.28), frame.lightened(0.1), turn))


## A raised band round an arched opening.
func rim(centre: Vector3, turn: Basis, w: float, h: float, thick: float, deep: float, col: Color, pointed := 0.0, sides := 5) -> void:
	var pts := []
	var rad := []
	for p in arch_line(w + thick, h + thick * 0.5, 8, pointed):
		pts.append(centre + turn * Vector3(p.x, p.y, deep * 0.4))
		rad.append(thick)
	tube(pts, rad, col, sides)


## An arched door of planks with gold bands and a round knob, a step before it.
func door(centre: Vector3, turn: Basis, w: float, h: float, col := TIMBER, trim := TRIM_GOLD, frame := ROCK) -> void:
	of(PAINT, func() -> void:
		panel(centre + turn * Vector3(0, 0, 0.03), turn, w, h, col.lightened(0.1), col.darkened(0.15))
		for x in [-0.25, 0.0, 0.25]:
			box(centre + turn * Vector3(x * w, h * 0.42, 0.045), Vector3(0.035, h * 0.8, 0.02), col.darkened(0.35), turn, 0.0)
		rim(centre, turn, w, h, 0.13, 0.12, frame)
		box(centre + turn * Vector3(0, 0.07, 0.38), Vector3(w + 0.7, 0.14, 0.75), frame.lightened(0.1), turn))
	of(GOLD, func() -> void:
		for y in [0.24, 0.62]:
			box(centre + turn * Vector3(0, h * y, 0.06), Vector3(w * 0.92, 0.07, 0.03), trim, turn, 0.0)
		ball(centre + turn * Vector3(w * 0.32, h * 0.42, 0.1), Vector3.ONE * 0.12, trim, Color(0, 0, 0, 0), 6, 4))


# --- Lights, crystals, magic ------------------------------------------------------------------

## A six-sided crystal standing on `foot`, leaning with `turn`.
func crystal(foot: Vector3, r: float, h: float, col: Color, turn := Basis.IDENTITY, sides := 6) -> void:
	of(CRYSTAL, func() -> void: lathe(foot, [[r * 0.55, 0.0], [r, h * 0.62], [0.0, h]], col.darkened(0.12), sides, col.lightened(0.45), true, turn))


## A crystal standing in the air, pointed at both ends.
func shard(centre: Vector3, r: float, h: float, col: Color, turn := Basis.IDENTITY, sides := 6) -> void:
	of(CRYSTAL, func() -> void: lathe(centre, [[0.0, -h * 0.5], [r, h * 0.08], [0.0, h * 0.5]], col.darkened(0.1), sides, col.lightened(0.45), true, turn))


## A lamp post of twisted gold with a crystal in a cage of leaves; its flame is marked.
func lamp(foot: Vector3, h := 3.4, col := WARM_LIGHT, metal := Color("6a5a86")) -> void:
	of(PAINT, func() -> void:
		lathe(foot, [[0.30, 0.0], [0.32, 0.14], [0.16, 0.3], [0.075, 0.5], [0.06, h * 0.9]], metal, 7, metal.lightened(0.15)))
	of(GOLD, func() -> void:
		lathe(foot + Vector3(0, h * 0.9, 0), [[0.05, 0.0], [0.2, 0.05], [0.22, 0.1], [0.08, 0.14]], TRIM_GOLD, 7)
		for i in 3:
			var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 3.0)
			tube([foot + Vector3(0, h * 0.93, 0) + out * 0.16, foot + Vector3(0, h * 0.93 + 0.28, 0) + out * 0.27, foot + Vector3(0, h * 0.93 + 0.62, 0) + out * 0.05], [0.028, 0.03, 0.02], TRIM_GOLD, 4))
	of(MAGIC, func() -> void: ball(foot + Vector3(0, h * 0.93 + 0.29, 0), Vector3(0.32, 0.42, 0.32), col.lightened(0.25), col, 7, 5))
	light(foot + Vector3(0, h * 0.93 + 0.29, 0), col, 1.0)


## A small hanging lantern (its hook at `hook`).
func lantern(hook: Vector3, col := WARM_LIGHT, size := 1.0, metal := TRIM_GOLD) -> void:
	of(PAINT, func() -> void: post(hook, hook + Vector3(0, -0.28, 0) * size, 0.014, 0.014, TIMBER_LOW, 3))
	of(GOLD, func() -> void:
		lathe(hook + Vector3(0, -0.4, 0) * size, [[0.17 * size, 0.0], [0.03 * size, 0.13 * size]], metal, 6)
		lathe(hook + Vector3(0, -0.78, 0) * size, [[0.04 * size, 0.0], [0.13 * size, 0.05 * size]], metal, 6))
	of(MAGIC, func() -> void: ball(hook + Vector3(0, -0.56, 0) * size, Vector3(0.3, 0.34, 0.3) * size, col.lightened(0.2), col, 7, 4))
	light(hook + Vector3(0, -0.56, 0) * size, col, 0.7 * size)


## A line of small bright flags (or bulbs, `bulbs`) sagging from a to b.
func bunting(a: Vector3, b: Vector3, cols: Array, sag := 0.8, bulbs := false) -> void:
	var n := maxi(4, int(a.distance_to(b) / 0.75))
	var pts := []
	var rad := []
	for i in n + 1:
		var t := float(i) / n
		pts.append(a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0))
		rad.append(0.016)
	of(PAINT, func() -> void: tube(pts, rad, TIMBER_LOW, 3))
	var side := (b - a).normalized()
	for i in n:
		var p: Vector3 = (pts[i] as Vector3).lerp(pts[i + 1], 0.5)
		var col: Color = cols[i % cols.size()]
		if bulbs:
			of(MAGIC, func() -> void: ball(p - Vector3(0, 0.1, 0), Vector3.ONE * 0.17, col.lightened(0.15), col, 6, 4))
			continue
		var was := sway
		sway = 1.2
		of(PAINT, func() -> void: tri(p - side * 0.2, p + side * 0.2, p - Vector3(0, 0.42, 0), col, col, col.lightened(0.25)))
		sway = was


## A long banner hung from `top` (its rod's middle), facing `turn`'s +z, swallow-tailed.
func banner(top: Vector3, turn: Basis, w: float, h: float, col: Color, trim := TRIM_GOLD) -> void:
	var rows := 5
	var base := v.size()
	var normal := turn * Vector3(0, 0, 1)
	var was := kind
	kind = PAINT
	for j in rows + 1:
		var t := float(j) / rows
		for i in 5:
			var s := float(i) / 4.0 * 2.0 - 1.0
			var tail := 0.22 * h * absf(s) * t * t
			_p(top + turn * Vector3(s * w * 0.5, -h * t * 0.86 - tail, 0.02), normal, trim if absf(s) > 0.9 else col.lerp(col.lightened(0.18), t), Vector2.ZERO, t * 1.6)
	for j in rows:
		for i in 4:
			var q := base + j * 5 + i
			_face(q, q + 1, q + 6, q + 5)
	kind = GOLD
	post(top + turn * Vector3(-w * 0.5 - 0.12, 0, 0), top + turn * Vector3(w * 0.5 + 0.12, 0, 0), 0.035, 0.035, trim, 5)
	for s: float in [-1.0, 1.0]:
		ball(top + turn * Vector3(s * (w * 0.5 + 0.14), 0, 0), Vector3.ONE * 0.12, trim, Color(0, 0, 0, 0), 5, 4)
	kind = was


# --- Plants -----------------------------------------------------------------------------------

## A cloud of leaves; `dense` leaves across a metre.
func foliage(centre: Vector3, size: Vector3, col: Color, low := Color(0, 0, 0, 0), dense := 2.2, phase := 0.0, sides := 9, rows := 6) -> void:
	var was := leaf
	var free := sway
	leaf = Vector2(roundf(size.x * PI * 0.5 * dense), roundf(size.y * 0.8 * dense))
	sway = maxf(sway, 1.0)
	of(LEAF, func() -> void: ball(centre, size, col, col.darkened(0.34) if low.a == 0.0 else low, sides, rows, Basis(Vector3.UP, phase), 0.10, phase))
	leaf = was
	sway = free


## A storybook tree: a bent trunk, `puffs` clouds of leaves in `col` (dark) to `top` (light).
func tree(foot: Vector3, h: float, col: Color, top: Color, turn := 0.0, puffs := 4, bark := BARK) -> void:
	var side := Vector3(cos(turn), 0, sin(turn))
	of(PAINT, func() -> void: tube([foot, foot + Vector3(0, h * 0.22, 0) + side * h * 0.05, foot + Vector3(0, h * 0.5, 0) - side * h * 0.02, foot + Vector3(0, h * 0.72, 0)], [h * 0.085, h * 0.055, h * 0.042, h * 0.02], bark, 7, bark.lightened(0.12)))
	foliage(foot + Vector3(0, h * 0.80, 0), Vector3(h * 0.50, h * 0.44, h * 0.50), top, col, 2.2, turn)
	for i in puffs:
		var a := turn + TAU * i / puffs
		foliage(foot + Vector3(cos(a) * h * 0.23, h * (0.60 + 0.07 * sin(a * 3.0)), sin(a) * h * 0.23), Vector3.ONE * h * (0.36 + 0.04 * cos(a * 2.0)), col.lerp(top, 0.55), col, 2.2, a, 8, 5)


## A mushroom: stem, spotted cap (`spots` "" none), gills under it.
func mushroom(foot: Vector3, r: float, h: float, cap: Color, spots := Color("fff6e6"), glow := false, turn := 0.0) -> void:
	of(PAINT, func() -> void:
		lathe(foot, [[r * 0.34, 0.0], [r * 0.24, h * 0.3], [r * 0.20, h * 0.72]], IVORY.darkened(0.06), 8, IVORY)
		lathe(foot + Vector3(0, h * 0.70, 0), [[r * 0.2, 0.02], [r * 0.96, 0.0]], Color("f2d9c4"), 12, Color(0, 0, 0, 0), true, Basis.IDENTITY, Vector2(0, 0)))
	of(MAGIC if glow else PAINT, func() -> void:
		lathe(foot + Vector3(0, h * 0.70, 0), [[r * 0.96, 0.0], [r, r * 0.12], [r * 0.86, r * 0.42], [r * 0.5, r * 0.68], [0.0, r * 0.78]], cap.darkened(0.1), 12, cap.lightened(0.14)))
	if spots.a > 0.0:
		of(PAINT, func() -> void:
			for i in 7:
				var a := turn + TAU * i / 7.0
				var up := 0.42 if i % 2 else 0.66
				var out := 0.84 if i % 2 else 0.5
				ball(foot + Vector3(cos(a) * r * out, h * 0.70 + r * up, sin(a) * r * out), Vector3(0.24, 0.12, 0.24) * r, spots, spots, 6, 3, Basis(Vector3(-sin(a), 0, cos(a)), -0.9 if i % 2 else -0.5)))


## A flower of `petals` petals facing `turn`'s +y.
func flower(centre: Vector3, r: float, col: Color, heart := Color("ffe27a"), turn := Basis.IDENTITY, petals := 5) -> void:
	of(PAINT, func() -> void:
		for i in petals:
			var a := TAU * i / petals
			var out := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-sin(a), 0, cos(a)) * r * 0.42
			var base := centre
			tri(base, centre + turn * (out * r * 0.62 - side + Vector3(0, r * 0.22, 0)), centre + turn * (out * r + Vector3(0, r * 0.12, 0)), col.darkened(0.12), col, col.lightened(0.22))
			tri(base, centre + turn * (out * r + Vector3(0, r * 0.12, 0)), centre + turn * (out * r * 0.62 + side + Vector3(0, r * 0.22, 0)), col.darkened(0.12), col.lightened(0.22), col)
		ball(centre + turn * Vector3(0, r * 0.1, 0), Vector3.ONE * r * 0.42, heart, heart.darkened(0.15), 6, 4))


## A tuft of `n` flowers on stems.
func flowers(foot: Vector3, spread: float, cols: Array, n := 6, h := 0.5, seed_value := 0) -> void:
	for i in n:
		var a := float(i) * 2.4 + seed_value
		var out := Vector3(cos(a), 0, sin(a)) * spread * sqrt((i + 0.5) / n)
		var top := foot + out + Vector3(0, h * (0.75 + 0.35 * sin(a * 5.0)), 0)
		of(PAINT, func() -> void: post(foot + out * 0.8, top, 0.022, 0.016, GRASS_LOW, 3))
		flower(top, 0.15 + 0.04 * cos(a * 3.0), cols[i % cols.size()], Color("ffe27a"), Basis(Vector3(sin(a), 0, -cos(a)), 0.35))


## A curtain of blossom hanging `long` below `from`..`to` (wisteria): strands of leaves.
func wisteria(from: Vector3, to: Vector3, long: float, col: Color, tip: Color, strands := 6) -> void:
	var free := sway
	sway = 1.5
	for i in strands:
		var p := from.lerp(to, (i + 0.5) / strands)
		var l := long * (0.7 + 0.3 * sin(i * 2.7 + from.x))
		foliage(p - Vector3(0, l * 0.5, 0), Vector3(0.34, l, 0.34), col, tip, 5.0, i * 1.3, 5, 5)
	sway = free


# --- Furniture --------------------------------------------------------------------------------

## A round flower bed with a marble rim.
func flower_bed(centre: Vector3, r: float, cols: Array, seed_value := 0) -> void:
	of(PAINT, func() -> void: lathe(centre, [[r + 0.16, 0.0], [r + 0.16, 0.24], [r, 0.30], [r - 0.06, 0.18]], MARBLE_LOW, 14, MARBLE))
	foliage(centre + Vector3(0, 0.14, 0), Vector3(r * 1.9, 0.42, r * 1.9), GRASS, GRASS_LOW, 3.0, seed_value, 10, 4)
	flowers(centre + Vector3(0, 0.18, 0), r * 0.82, cols, int(6 + r * 5), 0.36, seed_value)


func bench(centre: Vector3, turn: Basis, w := 2.0, col := TIMBER) -> void:
	of(PAINT, func() -> void:
		box(centre + turn * Vector3(0, 0.46, 0), Vector3(w, 0.09, 0.5), col, turn)
		box(centre + turn * Vector3(0, 0.82, -0.24), Vector3(w, 0.32, 0.07), col.lightened(0.06), turn)
		for s: float in [-1.0, 1.0]:
			box(centre + turn * Vector3(s * w * 0.42, 0.23, 0), Vector3(0.12, 0.46, 0.44), col.darkened(0.25), turn))


func barrel(foot: Vector3, r := 0.4, h := 0.95, col := TIMBER) -> void:
	tower(foot, [[r * 0.82, 0.0], [r, h * 0.5], [r * 0.82, h]], col, WOOD, 9)
	of(PAINT, func() -> void: lathe(foot + Vector3(0, h, 0), [[r * 0.82, 0.0], [0.0, 0.01]], col.darkened(0.2), 9))
	of(GOLD, func() -> void:
		for y in [0.2, 0.8]:
			lathe(foot, [[r * 0.94, h * y - 0.03], [r * 0.96, h * y + 0.03]], TRIM_GOLD.darkened(0.25), 9))


func crate(foot: Vector3, size: float, turn := 0.0, col := TIMBER) -> void:
	on(foot, turn, func() -> void: block(Vector3(0, size * 0.5, 0), Vector3.ONE * size, col.lightened(0.12), WOOD))


## A low rail from a to b on turned posts.
func rail(a: Vector3, b: Vector3, h := 0.9, col := IVORY, trim := TRIM_GOLD) -> void:
	var n := maxi(1, int(round(a.distance_to(b) / 1.8)))
	of(PAINT, func() -> void:
		for i in n + 1:
			lathe(a.lerp(b, float(i) / n), [[0.12, 0.0], [0.07, 0.12], [0.09, h * 0.5], [0.06, h * 0.9]], col, 6)
		tube([a + Vector3(0, h * 0.86, 0), b + Vector3(0, h * 0.86, 0)], [0.055, 0.055], col, 5)
		tube([a + Vector3(0, h * 0.4, 0), b + Vector3(0, h * 0.4, 0)], [0.035, 0.035], col, 4))
	of(GOLD, func() -> void:
		for i in n + 1:
			ball(a.lerp(b, float(i) / n) + Vector3(0, h, 0), Vector3.ONE * 0.18, trim, Color(0, 0, 0, 0), 6, 4))


## An arch across the way: two pillars at x ±w/2 and a band over them, `h` high inside.
func arch(centre: Vector3, turn: Basis, w: float, h: float, thick: float, col: Color, k := PAINT, pointed := 0.0) -> void:
	var line := arch_line(w + thick, h + thick * 0.5, 12, pointed)
	var pts := []
	var rad := []
	for p in line:
		pts.append(centre + turn * Vector3(p.x, p.y, 0))
		rad.append(thick * 0.5)
	of(k, func() -> void: tube(pts, rad, col, 7))


static var _material: ShaderMaterial
static var _open: ShaderMaterial


## The one material everything in the town is drawn with; `open`: the one for what stands
## over a way (an arch, a crown of leaves), with a hole where it would hide the hero.
static func material(open := false) -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = load("res://shaders/town.gdshader")
	if open and _open == null:
		var shader := Shader.new()
		shader.code = "#define SEE_HERO\n" + _material.shader.code
		_open = ShaderMaterial.new()
		_open.shader = shader
	return _open if open else _material


## Joins the corners a piece's shapes share (same place, colour and normal) before a mesh is
## made: about a fifth fewer to hold and to draw, some milliseconds more to build.
static var weld := false


## Packed as imported models are (MeshLean: 24 bytes a corner instead of 40): the whole town
## stays in a phone's memory.
func mesh() -> ArrayMesh:
	if v.is_empty():
		return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_COLOR] = c
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = ix
	if weld:
		var tool := SurfaceTool.new()
		tool.create_from_arrays(arrays)
		tool.deindex()
		tool.index()
		arrays = tool.commit_to_arrays()
	var out := MeshLean.pack(arrays)
	out.surface_set_material(0, material())
	return out
