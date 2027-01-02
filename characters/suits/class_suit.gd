class_name ClassSuit
extends RefCounted
## The Chatur set as it is worn: a suit painted on the hero's own body (it cannot stand off
## it), another for a boy than for a girl, and a few pieces of its class's own on it.
##   the paint   res://assets/textures/suits/<class>_<m|f>.webp (drawn by tools/suits/), laid
##               on by the body's pattern (UV2, tools/suit_uv.py) in chibi_outfit.gdshader
##   the pieces  res://characters/suits/<class>_suit.gd, a script with
##     const PALETTE := {"metal", "edge", "cloth", "gem", "dark", "glow", ... any more colours}
##     const PARTS := {"armor": [...], "helm": [...], "boots": [...], "amulet": [...], "ring": [...]}
##     static func draw(b: Dictionary, part: String, p: Dictionary, side: float, girl: bool) -> void
## draws one piece into StarGearArt's builder in the frame of its bone, as it is worn:
## nothing takes it in afterwards (SlimFit), so it is cut close from the start.
##     const ARMS := {"sword": 0.7, ...}      (the kinds of its own arms, and their size)
##     static func arm(b: Dictionary, kind: String, p: Dictionary) -> void
## draws what the hands hold, in Arsenal's grip frame: the hand at the origin, +Y along the
## weapon, its face to +Z (pistols and hand wraps: along +X, as TwinPistols and HandWraps say).
const PATH := "res://characters/suits/%s_suit.gd"
const PAINT := "res://assets/textures/suits/%s_%s.webp"
## Where a part hangs. Two bones: one piece a side.
const BONES := {
	"chest": ["Chest"], "waist": ["Spine"], "belt": ["Hips"], "helm": ["Head"], "amulet": ["Chest"], "ring": ["LeftHand"],
	"pauldron": ["LeftUpperArm", "RightUpperArm"], "bracer": ["LeftLowerArm", "RightLowerArm"], "glove": ["LeftHand", "RightHand"],
	"thigh": ["LeftUpperLeg", "RightUpperLeg"], "boots": ["LeftLowerLeg", "RightLowerLeg"], "shoe": ["LeftFoot", "RightFoot"],
}
## The skin of each body ([gender][body]), for what a suit leaves bare.
const SKINS := [[Color("e9bba4"), Color("dcc0b0"), Color("d6c2ba"), Color("ab6038")], [Color("efbfa8"), Color("dcc2ba"), Color("cd7c50"), Color("c6855f")]]

## Where a suit ends at the neck of each body, in its outfit area (the vertex colour's red).
const EDGES := [[0.42, 0.08, 0.42, 0.42], [0.42, 0.42, 0.42, 0.42]]
## The bodies whose hair hangs down to the collar: nothing over it is cloth (the girls' bob and braid).
const TOPS := [[0.0, 0.0, 0.0, 0.0], [0.0, 9.0, 9.0, 0.0]]

## Headgear is cut for one head (see skull) and worn on each body's own, hair and all:
## [gender][body] = [the head's middle from its bone, how wide it is, how tall], of that one.
const HEADS := [
	[[Vector3(-0.010, 0, -0.004), 1.10, 1.0], [Vector3(-0.007, 0, -0.006), 0.88, 0.97], [Vector3(-0.003, 0, -0.034), 0.91, 0.94], [Vector3(-0.008, 0, -0.010), 1.03, 0.94]],
	[[Vector3(-0.014, 0, -0.012), 1.05, 1.0], [Vector3(-0.002, 0, 0.034), 0.96, 0.94], [Vector3(-0.010, 0, -0.002), 1.0, 0.89], [Vector3(0.010, 0, -0.026), 1.02, 0.91]],
]
## That head, from the bone up: [height, how far its hair stands out].
const SKULL := [[0.0, 0.118], [0.06, 0.138], [0.12, 0.147], [0.16, 0.150], [0.20, 0.150], [0.24, 0.142], [0.27, 0.126], [0.30, 0.094], [0.32, 0.062], [0.335, 0.0]]

static var _arts := {}
## Paint a tool tries on before it is imported ("<class>_<m|f>" -> Texture2D; tests/tools/suit_sheet).
static var fitting := {}


static func art(cls: String) -> Script:
	if not _arts.has(cls):
		_arts[cls] = load(PATH % cls) if ResourceLoader.exists(PATH % cls) else null
	return _arts[cls]


static func has(cls: String) -> bool:
	return art(cls) != null


static func palette(cls: String) -> Dictionary:
	return art(cls).PALETTE


## The parts worn with [param slot] of class [param cls].
static func parts(cls: String, slot: String) -> Array:
	return art(cls).PARTS.get(slot, [])


## Whether [param part] is one of this class's own pieces.
static func wears(cls: String, part: String) -> bool:
	return has(cls) and art(cls).PARTS.values().any(func(row: Array) -> bool: return part in row)


static func paint(cls: String, girl: bool) -> Texture2D:
	if not fitting.is_empty():
		return fitting.get("%s_%s" % [cls, "f" if girl else "m"])
	var path: String = PAINT % [cls, "f" if girl else "m"]
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


