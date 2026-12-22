class_name GearedUmbrella
extends RefCounted
## The parasol class's magic umbrella (จอมเวทย์ร่ม), for every look kind. Two meshes: the
## frame (grip, shaft, guard, finial; StarGearArt's two vertex-colour surfaces) and the
## canopy (painted silk with its ribs, stretchers and rim ornaments in one surface, light
## in a second). The canopy carries one blend shape, "open": 0 is the furled umbrella, its
## silk wound round the shaft, 1 the umbrella wide open. UmbrellaPose moves it; nothing
## runs per frame while it rests. Grip at the origin, tip along +Y, as in WeaponKit.

const KIND := "umbrella"
const SILK_DIR := "res://assets/textures/umbrella/"
## The pointed tip of a look without its own "tip", and the left hand's place on the shaft.
const TIP_Y := 1.6
const SUPPORT := 0.34
## How far open the icon shows it.
const ICON_OPEN := 0.94
const ICON_ROTATION := Vector3(52, 0, -30)
## Samples across a panel (rib to rib) and along a rib.
const ACROSS := 6
const ALONG := 7
## A white texel in the corner of every silk painting: the ribs' and beads' own colours.
const WHITE_UV := Vector2(0.012, 0.012)

## The looks. ribs: panels; r, drop: the open canopy's radius and depth; prof: its
## profile; rim: how far the edge reaches out (+, petals) or in (-, scallops) between the
## ribs; sharp: 0 round edge .. 1 pointed; up: the rib ends' upturn; apex: where the canopy
## sits; len: the furled length; slim: the furled width; layers: smaller canopies above it
## [apex, r, drop, len, rim]; hang: what hangs from the rib ends; fringe: a valance.
const LOOKS := {
	"0": {"silk": "oilpaper", "ribs": 8, "r": 0.6, "drop": 0.2, "prof": "cone", "rim": -0.02, "wood": "b08a52", "metal": "8a6a40", "rib": "c8a468", "wrap": "7a4a30", "gem": "d8b070", "glow": "ffd890", "grip": "hook", "finial": "knob"},
	"1": {"silk": "bosang", "ribs": 10, "r": 0.66, "drop": 0.24, "prof": "cone", "rim": -0.05, "wood": "8a4a2a", "metal": "e0b050", "rib": "d8b070", "wrap": "e8c07a", "gem": "ffd060", "glow": "ff9ab8", "grip": "hook", "finial": "bead", "hang": "bead", "hang_color": "ffd060"},
	"2": {"silk": "mithril", "ribs": 8, "r": 0.68, "drop": 0.34, "prof": "dome", "rim": -0.09, "wood": "5a7088", "metal": "cfe2f0", "rib": "b8d0e0", "wrap": "2a5a78", "gem": "5ae0e8", "glow": "8af4ff", "grip": "ring", "finial": "spike", "hang": "stud", "hang_color": "e8f6ff"},
	"3": {"silk": "royal", "ribs": 10, "r": 0.7, "drop": 0.38, "prof": "dome", "rim": 0.0, "wood": "4a1c5a", "metal": "ffcf52", "rib": "e8b848", "wrap": "7a2a9a", "gem": "ff4a7a", "glow": "ffd878", "grip": "scroll", "finial": "crown", "fringe": 0.1, "hang": "tassel", "hang_color": "ffcf52"},
	"4": {"silk": "dragonfire", "ribs": 8, "r": 0.74, "drop": 0.36, "prof": "pagoda", "rim": -0.17, "up": 0.16, "wood": "2a1414", "metal": "e0702a", "rib": "3a1a18", "wrap": "a02a14", "gem": "ff7a1a", "glow": "ffa030", "grip": "claw", "finial": "horns", "hang": "flame", "hang_color": "ff8a20", "band": 1},
	"5": {"silk": "ice", "ribs": 6, "r": 0.8, "drop": 0.26, "prof": "cone", "rim": -0.34, "sharp": 0.8, "wood": "7ab0dc", "metal": "e8f8ff", "rib": "a8dcff", "wrap": "3a7ac0", "gem": "6ad8ff", "glow": "b8f4ff", "grip": "crystal", "finial": "crystal", "hang": "spike", "hang_color": "c8f4ff", "band": 1},
	"6": {"silk": "shadow", "ribs": 7, "r": 0.8, "drop": 0.42, "prof": "dome", "rim": -0.3, "wood": "1c1428", "metal": "7a5ab0", "rib": "2a1c40", "wrap": "4a2a80", "gem": "c45aff", "glow": "b070ff", "grip": "scroll", "finial": "crescent", "hang": "claw", "hang_color": "2a1c40", "band": 1},
	"7": {"silk": "holy", "ribs": 12, "r": 0.74, "drop": 0.5, "prof": "bell", "rim": 0.07, "wood": "f4ead0", "metal": "ffd05a", "rib": "ffe6a0", "wrap": "fffaf0", "gem": "fff0a0", "glow": "fff2b0", "grip": "ring", "finial": "wings", "fringe": 0.06, "hang": "bead", "hang_color": "fff8e0", "guard": "wings", "band": 1},
	"8": {"silk": "thunder", "ribs": 8, "r": 0.8, "drop": 0.3, "prof": "pagoda", "rim": -0.2, "sharp": 1.0, "up": 0.08, "wood": "1c2450", "metal": "ffd23c", "rib": "3a4aa0", "wrap": "2a3a9a", "gem": "fff060", "glow": "9ad8ff", "grip": "crystal", "finial": "bolt", "hang": "spike", "hang_color": "ffe060", "band": 1, "layers": [[1.42, 0.4, 0.17, 0.34, -0.2]]},
	"9": {"silk": "blossom", "ribs": 8, "r": 0.76, "drop": 0.34, "prof": "dome", "rim": 0.26, "wood": "b8506a", "metal": "ffd878", "rib": "ffd0dc", "wrap": "ffb0c8", "gem": "ff6a9a", "glow": "ffd0e0", "grip": "lotus", "finial": "flower", "hang": "drop", "hang_color": "ffe08a", "guard": "ribbon", "band": 1, "layers": [[1.42, 0.46, 0.16, 0.36, 0.3]]},
	"star_50": {"silk": "dawnwood", "ribs": 8, "r": 0.8, "drop": 0.34, "prof": "dome", "rim": 0.24, "sharp": 1.0, "wood": "6a4a2a", "metal": "e8c25a", "rib": "7ac06a", "wrap": "3a7a4a", "gem": "ffb04a", "glow": "ffe08a", "grip": "vine", "finial": "sprout", "hang": "flower", "hang_color": "ffb0c8", "guard": "leaves", "band": 1},
	"star_100": {"silk": "crystal", "ribs": 8, "r": 0.84, "drop": 0.4, "prof": "cone", "rim": -0.24, "sharp": 1.0, "wood": "24306a", "metal": "b8d4ff", "rib": "6a8aff", "wrap": "3a4ac8", "gem": "6ab0ff", "glow": "9ae0ff", "grip": "crystal", "finial": "cluster", "hang": "crystal", "hang_color": "8ac8ff", "guard": "shards", "band": 1, "layers": [[1.44, 0.44, 0.2, 0.34, -0.24]]},
	"star_150": {"silk": "skyking", "ribs": 10, "r": 0.84, "drop": 0.36, "prof": "pagoda", "rim": -0.06, "up": 0.17, "wood": "2a4a8a", "metal": "ffd24a", "rib": "ffdc7a", "wrap": "4a8ae0", "gem": "5ad0ff", "glow": "c8f0ff", "grip": "scroll", "finial": "spire", "fringe": 0.06, "hang": "bell", "hang_color": "ffd24a", "guard": "wings", "band": 1, "layers": [[1.4, 0.54, 0.24, 0.34, -0.06], [1.6, 0.3, 0.15, 0.2, -0.06]], "tip": 1.98},
	"star_200": {"silk": "eclipse", "ribs": 12, "r": 0.86, "drop": 0.3, "prof": "dome", "rim": 0.0, "wood": "1a1020", "metal": "ffb63a", "rib": "ff9a30", "wrap": "5a1a2a", "gem": "ff6a2a", "glow": "ffc44a", "grip": "claw", "finial": "eclipse", "hang": "ray", "hang_color": "ffc04a", "guard": "rays", "band": 1, "layers": [[1.42, 0.5, 0.18, 0.34, 0.0]], "tip": 1.94},
	"set": {"silk": "blossomrain", "ribs": 10, "r": 0.84, "drop": 0.4, "prof": "dome", "rim": 0.2, "wood": "7a1a34", "metal": "e8c06a", "rib": "ffd890", "wrap": "c8324a", "gem": "7ae0ff", "glow": "ff9ab8", "grip": "lotus", "finial": "raindrop", "hang": "rain", "hang_color": "a8ecff", "guard": "ribbon", "band": 1, "layers": [[1.4, 0.58, 0.24, 0.34, 0.22], [1.58, 0.34, 0.14, 0.2, 0.26]], "tip": 1.98},
	"divine": {"silk": "goddess", "ribs": 12, "r": 0.88, "drop": 0.46, "prof": "bell", "rim": 0.17, "wood": "fff4f0", "metal": "ffce54", "rib": "ffe49a", "wrap": "ff8aa8", "gem": "7ae0ff", "glow": "ffe0ec", "grip": "lotus", "finial": "goddess", "fringe": 0.05, "hang": "tassel", "hang_color": "ff6a8a", "guard": "wings", "band": 1, "layers": [[1.42, 0.56, 0.24, 0.34, 0.2], [1.6, 0.32, 0.16, 0.22, 0.24]], "tip": 2.02},
	"sky": {"silk": "rainbow", "ribs": 7, "r": 0.88, "drop": 0.44, "prof": "dome", "rim": 0.1, "wood": "e8f4ff", "metal": "ffe08a", "rib": "ffffff", "wrap": "7ad8ff", "gem": "b48aff", "glow": "fff4d8", "grip": "ring", "finial": "rainbow", "hang": "cloud", "hang_color": "ffffff", "guard": "clouds", "band": 1, "layers": [[1.44, 0.46, 0.2, 0.36, 0.12]], "tip": 1.86},
	"dragon": {"silk": "dragon", "ribs": 8, "r": 0.88, "drop": 0.4, "prof": "pagoda", "rim": -0.12, "up": 0.22, "wood": "0f5a48", "metal": "f0c44a", "rib": "f4d070", "wrap": "1a7a62", "gem": "ff9ab8", "glow": "8affd8", "grip": "claw", "finial": "pearl", "fringe": 0.06, "hang": "bell", "hang_color": "ffd86a", "band": 1, "layers": [[1.44, 0.54, 0.26, 0.36, -0.12]], "tip": 1.92},
	"heaven": {"silk": "heaven", "ribs": 12, "r": 0.9, "drop": 0.3, "prof": "pagoda", "rim": 0.05, "up": 0.08, "wood": "fff2d0", "metal": "ffcf4a", "rib": "ffe08a", "wrap": "f4e8c8", "gem": "5af0c0", "glow": "fff0b0", "grip": "scroll", "finial": "spire", "fringe": 0.09, "hang": "tassel", "hang_color": "ffd45a", "guard": "seraph", "band": 1, "layers": [[1.36, 0.68, 0.2, 0.28, 0.05], [1.52, 0.5, 0.16, 0.2, 0.05], [1.66, 0.34, 0.12, 0.14, 0.05], [1.78, 0.2, 0.09, 0.1, 0.05]], "tip": 2.2},
	"chatur": {"silk": "mekhala", "ribs": 9, "r": 0.96, "drop": 0.46, "prof": "dome", "rim": 0.28, "up": 0.04, "wood": "eafff8", "metal": "ffc93c", "rib": "ffe08a", "wrap": "2ab89a", "gem": "5affc8", "glow": "c8fff0", "grip": "naga", "finial": "none", "fringe": 0.0, "hang": "pearls", "hang_color": "f4fffa", "guard": "none", "band": 1, "layers": [[1.42, 0.64, 0.26, 0.36, 0.3], [1.62, 0.38, 0.17, 0.22, 0.34]], "tip": 2.24},
}

