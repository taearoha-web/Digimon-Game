extends RefCounted
## What the จอมเวทย์ร่ม's star, god, ★500 and จตุรเทพ art have in common, on a GodRangedKit
## root: umbrellas that open, spin and fold, coloured rays, printed silk on the ground.
## Colours are alpha blended (SILK, god_veil), so the rainbow stays a rainbow in daylight.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const P := preload("res://combat/parasol_art/parasol_meshes.gd")
const M := preload("res://combat/parasol_art/star_meshes.gd")
const Fx := preload("res://combat/parasol_art/parasol_fx.gd")

const PINK_SILK := {"prism": 0.0, "c_a": Color("ff6a96"), "c_b": Color("ffb8d0")}
const ROSE_SILK := {"prism": 0.25, "c_a": Color("f0485a"), "c_b": Color("ff9ab8")}
const JADE_SILK := {"prism": 0.0, "c_a": Color("1fae84"), "c_b": Color("a4f5d4")}
const RAINBOW_SILK := {"prism": 1.0}
const AQUA_SILK := {"prism": 0.0, "c_a": Color("17a99a"), "c_b": Color("b4ffe9")}
const ROSE_LIGHT := {"c_core": Color("fffafc"), "c_mid": Color("ff9ab8"), "c_edge": Color("d83a60")}
const GOLD_LIGHT := {"c_core": Color("fffbe6"), "c_mid": Color("ffd878"), "c_edge": Color("d8862a")}
const WHITE_PETALS := {"tint_a": Color("ffffff"), "tint_b": Color("ffd6e4"), "tint_c": Color("ff9ab8"), "deep": Color("ff7aa0")}
const JADE_PETALS := {"tint_a": Color("7deec0"), "tint_b": Color("dcfff0"), "tint_c": Color("ffd878"), "deep": Color("1c9a72")}
const RED_PAPER := {"canopy_a": Color("f5485c"), "canopy_b": Color("c4213f")}
const PINK_PAPER := {"canopy_a": Color("ff9ab8"), "canopy_b": Color("f0688e")}
const JADE_PAPER := {"canopy_a": Color("35d6a0"), "canopy_b": Color("c8ffe6"), "rim_light": Color("c8ffe8"), "rim": 0.8}


## A transform whose +Y points along [param up] (an umbrella's tip, a flower's face).
static func aim(at: Vector3, up: Vector3, size: float) -> Transform3D:
	var y := up.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	return Transform3D(Basis(x, y, x.cross(y).normalized()).scaled(Vector3.ONE * size), at)


## Umbrellas of one mesh in one draw. [param data]: [transform, delay, spin (rad/s), hue 1..9
## or 0 for the look's own silk]; [param folds] the curve of "open" (0 shut, 1 wide).
static func umbrellas(g: K, data: Array, look: Dictionary, folds: Array, start: float, seconds: float, o := {}, kind := "parasol_lite") -> MultiMeshInstance3D:
	var xforms := []
	var customs := []
	for k in data.size():
		var d: Array = data[k]
		xforms.append(d[0])
		customs.append(Color(float(d[1]), K.rand(float(k) * 1.7), float(d[2]), float(d[3])))
	return g.swarm(P.get_mesh(kind), P.PAPER, look, xforms, customs, start, seconds, o.merged({"curves": {"open": folds}}))


## Rays of coloured light, one draw. [param data]: [from, to, width, colour, delay].
static func rays(g: K, data: Array, start: float, life: float, draw := 0.25, o := {}) -> void:
	var xforms := []
	var customs := []
	var last := 0.0
	for k in data.size():
		var d: Array = data[k]
		xforms.append(Fx.beam_xf(d[0], d[1], float(d[2])))
		customs.append(Color(float(d[4]), K.rand(float(k) * 2.3), 0, 0))
		last = maxf(last, float(d[4]))
	var node := g.swarm(K.mesh("beam"), P.SILK, {"mode": 0, "prism": 0.0, "c_a": Color.WHITE, "c_b": Color.WHITE, "p1": draw, "life": life}, xforms, customs, start, life + last, {"fin": 0.01, "fout": 0.05}.merged(o))
	if node:
		for k in data.size():
			node.multimesh.set_instance_color(k, data[k][3])


