class_name WingDye
extends RefCounted
## The colours of a pair of wings follow the armour it is worn with (LOOKS), so one art a
## class looks made for every set: same shapes, same light, other dyes. Each colour of the
## art is one of four things, told by its hue: gold (stays gold, or takes the metal of a
## silver set), the art's second colour (SECOND: goes to the set's accent), a white or a
## grey (a breath of the set's light), and all the rest, which runs down the set's own
## colour from its light to its deep. Alpha (GearFinish's material tag) is kept.
##
## A dyed mesh lives in StarGearArt._cache beside the one it was made from (some 100 KB a
## pair, no draw call more), a dyed material here; both are shared by every wearer.
## Wings worn with an armour that is not in LOOKS, with none, or in an icon keep their own
## colours, and so do the pairs that belong to a set (★500, Chaturapak; Dragon God with ★250).
## Under a costume with an outfit of its own (CostumeOutfit) every pair but the Legendary
## Guild Wings takes the costume's colours (COSTUMES) instead: the armour is not seen then.

## An armour's dye, by class: [colour, light, accent, metal ("" gold stays), deep ("" a dark
## shade of the colour)]. Read off the armour as painted (characters/regalia/*_regalia.gd).
## "tier art" is for that pair alone ("star", "dragon"), where the class's others match undyed.
const LOOKS := {
	"warrior": {
		"star50": ["1c8258", "d8f2e0", "3fe0a0"], "star100": ["2a62ae", "dcecfa", "45c8ff", "dbe6f2", "1c3f80"],
		"star150": ["b81e2c", "fff4e0", "3f86e8"], "star200": ["642a8e", "e0c4f2", "b84ee8", "", "2c1640"],
		"sky": ["2f7fd0", "eaf4fc", "8fdcff", "", "1b4f9c"], "heaven": ["2aa07c", "fbf6ea", "58e0b4"]},
	"archer": {
		"star100": ["2f69ac", "def0fc", "8fdcf4", "dbe6f2", "1b3f78"], "star150": ["2c58a8", "e8f0fa", "86c4f0", "", "1b3268"],
		"star200": ["6a37a0", "e0ccf6", "c88aff", "", "2c1b48"], "sky": ["6cb2e6", "eef8ff", "b4e2f4", "", "3f86c4"],
		"heaven": ["308d71", "f6f2e4", "8fe0c4"]},
	"lancer": {
		"divine dragon": ["b02430", "ffe6c8", "ff9a3c", "", "5c1018"],
		"star50": ["1f7d58", "d4efd8", "58d89c"], "star100": ["2c6ca6", "dcecf8", "68cfe8", "dbe6f2", "17406c"],
		"star200": ["80309c", "f2d0f6", "e070ff", "", "2c1a48"], "set": ["2a4aa4", "fff2b4", "ffe34a", "", "14204c"],
		"sky": ["2e80c0", "dff1fb", "94d6ee", "", "1b4f84"], "heaven": ["228369", "f6f2e4", "8fe0c4"]},
	"mage": {
		"star50": ["1a7466", "dceee0", "3fb890"], "star100": ["2c5cb4", "dcebfa", "6aaef0", "dbe6f2", "1a3474"],
		"star200": ["56268e", "ecc8ee", "c23a94", "", "220f3e"], "set": ["53249a", "eecdf6", "d850b8", "", "1c0d44"],
		"sky": ["66a4ec", "eef6ff", "a9d4fa", "", "3c74c8"], "heaven": ["6c57b5", "f6f1fa", "c3b1ed"]},
	"priest": {
		"star50": ["1c8a60", "eef4e2", "7ad8a4"], "star100": ["2456b8", "e2ecf8", "78b8f4", "", "16307a"],
		"star150": ["b8264a", "faeedd", "f08a70", "", "5c0e26"], "star200": ["5c2aa4", "efe6fa", "b478f4", "", "28104e"],
		"divine": ["1f8a7c", "eef2e6", "7ad8c4"], "set": ["dc5a3c", "fff1d6", "ffb44a", "", "a02a44"],
		"sky": ["4690d6", "f2f2ec", "a4d2f0", "", "2752a4"], "heaven": ["17956c", "f8f4e6", "a3d9c2"]},
	"assassin": {
		"star200 dragon": ["5c2496", "e0c4f8", "d850c8", "", "1c0e34"], "divine dragon": ["43308a", "f0c8e6", "f08cc0", "", "20184c"],
		"star50": ["1c6a58", "a8f0d4", "50e8b0", "", "0f2c30"], "star100": ["3f72a8", "cfe6f6", "78ccf0", "dbe6f2", "1c3560"],
		"star150": ["34508e", "b8cef0", "8cb8ff", "", "172448"], "set": ["7c1426", "ff9aa8", "ff2f4e", "", "190c14"],
		"sky": ["a6b6ec", "f6f6ff", "f4a0c2", "f0d2b8", "7f90d4"], "heaven": ["4c58a4", "f0f0fa", "a8b4d8"]},
	"defender": {
		"sky star": ["1f7c5c", "eef0dc", "7fd8e8", "", "0f4434"],
		"star50": ["1f6e5a", "cfe8dc", "4fc09c"], "star100": ["2c5aa6", "dbe7f4", "6fb0ee", "dbe6f2", "17305e"],
		"star150": ["30509a", "dce6f4", "6496e4", "", "152856"], "star200": ["5a3090", "ccb4ec", "8a48d4", "", "2a1c4c"],
		"set": ["2c6cb0", "e2f2fc", "84daff", "dbe8f2", "123260"], "heaven": ["2a55a4", "f2f0e8", "7fb0ea"]},
	"darklord": {
		"star50 star": ["1f6a50", "e8d8b0", "c8283c", "", "10302a"],
		"star100": ["384c8c", "ccdaf0", "62c8f4", "dbe6f2", "1c2958"], "divine": ["8e1e34", "f4b0a8", "ff5a6a", "", "2d1016"],
		"set": ["45306e", "ccb8f0", "7cf060", "", "1c1230"], "sky": ["27788a", "c2e8f0", "62dcc4", "c6dae6", "22406c"],
		"heaven": ["2a8068", "f4ecd8", "8a78d0"]},
	"summoner": {
		"star100": ["4a7cb4", "e4eef8", "7cc4f0", "dbe6f2", "274c84"], "star150": ["22628e", "f8dfae", "ffb648", "", "12324e"],
		"star200": ["55288a", "d8baf4", "b862e4", "", "20123c"], "divine": ["b43c34", "fbe6d0", "2f9c84", "", "5c1a1c"],
		"set": ["36a2b6", "dcf4f8", "7ff4ff", "", "1a6272"], "sky": ["9c94de", "f3f1fb", "bccafa", "e6dcf0", "6a68bc"],
		"heaven": ["30997f", "f8f2e2", "9fe4cc"]},
	"bard": {
		"star50": ["d8587e", "f6dccc", "2f9a70"], "star100": ["3468c4", "dce8f6", "2446a0", "dbe6f2", "1a3a88"],
		"star150": ["c02440", "f6c0a8", "7c1226", "", "6c1024"], "star200": ["b83490", "f0c0e6", "5426a0", "", "5a1660"],
		"set": ["a83cb0", "ecd0f8", "28b8b4", "", "4a1a70"], "sky": ["6a62c4", "eeecfa", "86d0f0", "", "4a42a0"],
		"heaven": ["ec84ae", "fbf0ea", "58c4a4"]},
	"muaythai": {
		"divine dragon": ["b4202a", "fff4e0", "ffd25a", "", "5c0e16"],
		"star100": ["2450b4", "dfeafa", "62bcff", "dbe6f2", "13297a"], "star200": ["5e2090", "f2dcfa", "c860ff", "", "280a48"],
		"sky": ["2068b4", "e6f0f8", "66dccc", "", "123c78"], "heaven": ["1a8468", "fbf4e0", "ffd878"]},
	"gunslinger": {
		"star50": ["21705a", "e8ecd8", "f0b050", "", "12382e"], "star100": ["3c78bc", "d2eaff", "62ccff", "dbe6f2", "1c4684"],
		"star150": ["2a4c98", "e6edf8", "62a4f4", "", "16285c"], "star200": ["643698", "e2d0f6", "c678ff", "", "281a42"],
		"divine": ["2f4a86", "e6eaf2", "28b8d4", "", "18264c"], "set": ["1f5272", "d8f2f6", "3ae8e0", "", "10263c"],
		"sky": ["429fbe", "e8f5f8", "78eccc", "", "286a88"], "heaven": ["268f7e", "f4f4ea", "8fe4d4"]},
	"lunar": {
		"divine dragon": ["7c62b8", "f6f0fb", "c8b0ee", "", "3a2c78"],
		"star50": ["d690b0", "f8e8ee", "2f8c72"], "star100": ["3f82bc", "e4f1f9", "86cdea", "dbe6f2", "1c4a7c"],
		"star150": ["d8842c", "f8d898", "b8641c", "", "7c3c1c"], "star200": ["7c409e", "e4d2f6", "fd5cc7", "", "2c1a4c"],
		"set": ["4058ac", "e2e9f9", "a4b8f4", "", "18245c"], "sky": ["9cb8e2", "faf0ee", "eebcae", "", "6c8cc6"],
		"heaven": ["7464b8", "f6f2f8", "c0b4e4"]},
	"mechanic": {
		"divine dragon": ["b0562a", "fbf0dc", "2f9c90", "", "5c2a14"],
		"star50": ["1f7a50", "f0e4c0", "e0702c"], "star100": ["2650ac", "e2eaf6", "68b4ff", "", "122c70"],
		"star150": ["9c2016", "ffe6b4", "ff6a2c", "", "2c100c"], "star200": ["562494", "f6e8cc", "b478ff", "", "220c44"],
		"sky": ["3490da", "e8f3f9", "94d4f6", "", "1a62ac"], "heaven": ["1c9072", "f8f0de", "9fe0c4"]},
	"parasol": {
		"star50 star": ["dc5a86", "fdf0f3", "3fae7c", "", "a83060"],
		"star100": ["3a68cc", "eaf0fb", "86b4f2", "dbe6f2", "1f48a0"], "star150": ["6630ac", "e6dcf8", "22a8b0", "", "2c125c"],
		"star200": ["c0162e", "ffc0a4", "e87a30", "", "34101e"], "divine": ["d63c56", "fdf0f0", "f79ab4", "", "9c1c38"],
		"set": ["e0587e", "fdf0f3", "f8a8c4", "", "b02c50"], "sky": ["e29cd4", "fdf2f8", "7cc0f4", "", "a07cdc"],
		"heaven": ["f0a8bc", "fbf2ec", "4cbc98"]},
}
## A costume's dye, for the wings of every class: as LOOKS.
const COSTUMES := {
	"sakura": ["f0588c", "fff0f5", "ffb0d0", "", "a81c56"],
	"midnight": ["2f3c94", "dfe6ff", "8ea6ff", "d3dcf2", "141a4c"],
	"kitsune": ["e2441e", "fff6ea", "ff9a4a", "", "8e1c14"],
	"seafoam": ["35b4cf", "effcfb", "ff8272", "e4ebf3", "1b7f9e"],
	"royal": ["b4132f", "fff6e6", "2f62d8", "", "5e0a1e"],
	"shadow": ["5f38b4", "d8c6ff", "ff3ecb", "8f7ad0", "1f1238"],
	"celestial": ["9dbdf4", "ffffff", "c0b4f4", "", "4c66c0"],
	"loykrathong": ["0f7a52", "fff2d6", "ff8fbc", "", "0a3f2c"],
	"santa": ["bd1026", "ffffff", "1c8a4c", "", "640616"],
	"dragon_god": ["12997c", "f1fff6", "7dffd8", "", "0a4a50"],
	"maze_sovereign": ["b82a1e", "ffe0a0", "1fb583", "", "1a151f"],
}
## The second colour of a class's art, as spans of hue: of its Lv.100 and ★100 pairs, and
## where another art of the class has its own (cls_star, cls_dragon).
const JADE := [[0.37, 0.5]]
const FIRE := [[0.023, 0.085]]
const SECOND := {
	"warrior": FIRE, "archer": [[0.5, 0.62]], "lancer": [[0.045, 0.085]], "mage": [[0.69, 0.86]], "priest": [[0.4, 0.53], [0.9, 1.0]],
	"assassin": [[0.86, 1.0], [0.0, 0.03]], "defender": [[0.69, 0.86]], "darklord": [[0.82, 0.92]], "summoner": [[0.6, 0.86]],
	"bard": [[0.6, 0.8]], "muaythai": FIRE, "gunslinger": [[0.47, 0.53]], "mechanic": [[0.06, 0.085]], "mechanic_star": [],
	"parasol": [[0.8, 1.0], [0.0, 0.06]],
	"warrior_dragon": JADE, "archer_dragon": [], "lancer_dragon": JADE, "mage_dragon": JADE, "priest_dragon": [[0.0, 0.085], [0.9, 1.0]],
	"assassin_dragon": [[0.92, 1.0], [0.0, 0.04]], "defender_dragon": JADE, "darklord_dragon": JADE, "summoner_dragon": [], "bard_dragon": JADE,
	"gunslinger_dragon": [], "lunar_dragon": [[0.64, 0.86]], "mechanic_dragon": [], "parasol_dragon": JADE,
}
## Where gold begins (its hue) in an art whose feathers are nearly gold themselves.
const GOLD_FROM := {"mechanic_star": 0.104}
## Dyed materials kept (each a handful of uniforms).
const KEEP := 256
static var _materials := {}
static var _looks := {}


