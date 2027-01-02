class_name ChaturWingArt
extends Node3D

const FIT := 1.0 / 2.45
const BACK := Vector3(0.0, 0.57, -0.09)
const PIVOT := Vector3(0.1, 0.08, -0.12)
## The halo stands behind and above the head, an arch open below: from the play camera
## (behind and above the hero) the head is in its empty middle and nothing crosses the hair.
const HALO_AT := Vector3(0.0, 1.22, -0.46)
const HALO_R := 0.8
const HALO_OPEN := 118.0

const GREAT := 0.8

const CORE := Color("fff6dc")

const CREST := 1.0

const CAPE_SCALE := {"darklord": Vector3(1.45, 1.0, 1.0), "muaythai": Vector3(1.4, 1.3, 1.0)}
const CAPE_PIVOT := Vector3(0.0, 0.57, -0.09)

const TIERS := {
	"warrior": [["", -6.0, 13.0, 24.0, GREAT, PIVOT], ["Up", -4.0, 7.0, 22.0, GREAT, PIVOT], ["Low", -8.0, 20.0, 26.0, GREAT, PIVOT]],
	"archer": [["", -6.0, 14.0, 26.0, GREAT, PIVOT], ["Tail", -2.0, 22.0, 30.0, GREAT, PIVOT]],
	"mage": [["", -4.0, 10.0, 24.0, GREAT, PIVOT]],
	"priest": [["", -6.0, 14.0, 26.0, GREAT, PIVOT], ["Up", -9.0, 7.0, 20.0, GREAT * 0.95, Vector3(0.12, 0.26, -0.1)], ["Low", -4.0, 21.0, 30.0, GREAT * 0.95, Vector3(0.12, -0.04, -0.1)]],
	"summoner": [["", -4.0, 12.0, 26.0, GREAT, PIVOT], ["Hind", 0.0, 22.0, 30.0, GREAT, PIVOT]],
	"lancer": [["", -4.0, 11.0, 24.0, GREAT, PIVOT], ["Low", -6.0, 20.0, 28.0, GREAT, PIVOT]],
	"defender": [["", -6.0, 11.0, 26.0, GREAT, PIVOT], ["Ice", -2.0, 6.0, 22.0, GREAT, PIVOT]],
	"assassin": [["", -6.0, 15.0, 26.0, GREAT, PIVOT], ["Claw", -2.0, 6.0, 22.0, GREAT, PIVOT]],
	"bard": [["", -4.0, 12.0, 26.0, GREAT, PIVOT], ["Low", -2.0, 24.0, 30.0, GREAT, PIVOT]],
	"gunslinger": [["", -6.0, 12.0, 24.0, GREAT, PIVOT], ["Low", -4.0, 19.0, 28.0, GREAT, PIVOT]],
	"lunar": [["", -4.0, 11.0, 26.0, GREAT, PIVOT], ["Low", -2.0, 21.0, 30.0, GREAT, PIVOT]],
	"mechanic": [["", -6.0, 12.0, 24.0, GREAT, PIVOT], ["Low", -4.0, 19.0, 28.0, GREAT, PIVOT]],
	"parasol": [["", -4.0, 11.0, 24.0, GREAT, PIVOT], ["Low", -2.0, 20.0, 28.0, GREAT, PIVOT]],
	"darklord": [["", 6.0, 9.0, 18.0, CREST, Vector3(0.14, 0.2, -0.12)], ["Mantle", -4.0, 6.0, 24.0, CREST, Vector3(0.18, 0.08, -0.14)]],
	"muaythai": [["", 6.0, 10.0, 18.0, CREST, Vector3(0.14, 0.2, -0.12)], ["Mantle", -4.0, 7.0, 24.0, CREST, Vector3(0.18, 0.08, -0.14)]],
}

## The hub of the mage's two rings, the great one's size, how far they stand off the feathers
## behind and before.
const ARCANE_AT := Vector3(1.3, 1.06, 0.0)
const ARCANE_R := 0.7
const ARCANE_FACES := [-0.25, 0.36]
const SHARD := preload("res://characters/regalia/wings/shard.gd")

const SPINS := {
	"mage": [[0, "RingA", ARCANE_AT, 1.0], [0, "RingB", ARCANE_AT, -1.0]],
	"mechanic": [[0, "Gear", Vector3(0.95, 0.85, -0.09), 1.0]],
	"parasol": [[0, "Canopy", ParasolWingArt.CHATUR_HUB, 1.0]],
}


@export var beat := 0.0:
	set(value):
		beat = value
		_place()
@export var fold := 0.0:
	set(value):
		fold = value
		_place()
@export var air := 0.0:
	set(value):
		air = value
		_place()

@export var turn := 0.0:
	set(value):
		turn = value
		_place()

var cls := "warrior"
var _fit: Node3D

var _tiers: Array = []

var _spins: Array = []
var _halo: Node3D
var _halo_spin: Node3D
var _glow: MeshInstance3D
var _cape: CapeArt
static var _glow_mats := {}
static var _library: AnimationLibrary


static func build(p_cls: String, _light := false) -> Node3D:
	var art := ChaturWingArt.new()
	art.cls = p_cls if TIERS.has(p_cls) else "warrior"
	art.name = "Wings_chatur_" + art.cls
	art._make()
	return art


static func build_icon_node(p_cls: String) -> Node3D:
	var holder := Node3D.new()
	var wings := build(p_cls, true)
	wings.rotation_degrees = Vector3(0, 180, 0)
	holder.add_child(wings)
	if CapeArt.wears_cape(p_cls):
		holder.set_meta("frame", Vector3(0.0, 0.66, 1.5))
	else:
		holder.set_meta("zoom", 1.08)
	return holder


static func palette(p_cls: String) -> Dictionary:
	var c := ChaturGear.color_of(p_cls)
	var g := ChaturGear.glow_of(p_cls)
	var p := {"c": c, "g": g, "deep": c.darkened(0.42), "pale": c.lerp(Color.WHITE, 0.5), "bone": c.darkened(0.62), "rim": g, "core": CORE}
	match p_cls:
		"darklord":
			p.merge({"deep": Color("0b080f"), "pale": Color("3b2f4d"), "bone": Color("0b080f"), "rim": Color("e0203a")}, true)
		"defender":
			p.merge({"deep": Color("6f86ad"), "pale": Color.WHITE, "bone": Color("5a6f96")}, true)
		"gunslinger":
			p.merge({"c": Color("fff02a"), "bone": Color("1f2a3f"), "deep": Color("2d3c58"), "leaf": Color("7d95b4")}, true)
		"mechanic":
			p.merge({"g": Color("ffb84a"), "rim": Color("ffc978")}, true)
		"priest":
			p.merge({"rim": Color("fff2b8")}, true)
	return p


func _make() -> void:
	_fit = Node3D.new()
	_fit.name = "Fit"
	_fit.scale = Vector3.ONE * FIT
	_fit.position = BACK
	add_child(_fit)
	var p := palette(cls)
	if cls == "muaythai":
		_cape = CapeArt.build_tinted("ChaturCape", {"outer_color": p.c, "outer_deep": Color("b8400c"), "lining_color": Color("4a1606"),
			"trim_color": Color("ffe9a8"), "glow_color": Color("ffd070"), "boxer": 2.0}, cls)
	elif cls == "darklord":
		_cape = CapeArt.build_tinted("ChaturCape", {"outer_color": Color("2a2034"), "outer_deep": Color("08060c"), "lining_color": Color("5a0a16"),
			"trim_color": Color("d01a34"), "glow_color": Color("ff3048"), "capelet_color": Color("2e2238"), "capelet_deep": Color("0a070e"), "gem": Color("ff2a44")})
	if _cape != null:
		var own_player := _cape.get_node_or_null("AnimationPlayer")
		if own_player != null:
			_cape.remove_child(own_player)
			own_player.free()
		var cape_scale: Vector3 = CAPE_SCALE.get(cls, Vector3.ONE)
		_cape.scale = cape_scale
		_cape.position = CAPE_PIVOT - CAPE_PIVOT * cape_scale
		add_child(_cape)
	var rows: Array = TIERS[cls]
	for i in rows.size():
		var row: Array = rows[i]
		var pair := []
		for side in [1.0, -1.0]:
			var holder := Node3D.new()
			holder.name = "Wing%s%s" % [("R" if side > 0 else "L"), String(row[0])]
			StarGearArt._attach(holder, _tier_key(cls, i))
			for spin in SPINS.get(cls, []):
				if int(spin[0]) == i:
					var ring := Node3D.new()
					ring.name = String(spin[1])
					ring.position = spin[2]
					StarGearArt._attach(ring, _spin_key(cls, String(spin[1])))
					holder.add_child(ring)
					_spins.append([ring, float(spin[3])])
			_fit.add_child(holder)
			pair.append(holder)
		_tiers.append([pair[0], pair[1], row])
	_halo = Node3D.new()
	_halo.name = "Halo"
	_halo.position = HALO_AT
	StarGearArt._attach(_halo, _halo_key(cls, false))
	_halo_spin = Node3D.new()
	_halo_spin.name = "HaloSpin"
	StarGearArt._attach(_halo_spin, _halo_key(cls, true))
	_halo.add_child(_halo_spin)
	_fit.add_child(_halo)
	_glow = _glow_quad(p.rim if cls == "darklord" else p.g)
	_fit.add_child(_glow)
	_place()
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	add_child(player)
	player.add_animation_library("", _clips())
	player.play("Idle")


