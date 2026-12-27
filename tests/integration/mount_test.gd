extends Node3D
## Mounts (สัตว์ขี่): crafted from their own material (dropped per kill in every
## hunting field; the nine-tailed fox's for certain by its boss) plus chaos jewels and levelled to Lv.5 in the menu tab, one picked as
## active, saved ({id: level}, old lists of ids migrate to Lv.1) and repaired with the
## profile. The active mount's HP / ATK / DEF / crit count in the hero's stats ridden or
## not. Riding adds the mount's speed; the hero fights from the saddle (attacks, skills,
## auto hunting and hits keep it riding, weapon in hand, legs held seated by SaddlePose).
## Death or a no-riding zone (guild war, ranked pvp, tower, arena) puts it back on foot.
## The HUD's "ขี่" button only shows while a mount is owned.
## godot --headless --path . res://tests/integration/mount_test.tscn
var checks := 0
var failures := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func settle() -> void:
	for i in 3:
		await get_tree().process_frame


func _ready() -> void:
	await get_tree().process_frame
	# (The plain drop rates: the New Year festival's x3 is world_events_test's.)
	WorldEvents.festival_enabled = false
	InputSetup.ensure_defaults()
	Game.set_process(false)
	GameSettings.load_settings()
	Game.new_profile(&"warrior", "Mount QA", FaceKit.default_look())
	Game.profile.level = 60
	Game.profile.hp = 99999
	_data()
	_ranks()
	_dark_steed("dark_steed")
	_fox("nine_tail_fox")
	_drops()
	_craft()
	_stats()
	_save()
	await _riding()
	await _menu()
	print("MOUNT: %d checks, %d failures" % [checks, failures])
	if failures == 0:
		print("PASS")
	get_tree().quit(1 if failures > 0 else 0)


func give(id: String, count: int) -> void:
	Game.add_item(ItemData.jewel(id, count))


## Takes every jewel of `id` out of the bag.
func clear(id: String) -> void:
	var have := Game.jewel_count(id)
	if have > 0:
		Game._spend_jewels(id, have)


const MATS := {"thunder_wolf": "wolf_fang", "glow_stag": "stag_antler", "griffin": "griffin_plume", "fire_drake": "drake_scale"}
## The owner's rule for all seven: the same price, odds and speed, and the same drop but the
## fox's orb, which its boss gives for certain (it wakes 8 times a day). The five ordinary ones
## have the same stats per level; the two hard ones the same again, so many levels ahead (AHEAD).
const DROP := 0.01
const CHANCE := 0.01
const PER_LEVEL := {"hp": 0.10, "atk": 0.05, "def": 0.03, "crit": 0.03}
const AHEAD := {"dark_steed": 5.0, "nine_tail_fox": 6.5}
const STEED := "dark_steed"
const FOX := "nine_tail_fox"
const ORDINARY: Array[String] = ["thunder_wolf", "glow_stag", "griffin", "fire_drake", "sky_dragon"]
const SPEED := 0.75


## ม้าทมิฬ (the owner's rule): its horn drops in ยมโลก at 1%, a craft and a level take one
## horn and one chaos jewel, each at a flat 1%.
func _dark_steed(id: String) -> void:
	var info := MountData.info(id)
	check(is_equal_approx(MountData.DROP, 0.01), "its horn drops at 1%")
	check(int(info.chaos) == 1 and is_equal_approx(float(info.chance), 0.01), "one horn and one chaos jewel at 1%")
	check(not MountData.ORDER.has(id) and MountData.ALL.has(id), "it is no field mount, but a mount")
	_dark_steed_model(id)


## ม้าทมิฬ's model (DarkSteedModel): sculpted, so the merged build (a crowd's) is the
## same few meshes; fire on its hooves and in its eyes; the far LOD and the shadow
## switch still reach it.
func _dark_steed_model(id: String) -> void:
	var full := MountVisual.new()
	add_child(full)
	full.build(id)
	var lean := MountVisual.new()
	lean.merged = true
	add_child(lean)
	lean.build(id)
	check(full.seat != null and full.head != null and full.tail != null and full.legs.size() == 4, "ม้าทมิฬ's model has a seat, a head, a tail and four legs")
	check(full._flames.size() == 6 and lean._flames.size() == 6, "fire on its four hooves and in both eyes (%d)" % full._flames.size())
	var near := full.drawn_parts()
	check(near <= 24 and lean.drawn_parts() <= near, "it draws few meshes (%d, merged %d)" % [near, lean.drawn_parts()])
	check(is_equal_approx(lean.seat_height(), full.seat_height()), "the merged build seats its rider at the same height")
	check(full.seat_height() > 1.5 and full.seat_height() < 1.9, "a sturdy horse: the rider sits %.2f m up" % full.seat_height())
	for mount: MountVisual in [full, lean]:
		var whole := mount.drawn_parts()
		mount.set_far(true)
		check(mount.drawn_parts() < whole, "far away it drops its fires (%d of %d)" % [mount.drawn_parts(), whole])
		mount.set_far(false)
		check(mount.drawn_parts() == whole, "and shows them again up close")
		mount.set_shadows(false)
		var casting := 0
		var low := INF
		var high := -INF
		for node in mount.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi.name == "BlobShadow" or mi.mesh == null:
				continue
			if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				casting += 1
			var box := mi.global_transform * mi.mesh.get_aabb()
			low = minf(low, box.position.y)
			high = maxf(high, box.end.y)
		check(casting == 0, "the shadow switch reaches every part (%d still cast)" % casting)
		check(absf(low - mount.global_position.y) < 0.04, "its hooves stand on the ground (%.3f)" % (low - mount.global_position.y))
		check(high - mount.global_position.y > 2.7, "its horn rises over 2.7 m (%.2f)" % (high - mount.global_position.y))
	full.free()
	lean.free()


## จิ้งจอกเก้าหาง: its orb comes from the nine-tailed fox alone, for certain. Its model (FoxMountModel) is sculpted: nine tails low and wide, which
## leave the rider's back in sight.
func _fox(id: String) -> void:
	check(MountData.ALL.back() == id and not MountData.ORDER.has(id), "%s came last to the list (the world players' materials go by its places)" % id)
	check(MountData.mat_of(id) == FoxLoot.ORB and MountData.mount_of_mat(FoxLoot.ORB) == id, "its material is the fox's orb")
	check(MountData.drop_place(id) == FoxShrineData.TITLE, "which drops at the shrine")
	var roll := RandomNumberGenerator.new()
	roll.seed = 9
	var field_orbs := 0
	for i in 20_000:
		for item in Zone.mount_mat_drops(1.0, roll):
			field_orbs += 1 if item.id == FoxLoot.ORB else 0
	check(field_orbs == 0, "no field drops an orb (%d)" % field_orbs)
	_fox_model(id)


