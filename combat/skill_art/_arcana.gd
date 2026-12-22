extends RefCounted
## Shared pieces of the Summoner's, the Assassin's and the Dark Lord's regular skills
## (combat/skill_art/<skill id>.gd, their class kits _grove, _shade, _lord). Cosmetic only.
## On top of the arcane team kit (_mystic.gd: who casts, how many roots they may open, the
## watch that clears them) with two materials of its own:
##   toon()  solid storybook objects: two-tone light and an ink outline baked in the mesh,
##           each piece popping out of its own foot (arcana_toon)
##   ink()   painted strokes: slashes, beams and ribbons swept on and wiped off (arcana_ink)
##   paint() flat prints on the ground (god_arcane_veil)
## So daylight on bright grass shows shapes, not glow. One layer is one draw whatever it
## holds; the first layers of a root are the ones a companion's lighter cast keeps.
const K := preload("res://combat/god_art/_kit_arcane.gd")
const M := preload("res://combat/skill_art/_mystic.gd")
const TOON := preload("res://shaders/arcana_toon.gdshader")
const INK := preload("res://shaders/arcana_ink.gdshader")
const LITE_LAYERS := 3
const FLAT := Vector3(-PI / 2, 0, 0)
## Options that are the layer's own (StarSkillArt); every other key is a shader uniform.
const STYLE := ["initial", "grow_time", "fade_in", "decay", "delay", "spin", "travel", "accelerate", "face_camera", "front", "priority", "pulse", "turn", "orbit", "orbit_speed", "cull"]


# ---------------------------------------------------------------------------
# Roots and layers
# ---------------------------------------------------------------------------
static func windup(parent: Node3D, skill: Dictionary, origin: Vector3, aim: Vector3, visual: HeroVisual) -> M.Cast:
	return M.windup(parent, skill, origin, aim, visual)


static func release(parent: Node3D, skill: Dictionary, center: Vector3, origin: Vector3) -> M.Cast:
	return M.release(parent, skill, center, origin)


## The wind-up's root on the caster ([param linger] past the release, so its pieces are
## taken over by the release without a gap).
static func gather(c: M.Cast, duration: float, linger := 0.08) -> StarSkillArt:
	return named(c, c.open(c.origin, maxf(duration, 0.12) + linger, "Windup", c.caster), "windup")


static func open(c: M.Cast, at: Vector3, seconds: float, tag: String, follow: Node3D = null) -> StarSkillArt:
	return named(c, c.open(at, seconds, tag, follow), tag.to_snake_case())


static func named(c: M.Cast, art: StarSkillArt, tag: String) -> StarSkillArt:
	if art:
		art.name = "Skill_%s_%s" % [c.id, tag]
		art.set_meta("lite", c.lite)
	return art


## A one-root beat with the world's own axes (a flight, a link, a hit).
static func beat(parent: Node3D, skill: Dictionary, at: Vector3, seconds: float, tag: String) -> StarSkillArt:
	var c := M.beat(parent, skill, at)
	var art := open(c, at, seconds, tag)
	if art:
		art.rotation = Vector3.ZERO
	return art


## Whether this link (all of a cast's come in one frame) is drawn: every one for the player's
## own hero, the first two for anyone else.
static func link_ok(skill: Dictionary) -> bool:
	return VfxBudget.for_hero() or M.contact_ok(String(skill.id) + "/link", 60, 2)


## Whether this one of a volley is drawn: all for the player's own hero, the first two for
## anyone else. A flight left out returns its parent (drawn by nobody: null would call the
## old shared body in).
static func fly_ok(skill: Dictionary) -> bool:
	return VfxBudget.for_hero() or M.contact_ok(String(skill.id) + "/fly", 400, 2)


## How long a carrier's root outlives its flight: [param tail] seconds for the player's own
## hero (its trail fades), nothing for anyone else (a volley of them stays light).
static func linger(tail: float) -> float:
	return tail if VfxBudget.for_hero() else 0.02


