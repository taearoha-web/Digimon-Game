extends Node
## The gunslinger (นักแม่นปืน, ClassData "gunslinger"): its registration in every table a
## class needs (classes, lines, advancements, roles, star / Ascension skills, gear of every
## tier, capes, icons, art, AI roles, chat, world players, the server allow-lists), the
## caster stat path (INT: magic attack and sapphires), the Rune Chamber (RuneChamber: loading,
## the cap, the hold, spending for power and ricochets, the draw buffs, the execute, the
## eternal chamber and the twin shot, the overhead pips), every skill cast for real by the
## hero and by an AI player (Rival), the ★500 ultimate's mechanic (หกนัดหยุดกาล) for both,
## the twin pistols held in both hands on every body, and AI world players of the class.
##   godot --headless --path . res://tests/integration/gunslinger_test.tscn

const GS := &"gunslinger"
const STEP := 1.0 / 30.0
const Ult := preload("res://combat/ascend_ult/chrono_six_judgment.gd")
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")


## A monster that keeps every blow it takes.
class Dummy:
	extends Mob
	var taken := 0
	var hits := 0
	func take_hit(amount: int, crit: bool, color := Color.WHITE, attacker: Node = null) -> bool:
		taken += amount
		hits += 1
		return super.take_hit(amount, crit, color, attacker)