func _fox_model(id: String) -> void:
	var full := MountVisual.new()
	add_child(full)
	full.build(id)
	var lean := MountVisual.new()
	lean.merged = true
	add_child(lean)
	lean.build(id)
	check(full.seat != null and full.head != null and full.tail != null and full.legs.size() == 4, "the fox has a seat, a head, tails and four legs")
	check(full._eyes.size() == 2 and lean._eyes.size() == 2, "it blinks")
	var near := full.drawn_parts()
	check(near <= 18 and lean.drawn_parts() <= near, "it draws few meshes (%d, merged %d)" % [near, lean.drawn_parts()])
	check(is_equal_approx(lean.seat_height(), full.seat_height()) and full.seat_height() > 1.25 and full.seat_height() < 1.75, "the rider sits %.2f m up in both builds" % full.seat_height())
	for mount: MountVisual in [full, lean]:
		var whole := mount.drawn_parts()
		mount.set_far(true)
		check(mount.drawn_parts() < whole, "far away it drops its bell (%d of %d)" % [mount.drawn_parts(), whole])
		mount.set_far(false)
		check(mount.drawn_parts() == whole, "and shows it again up close")
		mount.set_shadows(false)
		var casting := 0
		var low := INF
		var triangles := 0
		var tips := {"wide": 0.0, "low": INF, "mid": -INF}
		for node in mount.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi.name == "BlobShadow" or mi.mesh == null:
				continue
			casting += 1 if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF else 0
			var at := mi.global_transform
			low = minf(low, (at * mi.mesh.get_aabb()).position.y)
			var arrays := mi.mesh.surface_get_arrays(0)
			triangles += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			if String(mi.name).begins_with("Tails") or String(mi.name).begins_with("Fire"):
				for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
					var p := at * v - mount.global_position
					tips.wide = maxf(tips.wide, absf(p.x))
					tips.low = minf(tips.low, p.y)
					if absf(p.x) < 0.3:
						tips.mid = maxf(tips.mid, p.y)
		check(casting == 0, "the shadow switch reaches every part (%d still cast)" % casting)
		check(absf(low - mount.global_position.y) < 0.04, "its paws stand on the ground (%.3f)" % (low - mount.global_position.y))
		check(triangles <= 24_500, "%d triangles" % triangles)
		check(tips.wide > 0.9 and tips.low > 0.3, "its tails spread wide (%.2f m to a side) and off the ground (%.2f)" % [tips.wide, tips.low])
		check(tips.mid < mount.seat_height() + 0.25, "behind the rider they stay low (%.2f under a seat at %.2f)" % [tips.mid, mount.seat_height()])
	full.free()
	lean.free()


func _data() -> void:
	check(MountData.ORDER.size() == 4 and MountData.ALL.size() == 7 and MountData.MOUNTS.size() == 7, "seven mounts, four of them from the fields")
	for id in MountData.ALL:
		var info := MountData.info(id)
		check(not info.has("price"), "%s has no gold price" % id)
		check(is_equal_approx(MountData.speed_bonus(id), SPEED), "%s rides at +75%%" % id)
		var certain := id == "nine_tail_fox"
		check(MountData.sure(id) == certain and is_equal_approx(float(info.drop), 1.0 if certain else DROP), "%s's material drops at %s" % [id, "every kill of its boss" if certain else "1%"])
		var tells := MountData.drop_text(id)
		check(tells.contains(MountData.drop_place(id)) and tells.contains("ได้แน่นอน" if certain else "1%") and not (certain and tells.contains("%")), "%s says how it drops (%s)" % [id, tells])
		check(is_equal_approx(MountData.chance(id), CHANCE) and MountData.chance_text(id) == "1%", "%s succeeds 1%% (%s)" % [id, MountData.chance_text(id)])
		check(info.color is Color and String(info.name) != "" and String(info.desc) != "", "%s has a name, a line and a card colour" % id)
		check(MountData.drop_place(id) != "", "%s says where its material drops" % id)
		for n in range(1, MountData.MAX_LEVEL + 1):
			check(MountData.cost(id, n) == {"mat": 1, "chaos": 1}, "%s Lv.%d takes one material and one chaos jewel (%s)" % [id, n, str(MountData.cost(id, n))])
			var got := MountData.bonus(id, n)
			check(got.size() == PER_LEVEL.size(), "%s Lv.%d: four stats" % [id, n])
			for key in PER_LEVEL:
				check(is_equal_approx(float(got[key]), float(PER_LEVEL[key]) * (n + float(AHEAD.get(id, 0.0)))), "%s Lv.%d %s" % [id, n, key])
		check(MountData.cost(id, 0).is_empty() and MountData.cost(id, MountData.MAX_LEVEL + 1).is_empty(), "%s has no step below 1 or past Lv.5" % id)
		check(MountData.bonus(id, 0).is_empty(), "an uncrafted %s gives nothing" % id)
		var item := ItemData.jewel(MountData.mat_of(id))
		check(ItemData.is_stackable(item) and ItemData.JEWELS.has(MountData.mat_of(id)), "%s is a stackable jewel item" % MountData.mat_of(id))
		check(ItemData.name_of(item) != "" and ItemLook.icon(item) != null, "%s has a name and an icon" % MountData.mat_of(id))
		check(Game._valid_item(item), "%s is a valid save item" % MountData.mat_of(id))
	for id in MountData.ORDER:
		check(MountData.mat_of(id) == MATS[id] and MountData.mount_of_mat(MATS[id]) == id, "%s's material is %s" % [id, MATS[id]])
	check(is_equal_approx(SkyIsleLoot.EGG_DROP, DROP) and is_equal_approx(float(UnderworldData.table().steed_horn), DROP), "the egg and the horn drop as often in their own places")
	for zone_id in [&"pvp", &"tower", &"arena"]:
		check(not MountData.zone_allows(ZoneData.get_zone(zone_id)), "no riding in %s" % zone_id)
	for zone_id in [&"town", &"meadow", &"guildwar"]:
		var zone := ZoneData.get_zone(zone_id)
		if not zone.is_empty():
			check(MountData.zone_allows(zone), "riding allowed in %s" % zone_id)


