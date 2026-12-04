extends Node
## The account's Priest (Lnw_Atena) against its Muay Thai fighter (Six1Nine), as the
## inspect-account workflow read them on 29 Nov 2026 (level, stars and their points, job
## advancement 6 = Ascension, stat points, every worn piece with its +, gems, wings, mount).
## What the log does not show is assumed: every active skill at ★5 (SkillRank.MAX), the
## ★301-★500 special pool at 40 in each stat, no pet; the three passives' ranks and the
## Dragon God weapon's / cape's random rolls (DragonGearData) are fitted (FIT) so the
## sheet lands closest to the log's atk / hp / def (HP still ~7.6% above the log for both).
##   $G --headless --audio-driver Dummy --path . res://tests/tools/duel_probe.tscn -- MODE ...
## MODE:
##   sheet                    both sheets against the log
##   skills                   both kits (shape, mult, cd, fx) as the hero has them
##   duel HERO SEEDS [LIMIT] [RIVAL]  HERO = priest | six (or probe_<class>): that one is the Hero on auto (the bar
##                            class_dps_probe.best_bar picks, see _bar), the other a faithful Rival
##                            (Game.alt_war_fighter's info), in the ranked arena (zone pvp,
##                            Rival.war_scale = GuildWarData.damage_scale), LIMIT s (90)
##   dummy WHO SECONDS [SKILL,SKILL..]  that build on auto against one training dummy
##                            (class_dps_probe's lotus_sprite, pinned, with a 2e9 HP pool so
##                            no blow is cut at the dummy's own 312k HP), each skill alone
##                            on the bar after a basic-attacks-only run: damage, heal (hero
##                            held at 31% HP), casts per skill
##   bardps WHO SECONDS       the whole best single-target bar on that dummy, deep pool and
##                            the dummy's own HP (class_dps_probe's setting)
##   sheet refit              searches the weapon / cape seed and passive ranks again (FIT)
## WHO = priest | six, or probe_<class> for class_dps_probe's ★500 build of that class (dummy
## and bardps; SKILL list "stars" = every striking star skill and the ★500 ultimate).
## PROBE_BAR=a,b,c overrides the hero's bar in duel / bardps.
const ClassDps := preload("res://tests/tools/class_dps_probe.gd")

## The log's numbers (INSPECT lines).
const LOG := {
	"priest": {"atk": 113030, "hp": 192798, "def": 48980, "power": 3695587},
	"six": {"atk": 100010, "hp": 204843, "def": 59387, "power": 3944780},
}

var main: Node


static func _piece(item: Dictionary, plus: int, gems: Array) -> Dictionary:
	item["plus"] = plus
	item["gems"] = gems.duplicate()
	item["sockets"] = maxi(int(item.get("sockets", 0)), gems.size())
	return item


## Lnw_Atena, slot 4: priest Lv.100 ★500 adv 6, INT 639 VIT 652 DEX 159 STR 4.
static func priest_profile(seed_w: int) -> Dictionary:
	Game.new_profile(&"priest", "Lnw_Atena")
	var p: Dictionary = Game.profile
	p.level = 100
	p.adv = 6
	p.points = 0
	# ★500's points (not in the log) on the star tree and skill path the class's role
	# would pick (StarTree.auto_all by StatBuild.style_for_class).
	p["paragon"] = {"level": 500, "exp": 0, "points": 0, "spent": 0}.merged(StarTree.auto_all(500, StatBuild.style_for_class(p["class"]), p["class"]))
	p["attrs"] = {"str": 4, "int": 639, "dex": 159, "vit": 652}
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_w
	var e := {}
	e["weapon"] = _piece(DragonGearData.weapon(&"priest", rng), 15, ["ruby_3", "ruby_3", "ruby_2"])
	e["armor"] = _piece(SetGearData.item("priest", "armor"), 15, ["sapphire_3", "sapphire_3", "amethyst_3"])
	e["helm"] = _piece(SetGearData.item("priest", "helm"), 15, ["sapphire_4", "sapphire_4", "sapphire_4"])
	e["boots"] = _piece(Star500Gear.item("priest", "boots"), 15, ["sapphire_4", "sapphire_3", "sapphire_3"])
	e["ring"] = _piece(SetGearData.item("priest", "ring"), 0, ["sapphire_4", "sapphire_4", "sapphire_4"])
	e["amulet"] = _piece(SetGearData.item("priest", "amulet"), 0, ["sapphire_4", "sapphire_4", "sapphire_3"])
	e["wings"] = _piece(LegendWings.item(LegendWings.FROM_WEEK, WorldPlayers.ALPHA), 15, ["ruby_4", "ruby_4", "ruby_4", "onyx_3"])
	p["equip"] = e
	p["mounts"] = {"griffin": 1}
	p["mount"] = "griffin"
	_ranks(p, &"priest")
	# Physical and magic attack apart: the save's socketed rubies are sapphires once it
	# loads (Game.migrate_gem_split), so the sheet fights with those.
	ItemData.magic_rubies_to_sapphires(p)
	return p


