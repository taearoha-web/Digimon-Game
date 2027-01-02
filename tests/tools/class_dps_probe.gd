extends Node
## Real-combat damage per second of every class at the end of the game: a Lv.100,
## ★200 hero, every job advancement, the boost tool's best +10 gear, a standard
## build (two thirds of the stat points in the main stat, the rest in VIT; star
## points as balance_probe spends them) and every skill and passive at rank 5, fighting
## on auto. The zone's camps are emptied and the hero fights a training ground of the
## zone's first monster: one (boss-like single target), then a pack of six, each kept
## alive for a fixed stretch of game time, so every class meets the same targets.
## Counts the health it takes off them (summons included), so attack speed, crits,
## skills, cooldowns, area reach and the auto-caster all show. Each dummy keeps its
## monster's DEF but gets a pool of POOL HP (refilled every physics frame), so every
## point of every blow counts in full: no hit is cut at the monster's own HP
## (DPS_OWN_HP=1 in the environment restores the old capped dummy, for comparison).
## The lone dummy is pinned to its spot like a training post (no knock-back, no walking
## home); the pack of six moves as monsters do.
##   godot --headless --path . res://tests/tools/class_dps_probe.tscn -- [SECONDS] [ZONE] [class,class...] [LEVEL] [PET] [STARS]
## LEVEL below 100 builds that level's hero instead: no stars, rare +5 gear of the
## level (as balance_probe dresses it) and the skills unlocked by then. It needs a ZONE
## that level may enter (ZoneData.access_reason; e.g. swamp for Lv.60): a refused zone
## sends the hero to town, which has no camps.
## A class written as class:skill+skill runs with only those skills on its bar
## (class: alone = basic attacks only), to see what each skill adds.
## Prints single-target and pack DPS per class, each relative to its median.
## A fifth argument PET (fire / water / earth, PetData) brings that pet along: its
## damage counts with the hero's, to see what a pet adds ("" for none).
## A sixth argument STARS (Lv.100 only; default 200) sets the stars: from ★250 the
## hero wears its class's 250★ set (boost --gear set250); ★300 also takes the God step
## and the Dragon God weapon and wings; ★500 is the Ascension (adv 6): the ★500 set
## (Star500Gear, all seven pieces), the ★301+ special pool at 40 a stat, and a bar with
## every star skill plus the Ascension ultimate and buff (the last slot: best_bar's pick).
## DPS_PACK=8 in the environment makes the pack a camp of that many foes in the camp's own
## spacing (default: six in a ring), DPS_CHATUR=1 puts
## the whole Chatur set on a ★500 hero (its skill goes on the bar with the other star skills).
## All gear is at +15 (boost's MAX_PLUS). Global randf() and Game.rng are
## seeded per class (crits, rolls); cast locks still run on the wall clock, so a run
## is close to, not bit-for-bit, repeatable.
const Boost := preload("res://tools/boost_character.gd")
const TestHero := preload("res://tests/integration/test_hero.gd")
## The dummies' HP pool: deep enough that no single blow (or frame of blows) can reach it.
const POOL := 1000000000000000

