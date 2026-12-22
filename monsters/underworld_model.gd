class_name UnderworldModel
extends RefCounted

const SHADER := preload("res://shaders/underworld_monster.gdshader")

const BONE := Color("efe4c6")
const BONE_SHADE := Color("cbbd98")
const IRON := Color("56505e")
const RUST := Color("9a5a38")
const GOLD := Color("f2c24a")
const GOLD_DEEP := Color("c08a2c")
const SOUL := Color(0.45, 1.0, 0.9, 0.0)
const SOUL_PALE := Color(0.85, 1.0, 0.96, 0.0)
const EMBER := Color(1.0, 0.45, 0.1, 0.0)
const FLAME := Color(1.0, 0.78, 0.25, 0.0)
const BLOOD_GLOW := Color(1.0, 0.2, 0.12, 0.0)

static var _cache := {}
static var _mats := {}

static var _skins := {}

const RIGS := {"reaper": "float", "preta": "biped", "hound": "quad", "warden": "biped", "ox": "biped", "horse": "biped",
	"lava": "float", "wisp": "float", "judge": "judge"}
const RIMS := {"reaper": Color("5fe8d8"), "preta": Color("b8f078"), "hound": Color("ff7a2a"), "warden": Color("ffd9a0"),
	"ox": Color("ff8a4a"), "horse": Color("8ac4ff"), "lava": Color("ffb040"), "wisp": Color("9ffff0"), "judge": Color("ffb04a")}


static func has(kind: String) -> bool:
	return RIGS.has(kind)


static func material(kind: String) -> ShaderMaterial:
	if not _mats.has(kind):
		var mat := ShaderMaterial.new()
		mat.shader = SHADER
		mat.set_shader_parameter("rim_color", RIMS.get(kind, Color("ff8a4a")))
		mat.set_shader_parameter("rim_amount", 1.1 if kind == "judge" else 0.85)
		_mats[kind] = mat
	return _mats[kind]


static func figure(kind: String) -> Dictionary:
	if not RIGS.has(kind):
		kind = "warden"
	if _cache.has(kind):
		return _cache[kind]
	var parts := {}
	var height := 3.0
	match kind:
		"reaper": height = _reaper(parts)
		"preta": height = _preta(parts)
		"hound": height = _hound(parts)
		"warden": height = _warden(parts)
		"ox": height = _guard(parts, true)
		"horse": height = _guard(parts, false)
		"lava": height = _lava(parts)
		"wisp": height = _wisp(parts)
		"judge": height = _judge(parts)
	var built := {}
	for part_name in parts:
		var part: Dictionary = parts[part_name]
		var st: SurfaceTool = part.st
		st.index()
		st.generate_normals()
		var raw := st.commit()
		var moved := SurfaceTool.new()
		moved.append_from(raw, 0, Transform3D(Basis(), -(part.pivot as Vector3)))
		built[part_name] = {"mesh": moved.commit(), "pivot": part.pivot, "parent": part.parent}
	_cache[kind] = {"rig": RIGS[kind], "height": height, "rim": RIMS[kind], "parts": built}
	return _cache[kind]


static func skinned(kind: String) -> Dictionary:
	if not RIGS.has(kind):
		kind = "warden"
	if _skins.has(kind):
		return _skins[kind]
	var parts: Dictionary = figure(kind).parts
	var bones: Array[String] = []
	var left: Array = parts.keys()
	while not left.is_empty():
		var placed := false
		for part_name in left.duplicate():
			var parent_name := String(parts[part_name].parent)
			if parent_name != "" and not bones.has(parent_name):
				continue
			bones.append(String(part_name))
			left.erase(part_name)
			placed = true
		if not placed:
			break
	var parents: Array[int] = []
	var rests: Array[Vector3] = []
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var bone_ids := PackedInt32Array()
	var weights := PackedFloat32Array()
	var indices := PackedInt32Array()
	for i in bones.size():
		var part: Dictionary = parts[bones[i]]
		var parent_name := String(part.parent)
		parents.append(bones.find(parent_name) if parent_name != "" else -1)
		var pivot: Vector3 = part.pivot
		rests.append(pivot - ((parts[parent_name].pivot as Vector3) if parent_name != "" else Vector3.ZERO))
		var mesh: Mesh = part.mesh
		for si in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(si)
			var base := verts.size()
			var pv: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var pn: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var pc: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			for k in pv.size():
				verts.append(pv[k] + pivot)
				normals.append(pn[k] if k < pn.size() else Vector3.UP)
				colors.append(pc[k] if k < pc.size() else Color.WHITE)
				bone_ids.append_array([i, 0, 0, 0])
				weights.append_array([1.0, 0.0, 0.0, 0.0])
			var pi: Variant = arrays[Mesh.ARRAY_INDEX]
			if pi is PackedInt32Array and (pi as PackedInt32Array).size() > 0:
				for idx in pi as PackedInt32Array:
					indices.append(base + idx)
			else:
				for k in pv.size():
					indices.append(base + k)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_BONES] = bone_ids
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	arrays[Mesh.ARRAY_INDEX] = indices
	var welded := ArrayMesh.new()
	welded.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_skins[kind] = {"mesh": welded, "bones": bones, "parents": parents, "rests": rests}
	return _skins[kind]


static func _part(parts: Dictionary, part_name: String, parent: String, pivot: Vector3) -> SurfaceTool:
	if not parts.has(part_name):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		parts[part_name] = {"st": st, "pivot": pivot, "parent": parent}
	return parts[part_name].st


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	for v in [a, b, c]:
		st.set_color(col)
		st.add_vertex(v)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	_tri(st, a, b, c, col)
	_tri(st, a, c, d, col)


static func _ball(st: SurfaceTool, c: Vector3, size: Vector3, col: Color, seg := 10, rings := 6, basis := Basis()) -> void:
	for row in rings:
		for i in seg:
			var pts: Array[Vector3] = []
			for q in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 0)]:
				var v := float(row + q.y) / float(rings) * PI
				var u := float(i + q.x) / float(seg) * TAU
				pts.append(c + basis * (Vector3(cos(u) * sin(v), cos(v), sin(u) * sin(v)) * size * 0.5))
			var shade := col.darkened(float(row) / float(rings) * 0.16)
			shade.a = col.a
			if row > 0:
				_tri(st, pts[0], pts[1], pts[2], shade)
			if row < rings - 1:
				_tri(st, pts[0], pts[2], pts[3], shade)


static func _tube(st: SurfaceTool, pts: Array, radii: Array, col: Color, sides := 8) -> void:
	var rings: Array = []
	var right := Vector3.RIGHT
	for k in pts.size():
		var a: Vector3 = pts[maxi(k - 1, 0)]
		var b: Vector3 = pts[mini(k + 1, pts.size() - 1)]
		var dir := (b - a).normalized()
		if dir.length_squared() < 0.5:
			dir = Vector3.UP
		var r := right - dir * right.dot(dir)
		if r.length_squared() < 0.01:
			r = dir.cross(Vector3.FORWARD)
			if r.length_squared() < 0.01:
				r = dir.cross(Vector3.UP)
		right = r.normalized()
		var other := dir.cross(right).normalized()
		var ring: Array[Vector3] = []
		for s in sides:
			var ang := TAU * float(s) / float(sides)
			ring.append((pts[k] as Vector3) + (right * cos(ang) + other * sin(ang)) * float(radii[k]))
		rings.append(ring)
	for k in pts.size() - 1:
		for s in sides:
			var t := (s + 1) % sides
			var shade := col.darkened(float(s % 3) * 0.05)
			shade.a = col.a
			if float(radii[k + 1]) > 0.0001:
				_tri(st, rings[k][s], rings[k + 1][t], rings[k][t], shade)
				_tri(st, rings[k][s], rings[k + 1][s], rings[k + 1][t], shade)
			else:
				_tri(st, rings[k][s], pts[k + 1], rings[k][t], shade)
	for cap in [0, pts.size() - 1]:
		if float(radii[cap]) <= 0.0001:
			continue
		for s in sides:
			var t := (s + 1) % sides
			if cap == 0:
				_tri(st, pts[cap], rings[cap][s], rings[cap][t], col)
			else:
				_tri(st, pts[cap], rings[cap][t], rings[cap][s], col)


static func _cone(st: SurfaceTool, base: Vector3, tip: Vector3, radius: float, col: Color, sides := 6) -> void:
	_tube(st, [base, tip], [radius, 0.0], col, sides)


