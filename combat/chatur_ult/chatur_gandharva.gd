extends "res://combat/chatur_ult/_chatur_ult.gd"

const SKIN := Color("ffe6cc")
const HAIR := Color("4a2a5a")
const ROSE := Color("ff6fbe")
const BLUSH := Color("ffc4e6")
const GILT := Color("ffc94a")
const SILK := Color("fff6fb")
const GOD_UNITS := 5.0
const GOD_SCALE := 2.0

const FORWARD := 4.4

const HARP := Vector3(-0.72, 2.75, 0.62)
const LOOK := {"tint": Color.WHITE, "ember": Color("fff0f8"), "glow": Color("ffb0e0"), "shadow": Color("6a3a7a"), "rim": 0.7, "flap": 0.3, "flap_rate": 3.2, "spread": 1.0}
const NOTE_LOOK := {"tint": Color.WHITE, "ember": Color("ffe0f2"), "glow": Color("fff0a0"), "shadow": Color("7a2a6a"), "rim": 0.8}
const ROSE_GLOW := {"c_core": Color("fff4fb"), "c_mid": Color("ff8fd0"), "c_edge": Color("a0306a")}
const SKY_GLOW := {"c_core": Color("f4fbff"), "c_mid": Color("8fd8ff"), "c_edge": Color("3a5aa0")}

static var _meshes := {}

var _harp := Vector3.INF


static func warm() -> void:
	for kind in ["gandharva", "note", "notes"]:
		mesh_of(kind)


