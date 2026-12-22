extends RefCounted
## บุปผาไม่โรยรา (★500 buff): a peony of light opens under the caster's feet, its petals rise
## and stay: a garland that turns round the body and never falls while the buff lasts.
const S := preload("res://combat/parasol_art/star_kit.gd")
const Halo := preload("res://combat/parasol_art/buff_halo.gd")
const K := S.K
const Fx := S.Fx
const ID := "undying_blossom"
const LAST := 0


static func warm() -> void:
	for kind in ["petal", "peony", "sakura", "spiral"]:
		S.P.get_mesh(kind)


static func telegraph(art: StarSkillArt, caster: Node3D, _skill: Dictionary, _point: Vector3, time: float) -> bool:
	Halo.attach(caster, ID, time)
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var me := S.root(parent, caster.global_position, time + 0.4, "StarBlossom_" + ID)
	if not me:
		return true
	me.bind(caster, ID, time + 0.35, time)
	S.printed(me, Vector3.ZERO, 3.0, S.ROSE_SILK, 0.0, time + 0.35, time * 0.8, 0.8)
	me.add(S.P.get_mesh("peony"), S.P.PETAL, Fx.PINK.merged({"motion": 0}), Vector3.UP * 0.1, Vector3.ONE * 2.2, Vector3.ZERO, 0.0, time + 0.3,
		{"curves": {"bloom": [0.0, 0.0, time * 0.3, 0.05, time, 0.55]}, "grow": time * 0.6, "from": 0.15, "spin": Vector3(0, 0.6, 0), "fout": 0.02})
	var fx := Fx.new(me)
	fx.petal_whirl(2.6, 1.0, 34, Fx.PINK, 0.0, time + 0.2, 0.46, 5.0, 1.6, Vector2(1.0, 0.45))
	fx.flush()
	return true


static func strike(art: StarSkillArt, parent: Node3D, _skill: Dictionary, point: Vector3, _index: int, _source: Vector3) -> bool:
	S.ring(art, 5.0, S.RAINBOW_SILK, 0.9, 1.0)
	var w := S.root(parent, point, 2.2, "StarBlossomOpen")
	if not w:
		return true
	w.add(S.P.get_mesh("peony"), S.P.PETAL, Fx.PINK.merged({"motion": 0}), Vector3.UP * 0.1, Vector3.ONE * 2.9, Vector3.ZERO, 0.0, 2.0,
		{"curves": {"bloom": [0.0, 0.45, 0.35, 1.0]}, "scale_curve": [0.0, 0.76, 0.35, 1.0], "spin": Vector3(0, 0.6, 0), "fin": 0.01, "fout": 0.5})
	S.printed(w, Vector3.ZERO, 4.0, S.ROSE_SILK, 0.0, 1.9, 0.25, -0.4)
	S.silk(w, 6, {"p1": 0.8, "panels": 14.0}, Vector3.ZERO, Vector3(1.7, 6.0, 1.7), 0.02, 1.3, {"grow": 0.2, "from": 0.3, "fout": 0.6, "spin": Vector3(0, 0.8, 0)})
	w.add(S.P.get_mesh("spiral"), S.P.SILK, {"mode": 0, "prism": 1.0, "p1": 0.4, "life": 1.3}, Vector3.ZERO, Vector3(1.5, 3.6, 1.5), Vector3.ZERO, 0.05, 1.3, {"spin": Vector3(0, 3.0, 0), "fin": 0.02, "fout": 0.3})
	var fx := Fx.new(w)
	fx.petal_burst(Vector3.UP * 0.6, 44, Fx.PINK, 0.0, 9.0, 1.5, 0.5, Vector3.UP, 0.8)
	fx.petal_whirl(2.0, 2.8, 40, S.WHITE_PETALS, 0.1, 1.8, 0.42, 4.0, 0.7, Vector2(1.2, 0.6))
	fx.petal_wave(Vector3.UP * 0.15, 3.8, 28, Fx.GILT, 0.05, 0.9, 0.48)
	fx.flash(Vector3.UP * 1.6, 2.2, S.GOLD_LIGHT, 0.0, 0.35)
	fx.flush()
	return true
