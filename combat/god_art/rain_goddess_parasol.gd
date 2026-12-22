extends RefCounted
## ร่มเทพีสายฝน (★300 god skill): the rain goddess stands behind the field, her
## giant umbrella spread behind her like a halo; four waves of rainbow rain sweep the area,
## then the umbrella sails over the foes, comes down on them and folds shut in a burst of
## coloured light. Cosmetic only (StarSkillSequence owns the contacts).
const S := preload("res://combat/parasol_art/star_kit.gd")
const Goddess := preload("res://combat/parasol_art/thai_goddess.gd")
const K := S.K
const Fx := S.Fx
const ID := "rain_goddess_parasol"
const SIZE := 1.5
## Goddess and umbrella: whole heights in her own metres.
const TALL := 5.6
const LOOK := {"glow": Color("ffe2ee"), "rim": 0.4, "shadow": Color("8a5a86"), "whole": 1.0}
const BIG := {"canopy_a": Color("f5485c"), "canopy_b": Color("c4213f"), "glow": 0.18, "rim": 0.35}


static func _radius(skill: Dictionary) -> float:
	return clampf(float(skill.get("radius", 9.0)), 4.0, 10.0)


## Where she stands: at the left of the field, a step nearer the camera, where the view is
## high enough for all of her and she hides no foe.
static func _place(g: K, r: float) -> Vector3:
	var cam := g.toward_camera()
	return cam.cross(Vector3.UP).normalized() * minf(r * 0.8, 7.2) + cam * r * 0.1


static func _scale(g: K, at: Vector3) -> float:
	return SIZE * GodSkillArt.fit(g, g.global_position + at, TALL * SIZE, 0.72)


static func warm() -> void:
	S.M.get_mesh("rain_goddess")
	for kind in ["parasol", "parasol_lite", "petal", "peony"]:
		S.P.get_mesh(kind)


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var r := _radius(skill)
	var beats: Array = StarSkillData.GOD_BEATS
	var total := time + float(beats.back()) + 1.4
	var cast := time + float(beats.back()) + 0.45
	var o := caster.global_position
	var me := S.root(parent, o, time + 0.5, "StarGodParasol_" + ID, true, o - (point - o))
	if me:
		me.bind(caster, ID, cast, time)
		S.printed(me, Vector3.ZERO, 2.3, S.ROSE_SILK, 0.0, time + 0.4, time * 0.6, 0.9)
		S.umbrellas(me, [[S.aim(Vector3(0, 2.7, 0), Vector3.UP, 1.1), 0.0, 6.0, 0]], S.RED_PAPER, [0.0, 0.0, time * 0.5, 1.0], 0.0, time + 0.4, {"grow": 0.15, "from": 0.4, "fout": 0.2}, "parasol")
		var fx := Fx.new(me)
		fx.petal_whirl(1.7, 1.6, 22, Fx.PINK, 0.0, time + 0.2, 0.3, 5.0, 1.0, Vector2(1.0, 0.5))
		fx.flush()
	var g := S.root(parent, point, total, "StarGodGround_" + ID)
	if not g:
		return true
	g.bind(caster, ID, cast, time)
	# A soft shade of rain cloud on the field so the rainbow stands out, and her print on it.
	S.silk(g, 5, {"prism": 0.0, "c_a": Color("5a4a9a"), "c_b": Color("3a4a8a"), "p1": 0.45, "gain": 0.6}, Vector3.UP * 0.04, Vector3.ONE * r * 1.15, 0.0, total - 0.2, {"grow": time * 0.6, "from": 0.2, "fin": 0.3, "fout": 0.5, "priority": -2})
	S.printed(g, Vector3.ZERO, r, S.RAINBOW_SILK, 0.1, total - 0.3, time * 0.7, 0.18, 0.8)
	if GodSkillArt.extra_roots(1) < 1:
		return true
	var s := S.root(parent, point, total, "StarGodSky_" + ID)
	if not s:
		return true
	s.bind(caster, ID, cast, time)
	_stand(s, r, time * 0.15, time, time + float(beats[3]) + 0.08, total - 0.5)
	return true