static func _clips() -> AnimationLibrary:
	if _library == null:
		_library = AnimationLibrary.new()
		var src := DragonWingArt._clips()
		for clip in src.get_animation_list():
			var anim := src.get_animation(clip).duplicate(true) as Animation
			if anim.loop_mode != Animation.LOOP_NONE:
				var track := anim.add_track(Animation.TYPE_VALUE)
				anim.track_set_path(track, NodePath(".:turn"))
				anim.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
				anim.track_insert_key(track, 0.0, 0.0)
				anim.track_insert_key(track, anim.length, 1.0)
			_library.add_animation(clip, anim)
	return _library


func _glow_quad(color: Color) -> MeshInstance3D:
	var key := color.to_html()
	if not _glow_mats.has(key):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_texture = VfxKit.soft_dot()
		mat.vertex_color_use_as_albedo = true
		mat.albedo_color = Color(color.r, color.g, color.b, 0.36)
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		MaterialKeeper.keep(mat)
		_glow_mats[key] = mat
	var mi := MeshInstance3D.new()
	mi.name = "Glow"
	mi.mesh = Star500WingArt.glow_mesh(Vector2(2.2, 2.2) if _cape != null else Vector2(3.4, 2.7), 0.62, Vector2(0.0, 0.1))
	mi.set_meta("glow_card", true)
	mi.material_override = _glow_mats[key]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("no_outline", true)
	mi.position = Vector3(0, 0.7, -0.4)
	return mi


func _place() -> void:
	if _cape != null:
		_cape.billow = clampf(0.14 + 0.82 * air + 0.08 * beat, 0.0, 1.0)
		_cape.fold = fold
	if _fit == null:
		return
	if _halo != null:
		_halo.scale = Vector3.ONE * lerpf(1.0, 0.86, fold)
		# The rays sway over the arch; turning they swept across the hair and the neck.
		_halo_spin.rotation.z = sin(turn * TAU) * 0.14
	if _glow != null:
		_glow.scale = Vector3.ONE * (1.0 + 0.07 * beat) * lerpf(1.0, 0.55, fold)
	for spin in _spins:
		(spin[0] as Node3D).rotation.z = turn * PI * 0.5 * float(spin[1])
	for tier in _tiers:
		var row: Array = tier[2]
		var size := float(row[4]) * lerpf(1.0, 0.5, fold)
		var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold), deg_to_rad(float(row[3]) + 30.0 * fold), deg_to_rad(beat * float(row[2]) + float(row[1]) - 96.0 * fold)))
		open = open.scaled(Vector3.ONE * size)
		var pivot: Vector3 = row[5]
		(tier[0] as Node3D).transform = Transform3D(open, pivot)
		(tier[1] as Node3D).transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, pivot * Vector3(-1, 1, 1))


static func _tier_key(p_cls: String, i: int) -> String:
	var key := "chaturwing_%s_%d" % [p_cls, i]
	if StarGearArt._cache.has(key):
		return key
	var b := StarGearArt._builder()
	b["motif"] = GearFinish.wing(Color.WHITE.lerp(Color.from_hsv((palette(p_cls).rim as Color).h if p_cls == "darklord" else ChaturGear.color_of(p_cls).h, 0.62, 1.0), 0.42))
	_cut(b, palette(p_cls), p_cls, i)
	StarGearArt._store(key, b)
	return key


static func _cut(b: Dictionary, p: Dictionary, p_cls: String, i: int) -> void:
	match p_cls:
		"archer": _gale(b, p, i)
		"mage": _arcane(b, p)
		"priest": _seraph(b, p, i)
		"summoner": _spirit(b, p, i)
		"lancer": _thunder(b, p, i)
		"defender": _bastion(b, p, i)
		"assassin": _shadow(b, p, i)
		"bard": _aurora(b, p, i)
		"gunslinger": _volt(b, p, i)
		"lunar": _crescent(b, p, i)
		"mechanic": _reactor(b, p, i)
		"parasol": ParasolWingArt.chatur_cut(b, i)
		"darklord": _obsidian_mantle(b, p) if i == 1 else _obsidian_crest(b, p)
		"muaythai": _flame_mantle(b, p) if i == 1 else _flame_crest(b, p)
		_: _blaze(b, p, i)


static func _spin_key(p_cls: String, ring: String) -> String:
	var key := "chaturspin_%s_%s" % [p_cls, ring]
	if StarGearArt._cache.has(key):
		return key
	var b := StarGearArt._builder()
	var p := palette(p_cls)
	match ring:
		"RingA":
			var r := ARCANE_R
			for z: float in ARCANE_FACES:
				var at := Vector3(0, 0, z)
				_ring(b, at, r, 0.036, WB_GOLD, true)
				for k in 4:
					_lay(b, Star500WingArt._diamond_pts(0.4, 0.17), at + _dir(TAU * k / 4.0) * (r - 0.14), TAU * k / 4.0, 0.02, p.core, true)
		"RingB":
			var r := ARCANE_R * 0.58
			for z: float in ARCANE_FACES:
				_wb_ring(b, Vector3(0, 0, z), r, 0.024, p.pale)
				_star(b, Vector3(0, 0, z), r * 0.98, p.pale)
		"Canopy":
			ParasolWingArt.chatur_canopy(b)
		"Gear":
			var r := 0.5
			_ring(b, Vector3.ZERO, r - 0.06, 0.1, WB_GOLD)
			_wb_ring(b, Vector3(0, 0, -0.02), r * 0.5, 0.035, p.rim)
			for k in 8:
				var a := TAU * k / 8.0
				var tooth := 0.3 if k % 2 == 0 else 0.17
				_lay(b, [Vector2(-0.11, 0), Vector2(0.11, 0), Vector2(0.03, tooth), Vector2(-0.03, tooth)], _dir(a) * (r + 0.01), a, 0.05, WB_GOLD if k % 2 == 0 else WB_GOLD_DEEP)
			for k in 4:
				var a := TAU * k / 4.0 + PI * 0.25
				_lay(b, [Vector2(-0.04, 0), Vector2(0.04, 0), Vector2(0.03, r - 0.1), Vector2(-0.03, r - 0.1)], Vector3.ZERO, a, 0.03, p.deep)
			_oval(b, Vector3(0, 0, -0.03), 0.2, 0.2, p.g, true)
			_star(b, Vector3(0, 0, -0.06), 0.17, p.core)
	StarGearArt._store(key, b)
	return key


static func _halo_key(p_cls: String, spin: bool) -> String:
	var key := "chaturhalo_%s_%d" % [p_cls, int(spin)]
	if StarGearArt._cache.has(key):
		return key
	var b := StarGearArt._builder()
	var p := palette(p_cls)
	var r := HALO_R
	if spin:
		# Seven rays stand on the arch and point outward: the head and its crown stay clear.
		for k in 7:
			var a := deg_to_rad(HALO_OPEN - 16.0) * (k / 3.0 - 1.0)
			var long := k % 2 == 1
			var l := 0.46 if long else 0.22
			var w := 0.15 if long else 0.09
			var at := _dir(a) * (r + 0.05)
			if long:
				_lay(b, [Vector2(0, -l * 0.06), Vector2(w * 0.72, l * 0.2), Vector2(0, l * 1.12), Vector2(-w * 0.72, l * 0.2)], at + Vector3(0, 0, 0.004), a, 0.002, p.c if p_cls != "darklord" else p.rim, true)
			_lay(b, [Vector2(0, 0), Vector2(w * 0.5, l * 0.22), Vector2(0, l), Vector2(-w * 0.5, l * 0.22)], at, a, w * 0.2, p.core if long else p.rim, true)
		Star500WingArt.arch(b, r * 0.92, 0.009, p.core, true, HALO_OPEN - 8.0)
		if p_cls == "priest":
			Star500WingArt.arch(b, r * 1.3, 0.014, p.rim, true, HALO_OPEN - 24.0)
	else:
		Star500WingArt.arch(b, r, 0.028, p.c if p_cls != "darklord" else p.pale, false, HALO_OPEN)
		Star500WingArt.arch(b, r - 0.045, 0.01, p.rim, true, HALO_OPEN, -0.012)
		Star500WingArt.arch(b, r - 0.045, 0.01, p.rim, true, HALO_OPEN, 0.012)
		for a: float in [-HALO_OPEN, -45.0, 45.0, HALO_OPEN]:
			_jewel(b, _dir(deg_to_rad(a)) * r + Vector3(0, 0, -0.03), 0.075, p.c)
	StarGearArt._store(key, b)
	return key


