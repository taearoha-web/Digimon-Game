class_name GuildWarData
extends RefCounted
## Guild war: two guilds fight for 20 minutes (DURATION). A league war between two of the
## world's four guilds (GuildLeague's schedule, roll_guild_match) is fought by each guild's
## GUILD_SIDE strongest members at Lv.100, each as it really is (level, stars and the gear
## it found); the hero, when registered, fights with its real character only if it ranks
## among its guild's strongest GUILD_SIDE by the same measure (side_ids).
## Hired line-ups (roll_match: eight a side when there is no guild, and the ranked arena's
## rivals) are AI at Lv.100 with 200 stars, a random class and a gear grade from a plain
## 50-star set up to the class's divine set with wings, built from the same star gear a
## real player can wear; the rival line-up is picked so both sides field about the same
## total power.

const TEAM_SIZE := 8
## A league war: each guild sends its GUILD_SIDE strongest members (the hero counted
## when it ranks among them).
const GUILD_SIDE := 30
## 20 minutes: short enough to finish before a phone closes the page (a war cut off
## can be rejoined for Game.GW_CKPT_LIFETIME).
const DURATION := 1200.0
## A fallen fighter comes back at its base this many seconds later.
const RESPAWN := 8.0
const LEVEL := 100
const STARS := 200
## How sharp the AI plays (0..1, see Rival): quick to react, a few human slips.
const SKILL := 0.9
## Same class at most this many times in one guild (the hero counts for ours).
const MAX_SAME_CLASS := 2
## Every guild fields at least one of these (a healer, a summoner or a bard) so eight fighters
## are a team with support, not eight duelists.
const SUPPORT_CLASSES: Array[StringName] = [&"priest", &"summoner", &"bard"]
## Everything hurts this many times more in a war. A 200-star fighter's defence cuts almost
## all damage (against monsters that is what keeps the game steady), so between two such
## fighters a fall would take minutes; this brings a fall to about 15-30 seconds.
static var damage_scale := 6.0
## Total power of the two guilds may differ by at most this share.
const BALANCE_TOLERANCE := 0.06

## Gear grades, weakest first: stars of the star set, or DIVINE for the class's divine
## set. Everyone wears wings: the class's Lv.100 wings on the 50-star grade, the
## star wings from 100 stars up (they unlock there).
const DIVINE := 300
const GRADES: Array[int] = [50, 100, 150, 200, DIVINE]
const GRADE_NAMES := {50: "ชุด 50★ + ปีก Lv.100", 100: "ชุด 100★ + ปีก", 150: "ชุด 150★ + ปีก", 200: "ชุด 200★ + ปีก", DIVINE: "ชุดประจำอาชีพ + ปีก"}

const GUILDS := ["อัศวินอรุณ", "เงาจันทรา", "มังกรเพลิง", "สายฟ้าฟ้าคราม", "ราชสีห์ทอง", "หมาป่าพายุ", "ผีเสื้อราตรี", "ดาบนภา"]

## The mounts a hired fighter of each gear grade may ride ([id, level] each): what a
## player as far along has crafted by then (WorldPlayers.mount_of trades up from the wolf
## to the stag, the griffin and, for the few who land its 10% craft, the drake). Its
## stats count by the same rule as everyone's (profile mounts / mount, HeroStats.mount_bonus).
const GRADE_MOUNTS := {
	50: [["thunder_wolf", 3], ["thunder_wolf", 4], ["glow_stag", 1]],
	100: [["thunder_wolf", 5], ["glow_stag", 2], ["glow_stag", 3]],
	150: [["glow_stag", 4], ["griffin", 1], ["griffin", 2]],
	200: [["griffin", 2], ["griffin", 3], ["glow_stag", 5]],
	DIVINE: [["griffin", 4], ["fire_drake", 1], ["fire_drake", 2]],
}


## The mount ({id, level}) a hired fighter of `class_id` in gear `grade` rides: one of
## its grade's GRADE_MOUNTS, always the same for that class and grade (so the same
## fighter always brings the same one).
static func hired_mount(class_id: StringName, grade: int) -> Dictionary:
	var options: Array = GRADE_MOUNTS.get(grade, GRADE_MOUNTS[GRADES[0]])
	var pick: Array = options[absi(hash("mount|%s|%d" % [class_id, grade])) % options.size()]
	return {"id": String(pick[0]), "level": int(pick[1])}