## What a pair of wings takes its colours from: the costume's id under a costume that hides
## the armour, else the armour.
static func source(costume: String, armor: Variant) -> Variant:
	return costume if CostumeOutfit.has(costume) else armor


## The dye key of what source() gave ("" for one that leaves the wings as they are).
static func armor_tier(armor: Variant) -> String:
	if armor is String and COSTUMES.has(armor):
		return "costume_%s" % armor
	if not armor is Dictionary:
		return ""
	if ChaturGear.is_item(armor):
		return "chatur"
	if Star500Gear.is_item(armor):
		return "heaven"
	if Star350Gear.is_item(armor):
		return "sky"
	if SetGearData.is_item(armor):
		return "set"
	if DivineGearData.is_item(armor):
		return "divine"
	return "star%d" % int(armor.star_tier) if StarGearData.is_star(armor) else ""


## [param root], a pair of [param cls]'s wings just built ([param art]: "lv100", "star",
## "dragon", "heaven" or "chatur"), in the colours of [param armor] (source()). Returns it.
static func wear(root: Node3D, cls: String, art: String, armor: Variant) -> Node3D:
	var tier := armor_tier(armor)
	# (The Dragon God's pair is drawn for the ★250 set, and the fighter's has a sky robe of its own.)
	if root == null or tier == "" or (art in ["heaven", "chatur"] and not armor is String) or (art == "dragon" and (tier == "set" or (cls == "muaythai" and tier == "sky"))):
		return root
	var look := _look(cls, tier, art)
	if look.is_empty():
		return root
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		var over := mi.material_override as ShaderMaterial
		if over != null and over.shader == CapeArt.SHADER:
			# A cape's cloth is its own: dyed where it is.
			_dye_shader(over, look)
			continue
		if mi.material_override != null:
			mi.material_override = _material(mi.material_override, look)
		else:
			for i in mi.mesh.get_surface_count():
				var own := mi.get_active_material(i)
				var dyed := _material(own, look)
				if dyed != own:
					mi.set_surface_override_material(i, dyed)
		if mi.mesh is ArrayMesh:
			mi.mesh = _mesh(mi.mesh, look)
	return root