var checks := 0
var failures := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	InputSetup.ensure_defaults()
	WorldEvents.festival_enabled = false
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.combat_hitstop = false
	Game.set_process(false)
	_registration()
	_gear()
	_ai_tables()
	_server_lists()
	_caster_stats()
	await _chamber()
	await _pips_and_pistols()
	await _hero_casts()
	await _ult_hero()
	await _rival_casts()
	_world_players()
	Game.has_profile = false
	print("gunslinger_test: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _profile(level := 100, adv := JobData.ASCEND_ADV, stars := 500) -> void:
	Game.new_profile(GS, "Gun QA", FaceKit.default_look())
	Game.profile.level = level
	Game.profile.adv = adv
	Game.profile.paragon = {"level": stars, "points": 0, "spent": 0, "exp": 0, "alloc": {}}
	Game.profile.party = []
	Game.profile.hp = 100000000
	Game.profile.mp = 100000000
	Game.current_zone = &"meadow"


# ---------------------------------------------------------------------------
# Registration
# ---------------------------------------------------------------------------

func _registration() -> void:
	check(ClassData.IDS.has(GS) and ClassData.IDS.size() == 12 and ClassData.IDS.back() == GS, "twelve playable classes, the gunslinger the twelfth")
	var data := ClassData.get_class_data(GS)
	check(String(data.name) == "นักแม่นปืน" and String(data.title) == "มือปืนมนตรา", "its Thai name and title")
	check(String(data.main) == "int" and String(data.sub) == "dex" and String(data.weapon_kind) == "pistol", "INT main, DEX second, twin pistols")
	check(bool(data.attack.projectile) and data.attack.anims == ["Spellcast_Shoot", "1H_Melee_Attack_Stab"], "a ranged basic shot alternating the right and the left pistol")
	check(ClassData.has_lines(GS) and ClassData.line_ids(GS).size() == 8 and ClassData.passives(GS).size() == 3, "8 skill lines and 3 passives")
	var top := ClassData.kit(GS, 100, 5).filter(func(s): return not s.has("star")).map(func(s): return String(s.id))
	check(top == ["astral_railgun", "infinite_ricochet", "cyclone_requiem", "triple_glyph", "phantom_kata", "gunslinger_soul", "bullet_time_execution", "revolver_apocalypse"], "the Lv.100 stages (%s)" % [top])
	var first := ClassData.kit(GS, 1, 1).filter(func(s): return not s.has("star")).map(func(s): return int(s.level))
	check(first == [1, 5, 10, 15, 20, 30, 40, 50], "the lines open at Lv.1/5/10/15/20/30/40/50 (%s)" % [first])
	for advance in 4:
		check(String(JobData.step(GS, advance).get("name", "")).begins_with("นักแม่นปืน") or String(JobData.step(GS, advance).get("name", "")).begins_with("ปรมาจารย์"), "advancement %d has its Thai name" % (advance + 1))
	check(JobData.god_name(GS) == "เทพเจ้าแห่งนักแม่นปืน" and String(JobData.ascend_step(GS).name) == "จักรพรรดิปืนเทวะ", "its God and Ascension names")
	check(ClassRoles.trait_of(GS).get("name", "") == "นัดเปิดฉาก" and ClassSelect.class_lines(GS).role.contains("นัดเปิดฉาก"), "its party role, told on the create screen")
	# The pool: every stage, the five star skills (the god skill the strongest multiplier
	# of the class) and the Ascension's two.
	var stars := StarSkillData.pool(GS)
	check(stars.size() == 5 and StarSkillData.is_god(stars[4]) and String(stars[4].id) == "heavens_barrel_judgment", "five star skills, the god skill พิพากษาลำกล้องสวรรค์")
	var god_mult := float(stars[4].mult)
	for skill in ClassData.pool(GS):
		if not StarSkillData.is_god(skill) and not AscendSkillData.is_ascend(skill):
			check(float(skill.mult) < god_mult, "the god skill out-hits %s (x%.1f < x%.1f)" % [skill.id, float(skill.mult), god_mult])
		check(SkillIcons.for_skill(skill) != null, "%s has its medallion" % skill.id)
		check(String(skill.name) != "" and String(skill.desc) != "", "%s has its Thai name and description" % skill.id)
	var asc := AscendSkillData.pool(GS)
	check(asc.size() == 2 and String(asc[0].id) == "chrono_six_judgment" and String(asc[1].id) == "eternal_chamber", "its Ascension skills")
	check(float(asc[0].mult) > god_mult * AscendSkillData.ULT_POWER * 0.69, "the ultimate sits above the god skill (x%.1f vs x%.1f)" % [float(asc[0].mult), god_mult])
	check(AscendUlt.handles(asc[0]) and GodSkillArt.signature("chrono_six_judgment") != null and GodSkillArt.signature("heavens_barrel_judgment") != null, "the ultimate plays its own script, the god skill and the ultimate have their art")
	check(StarSignature.owns(asc[1]) and bool(asc[1].fx.buff.get("self_only", false)) and float(asc[1].fx.buff.rune_eternal) > 0.0, "the eternal chamber: its art, the shooter's own")
	# The class's own art: one function per skill.
	for skill in ClassData.pool(GS):
		if skill.has("star"):
			if not StarSkillData.is_god(skill) and not AscendSkillData.is_ascend(skill):
				check(GunslingerSkillArt.owns_star(skill) and GunslingerSkillArt.has_art("star_" + String(skill.id)), "%s: its star art function" % skill.id)
		else:
			check(GunslingerSkillArt.owns(skill) and GunslingerSkillArt.has_art("art_" + String(skill.id)), "%s: its art function" % skill.id)
	# The Rune Chamber's keys in the kit.
	check(ClassData.find_skill(GS, "ricochet_shot").fx.has("rune_bounce") and ClassData.find_skill(GS, "quick_draw").fx.load == 6, "the ricochet spends rounds as bounces, the draw fills the chamber")
	check(ClassData.find_skill(GS, "bullet_time_execution").fx.execute == [0.35, 0.8], "the execution's bonus on a weakened foe")
	check(not BuffBook.reaches_party(ClassData.find_skill(GS, "gunslinger_soul").fx.buff), "its buffs stay its own (party-buff rule)")
	# Gunshots: every firing skill has a gun sound fitting it, the basic shot its crack.
	for id in ["rune_shot", "rune_railshot", "astral_railgun", "ricochet_shot", "twin_spin", "barrage_waltz", "cyclone_requiem", "glyph_rain", "triple_glyph", "gun_kata", "phantom_kata", "time_mark", "bullet_time_execution", "six_rune_judgment", "revolver_apocalypse", "hexa_execution", "rune_meteor_salvo", "sky_gun_waltz", "heavens_barrel_judgment", "chrono_six_judgment"]:
		var sound := SkillSound.landing(ClassData.find_skill(GS, id))
		check(String(sound).begins_with("gun_") and AudioManager.has_sound(sound), "%s fires with a gunshot (%s)" % [id, sound])
	check(SkillSound.landing(ClassData.find_skill(GS, "astral_railgun")) == &"gun_rail" and SkillSound.landing(ClassData.find_skill(GS, "bullet_time_execution")) == &"gun_execute"
		and SkillSound.landing(ClassData.find_skill(GS, "cyclone_requiem")) == &"gun_burst", "a heavy boom for the rail and the execute, a burst for the barrage")
	check(AudioManager.has_sound(&"gun_shot") and SkillSound.GUN_SIDE_PITCH[1] != SkillSound.GUN_SIDE_PITCH[-1], "the basic shot's crack, the two pistols pitched apart")
	check(ClassRoles.trait_of(GS).value == 0.1 and float(ClassRoles.TRAITS[GS].above) == 0.8, "นัดเปิดฉาก: +10% on a foe above 80% HP")


func _gear() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for level in [1, 55, 95]:
		var w := ItemData.generate(level, GS, rng, 2, "weapon")
		check(String(w.base) == "pistol" and String(w.name).begins_with("ปืนคู่") and ItemLook.look_of(w).begins_with("pistol_"), "a Lv.%d weapon is a pair of pistols (%s)" % [level, w.name])
	check(StarGearData.CLASSES.has("gunslinger") and StarGearData.WEAPON_KIND.gunslinger == "pistol", "the star gear tables")
	var star_weapons := StarGearData.catalogue().filter(func(i): return String(i.class) == "gunslinger" and String(i.slot) == "weapon")
	check(star_weapons.size() == 4 and star_weapons.all(func(i): return String(i.name).begins_with("ปืนคู่")), "four star pistols")
	check(SetGearData.THEMES.has("gunslinger") and SetGearData.PALETTES.has("gunslinger") and SetGearData.caster("gunslinger"), "its 250-star set (a caster's)")
	check(Star500Gear.THEMES.has("gunslinger") and Star500Gear.item_name("gunslinger", "wings").begins_with("ปีก"), "its ★500 set and wings")
	check(DivineGearData.THEMES.has("gunslinger") and DivineGearData.item(GS, "weapon", rng).stats.has("matk"), "the divine pistols hit with magic attack")
	check(DragonGearData.SIGNATURE.has("gunslinger") and DragonGearData.EPITHETS.has("gunslinger") and DragonGearData.wing_name("gunslinger").begins_with("ปีก"), "its Dragon God gear and wings")
	check(StarWingData.INFO.has("gunslinger") and ItemData.WING_INFO.gunslinger.stat == "matk" and not CapeArt.wears_cape("gunslinger"), "real wings in the wing slot (magic attack), no cape")
	check(StarProgression.set_bonus_text("gunslinger") != "", "its star set bonus")
	for look in ["pistol_0", "pistol_9", "star_pistol_200", "set_pistol_gunslinger", "divine_pistol_gunslinger_200", "dragon_pistol_gunslinger", "heaven_pistol_gunslinger"]:
		var node := WeaponKit.build(look) if not look.begins_with("star_") else StarGearArt.build(look)
		var meshes := node.find_children("*", "MeshInstance3D", true, false)
		check(TwinPistols.is_look(look) and meshes.size() >= 1 and meshes.size() <= 3, "%s is a baked pistol (%d meshes)" % [look, meshes.size()])
		node.free()
	for id in ["wings_gunslinger", "star_wings_gunslinger_100", "dragon_wings_gunslinger"]:
		check(ItemLook.icon_for_id(id) != null, "%s has its icon" % id)
	# Every tier a pair of devil wings: the left white, the right black, rune-lit, flapping.
	var pairs := {"lv100": GearKit.wings("gunslinger"), "star100": StarWingData.build("gunslinger"), "dragon": DragonWingArt.build("gunslinger"), "heaven": Star500WingArt.build("gunslinger")}
	var meshes := {}
	for t in pairs:
		var w: Node3D = pairs[t]
		var left := w.find_child("WingL", true, false) as MeshInstance3D
		var right := w.find_child("WingR", true, false) as MeshInstance3D
		check(w is GunslingerWingArt and left != null and right != null and w.find_children("*", "CapeArt", true, false).is_empty(), "%s: a pair of wings, no cape" % t)
		if left and right:
			var lc: Color = left.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR][0]
			var rc: Color = right.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR][0]
			check(lc.v > 0.8 and rc.v < 0.2, "%s: the left wing white, the right black" % t)
			check(left.mesh.get_surface_count() == 2 and w.find_children("*", "Light3D", true, false).is_empty(), "%s: a body and a rune glow, no lights" % t)
			meshes[left.mesh] = true
		# Gap-free: one sheet per panel sharing its seams on the bones, a shallow scalloped
		# trailing edge (no notches), and a harness where the wings leave the back.
		check(w.find_child("Harness", true, false) != null, "%s: a harness joins the wings to the back" % t)
		var player := w.get_node_or_null("AnimationPlayer") as AnimationPlayer
		check(player != null and player.has_animation("Flap") and player.has_animation("Idle") and player.has_animation("Fold"), "%s: the wing clips" % t)
		w.free()
	check(meshes.size() == 4, "every tier its own wing")
	check(GunslingerWingArt.SCALLOP <= 0.12, "the membrane's trailing edge only scallops, never notches")
	# Every panel meets its neighbour on the bone: the far edge of one is the near edge of the next.
	var tips: Array = GunslingerWingArt._tips("star100")
	var seam_ok := true
	for i in tips.size() - 1:
		for u in [0.25, 0.5, 1.0]:
			var a := GunslingerWingArt._panel(tips[i], tips[i + 1], true, true, u, 1.0)
			var b := GunslingerWingArt._panel(tips[i + 1], tips[(i + 2) % tips.size()], true, true, u, 0.0)
			seam_ok = seam_ok and a.distance_to(b) < 0.001
	check(seam_ok, "the membrane panels share their seams (no gaps between them)")


