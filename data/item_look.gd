class_name ItemLook
extends RefCounted
## What an item looks like. A look id picks a 3D model that the hero wears or
## holds and that is rendered into the inventory icon:
##   weapons "sword_5" "bow_3" "staff_9" "spear_0"  (WeaponKit, one model per tier)
##   armor   "armor_<style>_<tier>"                (a stock outfit from the KayKit pack, tinted by tier)
##   helm    "helm_<0..11>"
##   boots / ring / amulet  "<slot>_<tier>"        (icons only)
##   costume "costume_<id>"                         (a reward-shop costume on a little hero, icons only)
## Items store no look: it is derived from slot, level and uid, so old saves work.

const ICON_DIR := "res://assets/icons/items/"
const UNKNOWN_ICON := "res://assets/icons/ui/quest.svg"
const ARMOR_STYLES := [["rogue", "rogue"], ["ranger", "rogue"], ["ranger", "barbarian"], ["barbarian", "mage"], ["knight", "mage"], ["knight", "knight"], ["knight", "mage"], ["mage", "knight"], ["knight", "knight"], ["knight", "mage"]]
const ARMOR_TINTS := [Color(1, 1, 1), Color(0.86, 1.06, 0.86), Color(0.85, 0.96, 1.25), Color(1.3, 1.1, 0.7), Color(1.15, 0.85, 1.3), Color(1.35, 0.8, 0.75),
		Color(1.1, 1.0, 1.45), Color(1.3, 1.22, 0.9), Color(1.3, 0.98, 0.68), Color(1.2, 1.12, 0.95)]
const CAPES := {
	"knight": ["Knight", "Knight_Cape"], "mage": ["Mage", "Mage_Cape"], "ranger": ["Ranger", "Ranger_Cape"], "rogue": ["Rogue", "Rogue_Cape"],
}
# helm designs: [part or proc, tint]
const HELMS := [
	{"proc": "cap", "tint": Color("c9a66b")},
	{"proc": "cap", "tint": Color("c0392b")},
	{"part": ["Barbarian", "Barbarian_BearHat"], "tint": Color(1, 1, 1)},
	{"proc": "bandana", "tint": Color("3e9a5a")},
	{"proc": "iron", "tint": Color("a9b2c0")},
	{"part": ["Knight", "Knight_Helmet"], "tint": Color(1.3, 0.9, 0.6)},
	{"part": ["Knight", "Knight_Helmet"], "tint": Color(1, 1, 1)},
	{"part": ["Mage", "Mage_Hat"], "tint": Color(0.8, 0.95, 1.4)},
	{"part": ["Mage", "Mage_Hat"], "tint": Color(1.7, 0.7, 0.5)},
	{"proc": "horned", "tint": Color("8a95a8")},
	{"proc": "crown", "tint": Color("ffc93c")},
	{"part": ["Mage", "Mage_Hat"], "tint": Color(1.9, 1.6, 0.35)},
	# Lv.61-70: thunder helms
	{"proc": "winged", "tint": Color("7a8aff")},
	{"part": ["Mage", "Mage_Hat"], "tint": Color(1.2, 1.2, 2.0)},
	# Lv.71-80: angel crowns
	{"proc": "winged", "tint": Color("ffe27a")},
	{"proc": "halo_crown", "tint": Color("fff0b0")},
	# Lv.81-90: war-god crowns
	{"proc": "flame_crown", "tint": Color("ff8a4a")},
	{"proc": "halo_crown", "tint": Color("ffb04a")},
	# Lv.91-100: eternal legend
	{"proc": "grand_crown", "tint": Color("e0b040")},
	{"proc": "grand_crown", "tint": Color("d89a30")},
]


const BOOT_TINTS := [Color(0.9, 0.75, 0.6), Color(0.85, 0.8, 0.7), Color(0.85, 0.9, 1.1), Color(0.7, 1.0, 0.8), Color(1.2, 0.7, 0.65), Color(0.95, 0.8, 1.2), Color(0.8, 0.85, 1.5), Color(1.5, 1.4, 1.0), Color(1.5, 1.0, 0.7), Color(1.7, 1.6, 1.4)]


static func tier_of(item: Dictionary) -> int:
	return _tier(item)


static func boots_tint(item: Dictionary) -> Color:
	return BOOT_TINTS[clampi(_tier(item), 0, 9)]