static func _box(st: SurfaceTool, c: Vector3, size: Vector3, col: Color, basis := Basis()) -> void:
	var h := size * 0.5
	var v: Array[Vector3] = []
	for z in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			for x in [-1.0, 1.0]:
				v.append(c + basis * Vector3(x * h.x, y * h.y, z * h.z))
	var dark := col.darkened(0.14)
	dark.a = col.a
	for f in [[0, 2, 3, 1, col], [4, 5, 7, 6, col], [0, 1, 5, 4, dark], [2, 6, 7, 3, col.lightened(0.06)], [0, 4, 6, 2, dark], [1, 3, 7, 5, col]]:
		var tone: Color = f[4]
		tone.a = col.a
		_quad(st, v[f[0]], v[f[1]], v[f[2]], v[f[3]], tone)


static func _loop(st: SurfaceTool, c: Vector3, rx: float, rz: float, thick: float, col: Color, basis := Basis(), n := 12, sides := 5) -> void:
	var pts: Array = []
	var radii: Array = []
	for i in n + 1:
		var a := TAU * float(i) / float(n)
		pts.append(c + basis * Vector3(cos(a) * rx, 0, sin(a) * rz))
		radii.append(thick)
	_tube(st, pts, radii, col, sides)


static func _chain(st: SurfaceTool, from: Vector3, to: Vector3, sag: float, links: int, size: float, col: Color) -> void:
	for i in links:
		var t := (float(i) + 0.5) / float(links)
		var at := from.lerp(to, t) - Vector3(0, sin(t * PI) * sag, 0)
		var dir := (to - from).normalized()
		var basis := Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT)
		basis = basis * Basis(Vector3.FORWARD, PI * 0.5 * float(i % 2))
		_loop(st, at, size * 0.45, size, size * 0.16, col, basis * Basis(Vector3.RIGHT, PI * 0.5), 8, 4)


static func _glow(col: Color) -> Color:
	return Color(col.r, col.g, col.b, 0.0)


static func _flames(st: SurfaceTool, c: Vector3, radius: float, height: float, n: int, col: Color, lean := 0.3, basis := Basis()) -> void:
	for i in n:
		var a := TAU * float(i) / float(n)
		var out := basis * Vector3(cos(a), 0, sin(a))
		var up := basis * Vector3.UP
		var h := height * (0.7 + 0.3 * sin(float(i) * 2.3))
		var base := c + out * radius
		_cone(st, base, base + up * h + out * h * lean, h * 0.22, col, 5)
		_cone(st, base + up * h * 0.1, base + up * h * 0.6 + out * h * lean * 0.5, h * 0.12, _glow(Color(1.0, 0.95, 0.7)), 4)


static func _biped(parts: Dictionary, o: Dictionary) -> void:
	var skin: Color = o.skin
	var limb: Color = o.get("limb", skin)
	var hip: float = o.hip
	var waist: float = o.waist
	var sh: float = o.shoulder
	var hips := _part(parts, "hips", "", Vector3(0, hip, 0))
	_ball(hips, Vector3(0, hip + 0.02, 0), Vector3(float(o.hip_w) * 2.0 + float(o.leg_r) * 2.4, (waist - hip) * 1.5, float(o.torso_d) * 0.95), limb, 10, 5)
	var chest := _part(parts, "chest", "hips", Vector3(0, waist, 0))
	_tube(chest, [Vector3(0, waist - 0.05, 0), Vector3(0, lerpf(waist, sh, 0.55), 0.02), Vector3(0, sh, 0), Vector3(0, sh + 0.08, 0)],
		[float(o.torso_w) * 0.36, float(o.torso_w) * 0.5, float(o.torso_w) * 0.47, float(o.torso_w) * 0.2], skin, 10)
	_part(parts, "head", "chest", Vector3(0, float(o.neck), 0))
	for side in [-1.0, 1.0]:
		var key := "arm_l" if side > 0.0 else "arm_r"
		var shoulder := Vector3(side * float(o.shoulder_w), sh - 0.04, 0)
		var arm := _part(parts, key, "chest", shoulder)
		var len: float = o.arm
		var r: float = o.arm_r
		var elbow := shoulder + Vector3(side * 0.06, -len * 0.5, -0.03)
		var wrist := shoulder + Vector3(side * 0.04, -len * 0.94, 0.1)
		_ball(arm, shoulder, Vector3.ONE * r * 3.0, limb, 8, 5)
		_tube(arm, [shoulder, elbow, wrist], [r * 1.15, r * 0.95, r * 0.8], limb, 7)
		_ball(arm, wrist + Vector3(0, -float(o.hand) * 0.4, 0.03), Vector3(float(o.hand) * 0.8, float(o.hand), float(o.hand) * 0.9), limb, 7, 4)
		var leg_key := "leg_l" if side > 0.0 else "leg_r"
		var joint := Vector3(side * float(o.hip_w), hip, 0)
		var leg := _part(parts, leg_key, "hips", joint)
		var lr: float = o.leg_r
		var knee := Vector3(joint.x, hip * 0.5, 0.06)
		var ankle := Vector3(joint.x, 0.14, -0.02)
		_tube(leg, [joint, knee, ankle], [lr * 1.2, lr, lr * 0.8], limb, 7)
		_ball(leg, knee, Vector3.ONE * lr * 2.5, limb, 7, 4)
		var foot: float = o.foot
		_ball(leg, Vector3(joint.x, foot * 0.28, foot * 0.35), Vector3(foot * 0.75, foot * 0.55, foot * 1.5), o.get("boot", limb), 8, 4)


static func _hand(o: Dictionary, side: float) -> Vector3:
	return Vector3(side * (float(o.shoulder_w) + 0.04), float(o.shoulder) - 0.04 - float(o.arm) * 0.94 - float(o.hand) * 0.4, 0.13)