## Six1Nine, slot 1: muaythai Lv.100 ★500 adv 6, STR 560 VIT 624 DEX 162 INT 3.
static func six_profile(seed_w: int) -> Dictionary:
	Game.new_profile(&"muaythai", "Six1Nine")
	var p: Dictionary = Game.profile
	p.level = 100
	p.adv = 6
	p.points = 0
	# ★500's points (not in the log) on the star tree and skill path the class's role
	# would pick (StarTree.auto_all by StatBuild.style_for_class).
	p["paragon"] = {"level": 500, "exp": 0, "points": 0, "spent": 0}.merged(StarTree.auto_all(500, StatBuild.style_for_class(p["class"]), p["class"]))
	p["attrs"] = {"str": 560, "int": 3, "dex": 162, "vit": 624}
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_w
	var e := {}
	var r4 := ["ruby_4", "ruby_4", "ruby_4", "ruby_4"]
	e["weapon"] = _piece(DragonGearData.weapon(&"muaythai", rng), 15, r4)
	for s in ["armor", "helm", "boots"]:
		e[s] = _piece(Star500Gear.item("muaythai", s), 15, r4)
	for s in ["ring", "amulet"]:
		e[s] = _piece(SetGearData.item("muaythai", s), 0, ["amethyst_4", "amethyst_4", "amethyst_4"])
	e["wings"] = _piece(DragonGearData.wings(&"muaythai", rng), 14, ["ruby_4", "ruby_4", "ruby_4"])
	p["equip"] = e
	p["mounts"] = {"fire_drake": 1}
	p["mount"] = "fire_drake"
	_ranks(p, &"muaythai")
	return p


## Passive ranks (the log shows none): picked with the weapon seed to fit the sheet.
static var passive_pick := {}


static func _ranks(p: Dictionary, cls: StringName) -> void:
	var ranks := {}
	for skill in ClassData.pool(cls):
		ranks[ClassData.rank_id(skill)] = SkillRank.MAX
	var picks: Array = passive_pick.get(String(cls), [5, 5, 5])
	var i := 0
	for passive in ClassData.passives(cls):
		ranks[String(passive.id)] = int(picks[i]) if i < picks.size() else SkillRank.MAX
		i += 1
	p["skills"] = ranks
	p["pet"] = ""
	p["party"] = []


static func _miss(st: Dictionary, want: Dictionary) -> float:
	return absf(float(st.atk) / float(want.atk) - 1.0) + absf(float(st.max_hp) / float(want.hp) - 1.0) + absf(float(st.def) / float(want.def) - 1.0)


## The seed whose rolls land closest to the log (searched once, then cached here).
static var _best := {}


## The fit the sheet mode found (29 Nov 2026 log): weapon seed and passive ranks.
const FIT := {"priest": [76, [1, 4, 3]], "six": [49, [3, 1, 1]]}
static var refit := false