static var _canopies := {}
static var _silks := {}


static func release_cache() -> void:
	_canopies.clear()


static func is_look(look: String) -> bool:
	return StarGearData.kind_from_look(look) == KIND


static func key_of(look: String) -> String:
	for head in ["divine", "set", "sky", "dragon", "heaven", "chatur"]:
		if look.begins_with(head + "_"):
			return head
	if look.begins_with("star_"):
		return "star_%d" % [50, 100, 150, 200][clampi(StarGearData.index(StarGearData.stars_from_look(look)), 0, 3)]
	return str(clampi(int(look.rsplit("_", true, 1)[-1]), 0, 9))


static func spec(look: String) -> Dictionary:
	return LOOKS[key_of(look)]


## The point the magic leaves from, in the weapon's own space.
static func tip(look: String) -> Vector3:
	return Vector3(0, float(spec(look).get("tip", TIP_Y)), 0)


static func palette(look: String) -> Dictionary:
	var s := spec(look)
	return {"metal": Color(s.metal), "edge": Color(s.metal).lerp(Color.WHITE, 0.45), "cloth": Color(s.wrap), "gem": Color(s.gem),
		"dark": Color(s.wood), "glow": Color(s.glow), "rib": Color(s.rib), "hang": Color(s.get("hang_color", s.metal))}