static func _tier(item: Dictionary) -> int:
	return ItemData.tier_for(int(item.get("level", 1)))


static func _variant(item: Dictionary) -> int:
	return hash(str(item.get("uid", ""))) & 1


static func _kind_of_base(base: String) -> String:
	return "bow" if base == "crossbow" else base


## Look id of an item (icon file name).
static func look_of(item: Dictionary) -> String:
	if ItemData.is_costume(item): return "costume_" + String(item.get("id", ""))
	if LegendWings.is_item(item): return "%s_%d" % [LegendWings.LOOK, int(item.get("legend_guild", 0))]
	if ChaturGear.is_wings(item): return ChaturGear.look_of(item)
	if DragonGearData.is_item(item): return DragonGearData.look_of(item)
	if ChaturGear.is_item(item): return ChaturGear.look_of(item)
	if Star500Gear.is_item(item): return Star500Gear.look_of(item)
	if Star350Gear.is_item(item): return Star350Gear.look_of(item)
	if SetGearData.is_item(item): return SetGearData.look_of(item)
	if StarGearData.is_star(item): return StarGearData.look_of(item)
	if item.get("kind", "") != "equip":
		return ""
	var slot: String = item.slot
	var tier := _tier(item)
	match slot:
		"weapon":
			return WeaponKit.look_for(_kind_of_base(str(item.get("base", "sword"))), tier, _variant(item))
		"armor":
			return "armor_%s_%d" % [ARMOR_STYLES[tier][_variant(item)], tier]
		"helm":
			return "helm_%d" % (tier * 2 + _variant(item))
		"wings":
			var wing := String(item.get("wing", ""))
			return "wings_%s" % (wing if ItemData.WING_INFO.has(wing) else "warrior")
		_:
			return "%s_%d" % [slot, tier]


static func weapon_look(item: Variant, default_kind: StringName) -> String:
	if item is Dictionary:
		return look_of(item)
	return WeaponKit.look_for(_kind_of_base(String(default_kind)), 0, 0)


static func armor_look(item: Dictionary) -> Dictionary:
	if ChaturGear.is_item(item):
		var chatur_cls := ChaturGear.item_class(item)
		return {"style": String(StarGearData.OUTFITS.get(chatur_cls, "knight")), "tint": ChaturGearArt.cloth(chatur_cls), "cape": null}
	if Star500Gear.is_item(item):
		var heaven_cls := Star500Gear.item_class(item)
		return {"style": String(StarGearData.OUTFITS.get(heaven_cls, "knight")), "tint": Star500GearArt.cloth(heaven_cls), "cape": null}
	if Star350Gear.is_item(item):
		var sky_cls := Star350Gear.item_class(item)
		return {"style": String(StarGearData.OUTFITS.get(sky_cls, "knight")), "tint": Star350Gear.palette(sky_cls).cloth, "cape": null}
	if SetGearData.is_item(item):
		var set_cls := SetGearData.item_class(item)
		return {"style": String(StarGearData.OUTFITS.get(set_cls, "knight")), "tint": SetGearArt.cloth(set_cls), "cape": null}
	if StarGearData.is_star(item):
		var cls := StarGearData.item_class(item)
		var style: String = StarGearData.OUTFITS.get(cls,"knight")
		return {"style":style,"tint":DivineOutfitArt.palette(cls).body if DivineGearData.is_item(item) else StarGearArt.cloth(cls,int(item.star_tier)),"cape":null}
	var tier := _tier(item)
	var style: String = ARMOR_STYLES[tier][_variant(item)]
	return {"style": style, "tint": ARMOR_TINTS[tier], "cape": CAPES.get(style)}


static func helm_look(item: Dictionary) -> Dictionary:
	return HELMS[clampi(_tier(item) * 2 + _variant(item), 0, HELMS.size() - 1)]


