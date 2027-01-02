class_name ChaturGearArt
extends RefCounted

const PLATINUM := Color("f3f1ea")
const NIGHT := Color("262a40")

const DEFENDER_TRIM := Color("7f93b8")
const PAGE := Color("fff4dc")
## The gunslinger's storm cloud, the cloth of his coat.
const STORM := Color("232f45")

const AURA_PIECES := 4

const HELD: Array[String] = ["sword", "spear", "bow", "staff", "wand", "lantern", "greatshield", "shield", "dagger", "scepter", "lute", "book", "tome", "wraps", "pistol", "crescent", "hammer", "umbrella"]

const ICON_SLOTS: Array[String] = ["weapon", "armor", "helm", "boots", "ring", "amulet"]

const HEAVY: Array[String] = ["warrior", "lancer", "defender", "darklord", "mechanic", "muaythai"]

const ROBED: Array[String] = ["mage", "priest", "summoner", "bard", "gunslinger", "lunar", "parasol"]

static var _pyramid: CylinderMesh


static func is_look(look: String) -> bool:
	return look.begins_with(ChaturGear.KEY + "_")


static func palette(cls: String) -> Dictionary:
	var c := ChaturGear.color_of(cls)
	var g := ChaturGear.glow_of(cls)
	var out := {"main": c, "deep": c.darkened(0.36), "metal": PLATINUM, "dark": NIGHT.lerp(c, 0.12), "hot": c, "glow": g, "cloth": cloth(cls)}
	if cls == "darklord":
		out.deep = Color("3d3350")
		out.dark = Color("0d0a12")
		out.hot = g
		out.glow = g.lightened(0.22)
	elif cls == "defender":
		out.metal = DEFENDER_TRIM
		out.deep = Color("a9b8d2")
		out.hot = g.darkened(0.1)
		out.glow = g.lightened(0.3)
	elif cls == "gunslinger":
		out.deep = Color("2d3c58")
		out.dark = Color("131b29")
	return out


static func cloth(cls: String) -> Color:
	var c := ChaturGear.color_of(cls)
	if cls == "darklord":
		return Color("2c2438")
	if cls == "defender":
		return Color("c3cee0")
	if cls == "gunslinger":
		return STORM
	return c.darkened(0.22)


static func worn_count(equip: Dictionary, cls: String) -> int:
	var n := 0
	for slot in equip:
		var piece: Variant = equip[slot]
		if ChaturGear.is_item(piece) and ChaturGear.item_class(piece) == cls:
			n += 1
	return n


static func _bits(look: String) -> Array:
	var bits := look.split("_")
	var kind := String(bits[1]) if bits.size() >= 3 else "sword"
	var cls := String(bits[2]) if bits.size() >= 3 else "warrior"
	return [kind, cls if ChaturGear.CLASS_COLOR.has(cls) else "warrior"]

const WEAPON_STYLE := {"muaythai": 7, "priest": 7, "summoner": 7, "lunar": 7, "lancer": 7, "mechanic": 7, "darklord": 7, "parasol": 7, "warrior": 7, "gunslinger": 7, "archer": 7, "mage": 7, "assassin": 7, "bard": 7, "defender": 7}

const STYLE_SCALE := {"darklord_3": 0.78, "darklord_7": 0.7, "mage_7": 0.72, "summoner_7": 0.74, "priest_7": 0.78,
	"warrior_7": 0.74, "lancer_7": 0.85, "archer_7": 0.9, "defender_7": 0.88}

static var preview_style := -1


static func weapon_style(cls: String) -> int:
	return preview_style if preview_style >= 0 else int(WEAPON_STYLE.get(cls, 0))


static func build(look: String) -> Node3D:
	var own := _bits(look)
	var held := ClassSuit.held(look, own[0], own[1]) if preview_style < 0 else null
	if held != null:
		if own[0] == GearedUmbrella.KIND: GearedUmbrella.dress(held, look)
		return held
	var arms := Arsenal.build(look)
	if arms != null:
		return arms
	var bits := _bits(look)
	var kind: String = bits[0]
	var cls: String = bits[1]
	if kind == TwinPistols.KIND and preview_style < 0:
		var pistol := TwinPistols.build(look)
		pistol.set_meta("star_gear", true)
		pistol.set_meta("chatur", true)
		pistol.set_meta("weapon_kind", kind)
		pistol.set_meta("chatur_style", weapon_style(cls))
		return pistol
	var style := weapon_style(cls)
	var key := "chatur_%s_%s" % [kind, cls] if style == 0 else "chatur_%s_%s_s%d" % [kind, cls, style]
	var root := Node3D.new()
	root.name = look
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		var p := palette(cls)
		if style == 0 or not ChaturWeaponStyles.build(b, p, kind, cls, style):
			_build_kind(b, p, kind)
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	if kind == "greatshield": root.scale = Vector3.ONE * 1.15
	if kind == "dagger": root.scale = Vector3.ONE * 0.7
	if kind == "lute": root.scale = Vector3.ONE * float(WeaponKit.MODELS.lute.scale) / 1.5
	if kind == GearedUmbrella.KIND: GearedUmbrella.dress(root, look)
	root.scale *= float(STYLE_SCALE.get("%s_%d" % [cls, style], 1.0))
	root.set_meta("star_gear", true)
	root.set_meta("chatur", true)
	root.set_meta("weapon_kind", kind)
	root.set_meta("chatur_style", style)
	return root


static func _build_kind(b: Dictionary, p: Dictionary, kind: String) -> void:
	match kind:
		"sword": _sword(b, p)
		"spear": _spear(b, p)
		"bow": _bow(b, p)
		"staff": _staff(b, p)
		"wand": _wand(b, p)
		"lantern": _lantern(b, p)
		"greatshield": _tower(b, p)
		"shield": _buckler(b, p)
		"dagger": _fang(b, p)
		"scepter": _scepter(b, p)
		"lute": _lute(b, p)
		"book", "tome": _book(b, p)
		"wraps": _wraps(b, p)
		"pistol": _pistol(b, p)
		"crescent": _crescent(b, p)
		"hammer": _hammer(b, p)
		"umbrella": UmbrellaFrame.draw(b, GearedUmbrella.palette("chatur_umbrella_parasol"), GearedUmbrella.spec("chatur_umbrella_parasol"))
		_: _sword(b, p)


static func armor_piece(part: String, cls: String, side := 1.0) -> Node3D:
	if not ChaturGear.CLASS_COLOR.has(cls):
		cls = "warrior"
	if ClassSuit.wears(cls, part):
		return ClassSuit.piece(cls, part, side)
	var key := "chaturwear_%s_%s_%d" % [part, cls, int(side)]
	var root := Node3D.new()
	root.name = "Chatur_" + part
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		var p := palette(cls)
		match "regalia" if Regalia.wears(cls) else (part if cls != "parasol" else ""):
			"regalia": Regalia.draw(b, cls, part, p, Regalia.CHATUR, side)
			"": ParasolGearArt.chatur(b, part, side)
			"chest": _chest(b, p, cls)
			"pauldron": _pauldron(b, p, cls, side)
			"belt": _belt(b, p, cls)
			"helm": _helm(b, p, cls)
			"boots": _boots(b, p, cls)
			"ring": _ring(b, p)
			"amulet": _amulet(b, p)
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	root.set_meta("chatur", true)
	return root


static func icon_ids() -> Array[String]:
	var out: Array[String] = []
	for cls in ClassData.IDS:
		for slot in ICON_SLOTS:
			out.append(ChaturGear.look_id(String(cls), slot))
	return out


static func build_icon_node(look: String) -> Node3D:
	if GearedUmbrella.is_look(look):
		return GearedUmbrella.build_icon_node(look)
	var bits := _bits(look)
	var kind: String = bits[0]
	var cls: String = bits[1]
	if kind == "wings":
		return null
	var root := Node3D.new()
	if kind in HELD:
		root.add_child(build(look))
		root.rotation_degrees.z = -27.0 if kind not in ["bow", "shield", "greatshield", "book", "tome", "lute"] else -12.0
		if kind == HandWraps.KIND:
			root.rotation_degrees = HandWraps.ICON_ROTATION
		elif kind == TwinPistols.KIND:
			root.rotation_degrees = TwinPistols.ICON_ROTATION
		elif kind == TwinCrescents.KIND:
			root.rotation_degrees = TwinCrescents.ICON_ROTATION
		elif kind == GearedHammer.KIND:
			root.rotation_degrees = GearedHammer.ICON_ROTATION
		return root
	if kind in ["armor", "boots"] and ClassSuit.has(cls):
		root.add_child(ClassSuit.garment(cls, kind))
		root.rotation_degrees = Vector3(0, -14, 0) if kind == "armor" else Vector3(-12, -32, 0)
	elif kind == "armor":
		root.add_child(armor_piece("chest", cls))
		for side in [-1.0, 1.0]:
			var shoulder := armor_piece("pauldron", cls, side)
			shoulder.position = Vector3(side * 0.14, 0.07, 0)
			root.add_child(shoulder)
		var belt := armor_piece("belt", cls)
		belt.position.y = -0.14
		root.add_child(belt)
		root.rotation_degrees.y = -14.0
	elif kind == "boots":
		var boot_key := "chaturicon_boots_%s" % cls
		if not StarGearArt._cache.has(boot_key):
			var b := StarGearArt._builder()
			var p := palette(cls)
			if cls == "parasol" and not Regalia.wears(cls):
				ParasolGearArt.chatur(b, "boots")
			elif Regalia.wears(cls):
				Regalia.draw(b, cls, "boots", p, Regalia.CHATUR)
			else:
				_boots(b, p, cls)
			StarGearArt.icon_foot(b, p.cloth, p.dark, p.main, p.metal)
			StarGearArt._store(boot_key, b)
		StarGearArt._attach(root, boot_key)
		root.rotation_degrees = Vector3(-12, -32, 0)
	else:
		root.add_child(armor_piece(kind, cls))
		if kind == "helm":
			root.rotation_degrees.y = -18.0
		elif kind == "ring":
			root.rotation_degrees = Vector3(-28, 42, 0)
	root.scale = Vector3.ONE * 5.0
	return root


static func _p(b: Dictionary, mesh: Mesh, color: Color, pos: Vector3, size: Vector3, rot := Vector3.ZERO, glow := false) -> void:
	StarGearArt._part(b, mesh, color, pos, size, rot, glow)


static func _r(b: Dictionary, center: Vector3, radius: float, thick: float, color: Color, rot := Vector3(90, 0, 0), glow := false) -> void:
	StarGearArt._ring_at(b, center, radius, thick, color, rot, glow)


static func _s(b: Dictionary, flat: Array, at: Vector3, thick: float, color: Color, glow := false, angle := 0.0) -> void:
	var points: Array[Vector2] = []
	for i in range(0, flat.size() - 1, 2):
		points.append(Vector2(float(flat[i]), float(flat[i + 1])))
	StarGearArt._shape(b, points, at, thick, color, glow, angle)


static func _l(b: Dictionary, flat: Array, radius: float, color: Color, glow := false) -> void:
	var points: Array[Vector3] = []
	for i in range(0, flat.size() - 2, 3):
		points.append(Vector3(float(flat[i]), float(flat[i + 1]), float(flat[i + 2])))
	StarGearArt._line(b, points, radius, color, glow)


static func _arc(b: Dictionary, c: Vector3, radius: float, a0: float, a1: float, thick: float, color: Color, glow := false, steps := 16) -> void:
	var points: Array[Vector3] = []
	for i in steps + 1:
		var a := deg_to_rad(lerpf(a0, a1, float(i) / float(steps)))
		points.append(c + Vector3(cos(a), sin(a), 0.0) * radius)
	StarGearArt._line(b, points, thick, color, glow)


static func _star4(b: Dictionary, at: Vector3, r: float, color: Color, glow := true, wide := 0.62, thick := 0.0) -> void:
	var w := r * 0.17
	var x := r * wide
	_s(b, [0, r, w, w, x, 0, w, -w, 0, -r, -w, -w, -x, 0, -w, w], at, thick if thick > 0.0 else r * 0.14, color, glow)


static func _pyr() -> Mesh:
	if _pyramid == null:
		_pyramid = CylinderMesh.new()
		_pyramid.top_radius = 0.0
		_pyramid.bottom_radius = 0.5
		_pyramid.height = 1.0
		_pyramid.radial_segments = 4
		_pyramid.rings = 1
	return _pyramid


static func _crystal(b: Dictionary, at: Vector3, w: float, h: float, color: Color, glow := true, yaw := 45.0, high := 0.62) -> void:
	_p(b, _pyr(), color, at + Vector3(0, h * high * 0.5, 0), Vector3(w, h * high, w), Vector3(0, yaw, 0), glow)
	_p(b, _pyr(), color.darkened(0.12), at - Vector3(0, h * (1.0 - high) * 0.5, 0), Vector3(w, h * (1.0 - high), w), Vector3(180, yaw, 0), glow)


static func _spike(b: Dictionary, at: Vector3, dir: Vector2, length: float, width: float, color: Color, glow := false) -> void:
	var d := dir.normalized()
	_p(b, _pyr(), color, at + Vector3(d.x, d.y, 0) * length * 0.5, Vector3(width, length, width), Vector3(0, 0, rad_to_deg(atan2(-d.x, d.y))), glow)


static func _flame(b: Dictionary, at: Vector3, length: float, width: float, angle: float, color: Color, lean := 1.0, thick := 0.0) -> void:
	var w := width * 0.5
	var basis := Basis(Vector3.BACK, angle)
	_s(b, [0, -length * 0.5, -w, -length * 0.2, -w * 0.55, length * 0.1, -w * 0.2 * lean, length * 0.5, w * 0.35, length * 0.14, w * 0.95, -length * 0.16],
		at + basis * Vector3(0, length * 0.5, 0), thick if thick > 0.0 else width * 0.14, color, true, angle)


static func _fin(b: Dictionary, at: Vector3, length: float, width: float, angle: float, color: Color, glow := false, thick := 0.0) -> void:
	var w := width * 0.5
	var basis := Basis(Vector3.BACK, angle)
	_s(b, [0, -length * 0.5, -w, -length * 0.26, -w * 0.5, length * 0.22, 0, length * 0.5, w * 0.7, length * 0.08, w * 0.9, -length * 0.3],
		at + basis * Vector3(0, length * 0.5, 0), thick if thick > 0.0 else width * 0.14, color, glow, angle)


static func _grip(b: Dictionary, p: Dictionary, bottom: float, top: float, width: float, wraps := 4) -> void:
	_p(b, MeshKit.cylinder(), p.dark, Vector3(0, (bottom + top) * 0.5, 0), Vector3(width, top - bottom, width))
	for y in [bottom + 0.03, top - 0.03]:
		_p(b, MeshKit.cylinder(), p.metal, Vector3(0, y, 0), Vector3(width * 1.5, 0.06, width * 1.5))
	for k in wraps:
		var y := lerpf(bottom + 0.1, top - 0.1, float(k) / float(maxi(1, wraps - 1)))
		_p(b, MeshKit.cylinder(), p.main, Vector3(0, y, 0), Vector3(width * 1.18, 0.034, width * 1.18))


static func _shaft(b: Dictionary, p: Dictionary, bottom: float, top: float, width := 0.07) -> void:
	_p(b, MeshKit.cylinder(), p.dark, Vector3(0, (bottom + top) * 0.5, 0), Vector3(width, top - bottom, width))
	for y in [bottom + 0.04, -0.14, 0.14, top - 0.04]:
		_p(b, MeshKit.cylinder(), p.metal, Vector3(0, y, 0), Vector3(width * 1.5, 0.05, width * 1.5))
	for y in [-0.075, 0.0, 0.075]:
		_p(b, MeshKit.cylinder(), p.main, Vector3(0, y, 0), Vector3(width * 1.2, 0.04, width * 1.2))


static func _sword(b: Dictionary, p: Dictionary) -> void:
	_grip(b, p, -0.3, 0.3, 0.17, 3)
	_mw_slab(b, [0, -0.3, 0.2, -0.47, 0, -0.7, -0.2, -0.47], Vector3.ZERO, 0.16, 0.035, p.metal)
	_mw_slab(b, [0, -0.36, 0.1, -0.47, 0, -0.59, -0.1, -0.47], Vector3.ZERO, 0.25, 0.02, p.hot, true)
	_mw_slab(b, [0, 0.22, 0.32, 0.24, 0.66, 0.36, 0.94, 0.82, 0.6, 0.62, 0.32, 0.65, 0, 0.76, -0.32, 0.65, -0.6, 0.62, -0.94, 0.82, -0.66, 0.36, -0.32, 0.24], Vector3.ZERO, 0.26, 0.045, p.metal)
	_mw_slab(b, [0, 0.31, 0.3, 0.33, 0.56, 0.44, 0.72, 0.64, 0.32, 0.56, 0, 0.64, -0.32, 0.56, -0.72, 0.64, -0.56, 0.44, -0.3, 0.33], Vector3.ZERO, 0.34, 0.03, p.dark)
	_mw_slab(b, [-0.4, 0.62, -0.45, 0.98, -0.6, 1.1, -0.47, 1.26, -0.48, 2.06, -0.34, 2.54, 0, 3.06, 0.34, 2.54, 0.48, 2.06, 0.47, 1.26, 0.6, 1.1, 0.45, 0.98, 0.4, 0.62], Vector3.ZERO, 0.15, 0.035, p.metal)
	_mw_slab(b, [-0.27, 0.68, -0.32, 0.98, -0.33, 2.02, -0.21, 2.44, 0, 2.76, 0.21, 2.44, 0.33, 2.02, 0.32, 0.98, 0.27, 0.68], Vector3.ZERO, 0.2, 0.03, p.main)
	_mw_slab(b, [-0.11, 0.72, -0.12, 2.06, 0, 2.4, 0.12, 2.06, 0.11, 0.72], Vector3.ZERO, 0.24, 0.015, p.dark)
	_mw_slab(b, [-0.06, 0.78, -0.065, 2.02, 0, 2.28, 0.065, 2.02, 0.06, 0.78], Vector3.ZERO, 0.27, 0.01, p.hot, true)
	_mw_slab(b, [-0.024, 0.86, -0.026, 1.96, 0, 2.12, 0.026, 1.96, 0.024, 0.86], Vector3.ZERO, 0.29, 0.006, p.glow, true)
	_mw_core(b, p, Vector3(0, 0.5, 0), 0.16, 0.4)


static func _buckler(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0, 0.09, 0.15)
	_mw_star(b, c + Vector3(0, 0, -0.02), 0.94, p.metal, false, 1.0, 0.13, 0.035, 0.3)
	_mw_slab(b, _mw_ngon(0.62, 16), c, 0.16, 0.02, p.dark)
	_mw_band(b, c, 0.68, 0.5, 0.24, 0.035, p.metal, false, Basis.IDENTITY, 20)
	_mw_slab(b, _mw_ngon(0.52, 16), c, 0.2, 0.03, p.main)
	_mw_star(b, c, 0.44, p.deep, false, 1.0, 0.26, 0.03, 0.26)
	_mw_core(b, p, c, 0.17, 0.38)
	_p(b, MeshKit.cylinder(), p.dark, Vector3.ZERO, Vector3(0.09, 0.32, 0.09), Vector3(0, 0, 90))


static func _spear(b: Dictionary, p: Dictionary) -> void:
	_rw_haft(b, p, -0.72, 1.2, 0.1, [0.62])
	_p(b, MeshKit.cylinder(), p.metal, Vector3(0, 1.2, 0), Vector3(0.32, 0.16, 0.32))
	for s in [-1.0, 1.0]:
		_mw_slab(b, [s * 0.06, 1.2, s * 0.32, 1.24, s * 0.7, 1.02, s * 0.56, 1.38, s * 0.32, 1.54, s * 0.08, 1.5], Vector3.ZERO, 0.12, 0.03, p.metal)
		_mw_slab(b, [s * 0.1, 1.28, s * 0.32, 1.31, s * 0.52, 1.2, s * 0.46, 1.38, s * 0.28, 1.47, s * 0.1, 1.44], Vector3.ZERO, 0.17, 0.02, p.dark)
	_mw_slab(b, [-0.12, 1.28, -0.31, 1.62, -0.35, 1.98, -0.2, 2.46, 0, 2.98, 0.2, 2.46, 0.35, 1.98, 0.31, 1.62, 0.12, 1.28], Vector3.ZERO, 0.13, 0.035, p.metal)
	_mw_slab(b, [-0.08, 1.4, -0.21, 1.66, -0.24, 1.98, -0.13, 2.36, 0, 2.64, 0.13, 2.36, 0.24, 1.98, 0.21, 1.66, 0.08, 1.4], Vector3.ZERO, 0.18, 0.03, p.main)
	_mw_slab(b, [-0.05, 2.42, 0.13, 1.84, 0.04, 1.84, 0.1, 1.44, -0.11, 1.98, -0.02, 1.98], Vector3.ZERO, 0.22, 0.012, p.hot, true)
	_mw_slab(b, [-0.035, 2.28, 0.085, 1.87, 0.015, 1.87, 0.06, 1.56, -0.07, 1.95, 0.0, 1.95], Vector3.ZERO, 0.25, 0.006, p.glow, true)
	_mw_core(b, p, Vector3(0, 1.3, 0), 0.1, 0.3)