var main: Node
var _last_hp := {}
var _dealt := 0.0
var _dummies: Array[Mob] = []
var _level := 100
var _pet := ""
var _stars := 200
var _pack := maxi(int(OS.get_environment("DPS_PACK")), 0)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var seconds := float(args[0]) if args.size() > 0 else 60.0
	var zone_id := StringName(args[1]) if args.size() > 1 else &"lotus_sanctum"
	var classes: Array = Array(args[2].split(",")) if args.size() > 2 and args[2] != "" else ClassData.IDS.map(func(c): return String(c))
	_level = int(args[3]) if args.size() > 3 else 100
	_pet = String(args[4]) if args.size() > 4 and PetData.exists(String(args[4])) else ""
	_stars = clampi(int(args[5]), 0, Game.PARAGON_MAX) if args.size() > 5 and String(args[5]).is_valid_int() else 200
	if _pack <= 0:
		_pack = 6
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	main.hud.visible = true
	# Real time: cast locks (Hero._cast_until) run on the wall clock, so a faster
	# time scale would throttle skills against basic attacks.
	Engine.time_scale = 1.0
	var rows := []
	for entry in classes:
		var parts := String(entry).split(":")
		var bar: Variant = Array(parts[1].split("+", false)) if parts.size() > 1 else null
		rows.append(await _measure(StringName(parts[0]), zone_id, seconds, bar))
	Engine.time_scale = 1.0
	var medians := {}
	for key in ["single", "pack"]:
		var values := rows.map(func(r): return float(r[key]))
		values.sort()
		var half := values.size() / 2
		medians[key] = float(values[half]) if values.size() % 2 == 1 else (float(values[half - 1]) + float(values[half])) * 0.5
	print("PROBE Lv.%d%s seconds %.0f zone %s pool %s" % [_level, " ★%d" % _stars if _level >= 100 else "", seconds, zone_id, "own HP (capped)" if OS.get_environment("DPS_OWN_HP") != "" else str(POOL)])
	for r in rows:
		print("DPS %-9s single %7.0f /s x%.2f | pack of %d %7.0f /s x%.2f | atk %d crit %.0f%% haste %.0f%% dodge %.0f%% hp %d def %d" % [r.cls,
			r.single, float(r.single) / maxf(medians.single, 1.0), _pack, r.pack, float(r.pack) / maxf(medians.pack, 1.0),
			r.atk, r.crit * 100.0, r.haste * 100.0, r.dodge * 100.0, r.hp, r.def])
		print("BAR %-9s %s" % [r.cls, r.bar])
	get_tree().quit()


## Counts what the dummies lost since the last frame and heals them back to full.
func _physics_process(_delta: float) -> void:
	for mob in _dummies:
		if not is_instance_valid(mob):
			continue
		var id := mob.get_instance_id()
		if _last_hp.has(id) and mob.hp < int(_last_hp[id]):
			_dealt += float(int(_last_hp[id]) - mob.hp)
		if not mob.is_dead():
			mob.hp = mob.max_hp
			# The lone dummy is a training post: it stays on its spot (a kick or knock-back
			# never sends it out of reach, which left the Muay Thai single fight at a third of
			# its DPS in about half the runs) and never walks home to reset (duel_probe's
			# dummy). The pack moves as monsters do.
			if _dummies.size() == 1:
				var spot: Vector3 = mob.get_meta("post", mob.global_position)
				mob.global_position = spot
				mob.home = spot
				mob._returning = false
		_last_hp[id] = mob.hp


## Fills the training ground up to [param count] dummies around the camp centre;
## anything else that walks in (the zone's boss, a wanderer) is removed, so area
## skills only ever see the dummies.
func _fill(zone: Node, hero: Hero, camp: Dictionary, count: int) -> void:
	_dummies = _dummies.filter(func(m): return is_instance_valid(m) and not m.is_dead())
	for node in get_tree().get_nodes_in_group("mobs"):
		if not _dummies.has(node) and not node.is_queued_for_deletion():
			node.remove_from_group("mobs")
			node.queue_free()
	var center := Vector3(camp.pos.x, 0, camp.pos.y)
	var level := int((int(camp.levels[0]) + int(camp.levels[1])) / 2)
	while _dummies.size() < count:
		var angle := TAU * _dummies.size() / float(count)
		var out := 2.2
		if OS.get_environment("DPS_PACK") != "":
			angle = _dummies.size() * 2.4
			out = sqrt((_dummies.size() + 0.5) / float(count)) * (float(camp.radius) - 1.5)
		var spot := center + (Vector3.ZERO if count == 1 else Vector3(cos(angle), 0, sin(angle)) * out)
		var mob := Mob.new()
		mob.setup(StringName(camp.monsters[0]), level, spot, hero)
		mob.position = spot + Vector3(0, 0.3, 0)
		mob.set_meta("post", mob.position)
		zone.add_child(mob)
		# The monster's own DEF, a bottomless pool (see POOL). DPS_OWN_HP=1 in the
		# environment keeps the monster's own HP instead (the old, capped measurement).
		if OS.get_environment("DPS_OWN_HP") == "":
			mob.max_hp = POOL
			mob.hp = POOL
		_dummies.append(mob)


func _run(zone: Node, hero: Hero, camp: Dictionary, count: int, seconds: float) -> float:
	_fill(zone, hero, camp, count)
	await get_tree().create_timer(2.5).timeout
	# Each fight starts with every skill ready: a long one (90-120 s) spent in the first
	# would be missing from the second.
	hero.cooldowns.clear()
	_last_hp.clear()
	_dealt = 0.0
	var t := 0.0
	while t < seconds:
		await get_tree().create_timer(0.5).timeout
		t += 0.5
		_fill(zone, hero, camp, count)
		Game.profile.hp = hero.stats.max_hp
		Game.profile.mp = hero.stats.max_mp
	return _dealt / seconds