static func icon(item: Dictionary) -> Texture2D:
	if ItemData.is_costume(item):
		return icon_for_id(look_of(item))
	if item.get("kind", "") == "jewel":
		var jewel_path := "res://assets/icons/ui/jewel_%s.svg" % String(item.get("id", ""))
		return load(jewel_path) as Texture2D if ResourceLoader.exists(jewel_path) else null
	if SkillBook.is_item(item):
		return book_icon(item)
	if item.get("kind", "") == "potion":
		var pid := String(item.id)
		if pid == "halloween":
			return load("res://assets/icons/ui/halloween_potion.svg") as Texture2D
		if pid == Candy.ID:
			return load("res://assets/icons/ui/candy.svg") as Texture2D
		var path := "res://assets/icons/ui/heart_potion.svg" if pid.begins_with("hp") else ("res://assets/icons/ui/mana_potion.svg" if pid.begins_with("mp") else "res://assets/icons/ui/quest.svg")
		return load(path) as Texture2D
	var id := look_of(item)
	if id == "":
		# A thing of no known kind (an item from a newer game, say) still shows something.
		return load(UNKNOWN_ICON) as Texture2D if not item.is_empty() and item.get("kind", "") != "equip" else null
	return icon_for_id(id)


static var _book_icons := {}
const BOOK_ICON_PX := 64


## A skill book's icon (SkillBook): a closed book drawn in code, its cover in the colour
## of the class it teaches, the move's own illustration (SkillIcons) on the cover. Built
## once per book id.
static func book_icon(item: Dictionary) -> Texture2D:
	var id := String(item.get("id", ""))
	if _book_icons.has(id):
		return _book_icons[id] as Texture2D
	var cls := String(item.get("class", SkillBook.class_of(id)))
	var data: Variant = ClassData.CLASSES.get(StringName(cls))
	var cover: Color = (data as Dictionary).get("color", ItemData.BOOK_COLOR) if data is Dictionary else ItemData.BOOK_COLOR
	cover = cover.darkened(0.35)
	var n := BOOK_ICON_PX
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var edge := Color(0.12, 0.08, 0.05)
	# Pages peeking out at the right and bottom, then the cover and its spine.
	img.fill_rect(Rect2i(12, 8, 46, 52), edge)
	img.fill_rect(Rect2i(14, 10, 43, 48), ItemData.BOOK_COLOR)
	for y in range(13, 57, 3):
		img.fill_rect(Rect2i(15, y, 41, 1), ItemData.BOOK_COLOR.darkened(0.18))
	img.fill_rect(Rect2i(6, 4, 46, 52), edge)
	img.fill_rect(Rect2i(8, 6, 42, 48), cover)
	img.fill_rect(Rect2i(8, 6, 7, 48), cover.darkened(0.35))
	img.fill_rect(Rect2i(15, 6, 1, 48), ItemData.BOOK_COLOR.darkened(0.1))
	# Gold corners.
	for c in [Vector2i(44, 6), Vector2i(44, 48)]:
		img.fill_rect(Rect2i(c.x, c.y, 6, 6), Color(0.95, 0.78, 0.3))
	var art := SkillIcons.for_id(id)
	var pic: Image = art.get_image() if art != null else null
	if pic != null and not pic.is_empty():
		pic = pic.duplicate() as Image
		if pic.is_compressed():
			pic.decompress()
		pic.convert(Image.FORMAT_RGBA8)
		pic.resize(30, 30, Image.INTERPOLATE_BILINEAR)
		img.fill_rect(Rect2i(16, 14, 32, 32), edge)
		img.blend_rect(pic, Rect2i(0, 0, 30, 30), Vector2i(17, 15))
	else:
		# No illustration: a parchment label on the cover.
		img.fill_rect(Rect2i(20, 18, 24, 14), ItemData.BOOK_COLOR)
		img.fill_rect(Rect2i(23, 22, 18, 2), edge)
		img.fill_rect(Rect2i(23, 26, 14, 2), edge)
	var tex := ImageTexture.create_from_image(img)
	_book_icons[id] = tex
	return tex


static func icon_for_id(id: String) -> Texture2D:
	# The divine ring / amulet (DivineGearData.look_of) wear the Eclipse ring / amulet's icon.
	if id.begins_with("divine_ring_") or id.begins_with("divine_amulet_"):
		id = "star_" + id.trim_prefix("divine_")
	var path := ICON_DIR + id + ".png"
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


