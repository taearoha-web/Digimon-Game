class_name AuraLook
extends RefCounted
## The aura's three new designs (EnhanceFx.LOOK 1..3), one language for wings, outfit and weapon:
##   1 วงจักรเทพ     fine line work of light: a class circle, a wheel behind, runes threaded on the weapon
##   2 เปลววิญญาณ    a living toon flame hugging the hero, the weapon and the wings
##   3 ริบบิ้นดารา    silk ribbons of light, stardust, aurora veils
## In all three the light stays OUTSIDE the silhouette: cloth, metal and face keep their colours.
## Everything is one shared mesh and one pooled material a part, moved by its shader.

const HULL := preload("res://shaders/aura_hull.gdshader")
const SHADERS: Array[Shader] = [null, preload("res://shaders/aura_sigil.gdshader"), preload("res://shaders/aura_flame.gdshader"), preload("res://shaders/aura_ribbon.gdshader")]
## Each class: its light, the light's companion, its small shape (l_motif), the points of its circle.
const CLASS := {
	"warrior": [Color("ff4a1c"), Color("ffc93c"), 0.0, 8.0], "archer": [Color("1fd67e"), Color("d9ff5e"), 1.0, 7.0],
	"lancer": [Color("3d86ff"), Color("ffe23d"), 6.0, 8.0], "mage": [Color("8a5cff"), Color("6fd8ff"), 2.0, 7.0],
	"priest": [Color("ffb52e"), Color("fff0b0"), 2.0, 9.0], "summoner": [Color("16c8d8"), Color("b8fff0"), 4.0, 6.0],
	"defender": [Color("46a8ff"), Color("c8f4ff"), 4.0, 6.0], "assassin": [Color("ff2146"), Color("ff9a5a"), 4.0, 7.0],
	"darklord": [Color("5fe04a"), Color("b06bff"), 0.0, 6.0], "bard": [Color("ff5cc8"), Color("7af0ff"), 7.0, 8.0],
	"muaythai": [Color("ff7a1c"), Color("ffe04a"), 0.0, 9.0], "gunslinger": [Color("18d4e0"), Color("ffd45a"), 6.0, 6.0],
	"lunar": [Color("5566ff"), Color("dfe4ff"), 5.0, 7.0], "mechanic": [Color("ff9420"), Color("5ae8d8"), 8.0, 8.0],
	"parasol": [Color("ff5c96"), Color("ffd0a0"), 3.0, 5.0],
}
## Whose aura is being made (HeroVisual.refresh).
static var cls := "warrior"
static var _meshes := {}


static func _spec() -> Array:
	return CLASS.get(cls, CLASS.warrior)


static func level(plus: int) -> float:
	return clampf((float(plus) - 9.0) / 6.0, 0.0, 1.0)


static func _mat(plus: int) -> ShaderMaterial:
	var s := _spec()
	return EnhanceFx._shared(SHADERS[EnhanceFx.LOOK], {"color": s[0], "second": s[1], "motif": s[2], "points": s[3], "level": level(plus)})


## The light along a piece's outline, from +7.
static func hull(plus: int, big := 1.0, root := Vector3.ZERO, grow := 0.0, push := 0.35) -> ShaderMaterial:
	var s := _spec()
	var k := clampf((float(plus) - 7.0) / 8.0, 0.0, 1.0)
	var size: float = [0.0, lerpf(0.012, 0.024, k), lerpf(0.022, 0.07, k), lerpf(0.014, 0.03, k)][EnhanceFx.LOOK]
	var params := {"color": s[0], "second": s[1], "style": float(EnhanceFx.LOOK), "size": snappedf(size * big, 0.001), "strength": snappedf(lerpf(0.7, 1.0, k), 0.01)}
	if push != 0.35:
		params["push"] = push
	if grow > 0.0:
		params["root"] = root.snappedf(0.01)
		params["grow"] = grow
	return EnhanceFx._shared(HULL, params)


static func _quad(a: Dictionary, centre: Vector3, right: Vector3, up: Vector3, kind: int, seed := 0.0) -> void:
	var first: int = a.v.size()
	for corner in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		a.v.append(centre + right * (corner.x - 0.5) + up * (corner.y - 0.5))
		a.n.append(Vector3.BACK)
		a.uv.append(corner)
		a.uv2.append(Vector2(right.length(), up.length()))
		a.c.append(Color(float(kind) / 8.0, seed, 0, 1))
	a.i.append_array([first, first + 1, first + 2, first, first + 2, first + 3])