func _ai_tables() -> void:
	check(GuildWarCommander.role_of(GS, true) == GuildWarCommander.ROLE_RANGED, "the guild war holds it in the second line")
	check(WorldGear.gem_plan("gunslinger").main == "sapphire", "AI players socket sapphires in it")
	check(MazeWar.CLASS_KEEN.has("gunslinger"), "the maze war knows its keenness")
	check(GuildScreen.CLASS_ORDER.has(GS), "the guild screen lists it")
	check(StarGearData.palette(200, "gunslinger") != StarGearData.palette(200, "warrior"), "its star accent")
	check(ClassData.ai_buff_kit(GS, 100, "x").size() >= 1, "an AI brings its draw buff")


func _server_lists() -> void:
	for path in ["res://hosting/accounts/server/accounts.js", "res://hosting/worker/dungeon.mjs", "res://hosting/worker/online/room.mjs", "res://tools/web/accounts.js"]:
		var text := FileAccess.get_file_as_string(path)
		check(text.contains("gunslinger"), "%s allows the gunslinger" % path.get_file())
	check(FileAccess.get_file_as_string("res://hosting/accounts/server/accounts.js").contains("gunslinger: 'pistol'"), "the account server knows its Dragon God pistols")


# ---------------------------------------------------------------------------
# The caster stat path
# ---------------------------------------------------------------------------