static func mesh_of(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"gandharva": _meshes[kind] = _gandharva()
			"note": _meshes[kind] = _note(false)
			"notes": _meshes[kind] = _note(true)
	return _meshes[kind]


func god_art(g: GodRangedKit, life: float) -> void:
	var fwd := Vector3(0, 0, FORWARD)
	var fit := GodSkillArt.fit(_field, god_spot() + cam_dir * FORWARD, GOD_UNITS * GOD_SCALE, 0.6) if is_instance_valid(_field) else 1.0
	var s := GOD_SCALE * fit
	var lift := 0.8 * fit
	var body := fwd + Vector3(0, lift, 0)
	var appear := {"grow": 0.45, "from": 0.3, "travel": Vector3.DOWN * 2.5 * fit, "tw": Vector2(0.0, 0.55), "ease": 2, "fin": 0.2, "fout": 0.5, "bob": 0.2}
	_harp = g.to_global(body + HARP * s) if g.is_inside_tree() else Vector3.INF
	g.add(K.mesh("quad"), K.GLOW, ROSE_GLOW.merged({"mode": 17, "p1": 14.0, "p2": 0.5, "gain": 0.9}), body + Vector3(0, 3.0 * s, -1.3), Vector3.ONE * 2.4 * s, Vector3.ZERO, 0.2, life - 0.2,
		{"spin": Vector3(0, 0, -0.4), "fin": 0.2, "fout": 0.5, "priority": -1})
	g.add(K.mesh("quad"), K.GLOW, ROSE_GLOW.merged({"mode": 2, "p1": 12.0, "p2": 0.35, "gain": 0.6}), body + Vector3(0, 3.1 * s, -1.0), Vector3.ONE * 1.8 * s, Vector3.ZERO, 0.25, life - 0.25,
		{"grow": 0.4, "from": 0.2, "fin": 0.2, "fout": 0.5, "priority": -1})
	g.add(mesh_of("gandharva"), K.SOLID, LOOK, body + Vector3.UP * 2.5 * fit, Vector3.ONE * s, Vector3.ZERO, 0.0, life, appear)
	if not K.lean():
		for sx in [-1.0, 1.0]:
			var sm := s * 0.45
			var at := body + Vector3(sx * 2.3 * s, 1.0 * s, -0.8)
			g.add(mesh_of("gandharva"), K.SOLID, LOOK, at + Vector3.UP * 2.0 * fit, Vector3(-sx * sm, sm, sm), Vector3(0, -sx * 0.35, 0), 0.25, life - 0.25,
				appear.merged({"travel": Vector3.DOWN * 2.0 * fit, "bob": 0.3}))
	g.add(K.mesh("quad"), K.GLOW, ROSE_GLOW.merged({"mode": 0, "billboard": true, "p1": 1.5, "gain": 0.9}), body + HARP * s, Vector3.ONE * 0.8 * s, Vector3.ZERO, 0.55, life - 0.6,
		{"fin": 0.1, "fout": 0.4, "bob": 0.2})
	for k in (3 if K.lean() else 6):
		var sx := -1.0 if k % 2 == 0 else 1.0
		var at := body + Vector3(sx * (0.9 + 0.35 * float(k)) * s, (1.2 + 0.4 * float(k % 3)) * s, 0.5)
		g.add(mesh_of("note" if k % 3 != 1 else "notes"), K.SOLID, NOTE_LOOK, at, Vector3.ONE * 0.32 * s, Vector3(0, 0, sx * 0.2), 0.4 + 0.15 * float(k), 1.2,
			{"grow": 0.2, "from": 0.2, "travel": Vector3.UP * 1.4 * s, "fin": 0.1, "fout": 0.4, "bob": 0.15})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var cap := 5 if K.lean() else 10
	var flight := 0.2
	for i in live.size():
		if i >= cap:
			break
		var foe := live[i]
		var r := root(foot(foe), 0.8, "GandharvaNote%d" % index)
		if not r:
			continue
		var hit := Vector3.UP * height(foe)
		var yaw := atan2(cam_dir.x, cam_dir.z)
		if _harp != Vector3.INF:
			var from := _harp - foot(foe)
			r.add(mesh_of("notes" if (i + index) % 3 == 2 else "note"), K.SOLID, NOTE_LOOK, from, Vector3.ONE * (0.85 + 0.15 * float(index)), Vector3(0, yaw, 0), 0.0, flight + 0.12,
				{"travel": hit - from, "tw": Vector2(0.0, flight), "ease": 1, "lob": 1.2, "fin": 0.02, "fout": 0.1})
		var size := 1.7 + Kit.body(foe)
		match index:
			0:
				r.add(K.mesh("quad"), K.GLOW, ROSE_GLOW.merged({"mode": 1, "p1": 0.8, "p2": 0.7, "gain": 1.1}), Vector3.UP * 0.1, Vector3.ONE * size, K.FLAT, flight, 0.45,
					{"fin": 0.01, "fout": 0.2})
			1:
				r.add(K.mesh("quad"), K.GLOW, SKY_GLOW.merged({"mode": 1, "billboard": true, "p1": 0.7, "p2": 0.8, "gain": 1.1}), hit, Vector3.ONE * size, Vector3.ZERO, flight, 0.45,
					{"fin": 0.01, "fout": 0.2})
			_:
				r.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "gain": 1.3, "prism": 0.4}), hit, Vector3.ONE * (size + 0.4), Vector3.ZERO, flight, 0.45,
					{"fin": 0.01, "fout": 0.2})
	var reach := ChaturSkillData.REACH
	if index == 1:
		var g := root(mid, 1.0, "GandharvaRings")
		if g:
			for k in 2:
				g.add(K.mesh("quad"), K.GLOW, (ROSE_GLOW if k == 0 else SKY_GLOW).merged({"mode": 1, "p1": 0.6, "gain": 0.9}), Vector3.UP * (0.18 + 0.02 * k), Vector3.ONE * reach * (0.75 + 0.3 * k),
					K.FLAT, 0.12 * float(k), 0.7, {"fin": 0.01, "fout": 0.25})
	elif index == 2:
		var g := root(mid, 1.0, "GandharvaStaff")
		if g:
			var side := Vector3.UP.cross(cam_dir).normalized()
			for k in 5:
				var off := cam_dir * (float(k) - 2.0) * 1.1
				var half := sqrt(maxf(1.0, reach * reach * 0.8 - off.length_squared()))
				ground_band(g, off - side * half, off + side * half, 0.22, (ROSE_GLOW if k % 2 == 0 else GOLD).merged({"gain": 1.0}), 0.02 * float(k), 0.85)