static func _put(art: StarSkillArt, shader: Shader, mesh: Mesh, at: Vector3, size: Vector3, angles: Vector3, seconds: float, options: Dictionary, base: Dictionary) -> ShaderMaterial:
	if art == null or (bool(art.get_meta("lite", false)) and art.layers.size() >= LITE_LAYERS):
		return null
	var style := {"initial": 1.0, "fade_in": 0.001, "decay": 0.78, "cull": 6.0}
	var params := base.duplicate()
	for key in options:
		if key in STYLE:
			style[key] = options[key]
		else:
			params[key] = options[key]
	return K.put(art, shader, mesh, "Piece%d" % art.layers.size(), at, size, angles, seconds, style, params)


static func toon(art: StarSkillArt, mesh: Mesh, at: Vector3, size: Variant, angles: Vector3, seconds: float, options := {}) -> ShaderMaterial:
	return _put(art, TOON, mesh, at, _v(size), angles, seconds, options, {"rim": 0.3, "rim_color": Color("fff6dc"), "shadow_tint": Color(0.6, 0.55, 0.78), "pop": 0.16})


static func ink(art: StarSkillArt, mesh: Mesh, pal: Dictionary, at: Vector3, size: Variant, angles: Vector3, seconds: float, options := {}) -> ShaderMaterial:
	return _put(art, INK, mesh, at, _v(size), angles, seconds, options, pal)


static func paint(art: StarSkillArt, mesh: Mesh, at: Vector3, size: Variant, seconds: float, options := {}) -> ShaderMaterial:
	return _put(art, K.VEIL, mesh, at, _v(size), options.get("angles", Vector3.ZERO), seconds, _without({"priority": -1, "initial": 0.3, "grow_time": 0.25, "decay": 0.6}.merged(options, true), "angles"), {})


## Additive light, as an accent only.
static func glow(art: StarSkillArt, tone: Color, at: Vector3, size: Variant, seconds: float, options := {}) -> ShaderMaterial:
	return _put(art, K.GLOW, K.sprite(), at, _v(size), Vector3.ZERO, seconds, options, {"tint": tone, "radial": 1.8, "billboard": true})


static func _v(size: Variant) -> Vector3:
	return size if size is Vector3 else Vector3.ONE * float(size)


static func _without(d: Dictionary, key: String) -> Dictionary:
	d.erase(key)
	return d


## A stretch of [param mesh] (0..1 along +Z) from [param from] to [param to] (world).
static func lay(from: Vector3, to: Vector3) -> Array:
	var d := to - from
	return [M.toward(d), d.length()]


## The way to the camera in [param art]'s space, flat: a tall piece stands behind the
## action (minus this) and shows its face to the player.
static func eye(art: StarSkillArt) -> Vector3:
	var away := M.away(art) if art else Vector3.FORWARD
	return (art.global_basis.inverse() * -away).normalized() if art else Vector3.BACK


static func yaw_to_eye(art: StarSkillArt) -> float:
	var d := eye(art)
	return atan2(d.x, d.z)


# ---------------------------------------------------------------------------
# Mesh builder: every piece has a foot (pivot), a delay and an ink shell
# ---------------------------------------------------------------------------
static func mesh(key: String, build: Callable) -> ArrayMesh:
	return K.cached("arcana_" + key, func():
		var b := K.Builder.new()
		b.phase = 0.0
		b.customs = true
		build.call(b)
		return b.mesh())


## A flat print: colours keep their own alpha.
static func flat_mesh(key: String, build: Callable) -> ArrayMesh:
	return K.cached("arcana_" + key, func():
		var b := K.Builder.new()
		build.call(b)
		return b.mesh())