## A strip of [segs] pieces whose points come from [at] (u -> [left, right]).
static func _strip(a: Dictionary, segs: int, kind: int, seed: float, at: Callable) -> void:
	var first: int = a.v.size()
	for i in segs + 1:
		var u := float(i) / float(segs)
		var two: Array = at.call(u)
		for side in 2:
			a.v.append(two[side])
			a.n.append(Vector3.BACK)
			a.uv.append(Vector2(u, float(side)))
			a.uv2.append(Vector2.ONE)
			a.c.append(Color(float(kind) / 8.0, seed, 0, 1))
	for i in segs:
		var p := first + i * 2
		a.i.append_array([p, p + 1, p + 2, p + 1, p + 3, p + 2])


static func _body_mesh() -> ArrayMesh:
	var key := "body%d" % EnhanceFx.LOOK
	if _meshes.has(key):
		return _meshes[key]
	var a := EnhanceFx._parts()
	match EnhanceFx.LOOK:
		1:
			EnhanceFx._part_ground(a, 3.0, 0)
			EnhanceFx._part_card(a, Vector3(0, 1.4, 0), Vector2(3.7, 3.7), 1)
			for k in 12:
				EnhanceFx._part_card(a, Vector3.ZERO, Vector2(0.19, 0.19), 2, (float(k) + 0.5) / 12.0)
		2:
			EnhanceFx._part_ground(a, 3.0, 0)
			EnhanceFx._part_card(a, Vector3(0, 1.75, 0), Vector2(3.2, 3.9), 1)
			for k in 15:
				var ang := TAU * k / 15.0
				EnhanceFx._part_card(a, Vector3(sin(ang) * 1.0, 0.02, cos(ang) * 1.0), Vector2(0.36, 0.34 + 0.16 * fposmod(k * 0.618, 1.0)), 4, fposmod(k * 0.618, 1.0))
			for k in 16:
				EnhanceFx._part_card(a, Vector3.ZERO, Vector2(0.15, 0.2), 2, (float(k) + 0.5) / 16.0)
		3:
			EnhanceFx._part_ground(a, 2.9, 0)
			EnhanceFx._part_card(a, Vector3(0, 1.6, 0), Vector2(3.6, 3.5), 1)
			for k in 2:
				_strip(a, 44, 3, float(k) * 0.5, func(_u: float) -> Array: return [Vector3.ZERO, Vector3.ZERO])
			for k in 14:
				EnhanceFx._part_card(a, Vector3.ZERO, Vector2(0.17, 0.17), 2, (float(k) + 0.5) / 14.0)
			for k in 9:
				var ang := k * 2.4
				EnhanceFx._part_card(a, Vector3(sin(ang) * 0.95, 0.35 + 0.23 * k, cos(ang) * 0.95), Vector2.ONE * 0.42, 7, fposmod(k * 0.618, 1.0))
	var mesh := EnhanceFx._parts_mesh(a, AABB(Vector3(-2.2, -0.6, -2.2), Vector3(4.4, 4.8, 4.4)))
	_meshes[key] = mesh
	return mesh


## The body's aura from the whole set's + (EnhanceFx.on_body), +10 and up.
static func body(root: Node3D, plus: int, head: float) -> void:
	var mi := EnhanceFx._fx_mesh(root, "AuraLook", _body_mesh(), _mat(plus))
	mi.scale = Vector3.ONE * (head / 1.85)