## The bar a player runs for the fight at hand: against one target ("single")
## the eight attacks with the most damage per second of cooldown that reach a lone
## enemy (blasts, fans, chains and bursts hit it once: the hero's auto casts a burst
## at a lone foe in reach),
## against a pack ("pack") the eight with the most over six enemies; plus the three
## self buffs with the most attack. Summons count in both.
static func best_bar(cls: StringName, mode := "pack") -> Array:
	var tier := Game.class_tier()
	var stars := int(Game.paragon().level)
	var attacks := []
	var buffs := []
	for skill in ClassData.kit(cls, int(Game.profile.level), tier):
		if int(skill.level) > int(Game.profile.level) or ClassData.skill_tier(skill) > tier or int(skill.get("star", 0)) > stars:
			continue
		var fx: Dictionary = skill.get("fx", {})
		var shape := String(skill.shape)
		if float(skill.mult) > 0.0:
			var targets := 1.0
			if mode != "single":
				match shape:
					"burst", "blast": targets = 6.0
					"fan": targets = minf(float(skill.get("hits", 1)), 6.0)
					"chain":
						targets = 0.0
						for i in mini(int(skill.get("hits", 1)), 6):
							targets += pow(0.85, i)
					"summon": targets = 2.0
					_: targets = 3.0 if skill.has("pierce") or skill.has("line") or skill.has("beam") else 1.0
			# (A held beam's number takes its whole time: ParasolBeam.)
			attacks.append([float(skill.mult) * targets / maxf(maxf(float(skill.cd), float((skill.get("beam", {}) as Dictionary).get("secs", 0.0))), 1.0), ClassData.rank_id(skill)])
		elif fx.has("buff") and float(fx.buff.get("atk", 0.0)) > 0.0:
			buffs.append([float(fx.buff.atk), ClassData.rank_id(skill)])
	attacks.sort_custom(func(a, b): return a[0] > b[0])
	buffs.sort_custom(func(a, b): return a[0] > b[0])
	return ClassData.bar_of(cls, attacks.slice(0, ClassData.SLOTS).map(func(e): return e[1]) + buffs.map(func(e): return e[1]))


## The Ascended bar: every star skill the hero has (the five star skills, the Ascension
## ultimate and buff), the slots left filled in best_bar's order.
static func ascended_bar(cls: StringName, mode := "pack") -> Array:
	var tier := Game.class_tier()
	var stars := int(Game.paragon().level)
	var bar := []
	for skill in ClassData.kit(cls, int(Game.profile.level), tier):
		# (The Chatur skill only with the whole set on: it cannot be cast without.)
		if ChaturSkillData.is_chatur(skill) and not ChaturSkillData.wears_full(Game.profile):
			continue
		if skill.has("star") and int(skill.star) <= stars and ClassData.skill_tier(skill) <= tier:
			bar.append(ClassData.rank_id(skill))
	for id in best_bar(cls, mode):
		if String(id) != "" and not bar.has(id):
			bar.append(id)
	return ClassData.bar_of(cls, bar)


func _bar_for(cls: StringName, mode: String) -> Array:
	return ascended_bar(cls, mode) if Game.is_ascended() else best_bar(cls, mode)


## Stars past ★200 (STARS): the gear and the Ascension of that stage (the star points go
## to the star tree in build()).
static func _star_build(cls: StringName, stars: int) -> void:
	var p := Game.profile
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(cls) + "-dps")
	if stars >= Star500Gear.STARS:
		p.adv = JobData.ASCEND_ADV
		for slot in Star500Gear.SLOTS:
			var piece := Star500Gear.item(String(cls), slot)
			piece.plus = ItemData.MAX_PLUS
			p.equip[slot] = piece
		if OS.get_environment("DPS_CHATUR") != "":
			for slot in ChaturGear.SLOTS:
				var part: Dictionary = ChaturGear.item(String(cls), slot)
				part.plus = ItemData.MAX_PLUS if EnhanceFx.can_enhance(part) else 0
				p.equip[slot] = part
	elif stars >= JobData.GOD_STARS:
		var weapon := DragonGearData.weapon(cls, rng)
		weapon.plus = ItemData.MAX_PLUS
		p.equip["weapon"] = weapon
		var wings := DragonGearData.wings(cls, rng)
		wings.plus = ItemData.MAX_PLUS
		p.equip["wings"] = wings