## Whether a mount's bonus beats another's in every one of the four stats.
func _beats(a: String, a_level: int, b: String, b_level: int) -> bool:
	var x := MountData.bonus(a, a_level)
	var y := MountData.bonus(b, b_level)
	return PER_LEVEL.keys().all(func(key): return float(x[key]) > float(y[key]) + 0.0001)


## The owner's order: ม้าทมิฬ Lv.1 beats every ordinary mount at Lv.5, จิ้งจอกเก้าหาง at Lv.n a
## ม้าทมิฬ at Lv.n+1; a level more is always better; the ordinary ones are equal. The hero's
## stats and the world players' choice go by the same worth.
func _ranks() -> void:
	var top := MountData.MAX_LEVEL
	check(ORDINARY + [STEED, FOX] == Array(MountData.ALL), "five ordinary mounts and two hard ones")
	for id in ORDINARY:
		check(_beats(STEED, 1, id, top), "the dark steed Lv.1 beats %s Lv.%d in all four stats" % [id, top])
		for n in range(1, top + 1):
			check(MountData.bonus(id, n) == MountData.bonus("thunder_wolf", n) and MountData.worth(id, n) == float(n), "%s Lv.%d is as good as any ordinary one" % [id, n])
		check(MountData.beats_text(id) == "", "%s's card claims nothing" % id)
	for n in range(1, top):
		check(_beats(FOX, n, STEED, n + 1), "the fox Lv.%d beats the dark steed Lv.%d in all four stats" % [n, n + 1])
	check(_beats(FOX, top, STEED, top), "and at the top the fox is the best of all")
	for id in MountData.ALL:
		for n in range(2, top + 1):
			check(_beats(id, n, id, n - 1) and MountData.worth(id, n) > MountData.worth(id, n - 1), "%s Lv.%d is better than Lv.%d" % [id, n, n - 1])
		check(MountData.worth(id, 0) == 0.0 and MountData.worth(id, top + 1) == MountData.worth(id, top), "%s is worth nothing uncrafted, and no more past the top" % id)
	check(MountData.worth("no_such_mount", 5) == 0.0 and MountData.bonus("no_such_mount", 5).is_empty(), "an unknown mount is worth nothing")
	check(MountData.beats_text(STEED).contains("Lv.1 ") and MountData.beats_text(STEED).contains("Lv.%d" % top) and MountData.beats_text(FOX).contains(String(MountData.info(STEED).name)), "the hard ones' cards say what they beat (%s / %s)" % [MountData.beats_text(STEED), MountData.beats_text(FOX)])
	# The hero's own stats, in the same order.
	var order := [["thunder_wolf", 5], [STEED, 1], [STEED, 2], [FOX, 1], [STEED, 3], [FOX, 2], [STEED, 4], [FOX, 3], [STEED, 5], [FOX, 4], [FOX, 5]]
	var last := {}
	for row: Array in order:
		var p: Dictionary = Game.profile.duplicate(true)
		p["mounts"] = {row[0]: row[1]}
		p["mount"] = row[0]
		var s := HeroStats.compute(p)
		check(last.is_empty() or (int(s.max_hp) > int(last.max_hp) and float(s.atk) > float(last.atk) and float(s.def) > float(last.def) and float(s.crit) > float(last.crit)), "%s Lv.%d makes a stronger hero than the one before it (HP %d, crit %.3f)" % [row[0], row[1], int(s.max_hp), float(s.crit)])
		last = s
	# A world player rides its best by the same worth; its liking only parts equal ones.
	var liked := {}
	for liking in 40:
		for k in range(1, order.size()):
			var a: Array = order[k - 1]
			var b: Array = order[k]
			if a[0] != b[0]:
				check(WorldGear._best_mount({a[0]: a[1], b[0]: b[1]}, liking) == b[0], "a world player rides %s Lv.%d, not %s Lv.%d" % [b[0], b[1], a[0], a[1]])
		check(WorldGear._best_mount({"griffin": 4, "thunder_wolf": 5, "fire_drake": 4}, liking) == "thunder_wolf", "of ordinary ones the highest")
		liked[WorldGear._best_mount({"griffin": 4, "thunder_wolf": 4, "sky_dragon": 4, "glow_stag": 2}, liking)] = true
	check(liked.size() == 3 and not liked.has("glow_stag"), "of equal ones the one it likes (%s)" % [liked.keys()])
	check(WorldGear._best_mount({}, 1) == "" and WorldGear._best_mount({"griffin": 0}, 1) == "", "and none with none")


## The per-kill drop roll every hunting field makes (Zone._drop_jewels).
func _drops() -> void:
	var roll := RandomNumberGenerator.new()
	roll.seed = 4242
	var kills := 400_000
	var got := {}
	for i in kills:
		for item in Zone.mount_mat_drops(0.0, roll):
			check(String(item.kind) == "jewel" and int(item.count) == 1, "a material drop is one jewel item")
			got[item.id] = int(got.get(item.id, 0)) + 1
	for id in MountData.ORDER:
		var expect: float = float(kills) * DROP
		var n := int(got.get(MATS[id], 0))
		check(absf(float(n) - expect) < expect * 0.15, "%s drops about %.0f in %d kills (%d)" % [MATS[id], expect, kills, n])
	var lucky := 0
	roll.seed = 4242
	for i in 100_000:
		for item in Zone.mount_mat_drops(1.0, roll):
			if item.id == "wolf_fang":
				lucky += 1
	check(absf(float(lucky) - 2000.0) < 300.0, "fortune raises the drops like the jewels (+100%%: %d fangs in 100K)" % lucky)
	var src := FileAccess.get_file_as_string("res://world/zone.gd")
	var from := src.find("func _drop_jewels")
	var body := src.substr(from, src.find("\nfunc ", from) - from)
	check(body.contains("mount_mat_drops(") and body.contains("_tell_drop(item, \"%sตกแล้ว! เอาไปสร้าง/อัปเลเวล%s"), "the jewel drop path rolls the materials and toasts them")