func _caster_stats() -> void:
	check(HeroStats.magic_class(GS), "a magic class (INT)")
	check(HeroStats.offence_key({"atk": 100}, "atk", true) == "matk" and not HeroStats.gem_works("atk", true) and HeroStats.gem_works("matk", true), "atk lines become magic attack, rubies do nothing, sapphires work")
	_profile(60, 3, 0)
	var pistol := {"kind": "equip", "slot": "weapon", "base": "pistol", "level": 60, "class": "gunslinger", "stats": {"atk": 500}, "gems": [], "sockets": 0, "plus": 0}
	# Its level's stat points spent the way a player would, the pistol's need first (StatBuild.need).
	Game.profile.attrs = StatBuild.ai_attrs(StatBuild.points_for(int(Game.profile.level), int(Game.paragon().level)), GS, 3, {"weapon": pistol}, "บุก")
	var bare := HeroStats.compute(Game.profile)
	Game.profile.equip["weapon"] = pistol
	var armed := HeroStats.compute(Game.profile)
	check(float(armed.atk) > float(bare.atk) + 400.0, "a pistol's attack line arms its magic attack (%d -> %d)" % [int(bare.atk), int(armed.atk)])
	Game.profile.equip.weapon.stats = {"atk": 500, "matk": 300}
	var both := HeroStats.compute(Game.profile)
	check(float(both.atk) < float(armed.atk), "with a matk line only the matk counts (%d)" % int(both.atk))


# ---------------------------------------------------------------------------
# The Rune Chamber
# ---------------------------------------------------------------------------

func _field() -> Node3D:
	var field := Node3D.new()
	add_child(field)
	return field


func _hero(field: Node3D) -> Hero:
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.global_position = Vector3.ZERO
	return hero