static func _look(cls: String, tier: String, art: String) -> Dictionary:
	var key := "%s_%s_%s" % [cls, tier, art]
	if not _looks.has(key):
		var rows: Dictionary = LOOKS.get(cls, {})
		var row: Array = COSTUMES.get(tier.trim_prefix("costume_"), rows.get(tier, rows.get("%s %s" % [tier, art], [])))
		if row.is_empty() and tier == "chatur":
			var c := ChaturGear.color_of(cls)
			row = [c.to_html(false), c.lerp(Color.WHITE, 0.8).to_html(false), ChaturGear.glow_of(cls).to_html(false)]
		var look := {}
		if not row.is_empty():
			var main := Color(row[0])
			var accent := Color(row[2])
			var deep := Color(row[4]) if row.size() > 4 and row[4] != "" else main.darkened(0.5)
			var own := "%s_%s" % [cls, art]
			# (The sky's pastels keep their dark lines soft.)
			look = {"key": key, "gold": float(GOLD_FROM.get(own, 0.085)), "light": Color(row[1]), "deep": deep, "metal": Color(row[3]) if row.size() > 3 and row[3] != "" else null,
				"main": [deep.darkened(0.35 if tier == "sky" else 0.6), deep, main, Color(row[1])], "accent": [accent.darkened(0.8), accent.darkened(0.5), accent, accent.lightened(0.6)],
				"second": SECOND.get(own, SECOND.get(cls, [])), "memo": {}}
		_looks[key] = look
	return _looks[key]