## One fighter ready for GuildFighter.setup_fighter.
static func make_fighter(class_id: StringName, grade: int, name: String, rng: RandomNumberGenerator) -> Dictionary:
	var gear_rng := RandomNumberGenerator.new()
	gear_rng.seed = rng.randi()
	var equip := {}
	for slot in ItemData.SLOTS:
		if grade == DIVINE and slot in DivineGearData.SLOTS:
			equip[slot] = DivineGearData.item(class_id, slot, gear_rng)
		else:
			equip[slot] = StarProgression.item(class_id, mini(grade, STARS), slot, gear_rng)
	if grade >= StarWingData.REQUIRED_STARS:
		equip["wings"] = StarWingData.item(String(class_id), gear_rng)
	else:
		equip["wings"] = ItemData.wings(gear_rng, String(class_id), 3)
	var data := JobData.resolve(class_id, JobData.adv_for_level(LEVEL))
	# A full Lv.100 character: every stat point spent, 60% on the main stat, 40% vitality.
	var points := Game.STAT_POINTS_PER_LEVEL * (LEVEL - 1)
	var attrs := {"str": 0, "int": 0, "dex": 0, "vit": 0}
	attrs[String(data.main)] = int(points * 0.6)
	attrs["vit"] = int(points * 0.4)
	var profile := {"class": String(class_id), "level": LEVEL, "attrs": attrs, "equip": equip, "adv": JobData.adv_for_level(LEVEL),
			"paragon": {"level": STARS, "alloc": Game.party_star_alloc(STARS)}}
	var ride := hired_mount(class_id, grade)
	profile["mounts"] = {String(ride.id): int(ride.level)}
	profile["mount"] = String(ride.id)
	return {
		"member": {"class": String(class_id), "name": name, "level": LEVEL},
		"profile": profile,
		"mults": {"hp": 1.0, "atk": 1.0, "def": 1.0},
		"difficulty": SKILL,
		"look": FaceKit.random_look(rng),
		"grade": grade,
		"power": power_of(HeroStats.compute(profile)),
	}


## A guild leader's build (หัวหน้ากิลด์): the same points a player of its level and stars
## has, spent for staying power like a player who means to hold the altar would: of its
## stat points TANK_MAIN to the main stat and the rest to vitality, its star points to
## health and defence first (tank_star_alloc). No bonus on top, nothing it did not earn.
## Returns a copy of `info` (make_fighter / WorldPlayers.fighter) with that sheet.
const TANK_MAIN := 0.25
const TANK_CLASSES: Array[StringName] = [&"defender", &"warrior", &"lancer", &"muaythai"]


static func tank_build(info: Dictionary) -> Dictionary:
	var out := info.duplicate(true)
	var profile: Dictionary = out.profile
	var attrs: Dictionary = profile.get("attrs", {})
	var total := 0
	for key in attrs:
		total += int(attrs[key])
	var main := String(JobData.resolve(StringName(profile["class"]), int(profile.get("adv", 0))).main)
	var built := {"str": 0, "int": 0, "dex": 0, "vit": 0}
	built[main] = int(float(total) * TANK_MAIN)
	built["vit"] = total - int(built[main]) if main != "vit" else total
	profile["attrs"] = built
	var para: Dictionary = profile.get("paragon", {})
	if not para.is_empty():
		para["alloc"] = tank_star_alloc(int(para.get("level", 0)))
		# Its ★301+ points like a Defender's: guard, then lifesteal (Game.party_special_alloc).
		para["special"] = Game.party_special_alloc(int(para.get("level", 0)), "defender")
	out["power"] = power_of(HeroStats.compute(profile))
	out["tank"] = true
	return out


## A tank's ★ points: health, then defence, then attack, critical and haste, each up to
## its cap; the same total as Game.party_star_alloc.
static func tank_star_alloc(stars: int) -> Dictionary:
	var alloc := {}
	var spend := mini(stars, Game.PARAGON_BASE_MAX)
	for key in ["hp", "def", "atk", "crit", "haste"]:
		var put := mini(spend, int(Game.PARAGON_STATS[key][2]))
		alloc[key] = put
		spend -= put
	return alloc


## How much a fighter (info) can take: max HP times its defence's worth.
static func staying_power(info: Dictionary) -> float:
	var stats := HeroStats.compute(info.profile)
	return float(stats.max_hp) * (1.0 + float(stats.def) / 100.0)