static func _bow(b: Dictionary, p: Dictionary) -> void:
	_rw_bar(b, [0.0, -0.78, 0.07, 0.0, -0.3, 0.1, 0.0, 0.3, 0.1, 0.0, 0.78, 0.07], p.dark, 1.0, p.dark.lightened(0.25))
	_p(b, MeshKit.cylinder(), p.main, Vector3.ZERO, Vector3(0.22, 0.34, 0.22))
	for y in [-0.22, 0.22]:
		_p(b, MeshKit.cylinder(), p.metal, Vector3(0, y, 0), Vector3(0.26, 0.09, 0.26))
	_rw_plate(b, [0.02, 0.74, -0.14, 0.54, -0.28, 0.24, -0.31, 0.0, -0.28, -0.24, -0.14, -0.54, 0.02, -0.74, 0.06, 0.0], Vector3.ZERO, 0.11, p.metal, p.main, 0.055)
	_rw_ring(b, Vector3(-0.16, 0, 0), 0.13, 0.05, 2.0, p.main, p.deep)
	_crystal(b, Vector3(-0.16, 0, 0), 0.26, 0.46, p.hot)
	_crystal(b, Vector3(-0.16, 0, 0), 0.12, 0.3, p.glow, true, 0.0)
	for s in [-1.0, 1.0]:
		var limb := [-0.03, 0.62, 0.15, -0.15, 0.88, 0.16, -0.26, 1.14, 0.15, -0.3, 1.4, 0.13, -0.24, 1.62, 0.105, -0.1, 1.78, 0.08, 0.07, 1.87, 0.055, 0.21, 1.9, 0.02]
		var inlay := [-0.08, 0.7, 0.06, -0.16, 0.9, 0.075, -0.26, 1.14, 0.075, -0.295, 1.4, 0.065, -0.24, 1.61, 0.05, -0.11, 1.76, 0.035, 0.02, 1.83, 0.01]
		for i in range(1, limb.size(), 3):
			limb[i] = float(limb[i]) * s
		for i in range(1, inlay.size(), 3):
			inlay[i] = float(inlay[i]) * s
		_rw_bar(b, limb, p.metal, 0.85, p.metal)
		_rw_bar(b, inlay, p.main, 2.2, p.deep)
		for k in 3:
			var root := Vector3(-0.2 - 0.05 * k, s * (0.74 + 0.26 * k), -0.03)
			var way := 0.62 - 0.12 * k
			_rw_feather(b, root, 0.72 - 0.1 * k, 0.36 - 0.04 * k, way if s > 0.0 else PI - way, p.main if k != 1 else p.deep, p.metal, 0.05)
		_rw_bar(b, [0.12, s * 1.86, 0.06, 0.25, s * 1.96, 0.048, 0.35, s * 1.89, 0.03, 0.37, s * 1.74, 0.004], p.metal, 0.9)
		_crystal(b, Vector3(0.14, s * 1.88, 0), 0.12, 0.2, p.hot)
	_l(b, [0.31, -1.8, 0, 0.24, 0, 0, 0.31, 1.8, 0], 0.024, p.glow, true)
	_rw_star(b, Vector3(0.24, 0, 0), 0.12, p.glow, true, 0.025)


static func _staff(b: Dictionary, p: Dictionary) -> void:
	_rw_haft(b, p, -0.96, 1.42, 0.12, [-0.5, 0.36, 0.9])
	_p(b, MeshKit.cylinder(), p.main, Vector3(0, 1.48, 0), Vector3(0.34, 0.16, 0.34))
	_p(b, MeshKit.cone(), p.metal, Vector3(0, 1.64, 0), Vector3(0.62, 0.24, 0.62), Vector3(180, 0, 0))
	for k in 4:
		var xf := Transform3D(Basis(Vector3.UP, TAU * k / 4.0 + PI * 0.25), Vector3.ZERO)
		_rw_bar(b, [0.12, 1.66, 0.1, 0.32, 1.82, 0.125, 0.43, 2.05, 0.12, 0.39, 2.28, 0.1, 0.44, 2.48, 0.075, 0.58, 2.66, 0.045, 0.7, 2.74, 0.008], p.main, 0.85, p.metal, xf)
	_rw_ring(b, Vector3(0, 1.86, 0), 0.32, 0.065, 1.0, p.metal, p.metal, Basis(Vector3.RIGHT, PI * 0.5))
	_crystal(b, Vector3(0, 2.3, 0), 0.52, 1.4, p.hot)
	_crystal(b, Vector3(0, 2.3, 0), 0.22, 0.9, p.glow, true, 0.0)
	_rw_star(b, Vector3(0, 3.24, 0), 0.22, p.glow, true, 0.035)
	_rw_star(b, Vector3(0, 3.24, 0), 0.22, p.glow, true, 0.035, 90.0)


static func _wand(b: Dictionary, p: Dictionary) -> void:
	_rw_haft(b, p, -0.34, 0.72, 0.1, [0.5])
	_p(b, MeshKit.cylinder(), p.main, Vector3(0, 0.76, 0), Vector3(0.28, 0.1, 0.28))
	_p(b, MeshKit.cone(), p.metal, Vector3(0, 0.84, 0), Vector3(0.44, 0.18, 0.44), Vector3(180, 0, 0))
	var top := Vector3(0, 1.1, 0)
	_p(b, MeshKit.sphere_low(), p.glow, top, Vector3.ONE * 0.4, Vector3.ZERO, true)
	for k in 4:
		var xf := Transform3D(Basis(Vector3.UP, TAU * k / 4.0 + PI * 0.25), Vector3.ZERO)
		_rw_plate(b, [0.08, 0.84, 0.2, 0.95, 0.32, 1.02, 0.58, 1.1, 0.32, 1.18, 0.2, 1.26, 0.08, 1.38], Vector3.ZERO, 0.06, p.main, p.metal, 0.05, xf)
	_rw_ring(b, top, 0.22, 0.045, 1.0, p.metal, p.metal, Basis(Vector3.RIGHT, PI * 0.5))
	_crystal(b, top + Vector3(0, 0.54, 0), 0.24, 0.62, p.hot)
	_p(b, MeshKit.cylinder(), p.metal, top + Vector3(0, 0.29, 0), Vector3(0.24, 0.07, 0.24))


static func _lantern(b: Dictionary, p: Dictionary) -> void:
	_rw_haft(b, p, -0.92, 1.14, 0.11, [-0.48, 0.34, 0.76])
	_p(b, MeshKit.cone(), p.metal, Vector3(0, 1.2, 0), Vector3(0.46, 0.18, 0.46), Vector3(180, 0, 0))
	var hood: Array = [0.0, 1.16, 0.22, 1.22]
	for k in 11:
		var a := deg_to_rad(lerpf(-12.0, 192.0, float(k) / 10.0))
		var r := 0.78 if k % 2 == 1 else 0.56
		if k == 0 or k == 10:
			r = 0.6
		hood.append_array([cos(a) * r, 1.66 + sin(a) * r])
	hood.append_array([-0.22, 1.22])
	_rw_plate(b, hood, Vector3(0, 0, -0.24), 0.055, p.main, p.metal, 0.05)
	_rw_plate(b, [0.0, 1.28, 0.36, 1.46, 0.46, 1.8, 0.3, 2.1, 0.0, 2.2, -0.3, 2.1, -0.46, 1.8, -0.36, 1.46], Vector3(0, 0, -0.18), 0.03, p.dark, p.deep, 0.04)
	for k in 5:
		var a := deg_to_rad(lerpf(-12.0, 192.0, float(2 * k + 1) / 10.0))
		_crystal(b, Vector3(cos(a) * 0.68, 1.66 + sin(a) * 0.68, -0.17), 0.07, 0.12, p.hot)
	var m := Vector3(0, 1.56, 0)
	_p(b, MeshKit.box(), p.metal, m + Vector3(0, -0.25, 0), Vector3(0.46, 0.08, 0.46))
	_p(b, MeshKit.box(), p.main, m + Vector3(0, -0.32, 0), Vector3(0.36, 0.07, 0.36))
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			_p(b, MeshKit.box(), p.metal, m + Vector3(x * 0.175, -0.01, z * 0.175), Vector3(0.075, 0.42, 0.075))
	_p(b, MeshKit.sphere_low(), p.hot, m, Vector3(0.28, 0.36, 0.28), Vector3.ZERO, true)
	_flame(b, m + Vector3(0, -0.12, 0), 0.32, 0.18, 0.0, p.glow, 1.0, 0.07)
	_p(b, _pyr(), p.main, m + Vector3(0, 0.3, 0), Vector3(0.66, 0.2, 0.66), Vector3(0, 45, 0))
	_p(b, MeshKit.box(), p.metal, m + Vector3(0, 0.215, 0), Vector3(0.48, 0.05, 0.48))
	_p(b, _pyr(), p.main, m + Vector3(0, 0.46, 0), Vector3(0.38, 0.2, 0.38), Vector3(0, 45, 0))
	_p(b, MeshKit.box(), p.metal, m + Vector3(0, 0.39, 0), Vector3(0.28, 0.04, 0.28))
	_crystal(b, m + Vector3(0, 0.66, 0), 0.12, 0.28, p.hot)


static func _tower(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0.44, 0.04, 0.14)
	for s in [-1.0, 1.0]:
		_mw_slab(b, [s * 0.3, 0.6, s * 0.5, 1.04, s * 0.54, 0.56], c, 0.12, 0.03, p.metal)
	_mw_slab(b, [-0.5, 0.62, -0.22, 0.7, 0, 0.92, 0.22, 0.7, 0.5, 0.62, 0.53, 0.08, 0.37, -0.42, 0, -0.8, -0.37, -0.42, -0.53, 0.08], c, 0.14, 0.04, p.metal)
	var field := [-0.41, 0.53, -0.19, 0.59, 0, 0.76, 0.19, 0.59, 0.41, 0.53, 0.43, 0.06, 0.29, -0.35, 0, -0.65, -0.29, -0.35, -0.43, 0.06]
	_mw_slab(b, _mw_grow(field, 0.03), c, 0.2, 0.01, p.glow, true)
	_mw_slab(b, field, c, 0.22, 0.035, p.main)
	_mw_star(b, c + Vector3(0, 0.08, 0), 0.62, p.metal, false, 0.62, 0.29, 0.035)
	_mw_core(b, p, c + Vector3(0, 0.08, 0), 0.14, 0.36)
	_p(b, MeshKit.cylinder(), p.dark, Vector3(0.06, 0, 0), Vector3(0.09, 0.26, 0.09), Vector3(0, 0, 90))


static func _fang(b: Dictionary, p: Dictionary) -> void:
	_grip(b, p, -0.22, 0.22, 0.15, 3)
	_mw_slab(b, [0, -0.2, 0.14, -0.34, 0, -0.54, -0.14, -0.34], Vector3.ZERO, 0.14, 0.03, p.metal)
	_mw_slab(b, [0, -0.27, 0.065, -0.34, 0, -0.43, -0.065, -0.34], Vector3.ZERO, 0.21, 0.015, p.hot, true)
	_mw_slab(b, [-0.24, 0.5, -0.52, 0.38, -0.26, 0.82], Vector3.ZERO, 0.11, 0.02, p.dark)
	_mw_slab(b, [-0.17, 0.32, -0.27, 0.64, -0.25, 0.98, -0.12, 1.28, 0.09, 1.52, 0.4, 1.7, 0.28, 1.36, 0.26, 1.06, 0.3, 0.76, 0.24, 0.46, 0.17, 0.32], Vector3.ZERO, 0.13, 0.03, p.metal)
	_mw_slab(b, [-0.11, 0.4, -0.2, 0.65, -0.18, 0.97, -0.08, 1.21, 0.09, 1.42, 0.27, 1.56, 0.2, 1.34, 0.18, 1.05, 0.22, 0.75, 0.17, 0.44], Vector3.ZERO, 0.18, 0.025, p.main)
	_mw_slab(b, [0.17, 0.46, 0.24, 0.75, 0.21, 1.05, 0.23, 1.33, 0.32, 1.6, 0.17, 1.38, 0.14, 1.07, 0.17, 0.77, 0.11, 0.46], Vector3.ZERO, 0.21, 0.01, p.glow, true)
	_mw_slab(b, [-0.38, 0.4, -0.18, 0.2, 0, 0.23, 0.18, 0.2, 0.38, 0.4, 0.19, 0.44, 0, 0.4, -0.19, 0.44], Vector3.ZERO, 0.22, 0.035, p.metal)
	_mw_core(b, p, Vector3(0, 0.32, 0), 0.09, 0.27, Basis.IDENTITY, false)


static func _scepter(b: Dictionary, p: Dictionary) -> void:
	_rw_haft(b, p, -0.36, 0.74, 0.12, [])
	_p(b, MeshKit.cylinder(), p.metal, Vector3(0, 0.74, 0), Vector3(0.38, 0.13, 0.38))
	_p(b, MeshKit.cone(), p.dark, Vector3(0, 0.87, 0), Vector3(0.46, 0.18, 0.46), Vector3(180, 0, 0))
	for k in 2:
		var turn := Basis(Vector3.UP, PI * (0.25 if k == 0 else -0.25))
		var big := 1.0 if k == 0 else 0.86
		for s in [-1.0, 1.0]:
			var horn := _mw_scale([s * 0.07, 0.82, s * 0.46, 0.94, s * 0.64, 1.24, s * 0.58, 1.6, s * 0.32, 1.92, s * 0.37, 1.56, s * 0.35, 1.24, s * 0.1, 1.02], Vector2(big, 1.0), Vector2(0, 0.82))
			_mw_slab(b, _mw_grow(horn, 0.035), Vector3.ZERO, 0.12, 0.025, p.metal, false, turn)
			_mw_slab(b, horn, Vector3.ZERO, 0.2, 0.03, p.main if k == 0 else p.deep, false, turn)
			_mw_slab(b, _mw_scale(horn, Vector2(0.42, 0.62), Vector2(s * 0.42 * big, 1.24)), Vector3.ZERO, 0.24, 0.01, p.hot, true, turn)
	_crystal(b, Vector3(0, 1.34, 0), 0.5, 1.1, p.hot)
	_crystal(b, Vector3(0, 1.34, 0), 0.3, 0.8, p.glow, true, 0.0)
	_mw_slab(b, [-0.09, 1.84, 0, 2.3, 0.09, 1.84, 0, 1.76], Vector3.ZERO, 0.13, 0.03, p.metal)


static func _lute(b: Dictionary, p: Dictionary) -> void:
	var face := 0.045
	var rose := Vector3(0, -0.3, face)
	var body := [0.0, -0.05, 0.15, -0.08, 0.26, -0.17, 0.31, -0.3, 0.29, -0.46, 0.21, -0.6, 0.0, -0.7, -0.21, -0.6, -0.29, -0.46, -0.31, -0.3, -0.26, -0.17, -0.15, -0.08]
	for s in [-1.0, 1.0]:
		_rw_feather(b, Vector3(s * 0.25, -0.2, -0.07), 0.6, 0.3, -s * 1.3, p.metal, p.main, 0.05)
		_rw_feather(b, Vector3(s * 0.27, -0.36, -0.09), 0.52, 0.27, -s * 1.85, p.deep, p.metal, 0.05)
	_p(b, MeshKit.hemisphere(), p.deep.darkened(0.25), Vector3(0, -0.38, -0.02), Vector3(0.6, 0.66, 0.66), Vector3(-90, 0, 0))
	_rw_plate(b, body, Vector3.ZERO, 0.04, p.deep, p.main, 0.05)
	var rim: Array = []
	for i in range(0, body.size(), 2):
		rim.append_array([body[i], body[i + 1], 0.04])
	rim.append_array([body[0], body[1], 0.04])
	_rw_bar(b, rim, p.metal, 1.8, p.metal)
	_rw_bar(b, [0.0, -0.1, 0.06, 0.0, 0.36, 0.052], p.dark, 0.8, p.dark.lightened(0.22))
	_p(b, MeshKit.box(), p.metal, Vector3(0, -0.07, 0.0), Vector3(0.17, 0.07, 0.12))
	_p(b, MeshKit.box(), p.metal, Vector3(0, 0.35, 0.0), Vector3(0.14, 0.04, 0.11))
	for y in [0.07, 0.15, 0.23, 0.3]:
		_p(b, MeshKit.box(), p.metal, Vector3(0, y, 0.044), Vector3(0.1, 0.01, 0.008))
	_rw_plate(b, [-0.09, 0.36, 0.09, 0.36, 0.12, 0.5, 0.17, 0.62, 0.06, 0.56, 0.0, 0.68, -0.06, 0.56, -0.17, 0.62, -0.12, 0.5], Vector3.ZERO, 0.05, p.metal, p.main, 0.03)
	for s in [-1.0, 1.0]:
		_p(b, MeshKit.sphere_low(), p.metal, Vector3(s * 0.13, 0.43, 0.0), Vector3(0.06, 0.06, 0.06))
	_crystal(b, Vector3(0, 0.49, 0.05), 0.09, 0.14, p.hot)
	_p(b, MeshKit.cylinder(), p.hot, rose + Vector3(0, 0, 0.004), Vector3(0.17, 0.006, 0.17), Vector3(90, 0, 0), true)
	_rw_ring(b, rose + Vector3(0, 0, 0.01), 0.1, 0.03, 1.0, p.metal, p.metal)
	_rw_star(b, rose + Vector3(0, 0, 0.016), 0.075, p.metal, false, 0.012)
	_p(b, MeshKit.box(), p.metal, Vector3(0, -0.53, face + 0.016), Vector3(0.17, 0.03, 0.026))
	for k in 4:
		var x := (float(k) - 1.5) * 0.016
		_l(b, [x * 0.8, 0.35, 0.054, x * 1.8, -0.53, face + 0.03], 0.005, p.glow, true)
	_crystal(b, Vector3(0, -0.75, 0.0), 0.1, 0.16, p.hot)


static func _book(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0, 0.05, 0.03)
	_p(b, MeshKit.box(), PAGE, c + Vector3(0.02, 0, 0), Vector3(0.58, 0.74, 0.16))
	for z in [-1.0, 1.0]:
		_p(b, MeshKit.box(), p.main, c + Vector3(0, 0, z * 0.095), Vector3(0.64, 0.8, 0.045))
	_rw_plate(b, [-0.2, -0.27, 0.24, -0.27, 0.24, 0.37, -0.2, 0.37], c + Vector3(0, 0, 0.125), 0.012, p.main, p.deep, 0.03)
	_rw_bar(b, [-0.32, -0.38, 0.06, -0.32, 0.48, 0.06], p.deep, 2.0, p.metal, Transform3D(Basis.IDENTITY, Vector3(0, 0, c.z)))
	for y in [-0.24, 0.05, 0.34]:
		_p(b, MeshKit.box(), p.metal, c + Vector3(-0.32, y, 0), Vector3(0.1, 0.05, 0.25))
	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			_rw_plate(b, [0.0, 0.0, -x * 0.17, 0.0, 0.0, -y * 0.17], c + Vector3(x * 0.32, y * 0.4, 0.12), 0.02, p.metal, p.metal, 0.015)
	_p(b, MeshKit.box(), p.dark, c + Vector3(0.31, 0, 0), Vector3(0.05, 0.14, 0.24))
	_p(b, MeshKit.box(), p.metal, c + Vector3(0.33, 0, 0.1), Vector3(0.05, 0.1, 0.05))
	_rw_ring(b, c + Vector3(0, 0.02, 0.14), 0.17, 0.035, 1.0, p.metal, p.metal)
	_rw_star(b, c + Vector3(0, 0.02, 0.145), 0.24, p.hot, true, 0.025)
	_crystal(b, c + Vector3(0, 0.02, 0.165), 0.08, 0.12, p.glow)


static func _wraps(b: Dictionary, p: Dictionary) -> void:
	var roles := {"metal": p.metal, "accent": p.main, "gem": p.hot, "glow": p.glow}
	for part in HandWraps.pieces():
		DragonGearArt._put(b, part[0], roles[part[1]], part[2], part[1] in ["gem", "glow"])
	var k := 2.1
	var c := HandWraps.HAND_CENTRE
	var grow := Basis.from_scale(Vector3.ONE * k)
	var to_x := grow * Basis(Vector3.UP, PI * 0.5)
	var face := HandWraps.KNUCKLES
	var at := func(v: Vector3) -> Vector3: return c + (v - c) * k
	var block := [-0.04, -0.112, 0.03, -0.112, 0.044, -0.094, 0.044, 0.064, 0.03, 0.082, -0.04, 0.082, -0.052, 0.064, -0.052, -0.094]
	var front: Vector3 = at.call(Vector3(face.x + 0.008, 0, 0))
	_mw_slab(b, block, front, 0.026, 0.006, p.metal, false, to_x)
	_mw_slab(b, _mw_scale(block, Vector2(0.8, 0.86), Vector2(-0.004, -0.015)), front, 0.036, 0.005, p.main, false, to_x)
	_mw_slab(b, [-0.04, -0.1, -0.018, -0.1, -0.018, 0.07, -0.04, 0.07], front, 0.044, 0.003, (p.glow as Color).lerp(Color.WHITE, 0.35), true, to_x)
	for i in 4:
		var stud: Vector3 = at.call(Vector3(face.x + 0.028 + (0.024 if i in [1, 2] else 0.02), HandWraps.ring_y(i), face.z + 0.002))
		_p(b, _pyr(), p.metal, stud, Vector3(0.03, 0.048 if i in [1, 2] else 0.04, 0.03) * k, Vector3(0, 0, -90))
	var z := c.z + HandWraps.HAND_RZ - 0.002
	var shell := [0.0, -0.1, 0.0, 0.07, -0.06, 0.084, -0.135, 0.05, -0.142, -0.07, -0.066, -0.112]
	var core: Vector3 = at.call(Vector3(-0.068, -0.016, z))
	_mw_slab(b, shell, at.call(Vector3(0, 0, z)), 0.022, 0.006, p.metal, false, grow)
	_mw_slab(b, _mw_scale(shell, Vector2(0.84, 0.84), Vector2(-0.068, -0.016)), at.call(Vector3(0, 0, z)), 0.032, 0.005, p.main, false, grow)
	_mw_core(b, p, core, 0.023, 0.044, grow, true, 5)
	var w: Vector3 = at.call(Vector3(-0.14, c.y, c.z - 0.006))
	_mw_band(b, w, 0.05, 0.034, 0.056, 0.006, p.main, false, to_x, 4)
	for dx in [-0.032, 0.032]:
		_mw_band(b, w + Vector3(dx * k, 0, 0), 0.055, 0.036, 0.012, 0.004, p.metal, false, to_x, 4)
	_mw_band(b, w, 0.054, 0.044, 0.014, 0.0, p.hot, true, to_x, 4)