## One colour of the art in its new dye.
static func dye(c: Color, look: Dictionary) -> Color:
	var s := c.s
	var v := c.v
	var h := c.h
	# White, grey, black: a breath of the set's light, or of its deep.
	var light: Color = look.light
	var deep: Color = look.deep
	var plain := c.lerp(light * v, 0.5).lerp(c.lerp(deep, 0.5), 1.0 - smoothstep(0.12, 0.5, v))
	var strong := smoothstep(0.1, 0.22, s)
	var out := plain
	if strong > 0.0:
		var tone := v * (1.0 - 0.45 * s)
		if h >= float(look.gold) and h < 0.175:
			out = c
			if look.metal != null:
				out = ((look.metal as Color) * v).lerp(Color.WHITE * v, clampf(0.75 - s, 0.0, 0.6))
			elif v > 0.8:
				# Ivory, not gold.
				out = light.lerp(c, smoothstep(0.35, 0.45, s))
		else:
			out = _ramp(look.main, tone)
			for span: Array in look.second:
				if h >= span[0] and h <= span[1]:
					out = _ramp(look.accent, tone)
		out = plain.lerp(out, strong)
	out.a = c.a
	return out


## Down four stops: ink, deep, the colour, its light.
static func _ramp(stops: Array, tone: float) -> Color:
	if tone < 0.18:
		return (stops[0] as Color).lerp(stops[1], tone / 0.18)
	if tone < 0.5:
		return (stops[1] as Color).lerp(stops[2], (tone - 0.18) / 0.32)
	return (stops[2] as Color).lerp(stops[3], clampf((tone - 0.5) / 0.42, 0.0, 1.0))