static func build(look: String) -> Node3D:
	if ChaturGearArt.is_look(look):
		return ChaturGearArt.build(look)
	if look.begins_with("dragon_"):
		return DragonGearArt.build(look)
	var root := Node3D.new()
	root.name = look
	var key := "umbrella|" + key_of(look)
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		UmbrellaFrame.draw(b, palette(look), spec(look))
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	dress(root, look)
	return root


## Adds the canopy and the marks UmbrellaPose reads to a frame built elsewhere
## (DragonGearArt, ChaturGearArt). [param fixed] >= 0: a still canopy that far open (icons).
static func dress(root: Node3D, look: String, fixed := -1.0) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Canopy"
	mi.mesh = canopy_mesh(look, fixed)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("no_outline", true)
	# Culled by the furled box otherwise.
	mi.extra_cull_margin = 1.2
	root.add_child(mi)
	root.set_meta("star_gear", true)
	root.set_meta("weapon_kind", KIND)
	root.set_meta("umbrella", true)
	root.set_meta("tip", tip(look))


## The icon: the umbrella open, seen from above its painted silk.
static func build_icon_node(look: String) -> Node3D:
	var root := Node3D.new()
	var held := WeaponKit.build(look)
	var old := held.get_node("Canopy") as MeshInstance3D
	held.remove_child(old)
	old.free()
	dress(held, look, ICON_OPEN)
	root.add_child(held)
	root.rotation_degrees = ICON_ROTATION
	root.set_meta("frame", _frame(root))
	return root