static func _reaper(parts: Dictionary) -> float:
	var robe := Color("54427e")
	var robe_dark := Color("2e2548")
	var trim := Color("8a6fd0")
	var hips := _part(parts, "hips", "", Vector3(0, 1.45, 0))
	_tube(hips, [Vector3(0, 0.55, 0), Vector3(0, 0.8, 0), Vector3(0, 1.2, 0), Vector3(0, 1.5, 0)], [0.74, 0.66, 0.5, 0.42], robe, 12)
	for i in 12:
		var a := TAU * float(i) / 12.0
		var out := Vector3(cos(a), 0, sin(a))
		var drop := 0.55 + 0.25 * sin(float(i) * 1.9)
		_cone(hips, out * 0.62 + Vector3(0, 0.62, 0), out * (0.5 + 0.2 * sin(float(i) * 3.1)) + Vector3(0, 0.62 - drop, 0), 0.19, robe_dark if i % 2 == 0 else robe, 5)
	_cone(hips, Vector3(0, 0.6, 0), Vector3(0.05, -0.25, -0.1), 0.34, SOUL, 7)
	_loop(hips, Vector3(0, 1.42, 0), 0.45, 0.45, 0.05, GOLD_DEEP)
	var chest := _part(parts, "chest", "hips", Vector3(0, 1.5, 0))
	_tube(chest, [Vector3(0, 1.45, 0), Vector3(0, 1.85, 0.02), Vector3(0, 2.2, 0), Vector3(0, 2.34, 0)], [0.42, 0.5, 0.5, 0.2], robe, 12)
	_ball(chest, Vector3(0, 2.2, -0.02), Vector3(1.5, 0.5, 0.95), robe_dark, 12, 5)
	for i in 9:
		var a := PI * (0.08 + 0.84 * float(i) / 8.0) + PI
		var out := Vector3(cos(a) * 0.72, 0, sin(a) * 0.42)
		_cone(chest, out + Vector3(0, 2.12, 0), out * 1.12 + Vector3(0, 1.55 - 0.12 * float(i % 3), 0), 0.17, robe_dark, 4)
	_ball(chest, Vector3(0, 2.02, 0.44), Vector3(0.22, 0.22, 0.14), SOUL, 7, 4)
	_loop(chest, Vector3(0, 2.02, 0.42), 0.17, 0.17, 0.035, GOLD, Basis(Vector3.RIGHT, PI * 0.5))
	var head := _part(parts, "head", "chest", Vector3(0, 2.3, 0))
	_ball(head, Vector3(0, 2.64, -0.04), Vector3(0.82, 0.86, 0.9), robe, 12, 7)
	_cone(head, Vector3(0, 2.9, -0.2), Vector3(0, 3.02, -0.72), 0.3, robe_dark, 7)
	_ball(head, Vector3(0, 2.6, 0.2), Vector3(0.6, 0.66, 0.5), Color("120c1c"), 10, 6)
	_ball(head, Vector3(0, 2.57, 0.3), Vector3(0.4, 0.5, 0.36), BONE, 9, 6)
	_ball(head, Vector3(0, 2.4, 0.34), Vector3(0.3, 0.2, 0.26), BONE_SHADE, 8, 4)
	for side in [-1.0, 1.0]:
		_ball(head, Vector3(side * 0.1, 2.62, 0.45), Vector3(0.13, 0.1, 0.08), SOUL_PALE, 6, 4)
		_cone(head, Vector3(side * 0.1, 2.66, 0.44), Vector3(side * 0.2, 2.86, 0.4), 0.05, SOUL, 4)
	_loop(head, Vector3(0, 2.62, 0.02), 0.43, 0.47, 0.04, trim, Basis(Vector3.RIGHT, PI * 0.42))
	for side in [-1.0, 1.0]:
		var key := "arm_l" if side > 0.0 else "arm_r"
		var shoulder := Vector3(side * 0.62, 2.16, 0)
		var arm := _part(parts, key, "chest", shoulder)
		var wrist := shoulder + Vector3(side * 0.1, -0.78, 0.22)
		_tube(arm, [shoulder, shoulder + Vector3(side * 0.08, -0.4, 0.05), wrist], [0.17, 0.2, 0.3], robe, 8)
		_cone(arm, wrist + Vector3(0, -0.02, -0.1), wrist + Vector3(side * 0.04, -0.6, -0.26), 0.2, robe_dark, 5)
		_ball(arm, wrist + Vector3(0, -0.1, 0.06), Vector3(0.2, 0.26, 0.2), BONE, 7, 4)
		if side < 0.0:
			var grip := wrist + Vector3(0, -0.12, 0.1)
			var top := grip + Vector3(0.0, 2.0, 0.05)
			_tube(arm, [grip + Vector3(0, -1.35, -0.05), grip, top], [0.045, 0.05, 0.045], Color("3c2f2a"), 6)
			_loop(arm, grip + Vector3(0, 1.8, 0.04), 0.09, 0.09, 0.03, GOLD)
			var prev := top
			for i in 8:
				var t := float(i + 1) / 8.0
				var at := top + Vector3(0, sin(t * 1.5) * 0.35 - t * t * 0.9, t * 1.55)
				var w := lerpf(0.34, 0.03, t)
				_quad(arm, prev + Vector3(0, w * 0.5, 0), at + Vector3(0, lerpf(0.34, 0.03, t) * 0.5, 0), at - Vector3(0, w * 0.5, 0), prev - Vector3(0, w * 0.5, 0), Color("b9c7d6"))
				_quad(arm, prev - Vector3(0, w * 0.5, 0), at - Vector3(0, w * 0.5, 0), at - Vector3(0, w * 0.5 + 0.07, 0), prev - Vector3(0, w * 0.5 + 0.07, 0), SOUL)
				_quad(arm, prev + Vector3(0.03, 0, 0), at + Vector3(0.03, 0, 0), at - Vector3(0.03, 0, 0), prev - Vector3(0.03, 0, 0), Color("8d9aad"))
				prev = at
			_ball(arm, top, Vector3(0.2, 0.2, 0.2), GOLD, 7, 4)
		else:
			var hand := wrist + Vector3(0, -0.2, 0.06)
			_chain(arm, hand, hand + Vector3(0, -0.85, 0.05), 0.0, 5, 0.11, IRON)
			var lamp := hand + Vector3(0, -1.08, 0.05)
			_box(arm, lamp + Vector3(0, 0.18, 0), Vector3(0.3, 0.05, 0.3), GOLD_DEEP)
			_ball(arm, lamp, Vector3(0.28, 0.34, 0.28), SOUL, 8, 5)
			_box(arm, lamp + Vector3(0, -0.19, 0), Vector3(0.26, 0.05, 0.26), GOLD_DEEP)
			_cone(arm, lamp + Vector3(0, 0.2, 0), lamp + Vector3(0, 0.38, 0), 0.12, GOLD_DEEP, 4)
	return 3.05


static func _preta(parts: Dictionary) -> float:
	var skin := Color("a9c29a")
	var dark := Color("6f8a72")
	var o := {"hip": 2.55, "waist": 2.95, "shoulder": 4.15, "neck": 4.3, "shoulder_w": 0.42, "hip_w": 0.2, "torso_w": 0.62, "torso_d": 0.5,
		"arm": 2.35, "arm_r": 0.075, "leg_r": 0.085, "hand": 0.3, "foot": 0.42, "skin": skin, "limb": skin.darkened(0.06)}
	_biped(parts, o)
	var hips: SurfaceTool = parts.hips.st
	for i in 7:
		var a := TAU * float(i) / 7.0
		_cone(hips, Vector3(cos(a) * 0.3, 2.6, sin(a) * 0.26), Vector3(cos(a) * 0.36, 1.85 + 0.2 * sin(float(i) * 2.0), sin(a) * 0.3), 0.17, Color("b0362c") if i % 2 == 0 else Color("7a221e"), 4)
	var chest: SurfaceTool = parts.chest.st
	_ball(chest, Vector3(0, 3.12, 0.3), Vector3(1.12, 1.0, 1.15), skin.lightened(0.08), 12, 7)
	_ball(chest, Vector3(0, 3.02, 0.86), Vector3(0.1, 0.1, 0.06), dark, 5, 3)
	for k in 4:
		var y := 3.62 + 0.15 * float(k)
		_loop(chest, Vector3(0, y, 0.02), 0.31 - 0.012 * float(k), 0.25, 0.028, dark, Basis(), 10, 4)
	for side in [-1.0, 1.0]:
		_ball(chest, Vector3(side * 0.42, 4.14, 0), Vector3(0.24, 0.2, 0.22), skin.lightened(0.1), 7, 4)
	_tube(chest, [Vector3(0, 4.15, 0), Vector3(0.02, 4.5, 0.05), Vector3(0, 4.82, 0.08)], [0.075, 0.055, 0.06], skin, 6)
	var head: SurfaceTool = parts.head.st
	parts.head.pivot = Vector3(0, 4.8, 0.08)
	_ball(head, Vector3(0, 5.03, 0.1), Vector3(0.5, 0.56, 0.52), skin, 10, 6)
	_ball(head, Vector3(0, 4.88, 0.22), Vector3(0.34, 0.3, 0.34), skin.darkened(0.05), 8, 5)
	_cone(head, Vector3(0, 4.87, 0.36), Vector3(0, 4.84, 0.62), 0.05, dark, 5)
	_ball(head, Vector3(0, 4.84, 0.62), Vector3(0.035, 0.035, 0.035), Color("1c1210"), 4, 3)
	for side in [-1.0, 1.0]:
		_ball(head, Vector3(side * 0.12, 5.06, 0.31), Vector3(0.17, 0.2, 0.1), Color("1a1410"), 7, 4)
		_ball(head, Vector3(side * 0.12, 5.05, 0.35), Vector3(0.09, 0.11, 0.06), _glow(Color("d6ff5a")), 6, 4)
		_ball(head, Vector3(side * 0.27, 5.0, 0.08), Vector3(0.08, 0.22, 0.14), skin, 5, 3)
	for i in 7:
		var a := PI + (float(i) - 3.0) * 0.36
		var root := Vector3(cos(a) * 0.14, 5.26, 0.06 + sin(a) * 0.16)
		_tube(head, [root, root + Vector3(cos(a) * 0.22, -0.2, sin(a) * 0.2), root + Vector3(cos(a) * 0.3, -0.85 - 0.1 * float(i % 3), sin(a) * 0.3)], [0.02, 0.018, 0.0], Color("2c2a30"), 4)
	for side in [-1.0, 1.0]:
		var arm: SurfaceTool = parts["arm_l" if side > 0.0 else "arm_r"].st
		var palm := _hand(o, side) + Vector3(0, -0.12, 0.02)
		_ball(arm, palm, Vector3(0.44, 0.5, 0.14), skin.lightened(0.05), 8, 4)
		for f in 5:
			var spread := (float(f) - 2.0) * 0.14
			_tube(arm, [palm + Vector3(spread * 0.9, -0.16, 0), palm + Vector3(spread * 1.6, -0.5, 0.05), palm + Vector3(spread * 1.9, -0.86, 0.14)], [0.035, 0.028, 0.0], skin.darkened(0.08), 4)
		_ball(arm, Vector3(side * 0.48, 4.11 - 2.35 * 0.5, -0.03), Vector3(0.2, 0.2, 0.2), skin.lightened(0.08), 6, 4)
	return 5.35