static func best_seed(who: String) -> int:
	if not refit and not _best.has(who):
		_best[who] = int(FIT[who][0])
		passive_pick["priest" if who == "priest" else "muaythai"] = FIT[who][1]
	if _best.has(who):
		return int(_best[who])
	var best := 0
	var best_miss := INF
	var cls := "priest" if who == "priest" else "muaythai"
	var best_pick: Array = [5, 5, 5]
	for a in range(1, 6):
		for b in range(1, 6):
			for c in range(1, 6):
				passive_pick[cls] = [a, b, c]
				for s in 120:
					var p := priest_profile(s) if who == "priest" else six_profile(s)
					var m := _miss(HeroStats.compute(p), LOG[who])
					if m < best_miss:
						best_miss = m
						best = s
						best_pick = [a, b, c]
	passive_pick[cls] = best_pick
	_best[who] = best
	return best


static func build(who: String) -> Dictionary:
	# probe_<class>: class_dps_probe's ★500 Ascended build of that class (STARS=500 there).
	if who.begins_with("probe_") and ClassData.IDS.has(StringName(who.trim_prefix("probe_"))):
		return ClassDps.build(StringName(who.trim_prefix("probe_")), 100, 500).duplicate(true)
	var s := best_seed(who)
	var p := priest_profile(s) if who == "priest" else six_profile(s)
	return p.duplicate(true)


func _args() -> PackedStringArray:
	return OS.get_cmdline_user_args()


func _ready() -> void:
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	var args := _args()
	var mode := args[0] if args.size() > 0 else "sheet"
	match mode:
		"sheet":
			refit = args.size() > 1 and args[1] == "refit"
			_sheet()
			get_tree().quit()
		"skills":
			_skills()
			get_tree().quit()
		_:
			await _boot()
			if mode == "duel":
				await _duels(args[1] if args.size() > 1 else "priest", int(args[2]) if args.size() > 2 else 5, float(args[3]) if args.size() > 3 else 90.0, args[4] if args.size() > 4 else "")
			elif mode == "bardps":
				await _bardps(args[1] if args.size() > 1 else "priest", float(args[2]) if args.size() > 2 else 60.0)
			elif mode == "dummy":
				await _dummy(args[1] if args.size() > 1 else "priest", float(args[2]) if args.size() > 2 else 40.0, Array(args[3].split(",", false)) if args.size() > 3 else [])
			get_tree().quit()


func _sheet() -> void:
	for who in ["priest", "six"]:
		var p := build(who)
		var st := HeroStats.compute(p)
		var want: Dictionary = LOG[who]
		print("SHEET %-6s seed %d | atk %d (log %d) hp %d (log %d) def %d (log %d) power %d (log %d) | crit %.3f crit_dmg %.2f haste %.3f cdr %.3f dodge %.3f mp %d matk %d set250 %d star500 %d" % [who, best_seed(who),
			int(st.atk), int(want.atk), int(st.max_hp), int(want.hp), int(st.def), int(want.def), int(GuildWarData.power_of(st)), int(want.power),
			float(st.crit), HeroStats.CRIT_DAMAGE + float(st.get("crit_dmg", 0.0)), float(st.haste), float(st.get("cdr", 0.0)), float(st.get("dodge", 0.0)), int(st.max_mp), int(st.get("matk", 0)), int(st.get("set_gear", 0)), int(st.get("star500", 0))])
		print("SHEET %-6s passives %s miss %.4f" % [who, JSON.stringify(passive_pick), _miss(st, want)])
		print("SHEET %-6s weapon %s | wings %s" % [who, JSON.stringify(p.equip.weapon.stats), JSON.stringify(p.equip.wings.stats)])


