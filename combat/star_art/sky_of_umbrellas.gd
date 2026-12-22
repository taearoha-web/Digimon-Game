extends RefCounted
## ฟ้าร้อยร่ม (★, wings): umbrellas of every colour bloom across the sky over the field,
## then fold and dive tip first, wave after wave, and open again like flowers where they
## stuck; the great vermilion one comes down last.
const S := preload("res://combat/parasol_art/star_kit.gd")
const K := S.K
const Fx := S.Fx
const ID := "sky_of_umbrellas"
const LAST := 4
const BEATS := [0.0, 0.32, 0.64, 0.96, 1.36]
const COUNTS := [18, 18, 20, 22, 12]
const HIGH := 6.6
## Fold in the air, then the dive; both end on the beat.
const FOLD := 0.2
const DIVE := 0.26


static func warm() -> void:
	for kind in ["parasol", "parasol_lite", "petal"]:
		S.P.get_mesh(kind)


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var r := float(skill.get("radius", 7.5))
	var total := time + float(BEATS[LAST]) + 1.3
	var g := S.root(parent, point, total, "StarUmbrellaSky_" + ID)
	if not g:
		return true
	g.bind(caster, ID, time + float(BEATS[LAST]) + 0.4, time)
	S.printed(g, Vector3.ZERO, r, S.RAINBOW_SILK, 0.1, total - 0.4, time * 0.8, 0.2, 0.8)
	S.silk(g, 5, {"prism": 0.0, "c_a": Color("6a3a7a"), "c_b": Color("3a2a6a"), "p1": 0.5, "gain": 0.5}, Vector3.UP * 0.04, Vector3.ONE * r * 1.1, 0.2, total - 0.7, {"grow": time * 0.7, "from": 0.2, "fin": 0.3, "fout": 0.4, "priority": -2})
	var share: float = [0.5, 0.75, 1.0][K.quality()]
	var cam := g.toward_camera()
	for wave in BEATS.size():
		var hit := time + float(BEATS[wave])
		var n := int(ceil(float(COUNTS[wave]) * share))
		var up := []
		var down := []
		for k in n:
			var i := wave + k * BEATS.size()
			var spot := K.scatter(i, n * BEATS.size(), r * 0.96, 0.7)
			var s := K.rand(float(i) * 1.9)
			var size := 0.85 + 0.35 * s
			var fit := GodSkillArt.fit(g, g.global_position + spot, HIGH + 1.0, 0.5)
			var high := (HIGH - 0.8 + 1.8 * s) * fit
			var hue := 1 + i % 9
			var tilt := Vector3(K.rand(i + 3.0) - 0.5, 0, K.rand(i + 5.0) - 0.5) * 0.35 + cam * 0.2
			var wait := 0.55 * time * K.rand(float(i) * 3.1)
			up.append([S.aim(spot + Vector3.UP * high, Vector3.UP + tilt, size), wait, 2.4 * (1.0 if k % 2 == 0 else -1.0), hue])
			# The same umbrella turned over: its tip lands on the spot.
			var lean := Vector3(K.rand(i + 7.0) - 0.5, 0, K.rand(i + 9.0) - 0.5) * 0.45
			down.append([S.aim(spot + Vector3.UP * 0.5 * size, Vector3.DOWN + lean, size), 0.0, 0.0, hue])
		_wave(g, up, down, HIGH * GodSkillArt.fit(g, g.global_position, HIGH + 1.0, 0.5), hit, {}, "parasol_lite", 0.05 + 0.06 * wave)
	# The great umbrella hangs over them all and falls with the last wave.
	var top := (HIGH + 0.6) * GodSkillArt.fit(g, g.global_position, HIGH + 2.4, 0.5)
	var big := r * 0.42
	_wave(g, [[S.aim(Vector3.UP * top, Vector3.UP + cam * 0.25, big), 0.0, 1.2, 0]], [[S.aim(Vector3.UP * 0.5 * big, Vector3.DOWN, big), 0.0, 0.0, 0]], top, time + float(BEATS[LAST]), S.RED_PAPER, "parasol", time * 0.45)
	var fx := Fx.new(g)
	fx.drift_petals(Vector3.ZERO, r * 0.9, 34, Fx.HUES, time * 0.3, 2.0, 0.5, HIGH)
	fx.flush()
	return true


## One wave: open in the sky until [param hit] nears, fold, dive, and open in the ground.
static func _wave(g: K, up: Array, down: Array, high: float, hit: float, look: Dictionary, kind: String, start: float) -> void:
	var turn := hit - DIVE - start
	S.umbrellas(g, up, look, [0.0, 0.1, 0.4, 1.0, turn - FOLD, 1.0, turn, 0.05], start, turn, {"fin": 0.05, "fout": 0.02, "bob": 0.12}, kind)
	S.umbrellas(g, down, look, [0.0, 0.02, DIVE + 0.02, 0.0, DIVE + 0.2, 0.92], hit - DIVE, DIVE + 0.75,
		{"at": Vector3.UP * high, "travel": Vector3.DOWN * high, "tw": Vector2(0.0, DIVE), "ease": 1, "fin": 0.01, "fout": 0.3}, kind)


static func strike(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, index: int, _source: Vector3) -> bool:
	var r := float(skill.get("radius", 7.5))
	var last := index >= LAST
	S.ring(art, r * (1.15 if last else 0.75), S.RAINBOW_SILK, 0.75 if last else 0.5, 1.0 if last else 0.6)
	var w := S.root(parent, point, 1.8, "StarUmbrellaFall%d" % index)
	if not w:
		return true
	var fx := Fx.new(w)
	var n := fx.n_of(6, 3)
	for k in n:
		var i := index + k * 2 * BEATS.size()
		var spot := K.scatter(i, 90, r * 0.96, 0.7)
		fx.bloom_ring(spot, 1.5, 0.01 * k, 0.45, {"prism": 0.0, "c_a": S.hue(i), "c_b": S.hue(i).lightened(0.55)} if k < 3 else {}, 0.8)
		fx.petal_burst(spot + Vector3.UP * 0.4, 6, Fx.HUES, 0.01 * k, 7.0, 0.8, 0.46)
	if last:
		var data := []
		for k in 14:
			var a := TAU * float(k) / 14.0
			var out := Vector3(sin(a), 0, cos(a))
			data.append([out * 0.6 + Vector3.UP * 0.4, out * r * 0.85 + Vector3.UP * 2.2, 0.55, S.hue(k), 0.0])
		S.rays(w, data, 0.0, 0.7, 0.2)
		S.silk(w, 6, {"p1": 0.55, "panels": 14.0}, Vector3.ZERO, Vector3(r * 0.5, 5.0, r * 0.5), 0.02, 0.9, {"grow": 0.2, "from": 0.3, "fout": 0.5, "spin": Vector3(0, 0.6, 0)})
		S.silk(w, 3, {"p1": 1.0, "panels": 24.0}, Vector3.UP * 0.1, Vector3.ONE * r * 0.8, 0.12, 0.8, {"fin": 0.01})
		fx.petal_wave(Vector3.UP * 0.2, r, 40, Fx.HUES, 0.02, 0.95, 0.62)
		fx.petal_burst(Vector3.UP * 1.0, 44, Fx.PINK, 0.0, 13.0, 1.3, 0.58)
		fx.flash(Vector3.UP * 1.2, 3.6, S.GOLD_LIGHT, 0.0, 0.3)
	fx.flush()
	return true
