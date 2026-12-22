extends RefCounted

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Fx := preload("res://combat/lunar_art/moon_fx.gd")
const Meshes := preload("res://combat/lunar_art/moon_meshes.gd")
const ID := "moon_goddess_descent"

const GODDESS_SIZE := 1.1
const GODDESS_BACK := 0.55
const GODDESS_FROM := 4.5
const GODDESS_AT := 0.3

const GODDESS_LOOK := {"flap": 0.22, "flap_rate": 1.6}

const MOON_UP := 8.0
const MOON_SIZE := 2.0


static func _radius(skill: Dictionary) -> float:
	return clampf(float(skill.get("radius", 9.0)), 4.0, 10.0)


static func _p(skill: Dictionary) -> Dictionary:
	return LunarSkillArt.pal(LunarSkillArt.side_of(skill))


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var p := _p(skill)
	var r := _radius(skill)
	var beats: Array = StarSkillData.GOD_BEATS
	var total := time + float(beats.back()) + 1.4
	var cast := time + float(beats.back()) + 0.45
	var origin := caster.global_position
	var me := K.open(parent, Vector3(origin.x, 0, origin.z), time + 0.4, "StarGodLunar_" + ID, origin - (point - origin))
	if me:
		me.bind(caster, ID, cast, time)
		LunarSkillArt._sigil(me, Vector3.ZERO, 2.2, p, 0.0, time + 0.35, 8, 1.2, 0.5)
		LunarSkillArt._column(me, Vector3.ZERO, 0.8, 8.0, p.deep, 0.0, time * 0.8, 0.4, {"grow": 0.3, "from": 0.3})
		var fx := Fx.new(me)
		fx.gather(Vector3.UP * 1.4, 2.6, 18, p.accent, 0.0, time)
		fx.flush()
	var g := K.open(parent, Vector3(point.x, 0, point.z), total, "StarGodGround_" + ID, origin)
	if not g:
		return true
	g.rotation = Vector3.ZERO
	g.bind(caster, ID, cast, time)
	LunarSkillArt._night(g, r, p, 0.0, total - 0.2)
	LunarSkillArt._sigil(g, Vector3.ZERO, r * 0.82, p, 0.15, total - 0.3, 12, 0.3, 0.0)
	g.add(K.mesh("quad"), K.GLOW, (p.accent as Dictionary).merged({"mode": 17, "p1": 6.0, "p2": 2.5, "gain": 0.8}), Vector3.UP * 0.08, Vector3.ONE * r * 0.42, K.FLAT, 0.3, total - 0.5,
		{"grow": 0.4, "from": 0.3, "fin": 0.1, "fout": 0.5, "spin": Vector3(0, -0.8, 0)})
	var fx := Fx.new(g)
	fx.feathers(Vector3.ZERO, r * 0.85, 18, p.feather, time * 0.4, total - time * 0.4 - 0.3, 1.1, 6.5)
	fx.stardust(Vector3.ZERO, r * 0.9, 26, p.light, 0.2, 1.6, 5.0, 0.26)
	fx.flush()
	if GodSkillArt.extra_roots(1) < 1:
		return true
	var s := K.open(parent, Vector3(point.x, 0, point.z), total, "StarGodSky_" + ID, origin)
	if not s:
		return true
	s.rotation = Vector3.ZERO
	s.bind(caster, ID, cast, time)
	var cam := s.toward_camera()
	var face := atan2(cam.x, cam.z)
	var sky := -cam * r * 0.6 + Vector3.UP * MOON_UP
	LunarSkillArt._moon(s, sky, MOON_SIZE, p.moon, p.deep, 0.0, time + float(beats.back()) + 0.05, {"grow": time * 0.6, "from": 0.2, "fout": 0.05})
	var behind := -cam * r * GODDESS_BACK
	var fit := GodSkillArt.fit(s, s.global_position + behind, 6.4 * GODDESS_SIZE + GODDESS_AT, 0.7)
	LunarSkillArt._column(s, behind, 2.2, 12.0, p.deep, time * 0.25, total - time * 0.25 - 0.2, 0.3, {"grow": 0.5, "from": 0.2, "fout": 0.8})
	s.add(Meshes.get_mesh("goddess"), K.SOLID, (p.goddess as Dictionary).merged(GODDESS_LOOK), behind + Vector3.UP * GODDESS_FROM, Vector3.ONE * GODDESS_SIZE * fit,
		Vector3(0, face, 0), time * 0.2, total - time * 0.2 - 0.1,
		{"grow": 0.6, "from": 0.6, "travel": Vector3.DOWN * (GODDESS_FROM - GODDESS_AT), "tw": Vector2(0.0, time * 0.8), "ease": 2, "fin": 0.4, "fout": 0.7, "bob": 0.12})
	s.add(K.mesh("quad"), K.GLOW, (p.accent as Dictionary).merged({"mode": 1, "p1": 1.0, "gain": 0.6}), behind + Vector3.UP * (GODDESS_FROM + 6.0 * GODDESS_SIZE * fit) - cam * 0.4, Vector3.ONE * 1.8 * fit, Vector3.ZERO, time * 0.2, total - time * 0.2 - 0.1,
		{"grow": 0.6, "from": 0.3, "travel": Vector3.DOWN * (GODDESS_FROM - GODDESS_AT), "tw": Vector2(0.0, time * 0.8), "ease": 2, "fin": 0.4, "fout": 0.7, "yaw_cam": true})
	return true


