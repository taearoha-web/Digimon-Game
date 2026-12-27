class_name Npc
extends Node3D
## A villager: a class model standing idle with a name tag and (for the elder)
## a bobbing quest marker. The zone finds the nearest one for the Talk button.

const RADIUS := 3.2
## Each villager's own look: a FaceKit face, an outfit [model, tint, cape part]
## and Japanese headwear (see JapanKit.hat), so no two look alike.
const LOOKS := {
	"elder": {"gender": 0, "skin": 2, "hair": 4, "hair_color": 5, "eyes": 3, "eye_color": 0, "nose": 2, "mouth": 1,
		"npc_outfit": ["Mage", Color(0.85, 0.7, 0.5), ""], "npc_hat": ["eboshi", Color.BLACK]},
	"job": {"gender": 0, "skin": 3, "hair": 1, "hair_color": 0, "eyes": 4, "eye_color": 3, "nose": 2, "mouth": 1,
		"npc_outfit": ["Knight", Color(1.5, 0.55, 0.45), "Knight_Cape"], "npc_hat": ["hachimaki", Color("f4f0e8")]},
	"skill": {"gender": 1, "skin": 0, "hair": 6, "hair_color": 10, "eyes": 0, "eye_color": 4, "nose": 0, "mouth": 0,
		"npc_outfit": ["Mage", Color(0.75, 0.6, 1.35), "Mage_Cape"], "npc_hat": ["ribbon", Color("9a6ad8")]},
	"shop": {"gender": 0, "skin": 1, "hair": 7, "hair_color": 1, "eyes": 3, "eye_color": 0, "nose": 1, "mouth": 2,
		"npc_outfit": ["Rogue", Color(0.6, 0.8, 1.5), ""], "npc_hat": ["tenugui", Color("5a7ad8")]},
	"forge": {"gender": 0, "skin": 4, "hair": 3, "hair_color": 4, "eyes": 4, "eye_color": 5, "nose": 3, "mouth": 4,
		"npc_outfit": ["Barbarian", Color(0.85, 0.75, 0.7), ""], "npc_hat": ["hachimaki", Color("d8452e")]},
	"storage": {"gender": 0, "skin": 2, "hair": 2, "hair_color": 2, "eyes": 2, "eye_color": 3, "nose": 1, "mouth": 1,
		"npc_outfit": ["Rogue", Color(0.75, 0.95, 0.75), "Rogue_Cape"], "npc_hat": ["kasa", Color.WHITE]},
	"registry": {"gender": 1, "skin": 1, "hair": 1, "hair_color": 11, "eyes": 0, "eye_color": 2, "nose": 0, "mouth": 2,
		"npc_outfit": ["Ranger", Color(1.45, 0.75, 0.75), ""], "npc_hat": ["ribbon", Color("e8463a")]},
	"arena": {"gender": 0, "skin": 5, "hair": 4, "hair_color": 0, "eyes": 4, "eye_color": 0, "nose": 3, "mouth": 4,
		"npc_outfit": ["Barbarian", Color(1.4, 1.2, 0.6), ""], "npc_hat": ["hachimaki", Color("2f4f8a")]},
	"pvp": {"gender": 1, "skin": 2, "hair": 4, "hair_color": 0, "eyes": 4, "eye_color": 1, "nose": 0, "mouth": 1,
		"npc_outfit": ["Knight", Color(0.6, 0.85, 1.6), "Knight_Cape"], "npc_hat": ["hachimaki", Color("f4f0e8")]},
	"guildwar": {"gender": 0, "skin": 3, "hair": 5, "hair_color": 3, "eyes": 1, "eye_color": 2, "nose": 2, "mouth": 3,
		"npc_outfit": ["Knight", Color(1.5, 0.7, 0.6), "Knight_Cape"], "npc_hat": ["hachimaki", Color("c43a2e")]},
	"guild": {"gender": 1, "skin": 1, "hair": 3, "hair_color": 7, "eyes": 2, "eye_color": 3, "nose": 0, "mouth": 1,
		"npc_outfit": ["Knight", Color(1.55, 1.3, 0.55), "Knight_Cape"], "npc_hat": ["ribbon", Color("ffd24a")]},
	"tower": {"gender": 0, "skin": 7, "hair": 2, "hair_color": 8, "eyes": 2, "eye_color": 4, "nose": 0, "mouth": 1,
		"npc_outfit": ["Rogue", Color(0.55, 0.5, 0.75), "Rogue_Cape"], "npc_hat": ["kasa", Color.WHITE]},
	"raid": {"gender": 0, "skin": 4, "hair": 5, "hair_color": 0, "eyes": 1, "eye_color": 5, "nose": 3, "mouth": 3,
		"npc_outfit": ["Knight", Color(1.6, 0.4, 0.45), "Knight_Cape"], "npc_hat": ["hachimaki", Color("8a0f1e")]},
	"dungeon": {"gender": 1, "skin": 6, "hair": 5, "hair_color": 9, "eyes": 1, "eye_color": 4, "nose": 2, "mouth": 3,
		"npc_outfit": ["Mage", Color(0.5, 1.3, 0.75), "Mage_Cape"], "npc_hat": ["eboshi", Color("1e4a30")]},
	"pet": {"gender": 1, "skin": 2, "hair": 2, "hair_color": 4, "eyes": 3, "eye_color": 2, "nose": 1, "mouth": 2,
		"npc_outfit": ["Ranger", Color(0.75, 1.3, 0.7), ""], "npc_hat": ["kasa", Color("e6c65a")]},
	# The keeper of เขาวงกตหนึ่งในใต้หล้า (MazeWar): a scarred old champion in dusk-gold.
	"maze": {"gender": 0, "skin": 5, "hair": 6, "hair_color": 6, "eyes": 2, "eye_color": 5, "nose": 3, "mouth": 4,
		"npc_outfit": ["Knight", Color(1.25, 1.05, 0.45), "Knight_Cape"], "npc_hat": ["eboshi", Color("3a2a5a")]},
	"healer": {"gender": 1, "skin": 0, "hair": 6, "hair_color": 0, "eyes": 0, "eye_color": 0, "nose": 0, "mouth": 0,
		"npc_outfit": ["Mage", Color(1.15, 1.08, 1.05), ""], "npc_wash": 0.9, "npc_hat": ["ribbon", Color("e8463a")]},
	"guide": {"gender": 1, "skin": 1, "hair": 3, "hair_color": 7, "eyes": 3, "eye_color": 1, "nose": 1, "mouth": 2,
		"npc_outfit": ["Ranger", Color(0.7, 1.2, 1.5), ""], "npc_hat": ["tenugui", Color("f4f0e8")]},
	# บทที่ 2 (StoryChapter2): the star scholar, the sanctum's guardian, the abyss exile.
	"scholar": {"gender": 1, "skin": 1, "hair": 5, "hair_color": 9, "eyes": 2, "eye_color": 4, "nose": 0, "mouth": 1,
		"npc_outfit": ["Mage", Color(0.55, 0.5, 1.1), "Mage_Cape"], "npc_hat": ["kasa", Color("6d5bb5")]},
	"sanctum_guardian": {"gender": 1, "skin": 0, "hair": 2, "hair_color": 6, "eyes": 0, "eye_color": 2, "nose": 0, "mouth": 0,
		"npc_outfit": ["Mage", Color(0.8, 1.35, 1.15), "Mage_Cape"], "npc_wash": 0.6, "npc_hat": ["ribbon", Color("7fe7d8")]},
	"abyss_exile": {"gender": 0, "skin": 6, "hair": 1, "hair_color": 3, "eyes": 4, "eye_color": 3, "nose": 3, "mouth": 3,
		"npc_outfit": ["Rogue", Color(0.45, 0.85, 1.0), "Rogue_Cape"], "npc_hat": ["tenugui", Color("1f4a52")]},
	"reward": {"gender": 1, "skin": 2, "hair": 5, "hair_color": 2, "eyes": 2, "eye_color": 3, "nose": 1, "mouth": 2,
		"npc_outfit": ["Mage", Color(1.6, 1.25, 0.5), "Mage_Cape"], "npc_hat": ["ribbon", Color("ffb81c")]},
	# The guild hall's steward (พ่อบ้านกิลด์, GuildHall).
	"steward": {"gender": 0, "skin": 2, "hair": 4, "hair_color": 6, "eyes": 2, "eye_color": 3, "nose": 2, "mouth": 1,
		"npc_outfit": ["Knight", Color(0.55, 0.5, 0.6), "Knight_Cape"], "npc_hat": ["eboshi", Color.BLACK]},
}