func _mob(field: Node3D, hero: Hero, at: Vector3) -> Dummy:
	var mob := Dummy.new()
	mob.setup(&"dawn_stag", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.set_process(false)
	mob.hp = 1000000000
	mob.max_hp = mob.hp
	return mob


func _chamber() -> void:
	_profile(100, 4, 200)
	var field := _field()
	var hero := _hero(field)
	await _frames()
	check(RuneChamber.is_gunslinger(hero) and RuneChamber.count(hero) == 0, "an empty chamber at first")
	for i in 4:
		RuneChamber.on_basic(hero)
	check(RuneChamber.count(hero) == 4, "four basic shots, four rune rounds")
	for i in 5:
		RuneChamber.on_basic(hero)
	check(RuneChamber.count(hero) == RuneChamber.MAX, "the chamber holds six at most")
	# A rune skill spends every round for its power.
	var shot := ClassData.find_skill(GS, "rune_shot")
	var primed := RuneChamber.prime(hero, shot)
	check(int(primed.rune_spent) == 6 and is_equal_approx(float(primed.mult), float(shot.mult) * (1.0 + 0.08 * 6.0)) and RuneChamber.count(hero) == 0, "กระสุนมนตรา spends six rounds: x%.2f" % (float(primed.mult) / float(shot.mult)))
	check(RuneChamber.prime(hero, shot).rune_spent == 0, "an empty chamber adds nothing")
	# Ricochets: each round one more bounce.
	RuneChamber.load_rounds(hero, 3)
	var ric := ClassData.find_skill(GS, "ricochet_shot")
	check(int(RuneChamber.prime(hero, ric).hits) == int(ric.hits) + 3, "three rounds, three more ricochets")
	RuneChamber.load_rounds(hero, 4)
	var kata := ClassData.find_skill(GS, "gun_kata")
	check(int(RuneChamber.prime(hero, kata).hits) == int(kata.hits) + 2, "the kata: a shot more per two rounds")
	# The draw fills it; any other class or skill is untouched.
	RuneChamber.prime(hero, ClassData.find_skill(GS, "quick_draw"))
	check(RuneChamber.count(hero) == 6, "ชักปืนไว fills the chamber")
	var plain := ClassData.find_skill(&"mage", "fire_bolt")
	check(RuneChamber.prime(hero, plain) == plain, "a skill without runes comes back as it was")
	# The hold.
	hero.set_meta(RuneChamber.META, [5, Time.get_ticks_msec() - int(RuneChamber.HOLD * 1000.0) - 50])
	check(RuneChamber.count(hero) == 0, "a chamber left %.0f s empties" % RuneChamber.HOLD)
	# The execute.
	var mob := _mob(field, hero, Vector3(4, 0, 0))
	var exe: Dictionary = ClassData.find_skill(GS, "bullet_time_execution").fx
	check(is_equal_approx(RuneChamber.hit_mult(hero, mob, exe), 1.0), "no execute on a healthy foe")
	mob.hp = int(mob.max_hp * 0.2)
	check(is_equal_approx(RuneChamber.hit_mult(hero, mob, exe), 1.8), "the execute on a foe under 35%")
	mob.hp = mob.max_hp
	# นัดเปิดฉาก: +10% on a foe above 80%.
	check(is_equal_approx(ClassRoles.outgoing(hero, mob), 1.1), "the opening shot on a fresh foe (%.2f)" % ClassRoles.outgoing(hero, mob))
	mob.hp = int(mob.max_hp * 0.5)
	check(is_equal_approx(ClassRoles.outgoing(hero, mob), 1.0), "but not on a hurt one")
	# The eternal chamber: full and never spent; the twin shot.
	var buff: Dictionary = AscendSkillData.pool(GS)[1].fx.buff
	hero.receive_buff(buff, Color.WHITE, "", false, "eternal_chamber")
	check(RuneChamber.eternal(hero) and RuneChamber.count(hero) == 6, "the eternal chamber counts six")
	RuneChamber.prime(hero, shot)
	check(RuneChamber.count(hero) == 6, "and keeps them through a cast")
	check(is_equal_approx(RuneChamber.basic_mult(hero), 1.0 + float(buff.twin_shot)), "basic shots fire a twin round (x%.2f)" % RuneChamber.basic_mult(hero))
	hero._buffs.clear()
	# The full ★ set loads two rounds a shot.
	for slot in ["weapon", "armor", "helm", "boots"]:
		Game.profile.equip[slot] = StarProgression.item(GS, 200, slot, RandomNumberGenerator.new())
	hero.set_meta(RuneChamber.META, [0, Time.get_ticks_msec()])
	RuneChamber.on_basic(hero)
	check(RuneChamber.count(hero) == 2, "the full star set loads two a shot")
	Game.profile.equip = {}
	# A real basic attack loads a round and lands.
	hero.set_meta(RuneChamber.META, [0, Time.get_ticks_msec()])
	hero.refresh_stats()
	mob.hp = mob.max_hp
	mob.taken = 0
	hero.target = mob
	hero._basic_attack()
	await get_tree().create_timer(0.7).timeout
	check(RuneChamber.count(hero) == 1 and mob.taken > 0, "a basic shot loads a round and hits (%d)" % mob.taken)
	field.queue_free()
	await _frames(3)


func _pips_and_pistols() -> void:
	var holder := Node3D.new()
	add_child(holder)
	var other := HeroVisual.new()
	holder.add_child(other)
	other.setup(&"mage", "", true, {}, {"gender": 0, "body": 0})
	check(not is_instance_valid(other.rune_pips), "another class has no rune pips")
	for gender in 2:
		for body in ChibiBodies.count(gender):
			var v := HeroVisual.new()
			holder.add_child(v)
			v.setup(GS, "", true, {"weapon": ItemData.generate(95, GS, RandomNumberGenerator.new(), 2, "weapon")}, {"gender": gender, "body": body})
			var held := v._skeleton.find_children("Held_pistol_*", "BoneAttachment3D", false, false)
			check(held.size() == 2 and (held[0] as BoneAttachment3D).bone_name != (held[1] as BoneAttachment3D).bone_name, "body %d/%d holds a pistol in each hand" % [gender, body])
			check(ResourceLoader.exists(WeaponPoses.DIRECTORY + WeaponPoses.rig_name_of(ChibiBodies.path({"gender": gender, "body": body})) + "_gunslinger.res"), "body %d/%d has its baked pistol poses" % [gender, body])
			check(is_instance_valid(v.rune_pips) and v.rune_pips.multimesh.instance_count == RuneChamber.MAX, "body %d/%d: the chamber's six pips over its head" % [gender, body])
			v.free()
	var a := HeroVisual.new()
	holder.add_child(a)
	a.setup(GS, "", true, {}, {"gender": 0, "body": 0})
	a.rune_pips.set_rounds(4)
	check(a.rune_pips.rounds == 4 and a.rune_pips.multimesh.use_colors and a.rune_pips.multimesh.instance_count == 6, "four lit pips, two dark")
	check(a.rune_pips.find_children("*", "", true, false).is_empty() and a.rune_pips.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "one node, no shadow")
	a.set_far(true)
	await _frames(2)
	check(not a.rune_pips.visible, "hidden far from the camera")
	holder.queue_free()
	await _frames(2)


# ---------------------------------------------------------------------------
# Every skill, cast for real
# ---------------------------------------------------------------------------

func _hero_casts() -> void:
	_profile()
	# Wings (a cape) for the aerial waltz.
	Game.profile.equip["wings"] = ItemData.wings(RandomNumberGenerator.new(), "gunslinger", 3)
	var field := _field()
	var hero := _hero(field)
	var mob := _mob(field, hero, Vector3(3, 0, 0))
	var pack: Array[Dummy] = [mob]
	for k in 3:
		pack.append(_mob(field, hero, Vector3(3.5 + k * 1.0, 0, 1.2 - k * 0.8)))
	await _frames()
	hero.refresh_stats()
	Engine.time_scale = 3.0
	for skill in ClassData.pool(GS):
		var id := String(skill.id)
		if AscendSkillData.is_ult(skill):
			continue
		hero.cooldowns.clear()
		hero._cast_until = 0
		hero._buffs.clear()
		hero.target = mob
		Game.profile.mp = 100000000
		for m in pack:
			m.taken = 0
			m.hp = m.max_hp
		RuneChamber.load_rounds(hero, 6)
		hero._cast(skill)
		var end := Time.get_ticks_msec() + 3500
		while Time.get_ticks_msec() < end:
			await _frames(1)
			if String(skill.shape) != "self" and mob.taken > 0 and Time.get_ticks_msec() > end - 2000:
				break
		var dealt := 0
		for m in pack:
			dealt += m.taken
		if String(skill.shape) == "self":
			check(BuffBook.contains(hero._buffs, id, false) or hero._buffs.any(func(b): return String(b.get("skill_id", b.get("id", ""))) == id), "%s: the hero's cast puts up its buff" % id)
			if skill.fx.has("load"):
				check(RuneChamber.count(hero) == RuneChamber.MAX, "%s: the chamber is full" % id)
		else:
			check(dealt > 0, "%s: the hero's cast hits (%d)" % [id, dealt])
			if skill.get("fx", {}).has("rune"):
				check(RuneChamber.count(hero) == 0 or RuneChamber.eternal(hero), "%s: the cast spent the chamber" % id)
	Engine.time_scale = 1.0
	field.queue_free()
	await _frames(3)


func _ult_hero() -> void:
	_profile()
	var field := _field()
	var hero := _hero(field)
	var lone := _mob(field, hero, Vector3(6, 0, 0))
	await _frames()
	hero.refresh_stats()
	var skill := ClassData.find_skill(GS, "chrono_six_judgment")
	check(is_equal_approx(Ult.SHOT * float(Ult.SHOTS) + Ult.FINALE, 1.0), "six rounds and the shattering add to the whole multiplier")
	check(is_equal_approx(AscendUlt.lead(skill), Ult.FINALE_AT + 0.2), "the cast stays locked while the rounds fly")
	hero.target = lone
	RuneChamber.load_rounds(hero, 6)
	hero._cast(skill)
	var seq := hero.get_node_or_null("StarCast_chrono_six_judgment") as StarSkillSequence
	check(seq != null and RuneChamber.count(hero) == 0, "a real cast starts its sequence and spends the chamber")
	if seq == null:
		field.queue_free()
		return
	seq.set_process(false)
	var node: Node = null
	var t := 0.0
	while t < float(skill.hit_delay) + 0.2 and node == null:
		seq._process(STEP)
		t += STEP
		node = field.get_node_or_null("AscendUlt_chrono_six_judgment")
	check(node != null, "the release hands the cast to its script")
	if node:
		node.set_process(false)
		check(node.marked == [lone.get_instance_id()], "a lone foe is the only mark")
		t = 0.0
		while t < 3.0 and is_instance_valid(node) and not bool(node.gone):
			node._process(STEP)
			t += STEP
		var share := float(node.dealt.get(lone.get_instance_id(), 0.0)) if is_instance_valid(node) else -1.0
		check(lone.taken > 0 and lone.hits == Ult.SHOTS + 1, "six rounds and the shattering strike the lone mark (%d hits)" % lone.hits)
		if is_instance_valid(node):
			check(absf(share - 1.0) < 0.0001, "a lone mark takes the whole multiplier (%.3f)" % share)
	# A pack: each mark takes a round, the ricochets and the shattering.
	lone.queue_free()
	await _frames(2)
	var pack: Array[Dummy] = []
	for k in 6:
		pack.append(_mob(field, hero, Vector3(5 + k * 0.8, 0, -2 + k * 0.8)))
	var far := _mob(field, hero, Vector3(30, 0, 0))
	var marks := Ult.pick_marks(hero, true, pack[0], pack[0].global_position)
	check(marks.size() == Ult.MARKS and not marks.has(far) and marks[0] == pack[0], "six marks in reach, the target first, none out of reach")
	var n2 := (Ult as Script).new() as Node3D
	field.add_child(n2)
	n2.set_process(false)
	n2.begin_hero(hero, skill, pack[0].global_position, pack[0])
	var t2 := 0.0
	while t2 < 3.0 and is_instance_valid(n2) and not bool(n2.gone):
		n2._process(STEP)
		t2 += STEP
	for m in pack:
		check(absf(float(n2.dealt.get(m.get_instance_id(), 0.0)) - (Ult.SHOT + Ult.RICOCHET * float(Ult.MARKS - 1) + Ult.FINALE)) < 0.0001, "a pack mark takes its round, the ricochets and the shattering (%.2f)" % float(n2.dealt.get(m.get_instance_id(), 0.0)))
	check(far.taken == 0, "the foe out of reach is untouched")
	field.queue_free()
	await _frames(3)


func _rival_casts() -> void:
	_profile()
	var p: Dictionary = Game.profile.duplicate(true)
	var info := {"member": {"class": "gunslinger", "name": "Gun AI", "level": 100}, "profile": p, "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}}
	var field := _field()
	var hero := _hero(field)
	hero.global_position = Vector3(8, 0, 0)
	var rival := Rival.new()
	rival.setup_rival(info, Vector3.ZERO, hero, "QA")
	field.add_child(rival)
	rival.global_position = Vector3.ZERO
	rival.set_physics_process(false)
	await _frames()
	rival.start_fight()
	hero.refresh_stats()
	hero.stats["dodge"] = 0.0
	check(is_instance_valid(rival._rv) and rival._rv.hero_visual and is_instance_valid(rival._rv.hero_visual.rune_pips), "the AI gunslinger shows its chamber")
	# The AI's basic shot loads a round, its rune skill spends them: the hero's rules.
	rival._basic_attack(hero)
	await get_tree().create_timer(0.8).timeout
	check(RuneChamber.count(rival) >= 1, "the AI's basic shot loads a round (%d)" % RuneChamber.count(rival))
	Engine.time_scale = 3.0
	for skill in ClassData.pool(GS):
		var id := String(skill.id)
		Game.profile.hp = 100000000
		rival.mp = 999999.0
		rival._cast_until = 0
		rival.cooldowns.clear()
		var hp := int(Game.profile.hp)
		# Within reach of a burst round the shooter, else at range.
		hero.global_position = Vector3(2.5, 0, 0) if String(skill.shape) == "burst" else Vector3(8, 0, 0)
		RuneChamber.load_rounds(rival, 6)
		rival._cast(skill, hero)
		await get_tree().create_timer(float(skill.hit_delay) * 1.0 + 2.6).timeout
		if String(skill.shape) == "self":
			check(rival._buff_art.buffs.any(func(b): return String(b.get("skill_id", b.get("id", ""))) == id) or rival._buff_until > 0.0, "%s: the AI's cast puts up its buff" % id)
		else:
			check(int(Game.profile.hp) < hp, "%s: the AI's cast hurts the hero (%d -> %d)" % [id, hp, int(Game.profile.hp)])
			if skill.get("fx", {}).has("rune") and not AscendSkillData.is_ult(skill):
				check(RuneChamber.count(rival) == 0, "%s: the AI's cast spent its chamber" % id)
	Engine.time_scale = 1.0
	# The ultimate's script plays an AI's cast on its own targets.
	var ult := ClassData.find_skill(GS, "chrono_six_judgment")
	check(AscendUlt.rival_cast(rival, ult, hero.global_position, hero), "the AI's ultimate plays its script")
	var node := field.get_node_or_null("AscendUlt_chrono_six_judgment")
	check(node != null and not node.by_hero and is_equal_approx(node.total_mult, Kit.rival_total(rival, ult)), "the AI's node, its own multiplier")
	if node:
		node.set_process(false)
		var t := 0.0
		while t < 3.0 and is_instance_valid(node) and not bool(node.gone):
			node._process(STEP)
			t += STEP
		if is_instance_valid(node):
			check(absf(float(node.dealt.get(hero.get_instance_id(), 0.0)) - 1.0) < 0.0001, "the hero as its lone mark takes the whole multiplier")
	field.queue_free()
	await _frames(3)


# ---------------------------------------------------------------------------
# AI world players
# ---------------------------------------------------------------------------

func _world_players() -> void:
	var gunners := WorldPlayers.ROSTER.filter(func(e): return e["class"] == GS)
	check(gunners.size() >= 2, "AI world players of the class (%d)" % gunners.size())
	check(gunners.all(func(e): return float(e.get("join", 0)) * WorldPlayers.DAY + WorldPlayers.START_UNIX >= WorldPlayers.GUNSLINGER_UNIX - WorldPlayers.DAY), "they made their gunslingers when the class came out")
	var found := false
	for i in WorldPlayers.size():
		var e := WorldPlayers.entry(i)
		if e["class"] == GS:
			found = true
			var plan := WorldGear.gem_plan(String(e["class"]))
			check(plan.main == "sapphire", "%s builds on sapphires" % e.name)
			break
	check(found, "the world has gunslingers")
	var member := {"class": "gunslinger", "level": 100, "adv": 4}
	var kit := ClassData.ai_buff_kit(GS, 100, "Gun AI")
	check(kit.has("quick_draw"), "an AI brings its draw buff (%s)" % [kit])
	check(ClassData.kit(GS, int(member.level), 5).filter(func(s): return not s.has("star")).size() == 8, "an AI fights with the eight lines")