static func wave(art: StarSkillArt, parent: Node3D, skill: Dictionary, index: int, point: Vector3, source: Vector3) -> bool:
	var p := _p(skill)
	var r := _radius(skill)
	K.layer(art, K.mesh("quad"), K.GLOW, (p.light as Dictionary).merged({"mode": 1, "p1": 1.0, "gain": 0.55}), Vector3.UP * 0.09, Vector3.ONE * r * 0.9, K.FLAT, 0.55,
		{"initial": 1.0, "grow_time": 0.01, "fade_in": 0.01, "decay": 0.75})
	var w := K.open(parent, Vector3(point.x, 0, point.z), 1.2, "GodWave%d_%s" % [index, ID], source)
	if not w:
		return true
	w.rotation = Vector3.ZERO
	var cam := w.toward_camera()
	var side := cam.cross(Vector3.UP).normalized()
	var behind := -cam * r * GODDESS_BACK + Vector3.UP * 4.5
	var fx := Fx.new(w)
	match index % 4:
		0, 1:
			var s := 1.0 if index == 0 else -1.0
			var hand := behind + side * s * 2.6
			for k in 5:
				var f := float(k) / 4.0
				var spot := side * s * lerpf(0.8, -0.8, f) * r * 0.7 + cam * lerpf(-0.3, 0.4, absf(f - 0.5) * 2.0) * r * 0.5 + Vector3.UP * 0.9
				var t := 0.04 * float(k)
				LunarSkillArt._slash(w, spot, r * 0.26, p.deep if k % 2 == 0 else p.accent, cam, s * (0.4 + 0.25 * f), t + 0.06, 0.5, 0.85)
				fx.tracer(hand, spot, 0.35, p.deep, t, 0.06, 0.2, 0.9)
				fx.solid(Meshes.get_mesh("blade"), p.blade, Transform3D(Basis.from_euler(Vector3(0, atan2(cam.x, cam.z), s * 0.4)).scaled(Vector3.ONE * 0.9), spot), t + 0.04, 0.3)
				fx.flash(spot, 1.4, p.light, t + 0.08, 0.22)
				fx.ring(Vector3(spot.x, 0.06, spot.z), 1.3, p.deep, t + 0.1, 0.45)
		2:
			for s in [1.0, -1.0]:
				LunarSkillArt._slash(w, Vector3.UP * 1.2, r * 0.55, p.deep, cam, s * 0.78, 0.04 + 0.1 * (0.5 - s * 0.5), 0.55, 0.9)
				LunarSkillArt._slash(w, Vector3.UP * 1.2 - cam * 0.2, r * 0.6, p.accent, cam, s * 0.78, 0.06 + 0.1 * (0.5 - s * 0.5), 0.5, 0.55)
			fx.flash(Vector3.UP * 1.2, 2.6, p.accent, 0.12, 0.3)
			fx.sparks(Vector3.UP * 1.2, 18, p.light, 0.12, 8.0, 0.55, 0.18, Vector3.UP, 1.0)
			fx.scorch(Vector3.UP * 0.05, r * 0.5, 0.1, 1.2, Vector2(1.0, 0.18), atan2(side.x, side.z) + 0.78)
			fx.scorch(Vector3.UP * 0.051, r * 0.5, 0.2, 1.2, Vector2(1.0, 0.18), atan2(side.x, side.z) - 0.78)
		3:
			var n := fx.n_of(8, 4)
			for k in n:
				var a := TAU * float(k) / float(n)
				var out := Vector3(sin(a), 0, cos(a))
				var t := 0.02 * float(k)
				LunarSkillArt._slash(w, out * r * 0.45 + Vector3.UP * 0.7, r * 0.26, p.deep if k % 2 == 0 else p.accent, Vector3.UP, a, t, 0.5, 0.9)
				fx.solid(Meshes.get_mesh("blade"), p.blade, Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * 0.8), out * r * 0.6 + Vector3.UP * 0.7), t + 0.05, 0.3)
			fx.ring(Vector3.UP * 0.08, r * 1.0, p.light, 0.05, 0.6, Vector3.UP, 0.7)
			fx.ring(Vector3.UP * 0.09, r * 0.6, p.accent, 0.12, 0.5)
	fx.stardust(Vector3.ZERO, r * 0.7, 10, p.light, 0.05, 0.8, 2.0)
	fx.flush()
	var beats: Array = StarSkillData.GOD_BEATS
	if index + 2 != beats.size():
		return true
	var gap := float(beats[index + 1]) - float(beats[index])
	var d := K.open(parent, Vector3(point.x, 0, point.z), gap + 0.3, "GodMoonFall_" + ID, source)
	if d:
		d.rotation = Vector3.ZERO
		var c := d.toward_camera()
		var sky := -c * r * 0.6 + Vector3.UP * MOON_UP
		LunarSkillArt._moon(d, sky, MOON_SIZE, p.moon, p.deep, 0.0, gap + 0.06,
			{"grow": 0.01, "from": 1.0, "travel": Vector3.UP * 2.4 - sky, "tw": Vector2(0.05, gap), "ease": 1, "fin": 0.01, "fout": 0.02, "to": Vector3.ONE * 1.3})
		LunarSkillArt._column(d, Vector3.ZERO, 1.3, 10.0, p.deep, gap * 0.4, gap * 0.6 + 0.2, 0.4)
	return true


