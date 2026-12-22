extends RefCounted
## ศรพันกลีบ (★): a thousand petals wind round the furled umbrella; five lances of petal
## light run the target through, then the great one lands and flowers open where it struck.
const S := preload("res://combat/parasol_art/star_kit.gd")
const K := S.K
const Fx := S.Fx
const ID := "thousand_petal_lance"
const LAST := 5
## The great lance: seconds between the fifth blow (0.56) and the last (0.94).
const HELD := 0.38
const TIP := Vector3(0, 1.45, 1.15)


static func warm() -> void:
	for kind in ["parasol", "petal", "peony", "sakura", "spiral"]:
		S.P.get_mesh(kind)


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var o := caster.global_position
	var me := S.root(parent, o, time + 0.65, "StarLance_" + ID, true, o - (point - o))
	if not me:
		return true
	me.bind(caster, ID, time + 0.6, time)
	S.printed(me, Vector3.ZERO, 1.8, S.ROSE_SILK, 0.0, time + 0.6, time * 0.7, 1.0)
	# The furled umbrella as a lance of light, ribbons of silk winding round it.
	S.umbrellas(me, [[S.aim(Vector3(0, 1.45, 0.55), Vector3(0, 0, 1), 0.95), 0.0, 5.0, 0]], S.RED_PAPER.merged({"glow": 0.4}), [0.0, 0.5, time * 0.5, 0.0], 0.0, time + 0.6, {"grow": 0.15, "from": 0.4, "fout": 0.12}, "parasol")
	me.add(S.P.get_mesh("spiral"), S.P.SILK, {"mode": 0, "prism": 1.0, "p1": 0.7, "life": time * 1.8}, Vector3(0, 1.45, -0.3), Vector3(0.42, 1.9, 0.42), Vector3(PI / 2, 0, 0), 0.0, time + 0.3, {"fin": 0.05, "fout": 0.25})
	var fx := Fx.new(me)
	fx.petal_gather(TIP, 3.0, 50, Fx.PINK, 0.0, time, 0.46)
	fx.petal_gather(TIP, 2.2, 24, S.WHITE_PETALS, time * 0.3, time * 0.7, 0.42)
	fx.flush()
	return true


static func strike(art: StarSkillArt, parent: Node3D, _skill: Dictionary, point: Vector3, index: int, source: Vector3) -> bool:
	var last := index >= LAST
	S.ring(art, 4.4 if last else 1.9, S.RAINBOW_SILK if last else S.PINK_SILK, 0.7 if last else 0.4, 1.0)
	var flat := (point - source) * Vector3(1, 0, 1)
	var fwd := flat.normalized() if flat.length() > 0.1 else Vector3.BACK
	var w := S.root(parent, point, 1.7 if last else 0.9, "StarLanceHit%d" % index)
	if not w:
		return true
	var side := fwd.cross(Vector3.UP)
	var from := -flat + fwd * TIP.z + Vector3.UP * TIP.y
	var heart := Vector3.UP * 1.0
	var fx := Fx.new(w)
	if last:
		_bloom(w, fx, fwd)
		fx.flush()
		return true
	# A lance of light from a new side each time, and the petals it drives through the foe.
	var bend := side * float([0.0, 1.5, -1.5, 0.8, -0.8][index % 5]) + Vector3.UP * float([0.0, 0.8, 0.8, 1.7, 1.7][index % 5])
	var out := (heart - from - bend).normalized()
	S.rays(w, [[from + bend, heart + out * 1.4, 0.62, S.hue(index), 0.0], [from + bend, heart + out * 1.7, 0.22, Color("fff4f8"), 0.0]], 0.0, 0.42, 0.12)
	fx.petal_burst(from + bend, 14, S.WHITE_PETALS, 0.0, (heart - from).length() * 4.5, 0.6, 0.46, out, 0.2)
	fx.petal_burst(heart, 16, Fx.PINK if index % 2 == 0 else S.WHITE_PETALS, 0.03, 9.0, 0.6, 0.46, out + Vector3.UP * 0.2, 0.55)
	fx.flash(heart, 1.5, S.ROSE_LIGHT, 0.02, 0.22)
	fx.flower(heart + out * 0.1, 0.75, Fx.PINK, 0.02, 0.45, -out + Vector3.UP * 0.5, "sakura")
	fx.flush()
	if index == LAST - 1:
		_great(parent, point, flat, fwd)
	return true