static func _pistol(b: Dictionary, p: Dictionary) -> void:
	var mz := TwinPistols.MUZZLE
	_rw_bar(b, [-0.03, 0.1, 0.078, -0.05, -0.1, 0.074, -0.085, -0.22, 0.07], p.dark, 0.9, p.dark.lightened(0.25))
	for side in [-1.0, 1.0]:
		_rw_plate(b, [-0.015, 0.05, -0.08, -0.19, -0.11, -0.16, -0.055, 0.04], Vector3(0, 0, side * 0.066), 0.014, p.main, p.main, 0.01)
	_rw_bar(b, [-0.15, -0.26, 0.055, 0.0, -0.245, 0.055], p.metal, 1.3)
	_rw_bar(b, [0.04, 0.04, 0.022, 0.11, -0.05, 0.025, 0.21, -0.04, 0.022, 0.24, 0.04, 0.02], p.metal, 1.4)
	_rw_bar(b, [-0.2, 0.21, 0.1, -0.02, 0.215, 0.13, 0.44, 0.215, 0.13, 0.49, 0.205, 0.12], p.main, 0.9, p.metal)
	_rw_bar(b, [-0.08, 0.06, 0.07, 0.5, 0.06, 0.07], p.dark, 1.2, p.dark.lightened(0.25))
	_p(b, MeshKit.cylinder(), p.metal, Vector3(0.07, 0.12, 0), Vector3(0.28, 0.17, 0.28), Vector3(0, 0, 90))
	for k in 6:
		var a := TAU * k / 6.0 + PI / 6.0
		_p(b, MeshKit.sphere_low(), p.hot, Vector3(0.07, 0.12 + cos(a) * 0.128, sin(a) * 0.128), Vector3(0.15, 0.055, 0.055), Vector3.ZERO, true)
	_rw_bar(b, [mz.x - 0.12, mz.y + 0.01, 0.17, mz.x - 0.004, mz.y + 0.01, 0.17], p.metal, 0.85, p.metal.darkened(0.1))
	_rw_bar(b, [mz.x - 0.09, mz.y + 0.01, 0.176, mz.x - 0.04, mz.y + 0.01, 0.176], p.main, 0.88, p.main)
	_p(b, MeshKit.cylinder(), p.dark.darkened(0.5), Vector3(mz.x, mz.y, 0), Vector3(0.13, 0.02, 0.13), Vector3(0, 0, 90))
	_rw_ring(b, Vector3(mz.x + 0.004, mz.y, 0), 0.08, 0.026, 1.0, p.hot, p.hot, Basis(Vector3.UP, PI * 0.5), true)
	_rw_plate(b, [-0.16, 0.32, 0.36, 0.32, 0.2, 0.38, 0.28, 0.43, 0.0, 0.49, 0.07, 0.42, -0.12, 0.39], Vector3.ZERO, 0.026, p.main, p.metal, 0.016)
	_rw_bar(b, [-0.18, 0.23, 0.045, -0.25, 0.31, 0.028, -0.23, 0.36, 0.01], p.metal, 1.0)
	for side in [-1.0, 1.0]:
		_rw_bar(b, [0.0, 0.21, 0.024, 0.42, 0.21, 0.024], p.glow, 0.6, Color(0, 0, 0, 0), Transform3D(Basis.IDENTITY, Vector3(0, 0, side * 0.118)), true)


static func _crescent(b: Dictionary, p: Dictionary) -> void:
	var c := Vector3(0.08, 0.0, 0.0)
	var radius := 0.5
	var sweep := 116.0
	_p(b, TwinCrescents.crescent_mesh(0.46, sweep, 30), p.metal, c, Vector3(radius, radius, 0.13))
	_p(b, TwinCrescents.crescent_mesh(0.34, sweep * 0.9, 26), p.main, c + Vector3(-0.035, 0, 0), Vector3(radius * 0.92, radius * 0.92, 0.18))
	_p(b, TwinCrescents.crescent_mesh(0.06, sweep * 0.98, 30), p.glow, c, Vector3(radius * 1.02, radius * 1.02, 0.05), Vector3.ZERO, true)
	_rw_bar(b, [0.0, -0.13, 0.042, 0.0, 0.13, 0.042], p.dark, 1.0, p.dark.lightened(0.25))
	for k in 3:
		_p(b, MeshKit.cylinder(), p.main, Vector3(0, -0.07 + 0.07 * k, 0), Vector3(0.1, 0.03, 0.1))
	for s in [1.0, -1.0]:
		_p(b, MeshKit.sphere_low(), p.metal, Vector3(0, s * 0.15, 0), Vector3(0.1, 0.08, 0.1))
		var a := deg_to_rad(62.0 * s)
		var joint := c + Vector3(cos(a), sin(a), 0) * radius * 0.7
		_rw_bar(b, [0.0, s * 0.15, 0.032, joint.x * 0.5 + 0.02, (s * 0.15 + joint.y) * 0.5, 0.036, joint.x, joint.y, 0.044], p.metal, 1.0)
	_rw_ring(b, Vector3(0.2, 0, 0), 0.08, 0.027, 1.4, p.metal, p.metal)
	_p(b, MeshKit.sphere_low(), p.glow, Vector3(0.2, 0, 0), Vector3(0.14, 0.14, 0.11), Vector3.ZERO, true)


static func _rw_bar(b: Dictionary, flat: Array, color: Color, depth := 0.7, rim := Color(0, 0, 0, 0), xf := Transform3D.IDENTITY, glow := false) -> void:
	var pts: Array[Vector2] = []
	var half: Array[float] = []
	for i in range(0, flat.size() - 2, 3):
		pts.append(Vector2(float(flat[i]), float(flat[i + 1])))
		half.append(float(flat[i + 2]))
	var n := pts.size()
	if n < 2:
		return
	var closed := pts[0].distance_to(pts[n - 1]) < 0.0001
	var edge := rim if rim.a > 0.0 else color
	var k := 0.56
	var prof := [Vector2(-1, -k), Vector2(-1, k), Vector2(-k, 1), Vector2(k, 1), Vector2(1, k), Vector2(1, -k), Vector2(k, -1), Vector2(-k, -1)]
	var tones := [edge.darkened(0.12), edge.lightened(0.12), color, edge.lightened(0.05), edge.darkened(0.12), edge.darkened(0.2), color.darkened(0.25), edge.darkened(0.2)]
	var rings: Array = []
	var centres: Array[Vector3] = []
	for i in n:
		var a := pts[i - 1] if i > 0 else (pts[n - 2] if closed else pts[0])
		var c := pts[i + 1] if i < n - 1 else (pts[1] if closed else pts[n - 1])
		var t := (c - a).normalized()
		var nrm := Vector2(-t.y, t.x)
		var ring: Array[Vector3] = []
		for q: Vector2 in prof:
			var u := q.x * half[i]
			ring.append(xf * Vector3(pts[i].x + nrm.x * u, pts[i].y + nrm.y * u, q.y * half[i] * depth))
		rings.append(ring)
		centres.append(xf * Vector3(pts[i].x, pts[i].y, 0))
	for i in n - 1:
		var r0: Array[Vector3] = rings[i]
		var r1: Array[Vector3] = rings[i + 1]
		var mid := (centres[i] + centres[i + 1]) * 0.5
		for j in 8:
			var j2 := (j + 1) % 8
			var hint := (r0[j] + r0[j2] + r1[j] + r1[j2]) * 0.25 - mid
			_rw_quad(b, glow, tones[j], r0[j], r0[j2], r1[j2], r1[j], hint)
	if not closed:
		for end in [0, n - 1]:
			var ring: Array[Vector3] = rings[end]
			var out := centres[end] - centres[1 if end == 0 else n - 2]
			for j in 8:
				_rw_tri(b, glow, edge.darkened(0.1), centres[end], ring[j], ring[(j + 1) % 8], out)


static func _rw_plate(b: Dictionary, flat: Array, at: Vector3, thick: float, color: Color, rim: Color, bevel := 0.03, xf := Transform3D.IDENTITY, glow := false) -> void:
	var pts: Array[Vector2] = []
	for i in range(0, flat.size() - 1, 2):
		pts.append(Vector2(float(flat[i]), float(flat[i + 1])))
	var n := pts.size()
	var mid := Vector2.ZERO
	for q in pts:
		mid += q
	mid /= float(n)
	var inner: Array[Vector2] = []
	for q in pts:
		inner.append(q + (mid - q).normalized() * minf(bevel, q.distance_to(mid) * 0.5))
	var e := thick * 0.45
	var front := xf * (at + Vector3(mid.x, mid.y, thick))
	var back := xf * (at + Vector3(mid.x, mid.y, -thick))
	var axis := xf.basis * Vector3.BACK
	for i in n:
		var j := (i + 1) % n
		var o0 := Vector3(pts[i].x, pts[i].y, 0) + at
		var o1 := Vector3(pts[j].x, pts[j].y, 0) + at
		var i0 := Vector3(inner[i].x, inner[i].y, 0) + at
		var i1 := Vector3(inner[j].x, inner[j].y, 0) + at
		var side := xf.basis * Vector3((pts[i].x + pts[j].x) * 0.5 - mid.x, (pts[i].y + pts[j].y) * 0.5 - mid.y, 0)
		for f in [1.0, -1.0]:
			var z := Vector3(0, 0, thick * f)
			var ze := Vector3(0, 0, e * f)
			_rw_tri(b, glow, color if f > 0.0 else color.darkened(0.25), front if f > 0.0 else back, xf * (i0 + z), xf * (i1 + z), axis * f)
			_rw_quad(b, glow, rim.lightened(0.1) if f > 0.0 else rim.darkened(0.2), xf * (o0 + ze), xf * (o1 + ze), xf * (i1 + z), xf * (i0 + z), side + axis * f * 0.6)
		_rw_quad(b, glow, rim.darkened(0.1), xf * (o0 + Vector3(0, 0, e)), xf * (o1 + Vector3(0, 0, e)), xf * (o1 - Vector3(0, 0, e)), xf * (o0 - Vector3(0, 0, e)), side)


static func _rw_ring(b: Dictionary, c: Vector3, radius: float, half: float, depth: float, color: Color, rim: Color, basis := Basis.IDENTITY, glow := false, steps := 20) -> void:
	var flat: Array = []
	for i in steps + 1:
		var a := TAU * float(i % steps) / float(steps)
		flat.append_array([cos(a) * radius, sin(a) * radius, half])
	_rw_bar(b, flat, color, depth, rim, Transform3D(basis, c), glow)


static func _rw_star(b: Dictionary, at: Vector3, r: float, color: Color, glow := true, thick := 0.02, yaw := 0.0) -> void:
	var w := r * 0.2
	var x := r * 0.7
	_rw_plate(b, [0, r, w, w, x, 0, w, -w, 0, -r, -w, -w, -x, 0, -w, w], Vector3.ZERO, thick, color, color.lightened(0.25), minf(r * 0.1, 0.02), Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), at), glow)


static func _rw_feather(b: Dictionary, root: Vector3, length: float, width: float, angle: float, color: Color, rim: Color, thick := 0.035) -> void:
	var w := width * 0.5
	_rw_plate(b, [0.0, 0.0, -w * 0.9, length * 0.3, -w * 0.8, length * 0.72, 0.0, length, w * 0.7, length * 0.62, w * 0.6, length * 0.2], Vector3.ZERO, thick, color, rim, 0.03, Transform3D(Basis(Vector3.BACK, angle), root))


static func _rw_haft(b: Dictionary, p: Dictionary, bottom: float, top: float, half: float, bands: Array) -> void:
	_rw_bar(b, [0.0, bottom, half, 0.0, top, half], p.dark, 1.0, p.dark.lightened(0.22))
	for seg in [[bottom + 0.14, -0.26], [0.26, top - 0.06]]:
		var lo: float = seg[0]
		var hi: float = seg[1]
		if hi - lo < 0.08:
			continue
		for k in 4:
			var yaw := PI * 0.5 * k
			var at := Basis(Vector3.UP, yaw) * Vector3(0, 0, half + 0.004) + Vector3(0, (lo + hi) * 0.5, 0)
			_p(b, MeshKit.box(), p.hot, at, Vector3(half * 0.55, hi - lo, 0.016), Vector3(0, rad_to_deg(yaw), 0), true)
	_p(b, MeshKit.cylinder(), p.deep, Vector3.ZERO, Vector3(half * 2.1, 0.42, half * 2.1))
	for y in [-0.13, 0.0, 0.13]:
		_p(b, MeshKit.cylinder(), p.main, Vector3(0, y, 0), Vector3(half * 2.3, 0.055, half * 2.3))
	for y in [-0.25, 0.25] + bands:
		_p(b, MeshKit.cylinder(), p.metal, Vector3(0, y, 0), Vector3(half * 2.75, 0.09, half * 2.75))
		_p(b, MeshKit.cylinder(), p.metal.darkened(0.12), Vector3(0, y, 0), Vector3(half * 2.45, 0.15, half * 2.45))
	_p(b, MeshKit.cylinder(), p.metal, Vector3(0, bottom + 0.02, 0), Vector3(half * 2.9, 0.12, half * 2.9))
	_p(b, MeshKit.cylinder(), p.main, Vector3(0, bottom + 0.1, 0), Vector3(half * 2.4, 0.05, half * 2.4))
	_crystal(b, Vector3(0, bottom - 0.1, 0), half * 2.0, 0.34, p.metal, false, 45.0, 0.25)


static func _rw_quad(b: Dictionary, glow: bool, color: Color, a: Vector3, c: Vector3, d: Vector3, e: Vector3, hint: Vector3) -> void:
	_rw_tri(b, glow, color, a, c, d, hint)
	_rw_tri(b, glow, color, a, d, e, hint)


static func _rw_tri(b: Dictionary, glow: bool, color: Color, a: Vector3, c: Vector3, d: Vector3, hint: Vector3) -> void:
	var nrm := (c - a).cross(d - a)
	if nrm.length_squared() < 1.0e-12:
		return
	nrm = nrm.normalized()
	if nrm.dot(hint) < 0.0:
		nrm = -nrm
	var layer := "glow" if glow else "solid"
	var st: SurfaceTool = b[layer]
	for v in [a, c, d]:
		st.set_color(color)
		st.set_normal(nrm)
		st.add_vertex(v)
	b[layer + "_count"] += 3


static func _hammer(b: Dictionary, p: Dictionary) -> void:
	var bottom := GearedHammer.POMMEL_Y
	var top := GearedHammer.HANDLE_TOP
	var half := 0.11
	_rw_haft(b, p, bottom, top, half, [GearedHammer.SUPPORT + 0.16, 0.98])
	_p(b, MeshKit.cylinder(), p.deep, Vector3(0, GearedHammer.SUPPORT, 0), Vector3(half * 2.3, 0.26, half * 2.3))
	for y in [-0.08, 0.0, 0.08]:
		_p(b, MeshKit.cylinder(), p.main, Vector3(0, GearedHammer.SUPPORT + y, 0), Vector3(half * 2.45, 0.045, half * 2.45))
	var up := Basis(Vector3.RIGHT, PI * 0.5)
	_mw_slab(b, _mw_ngon(0.17, 6, 30.0), Vector3(0, top - 0.02, 0), 0.22, 0.03, p.metal, false, up)
	var h := GearedHammer.HEAD
	var along := Basis(Vector3.UP, PI * 0.5)
	_mw_slab(b, _mw_ngon(0.32, 6, 30.0), h, 0.62, 0.04, p.dark, false, along)
	for s in [-1.0, 1.0]:
		_mw_slab(b, _mw_ngon(0.35, 6, 30.0), h + Vector3(s * 0.2, 0, 0), 0.13, 0.025, p.main, false, along)
		_mw_slab(b, _mw_ngon(0.4, 6, 30.0), h + Vector3(s * 0.43, 0, 0), 0.22, 0.04, p.metal, false, along)
		_mw_slab(b, _mw_ngon(0.27, 6, 30.0), h + Vector3(s * 0.55, 0, 0), 0.06, 0.015, p.dark, false, along)
		_mw_slab(b, _mw_ngon(0.17, 6, 30.0), h + Vector3(s * 0.57, 0, 0), 0.05, 0.01, p.hot, true, along)
		_mw_slab(b, _mw_ngon(0.11, 6, 30.0), h + Vector3(s * 0.57, 0, 0), 0.07, 0.008, p.glow, true, along)
		_mw_core(b, p, h + Vector3(0, 0, s * 0.28), 0.15, 0.08)
	_mw_slab(b, [-0.3, 0, -0.12, 0.13, 0, 0.24, 0.12, 0.13, 0.3, 0], h + Vector3(0, 0.27, 0), 0.12, 0.025, p.metal)


static func _mw_slab(b: Dictionary, flat: Array, at: Vector3, thick: float, bevel: float, color: Color, glow := false, basis := Basis.IDENTITY) -> void:
	var pts: Array[Vector2] = []
	for i in range(0, flat.size() - 1, 2):
		pts.append(Vector2(float(flat[i]), float(flat[i + 1])))
	var n := pts.size()
	var area := 0.0
	for i in n:
		area += pts[i].cross(pts[(i + 1) % n])
	if area < 0.0:
		pts.reverse()
	var mid := Vector2.ZERO
	for q in pts:
		mid += q
	mid /= float(n)
	var inner: Array[Vector2] = []
	for i in n:
		var p0 := pts[(i - 1 + n) % n]
		var p1 := pts[i]
		var p2 := pts[(i + 1) % n]
		var n1 := Vector2(-(p1 - p0).y, (p1 - p0).x).normalized()
		var n2 := Vector2(-(p2 - p1).y, (p2 - p1).x).normalized()
		var m := n1 + n2
		var d := n1 * bevel
		if m.length() > 0.01:
			m = m.normalized()
			d = m * (bevel / maxf(0.35, m.dot(n1)))
		var room := (mid - p1).length() * 0.5
		if d.length() > room:
			d = d.normalized() * room
		inner.append(p1 + d)
	var cap := Geometry2D.triangulate_polygon(PackedVector2Array(inner))
	var face_pts := inner
	var chamfer := bevel > 0.0
	if cap.is_empty():
		cap = Geometry2D.triangulate_polygon(PackedVector2Array(pts))
		face_pts = pts
		chamfer = false
	var h := thick * 0.5
	var lift := h + (bevel * 0.7 if chamfer else 0.0)
	var tris: Array = []
	for i in n:
		var j := (i + 1) % n
		var a := pts[i]
		var c := pts[j]
		var out := Vector2((c - a).y, -(c - a).x).normalized()
		var o3 := Vector3(out.x, out.y, 0)
		var wall := color.darkened(0.16)
		tris.append([Vector3(a.x, a.y, h), Vector3(c.x, c.y, h), Vector3(c.x, c.y, -h), o3, wall])
		tris.append([Vector3(a.x, a.y, h), Vector3(c.x, c.y, -h), Vector3(a.x, a.y, -h), o3, wall])
		if chamfer:
			var ia := inner[i]
			var ic := inner[j]
			var rim := color.lightened(0.14) if out.y > -0.3 else color.darkened(0.06)
			for f in [1.0, -1.0]:
				var e := (o3 + Vector3(0, 0, f)).normalized()
				tris.append([Vector3(a.x, a.y, h * f), Vector3(c.x, c.y, h * f), Vector3(ic.x, ic.y, lift * f), e, rim])
				tris.append([Vector3(a.x, a.y, h * f), Vector3(ic.x, ic.y, lift * f), Vector3(ia.x, ia.y, lift * f), e, rim])
	for f in [1.0, -1.0]:
		for t in range(0, cap.size(), 3):
			var q0 := face_pts[cap[t]]
			var q1 := face_pts[cap[t + 1]]
			var q2 := face_pts[cap[t + 2]]
			tris.append([Vector3(q0.x, q0.y, lift * f), Vector3(q1.x, q1.y, lift * f), Vector3(q2.x, q2.y, lift * f), Vector3(0, 0, f), color])
	var layer := "glow" if glow else "solid"
	var st: SurfaceTool = b[layer]
	for t in tris:
		var v0: Vector3 = t[0]
		var v1: Vector3 = t[1]
		var v2: Vector3 = t[2]
		var normal := (v1 - v0).cross(v2 - v0)
		if normal.length_squared() < 1.0e-14:
			continue
		normal = normal.normalized()
		if normal.dot(t[3]) < 0.0:
			normal = -normal
		normal = (basis * normal).normalized()
		for v in [v0, v1, v2]:
			st.set_color(t[4])
			st.set_normal(normal)
			st.add_vertex(at + basis * v)
		b[layer + "_count"] += 3


static func _mw_ngon(radius: float, sides: int, start := 0.0) -> Array:
	var out := []
	for k in sides:
		var a := deg_to_rad(start) + TAU * k / float(sides)
		out.append_array([cos(a) * radius, sin(a) * radius])
	return out


static func _mw_scale(flat: Array, k: Vector2, origin := Vector2.ZERO) -> Array:
	var out := []
	for i in range(0, flat.size() - 1, 2):
		out.append_array([origin.x + (float(flat[i]) - origin.x) * k.x, origin.y + (float(flat[i + 1]) - origin.y) * k.y])
	return out


static func _mw_grow(flat: Array, d: float) -> Array:
	var pts: Array[Vector2] = []
	for i in range(0, flat.size() - 1, 2):
		pts.append(Vector2(float(flat[i]), float(flat[i + 1])))
	var n := pts.size()
	var area := 0.0
	for i in n:
		area += pts[i].cross(pts[(i + 1) % n])
	var turn := 1.0 if area > 0.0 else -1.0
	var out := []
	for i in n:
		var p0 := pts[(i - 1 + n) % n]
		var p1 := pts[i]
		var p2 := pts[(i + 1) % n]
		var n1 := Vector2((p1 - p0).y, -(p1 - p0).x).normalized() * turn
		var n2 := Vector2((p2 - p1).y, -(p2 - p1).x).normalized() * turn
		var m := (n1 + n2).normalized() if (n1 + n2).length() > 0.01 else n1
		var q := p1 + m * minf(d / maxf(0.35, m.dot(n1)), d * 2.5)
		out.append_array([q.x, q.y])
	return out


static func _mw_band(b: Dictionary, c: Vector3, r_out: float, r_in: float, thick: float, bevel: float, color: Color, glow := false, basis := Basis.IDENTITY, steps := 12) -> void:
	for half in 2:
		var flat := []
		var a0 := PI * half
		for k in steps + 1:
			var a := a0 + PI * k / float(steps)
			flat.append_array([cos(a) * r_out, sin(a) * r_out])
		for k in range(steps, -1, -1):
			var a := a0 + PI * k / float(steps)
			flat.append_array([cos(a) * r_in, sin(a) * r_in])
		_mw_slab(b, flat, c, thick, bevel, color, glow, basis)


static func _mw_star(b: Dictionary, at: Vector3, r: float, color: Color, glow := true, wide := 0.62, thick := 0.1, bevel := 0.0, waist := 0.2, basis := Basis.IDENTITY) -> void:
	var w := r * waist
	var x := r * wide
	_mw_slab(b, [0, r, w, w, x, 0, w, -w, 0, -r, -w, -w, -x, 0, -w, w], at, thick, bevel, color, glow, basis)


static func _mw_core(b: Dictionary, p: Dictionary, at: Vector3, r: float, thick: float, basis := Basis.IDENTITY, ring := true, steps := 8) -> void:
	if ring:
		_mw_band(b, at, r * 1.45, r * 0.95, thick, r * 0.18, p.metal, false, basis, steps)
	_mw_slab(b, _mw_ngon(r, 12), at, thick, r * 0.12, p.hot, true, basis)
	_mw_slab(b, _mw_ngon(r * 0.72, 12), at, thick + r * 0.16, r * 0.08, p.glow, true, basis)
	_mw_star(b, at, r * 0.82, (p.glow as Color).lerp(Color.WHITE, 0.55), true, 0.7, thick + r * 0.34, 0.0, 0.2, basis)