func _craft() -> void:
	check(Game.owned_mounts().is_empty() and Game.active_mount() == "", "a new hero owns no mount")
	check(Game.mount_level("thunder_wolf") == 0 and Game.profile.mounts is Dictionary, "levels start at 0, saved as a dictionary")
	clear("chaos")
	var gold := int(Game.profile.gold)
	check(Game.craft_mount("thunder_wolf") != "", "no materials: the wolf can't be crafted")
	give("wolf_fang", 1)
	check(Game.mount_step_problem("thunder_wolf") != "" and Game.craft_mount("thunder_wolf", 0.0) != "ok", "a fang without a chaos jewel is short")
	check(Game.mount_mats("thunder_wolf") == 1, "a refused craft spends nothing")
	give("chaos", 1)
	check(Game.mount_step_problem("thunder_wolf") == "", "1 fang + 1 chaos is enough")
	check(Game.craft_mount("thunder_wolf", 0.0) == "ok", "wolf crafted")
	check(Game.mount_level("thunder_wolf") == 1 and Game.owns_mount("thunder_wolf"), "the wolf is Lv.1")
	check(Game.mount_mats("thunder_wolf") == 0 and Game.jewel_count("chaos") == 0, "crafting used the fang and the chaos jewel")
	check(int(Game.profile.gold) == gold, "crafting costs no gold")
	check(Game.active_mount() == "thunder_wolf", "the first mount crafted becomes active")
	for n in range(2, 6):
		give("wolf_fang", 2)
		give("chaos", 3)
		check(Game.craft_mount("thunder_wolf", 0.0) == "ok" and Game.mount_level("thunder_wolf") == n, "wolf up to Lv.%d" % n)
		check(Game.mount_mats("thunder_wolf") == 1 and Game.jewel_count("chaos") == 2, "Lv.%d took one fang and one chaos jewel" % n)
		clear("wolf_fang")
		clear("chaos")
	give("wolf_fang", 10)
	give("chaos", 100)
	check(Game.mount_step_problem("thunder_wolf") != "" and Game.craft_mount("thunder_wolf") != "", "Lv.5 is the top")
	check(Game.mount_level("thunder_wolf") == 5 and Game.mount_mats("thunder_wolf") == 10, "nothing spent at Lv.5")
	clear("wolf_fang")
	clear("chaos")
	give("stag_antler", 1)
	give("chaos", 1)
	check(Game.craft_mount("glow_stag", 0.0) == "ok" and Game.mount_level("glow_stag") == 1, "stag crafted with 1 antler + 1 chaos")
	check(Game.active_mount() == "thunder_wolf", "crafting a second mount keeps the active one")
	check(Game.owned_mounts() == ["thunder_wolf", "glow_stag"], "owned mounts in menu order (%s)" % str(Game.owned_mounts()))
	check(Game.craft_mount("no_such_mount") != "", "unknown id refused")
	check(not Game.select_mount("griffin"), "can't pick a mount not owned")
	check(Game.select_mount("glow_stag") and Game.active_mount() == "glow_stag", "picked the stag")
	Game.select_mount("thunder_wolf")
	_odds()


## The success chance: 1% for every mount, the craft and every level-up; a miss uses up
## the step's costs and keeps the level.
func _odds() -> void:
	check(MountData.chance("no_such_mount") == 0.0, "an unknown mount has no chance")
	var keep: Dictionary = Game.profile.mounts.duplicate()
	var keep_active := String(Game.profile.mount)
	Game.profile["mounts"] = {}
	Game.profile["mount"] = ""
	clear("chaos")
	for id in MountData.ALL:
		var mat := MountData.mat_of(id)
		clear(mat)
		give(mat, 1)
		give("chaos", 1)
		check(Game.craft_mount(id, 0.01) == "fail" and Game.mount_level(id) == 0 and not Game.owns_mount(id), "a roll of 0.01 misses %s" % id)
		check(Game.mount_mats(id) == 0 and Game.jewel_count("chaos") == 0, "a failed craft of %s uses up both" % id)
		give(mat, 2)
		give("chaos", 2)
		check(Game.craft_mount(id, 0.0099) == "ok" and Game.mount_level(id) == 1, "a roll under 0.01 crafts %s" % id)
		check(Game.craft_mount(id, 0.5) == "fail" and Game.mount_level(id) == 1, "a failed level-up keeps %s at Lv.1" % id)
		check(Game.mount_mats(id) == 0 and Game.jewel_count("chaos") == 0, "a failed level-up uses up both")
		check(Game.craft_mount(id, 0.0) != "ok" and Game.mount_level(id) == 1, "with nothing left the next try is refused")
	# Real rolls sit near 1% over many tries.
	var wins := 0
	var tries := 12000
	Game.rng.seed = 777
	give("drake_scale", tries)
	give("chaos", tries)
	for i in tries:
		Game.profile.mounts.erase("fire_drake")
		if Game.craft_mount("fire_drake") == "ok":
			wins += 1
	check(wins > 75 and wins < 170, "the real rate is about 1%% (%d / %d)" % [wins, tries])
	Game.rng.randomize()
	clear("drake_scale")
	clear("chaos")
	Game.profile["mounts"] = keep
	Game.profile["mount"] = keep_active