static func all_icon_ids() -> Array[String]:
	var ids: Array[String] = []
	ids.append_array(WeaponKit.all_looks())
	for tier in 10:
		for style in ["rogue", "ranger", "barbarian", "mage", "knight"]:
			if style in ARMOR_STYLES[tier]:
				ids.append("armor_%s_%d" % [style, tier])
	for i in HELMS.size():
		ids.append("helm_%d" % i)
	for kind in ["boots", "ring", "amulet"]:
		for tier in 10:
			ids.append("%s_%d" % [kind, tier])
	for cls in ItemData.WING_INFO:
		ids.append("wings_" + cls)
	for piece in SetGearData.catalogue():
		ids.append(SetGearData.look_of(piece))
	ids.append_array(DragonGearData.icon_ids())
	ids.append_array(Star500Gear.icon_ids())
	ids.append_array(ChaturGearArt.icon_ids())
	ids.append_array(Star350Gear.icon_ids())
	for cls in ChaturGear.CLASS_COLOR:
		ids.append(ChaturGear.look_id(cls, "wings"))
	for costume_id in RewardShop.COSTUMES:
		ids.append("costume_" + costume_id)
	for g in range(1, 5):
		ids.append("%s_%d" % [LegendWings.LOOK, g])
	return ids


## The Node3D rendered for an icon, oriented so it reads well from the front.
static func build_icon_node(id: String) -> Node3D:
	if GearedUmbrella.is_look(id): return GearedUmbrella.build_icon_node(id)
	if id.begins_with("star_"): return StarGearArt.build_icon_node(id)
	if id.begins_with("set_") or id.begins_with("sky_"): return SetGearArt.build_icon_node(id)
	if id.begins_with(ChaturGear.KEY + "_wings_"): return ChaturWingArt.build_icon_node(id.trim_prefix(ChaturGear.KEY + "_wings_"))
	if id.begins_with("dragon_"): return DragonGearArt.build_icon_node(id)
	if id.begins_with("heaven_"): return Star500GearArt.build_icon_node(id)
	if ChaturGearArt.is_look(id) and not id.begins_with("chatur_wings_"): return ChaturGearArt.build_icon_node(id)
	if id.begins_with("costume_"): return costume_icon_node(id.trim_prefix("costume_"))
	var kind := id.rsplit("_", true, 1)[0]
	var holder := Node3D.new()
	if kind in WeaponKit.KINDS:
		var w := WeaponKit.build(id)
		holder.add_child(w)
		if kind == "bow":
			# The drawn bows stand on their grip already (Arsenal), as the star bows do.
			w.rotation_degrees = Vector3(0, 0, -12)
		elif kind == HandWraps.KIND:
			holder.rotation_degrees = HandWraps.ICON_ROTATION
		elif kind == TwinPistols.KIND:
			holder.rotation_degrees = TwinPistols.ICON_ROTATION
		elif kind == TwinCrescents.KIND:
			holder.rotation_degrees = TwinCrescents.ICON_ROTATION
		elif kind == GearedHammer.KIND:
			holder.rotation_degrees = GearedHammer.ICON_ROTATION
		else:
			holder.rotation_degrees = Vector3(0, 0, -38)
		if (kind == "staff" or kind == "spear") and not WeaponKit.has_model(kind):
			holder.set_meta("frame", Vector3(0.5, 0.65, 1.9))
		return holder
	if id.begins_with(LegendWings.LOOK + "_"):
		# The Legendary Guild Wings: their own gold design, the halo gems in the guild's colour.
		var legend := LegendWingArt.build({"legend_guild": int(id.get_slice("_", 2))}, true)
		legend.rotation_degrees = Vector3(0, 180, 0)
		holder.add_child(legend)
		# Its meshes carry generous bounds for the beat: the icon tool frames them closer.
		holder.set_meta("zoom", 1.35)
		return holder
	if id.begins_with("wings_"):
		var wings := GearKit.wings(id.trim_prefix("wings_"))
		wings.rotation_degrees = Vector3(0, 180, 0)
		holder.add_child(wings)
		return holder
	if id.begins_with("armor_"):
		var bits := id.split("_")
		var tint: Color = ARMOR_TINTS[int(bits[2])]
		var glb := {"knight": "Knight", "mage": "Mage", "rogue": "Rogue", "barbarian": "Barbarian", "ranger": "Ranger"}[bits[1]] as String
		_add_mesh_part(holder, glb, "%s_Body" % glb, tint)
		var flourish := GearKit.armor_flourish(int(bits[2]))
		flourish.position = Vector3(0, 0.9, 0)
		holder.add_child(flourish)
		return holder
	if id.begins_with("helm_"):
		# Shown on a head so the shape reads; hats are in head-bone space (bone at y 1.24).
		var spec: Dictionary = HELMS[int(id.split("_")[1])]
		_add_mesh_part(holder, "Knight", "Knight_Head", Color.WHITE)
		var hat_holder := Node3D.new()
		hat_holder.position = Vector3(0, 1.24, 0)
		holder.add_child(hat_holder)
		if spec.has("part"):
			var part := HeroParts.get_part(spec.part[0], spec.part[1])
			if part.kind == "skinned":
				_add_mesh_part(holder, spec.part[0], spec.part[1], spec.tint)
			else:
				_add_mesh_part(hat_holder, spec.part[0], spec.part[1], spec.tint)
		else:
			hat_holder.add_child(GearKit.hat(spec.proc, spec.tint))
		return holder
	for slot in ["boots", "ring", "amulet"]:
		if id.begins_with(slot + "_"):
			holder.add_child(GearKit.trinket(slot, int(id.split("_")[1])))
			if slot == "boots":
				holder.rotation_degrees = Vector3(12, -50, 0)
			return holder
	return null