func finale_art(live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var g := root(mid, 2.0, "GandharvaChord")
	if not g:
		return
	g.add(K.mesh("quad"), K.GLOW, ROSE_GLOW.merged({"mode": 1, "billboard": true, "p1": 0.7, "p2": 0.8, "gain": 0.8, "prism": 0.55}), Vector3.UP * 2.6,
		Vector3.ONE * 6.5, Vector3.ZERO, 0.05, 0.8, {"fin": 0.01, "fout": 0.3})
	g.add(K.mesh("quad"), K.GLOW, ROSE_GLOW.merged({"mode": 1, "p1": 1.0, "p2": 0.8, "gain": 0.9, "prism": 0.7}), Vector3.UP * 0.3, Vector3.ONE * reach * 1.25, K.FLAT, 0.05, 0.9,
		{"fin": 0.01, "fout": 0.3})
	var n := 7 if K.lean() else 14
	for k in n:
		var a := TAU * float(k) / float(n) + 0.2
		var out := Vector3(sin(a), 0, cos(a))
		var from := Vector3.UP * 2.2 + out * 0.8
		var yaw := atan2(cam_dir.x, cam_dir.z)
		g.add(mesh_of("notes" if k % 3 == 0 else "note"), K.SOLID, NOTE_LOOK, from, Vector3.ONE * 1.25, Vector3(0, yaw, 0.3 * sin(a)), 0.02 * float(k % 4), 1.2,
			{"travel": out * reach * (0.65 + 0.25 * K.rand(float(k) + 2.0)) + Vector3.DOWN * 1.2, "lob": 2.2, "ease": 2, "fin": 0.02, "fout": 0.35, "spin": Vector3(0, 0, 1.2 * sin(a * 3.0))})
	if _harp != Vector3.INF:
		var h := root(_harp, 0.8, "GandharvaHarp")
		if h:
			h.add(K.mesh("quad"), K.GLOW, ROSE_GLOW.merged({"mode": 2, "billboard": true, "p1": 10.0, "p2": 0.25, "gain": 0.8}), Vector3.ZERO, Vector3.ONE * 2.4, Vector3.ZERO, 0.0, 0.7,
				{"grow": 0.2, "from": 0.3, "fin": 0.01, "fout": 0.35})


static func _note(pair: bool) -> Mesh:
	var b := GodRangedKit.Build.new()
	var heads := [Vector3.ZERO, Vector3(0.62, 0.18, 0)] if pair else [Vector3.ZERO]
	for h: Vector3 in heads:
		b.emit = 0.55
		b.ball(h, Vector3(0.27, 0.2, 0.14), ROSE.lightened(0.2), ROSE, 10, 6)
		b.emit = 0.7
		b.tube([h + Vector3(0.23, 0.05, 0), h + Vector3(0.23, 1.05, 0)], [0.05, 0.05], 5, GILT, GILT)
	b.emit = 0.75
	if pair:
		b.tube([Vector3(0.23, 1.05, 0), Vector3(0.85, 1.23, 0)], [0.09, 0.09], 5, GILT, GILT)
	else:
		b.tube(GodRangedKit.Build.bezier(Vector3(0.23, 1.05, 0), Vector3(0.6, 0.85, 0), Vector3(0.52, 0.5, 0), 5), [0.07, 0.06, 0.05, 0.04, 0.03, 0.02], 5, GILT, Color("fff2a0"))
	return b.commit()


static func _gandharva() -> Mesh:
	var b := GodRangedKit.Build.new()
	var x := Vector3(1, 0, 0)
	var z := Vector3(0, 0, 1)
	b.xf = Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.18))
	for side in [-1.0, 1.0]:
		GodRangedKit._wing(b, side, 1, Vector3(side * 0.16, 3.0, 0), 38.0, 3.0, ROSE)
		GodRangedKit._wing(b, side, 2, Vector3(side * 0.16, 2.75, 0), -6.0, 3.3, BLUSH)
	b.xf = Transform3D.IDENTITY
	b.emit = 0.45
	b.loft([
		[Vector3(0, 0.0, -0.3), x * 0.03, z * 0.03, ROSE],
		[Vector3(0, 0.45, -0.18), x * 0.28, z * 0.2, ROSE],
		[Vector3(0, 1.3, -0.04), x * 0.44, z * 0.28, BLUSH],
		[Vector3(0, 2.1, 0.0), x * 0.33, z * 0.22, SILK],
		[Vector3(0, 2.4, 0.0), x * 0.26, z * 0.19, GILT],
		[Vector3(0, 2.52, 0.0), x * 0.26, z * 0.19, GILT],
		[Vector3(0, 2.92, 0.0), x * 0.4, z * 0.21, SILK],
		[Vector3(0, 3.1, 0.0), x * 0.28, z * 0.17, SKIN],
		[Vector3(0, 3.24, 0.0), x * 0.1, z * 0.1, SKIN]], 10)
	b.emit = 0.8
	var collar := []
	var collar_r := []
	for k in 13:
		var a := PI * float(k) / 12.0
		collar.append(Vector3(cos(a) * 0.36, 3.0 - sin(a) * 0.22, 0.14 + sin(a) * 0.1))
		collar_r.append(0.045)
	b.tube(collar, collar_r, 5, GILT, GILT)
	b.quad(Vector3(-0.12, 2.42, 0.22), Vector3(0.12, 2.42, 0.22), Vector3(0.09, 1.3, 0.34), Vector3(-0.09, 1.3, 0.34), GILT, Color("ffe08a"))
	b.emit = 0.35
	b.ball(Vector3(0, 3.5, 0.02), Vector3(0.28, 0.31, 0.28), SKIN.lightened(0.1), SKIN, 12, 7)
	b.emit = 0.15
	b.loft([
		[Vector3(0, 3.66, -0.05), x * 0.3, z * 0.27, HAIR],
		[Vector3(0, 3.4, -0.16), x * 0.34, z * 0.24, HAIR],
		[Vector3(0, 2.9, -0.26), x * 0.3, z * 0.14, HAIR],
		[Vector3(0, 2.3, -0.32), x * 0.2, z * 0.08, HAIR.lightened(0.15)],
		[Vector3(0, 1.9, -0.3), x * 0.04, z * 0.03, HAIR.lightened(0.25)]], 8)
	b.emit = 0.0
	for sx in [-1.0, 1.0]:
		b.ball(Vector3(sx * 0.1, 3.52, 0.27), Vector3(0.04, 0.05, 0.03), Color("2a1a3a"), Color("2a1a3a"), 6, 4)
	b.emit = 0.6
	var top := Vector3(0, 3.66, 0.0)
	b.loft([[top, x * 0.3, z * 0.3, GILT],
		[top + Vector3.UP * 0.12, x * 0.27, z * 0.27, Color("ffe08a")],
		[top + Vector3.UP * 0.14, x * 0.22, z * 0.22, GILT],
		[top + Vector3.UP * 0.32, x * 0.19, z * 0.19, Color("ffe08a")],
		[top + Vector3.UP * 0.34, x * 0.15, z * 0.15, GILT],
		[top + Vector3.UP * 0.55, x * 0.12, z * 0.12, Color("ffe08a")],
		[top + Vector3.UP * 0.57, x * 0.09, z * 0.09, GILT],
		[top + Vector3.UP * 1.25, x * 0.01, z * 0.01, Color("fff6c8")]], 10)
	for sx in [-1.0, 1.0]:
		b.cone(Vector3(sx * 0.26, 3.52, 0.0), Vector3(sx * 0.5, 3.75, -0.08), 0.07, 4, GILT, Color("fff6c8"))
	b.emit = 1.0
	b.ball(top + Vector3(0, 0.1, 0.27), Vector3.ONE * 0.06, Color("ff8fd0"), ROSE, 6, 4)
	b.emit = 0.35
	b.tube([Vector3(-0.36, 2.92, 0.0), Vector3(-0.62, 2.5, 0.28), Vector3(-0.5, 2.3, 0.5)], [0.09, 0.075, 0.065], 6, SKIN, SKIN)
	b.tube([Vector3(0.36, 2.92, 0.0), Vector3(0.45, 2.5, 0.42), Vector3(-0.45, 2.75, 0.68)], [0.09, 0.075, 0.065], 6, SKIN, SKIN)
	b.emit = 0.8
	b.ball(Vector3(-0.62, 2.5, 0.28), Vector3.ONE * 0.08, GILT, GILT, 5, 3)
	b.ball(Vector3(0.45, 2.5, 0.42), Vector3.ONE * 0.08, GILT, GILT, 5, 3)
	b.emit = 0.55
	var box := GodRangedKit.Build.bezier(Vector3(-0.42, 2.0, 0.6), Vector3(-0.85, 2.4, 0.62), Vector3(-1.05, 3.35, 0.6), 8)
	b.tube(box, [0.12, 0.13, 0.13, 0.12, 0.11, 0.09, 0.08, 0.07, 0.06], 7, Color("d89a3a"), GILT)
	var neck := GodRangedKit.Build.bezier(Vector3(-1.05, 3.35, 0.6), Vector3(-0.7, 3.75, 0.6), Vector3(-0.2, 3.25, 0.62), 8)
	b.tube(neck, [0.06, 0.06, 0.055, 0.05, 0.05, 0.05, 0.05, 0.05, 0.06], 6, GILT, Color("ffe08a"))
	b.tube([Vector3(-0.2, 3.25, 0.62), Vector3(-0.42, 2.0, 0.6)], [0.045, 0.045], 5, GILT, GILT)
	b.emit = 1.0
	b.ball(Vector3(-0.2, 3.25, 0.62), Vector3.ONE * 0.09, Color("ff8fd0"), ROSE, 6, 4)
	for k in 7:
		var t := 0.2 + 0.1 * float(k)
		var lo: Vector3 = box[int(round(t * 8.0))]
		var hi: Vector3 = neck[mini(8, int(round((1.0 - t) * 8.0 * 0.9 + 0.8)))]
		b.tube([lo + Vector3(0.05, 0, 0.02), hi + Vector3(0, -0.04, 0.02)], [0.018, 0.018], 3, Color("fff4fb"), Color("ffd0ee"))
	b.emit = 0.5
	for sx in [-1.0, 1.0]:
		b.tube(GodRangedKit.Build.bezier(Vector3(sx * 0.3, 2.45, -0.1), Vector3(sx * 1.4, 2.0, -0.35), Vector3(sx * 1.25, 0.7, 0.1), 8),
			[0.06, 0.06, 0.055, 0.05, 0.045, 0.04, 0.035, 0.03, 0.02], 5, BLUSH, ROSE)
	return b.commit()