## Forked lightning in the colours of the bow, four draws at most. [param data]:
## [from, to, colour, delay, sideways reach (m)].
static func bolts(g: K, data: Array, start: float, life: float) -> void:
	for variant in 2:
		for core in [false, true]:
			var xforms := []
			var customs := []
			var hues := []
			var last := 0.0
			for k in data.size():
				if k % 2 != variant:
					continue
				var d: Array = data[k]
				var way := (d[1] as Vector3) - (d[0] as Vector3)
				var wide := float(d[4])
				xforms.append(aim(d[0], way, 1.0).scaled_local(Vector3(wide, way.length(), wide)).rotated_local(Vector3.UP, float(k) * 1.9))
				customs.append(Color(float(d[3]), K.rand(float(k) * 2.3), 0, 0))
				hues.append(Color.WHITE if core else d[2])
				last = maxf(last, float(d[3]))
			if xforms.is_empty():
				continue
			var node := g.swarm(M.get_mesh("fork%d%s" % [variant, "c" if core else ""]), P.SILK, {"mode": 0, "prism": 0.0, "c_a": Color.WHITE, "c_b": Color.WHITE, "p1": 0.14, "gain": 1.3, "life": life}, xforms, customs, start, life + last,
				{"fin": 0.01, "fout": 0.05, "priority": 7 if core else 6})
			if node:
				for i in hues.size():
					node.multimesh.set_instance_color(i, hues[i])


## A quad (or tube) of SILK: 2 the printed umbrella, 3 the bloom ring, 4 the arch, 5 a pool,
## 6 shafts of light on a column.
static func silk(g: K, mode: int, look: Dictionary, at: Vector3, size: Vector3, start: float, seconds: float, o := {}, angles := K.FLAT) -> void:
	var mesh := K.mesh("column") if mode == 6 else K.mesh("quad")
	g.add(mesh, P.SILK, look.merged({"mode": mode}), at, size, Vector3.ZERO if mode == 6 else angles, start, seconds, o)


## The umbrella printed on the ground opening under a target.
static func printed(g: K, at: Vector3, r: float, look: Dictionary, start: float, seconds: float, opens: float, spin := 0.25, gain := 1.0) -> void:
	# Deep silk: a pale one turns to mud over grass.
	var dye := {"prism": float(look.get("prism", 1.0)) * 1.5}
	silk(g, 2, dye.merged(look).merged({"gain": gain, "panels": 10.0}), at + Vector3.UP * 0.06, Vector3.ONE * r, start, seconds,
		{"curves": {"p1": [0.0, 0.05, opens, 1.0]}, "spin": Vector3(0, spin, 0), "fin": 0.08, "fout": 0.35})


static func hue(k: int) -> Color:
	return M.RAINBOW[posmod(k, M.RAINBOW.size())]


static func root(parent: Node3D, at: Vector3, seconds: float, label: String, turned := false, source := Vector3.ZERO) -> K:
	var g := K.open(parent, Vector3(at.x, 0, at.z), seconds, label, source if turned else at)
	if g and not turned:
		g.rotation = Vector3.ZERO
	return g


## The class's ring in a contact root (StarSkillArt).
static func ring(art: StarSkillArt, r: float, look := RAINBOW_SILK, seconds := 0.6, thick := 1.0) -> void:
	K.layer(art, K.mesh("quad"), P.SILK, look.merged({"mode": 3, "p1": thick, "panels": 20.0}), Vector3.UP * 0.09, Vector3.ONE * r, K.FLAT, seconds,
		{"initial": 1.0, "grow_time": 0.01, "fade_in": 0.01, "decay": 0.8})