## A costume's icon: a little hero in the costume, turned so its signature pieces read
## (the tails, the cape, the wings from a three-quarter back view; the crown, the
## ears, the horns and the halo above). The hero is dressed once it is in the tree.
## costume id: [turn (degrees), frame centre height, frame size] in the icon.
const COSTUME_ICON_VIEW := {
	"kitsune": [-125.0, 1.66, 2.1], "royal": [-140.0, 1.66, 2.15], "celestial": [-18.0, 1.76, 2.62], "shadow": [-120.0, 1.68, 2.3],
	"midnight": [-145.0, 1.7, 2.2], "sakura": [-140.0, 1.64, 2.05], "seafoam": [-30.0, 1.7, 2.0],
	"dragon_god": [-128.0, 1.95, 2.95],
	"loykrathong": [-20.0, 1.95, 2.72],
	"santa": [-20.0, 1.72, 2.36],
	"maze_sovereign": [-28.0, 1.82, 2.75],
}


static func costume_icon_node(costume_id: String) -> Node3D:
	if not RewardShop.COSTUMES.has(costume_id):
		return null
	var holder := Node3D.new()
	var visual := HeroVisual.new()
	visual.costume = costume_id
	var view: Array = COSTUME_ICON_VIEW.get(costume_id, [-35.0, 1.65, 2.1])
	visual.rotation_degrees.y = float(view[0])
	visual.position.x = 0.1 if float(view[0]) < -90.0 else 0.0
	visual.ready.connect(func():
		visual.setup(&"warrior", "", false, {}, FaceKit.default_look())
		if visual.anim != null:
			visual.anim.play("Idle")
			visual.anim.seek(0.4, true)
			visual.anim.pause(), CONNECT_ONE_SHOT)
	holder.add_child(visual)
	# A soft disc of the costume's colour behind the hero, so the icon reads as the
	# costume at a glance (and apart from gear) in a small bag tile.
	var disc := MeshInstance3D.new()
	var round := CylinderMesh.new()
	round.top_radius = float(view[2]) * 0.47
	round.bottom_radius = round.top_radius
	round.height = 0.01
	round.radial_segments = 48
	disc.mesh = round
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# A costume may name its own disc colour (the sovereign's gold behind its black).
	var cloth: Color = RewardShop.COSTUMES[costume_id].get("disc", RewardShop.COSTUMES[costume_id].cloth)
	paint.albedo_color = Color(cloth.lerp(Color.WHITE, 0.25), 0.8)
	disc.material_override = paint
	disc.rotation_degrees.x = 90.0
	disc.position = Vector3(0.0, float(view[1]), -2.0)
	holder.add_child(disc)
	holder.set_meta("frame", Vector3(0.0, float(view[1]), float(view[2])))
	return holder


static func _add_mesh_part(parent: Node3D, glb: String, node_name: String, tint: Color) -> void:
	var part := HeroParts.get_part(glb, node_name)
	if part.is_empty():
		return
	var mi := MeshInstance3D.new()
	mi.mesh = part.mesh
	if part.kind == "attach":
		mi.transform = part.xform
	for i in mi.mesh.get_surface_count():
		var source := mi.mesh.surface_get_material(i) as StandardMaterial3D
		if source:
			var copy := source.duplicate() as StandardMaterial3D
			copy.albedo_color = source.albedo_color * tint
			mi.set_surface_override_material(i, copy)
	parent.add_child(mi)
