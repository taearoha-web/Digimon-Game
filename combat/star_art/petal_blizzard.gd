extends RefCounted
## พายุหิมะบุปผา (★): the umbrella opens towards the foe and blows a storm of white and pink
## petals over the area in three beats: the gust, the whirlwind, the great bloom.
const S := preload("res://combat/parasol_art/star_kit.gd")
const K := S.K
const Fx := S.Fx
const ID := "petal_blizzard"
const LAST := 2


static func warm() -> void:
	for kind in ["parasol", "petal", "peony", "spiral"]:
		S.P.get_mesh(kind)


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var o := caster.global_position
	var r := float(skill.get("radius", 6.5))
	var me := S.root(parent, o, time + 0.75, "StarBlizzard_" + ID, true, o - (point - o))
	if me:
		me.bind(caster, ID, time + 0.6, time)
		S.printed(me, Vector3.ZERO, 1.7, S.PINK_SILK, 0.0, time + 0.5, time * 0.7, 0.8)
		S.umbrellas(me, [[S.aim(Vector3(0, 1.45, 0.95), Vector3(0, 0.12, 1), 1.0), 0.0, 9.0, 0]], S.PINK_PAPER, [0.0, 0.0, time * 0.8, 1.0, time + 0.6, 1.0], 0.0, time + 0.7, {"grow": 0.15, "from": 0.4, "fout": 0.2}, "parasol")
		var fx := Fx.new(me)
		fx.petal_gather(Vector3(0, 1.45, 1.0), 2.6, 30, S.WHITE_PETALS, 0.0, time, 0.42)
		fx.flush()
	var g := S.root(parent, point, time + 1.4, "StarGround_" + ID)
	if g:
		g.bind(caster, ID, time + 0.6, time)
		S.printed(g, Vector3.ZERO, r, S.PINK_SILK, time * 0.2, time + 1.1, time * 0.7, 0.35)
	return true


static func strike(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, index: int, source: Vector3) -> bool:
	var r := float(skill.get("radius", 6.5))
	S.ring(art, r * (0.7 + 0.17 * index), S.PINK_SILK, 0.6, 0.8)
	var w := S.root(parent, point, 1.9, "StarPetalStorm%d" % index)
	if not w:
		return true
	var fx := Fx.new(w)
	match index:
		0:
			# The gust: petals stream in from the caster and start to turn.
			var from := (source - point) * Vector3(1, 0, 1) + Vector3.UP * 1.4
			var run := from.length()
			fx.petal_burst(from, 42, S.WHITE_PETALS, 0.0, run * 3.6, 0.8, 0.58, -from.normalized(), 0.35)
			fx.petal_whirl(r * 0.95, 1.6, 50, S.WHITE_PETALS, 0.0, 1.1, 0.6, 6.0, 0.8, Vector2(0.35, 1.0))
		1:
			fx.petal_whirl(r * 0.6, 3.4, 60, S.WHITE_PETALS, 0.0, 1.2, 0.62, 9.0, 1.4, Vector2(0.6, 0.9))
			for k in 2:
				w.add(S.P.get_mesh("spiral"), S.P.SILK, S.PINK_SILK.merged({"mode": 0, "p1": 0.35, "life": 0.9}), Vector3.ZERO, Vector3(r * (0.4 + 0.2 * k), 4.2 - k, r * (0.4 + 0.2 * k)), Vector3(0, PI * k, 0), 0.04 * k, 0.9,
					{"spin": Vector3(0, 5.0, 0), "fin": 0.02, "fout": 0.3})
		_:
			# The great bloom: a peony opens in the eye of the storm and throws it outwards.
			w.add(S.P.get_mesh("peony"), S.P.PETAL, Fx.PINK.merged({"motion": 0}), Vector3.UP * 0.3, Vector3.ONE * r * 0.42, Vector3.ZERO, 0.0, 1.5,
				{"curves": {"bloom": [0.0, 0.0, 0.3, 1.0]}, "grow": 0.25, "from": 0.3, "spin": Vector3(0, 0.8, 0), "fout": 0.35})
			fx.petal_wave(Vector3.UP * 0.2, r, 44, S.WHITE_PETALS, 0.03, 0.95, 0.66)
			fx.petal_whirl(r * 1.05, 3.0, 64, S.WHITE_PETALS, 0.0, 1.5, 0.62, 7.0, 1.0, Vector2(0.3, 1.0))
			fx.petal_burst(Vector3.UP * 1.0, 36, Fx.PINK, 0.05, 11.0, 1.2, 0.56)
			S.silk(w, 6, S.PINK_SILK.merged({"p1": 0.6, "panels": 9.0}), Vector3.ZERO, Vector3(r * 0.4, 5.0, r * 0.4), 0.05, 0.8, {"grow": 0.2, "from": 0.3, "fout": 0.4, "spin": Vector3(0, 0.6, 0)})
			S.silk(w, 3, {"p1": 0.9, "panels": 20.0}, Vector3.UP * 0.1, Vector3.ONE * r * 1.1, 0.1, 0.75, {"fin": 0.01})
	fx.flash(Vector3.UP * 0.9, 1.2 + 0.4 * index, S.ROSE_LIGHT, 0.0, 0.25)
	fx.flush()
	return true
