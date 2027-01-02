class_name GearedUmbrella
extends RefCounted
## The parasol class's magic umbrella (จอมเวทย์ร่ม), for every look kind. Two meshes: the
## frame (grip, shaft, guard, finial; StarGearArt's surfaces) and the canopy (painted silk in
## one surface; ribs, borders, sash, flowers and tassels in a second, in the gear's finish). The canopy carries one blend shape, "open": 0 is the furled umbrella, its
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
const ALONG := 6
## The gear's finish and embroidery (GearFinish), shared with the class's clothes.
const MOTIF := "parasol"

## The looks. ribs: panels; r, drop: the open canopy's radius and depth; prof: its
## profile; rim: how far the edge reaches out (+, petals) or in (-, scallops) between the
## ribs; sharp: 0 round edge .. 1 pointed; up: the rib ends' upturn; apex: where the canopy
## sits; len: the furled length; slim: the furled width; layers: smaller canopies above it
## [apex, r, drop, len, rim]; hang: what hangs from the rib ends; fringe: a valance; knot:
## what the sash round the furled silk is tied with, how many (knots) and how big; second:
## the sash's and the valance's silk; bloom, bloom2: its flowers, heart to tip.
const LOOKS := {
	"0": {"silk": "oilpaper", "ribs": 8, "r": 0.6, "drop": 0.2, "prof": "cone", "rim": -0.02, "wood": "b08a52", "metal": "b07a42", "rib": "c8a468", "wrap": "8a5236", "second": "b4603a", "gem": "e0a050", "glow": "ffd890", "grip": "hook", "finial": "knob", "plain": true},
	"1": {"silk": "bosang", "ribs": 10, "r": 0.66, "drop": 0.24, "prof": "cone", "rim": -0.05, "wood": "8a4a2a", "metal": "e0b050", "rib": "e8c070", "wrap": "c8404a", "second": "ffd98a", "gem": "ff8a5a", "glow": "ff9ab8", "grip": "hook", "finial": "bead", "hang": "stud", "hang_color": "ffd060", "knot": "bow", "knots": 2, "plain": true},
	"2": {"silk": "mithril", "ribs": 8, "r": 0.68, "drop": 0.34, "prof": "dome", "rim": -0.09, "wood": "3a5878", "metal": "d4e6f2", "rib": "e4f0f8", "wrap": "2a5a78", "second": "5ac8d8", "gem": "5ae0f0", "glow": "8af4ff", "grip": "ring", "finial": "spike", "hang": "bead", "hang_color": "8aeaff", "guard": "cup", "knot": "stone"},
	"3": {"silk": "royal", "ribs": 10, "r": 0.7, "drop": 0.38, "prof": "dome", "rim": 0.0, "wood": "4a1c5a", "metal": "f0b840", "rib": "f0c050", "wrap": "7a2a9a", "second": "e04a8a", "gem": "ff4a7a", "glow": "ffd878", "grip": "scroll", "finial": "crown", "fringe": 0.13, "hang": "tassel", "hang_color": "e04a8a", "guard": "cup", "knot": "bow", "knots": 2},
	"4": {"silk": "dragonfire", "ribs": 8, "r": 0.74, "drop": 0.36, "prof": "pagoda", "rim": -0.17, "up": 0.16, "wood": "2a1414", "metal": "e89a3a", "rib": "f0a848", "wrap": "a02a14", "second": "d8401a", "gem": "ff6a1a", "glow": "ffa030", "grip": "claw", "finial": "horns", "hang": "flame", "hang_color": "ffb84a", "guard": "flames", "knot": "stone"},
	"5": {"silk": "ice", "ribs": 6, "r": 0.8, "drop": 0.26, "prof": "cone", "rim": -0.34, "sharp": 0.8, "wood": "3a6ab0", "metal": "dff0fa", "rib": "eef8ff", "wrap": "3a7ac0", "second": "6ab8f0", "gem": "5ac8ff", "glow": "b8f4ff", "grip": "crystal", "finial": "crystal", "hang": "crystal", "hang_color": "d4f6ff", "guard": "shards", "knot": "stone"},
	"6": {"silk": "shadow", "ribs": 7, "r": 0.8, "drop": 0.42, "prof": "dome", "rim": -0.3, "wood": "1c1428", "metal": "a07ae0", "rib": "b890f0", "wrap": "4a2a80", "second": "6a34b8", "gem": "c45aff", "glow": "b070ff", "grip": "claw", "finial": "crescent", "hang": "claw", "hang_color": "d0a8ff", "guard": "moon", "knot": "stone"},
	"7": {"silk": "holy", "ribs": 12, "r": 0.74, "drop": 0.5, "prof": "bell", "rim": 0.07, "wood": "f4ead0", "metal": "f4bc44", "rib": "f8cc60", "wrap": "e8b84a", "second": "7ac0f0", "gem": "5ab8ff", "glow": "fff2b0", "grip": "ring", "finial": "wings", "fringe": 0.08, "hang": "bead", "hang_color": "8ad4ff", "guard": "wings", "knot": "stone"},
	"8": {"silk": "thunder", "ribs": 8, "r": 0.8, "drop": 0.3, "prof": "pagoda", "rim": -0.2, "sharp": 1.0, "up": 0.08, "wood": "1c2450", "metal": "f8c83c", "rib": "ffd85a", "wrap": "2a3a9a", "second": "3a58d8", "gem": "fff060", "glow": "9ad8ff", "grip": "crystal", "finial": "bolt", "hang": "spike", "hang_color": "ffe060", "guard": "shards", "knot": "stone", "layers": [[1.42, 0.4, 0.17, 0.34, -0.2]]},
	"9": {"silk": "blossom", "ribs": 8, "r": 0.78, "drop": 0.34, "prof": "bloom", "rim": 0.26, "wood": "b8506a", "metal": "f0b84a", "rib": "f8c868", "wrap": "e03a74", "second": "ff8ab4", "gem": "5ae0f4", "glow": "ffd0e0", "grip": "lotus", "finial": "flower", "hang": "rain", "hang_color": "8aeaff", "guard": "ribbon", "knot": "blossom", "layers": [[1.42, 0.46, 0.16, 0.36, 0.3]]},
	"star_50": {"silk": "dawnwood", "ribs": 8, "r": 0.84, "drop": 0.34, "prof": "bloom", "rim": 0.26, "sharp": 0.5, "wood": "6a4a2a", "metal": "f0b83c", "rib": "f4c454", "wrap": "2c7a48", "second": "ff8ab4", "gem": "8affb8", "glow": "ffe08a", "grip": "vine", "finial": "sprout", "hang": "flower", "hang_color": "ffb0c8", "guard": "leaves", "knot": "blossom", "knots": 4},
	"star_100": {"silk": "crystal", "ribs": 8, "r": 0.88, "drop": 0.4, "prof": "cone", "rim": -0.24, "sharp": 1.0, "wood": "24306a", "metal": "d8e6fa", "rib": "eef6ff", "wrap": "2a48c8", "second": "7ab4ff", "gem": "6ab8ff", "glow": "9ae0ff", "grip": "crystal", "finial": "cluster", "hang": "crystal", "hang_color": "d8f2ff", "guard": "shards", "knot": "stone", "knot_size": 0.18, "layers": [[1.44, 0.46, 0.2, 0.34, -0.24]], "bloom": ["ffa8cc", "ffffff"]},
	"star_150": {"silk": "skyking", "ribs": 10, "r": 0.86, "drop": 0.36, "prof": "pagoda", "rim": -0.06, "up": 0.17, "wood": "2a3a9a", "metal": "f4b83c", "rib": "f8c654", "wrap": "4a38b8", "second": "12a0ac", "gem": "4ae0f0", "glow": "c8f0ff", "grip": "scroll", "finial": "spire", "fringe": 0.08, "hang": "bell", "hang_color": "ffd24a", "guard": "wings", "knot": "bow", "knots": 2, "knot_size": 0.2, "layers": [[1.4, 0.56, 0.24, 0.34, -0.06], [1.6, 0.32, 0.15, 0.2, -0.06]], "tip": 1.98},
	"star_200": {"silk": "eclipse", "ribs": 12, "r": 0.88, "drop": 0.3, "prof": "dome", "rim": 0.0, "wood": "1a1020", "metal": "f4a834", "rib": "f8b848", "wrap": "a8142c", "second": "c81c34", "gem": "ff4a2a", "glow": "ffc44a", "grip": "claw", "finial": "eclipse", "hang": "ray", "hang_color": "ffc84a", "guard": "rays", "knot": "bow", "knots": 2, "knot_size": 0.21, "layers": [[1.42, 0.52, 0.18, 0.34, 0.0]], "tip": 1.94},
	"set": {"silk": "blossomrain", "ribs": 10, "r": 0.86, "drop": 0.4, "prof": "bloom", "rim": 0.2, "wood": "7a1a34", "metal": "eebc5c", "rib": "f8cc74", "wrap": "c42a48", "second": "ff9cb8", "gem": "7ae0ff", "glow": "ff9ab8", "grip": "lotus", "finial": "raindrop", "hang": "strand", "hang_color": "9aeaff", "guard": "ribbon", "knot": "blossom", "knots": 3, "knot_size": 0.18, "layers": [[1.4, 0.58, 0.24, 0.34, 0.22], [1.58, 0.34, 0.14, 0.2, 0.26]], "tip": 1.98},
	"divine": {"silk": "goddess", "ribs": 12, "r": 0.88, "drop": 0.46, "prof": "bell", "rim": 0.17, "wood": "fff4f0", "metal": "f4bc44", "rib": "f8ca60", "wrap": "d42c44", "second": "ff7a94", "gem": "7ae0ff", "glow": "ffe0ec", "grip": "lotus", "finial": "goddess", "fringe": 0.07, "hang": "tassel", "hang_color": "e83a54", "guard": "wings", "knot": "bow", "knots": 2, "knot_size": 0.2, "layers": [[1.42, 0.56, 0.24, 0.34, 0.2], [1.6, 0.32, 0.16, 0.22, 0.24]], "tip": 2.02},
	"sky": {"silk": "rainbow", "ribs": 7, "r": 0.88, "drop": 0.44, "prof": "dome", "rim": 0.1, "wood": "e8f4ff", "metal": "f0d088", "rib": "f8e0a0", "wrap": "5ab4f4", "second": "b48cf4", "gem": "8a9aff", "glow": "fff4d8", "grip": "ring", "finial": "rainbow", "hang": "cloud", "hang_color": "ffffff", "guard": "clouds", "knot": "bow", "knots": 2, "knot_size": 0.2, "layers": [[1.44, 0.46, 0.2, 0.36, 0.12]], "tip": 1.86},
	"dragon": {"silk": "dragon", "ribs": 8, "r": 0.88, "drop": 0.4, "prof": "pagoda", "rim": -0.12, "up": 0.22, "wood": "0f5a48", "metal": "f0b83c", "rib": "f8c858", "wrap": "1a7a62", "second": "ff8ab4", "gem": "ff9ab8", "glow": "8affd8", "grip": "naga", "finial": "none", "fringe": 0.08, "hang": "bell", "hang_color": "ffd86a", "knot": "blossom", "layers": [[1.44, 0.54, 0.26, 0.36, -0.12]], "tip": 1.92},
	"heaven": {"silk": "heaven", "ribs": 10, "r": 0.92, "drop": 0.3, "prof": "pagoda", "rim": 0.05, "up": 0.08, "wood": "fff2e4", "metal": "ecc470", "rib": "f4d48c", "wrap": "2fae88", "second": "ffb8d0", "gem": "3ee0a0", "glow": "fff0b0", "grip": "scroll", "finial": "spire", "fringe": 0.09, "hang": "tassel", "hang_color": "f8b4cc", "guard": "seraph", "knot": "blossom", "layers": [[1.38, 0.68, 0.2, 0.28, 0.05], [1.56, 0.48, 0.16, 0.22, 0.05], [1.72, 0.3, 0.12, 0.16, 0.05]], "tip": 2.2},
	"chatur": {"silk": "mekhala", "ribs": 9, "r": 0.96, "drop": 0.46, "prof": "bloom", "rim": 0.28, "up": 0.04, "wood": "fff6ee", "metal": "f0b83c", "rib": "f8c858", "wrap": "1f9aa4", "second": "ff7a66", "gem": "5ceaf4", "glow": "ffe0d0", "grip": "scroll", "finial": "raindrop", "hang": "bead", "hang_color": "fff3e6", "guard": "none", "knot": "bow", "knots": 1, "knot_size": 0.17, "layers": [[1.42, 0.64, 0.26, 0.36, 0.3], [1.62, 0.38, 0.17, 0.22, 0.34]], "tip": 2.24, "bloom": ["ff7088", "ffe4e0"]},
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


## The look's colours, tagged with what they are made of (GearFinish).
static func palette(look: String) -> Dictionary:
	var s := spec(look)
	var metal := Color(s.metal)
	var second := Color(s.get("second", s.wrap))
	var bloom: Array = s.get("bloom", ["ff6a98", "fff0f5"])
	var hang := Color(s.get("hang_color", s.metal))
	return {"metal": GearFinish.metal(metal), "pale": GearFinish.metal(metal.lerp(Color("fff8e0"), 0.5)), "edge": GearFinish.metal(metal.lerp(Color.WHITE, 0.45)), "hem": GearFinish.satin(metal),
		"cloth": GearFinish.satin(Color(s.wrap)), "second": GearFinish.satin(second), "light": GearFinish.satin(second.lerp(Color("fffaf4"), 0.6)),
		"gem": GearFinish.gem(Color(s.gem)), "dark": Color(s.wood) if s.has("plain") else GearFinish.satin(Color(s.wood)), "glow": GearFinish.gem(Color(s.glow)),
		"rib": GearFinish.metal(Color(s.rib)), "hang": GearFinish.pearl(hang) if String(s.get("hang", "")) in ["cloud", "pearls"] else (GearFinish.satin(hang) if String(s.get("hang", "")) == "tassel" else GearFinish.gem(hang)),
		"leaf": GearFinish.satin(Color("3aa060")), "bloom": [GearFinish.satin(Color(bloom[0])), GearFinish.satin(Color(bloom[1]))], "bloom2": [GearFinish.satin(Color("f0a0bc")), GearFinish.satin(Color("fffaf0"))]}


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
		b.motif = MOTIF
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