func _skills() -> void:
	for who in ["priest", "six"]:
		Game.profile = build(who)
		var st := HeroStats.compute(Game.profile)
		for skill in Game.skill_pool():
			if not Game.skill_unlocked(skill):
				continue
			var rank := Game.effective_rank(skill)
			var r := SkillRank.scaled(skill, rank)
			var cd := SkillRank.cooldown(skill, rank) * (1.0 - float(st.haste)) * (1.0 - float(st.get("cdr", 0.0)))
			print("SKILL %-6s %-24s %-28s %-7s mult %5.2f x%.2f hits %s r %.1f cd %5.1f -> %5.1f mp %d star %d ascend %s buff %s color %s fx %s" % [who, skill.id, skill.name, skill.shape,
				float(skill.get("mult", 0.0)), SkillRank.power(rank), str(r.get("hits", "-")), float(r.get("radius", 0.0)), float(skill.get("cd", 0.0)), cd,
				SkillRank.mp(skill, rank), int(skill.get("star", 0)), bool(skill.get("ascend", false)), ClassData.is_buff_skill(skill), (skill.color as Color).to_html(false), JSON.stringify(r.get("fx", {}))])


func _boot() -> void:
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	main.hud.visible = true
	Engine.time_scale = 1.0


## The hero's bar: every unlocked skill, attacks first by mult/cd, at most ClassData.SLOTS.
## (The account's own bar is not in the log.) With [param only], just those.
static func _bar(only: Array = []) -> Array:
	var out: Array = []
	if not only.is_empty():
		out = only.duplicate()
	elif OS.get_environment("PROBE_BAR") != "":
		out = Array(OS.get_environment("PROBE_BAR").split(",", false))
	elif OS.get_environment("PROBE_ALLBAR") != "1":
		out = ClassDps.best_bar(StringName(Game.profile["class"]), "single").filter(func(x): return String(x) != "")
	else:
		var list: Array = []
		for skill in Game.skill_pool():
			if Game.skill_unlocked(skill):
				list.append(skill)
		list.sort_custom(func(a, b): return float(a.get("mult", 0.0)) / maxf(float(a.cd), 1.0) > float(b.get("mult", 0.0)) / maxf(float(b.cd), 1.0))
		for skill in list:
			out.append(ClassData.rank_id(skill))
	out = out.slice(0, ClassData.SLOTS)
	while out.size() < ClassData.SLOTS:
		out.append("")
	return out


# ----------------------------------------------------------------------------- duel

## The rival, recording what it takes by the colour of the blow (each skill's own colour,
## basic attacks white / the class attack colour) and who struck.
class RecRival extends Rival:
	var taken := {}
	var taken_by_hits := 0

	func take_hit(amount: int, crit: bool, color := Color.WHITE, attacker: Node = null) -> bool:
		var before := hp
		var r := super.take_hit(amount, crit, color, attacker)
		var lost := maxi(0, before - hp)
		if lost > 0:
			var key := pick(hero_colors, color, hero_cast_at) if attacker is Hero else "via " + (String(attacker.get_script().get_global_name()) if attacker and attacker.get_script() else (attacker.get_class() if attacker else "null"))
			taken[key] = int(taken.get(key, 0)) + lost
			taken_by_hits += lost
		return r

	var dealt_by := {}
	var cast_at := {}
	var own_colors := {}
	var hero_colors := {}
	var hero_cast_at := {}

	## Which skill a blow of [param color] came from: the one of that colour cast last
	## (a colour several skills share is split by recency: an approximation).
	func pick(colors: Dictionary, color: Color, cast_at: Dictionary) -> String:
		var ids: Array = colors.get(color.to_html(false), [])
		if ids.is_empty():
			return "#" + color.to_html(false)
		if ids.size() == 1:
			return String(ids[0])
		var best := ""
		var best_t := -INF
		for id in ids:
			if id == "basic":
				continue
			var t := float(cast_at.get(id, -INF))
			if t > best_t:
				best_t = t
				best = String(id)
		if ids.has("basic") and (best == "" or GameClock.now() - best_t > 4.0):
			return "basic"
		return best if best != "" else String(ids[0])


	func _cast(skill: Dictionary, target: Node3D) -> void:
		cast_at[String(skill.id)] = GameClock.now()
		super._cast(skill, target)

	func _hit(victim: Node3D, mult: float, color: Color, fx := {}) -> void:
		var before := Rival._hp_of(victim)
		super._hit(victim, mult, color, fx)
		var lost := maxi(0, before - Rival._hp_of(victim))
		if victim is Hero and lost > 0:
			var key := pick(own_colors, color, cast_at)
			dealt_by[key] = int(dealt_by.get(key, 0)) + lost