static func _chest(b: Dictionary, p: Dictionary, cls: String) -> void:
	if cls in REGALIA:
		_rg_chest(b, p, cls)
		return
	var heavy := cls in HEAVY
	_s(b, [-0.118, 0.092, 0, 0.066, 0.118, 0.092, 0.096, -0.07, 0, -0.112, -0.096, -0.07], Vector3(0, 0, 0.068), 0.024, p.dark)
	_s(b, [-0.074, -0.052, 0, -0.082, 0.074, -0.052, 0.054, -0.086, 0, -0.118, -0.054, -0.086], Vector3(0, 0, 0.074), 0.02, p.main)
	_s(b, [-0.092, -0.008, 0, -0.04, 0.092, -0.008, 0.08, -0.05, 0, -0.08, -0.08, -0.05], Vector3(0, 0, 0.08), 0.02, p.deep)
	var collar := 0.2 if cls in ["mage", "priest", "darklord"] else (0.17 if heavy else 0.15)
	for s in [-1.0, 1.0]:
		_s(b, [s * 0.006, 0.066, s * 0.112, 0.092, s * 0.102, 0.004, s * 0.052, -0.03, s * 0.006, -0.012], Vector3(0, 0, 0.084), 0.028, p.main)
		_l(b, [s * 0.006, -0.012, 0.106, s * 0.052, -0.03, 0.104, s * 0.102, 0.004, 0.098], 0.0042, p.metal)
		_l(b, [s * 0.08, -0.05, 0.096, 0, -0.08, 0.1], 0.0036, p.metal)
		_s(b, [s * 0.05, 0.076, s * 0.092, 0.09, s * (collar - 0.04), collar, s * 0.074, 0.118], Vector3(0, 0, 0.05), 0.014, p.metal)
		_s(b, [s * 0.06, 0.07, s * 0.096, 0.084, s * (collar - 0.05), collar - 0.028, s * 0.076, 0.1], Vector3(0, 0, 0.062), 0.012, p.main)
	_sign(b, p, cls, Vector3(0, 0.03, 0.118))
	_r(b, Vector3(0, 0.03, 0.124), 0.036, 0.008, p.metal)
	_star4(b, Vector3(0, 0.03, 0.13), 0.058, p.hot, true, 0.68)
	_p(b, MeshKit.sphere_low(), p.glow, Vector3(0, 0.03, 0.134), Vector3(0.03, 0.03, 0.016), Vector3.ZERO, true)
	_s(b, [-0.1, 0.086, 0.1, 0.086, 0.084, -0.05, 0, -0.085, -0.084, -0.05], Vector3(0, 0, -0.1), 0.014, p.deep)
	if cls == "mechanic":
		GearedHammer.emblem(b, Vector3(0, 0.02, -0.118), 0.12, _brass(p), p.glow, 0.016, 10)
	if cls == "assassin":
		_r(b, Vector3(0, 0.095, -0.004), 0.085, 0.03, p.dark, Vector3(-12, 0, 0))
		for s in [-1.0, 1.0]:
			var long := 0.36 if s > 0.0 else 0.25
			_sb(b, [-0.03, 0, 0.03, 0, 0.034, -long + 0.03, s * 0.012, -long, -0.034, -long + 0.03], Vector3(s * 0.035, 0.09, -0.112), 0.006, p.dark, Basis(Vector3.BACK, s * 0.12) * Basis(Vector3.RIGHT, 0.18))
			_sb(b, [-0.016, 0, 0.016, 0, 0.018, -long + 0.05, -0.018, -long + 0.05], Vector3(s * 0.035, 0.07, -0.118), 0.004, p.main, Basis(Vector3.BACK, s * 0.12) * Basis(Vector3.RIGHT, 0.18))
		return
	var length := 0.24 if heavy else 0.2
	for s in [-1.0, 1.0]:
		_s(b, [-0.045, 0.06, 0.045, 0.06, 0.05, -length + 0.05, s * 0.03, -length, -0.05, -length + 0.05], Vector3(s * 0.066, 0, -0.108), 0.006, p.main)
		_l(b, [s * 0.108, 0.05, -0.114, s * 0.114, -length + 0.05, -0.114, s * 0.096, -length, -0.114], 0.004, p.metal)
		_star4(b, Vector3(s * 0.066, -length + 0.09, -0.116), 0.022, p.glow, true, 0.8)


static func _sign(b: Dictionary, p: Dictionary, cls: String, c: Vector3) -> void:
	match cls:
		"warrior":
			_s(b, [0, 0.082, 0.07, 0, 0, -0.095, -0.07, 0], c + Vector3(0, 0, -0.008), 0.008, GA_GOLD)
			_s(b, [0, 0.062, 0.052, 0, 0, -0.072, -0.052, 0], c + Vector3(0, 0, -0.004), 0.008, p.deep)
			for s in [-1.0, 1.0]:
				_ga_kranok(b, c + Vector3(s * 0.04, -0.03, -0.006), 0.15, 0.07, -s * 0.5, GA_GOLD, s, false, 0.008)
				_flame(b, c + Vector3(s * 0.052, -0.012, 0.002), 0.085, 0.034, -s * 0.5, p.hot, -s, 0.004)
			_s(b, [-0.1, 0.0, 0, -0.058, 0.1, 0.0, 0.1, -0.026, 0, -0.088, -0.1, -0.026], c + Vector3(0, -0.04, -0.01), 0.008, GA_GOLD)
		"defender":
			_s(b, [-0.078, 0.058, 0.078, 0.058, 0.072, -0.03, 0, -0.112, -0.072, -0.03], c + Vector3(0, 0, -0.004), 0.008, p.metal)
			_s(b, [-0.062, 0.046, 0.062, 0.046, 0.057, -0.026, 0, -0.092, -0.057, -0.026], c + Vector3(0, 0, 0.0), 0.008, p.main)
			_l(b, [0, -0.04, 0.008, 0, -0.1, 0.004], 0.004, p.hot, true)
		"darklord":
			for s in [-1.0, 1.0]:
				_s(b, [s * 0.02, -0.01, s * 0.07, 0.0, s * 0.112, 0.06, s * 0.104, 0.13, s * 0.088, 0.064, s * 0.05, 0.026, s * 0.018, 0.02], c + Vector3(0, -0.02, -0.004), 0.01, p.metal)
				_l(b, [s * 0.04, -0.014, 0.006, s * 0.09, 0.03, 0.004, s * 0.1, 0.1, 0.002], 0.0035, p.hot, true)
			_crystal(b, c + Vector3(0, -0.055, 0.004), 0.03, 0.06, p.hot)
		"lancer":
			_s(b, [-0.022, 0.03, 0, 0.12, 0.022, 0.03, 0, 0.012], c + Vector3(0, 0, -0.004), 0.008, p.metal)
			for s in [-1.0, 1.0]:
				_s(b, [0, 0, s * 0.05, -0.012, s * 0.04, -0.03, s * 0.1, -0.07, s * 0.03, -0.045, s * 0.04, -0.028, 0, -0.016], c + Vector3(s * 0.02, -0.004, -0.002), 0.008, p.hot, true)
		"muaythai":
			_flame(b, c + Vector3(0, -0.03, -0.004), 0.16, 0.062, 0.0, p.hot, 1.0, 0.008)
			for s in [-1.0, 1.0]:
				_ga_kranok(b, c + Vector3(s * 0.036, -0.036, -0.002), 0.14, 0.066, -s * 0.6, GA_GOLD, s, false, 0.008)
				_flame(b, c + Vector3(s * 0.05, -0.02, 0.005), 0.08, 0.032, -s * 0.6, p.glow, -s, 0.004)
				for k in 2:
					_s(b, [0, 0, s * 0.05, 0.02, s * 0.058, -0.002, s * 0.008, -0.02], c + Vector3(s * 0.052, -0.078 - k * 0.032, -0.008), 0.006, p.dark)
		"mechanic":
			GearedHammer.emblem(b, c + Vector3(0, 0, -0.006), 0.13, _brass(p), Color(0, 0, 0, 0), 0.012, 10)
			_r(b, c + Vector3(0, 0, 0.0), 0.046, 0.008, p.hot, Vector3(90, 0, 0), true)
		"archer":
			for s in [-1.0, 1.0]:
				for k in 3:
					_fin(b, c + Vector3(s * 0.026, -0.004 - 0.014 * k, -0.002 - 0.002 * k), 0.125 - 0.02 * k, 0.046, -s * (0.95 + 0.36 * k), GA_GOLD if k != 1 else p.glow, k == 1, 0.006)
			_ga_leaf(b, c + Vector3(0, -0.03, -0.006), 0.056, 0.085, PI, GA_GOLD, p.main, 0.008)
		"assassin":
			for s in [-1.0, 1.0]:
				_s(b, [-0.014, -0.08, 0, -0.1, 0.014, -0.08, 0.012, 0.07, 0, 0.11, -0.012, 0.07], c + Vector3(0, 0, -0.006), 0.008, p.metal, false, s * 0.72)
				_l(b, [s * 0.05, 0.072, 0.002, s * -0.05, -0.05, 0.002], 0.0032, p.hot, true)
			for s in [-1.0, 1.0]:
				_s(b, [-0.03, 0, 0, 0.008, 0.03, 0, 0, -0.008], c + Vector3(0, 0, -0.004) + Vector3(sin(s * 0.72), -cos(s * 0.72), 0) * -0.06, 0.006, p.dark, false, s * 0.72)
		"mage":
			for s in [-1.0, 1.0]:
				_arc(b, c + Vector3(0, -s * 0.0675, 0), 0.1125, 90.0 * s - 53.1, 90.0 * s + 53.1, 0.007, p.metal, false, 14)
				_arc(b, c + Vector3(0, -s * 0.0675, 0.002), 0.1, 90.0 * s - 46.0, 90.0 * s + 46.0, 0.003, p.glow, true, 12)
				_s(b, [0, 0.006, s * 0.022, 0, 0, -0.006], c + Vector3(s * 0.1, 0, 0), 0.004, p.metal)
			_r(b, c + Vector3(0, 0, 0.002), 0.052, 0.006, p.hot, Vector3(90, 0, 0), true)
		"priest":
			for s in [-1.0, 1.0]:
				_l(b, [s * 0.098, 0.082, 0.106, 0, 0.03, 0.114, -s * 0.09, -0.06, 0.104], 0.005, GA_GOLD)
			_s(b, [0, 0.07, 0.066, 0, 0, -0.092, -0.066, 0], c + Vector3(0, 0, -0.008), 0.008, GA_GOLD)
			_s(b, [0, 0.052, 0.05, 0, 0, -0.07, -0.05, 0], c + Vector3(0, 0, -0.004), 0.008, GA_PEARL)
			for k in [-1, 1, 0]:
				_ga_leaf(b, c + Vector3(k * 0.03, 0.036 - absf(k) * 0.012, -0.012 + (0.004 if k == 0 else 0.0)), 0.05, 0.085 - absf(k) * 0.02, -k * 0.7, GA_GOLD, GA_PEARL, 0.006)
		"summoner":
			for s in [-1.0, 1.0]:
				_l(b, [c.x, c.y - 0.1, c.z, c.x + s * 0.052, c.y - 0.08, c.z, c.x + s * 0.076, c.y - 0.03, c.z, c.x + s * 0.064, c.y + 0.03, c.z, c.x + s * 0.034, c.y + 0.062, c.z], 0.0095, GA_GOLD)
				_ga_leaf(b, c + Vector3(s * 0.04, 0.05, 0.002), 0.044, 0.07, s * 0.5, GA_GOLD, p.main, 0.007)
				_fin(b, c + Vector3(s * 0.066, 0.02, -0.004), 0.066, 0.032, -s * 0.9, p.glow, true, 0.005)
			_ga_gem(b, c + Vector3(0, -0.085, 0.0), 0.026, 0.034, p.glow)
		"lunar":
			for k in [-1, 0, 1]:
				_ga_leaf(b, c + Vector3(k * 0.03, -0.062, -0.01), 0.046, 0.064 - absf(k) * 0.012, PI + k * 0.6, GA_GOLD, GA_PEARL, 0.006)
			_moon(b, c + Vector3(0, 0.0, -0.006), 0.115, GA_GOLD, false, -90.0, 0.014)
			_ga_moon(b, c + Vector3(0, 0.0, -0.002), 0.095, p.glow, true, -90.0, 0.008)
			for s in [-1.0, 1.0]:
				_star4(b, c + Vector3(s * 0.098, 0.07, 0), 0.02, p.glow, true, 0.7)
		"bard":
			for s in [-1.0, 1.0]:
				var n := c + Vector3(s * 0.07, -0.03 + (0.02 if s > 0.0 else 0.0), 0)
				_p(b, MeshKit.sphere_low(), p.hot, n, Vector3(0.034, 0.024, 0.014), Vector3(0, 0, 24), true)
				_l(b, [n.x + 0.014, n.y + 0.006, n.z, n.x + 0.014, n.y + 0.08, n.z], 0.004, p.metal)
				_s(b, [0, 0, 0.03, -0.02, 0.026, -0.036, 0, -0.018], Vector3(n.x + 0.016, n.y + 0.08, n.z), 0.005, p.metal)
		"gunslinger":
			_r(b, c + Vector3(0, 0, 0), 0.07, 0.009, GA_GOLD)
			for k in 4:
				var a := TAU * float(k) / 4.0
				_s(b, [-0.008, 0, 0, 0.05, 0.008, 0], c + Vector3(-sin(a), cos(a), 0) * 0.052 + Vector3(0, 0, 0.002), 0.006, p.hot, true, a)
			for s in [-1.0, 1.0]:
				_ga_zap(b, c + Vector3(s * 0.058, 0.0, -0.004), 0.12, 0.05, -s * 0.85, GA_GOLD, s, false, 0.007)


static func _pauldron(b: Dictionary, p: Dictionary, cls: String, side: float) -> void:
	if cls in REGALIA:
		_rg_pauldron(b, p, cls, side)
		return
	var k: float = {"warrior": 1.45, "defender": 1.5, "darklord": 1.45, "lancer": 1.15, "mechanic": 1.1, "muaythai": 0.94}.get(cls, 0.86)
	var o := Vector3(side * maxf(0.0, k - 1.0) * 0.07, maxf(0.0, k - 1.0) * -0.02, 0)
	var lames := [[p.deep, Vector3(0.024, -0.014, 0), Vector3(0.17, 0.07, 0.152), -32.0], [p.main, Vector3(0.012, 0.008, 0), Vector3(0.148, 0.086, 0.136), -18.0],
		[(p.main as Color).lightened(0.14), Vector3(0, 0.03, 0), Vector3(0.108, 0.076, 0.104), -8.0]]
	if k > 1.2:
		lames.push_front([(p.deep as Color).darkened(0.15), Vector3(0.04, -0.04, 0), Vector3(0.18, 0.06, 0.162), -46.0])
	for lame in lames:
		var at: Vector3 = lame[1]
		_p(b, MeshKit.hemisphere(), lame[0], Vector3(side * at.x, at.y, at.z) * k + o, (lame[2] as Vector3) * k, Vector3(0, 0, side * float(lame[3])))
	_r(b, Vector3(side * 0.012, 0.01, 0) * k + o, 0.071 * k, 0.012, p.metal, Vector3(0, 0, side * -18))
	match cls:
		"warrior":
			_flame(b, Vector3(side * 0.04, 0.05, -0.03) + o, 0.22, 0.09, -side * 0.45, p.hot, side, 0.012)
			for i in 3:
				_ga_leaf(b, Vector3(side * (0.02 + 0.05 * i), 0.055 - 0.02 * i, -0.004 + 0.022 * i) + o, 0.11 - 0.014 * i, 0.2 - 0.04 * i, -side * (0.3 + 0.45 * i), GA_GOLD, p.main, 0.013)
		"defender":
			var tilt := Basis(Vector3.BACK, side * deg_to_rad(-58.0)) * Basis(Vector3.UP, side * 0.35)
			var at := Vector3(side * 0.13, -0.035, 0.01) + o
			var face := tilt * Vector3.UP
			_p(b, MeshKit.cylinder(), p.main, at, Vector3(0.2, 0.024, 0.2), tilt.get_euler() * 180.0 / PI)
			_p(b, MeshKit.torus(), p.metal, at + face * 0.008, Vector3(0.2, 0.024, 0.2), tilt.get_euler() * 180.0 / PI)
			_star_b(b, at + face * 0.016, 0.06, p.hot, tilt * Basis(Vector3.RIGHT, -PI * 0.5))
			_s(b, [0, -0.012, side * 0.05, 0.03, side * 0.1, 0.12, side * 0.044, 0.064, 0, 0.03], Vector3(side * 0.02, 0.07, -0.01) + o, 0.014, p.metal)
		"darklord":
			for i in 3:
				_spike(b, Vector3(side * (0.05 + 0.03 * i), 0.05 - 0.03 * i, 0.03 - 0.035 * i) + o, Vector2(side * (0.5 + 0.35 * i), 1.0), 0.16 - 0.03 * i, 0.04, p.metal)
			for i in 2:
				_r(b, Vector3(side * (0.03 + 0.02 * i), -0.005 - 0.025 * i, 0) * k + o, (0.08 + 0.012 * i) * k, 0.006, p.hot, Vector3(0, 0, side * (-24.0 - 14.0 * i)), true)
		"lancer":
			for i in 2:
				_fin(b, Vector3(side * (0.05 + 0.03 * i), -0.01 - 0.03 * i, 0.03 - 0.02 * i), 0.13 - 0.02 * i, 0.07, -side * (1.9 + 0.3 * i), p.deep if i == 0 else p.main, false, 0.008)
			var bolt := [0, 0, 0.05, 0.06, 0.03, 0.066, 0.1, 0.17, 0.036, 0.086, 0.056, 0.08, 0.012, -0.004]
			_s(b, _mirror(_scaled(bolt, 1.45), side), Vector3(side * 0.02, 0.03, -0.02) + o, 0.014, p.metal)
			_s(b, _mirror(_scaled(bolt, 1.05), side), Vector3(side * 0.035, 0.055, -0.004) + o, 0.01, p.hot, true)
		"muaythai":
			_flame(b, Vector3(side * 0.075, 0.02, -0.02) + o, 0.15, 0.07, -side * 1.15, p.hot, side, 0.01)
			_ga_kranok(b, Vector3(side * 0.03, 0.028, -0.006) + o, 0.215, 0.118, -side * 0.5, p.dark, side, false, 0.01)
			_ga_kranok(b, Vector3(side * 0.034, 0.04, 0.004) + o, 0.185, 0.094, -side * 0.5, GA_GOLD, side, false, 0.012)
			_ga_kranok(b, Vector3(side * 0.034, 0.04, -0.016) + o, 0.185, 0.094, -side * 0.5, GA_GOLD, side, false, 0.012)
			_flame(b, Vector3(side * 0.05, 0.062, 0.018) + o, 0.11, 0.042, -side * 0.5, p.hot, -side, 0.005)
			for i in 2:
				_sb(b, [-0.013, 0, 0.013, 0, 0.016, -0.13 + 0.035 * i, 0, -0.11 + 0.035 * i, -0.016, -0.13 + 0.035 * i], Vector3(side * (0.085 + 0.012 * i), -0.03, 0.03 - 0.05 * i), 0.004, GA_GOLD if i == 0 else p.main, Basis(Vector3.BACK, side * (0.3 + 0.16 * i)))
		"mechanic":
			GearedHammer.emblem(b, Vector3(side * 0.07, 0.0, 0.07) + o, 0.13, _brass(p), p.glow, 0.022, 10)
			GearedHammer.emblem(b, Vector3(side * 0.01, 0.075, 0.03) + o, 0.08, p.metal, Color(0, 0, 0, 0), 0.02, 6)
			for i in 3:
				_p(b, MeshKit.sphere_low(), p.metal, Vector3(side * (0.11 - 0.03 * i), -0.03 + 0.025 * i, -0.04) + o, Vector3.ONE * 0.02)
		"archer":
			for i in 4:
				var fa := -side * (0.5 + 0.47 * i)
				var fat := Vector3(side * (0.02 + 0.012 * i), 0.05 - 0.014 * i, 0.03 - 0.014 * i)
				_fin(b, fat, 0.2 - 0.024 * i, 0.068, fa, GA_GOLD, false, 0.008)
				_fin(b, fat + Vector3(-sin(fa), cos(fa), 0) * 0.02 + Vector3(0, 0, 0.006), 0.14 - 0.02 * i, 0.04, fa, p.main if i % 2 == 0 else p.glow, i % 2 == 1, 0.006)
		"assassin":
			var roll := 35.0 if side > 0.0 else 145.0
			_p(b, TwinCrescents.crescent_mesh(0.34, 62.0, 14), p.dark, Vector3(side * -0.02, 0.0, -0.03) + o, Vector3(0.15, 0.15, 0.02), Vector3(0, 0, roll))
			_p(b, TwinCrescents.crescent_mesh(0.16, 56.0, 12), p.hot, Vector3(side * -0.02, 0.0, -0.02) + o, Vector3(0.155, 0.155, 0.012), Vector3(0, 0, roll), true)
			_fin(b, Vector3(side * 0.05, 0.0, 0.04), 0.12, 0.05, -side * 1.9, p.metal, false, 0.007)
		"mage":
			_s(b, _mirror([0, -0.02, 0.08, 0.0, 0.14, 0.1, 0.06, 0.032, 0, 0.024], side), Vector3(side * 0.02, 0.03, 0.0), 0.012, p.main)
			_l(b, _mirror([0.08, 0.0, 0.012, 0.14, 0.1, 0.012, 0.06, 0.032, 0.012], side), 0.004, p.metal)
			_crystal(b, Vector3(side * 0.13, 0.18, 0.0), 0.055, 0.15, p.hot)
			_r(b, Vector3(side * 0.13, 0.18, 0.0), 0.065, 0.006, p.metal, Vector3(70, 0, side * 20))
		"priest":
			for i in 3:
				var ra := -side * (0.5 + 0.5 * i)
				_s(b, [-0.014, 0, 0, 0.15 - 0.02 * i, 0.014, 0], Vector3(side * 0.03, 0.03, -0.016) + Vector3(-sin(ra), cos(ra), 0) * 0.06, 0.006, p.hot, true, ra)
				_ga_leaf(b, Vector3(side * (0.02 + 0.04 * i), 0.045 - 0.014 * i, -0.004 + 0.016 * i), 0.1 - 0.012 * i, 0.17 - 0.035 * i, -side * (0.22 + 0.5 * i), GA_GOLD, GA_PEARL, 0.011)
		"summoner":
			for i in 2:
				_fin(b, Vector3(side * (0.05 + 0.025 * i), 0.0 - 0.03 * i, 0.034 - 0.02 * i), 0.14 - 0.02 * i, 0.07, -side * (1.8 + 0.3 * i), GA_GOLD if i == 0 else p.deep, false, 0.008)
			for i in 3:
				_ga_leaf(b, Vector3(side * (0.02 + 0.04 * i), 0.045 - 0.014 * i, -0.006 + 0.016 * i), 0.1 - 0.012 * i, 0.18 - 0.04 * i, -side * (0.25 + 0.5 * i), GA_GOLD, p.main, 0.011)
			_ga_gem(b, Vector3(side * 0.045, 0.125, 0.012), 0.022, 0.03, p.glow)
		"lunar":
			_moon(b, Vector3(side * 0.09, 0.1, -0.01), 0.14, GA_GOLD, false, -90.0 + side * 20.0, 0.018)
			_ga_moon(b, Vector3(side * 0.09, 0.1, -0.004), 0.112, p.glow, true, -90.0 + side * 20.0, 0.008)
			_p(b, MeshKit.sphere_low(), GA_PEARL, Vector3(side * 0.085, 0.118, -0.006), Vector3.ONE * 0.042, Vector3.ZERO, true)
			for i in 2:
				_ga_leaf(b, Vector3(side * (0.04 + 0.04 * i), 0.02 - 0.012 * i, 0.03), 0.07, 0.1 - 0.015 * i, -side * (0.9 + 0.55 * i), GA_GOLD, GA_PEARL, 0.009)
		"bard":
			for i in 2:
				_fin(b, Vector3(side * 0.03, 0.05, -0.02 - 0.02 * i), 0.18 - 0.04 * i, 0.06, -side * (0.4 + 0.35 * i), p.main if i == 0 else p.metal, false, 0.007)
			for i in 2:
				_sb(b, [-0.012, 0, 0.012, 0, 0.016, -0.17 + 0.04 * i, 0, -0.15 + 0.04 * i, -0.016, -0.17 + 0.04 * i], Vector3(side * (0.09 + 0.02 * i), -0.01, 0.02 - 0.04 * i), 0.004, p.hot if i == 0 else p.metal, Basis(Vector3.BACK, side * (0.25 + 0.15 * i)), i == 0)
		"gunslinger":
			var at := Vector3(side * 0.04, -0.01, 0)
			_p(b, MeshKit.hemisphere(), (p.main as Color).darkened(0.3), at, Vector3(0.21, 0.07, 0.19), Vector3(0, 0, side * -40))
			for i in 6:
				var a := deg_to_rad(-75.0 + 30.0 * i)
				var root := at + Vector3(side * cos(a) * 0.06 + side * 0.05, -0.05 + sin(a) * 0.0, sin(a) * 0.09)
				_sb(b, [-0.01, 0, 0.01, 0, 0.006, -0.085, -0.006, -0.085], root, 0.004, (p.main as Color).darkened(0.3) if i % 2 == 0 else p.metal, Basis(Vector3.UP, side * (PI * 0.5) - a * side) * Basis(Vector3.BACK, side * 0.35))
			_s(b, _mirror([0, 0, 0.02, 0.026, 0.01, 0.026, 0.026, 0.06, 0.004, 0.034, 0.014, 0.034, -0.004, 0], side), Vector3(side * 0.04, 0.05, 0.06), 0.006, p.hot, true)
			_ga_zap(b, Vector3(side * 0.02, 0.03, -0.012), 0.25, 0.1, -side * 0.4, GA_GOLD, side, false, 0.013)
			_ga_zap(b, Vector3(side * 0.03, 0.05, -0.002), 0.16, 0.05, -side * 0.4, p.glow, side, true, 0.011)
			_ga_zap(b, Vector3(side * 0.07, 0.01, 0.012), 0.16, 0.075, -side * 1.05, GA_GOLD, side, false, 0.011)
	_star4(b, Vector3(side * 0.016, 0.04, 0.056) * k + o, 0.026, p.hot, true, 0.75)