## The great lance forms over the caster and flies, landing on the last blow.
static func _great(parent: Node3D, point: Vector3, flat: Vector3, fwd: Vector3) -> void:
	var g := S.root(parent, point, HELD + 0.1, "StarGreatLance")
	if not g:
		return
	var from := -flat + Vector3.UP * 1.9 + fwd.cross(Vector3.UP) * 1.5 + fwd * 1.2
	var to := Vector3.UP * 0.75
	var dir := (to - from).normalized()
	var size := 3.0
	# The umbrella's tip leads (+0.62 Y); the travel starts after a held breath.
	S.umbrellas(g, [[S.aim(from, dir, size), 0.0, 14.0, 0]], S.RED_PAPER.merged({"glow": 0.5}), [0.0, 0.3, 0.12, 0.0], 0.0, HELD + 0.04,
		{"travel": to - from - dir * 0.62 * size, "tw": Vector2(0.16, HELD), "ease": 1, "fin": 0.04, "fout": 0.03}, "parasol")
	# Two ribbons of silk wind along its path behind it.
	var path := to - from
	var wind := S.aim(from, path, 1.0).scaled_local(Vector3(0.7, path.length(), 0.7))
	g.swarm(S.P.get_mesh("spiral"), S.P.SILK, S.ROSE_SILK.merged({"mode": 0, "p1": 0.5, "life": HELD - 0.12}), [wind, wind.rotated_local(Vector3.UP, PI)], [], 0.14, HELD - 0.1, {"fin": 0.01, "fout": 0.05})
	var fx := Fx.new(g)
	fx.petal_gather(from + dir * 1.0, 2.8, 26, Fx.PINK, 0.0, 0.22, 0.46)
	fx.petal_burst(from, 18, S.WHITE_PETALS, 0.2, path.length() * 2.6, 0.6, 0.42, dir, 0.25)
	fx.flush()


static func _bloom(w: K, fx: Fx, fwd: Vector3) -> void:
	# The lance opens in the foe: silk, a peony of light, petals driven on behind it.
	S.umbrellas(w, [[S.aim(Vector3.UP * 1.1 + fwd * 0.4, fwd * 0.5 + Vector3.UP, 2.3), 0.0, 6.0, 0]], S.RED_PAPER.merged({"glow": 0.25}), [0.0, 0.0, 0.16, 1.0, 0.6, 1.0], 0.0, 0.85, {"fout": 0.3}, "parasol")
	w.add(S.P.get_mesh("peony"), S.P.PETAL, Fx.PINK.merged({"motion": 0}), Vector3.UP * 0.12, Vector3.ONE * 2.6, Vector3.ZERO, 0.05, 1.4,
		{"curves": {"bloom": [0.0, 0.0, 0.32, 1.0]}, "grow": 0.2, "from": 0.3, "spin": Vector3(0, 0.7, 0), "fout": 0.3})
	var data := []
	for k in 7:
		var a := lerpf(-1.1, 1.1, float(k) / 6.0)
		var dir := fwd.rotated(Vector3.UP, a) + Vector3.UP * (0.3 + 0.35 * cos(a * 1.4))
		data.append([Vector3.UP * 0.9, Vector3.UP * 0.9 + dir.normalized() * 4.6, 0.5, S.hue(k), 0.015 * absf(k - 3)])
	S.rays(w, data, 0.0, 0.65, 0.2)
	S.silk(w, 3, {"p1": 0.9, "panels": 20.0}, Vector3.UP * 0.1, Vector3.ONE * 3.2, 0.1, 0.7, {"fin": 0.01})
	fx.petal_burst(Vector3.UP * 1.0, 60, Fx.PINK, 0.0, 12.0, 1.1, 0.56, fwd + Vector3.UP * 0.4, 0.8)
	fx.petal_wave(Vector3.UP * 0.1, 3.6, 28, S.WHITE_PETALS, 0.05, 0.85, 0.54)
	fx.drift_petals(Vector3.ZERO, 2.6, 18, S.WHITE_PETALS, 0.3, 1.3, 0.46, 3.0)
	fx.flash(Vector3.UP * 1.0, 2.6, S.ROSE_LIGHT, 0.0, 0.3)