## Colour -> the skill ids of a class at adv 6 that hit in it ("basic" for its attack colour and white).
static var _color_cache := {}
static var hero_cast_at := {}


static func colors_of(cls: StringName) -> Dictionary:
	if _color_cache.has(cls):
		return _color_cache[cls]
	var out := {}
	var cd := JobData.resolve(cls, 6)
	for skill in ClassData.kit(cls, 100, ClassData.tier_of(cls, 6)):
		var key := (skill.color as Color).to_html(false)
		if not out.has(key):
			out[key] = []
		out[key].append(String(skill.id))
	var a := (cd.attack.get("color", Color.WHITE) as Color).to_html(false)
	if not out.has(a):
		out[a] = []
	out[a].append("basic")
	var w := Color.WHITE.to_html(false)
	if not out.has(w):
		out[w] = ["basic"]
	_color_cache[cls] = out
	return out





func _duels(hero_who: String, seeds: int, limit: float, rival := "") -> void:
	var rival_who := rival if rival != "" else ("six" if hero_who == "priest" else "priest")
	var rows: Array = []
	for i in seeds:
		rows.append(await _duel(hero_who, rival_who, 1000 + i, limit))
	var wins := 0
	for r in rows:
		if r.winner == hero_who:
			wins += 1
	print("DUELSUM hero %s vs rival %s: hero won %d of %d" % [hero_who, rival_who, wins, rows.size()])