## The goddess (until [param leave_at]) and the umbrella in her hand (until [param throw_at]).
static func _stand(s: K, r: float, from: float, ready: float, throw_at: float, leave_at: float) -> void:
	var cam := s.toward_camera()
	var face := atan2(cam.x, cam.z) + 0.3
	var at := _place(s, r)
	var size := _scale(s, at)
	var arrive := ready * 0.75 - from
	var basis := Basis.from_euler(Vector3(-0.2, face, 0))
	var up := Vector3.UP * 0.25
	s.add(S.M.get_mesh("rain_goddess"), K.SOLID, LOOK, at + Vector3.UP * 3.0, Vector3.ONE * size, Vector3(-0.2, face, 0), from, leave_at - from,
		{"grow": 0.4, "from": 0.6, "travel": Vector3.DOWN * 3.0 + up, "tw": Vector2(0.0, arrive), "ease": 2, "fin": 0.3, "fout": 0.45, "bob": 0.08})
	# The giant umbrella over her shoulder: its ribs and painted silk spread behind her.
	# It leans out over the field from her right hand.
	var pole := at + up + basis * (Goddess.POLE * size)
	var over := -cam.cross(Vector3.UP).normalized()
	var axis := (Vector3.UP + over * 0.85 + cam * 0.1).normalized()
	var big := size * 2.3
	S.umbrellas(s, [[S.aim(pole + axis * big * 1.12, axis, big), 0.0, 0.5, 0]], BIG, [0.0, 0.0, arrive * 0.7, 0.05, ready - from + 0.05, 1.0], from, throw_at - from,
		{"fin": 0.2, "fout": 0.06, "bob": 0.08}, "parasol")
	S.silk(s, 4, {"p1": 0.2, "gain": 0.8, "life": leave_at}, at - cam * 1.6 + Vector3.UP * 0.2, Vector3(3.9, 4.6, 1.0) * size, ready * 0.7, leave_at - ready * 0.7, {"fin": 0.1, "fout": 0.4, "priority": -1}, Vector3(-0.2, face, 0))
	# She stands on a bank of rain cloud.
	var banks := []
	var data := []
	var side := cam.cross(Vector3.UP).normalized()
	for k in (3 if K.lean() else 6):
		var f := float(k % 3) - 1.0
		banks.append(K.standing(at + side * f * 1.7 * size + cam * (0.5 if k < 3 else -0.6) + Vector3.UP * (0.25 + 0.15 * absf(f)), Vector3.ONE * size * (0.72 - 0.12 * absf(f)), face + f * 0.5))
		data.append(Color(0, 0, 0, 0))
	s.swarm(S.M.get_mesh("cloud"), K.SOLID, {"tint": Color("fff2f8"), "shadow": Color("b8a0d8"), "glow": Color.WHITE, "rim": 0.25, "whole": 1.0}, banks, data, from, leave_at - from, {"fin": 0.3, "fout": 0.45, "bob": 0.05})