## The probe's build of [param cls] at [param level] (and [param stars] at Lv.100) in
## Game.profile, as the header says: gear, stat and star points, every skill at rank 5.
## Static, so other tools (duel_probe's dummy mode) build the very same heroes.
static func build(cls: StringName, level := 100, stars := 200, pet := "") -> Dictionary:
	Game.new_profile(cls, "DPS", FaceKit.default_look())
	if level >= 100:
		var bundle := {"slots": {"1": Game.profile.duplicate(true)}, "selectedSlot": 1}
		var result := Boost.boost_bundle(bundle, "DPS", String(cls), false, ItemData.MAX_PLUS, stars, "", MountData.MAX_LEVEL, "set250" if stars >= SetGearData.STARS else "divine")
		assert(not result.has("error"), str(result))
		Game.profile = bundle.slots["1"]
		_star_build(cls, stars)
	else:
		var rng := RandomNumberGenerator.new()
		rng.seed = 4242
		Game.profile.level = level
		Game.profile.adv = JobData.adv_for_level(level)
		Game.profile.points = Game.STAT_POINTS_PER_LEVEL * (level - 1)
		Game.profile.equip = {}
		for slot in ItemData.SLOTS:
			var item := ItemData.generate(level, cls, rng, 2, slot)
			item.plus = 5
			Game.profile.equip[slot] = item
	var p := Game.profile
	# Every stat point of its level spent like an attacking player's (StatBuild.ai_attrs
	# "บุก"): the worn gear's needs first, then mostly the main stat.
	p.attrs = StatBuild.ai_attrs(Game.STAT_POINTS_PER_LEVEL * (int(p.level) - 1), cls, int(p.adv), p.equip, "บุก")
	# The skill books read (SkillBook), or every line would fight with its first stage.
	TestHero.ready_skills(p)
	p.points = 0
	# Every star point down the attacking style's tree (StarTree.auto "บุก").
	var para := Game.paragon()
	para.tree = StarTree.auto(int(para.level), "บุก")
	para.erase("alloc")
	para.erase("special")
	for skill in ClassData.pool(cls) + ClassData.passives(cls):
		if int(skill.level) <= int(p.level):
			p.skills[ClassData.rank_id(skill)] = SkillRank.MAX
	p.party = []
	p["pet"] = pet
	return p


func _measure(cls: StringName, zone_id: StringName, seconds: float, only: Variant = null) -> Dictionary:
	var p := build(cls, _level, _stars, _pet)
	var fixed: Array = []
	if only is Array:
		fixed = ClassData.bar_of(cls, only)
	p.loadout = fixed if only is Array else _bar_for(cls, "single")
	seed(hash(String(cls) + "-dps"))
	Game.rng.seed = hash(String(cls) + "-dps")
	await main.go(zone_id, true)
	await get_tree().create_timer(0.5).timeout
	var zone: Node = main.zone
	var hero: Hero = zone.hero
	# Empty every camp and stop its respawns: only the dummies stand in the field.
	for camp in zone._camps:
		camp.count = 0
		for mob in camp.mobs:
			if is_instance_valid(mob):
				mob.queue_free()
		camp.mobs = []
	_dummies.clear()
	var ground: Dictionary = zone._camps[0]
	hero.global_position = Vector3(ground.pos.x, 0.2, ground.pos.y - 3.0)
	hero._invulnerable_until = Time.get_ticks_msec() + int(seconds * 2000.0) + 60000
	hero.set_auto(true)
	var stats := HeroStats.compute(Game.profile)
	var single: float = await _run(zone, hero, ground, 1, seconds)
	var single_bar := ",".join(Game.profile.loadout)
	Game.profile.loadout = fixed if only is Array else _bar_for(cls, "pack")
	var pack: float = await _run(zone, hero, ground, _pack, seconds)
	return {"cls": String(cls), "bar": single_bar + " / " + ",".join(Game.profile.loadout), "single": single, "pack": pack, "atk": int(stats.atk), "crit": float(stats.crit), "haste": float(stats.haste),
		"dodge": float(stats.dodge), "hp": int(stats.max_hp), "def": int(stats.def)}