## Which of a guild's line-up leads it: the one named `leader_name` (a leader the player
## picked) when it is there, else the toughest of them once built as a tank (tank_build:
## the most HP x defence), whatever the class (the owner's rule: the rival's leader is
## always its guild's toughest). The player's own other characters (Game.alt_war_fighter)
## lead only when the player picks them (GuildWarMatch.build), never by this.
static func leader_index(lineup: Array, leader_name := "") -> int:
	var best := -1
	var best_score := -INF
	for i in lineup.size():
		var info: Dictionary = lineup[i]
		if int(info.get("alt", 0)) > 0:
			continue
		if leader_name != "" and String(info.member.get("name", "")) == leader_name:
			return i
		var score := staying_power(tank_build(info))
		if score > best_score:
			best_score = score
			best = i
	return best


## One number for "how strong": attack times staying power.
static func power_of(stats: Dictionary) -> float:
	# The ★301+ special pool's pierce (DEF ignored: more of its attack lands) and guard
	# (less of the enemy's lands) count for half their share each (0 below ★301).
	var special := 1.0 + 0.5 * float(stats.get("pierce", 0.0)) + 0.5 * float(stats.get("guard", 0.0))
	return sqrt(float(stats.atk) * float(stats.max_hp) * (1.0 + float(stats.def) / 100.0)) * special


static func hero_power() -> float:
	return power_of(Game.stats_now())


## The two guilds: { ally: [TEAM_SIZE - 1 fighters], enemy: [TEAM_SIZE fighters], ally_name, enemy_name, ally_power, enemy_power }.
## Classes and grades are random; the rival line-up is picked to match our guild's total power.
static func roll_match(rng: RandomNumberGenerator, power_of_hero: float = -1.0) -> Dictionary:
	if power_of_hero < 0.0:
		power_of_hero = hero_power()
	var hero_class := Game.class_id()
	var names := PvpData.NAMES.duplicate()
	var used := {}
	var take_name := func() -> String:
		for i in 40:
			var name: String = names[rng.randi() % names.size()]
			if not used.has(name):
				used[name] = true
				return name
		return "%s%d" % [names[0], used.size()]
	# One candidate per (class, grade): same gear is reused wherever it is picked.
	var pool := {}
	var classes: Array[StringName] = []
	for id in StarGearData.CLASSES:
		classes.append(StringName(id))
	for id in classes:
		for grade in GRADES:
			pool["%s|%d" % [id, grade]] = make_fighter(id, grade, "", rng)
	# Our seven allies are random; the rival guild is the best of many random line-ups at
	# matching hero + allies in total power, so a match is never lopsided before it starts.
	# Line-ups are weighed as pool keys and only the chosen one is copied into fighters.
	var best: Array = _materialize(rng, pool, _pick_keys(rng, classes, TEAM_SIZE - 1, [hero_class]))
	var ally_power := power_of_hero
	for f in best:
		ally_power += float(f.power)
	var enemy_keys: Array[String] = []
	var enemy_power := 0.0
	var best_gap := INF
	for attempt in 300:
		var keys := _pick_keys(rng, classes, TEAM_SIZE, [])
		var total := 0.0
		for key in keys:
			total += float(pool[key].power)
		var gap := absf(total - ally_power) / ally_power
		if gap < best_gap:
			best_gap = gap
			enemy_keys = keys
			enemy_power = total
		if gap < BALANCE_TOLERANCE * 0.4:
			break
	# Random line-ups rarely land all-low or all-high, so a draw of seven weak allies could
	# leave the best rival far off. Then the best one is tuned a grade at a time (same
	# classes, so the class cap and the support stay as drawn; it draws no random numbers).
	if best_gap >= BALANCE_TOLERANCE * 0.4:
		var tuned := _tune_grades(pool, enemy_keys, ally_power)
		enemy_keys = tuned.keys
		enemy_power = float(tuned.power)
	var enemy: Array = _materialize(rng, pool, enemy_keys)
	var all_fighters := enemy + best
	for f in all_fighters:
		f.member["name"] = take_name.call()
	var guild_a: String = GUILDS[rng.randi() % GUILDS.size()]
	var guild_b: String = GUILDS[rng.randi() % GUILDS.size()]
	while guild_b == guild_a:
		guild_b = GUILDS[rng.randi() % GUILDS.size()]
	return {"ally": best, "enemy": enemy, "ally_name": guild_a, "enemy_name": guild_b, "ally_power": ally_power, "enemy_power": enemy_power}