static func _blaze(b: Dictionary, p: Dictionary, i: int) -> void:
	var elbow := Vector3(0.4, 0.4, -0.02)
	var wrist := Vector3(0.8, 0.8, -0.04)
	match i:
		1:
			_great_sword(b, p, wrist + Vector3(-0.1, 0.1, 0.03), 0.3, 3.3, 0.52)
		2:
			_great_sword(b, p, wrist + Vector3(0.05, -0.12, -0.03), 1.62, 2.8, 0.48)
		_:
			_gold_arm(b, [Vector3.ZERO, elbow, wrist], 0.055)
			_great_sword(b, p, wrist, 0.96, 3.1, 0.52, true)
			for k in 4:
				var f := k / 3.0
				_plume(b, p, wrist.lerp(Vector3(0.12, 0.1, 0), f) + Vector3(0, 0, 0.05 + 0.012 * k), lerpf(2.05, 2.85, f), lerpf(1.8, 1.1, f), 0.36, 0.1, p.deep, p.c, 6, 1, 0.3, 0.0, FIRE)
			for k in 3:
				var f := k / 2.0
				_gilt(b, "leaf", wrist.lerp(Vector3(0.1, 0.06, 0), 0.12 + 0.7 * f) + Vector3(0, 0, -0.06 - 0.004 * k), lerpf(1.3, 2.35, f), lerpf(0.78, 0.5, f), 0.27, p.c if k % 2 == 0 else p.deep)
			_jewel(b, wrist + Vector3(0, 0, -0.09), 0.17, p.c)


## One of the great swords of flame; [param guard_on]: the gold flames of its guard (the
## middle sword alone wears them: on all three they crowded the shoulders).
static func _great_sword(b: Dictionary, p: Dictionary, root: Vector3, a: float, l: float, w: float, guard_on := false) -> void:
	var d := _dir(a)
	_lay(b, Star500WingArt._blade_pts(l * 1.04, w * 1.3), root - d * l * 0.02, a, 0.002, p.rim, true)
	_lay(b, Star500WingArt._blade_pts(l, w), root + Vector3(0, 0, 0.001), a, w * 0.03, TRIM)
	_lay(b, Star500WingArt._blade_pts(l * 0.95, w * 0.76), root + d * l * 0.025, a, w * 0.2, p.c)
	_lay(b, Star500WingArt._blade_pts(l * 0.78, w * 0.4), root + d * l * 0.1, a, w * 0.3, FIRE, true)
	_vein(b, root + d * l * 0.16, root + d * l * 0.84, w * 0.14, p.core, w * 0.31)
	var guard := root + d * l * 0.1
	for s: float in ([1.0, -1.0] if guard_on else []):
		_kranok(b, guard + Vector3(0, 0, -0.02), a + s * 1.25, w * 0.95, s)
	_lay(b, Star500WingArt._diamond_pts(w * 0.62, w * 0.4), guard - d * w * 0.24, a, w * 0.3, p.core, true)


static func _gale(b: Dictionary, p: Dictionary, i: int) -> void:
	var bright: Color = (p.c as Color).lerp(Color("b8ffb4"), 0.42)
	if i == 1:
		for k in 3:
			var f := k / 2.0
			_plume(b, p, Vector3(0.12 + 0.1 * k, -0.02, 0.02 + 0.012 * k), lerpf(2.35, 2.95, f), lerpf(2.9, 2.2, f), 0.36, -0.14, p.c, TRIM, 10)
		return
	var elbow := Vector3(0.55, 0.42, -0.02)
	var wrist := Vector3(1.2, 0.78, -0.04)
	var hand := Vector3(1.75, 0.82, -0.05)
	for k in 6:
		var f := k / 5.0
		_plume(b, p, hand.lerp(wrist, f) + Vector3(0, 0, 0.014 * k), lerpf(0.88, 1.9, f), lerpf(2.9, 2.05, f) + 0.25 * sin(f * PI), 0.56, 0.12, p.deep if k % 2 == 0 else p.c, bright, 10)
	for k in 5:
		var f := k / 4.0
		_plume(b, p, wrist.lerp(elbow, f) + Vector3(0, 0, 0.1 + 0.012 * k), lerpf(2.05, 2.75, f), lerpf(1.8, 1.1, f), 0.48, 0.08, p.c, p.deep, 8)
	for k in 5:
		var f := k / 4.0
		_gilt(b, "leaf", hand.lerp(Vector3(0.12, 0.06, 0), 0.04 + 0.9 * f) + Vector3(0, 0, -0.06 - 0.004 * k), lerpf(1.3, 2.5, f), lerpf(0.86, 0.56, f), 0.34, bright if k % 2 == 0 else p.c)
	_gold_arm(b, [Vector3.ZERO, elbow, wrist, hand], 0.065)
	_kranok(b, hand + Vector3(0, 0, -0.07), 0.9, 0.42, 1.0)
	_ring(b, wrist + Vector3(0, 0, -0.1), 0.25, 0.035, TRIM)
	_jewel(b, wrist + Vector3(0, 0, -0.1), 0.15, bright)


## Mage: great feathers of cut night-violet crystal on a gold arm, spreading from the
## two rings of the arcana (RingA and RingB, turning on both faces) with the eye at their hub.
static func _arcane(b: Dictionary, p: Dictionary) -> void:
	var elbow := Vector3(0.56, 0.5, -0.02)
	var hub := ARCANE_AT
	var hand := hub + Vector3(0.16, 0.1, 0)
	var c: Color = p.c
	var night := c.darkened(0.72)
	for k in 8:
		var f := k / 7.0
		var a := lerpf(0.36, 2.5, pow(f, 0.92))
		var l := lerpf(2.55, 1.6, f) * (1.0 + 0.12 * sin(PI * f))
		var dark := night if k % 2 == 0 else c.darkened(0.45)
		SHARD.draw(b, hand.lerp(elbow, f * 0.9) + Vector3(0, 0, 0.02 + 0.014 * k), a, l, lerpf(0.62, 0.5, f), [dark, dark.lerp(c, 0.65), c.lerp(p.pale, 0.45)], TRIM if k % 2 == 0 else p.rim, CORE, 0.045)
	for k in 6:
		var f := k / 5.0
		var root := hand.lerp(Vector3(0.12, 0.08, 0), f * 0.95)
		for z: float in [-0.09, 0.22]:
			SHARD.draw(b, root + Vector3(0, 0, z), lerpf(0.5, 2.72, f), lerpf(1.25, 0.8, f), 0.42, [c.darkened(0.3), c, p.pale], TRIM, CORE, 0.035, [signf(z)])
	_gold_arm(b, [Vector3(0, 0, -0.1), elbow + Vector3(0, 0, -0.12), hub + Vector3(0, 0, -0.14), hand + Vector3(0, 0, -0.12)], 0.05)
	_ribbon(b, [Vector3(0, 0, -0.156), elbow + Vector3(0, 0, -0.176), hub + Vector3(0, 0, -0.196)], [0.02, 0.02, 0.02], [0.02, 0.02, 0.02], p.core, p.core, true)
	for z: float in ARCANE_FACES:
		var eye := hub + Vector3(0, -0.3, z + signf(z) * 0.03)
		_lay(b, Star500WingArt._leaf_pts(0.6, 0.4), eye, 0.0, 0.03, TRIM)
		_lay(b, Star500WingArt._leaf_pts(0.44, 0.25), eye + Vector3(0, 0.08, signf(z) * 0.02), 0.0, 0.03, c.darkened(0.35))
		_lay(b, Star500WingArt._diamond_pts(0.28, 0.12), eye + Vector3(0, 0.17, signf(z) * 0.045), 0.0, 0.01, p.core, true)