func _duel(hero_who: String, rival_who: String, s: int, limit: float) -> Dictionary:
	seed(s)
	var rprof := build(rival_who)
	Game.slot = 2
	Game.profile = build(hero_who)
	Game.profile.loadout = _bar()
	await main.go(&"pvp", true)
	await get_tree().create_timer(0.5).timeout
	var zone: Node = main.zone
	var hero: Hero = zone.hero
	# The arena's own match draws a random opponent: take it away, ours steps in.
	if zone.pvp_match:
		if is_instance_valid(zone.pvp_match.rival):
			zone.pvp_match.rival.queue_free()
		zone.pvp_match.queue_free()
		zone.pvp_match = null
	await get_tree().process_frame
	var st := Game.stats_now()
	hero.refresh_stats()
	Game.profile.hp = hero.stats.max_hp
	Game.profile.mp = hero.stats.max_mp
	BurstGuard.clear()
	var info := {
		"member": {"class": String(rprof["class"]), "name": String(rprof.name), "level": 100},
		"profile": rprof, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}, "difficulty": GuildWarData.SKILL,
		"look": {}, "faithful": true,
	}
	var rival := RecRival.new()
	rival.own_colors = colors_of(StringName(rprof["class"]))
	rival.hero_colors = colors_of(StringName(Game.profile["class"]))
	rival.hero_cast_at = hero_cast_at
	rival.setup_rival(info, Vector3.ZERO, hero, "[probe]")
	rival.war_scale = GuildWarData.damage_scale
	rival._potions = 0
	rival.position = Vector3(PvpArena.SPAWN_X, 0.3, 0.0)
	zone.add_child(rival)
	hero.global_position = Vector3(-PvpArena.SPAWN_X, 0.2, 0.0)
	await get_tree().create_timer(0.3).timeout
	rival.start_fight()
	hero.set_target(rival)
	hero.set_auto(true)
	var hero_casts := {}
	var bar: Array = Game.profile.loadout
	var on_fire := func(index: int) -> void:
		var skills: Array = Game.class_data().skills
		var id := String(skills[index].id) if index >= 0 and index < skills.size() else "?"
		hero_casts[id] = int(hero_casts.get(id, 0)) + 1
		hero_cast_at[id] = GameClock.now()
	hero_cast_at.clear()
	hero.skill_fired.connect(on_fire)
	# Heals: every rise of the hero's HP (its skills, regen, leech) and of the rival's.
	var hero_heal := 0
	var rival_heal := 0
	var last_hero := int(Game.profile.hp)
	var last_rival := rival.hp
	var rival_lost_all := 0
	var hero_lost_all := 0
	var t := 0.0
	var winner := "timeout"
	while t < limit:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var h := int(Game.profile.hp)
		if h > last_hero:
			hero_heal += h - last_hero
		else:
			hero_lost_all += last_hero - h
		last_hero = h
		if rival.hp > last_rival:
			rival_heal += rival.hp - last_rival
		else:
			rival_lost_all += last_rival - rival.hp
		last_rival = rival.hp
		if rival.is_dead():
			winner = hero_who
			break
		if hero.is_dead():
			winner = rival_who
			break
	rival.stop_fight()
	hero.skill_fired.disconnect(on_fire)
	hero.set_auto(false)
	var hero_by: Dictionary = rival.taken.duplicate()
	var untracked_r := rival_lost_all - rival.taken_by_hits
	if untracked_r > 0:
		hero_by["(dot/other)"] = untracked_r
	var rival_by := {}
	var tracked := 0
	for k in rival.dealt_by:
		rival_by[k] = int(rival.dealt_by[k])
		tracked += int(rival.dealt_by[k])
	if hero_lost_all - tracked > 0:
		rival_by["(dot/other)"] = hero_lost_all - tracked
	var row := {"seed": s, "winner": winner, "time": t, "hero_hp": int(Game.profile.hp), "hero_max": int(hero.stats.max_hp), "rival_hp": rival.hp, "rival_max": rival.max_hp,
		"hero_dealt": rival_lost_all, "rival_dealt": hero_lost_all, "hero_heal": hero_heal, "rival_heal": rival_heal}
	print("DUEL hero=%s rival=%s seed %d winner %s at %.1f s | hero HP %d/%d (%.0f%%) rival HP %d/%d (%.0f%%) | hero dealt %d (%.0f/s) rival dealt %d (%.0f/s) | heals hero %d rival %d" % [hero_who, rival_who, s, winner, t,
		row.hero_hp, row.hero_max, 100.0 * row.hero_hp / maxf(row.hero_max, 1), row.rival_hp, row.rival_max, 100.0 * row.rival_hp / maxf(row.rival_max, 1),
		rival_lost_all, rival_lost_all / maxf(t, 0.1), hero_lost_all, hero_lost_all / maxf(t, 0.1), hero_heal, rival_heal])
	print("DUELHERO %s seed %d dealt by skill %s casts %s bar %s" % [hero_who, s, JSON.stringify(hero_by), JSON.stringify(hero_casts), ",".join(bar)])
	print("DUELRIVAL %s seed %d dealt by skill %s casts %s" % [rival_who, s, JSON.stringify(rival_by), JSON.stringify(rival.casts)])
	print("DUELSHEET hero %s atk %d def %.0f hp %d | rival %s atk %.0f def %.0f hp %d dodge %.3f faithful %s" % [hero_who, int(hero.stats.atk), float(hero.effective_def()), int(hero.stats.max_hp), rival_who, float(rival.rstats.atk), float(rival.stats.def), rival.max_hp, rival._dodge, rival.faithful])
	rival.queue_free()
	await get_tree().process_frame
	return row


# ----------------------------------------------------------------------------- dummy

const DUMMY_HP := 2000000000
var _pin := Vector3.ZERO
## bardps: the dummy's pool (DUMMY_HP, or its own HP as class_dps_probe leaves it).
var _pool := DUMMY_HP
var _last_hp := {}
var _dealt := 0.0
var _dummies: Array[Mob] = []
var _heal_on := false
var _healed := 0
var _hero_ref: Hero