## A league war between guilds `guild` (ours) and `rival` of the world (WorldPlayers) at
## time t: each side is its guild's GUILD_SIDE strongest members at Lv.100 (side_ids:
## WorldPlayers.rank_point, the longest-standing member first on a tie), each as it really is
## then (level, stars, stat points and the gear it found; WorldPlayers.fighter). With
## `with_hero` the hero is a candidate on ours and fights only when it ranks among them
## (one member fewer then); the hero's party picks never bypass that rule, they only come
## first in our list. Listed online first, then by power. A side with nobody at Lv.100
## yet: {} (no war). "hero_in" says whether the hero made the line-up.
static func roll_guild_match(rng: RandomNumberGenerator, guild: int, rival: int, t: float, power_of_hero: float = -1.0, with_hero := true) -> Dictionary:
	if guild <= 0 or rival <= 0 or guild == rival:
		return {}
	var side := side_ids(guild, t, hero_rank_point() if with_hero else -1.0)
	var ours: Array = []
	for i in side.ids:
		ours.append(WorldPlayers.fighter(i, t, rng))
	var theirs: Array = []
	for i in side_ids(rival, t).ids:
		theirs.append(WorldPlayers.fighter(i, t, rng))
	if theirs.is_empty() or (ours.is_empty() and not bool(side.hero)):
		return {}
	var order := func(a, b):
		if bool(a.online) != bool(b.online):
			return bool(a.online)
		return float(a.power) > float(b.power) or (float(a.power) == float(b.power) and int(a.world) < int(b.world))
	theirs.sort_custom(order)
	# The hero's own party picks (GuildWarScreen) come first among those who made the side.
	var picked := func(f) -> bool: return bool(side.hero) and Game.guildwar_party_picks.has(String(f.member.name))
	ours.sort_custom(func(a, b):
		if picked.call(a) != picked.call(b):
			return picked.call(a)
		return order.call(a, b))
	var ally_power := 0.0
	if bool(side.hero):
		ally_power = power_of_hero if power_of_hero >= 0.0 else hero_power()
	for f in ours:
		ally_power += float(f.power)
	var enemy_power := 0.0
	for f in theirs:
		enemy_power += float(f.power)
	return {"ally": ours, "enemy": theirs, "ally_name": WorldPlayers.guild_name(guild), "enemy_name": WorldPlayers.guild_name(rival),
		"ally_power": ally_power, "enemy_power": enemy_power, "guilds": true, "ally_guild": guild, "enemy_guild": rival, "hero_in": bool(side.hero)}


## A league round's war of all its guilds at once (GuildLeague: the four guilds in one
## castle war), `guilds` in team order (team 0 first: the hero's guild when `with_hero`).
## Each side as in roll_guild_match (its GUILD_SIDE strongest at t, online first then by
## power; with `with_hero` the hero takes one place on team 0: it goes into the war, so it
## ranks among them or leads the guild). A guild with nobody
## at Lv.100 yet sits the round out; {} when fewer than two guilds (or team 0's) can fight.
## The shape: {sides: [{lineup, name, guild, power}], ally / enemy (the first two sides, as
## roll_guild_match), ally_name, enemy_name, ally_guild, enemy_guild, guilds, hero_in}.
static func roll_guild_war(rng: RandomNumberGenerator, guilds: Array, t: float, power_of_hero: float = -1.0, with_hero := true) -> Dictionary:
	var order := func(a, b):
		if bool(a.online) != bool(b.online):
			return bool(a.online)
		return float(a.power) > float(b.power) or (float(a.power) == float(b.power) and int(a.world) < int(b.world))
	var sides: Array = []
	var hero_in := false
	for k in guilds.size():
		var g := int(guilds[k])
		if g <= 0:
			continue
		var mine := k == 0 and with_hero
		var side := side_ids(g, t, hero_rank_point() if mine else -1.0)
		var ids: Array[int] = side.ids
		# The hero going into this war (GuildWarMatch, team 0) always holds one of the
		# GUILD_SIDE places: it ranks among the strongest or leads the guild (the leader
		# fights whatever its place, GuildLeague.hero_makes_side). Its guild's weakest drops
		# out, as on the party screen (GuildWarScreen.war_mates), and its picks come first.
		var hero_here := mine
		if hero_here and ids.size() >= GUILD_SIDE:
			ids.resize(GUILD_SIDE - 1)
		var lineup: Array = []
		for i in ids:
			lineup.append(WorldPlayers.fighter(i, t, rng))
		if lineup.is_empty() and not hero_here:
			if k == 0:
				return {}
			continue
		if hero_here:
			hero_in = true
			var picked := func(f) -> bool: return Game.guildwar_party_picks.has(String(f.member.name))
			lineup.sort_custom(func(a, b):
				if picked.call(a) != picked.call(b):
					return picked.call(a)
				return order.call(a, b))
		else:
			lineup.sort_custom(order)
		var power := 0.0
		if hero_here:
			power = power_of_hero if power_of_hero >= 0.0 else hero_power()
		for f in lineup:
			power += float(f.power)
		sides.append({"lineup": lineup, "name": WorldPlayers.guild_name(g), "guild": g, "power": power})
	if sides.size() < 2:
		return {}
	return {"sides": sides, "ally": sides[0].lineup, "enemy": sides[1].lineup, "ally_name": sides[0].name, "enemy_name": sides[1].name,
		"ally_power": sides[0].power, "enemy_power": sides[1].power, "guilds": true, "ally_guild": sides[0].guild, "enemy_guild": sides[1].guild,
		"hero_in": hero_in}