static func _seraph(b: Dictionary, p: Dictionary, i: int) -> void:
	var pearl := Color("fffaf0")
	var soft: Color = (p.c as Color).lerp(Color.WHITE, 0.35)
	var amber := Color("ffc21e")
	match i:
		1:
			var top := Vector3(0.42, 0.72, 0.0)
			_gold_arm(b, [Vector3.ZERO, Vector3(0.2, 0.36, 0), top], 0.04)
			for k in 5:
				var f := k / 4.0
				_plume(b, p, top.lerp(Vector3(0.05, 0.1, 0), f) + Vector3(0, 0, 0.014 * k), lerpf(0.04, 0.84, f), lerpf(2.2, 1.35, f) + 0.15 * sin(f * PI), 0.44, 0.06, soft, amber, 7, 0, 0.42, 0.0, Color.WHITE)
		2:
			var low := Vector3(0.5, -0.4, 0.0)
			_gold_arm(b, [Vector3.ZERO, Vector3(0.28, -0.16, 0), low], 0.04)
			for k in 5:
				var f := k / 4.0
				_plume(b, p, low.lerp(Vector3(0.06, -0.05, 0), f) + Vector3(0, 0, 0.014 * k), lerpf(1.98, 2.9, f), lerpf(2.3, 1.35, f) + 0.15 * sin(f * PI), 0.44, -0.06, soft, amber, 7, 0, 0.42, 0.0, Color.WHITE)
		_:
			var elbow := Vector3(0.46, 0.38, -0.02)
			var wrist := Vector3(0.98, 0.8, -0.04)
			var hand := wrist + Vector3(0.2, 0.12, 0)
			for k in 7:
				var f := k / 6.0
				_plume(b, p, hand.lerp(wrist, f) + Vector3(0, 0, 0.014 * k), lerpf(0.72, 1.98, f), lerpf(2.7, 1.9, f) + 0.2 * sin(f * PI), 0.5, 0.08, soft if k % 2 == 0 else p.c, amber, 8, 0, 0.42, 0.0, Color.WHITE)
			for k in 5:
				var f := k / 4.0
				_plume(b, p, wrist.lerp(elbow, f * 0.9) + Vector3(0, 0, 0.12 + 0.012 * k), lerpf(2.05, 2.6, f), lerpf(1.6, 1.05, f), 0.44, 0.05, p.c, amber, 6, 0, 0.42, 0.0, Color.WHITE)
			for k in 5:
				var f := k / 4.0
				_gilt(b, "leaf", hand.lerp(Vector3(0.1, 0.06, 0), 0.04 + 0.9 * f) + Vector3(0, 0, -0.06 - 0.004 * k), lerpf(1.2, 2.4, f), lerpf(0.95, 0.6, f), 0.36, pearl)
			for k in 4:
				var f := k / 3.0
				_gilt(b, "leaf", hand.lerp(Vector3(0.1, 0.06, 0), 0.1 + 0.8 * f) + Vector3(0, 0, -0.1 - 0.004 * k), lerpf(1.2, 2.4, f), lerpf(0.52, 0.34, f), 0.3, pearl)
			_gold_arm(b, [Vector3.ZERO, elbow, wrist, hand], 0.05)
			_jewel(b, wrist + Vector3(0, 0, -0.14), 0.16, pearl)


static func _spirit(b: Dictionary, p: Dictionary, i: int) -> void:
	if i == 1:
		_lobe(b, p, Vector3(0.1, -0.02, 0.03), 2.0, 2.2, 1.05, p.c)
		_lobe(b, p, Vector3(0.08, -0.06, 0.045), 2.55, 1.9, 0.85, p.c.lerp(p.deep, 0.2))
		var tail := _plume(b, p, Vector3(0.4, -0.9, 0.06), 2.6, 2.3, 0.24, -0.3, p.c, TRIM, 10)
		_oval(b, tail[tail.size() - 1], 0.1, 0.1, p.core, true)
		return
	_lobe(b, p, Vector3(0.5, 0.4, 0.0), 0.58, 2.6, 0.96, p.c.lerp(p.deep, 0.2))
	_lobe(b, p, Vector3(0.36, 0.26, 0.015), 1.02, 2.9, 1.16, p.c)
	_lobe(b, p, Vector3(0.18, 0.1, 0.03), 1.48, 2.45, 1.05, p.c.lerp(p.g, 0.3))
	_gold_arm(b, [Vector3.ZERO, Vector3(0.52, 0.42, -0.05)], 0.05)
	_jewel(b, Vector3(0.52, 0.42, -0.1), 0.19, (p.c as Color).lerp(Color("a8fff2"), 0.6))


static func _lobe(b: Dictionary, p: Dictionary, root: Vector3, a: float, l: float, w: float, color: Color) -> void:
	var d := _dir(a)
	var sea: Color = (p.c as Color).lerp(Color("a8fff2"), 0.6)
	_lay(b, Star500WingArt._leaf_pts(l * 1.03, w * 1.14), root - d * l * 0.015, a, 0.002, p.rim, true)
	_lay(b, Star500WingArt._leaf_pts(l, w), root, a, 0.012, TRIM)
	_lay(b, Star500WingArt._leaf_pts(l * 0.93, w * 0.76), root + d * l * 0.035, a, 0.028, color)
	_lay(b, Star500WingArt._leaf_pts(l * 0.7, w * 0.5), root + d * l * 0.09, a, 0.055, color.lerp(sea, 0.6), true)
	_lay(b, Star500WingArt._leaf_pts(l * 0.5, w * 0.26), root + d * l * 0.14, a, 0.078, sea, true)
	_vein(b, root + d * l * 0.05, root + d * l * 0.7, 0.05, TRIM, 0.082)
	var eye := root + d * l * 0.76
	_lay(b, _disc8(w * 0.17), eye, 0.0, 0.05, TRIM)
	_lay(b, _disc8(w * 0.1), eye, 0.0, 0.08, p.core, true)


static func _thunder(b: Dictionary, p: Dictionary, i: int) -> void:
	var elbow := Vector3(0.34, 0.5, -0.02)
	var wrist := Vector3(0.72, 1.08, -0.04)
	var deep: Color = (p.c as Color).darkened(0.5)
	if i == 1:
		for k in 3:
			var f := k / 2.0
			_wb_plume(b, elbow.lerp(Vector3(0.3, 0.06, 0), f) + Vector3(0, 0, -0.03 + 0.012 * k), lerpf(1.68, 2.42, f), lerpf(2.35, 1.5, f), 0.62, 0.06, 1,
				[p.rim, deep, p.c, (p.c as Color).lerp(p.pale, 0.5), p.core], 7, 0.26)
		return
	_arm(b, p, elbow, wrist, 0.045)
	var hand := wrist + Vector3(0.08, 0.18, 0)
	for k in 6:
		var f := k / 5.0
		var l := (lerpf(3.0, 2.2, f) + 0.2 * sin(f * PI)) * 0.6
		_wb_plume(b, hand.lerp(elbow, f * 0.8) + Vector3(0, 0, 0.03 + 0.01 * k), lerpf(0.1, 1.6, f), l, 0.7, 0.05, 0, [p.rim, deep, (p.c as Color).lerp(p.pale, 0.5)], 6)
	var arc: Array[Vector3] = []
	var arc_w: Array = []
	for k in 13:
		var f := k / 12.0
		arc.append(hand.lerp(elbow, f * 0.8) + _dir(lerpf(-0.06, 1.42, f)) * (lerpf(3.0, 2.2, f) + 0.2 * sin(f * PI)) * 0.585 + Vector3(0, 0, -0.045))
		arc_w.append(0.028)
	_ribbon(b, arc, arc_w, arc_w, WB_GOLD, WB_GOLD, true)
	for k in 5:
		var f := k / 4.0
		_spear(b, p, hand.lerp(elbow, f * 0.8) + Vector3(0, 0, -0.05 - 0.008 * k), lerpf(-0.06, 1.42, f), lerpf(3.0, 2.2, f) + 0.2 * sin(f * PI), 0.19, k)
	_wrist_star(b, p, wrist, 0.17)