static func _mesh(base: ArrayMesh, look: Dictionary) -> ArrayMesh:
	var painted := false
	for i in base.get_surface_count():
		painted = painted or base.surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR != 0
	if not painted:
		return base
	var key := "wingdye|%d|%s" % [base.get_instance_id(), look.key]
	var cache := StarGearArt._cache
	if not cache.has(key):
		var out := ArrayMesh.new()
		var memo: Dictionary = look.memo
		for i in base.get_surface_count():
			var arrays := MeshArrays.of(base, i).duplicate()
			if arrays[Mesh.ARRAY_COLOR] is PackedColorArray:
				var colors: PackedColorArray = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
				var last := Color(-1, 0, 0)
				var made := last
				for k in colors.size():
					var c := colors[k]
					if c != last:
						last = c
						var known: Variant = memo.get(c)
						if known == null:
							known = dye(c, look)
							memo[c] = known
						made = known
					colors[k] = made
				arrays[Mesh.ARRAY_COLOR] = colors
			out.add_surface_from_arrays(base.surface_get_primitive_type(i), arrays, [], {}, base.surface_get_format(i) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			out.surface_set_material(i, base.surface_get_material(i))
		memo.clear()
		if cache.size() >= StarGearArt.CACHE_LIMIT:
			cache.erase(cache.keys()[0])
		cache[key] = out
	return cache[key]


## [param mat] with its colours dyed: a copy shared by all who wear the look, or itself when
## it has none of its own (paint in the vertices).
static func _material(mat: Material, look: Dictionary) -> Material:
	if mat == null or GearFinish.is_on(mat):
		return mat
	var std := mat as BaseMaterial3D
	if std != null and (std.vertex_color_use_as_albedo or std.albedo_texture != null):
		return mat
	var key := "%d|%s" % [mat.get_instance_id(), look.key]
	if _materials.has(key):
		return _materials[key][0]
	var out := mat.duplicate() as Material
	if std != null:
		(out as BaseMaterial3D).albedo_color = dye(std.albedo_color, look)
		if std.emission_enabled:
			(out as BaseMaterial3D).emission = dye(std.emission, look)
	elif not _dye_shader(out as ShaderMaterial, look):
		out = mat
	if out != mat:
		MaterialKeeper.keep(out)
	if _materials.size() >= KEEP:
		_materials.erase(_materials.keys()[0])
	# (The original is held with it: its id must not become another's.)
	_materials[key] = [out, mat]
	return out


static func _dye_shader(mat: ShaderMaterial, look: Dictionary) -> bool:
	var any := false
	if mat == null or mat.shader == null:
		return any
	for uniform in mat.shader.get_shader_uniform_list():
		if uniform.type != TYPE_COLOR:
			continue
		var c: Variant = mat.get_shader_parameter(uniform.name)
		if c == null:
			c = RenderingServer.shader_get_parameter_default(mat.shader.get_rid(), uniform.name)
		if c is Color:
			mat.set_shader_parameter(uniform.name, dye(c, look))
			any = true
	return any