## The `count` members of `guild` at Lv.100 who are furthest along at t (rank_point, the
## lower roster index on a tie).
static func best_members(guild: int, t: float, count: int) -> Array[int]:
	var ids := WorldPlayers.members_at(guild, t)
	var point := {}
	for i in ids:
		point[i] = WorldPlayers.rank_point(i, t)
	return _best_of(ids, point, count)


## The `count` best of `ids` by their rank points `point` (best_members' order).
static func _best_of(ids: Array[int], point: Dictionary, count: int) -> Array[int]:
	ids.sort_custom(func(a, b): return float(point[a]) > float(point[b]) or (float(point[a]) == float(point[b]) and a < b))
	ids.resize(mini(ids.size(), count))
	return ids


## A guild's war side at t: {ids: its world players, hero: whether the hero is on it}.
## `hero_point` >= 0 makes the hero (of this guild) a candidate with that rank point: it
## takes a place when it ranks among the GUILD_SIDE strongest (on the same point the hero
## goes first: a hero who has maxed everything always makes the side).
static func side_ids(guild: int, t: float, hero_point := -1.0) -> Dictionary:
	var ids := best_members(guild, t, GUILD_SIDE)
	var rank := hero_rank(guild, t, hero_point, ids)
	var hero := rank > 0 and rank <= GUILD_SIDE
	if hero and ids.size() >= GUILD_SIDE:
		ids.resize(GUILD_SIDE - 1)
	return {"ids": ids, "hero": hero}


## The hero's place (1 = strongest) in `guild` at t with rank point `hero_point`, among
## the members at Lv.100 (0 when it is no candidate). `best` may pass the top members
## already sorted (best_members) to skip the sort.
static func hero_rank(guild: int, t: float, hero_point: float, best: Array[int] = []) -> int:
	if hero_point < 0.0:
		return 0
	var ids := best if not best.is_empty() else best_members(guild, t, GUILD_SIDE)
	var rank := 1
	for i in ids:
		if WorldPlayers.rank_point(i, t) > hero_point:
			rank += 1
	if rank > ids.size() and ids.size() >= GUILD_SIDE:
		# Below the side: count everyone ahead for the screen's "#N".
		rank = 1
		for i in WorldPlayers.members_at(guild, t):
			if WorldPlayers.rank_point(i, t) > hero_point:
				rank += 1
	return rank