static func _spear(b: Dictionary, p: Dictionary, root: Vector3, a: float, l: float, w: float, _k: int) -> void:
	var d := _dir(a)
	var neck := root + d * l * 0.585
	_ribbon(b, [root, root.lerp(neck, 0.5), neck], [w * 0.2, w * 0.24, w * 0.24], [w * 0.2, w * 0.24, w * 0.24], (p.c as Color).darkened(0.5), p.c)
	_wb_plume(b, neck - Vector3(0, 0, 0.01), a, l * 0.415, w * 2.5, 0.0, 5, [p.rim, p.c, (p.c as Color).lerp(p.pale, 0.55), p.pale, p.core], 6, 0.36)
	var s := l * 0.27
	for side in [1.0, -1.0]:
		var prong: Array[Vector2] = [Vector2(0, -0.04 * s), Vector2(side * 0.36 * s, 0.2 * s), Vector2(side * 0.4 * s, 0.52 * s), Vector2(side * 0.2 * s, 0.9 * s),
			Vector2(side * 0.25 * s, 0.5 * s), Vector2(side * 0.15 * s, 0.26 * s)]
		_lay(b, prong, neck + Vector3(0, 0, -0.02), a, 0.03, WB_GOLD)
	_lay(b, Star500WingArt._diamond_pts(s * 0.5, s * 0.34), neck - d * s * 0.2 + Vector3(0, 0, -0.03), a, 0.04, WB_GOLD)


static func _bastion(b: Dictionary, p: Dictionary, i: int) -> void:
	var elbow := Vector3(0.55, 0.36, -0.02)
	var wrist := Vector3(1.15, 0.7, -0.04)
	var hand := wrist + Vector3(0.28, 0.08, 0)
	if i == 1:
		for k in 4:
			var f := k / 3.0
			var a := lerpf(0.1, 1.0, f)
			_wb_plume(b, wrist.lerp(elbow, f * 0.5) + _dir(a) * 0.3 + Vector3(0, 0, 0.06 + 0.012 * k), a, lerpf(2.5, 1.9, f) + 0.2 * sin(f * PI), 0.4, 0.0, 1,
				[Color.WHITE, (p.g as Color).lerp(p.deep, 0.5), p.g, p.g, Color.WHITE], 6, 0.3)
		return
	_arm(b, p, elbow, wrist, 0.06)
	for k in 5:
		var f := k / 4.0
		_shield(b, p, hand.lerp(wrist, f) + Vector3(0, 0, 0.014 * k), lerpf(0.98, 2.2, f), lerpf(2.25, 1.65, f) + 0.15 * sin(f * PI), 0.86, k)
	for k in 3:
		var f := k / 2.0
		_shield(b, p, wrist.lerp(elbow, f * 0.9) + Vector3(0, 0, 0.1 + 0.012 * k), lerpf(2.35, 2.9, f), lerpf(1.45, 1.0, f), 0.7, k + 1)
	for k in 4:
		var f := k / 3.0
		_shield(b, p, hand.lerp(Vector3(0.14, 0.08, 0), f * 0.9) + Vector3(0, 0, -0.08 - 0.01 * k), lerpf(0.75, 1.15, f), lerpf(0.78, 0.58, f), 0.52, k)
	for z in [-0.16, 0.2]:
		var at := wrist + Vector3(0, 0, z)
		_wb_ring(b, at, 0.3, 0.045, WB_GOLD)
		for k in 4:
			_lay(b, Star500WingArt._diamond_pts(0.6, 0.2), at + _dir(k * PI * 0.5) * 0.05 + Vector3(0, 0, signf(z) * 0.01), k * PI * 0.5, 0.03, p.g, true)
		_star(b, at + Vector3(0, 0, signf(z) * 0.03), 0.15, p.core)


static func _shield(b: Dictionary, p: Dictionary, root: Vector3, a: float, l: float, w: float, k: int) -> void:
	var d := _dir(a)
	var steel: Color = Color("4f6ea8") if k % 2 == 0 else Color("6f8fc4")
	_wb_plume(b, root, a, l, w, 0.0, 3, [steel, (p.g as Color).lerp(Color.WHITE, 0.25), Color.WHITE, p.g, p.g], 7, 0.14, 0.0, 0.055)
	if w > 0.6:
		for z in [-0.03, 0.03]:
			_lay(b, Star500WingArt._diamond_pts(w * 0.44, w * 0.26), root + d * l * 0.2 + Vector3(0, 0, z), a, 0.02, WB_GOLD)


static func _shadow(b: Dictionary, p: Dictionary, i: int) -> void:
	var elbow := Vector3(0.5, 0.42, -0.02)
	var wrist := Vector3(1.05, 0.75, -0.04)
	var night: Color = (p.c as Color).darkened(0.58)
	var lit: Color = (p.c as Color).lerp(Color("ff5cc4"), 0.6)
	if i == 1:
		for k in 3:
			var f := k / 2.0
			_wb_plume(b, wrist.lerp(elbow, f * 0.7) + Vector3(0, 0.04, 0.05 + 0.012 * k), lerpf(-0.2, 0.62, f), lerpf(2.1, 1.4, f), 0.4, -0.26, 1, [p.rim, lit, night, p.pale, p.c], 8, 0.22)
		return
	_arm(b, p, elbow, wrist, 0.04)
	var hand := wrist + Vector3(0.2, 0.08, 0)
	for k in 4:
		var f := (k + 0.5) / 4.0
		_wb_plume(b, hand.lerp(elbow, f) + Vector3(0, 0, 0.05 + 0.012 * k), lerpf(0.95, 2.4, f), (lerpf(3.1, 1.8, f) + 0.2 * sin(f * PI)) * 0.74, 0.6, 0.2, 1, [p.rim, p.c, night], 8)
	for k in 5:
		var f := k / 4.0
		_wb_plume(b, hand.lerp(elbow, f) + Vector3(0, 0, -0.012 * k), lerpf(0.95, 2.4, f), lerpf(3.1, 1.8, f) + 0.2 * sin(f * PI), 0.56, 0.2, 1, [p.rim, lit, night, p.core, p.c], 9, 0.2)
	for k in 3:
		var f := k / 2.0
		_wb_plume(b, wrist.lerp(Vector3(0.1, 0.06, 0), 0.1 + 0.85 * f) + Vector3(0, 0, -0.08), lerpf(1.5, 2.5, f), lerpf(0.85, 0.6, f), 0.34, 0.1, 1, [p.rim, night, p.c], 6)
	for z in [-0.14, 0.14]:
		var at := wrist + Vector3(0.02, 0.02, z)
		var out := signf(z)
		_oval(b, at, 0.2, 0.2, p.core, true)
		_oval(b, at + Vector3(0.07, 0.05, out * 0.02), 0.19, 0.19, night)
		_wb_ring(b, at + Vector3(0, 0, out * 0.03), 0.24, 0.035, WB_GOLD)
		for s in [1.0, -1.0]:
			var fang: Array[Vector2] = [Vector2(s * 0.2, 0.1), Vector2(s * 0.36, 0.3), Vector2(s * 0.3, 0.52), Vector2(s * 0.08, 0.66), Vector2(s * 0.2, 0.44), Vector2(s * 0.15, 0.26)]
			_lay(b, fang, at + Vector3(0, 0, out * 0.035), -0.75, 0.025, WB_GOLD)


static func _aurora(b: Dictionary, p: Dictionary, i: int) -> void:
	var rose: Color = (p.c as Color).lerp(Color("e0408f"), 0.75)
	var near := 0.055
	if i == 1:
		for k in 3:
			var f := k / 2.0
			var pts := _wb_plume(b, Vector3(0.12, 0.0, near + 0.03 + 0.014 * k), lerpf(1.95, 2.7, f), lerpf(2.7, 2.0, f), 0.56, 0.2, 6, [p.rim, rose, p.pale, p.pale, p.core], 9, 0.14, 0.04)
			_star(b, pts[pts.size() - 1] + Vector3(0, 0, -0.02), 0.13, WB_GOLD)
		return
	var elbow := Vector3(0.3, 0.3, near - 0.02)
	var wrist := Vector3(0.62, 0.56, near - 0.03)
	StarGearArt._line(b, [Vector3(0, 0, near), elbow, wrist], 0.045, WB_GOLD_DEEP)
	for k in 5:
		var f := k / 4.0
		_wb_plume(b, wrist.lerp(Vector3(0.14, 0.14, near), f) + Vector3(0, 0, 0.014 * k), lerpf(0.42, 1.7, f), lerpf(3.0, 2.25, f) + 0.25 * sin(f * PI), 0.95, -0.14, 6,
			[p.rim, rose, (p.pale as Color).lerp(Color.WHITE, 0.4), p.pale, p.core], 9, 0.12)
	for k in 4:
		var f := k / 3.0
		_wb_plume(b, wrist.lerp(Vector3(0.12, 0.1, near), f) + Vector3(0, 0, -0.05 - 0.01 * k), lerpf(0.6, 1.75, f), lerpf(1.5, 1.15, f), 0.62, -0.1, 6, [WB_GOLD, p.pale, Color.WHITE], 7)
	_wrist_star(b, p, wrist, 0.16)
	_star(b, wrist + Vector3(0, 0, -0.1), 0.26, WB_GOLD)