## The aura of a held weapon: its outline from +7, its own shape of light from +10.
static func weapon(item: Node3D, plus: int) -> void:
	if item == null or plus < 7:
		return
	var meshes := MeshKit.collect_meshes(item)
	if meshes.is_empty():
		return
	for m in meshes:
		if m.name != EnhanceWeaponFx.ARC_NAME and not EnhanceFx.is_glow_card(m):
			m.material_overlay = hull(plus, 0.75)
	if plus < 10:
		return
	var box := EnhanceWeaponFx._bounds(item, meshes)
	var s := EnhanceWeaponFx._world_scale(item)
	var c := box.get_center()
	var wide := maxf(box.size.x, box.size.z) * 0.5
	var y0 := maxf(box.position.y, (0.06 if box.position.y > -0.5 / s else -0.3) / s)
	var y1 := box.end.y
	if y1 - y0 < 0.25 / s:
		y0 = box.position.y
	var span := y1 - y0
	var a := EnhanceFx._parts()
	match EnhanceFx.LOOK:
		1:
			var seal := clampf(wide * 1.5, 0.34 / s, 0.62 / s) * s
			EnhanceFx._part_card(a, Vector3(c.x, y1 - minf(span * 0.2, seal * 0.6 / s), c.z), Vector2.ONE * seal * 2.0, 6)
			for k in 2:
				var r := clampf(wide * [0.95, 0.75][k], 0.13 / s, 0.24 / s)
				var tilt := Basis(Vector3.RIGHT, [0.45, -0.4][k])
				_quad(a, Vector3(c.x, y0 + span * [0.12, 0.42][k], c.z), tilt * Vector3(r * 2.0, 0, 0), tilt * Vector3(0, 0, r * 2.0), 3, [0.15, 0.6][k])
			EnhanceFx._part_card(a, Vector3(c.x, y1, c.z), Vector2.ONE * 0.6, 4, 0.3)
		2:
			var half := clampf(wide * 1.3 + 0.12 / s, 0.2 / s, 0.5 / s)
			var first: int = a.v.size()
			for corner in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
				a.v.append(Vector3(c.x, lerpf(y0 - 0.02 / s, y1 + 0.16 / s, corner.y), c.z))
				a.n.append(Vector3.BACK)
				a.uv.append(corner)
				a.uv2.append(Vector2(half, span * s))
				a.c.append(Color(3.0 / 8.0, 0.4, 0, 1))
			a.i.append_array([first, first + 1, first + 2, first, first + 2, first + 3])
		3:
			var r := clampf(wide * 0.85 + 0.03 / s, 0.07 / s, 0.3 / s)
			for k in 2:
				_strip(a, 40, 4, float(k) * 0.5, func(u: float) -> Array:
					var ang := u * TAU * 2.2 + k * PI
					var rr := r * (1.0 - 0.35 * u)
					var at := Vector3(c.x + sin(ang) * rr, y0 + span * u, c.z + cos(ang) * rr)
					var w := 0.055 / s * pow(maxf(sin(PI * u), 0.0), 0.5)
					return [at - Vector3(0, w, 0), at + Vector3(0, w, 0)])
			for k in 3:
				EnhanceFx._part_card(a, Vector3(c.x, y0 + span * [0.4, 0.72, 1.0][k], c.z), Vector2.ONE * [0.3, 0.36, 0.62][k], 6, 0.17 + k * 0.3)
	var mesh := EnhanceFx._parts_mesh(a, box.grow(0.6 / s))
	var mi := EnhanceFx._fx_mesh(item, EnhanceWeaponFx.ARC_NAME, mesh, _mat(plus))
	mi.set_meta("look", true)


## The wings' aura: their outline from +7, a second pair of light behind them from +10.
static func wings(owner: Node3D, holder: Node3D, plus: int) -> void:
	var box := AABB()
	var first := true
	for m in MeshKit.collect_meshes(owner):
		if EnhanceFx.is_glow_card(m) or m.mesh == null:
			continue
		var frame := EnhanceFx._to_ancestor(m, owner)
		m.material_overlay = hull(plus, 0.9, frame.affine_inverse() * Vector3.ZERO, 0.045 if EnhanceFx.LOOK == 2 else 0.02, 1.8)
		var b := frame * m.mesh.get_aabb()
		box = b if first else box.merge(b)
		first = false
	if first or plus < 10:
		return
	var key := "wing%d" % EnhanceFx.LOOK
	if not _meshes.has(key):
		var a := EnhanceFx._parts()
		_quad(a, Vector3.ZERO, Vector3(4.2, 0, 0), Vector3(0, 4.2, 0), 5)
		_meshes[key] = EnhanceFx._parts_mesh(a, AABB(Vector3(-2.1, -2.1, -0.2), Vector3(4.2, 4.2, 0.4)))
	var mi := EnhanceFx._fx_mesh(holder, "WingAura", _meshes[key], _mat(plus))
	var metres := EnhanceFx._model_scale(owner)
	var half := maxf(box.size.x * 0.5, box.end.y) * metres
	var k := clampf(half * [1.0, 1.12, 1.3, 1.24][EnhanceFx.LOOK] / 1.6, 0.55, 1.9) * lerpf(0.86, 1.0, level(plus))
	mi.scale = Vector3.ONE * k / maxf(metres, 0.01)
	mi.position = Vector3(box.get_center().x, lerpf(box.position.y, box.end.y, 0.42), box.end.z)
