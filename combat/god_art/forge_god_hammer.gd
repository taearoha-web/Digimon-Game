extends RefCounted

const K := preload("res://combat/god_art/_kit_ranged.gd")
const Fx := preload("res://combat/mechanic_art/mech_fx.gd")
const Meshes := preload("res://combat/mechanic_art/mech_meshes.gd")
const ID := "forge_god_hammer"

const ANVIL_SIZE := 3.0
const ANVIL_UP := 4.2
const ANVIL_BACK := 0.45

const HAMMER_SIZE := 1.7
const HAMMER_DOWN := 1.32

const SLAM_SIZE := 3.0


static func _radius(skill: Dictionary) -> float:
	return clampf(float(skill.get("radius", 9.0)), 4.0, 10.0)


static func _anvil_at(cam: Vector3, r: float) -> Vector3:
	return -cam * r * ANVIL_BACK + Vector3.UP * ANVIL_UP


static func _face_at(cam: Vector3, r: float) -> Vector3:
	return _anvil_at(cam, r) + Vector3.UP * 1.03 * ANVIL_SIZE + cam.cross(Vector3.UP).normalized() * 0.12 * ANVIL_SIZE


static func telegraph(art: StarSkillArt, caster: Node3D, skill: Dictionary, point: Vector3, time: float) -> bool:
	var parent := art.get_parent() as Node3D if is_instance_valid(art) else null
	if parent == null or not is_instance_valid(caster):
		return true
	var r := _radius(skill)
	var beats: Array = StarSkillData.GOD_BEATS
	var total := time + float(beats.back()) + 1.4
	var cast := time + float(beats.back()) + 0.45
	var origin := caster.global_position
	var me := K.open(parent, Vector3(origin.x, 0, origin.z), time + 0.4, "StarGodMech_" + ID, origin - (point - origin))
	if me:
		me.bind(caster, ID, cast, time)
		MechanicSkillArt._seal(me, Vector3.ZERO, 2.0, MechanicSkillArt.GOLD, MechanicSkillArt.GOLD_LOOK, 0.0, time + 0.35, 1.2, 0.4)
		me.add(K.mesh("column"), K.GLOW, MechanicSkillArt.FIRE.merged({"mode": 3, "p1": 2.5, "p2": 0.5, "gain": 0.4}), Vector3.ZERO, Vector3(0.9, 6.0, 0.9), Vector3.ZERO, 0.0, time * 0.8,
			{"grow": 0.3, "from": 0.3, "fin": 0.05, "fout": 0.3})
		var fx := Fx.new(me)
		fx.gather(MechanicSkillArt.HAND, 2.2, 14, MechanicSkillArt.SPARK, 0.0, time)
		fx.steam(Vector3(0, 1.5, -0.45), 4, 0.0, 0.9, 0.6, 1.6, 0.3)
		fx.flush()
	var g := K.open(parent, Vector3(point.x, 0, point.z), total, "StarGodGround_" + ID, origin)
	if not g:
		return true
	g.rotation = Vector3.ZERO
	g.bind(caster, ID, cast, time)
	MechanicSkillArt._seal(g, Vector3.ZERO, r * 0.9, MechanicSkillArt.FIRE, MechanicSkillArt.BRASS_LOOK, 0.0, total - 0.2, 0.25, 0.55)
	var fx := Fx.new(g)
	fx.motes(Vector3.ZERO, r * 0.8, 16, MechanicSkillArt.FIRE, time * 0.3, total - time * 0.3 - 0.3, 3.0)
	fx.flush()
	if GodSkillArt.extra_roots(1) < 1:
		return true
	var s := K.open(parent, Vector3(point.x, 0, point.z), total, "StarGodSky_" + ID, origin)
	if not s:
		return true
	s.rotation = Vector3.ZERO
	s.bind(caster, ID, cast, time)
	var cam := s.toward_camera()
	var side := cam.cross(Vector3.UP).normalized()
	var anvil := _anvil_at(cam, r)
	var hold := time + float(beats[beats.size() - 2]) + 0.12
	s.add(Meshes.get_mesh("anvil"), K.SOLID, MechanicSkillArt.GOLD_LOOK.merged({"tint": Color("c8ccd8")}), anvil + Vector3.DOWN * 2.0, Vector3.ONE * ANVIL_SIZE,
		Vector3(0, atan2(side.x, side.z) - PI * 0.5, 0), time * 0.15, hold + 0.5 - time * 0.15,
		{"grow": time * 0.5, "from": 0.3, "travel": Vector3.UP * 2.0, "tw": Vector2(time * 0.15, time * 0.75), "ease": 2, "fin": 0.2, "fout": 0.35, "bob": 0.08})
	s.add(K.mesh("quad"), K.GLOW, MechanicSkillArt.FIRE.merged({"mode": 2, "p1": 14.0, "p2": 0.45, "gain": 0.55}), anvil + Vector3.UP * 1.6 - cam * 0.8, Vector3.ONE * 6.5, Vector3.ZERO, time * 0.3, hold + 0.4 - time * 0.3,
		{"grow": time * 0.6, "from": 0.2, "yaw_cam": true, "fin": 0.2, "fout": 0.3})
	var face := _face_at(cam, r)
	var reach := 2.75 * HAMMER_SIZE
	var grip := face - side * reach * sin(HAMMER_DOWN) - Vector3.UP * (reach * cos(HAMMER_DOWN) - 0.53 * HAMMER_SIZE)
	var swing: Array = [0.0, -0.5, time * 0.8, -0.9]
	for k in beats.size() - 1:
		var b := time + float(beats[k])
		swing.append_array([b - 0.13, -0.85, b, HAMMER_DOWN, b + 0.05, HAMMER_DOWN - 0.05])
	swing.append_array([hold, -0.6])
	MechanicSkillArt._hammer(s, grip, HAMMER_SIZE, MechanicSkillArt.GOLD_LOOK, atan2(side.x, side.z), swing, time * 0.2, hold - time * 0.2,
		{"grow": time * 0.5, "from": 0.2, "fin": 0.2, "fout": 0.12})
	return true