static func wave(art: StarSkillArt, parent: Node3D, skill: Dictionary, index: int, point: Vector3, _source: Vector3) -> bool:
	var r := _radius(skill)
	S.ring(art, r * (0.75 + 0.08 * index), S.RAINBOW_SILK, 0.55, 0.7)
	var w := S.root(parent, point, 1.3, "GodWave%d_%s" % [index, ID])
	if not w:
		return true
	var cam := w.toward_camera()
	var side := cam.cross(Vector3.UP).normalized()
	var fx := Fx.new(w)
	# Rainbow rain: each wave a figure of its own (a sweep, a spiral, a closing ring, a
	# downpour), every streak a colour of the bow, splashing where it lands.
	var n: int = [16, 30, 44][K.quality()]
	var data := []
	for k in n:
		var f := float(k) / float(n)
		var s := K.rand(float(k) * 1.7 + index * 9.0)
		var spot := K.scatter(k, n, r * 0.92, float(index))
		var delay := 0.0
		var tint := S.hue(k)
		match index % 4:
			0:
				delay = 0.12 * (spot.dot(side) / r + 1.0) * 0.5
				tint = S.hue(int(floor((spot.dot(side) / r + 1.0) * 3.49)))
			1:
				var a := TAU * 2.0 * f
				spot = Vector3(sin(a), 0, cos(a)) * r * (0.12 + 0.82 * f)
				delay = 0.14 * f
				tint = S.hue(int(f * 14.0))
			2:
				var ring := k % 3
				var a := TAU * float(k) / float(n) * 3.0
				spot = Vector3(sin(a), 0, cos(a)) * r * (0.9 - 0.28 * ring)
				delay = 0.05 * ring
				tint = S.hue(ring * 2 + 1)
			_:
				delay = 0.1 * s
		var high := 7.5 * GodSkillArt.fit(w, w.global_position + spot, 7.5, 0.55)
		data.append([spot + Vector3.UP * high + side * 0.5, spot + Vector3.UP * 0.05, 0.22 + 0.14 * s, tint, delay])
		if k % 4 == index % 4:
			fx.bloom_ring(spot, 1.0 + 0.6 * s, delay + 0.07, 0.4, {"prism": 0.0, "c_a": tint, "c_b": tint.lightened(0.5)} if k % 8 < 4 else {}, 0.8)
	S.rays(w, data, 0.0, 0.42, 0.28)
	fx.petal_burst(Vector3.UP * 0.5, 18, Fx.HUES, 0.08, 9.0, 0.9, 0.5)
	fx.sparks(Vector3.UP * 0.4, 10, S.GOLD_LIGHT, 0.08, 8.0, 0.5, 0.18)
	fx.flush()
	var beats: Array = StarSkillData.GOD_BEATS
	if index + 2 == beats.size():
		_sail(parent, r, point, float(beats[index + 1]) - float(beats[index]))
	return true


## The giant umbrella leaves her hand, sails over the foes and comes down on them.
static func _sail(parent: Node3D, r: float, point: Vector3, gap: float) -> void:
	var g := S.root(parent, point, gap + 0.05, "GodUmbrellaSail_" + ID)
	if not g:
		return
	var at := _place(g, r)
	var from := at * 0.6 + Vector3.UP * 5.0
	var big := r * 0.62
	var over := Vector3.UP * 3.6
	S.umbrellas(g, [[S.aim(Vector3.ZERO, Vector3.UP, big), 0.0, 4.0, 0]], BIG, [0.0, 1.0], 0.0, gap + 0.03,
		{"at": from, "travel": over - from, "tw": Vector2(0.0, gap * 0.55), "ease": 2, "fin": 0.05, "fout": 0.02, "grow": gap * 0.5, "from": 0.6}, "parasol")
	S.silk(g, 5, {"prism": 0.0, "c_a": Color("4a1a4a"), "c_b": Color("5a2a6a"), "p1": 0.4, "gain": 0.8}, Vector3.UP * 0.08, Vector3.ONE * big * 1.1, 0.0, gap, {"grow": gap, "from": 0.3, "fin": 0.1, "fout": 0.04})
	S.silk(g, 6, {"p1": 1.0, "panels": 12.0, "gain": 1.1}, Vector3.ZERO, Vector3(big * 0.92, 3.6, big * 0.92), gap * 0.5, gap * 0.5, {"fin": 0.12, "fout": 0.03, "spin": Vector3(0, 1.5, 0)})