static func _hound(parts: Dictionary) -> float:
	var hide := Color("5c3a36")
	var hide_dark := Color("3a2426")
	var belly := Color("7a4a3c")
	var body := _part(parts, "hips", "", Vector3(0, 1.4, 0))
	_ball(body, Vector3(0, 1.42, 0.38), Vector3(1.12, 1.22, 1.5), hide, 12, 7)
	_ball(body, Vector3(0, 1.36, -0.55), Vector3(0.86, 0.9, 1.4), hide_dark, 12, 6)
	_ball(body, Vector3(0, 1.08, 0.3), Vector3(0.8, 0.6, 1.3), belly, 10, 5)
	for i in 7:
		var z := 0.85 - 0.3 * float(i)
		var h := 0.42 - 0.035 * float(i)
		_cone(body, Vector3(0, 1.86 - 0.03 * float(i), z), Vector3(0, 1.9 + h, z - 0.22), 0.11, EMBER, 5)
	for side in [-1.0, 1.0]:
		for k in 3:
			var z := 0.6 - 0.5 * float(k)
			_tube(body, [Vector3(side * 0.5, 1.75, z), Vector3(side * 0.58, 1.45, z - 0.1), Vector3(side * 0.5, 1.15, z + 0.05)], [0.03, 0.045, 0.0], EMBER, 4)
	_flames(body, Vector3(0, 1.6, 1.0), 0.5, 0.62, 9, EMBER, 0.5, Basis(Vector3.RIGHT, PI * 0.5 - 0.5))
	var head := _part(parts, "head", "hips", Vector3(0, 1.72, 1.02))
	_ball(head, Vector3(0, 1.86, 1.36), Vector3(0.72, 0.66, 0.8), hide, 10, 6)
	_ball(head, Vector3(0, 1.76, 1.82), Vector3(0.44, 0.36, 0.66), hide_dark, 9, 5)
	_ball(head, Vector3(0, 1.82, 2.14), Vector3(0.2, 0.15, 0.14), Color("1a1012"), 6, 4)
	_ball(head, Vector3(0, 1.52, 1.76), Vector3(0.36, 0.16, 0.6), hide_dark, 8, 4, Basis(Vector3.RIGHT, 0.32))
	_ball(head, Vector3(0, 1.62, 1.72), Vector3(0.26, 0.12, 0.44), FLAME, 7, 4)
	for side in [-1.0, 1.0]:
		_cone(head, Vector3(side * 0.15, 1.7, 2.02), Vector3(side * 0.15, 1.46, 2.06), 0.05, BONE, 4)
		_cone(head, Vector3(side * 0.13, 1.56, 1.98), Vector3(side * 0.13, 1.74, 2.0), 0.04, BONE, 4)
		_cone(head, Vector3(side * 0.19, 1.68, 1.8), Vector3(side * 0.19, 1.52, 1.82), 0.035, BONE, 4)
		_ball(head, Vector3(side * 0.2, 1.98, 1.62), Vector3(0.16, 0.1, 0.12), FLAME, 6, 4)
		_cone(head, Vector3(side * 0.22, 2.0, 1.6), Vector3(side * 0.38, 2.14, 1.4), 0.05, EMBER, 4)
		_cone(head, Vector3(side * 0.26, 2.1, 1.2), Vector3(side * 0.36, 2.52, 1.0), 0.13, hide_dark, 5)
		_cone(head, Vector3(side * 0.24, 1.98, 1.02), Vector3(side * 0.52, 2.3, 0.7), 0.07, BONE_SHADE, 5)
	_ball(head, Vector3(0, 2.1, 1.56), Vector3(0.12, 0.12, 0.08), BLOOD_GLOW, 6, 4)
	for corner in [["leg_fl", 1.0, 0.72], ["leg_fr", -1.0, 0.72], ["leg_bl", 1.0, -0.82], ["leg_br", -1.0, -0.82]]:
		var side: float = corner[1]
		var z: float = corner[2]
		var joint := Vector3(side * 0.38, 1.2, z)
		var leg := _part(parts, corner[0], "hips", joint)
		var back := z < 0.0
		_ball(leg, joint + Vector3(0, -0.05, 0), Vector3(0.44, 0.62, 0.56), hide if not back else hide_dark, 8, 5)
		_tube(leg, [joint, Vector3(joint.x, 0.66, z + (-0.16 if back else 0.06)), Vector3(joint.x, 0.14, z + (0.0 if back else 0.02))], [0.19, 0.13, 0.11], hide_dark, 7)
		_ball(leg, Vector3(joint.x, 0.12, z + 0.1), Vector3(0.34, 0.24, 0.46), hide_dark, 7, 4)
		for c in 3:
			_cone(leg, Vector3(joint.x + (float(c) - 1.0) * 0.1, 0.1, z + 0.28), Vector3(joint.x + (float(c) - 1.0) * 0.12, 0.02, z + 0.46), 0.04, BONE, 4)
		_loop(leg, Vector3(joint.x, 0.42, z), 0.14, 0.14, 0.04, IRON, Basis(), 8, 4)
	var tail := _part(parts, "tail", "hips", Vector3(0, 1.55, -1.2))
	_tube(tail, [Vector3(0, 1.55, -1.15), Vector3(0, 1.9, -1.6), Vector3(0, 2.3, -1.75), Vector3(0, 2.6, -1.6)], [0.13, 0.1, 0.07, 0.05], hide_dark, 6)
	_flames(tail, Vector3(0, 2.6, -1.6), 0.08, 0.6, 5, EMBER, 0.4)
	return 2.55


static func _warden(parts: Dictionary) -> float:
	var o := {"hip": 1.5, "waist": 1.72, "shoulder": 2.5, "neck": 2.62, "shoulder_w": 0.6, "hip_w": 0.22, "torso_w": 0.5, "torso_d": 0.4,
		"arm": 1.3, "arm_r": 0.07, "leg_r": 0.08, "hand": 0.2, "foot": 0.4, "skin": BONE_SHADE, "limb": BONE, "boot": IRON}
	_biped(parts, o)
	var hips: SurfaceTool = parts.hips.st
	_loop(hips, Vector3(0, 1.62, 0), 0.36, 0.28, 0.07, RUST)
	_ball(hips, Vector3(0, 1.6, 0.3), Vector3(0.26, 0.3, 0.12), GOLD_DEEP, 6, 4)
	for i in 6:
		var a := TAU * float(i) / 6.0 + 0.3
		_cone(hips, Vector3(cos(a) * 0.34, 1.6, sin(a) * 0.26), Vector3(cos(a) * 0.42, 0.85 + 0.2 * sin(float(i) * 2.0), sin(a) * 0.34), 0.2, Color("8e2a26") if i % 2 == 0 else Color("5e1a1c"), 4)
	var chest: SurfaceTool = parts.chest.st
	for k in 4:
		_loop(chest, Vector3(0, 1.95 + 0.14 * float(k), 0.0), 0.3 + 0.02 * float(k), 0.24, 0.03, BONE, Basis(), 10, 4)
	_ball(chest, Vector3(0.1, 2.25, 0.14), Vector3(0.62, 0.62, 0.36), RUST, 9, 5)
	_ball(chest, Vector3(0.12, 2.3, 0.3), Vector3(0.2, 0.2, 0.08), BLOOD_GLOW, 6, 4)
	_ball(chest, Vector3(-0.62, 2.56, 0), Vector3(0.56, 0.4, 0.54), IRON, 9, 5)
	for i in 3:
		var a := -0.5 + 0.5 * float(i)
		_cone(chest, Vector3(-0.66 + sin(a) * 0.12, 2.68, cos(a) * 0.1 - 0.02), Vector3(-0.84 + sin(a) * 0.4, 3.08, cos(a) * 0.3 - 0.1), 0.07, BONE, 5)
	_tube(chest, [Vector3(0, 2.52, 0), Vector3(0, 2.72, 0.02)], [0.06, 0.055], BONE_SHADE, 6)
	var head: SurfaceTool = parts.head.st
	parts.head.pivot = Vector3(0, 2.7, 0.02)
	_ball(head, Vector3(0, 2.94, 0.04), Vector3(0.52, 0.54, 0.56), BONE, 10, 6)
	_ball(head, Vector3(0, 2.74, 0.14), Vector3(0.34, 0.24, 0.34), BONE_SHADE, 8, 4)
	for t in 5:
		_box(head, Vector3((float(t) - 2.0) * 0.055, 2.7, 0.29), Vector3(0.04, 0.08, 0.03), BONE)
	for side in [-1.0, 1.0]:
		_ball(head, Vector3(side * 0.12, 2.95, 0.27), Vector3(0.16, 0.17, 0.1), Color("1a1012"), 7, 4)
		_ball(head, Vector3(side * 0.12, 2.95, 0.3), Vector3(0.07, 0.07, 0.05), BLOOD_GLOW, 5, 3)
		_tube(head, [Vector3(side * 0.24, 3.12, 0), Vector3(side * 0.5, 3.24, 0), Vector3(side * 0.56, 3.5, 0.04)], [0.08, 0.06, 0.0], RUST, 5)
	_ball(head, Vector3(0, 3.1, 0.0), Vector3(0.58, 0.36, 0.6), IRON, 10, 4)
	_box(head, Vector3(0, 3.0, 0.3), Vector3(0.07, 0.28, 0.05), IRON)
	_cone(head, Vector3(0, 3.24, 0), Vector3(0, 3.52, -0.06), 0.08, RUST, 5)
	var arm_r: SurfaceTool = parts.arm_r.st
	var grip := _hand(o, -1.0)
	_tube(arm_r, [grip + Vector3(0, -0.2, -0.1), grip + Vector3(0, 0.1, 0.25)], [0.045, 0.045], Color("3c2f2a"), 5)
	_box(arm_r, grip + Vector3(0, 0.13, 0.3), Vector3(0.22, 0.07, 0.07), GOLD_DEEP)
	var blade := Basis(Vector3.RIGHT, -0.33)
	_box(arm_r, grip + blade * Vector3(0, 0.12, 1.02), Vector3(0.05, 0.56, 1.45), Color("aab4c2"), blade)
	_box(arm_r, grip + blade * Vector3(0, -0.2, 1.02), Vector3(0.06, 0.08, 1.45), BLOOD_GLOW, blade)
	_box(arm_r, grip + blade * Vector3(0, 0.3, 1.8), Vector3(0.05, 0.3, 0.3), RUST, blade * Basis(Vector3.RIGHT, 0.6))
	_ball(arm_r, Vector3(-0.66, 2.46 - 0.65, -0.03), Vector3(0.18, 0.18, 0.18), BONE_SHADE, 6, 4)
	var arm_l: SurfaceTool = parts.arm_l.st
	var hand := _hand(o, 1.0)
	_loop(arm_l, hand + Vector3(0, -0.22, 0), 0.2, 0.2, 0.035, IRON, Basis(Vector3.FORWARD, PI * 0.5))
	_chain(arm_l, hand + Vector3(0, -0.4, 0), hand + Vector3(0.04, -1.0, 0.04), 0.0, 4, 0.1, IRON)
	_ball(arm_l, hand + Vector3(0.04, -1.16, 0.04), Vector3(0.34, 0.34, 0.34), IRON, 8, 5)
	for i in 5:
		var a := TAU * float(i) / 5.0
		_cone(arm_l, hand + Vector3(0.04 + cos(a) * 0.14, -1.16, 0.04 + sin(a) * 0.14), hand + Vector3(0.04 + cos(a) * 0.3, -1.16, 0.04 + sin(a) * 0.3), 0.05, RUST, 4)
	_ball(arm_l, Vector3(0.66, 2.46 - 0.65, -0.03), Vector3(0.18, 0.18, 0.18), BONE_SHADE, 6, 4)
	return 3.5