static func wave(art: StarSkillArt, parent: Node3D, skill: Dictionary, index: int, point: Vector3, source: Vector3) -> bool:
	var r := _radius(skill)
	K.layer(art, K.mesh("quad"), K.GLOW, MechanicSkillArt.FIRE.merged({"mode": 1, "p1": 1.0, "gain": 0.55}), Vector3.UP * 0.09, Vector3.ONE * r * 0.9, K.FLAT, 0.55,
		{"initial": 1.0, "grow_time": 0.01, "fade_in": 0.01, "decay": 0.75})
	var w := K.open(parent, Vector3(point.x, 0, point.z), 1.6, "GodWave%d_%s" % [index, ID], source)
	if not w:
		return true
	w.rotation = Vector3.ZERO
	var cam := w.toward_camera()
	var side := cam.cross(Vector3.UP).normalized()
	var face := _face_at(cam, r)
	var fx := Fx.new(w)
	var q := K.quality()
	fx.flash(face, 2.4, MechanicSkillArt.GOLD, 0.0, 0.25)
	if q > 0:
		fx.sparks(face, fx.n_of(16), MechanicSkillArt.SPARK, 0.0, 9.0, 0.55, 0.17, Vector3.UP, 1.0)
		fx.ring(face, 1.6, MechanicSkillArt.SPARK, 0.0, 0.3, cam, 0.5)
	var spots: Array = []
	match index % 4:
		0:
			for k in 6:
				var a := TAU * float(k) / 6.0 + 0.3
				spots.append(Vector3(sin(a), 0, cos(a)) * r * 0.72)
		1:
			for k in 5:
				var f := lerpf(-0.8, 0.8, float(k) / 4.0)
				spots.append(side * r * f + cam * r * 0.25 * (1.0 - absf(f)))
		2:
			if q > 0:
				MechanicSkillArt.grooves(fx, Vector3.ZERO, 6 if K.lean() else 7, r * 0.8, 0.2, 1.2)
			spots.append(Vector3.ZERO)
		_:
			for k in 4:
				var a := TAU * float(k) / 4.0 + 0.8
				spots.append(Vector3(sin(a), 0, cos(a)) * r * 0.4)
				spots.append(Vector3(sin(a + 0.78), 0, cos(a + 0.78)) * r * 0.85)
	var flight := 0.28
	var count := mini(spots.size(), [3, 5, 8][q])
	for k in count:
		var spot: Vector3 = spots[k * spots.size() / count]
		var d := 0.02 * float(k)
		if k < [2, 3, 8][q]:
			w.add(K.mesh("sphere"), K.GLOW, MechanicSkillArt.FIRE.merged({"mode": 0, "billboard": true, "gain": 1.2}), face, Vector3.ONE * 0.6, Vector3.ZERO, d, flight + 0.02,
				{"travel": spot + Vector3.UP * 0.3 - face, "tw": Vector2(d, d + flight), "ease": 1, "lob": 1.5, "fin": 0.02, "fout": 0.03})
		if q == 0:
			fx.flash(spot + Vector3.UP * 0.4, 1.8, Fx.BLAST, d + flight, 0.3)
			fx.scorch(spot + Vector3.UP * 0.03, 1.1, d + flight, 1.2)
		else:
			fx.fireball(spot + Vector3.UP * 0.4, 1.1, d + flight, 0.0, 3)
		if q == 2:
			fx.ring(spot + Vector3.UP * 0.06, 1.4, MechanicSkillArt.FIRE, d + flight, 0.35)
	fx.ring(Vector3.UP * 0.08, r * 0.95, MechanicSkillArt.FIRE, flight, 0.5, Vector3.UP, 0.6)
	fx.flush()
	var beats: Array = StarSkillData.GOD_BEATS
	if index + 2 != beats.size():
		return true
	var gap := float(beats[index + 1]) - float(beats[index])
	var reach := 2.75 * SLAM_SIZE
	var down := acos(clampf((0.53 * SLAM_SIZE - 0.35) / reach, -1.0, 1.0))
	var grip := -side * reach * sin(down) + Vector3.UP * 0.35
	var h := K.open(parent, Vector3(point.x, 0, point.z) + grip, gap + 0.5, "GodHammerFall_" + ID, source)
	if h:
		h.rotation = Vector3.ZERO
		MechanicSkillArt._hammer(h, Vector3.ZERO, SLAM_SIZE, MechanicSkillArt.GOLD_LOOK, atan2(side.x, side.z),
			[0.0, -0.4, gap * 0.6, -0.8, gap, down + 0.1, gap + 0.06, down], 0.0, gap + 0.45, {"grow": gap * 0.5, "from": 0.4, "fout": 0.3})
		MechanicSkillArt._swoosh(h, Vector3.ZERO, reach * 1.02, MechanicSkillArt.GOLD, side, gap - 0.14, 0.34, 1.0)
	return true