static func _volt(b: Dictionary, p: Dictionary, i: int) -> void:
	var elbow := Vector3(0.5, 0.4, -0.02)
	var wrist := Vector3(1.0, 0.8, -0.04)
	if i == 1:
		for k in 4:
			var f := k / 3.0
			var a := lerpf(1.9, 2.8, f)
			var l := lerpf(1.7, 1.1, f)
			var root := elbow.lerp(Vector3(0.12, 0.04, 0), f) + Vector3(0, 0, 0.05 + 0.012 * k)
			_lay(b, Star500WingArt._heater_pts(l, 0.5), root, a, 0.012, TRIM)
			_lay(b, Star500WingArt._heater_pts(l * 0.93, 0.4), root + _dir(a) * l * 0.03, a, 0.06, p.bone)
			_lay(b, Star500WingArt._heater_pts(l * 0.76, 0.22), root + _dir(a) * l * 0.08, a, 0.09, p.c)
			_lay(b, Star500WingArt._diamond_pts(0.75, 0.26), root + _dir(a) * l * 0.92, a, 0.03, p.g, true)
		return
	_arm(b, p, elbow, wrist, 0.055)
	# Bayonets between the barrels, behind them.
	for k in 3:
		var a := lerpf(0.62, 1.42, k / 2.0)
		var root := wrist + _dir(a) * 0.5 + Vector3(0, 0, 0.09)
		_lay(b, Star500WingArt._heater_pts(1.62, 0.46), root, a, 0.012, TRIM)
		_lay(b, Star500WingArt._heater_pts(1.52, 0.37), root + _dir(a) * 0.04, a, 0.05, p.bone)
		_lay(b, Star500WingArt._heater_pts(1.2, 0.18), root + _dir(a) * 0.14, a, 0.08, p.c)
	for k in 4:
		var f := k / 3.0
		var a := lerpf(0.42, 1.62, f)
		var d := _dir(a)
		var l := lerpf(1.45, 1.2, f)
		var root := wrist + d * 0.12 + Vector3(0, 0, 0.014 * k)
		_lay(b, [Vector2(-0.2, 0), Vector2(0.2, 0), Vector2(0.17, l), Vector2(-0.17, l)], root, a, 0.07, p.bone)
		_lay(b, [Vector2(-0.12, l * 0.1), Vector2(0.12, l * 0.1), Vector2(0.1, l * 0.84), Vector2(-0.1, l * 0.84)], root, a, 0.1, p.c)
		_lay(b, [Vector2(-0.22, l * 0.02), Vector2(0.22, l * 0.02), Vector2(0.22, l * 0.1), Vector2(-0.22, l * 0.1)], root, a, 0.09, TRIM)
		_lay(b, [Vector2(-0.2, l * 0.86), Vector2(0.2, l * 0.86), Vector2(0.27, l * 1.02), Vector2(-0.27, l * 1.02)], root, a, 0.1, TRIM)
		var beam := lerpf(1.9, 1.5, f) + 0.2 * sin(f * PI)
		_lay(b, Star500WingArt._blade_pts(beam * 1.03, 0.44), root + d * (l - 0.04), a, 0.002, p.g, true)
		_lay(b, Star500WingArt._blade_pts(beam, 0.32), root + d * l, a, 0.05, p.c)
		_lay(b, Star500WingArt._blade_pts(beam * 0.8, 0.15), root + d * (l + beam * 0.06), a, 0.085, p.core, true)
	_jewel(b, wrist + Vector3(0, 0, -0.1), 0.2, (p.g as Color).lerp(p.core, 0.4))


static func _crescent(b: Dictionary, p: Dictionary, i: int) -> void:
	if i == 1:
		var low := _plume(b, p, Vector3(0.12, 0.0, 0.04), 1.85, 2.7, 0.62, 0.42, p.c, p.pale, 10, 0, 0.36)
		_cradle(b, low, 0.62, 0.6, true)
		return
	var moon := _plume(b, p, Vector3(0.1, 0.1, 0.0), 1.5, 3.5, 0.82, -0.5, p.c, p.pale, 12, 0, 0.36)
	_cradle(b, moon, 0.82, 0.6, false)
	_plume(b, p, Vector3(0.14, 0.3, -0.03), 1.1, 2.3, 0.5, -0.46, p.pale, Color.WHITE, 8)
	for k in 6:
		var f := k / 5.0
		var at: Vector3 = moon[3 + k]
		_plume(b, p, at + Vector3(0, -0.1, 0.03 + 0.01 * k), lerpf(2.8, 3.0, f), lerpf(1.05, 1.75, sin(f * PI)) * lerpf(1.0, 0.72, f), 0.34, 0.0, p.c, Color.WHITE, 5)
	_star(b, moon[moon.size() - 1] + Vector3(0.1, 0.25, -0.02), 0.16, p.core)
	_jewel(b, Vector3(0.5, 0.42, -0.09), 0.12, MOON)


static func _reactor(b: Dictionary, p: Dictionary, i: int) -> void:
	var elbow := Vector3(0.45, 0.4, -0.02)
	var wrist := Vector3(0.95, 0.85, -0.04)
	if i == 1:
		for k in 3:
			var f := k / 2.0
			var a := lerpf(2.1, 2.75, f)
			var l := lerpf(1.7, 1.15, f)
			var root := elbow.lerp(Vector3(0.12, 0.04, 0), f) + Vector3(0, 0, 0.05 + 0.012 * k)
			StarGearArt._line(b, [root, root + _dir(a) * l * 0.5], 0.05, p.bone)
			_plate(b, p, root + _dir(a) * l * 0.4, a, l * 0.6, 0.4, k)
		return
	_arm(b, p, elbow, wrist, 0.07, false)
	for k in 5:
		var a := lerpf(0.22, 1.95, (k + 0.5) / 5.0)
		_wb_plume(b, wrist + _dir(a) * 0.56 + Vector3(0, 0, -0.05), a, 1.15, 0.22, 0.0, 5, [p.rim, WB_GOLD, (p.core as Color).lerp(WB_GOLD, 0.4)], 4, 0.3, 0.0, 0.02)
	for k in 6:
		var f := k / 5.0
		var a := lerpf(0.22, 1.95, f)
		_plate(b, p, wrist + _dir(a) * 0.62 + Vector3(0, 0, 0.012 * k), a, lerpf(2.5, 1.75, f) + 0.2 * sin(f * PI), 0.48, k)


static func _plate(b: Dictionary, p: Dictionary, root: Vector3, a: float, l: float, w: float, k: int) -> void:
	var c: Color = p.c if k % 2 == 0 else (p.c as Color).lightened(0.12)
	_wb_plume(b, root, a, l, w, 0.0, 2, [p.rim, c.darkened(0.25), c.lerp(WB_GOLD, 0.6), p.g, p.core], 7, 0.26)

const WB_GOLD := Color("ffc93c")
const WB_GOLD_DEEP := Color("c98a1e")


static func _wb_plume(b: Dictionary, root: Vector3, a: float, l: float, w: float, bend: float, shape: int, cols: Array, n := 8, core_w := 0.3, wave := 0.0, edge := 0.035) -> Array[Vector3]:
	var d := _dir(a)
	var side := Vector3(d.y, -d.x, 0)
	var pts: Array[Vector3] = []
	var hw: Array = []
	var rim: Array = []
	var strip: Array = []
	for i in n:
		var u := i / float(n - 1)
		pts.append(root + d * l * u + side * l * (bend * u * u + wave * sin(u * TAU * 0.9) * u))
		var prof := 0.0
		match shape:
			1: prof = u / 0.14 if u < 0.14 else pow(1.0 - (u - 0.14) / 0.86, 0.75)
			2: prof = clampf(minf(0.7 + 1.5 * u, (1.0 - u) / 0.16), 0.0, 1.0)
			3: prof = minf(0.86 + u, 1.0) if u < 0.45 else pow(maxf(cos((u - 0.45) / 0.55 * PI * 0.5), 0.0), 0.7)
			4: prof = pow(sin(PI * pow(u, 0.55)), 0.9) * (1.0 - 0.3 * u)
			5: prof = u / 0.28 if u < 0.28 else pow(1.0 - (u - 0.28) / 0.72, 0.85)
			6: prof = pow(sin(PI * pow(u, 1.2)), 0.55)
			_: prof = pow(sin(PI * pow(u, 0.8)), 0.8)
		hw.append(w * 0.5 * prof)
		rim.append(w * 0.5 * prof + (edge if prof > 0.001 else 0.0))
		strip.append(w * 0.5 * core_w * prof * sin(PI * clampf(u * 1.1, 0.0, 1.0)))
	_ribbon(b, pts, rim, rim, cols[0], cols[0], true)
	var faces: Array[Vector3] = []
	for z in [-0.008, 0.008]:
		faces.assign(pts.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, z)))
		_ribbon(b, faces, hw, hw, cols[1], cols[2])
	if cols.size() >= 5:
		for z in [-0.014, 0.014]:
			faces.assign(pts.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, z)))
			_ribbon(b, faces, strip, strip, cols[3], cols[4], true)
	return pts