func _physics_process(_delta: float) -> void:
	for mob in _dummies:
		if not is_instance_valid(mob):
			continue
		var id := mob.get_instance_id()
		if _last_hp.has(id) and mob.hp < int(_last_hp[id]):
			_dealt += float(int(_last_hp[id]) - mob.hp)
		if not mob.is_dead():
			mob.hp = mob.max_hp
			# A training post: it stays on its spot and never walks home to reset.
			mob.global_position = _pin
			mob.home = _pin
			mob._returning = false
		_last_hp[id] = mob.hp
	# Heal: the hero is held at 31% HP (auto stays on above 25%, a ruby set's fury starts
	# under 30%, heals are cast under 55-75%); every rise above it is healing (a heal
	# shows at most 69% of max HP).
	if _heal_on and is_instance_valid(_hero_ref):
		var low := int(ceil(float(_hero_ref.stats.max_hp) * 0.31))
		if int(Game.profile.hp) > low:
			_healed += int(Game.profile.hp) - low
		Game.profile.hp = low


func _fill(zone: Node, hero: Hero, camp: Dictionary) -> void:
	_dummies = _dummies.filter(func(m): return is_instance_valid(m) and not m.is_dead())
	for node in get_tree().get_nodes_in_group("mobs"):
		if not _dummies.has(node) and not node.is_queued_for_deletion():
			node.remove_from_group("mobs")
			node.queue_free()
	var center := Vector3(camp.pos.x, 0, camp.pos.y)
	var level := int((int(camp.levels[0]) + int(camp.levels[1])) / 2)
	if _dummies.is_empty():
		_pin = center + Vector3(0, 0.3, 0)
	while _dummies.size() < 1:
		var mob := Mob.new()
		mob.setup(StringName(camp.monsters[0]), level, center, hero)
		mob.position = center + Vector3(0, 0.3, 0)
		zone.add_child(mob)
		# A deep pool: no blow is cut short by the dummy's own HP (a 312k-HP dummy would
		# cap every nuke at 312k).
		if _pool > 0:
			mob.max_hp = _pool
			mob.hp = _pool
		_dummies.append(mob)