static func finale(art: StarSkillArt, parent: Node3D, skill: Dictionary, point: Vector3, source: Vector3) -> bool:
	var r := _radius(skill)
	K.layer(art, K.mesh("quad"), K.GLOW, MechanicSkillArt.GOLD.merged({"mode": 1, "p1": 1.3, "p2": 1.0, "gain": 0.5}), Vector3.UP * 0.1, Vector3.ONE * r * 1.15, K.FLAT, 1.0,
		{"initial": 1.0, "grow_time": 0.01, "fade_in": 0.01, "decay": 0.8})
	_avatar(parent, r, point, source, GodSkillArt.extra_roots(2))
	var f := K.open(parent, Vector3(point.x, 0, point.z), 3.0, "GodFinale_" + ID, source)
	if not f:
		return true
	f.rotation = Vector3.ZERO
	var fx := Fx.new(f)
	MechanicSkillArt._crater(fx, Vector3.ZERO, r * 0.55, MechanicSkillArt.GOLD, 0.0)
	MechanicSkillArt.grooves(fx, Vector3.ZERO, [6, 8, 10][K.quality()], r * 0.95, 0.02, 1.8)
	fx.ring(Vector3.UP * 0.1, r * 1.2, MechanicSkillArt.GOLD, 0.04, 0.7, Vector3.UP, 0.7)
	fx.ring(Vector3.UP * 0.11, r * 0.7, MechanicSkillArt.FIRE, 0.12, 0.55)
	fx.flash(Vector3.UP * 1.2, 4.0, MechanicSkillArt.GOLD, 0.0, 0.35)
	fx.sparks(Vector3.UP * 1.0, fx.n_of(28), MechanicSkillArt.SPARK, 0.0, 11.0, 0.7, 0.2, Vector3.UP, 1.0)
	fx.debris(Vector3.UP * 1.0, [5, 7, 9][K.quality()], MechanicSkillArt.GOLD_LOOK, 0.0, r * 0.65, 0.3, 0.8)
	fx.steam(Vector3.ZERO, 8, 0.45, 1.4, 1.2, 1.2, r * 0.6)
	fx.dazed(Vector3.UP * 2.6, MechanicSkillArt.SPARK, 0.15)
	fx.flush()
	f.add(K.mesh("column"), K.GLOW, MechanicSkillArt.FIRE.merged({"mode": 3, "p1": 2.5, "p2": 0.5, "gain": 0.45}), Vector3.ZERO, Vector3(2.2, 9.0, 2.2), Vector3.ZERO, 0.0, 1.0,
		{"to": Vector3(0.4, 1.0, 0.4), "fin": 0.02, "fout": 0.45})
	MechanicSkillArt._light(f, Vector3.UP * 2.0, MechanicSkillArt.LAMP_FIRE, 3.2, r + 6.0, 0.0, 0.7)
	return true