static func _belt(b: Dictionary, p: Dictionary, cls: String) -> void:
	if cls in REGALIA:
		_rg_belt(b, p, cls)
		return
	_r(b, Vector3(0, 0.09, -0.005), 0.147, 0.04, p.dark, Vector3.ZERO)
	_r(b, Vector3(0, 0.103, -0.005), 0.15, 0.012, p.metal, Vector3.ZERO)
	var robed := cls in ROBED
	var heavy := cls in HEAVY
	var length := 0.22 if robed else (0.16 if heavy else 0.13)
	var tw := 0.05 if cls != "muaythai" else 0.07
	_s(b, [-tw + 0.01, 0.07, tw - 0.01, 0.07, tw, -length + 0.05, 0, -length, -tw, -length + 0.05], Vector3(0, 0, 0.122), 0.008, p.main)
	for s in [-1.0, 1.0]:
		_l(b, [s * (tw - 0.01), 0.07, 0.128, s * tw, -length + 0.05, 0.128, 0, -length, 0.128], 0.0036, p.metal)
		if robed:
			continue
		var lames := 2 if heavy else 1
		for i in lames:
			var sc := 1.0 + 0.22 * i if heavy else 1.0
			var at := Vector3(s * (0.098 + 0.012 * i), -0.03 * i, 0.1 - 0.004 * i)
			_s(b, [-0.044 * sc, 0.062, 0.044 * sc, 0.062, 0.04 * sc, -0.04, s * 0.012, -0.085 * sc, -0.04 * sc, -0.04], at, 0.012, p.main if heavy and i == 0 else p.deep, false, s * 0.12 * i)
			_l(b, [at.x + s * 0.04 * sc, at.y - 0.04, at.z + 0.008, at.x + s * 0.012, at.y - 0.085 * sc, at.z + 0.008, at.x - s * 0.04 * sc, at.y - 0.04, at.z + 0.008], 0.0034, p.metal)
	_s(b, [-0.034, 0, 0, 0.034, 0.034, 0, 0, -0.034], Vector3(0, 0.088, 0.14), 0.008, p.metal)
	_star4(b, Vector3(0, 0.088, 0.147), 0.03, p.hot, true, 0.9)
	_star4(b, Vector3(0, -length + 0.085, 0.131), 0.022, p.glow, true, 0.8)
	if robed:
		_coat(b, p, cls)
	match cls:
		"darklord":
			for i in 4:
				var yaw := deg_to_rad(180.0 + (float(i) - 1.5) * 34.0)
				var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.16)
				var at := Vector3(sin(yaw), 0, cos(yaw)) * 0.15 + Vector3(0, 0.08, -0.005)
				_sb(b, [-0.05, 0, 0.05, 0, 0.06, -0.3, 0.02, -0.26, 0, -0.34, -0.03, -0.27, -0.06, -0.31], at, 0.008, p.main if i % 3 == 0 else p.deep, basis)
				_l(b, _placed([0.06, -0.3, 0.01, 0.02, -0.26, 0.01, 0, -0.34, 0.01, -0.03, -0.27, 0.01, -0.06, -0.31, 0.01], at, basis), 0.004, p.hot, true)
			for s in [-1.0, 1.0]:
				_spike(b, Vector3(s * 0.14, 0.0, 0.09), Vector2(s, -0.3), 0.07, 0.022, p.metal)
		"muaythai":
			_r(b, Vector3(0, 0.07, -0.005), 0.152, 0.05, p.main, Vector3.ZERO)
			for s in [-1.0, 1.0]:
				_flame(b, Vector3(s * 0.11, -0.04, 0.09), 0.09, 0.05, s * 0.3, p.hot, s, 0.008)
				_ga_kranok(b, Vector3(s * 0.1, 0.055, 0.116), 0.1, 0.06, PI - s * 0.15, GA_GOLD, -s, false, 0.008)
				for i in 2:
					_s(b, [0, 0, s * 0.046, 0.02, s * 0.05, 0.002, s * 0.004, -0.02], Vector3(s * 0.012, 0.03 - 0.036 * i, 0.132), 0.004, p.dark)
			_r(b, Vector3(0, 0.047, -0.005), 0.155, 0.008, GA_GOLD, Vector3.ZERO)
		"mechanic":
			for s in [-1.0, 1.0]:
				_p(b, MeshKit.box(), p.deep, Vector3(s * 0.15, 0.04, 0.04), Vector3(0.05, 0.07, 0.06), Vector3(0, s * 30, 0))
				_p(b, MeshKit.box(), p.metal, Vector3(s * 0.15, 0.075, 0.04), Vector3(0.056, 0.014, 0.066), Vector3(0, s * 30, 0))
		"archer":
			for s in [-1.0, 1.0]:
				for i in 4:
					_fin(b, Vector3(s * (0.07 + 0.024 * i), 0.06, 0.1 - 0.02 * i), 0.16 - 0.015 * i, 0.05, PI + s * (0.18 + 0.2 * i), p.main if i % 2 == 0 else GA_GOLD, false, 0.007)
				_ga_kranok(b, Vector3(s * 0.03, 0.09, 0.142), 0.075, 0.04, -s * 1.35, GA_GOLD, -s, false, 0.007)
			_ga_gem(b, Vector3(0, -0.02, 0.134), 0.026, 0.04, p.glow)
		"warrior":
			for s in [-1.0, 1.0]:
				_ga_leaf(b, Vector3(s * 0.1, 0.055, 0.116), 0.074, 0.12, PI + s * 0.08, GA_GOLD, p.main, 0.009)
				_ga_kranok(b, Vector3(s * 0.03, 0.09, 0.142), 0.085, 0.045, -s * 1.3, GA_GOLD, s, false, 0.007)
			_ga_gem(b, Vector3(0, -0.02, 0.134), 0.028, 0.044, p.glow)
		"priest":
			_ga_chatra(b, Vector3(0, -0.14, 0.132), 0.082, 0.17, 0.006)
			for s in [-1.0, 1.0]:
				_ga_kranok(b, Vector3(s * 0.03, 0.09, 0.142), 0.075, 0.04, -s * 1.35, GA_GOLD, s, false, 0.007)
		"summoner":
			for s in [-1.0, 1.0]:
				_arc(b, Vector3(s * 0.064, 0.074, 0.14), 0.03, 90.0 - s * 80.0, 90.0 + s * 190.0, 0.007, GA_GOLD, false, 8)
			_ga_leaf(b, Vector3(0, 0.03, 0.13), 0.06, 0.11, PI, GA_GOLD, p.deep, 0.006)
			_ga_gem(b, Vector3(0, -0.03, 0.136), 0.026, 0.034, p.glow)
		"lunar":
			_ga_moon(b, Vector3(0, 0.02, 0.134), 0.062, GA_GOLD, false, -90.0, 0.01, 6)
			_p(b, MeshKit.sphere_low(), GA_PEARL, Vector3(0, 0.026, 0.138), Vector3(0.03, 0.03, 0.012), Vector3.ZERO, true)
			_ga_leaf(b, Vector3(0, -0.05, 0.13), 0.05, 0.09, PI, GA_GOLD, GA_PEARL, 0.006)
		"assassin":
			_r(b, Vector3(0, 0.06, -0.005), 0.152, 0.024, p.main, Vector3(0, 0, -8))
			for i in 2:
				_sb(b, [-0.016, 0, 0.016, 0, 0.018, -0.2 + 0.05 * i, 0, -0.18 + 0.05 * i, -0.018, -0.2 + 0.05 * i], Vector3(0.13 + 0.02 * i, 0.05, 0.06 - 0.03 * i), 0.005, p.main if i == 0 else p.dark, Basis(Vector3.UP, 0.9) * Basis(Vector3.BACK, 0.1 + 0.12 * i))
		"gunslinger":
			_r(b, Vector3(0, 0.03, -0.005), 0.158, 0.02, p.dark, Vector3(0, 0, 6))
			for i in 7:
				var a := deg_to_rad(-60.0 + 20.0 * i)
				_p(b, MeshKit.cylinder(), GA_GOLD, Vector3(sin(a) * 0.162, 0.03 + sin(a) * 0.016, cos(a) * 0.162 - 0.005), Vector3(0.014, 0.034, 0.014))
			for s in [-1.0, 1.0]:
				_ga_kranok(b, Vector3(s * 0.03, 0.09, 0.142), 0.075, 0.04, -s * 1.35, GA_GOLD, s, false, 0.007)
			_ga_gem(b, Vector3(0, -0.06, 0.134), 0.028, 0.05, p.glow)


static func _helm(b: Dictionary, p: Dictionary, cls: String) -> void:
	if cls in REGALIA:
		_rg_helm(b, p, cls)
		return
	_r(b, Vector3(0, 0.205, 0.01), 0.2, 0.03, p.metal, Vector3(-8, 0, 0))
	_r(b, Vector3(0, 0.226, 0.008), 0.197, 0.012, p.main, Vector3(-8, 0, 0))
	var c := Vector3(0, 0.27, -0.09)
	var radius := 0.3
	_arc(b, c, radius, -32.0, 212.0, 0.0105, p.metal, false, 24)
	_arc(b, c, radius - 0.03, -20.0, 200.0, 0.005, p.hot, true, 22)
	for k in 5:
		var a := deg_to_rad(90.0 + (float(k) - 2.0) * 45.0)
		var dir := Vector3(cos(a), sin(a), 0)
		var r := 0.07 if k == 2 else (0.05 if k % 2 == 0 else 0.036)
		_s(b, [-r * 0.26, 0, 0, r, r * 0.26, 0, 0, -r * 0.5], c + dir * (radius + 0.004), r * 0.12, p.hot if k % 2 == 0 else p.glow, true, a - PI * 0.5)
	for k in [-2, -1, 1, 2]:
		var a := deg_to_rad(30.0 * k)
		var h := 0.075 if absi(k) == 1 else 0.055
		var at := Vector3(sin(a) * 0.203, 0.222 + h * 0.5, cos(a) * 0.203 + 0.01)
		_p(b, MeshKit.prism(), p.metal, at - Vector3(sin(a), 0, cos(a)) * 0.005, Vector3(0.062, h + 0.012, 0.01), Vector3(-8, rad_to_deg(a), 0))
		_p(b, MeshKit.prism(), p.main, at, Vector3(0.046, h, 0.012), Vector3(-8, rad_to_deg(a), 0))
	_crest(b, p, cls)
	_s(b, [-0.022, 0, 0, 0.03, 0.022, 0, 0, -0.03], Vector3(0, 0.222, 0.212), 0.012, p.glow, true)


static func _crest(b: Dictionary, p: Dictionary, cls: String) -> void:
	var brow := Vector3(0, 0.235, 0.204)
	match cls:
		"warrior":
			_ga_leaf(b, brow + Vector3(0, -0.01, 0), 0.084, 0.19, 0.0, GA_GOLD, p.main, 0.014)
			_ga_gem(b, brow + Vector3(0, 0.03, 0.02), 0.026, 0.04, p.glow)
			for s in [-1.0, 1.0]:
				_ga_kranok(b, brow + Vector3(s * 0.046, -0.006, -0.008), 0.12, 0.058, -s * 0.5, GA_GOLD, s, false, 0.008)
				_ga_kranok(b, Vector3(s * 0.205, 0.17, 0.05), 0.16, 0.075, -s * 0.5, GA_GOLD, s, false, 0.01, Basis(Vector3.UP, s * 0.7))
		"lancer":
			_s(b, [-0.026, 0, 0, 0.17, 0.026, 0, 0, -0.02], brow, 0.014, p.metal)
			for s in [-1.0, 1.0]:
				_l(b, [s * 0.15, 0.24, 0.1, s * 0.215, 0.33, 0.1, s * 0.2, 0.43, 0.1], 0.014, p.main)
				_s(b, [s * 0.185, 0.42, s * 0.19, 0.5, s * 0.215, 0.425], Vector3(0, 0, 0.1), 0.012, p.metal)
		"defender":
			for k in [-1, 0, 1]:
				_s(b, [-0.028, 0, -0.028, 0.085 + (0.03 if k == 0 else 0.0), 0.028, 0.085 + (0.03 if k == 0 else 0.0), 0.028, 0], brow + Vector3(k * 0.06, -0.006, -absf(k) * 0.012), 0.012, p.main if k == 0 else p.metal)
			_star4(b, brow + Vector3(0, 0.055, 0.014), 0.03, p.hot, true, 0.8)
		"darklord":
			for k in 5:
				var x := (float(k) - 2.0) * 0.036
				_s(b, [-0.016, 0, 0, 0.17 - absf(float(k) - 2.0) * 0.045, 0.016, 0], brow + Vector3(x, 0, -absf(x) * 0.3), 0.012, p.main if k % 2 == 0 else p.metal)
			_crystal(b, brow + Vector3(0, 0.02, 0.018), 0.026, 0.05, p.hot)
			for s in [-1.0, 1.0]:
				_l(b, [s * 0.17, 0.25, 0.06, s * 0.26, 0.3, 0.05, s * 0.29, 0.4, 0.04], 0.016, p.deep)
				_s(b, [s * 0.272, 0.39, s * 0.3, 0.48, s * 0.306, 0.39], Vector3(0, 0, 0.04), 0.014, p.metal)
		"mechanic":
			GearedHammer.emblem(b, brow + Vector3(0, 0.06, 0.004), 0.062, p.main, p.hot, 0.014, 10)
			_r(b, brow + Vector3(0, 0.06, 0.004), 0.07, 0.008, p.metal)
		"muaythai":
			_flame(b, brow + Vector3(0, -0.004, -0.004), 0.17, 0.06, 0.0, p.hot, 1.0, 0.008)
			_ga_leaf(b, brow + Vector3(0, -0.012, 0.002), 0.07, 0.1, 0.0, GA_GOLD, p.main, 0.012)
			_ga_gem(b, brow + Vector3(0, 0.024, 0.02), 0.024, 0.034, p.glow)
			for s in [-1.0, 1.0]:
				_ga_leaf(b, Vector3(s * 0.125, 0.225, 0.15), 0.09, 0.11, -s * 0.4, GA_GOLD, p.hot, 0.012, Basis(Vector3.UP, s * 0.45))
			_l(b, [0, 0.2, -0.2, 0, 0.14, -0.27, 0, 0.02, -0.3], 0.012, p.main)
			_ga_leaf(b, Vector3(0, 0.03, -0.3), 0.04, 0.07, PI, GA_GOLD, p.hot, 0.008)
		"archer":
			_ga_leaf(b, brow + Vector3(0, -0.01, 0), 0.07, 0.15, 0.0, GA_GOLD, p.main, 0.012)
			_ga_gem(b, brow + Vector3(0, 0.03, 0.018), 0.024, 0.036, p.glow)
			for s in [-1.0, 1.0]:
				for k in 3:
					_fin(b, Vector3(s * (0.195 + 0.006 * k), 0.215 + 0.014 * k, 0.05 - 0.03 * k), 0.19 - 0.035 * k, 0.056, s * -(0.5 + 0.27 * k), GA_GOLD if k % 2 == 0 else p.main, false, 0.007)
		"mage":
			_crystal(b, brow + Vector3(0, 0.09, 0.0), 0.05, 0.22, p.hot, true, 45.0, 0.7)
			_r(b, brow + Vector3(0, 0.09, 0.0), 0.062, 0.006, p.metal, Vector3(70, 0, 20))
			_s(b, [-0.034, 0, 0, 0.05, 0.034, 0, 0, -0.016], brow + Vector3(0, -0.006, -0.004), 0.01, p.metal)
		"priest":
			for k in 5:
				var a := (float(k) - 2.0) * 0.42
				_s(b, [-0.012, 0, 0, 0.1 if k % 2 == 0 else 0.07, 0.012, 0], brow + Vector3(-sin(a) * 0.06, 0.03 + cos(a) * 0.06, -0.01), 0.005, p.hot, true, a)
			_ga_chatra(b, brow + Vector3(0, 0.012, 0), 0.12, 0.18, 0.012)
			_ga_gem(b, brow + Vector3(0, -0.004, 0.016), 0.024, 0.03, p.glow)
		"summoner":
			for k in [-2, 2, -1, 1, 0]:
				_ga_leaf(b, brow + Vector3(k * 0.022, -0.012, 0.004 - absf(k) * 0.004), 0.062, 0.17 - absf(k) * 0.035, -k * 0.4, GA_GOLD, p.main, 0.01)
			_ga_gem(b, brow + Vector3(0, 0.02, 0.02), 0.026, 0.034, p.glow)
		"assassin":
			_s(b, [-0.115, 0.0, -0.05, 0.03, 0, 0.012, 0.05, 0.03, 0.115, 0.0, 0.06, -0.026, -0.06, -0.026], Vector3(0, 0.214, 0.203), 0.01, p.dark)
			for s in [-1.0, 1.0]:
				_s(b, [s * 0.012, 0, s * 0.03, 0.06, s * 0.085, 0.155, s * 0.05, 0.05, s * 0.05, 0.0], brow, 0.012, p.metal)
				_l(b, [s * 0.034, 0.022, 0.012, s * 0.078, 0.14, 0.006], 0.003, p.hot, true)
		"bard":
			for s in [-1.0, 1.0]:
				_l(b, [s * 0.012, 0.235, 0.21, s * 0.04, 0.28, 0.206, s * 0.034, 0.33, 0.2, s * 0.05, 0.36, 0.196], 0.006, p.metal)
			_l(b, [-0.036, 0.338, 0.2, 0.036, 0.338, 0.2], 0.0045, p.metal)
			for x in [-0.014, 0.0, 0.014]:
				_l(b, [x, 0.24, 0.206, x, 0.335, 0.2], 0.002, p.main)
			for k in 3:
				_fin(b, Vector3(0.17 + k * 0.012, 0.26 + k * 0.02, -0.03 - k * 0.03), 0.2 - k * 0.025, 0.06, -(0.9 + k * 0.18), p.main if k % 2 == 0 else p.deep, false, 0.007)
		"gunslinger":
			_s(b, [-0.085, 0.0, 0, -0.022, 0.085, 0.0, 0.05, 0.05, 0, 0.022, -0.05, 0.05], brow + Vector3(0, 0.0, 0.004), 0.012, p.main)
			_ga_leaf(b, brow + Vector3(0, -0.012, 0.004), 0.09, 0.18, 0.0, GA_GOLD, p.deep, 0.01)
			_crystal(b, brow + Vector3(0, 0.07, 0.022), 0.042, 0.11, p.glow)
			for s in [-1.0, 1.0]:
				_ga_kranok(b, brow + Vector3(s * 0.05, -0.004, 0.0), 0.11, 0.05, -s * 0.55, GA_GOLD, s, false, 0.008)
				_ga_zap(b, Vector3(s * 0.205, 0.18, 0.05), 0.2, 0.08, -s * 0.6, GA_GOLD, s, false, 0.01, Basis(Vector3.UP, s * 0.6))
		"lunar":
			for k in [-1, 1, 0]:
				_ga_leaf(b, brow + Vector3(k * 0.03, -0.012, 0.0), 0.05, 0.075 - absf(k) * 0.015, -k * 0.75, GA_GOLD, GA_PEARL, 0.009)
			_ga_moon(b, brow + Vector3(0, 0.105, 0.0), 0.085, GA_GOLD, false, -90.0, 0.014)
			_ga_moon(b, brow + Vector3(0, 0.105, 0.006), 0.066, p.glow, true, -90.0, 0.01)
			_p(b, MeshKit.sphere_low(), GA_PEARL, brow + Vector3(0, 0.092, 0.008), Vector3(0.046, 0.046, 0.018), Vector3.ZERO, true)
		_:
			_s(b, [-0.03, 0, 0, 0.16, 0.03, 0, 0, -0.02], brow, 0.014, p.main)