static func _guard(parts: Dictionary, ox: bool) -> float:
	var skin := Color("c8402e") if ox else Color("4a6fd0")
	var skin_dark := skin.darkened(0.25)
	var cloth := Color("2c2030") if ox else Color("ece6d8")
	var o := {"hip": 1.7, "waist": 2.05, "shoulder": 3.05, "neck": 3.2, "shoulder_w": 0.92 if ox else 0.8, "hip_w": 0.32 if ox else 0.27,
		"torso_w": 1.25 if ox else 1.02, "torso_d": 0.8 if ox else 0.66, "arm": 1.6, "arm_r": 0.2 if ox else 0.16, "leg_r": 0.24 if ox else 0.19,
		"hand": 0.36, "foot": 0.56, "skin": skin, "limb": skin.darkened(0.06), "boot": GOLD_DEEP}
	_biped(parts, o)
	var hips: SurfaceTool = parts.hips.st
	_loop(hips, Vector3(0, 1.98, 0), 0.6 if ox else 0.5, 0.42 if ox else 0.36, 0.11, GOLD)
	_ball(hips, Vector3(0, 1.96, 0.46 if ox else 0.4), Vector3(0.34, 0.36, 0.16), BONE, 7, 5)
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var out := Vector3(cos(a) * (0.6 if ox else 0.5), 0, sin(a) * (0.44 if ox else 0.38))
		_box(hips, out + Vector3(0, 1.48, 0), Vector3(0.36, 0.86, 0.07), cloth if i % 2 == 0 else GOLD_DEEP, Basis(Vector3.UP, -a + PI * 0.5) * Basis(Vector3.RIGHT, -0.12))
	var chest: SurfaceTool = parts.chest.st
	for side in [-1.0, 1.0]:
		_tube(chest, [Vector3(side * 0.5, 3.02, 0.24), Vector3(0, 2.55, 0.5 if ox else 0.42), Vector3(-side * 0.42, 2.12, 0.3)], [0.07, 0.075, 0.07], GOLD, 5)
		_ball(chest, Vector3(side * (0.98 if ox else 0.86), 3.14, 0), Vector3(0.74, 0.5, 0.7), GOLD_DEEP, 9, 5)
		_cone(chest, Vector3(side * 1.05, 3.26, 0), Vector3(side * 1.42, 3.62, 0), 0.13, GOLD, 5)
	_ball(chest, Vector3(0, 2.56, 0.52 if ox else 0.44), Vector3(0.3, 0.3, 0.14), BLOOD_GLOW if ox else _glow(Color("8ad0ff")), 7, 4)
	_tube(chest, [Vector3(0, 3.0, 0), Vector3(0, 3.26, 0.08)], [0.3 if ox else 0.24, 0.26 if ox else 0.2], skin, 8)
	_loop(chest, Vector3(0, 3.1, 0.03), 0.32 if ox else 0.27, 0.3 if ox else 0.25, 0.06, GOLD)
	for side in [-1.0, 1.0]:
		var arm: SurfaceTool = parts["arm_l" if side > 0.0 else "arm_r"].st
		_loop(arm, Vector3(side * (float(o.shoulder_w) + 0.045), 3.01 - 1.6 * 0.82, 0.07), float(o.arm_r) * 1.25, float(o.arm_r) * 1.25, 0.06, GOLD)
		var leg: SurfaceTool = parts["leg_l" if side > 0.0 else "leg_r"].st
		_loop(leg, Vector3(side * float(o.hip_w), 0.5, 0), float(o.leg_r) * 1.15, float(o.leg_r) * 1.15, 0.07, GOLD)
	var head: SurfaceTool = parts.head.st
	parts.head.pivot = Vector3(0, 3.24, 0.06)
	var eye := _glow(Color("ffe45a")) if ox else _glow(Color("d8f4ff"))
	if ox:
		_ball(head, Vector3(0, 3.56, 0.14), Vector3(0.9, 0.8, 0.86), skin, 11, 6)
		_ball(head, Vector3(0, 3.36, 0.56), Vector3(0.6, 0.46, 0.56), Color("e8b89a"), 10, 5)
		_ball(head, Vector3(0, 3.76, 0.34), Vector3(0.7, 0.28, 0.4), skin_dark, 8, 4)
		_loop(head, Vector3(0, 3.24, 0.8), 0.1, 0.1, 0.028, GOLD, Basis(Vector3.RIGHT, PI * 0.5), 8, 4)
		for side in [-1.0, 1.0]:
			_ball(head, Vector3(side * 0.12, 3.36, 0.82), Vector3(0.09, 0.07, 0.06), Color("3a1c18"), 5, 3)
			_ball(head, Vector3(side * 0.25, 3.62, 0.5), Vector3(0.17, 0.11, 0.1), eye, 6, 4)
			_tube(head, [Vector3(side * 0.36, 3.8, 0.1), Vector3(side * 0.86, 3.96, 0.12), Vector3(side * 1.12, 4.36, 0.22), Vector3(side * 0.98, 4.78, 0.34)], [0.17, 0.15, 0.1, 0.0], BONE, 7)
			_loop(head, Vector3(side * 0.62, 3.89, 0.11), 0.19, 0.19, 0.04, GOLD, Basis(Vector3.FORWARD, PI * 0.5 - side * 0.3), 8, 4)
			_ball(head, Vector3(side * 0.5, 3.6, -0.04), Vector3(0.36, 0.16, 0.2), skin_dark, 6, 4, Basis(Vector3.FORWARD, side * 0.5))
		_flames(head, Vector3(0, 3.92, 0.0), 0.16, 0.42, 5, EMBER, 0.2)
	else:
		_ball(head, Vector3(0, 3.62, 0.08), Vector3(0.62, 0.74, 0.7), skin, 10, 6)
		_ball(head, Vector3(0, 3.38, 0.56), Vector3(0.42, 0.44, 0.96), skin, 10, 5, Basis(Vector3.RIGHT, 0.5))
		_ball(head, Vector3(0, 3.2, 0.92), Vector3(0.36, 0.3, 0.36), Color("b8c8f0"), 8, 4)
		_loop(head, Vector3(0, 3.36, 0.62), 0.24, 0.26, 0.035, GOLD, Basis(Vector3.RIGHT, PI * 0.5 - 0.5), 10, 4)
		for side in [-1.0, 1.0]:
			_ball(head, Vector3(side * 0.1, 3.18, 1.07), Vector3(0.07, 0.06, 0.05), Color("1c2040"), 5, 3)
			_ball(head, Vector3(side * 0.26, 3.66, 0.34), Vector3(0.14, 0.12, 0.1), eye, 6, 4)
			_cone(head, Vector3(side * 0.2, 3.92, 0.0), Vector3(side * 0.28, 4.4, -0.06), 0.12, skin_dark, 5)
		for k in 7:
			var y := 4.0 - 0.17 * float(k)
			var z := -0.1 - 0.06 * float(k)
			_cone(head, Vector3(0, y, z), Vector3(0, y + 0.3 - 0.03 * float(k), z - 0.56), 0.15, SOUL_PALE if k % 2 == 0 else SOUL, 5)
		_box(head, Vector3(0, 3.82, 0.4), Vector3(0.2, 0.3, 0.06), GOLD, Basis(Vector3.RIGHT, -0.5))
	var arm_r: SurfaceTool = parts.arm_r.st
	var grip := _hand(o, -1.0)
	if ox:
		var tilt := Basis(Vector3.RIGHT, -0.5)
		_tube(arm_r, [grip + tilt * Vector3(0, 0, -0.5), grip + tilt * Vector3(0, 0, 1.25)], [0.07, 0.085], Color("3c2f2a"), 6)
		_tube(arm_r, [grip + tilt * Vector3(0, 0, 1.2), grip + tilt * Vector3(0, 0, 1.45), grip + tilt * Vector3(0, 0, 2.2), grip + tilt * Vector3(0, 0, 2.36)], [0.14, 0.34, 0.38, 0.2], IRON, 8)
		for ring in 3:
			for i in 6:
				var a := TAU * float(i) / 6.0 + float(ring) * 0.5
				var at := grip + tilt * Vector3(cos(a) * 0.34, sin(a) * 0.34, 1.52 + 0.3 * float(ring))
				_cone(arm_r, at, grip + tilt * Vector3(cos(a) * 0.62, sin(a) * 0.62, 1.52 + 0.3 * float(ring)), 0.09, GOLD if ring == 1 else BONE, 4)
		_loop(arm_r, grip + tilt * Vector3(0, 0, 1.3), 0.17, 0.17, 0.05, GOLD, tilt * Basis(Vector3.RIGHT, PI * 0.5), 8, 4)
		_ball(arm_r, grip + tilt * Vector3(0, 0, -0.52), Vector3(0.2, 0.2, 0.2), GOLD, 6, 4)
	else:
		var tilt := Basis(Vector3.RIGHT, -1.05)
		_tube(arm_r, [grip + tilt * Vector3(0, 0, -1.5), grip + tilt * Vector3(0, 0, 2.2)], [0.055, 0.06], Color("3c2f2a"), 6)
		_box(arm_r, grip + tilt * Vector3(0, 0, 2.22), Vector3(0.86, 0.1, 0.12), GOLD, tilt)
		for prong in [-1.0, 0.0, 1.0]:
			var base := grip + tilt * Vector3(prong * 0.36, 0, 2.24)
			var tip := grip + tilt * Vector3(prong * 0.4, 0, 3.2 if prong == 0.0 else 2.95)
			_tube(arm_r, [base, tip.lerp(base, 0.3), tip], [0.06, 0.07, 0.0], GOLD, 5)
			_cone(arm_r, tip.lerp(base, 0.22), tip + (tip - base).normalized() * 0.08, 0.05, _glow(Color("bfe9ff")), 4)
		_loop(arm_r, grip + tilt * Vector3(0, 0, 2.05), 0.1, 0.1, 0.04, GOLD, tilt * Basis(Vector3.RIGHT, PI * 0.5), 8, 4)
		for k in 3:
			_cone(arm_r, grip + tilt * Vector3(0, -0.05, 1.95), grip + tilt * Vector3((float(k) - 1.0) * 0.12, -0.6, 1.8), 0.07, Color("b0362c"), 4)
		_tube(hips, [Vector3(0, 1.9, -0.36), Vector3(0, 1.7, -0.8), Vector3(0, 0.9, -0.95), Vector3(0, 0.4, -0.8)], [0.1, 0.16, 0.14, 0.0], SOUL_PALE, 6)
	return 4.8 if ox else 4.45