func _stats() -> void:
	var p: Dictionary = Game.profile.duplicate(true)
	p["mount"] = ""
	var base := HeroStats.compute(p)
	var cases := []
	for id in MountData.ALL:
		for n in [1, 3, 5]:
			var steps := float(n) + float(AHEAD.get(id, 0.0))
			cases.append([id, n, {"hp": 0.10 * steps, "atk": 0.05 * steps, "def": 0.03 * steps, "crit": 0.03 * steps}])
	for c in cases:
		var q: Dictionary = p.duplicate(true)
		q["mounts"] = {c[0]: c[1]}
		q["mount"] = c[0]
		var s := HeroStats.compute(q)
		var b: Dictionary = c[2]
		check(absi(int(s.max_hp) - int(float(base.max_hp) * (1.0 + float(b.hp)))) <= 1, "%s Lv.%d: HP %d -> %d" % [c[0], c[1], int(base.max_hp), int(s.max_hp)])
		check(is_equal_approx(float(s.atk), float(base.atk) * (1.0 + float(b.get("atk", 0.0)))), "%s Lv.%d: ATK x%.2f" % [c[0], c[1], 1.0 + float(b.get("atk", 0.0))])
		check(is_equal_approx(float(s.def), float(base.def) * (1.0 + float(b.get("def", 0.0)))), "%s Lv.%d: DEF x%.2f" % [c[0], c[1], 1.0 + float(b.get("def", 0.0))])
		check(is_equal_approx(float(s.crit), minf(float(base.crit) + float(b.get("crit", 0.0)), HeroStats.MAX_CRIT)), "%s Lv.%d: crit +%.2f" % [c[0], c[1], float(b.get("crit", 0.0))])
		check(is_equal_approx(float(s.speed), float(base.speed)), "%s: no speed on foot" % c[0])
	var q2: Dictionary = p.duplicate(true)
	q2["mounts"] = {"griffin": 3}
	q2["mount"] = ""
	check(int(HeroStats.compute(q2).max_hp) == int(base.max_hp), "an owned but inactive mount adds nothing")
	# The live hero: the active wolf Lv.5 counts in Game.stats_now.
	var with_wolf := int(Game.stats_now().max_hp)
	Game.profile["mount"] = ""
	var none := int(Game.stats_now().max_hp)
	Game.profile["mount"] = "thunder_wolf"
	check(absi(with_wolf - int(float(none) * 1.5)) <= 1, "the hero's max HP has the wolf's +50%% (%d -> %d)" % [none, with_wolf])
	Game.select_mount("glow_stag")
	check(int(Game.stats_now().max_hp) < with_wolf, "switching to the Lv.1 stag changes the bonus")
	Game.select_mount("thunder_wolf")


func _save() -> void:
	var saved: Dictionary = Game.profile.duplicate(true)
	check(Game._valid_profile(saved.duplicate(true)), "a profile with mount levels is a valid save")
	var parsed: Variant = JSON.parse_string(JSON.stringify(saved))
	check(parsed is Dictionary and Game._valid_profile((parsed as Dictionary).duplicate(true)), "the JSON round trip is a valid save")
	if parsed is Dictionary:
		var back := Game._repair(parsed)
		check(back.mounts == {"thunder_wolf": 5, "glow_stag": 1} and back.mounts.thunder_wolf is int and back.mount == "thunder_wolf", "levels survive the round trip (%s)" % str(back.mounts))
	for bad_value in ["thunder_wolf", 5, {"thunder_wolf": 6}, {"thunder_wolf": -1}, {"thunder_wolf": "1"}, {"thunder_wolf": 1.5}, [3]]:
		var bad: Dictionary = saved.duplicate(true)
		bad["mounts"] = bad_value
		check(not Game._valid_profile(bad), "mounts = %s is refused" % str(bad_value))
	var bad: Dictionary = saved.duplicate(true)
	bad["mount"] = 5
	check(not Game._valid_profile(bad), "mount must be a string")
	# Saves from before mount levels: a list of owned ids becomes level 1 each.
	var old: Dictionary = saved.duplicate(true)
	old["mounts"] = ["thunder_wolf", "dragon_from_the_future", "thunder_wolf", "griffin"]
	old["mount"] = "griffin"
	check(Game._valid_profile(old.duplicate(true)), "an old list of owned mounts still loads")
	var migrated := Game._repair(old)
	check(migrated.mounts == {"thunder_wolf": 1, "griffin": 1}, "owned ids migrate to Lv.1, unknown and doubled dropped (%s)" % str(migrated.mounts))
	check(migrated.mount == "griffin", "the active mount survives the migration")
	var odd: Dictionary = saved.duplicate(true)
	odd["mounts"] = {"thunder_wolf": 3, "glow_stag": 0, "dragon_from_the_future": 2}
	odd["mount"] = "glow_stag"
	var fixed := Game._repair(odd)
	check(fixed.mounts == {"thunder_wolf": 3}, "repair drops unknown and level-0 mounts (%s)" % str(fixed.mounts))
	check(fixed.mount == "", "repair clears an active mount that isn't owned")
	var older: Dictionary = saved.duplicate(true)
	older.erase("mounts")
	older.erase("mount")
	check(Game._valid_profile(older.duplicate(true)), "an old save without mounts still loads")
	var older_fixed := Game._repair(older)
	check(older_fixed.mounts == {} and older_fixed.mount == "", "an old save gets no mounts")
	var with_mats: Dictionary = saved.duplicate(true)
	with_mats["inv"] = [ItemData.jewel("drake_scale", 3), ItemData.jewel("wolf_fang", 1)]
	check(Game._valid_profile(with_mats), "materials in the bag are a valid save")