static func finale(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, _source: Vector3) -> bool:
	var r := _radius(skill)
	S.ring(art, r * 1.25, S.RAINBOW_SILK, 1.0, 1.2)
	var extras := GodSkillArt.extra_roots(2)
	if extras >= 1:
		var a := S.root(parent, point, 2.0, "StarGodAvatar_" + ID)
		if a:
			var data := []
			for k in 7:
				var out := a.toward_camera().rotated(Vector3.UP, lerpf(-2.6, 2.6, float(k) / 6.0))
				data.append([Vector3.UP * 0.6, out * r * 0.95 + Vector3.UP * 3.4, 0.85, S.hue(k), 0.03 * absf(k - 3)])
			S.rays(a, data, 0.1, 0.9, 0.2)
	if extras >= 2:
		_ring_of_umbrellas(parent, r, point)
	var f := S.root(parent, point, 3.0, "GodFinale_" + ID)
	if not f:
		return true
	var big := r * 0.62
	# It drops the last metres as a dome over them and folds shut.
	S.umbrellas(f, [[S.aim(Vector3.ZERO, Vector3.UP, big), 0.0, 9.0, 0]], BIG, [0.0, 1.0, 0.12, 1.0, 0.36, 0.0], 0.0, 1.25,
		{"at": Vector3.UP * 3.6, "travel": Vector3.DOWN * 0.9, "tw": Vector2(0.0, 0.12), "fin": 0.01, "fout": 0.35, "scale_curve": [0.0, 1.0, 0.12, 1.0, 0.36, 0.72]}, "parasol")
	S.silk(f, 6, {"p1": 0.7, "panels": 16.0, "gain": 1.2}, Vector3.ZERO, Vector3(r * 0.34, 7.5, r * 0.34), 0.26, 1.0, {"grow": 0.15, "from": 0.2, "fout": 0.5, "spin": Vector3(0, 1.0, 0)})
	S.silk(f, 3, {"p1": 1.2, "panels": 24.0}, Vector3.UP * 0.1, Vector3.ONE * r * 1.35, 0.28, 0.9, {"fin": 0.01})
	S.silk(f, 3, S.ROSE_SILK.merged({"p1": 0.9, "panels": 24.0}), Vector3.UP * 0.12, Vector3.ONE * r * 0.95, 0.04, 0.6, {"fin": 0.01})
	S.printed(f, Vector3.ZERO, r * 0.8, S.ROSE_SILK, 0.3, 2.3, 0.2, -0.4)
	var fx := Fx.new(f)
	fx.petal_wave(Vector3.UP * 0.2, r * 1.05, 44, Fx.PINK, 0.28, 1.0, 0.66)
	fx.petal_burst(Vector3.UP * 1.6, 50, Fx.PINK, 0.28, 14.0, 1.5, 0.62)
	fx.drift_petals(Vector3.ZERO, r * 0.8, 30, Fx.PINK, 0.7, 1.7, 0.54, 4.6)
	fx.flash(Vector3.UP * 1.8, 4.2, S.ROSE_LIGHT, 0.26, 0.35)
	fx.sparks(Vector3.UP * 1.4, 24, S.GOLD_LIGHT, 0.28, 11.0, 0.8, 0.22)
	fx.flush()
	return true


## High quality only: eight umbrellas open round the rim like a court saluting her.
static func _ring_of_umbrellas(parent: Node3D, r: float, point: Vector3) -> void:
	var t := S.root(parent, point, 2.3, "StarGodTemple_" + ID)
	if not t:
		return
	var data := []
	for k in 9:
		var a := TAU * float(k) / 9.0 + 0.2
		var out := Vector3(sin(a), 0, cos(a))
		data.append([S.aim(out * r * 0.94 + Vector3.UP * 1.5, Vector3.UP + out * 0.35, 1.05), 0.04 * float(k), 3.0, 1 + k])
	S.umbrellas(t, data, {}, [0.0, 0.0, 0.5, 1.0, 1.6, 1.0, 2.0, 0.1], 0.2, 2.0, {"fin": 0.05, "fout": 0.3, "bob": 0.1}, "parasol")