static func finale(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, source: Vector3) -> bool:
	var p := _p(skill)
	var r := _radius(skill)
	K.layer(art, K.mesh("quad"), K.GLOW, (p.accent as Dictionary).merged({"mode": 1, "p1": 1.3, "p2": 1.0, "gain": 0.5}), Vector3.UP * 0.1, Vector3.ONE * r * 1.15, K.FLAT, 1.0,
		{"initial": 1.0, "grow_time": 0.01, "fade_in": 0.01, "decay": 0.8})
	var extras := GodSkillArt.extra_roots(2)
	_avatar(parent, p, r, point, source, extras)
	var f := K.open(parent, Vector3(point.x, 0, point.z), 3.4, "GodFinale_" + ID, source)
	if not f:
		return true
	f.rotation = Vector3.ZERO
	LunarSkillArt._moon(f, Vector3.UP * 2.4, MOON_SIZE, p.moon, p.deep, 0.0, 0.22, {"grow": 0.01, "from": 1.0, "to": Vector3.ONE * 1.25, "fin": 0.01, "fout": 0.06})
	f.add(K.mesh("sphere"), K.GLOW, (p.deep as Dictionary).merged({"mode": 15, "gain": 0.35}), Vector3.UP * 2.0, Vector3.ONE * r * 0.45, Vector3.ZERO, 0.15, 0.6,
		{"grow": 0.45, "from": 0.25, "fin": 0.01, "fout": 0.35})
	LunarSkillArt._column(f, Vector3.ZERO, 0.7, 12.0, p.light, 0.15, 0.9, 0.35, {"to": Vector3(0.3, 1.0, 0.3)})
	LunarSkillArt._column(f, Vector3.ZERO, r * 0.4, 4.0, p.deep, 0.18, 0.8, 0.28, {"grow": 0.5, "from": 0.2})
	f.add(K.mesh("quad"), K.GLOW, (p.accent as Dictionary).merged({"mode": 1, "p1": 1.4, "p2": 1.0, "gain": 0.6}), Vector3.UP * 0.1, Vector3.ONE * r * 1.35, K.FLAT, 0.06, 0.8, {"fin": 0.01})
	f.add(K.mesh("quad"), K.GLOW, (p.accent as Dictionary).merged({"mode": 1, "p1": 0.9, "gain": 0.75, "prism": 0.5}), Vector3.UP * 0.11, Vector3.ONE * r * 2.0, K.FLAT, 0.14, 1.0, {"fin": 0.01})
	var n: int = [4, 6, 8][K.quality()]
	for k in n:
		var a := TAU * float(k) / float(n) + 0.2
		var out := Vector3(sin(a), 0, cos(a))
		LunarSkillArt._blade(f, out * 1.2 + Vector3.UP * 1.3, 1.2, p.blade, Vector3(0, a - PI * 0.5, 0), 0.15, 0.55,
			{"grow": 0.0, "travel": out * r * 0.75 - Vector3.UP * 0.6, "tw": Vector2(0.0, 0.5), "ease": 2, "fin": 0.01, "fout": 0.2})
	var fx := Fx.new(f)
	fx.flash(Vector3.UP * 2.0, 4.5, p.deep, 0.15, 0.35)
	fx.glyph(Vector3.UP * 0.12, r * 0.75, p.accent, 0.1, 2.2, 12, Vector3.UP, 0.0)
	fx.sparks(Vector3.UP * 1.8, 30, p.light, 0.02, 10.0, 0.8, 0.2, Vector3.UP, 1.0)
	fx.feathers(Vector3.ZERO, r * 0.7, 20, p.feather, 0.1, 2.2, 1.1, 4.5)
	fx.stardust(Vector3.ZERO, r * 0.85, 24, p.light, 0.2, 1.6, 3.5, 0.28)
	LunarSkillArt._afterglow(fx, Vector3.ZERO, r * 0.8, p, 0.4, 2.2)
	fx.flush()
	LunarSkillArt._light(f, Vector3.UP * 2.5, p.lamp, 3.0, 18.0, 0.0, 0.7)
	return true


