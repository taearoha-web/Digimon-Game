class_name EnhanceFx
extends RefCounted
## How enhanced (+N, up to ItemData.MAX_PLUS = 15) gear looks. Nothing shows below +7.
## Every piece glows by its own + in the OUTFIT's colour (HeroVisual.aura_tone: the armour's
## cloth, or the light of a pale or black one; a piece worn without armour: its own colour,
## piece_color). The light keeps what it falls on: a painted piece shines in its own paint and
## only its rim and the running band take the outfit's colour, so no cloth is dyed over.
## All lightning (body, weapon, wings) runs in the colours that stand out from the outfit's
## (sparks_of): one from +10, a second from +13.
##   +7 / +8   เรืองแสงจาง   a faint glow (a soft rim and veil over the piece, breathing)
##   +9        เรืองแสง      the glow clearer
##   +10 up    เรืองแสงชัด   clearer still
## Glow of the cloth's own colour alone looked like a plain outfit from the play camera, so from
## +7 the light also stands out PAST the hero: a blaze behind the body by the armour's +
## (body_glow, one card) and an outline of flame past the wings and the weapon (hull), taller
## and stronger with each step.
## The body effects come only from the whole set: the lowest + among the weapon, armour,
## helm and boots (set_plus; wings are not counted), in the armour's colour:
##   +10 ดวงวิญญาณ   three soft orbs drifting slowly round the body, head to feet
##   +11 อัสนีจาง     the orbs and a few thin lightning sparks
##   +12 อัสนีพันสาย  many sparks, clearer
##   +13 อัสนีคู่สี    the sparks in both of the colours that stand out from the outfit's
##   +14 อัสนีขีดสุด   brighter, denser, forking
##   +15 ออร่าเทพ     all that, and light in the outfit's colour shining out of the hero, in
##                   one of three looks (GOD_STYLE, GOD_STYLE_NAMES): A the body radiating
##                   god-light, B a column of heaven's light, C an anime flame aura
## The weapon's own look (+7 glow up to the +15 ring round the hand) is EnhanceWeaponFx's.
## Everything here is a shared mesh with a pooled shader material animated from TIME
## (shaders/enhance_*.gdshader): no particles, tweens or per-frame scripts.

const GLOW_SHADER := preload("res://shaders/enhance_glow.gdshader")
const BOLT_SHADER := preload("res://shaders/enhance_bolt.gdshader")
const ORB_SHADER := preload("res://shaders/enhance_orb.gdshader")
const HULL_SHADER := preload("res://shaders/enhance_hull.gdshader")
const HULL_WING_SHADER := preload("res://shaders/enhance_hull_wing.gdshader")
const HALO_SHADER := preload("res://shaders/enhance_halo.gdshader")
## The +15 looks (GOD_STYLE 0, 1, 2).
const GOD_SHADERS: Array[Shader] = [preload("res://shaders/enhance_god_light.gdshader"),
	preload("res://shaders/enhance_god_pillar.gdshader"), preload("res://shaders/enhance_god_flame.gdshader")]
const GOD_STYLE_NAMES: Array[String] = ["แสงเทพเจิดจ้า", "เสาแสงสวรรค์", "เปลวออร่าพลัง"]
## Which +15 look every hero wears: 0 A แสงเทพเจิดจ้า (the body radiates: a white-hot
## glow hugging the outline, rays streaming out past it, twinkling stars, a fresnel rim),
## 1 B เสาแสงสวรรค์ (a column of light from the ground into the sky, a ring at the feet,
## motes and petals spiralling up), 2 C เปลวออร่าพลัง (a big crisp toon flame aura, sparks
## shooting up, a glow on the ground).
static var GOD_STYLE := 0

static var WING_STYLE := 6
const WING_STYLE_NAMES: Array[String] = ["ปีกแสงขนนกร่วง", "รัศมีเทวทูต", "ปีกเพลิงหงส์", "ปีกผลึกเพชร", "ปีกดาราจักร", "ปีกอัสนีเทพ", "ปีกประกายอัสนี"]

const WING_SPARK_STYLE := 6

## The + of each look step (step 1 = +7 ... step 8 = +15); +8 looks like +7.
const AURA_STEPS: Array[int] = [7, 9, 10, 11, 12, 13, 14, 15]
## The set's look at each step (index = aura_step).
const AURA_NAMES: Array[String] = ["", "เรืองแสงจาง", "เรืองแสง", "ดวงวิญญาณ", "อัสนีจาง", "อัสนีพันสาย", "อัสนีคู่สี", "อัสนีขีดสุด", "ออร่าเทพ"]
## A weapon's own look at each step (EnhanceWeaponFx draws it).
const WEAPON_NAMES: Array[String] = ["", "เรืองแสงจาง", "เรืองแสง", "ประกายไฟฟ้า", "ไฟฟ้าแล่น", "สายฟ้าถี่", "สายฟ้าพันคม", "สายฟ้าขีดสุด", "วงอัสนีรอบหัตถ์"]
## An outfit piece's own look (armour, helm, boots): its glow, steps 1-3 and up.
const PIECE_NAMES: Array[String] = ["", "เรืองแสงจาง", "เรืองแสง", "เรืองแสงชัด"]
## Accent colours of the steps (UI: the forge flash, stall badges).
const AURA_COLORS: Array[Color] = [Color("9fb4c8"), Color("bfe4ff"), Color("8fd8ff"), Color("ffd36a"), Color("9ad0ff"),
	Color("7fe8ff"), Color("c79bff"), Color("e8c4ff"), Color("ffe08a")]
## The first + that glows, and the set's first + with body effects.
const GLOW_FROM := 7
const BODY_FROM := 10
## The pieces whose lowest + gives the body effects.
const SET_SLOTS: Array[String] = ["weapon", "armor", "helm", "boots"]


## How far up the look steps a + is: 0 below +7, then 1 (+7) .. 8 (+15).
static func grade(plus: int) -> int:
	return aura_step(plus)


## The look step of a +: 0 below +7, then 1 (+7, +8), 2 (+9), 3 (+10) .. 8 (+15).
static func aura_step(plus: int) -> int:
	var step := 0
	for k in AURA_STEPS.size():
		if plus >= AURA_STEPS[k]:
			step = k + 1
	return step


## The step's accent colour (UI); transparent at +0.
static func color_of(plus: int) -> Color:
	return AURA_COLORS[aura_step(plus)] if plus > 0 else Color(0, 0, 0, 0)


## The look's name at +plus: a weapon's, an outfit piece's or wings' own look by [param slot],
## the whole set's look with no slot. "" below +7.
static func look_name(plus: int, slot := "") -> String:
	var step := aura_step(plus)
	if step == 0:
		return ""
	match slot:
		"":
			return AURA_NAMES[step]
		"weapon":
			return WEAPON_NAMES[step]
		"wings":
			return "ปีกแสงขนนกร่วง" if plus >= 10 else PIECE_NAMES[step]
	return PIECE_NAMES[mini(step, PIECE_NAMES.size() - 1)]


## The highest + among the worn items.
static func best_plus(equip: Dictionary) -> int:
	var best := 0
	for slot in equip:
		best = maxi(best, int(equip[slot].get("plus", 0)))
	return best


## The whole set's +: the lowest among SET_SLOTS (a missing piece counts as +0).
static func set_plus(equip: Dictionary) -> int:
	var low := 1 << 20
	for slot in SET_SLOTS:
		var item: Variant = equip.get(slot)
		low = mini(low, int((item as Dictionary).get("plus", 0)) if item is Dictionary else 0)
	return low


## Whether [param m] is light of its own rather than a solid piece: an effect mesh
## (meta "enhance_fx" / "glow_card"), a soft glow card (the ★500 wings' glow behind the
## pair), an additive aura or a see-through glow shape. An overlay (the enhancement glow,
## the wings' shine, a hit flash) draws the bare mesh again without its soft texture or
## vertex alpha, so on a glow card it showed as a flat box (the yellow square behind a
## +15 ★500 pair); such meshes are left alone.
static func is_glow_card(m: MeshInstance3D) -> bool:
	if m.has_meta("enhance_fx") or m.has_meta("glow_card"):
		return true
	if m.material_override != null:
		return _is_glow_material(m.material_override)
	if m.mesh == null:
		return false
	for i in m.mesh.get_surface_count():
		if _is_glow_material(m.get_active_material(i)):
			return true
	return false


static var _glow_shaders := {}


static func _is_glow_material(mat: Material) -> bool:
	if mat is BaseMaterial3D:
		var b := mat as BaseMaterial3D
		return b.blend_mode != BaseMaterial3D.BLEND_MODE_MIX or (b.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and b.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED)
	if mat is ShaderMaterial and (mat as ShaderMaterial).shader != null:
		var shader := (mat as ShaderMaterial).shader
		var id := shader.get_instance_id()
		if not _glow_shaders.has(id):
			# Additive / see-through effect shaders: blended and never writing depth.
			var code := shader.code
			var at := code.find("render_mode")
			var modes := code.substr(at, code.find(";", at) - at) if at >= 0 else ""
			_glow_shaders[id] = modes.contains("blend_add") or modes.contains("blend_premul_alpha") or modes.contains("depth_draw_never")
		return bool(_glow_shaders[id])
	return false