## The hero's progress as WorldPlayers.rank_point counts a world player's: Lv.1-100, the
## stars, the part of the next step done, the divine set worn (up to 1) and its enhancing
## (up to 1 at +10). -1 without a character.
static func hero_rank_point() -> float:
	if not Game.has_profile:
		return -1.0
	var level := int(Game.profile.level)
	var para := Game.paragon()
	var stars := int(para.level)
	var frac := 0.0
	if level < Game.MAX_LEVEL:
		frac = float(Game.profile.exp) / maxf(1.0, float(HeroStats.exp_to_next(level)))
	elif stars < Game.PARAGON_MAX:
		frac = float(para.get("exp", 0)) / maxf(1.0, float(HeroStats.star_need(stars)))
	var divine := 0
	var plus := 0
	var equip: Dictionary = Game.profile.get("equip", {})
	for slot in DivineGearData.SLOTS:
		var item: Variant = equip.get(slot)
		if item is Dictionary and String((item as Dictionary).get("collection", "")) == String(DivineGearData.COLLECTION):
			divine += 1
			plus += int((item as Dictionary).get("plus", 0))
	var n := float(DivineGearData.SLOTS.size())
	var after := minf(float(plus) / (n * 10.0), 1.0) if divine >= DivineGearData.SLOTS.size() else 0.0
	return float(level + stars) + clampf(frac, 0.0, 1.0) * 0.99 + float(divine) / n + after


## Why guild `guild` cannot meet `rival` at time t ("" when it can): a side has nobody at
## Lv.100 yet.
static func guild_war_blocked(guild: int, rival: int, t: float) -> String:
	for g in [guild, rival]:
		if WorldPlayers.members_at(g, t).is_empty():
			return "กิลด์ %s ยังไม่มีสมาชิกถึงเลเวล %d" % [WorldPlayers.guild_name(g), Game.GUILD_LEVEL]
	return ""


## A line-up as pool keys ("class|grade"): random classes and grades, no class more than
## MAX_SAME_CLASS times (`already` holds classes that are on the team before the draw, the
## hero's for our guild) and at least one support class among the team and `already`.
static func _pick_keys(rng: RandomNumberGenerator, classes: Array[StringName], count: int, already: Array) -> Array[String]:
	var keys: Array[String] = []
	var counts := {}
	var has_support := false
	for id in already:
		counts[id] = int(counts.get(id, 0)) + 1
		has_support = has_support or StringName(id) in SUPPORT_CLASSES
	# One random slot is reserved for support unless the draw has brought some by then
	# (a support class with room is always there: none has been drawn yet).
	var support_at := rng.randi() % count
	for slot in count:
		var id: StringName
		while true:
			id = SUPPORT_CLASSES[rng.randi() % SUPPORT_CLASSES.size()] if slot == support_at and not has_support else classes[rng.randi() % classes.size()]
			if int(counts.get(id, 0)) < MAX_SAME_CLASS:
				break
		has_support = has_support or id in SUPPORT_CLASSES
		counts[id] = int(counts.get(id, 0)) + 1
		var grade: int = GRADES[rng.randi() % GRADES.size()]
		keys.append("%s|%d" % [id, grade])
	return keys


## Line-up `keys` ("class|grade") moved toward `target` total power one grade change at a
## time (the change that closes the gap most), until no change helps: {keys, power}.
static func _tune_grades(pool: Dictionary, keys: Array[String], target: float) -> Dictionary:
	var out: Array[String] = keys.duplicate()
	var total := 0.0
	for key in out:
		total += float(pool[key].power)
	for step in out.size() * GRADES.size():
		var best_gap := absf(total - target)
		var best_slot := -1
		var best_key := ""
		var best_total := total
		for slot in out.size():
			var id := out[slot].get_slice("|", 0)
			var now := float(pool[out[slot]].power)
			for grade in GRADES:
				var key := "%s|%d" % [id, grade]
				var t := total - now + float(pool[key].power)
				if absf(t - target) < best_gap - 0.001:
					best_gap = absf(t - target)
					best_slot = slot
					best_key = key
					best_total = t
		if best_slot < 0:
			break
		out[best_slot] = best_key
		total = best_total
	return {"keys": out, "power": total}


## Fighters for a line-up of pool keys: each a copy of the pool's candidate with its own face.
static func _materialize(rng: RandomNumberGenerator, pool: Dictionary, keys: Array[String]) -> Array:
	var team: Array = []
	for key in keys:
		var copy: Dictionary = (pool[key] as Dictionary).duplicate(true)
		copy["look"] = FaceKit.random_look(rng)
		team.append(copy)
	return team


static func is_support(class_id: StringName) -> bool:
	return class_id in SUPPORT_CLASSES


static func grade_label(grade: int) -> String:
	return String(GRADE_NAMES.get(grade, "ชุด %d★" % grade))