static func _wb_ring(b: Dictionary, at: Vector3, r: float, w: float, color: Color, seg := 18) -> void:
	var pts: Array[Vector3] = []
	var ws: Array = []
	for k in seg + 1:
		pts.append(at + _dir(TAU * k / float(seg)) * r)
		ws.append(w)
	_ribbon(b, pts, ws, ws, color, color, true)


## The talons stand off a gold arm at each shoulder, clear of the head between them.
static func _obsidian_crest(b: Dictionary, p: Dictionary) -> void:
	var hand := Vector3(0.86, 0.34, 0.0)
	for k in 3:
		var f := k / 2.0
		var a := lerpf(0.26, 0.92, f)
		var l := lerpf(1.95, 1.55, f)
		var root := hand + Vector3(-0.06 + 0.06 * f, 0.0, 0.03 + 0.012 * k)
		var d := _dir(a)
		_lay(b, Star500WingArt._talon_pts(l * 1.05, 0.5), root - d * 0.04, a, 0.002, p.rim, true)
		_lay(b, Star500WingArt._talon_pts(l, 0.36), root, a, 0.05, p.c if k % 2 == 0 else p.pale)
		_vein(b, root + d * l * 0.12, root + d * l * 0.78, 0.035, p.rim, 0.06)
	_wb_plume(b, hand + Vector3(-0.1, -0.06, -0.02), 1.32, 2.2, 0.86, -0.42, 1, [WB_GOLD, p.pale, p.c, p.rim, Color("ff7a5c")], 11, 0.26)
	_gold_arm(b, [Vector3.ZERO, Vector3(0.44, 0.1, -0.02), hand], 0.055)
	for z in [-0.1, 0.1]:
		var at := hand + Vector3(0.0, 0.06, z)
		_lay(b, Star500WingArt._diamond_pts(0.62, 0.42), at + Vector3(0, -0.24, 0), 0.0, 0.03, WB_GOLD)
		_lay(b, Star500WingArt._diamond_pts(0.44, 0.26), at + Vector3(0, -0.16, signf(z) * 0.03), 0.0, 0.03, p.rim, true)


static func _obsidian_mantle(b: Dictionary, p: Dictionary) -> void:
	for k in 4:
		var f := k / 3.0
		var a := lerpf(1.26, 2.12, f)
		var l := lerpf(2.85, 1.75, f)
		var root := Vector3(0.05 + 0.18 * f, 0.0, 0.01 * k)
		_wb_plume(b, root, a, l, 0.56, 0.1, 1, [p.rim, p.pale, p.c, p.rim, Color("ff7a5c")], 8, 0.22)
		_lay(b, Star500WingArt._diamond_pts(0.5, 0.2), root + _dir(a) * 0.3 + Vector3(0, 0, -0.03), a, 0.025, WB_GOLD)


static func _flame_mantle(b: Dictionary, p: Dictionary) -> void:
	for k in 5:
		var f := k / 4.0
		var a := lerpf(1.24, 2.15, f)
		var l := lerpf(2.8, 1.6, f)
		var root := Vector3(0.05 + 0.18 * f, 0.0, 0.01 * k)
		_plume(b, p, root, a, l, 0.52, 0.0, EMBER, TIGER_GOLD, 9, 2, 0.3, 0.06 if k % 2 == 0 else -0.06)


## The flames stand off a gold arm at each shoulder and lean away: from behind, the head and
## the tiger over it are in the open between the two fans.
static func _flame_crest(b: Dictionary, p: Dictionary) -> void:
	var hand := Vector3(0.92, 0.42, 0.0)
	var root := func(f: float) -> Vector3: return hand.lerp(Vector3(0.62, 0.2, 0.0), f)
	for k in 4:
		var f := (k + 0.5) / 4.0
		_lay(b, Star500WingArt._leaf_pts(lerpf(1.75, 1.15, f), 0.4), (root.call(f) as Vector3) + Vector3(0, 0, 0.03 + 0.012 * k), lerpf(0.34, 1.5, f), 0.02, EMBER)
	for k in 5:
		var f := k / 4.0
		_plume(b, p, (root.call(f) as Vector3) + Vector3(0, 0, 0.012 * k), lerpf(0.34, 1.5, f), lerpf(2.2, 1.35, f) + 0.2 * sin(f * PI), 0.54, 0.0, EMBER, TIGER_GOLD, 9, 2, 0.3, 0.06 if k % 2 == 0 else -0.06)
	_gold_arm(b, [Vector3.ZERO, Vector3(0.46, 0.14, -0.02), hand], 0.06)
	for s in [0, 1]:
		_kranok(b, hand + Vector3(-0.1 + 0.2 * s, 0.02 - 0.06 * s, -0.05), 0.35 + 0.75 * s, 0.5, 1.0)
	_jewel(b, hand + Vector3(0.0, -0.02, -0.09), 0.13, EMBER)

const TRIM := Color("ffc93c")
const FIRE := Color("ff9a3c")
const EMBER := Color("e03c0a")
const TIGER_GOLD := Color("ffd65a")
const MOON := Color("f6fcff")


static func _gold_arm(b: Dictionary, pts: Array[Vector3], thick: float) -> void:
	StarGearArt._line(b, pts, thick, TRIM)


static func _outline(kind: String, l: float, w: float) -> Array[Vector2]:
	match kind:
		"blade": return Star500WingArt._blade_pts(l, w)
		"plume": return Star500WingArt._plume_pts(l, w)
		"heater": return Star500WingArt._heater_pts(l, w)
		"diamond": return Star500WingArt._diamond_pts(l, w)
	return Star500WingArt._leaf_pts(l, w)


static func _gilt(b: Dictionary, kind: String, root: Vector3, a: float, l: float, w: float, color: Color, glow := false) -> void:
	_lay(b, _outline(kind, l, w), root, a, w * 0.03, TRIM)
	_lay(b, _outline(kind, l * 0.86, w * 0.68), root + _dir(a) * l * 0.06, a, w * 0.2, color, glow)


static func _kranok(b: Dictionary, at: Vector3, a: float, s: float, turn: float) -> void:
	var pts: Array[Vector2] = []
	for v in [Vector2(0, 0), Vector2(0.3, 0.1), Vector2(0.44, 0.38), Vector2(0.3, 0.68), Vector2(0.46, 1.0), Vector2(0.08, 0.8), Vector2(-0.16, 0.5), Vector2(-0.2, 0.18)]:
		pts.append(Vector2(v.x * turn, v.y) * s)
	_lay(b, pts, at, a, s * 0.08, TRIM)


static func _disc8(r: float) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	for k in 8:
		pts.append(Vector2(cos(TAU * k / 8.0), sin(TAU * k / 8.0)) * r)
	return pts


static func _jewel(b: Dictionary, at: Vector3, r: float, gem: Color) -> void:
	var pts: Array[Vector2] = []
	for k in 8:
		pts.append(Vector2(sin(TAU * k / 8.0), cos(TAU * k / 8.0)) * r * (1.45 if k % 2 == 0 else 0.92))
	StarGearArt._shape(b, pts, at, r * 0.08, TRIM)
	StarGearArt._shape(b, _disc8(r * 0.74), at, r * 0.55, gem, true)
	for z in [-1.0, 1.0]:
		_star(b, at + Vector3(0, 0, z * r * 0.55), r * 0.42, CORE)


