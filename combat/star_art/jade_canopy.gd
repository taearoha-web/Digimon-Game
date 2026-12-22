extends RefCounted
## ฉัตรหยกคุ้มกาย (★ buff): a nine-tier jade ฉัตร unfolds tier by tier out of the sky and
## settles over the caster's head, where it stays while the buff lasts (BuffHalo).
const S := preload("res://combat/parasol_art/star_kit.gd")
const Halo := preload("res://combat/parasol_art/buff_halo.gd")
const K := S.K
const Fx := S.Fx
const ID := "jade_canopy"
const LAST := 0


static func warm() -> void:
	for kind in ["chatr", "petal", "curtain"]:
		S.P.get_mesh(kind)


static func telegraph(art: StarSkillArt, caster: Node3D, _skill: Dictionary, _point: Vector3, time: float) -> bool:
	Halo.attach(caster, ID, time)
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var me := S.root(parent, caster.global_position, time + 0.5, "StarJade_" + ID)
	if not me:
		return true
	me.bind(caster, ID, time + 0.4, time)
	S.printed(me, Vector3.ZERO, 2.6, S.JADE_SILK, 0.0, time + 0.45, time * 0.8, 0.8)
	me.add(S.P.get_mesh("chatr"), S.P.PAPER, S.JADE_PAPER, Vector3.UP * 5.0, Vector3(1.6, 1.15, 1.6), Vector3.ZERO, 0.0, time + 0.3,
		{"curves": {"open": [0.0, 0.0, time * 0.9, 1.0]}, "travel": Vector3.DOWN * 2.1, "tw": Vector2(time * 0.3, time), "ease": 2, "spin": Vector3(0, 1.4, 0), "fin": 0.1, "fout": 0.3, "to": Vector3(0.6, 0.6, 0.6)})
	var fx := Fx.new(me)
	fx.petal_gather(Vector3.UP * 2.6, 2.6, 30, S.JADE_PETALS, 0.0, time, 0.4)
	fx.flush()
	return true


static func strike(art: StarSkillArt, parent: Node3D, _skill: Dictionary, point: Vector3, _index: int, _source: Vector3) -> bool:
	S.ring(art, 4.2, S.JADE_SILK, 0.8, 1.0)
	var w := S.root(parent, point, 1.9, "StarJadeSeal")
	if not w:
		return true
	S.printed(w, Vector3.ZERO, 2.8, S.JADE_SILK, 0.0, 1.6, 0.12, 0.5)
	# A curtain of jade light falls from the canopy's hem and closes round the caster.
	w.add(S.P.get_mesh("curtain"), S.P.SILK, S.JADE_SILK.merged({"mode": 1, "gain": 0.75}), Vector3.UP * 0.05, Vector3(1.5, 3.2, 1.5), Vector3.ZERO, 0.0, 1.2,
		{"curves": {"p1": [0.0, 0.0, 0.4, 1.05]}, "spin": Vector3(0, 0.9, 0), "fin": 0.03, "fout": 0.5})
	S.silk(w, 6, S.JADE_SILK.merged({"p1": 0.8, "panels": 9.0}), Vector3.ZERO, Vector3(1.9, 5.0, 1.9), 0.0, 1.0, {"grow": 0.2, "from": 0.3, "fout": 0.5, "spin": Vector3(0, -0.8, 0)})
	var fx := Fx.new(w)
	fx.petal_wave(Vector3.UP * 0.2, 3.2, 30, S.JADE_PETALS, 0.05, 0.9, 0.48)
	fx.petal_whirl(1.7, 2.4, 34, S.JADE_PETALS, 0.05, 1.5, 0.42, 4.0, 0.9, Vector2(0.6, 1.0))
	fx.bloom_ring(Vector3.UP * 3.0, 1.9, 0.1, 0.5, {}, 0.5)
	fx.flash(Vector3.UP * 3.0, 1.8, S.GOLD_LIGHT, 0.0, 0.3)
	fx.flush()
	return true