static func _glow_material(color: Color, alpha: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(color.r, color.g, color.b, alpha)
	return MaterialKeeper.keep(m) as StandardMaterial3D


static func _sparkles(parent: Node3D, pos: Vector3, color: Color, amount: int, radius: float, size: float, rise: float, lifetime := 1.1) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	var mat := StandardMaterial3D.new()
	MaterialKeeper.keep(mat)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_texture = VfxKit.soft_dot()
	mat.albedo_color = color
	quad.material = mat
	p.mesh = quad
	# Persistent gear sparkles follow the quality and memory pressure like every
	# other decoration (they do not reserve budget: a worn piece lasts the zone).
	p.amount = VfxBudget.count(amount)
	p.lifetime = lifetime
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = radius
	p.direction = Vector3.UP
	p.spread = 35.0
	p.initial_velocity_min = rise * 0.5
	p.initial_velocity_max = rise
	p.gravity = Vector3.ZERO
	p.local_coords = false
	p.color_ramp = VfxKit._fade_ramp()
	p.position = pos
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(p)
	return p


# --- Colours --------------------------------------------------------------------------

## A colour made to glow: its hue, saturated enough to read, at full brightness.
static func glow_tone(c: Color) -> Color:
	if c.s < 0.12:
		# Grey, white or silver: a cool silver light.
		return Color(0.8, 0.9, 1.0)
	return Color.from_hsv(c.h, clampf(c.s * 1.1, 0.45, 0.88), 1.0)


## The lightning that stands out from a glow: [up to this hue, the first colour, the second].
## Chosen by eye: across the wheel from the glow and from each other, all of them vivid.
const SPARKS: Array = [
	[0.055, Color("1fe0ff"), Color("8f5bff")],  # red: cyan and violet
	[0.125, Color("2a9bff"), Color("c04bff")],  # orange: azure and purple
	[0.2, Color("3f7dff"), Color("ff45c8")],  # gold: blue and magenta
	[0.29, Color("a64dff"), Color("ff4f8f")],  # lime: violet and rose
	[0.43, Color("ff43c0"), Color("ffc52e")],  # green: magenta and gold
	[0.5, Color("ff5a9e"), Color("ffc93a")],  # mint: pink and gold
	[0.56, Color("ff8f1f"), Color("ff4fb4")],  # sky: orange and pink
	[0.68, Color("ffc321"), Color("ff5548")],  # blue: gold and scarlet
	[0.79, Color("ffd92b"), Color("2ff2e4")],  # violet: gold and turquoise
	[0.9, Color("35f5c0"), Color("ffe04a")],  # magenta: mint and yellow
	[0.975, Color("22e6f2"), Color("a07bff")],  # pink: turquoise and lilac
	[1.01, Color("1fe0ff"), Color("8f5bff")],  # red
]
## The same for a white or silver glow.
const SPARKS_SILVER: Array = [Color("2f8cff"), Color("d24dff")]


## The two lightning colours of a hero glowing in [param c].
static func sparks_of(c: Color) -> Array[Color]:
	var g := glow_tone(c)
	var out: Array[Color] = [SPARKS_SILVER[0], SPARKS_SILVER[1]]
	if g.s < 0.3:
		return out
	for row in SPARKS:
		if g.h < float(row[0]):
			return [row[1], row[2]]
	return out


## sparks_of the outfit's [param tone] for a piece whose own colour is [param on]: gold wings on
## a blue outfit would swallow the outfit's gold lightning, so they take their own contrast.
static func sparks_on(tone: Color, on: Color) -> Array[Color]:
	var pair := sparks_of(tone)
	if on.a <= 0.0 or on.s < 0.3 or _hue_apart(pair[0], on) > 0.12:
		return pair
	if _hue_apart(pair[1], on) > 0.12:
		return [pair[1], pair[0]]
	return sparks_of(on)


static func _hue_apart(a: Color, b: Color) -> float:
	var d := absf(a.h - b.h)
	return minf(d, 1.0 - d)


static var _hist_cache := {}
static var _tex_cache := {}
const _BINS := 12


## The main colour of a worn piece, read from its own meshes (material colours, vertex
## colours, emission), made to glow (glow_tone). The weights favour saturated colour and
## a piece's glowing trims over plain dark or grey parts; a grey piece glows silver.
static func piece_color(nodes: Array) -> Color:
	var bins: Array = []
	for b in _BINS + 1:
		bins.append(Vector4.ZERO)
	for node in nodes:
		if not (node is Node) or not is_instance_valid(node):
			continue
		for m in MeshKit.collect_meshes(node):
			if m.mesh == null or is_glow_card(m):
				continue
			for i in m.mesh.get_surface_count():
				_add_surface(bins, m, i)
	var best := -1
	var best_w := 0.0
	for b in _BINS:
		var w: float = bins[b].w + 0.5 * (bins[(b + 1) % _BINS].w + bins[(b + _BINS - 1) % _BINS].w)
		if w > best_w:
			best_w = w
			best = b
	if best < 0 or best_w < bins[_BINS].w * 0.5:
		return Color(0.8, 0.9, 1.0)
	var sum := Vector4.ZERO
	for b in [(best + _BINS - 1) % _BINS, best, (best + 1) % _BINS]:
		sum += bins[b] * (1.0 if b == best else 0.5)
	return glow_tone(Color(sum.x / sum.w, sum.y / sum.w, sum.z / sum.w))


## The colour an outfit is remembered by: the one that covers most of the cloth of its painted
## pieces (GearFinish names what each part is made of), by area. White and black cloth name no
## colour while a tenth of the outfit has one; an outfit of nothing but those takes its metal's
## and stones'. Transparent when nothing worn is painted (the caller knows the cloth's dye).
static func cloth_color(nodes: Array) -> Color:
	var bins := []
	bins.resize(_BINS * 2 + 2)
	bins.fill(Vector4.ZERO)
	for node in nodes:
		if not (node is Node) or not is_instance_valid(node):
			continue
		for m in MeshKit.collect_meshes(node):
			if m.mesh == null or is_glow_card(m):
				continue
			for i in m.mesh.get_surface_count():
				if GearFinish.is_on(m.get_active_material(i)):
					var own := _cloth_bins(m.mesh, i)
					for b in bins.size():
						bins[b] += own[b]
	# Cloth in the first half, metal and stones in the second; the last of each: no colour.
	var plain: float = bins[_BINS].w
	var colored := [0.0, 0.0]
	for b in _BINS:
		colored[0] += bins[b].w
		colored[1] += bins[_BINS + 1 + b].w
	if plain + colored[0] + colored[1] <= 0.0:
		return Color(0, 0, 0, 0)
	var from := 0 if colored[0] >= (plain + colored[0]) * 0.1 and colored[0] > 0.0 else _BINS + 1
	var best := -1
	var most := 0.0
	for b in _BINS:
		var w: float = bins[from + b].w + 0.5 * (bins[from + (b + 1) % _BINS].w + bins[from + (b + _BINS - 1) % _BINS].w)
		if w > most:
			most = w
			best = b
	if best < 0:
		return Color(0.8, 0.9, 1.0)
	var sum := Vector4.ZERO
	for b in [(best + _BINS - 1) % _BINS, best, (best + 1) % _BINS]:
		sum += bins[from + b] * (1.0 if b == best else 0.4)
	return Color(sum.x / sum.w, sum.y / sum.w, sum.z / sum.w)


static func _cloth_bins(mesh: Mesh, i: int) -> Array:
	var key := "cloth%d:%d" % [mesh.get_instance_id(), i]
	if _hist_cache.has(key):
		return _hist_cache[key]
	var bins := []
	bins.resize(_BINS * 2 + 2)
	bins.fill(Vector4.ZERO)
	var arrays := MeshArrays.of(mesh, i)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colors: Variant = arrays[Mesh.ARRAY_COLOR]
	if colors is PackedColorArray and not (colors as PackedColorArray).is_empty():
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
		var count := (index.size() if not index.is_empty() else points.size()) / 3
		var step := maxi(1, count / 700)
		for t in range(0, count, step):
			var a := index[t * 3] if not index.is_empty() else t * 3
			var b := index[t * 3 + 1] if not index.is_empty() else t * 3 + 1
			var d := index[t * 3 + 2] if not index.is_empty() else t * 3 + 2
			var c: Color = colors[a]
			var area := (points[b] - points[a]).cross(points[d] - points[a]).length() * float(step)
			var hard := absf(c.a - GearFinish.METAL) < 0.03 or absf(c.a - GearFinish.GEM) < 0.03
			var from := _BINS + 1 if hard else 0
			var at := from + (_BINS if c.s < 0.22 or c.v < 0.14 else int(c.h * _BINS) % _BINS)
			var w := area * (0.35 + c.s * c.v)
			bins[at] += Vector4(c.r * w, c.g * w, c.b * w, w)
	if _hist_cache.size() > 512:
		_hist_cache.clear()
	_hist_cache[key] = bins
	return bins


static func _add_color(bins: Array, c: Color, weight: float) -> void:
	if c.v < 0.12 or weight <= 0.0:
		return
	var w := weight * (0.2 + c.s * c.v)
	var b := _BINS if c.s < 0.18 else int(c.h * _BINS) % _BINS
	bins[b] += Vector4(c.r * w, c.g * w, c.b * w, w)


static func _add_surface(bins: Array, m: MeshInstance3D, i: int) -> void:
	var mat := m.get_active_material(i)
	# Weight: the piece's size (its box's area, as scaled), shared among its surfaces by
	# their vertex counts.
	var box := m.mesh.get_aabb()
	var sc := m.transform.basis.get_scale()
	var size := box.size * sc
	var area := 2.0 * (size.x * size.y + size.y * size.z + size.x * size.z)
	var share := 1.0 / float(m.mesh.get_surface_count())
	if m.mesh is ArrayMesh and m.mesh.get_surface_count() > 1:
		var total := 0
		for k in m.mesh.get_surface_count():
			total += (m.mesh as ArrayMesh).surface_get_array_len(k)
		share = float((m.mesh as ArrayMesh).surface_get_array_len(i)) / float(maxi(total, 1))
	var weight := sqrt(maxf(area, 0.0001)) * share
	if mat is StandardMaterial3D:
		var std := mat as StandardMaterial3D
		if std.blend_mode == BaseMaterial3D.BLEND_MODE_ADD:
			return
		var base := std.albedo_color
		if std.albedo_texture != null:
			var avg := _texture_color(std.albedo_texture)
			base = Color(base.r * avg.r, base.g * avg.g, base.b * avg.b)
		if std.vertex_color_use_as_albedo:
			_add_vertex_colors(bins, m.mesh, i, base, weight)
		else:
			_add_color(bins, base, weight)
		if std.emission_enabled:
			_add_color(bins, std.emission, weight * 1.5)
	elif GearFinish.is_on(mat):
		_add_vertex_colors(bins, m.mesh, i, Color.WHITE, weight)
	elif mat is ShaderMaterial:
		for key in ["outfit_color", "albedo", "albedo_color", "color", "base_color", "tint", "body"]:
			var v: Variant = (mat as ShaderMaterial).get_shader_parameter(key)
			if v is Color:
				_add_color(bins, v, weight)
				return


## Vertex colours of one surface, as a small hue histogram cached per mesh.
static func _add_vertex_colors(bins: Array, mesh: Mesh, i: int, tint: Color, weight: float) -> void:
	var key := "%d:%d" % [mesh.get_instance_id(), i]
	var local: Array = _hist_cache.get(key, [])
	if local.is_empty():
		for b in _BINS + 1:
			local.append(Vector4.ZERO)
		var colors: PackedColorArray = MeshArrays.of(mesh, i)[Mesh.ARRAY_COLOR] if mesh is ArrayMesh or mesh is PrimitiveMesh else PackedColorArray()
		if colors.is_empty():
			_add_color(local, Color.WHITE, 1.0)
		else:
			var stride := maxi(1, colors.size() / 300)
			var n := 0
			for k in range(0, colors.size(), stride):
				n += 1
			for k in range(0, colors.size(), stride):
				_add_color(local, colors[k], 1.0 / float(n))
		if _hist_cache.size() > 512:
			_hist_cache.clear()
		_hist_cache[key] = local
	for b in local.size():
		var v: Vector4 = local[b]
		bins[b] += Vector4(v.x * tint.r, v.y * tint.g, v.z * tint.b, v.w) * weight


## Drops the colour of a texture that is gone (its id is never seen again); returns whether
## it did (Housekeeping).
static func forget_texture(id: int) -> bool:
	return not is_instance_id_valid(id) and _tex_cache.erase(id)


## The average colour of a texture (once per texture).
static func _texture_color(tex: Texture2D) -> Color:
	var key := tex.get_instance_id()
	if _tex_cache.has(key):
		return _tex_cache[key]
	var c := Color.WHITE
	var img := tex.get_image()
	if img != null and not img.is_empty():
		if img.is_compressed():
			img.decompress()
		if not img.is_compressed():
			img.resize(8, 8, Image.INTERPOLATE_BILINEAR)
			var sum := Color(0, 0, 0)
			for y in 8:
				for x in 8:
					sum += img.get_pixel(x, y)
			c = Color(sum.r / 64.0, sum.g / 64.0, sum.b / 64.0)
	_tex_cache[key] = c
	return c


# --- Pooled materials -----------------------------------------------------------------

static var _pool := {}
const POOL_LIMIT := 256


static func _quant(c: Color) -> Color:
	return Color(roundf(c.r * 15.0) / 15.0, roundf(c.g * 15.0) / 15.0, roundf(c.b * 15.0) / 15.0)


## A pooled shader material: one per shader and parameter set, shared by every hero
## wearing that look (they only differ by TIME, so nothing per hero is needed).
static func _shared(shader: Shader, params: Dictionary, after: Material = null) -> ShaderMaterial:
	var key := "%s|%s|%d" % [shader.resource_path.get_file(), str(params), after.get_instance_id() if after != null else 0]
	var mat: ShaderMaterial = _pool.get(key)
	if mat != null:
		return mat
	if _pool.size() >= POOL_LIMIT:
		# Materials still worn stay alive with their meshes; the pool just forgets them.
		_pool.clear()
	mat = ShaderMaterial.new()
	mat.shader = shader
	for p in params:
		mat.set_shader_parameter(p, params[p])
	mat.next_pass = after
	_pool[key] = mat
	return mat

const CALM_GLOW := 0.9
const CALM_BOLTS := 0.78
const CALM_GOD := 0.6


## How strongly a piece glows at +plus: 0 below +7, +7/+8 faint, +9 clearer, +10 and up
## clearer still (a little more each step to +15).
static func glow_strength(plus: int) -> float:
	if plus < GLOW_FROM:
		return 0.0
	if plus < 9:
		return 0.4
	if plus < 10:
		return 0.7
	if plus >= 15:
		return 1.1
	return minf(0.8 + 0.025 * float(plus - 10), 0.95)


## [param painted]: the mesh carries its colours in its vertices (is_painted), so its light
## is its own paint's.
static func glow_material(color: Color, plus: int, calm := false, painted := false) -> ShaderMaterial:
	var c := _quant(glow_tone(color))
	var s := glow_strength(plus) * (CALM_GLOW if calm else 1.0)
	return _shared(GLOW_SHADER, {"color": c, "strength": s, "phase": fmod(c.h * 17.0, TAU), "painted": 1.0 if painted else 0.0})


## [param after]: the light past the feathers' outline (hull), drawn with it.
static func wing_glow_material(color: Color, plus: int, painted := false, after: Material = null) -> ShaderMaterial:
	var c := _quant(glow_tone(color))
	return _shared(GLOW_SHADER, {"color": c, "strength": glow_strength(plus), "phase": fmod(c.h * 17.0, TAU), "edge": WING_EDGE, "sheen": WING_SHEEN, "painted": 1.0 if painted else 0.0}, after)


## How far (metres) and how strongly the light stands out past a piece's outline, and how far
## the light round the body reaches (0 .. 1), at each look step.
const HULL_SIZE: Array[float] = [0.0, 0.036, 0.05, 0.062, 0.07, 0.078, 0.088, 0.1, 0.115]
const HULL_STRENGTH: Array[float] = [0.0, 0.8, 0.88, 0.94, 0.96, 0.98, 1.0, 1.0, 1.0]
const HULL_GROW: Array[float] = [0.0, 0.06, 0.08, 0.1, 0.11, 0.12, 0.135, 0.155, 0.18]
const HALO_LEVEL: Array[float] = [0.0, 0.05, 0.22, 0.38, 0.48, 0.58, 0.7, 0.84, 1.0]


## The light a weapon or (grow) a pair of wings at +plus gives off past its own outline, in
## [param color] (the body and what it wears have body_glow round them); null below +7,
## in the crowd ([param light]), at the lowest quality and when memory is short.
static func hull(color: Color, plus: int, light := false, root := Vector3.ZERO, grow := false) -> ShaderMaterial:
	var step := aura_step(plus)
	if step == 0 or light or GameSettings.quality <= 0 or MemoryGuard.pressure >= 2:
		return null
	var params := {"color": _quant(glow_tone(color)), "size": HULL_SIZE[step], "strength": HULL_STRENGTH[step]}
	if grow:
		params.merge({"root": root.snappedf(0.01), "grow": HULL_GROW[step], "push": 0.3})
	return _shared(HULL_WING_SHADER if grow else HULL_SHADER, params)


## The light round the whole body, from the armour's +7 up: one card behind it.
static func body_glow(visual: Node3D, plus: int, color: Color, light := false) -> MeshInstance3D:
	var step := aura_step(plus)
	if step == 0 or color.a <= 0.0 or GameSettings.quality <= 0:
		return null
	var rich := not light and MemoryGuard.pressure < 2
	var mi := _fx_mesh(visual, "BodyGlow", _halo_mesh(), _shared(HALO_SHADER, {"color": _quant(glow_tone(color)), "level": HALO_LEVEL[step], "rich": 1.0 if rich else 0.0}))
	mi.scale = Vector3.ONE * ((1.85 if bool(visual.get("chibi")) else 2.2) / 1.85)
	return mi


## Whether [param m] wears its colours in its vertices (the regalia's paint, code-drawn gear).
static func is_painted(m: MeshInstance3D) -> bool:
	if m.mesh == null or m.mesh.get_surface_count() == 0:
		return false
	var mat := m.get_active_material(0)
	if GearFinish.is_on(mat):
		return true
	return mat is BaseMaterial3D and (mat as BaseMaterial3D).vertex_color_use_as_albedo and (mat as BaseMaterial3D).albedo_texture == null


## The look of a held weapon (or shield) at +plus: EnhanceWeaponFx (nothing below +7, a glow
## at +7/+9 in [param tone], the outfit's colour (transparent: the weapon's own), electric
## arcs from +10, a ring of arcs round the hand at +15). [param light] is the crowd's cheap
## dressing (HeroVisual.decor_light).
static func on_item(item: Node3D, plus: int, light := false, tone := Color(0, 0, 0, 0)) -> void:
	EnhanceWeaponFx.apply(item, plus, light, tone)


# --- The outfit pieces -----------------------------------------------------------------

## Slots that cannot be enhanced (they stay as they are).
const FIXED_SLOTS: Array[String] = ["ring", "amulet"]


static func can_enhance(item: Dictionary) -> bool:
	return item.get("kind", "") == "equip" and not (String(item.get("slot", "")) in FIXED_SLOTS)


static func glow_piece(_owner: Node3D, nodes: Array, plus: int, _spot := Vector3.ZERO, _spread := 0.3, light := false, color := Color(0, 0, 0, 0), calm := false) -> Color:
	if plus < GLOW_FROM:
		return Color(0, 0, 0, 0)
	var live: Array = nodes.filter(func(n): return is_instance_valid(n) and n is Node)
	if live.is_empty():
		return Color(0, 0, 0, 0)
	var tone := glow_tone(color) if color.a > 0.0 else piece_color(live)
	var found := false
	for node in live:
		for m in MeshKit.collect_meshes(node):
			if is_glow_card(m):
				continue
			m.material_overlay = glow_material(tone, plus, calm, is_painted(m))
			found = true
	return tone if found else Color(0, 0, 0, 0)


static func glow_outfit(mat: ShaderMaterial, color: Color, plus: int, calm := false) -> void:
	mat.set_shader_parameter("enhance_color", glow_tone(color))
	mat.set_shader_parameter("enhance_glow", glow_strength(plus) * (CALM_GLOW if calm else 1.0))


static func on_body(visual: Node3D, plus: int, light := false, color := Color(0, 0, 0, 0), calm := false) -> Array[Node]:
	var made: Array[Node] = []
	if plus < BODY_FROM:
		return made
	var root := Node3D.new()
	root.name = "SetAura"
	visual.add_child(root)
	made.append(root)
	var head := 1.85 if bool(visual.get("chibi")) else 2.2
	var rich := not light and MemoryGuard.pressure < 2
	var tone := glow_tone(color) if color.a > 0.0 else Color(0.8, 0.9, 1.0)
	_orbs(root, tone, head, rich)
	if plus >= 11:
		_body_bolts(root, tone, plus, head, rich, visual.get_instance_id(), calm)
	if plus >= 15:
		_god(root, tone, head, rich, calm)
	return made


static func _fx_mesh(root: Node3D, node_name: String, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Effect meshes: never polished, flashed, outlined or given a shadow (HeroVisual).
	mi.set_meta("enhance_fx", true)
	mi.set_meta("no_shadow_lod", true)
	root.add_child(mi)
	return mi


## +10: three orbs drifting round the body (shaders/enhance_orb.gdshader).
static func _orbs(root: Node3D, color: Color, head: float, trail: bool) -> MeshInstance3D:
	var mat := _shared(ORB_SHADER, {"color": _quant(color), "head": head, "trail": 1.0 if trail else 0.0})
	return _fx_mesh(root, "Orbs", _orb_mesh(head, trail), mat)


static func _body_bolts(root: Node3D, color: Color, plus: int, head: float, rich: bool, who: int, calm := false) -> MeshInstance3D:
	var k := clampi(plus, 11, 14) - 11
	var density: float = [0.45, 0.72, 0.82, 1.0][k]
	var forks: float = [0.5, 1.0, 1.0, 1.0][k]
	if not rich:
		density = minf(density, 0.25)
		forks = 0.0
	if calm:
		density *= CALM_BOLTS
	var sparks := sparks_of(color)
	var mat := _shared(BOLT_SHADER, {"color_a": sparks[0], "color_b": sparks[1 if plus >= 13 else 0], "density": density, "forks": forks,
		"rate": [5.0, 6.0, 6.5, 7.5][k], "duty": [0.72, 0.78, 0.8, 0.86][k], "amp": [0.05, 0.06, 0.066, 0.078][k],
		"width": [0.03, 0.037, 0.043, 0.052][k], "energy": [1.35, 1.65, 1.75, 2.15][k] * (0.75 if calm else 1.0), "segs": float(BODY_SEGS),
		"spin": 1.0, "slide": 0.25, "seed": float(who % 4) * 0.37})
	var mi := _fx_mesh(root, "Lightning", _body_bolt_mesh(), mat)
	# (Clear of the wide skirts and pauldrons of the finished sets.)
	mi.scale = Vector3(1.18, head / 1.85, 1.18)
	return mi


## The +15 light's part on the ground, [param y] over the feet of the set's effects
## ([param root], on_body): 0 on foot, far below them in the saddle (HeroVisual.settle_aura).
static func ground_at(root: Node3D, y: float) -> void:
	var god := root.get_node_or_null("GodAura") as MeshInstance3D
	if god == null:
		return
	y = snappedf(y, 0.05)
	var worn := god.material_override as ShaderMaterial
	var now: Variant = worn.get_shader_parameter("ground")
	if is_equal_approx(float(now) if now != null else 0.0, y):
		return
	var params := {}
	for key in ["color", "rich", "energy"]:
		var value: Variant = worn.get_shader_parameter(key)
		if value != null:
			params[key] = value
	if y != 0.0:
		params["ground"] = y
	god.material_override = _shared(worn.shader, params)


static func _god(root: Node3D, color: Color, head: float, rich: bool, calm := false) -> MeshInstance3D:
	var style := clampi(GOD_STYLE, 0, GOD_SHADERS.size() - 1)
	var params := {"color": _quant(color), "rich": 1.0 if rich else 0.0}
	if calm:
		params["energy"] = CALM_GOD
	var mat := _shared(GOD_SHADERS[style], params)
	var mesh: ArrayMesh = [_god_light_mesh, _god_pillar_mesh, _god_flame_mesh][style].call()
	var mi := _fx_mesh(root, "GodAura", mesh, mat)
	mi.scale = Vector3.ONE * (head / 1.85)
	return mi


# --- Shared meshes ----------------------------------------------------------------------

const BODY_SEGS := 10
const GROUND_BOLTS := 9
static var _meshes := {}
static var _thin: TorusMesh


## A thin torus (radius 0.485, tube 0.03) shared by rings elsewhere (PetForm).
static func _thin_torus() -> TorusMesh:
	if _thin == null:
		_thin = TorusMesh.new()
		_thin.inner_radius = 0.47
		_thin.outer_radius = 0.5
		_thin.rings = 40
		_thin.ring_segments = 6
	return _thin


## A mesh of lightning strips for shaders/enhance_bolt.gdshader. Each strip:
## {path: PackedVector3Array (segs + 1 points), seed, bolt, pick, tier, root (-1 or t)}.
static func _strip_mesh(strips: Array, segs: int, box: AABB) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var uv2s := PackedVector2Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	for st in strips:
		var path: PackedVector3Array = st.path
		var length := 0.0
		for k in segs:
			length += path[k].distance_to(path[k + 1])
		var first := verts.size()
		for k in segs + 1:
			var dir := (path[mini(k + 1, segs)] - path[maxi(k - 1, 0)]).normalized()
			for side in 2:
				verts.append(path[k])
				normals.append(dir)
				uvs.append(Vector2(side, float(k) / float(segs)))
				uv2s.append(Vector2(length, float(st.root)))
				colors.append(Color(st.seed, st.bolt, st.pick, st.tier))
		for k in segs:
			var a := first + k * 2
			index.append_array([a, a + 1, a + 2, a + 1, a + 3, a + 2])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.custom_aabb = box
	return mesh


## Thirty-two bolts hugging the body (for a chibi 1.85 tall; scaled for others), each with a
## fork, their tiers spread so the first few are spread round the body too.
static func _body_bolt_mesh() -> ArrayMesh:
	if _meshes.has("body_bolts"):
		return _meshes.body_bolts
	var rng := RandomNumberGenerator.new()
	rng.seed = 1511
	var strips := []
	var count := 32
	var segs := BODY_SEGS
	for m in count:
		var tier := (float(m) + 0.5) / float(count)
		var seed := (float(m) * 2.0 + 1.0) / 64.0
		var angle := float(m) * 2.39996
		var y0 := rng.randf_range(0.12, 1.45)
		var y1 := minf(y0 + rng.randf_range(0.35, 0.75), 1.95)
		var r := rng.randf_range(0.4, 0.55)
		var sweep := rng.randf_range(-0.9, 0.9)
		var path := PackedVector3Array()
		for k in segs + 1:
			var t := float(k) / float(segs)
			var a := angle + sweep * t
			var rr := r + 0.07 * sin(PI * t)
			path.append(Vector3(cos(a) * rr, lerpf(y0, y1, t), sin(a) * rr))
		strips.append({"path": path, "seed": seed, "bolt": seed, "pick": float(m % 2), "tier": tier, "root": -1.0})
		# Its fork: from a point on it, out and away.
		var at := rng.randi_range(3, 7)
		var start := path[at]
		var out := Vector3(start.x, 0, start.z).normalized()
		var end := start + out * rng.randf_range(0.18, 0.3) + Vector3(0, rng.randf_range(-0.25, 0.25), 0)
		var fork := PackedVector3Array()
		for k in segs + 1:
			fork.append(start.lerp(end, float(k) / float(segs)))
		strips.append({"path": fork, "seed": seed + 1.0 / 64.0, "bolt": seed, "pick": float(m % 2), "tier": tier, "root": float(at) / float(segs)})
	# The current running out over the ground from under the feet (from +12; all from +13).
	for m in GROUND_BOLTS:
		var seed := (float(m) + 0.5) / 97.0 + 0.3
		var angle := TAU * float(m) / float(GROUND_BOLTS)
		var bend := rng.randf_range(-0.55, 0.55)
		var out := rng.randf_range(0.85, 1.12)
		var path := PackedVector3Array()
		for k in segs + 1:
			var t := float(k) / float(segs)
			var a := angle + bend * t
			path.append(Vector3(cos(a), 0, sin(a)) * lerpf(0.3, out, t) + Vector3(0, 0.17, 0))
		strips.append({"path": path, "seed": seed, "bolt": seed, "pick": float(m % 2), "tier": 0.62 + 0.18 * float(m) / float(GROUND_BOLTS), "root": -1.0})
	var mesh := _strip_mesh(strips, segs, AABB(Vector3(-1.3, -0.3, -1.3), Vector3(2.6, 2.7, 2.6)))
	_meshes["body_bolts"] = mesh
	return mesh


const ORB_TRAIL := 6


## Three orbs, each a halo, a heart and ORB_TRAIL trail motes (or none): camera-facing
## quads placed by shaders/enhance_orb.gdshader.
static func _orb_mesh(head: float, trail: bool) -> ArrayMesh:
	var key := "orbs_%d_%s" % [int(head * 100.0), trail]
	if _meshes.has(key):
		return _meshes[key]
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	for k in 3:
		var parts := [[0.0, 0.0], [0.5, 0.0]]
		if trail:
			for j in ORB_TRAIL:
				parts.append([1.0, float(j + 1) / float(ORB_TRAIL)])
		# Trail first, then the halo and the heart on top (drawn in mesh order).
		parts.reverse()
		for part in parts:
			var first := verts.size()
			for corner in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
				verts.append(Vector3.ZERO)
				uvs.append(corner)
				colors.append(Color(float(k) / 2.0, part[1], part[0], 1.0))
			index.append_array([first, first + 1, first + 2, first, first + 2, first + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.custom_aabb = AABB(Vector3(-1.2, -0.2, -1.2), Vector3(2.4, head + 0.8, 2.4))
	_meshes[key] = mesh
	return mesh


# The +15 looks' meshes: parts tagged by kind in COLOR.r (kind / 8), a seed in COLOR.g
# and an index (0..1) in COLOR.b; a card is four corners at its centre (UV the corner,
# UV2 its size in metres) that the shader turns to the camera (shaders/enhance_god.gdshaderinc).

static func _parts() -> Dictionary:
	return {"v": [], "n": [], "uv": [], "uv2": [], "c": [], "i": []}


static func _part_card(a: Dictionary, centre: Vector3, size: Vector2, kind: int, seed := 0.0, index := 0.0) -> void:
	var first: int = a.v.size()
	for corner in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		a.v.append(centre)
		a.n.append(Vector3.BACK)
		a.uv.append(corner)
		a.uv2.append(size)
		a.c.append(Color(float(kind) / 8.0, seed, index, 1.0))
	a.i.append_array([first, first + 1, first + 2, first, first + 2, first + 3])


## A flat square on the ground (UV across it, UV2 its size).
static func _part_ground(a: Dictionary, size: float, kind: int) -> void:
	var first: int = a.v.size()
	for corner in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		a.v.append(Vector3((corner.x - 0.5) * size, 0.03, (corner.y - 0.5) * size))
		a.n.append(Vector3.UP)
		a.uv.append(corner)
		a.uv2.append(Vector2(size, size))
		a.c.append(Color(float(kind) / 8.0, 0, 0, 1.0))
	a.i.append_array([first, first + 1, first + 2, first, first + 2, first + 3])


## A surface of revolution: profile [[height, radius], ...], UV.x round it, UV.y up it (0..1).
static func _part_revolution(a: Dictionary, profile: Array, around: int, kind: int) -> void:
	var first: int = a.v.size()
	var rows := profile.size()
	var top: float = profile[rows - 1][0]
	for j in rows:
		var y: float = profile[j][0]
		var r: float = profile[j][1]
		var prev: Array = profile[maxi(j - 1, 0)]
		var next: Array = profile[mini(j + 1, rows - 1)]
		var flat := Vector2(next[0] - prev[0], -(next[1] - prev[1])).normalized()
		for i in around + 1:
			var ang := TAU * float(i) / float(around)
			var radial := Vector3(cos(ang), 0, sin(ang))
			a.v.append(radial * r + Vector3(0, y, 0))
			a.n.append((radial * flat.x + Vector3(0, flat.y, 0)).normalized())
			a.uv.append(Vector2(float(i) / float(around), y / top))
			a.uv2.append(Vector2.ZERO)
			a.c.append(Color(float(kind) / 8.0, 0, 0, 1.0))
	for j in rows - 1:
		for i in around:
			var p := first + j * (around + 1) + i
			var q := p + around + 1
			a.i.append_array([p, p + 1, q, p + 1, q + 1, q])


static func _parts_mesh(a: Dictionary, box: AABB) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(a.v)
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array(a.n)
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array(a.uv)
	arrays[Mesh.ARRAY_TEX_UV2] = PackedVector2Array(a.uv2)
	arrays[Mesh.ARRAY_COLOR] = PackedColorArray(a.c)
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(a.i)
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.custom_aabb = box
	return mesh


## A · แสงเทพเจิดจ้า: the ground pool, the light card behind the body, the rim shell
## (drawn in that order).
static func _god_light_mesh() -> ArrayMesh:
	if _meshes.has("god_light"):
		return _meshes.god_light
	var a := _parts()
	_part_ground(a, 2.4, 2)
	_part_card(a, Vector3(0, 1.05, 0), Vector2(4.6, 4.3), 0)
	_part_revolution(a, [[0.04, 0.36], [0.4, 0.39], [0.8, 0.43], [1.0, 0.5], [1.18, 0.6], [1.42, 0.65],
		[1.68, 0.6], [1.88, 0.45], [2.0, 0.25], [2.06, 0.04]], 28, 1)
	var mesh := _parts_mesh(a, AABB(Vector3(-2.6, -0.4, -2.6), Vector3(5.2, 3.8, 5.2)))
	_meshes["god_light"] = mesh
	return mesh


## The card of the light round the body (shaders/enhance_halo.gdshader).
static func _halo_mesh() -> ArrayMesh:
	if _meshes.has("halo"):
		return _meshes.halo
	var a := _parts()
	_part_card(a, Vector3(0, 1.65, 0), Vector2(4.0, 4.3), 0)
	var mesh := _parts_mesh(a, AABB(Vector3(-2.2, -0.9, -2.2), Vector3(4.4, 4.8, 4.4)))
	_meshes["halo"] = mesh
	return mesh


const PILLAR_HEIGHT := 6.5


## B · เสาแสงสวรรค์: the ring at the feet, the column, then 18 motes and 10 petals.
static func _god_pillar_mesh() -> ArrayMesh:
	if _meshes.has("god_pillar"):
		return _meshes.god_pillar
	var a := _parts()
	_part_ground(a, 2.5, 1)
	_part_revolution(a, [[0.0, 0.74], [0.6, 0.74], [1.6, 0.74], [3.2, 0.74], [PILLAR_HEIGHT, 0.74]], 32, 0)
	for k in 18:
		_part_card(a, Vector3.ZERO, Vector2.ONE * 0.22, 2, (float(k) + 0.5) / 18.0, float(k % 2) * 0.75)
	for k in 10:
		_part_card(a, Vector3.ZERO, Vector2(0.17, 0.28), 3, (float(k) + 0.31) / 10.0, float(k) / 9.0)
	var mesh := _parts_mesh(a, AABB(Vector3(-1.4, -0.2, -1.4), Vector3(2.8, PILLAR_HEIGHT + 0.5, 2.8)))
	_meshes["god_pillar"] = mesh
	return mesh


## C · เปลวออร่าพลัง: the ground glow, the flame behind the body, 15 sparks, the tongues
## in front.
static func _god_flame_mesh() -> ArrayMesh:
	if _meshes.has("god_flame"):
		return _meshes.god_flame
	var a := _parts()
	_part_ground(a, 2.4, 3)
	_part_card(a, Vector3(0, 1.45, 0), Vector2(2.8, 3.3), 0)
	for k in 15:
		_part_card(a, Vector3.ZERO, Vector2(0.07, 0.42), 2, (float(k) + 0.5) / 15.0, float(k % 3) * 0.5)
	_part_card(a, Vector3(0, 1.45, 0), Vector2(2.8, 3.3), 1)
	var mesh := _parts_mesh(a, AABB(Vector3(-2.0, -0.4, -2.0), Vector3(4.0, 3.9, 4.0)))
	_meshes["god_flame"] = mesh
	return mesh


# --- Wings ------------------------------------------------------------------------------

## Wings at +10 and up get their own flair, in the outfit's colour: a soft
## glow spread behind them and light feathers drifting down (+15: every colour of the
## rainbow). Returns the holder (the caller frees it with the outfit), or null below +10.
## [param tone]: the outfit's colour (transparent: the wings' own).
static func wing_flair(owner: Node3D, plus: int, spot: Vector3, light := false, tone := Color(0, 0, 0, 0)) -> Node3D:
	var color := glow_tone(tone) if tone.a > 0.0 else piece_color([owner])
	if plus < 10:
		# The light past the feathers from +7 on; the rest of the flair starts at +10.
		if plus >= GLOW_FROM:
			_glow_wings(owner, plus, color, light)
		return null
	if WING_STYLE > 0:
		return _wing_aura(owner, plus, spot, light, color)
	var holder := Node3D.new()
	holder.name = "WingFlair"
	holder.position = spot
	owner.add_child(holder)
	# The feathers themselves shine in the step's colour, brighter each step.
	var shine := _glow_material(color, 0.24 + 0.05 * float(plus - 10))
	for m in MeshKit.collect_meshes(owner):
		if not is_glow_card(m):
			m.material_overlay = shine
	var pulse := holder.create_tween().set_loops()
	pulse.tween_property(shine, "albedo_color:a", shine.albedo_color.a * 1.6, 0.9).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(shine, "albedo_color:a", shine.albedo_color.a * 0.7, 0.9).set_trans(Tween.TRANS_SINE)
	var glow := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(3.0, 1.9)
	var mat := _glow_material(color, 0.3 + 0.06 * float(plus - 10))
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_texture = VfxKit.soft_dot()
	quad.material = mat
	glow.mesh = quad
	glow.position = Vector3(0, 0.15, -0.45)
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(glow)
	var breathe := glow.create_tween().set_loops()
	breathe.tween_property(glow, "scale", Vector3.ONE * 1.12, 1.3).set_trans(Tween.TRANS_SINE)
	breathe.tween_property(glow, "scale", Vector3.ONE * 0.92, 1.3).set_trans(Tween.TRANS_SINE)
	if GameSettings.quality > 0 and not light and MemoryGuard.pressure < 2:
		var drift := _sparkles(holder, Vector3(0, 0.3, -0.45), color.lightened(0.35), 10 + 3 * (plus - 10), 1.0, 0.16, 0.25, 2.2)
		drift.name = "WingFeathers"
		drift.spread = 60.0
		if plus >= 15:
			var ramp := Gradient.new()
			ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
			ramp.colors = PackedColorArray([Color.from_hsv(0.0, 0.6, 1.0, 0.9), Color.from_hsv(0.16, 0.6, 1.0, 0.9),
				Color.from_hsv(0.45, 0.6, 1.0, 0.8), Color.from_hsv(0.65, 0.6, 1.0, 0.6), Color.from_hsv(0.82, 0.6, 1.0, 0.0)])
			drift.color_ramp = ramp
	return holder


## The two new wing looks (WING_STYLE 1, 2), +10 .. +15, in the outfit's colour:
## the feathers keep the enhancement glow (glow_material) and one
## mesh behind them draws the rest with one pooled shader material (one draw, no
## particles, tweens or lights; level 0 .. 1 from +10 to +15):
##   1 A รัศมีเทวทูต (shaders/enhance_wing_halo.gdshader): a soft bloom shaped like the
##     spread wings, rays fanning out from the shoulder blades (+11), a great ring of light
##     (+12), twinkling stars (+13), a rune ring (+14), the rays in rainbow colours (+15),
##     and light feathers rocking down, more each step
##   2 B ปีกเพลิงหงส์ (shaders/enhance_wing_flame.gdshader): a bigger pair of crisp toon
##     flame wings behind the real ones, a burning outline at +10 filling in and growing
##     each step, the rim in a second colour (WING_FLAME_RIMS) from +13, embers flying up
## [param light] (the crowd) or memory pressure: no feathers, embers or stars.
const WING_AURA_SHADERS: Array[Shader] = [preload("res://shaders/enhance_wing_halo.gdshader"),
	preload("res://shaders/enhance_wing_flame.gdshader"), preload("res://shaders/enhance_wing_crystal.gdshader"),
	preload("res://shaders/enhance_wing_galaxy.gdshader"), preload("res://shaders/enhance_wing_thunder.gdshader")]
## Look B's flame rim at +10 .. +15 (deeper or a second colour from +13; +15 a phoenix's crimson).
const WING_FLAME_RIMS: Array[Color] = [Color("b3170a"), Color("5a1aa8"), Color("ff9a2a"), Color("ff5ad8"), Color("1a9cff"), Color("ff3a1a")]
## Where the aura's mesh sits from the wings' attachment (the shoulder blades), metres.
const WING_AURA_AT := Vector3(0, 0.12, -0.3)


## Where [param node] sits in [param root]'s space.
static func _within(root: Node, node: Node) -> Transform3D:
	var at := Transform3D.IDENTITY
	while node != null and node != root:
		if node is Node3D:
			at = (node as Node3D).transform * at
		node = node.get_parent()
	return at


## The feathers' own glow, and the light standing out past the big ones (a clasp, a gem or the
## cape under the wings would only cost a draw).
static func _glow_wings(owner: Node3D, plus: int, color: Color, light: bool) -> void:
	var sizes := {}
	var most := 0.0
	for m in MeshKit.collect_meshes(owner):
		if not is_glow_card(m):
			var at := _within(owner, m)
			sizes[m] = [(at * m.get_aabb()).size.length(), at.affine_inverse().origin]
			most = maxf(most, sizes[m][0])
	for m: MeshInstance3D in sizes:
		var past: Material = hull(color, plus, light, sizes[m][1], true) if sizes[m][0] >= most * 0.6 else null
		m.material_overlay = wing_glow_material(color, plus, is_painted(m), past)


static func _wing_aura(owner: Node3D, plus: int, spot: Vector3, light: bool, color: Color) -> Node3D:
	var step := clampi(plus, 10, 15) - 10
	var holder := Node3D.new()
	holder.name = "WingFlair"
	holder.position = spot
	owner.add_child(holder)
	_glow_wings(owner, plus, color, light)
	if WING_STYLE == WING_SPARK_STYLE:
		_wing_sparks(owner, holder, plus, color, light)
		return holder
	var style := clampi(WING_STYLE, 1, WING_AURA_SHADERS.size())
	var rich := not light and GameSettings.quality > 0 and MemoryGuard.pressure < 2
	var params := {"color": _quant(color), "level": float(step) / 5.0, "rich": 1.0 if rich else 0.0}
	if style == 2 or style == 5:
		params["color_b"] = _quant(WING_FLAME_RIMS[step])
	var mi := _fx_mesh(holder, "WingAura", _wing_aura_mesh(style), _shared(WING_AURA_SHADERS[style - 1], params))
	# In the hero's metres whatever scale the wings' bone sits under (the chibi's model is 2.45x).
	var inner := 1.0 / maxf(_model_scale(owner), 0.01)
	mi.scale = Vector3.ONE * inner
	mi.position = WING_AURA_AT * inner
	return holder

const WING_VEIN_SHADER := preload("res://shaders/enhance_wing_vein.gdshader")
const CAPE_VEIN_SHADER := preload("res://shaders/enhance_cape_vein.gdshader")

const WING_EDGE := 0.1
const WING_SHEEN := 0.75

const WING_VEINS := 10

const WING_VEIN_PRIORITY := 3

const WING_VEIN_NODE := "WingVeins"

const WING_GLOW_SIZE := Vector2(1.42, 1.38)
const WING_GLOW_MOST := Vector2(3.0, 1.9)
const WING_GLOW_UP := 0.225

const WING_GLOW_PALE := 0.6

const WING_REACH := 1.38
const WING_FINEST := 0.5

const WING_PALE := Vector2(0.42, 0.68)

const WING_SET_OUT: Array[float] = [0.12, 0.3, 0.2, 0.36]

const CAPE_VEINS := 5

const WING_WAYS := "vein_ways"

const WING_WAYS_ON := "vein_ways_on"

const WING_FRAME := "vein_frame"


static func _wing_sparks(owner: Node3D, holder: Node3D, plus: int, color: Color, light: bool) -> void:
	var k := clampi(plus, 10, 15) - 10
	var rich := not light and GameSettings.quality > 0 and MemoryGuard.pressure < 2
	var veins: int = [5, 6, 7, 8, 9, 10][k] if rich else 5
	var own := cloth_color([owner])
	var sparks := sparks_on(color, own if own.a > 0.0 else piece_color([owner]))
	var tone := sparks[0]
	var other := sparks[1 if k >= 3 else 0]
	var look := {"color_a": tone, "color_b": other, "color_hem": _quant(Color.from_hsv(tone.h - (0.04 if tone.h > 0.08 and tone.h < 0.2 else 0.0), maxf(tone.s, 0.85), 0.4)), "density": float(veins) / float(WING_VEINS),
		"rate": [0.4, 0.42, 0.46, 0.5, 0.56, 0.6][k], "waves": 2.0 if k >= 5 and rich else 1.0, "sweep": 0.3,
		"rest": [0.16, 0.18, 0.2, 0.22, 0.24, 0.28][k], "energy": [1.3, 1.4, 1.55, 1.7, 1.9, 2.2][k],
		"width": [0.02, 0.023, 0.026, 0.029, 0.032, 0.036][k], "amp": [0.03, 0.035, 0.04, 0.045, 0.05, 0.055][k],
		"segs": float(BODY_SEGS), "glint": 1.0 if k >= 5 and rich else 0.0}
	var pair := owner.find_child("Wings_*", true, false) as Node3D
	if pair == null:
		pair = owner
	var box := AABB()
	var veined := false
	var parts := _wing_parts(pair)
	var reach := 0.0
	for part in parts:
		if not part.has("cape"):
			reach = maxf(reach, maxf(part.box.size.y, part.box.end.x if float(part.side) != 0.0 else part.box.size.x * 0.5))
	var pale := 0.0
	var count := 0
	for part in parts:
		var size := _number(part.mesh.material_override, "cape_length") if part.has("cape") else reach
		var fit := clampf(size / WING_REACH, WING_FINEST, 1.0)
		var mine := look.duplicate()
		mine["width"] = snappedf(float(look.width) * fit, 0.001)
		mine["amp"] = snappedf(float(look.amp) * fit, 0.005)
		mine["hem"] = snappedf(smoothstep(WING_PALE.x, WING_PALE.y, _wing_pale(part)), 0.25)
		var made := _cape_veins(part, mine) if part.has("cape") else _blade_veins(part, mine)
		if made != null:
			box = part.span if not veined else box.merge(part.span)
			veined = true
			pale += float(mine.hem)
			count += 1
	if not veined or k < 3 or not rich:
		return
	var glow := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = (Vector2(box.size.x, box.size.y) * WING_GLOW_SIZE).min(WING_GLOW_MOST)
	var soft := _glow_material(color, [0.2, 0.26, 0.36][k - 3] * (1.0 - WING_GLOW_PALE * pale / float(count)))
	soft.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	soft.albedo_texture = VfxKit.soft_dot()
	quad.material = soft
	glow.mesh = quad
	glow.name = "WingGlow"
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.set_meta("enhance_fx", true)
	holder.add_child(glow)
	var fit := _to_ancestor(pair, owner)
	var at := box.get_center()
	glow.transform = Transform3D(fit.basis, fit * Vector3(at.x, box.position.y + box.size.y * WING_GLOW_UP, at.z) - holder.position)
	var full := glow.scale
	var breathe := glow.create_tween().set_loops()
	breathe.tween_property(glow, "scale", full * 1.12, 1.3).set_trans(Tween.TRANS_SINE)
	breathe.tween_property(glow, "scale", full * 0.92, 1.3).set_trans(Tween.TRANS_SINE)


static func _to_ancestor(node: Node3D, above: Node) -> Transform3D:
	var t := Transform3D()
	var n: Node = node
	while n != above and n is Node3D:
		t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


static func _wing_parts(pair: Node3D) -> Array:
	var parts := []
	var loose := []
	for m in MeshKit.collect_meshes(pair):
		if not m.mesh is ArrayMesh or m.has_meta("enhance_fx"):
			continue
		var frame: Transform3D = m.get_meta(WING_FRAME) if m.has_meta(WING_FRAME) else _to_ancestor(m, pair)
		var cloth := m.material_override as ShaderMaterial
		if cloth != null and cloth.shader == CapeArt.SHADER:
			if _number(cloth, "kind") < 0.5 and _number(cloth, "ribbon") < 0.5:
				parts.append({"mesh": m, "cape": true, "span": frame * m.mesh.get_aabb()})
			continue
		if m.material_override != null and _is_glow_material(m.material_override):
			continue
		var surfaces := PackedInt32Array()
		for i in m.mesh.get_surface_count():
			if not _is_glow_material(m.get_active_material(i)):
				surfaces.append(i)
		if surfaces.is_empty():
			continue
		var box := frame * m.mesh.get_aabb()
		var part := {"mesh": m, "frame": frame, "box": box, "span": box, "surfaces": surfaces, "side": 0.0, "veins": WING_VEINS}
		if m.skin != null and m.get_node_or_null(m.skeleton) is Skeleton3D:
			parts.append(part)
		else:
			loose.append(part)
	var most := 0.0
	for part in loose:
		var box: AABB = part.box
		if absf(box.get_center().x) > box.size.x * 0.3:
			part.side = signf(box.get_center().x)
			most = maxf(most, box.size.x * box.size.y)
	for side in [1.0, -1.0]:
		var own := []
		var total := 0.0
		for part in loose:
			var area: float = part.box.size.x * part.box.size.y
			if part.side == side and area >= most * 0.25:
				own.append(part)
				total += area
		var left := WING_VEINS
		for i in own.size():
			var part: Dictionary = own[i]
			var share := left if i == own.size() - 1 else clampi(roundi(float(WING_VEINS) * part.box.size.x * part.box.size.y / total), 2, left - 2 * (own.size() - 1 - i))
			left -= share
			part.veins = share
			if side < 0.0:
				var flip := Transform3D(Basis.FLIP_X, Vector3.ZERO)
				part.frame = flip * part.frame
				part.box = flip * part.box
			parts.append(part)
	return parts


static func _wing_pale(part: Dictionary) -> float:
	var m: MeshInstance3D = part.mesh
	if part.has("cape"):
		var cloth: Variant = (m.material_override as ShaderMaterial).get_shader_parameter("outer_color")
		return _pale_of(cloth) if cloth is Color else 0.0
	var sum := 0.0
	var total := 0.0
	for i: int in part.surfaces:
		var measured := _surface_pale(m, i)
		sum += measured.x * measured.y
		total += measured.y
	return sum / total if total > 0.0 else 0.0


static func _pale_of(c: Color) -> float:
	return c.get_luminance() * (1.0 - 0.5 * c.s)

static var _pale_cache := {}


static func _surface_pale(m: MeshInstance3D, i: int) -> Vector2:
	var mat := m.get_active_material(i)
	var tint := Color.WHITE
	var painted := false
	if mat is BaseMaterial3D:
		tint = (mat as BaseMaterial3D).albedo_color
		painted = (mat as BaseMaterial3D).vertex_color_use_as_albedo
	elif mat is ShaderMaterial:
		painted = true
		for param in ["membrane", "gold", "outfit_color", "albedo", "albedo_color", "color", "base_color", "tint", "body"]:
			var v: Variant = (mat as ShaderMaterial).get_shader_parameter(param)
			if v is Color:
				tint = v
				painted = false
				break
	var key := "%d:%d" % [m.mesh.get_instance_id(), i]
	if not _pale_cache.has(key):
		var arrays := MeshArrays.of(m.mesh, i)
		var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var area := 0.0
		var pale := 0.0
		var count := index.size() if not index.is_empty() else pos.size()
		for t in range(0, count - 2, 3):
			var a := index[t] if not index.is_empty() else t
			var b := index[t + 1] if not index.is_empty() else t + 1
			var c := index[t + 2] if not index.is_empty() else t + 2
			var size := (pos[b] - pos[a]).cross(pos[c] - pos[a]).length()
			area += size
			if not colors.is_empty():
				pale += size * _pale_of((colors[a] + colors[b] + colors[c]) / 3.0)
		if _pale_cache.size() > 512:
			_pale_cache.clear()
		_pale_cache[key] = Vector2(area, pale / area if area > 0.0 and not colors.is_empty() else -1.0)
	var kept: Vector2 = _pale_cache[key]
	if painted and kept.y >= 0.0:
		return Vector2(kept.y * _pale_of(tint), kept.x)
	return Vector2(_pale_of(tint), 0.0 if painted and mat is ShaderMaterial else kept.x)


static func _number(mat: ShaderMaterial, param: String, fallback := 0.0) -> float:
	var v: Variant = mat.get_shader_parameter(param)
	return float(v) if v != null else fallback


static func _wing_sways() -> Dictionary:
	return {DragonWingArt.SHADER: {"sway_z": Vector4(0.16, 1.5, 2.6, 0.0), "sway_y": Vector4(0.04, 1.1, 0.0, 1.0), "sway_phase": 0.0, "by": "motion"},
		LegendWingArt.SHADER: {"sway_z": Vector4(0.08, 2.1, 3.0, 0.0), "sway_y": Vector4(0.03, 1.5, 0.0, 0.0), "sway_phase": TAU, "by": "ripple"}}


static func _blade_veins(part: Dictionary, look: Dictionary) -> MeshInstance3D:
	var src: MeshInstance3D = part.mesh
	var cloth := src.get_active_material(int(part.surfaces[0])) as ShaderMaterial
	var sway: Dictionary = _wing_sways().get(cloth.shader, {}) if cloth != null else {}
	var mesh := _wing_vein_mesh(part, not sway.is_empty())
	if mesh == null:
		return null
	var params := look.duplicate()
	if not sway.is_empty():
		var by := _number(cloth, String(sway.by), 1.0)
		if by > 0.0:
			params["sway_z"] = (sway.sway_z as Vector4) * Vector4(by, 1, 1, 1)
			params["sway_y"] = (sway.sway_y as Vector4) * Vector4(by, 1, 1, 1)
			params["sway_phase"] = sway.sway_phase
	var mat := _shared(WING_VEIN_SHADER, params)
	mat.render_priority = WING_VEIN_PRIORITY
	var mi := _fx_mesh(src, WING_VEIN_NODE, mesh, mat)
	mi.extra_cull_margin = 0.4
	if src.skin != null and mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_BONES:
		mi.skin = src.skin
		var path := String(src.skeleton)
		mi.skeleton = NodePath(path if path.begins_with("/") else "../" + path)
	return mi

const CAPE_SHAPE: Array[String] = ["kind", "top_y", "back_z", "behind", "top_width", "hem_width", "cape_length", "hem_curve", "wrap",
	"fold_depth", "folds", "phase", "stiff"]


static func _cape_veins(part: Dictionary, look: Dictionary) -> MeshInstance3D:
	var layer: MeshInstance3D = part.mesh
	var cloth := layer.material_override as ShaderMaterial
	var cape: Node = layer.get_parent()
	while cape != null and not cape is CapeArt:
		cape = cape.get_parent()
	if cape == null:
		return null
	var mat := ShaderMaterial.new()
	mat.shader = CAPE_VEIN_SHADER
	mat.render_priority = WING_VEIN_PRIORITY
	for p in look:
		mat.set_shader_parameter(p, look[p])
	for p in CAPE_SHAPE:
		var v: Variant = cloth.get_shader_parameter(p)
		if v != null:
			mat.set_shader_parameter(p, v)
	(cape as CapeArt).follow(mat)
	var mi := _fx_mesh(layer, WING_VEIN_NODE, _cape_vein_mesh(_number(cloth, "feather_len") > 0.0), mat)
	mi.custom_aabb = layer.custom_aabb
	return mi


static func _cape_vein_mesh(feathers: bool) -> ArrayMesh:
	var key := "cape_veins_%s" % feathers
	if _vein_meshes.has(key):
		return _vein_meshes[key]
	var segs := BODY_SEGS
	var order: Array[int] = [3, 0, 2, 1, 4]
	var strips := []
	for f in CAPE_VEINS:
		var u := (float(2 + f * 2) + 0.5) / 13.0 if feathers else 0.1 + 0.8 * (float(f) + 0.5) / float(CAPE_VEINS)
		var root := Vector2(0.5 + (u - 0.5) * 0.8, 0.12 if f % 2 == 0 else 0.22)
		var knee := Vector2(u, 0.76 if feathers else 0.92)
		var tip := Vector2(u, 0.955 if feathers else 0.92)
		var line := PackedVector2Array([root, knee, tip]) if feathers else PackedVector2Array([root, tip])
		var path := PackedVector3Array()
		for p in _resample(line, segs + 1):
			path.append(Vector3(p.x, p.y, 0.0))
		strips.append({"path": path, "seed": (float(f) * 2.0 + 1.0) / 64.0, "place": absf(u - 0.5) * 2.0, "tier": (float(order[f]) + 0.5) / float(CAPE_VEINS)})
	var mesh := _vein_strip_mesh(strips, segs, false)
	_keep_vein_mesh(key, mesh)
	return mesh

static var _vein_meshes := {}
const VEIN_MESH_LIMIT := 64


static func _keep_vein_mesh(key: String, mesh: ArrayMesh) -> void:
	if _vein_meshes.size() >= VEIN_MESH_LIMIT:
		_vein_meshes.erase(_vein_meshes.keys()[0])
	_vein_meshes[key] = mesh


static func _spread(f: int, n: int) -> int:
	for step: int in [7, 3, 5, 2]:
		var a: int = step
		var b := n
		while b != 0:
			var r: int = a % b
			a = b
			b = r
		if a == 1 and step < n:
			return (f * step) % n
	return f


static func _resample(line: PackedVector2Array, count: int) -> PackedVector2Array:
	var total := 0.0
	for i in line.size() - 1:
		total += line[i].distance_to(line[i + 1])
	var out := PackedVector2Array()
	var seg := 0
	var before := 0.0
	for k in count:
		var want := total * float(k) / float(count - 1)
		while seg < line.size() - 2 and before + line[seg].distance_to(line[seg + 1]) < want:
			before += line[seg].distance_to(line[seg + 1])
			seg += 1
		var length := line[seg].distance_to(line[seg + 1])
		out.append(line[seg].lerp(line[seg + 1], clampf((want - before) / length, 0.0, 1.0) if length > 0.0 else 0.0))
	return out


static func _vein_strip_mesh(strips: Array, segs: int, skinned: bool) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var uv2s := PackedVector2Array()
	var colors := PackedColorArray()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var faces := PackedFloat32Array()
	var index := PackedInt32Array()
	for st in strips:
		var path: PackedVector3Array = st.path
		var last := path.size() - 1
		var length := 0.0
		for k in last:
			length += path[k].distance_to(path[k + 1])
		var along: PackedFloat32Array = st.get("t", PackedFloat32Array())
		var out: PackedFloat32Array = st.get("out", PackedFloat32Array())
		var first := verts.size()
		for k in last + 1:
			var dir := (path[mini(k + 1, last)] - path[maxi(k - 1, 0)]).normalized()
			for side in 2:
				verts.append(path[k])
				normals.append(dir)
				uvs.append(Vector2(side, along[k] if not along.is_empty() else float(k) / float(last)))
				uv2s.append(Vector2(length / float(last) * float(segs), out[k] if not out.is_empty() else 0.0))
				colors.append(Color(st.seed, st.place, st.get("phase", 0.0), st.tier))
				if st.has("face"):
					faces.append_array([st.face.x, st.face.y, st.face.z, 1.0])
				if skinned:
					bones.append_array((st.bones as PackedInt32Array).slice(k * 4, k * 4 + 4))
					weights.append_array((st.weights as PackedFloat32Array).slice(k * 4, k * 4 + 4))
		for k in last:
			var a := first + k * 2
			index.append_array([a, a + 1, a + 2, a + 1, a + 3, a + 2])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	arrays[Mesh.ARRAY_COLOR] = colors
	if not faces.is_empty():
		arrays[Mesh.ARRAY_TANGENT] = faces
	if skinned:
		arrays[Mesh.ARRAY_BONES] = bones
		arrays[Mesh.ARRAY_WEIGHTS] = weights
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

const WING_MAP := 56

const WING_AIR := 8.0

const WING_LEAP := 0.05

const WING_LINE := 92

const WING_CLIFF := 2.5


static func _wing_vein_mesh(part: Dictionary, swayed: bool) -> ArrayMesh:
	var src: Mesh = part.mesh.mesh
	var box: AABB = part.box
	var frame: Transform3D = part.frame
	var count := 0
	for i in part.surfaces:
		count += src.surface_get_array_len(i)
	var q := func(v: Vector3) -> String: return "%d,%d,%d" % [roundi(v.x * 200.0), roundi(v.y * 200.0), roundi(v.z * 200.0)]
	var key := "%s|%d|%d|%s|%s|%s|%s|%s|%d" % [src.resource_path, src.get_surface_count(), count, q.call(box.position), q.call(box.size),
		q.call(frame.basis.x), q.call(frame.basis.y), q.call(frame.origin), int(part.veins)]
	if _vein_meshes.has(key):
		return _vein_meshes[key]
	var map := _wing_map(part, swayed)
	var segs := BODY_SEGS
	var lift := box.size.y * 0.006
	var back := frame.affine_inverse()
	var skinned: bool = map.skinned
	var owned: PackedByteArray = map.wing
	var strips := []
	var veins := 0
	for wing in map.wings:
		var twin: PackedInt32Array = wing.twin
		for vein in _wing_lines(map, wing, part):
			var line: PackedVector2Array = vein.line
			var last := line.size() - 1
			var step := line[0].distance_to(line[last]) / float(last)
			for i in last:
				step = maxf(step, line[i].distance_to(line[i + 1]))
			var hole := int(float(map.cell) * 1.2 / step)
			var on := PackedByteArray()
			for p in line:
				on.append(1 if _wing_on(map, p) else 0)
			var own: PackedFloat32Array = vein.get("deep", PackedFloat32Array())
			var runs := PackedInt32Array()
			var from := -1
			var air := 0
			if not own.is_empty():
				runs = PackedInt32Array([0, last])
			for i in (last + 2 if own.is_empty() else 0):
				if i <= last and on[i] == 1:
					if from < 0:
						from = i
					air = 0
					continue
				air += 1
				if from >= 0 and (i > last or air > hole):
					var to := i - air
					if float(to - from) * step >= float(map.cell) * 2.0:
						runs.append(from)
						runs.append(to)
					from = -1
			veins += 1
			for face: float in [1.0, -1.0]:
				var tag := (float(veins * 2 + (1 if face > 0.0 else 0)) * 2.0 + 1.0) / 256.0
				var level: PackedFloat32Array = map.front if face > 0.0 else map.back
				var pieces := PackedInt32Array()
				if not own.is_empty():
					pieces = runs
				for r in (runs.size() / 2 if own.is_empty() else 0):
					var start := runs[r * 2]
					var before := NAN
					for i in range(start, runs[r * 2 + 1] + 2):
						var c := _wing_cell(map, line[mini(i, last)])
						var here := level[c] if owned[c] != 0 else before
						if i > runs[r * 2 + 1] or absf(here - before) > float(map.cell) * WING_CLIFF:
							if float(i - 1 - start) * step >= float(map.cell) * 2.0:
								pieces.append(start)
								pieces.append(i - 1)
							start = i
						before = here
				for r in pieces.size() / 2:
					var first := pieces[r * 2]
					var points := clampi(roundi(float(segs * (pieces[r * 2 + 1] - first)) / float(last)) + 1, 3, segs + 1)
					var spots := PackedVector2Array()
					var along := PackedFloat32Array()
					var depth := PackedFloat32Array()
					var under := PackedInt32Array()
					for k in points:
						var f := float(first) + float(pieces[r * 2 + 1] - first) * float(k) / float(points - 1)
						var spot := line[int(f)].lerp(line[mini(int(f) + 1, last)], f - floor(f))
						var cell := _wing_cell_near(map, spot)
						spots.append(spot)
						along.append(f / float(last))
						under.append(cell)
						if not own.is_empty():
							depth.append(lerpf(own[int(f)], own[mini(int(f) + 1, last)], f - floor(f)))
						else:
							depth.append(_wing_depth(map, cell, spot, face) if cell >= 0 else NAN)
					var known := under.find(under[0]) if under[0] >= 0 else -1
					for k in points:
						if under[k] >= 0 and known < 0:
							known = k
					if known < 0:
						continue
					for k in points:
						if under[k] < 0:
							var near := k - 1 if k > 0 else known
							under[k] = under[near]
							if own.is_empty():
								depth[k] = depth[near]
					for pass_no in 2:
						var prev := depth.duplicate()
						for k in range(1, points - 1):
							depth[k] = (prev[k - 1] + prev[k] * 2.0 + prev[k + 1]) * 0.25
					var path := PackedVector3Array()
					var across := PackedVector3Array()
					var strip := {"seed": tag, "place": vein.place, "tier": vein.tier, "t": along,
						"face": (frame.basis.transposed() * Vector3(0, 0, face)).normalized()}
					var bones := PackedInt32Array()
					var weights := PackedFloat32Array()
					var out := PackedFloat32Array()
					for k in points:
						path.append(back * Vector3(spots[k].x, spots[k].y, depth[k] + lift * face))
						across.append(back * Vector3(2.0 * float(wing.mid) - spots[k].x, spots[k].y, depth[k] + lift * face))
						var held := _wing_hold(map, under[k], spots[k], face)
						if skinned:
							bones.append_array(held.bones)
							weights.append_array(held.weights)
						if swayed:
							out.append(held.out)
							strip["phase"] = held.phase
					strip["path"] = path
					if skinned:
						strip["bones"] = bones
						strip["weights"] = weights
					if swayed:
						strip["out"] = out
					strips.append(strip)
					if not twin.is_empty():
						var other := strip.duplicate()
						var pulled := PackedInt32Array()
						for b in bones:
							pulled.append(twin[b] if b < twin.size() else b)
						other["path"] = across
						other["bones"] = pulled
						other["seed"] = tag + 1.0 / 256.0
						strips.append(other)
	if strips.is_empty():
		return null
	var mesh := _vein_strip_mesh(strips, segs, skinned)
	if not skinned:
		var bounds := AABB(strips[0].path[0], Vector3.ZERO)
		for st in strips:
			for p in st.path:
				bounds = bounds.expand(p)
		mesh.custom_aabb = bounds.grow(0.2 if swayed else 0.02)
	_keep_vein_mesh(key, mesh)
	return mesh


static func _wing_map(part: Dictionary, swayed: bool) -> Dictionary:
	var src: MeshInstance3D = part.mesh
	var mesh := src.mesh
	var frame: Transform3D = part.frame
	var box: AABB = part.box
	var one := float(part.side) != 0.0
	var mid := 0.0 if one else box.get_center().x
	var cell := maxf(maxf(box.end.x if one else box.size.x * 0.5, box.size.y) / float(WING_MAP), 0.0001)
	var inv := 1.0 / cell
	var ox := box.position.x - cell
	var oy := box.position.y - cell
	var wide := int(box.size.x * inv) + 4
	var high := int(box.size.y * inv) + 4
	var wing := PackedByteArray()
	wing.resize(wide * high)
	var front := PackedFloat32Array()
	front.resize(wide * high)
	var back := PackedFloat32Array()
	back.resize(wide * high)
	var front_by := PackedInt32Array()
	front_by.resize(wide * high)
	var back_by := PackedInt32Array()
	back_by.resize(wide * high)
	var cells := [PackedInt32Array(), PackedInt32Array()]
	var skeleton := src.get_node_or_null(src.skeleton) as Skeleton3D if src.skin != null and not one else null
	var of_bone := PackedByteArray()
	var twin := PackedInt32Array()
	if skeleton != null:
		var names := PackedStringArray()
		for b in src.skin.get_bind_count():
			var bone_name := String(src.skin.get_bind_name(b))
			if bone_name == "" and src.skin.get_bind_bone(b) >= 0:
				bone_name = skeleton.get_bone_name(src.skin.get_bind_bone(b))
			names.append(bone_name)
			of_bone.append(1 if bone_name.begins_with("Wing_L") else (2 if bone_name.begins_with("Wing_R") else 0))
		for b in names.size():
			var other := names.find(names[b].replace("Wing_L", "Wing_?").replace("Wing_R", "Wing_L").replace("Wing_?", "Wing_R"))
			twin.append(other if other >= 0 else b)
		if not of_bone.has(1) or not of_bone.has(2):
			of_bone.clear()
	var surfaces := []
	var first := 0
	var first_tri := 0
	for s in part.surfaces:
		var arr := mesh.surface_get_arrays(s)
		var pos: PackedVector3Array = frame * (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var n := pos.size()
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES] if arr[Mesh.ARRAY_BONES] != null else PackedInt32Array()
		var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS] if arr[Mesh.ARRAY_WEIGHTS] != null else PackedFloat32Array()
		var per := bones.size() / n if n > 0 and skeleton != null else 0
		var index: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var by_bone := per >= 4 and not of_bone.is_empty()
		var at_cell := PackedInt32Array()
		at_cell.resize(n)
		for i in n:
			var p := pos[i]
			var code := 1
			if by_bone:
				var o := i * per
				var top := bones[o]
				var most := weights[o]
				if most < 0.5:
					if weights[o + 1] > most:
						most = weights[o + 1]
						top = bones[o + 1]
					if weights[o + 2] > most:
						most = weights[o + 2]
						top = bones[o + 2]
					if weights[o + 3] > most:
						top = bones[o + 3]
				code = of_bone[top] if top < of_bone.size() else 0
				if code == 0:
					at_cell[i] = -1
					continue
			elif not one and p.x < mid:
				code = 2
			var c := int((p.y - oy) * inv) * wide + int((p.x - ox) * inv)
			at_cell[i] = c
			if wing[c] == 0:
				wing[c] = code
				front[c] = p.z
				back[c] = p.z
				front_by[c] = first + i + 1
				back_by[c] = first + i + 1
				cells[code - 1].append(c)
			elif p.z > front[c]:
				front[c] = p.z
				front_by[c] = first + i + 1
			elif p.z < back[c]:
				back[c] = p.z
				back_by[c] = first + i + 1
		var tris := (index.size() if not index.is_empty() else n) / 3
		surfaces.append({"pos": pos, "index": index, "bones": bones, "weights": weights, "per": per, "at_cell": at_cell, "tris": tris,
			"uv2": arr[Mesh.ARRAY_TEX_UV2] if swayed and arr[Mesh.ARRAY_TEX_UV2] != null else PackedVector2Array(), "first": first, "first_tri": first_tri})
		first += n
		first_tri += tris
	var twinned := false
	var ones: PackedInt32Array = cells[0]
	var twos: PackedInt32Array = cells[1]
	if not one and not of_bone.is_empty() and ones.size() >= 12 and absi(ones.size() - twos.size()) * 20 <= ones.size():
		var met := 0
		for c in twos:
			var mirrored := (c / wide) * wide + int((2.0 * mid - (ox + (float(c % wide) + 0.5) * cell) - ox) * inv)
			if wing[mirrored] == 1 or wing[mirrored - 1] == 1 or wing[mirrored + 1] == 1:
				met += 1
		twinned = met * 100 >= twos.size() * 96
	for s in surfaces:
		var pos: PackedVector3Array = s.pos
		var index: PackedInt32Array = s.index
		var at_cell: PackedInt32Array = s.at_cell
		var listed := not index.is_empty()
		var base: int = s.first_tri
		for t in int(s.tris):
			var ia := index[t * 3] if listed else t * 3
			var ib := index[t * 3 + 1] if listed else t * 3 + 1
			var ic := index[t * 3 + 2] if listed else t * 3 + 2
			var ca := at_cell[ia]
			var cb := at_cell[ib]
			var cc := at_cell[ic]
			if ca == cb and cb == cc:
				continue
			if ca < 0 or cb < 0 or cc < 0:
				continue
			var code := wing[ca]
			if twinned and code == 2:
				continue
			var x0 := mini(ca % wide, mini(cb % wide, cc % wide))
			var x1 := maxi(ca % wide, maxi(cb % wide, cc % wide))
			var y0 := mini(ca / wide, mini(cb / wide, cc / wide))
			var y1 := maxi(ca / wide, maxi(cb / wide, cc / wide))
			if x1 - x0 < 2 and y1 - y0 < 2:
				continue
			var pa := pos[ia]
			var pb := pos[ib]
			var pc := pos[ic]
			var by := -(base + t + 1)
			if x1 - x0 < 3 and y1 - y0 < 3:
				var middle := (pa + pb + pc) / 3.0
				_wing_mark(wing, front, back, front_by, back_by, cells, int((middle.y - oy) * inv) * wide + int((middle.x - ox) * inv), middle.z, by, code)
				continue
			if x1 - x0 < 3 or y1 - y0 < 3:
				for e3 in 3:
					var from := pa if e3 == 0 else (pb if e3 == 1 else pc)
					var to := pb if e3 == 0 else (pc if e3 == 1 else pa)
					var steps := int(maxf(absf(to.x - from.x), absf(to.y - from.y)) * inv) + 1
					for e in range(1, steps):
						var p := from.lerp(to, float(e) / float(steps))
						var c := int((p.y - oy) * inv) * wide + int((p.x - ox) * inv)
						if wing[c] == 0:
							wing[c] = code
							front[c] = p.z
							back[c] = p.z
							front_by[c] = by
							back_by[c] = by
							cells[code - 1].append(c)
						elif p.z > front[c]:
							front[c] = p.z
							front_by[c] = by
						elif p.z < back[c]:
							back[c] = p.z
							back_by[c] = by
			var det := (pb.y - pc.y) * (pa.x - pc.x) + (pc.x - pb.x) * (pa.y - pc.y)
			if absf(det) < 1.0e-12:
				continue
			var ka := (pb.y - pc.y) / det
			var kb := (pc.y - pa.y) / det
			var kc := -ka - kb
			var ma := (pc.x - pb.x) / det
			var mb := (pa.x - pc.x) / det
			var slope := ka * pa.z + kb * pb.z + kc * pc.z
			var left := minf(pa.x, minf(pb.x, pc.x))
			var right := maxf(pa.x, maxf(pb.x, pc.x))
			for cy in range(y0, y1 + 1):
				var py := oy + (float(cy) + 0.5) * cell - pc.y
				var ra := ma * py - ka * pc.x
				var rb := mb * py - kb * pc.x
				var rc := 1.0 - ra - rb
				var lo := left
				var hi := right
				if ka > 1.0e-9:
					lo = maxf(lo, -ra / ka)
				elif ka < -1.0e-9:
					hi = minf(hi, -ra / ka)
				elif ra < 0.0:
					continue
				if kb > 1.0e-9:
					lo = maxf(lo, -rb / kb)
				elif kb < -1.0e-9:
					hi = minf(hi, -rb / kb)
				elif rb < 0.0:
					continue
				if kc > 1.0e-9:
					lo = maxf(lo, -rc / kc)
				elif kc < -1.0e-9:
					hi = minf(hi, -rc / kc)
				elif rc < 0.0:
					continue
				if lo > hi:
					continue
				var level := ra * pa.z + rb * pb.z + rc * pc.z
				var c := cy * wide + int((lo - ox) * inv)
				var last := cy * wide + int((hi - ox) * inv)
				var px := ox + (float(c - cy * wide) + 0.5) * cell
				while c <= last:
					var z := level + slope * clampf(px, lo, hi)
					if wing[c] == 0:
						wing[c] = code
						front[c] = z
						back[c] = z
						front_by[c] = by
						back_by[c] = by
						cells[code - 1].append(c)
					elif z > front[c]:
						front[c] = z
						front_by[c] = by
					elif z < back[c]:
						back[c] = z
						back_by[c] = by
					c += 1
					px += cell
	var wings := []
	for code in [1, 2]:
		var own: PackedInt32Array = cells[code - 1]
		if own.size() < 12 or (twinned and code == 2):
			continue
		var sum := 0.0
		for c in own:
			sum += float(c % wide)
		wings.append({"code": code, "side": 1.0 if ox + (sum / float(own.size()) + 0.5) * cell >= mid else -1.0, "mid": mid, "twin": twin if twinned else PackedInt32Array()})
	return {"cell": cell, "at": Vector2(ox, oy), "wide": wide, "high": high, "wing": wing, "front": front, "back": back, "front_by": front_by,
		"back_by": back_by, "cells": cells, "wings": wings, "surfaces": surfaces, "skinned": skeleton != null, "box": box, "one": one}


static func _wing_mark(wing: PackedByteArray, front: PackedFloat32Array, back: PackedFloat32Array, front_by: PackedInt32Array,
		back_by: PackedInt32Array, cells: Array, c: int, z: float, by: int, code: int) -> void:
	if wing[c] == 0:
		wing[c] = code
		front[c] = z
		back[c] = z
		front_by[c] = by
		back_by[c] = by
		cells[code - 1].append(c)
	elif z > front[c]:
		front[c] = z
		front_by[c] = by
	elif z < back[c]:
		back[c] = z
		back_by[c] = by


static func _wing_spot(map: Dictionary, c: int) -> Vector2:
	return (map.at as Vector2) + Vector2(float(c % int(map.wide)) + 0.5, float(c / int(map.wide)) + 0.5) * float(map.cell)


static func _wing_cell(map: Dictionary, p: Vector2) -> int:
	var at: Vector2 = map.at
	var inv := 1.0 / float(map.cell)
	return int((p.y - at.y) * inv) * int(map.wide) + int((p.x - at.x) * inv)


static func _wing_cell_near(map: Dictionary, p: Vector2) -> int:
	var wing: PackedByteArray = map.wing
	var wide: int = map.wide
	var c := _wing_cell(map, p)
	if wing[c] != 0:
		return c
	var best := -1
	var best_d := INF
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			var n := c + dy * wide + dx
			if n >= 0 and n < wing.size() and wing[n] != 0:
				var d := _wing_spot(map, n).distance_squared_to(p)
				if d < best_d:
					best_d = d
					best = n
	return best


static func _wing_holder(map: Dictionary, c: int, face: float) -> Array:
	var by: int = (map.front_by as PackedInt32Array)[c] if face > 0.0 else (map.back_by as PackedInt32Array)[c]
	for s in map.surfaces:
		if by > 0:
			var v: int = by - 1 - int(s.first)
			if v < (s.pos as PackedVector3Array).size():
				return [s, v, v, v]
		else:
			var t: int = -by - 1 - int(s.first_tri)
			var index: PackedInt32Array = s.index
			var tris := (index.size() if not index.is_empty() else (s.pos as PackedVector3Array).size()) / 3
			if t < tris:
				if index.is_empty():
					return [s, t * 3, t * 3 + 1, t * 3 + 2]
				return [s, index[t * 3], index[t * 3 + 1], index[t * 3 + 2]]
	return []


static func _wing_shares(held: Array, p: Vector2) -> Vector3:
	if held[1] == held[2]:
		return Vector3(1, 0, 0)
	var pos: PackedVector3Array = held[0].pos
	var pa := pos[held[1]]
	var pb := pos[held[2]]
	var pc := pos[held[3]]
	var det := (pb.y - pc.y) * (pa.x - pc.x) + (pc.x - pb.x) * (pa.y - pc.y)
	if absf(det) < 1.0e-12:
		return Vector3(1, 0, 0)
	var la := clampf(((pb.y - pc.y) * (p.x - pc.x) + (pc.x - pb.x) * (p.y - pc.y)) / det, 0.0, 1.0)
	var lb := clampf(((pc.y - pa.y) * (p.x - pc.x) + (pa.x - pc.x) * (p.y - pc.y)) / det, 0.0, 1.0 - la)
	return Vector3(la, lb, 1.0 - la - lb)


static func _wing_on(map: Dictionary, p: Vector2) -> bool:
	var c := _wing_cell(map, p)
	if (map.wing as PackedByteArray)[c] == 0:
		return false
	var slack := float(map.cell) * 0.25
	for face: float in [1.0, -1.0]:
		var held := _wing_holder(map, c, face)
		if held.is_empty():
			return true
		var pos: PackedVector3Array = held[0].pos
		if held[1] == held[2]:
			if Vector2(pos[held[1]].x, pos[held[1]].y).distance_to(p) <= slack * 3.0:
				return true
			continue
		var pa := Vector2(pos[held[1]].x, pos[held[1]].y)
		var pb := Vector2(pos[held[2]].x, pos[held[2]].y)
		var pc := Vector2(pos[held[3]].x, pos[held[3]].y)
		var turn := signf((pb - pa).cross(pc - pa))
		if minf(turn * (pb - pa).normalized().cross(p - pa), minf(turn * (pc - pb).normalized().cross(p - pb), turn * (pa - pc).normalized().cross(p - pc))) >= -slack:
			return true
	return false


static func _wing_depth(map: Dictionary, c: int, p: Vector2, face: float) -> float:
	var held := _wing_holder(map, c, face)
	if held.is_empty() or held[1] == held[2]:
		return (map.front as PackedFloat32Array)[c] if face > 0.0 else (map.back as PackedFloat32Array)[c]
	var pos: PackedVector3Array = held[0].pos
	var share := _wing_shares(held, p)
	return share.x * pos[held[1]].z + share.y * pos[held[2]].z + share.z * pos[held[3]].z


static func _wing_hold(map: Dictionary, c: int, p: Vector2, face: float) -> Dictionary:
	var got := {"bones": PackedInt32Array([0, 0, 0, 0]), "weights": PackedFloat32Array([1, 0, 0, 0]), "out": 0.0, "phase": 0.0}
	var held := _wing_holder(map, c, face)
	if held.is_empty():
		return got
	var s: Dictionary = held[0]
	var share := _wing_shares(held, p)
	var uv2: PackedVector2Array = s.uv2
	if not uv2.is_empty():
		got.out = share.x * uv2[held[1]].y + share.y * uv2[held[2]].y + share.z * uv2[held[3]].y
		got.phase = fposmod(uv2[held[1]].x, 1.0)
	var per: int = s.per
	if per >= 4:
		var pull := {}
		for corner in 3:
			var part: float = share[corner]
			if part <= 0.0:
				continue
			var o: int = int(held[corner + 1]) * per
			for j in 4:
				var w: float = (s.weights as PackedFloat32Array)[o + j] * part
				if w > 0.0:
					var bone: int = (s.bones as PackedInt32Array)[o + j]
					pull[bone] = float(pull.get(bone, 0.0)) + w
		var order := pull.keys()
		order.sort_custom(func(a: int, b: int) -> bool: return pull[a] > pull[b])
		var total := 0.0
		for j in mini(4, order.size()):
			total += pull[order[j]]
		if total > 0.0:
			for j in 4:
				got.bones[j] = order[j] if j < order.size() else 0
				got.weights[j] = pull[order[j]] / total if j < order.size() else 0.0
	return got


static func _wing_lines(map: Dictionary, wing: Dictionary, part: Dictionary) -> Array:
	var node := part.mesh as Node
	var ways: Variant = node.get_meta(WING_WAYS) if node.has_meta(WING_WAYS) else null
	if not ways is Array or (ways as Array).is_empty():
		return _wing_fan(map, wing, int(part.veins))
	var on := node.has_meta(WING_WAYS_ON) and bool(node.get_meta(WING_WAYS_ON))
	var lines := []
	for way: PackedVector3Array in ways:
		var flat := PackedVector2Array()
		var gone := PackedFloat32Array()
		var deep := PackedFloat32Array()
		for i in way.size():
			var q: Vector3 = (part.frame as Transform3D) * way[i]
			gone.append(gone[-1] + Vector2(q.x, q.y).distance_to(flat[-1]) if i > 0 else 0.0)
			flat.append(Vector2(q.x, q.y))
			deep.append(q.z)
		var line := {"line": _resample(flat, WING_LINE)}
		if on:
			var depths := PackedFloat32Array()
			var seg := 0
			for k in WING_LINE:
				var want := gone[-1] * float(k) / float(WING_LINE - 1)
				while seg < gone.size() - 2 and gone[seg + 1] < want:
					seg += 1
				depths.append(lerpf(deep[seg], deep[seg + 1], clampf(inverse_lerp(gone[seg], gone[seg + 1], want), 0.0, 1.0) if gone[seg + 1] > gone[seg] else 0.0))
			line["deep"] = depths
		lines.append(line)
	for f in lines.size():
		lines[f]["place"] = (float(f) + 0.5) / float(lines.size())
		lines[f]["tier"] = (float(_spread(f, lines.size())) + 0.5) / float(lines.size())
	return lines


static func _wing_fan(map: Dictionary, wing: Dictionary, count: int) -> Array:
	var side: float = wing.side
	var mid: float = wing.mid
	var code: int = wing.code
	var box: AABB = map.box
	var wide: int = map.wide
	var owned: PackedByteArray = map.wing
	var span := box.end.x * 2.0 if map.one else box.size.x
	var own: PackedInt32Array = (map.cells as Array)[code - 1]
	var group := PackedInt32Array()
	group.resize(owned.size())
	var body := 0
	var most := 0
	var around: Array[int] = [-wide - 1, -wide, -wide + 1, -1, 1, wide - 1, wide, wide + 1]
	for start in own:
		if group[start] != 0:
			continue
		var todo := PackedInt32Array([start])
		group[start] = start + 1
		var size := 0
		while not todo.is_empty():
			var c := todo[todo.size() - 1]
			todo.remove_at(todo.size() - 1)
			size += 1
			for step in around:
				var n := c + step
				if n >= 0 and n < owned.size() and owned[n] == code and group[n] == 0:
					group[n] = start + 1
					todo.append(n)
		if size > most:
			most = size
			body = start + 1
	var guess := Vector2(mid + side * span * 0.08, box.position.y + box.size.y * 0.42)
	var root := guess
	var root_d := INF
	var rim := PackedVector2Array()
	for c in own:
		var p := _wing_spot(map, c)
		if (p.x - mid) * side <= span * 0.04:
			continue
		var d := p.distance_squared_to(guess)
		if d < root_d and group[c] == body:
			root_d = d
			root = p
		if owned[c - 1] == 0 or owned[c + 1] == 0 or owned[c - wide] == 0 or owned[c + wide] == 0:
			rim.append(p)
	if rim.is_empty():
		return []
	var tips := []
	var longest := 0.0
	for f in count:
		var place := (float(f) + 0.5) / float(count)
		var ang := deg_to_rad(lerpf(-40.0, 85.0, place))
		var dir := Vector2(side * cos(ang), sin(ang))
		var tip := root
		var score := -INF
		for p in rim:
			var rel := p - root
			var along := rel.dot(dir)
			var sc := along - 0.8 * absf(rel.cross(dir))
			if sc > score:
				score = sc
				tip = p
		tips.append([tip, place])
		longest = maxf(longest, tip.distance_to(root))
	var lines := []
	var cell: float = map.cell
	for entry in tips:
		var tip: Vector2 = entry[0]
		var taken := tip.distance_to(root) < longest * 0.25
		for line in lines:
			if (line.tip as Vector2).distance_to(tip) < cell * 2.5:
				taken = true
		if taken:
			continue
		var way := _wing_route(map, root, tip, WING_SET_OUT[lines.size() % WING_SET_OUT.size()])
		if not way.is_empty():
			lines.append({"tip": tip, "line": way, "place": entry[1]})
	for f in lines.size():
		lines[f]["tier"] = (float(_spread(f, lines.size())) + 0.5) / float(lines.size())
	return lines


static func _wing_air(map: Dictionary, a: Vector2, b: Vector2) -> float:
	var wing: PackedByteArray = map.wing
	var steps := maxi(1, int(ceil(a.distance_to(b) / float(map.cell) * 2.0)))
	var run := 0
	var worst := 0
	for i in steps + 1:
		if wing[_wing_cell(map, a.lerp(b, float(i) / float(steps)))] == 0:
			run += 1
			worst = maxi(worst, run)
		else:
			run = 0
	return float(worst) * 0.5


static func _wing_route(map: Dictionary, root: Vector2, tip: Vector2, set_out: float) -> PackedVector2Array:
	var way := PackedVector2Array([root, tip])
	var cell: float = map.cell
	var wide: int = map.wide
	var leap := maxf(1.0, WING_LEAP * maxf(float(map.box.size.y), float(map.box.size.x) * (1.0 if map.one else 0.5)) / cell)
	if _wing_air(map, root, tip) > leap:
		var star: AStarGrid2D = map.get("star")
		if star == null:
			star = AStarGrid2D.new()
			star.region = Rect2i(0, 0, wide, int(map.high))
			star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
			star.default_compute_heuristic = AStarGrid2D.HEURISTIC_EUCLIDEAN
			star.default_estimate_heuristic = AStarGrid2D.HEURISTIC_EUCLIDEAN
			star.update()
			star.fill_weight_scale_region(star.region, WING_AIR)
			for own in map.cells:
				for c in own:
					star.set_point_weight_scale(Vector2i(c % wide, c / wide), 1.0)
			map["star"] = star
		var from := _wing_cell(map, root)
		var to := _wing_cell(map, tip)
		var steps := star.get_id_path(Vector2i(from % wide, from / wide), Vector2i(to % wide, to / wide))
		if steps.size() < 2:
			return PackedVector2Array()
		var found := PackedVector2Array([root])
		for i in range(1, steps.size() - 1):
			found.append(_wing_spot(map, steps[i].y * wide + steps[i].x))
		found.append(tip)
		way = PackedVector2Array([root])
		var a := 0
		while a < found.size() - 1:
			var lo := a + 1
			var hi := found.size() - 1
			while lo < hi:
				var half := (lo + hi + 1) / 2
				if _wing_air(map, found[a], found[half]) <= 1.0:
					lo = half
				else:
					hi = half - 1
			way.append(found[lo])
			a = lo
		var wing: PackedByteArray = map.wing
		var run := 0
		var cut := PackedVector2Array([root])
		var whole := true
		for i in way.size() - 1:
			var steps_here := maxi(1, int(ceil(way[i].distance_to(way[i + 1]) / cell * 2.0)))
			var last := way[i]
			for e in range(1, steps_here + 1):
				var p := way[i].lerp(way[i + 1], float(e) / float(steps_here))
				if wing[_wing_cell(map, p)] == 0:
					run += 1
					if float(run) * 0.5 > leap:
						whole = false
						break
				else:
					run = 0
					last = p
			cut.append(last if not whole else way[i + 1])
			if not whole:
				break
		way = cut
	var length := 0.0
	for i in way.size() - 1:
		length += way[i].distance_to(way[i + 1])
	if length < root.distance_to(tip) * 0.4 or length < cell * 4.0:
		return PackedVector2Array()
	return _stretch(way, set_out, 0.97)


static func _stretch(way: PackedVector2Array, from: float, to: float) -> PackedVector2Array:
	var fine := _resample(way, 201)
	return _resample(fine.slice(int(from * 200.0), int(to * 200.0) + 1), WING_LINE)


## The scale of [param node] inside its HeroVisual (local transforms multiplied up to it,
## so it works before the hero is in the tree).
static func _model_scale(node: Node3D) -> float:
	var b := Basis()
	var n: Node = node
	while n is Node3D and not n is HeroVisual:
		b = (n as Node3D).transform.basis * b
		n = n.get_parent()
	return b.get_scale().y


## The card behind the pair (its centre in metres above the shoulder blades, its size) and
## 16 small cards the shader flies (feathers or embers); shared by every hero in the look.
static func _wing_aura_mesh(style: int) -> ArrayMesh:
	var key := "wing_aura_%d" % style
	if _meshes.has(key):
		return _meshes[key]
	var a := _parts()
	if style == 1:
		_part_card(a, Vector3(0, 0.45, 0), Vector2(5.4, 4.6), 0)
		for k in 16:
			_part_card(a, Vector3.ZERO, Vector2(0.14, 0.32), 1, (float(k) + 0.5) / 16.0, float(k) / 15.0)
	elif style == 2:
		_part_card(a, Vector3(0, 0.85, 0), Vector2(5.6, 4.0), 0)
		for k in 16:
			_part_card(a, Vector3.ZERO, Vector2(0.13, 0.13), 1, (float(k) + 0.5) / 16.0, float(k) / 15.0)
	else:
		_part_card(a, Vector3(0, 0.9, 0), Vector2(6.0, 4.4), 0)
		var mote := {3: Vector2(0.22, 0.22), 4: Vector2(0.2, 0.2), 5: Vector2(0.1, 0.1)}
		for k in 16:
			_part_card(a, Vector3.ZERO, mote.get(style, Vector2(0.15, 0.15)), 1, (float(k) + 0.5) / 16.0, float(k) / 15.0)
	var mesh := _parts_mesh(a, AABB(Vector3(-3.4, -2.6, -1.0), Vector3(6.8, 6.0, 2.0)))
	_meshes[key] = mesh
	return mesh