## The picture's middle and width (tests/tools/icons.gd) round what is really there: a
## turned dome fills little of its box.
static func _frame(root: Node3D) -> Vector3:
	var low := Vector2.INF
	var high := -Vector2.INF
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var xf := mi.transform
		var up := mi.get_parent() as Node3D
		while up != null:
			xf = up.transform * xf
			up = up.get_parent() as Node3D
		for s in mi.mesh.get_surface_count():
			for v: Vector3 in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var q := xf * v
				low = low.min(Vector2(q.x, q.y))
				high = high.max(Vector2(q.x, q.y))
	return Vector3((low.x + high.x) * 0.5, (low.y + high.y) * 0.5, maxf(high.x - low.x, high.y - low.y) * 1.06)


static func all_looks() -> Array[String]:
	var out: Array[String] = []
	for i in 10:
		out.append("%s_%d" % [KIND, i])
	return out


# --- Canopy -----------------------------------------------------------------------------

static func silk_material(silk: String) -> StandardMaterial3D:
	if not _silks.has(silk):
		var m := StandardMaterial3D.new()
		var path := SILK_DIR + silk + ".png"
		m.albedo_texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
		m.vertex_color_use_as_albedo = true
		m.roughness = 0.7
		m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.texture_repeat = false
		MaterialKeeper.keep(m)
		_silks[silk] = m
	return _silks[silk]


static func canopy_mesh(look: String, fixed := -1.0) -> ArrayMesh:
	var key := "%s|%.2f" % [key_of(look), fixed]
	if _canopies.has(key):
		return _canopies[key]
	var s := spec(look)
	var c := UmbrellaCanopy.new()
	c.draw(s, palette(look))
	var mesh := c.commit(silk_material(String(s.silk)), fixed)
	_canopies[key] = mesh
	return mesh