static func _avatar(parent: Node3D, p: Dictionary, r: float, point: Vector3, source: Vector3, extras: int) -> void:
	if extras < 1:
		return
	var a := K.open(parent, Vector3(point.x, 0, point.z), 2.2, "StarGodAvatar_" + ID, source)
	if a:
		a.rotation = Vector3.ZERO
		var cam := a.toward_camera()
		var fit := GodSkillArt.fit(a, a.global_position - cam * r * GODDESS_BACK, 6.4 * GODDESS_SIZE + 3.0, 0.7)
		a.add(Meshes.get_mesh("goddess"), K.SOLID, (p.goddess as Dictionary).merged(GODDESS_LOOK).merged({"flap": 0.4, "flap_rate": 3.0}), -cam * r * GODDESS_BACK + Vector3.UP * GODDESS_AT, Vector3.ONE * GODDESS_SIZE * fit,
			Vector3(0, atan2(cam.x, cam.z), 0), 0.0, 1.8, {"travel": Vector3.UP * 3.0, "tw": Vector2(0.2, 1.8), "ease": 1, "fin": 0.01, "fout": 1.2})
	if extras < 2:
		return
	var t := K.open(parent, Vector3(point.x, 0, point.z), 2.4, "StarGodTemple_" + ID, source)
	if not t:
		return
	t.rotation = Vector3.ZERO
	for k in 8:
		var ang := TAU * float(k) / 8.0 + 0.2
		var at := Vector3(sin(ang), 0, cos(ang)) * r * 0.92
		var start := 0.04 * float(k)
		LunarSkillArt._column(t, at, 0.45, 5.0, p.accent if k % 2 == 0 else p.deep, start, 1.8, 0.4, {"grow": 0.3, "from": 0.1})
		LunarSkillArt._blade(t, at + Vector3.UP * 5.2, 0.7, p.blade, Vector3(0, ang, PI * 0.5 + PI * float(k) / 4.0), start + 0.1, 1.6,
			{"grow": 0.3, "from": 0.2, "spin": Vector3(0, 1.5, 0), "fin": 0.1, "fout": 0.5})