func _riding() -> void:
	var field := Node3D.new()
	add_child(field)
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	await settle()
	var walk := hero.move_speed()
	var hp_on_foot := int(hero.stats.max_hp)
	check(hero.can_ride_here(), "the open field allows riding")
	check(hero.toggle_ride() and hero.is_riding(), "the ride button mounts the wolf")
	check(is_equal_approx(hero.move_speed(), walk * (1.0 + MountData.speed_bonus("thunder_wolf"))), "riding adds the wolf's +75%% (%.2f -> %.2f)" % [walk, hero.move_speed()])
	check(not hero.visual.held_stowed and hero.visual.seated, "the rider sits with the weapon in hand")
	check(int(hero.stats.max_hp) == hp_on_foot, "the mount's HP counts the same ridden or not")
	var held_shown := 0
	for n in hero.visual._skeleton.get_children():
		if n.has_meta(&"held") and (n as Node3D).visible:
			held_shown += 1
	check(held_shown > 0, "the weapon is drawn while riding (%d)" % held_shown)
	hero._ride_step(4.0)
	check(hero.visual.current == Hero.RIDE_UPPER and hero.visual.seated, "the rider sits in its ready stance (%s)" % hero.visual.current)
	check(hero.visual.anim.has_animation(Hero.RIDE_CLIP), "the riding clip exists on the hero model")
	await _saddle(hero)
	Game.select_mount("glow_stag")
	check(hero.mount != null and hero.mount.id == "glow_stag", "picking another mount swaps the ridden body")
	check(is_equal_approx(hero.move_speed(), walk * 1.75), "the stag's +75%")
	check(not hero.toggle_ride() and not hero.is_riding(), "the ride button again gets off")
	check(is_equal_approx(hero.move_speed(), walk), "on foot the speed is back")
	check(not hero.visual.held_stowed and not hero.visual.seated, "on foot the weapon is still in hand, standing")
	check(hero.visual.position.x == 0.0 and hero.visual.position.z == 0.0, "the rider's seat offset is gone on foot")
	# The hero fights from the saddle: nothing that fights puts it on foot.
	var mob := _dummy(field, hero)
	check(hero.ride() and hero.is_riding(), "back in the saddle")
	hero.tap_attack()
	check(hero.is_riding() and hero.engaged, "attacking keeps the hero riding")
	hero._basic_attack()
	check(hero.is_riding() and hero.visual.current != Hero.RIDE_UPPER, "a swing plays from the saddle (%s)" % hero.visual.current)
	hero.tap_target(mob)
	check(hero.is_riding() and hero.target == mob, "tapping a target keeps the hero riding")
	hero.cooldowns.clear()
	hero._cast_until = 0
	Game.profile.mp = 99999
	Game.fill_loadout()
	var slot := -1
	var skills: Array = Game.class_data().skills
	for i in skills.size():
		if skills[i] is Dictionary and not (skills[i] as Dictionary).is_empty() and Game.skill_unlocked(skills[i]):
			slot = i
			break
	check(slot >= 0, "the warrior has a skill on the bar")
	if slot >= 0:
		var why := hero.use_skill(slot)
		check(why == "" and hero.is_riding(), "a skill is pressed from the saddle (%s)" % why)
		hero._cast_until = 0
		hero._cast(skills[slot])
		check(hero.is_riding() and hero.visual.seated and hero.visual.current != Hero.RIDE_UPPER, "the skill plays from the saddle (%s)" % hero.visual.current)
	hero._pending = {}
	hero.visual.release()
	# A hit, landed or dodged, never knocks the rider off: try both ways.
	var dodge := float(hero.stats.dodge)
	hero.stats.dodge = 0.0
	var hp := int(Game.profile.hp)
	hero._invulnerable_until = 0
	hero.take_damage(50.0)
	check(hero.is_riding() and int(Game.profile.hp) < hp, "a landed hit keeps the hero riding (%d -> %d)" % [hp, int(Game.profile.hp)])
	hero.stats.dodge = 1.0
	hero._invulnerable_until = 0
	hero.take_damage(50.0)
	check(hero.is_riding(), "a dodged hit keeps the hero riding")
	hero.stats.dodge = dodge
	hero.set_auto(true)
	check(hero.is_riding() and hero.auto, "auto hunting keeps the hero riding")
	hero.ride()
	check(hero.auto, "getting on again doesn't stop auto hunting")
	hero.set_auto(false)
	hero.engaged = false
	hero.set_target(null)
	mob.queue_free()
	# Death puts the hero down.
	hero._die()
	check(not hero.is_riding() and not hero.visual.seated, "dying dismounts")
	check(not hero.ride(true), "no riding while dead")
	hero._dead = false
	Game.profile.hp = 99999
	hero.visual.release()
	# No-riding zones: can't get on, and riding into one puts the hero down.
	for zone_id in [&"pvp", &"tower", &"arena"]:
		hero.field = field
		hero.ride()
		check(hero.is_riding(), "riding before %s" % zone_id)
		var zone := Zone.new()
		zone.data = ZoneData.get_zone(zone_id)
		hero.field = zone
		check(not hero.can_ride_here(), "%s forbids riding" % zone_id)
		hero.set_physics_process(true)
		await get_tree().physics_frame
		await get_tree().physics_frame
		hero.set_physics_process(false)
		check(not hero.is_riding(), "entering %s dismounts" % zone_id)
		check(not hero.ride(true), "can't mount in %s" % zone_id)
		hero.field = field
		zone.free()
	# The HUD button: hidden without a mount, "ขี่" / "ลง" with one.
	var hud := HUD.new()
	add_child(hud)
	hud.set_process(false)
	hud.hero = hero
	hud._update_mount_row()
	check(hud.mount_chip_text() == "ขี่", "HUD shows ขี่ with a mount (%s)" % hud.mount_chip_text())
	hud.tap_mount()
	check(hero.is_riding() and hud.mount_chip_text() == "ลง", "tapping ขี่ rides, the chip says ลง")
	hud.tap_mount()
	check(not hero.is_riding() and hud.mount_chip_text() == "ขี่", "tapping ลง gets off")
	# A phone tap arrives as a touch plus the mouse click Godot emulates from it:
	# the chip must still ride once, not ride and get straight back off.
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	var click := InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	hud._mount_chip.gui_input.emit(touch)
	hud._mount_chip.gui_input.emit(click)
	check(hero.is_riding() and hud.mount_chip_text() == "ลง", "one phone tap (touch + emulated click) rides")
	hero.dismount()
	hud._update_mount_row()
	var keep: Dictionary = Game.profile.duplicate(true)
	Game.profile["mounts"] = {}
	Game.profile["mount"] = ""
	hud._update_mount_row()
	check(hud.mount_chip_text() == "" and not hud._mount_row.visible, "HUD button hidden without a mount")
	Game.profile["mounts"] = keep.mounts
	Game.profile["mount"] = keep.mount
	hud.queue_free()
	field.queue_free()
	await settle()


## A harmless monster in front of the hero to aim at.
func _dummy(field: Node3D, hero: Hero) -> Mob:
	var at := hero.global_position + Vector3(0, 0, 2.0)
	var mob := Mob.new()
	mob.setup(&"forest_orc", 1, at, hero)
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.global_position = at
	return mob