static func rng(seed_value: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	return r


static func ring_dir(i: float, n: float) -> Vector3:
	var a := TAU * i / n
	return Vector3(sin(a), 0, cos(a))


## The next pieces stand on [param at] and pop out of it after [param wait] seconds.
static func foot(b: K.Builder, at: Vector3, wait := 0.0) -> void:
	b.pivot = at
	b.wait = wait


## An ink shell round everything added since ([param v0], [param ix0]), [param width] thick.
## [param weld]: faceted pieces share their corners' normals so the line has no gaps.
static func shell(b: K.Builder, v0: int, ix0: int, width: float, col: Color, weld := false) -> void:
	var v1 := b.v.size()
	var ix1 := b.ix.size()
	var normal := {}
	if weld:
		for i in range(v0, v1):
			var key := (b.v[i] * 500.0).round()
			normal[key] = normal.get(key, Vector3.ZERO) + b.n[i]
	for i in range(v0, v1):
		var nor: Vector3 = b.n[i]
		if weld:
			nor = (normal[(b.v[i] * 500.0).round()] as Vector3)
			nor = nor.normalized() if nor.length_squared() > 0.0001 else b.n[i]
		b.v.append(b.v[i] + nor * width)
		b.n.append(nor)
		b.c.append(Color(col, b.c[i].a))
		b.uv.append(b.uv[i])
		b.uv2.append(Vector2(-1.0, b.uv2[i].y))
		for k in 4: b.c0.append(b.c0[i * 4 + k])
		for k in 4: b.c1.append(b.c1[i * 4 + k])
	var move := v1 - v0
	var k := ix0
	while k < ix1:
		var p := b.ix[k]
		var q := b.ix[k + 1]
		var r := b.ix[k + 2]
		var g := (b.v[q] - b.v[p]).cross(b.v[r] - b.v[p])
		if g.dot(b.n[p] + b.n[q] + b.n[r]) > 0.0:
			b.tri(p + move, r + move, q + move)
		else:
			b.tri(p + move, q + move, r + move)
		k += 3


## Half-widths of a frond along its length.
static func _wide(shape: String, f: float) -> float:
	match shape:
		"petal": return pow(maxf(sin(PI * pow(f, 1.45)), 0.0), 0.62)
		"round": return sqrt(maxf(sin(PI * f), 0.0))
		"blade": return f / 0.1 if f < 0.1 else 1.0 - pow((f - 0.1) / 0.9, 1.7)
		"fang": return 1.0 - pow(f, 1.4)
	return pow(maxf(sin(PI * pow(f, 0.72)), 0.0), 0.9)


## A leaf / petal / flat blade from the origin along +Y facing +Z: an ink border, a body
## from [param low] to [param high] and a lighter rib. [param curl]: radians it bends
## towards +Z on its way; [param fold]: how far its sides stand up from the rib.
static func frond(b: K.Builder, xf: Transform3D, length: float, width: float, low: Color, high: Color, edge: Color, shape := "leaf", curl := 0.0, fold := 0.25, rows := 7, border := 0.22) -> void:
	var before := b.xf
	b.xf = before * xf
	var base := b.v.size()
	var y := 0.0
	var z := 0.0
	var cols := [-1.0, border - 1.0, border - 1.0, 0.0, 1.0 - border, 1.0 - border, 1.0]
	for k in rows + 1:
		var f := float(k) / rows
		var turn := curl * f
		if k > 0:
			y += cos(turn) * length / rows
			z += sin(turn) * length / rows
		var w := width * _wide(shape, f)
		var tone := low.lerp(high, f)
		var up := Vector3(0, -sin(turn), cos(turn))
		for j in 7:
			var x: float = cols[j]
			var col := edge if j in [0, 1, 5, 6] else (tone.lerp(Color.WHITE, 0.22) if j == 3 else tone)
			b.pt(Vector3(x * w, y, z) + up * absf(x) * w * fold, (up + Vector3(-x * fold * 1.6, 0, 0)).normalized(), col, Vector2(f, x * 0.5 + 0.5))
	for k in rows:
		for j in 6:
			if j == 1 or j == 4: continue
			var a := base + k * 7 + j
			b.tri(a, a + 1, a + 8); b.tri(a, a + 8, a + 7)
	b.xf = before


## A vine / horn / tail along [param points] ([param r0] to [param r1] thick), lit on top,
## with its ink shell. It can grow along itself: COLOR.a runs [param from]..[param to].
static func vine(b: K.Builder, points: Array, r0: float, r1: float, top: Color, under: Color, line: Color, width := 0.02, steps := 5, sides := 7, from := 0.0, to := 1.0, belly := 0.0) -> Array:
	var path := Array(K.smooth(points, steps))
	var base := b.v.size()
	var ix0 := b.ix.size()
	var last := path.size() - 1
	var keep := b.pivot
	var side := Vector3.ZERO
	for i in path.size():
		var f := float(i) / last
		var here: Vector3 = path[i]
		var t := ((path[mini(i + 1, last)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		# The frame is carried along the path, so a loop never twists.
		side = side.slide(t).normalized() if side != Vector3.ZERO else (Vector3.UP if absf(t.y) < 0.9 else Vector3.RIGHT).cross(t).normalized()
		var up := t.cross(side).normalized()
		var r := lerpf(r0, r1, f) + belly * sin(PI * f)
		b.pivot = b.xf * here
		b.phase = lerpf(from, to, f)
		for j in sides + 1:
			var a := TAU * j / float(sides)
			var d := side * cos(a) + up * sin(a)
			b.pt(here + d * r, d, under.lerp(top, smoothstep(-0.35, 0.35, d.y)), Vector2(f, float(j) / sides))
	for i in last:
		for j in sides:
			var a := base + i * (sides + 1) + j
			var c := a + sides + 1
			b.tri(a, a + 1, c + 1); b.tri(a, c + 1, c)
	shell(b, base, ix0, width, line)
	b.pivot = keep
	b.phase = 0.0
	return path


## A solid thorn / horn / tooth with its ink line.
static func spike(b: K.Builder, base_at: Vector3, tip: Vector3, radius: float, low: Color, high: Color, line: Color, width := 0.02, sides := 6) -> void:
	var v0 := b.v.size()
	var ix0 := b.ix.size()
	b.tube([base_at, base_at.lerp(tip, 0.45), tip], [radius, radius * 0.68, 0.004], sides, [low, low.lerp(high, 0.45), high], Vector3.UP, false)
	shell(b, v0, ix0, width, line)


static func orb(b: K.Builder, at: Vector3, radius: Vector3, top: Color, under: Color, line: Color, width := 0.02, lon := 10, lat := 7) -> void:
	var v0 := b.v.size()
	var ix0 := b.ix.size()
	b.ball(at, radius, top, under, lon, lat)
	shell(b, v0, ix0, width, line)


static func solid_gem(b: K.Builder, at: Vector3, half: Vector3, col: Color, tip: Color, line: Color, width := 0.02, sides := 4) -> void:
	var v0 := b.v.size()
	var ix0 := b.ix.size()
	b.gem(at, half, col, tip, sides)
	shell(b, v0, ix0, width, line, true)


## A cartoon hit: a spiky star in XY of [param spikes] uneven points (radius 1), an ink
## line, a coloured body and a pale heart, one flat layer over the other.
static func pow_star(key: String, heart: Color, body: Color, line: Color, spikes := 8, sharp := 0.42) -> ArrayMesh:
	return mesh("pow_" + key, func(b: K.Builder):
		b.emit = 1.0
		var layers := [[1.0, 0.0, line], [0.86, 0.02, body], [0.5, 0.04, heart]]
		for layer in layers:
			var pts := [Vector3(0, 0, layer[1])]
			for j in spikes * 2 + 1:
				var a := TAU * (j % (spikes * 2)) / float(spikes * 2)
				var r: float = layer[0]
				if j % 2 == 1: r *= sharp
				elif (j / 2) % 2 == 1: r *= 0.74
				pts.append(Vector3(sin(a) * r, cos(a) * r, layer[1]))
			b.fan(pts, layer[2]))


# ---------------------------------------------------------------------------
# Strokes (UV.x along, UV.y across): arcs, beams, ribbons
# ---------------------------------------------------------------------------
## A crescent in the XZ plane, radius 1 at its cutting edge, [param width] deep in the
## middle, from angle [param a0] to [param a1] (0 is +Z), swept in that order.
static func arc(key: String, a0: float, a1: float, width := 0.4, rise := 0.0, segs := 28) -> ArrayMesh:
	return flat_mesh("arc_" + key, func(b: K.Builder):
		for i in segs + 1:
			var f := float(i) / segs
			var a := lerpf(a0, a1, f)
			var d := Vector3(sin(a), 0, cos(a))
			var w := width * pow(maxf(sin(PI * pow(f, 0.62)), 0.0), 0.8)
			var up := Vector3.UP * rise * (f - 0.5)
			for j in 3:
				b.pt(d * (1.0 - w * (1.0 - j * 0.5)) + up, Vector3.UP, Color(1, 1, 1, 0), Vector2(f, j * 0.5))
		for i in segs:
			for j in 2:
				var a := i * 3 + j
				b.tri(a, a + 1, a + 4); b.tri(a, a + 4, a + 3))


## A straight stroke along +Z 0..1, 1 wide in the middle, pointed at both ends: two
## crossed blades, so it reads from any side.
static func dash(key: String, point := 0.6, crossed := true) -> ArrayMesh:
	return flat_mesh("dash_" + key, func(b: K.Builder):
		for plane in (2 if crossed else 1):
			var side := Vector3.RIGHT if plane == 0 else Vector3.UP
			var base := b.v.size()
			var segs := 14
			for i in segs + 1:
				var f := float(i) / segs
				var w := 0.5 * pow(maxf(sin(PI * pow(f, point)), 0.0), 0.75)
				for j in 3:
					b.pt(Vector3.BACK * f + side * w * (j - 1.0), Vector3.UP, Color(1, 1, 1, 0), Vector2(f, j * 0.5))
			for i in segs:
				for j in 2:
					var a := base + i * 3 + j
					b.tri(a, a + 1, a + 4); b.tri(a, a + 4, a + 3))


## Ribbons winding up round Y (radius 1 at the foot, height 1), [param arms] of them.
static func coil(key: String, arms := 2, turns := 1.0, top_radius := 0.75, width := 0.055, from := 0.0) -> ArrayMesh:
	return flat_mesh("coil_" + key, func(b: K.Builder):
		for arm in arms:
			var base := b.v.size()
			var segs := 40
			for i in segs + 1:
				var f := float(i) / segs
				var a := TAU * arm / float(arms) + f * TAU * turns
				var d := Vector3(sin(a), 0, cos(a)) * lerpf(1.0, top_radius, f)
				var w := width * pow(maxf(sin(PI * f), 0.0), 0.6)
				for j in 3:
					b.pt(d + Vector3.UP * (from + f * (1.0 - from) + w * (j - 1.0)), d.normalized(), Color(1, 1, 1, 0), Vector2(f, j * 0.5))
			for i in segs:
				for j in 2:
					var a := base + i * 3 + j
					b.tri(a, a + 1, a + 4); b.tri(a, a + 4, a + 3))


# ---------------------------------------------------------------------------
# Prints on the ground
# ---------------------------------------------------------------------------
## The rim of an area at its true radius (1): an ink line, a coloured band, [param teeth]
## little marks inside it, over a faint wash so the grass darkens under the show.
static func rim(b: K.Builder, line: Color, band: Color, wash: Color, teeth := 24, thick := 0.05) -> void:
	b.annulus(0.0, 0.7, 40, Color(wash, wash.a * 0.55), wash)
	b.annulus(0.7, 1.0 - thick, 48, wash, wash)
	b.annulus(1.0 - thick * 1.35, 1.0, 56, Color(line, 0.92), Color(line, 0.92), 0.006)
	b.annulus(1.0 - thick, 1.0 - thick * 0.4, 56, Color(band, 0.97), Color(band, 0.97), 0.012)
	for i in teeth:
		var out := ring_dir(i, teeth)
		var side := Vector3(out.z, 0, -out.x) * 0.05
		var r := 1.0 - thick * 1.3
		b.tri3(out * r - side + Vector3.UP * 0.01, out * r + side + Vector3.UP * 0.01, out * (r - 0.09) + Vector3.UP * 0.01, Color(line, 0.85))


## A ring of flat fronds lying from [param r0] to [param r1].
static func lying_ring(b: K.Builder, count: int, r0: float, r1: float, width: float, low: Color, high: Color, edge: Color, shape := "leaf", turn := 0.0, y := 0.015, twist := 0.0) -> void:
	for i in count:
		var out := ring_dir(i + turn, count)
		var along := out.rotated(Vector3.UP, twist)
		var side := Vector3.UP.cross(along).normalized()
		frond(b, Transform3D(Basis(side, along, Vector3.UP), out * r0 + Vector3.UP * y), r1 - r0, width, low, high, edge, shape, 0.0, 0.0, 6, 0.26)


# ---------------------------------------------------------------------------
# Placement and swarms
# ---------------------------------------------------------------------------
## A frond rooted at [param at] growing along [param out] raised [param lift] radians, its
## face up / inward (so a positive curl closes it like a cup).
static func rooted(out: Vector3, at: Vector3, lift: float, roll := 0.0, size := 1.0) -> Transform3D:
	var y := out * cos(lift) + Vector3.UP * sin(lift)
	var z := Vector3.UP * cos(lift) - out * sin(lift)
	var basis := Basis(y.cross(z), y, z)
	if roll != 0.0: basis = basis.rotated(y, roll)
	return Transform3D(basis.scaled(Vector3.ONE * size), at)


## Leaves, petals, feathers or splinters thrown out of a small ball (burst): [param tones]
## is a list of [low, high, edge].
static func flurry(key: String, tones: Array, count := 16, speed := 5.0, rise := 3.0, size := 0.4, shape := "leaf", wide := 0.24, reach := 0.35, seed_value := 71) -> ArrayMesh:
	return mesh("flurry_" + key, func(b: K.Builder):
		var r := rng(seed_value)
		for i in count:
			var out := ring_dir(i + r.randf_range(-0.4, 0.4), count)
			var pick: Array = tones[i % tones.size()]
			var s := size * r.randf_range(0.7, 1.25)
			b.piece(out * reach * r.randf_range(0.2, 1.0) + Vector3.UP * r.randf_range(0.0, reach), out * speed * r.randf_range(0.5, 1.0) + Vector3.UP * rise * r.randf_range(0.35, 1.0), r.randf_range(0.0, 0.05), r.randf_range(3.0, 8.0), Basis.from_euler(Vector3(r.randf() * TAU, r.randf() * TAU, r.randf() * TAU)))
			frond(b, Transform3D(Basis.IDENTITY, Vector3(0, -s * 0.5, 0)), s, s * wide, pick[0], pick[1], pick[2], shape, 0.7, 0.3, 4, 0.3)
		b.xf = Transform3D.IDENTITY)


static func throw(art: StarSkillArt, swarm: Mesh, at: Vector3, size: Variant, seconds: float, options := {}) -> ShaderMaterial:
	return toon(art, swarm, at, size, options.get("angles", Vector3.ZERO), seconds, _without({"burst": 1.0, "gravity": 5.0, "drag": 1.8, "life": seconds, "decay": 0.9, "cull": 10.0}.merged(options, true), "angles"))


## Puffs of storybook cloud thrown out along the ground (burst).
static func puffs(key: String, top: Color, under: Color, line: Color, count := 12, speed := 5.0, size := 0.5, reach := 0.5) -> ArrayMesh:
	return mesh("puffs_" + key, func(b: K.Builder):
		var r := rng(23)
		for i in count:
			var out := ring_dir(i + r.randf_range(-0.25, 0.25), count)
			b.piece(out * reach + Vector3.UP * size * 0.4, out * speed * r.randf_range(0.7, 1.0) + Vector3.UP * r.randf_range(0.3, 1.2), r.randf_range(0.0, 0.05), 0.0)
			var s := size * r.randf_range(0.7, 1.2)
			for k in 3:
				var at := ring_dir(k + 0.4 * i, 3) * s * (0.62 if k else 0.3)
				orb(b, at + Vector3.UP * s * 0.18 * (2 - k), Vector3.ONE * s * (0.78 - 0.14 * k), top, under, line, 0.03, 8, 5)
		b.xf = Transform3D.IDENTITY)