static func _lava(parts: Dictionary) -> float:
	var rock := Color("4a3438")
	var rock_dark := Color("30222a")
	var body := _part(parts, "hips", "", Vector3(0, 1.55, 0))
	_ball(body, Vector3(0, 1.55, 0), Vector3(1.18, 1.26, 1.1), Color(1.0, 0.52, 0.1, 0.0), 12, 8)
	_tube(body, [Vector3(0, 1.1, 0), Vector3(0.06, 0.7, -0.05), Vector3(-0.05, 0.36, 0.02), Vector3(0.03, 0.0, -0.04)], [0.44, 0.3, 0.16, 0.0], EMBER, 8)
	var plates := [[Vector3(0.0, 2.02, -0.1), Vector3(1.0, 0.5, 0.9), 0.0], [Vector3(0.5, 1.6, -0.2), Vector3(0.5, 0.78, 0.8), 0.3], [Vector3(-0.5, 1.6, -0.2), Vector3(0.5, 0.78, 0.8), -0.3],
		[Vector3(0.0, 1.14, 0.2), Vector3(0.84, 0.4, 0.7), 0.1], [Vector3(0.0, 1.5, -0.46), Vector3(0.8, 0.9, 0.36), 0.0], [Vector3(0.36, 1.98, 0.3), Vector3(0.44, 0.34, 0.4), 0.5], [Vector3(-0.36, 1.98, 0.3), Vector3(0.44, 0.34, 0.4), -0.5]]
	for k in plates.size():
		_ball(body, plates[k][0], plates[k][1], rock if k % 2 == 0 else rock_dark, 7, 4, Basis(Vector3.FORWARD, float(plates[k][2])))
	for side in [-1.0, 1.0]:
		_ball(body, Vector3(side * 0.24, 1.7, 0.5), Vector3(0.26, 0.14, 0.14), _glow(Color("fff2b0")), 7, 4, Basis(Vector3.FORWARD, side * 0.35))
		_cone(body, Vector3(side * 0.36, 2.2, 0.0), Vector3(side * 0.62, 2.72, -0.1), 0.15, rock_dark, 5)
	for t in 5:
		var x := (float(t) - 2.0) * 0.12
		_cone(body, Vector3(x, 1.42, 0.52), Vector3(x, 1.26 + 0.05 * float(t % 2), 0.56), 0.06, _glow(Color("fff2b0")), 4)
	_flames(body, Vector3(0, 2.16, -0.05), 0.26, 0.6, 7, FLAME, 0.25)
	for side in [-1.0, 1.0]:
		var key := "arm_l" if side > 0.0 else "arm_r"
		var joint := Vector3(side * 0.62, 1.62, 0.0)
		var arm := _part(parts, key, "hips", joint)
		var fist := Vector3(side * 1.12, 1.24, 0.3)
		_tube(arm, [joint, joint.lerp(fist, 0.5) + Vector3(0, 0.12, 0), fist], [0.1, 0.06, 0.1], EMBER, 5)
		_ball(arm, fist, Vector3(0.56, 0.6, 0.6), rock, 8, 5)
		_ball(arm, fist + Vector3(0, -0.02, 0.16), Vector3(0.36, 0.3, 0.3), EMBER, 6, 4)
		for c in 3:
			_cone(arm, fist + Vector3((float(c) - 1.0) * 0.14, -0.2, 0.2), fist + Vector3((float(c) - 1.0) * 0.18, -0.46, 0.4), 0.07, rock_dark, 4)
	var orbit := _part(parts, "orbit", "hips", Vector3(0, 1.5, 0))
	for i in 6:
		var a := TAU * float(i) / 6.0
		var at := Vector3(cos(a) * 1.5, 1.5 + 0.3 * sin(float(i) * 2.1), sin(a) * 1.5)
		_ball(orbit, at, Vector3(0.26, 0.2, 0.3) * (0.8 + 0.4 * float(i % 2)), rock_dark, 5, 3, Basis(Vector3.UP, a))
		_ball(orbit, at + Vector3(0, 0.02, 0), Vector3(0.12, 0.1, 0.14), EMBER, 4, 3)
	return 2.8