## While riding, a swing, a cast and a hit move the arms but keep the hips and legs
## in the seated clip's pose (SaddlePose); the clip itself and life on foot are untouched.
func _saddle(hero: Hero) -> void:
	var visual := hero.visual
	var skeleton := visual._skeleton
	var saddle := skeleton.get_node_or_null("SaddlePose") as SaddlePose
	check(saddle != null and saddle.active, "riding adds the SaddlePose modifier")
	if saddle == null:
		return
	var legs := skeleton.find_bone("LeftUpperLeg" if visual.chibi else "upperleg.l")
	var arm := skeleton.find_bone("RightUpperArm" if visual.chibi else "upperarm.r")
	var spine := skeleton.find_bone("Spine" if visual.chibi else "spine")
	check(legs >= 0 and legs in saddle.bones, "the legs are held seated")
	check(arm >= 0 and not (arm in saddle.bones) and spine >= 0 and not (spine in saddle.bones), "the spine and arms stay free")
	# Astride: a leg down either flank, the knees bent, the hips upright.
	if visual.chibi:
		var left := saddle.seated_pose(skeleton, skeleton.find_bone("LeftFoot")).origin
		var right := saddle.seated_pose(skeleton, skeleton.find_bone("RightFoot")).origin
		var hips := saddle.seated_pose(skeleton, skeleton.find_bone("Hips"))
		var knee := saddle.seated_pose(skeleton, skeleton.find_bone("LeftLowerLeg")).origin
		check(left.x > 0.18 and right.x < -0.18 and left.y < hips.origin.y - 0.08 and right.y < hips.origin.y - 0.08, "the rider sits astride, a foot down either flank (%s, %s)" % [left, right])
		check(knee.y > left.y + 0.07 and knee.y < hips.origin.y, "its knees are bent")
		check(hips.basis.get_rotation_quaternion().angle_to(skeleton.get_bone_global_rest(skeleton.find_bone("Hips")).basis.get_rotation_quaternion()) < 0.15, "its hips are upright")
	# Flying wings only stand open in the saddle; they fly again on foot.
	var wore: Dictionary = visual.equip
	var worn := {}
	for slot in ChaturGear.SLOTS:
		worn[slot] = ChaturGear.item(String(visual.class_id), slot)
		if slot in ["weapon", "armor", "helm", "boots"]:
			worn[slot]["plus"] = 15
	var quality := GameSettings.quality
	GameSettings.quality = 2
	visual.set_equipment(worn)
	visual.set_wing_mode(HeroVisual.WING_FLY, true)
	hero._ride_step(0.0)
	await get_tree().process_frame
	hero._ride_step(0.0)
	check(not visual.flying() and visual.current == Hero.RIDE_UPPER and visual._wing_player().current_animation == "Idle", "no flying in the saddle: the ready stance, the wings open (%s, %s)" % [visual.current, visual._wing_player().current_animation])
	# The god aura's circle lies on the ground, not at the rider's feet.
	var circle := visual.find_child("Circle", true, false) as Node3D
	check(circle != null and absf(circle.global_position.y - hero.global_position.y) < 0.08, "the aura's circle lies on the ground under the mount")
	var flat := Vector2(circle.global_position.x - hero.global_position.x, circle.global_position.z - hero.global_position.z) if circle != null else Vector2.INF
	check(flat.length() < 0.1, "round the mount's middle (%s)" % flat)
	var god := visual.find_child("GodAura", true, false) as MeshInstance3D
	check(god != null and float((god.material_override as ShaderMaterial).get_shader_parameter("ground")) < -0.5, "and so does the +15 light's pool")
	visual.set_seated(false)
	check(circle != null and is_equal_approx(circle.position.y, 0.035) and circle.scale.is_equal_approx(Vector3.ONE) and visual.flying(), "on foot again the circle is at the feet and the wings fly")
	check(god != null and is_zero_approx(float((god.material_override as ShaderMaterial).get_shader_parameter("ground") if (god.material_override as ShaderMaterial).get_shader_parameter("ground") != null else 0.0)), "the light's pool too")
	visual.set_seated(true)
	visual.set_wing_mode(HeroVisual.WING_STAND, true)
	visual.set_equipment(wore)
	GameSettings.quality = quality
	hero._ride_step(0.0)
	# Let the seated clip blend in. Godot 4.3 puts the animated pose back after
	# drawing: read the drawn pose in skeleton_updated.
	await get_tree().create_timer(0.5).timeout
	await skeleton.skeleton_updated
	var sit_leg := skeleton.get_bone_global_pose(legs)
	var sit_arm := skeleton.get_bone_global_pose(arm)
	var attack: Dictionary = Game.class_data().attack
	var clip: String = attack.anims[0]
	var length := visual.action(clip)
	var moved := 0.0
	var drift := 0.0
	var seat_gap := 0.0
	var held_leg: Variant = null
	var end := Time.get_ticks_msec() + int(length * 700.0)
	while Time.get_ticks_msec() < end:
		hero._ride_step(0.0)
		await skeleton.skeleton_updated
		var leg := skeleton.get_bone_global_pose(legs).origin
		if held_leg == null:
			held_leg = leg
		moved = maxf(moved, skeleton.get_bone_global_pose(arm).basis.get_rotation_quaternion().angle_to(sit_arm.basis.get_rotation_quaternion()))
		drift = maxf(drift, leg.distance_to(held_leg))
		seat_gap = maxf(seat_gap, leg.distance_to(sit_leg.origin))
	check(moved > 0.2, "the sword arm swings from the saddle (%.2f rad)" % moved)
	check(drift < 0.005, "the legs hold still through the swing (%.4f)" % drift)
	check(seat_gap < 0.08, "the legs keep the seated clip's pose (%.3f)" % seat_gap)
	check(not visual.held_stowed, "the weapon is in hand mid-swing")
	# Back to sitting once the swing ends.
	end = Time.get_ticks_msec() + int(length * 600.0) + 400
	while Time.get_ticks_msec() < end:
		hero._ride_step(0.0)
		await get_tree().process_frame
	check(visual.current == Hero.RIDE_UPPER, "the rider is back in its ready stance after the swing (%s)" % visual.current)


func _card(menu: GameMenu, id: String) -> Node:
	return menu._content.find_child("Mount_" + id, true, false)


## A seed whose first roll `ok`(roll) accepts / whose first roll crafts a mount.
func _seed_where(ok: Callable) -> int:
	var probe := RandomNumberGenerator.new()
	var n := 1
	while true:
		probe.seed = n
		if ok.call(probe.randf()):
			break
		n += 1
	return n


func _lucky_seed() -> int:
	return _seed_where(func(r: float): return r < MountData.CHANCE)