var role := "elder"
var display_name := ""
var visual: HeroVisual
var marker: Label3D
var _label: Label3D
## The class of a villager who still has nothing on (`later`); empty once dressed.
var _undressed := &""


## Set before setup: a villager far from where the hero comes in. It stands there unseen and is
## dressed by dress_now: step by step while the hero already plays (Zone._wardrobe), or at once
## when somebody comes near first (set_far).
var later := false


func setup(p_role: String, p_name: String, p_class: StringName, p_title := "", p_model := "", p_look := {}) -> void:
	role = p_role
	display_name = p_name
	visual = HeroVisual.new()
	add_child(visual)
	# A villager with an outfit of its own (characters/npc/<role>.gd) is a chibi like the heroes.
	var chibi := ResourceLoader.exists(CostumeOutfit.NPC_PATH % role)
	if not chibi:
		visual.setup(p_class, p_model, false, {}, p_look)
		visual.add_to_group("anim_lod")
	var label := Label3D.new()
	_label = label
	label.text = p_name if p_title == "" else "%s\n%s" % [p_name, p_title]
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.0048
	label.font_size = 40
	label.outline_size = 12
	label.modulate = Color("fff2c0")
	# Over a hat the label rides above the hat's own top (an eboshi stands far taller
	# than a headband), never lower than the usual hatted height.
	label.position = Vector3(0, 2.6 if chibi else (maxf(3.05, _headwear_top() + 0.34) if p_look.has("npc_hat") else 2.75), 0)
	label.visibility_range_end = 22.0
	add_child(label)
	marker = Label3D.new()
	marker.text = "!"
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	# Same atlas size as the monster alert mark (64/16): one glyph cache instead of two.
	marker.pixel_size = 0.012 * 90.0 / 64.0
	marker.font_size = 64
	marker.outline_size = 16
	marker.modulate = Color("ffd84a")
	marker.position = Vector3(0, 4.0, 0)
	marker.visible = false
	add_child(marker)
	MeshKit.blob_shadow(self, 0.8)
	if chibi:
		_undressed = p_class
		if later:
			visible = false
			process_mode = Node.PROCESS_MODE_DISABLED
		else:
			dress_now()