static func _cradle(b: Dictionary, pts: Array[Vector3], w: float, part: float, left: bool) -> void:
	var n := maxi(3, int(pts.size() * part))
	var out: Array = []
	var inn: Array = []
	var faces: Array[Vector3] = []
	for i in n:
		var u := i / float(pts.size() - 1)
		var half := w * 0.5 * pow(sin(PI * pow(u, 0.8)), 0.8)
		var fade := 1.0 - pow(i / float(n - 1), 2.5)
		out.append((half + 0.03) * fade)
		inn.append(-half * 0.45 * fade)
	for z in [-0.02, 0.02]:
		faces.assign(pts.slice(0, n).map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, z)))
		_ribbon(b, faces, out if left else inn, inn if left else out, TRIM, TRIM)


static func _plume(b: Dictionary, p: Dictionary, root: Vector3, a: float, l: float, w: float, bend: float, c0: Color, c1: Color, n := 9, shape := 0, core := 0.3, wave := 0.0, lit := CORE) -> Array[Vector3]:
	var d := _dir(a)
	var side := Vector3(d.y, -d.x, 0)
	var pts: Array[Vector3] = []
	var hw: Array = []
	var rim: Array = []
	var cw: Array = []
	for i in n:
		var u := i / float(n - 1)
		pts.append(root + d * l * u + side * l * (bend * u * u + wave * sin(u * TAU * 0.9) * u))
		var prof := 0.0
		match shape:
			1: prof = u / 0.14 if u < 0.14 else pow(1.0 - (u - 0.14) / 0.86, 0.75)
			2: prof = pow(sin(PI * pow(u, 0.55)), 1.1)
			_: prof = pow(sin(PI * pow(u, 0.8)), 0.8)
		hw.append(w * 0.5 * prof)
		rim.append(w * 0.5 * prof + (0.035 if i > 0 and i < n - 1 else 0.0))
		cw.append(w * 0.5 * prof * core * sin(PI * u))
	_ribbon(b, pts, rim, rim, p.rim, p.rim, true)
	var faces: Array[Vector3] = []
	for z in [-0.008, 0.008]:
		faces.assign(pts.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, z)))
		_ribbon(b, faces, hw, hw, c0, c1)
	for z in [-0.014, 0.014]:
		faces.assign(pts.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, z)))
		_ribbon(b, faces, cw, cw, c1.lerp(lit, 0.5), lit, true)
	return pts


static func _dir(a: float) -> Vector3:
	return Vector3(sin(a), cos(a), 0.0)


static func _lay(b: Dictionary, pts: Array[Vector2], root: Vector3, a: float, thick: float, color: Color, glow := false) -> void:
	StarGearArt._shape(b, pts, root, thick, color, glow, -a)


static func _ribbon(b: Dictionary, pts: Array, wl: Array, wr: Array, c0: Color, c1: Color, glow := false) -> void:
	Star500WingArt._ribbon(b, pts, wl, wr, c0, c1, glow)


static func _oval(b: Dictionary, at: Vector3, rx: float, ry: float, color: Color, glow := false) -> void:
	Star500WingArt._oval(b, at, rx, ry, color, glow)


static func _disc_pts(r: float) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	for k in 12:
		pts.append(Vector2(cos(TAU * k / 12.0), sin(TAU * k / 12.0)) * r)
	return pts


static func _ring(b: Dictionary, at: Vector3, r: float, w: float, color: Color, glow := false) -> void:
	var pts: Array[Vector3] = []
	var ws: Array = []
	for k in 37:
		pts.append(at + _dir(TAU * k / 36.0) * r)
		ws.append(w)
	if glow:
		_ribbon(b, pts, ws, ws, color, color, true)
		return
	for z in [-0.01, 0.01]:
		_ribbon(b, pts.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, z)), ws, ws, color, color)


static func _star(b: Dictionary, at: Vector3, s: float, color: Color) -> void:
	SetGearArt._spark(b, at, s, color)


static func _wrist_star(b: Dictionary, p: Dictionary, at: Vector3, s: float) -> void:
	for z in [-0.07, 0.09]:
		_star(b, at + Vector3(0, 0, z), s, p.rim)
		_star(b, at + Vector3(0, 0, z * 1.25), s * 0.5, p.core)


## The arm every pair hangs on: gold, its bare stretch from the shoulder to the wrist under a
## few short feathers on both faces (from the front it would stick out beside the neck); not
## [param lit], only on the front (the mechanic's gear turns behind).
static func _arm(b: Dictionary, p: Dictionary, elbow: Vector3, wrist: Vector3, thick: float, lit := true) -> void:
	var hand := wrist + (wrist - elbow).normalized() * 0.1
	StarGearArt._line(b, [Vector3.ZERO, elbow, wrist, hand], thick * 0.8, TRIM)
	for k in 4:
		var f := k / 3.0
		var at := wrist.lerp(elbow, f * 1.6) if f < 0.625 else elbow.lerp(Vector3(0.06, 0.04, 0), (f - 0.625) / 0.375)
		for z: float in ([-thick - 0.02, thick + 0.02] if lit else [thick + 0.02]):
			_wb_plume(b, at + Vector3(0, 0.03, z * (1.0 + 0.12 * k)), lerpf(1.75, 2.75, f), lerpf(0.72, 0.5, f), 0.36, 0.0, 0, [TRIM, p.deep, p.get("leaf", p.c)], 5, 0.3, 0.0, 0.025)
	if lit:
		for z in [-thick * 0.8, thick * 0.8]:
			StarGearArt._line(b, [Vector3(0, 0, z), elbow + Vector3(0, 0, z), wrist + Vector3(0, 0, z)], thick * 0.35, p.rim, true)


static func _vein(b: Dictionary, from: Vector3, to: Vector3, w: float, color: Color, z: float) -> void:
	Star500WingArt._stroke(b, from, to, w, color, -z)
	Star500WingArt._stroke(b, from, to, w, color, z)


static func _feather(b: Dictionary, p: Dictionary, kind: String, root: Vector3, a: float, l: float, w: float, color: Color) -> void:
	var d := _dir(a)
	var rim: Array[Vector2]
	var body: Array[Vector2]
	match kind:
		"blade":
			rim = Star500WingArt._blade_pts(l * 1.04, w * 1.3)
			body = Star500WingArt._blade_pts(l, w)
		"plume":
			rim = Star500WingArt._plume_pts(l * 1.04, w * 1.24)
			body = Star500WingArt._plume_pts(l, w)
		"talon":
			rim = Star500WingArt._talon_pts(l * 1.04, w * 1.3)
			body = Star500WingArt._talon_pts(l, w)
		_:
			rim = Star500WingArt._leaf_pts(l * 1.05, w * 1.22)
			body = Star500WingArt._leaf_pts(l, w)
	_lay(b, rim, root - d * l * 0.02, a, 0.002, p.rim, true)
	_lay(b, body, root, a, w * 0.12, color)
	_vein(b, root + d * l * 0.06, root + d * l * 0.84, w * 0.07, p.rim, w * 0.14)


static func _quill(b: Dictionary, p: Dictionary, root: Vector3, a: float, l: float, w: float, bend: float, c0: Color, c1: Color, shape: int, wave := 0.0) -> Array[Vector3]:
	var d := _dir(a)
	var side := Vector3(d.y, -d.x, 0)
	var n := 12
	var pts: Array[Vector3] = []
	var hw: Array = []
	var rim: Array = []
	for i in n:
		var u := i / float(n - 1)
		pts.append(root + d * l * u + side * l * (bend * u * u + wave * sin(u * TAU * 0.9) * u))
		var prof := 0.0
		match shape:
			1: prof = u / 0.14 if u < 0.14 else pow(1.0 - (u - 0.14) / 0.86, 0.75)
			2: prof = pow(sin(PI * pow(u, 0.55)), 0.45)
			3: prof = (0.16 + 0.84 * absf(cos(PI * 1.5 * u + 0.25))) * minf(1.0, u / 0.07) * pow(1.0 - u, 0.3)
			_: prof = pow(sin(PI * pow(u, 0.8)), 0.8)
		hw.append(w * 0.5 * prof)
		rim.append(w * 0.5 * prof + (0.035 if i > 0 and i < n - 1 else 0.0))
	_ribbon(b, pts, rim, rim, p.rim, p.rim, true)
	var faces: Array[Vector3] = []
	for z in [-0.008, 0.008]:
		faces.assign(pts.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, z)))
		_ribbon(b, faces, hw, hw, c0, c1)
	var thread: Array = []
	for i in n:
		thread.append(w * 0.05 * sin(PI * i / float(n - 1)))
	for z in [-0.014, 0.014]:
		faces.assign(pts.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0, z)))
		_ribbon(b, faces, thread, thread, p.core, p.core, true)
	return pts