static func _wisp(parts: Dictionary) -> float:
	var body := _part(parts, "hips", "", Vector3(0, 1.1, 0))
	_ball(body, Vector3(0, 1.15, 0), Vector3(0.86, 0.9, 0.86), SOUL, 10, 7)
	_ball(body, Vector3(0, 1.2, 0.04), Vector3(0.56, 0.6, 0.56), SOUL_PALE, 8, 5)
	_tube(body, [Vector3(0, 0.85, 0), Vector3(0.1, 0.5, -0.12), Vector3(-0.06, 0.2, -0.2), Vector3(0.04, 0.0, -0.3)], [0.36, 0.22, 0.1, 0.0], SOUL, 7)
	for side in [-1.0, 1.0]:
		_ball(body, Vector3(side * 0.16, 1.24, 0.36), Vector3(0.13, 0.2, 0.1), Color("123a3c"), 6, 4)
	_ball(body, Vector3(0, 1.02, 0.38), Vector3(0.14, 0.2, 0.1), Color("123a3c"), 6, 4)
	_loop(body, Vector3(0, 0.84, 0), 0.34, 0.34, 0.05, IRON, Basis(Vector3.RIGHT, 0.2))
	_chain(body, Vector3(0.34, 0.8, 0), Vector3(0.5, 0.3, 0.1), 0.0, 3, 0.09, IRON)
	var orbit := _part(parts, "orbit", "hips", Vector3(0, 1.1, 0))
	for i in 4:
		var a := TAU * float(i) / 4.0
		_ball(orbit, Vector3(cos(a) * 0.72, 1.1 + 0.2 * sin(float(i) * 2.0), sin(a) * 0.72), Vector3.ONE * 0.12, SOUL_PALE, 4, 3)
	return 1.65