## The body's material wears the suit: [param mat] is chibi_outfit. Its coat and trousers come
## with the armour, its boots with the boots.
static func dress(mat: ShaderMaterial, cls: String, look: Dictionary, coat := true, boots := true) -> void:
	var tex := paint(cls, int(look.get("gender", 0)) == 1)
	if tex == null:
		return
	mat.set_shader_parameter("suit_on", true)
	mat.set_shader_parameter("suit_tex", tex)
	mat.set_shader_parameter("suit_worn", Vector2(float(coat), float(boots)))
	mat.set_shader_parameter("suit_glow", palette(cls).get("glow", Color.BLACK))
	var g := clampi(int(look.get("gender", 0)), 0, 1)
	var body := ChibiBodies.index(look)
	var tone: Variant = ChibiLook.tint("skin_tone", ChibiLook.paint(look).get("skin_tone", 0))
	mat.set_shader_parameter("suit_skin", tone if tone is Color else SKINS[g][body])
	mat.set_shader_parameter("suit_edge", EDGES[g][body])
	mat.set_shader_parameter("suit_top", TOPS[g][body])
	if body > 0:
		mat.set_shader_parameter("look_mask", load(ChibiLook.mask_path(look, g)))
		# (The silver one's mask takes the nape of his old scarf for hair; his own is cropped.)
		mat.set_shader_parameter("suit_hair", not (g == 0 and body == 1))


## A place on the head headgear is cut for: [param deg] round it (0 the brow, 90 the hero's
## left ear), [param y] over the head bone (the brow 0.20, the crown 0.335), [param out] off it.
static func skull(deg: float, y: float, out := 0.0) -> Vector3:
	var r: float = SKULL[-1][1]
	for i in SKULL.size() - 1:
		if y <= SKULL[i + 1][0]:
			r = remap(maxf(y, SKULL[i][0]), SKULL[i][0], SKULL[i + 1][0], SKULL[i][1], SKULL[i + 1][1])
			break
	var a := deg_to_rad(deg)
	return Vector3(sin(a) * (r + out), y, cos(a) * (r + out))


## How that head's gear sits on the head of [param look], from its bone.
static func head(look: Dictionary) -> Transform3D:
	var h: Array = HEADS[clampi(int(look.get("gender", 0)), 0, 1)][ChibiBodies.index(look)]
	return Transform3D(Basis.from_scale(Vector3(h[1], h[2], h[1])), h[0])


## One piece as a node, in its bone's frame.
static func piece(cls: String, part: String, side := 1.0, girl := false) -> Node3D:
	var key := "suit_%s_%s_%d_%d" % [cls, part, int(side), int(girl)]
	var root := Node3D.new()
	root.name = "Chatur_" + part
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		b["motif"] = cls
		art(cls).draw(b, part, GearFinish.palette(palette(cls)), side, girl)
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	root.set_meta("chatur", true)
	return root


## The first-time builds of what [param slot] shows, one a step (HeroVisual.dress_ahead).
static func ahead(cls: String, slot: String, girl: bool) -> Array[Callable]:
	var out: Array[Callable] = []
	if slot == "armor":
		out.append(func() -> Variant: return paint(cls, girl))
	for part: String in parts(cls, slot):
		for i in (BONES[part] as Array).size():
			out.append(func() -> Variant: return piece(cls, part, 1.0 if i == 0 else -1.0, girl))
	return out


## What the hands hold, or null for a kind the class keeps from before.
static func held(look: String, kind: String, cls: String) -> Node3D:
	if not has(cls) or not art(cls).get_script_constant_map().get("ARMS", {}).has(kind):
		return null
	var root := Node3D.new()
	root.name = look
	var key := "suit_arm_%s_%s" % [cls, kind]
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		b["motif"] = cls
		art(cls).arm(b, kind, GearFinish.palette(palette(cls)))
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	root.scale = Vector3.ONE * float(art(cls).ARMS[kind])
	root.set_meta("star_gear", true)
	root.set_meta("chatur", true)
	root.set_meta("weapon_kind", kind)
	root.set_meta("chatur_style", 0)
	return root


## The suit alone, off its hero, for an icon: the coat with its sleeves ("armor") or one boot
## ("boots"), cut out of the body it is painted on, and the pieces worn with it.
static func garment(cls: String, slot: String, girl := false) -> Node3D:
	var root := Node3D.new()
	root.name = "Chatur_" + slot
	var look := {"gender": int(girl), "body": 0}
	var body := (load(ChibiBodies.path(look)) as PackedScene).instantiate()
	var skin := body.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var bones := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var arrays := skin.mesh.surface_get_arrays(0)
	var place: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var area: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var spots: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var kept := PackedInt32Array()
	for t in range(0, index.size(), 3):
		var on := true
		for k in 3:
			var v := index[t + k]
			var q := place[v] * 512.0
			if slot == "boots":
				on = on and q.x > 192.0 and q.y > 388.0 and spots[v].x > 0.0
			else:
				on = on and area[v].r > 0.45 and (q.y < 287.5 or q.y < (474.0 if q.x < 192.5 else 392.0))
		if on:
			kept.append_array([index[t], index[t + 1], index[t + 2]])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in kept:
		st.set_normal(arrays[Mesh.ARRAY_NORMAL][v])
		st.set_color(area[v])
		st.set_uv(arrays[Mesh.ARRAY_TEX_UV][v])
		st.set_uv2(place[v])
		st.add_vertex(spots[v])
	var cut := st.commit()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/chibi_outfit.gdshader")
	mat.set_shader_parameter("albedo_tex", (skin.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture)
	dress(mat, cls, look)
	var cloth := MeshInstance3D.new()
	cloth.name = "Suit"
	cloth.mesh = cut
	cloth.material_override = mat
	root.add_child(cloth)
	for part: String in parts(cls, slot):
		for bone: String in BONES[part]:
			if slot == "boots" and bone.begins_with("Right"):
				continue
			var worn := piece(cls, part, -1.0 if bone.begins_with("Right") else 1.0, girl)
			worn.position = bones.get_bone_global_rest(bones.find_bone(bone)).origin
			root.add_child(worn)
	body.free()
	return root