static func _coat(b: Dictionary, p: Dictionary, cls: String) -> void:
	var cut: String = {"mage": "point", "priest": "straight", "summoner": "wave", "lunar": "moon", "bard": "wave", "gunslinger": "straight"}.get(cls, "straight")
	var color: Color = (p.main as Color).darkened(0.2) if cls == "gunslinger" else p.main
	var yaws := [62.0, 95.0, 128.0, 180.0, 232.0, 265.0, 298.0]
	if cls == "gunslinger":
		yaws = [62.0, 95.0, 128.0, 162.0, 198.0, 232.0, 265.0, 298.0]
	for yaw_deg in yaws:
		var yaw := deg_to_rad(yaw_deg)
		var back := absf(yaw_deg - 180.0) < 30.0
		var length := 0.34 if back else (0.3 if absf(yaw_deg - 180.0) < 70.0 else 0.26)
		var wt := 0.05 if cls != "gunslinger" or not back else 0.036
		var wb := wt + 0.022
		var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.2)
		var at := Vector3(sin(yaw) * 0.152, 0.08, cos(yaw) * 0.152 - 0.005)
		var hem: Array
		match cut:
			"point": hem = [wb, -length + 0.04, 0, -length - 0.01, -wb, -length + 0.04]
			"wave": hem = [wb, -length, wb * 0.5, -length + 0.026, 0, -length, -wb * 0.5, -length + 0.026, -wb, -length]
			"moon": hem = [wb, -length - 0.012, wb * 0.5, -length + 0.018, 0, -length + 0.03, -wb * 0.5, -length + 0.018, -wb, -length - 0.012]
			_: hem = [wb, -length, -wb, -length]
		_sb(b, [-wt, 0, wt, 0] + hem, at, 0.008, color, basis)
		var line: Array = []
		for i in range(0, hem.size(), 2):
			line += [hem[i], hem[i + 1], 0.009]
		_l(b, _placed(line, at, basis), 0.0055 if cls != "priest" else 0.009, p.metal)
		if cls in ["mage", "summoner", "lunar"]:
			var lit: Array = []
			for i in range(0, hem.size(), 2):
				lit += [float(hem[i]) * 0.92, float(hem[i + 1]) + 0.03, 0.01]
			_l(b, _placed(lit, at, basis), 0.0028, p.glow, true)
		if back and cls != "gunslinger":
			_star_b(b, at + basis * Vector3(0, -length + 0.07, 0.012), 0.03, p.glow, basis)
	if cls == "bard":
		for s in [-1.0, 1.0]:
			_sb(b, [-0.012, 0, 0.012, 0, 0.016, -0.24, 0, -0.21, -0.016, -0.24], Vector3(s * 0.06, 0.07, 0.135), 0.004, p.hot if s > 0.0 else p.metal, Basis(Vector3.BACK, s * 0.14), s > 0.0)


static func _boots(b: Dictionary, p: Dictionary, cls: String) -> void:
	if cls in REGALIA:
		_rg_boots(b, p, cls)
		return
	_r(b, Vector3(0, -0.025, 0), 0.067, 0.034, p.deep, Vector3.ZERO)
	_r(b, Vector3(0, -0.006, 0), 0.07, 0.01, p.metal, Vector3.ZERO)
	_s(b, [-0.05, 0.02, 0, 0.082, 0.05, 0.02, 0.038, -0.09, 0, -0.128, -0.038, -0.09], Vector3(0, 0, 0.058), 0.016, p.metal)
	_s(b, [-0.038, 0.018, 0, 0.066, 0.038, 0.018, 0.028, -0.084, 0, -0.114, -0.028, -0.084], Vector3(0, 0, 0.064), 0.016, p.main)
	_l(b, [0, 0.04, 0.081, 0, -0.1, 0.077], 0.0036, p.glow, true)
	_star4(b, Vector3(0, -0.012, 0.083), 0.022, p.hot, true, 0.8)
	match cls:
		"muaythai":
			for s in [-1.0, 1.0]:
				_flame(b, Vector3(s * 0.05, -0.07, -0.04), 0.1, 0.05, s * -0.5, p.hot, s, 0.007)
				_ga_kranok(b, Vector3(s * 0.062, -0.08, -0.01), 0.1, 0.05, s * -0.7, GA_GOLD, s, false, 0.007, Basis(Vector3.UP, s * 0.9))
			_ga_leaf(b, Vector3(0, 0.02, 0.076), 0.08, 0.1, 0.0, GA_GOLD, p.main, 0.012)
			return
		"archer":
			for s in [-1.0, 1.0]:
				for k in 3:
					_fin(b, Vector3(s * 0.066, -0.03 - 0.012 * k, -0.02), 0.12 - 0.02 * k, 0.04, -s * (1.0 + 0.3 * k), GA_GOLD if k % 2 == 0 else p.main, false, 0.006)
			_ga_leaf(b, Vector3(0, 0.09, 0.076), 0.08, 0.12, PI, GA_GOLD, p.main, 0.013)
			return
		"warrior":
			_ga_leaf(b, Vector3(0, 0.03, 0.074), 0.1, 0.12, 0.0, GA_GOLD, p.main, 0.014)
			for s in [-1.0, 1.0]:
				_ga_kranok(b, Vector3(s * 0.064, -0.09, -0.005), 0.1, 0.05, s * -0.7, GA_GOLD, s, false, 0.007, Basis(Vector3.UP, s * 0.9))
		"priest":
			for k in [-1, 1, 0]:
				_ga_leaf(b, Vector3(k * 0.026, 0.02, 0.076 - absf(k) * 0.006), 0.06, 0.11 - absf(k) * 0.025, -k * 0.6, GA_GOLD, GA_PEARL, 0.011)
		"summoner":
			for k in [-1, 1, 0]:
				_ga_leaf(b, Vector3(k * 0.026, 0.02, 0.076 - absf(k) * 0.006), 0.058, 0.11 - absf(k) * 0.03, -k * 0.55, GA_GOLD, p.main, 0.011)
		"gunslinger":
			_ga_leaf(b, Vector3(0, 0.03, 0.074), 0.09, 0.11, 0.0, GA_GOLD, p.main, 0.013)
			_star_b(b, Vector3(0, -0.085, -0.085), 0.05, GA_GOLD, Basis(Vector3.UP, PI * 0.5))
		"darklord":
			_spike(b, Vector3(0, 0.05, 0.07), Vector2(0, 1), 0.09, 0.03, p.metal)
		"lunar":
			_ga_moon(b, Vector3(0, 0.05, 0.082), 0.056, GA_GOLD, false, -90.0, 0.012, 6)
			_s(b, [0, 0.016, 0.012, 0, 0, -0.016, -0.012, 0], Vector3(0, 0.056, 0.088), 0.006, GA_PEARL, true)
		"warrior", "defender", "lancer", "mechanic":
			_s(b, [-0.056, 0, 0, 0.05, 0.056, 0, 0, -0.036], Vector3(0, 0.07, 0.07), 0.014, p.metal)
			_s(b, [-0.04, 0, 0, 0.036, 0.04, 0, 0, -0.026], Vector3(0, 0.07, 0.08), 0.012, p.main)
	var n := 2 if cls in HEAVY or cls in ["assassin", "lunar"] else 1
	for s in [-1.0, 1.0]:
		for k in n:
			_p(b, MeshKit.prism(), p.metal if k == 0 else p.main, Vector3(s * 0.068, -0.02 - 0.034 * k, -0.035 - 0.012 * k), Vector3(0.1 - 0.02 * k, 0.046, 0.008), Vector3(0, 90, 0))


static func _ring(b: Dictionary, p: Dictionary) -> void:
	_r(b, Vector3.ZERO, 0.024, 0.016, p.metal, Vector3(0, 0, 90))
	_r(b, Vector3.ZERO, 0.0255, 0.006, p.main, Vector3(0, 0, 90))
	_s(b, [-0.016, 0, 0, 0.02, 0.016, 0, 0, -0.02], Vector3(0, 0, 0.026), 0.006, p.main)
	_star4(b, Vector3(0, 0, 0.031), 0.019, p.hot, true, 0.85)
	_crystal(b, Vector3(0, 0, 0.034), 0.01, 0.016, p.glow)


static func _amulet(b: Dictionary, p: Dictionary) -> void:
	_l(b, [-0.075, 0.09, 0.053, -0.04, 0.019, 0.103, 0, -0.016, 0.116, 0.04, 0.019, 0.103, 0.075, 0.09, 0.053], 0.0038, p.metal)
	var c := Vector3(0, -0.02, 0.124)
	_r(b, c, 0.03, 0.006, p.metal)
	_p(b, MeshKit.cylinder(), p.main, c, Vector3(0.052, 0.006, 0.052), Vector3(90, 0, 0))
	_star4(b, c + Vector3(0, 0, 0.006), 0.04, p.hot, true, 0.7)
	_p(b, MeshKit.sphere_low(), p.glow, c + Vector3(0, 0, 0.01), Vector3(0.016, 0.016, 0.01), Vector3.ZERO, true)
	_s(b, [-0.008, 0, 0, 0.012, 0.008, 0, 0, -0.026], c + Vector3(0, -0.044, 0), 0.005, p.main)


static func _brass(p: Dictionary) -> Color:
	return (p.glow as Color).darkened(0.18)


static func _sb(b: Dictionary, flat: Array, at: Vector3, thick: float, color: Color, basis: Basis, glow := false) -> void:
	var layer := "glow" if glow else "solid"
	var st: SurfaceTool = b[layer]
	var points: Array[Vector2] = []
	var middle := Vector2.ZERO
	for i in range(0, flat.size() - 1, 2):
		points.append(Vector2(float(flat[i]), float(flat[i + 1])))
		middle += points[-1]
	middle /= float(points.size())
	for i in points.size():
		var a := Vector3(points[i].x, points[i].y, 0)
		var next := points[(i + 1) % points.size()]
		var c := Vector3(next.x, next.y, 0)
		for face in [-1.0, 1.0]:
			var peak := Vector3(middle.x, middle.y, face * thick)
			var v := [a, c, peak] if face > 0.0 else [c, a, peak]
			var normal: Vector3 = ((v[1] - v[0]).cross(v[2] - v[0])).normalized()
			if normal.z * face < 0.0:
				normal = -normal
			var shade := color.lightened(0.1) if i % 2 == 0 else color.darkened(0.08)
			for vertex in v:
				st.set_color(shade)
				st.set_normal(basis * normal)
				st.add_vertex(at + basis * vertex)
			b[layer + "_count"] += 3


static func _star_b(b: Dictionary, at: Vector3, r: float, color: Color, basis: Basis) -> void:
	var w := r * 0.17
	var x := r * 0.7
	_sb(b, [0, r, w, w, x, 0, w, -w, 0, -r, -w, -w, -x, 0, -w, w], at, r * 0.14, color, basis, true)


static func _moon(b: Dictionary, at: Vector3, r: float, color: Color, glow := false, roll := -90.0, deep := 0.0) -> void:
	_p(b, TwinCrescents.crescent_mesh(0.42, 118.0, 12), color, at, Vector3(r, r, deep if deep > 0.0 else r * 0.22), Vector3(0, 0, roll), glow)


static func _mirror(flat: Array, side: float) -> Array:
	var out := flat.duplicate()
	for i in range(0, out.size(), 2):
		out[i] = float(out[i]) * side
	return out


static func _scaled(flat: Array, k: float) -> Array:
	var out: Array = []
	for v in flat:
		out.append(float(v) * k)
	return out


static func _placed(flat: Array, at: Vector3, basis: Basis) -> Array:
	var out: Array = []
	for i in range(0, flat.size() - 2, 3):
		var v := at + basis * Vector3(float(flat[i]), float(flat[i + 1]), float(flat[i + 2]))
		out += [v.x, v.y, v.z]
	return out

const RG_GOLD := Color("ffc93c")
const RG_GOLD_DK := Color("c98a12")

const RG_GOLD_MID := Color("eaa91f")

const REGALIA: Array[String] = ["lancer", "mage", "assassin", "bard", "defender", "darklord", "mechanic"]


static func _rg_plate(b: Dictionary, flat: Array, at: Vector3, thick: float, face: Color, rim: Color, bevel := 0.008, basis := Basis.IDENTITY, glow := false) -> void:
	var pts := PackedVector2Array()
	for i in range(0, flat.size() - 1, 2):
		pts.append(Vector2(float(flat[i]), float(flat[i + 1])))
	var n := pts.size()
	var area := 0.0
	var mid := Vector2.ZERO
	for i in n:
		area += pts[i].cross(pts[(i + 1) % n])
		mid += pts[i]
	mid /= float(n)
	if area < 0.0:
		pts.reverse()
	var inner := pts
	var cap := PackedInt32Array()
	for attempt in 3:
		var w := bevel / float(1 << attempt)
		var moved := PackedVector2Array()
		for i in n:
			var p0 := pts[(i - 1 + n) % n]
			var p1 := pts[i]
			var p2 := pts[(i + 1) % n]
			var n1 := Vector2(-(p1 - p0).y, (p1 - p0).x).normalized()
			var n2 := Vector2(-(p2 - p1).y, (p2 - p1).x).normalized()
			var m := n1 + n2
			var d := n1 * w
			if m.length() > 0.01:
				m = m.normalized()
				d = m * (w / maxf(0.4, m.dot(n1)))
			if d.length() > w * 2.2:
				d = d.normalized() * w * 2.2
			moved.append(p1 + d)
		cap = Geometry2D.triangulate_polygon(moved)
		if not cap.is_empty():
			inner = moved
			break
	if cap.is_empty():
		cap = Geometry2D.triangulate_polygon(pts)
	var z := Vector3(0, 0, thick)
	var front := basis * Vector3.BACK
	for t in range(0, cap.size(), 3):
		var q0 := inner[cap[t]]
		var q1 := inner[cap[t + 1]]
		var q2 := inner[cap[t + 2]]
		_rw_tri(b, glow, face, at + basis * (Vector3(q0.x, q0.y, 0) + z), at + basis * (Vector3(q1.x, q1.y, 0) + z), at + basis * (Vector3(q2.x, q2.y, 0) + z), front)
	if inner == pts:
		return
	for i in n:
		var j := (i + 1) % n
		var out := Vector2((pts[j] - pts[i]).y, -(pts[j] - pts[i]).x).normalized()
		var tone := rim.lightened(0.16) if out.y > 0.3 else (rim if out.y > -0.3 else rim.darkened(0.14))
		_rw_quad(b, glow, tone, at + basis * Vector3(pts[i].x, pts[i].y, 0), at + basis * Vector3(pts[j].x, pts[j].y, 0),
			at + basis * (Vector3(inner[j].x, inner[j].y, 0) + z), at + basis * (Vector3(inner[i].x, inner[i].y, 0) + z), basis * Vector3(out.x * 0.6, out.y * 0.6, 1.0))


static func _rg_ring(b: Dictionary, c: Vector3, radius: float, half: float, color: Color, a0 := 0.0, a1 := 360.0, steps := 16, basis := Basis.IDENTITY, glow := false, lift := 0.0) -> void:
	var front := basis * Vector3.BACK
	for i in steps:
		var ua := deg_to_rad(lerpf(a0, a1, float(i) / float(steps)))
		var ub := deg_to_rad(lerpf(a0, a1, float(i + 1) / float(steps)))
		var da := Vector3(cos(ua), sin(ua), 0)
		var db := Vector3(cos(ub), sin(ub), 0)
		if lift <= 0.0:
			_rw_quad(b, glow, color, c + basis * (da * (radius - half)), c + basis * (da * (radius + half)), c + basis * (db * (radius + half)), c + basis * (db * (radius - half)), front)
			continue
		var up := Vector3(0, 0, lift)
		_rw_quad(b, glow, color.lightened(0.12), c + basis * (da * radius + up), c + basis * (da * (radius + half)), c + basis * (db * (radius + half)), c + basis * (db * radius + up), basis * (da + Vector3(0, 0, 1.0)))
		_rw_quad(b, glow, color.darkened(0.1), c + basis * (da * radius + up), c + basis * (da * (radius - half)), c + basis * (db * (radius - half)), c + basis * (db * radius + up), basis * (-da + Vector3(0, 0, 1.0)))


static func _rg_hoop(b: Dictionary, c: Vector3, radius: float, height: float, bulge: float, color: Color, basis := Basis.IDENTITY, steps := 14, lip := 0.0) -> void:
	var h := Vector3(0, height * 0.5, 0)
	for i in steps:
		var ua := TAU * float(i) / float(steps)
		var ub := TAU * float(i + 1) / float(steps)
		var da := Vector3(sin(ua), 0, cos(ua))
		var db := Vector3(sin(ub), 0, cos(ub))
		var out := basis * (da + db)
		_rw_quad(b, false, color.lightened(0.12), c + basis * (da * radius + h), c + basis * (db * radius + h), c + basis * (db * (radius + bulge)), c + basis * (da * (radius + bulge)), out + basis * Vector3.UP)
		_rw_quad(b, false, color.darkened(0.1), c + basis * (da * radius - h), c + basis * (db * radius - h), c + basis * (db * (radius + bulge)), c + basis * (da * (radius + bulge)), out - basis * Vector3.UP)
		if lip > 0.0:
			_rw_quad(b, false, color.lightened(0.05), c + basis * (da * radius + h), c + basis * (db * radius + h), c + basis * (db * (radius - lip) + h), c + basis * (da * (radius - lip) + h), basis * Vector3.UP)


static func _rg_kranok(w: float, h: float, side := 1.0) -> Array:
	var u := [-0.5, 0.0, 0.5, 0.0, 0.74, 0.26, 0.52, 0.56, 0.62, 0.76, 0.86, 1.0, 0.1, 0.8, -0.34, 0.5, -0.6, 0.22]
	var out := []
	for i in range(0, u.size(), 2):
		out.append_array([float(u[i]) * w * side, float(u[i + 1]) * h])
	return out


static func _rg_feather(w: float, length: float) -> Array:
	return [0.0, 0.0, -w * 0.5, length * 0.3, -w * 0.42, length * 0.72, 0.0, length, w * 0.36, length * 0.66, w * 0.34, length * 0.2]


static func _rg_at(flat: Array, to: Vector2, angle := 0.0) -> Array:
	var out := []
	var co := cos(angle)
	var si := sin(angle)
	for i in range(0, flat.size() - 1, 2):
		var x := float(flat[i])
		var y := float(flat[i + 1])
		out.append_array([to.x + x * co - y * si, to.y + x * si + y * co])
	return out


static func _rg_sun(r_out: float, r_in: float, points: int, a0 := 90.0, sweep := 360.0) -> Array:
	var out := []
	var n := points * 2
	var last := n if sweep < 359.0 else n - 1
	for i in last + 1:
		var a := deg_to_rad(a0 - sweep * 0.5 + sweep * float(i) / float(n))
		var r := r_in if i % 2 == 0 else r_out
		out.append_array([cos(a) * r, sin(a) * r])
	return out


static func _rg_gem(b: Dictionary, p: Dictionary, at: Vector3, r: float, basis := Basis.IDENTITY, tall := 1.35) -> void:
	var loz := [0.0, r * tall, r, 0.0, 0.0, -r * tall, -r, 0.0]
	_rg_plate(b, _mw_scale(loz, Vector2(1.6, 1.45)), at, r * 0.3, RG_GOLD_MID, RG_GOLD, r * 0.42, basis)
	_sb(b, loz, at + basis * Vector3(0, 0, r * 0.3), r * 0.5, p.hot, basis, true)
	_sb(b, _scaled(loz, 0.42), at + basis * Vector3(0, 0, r * 0.62), r * 0.3, (p.glow as Color).lerp(Color.WHITE, 0.65), basis, true)


static func _rg_flank(side: float, yaw := 0.0) -> Basis:
	return Basis(Vector3.UP, side * yaw) * Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(side, 0, 0))