func _menu() -> void:
	Game.profile["mounts"] = {}
	Game.profile["mount"] = ""
	for mat in MATS.values():
		clear(mat)
	clear("chaos")
	var menu := GameMenu.new()
	add_child(menu)
	var ids: Array = []
	for tab in GameMenu.TABS:
		ids.append(String(tab[0]))
	check(ids.has("mounts"), "the menu has a สัตว์ขี่ tab")
	menu.open_menu(&"mounts")
	await settle()
	for id in MountData.ALL:
		var card := _card(menu, id)
		check(card != null, "card for %s" % id)
		if card == null:
			continue
		check(card.find_child("Buy", true, false) == null, "%s has no buy button" % id)
		check(card.find_child("Colour", true, false) is ColorRect and card.find_child("MatIcon", true, false) is TextureRect, "%s card has its colour and material icon" % id)
		var title := card.find_child("Title", true, false) as Label
		check(title != null and title.text.contains("Lv.0/5"), "%s shows Lv.0 (%s)" % [id, title.text if title else ""])
		var craft := card.find_child("Craft", true, false) as Button
		check(craft != null and craft.text == "สร้าง (%d%%)" % roundi(CHANCE * 100.0) and craft.disabled, "%s: สร้าง shows its chance, off without materials (%s)" % [id, craft.text if craft else ""])
		var cost := card.find_child("Cost", true, false) as Label
		check(cost != null and cost.text.contains("0/1") and cost.text.contains("เพชรชาออส 0/1"), "%s cost shows owned/needed (%s)" % [id, cost.text if cost else ""])
		check(cost != null and cost.text.contains("โอกาสสำเร็จ %d%%" % roundi(CHANCE * 100.0)), "%s card shows its success chance" % id)
		var next := card.find_child("Next", true, false) as Label
		check(next != null and next.text.contains("HP +%s%%" % String.num(10.0 * (1.0 + float(AHEAD.get(id, 0.0))), 1).trim_suffix(".0")), "%s shows the next level's stats (%s)" % [id, next.text if next else ""])
		var beats := card.find_child("Beats", true, false) as Label
		check((beats != null and beats.text == MountData.beats_text(id)) if AHEAD.has(id) else beats == null, "%s's card says what it beats, an ordinary one's nothing" % id)
		for label in card.find_children("*", "Label", true, false):
			check(not (label as Label).text.contains("เหรียญ"), "%s card shows no gold price" % id)
	give("wolf_fang", 1)
	give("chaos", 1)
	menu._rebuild()
	await settle()
	Game.rng.seed = _lucky_seed()
	var wolf_craft := _card(menu, "thunder_wolf").find_child("Craft", true, false) as Button
	check(wolf_craft != null and not wolf_craft.disabled, "the wolf can be crafted with 1 fang + 1 chaos")
	wolf_craft.pressed.emit()
	await settle()
	check(Game.mount_level("thunder_wolf") == 1 and Game.active_mount() == "thunder_wolf", "menu craft makes the wolf Lv.1 and active")
	var wolf := _card(menu, "thunder_wolf")
	var up := wolf.find_child("Craft", true, false) as Button
	check(up != null and up.text == "อัปเลเวล (1%)" and up.disabled, "the wolf now offers อัปเลเวล, off while short")
	check((wolf.find_child("Title", true, false) as Label).text.contains("Lv.1/5"), "the card shows Lv.1")
	check((wolf.find_child("Now", true, false) as Label).text.contains("HP +10%"), "current stats: HP +10%")
	check((wolf.find_child("Next", true, false) as Label).text.contains("HP +20%"), "next stats: HP +20%")
	check(wolf.find_child("Select", true, false) == null, "the active wolf has no pick button")
	give("wolf_fang", 1)
	give("chaos", 1)
	menu._rebuild()
	await settle()
	up = _card(menu, "thunder_wolf").find_child("Craft", true, false) as Button
	check(not up.disabled, "a fang and a chaos jewel open Lv.2")
	Game.rng.seed = _lucky_seed()
	up.pressed.emit()
	await settle()
	check(Game.mount_level("thunder_wolf") == 2 and Game.mount_mats("thunder_wolf") == 0 and Game.jewel_count("chaos") == 0, "menu upgrade to Lv.2 spends them")
	Game.profile.mounts["thunder_wolf"] = 5
	give("stag_antler", 1)
	give("chaos", 1)
	Game.craft_mount("glow_stag", 0.0)
	menu._rebuild()
	await settle()
	var maxed := _card(menu, "thunder_wolf").find_child("Craft", true, false) as Button
	check(maxed.text == "เต็มขั้น" and maxed.disabled, "Lv.5 shows เต็มขั้น, off")
	check(_card(menu, "thunder_wolf").find_child("Next", true, false) == null, "no next level past Lv.5")
	var pick := _card(menu, "glow_stag").find_child("Select", true, false) as Button
	check(pick != null, "an owned, inactive mount has ใช้ตัวนี้")
	if pick != null:
		pick.pressed.emit()
		await settle()
	check(Game.active_mount() == "glow_stag", "menu pick makes the stag active")
	for label in menu._content.find_children("*", "Label", true, false):
		check(not (label as Label).text.contains("สำเร็จ 100"), "no card promises 100%% (%s)" % (label as Label).text.left(40))
	# A failed drake craft from the menu: costs gone, a Thai miss message, still Lv.0.
	var toasts: Array = []
	var listen := func(text: String, _kind: StringName): toasts.append(text)
	Game.toast.connect(listen)
	Game.rng.seed = _seed_where(func(r: float): return r >= MountData.CHANCE)
	give("drake_scale", 1)
	give("chaos", 1)
	menu._rebuild()
	await settle()
	var drake_btn := _card(menu, "fire_drake").find_child("Craft", true, false) as Button
	check(drake_btn != null and not drake_btn.disabled and drake_btn.text == "สร้าง (1%)", "the drake craft is open, 1%")
	drake_btn.pressed.emit()
	await settle()
	check(Game.mount_level("fire_drake") == 0 and Game.mount_mats("fire_drake") == 0, "the failed menu craft used the scale, no drake")
	check(toasts.any(func(t): return String(t).contains("พลาด") and String(t).contains("หายไป")), "the miss says so in Thai (%s)" % str(toasts))
	toasts.clear()
	give("stag_antler", 1)
	give("chaos", 1)
	Game.rng.seed = _lucky_seed()
	menu._rebuild()
	await settle()
	(_card(menu, "glow_stag").find_child("Craft", true, false) as Button).pressed.emit()
	await settle()
	check(Game.mount_level("glow_stag") == 2 and toasts.any(func(t): return String(t).contains("สำเร็จ")), "a menu level-up success says สำเร็จ (%s)" % str(toasts))
	Game.toast.disconnect(listen)
	Game.rng.randomize()
	menu.close_menu()
	menu.queue_free()
	await settle()