## Gold for a finished war: a flat sum, 10,000,000 for a win and 500,000 for a loss.
const GOLD_WIN := 10000000
const GOLD_LOSS := 500000
static func gold_reward(won: bool) -> int:
	return GOLD_WIN if won else GOLD_LOSS


## A win also pays forge jewels: 10 pink jewels and 2 feathers. A loss pays gold only.
const WIN_JEWELS := {"pink": 10, "feather": 2}
## The winner that holds the castle at the end is paid more: 20 pink and 20 chaos jewels
## (and the feathers). A win with no castle held (decided on points) pays WIN_JEWELS.
const CASTLE_JEWELS := {"pink": 20, "chaos": 20, "feather": 2}
static func win_jewels(won: bool, castle_ours: bool) -> Dictionary:
	if not won:
		return {}
	return CASTLE_JEWELS if castle_ours else WIN_JEWELS


## War rations: the hero starts every war with this many war potions (+5,000 HP each),
## topped up from the bag, and what is left is handed back when the war ends. Eight
## rivals focus the hero more often than five did, so the ration grew with the guilds.
const SUPPLY_POTION := "hp_war"
const SUPPLY_COUNT := 40


## EXP (stars at Lv.100) for a won war; a lost one pays gold only.
static func exp_reward(level: int, won: bool) -> int:
	return int(HeroStats.exp_to_next(level) * 0.12) if won else 0


# --- Perf: the next round's sides worked out ahead (nothing here changes a result) ---

## The next league round's line-ups: {at, g (next guild to list), c (its next member to
## read), ids, next (next member whose forging to run on; -1 all done)}.
static var _ahead := {"at": -1, "g": 0, "c": 0, "ids": [], "next": 0}


## Works the next league round's sides out ahead, for about `budget` microseconds (Game
## calls it each frame): each guild's GUILD_SIDE strongest (its members' levels read a
## few at a time, a first read sums all their days played; then best_members) and their forging up to the round (WorldGear.advance, a stretch at a time), so the
## round's line-ups (roll_guild_war, GuildLeague.side_power) read gear that is a look-up
## instead of whole lives worked out in one frame (seconds on a cold world). The reads
## later give the very same results: only when the work is done changes. True when ready.
static func warm_sides(budget: int) -> bool:
	if WorldPlayers.size() <= 0:
		return true
	var at := GuildLeague.next_slot(WorldPresence.clock())
	if int(_ahead.at) != at:
		_ahead = {"at": at, "g": 0, "c": 0, "ids": [], "next": 0}
	elif int(_ahead.next) < 0:
		return true
	var until := Time.get_ticks_usec() + budget
	var guilds := GuildLeague.ids()
	while int(_ahead.g) < guilds.size():
		var g: int = guilds[int(_ahead.g)]
		if int(_ahead.c) == 0:
			_ahead["all"] = WorldPlayers.members(g)
		var all: Array[int] = _ahead.all
		if int(_ahead.c) == 0:
			_ahead["in"] = [] as Array[int]
			_ahead["pt"] = {}
		var side_in: Array[int] = _ahead["in"]
		var pts: Dictionary = _ahead["pt"]
		while int(_ahead.c) < all.size():
			var i := all[int(_ahead.c)]
			# Its Santa boxes first (SantaBox.prewarm: a long history a week at a time).
			if not SantaBox.prewarm(i, float(at), until):
				return false
			# Who is in the guild at the war and its rank point, a member a step (what
			# best_members reads, one read of its progress for both).
			if float(at) >= WorldPlayers.joined_at(i):
				var p := WorldPlayers.progress_at(i, float(at))
				if int(p.level) >= Game.GUILD_LEVEL:
					side_in.append(i)
					pts[i] = WorldPlayers.rank_point_of(p)
			_ahead.c = int(_ahead.c) + 1
			if Time.get_ticks_usec() >= until:
				return false
		(_ahead.ids as Array).append_array(_best_of(side_in, pts, GUILD_SIDE))
		_ahead.g = int(_ahead.g) + 1
		_ahead.c = 0
		return false
	var ids: Array = _ahead.ids
	while int(_ahead.next) < ids.size():
		var i := int(ids[int(_ahead.next)])
		if not WorldGear.advance(i, WorldPlayers.work_at(i, float(at)), until):
			return false
		_ahead.next = int(_ahead.next) + 1
	_ahead.next = -1
	return true