## Puts a chibi villager's clothes on, if they are not on yet.
func dress_now() -> void:
	if _undressed == &"":
		return
	dress(visual, role, _undressed)
	_undressed = &""
	visual.add_to_group("anim_lod")
	# The name rides above whatever is on the head.
	_label.position.y = maxf(2.6, visual.head_top() + 0.34)
	if not visible:
		visual.rest(true)


## All it takes to dress the villager `id`, in steps of a frame each: its script, its body and
## every piece of its clothes, kept ready for `done`, the last step. The first step returns
## the others.
static func steps(id: String, done: Callable) -> Array[Callable]:
	var costume := CostumeOutfit.NPC + id
	var held := []
	return [func() -> Array[Callable]:
		var art := CostumeOutfit.art(costume)
		var out: Array[Callable] = [func() -> void: held.append(load(ChibiBodies.path(art.LOOK)))]
		for piece in CostumeOutfit.ahead(costume, false):
			out.append(func() -> void: (piece.call() as Node).free())
		out.append(func() -> void:
			done.call()
			held.clear())
		return out]


## Dresses `body` as the villager `id` (characters/npc/<id>.gd): its body, outfit, size and
## the clip it stands in.
static func dress(body: HeroVisual, id: String, cls: StringName = &"warrior") -> void:
	var art := CostumeOutfit.art(CostumeOutfit.NPC + id)
	body.costume = CostumeOutfit.NPC + id
	body.setup(cls, "", false, {}, art.LOOK)
	body.scale = Vector3.ONE * float(art.SIZE)
	if String(art.IDLE) != "Idle":
		body.play(String(art.IDLE))


## Top (local y, metres) of the JapanKit hat worn on the head bone, from the hat
## meshes' AABBs carried through the head's posed transform and the rig's, so it
## does not wait for the bone attachment to update. -INF when no hat is worn.
func _headwear_top() -> float:
	var top := -INF
	# Pose the rig on its current clip now: the rest pose tips the head forward.
	if visual.anim and visual.anim.current_animation != "":
		visual.anim.advance(0.0)
	for hat in visual.find_children("Hat_*", "Node3D", true, false):
		var attach := hat.get_parent() as BoneAttachment3D
		var skel := attach.get_parent() as Skeleton3D if attach else null
		if skel == null or skel.find_bone(attach.bone_name) < 0:
			continue
		var bone := skel.find_bone(attach.bone_name)
		var head := skel.get_bone_global_pose_no_override(bone)
		if bone == visual._head_bone:
			# HeroVisual's big chibi head, applied each frame after the clip poses it.
			head.basis = head.basis.scaled(Vector3.ONE * HeroVisual.CHIBI_HEAD)
		var xf := _local_to(skel, self) * head * (hat as Node3D).transform
		for mesh in hat.find_children("*", "MeshInstance3D", true, false):
			var box := (xf * _local_to(mesh as Node3D, hat as Node3D)) * (mesh as MeshInstance3D).get_aabb()
			top = maxf(top, box.end.y)
	return top


## `node`'s transform relative to its ancestor `root`.
static func _local_to(node: Node3D, root: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var up: Node = node
	while up != null and up != root:
		if up is Node3D:
			xf = (up as Node3D).transform * xf
		up = up.get_parent()
	return xf


## Too far from the camera to be worth drawing (Zone._hide_far_villagers): the villager, its
## name and its clip rest, all of them, until somebody comes near again.
func set_far(far: bool) -> void:
	if visible == not far:
		return
	visible = not far
	process_mode = Node.PROCESS_MODE_DISABLED if far else Node.PROCESS_MODE_INHERIT
	if not far:
		dress_now()
	if visual != null:
		visual.rest(far)


func _process(_delta: float) -> void:
	if marker and marker.visible:
		marker.position.y = 4.0 + sin(Time.get_ticks_msec() * 0.005) * 0.15


func face(point: Vector3) -> void:
	var d := point - global_position
	d.y = 0.0
	if d.length_squared() > 0.01:
		visual.rotation.y = atan2(d.x, d.z)