func _dummy(who: String, seconds: float, only: Array) -> void:
	Game.slot = 2
	Game.profile = build(who)
	var list: Array = []
	if only == ["stars"]:
		# Every star skill that strikes (the five, the ★500 ultimate): the per-cast table.
		for skill in Game.skill_pool():
			if Game.skill_unlocked(skill) and skill.has("star") and float(skill.get("mult", 0.0)) > 0.0:
				list.append(String(skill.id))
	elif only.is_empty():
		for skill in Game.skill_pool():
			if Game.skill_unlocked(skill):
				list.append(String(skill.id))
	else:
		list = only
	await main.go(&"lotus_sanctum", true)
	await get_tree().create_timer(0.5).timeout
	var zone: Node = main.zone
	var hero: Hero = zone.hero
	_hero_ref = hero
	for camp in zone._camps:
		camp.count = 0
		for mob in camp.mobs:
			if is_instance_valid(mob):
				mob.queue_free()
		camp.mobs = []
	_dummies.clear()
	var ground: Dictionary = zone._camps[0]
	hero.global_position = Vector3(ground.pos.x, 0.2, ground.pos.y - 3.0)
	hero._invulnerable_until = Time.get_ticks_msec() + 100000000
	_fill(zone, hero, ground)
	print("DUMMY %s target %s def %.0f hp %d" % [who, String(ground.monsters[0]), float(_dummies[0].stats.def), _dummies[0].max_hp])
	var runs: Array = [""] + list
	var casts := {}
	var on_fire := func(index: int) -> void:
		var skills: Array = Game.class_data().skills
		var id := String(skills[index].id) if index >= 0 and index < skills.size() else "?"
		casts[id] = int(casts.get(id, 0)) + 1
	hero.skill_fired.connect(on_fire)
	var base_dps := 0.0
	var base_heal := 0.0
	var st := HeroStats.compute(Game.profile)
	for id in runs:
		Game.profile.loadout = _bar([id] if id != "" else [""])
		hero.cooldowns.clear()
		# Nothing carried over from the run before (its buffs, summons).
		hero._buffs.clear()
		hero.refresh_stats()
		for node in get_tree().get_nodes_in_group("summons"):
			node.queue_free()
		hero.set_auto(true)
		hero.set_target(_dummies[0])
		await get_tree().create_timer(2.0).timeout
		_last_hp.clear()
		_dealt = 0.0
		_healed = 0
		_heal_on = true
		casts.clear()
		var t := 0.0
		while t < seconds:
			await get_tree().create_timer(0.5).timeout
			t += 0.5
			_fill(zone, hero, ground)
			Game.profile.mp = hero.stats.max_mp
		_heal_on = false
		var dps := _dealt / seconds
		var hps := float(_healed) / seconds
		if id == "":
			base_dps = dps
			base_heal = hps
			print("DUMMYROW %s basic-only dps %.0f heal/s %.0f" % [who, dps, hps])
			continue
		var skill := ClassData.find_skill(StringName(Game.profile["class"]), id)
		var rank := Game.effective_rank(skill)
		var cd := SkillRank.cooldown(skill, rank) * (1.0 - float(st.haste)) * (1.0 - float(st.get("cdr", 0.0)))
		var n := int(casts.get(id, 0))
		var extra := (dps - base_dps) * seconds
		var heal_extra := (hps - base_heal) * seconds
		print("DUMMYROW %s %-24s %-7s casts %d in %.0f s | bar dps %.0f (+%.0f over basic) | per cast %.0f | cd %.1f s -> per cd-second %.0f | heal/s %.0f (+%.0f) heal per cast %.0f" % [who, id, String(skill.shape), n, seconds,
			dps, dps - base_dps, extra / maxf(n, 1), cd, extra / maxf(n, 1) / maxf(cd, 0.1), hps, hps - base_heal, heal_extra / maxf(n, 1)])
		hero.set_auto(false)
		await get_tree().create_timer(1.0).timeout
	hero.skill_fired.disconnect(on_fire)


## The account's build with its whole best single-target bar (class_dps_probe.best_bar)
## on the dummy: once with a deep pool, once with the dummy's own HP (class_dps_probe's
## setting, where one blow can take no more than that HP).
func _bardps(who: String, seconds: float) -> void:
	Game.slot = 2
	Game.profile = build(who)
	await main.go(&"lotus_sanctum", true)
	await get_tree().create_timer(0.5).timeout
	var zone: Node = main.zone
	var hero: Hero = zone.hero
	_hero_ref = hero
	for camp in zone._camps:
		camp.count = 0
		for mob in camp.mobs:
			if is_instance_valid(mob):
				mob.queue_free()
		camp.mobs = []
	var ground: Dictionary = zone._camps[0]
	hero.global_position = Vector3(ground.pos.x, 0.2, ground.pos.y - 3.0)
	hero._invulnerable_until = Time.get_ticks_msec() + 100000000
	Game.profile.loadout = _bar()
	for pool in [DUMMY_HP, 0]:
		_pool = pool
		for m in _dummies:
			if is_instance_valid(m):
				m.queue_free()
		_dummies.clear()
		_fill(zone, hero, ground)
		hero.cooldowns.clear()
		hero._buffs.clear()
		hero.refresh_stats()
		hero.set_auto(true)
		hero.set_target(_dummies[0])
		await get_tree().create_timer(2.0).timeout
		_last_hp.clear()
		_dealt = 0.0
		_heal_on = true
		var t := 0.0
		while t < seconds:
			await get_tree().create_timer(0.5).timeout
			t += 0.5
			_fill(zone, hero, ground)
			Game.profile.mp = hero.stats.max_mp
		_heal_on = false
		print("BARDPS %s pool %s dps %.0f bar %s" % [who, "deep" if pool > 0 else "own %d" % _dummies[0].max_hp, _dealt / seconds, ",".join(Game.profile.loadout)])
		hero.set_auto(false)
		await get_tree().create_timer(1.0).timeout