static func _judge(parts: Dictionary) -> float:
	var skin := Color("c2281e")
	var skin_dark := Color("8a1a18")
	var robe := Color("2a1c2c")
	var robe_red := Color("8e1f24")
	var hips := _part(parts, "hips", "", Vector3(0, 3.6, 0))
	_tube(hips, [Vector3(0, 0.0, 0), Vector3(0, 0.25, 0), Vector3(0, 1.6, 0), Vector3(0, 2.9, 0), Vector3(0, 3.7, 0)], [2.3, 2.2, 1.7, 1.25, 1.1], robe, 16)
	_loop(hips, Vector3(0, 0.22, 0), 2.24, 2.24, 0.13, GOLD, Basis(), 20, 5)
	_loop(hips, Vector3(0, 0.7, 0), 2.06, 2.06, 0.06, GOLD_DEEP, Basis(), 20, 4)
	for i in 16:
		var a := TAU * float(i) / 16.0
		var out := Vector3(cos(a), 0, sin(a))
		_cone(hips, out * 2.02 + Vector3(0, 0.95, 0), out * 1.5 + Vector3(0, 2.5, 0), 0.2, robe_red if i % 2 == 0 else GOLD_DEEP, 4)
	for row in 5:
		var y := 3.2 - 0.56 * float(row)
		var w := 1.0 + 0.16 * float(row)
		_box(hips, Vector3(0, y, 1.22 + 0.11 * float(row)), Vector3(w, 0.5, 0.1), GOLD if row % 2 == 0 else robe_red, Basis(Vector3.RIGHT, -0.16))
		for k in 3:
			_ball(hips, Vector3((float(k) - 1.0) * w * 0.3, y, 1.3 + 0.11 * float(row)), Vector3(0.18, 0.18, 0.1), BLOOD_GLOW if (row + k) % 2 == 0 else GOLD_DEEP, 5, 3)
	_loop(hips, Vector3(0, 3.62, 0), 1.16, 1.16, 0.2, GOLD, Basis(), 16, 6)
	_ball(hips, Vector3(0, 3.6, 1.14), Vector3(0.74, 0.7, 0.36), GOLD_DEEP, 9, 6)
	for side in [-1.0, 1.0]:
		_ball(hips, Vector3(side * 0.16, 3.68, 1.3), Vector3(0.15, 0.1, 0.08), BLOOD_GLOW, 5, 3)
		_cone(hips, Vector3(side * 0.12, 3.46, 1.28), Vector3(side * 0.16, 3.28, 1.36), 0.05, BONE, 4)
	var chest := _part(parts, "chest", "hips", Vector3(0, 3.7, 0))
	_tube(chest, [Vector3(0, 3.6, 0), Vector3(0, 4.5, 0.06), Vector3(0, 5.5, 0.02), Vector3(0, 6.0, 0), Vector3(0, 6.25, 0)], [1.1, 1.36, 1.5, 1.2, 0.5], skin, 14)
	_ball(chest, Vector3(0, 5.3, 0.5), Vector3(2.3, 1.7, 1.5), GOLD_DEEP, 12, 6)
	_ball(chest, Vector3(0, 5.3, 1.22), Vector3(0.74, 0.74, 0.3), BLOOD_GLOW, 9, 5)
	_loop(chest, Vector3(0, 5.3, 1.2), 0.5, 0.5, 0.08, GOLD, Basis(Vector3.RIGHT, PI * 0.5), 12, 4)
	for i in 8:
		var a := TAU * float(i) / 8.0
		_cone(chest, Vector3(cos(a) * 0.5, 5.3 + sin(a) * 0.5, 1.22), Vector3(cos(a) * 0.9, 5.3 + sin(a) * 0.9, 1.16), 0.1, GOLD, 4)
	for i in 11:
		var a := PI * (-0.12 + 1.24 * float(i) / 10.0)
		var out := Vector3(cos(a), 0, sin(a))
		_cone(chest, out * 1.02 + Vector3(0, 6.02, 0), out * 1.66 + Vector3(0, 6.5 + 0.2 * float(i % 2), 0), 0.24, GOLD, 4)
	for side in [-1.0, 1.0]:
		_ball(chest, Vector3(side * 1.86, 6.0, 0), Vector3(1.6, 0.9, 1.5), GOLD_DEEP, 10, 5)
		_ball(chest, Vector3(side * 1.98, 6.26, 0), Vector3(1.1, 0.6, 1.05), GOLD, 9, 4)
		_cone(chest, Vector3(side * 2.2, 6.36, 0), Vector3(side * 3.0, 7.2, 0), 0.26, GOLD, 5)
		_cone(chest, Vector3(side * 2.0, 6.4, -0.4), Vector3(side * 2.5, 7.0, -0.9), 0.2, GOLD_DEEP, 5)
		_ball(chest, Vector3(side * 1.9, 5.96, 0.66), Vector3(0.4, 0.4, 0.22), BLOOD_GLOW, 6, 4)
		_tube(chest, [Vector3(side * 1.3, 6.0, 0.7), Vector3(0, 4.6, 1.3), Vector3(-side * 1.0, 3.8, 0.9)], [0.13, 0.14, 0.12], robe_red, 5)
	_tube(chest, [Vector3(0, 6.1, 0), Vector3(0, 6.6, 0.1)], [0.5, 0.42], skin, 8)
	var head := _part(parts, "head", "chest", Vector3(0, 6.5, 0.08))
	_ball(head, Vector3(0, 7.1, 0.14), Vector3(1.36, 1.44, 1.32), skin, 14, 8)
	_ball(head, Vector3(0, 6.76, 0.5), Vector3(1.0, 0.76, 0.86), skin.lightened(0.06), 12, 6)
	_ball(head, Vector3(0, 6.62, 0.6), Vector3(0.7, 0.24, 0.5), Color("3a0c10"), 9, 4)
	_ball(head, Vector3(0, 7.02, 0.78), Vector3(0.3, 0.4, 0.3), skin_dark, 7, 5)
	for side in [-1.0, 1.0]:
		_tube(head, [Vector3(side * 0.3, 6.66, 0.74), Vector3(side * 0.42, 6.9, 0.86), Vector3(side * 0.44, 7.24, 0.84)], [0.085, 0.07, 0.0], BONE, 5)
		_cone(head, Vector3(side * 0.12, 6.7, 0.8), Vector3(side * 0.12, 6.52, 0.84), 0.05, BONE, 4)
		_ball(head, Vector3(side * 0.3, 7.22, 0.66), Vector3(0.3, 0.17, 0.16), _glow(Color("fff0a0")), 7, 4, Basis(Vector3.FORWARD, side * 0.3))
		_tube(head, [Vector3(side * 0.12, 7.4, 0.72), Vector3(side * 0.36, 7.5, 0.7), Vector3(side * 0.62, 7.4, 0.56)], [0.07, 0.08, 0.03], Color("1c1014"), 5)
		_ball(head, Vector3(side * 0.7, 7.0, 0.0), Vector3(0.2, 0.56, 0.36), skin_dark, 6, 4)
		_tube(head, [Vector3(side * 0.7, 6.76, 0.02), Vector3(side * 0.72, 6.46, 0.04)], [0.09, 0.13], GOLD, 5)
		for k in 3:
			var x: float = side * (0.2 + 0.2 * float(k))
			_cone(head, Vector3(x, 6.52, 0.52 - 0.12 * float(k)), Vector3(x * 1.2, 6.0 - 0.1 * float(k % 2), 0.66 - 0.1 * float(k)), 0.11, EMBER, 4)
	_cone(head, Vector3(0, 6.5, 0.66), Vector3(0, 5.84, 0.84), 0.13, FLAME, 4)
	_ball(head, Vector3(0, 7.5, 0.72), Vector3(0.16, 0.26, 0.12), BLOOD_GLOW, 6, 4)
	_tube(head, [Vector3(0, 7.56, 0.1), Vector3(0, 7.8, 0.08)], [0.78, 0.74], GOLD, 14)
	for i in 10:
		var a := TAU * float(i) / 10.0
		_ball(head, Vector3(cos(a) * 0.77, 7.68, 0.09 + sin(a) * 0.77), Vector3(0.18, 0.18, 0.12), BLOOD_GLOW if i % 2 == 0 else _glow(Color("7ff5e6")), 5, 3, Basis(Vector3.UP, -a + PI * 0.5))
	var tiers := [[7.8, 0.72, 8.12, 0.56], [8.12, 0.62, 8.42, 0.44], [8.42, 0.5, 8.7, 0.32], [8.7, 0.36, 8.96, 0.2]]
	for k in tiers.size():
		_tube(head, [Vector3(0, tiers[k][0], 0.08), Vector3(0, tiers[k][2], 0.08)], [tiers[k][1], tiers[k][3]], GOLD if k % 2 == 0 else GOLD_DEEP, 12)
		for i in 8:
			var a := TAU * (float(i) + 0.5 * float(k % 2)) / 8.0
			var r: float = tiers[k][1]
			_cone(head, Vector3(cos(a) * r, tiers[k][0], 0.08 + sin(a) * r), Vector3(cos(a) * r * 1.22, float(tiers[k][0]) + 0.3, 0.08 + sin(a) * r * 1.22), 0.09, GOLD, 4)
	_tube(head, [Vector3(0, 8.96, 0.08), Vector3(0, 9.5, 0.08), Vector3(0, 10.2, 0.08)], [0.2, 0.09, 0.0], GOLD, 8)
	_ball(head, Vector3(0, 9.44, 0.08), Vector3(0.3, 0.3, 0.3), BLOOD_GLOW, 7, 4)
	for side in [-1.0, 1.0]:
		_cone(head, Vector3(side * 0.74, 7.62, 0.0), Vector3(side * 1.28, 8.56, -0.12), 0.24, GOLD, 4)
		_cone(head, Vector3(side * 0.78, 7.7, 0.02), Vector3(side * 1.1, 8.3, -0.06), 0.12, FLAME, 4)
	var arms := [["arm_l", 1.0, 5.95, 1.7, 2.9], ["arm_r", -1.0, 5.95, 1.7, 2.9], ["arm2_l", 1.0, 5.0, 1.42, 2.5], ["arm2_r", -1.0, 5.0, 1.42, 2.5]]
	for spec in arms:
		var side: float = spec[1]
		var upper := String(spec[0]).begins_with("arm_")
		var shoulder := Vector3(side * float(spec[3]), float(spec[2]), 0.0 if upper else 0.25)
		var arm := _part(parts, spec[0], "chest", shoulder)
		var len: float = spec[4]
		var r := 0.36 if upper else 0.3
		var elbow := shoulder + Vector3(side * 0.5, -len * 0.48, -0.1)
		var wrist := shoulder + Vector3(side * 0.62, -len * 0.88, 0.5)
		_ball(arm, shoulder, Vector3.ONE * r * 2.6, skin, 8, 5)
		_tube(arm, [shoulder, elbow, wrist], [r * 1.1, r * 0.9, r * 0.74], skin, 8)
		_loop(arm, elbow.lerp(wrist, 0.82), r * 0.95, r * 0.95, 0.1, GOLD)
		_loop(arm, shoulder.lerp(elbow, 0.5), r * 1.12, r * 1.12, 0.08, GOLD)
		var hand := wrist + Vector3(0, -0.2, 0.12)
		_ball(arm, hand, Vector3(0.56, 0.6, 0.6), skin_dark, 8, 5)
		match String(spec[0]):
			"arm_r":
				_tube(arm, [hand + Vector3(0, -3.0, -0.3), hand, hand + Vector3(0, 4.4, 0.42)], [0.12, 0.13, 0.11], GOLD_DEEP, 7)
				for k in 4:
					_loop(arm, hand + Vector3(0, 0.6 + 1.0 * float(k), 0.06 + 0.095 * float(k)), 0.19, 0.19, 0.05, GOLD)
				var top := hand + Vector3(0, 4.7, 0.46)
				_ball(arm, top, Vector3(0.86, 0.9, 0.9), BONE, 10, 6)
				_ball(arm, top + Vector3(0, -0.3, 0.2), Vector3(0.52, 0.34, 0.5), BONE_SHADE, 8, 4)
				for s in [-1.0, 1.0]:
					_ball(arm, top + Vector3(s * 0.19, 0.06, 0.38), Vector3(0.24, 0.26, 0.16), BLOOD_GLOW, 6, 4)
				_flames(arm, top + Vector3(0, 0.3, 0), 0.36, 1.2, 8, EMBER, 0.3)
				_cone(arm, top + Vector3(0, 0.3, 0), top + Vector3(0, 1.9, 0), 0.3, FLAME, 6)
				_ball(arm, hand + Vector3(0, -3.0, -0.3), Vector3(0.36, 0.36, 0.36), GOLD, 6, 4)
			"arm_l":
				var c := hand + Vector3(0, 0.18, 0.6)
				_box(arm, c, Vector3(1.5, 0.1, 1.9), Color("e8d8a8"), Basis(Vector3.RIGHT, -0.5))
				for s in [-1.0, 1.0]:
					_tube(arm, [c + Vector3(s * 0.8, -0.5, -0.86), c + Vector3(s * 0.8, 0.5, 0.86)], [0.14, 0.14], GOLD_DEEP, 6)
				for line in 5:
					_box(arm, c + Basis(Vector3.RIGHT, -0.5) * Vector3(0, 0.07, -0.6 + 0.3 * float(line)), Vector3(1.1 - 0.1 * float(line % 2), 0.03, 0.08), BLOOD_GLOW, Basis(Vector3.RIGHT, -0.5))
			"arm2_l":
				_loop(arm, hand + Vector3(0, -1.0, 0.3), 0.74, 0.74, 0.09, SOUL, Basis(Vector3.FORWARD, PI * 0.5) * Basis(Vector3.UP, 0.4), 14, 5)
				_tube(arm, [hand, hand + Vector3(0, -0.3, 0.2)], [0.06, 0.06], GOLD_DEEP, 4)
				_ball(arm, hand + Vector3(0, -1.0, 0.3), Vector3(0.3, 0.3, 0.3), SOUL_PALE, 6, 4)
			"arm2_r":
				_cone(arm, hand + Vector3(0, 0.24, 0.3), hand + Vector3(0, 1.3, 0.36), 0.3, SOUL, 6)
				_cone(arm, hand + Vector3(0, 0.26, 0.3), hand + Vector3(0, 0.86, 0.34), 0.17, SOUL_PALE, 5)
	var orbit := _part(parts, "orbit", "chest", Vector3(0, 6.3, -1.3))
	var wheel := Basis(Vector3.RIGHT, PI * 0.5)
	_loop(orbit, Vector3(0, 6.3, -1.3), 3.1, 3.1, 0.14, GOLD, wheel, 28, 5)
	_loop(orbit, Vector3(0, 6.3, -1.3), 2.5, 2.5, 0.07, EMBER, wheel, 24, 4)
	for i in 16:
		var a := TAU * float(i) / 16.0
		var out := Vector3(cos(a), sin(a), 0)
		var base := Vector3(0, 6.3, -1.3) + out * 3.1
		var h := 1.5 if i % 2 == 0 else 0.9
		_cone(orbit, base, base + out * h + Vector3(-out.y, out.x, 0) * 0.4, 0.3, EMBER if i % 2 == 0 else FLAME, 5)
		if i % 2 == 0:
			_tube(orbit, [Vector3(0, 6.3, -1.3) + out * 0.9, Vector3(0, 6.3, -1.3) + out * 2.5], [0.05, 0.07], GOLD_DEEP, 4)
	_ball(orbit, Vector3(0, 6.3, -1.34), Vector3(1.7, 1.7, 0.2), Color(0.9, 0.16, 0.08, 0.0), 12, 4)
	return 10.2