static func _avatar(parent: Node3D, r: float, point: Vector3, source: Vector3, extras: int) -> void:
	if extras < 1:
		return
	var a := K.open(parent, Vector3(point.x, 0, point.z), 2.0, "StarGodAvatar_" + ID, source)
	if a:
		a.rotation = Vector3.ZERO
		var cam := a.toward_camera()
		var side := cam.cross(Vector3.UP).normalized()
		var anvil := _anvil_at(cam, r)
		a.add(Meshes.get_mesh("anvil"), K.SOLID, MechanicSkillArt.GOLD_LOOK.merged({"tint": Color("c8ccd8")}), anvil, Vector3.ONE * ANVIL_SIZE,
			Vector3(0, atan2(side.x, side.z) - PI * 0.5, 0), 0.0, 1.6, {"travel": Vector3.UP * 3.0, "tw": Vector2(0.15, 1.6), "ease": 1, "fin": 0.01, "fout": 1.0, "to": Vector3.ONE * 0.6})
		var fx := Fx.new(a)
		fx.smoke(anvil + Vector3.UP * 1.5, 2.0, 5, 0.1, 1.5, 1.6)
		fx.flush()
	if extras < 2:
		return
	var t := K.open(parent, Vector3(point.x, 0, point.z), 2.2, "StarGodTemple_" + ID, source)
	if not t:
		return
	t.rotation = Vector3.ZERO
	var fx := Fx.new(t)
	for k in 8:
		var ang := TAU * float(k) / 8.0 + 0.2
		var at := Vector3(sin(ang), 0, cos(ang)) * r * 0.95
		fx.jet(at, Vector3.UP, 3.5, 0.05 + 0.04 * float(k), 0.9, 0.7)
		fx.fireball(at + Vector3.UP * 0.3, 0.6, 0.04 * float(k), 0.0, 2)
	fx.flush()