static func _rg_chest(b: Dictionary, p: Dictionary, cls: String) -> void:
	var g := RG_GOLD
	_s(b, [-0.118, 0.092, 0, 0.066, 0.118, 0.092, 0.096, -0.07, 0, -0.112, -0.096, -0.07], Vector3(0, 0, 0.066), 0.02, p.dark)
	_rg_plate(b, [-0.09, -0.012, 0, -0.046, 0.09, -0.012, 0.076, -0.082, 0, -0.122, -0.076, -0.082], Vector3(0, 0, 0.076), 0.014, p.deep, g, 0.007)
	for s in [-1.0, 1.0]:
		_rg_plate(b, [s * 0.003, 0.072, s * 0.118, 0.096, s * 0.108, 0.0, s * 0.052, -0.038, s * 0.003, -0.018], Vector3(0, 0, 0.084), 0.02, p.main, g, 0.008)
	_rg_plate(b, [-0.132, 0.108, -0.12, 0.066, -0.088, 0.04, -0.05, 0.064, 0, 0.034, 0.05, 0.064, 0.088, 0.04, 0.12, 0.066, 0.132, 0.108, 0.062, 0.09, 0, 0.076, -0.062, 0.09],
		Vector3(0, 0, 0.1), 0.012, (p.main as Color).lightened(0.2), g, 0.009)
	var stand: float = {"mage": 0.19, "darklord": 0.185, "lancer": 0.165, "defender": 0.16, "mechanic": 0.155, "bard": 0.14}.get(cls, 0.0)
	if stand > 0.0:
		for s in [-1.0, 1.0]:
			_rg_plate(b, [s * 0.05, 0.078, s * 0.1, 0.094, s * (stand - 0.034), stand, s * 0.072, 0.118], Vector3(0, 0, 0.05), 0.012, p.main, g, 0.007)
	_rg_sign(b, p, cls, Vector3(0, -0.02, 0.107))
	var back := Basis(Vector3.UP, PI)
	_rg_plate(b, [-0.104, 0.09, 0, 0.074, 0.104, 0.09, 0.088, -0.046, 0, -0.09, -0.088, -0.046], Vector3(0, 0, -0.096), 0.014, p.main, g, 0.009, back)
	_rg_plate(b, [-0.03, 0.03, 0, 0.066, 0.03, 0.03, 0, -0.06], Vector3(0, 0, -0.11), 0.008, p.deep, g, 0.006, back)
	_star_b(b, Vector3(0, 0.022, -0.12), 0.026, p.glow, back)
	if cls == "assassin":
		_rg_hoop(b, Vector3(0, 0.095, -0.004), 0.082, 0.036, 0.01, p.dark, Basis(Vector3.RIGHT, deg_to_rad(-12.0)), 10)
		for s in [-1.0, 1.0]:
			var long := 0.36 if s > 0.0 else 0.25
			_rg_plate(b, [-0.03, 0, 0.03, 0, 0.034, -long + 0.04, -s * 0.014, -long, -0.034, -long + 0.04], Vector3(s * 0.035, 0.09, -0.112), 0.006, p.main, g, 0.006, Basis(Vector3.BACK, s * 0.12) * Basis(Vector3.RIGHT, 0.18) * back)
		return
	var length := 0.24 if cls in HEAVY else 0.2
	for s in [-1.0, 1.0]:
		_rg_plate(b, _mirror([-0.03, 0.0, 0.034, 0.0, 0.056, -length + 0.1, 0.082, -length + 0.07, 0.04, -length, -0.016, -length + 0.07], -s), Vector3(s * 0.052, 0.0, -0.104), 0.006, p.deep, g, 0.007, Basis(Vector3.BACK, -s * 0.1) * back)


static func _rg_sign(b: Dictionary, p: Dictionary, cls: String, c: Vector3) -> void:
	var g := RG_GOLD
	var gd := RG_GOLD_MID
	match cls:
		"lancer":
			for v in [1.0, -0.78]:
				var k := absf(v)
				_rg_plate(b, [-0.013 * k, v * 0.016, 0, v * 0.094, 0.013 * k, v * 0.016, 0, v * 0.004], c, 0.012, p.metal, g, 0.005)
				for s in [-1.0, 1.0]:
					_rg_plate(b, [s * 0.014 * k, v * 0.01, s * 0.044 * k, v * 0.02, s * 0.056 * k, v * 0.05, s * 0.03 * k, v * 0.082, s * 0.036 * k, v * 0.05, s * 0.03 * k, v * 0.032, s * 0.012 * k, v * 0.026],
						c + Vector3(0, 0, -0.002), 0.01, gd, g, 0.005)
			_l(b, [0, c.y + 0.03, c.z + 0.014, 0, c.y + 0.08, c.z + 0.008], 0.0028, p.glow, true)
			_rg_gem(b, p, c + Vector3(0, 0, 0.006), 0.017)
		"mage":
			_rg_plate(b, [0, -0.07, 0.03, -0.03, 0.04, 0.012, 0.028, 0.05, 0, 0.088, -0.028, 0.05, -0.04, 0.012, -0.03, -0.03], c, 0.01, p.dark, g, 0.01)
			for s in [-1.0, 1.0]:
				_rg_plate(b, _rg_at(_rg_kranok(0.036, 0.07, s), Vector2(s * 0.046, -0.012), -s * 0.62), c + Vector3(0, 0, -0.004), 0.008, gd, g, 0.005)
			_sb(b, [0, 0.062, 0.016, 0.008, 0, -0.046, -0.016, 0.008], c + Vector3(0, 0, 0.011), 0.008, p.hot, Basis.IDENTITY, true)
			_sb(b, [0, 0.034, 0.007, 0.008, 0, -0.018, -0.007, 0.008], c + Vector3(0, 0, 0.018), 0.005, (p.glow as Color).lerp(Color.WHITE, 0.65), Basis.IDENTITY, true)
		"assassin":
			_sb(b, _mw_ngon(0.046, 10), c + Vector3(0, 0.012, 0.0), 0.004, (p.glow as Color).lerp(Color.WHITE, 0.55), Basis.IDENTITY, true)
			_s(b, _mw_ngon(0.042, 10), c + Vector3(0.012, 0.022, 0.006), 0.006, p.dark)
			for s in [-1.0, 1.0]:
				_rg_plate(b, [0, -0.07, s * 0.05, -0.05, s * 0.078, 0.0, s * 0.07, 0.056, s * 0.04, 0.084, s * 0.054, 0.04, s * 0.05, 0.0, s * 0.026, -0.03, 0, -0.04],
					c + Vector3(0, 0, 0.004), 0.01, gd, g, 0.006)
			_rg_gem(b, p, c + Vector3(0, -0.052, 0.012), 0.012)
		"bard":
			for s in [-1.0, 1.0]:
				for k in 3:
					_rg_plate(b, _rg_at(_mirror(_rg_feather(0.034, 0.1 - 0.02 * k), s), Vector2(s * 0.014, -0.004 - 0.012 * k), -s * (0.75 + 0.42 * k)), c + Vector3(0, 0, -0.002 * k), 0.008, gd if k != 1 else (p.main as Color).lightened(0.3), g, 0.005)
			_rg_plate(b, [-0.014, -0.02, 0, -0.078, 0.014, -0.02, 0, -0.006], c, 0.008, gd, g, 0.005)
			_rg_gem(b, p, c + Vector3(0, 0.0, 0.008), 0.02, Basis.IDENTITY, 1.2)
		"defender":
			_rg_plate(b, _rg_sun(0.062, 0.03, 4, 45.0), c + Vector3(0, 0, -0.002), 0.008, gd, g, 0.005)
			_rg_ring(b, c + Vector3(0, 0, 0.004), 0.05, 0.008, g, 0.0, 360.0, 12, Basis.IDENTITY, false, 0.006)
			_rg_plate(b, _rg_sun(0.09, 0.02, 4, 90.0), c + Vector3(0, 0, 0.006), 0.01, p.main, g, 0.005)
			_rg_gem(b, p, c + Vector3(0, 0, 0.016), 0.014, Basis.IDENTITY, 1.0)
		"darklord":
			for s in [-1.0, 1.0]:
				_rg_plate(b, [s * 0.012, -0.03, s * 0.06, -0.022, s * 0.094, 0.024, s * 0.088, 0.078, s * 0.058, 0.1, s * 0.068, 0.056, s * 0.052, 0.02, s * 0.014, 0.0],
					c + Vector3(0, 0, 0.0), 0.012, p.main, g, 0.007)
			_rg_plate(b, [-0.02, -0.024, 0, -0.088, 0.02, -0.024, 0, -0.01], c, 0.01, gd, g, 0.006)
			_rg_gem(b, p, c + Vector3(0, 0.0, 0.01), 0.022)
		"mechanic":
			_rg_plate(b, _rg_sun(0.086, 0.058, 10), c, 0.01, _brass(p), g, 0.006)
			_rg_plate(b, _mw_ngon(0.046, 10), c + Vector3(0, 0, 0.008), 0.006, p.main, g, 0.006)
			_sb(b, _mw_ngon(0.03, 8), c + Vector3(0, 0, 0.016), 0.006, p.hot, Basis.IDENTITY, true)
			_sb(b, _mw_ngon(0.014, 8), c + Vector3(0, 0, 0.022), 0.004, (p.glow as Color).lerp(Color.WHITE, 0.65), Basis.IDENTITY, true)


static func _rg_pauldron(b: Dictionary, p: Dictionary, cls: String, side: float) -> void:
	var g := RG_GOLD
	var gd := RG_GOLD_MID
	var k: float = {"defender": 1.5, "darklord": 1.45, "lancer": 1.15, "mechanic": 1.1}.get(cls, 0.86)
	var o := Vector3(side * maxf(0.0, k - 1.0) * 0.07, maxf(0.0, k - 1.0) * -0.02, 0)
	var lames := [[p.deep, Vector3(0.024, -0.014, 0), Vector3(0.17, 0.07, 0.152), -32.0], [p.main, Vector3(0.012, 0.008, 0), Vector3(0.148, 0.086, 0.136), -18.0]]
	if k > 1.2:
		lames.push_front([(p.deep as Color).darkened(0.15), Vector3(0.04, -0.04, 0), Vector3(0.18, 0.06, 0.162), -46.0])
	for lame in lames:
		var at: Vector3 = lame[1]
		_p(b, MeshKit.hemisphere(), lame[0], Vector3(side * at.x, at.y, at.z) * k + o, (lame[2] as Vector3) * k, Vector3(0, 0, side * float(lame[3])))
	_rg_hoop(b, Vector3(side * 0.014, 0.006, 0) * k + o, 0.07 * k, 0.014, 0.005, g, Basis(Vector3.BACK, side * deg_to_rad(-18.0)), 12)
	var top := Vector3(side * 0.03, 0.045, 0.0) + o
	match cls:
		"lancer":
			var lean := Basis(Vector3.BACK, -side * 0.36)
			var up := lean * Vector3.UP
			_spike(b, top - up * 0.02, Vector2(up.x, up.y), 0.19, 0.06, (p.main as Color).lightened(0.1))
			_l(b, [top.x + up.x * 0.03, top.y + up.y * 0.03, 0.022, top.x + up.x * 0.15, top.y + up.y * 0.15, 0.008], 0.0034, p.glow, true)
			for q in 2:
				var turn := lean * Basis(Vector3.UP, PI * 0.5 * q)
				for s in [-1.0, 1.0]:
					_rg_plate(b, [s * 0.018, -0.028, s * 0.066, -0.012, s * 0.09, 0.044, s * 0.058, 0.112, s * 0.054, 0.06, s * 0.04, 0.032, s * 0.018, 0.026], top - turn * Vector3(0, 0, 0.006), 0.012, gd, g, 0.007, turn)
			_rg_gem(b, p, top + Vector3(0, -0.004, 0.04), 0.014)
		"mage":
			_rg_plate(b, _rg_at(_rg_kranok(0.07, 0.17, side), Vector2.ZERO, -side * 0.5), top + Vector3(0, 0, 0.006), 0.012, p.main, g, 0.007)
			_rg_plate(b, _rg_at(_rg_kranok(0.06, 0.12, side), Vector2(side * 0.03, -0.02), -side * 1.15), top + Vector3(0, 0, -0.012), 0.01, p.deep, g, 0.006)
			var eye := Vector3(side * 0.02, 0.2, 0.0) + o
			_crystal(b, eye, 0.042, 0.1, p.hot)
			_rg_ring(b, eye, 0.05, 0.006, g, 0.0, 360.0, 12, Basis(Vector3.RIGHT, deg_to_rad(-62.0)) * Basis(Vector3.BACK, side * 0.3))
		"assassin":
			_rg_plate(b, _mirror([0.0, -0.01, 0.06, -0.012, 0.11, 0.03, 0.128, 0.1, 0.1, 0.17, 0.1, 0.1, 0.074, 0.052, 0.02, 0.034], side), top + Vector3(side * -0.02, -0.01, -0.012), 0.012, p.dark, g, 0.007)
			_l(b, [top.x + side * 0.012, top.y + 0.03, 0.006, top.x + side * 0.06, top.y + 0.05, 0.006, top.x + side * 0.086, top.y + 0.1, 0.004, top.x + side * 0.082, top.y + 0.15, 0.002], 0.0034, p.hot, true)
			_rg_plate(b, _rg_at(_rg_kranok(0.044, 0.08, side), Vector2(side * 0.04, -0.02), -side * 1.3), top + Vector3(0, 0, 0.02), 0.008, p.main, g, 0.005)
		"bard":
			for i in 3:
				_rg_plate(b, _rg_at(_mirror(_rg_feather(0.058, 0.2 - 0.04 * i), side), Vector2(side * 0.01 * i, -0.006 * i), -side * (0.42 + 0.4 * i)), top + Vector3(0, 0, -0.008 + 0.012 * i), 0.008,
					p.main if i != 1 else (p.main as Color).lightened(0.35), g, 0.006, Basis(Vector3.UP, side * 0.3))
			_sb(b, [-0.012, 0, 0.012, 0, 0.016, -0.17, 0, -0.15, -0.016, -0.17], Vector3(side * 0.09, -0.01, 0.02), 0.004, p.hot, Basis(Vector3.BACK, side * 0.25), true)
		"defender":
			var tilt := Basis(Vector3.BACK, side * deg_to_rad(-58.0)) * Basis(Vector3.UP, side * 0.35) * Basis(Vector3.RIGHT, -PI * 0.5)
			var at := Vector3(side * 0.13, -0.03, 0.01) + o
			_rg_plate(b, _mw_ngon(0.105, 12), at, 0.016, p.main, g, 0.016, tilt)
			_rg_plate(b, _rg_sun(0.07, 0.022, 4, 45.0), at + tilt * Vector3(0, 0, 0.016), 0.006, gd, g, 0.004, tilt)
			_star_b(b, at + tilt * Vector3(0, 0, 0.026), 0.088, p.hot, tilt)
			for i in 8:
				var a := TAU * float(i) / 8.0
				_rg_plate(b, _rg_at([-0.022, 0.0, 0.022, 0.0, 0.03, 0.028, 0.046, 0.062, 0.004, 0.036], Vector2(cos(a), sin(a)) * 0.096, a - PI * 0.5), at + tilt * Vector3(0, 0, -0.004), 0.008, gd if i % 2 == 1 else p.metal, g, 0.005, tilt)
		"darklord":
			var horn := [0.0, -0.012, 0.06, -0.008, 0.13, 0.03, 0.162, 0.095, 0.14, 0.175, 0.132, 0.1, 0.1, 0.056, 0.04, 0.04, 0.0, 0.036]
			_rg_plate(b, _mirror(horn, side), top + Vector3(0, 0, -0.004), 0.014, p.main, g, 0.008)
			_l(b, [top.x + side * 0.03, top.y + 0.016, 0.014, top.x + side * 0.1, top.y + 0.036, 0.012, top.x + side * 0.138, top.y + 0.09, 0.01, top.x + side * 0.14, top.y + 0.15, 0.006], 0.0036, p.hot, true)
			_rg_plate(b, _rg_at(_rg_kranok(0.05, 0.1, side), Vector2(side * 0.07, -0.05), -side * 1.2), top + Vector3(0, 0, 0.03), 0.01, p.deep, g, 0.006)
			_rg_gem(b, p, top + Vector3(side * 0.0, -0.01, 0.062), 0.016)
		"mechanic":
			var lean := -side * 0.5
			var hub := top + Vector3(side * 0.02, -0.015, 0.012)
			_rg_plate(b, _rg_at(_rg_sun(0.125, 0.086, 5, 90.0, 200.0), Vector2.ZERO, lean), hub, 0.014, _brass(p), g, 0.009)
			_rg_plate(b, _rg_at(_rg_sun(0.066, 0.052, 6, 90.0, 200.0), Vector2.ZERO, lean), hub + Vector3(0, 0, 0.012), 0.008, p.main, g, 0.006)
			_sb(b, _mw_ngon(0.034, 8), hub + Vector3(-sin(lean), cos(lean), 0) * 0.018 + Vector3(0, 0, 0.02), 0.008, p.hot, Basis.IDENTITY, true)


static func _rg_belt(b: Dictionary, p: Dictionary, cls: String) -> void:
	var g := RG_GOLD
	var gd := RG_GOLD_MID
	_rg_hoop(b, Vector3(0, 0.084, -0.005), 0.134, 0.046, 0.005, p.dark, Basis.IDENTITY, 16)
	_rg_hoop(b, Vector3(0, 0.106, -0.005), 0.136, 0.018, 0.004, g, Basis.IDENTITY, 16, 0.04)
	var robed := cls in ROBED
	var heavy := cls in HEAVY
	var length := 0.22 if robed else (0.17 if heavy else 0.14)
	for s in [-1.0, 1.0]:
		var fall := length * 0.72
		_rg_plate(b, _mirror([0.0, 0.07, 0.05, 0.07, 0.06, -fall + 0.07, 0.098, -fall + 0.05, 0.052, -fall, 0.008, -fall + 0.04], s), Vector3(s * 0.05, 0, 0.108), 0.008, p.deep, g, 0.007, Basis(Vector3.UP, s * 0.55))
	_rg_plate(b, [-0.04, 0.07, 0.04, 0.07, 0.05, -length + 0.065, 0, -length, -0.05, -length + 0.065], Vector3(0, 0, 0.122), 0.01, p.main, g, 0.009)
	_star4(b, Vector3(0, -length + 0.085, 0.134), 0.024, p.glow, true, 0.8)
	if heavy:
		for s in [-1.0, 1.0]:
			var hip := Basis(Vector3.UP, s * 1.2) * Basis(Vector3.RIGHT, -0.14)
			var at := Vector3(sin(s * 1.2) * 0.142, 0.0, cos(s * 1.2) * 0.142 - 0.005)
			_rg_plate(b, [-0.056, 0.07, 0.056, 0.07, 0.05, -0.05, 0, -0.115, -0.05, -0.05], at + Vector3(0, -0.012, 0), 0.01, p.deep, g, 0.008, hip)
			_rg_plate(b, [-0.06, 0.08, 0.06, 0.08, 0.046, 0.0, 0, -0.036, -0.046, 0.0], at + hip * Vector3(0, 0, 0.012), 0.012, p.main, g, 0.008, hip)
	var buckle := Vector3(0, 0.088, 0.138)
	match cls:
		"mechanic":
			_rg_plate(b, _rg_sun(0.052, 0.036, 8), buckle, 0.008, _brass(p), g, 0.005)
		"defender":
			_rg_plate(b, _rg_sun(0.056, 0.02, 4), buckle, 0.008, p.main, g, 0.005)
		_:
			_rg_plate(b, _mw_ngon(0.042, 8, 22.5), buckle, 0.008, gd, g, 0.008)
	_rg_gem(b, p, buckle + Vector3(0, 0, 0.008), 0.016, Basis.IDENTITY, 1.0)
	if robed:
		_rg_coat(b, p, cls)
	match cls:
		"darklord":
			for i in 4:
				var yaw := deg_to_rad(180.0 + (float(i) - 1.5) * 34.0)
				var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.16)
				var at := Vector3(sin(yaw), 0, cos(yaw)) * 0.15 + Vector3(0, 0.08, -0.005)
				_rg_plate(b, [-0.05, 0, 0.05, 0, 0.062, -0.3, 0.022, -0.25, 0, -0.34, -0.03, -0.26, -0.062, -0.31], at, 0.008, p.main if i % 3 == 0 else p.deep, p.hot, 0.008, basis)
		"mechanic":
			for s in [-1.0, 1.0]:
				_p(b, MeshKit.box(), p.deep, Vector3(s * 0.12, 0.04, -0.1), Vector3(0.05, 0.07, 0.06), Vector3(0, s * -30, 0))
				_p(b, MeshKit.box(), g, Vector3(s * 0.12, 0.075, -0.1), Vector3(0.056, 0.014, 0.066), Vector3(0, s * -30, 0))
		"assassin":
			_rg_hoop(b, Vector3(0, 0.06, -0.005), 0.14, 0.026, 0.006, p.main, Basis(Vector3.BACK, deg_to_rad(-8.0)), 14)
			for i in 2:
				_rg_plate(b, [-0.018, 0, 0.018, 0, 0.022, -0.2 + 0.05 * i, 0, -0.17 + 0.05 * i, -0.022, -0.2 + 0.05 * i], Vector3(0.13 + 0.02 * i, 0.05, 0.06 - 0.03 * i), 0.005, p.main if i == 0 else p.dark, g, 0.005, Basis(Vector3.UP, 0.9) * Basis(Vector3.BACK, 0.1 + 0.12 * i))


static func _rg_coat(b: Dictionary, p: Dictionary, cls: String) -> void:
	var g := RG_GOLD
	for yaw_deg in [62.0, 95.0, 128.0, 180.0, 232.0, 265.0, 298.0]:
		var yaw := deg_to_rad(yaw_deg)
		var back := absf(yaw_deg - 180.0) < 30.0
		var length := 0.34 if back else (0.3 if absf(yaw_deg - 180.0) < 70.0 else 0.27)
		var wt := 0.05
		var wb := wt + 0.024
		var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.2)
		var at := Vector3(sin(yaw) * 0.142, 0.08, cos(yaw) * 0.142 - 0.005)
		if cls == "bard":
			var tone: Color = p.main if int(yaw_deg) % 2 == 0 or back else (p.main as Color).lightened(0.3)
			_rg_plate(b, [-wt, 0, wt, 0, wb, -length * 0.62, wb * 0.62, -length + 0.03, 0, -length - 0.012, -wb * 0.62, -length + 0.03, -wb, -length * 0.62], at, 0.008, tone, g, 0.009, basis)
			_l(b, _placed([0, -length * 0.3, 0.01, 0, -length + 0.02, 0.01], at, basis), 0.003, g)
		else:
			_rg_plate(b, [-wt, 0, wt, 0, wb, -length + 0.05, 0, -length - 0.012, -wb, -length + 0.05], at, 0.008, p.main, g, 0.009, basis)
			_sb(b, [0, 0.03, 0.012, 0, 0, -0.03, -0.012, 0], at + basis * Vector3(0, -length + 0.075, 0.01), 0.004, p.glow, basis, true)
	if cls == "bard":
		for s in [-1.0, 1.0]:
			_sb(b, [-0.012, 0, 0.012, 0, 0.016, -0.24, 0, -0.21, -0.016, -0.24], Vector3(s * 0.085, 0.07, 0.125), 0.004, p.hot if s > 0.0 else g, Basis(Vector3.BACK, s * 0.2), s > 0.0)


static func _rg_helm(b: Dictionary, p: Dictionary, cls: String) -> void:
	var g := RG_GOLD
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-8.0))
	_rg_hoop(b, Vector3(0, 0.205, 0.01), 0.2, 0.036, 0.007, g, tilt, 16)
	_rg_hoop(b, Vector3(0, 0.23, 0.008), 0.197, 0.014, 0.004, p.main, tilt, 16, 0.03)
	for k in [-2, -1, 1, 2]:
		var a := deg_to_rad(31.0 * k)
		var h := 0.085 if absi(k) == 1 else 0.062
		_rg_plate(b, [-0.027, 0, -0.016, h * 0.5, 0, h, 0.016, h * 0.5, 0.027, 0, 0, -0.014], Vector3(sin(a) * 0.205, 0.224, cos(a) * 0.205 + 0.01), 0.008, p.main, g, 0.006, Basis(Vector3.UP, a) * tilt)
	var c := Vector3(0, 0.27, -0.09)
	var radius := 0.3
	_rg_ring(b, c, radius, 0.012, g, -32.0, 212.0, 22, Basis.IDENTITY, false, 0.008)
	_rg_ring(b, c + Vector3(0, 0, 0.003), radius - 0.03, 0.005, p.hot, -20.0, 200.0, 18, Basis.IDENTITY, true)
	for k in 5:
		var a := deg_to_rad(90.0 + (float(k) - 2.0) * 45.0)
		var at := c + Vector3(cos(a), sin(a), 0) * (radius + 0.006)
		var r := 0.075 if k == 2 else (0.052 if k % 2 == 0 else 0.038)
		var spin := Basis(Vector3.BACK, a - PI * 0.5)
		match cls:
			"mage", "bard":
				var lick := -1.0 if k < 2 else 1.0
				_rg_plate(b, _rg_kranok(r * 0.62, r * 1.25, lick) if cls == "mage" else _mirror(_rg_feather(r * 0.7, r * 1.3), lick), at, r * 0.12, p.hot if k % 2 == 0 else g, g, r * 0.12, spin, false)
			"assassin":
				_sb(b, _mw_ngon(r * 0.5, 8), at + spin * Vector3(0, r * 0.4, 0), r * 0.08, (p.glow as Color).lerp(Color.WHITE, 0.5), Basis.IDENTITY, true)
				_s(b, _mw_ngon(r * 0.47, 8), at + spin * Vector3(0, r * 0.4, 0) + Vector3(r * 0.14 * (float(k) - 2.0), r * 0.1, 0.006), r * 0.1, p.dark)
			"mechanic":
				_rg_plate(b, [-r * 0.36, 0, -r * 0.22, r * 0.62, r * 0.22, r * 0.62, r * 0.36, 0, 0, -r * 0.2], at, r * 0.14, _brass(p), g, r * 0.1, spin)
			"darklord":
				_rg_plate(b, [-r * 0.24, 0, 0, r * 1.15, r * 0.24, 0, 0, -r * 0.4], at, r * 0.14, p.main, g, r * 0.08, spin)
				_sb(b, [-r * 0.1, r * 0.1, 0, r * 0.5, r * 0.1, r * 0.1, 0, -r * 0.14], at + Vector3(0, 0, r * 0.16), r * 0.06, p.hot, spin, true)
			_:
				_rg_plate(b, [-r * 0.26, 0, 0, r, r * 0.26, 0, 0, -r * 0.5], at, r * 0.14, p.hot if cls == "lancer" else p.main, g, r * 0.1, spin)
				if cls == "defender" or k == 2:
					_sb(b, [-r * 0.5, r * 0.2, 0, r * 0.3, r * 0.5, r * 0.2, 0, r * 0.1], at + Vector3(0, 0, 0.004), r * 0.06, p.glow, spin, true)
	_rg_crest(b, p, cls, Vector3(0, 0.236, 0.208))


static func _rg_crest(b: Dictionary, p: Dictionary, cls: String, brow: Vector3) -> void:
	var g := RG_GOLD
	var gd := RG_GOLD_MID
	match cls:
		"lancer":
			_rg_plate(b, [-0.03, 0, -0.013, 0.06, 0, 0.18, 0.013, 0.06, 0.03, 0, 0, -0.024], brow, 0.014, p.main, g, 0.008)
			_l(b, [0, brow.y + 0.02, brow.z + 0.018, 0, brow.y + 0.15, brow.z + 0.01], 0.003, p.glow, true)
			for s in [-1.0, 1.0]:
				_rg_plate(b, [s * 0.03, -0.006, s * 0.07, 0.012, s * 0.094, 0.062, s * 0.062, 0.13, s * 0.07, 0.07, s * 0.056, 0.036, s * 0.03, 0.024], brow + Vector3(0, 0, -0.006), 0.012, gd, g, 0.007)
				_rg_plate(b, _mirror([0, -0.01, 0.05, 0.05, 0.03, 0.062, 0.1, 0.165, 0.024, 0.104, 0.046, 0.092, 0.0, 0.04], s), Vector3(s * 0.203, 0.21, 0.03), 0.008, p.main, g, 0.0045, Basis(Vector3.UP, s * 1.15))
			_rg_gem(b, p, brow + Vector3(0, 0.022, 0.016), 0.015)
		"mage":
			for s in [-1.0, 1.0]:
				_rg_plate(b, _rg_at(_rg_kranok(0.044, 0.12, s), Vector2(s * 0.04, -0.004), -s * 0.42), brow + Vector3(0, 0, -0.006), 0.01, p.main, g, 0.006)
				_rg_plate(b, _rg_at(_rg_kranok(0.06, 0.15, s), Vector2.ZERO, -s * 0.5), Vector3(s * 0.203, 0.2, 0.03), 0.008, p.main, g, 0.006, Basis(Vector3.UP, s * 1.15))
			_rg_plate(b, [0, -0.026, 0.028, 0.02, 0.038, 0.066, 0.026, 0.11, 0, 0.17, -0.026, 0.11, -0.038, 0.066, -0.028, 0.02], brow, 0.012, p.dark, g, 0.011)
			_sb(b, [0, 0.128, 0.015, 0.064, 0, 0.004, -0.015, 0.064], brow + Vector3(0, 0, 0.013), 0.01, p.hot, Basis.IDENTITY, true)
			_sb(b, [0, 0.094, 0.006, 0.064, 0, 0.034, -0.006, 0.064], brow + Vector3(0, 0, 0.022), 0.006, (p.glow as Color).lerp(Color.WHITE, 0.65), Basis.IDENTITY, true)
		"assassin":
			for s in [-1.0, 1.0]:
				_rg_plate(b, _mirror([0.0, 0.012, 0.05, 0.032, 0.11, 0.004, 0.058, -0.026, 0.0, -0.026], s), Vector3(0, 0.214, 0.205), 0.007, p.dark, g, 0.006, Basis(Vector3.UP, s * 0.3))
			_sb(b, _mw_ngon(0.042, 10), brow + Vector3(0, 0.092, 0.0), 0.004, (p.glow as Color).lerp(Color.WHITE, 0.55), Basis.IDENTITY, true)
			_s(b, _mw_ngon(0.038, 10), brow + Vector3(0.012, 0.1, 0.006), 0.006, p.dark)
			for s in [-1.0, 1.0]:
				_rg_plate(b, [s * 0.008, 0.0, s * 0.06, 0.004, s * 0.098, 0.056, s * 0.09, 0.126, s * 0.05, 0.172, s * 0.064, 0.118, s * 0.06, 0.07, s * 0.03, 0.036, s * 0.008, 0.03], brow + Vector3(0, 0, 0.004), 0.012, p.main, g, 0.007)
		"bard":
			_rg_plate(b, [-0.04, 0, -0.022, 0.052, 0, 0.09, 0.022, 0.052, 0.04, 0, 0, -0.022], brow, 0.012, p.main, g, 0.008)
			_l(b, [0, brow.y + 0.08, brow.z, -0.03, brow.y + 0.118, brow.z, -0.034, brow.y + 0.16, brow.z, -0.008, brow.y + 0.19, brow.z, 0.026, brow.y + 0.182, brow.z], 0.0095, g)
			_rg_plate(b, [-0.008, 0.02, 0.024, 0.016, 0.072, -0.026, 0.01, -0.016], brow + Vector3(0.022, 0.18, 0.0), 0.012, g, gd, 0.004)
			_rg_plate(b, _rg_at(_rg_kranok(0.03, 0.06, -1.0), Vector2(0.004, 0.196), 0.5), brow, 0.006, p.hot, g, 0.004)
			_rg_gem(b, p, brow + Vector3(0, 0.03, 0.014), 0.014)
			for s in [-1.0, 1.0]:
				for k in 3:
					_rg_plate(b, _rg_at(_mirror(_rg_feather(0.06, 0.2 - 0.04 * k), s), Vector2.ZERO, -s * (0.75 + 0.3 * k)), Vector3(s * 0.203, 0.215 + 0.004 * k, 0.03 - 0.006 * k), 0.007,
						p.main if k != 1 else (p.main as Color).lightened(0.35), g, 0.006, Basis(Vector3.UP, s * 1.15))
		"defender":
			_rg_plate(b, [-0.052, 0, -0.052, 0.06, 0, 0.1, 0.052, 0.06, 0.052, 0, 0, -0.026], brow, 0.012, p.main, g, 0.008)
			var w := brow + Vector3(0, 0.1, 0.008)
			_rg_plate(b, _rg_sun(0.066, 0.03, 4, 45.0), w, 0.006, gd, g, 0.005)
			_rg_ring(b, w + Vector3(0, 0, 0.006), 0.05, 0.008, g, 0.0, 360.0, 12, Basis.IDENTITY, false, 0.006)
			_rg_plate(b, _rg_sun(0.092, 0.02, 4, 90.0), w + Vector3(0, 0, 0.008), 0.008, p.main, g, 0.005)
			_rg_gem(b, p, w + Vector3(0, 0, 0.016), 0.014, Basis.IDENTITY, 1.0)
		"darklord":
			for k in [-1, 0, 1]:
				var h := 0.16 if k == 0 else 0.1
				_rg_plate(b, _rg_at([-0.02, 0, 0, h, 0.02, 0, 0, -0.022], Vector2(k * 0.036, 0), -k * 0.3), brow + Vector3(0, 0, -absf(k) * 0.008), 0.012, p.main if k == 0 else p.deep, g, 0.006)
			_rg_gem(b, p, brow + Vector3(0, 0.026, 0.014), 0.016)
			for s in [-1.0, 1.0]:
				_rg_plate(b, _mirror([0.0, -0.024, 0.05, -0.012, 0.1, 0.04, 0.116, 0.118, 0.082, 0.2, 0.084, 0.12, 0.06, 0.062, 0.0, 0.03], s), Vector3(s * 0.175, 0.23, 0.05), 0.014, p.main, g, 0.008, Basis(Vector3.UP, s * 0.45))
		"mechanic":
			var hub := brow + Vector3(0, 0.07, 0.004)
			_rg_plate(b, [-0.03, -0.02, 0.03, -0.02, 0.02, 0.02, -0.02, 0.02], brow, 0.01, gd, g, 0.005)
			for t in 3:
				var w := 0.034 - 0.009 * t
				_rg_plate(b, [-w, 0, w, 0, w * 0.7, 0.03, -w * 0.7, 0.03], hub + Vector3(0, 0.07 + 0.028 * t, -0.006), 0.01, g, gd, 0.004)
			_rg_plate(b, [-0.008, 0, 0.008, 0, 0, 0.05], hub + Vector3(0, 0.152, -0.006), 0.008, g, gd, 0.003)
			_rg_plate(b, _rg_sun(0.082, 0.056, 10), hub, 0.01, _brass(p), g, 0.006)
			_rg_plate(b, _mw_ngon(0.044, 10), hub + Vector3(0, 0, 0.008), 0.006, p.main, g, 0.006)
			_sb(b, _mw_ngon(0.028, 8), hub + Vector3(0, 0, 0.016), 0.006, p.hot, Basis.IDENTITY, true)
			_sb(b, _mw_ngon(0.013, 8), hub + Vector3(0, 0, 0.022), 0.004, (p.glow as Color).lerp(Color.WHITE, 0.65), Basis.IDENTITY, true)


static func _rg_boots(b: Dictionary, p: Dictionary, cls: String) -> void:
	var g := RG_GOLD
	var gd := RG_GOLD_MID
	_rg_hoop(b, Vector3(0, -0.024, 0), 0.066, 0.04, 0.005, p.deep, Basis.IDENTITY, 10)
	_rg_hoop(b, Vector3(0, -0.002, 0), 0.07, 0.014, 0.004, g, Basis.IDENTITY, 10, 0.02)
	_rg_plate(b, [-0.052, 0.02, 0, 0.086, 0.052, 0.02, 0.04, -0.09, 0, -0.13, -0.04, -0.09], Vector3(0, 0, 0.056), 0.022, p.main, g, 0.011)
	_l(b, [0, 0.0, 0.08, 0, -0.1, 0.079], 0.0036, p.glow, true)
	var knee := Vector3(0, 0.05, 0.074)
	match cls:
		"lancer":
			_rg_plate(b, [-0.05, 0.0, -0.03, 0.05, -0.016, 0.02, 0, 0.09, 0.016, 0.02, 0.03, 0.05, 0.05, 0.0, 0, -0.03], knee, 0.012, gd, g, 0.006)
		"mage":
			_rg_plate(b, [0, -0.034, 0.03, 0.0, 0.022, 0.044, 0, 0.084, -0.022, 0.044, -0.03, 0.0], knee, 0.012, p.dark, g, 0.009)
		"assassin":
			for s in [-1.0, 1.0]:
				_rg_plate(b, [s * 0.004, -0.03, s * 0.044, -0.012, s * 0.054, 0.04, s * 0.028, 0.08, s * 0.034, 0.036, s * 0.004, 0.006], knee, 0.012, gd, g, 0.006)
		"bard":
			for k in [-1, 0, 1]:
				_rg_plate(b, _rg_at(_rg_feather(0.032, 0.08 if k == 0 else 0.06), Vector2(0, -0.02), -k * 0.6), knee + Vector3(0, 0, -absf(k) * 0.004), 0.008, gd, g, 0.005)
		"defender":
			_rg_plate(b, _rg_sun(0.06, 0.02, 4, 90.0), knee + Vector3(0, 0.012, 0), 0.012, gd, g, 0.006)
		"darklord":
			for s in [-1.0, 1.0]:
				_rg_plate(b, [s * 0.006, -0.03, s * 0.04, -0.016, s * 0.062, 0.03, s * 0.05, 0.09, s * 0.034, 0.036, s * 0.006, 0.01], knee, 0.012, p.dark, g, 0.006)
		"mechanic":
			_rg_plate(b, _rg_sun(0.056, 0.038, 4, 90.0, 180.0), knee + Vector3(0, -0.006, 0), 0.012, _brass(p), g, 0.006)
	_rg_gem(b, p, knee + Vector3(0, 0.012, 0.014), 0.012)
	for s in [-1.0, 1.0]:
		var flank := _rg_flank(s, 0.25)
		var fin: Array = _rg_at(_rg_kranok(0.05, 0.12), Vector2.ZERO, -0.75)
		match cls:
			"lancer": fin = _rg_at(_scaled([0, -0.02, 0.05, 0.06, 0.03, 0.066, 0.1, 0.17, 0.036, 0.086, 0.056, 0.08, 0.012, -0.004], 0.72), Vector2.ZERO, -0.5)
			"bard": fin = _rg_at(_rg_feather(0.05, 0.13), Vector2.ZERO, -1.0)
			"darklord", "assassin": fin = [0.0, -0.02, 0.05, -0.012, 0.09, 0.03, 0.1, 0.1, 0.07, 0.05, 0.03, 0.03, 0.0, 0.03]
		_rg_plate(b, fin, Vector3(s * 0.064, -0.06, -0.01), 0.007, p.main if cls not in ["darklord", "assassin"] else p.dark, g, 0.006, flank)


static func aura(cls: String, light := false) -> Node3D:
	if not ChaturGear.CLASS_COLOR.has(cls):
		cls = "warrior"
	var root := Node3D.new()
	root.name = "ChaturAura"
	root.set_meta("set_aura", cls)
	root.set_meta("chatur", true)
	var key := "chaturaura_" + cls
	var p := palette(cls)
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		_r(b, Vector3.ZERO, 1.0, 0.026, p.hot, Vector3.ZERO, true)
		_r(b, Vector3.ZERO, 0.9, 0.012, p.metal, Vector3.ZERO, true)
		_r(b, Vector3.ZERO, 0.5, 0.012, p.glow, Vector3.ZERO, true)
		for q in 2:
			for k in 4:
				var a0 := TAU * k / 4.0 + q * PI * 0.25
				var a1 := a0 + TAU / 4.0
				var from := Vector3(sin(a0), 0, cos(a0)) * 0.9
				var to := Vector3(sin(a1), 0, cos(a1)) * 0.9
				var mid := (from + to) * 0.5
				_p(b, MeshKit.box(), p.hot if q == 0 else p.glow, mid, Vector3(0.022, 0.008, from.distance_to(to)), Vector3(0, rad_to_deg(atan2(to.x - from.x, to.z - from.z)), 0), true)
		for k in 8:
			var a := TAU * k / 8.0
			var long := k % 2 == 0
			var dir := Vector3(sin(a), 0, cos(a))
			_p(b, MeshKit.sphere_low(), p.metal if long else p.hot, dir * (1.14 if long else 1.07), Vector3(0.07 if long else 0.045, 0.012, 0.3 if long else 0.14), Vector3(0, rad_to_deg(a), 0), true)
		StarGearArt._store(key, b)
	var ring := Node3D.new()
	ring.name = "Circle"
	ring.position.y = 0.035
	root.add_child(ring)
	StarGearArt._attach(ring, key)
	if not light and GameSettings.quality > 0:
		var motes := CPUParticles3D.new()
		motes.name = "ChaturMotes"
		var quad := QuadMesh.new()
		quad.size = Vector2(0.13, 0.13)
		quad.material = LegendWingArt.mote_material()
		motes.mesh = quad
		motes.amount = VfxBudget.count(10)
		motes.lifetime = 2.4
		motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
		motes.emission_ring_axis = Vector3.UP
		motes.emission_ring_radius = 0.95
		motes.emission_ring_inner_radius = 0.6
		motes.emission_ring_height = 0.02
		motes.direction = Vector3.UP
		motes.spread = 5.0
		motes.initial_velocity_min = 0.3
		motes.initial_velocity_max = 0.7
		motes.gravity = Vector3.ZERO
		motes.local_coords = false
		motes.color = (p.hot as Color).lerp(p.glow, 0.5)
		motes.color_ramp = VfxKit._fade_ramp()
		motes.position.y = 0.05
		motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(motes)
	return root

const GA_GOLD := Color("ffc93c")
const GA_GOLD_DK := Color("c98a12")
const GA_PEARL := Color("fff8e8")


static func _ga_kranok(b: Dictionary, at: Vector3, h: float, w: float, angle: float, color: Color, lean := 1.0, glow := false, thick := 0.0, basis := Basis.IDENTITY) -> void:
	var x := w * lean
	_sb(b, [0, 0, -0.5 * x, 0.16 * h, -0.44 * x, 0.44 * h, -0.12 * x, 0.7 * h, 0.12 * x, h, 0.14 * x, 0.62 * h, 0.52 * x, 0.56 * h, 0.2 * x, 0.4 * h, 0.5 * x, 0.14 * h],
		at, thick if thick > 0.0 else w * 0.14, color, basis * Basis(Vector3.BACK, angle), glow)


static func _ga_leaf(b: Dictionary, at: Vector3, w: float, h: float, angle: float, rim: Color, fill: Color, thick := 0.01, basis := Basis.IDENTITY, glow := false) -> void:
	var bs := basis * Basis(Vector3.BACK, angle)
	_sb(b, [0, -0.1 * h, 0.5 * w, 0.1 * h, 0.4 * w, 0.44 * h, 0, h, -0.4 * w, 0.44 * h, -0.5 * w, 0.1 * h], at, thick, rim, bs)
	_sb(b, [0, 0.0, 0.37 * w, 0.14 * h, 0.3 * w, 0.42 * h, 0, 0.86 * h, -0.3 * w, 0.42 * h, -0.37 * w, 0.14 * h], at, thick * 2.3, fill, bs, glow)


static func _ga_gem(b: Dictionary, at: Vector3, w: float, h: float, color: Color, basis := Basis.IDENTITY, bezel := GA_GOLD) -> void:
	var e := 0.011
	_sb(b, [0, h * 0.5 + e, w * 0.5 + e, 0, 0, -h * 0.5 - e, -w * 0.5 - e, 0], at, 0.007, bezel, basis)
	_sb(b, [0, h * 0.5, w * 0.5, 0, 0, -h * 0.5, -w * 0.5, 0], at + basis * Vector3(0, 0, 0.005), 0.011, color, basis, true)
	_sb(b, [0, h * 0.15, w * 0.13, 0, 0, -h * 0.15, -w * 0.13, 0], at + basis * Vector3(-w * 0.1, h * 0.12, 0.017), 0.002, Color.WHITE, basis, true)


static func _ga_zap(b: Dictionary, at: Vector3, length: float, w: float, angle: float, color: Color, side := 1.0, glow := false, thick := 0.008, basis := Basis.IDENTITY) -> void:
	var x := w * side
	_sb(b, [-0.5 * x, 0, 0.5 * x, 0, 0.12 * x, 0.4 * length, 0.6 * x, 0.5 * length, -0.15 * x, length, -0.05 * x, 0.6 * length, -0.55 * x, 0.55 * length], at, thick, color, basis * Basis(Vector3.BACK, angle), glow)


static func _ga_chatra(b: Dictionary, at: Vector3, w: float, h: float, thick := 0.01) -> void:
	var step := h * 0.24
	for i in 3:
		var tw := w * (1.0 - 0.27 * i) * 0.5
		var y := step * i
		_s(b, [-tw, 0, tw, 0, tw * 0.92, step * 0.3, -tw * 0.92, step * 0.3], at + Vector3(0, y, 0), thick, GA_GOLD)
		_s(b, [-tw * 0.86, step * 0.26, tw * 0.86, step * 0.26, tw * 0.5, step * 0.9, -tw * 0.5, step * 0.9], at + Vector3(0, y, 0.002), thick, GA_PEARL)
	_s(b, [-w * 0.09, step * 2.86, w * 0.09, step * 2.86, 0, h], at, thick * 0.8, GA_GOLD)


static func _ga_moon(b: Dictionary, at: Vector3, r: float, color: Color, glow := false, roll := -90.0, deep := 0.0, segments := 8) -> void:
	_p(b, TwinCrescents.crescent_mesh(0.42, 118.0, segments), color, at, Vector3(r, r, deep if deep > 0.0 else r * 0.22), Vector3(0, 0, roll), glow)
