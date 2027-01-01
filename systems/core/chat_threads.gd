class_name ChatThreads
extends RefCounted
## Conversations among the world players, made in the game (free, offline): whole talks
## (ChatTalks: an opener, the answers to that very line, a follow-up and a closing) cast
## with people online who can truly say their lines. The topic follows the opener's own
## state (topic_for): a newcomer asks how to start, a starred player talks of the field it
## stands in, the fox about to wake, ★500 gear, its luck at the forge, the season... Each
## player keeps one way to talk (persona, voice) and one word for itself (pronoun). A talk
## said lately waits its turn (note), and who promised one thing (a line's "{plan:x}") does
## not promise another for PLAN_KEEP seconds. WorldPresence says the lines (and keeps the
## rate readable, a talk whole or not at all); "guild" and "party" talks run among the
## hero's guild mates and party members.
##
## The players only say true things. A line names the real field, its boss and how that
## boss stands now (BossWorld), the speaker's level and stars, class, guild and God title;
## what it found, enhanced, forged or rode comes from its real gear and the last
## NEWS_WORLD_HOURS world hours of its gear events (WorldGear: news). A line may start with
## conditions on its speaker ("{god}", "{near}"... cond_ok, _holds), and a line whose
## placeholder has no real value for this speaker is never said; what is left is game
## knowledge read from the game's own constants (rule_vars), feelings, jokes and questions.

## Seconds before an answer (one types after the other).
const GAP := Vector2(1.8, 3.6)
## How often a line marked "said now and then" (ChatTalks) is said.
const MAYBE := 0.62
## A talk held in the last TALK_REST seconds is passed over while another can be held.
const TALK_REST := 1500.0
## Seconds a player keeps to what it promised ("{plan:fox}").
const PLAN_KEEP := 300.0
## How far back (world hours) a player's gear events still count as news.
const NEWS_WORLD_HOURS := 2.0

## Topics a guild or party chat may open (the world chat may open any).
const CHANNEL_TOPICS := {
	"guild": ["help", "war", "warback", "castle", "boss", "worldboss", "event", "god_done", "god_soon", "star", "abyss", "isle", "fox", "set", "chatur", "build", "aura",
		"enhance_ok", "enhance_fail", "greet", "drop", "mount", "wings", "maze", "xmas", "newyear", "chill", "travel", "town", "map"],
	"party": ["next", "drop", "joke", "chill", "boss", "worldboss", "event", "mount", "build", "pet", "skill", "enhance_ok", "enhance_fail", "wings", "xmas", "newyear", "town", "map"],
}
## The ways to talk (persona): each player has one, by its name, for good. A shop keeper's
## and a newcomer's words are their own (voice).
const PERSONAS: Array[String] = ["chatty", "shy", "veteran", "joker", "polite", "plain"]
## How often a line takes its speaker's own touch.
const VOICE_RATE := {"chatty": 0.4, "shy": 0.2, "veteran": 1.0, "joker": 0.25, "polite": 0.65, "plain": 0.0}
## A speaker below this level calls itself a newcomer.
const NEWBIE_LEVEL := 15
## A 250★ set piece of the four divine slots is forged from that slot's divine piece at
## this + (consumed) and a set core.
const SET_DIVINE_PLUS := 10
## The set pieces whose bonus (SetGearData.BONUS) the chat tells of.
const SET_BONUS_AT := 4
## Stars short of ★300 below which "still far" is true.
const FAR_STARS := 50
## The last stars to the God step ("almost there"), and how long after it one is a new God.
const GOD_NEAR := 50
const GOD_NEW := 20


## Real seconds the news window spans (NEWS_WORLD_HOURS on the world's clock).
static func window() -> float:
	return NEWS_WORLD_HOURS * 3600.0 / WorldPlayers.SPEED


## The world index of player state s, -1 when it is no world player (a test's stand-in
## with another name).
static func index_of_state(s: Dictionary) -> int:
	var i := int(s.get("index", -1))
	if i < 0 or i >= WorldPlayers.size() or String(WorldPlayers.entry(i).name) != String(s.get("name", "")):
		return -1
	return i


## What player i has and did lately at real time t (WorldGear): {gear, enhance_ok,
## enhance_fail, set_piece, divine_piece, wings_up, mount_up, drop (each the latest event
## of the window or {}), fails (failed tries in the window)}; {} for no world player.
static func news(i: int, t: float) -> Dictionary:
	if i < 0 or i >= WorldPlayers.size():
		return {}
	var w := window()
	var out := {"gear": WorldGear.gear(i, t), "fails": 0}
	for kind in ["enhance_ok", "enhance_fail", "set_piece", "divine_piece", "wings_up", "mount_up", "drop", "swap"]:
		out[kind] = {}
	for e in WorldGear.events(i, t - w, t, false):
		var kind := String(e.get("kind", ""))
		# A second Dragon God piece from the isle is a drop to talk of too (it wears the first).
		if kind == "spare":
			kind = "drop"
		if out.has(kind):
			out[kind] = e
		if kind == "enhance_fail":
			out.fails = int(out.fails) + 1
	# Its place in the maze race (MazeWar.chat_vars: {} when it is not in it).
	out["maze"] = MazeWar.chat_vars(i, t) if MazeWar.ai_on() else {}
	return out


## A slot's name in a line ("อาวุธ"), "ของ" for none.
static func slot_word(slot: String) -> String:
	return String(ItemData.SLOT_NAMES.get(slot, "ของ"))


## The opener's news as thread placeholders (only those it really has).
static func news_vars(n: Dictionary) -> Dictionary:
	var out := {}
	if n.is_empty():
		return out
	var ok: Dictionary = n.get("enhance_ok", {})
	if not ok.is_empty():
		out["%eslot"] = slot_word(String(ok.get("slot", "")))
		out["%efrom"] = str(int(ok.get("from", 0)))
		out["%eto"] = str(int(ok.get("to", 0)))
	var fail: Dictionary = n.get("enhance_fail", {})
	if not fail.is_empty():
		var from := int(fail.get("from", 0))
		var to := int(fail.get("to", from))
		out["%fslot"] = slot_word(String(fail.get("slot", "")))
		out["%ffrom"] = str(from)
		out["%fnext"] = str(from + 1)
		out["%flost"] = "ตกเหลือ +%d" % to if to < from else "เสียเพชรเปล่า"
		out["%fchance"] = str(int(round(ItemData.enhance_chance(from) * 100.0)))
		var cost := ItemData.enhance_cost({"plus": from})
		var names: PackedStringArray = []
		for id in ["purple", "pink", "chaos"]:
			if int(cost.get(id, 0)) > 0:
				names.append(String(ItemData.JEWELS[id].name))
		out["%fjewel"] = " ".join(names)
	if int(n.get("fails", 0)) >= 2:
		out["%fails"] = str(int(n.fails))
	var drop: Dictionary = n.get("drop", {})
	if not drop.is_empty() and String(drop.get("item", "")) != "":
		out["%drop"] = String(drop.item)
	var piece: Dictionary = n.get("set_piece", {})
	if not piece.is_empty():
		out["%newpiece"] = str(int(piece.get("to", 0)))
	var mount: Dictionary = n.get("mount_up", {})
	if not mount.is_empty():
		var g: Dictionary = n.get("gear", {})
		var name := String(mount.get("item", ""))
		if name == "":
			name = String((g.get("mount", {}) as Dictionary).get("name", ""))
		if name != "":
			if int(mount.get("from", 0)) <= 0:
				out["%mnew"] = name
			else:
				out["%mupname"] = name
				out["%muplv"] = str(int(mount.get("to", 1)))
	var wings: Dictionary = n.get("wings_up", {})
	if not wings.is_empty() and String(wings.get("item", "")) != "":
		out["%wingsnew"] = String(wings.item)
	return out


## The speaker's own gear as placeholders (%my...: only what it has).
static func my_vars(n: Dictionary) -> Dictionary:
	var out := {}
	if n.is_empty():
		return out
	var g: Dictionary = n.get("gear", {})
	var mount: Dictionary = g.get("mount", {})
	if not mount.is_empty() and String(mount.get("name", "")) != "":
		out["%mymount"] = String(mount.name)
		out["%mymountlv"] = str(int(mount.get("level", 1)))
	if int(g.get("set_pieces", 0)) > 0:
		out["%mypieces"] = str(int(g.set_pieces))
	var wings: Dictionary = g.get("wings", {})
	if int(wings.get("tier", 0)) > 0 and String(wings.get("name", "")) != "":
		out["%mywings"] = String(wings.name)
	if int(g.get("divine_pieces", 0)) >= DivineGearData.SLOTS.size() and int(g.get("divine_plus", 0)) > 0:
		out["%mydplus"] = str(int(g.divine_plus))
	if int(g.get("divine_pieces", 0)) > 0:
		out["%mydivine"] = str(int(g.divine_pieces))
	var drop: Dictionary = n.get("drop", {})
	if not drop.is_empty() and String(drop.get("item", "")) != "":
		out["%mydrop"] = String(drop.item)
	var weapon: Dictionary = g.get("weapon", {})
	if int(weapon.get("plus", 0)) > 0:
		out["%mywplus"] = str(int(weapon.plus))
		out["%myweap"] = String(weapon.get("name", ""))
	if int(g.get("chatur_pieces", 0)) > 0:
		out["%mychatur"] = str(int(g.chatur_pieces))
	var worn := set_words(g)
	if worn != "":
		out["%myset"] = worn
	# The maze race: the week's leader and the speaker's own place (MazeWar.standings).
	out.merge(n.get("maze", {}), true)
	return out


## The best two sets of gear g wears, in words ("ใส่ชุดเทวาลัย 4 ชิ้น กับจตุรเทพ 2 ชิ้น"), "" for none.
static func set_words(g: Dictionary) -> String:
	var parts: PackedStringArray = []
	for row: Array in [["heaven_pieces", "ชุดเทวาลัย"], ["chatur_pieces", ChaturGear.TAG], ["sky_pieces", "ชุดมังกรฟ้า"], ["divine_pieces", "ชุดเทพ"]]:
		if parts.size() < 2 and int(g.get(row[0], 0)) > 0:
			parts.append("%s %d ชิ้น" % [row[1], int(g[row[0]])])
	return "" if parts.is_empty() else "ใส่" + " กับ".join(parts)


static var _fixed := {}


## The rules that never change while the game runs, read off its constants once.
static func fixed_vars() -> Dictionary:
	if not _fixed.is_empty():
		return _fixed
	var steed := MountData.info("dark_steed")
	var out := {
		"%slots": str(ClassData.SLOTS), "%bslots": str(ClassData.BUFF_SLOTS),
		"%glow": str(EnhanceFx.GLOW_FROM), "%bodyfx": str(EnhanceFx.BODY_FROM), "%safeplus": str(ChatBrain.SAFE_PLUS),
		"%setbonusat": str(SET_BONUS_AT), "%weekjewel": str(int(WorldEvents.WEEKEND_JEWEL)), "%guilds": str(WorldPlayers.GUILDS.size()),
		"%maxstar": str(Game.PARAGON_MAX), "%gwback": str(Game.GW_CKPT_LIFETIME / 60),
		"%mountn": str(MountData.ALL.size()), "%mountmax": str(MountData.MAX_LEVEL), "%mountpct": MountData.chance_text("dark_steed").trim_suffix("%"),
		"%steed": String(steed.get("name", "")), "%steedmat": String(ItemData.JEWELS[MountData.mat_of("dark_steed")].name),
		"%foxmount": String(MountData.info(FoxLoot.MOUNT).get("name", "")),
		"%chatur": ChaturGear.TAG, "%chstar": str(ChaturGear.STARS), "%chzone": ChaturGear.ZONE_TITLE, "%chplus": str(ChaturGear.FORGE_PLUS),
		"%chforge": ChatFacts.pct(ChaturGear.FORGE_CHANCE), "%chcorew": str(int(ChaturGear.FORGE_CORES.weapon)), "%chcorea": str(int(ChaturGear.FORGE_CORES.armor)),
		"%chcoreg": str(int(ChaturGear.FORGE_CORES.wings)), "%chjewel": ChatFacts.pct(ChaturGear.CORE_CHANCE * WorldEvents.drop_multiplier(WorldPresence.clock())),
		"%chfull": str(ChaturSkillData.FULL), "%chcd": str(int(ChaturSkillData.CD)),
		"%umb": String(ClassData.get_class_data(&"parasol").get("name", "")),
		"%wbmin": str(WorldEvents.BOSS_LENGTH / 60), "%golden": WorldEvents.NAME_GOLDEN, "%goldevery": str(WorldEvents.GOLDEN_PERIOD / 60), "%goldmin": str(WorldEvents.GOLDEN_LENGTH / 60),
		"%mazename": MazeWar.TITLE, "%hallmin": str(GuildHallData.BUFF_TIME / 60), "%steward": GuildHallData.STEWARD,
		"%petfire": String(PetData.PETS.fire.name), "%petwater": String(PetData.PETS.water.name), "%petearth": String(PetData.PETS.earth.name),
		"%xmgift": ChatFacts.pct(Christmas.gift_chance(WorldPresence.clock())), "%xmboss": str(Christmas.GIFT_BOSS), "%xmneed": str(Christmas.COSTUME_PIECES), "%xmexp": ChatFacts.pct(Christmas.BONUS_EXP),
		"%x3exp": str(int(WorldEvents.FESTIVAL3_EXP)), "%x3drop": str(int(WorldEvents.FESTIVAL3_DROP)), "%x3until": Christmas.date_text(float(WorldEvents.FESTIVAL3_END) - 60.0), "%xmend": Christmas.date_text(float(Christmas.END) - 60.0),
		"%moonsafe": str(FoxMoves.MOON_SAFE), "%spiritheal": ChatFacts.pct(FoxShrineData.SPIRIT_HEAL),
	}
	for kind in ["claw", "tails", "rain", "beam", "spirits", "moon"]:
		out["%mv" + kind] = FoxMoves.title(kind)
	for skill in ClassData.pool(&"parasol"):
		if skill.has("beam"):
			out["%beam"] = String(skill.name)
			out["%beamsecs"] = str(int((skill.beam as Dictionary).get("secs", 0)))
			break
	out.merge(TownGuide.vars())
	_fixed = out
	return out


static func _clock(t: float) -> String:
	var s := WorldEvents.time_of_day(t)
	return "%02d:%02d" % [s / 3600, (s % 3600) / 60]


## What holds at time t alone: the world boss's place and minutes, the evening EXP's end.
static func now_vars(t: float) -> Dictionary:
	var out := {}
	var zone: Dictionary = ZoneData.get_zone(WorldEvents.boss_zone(t))
	var s := WorldEvents.time_of_day(t)
	var to_go := (WorldEvents.BOSS_START - s) / 60
	if to_go >= 1 and to_go <= BOSS_CALL:
		out["%wbin"] = str(to_go)
		out["%wbzone"] = String(zone.get("name", ""))
	var left := (WorldEvents.BOSS_START + WorldEvents.BOSS_LENGTH - s) / 60
	if s >= WorldEvents.BOSS_START and left >= 2:
		out["%wbleft"] = str(left)
		out["%wbzone"] = String(zone.get("name", ""))
	if WorldEvents.evening_exp(t):
		out["%expend"] = "%02d:%02d" % [WorldEvents.EXP_END / 3600, (WorldEvents.EXP_END % 3600) / 60]
	return out


## The world boss is talked of from this many minutes before it comes.
const BOSS_CALL := 25


## Game knowledge from the game's own constants, for the lines that state a rule.
static func rule_vars(t: float) -> Dictionary:
	# Its everyday monsters (the boss is named only by who hunts there).
	var abyss_mobs: Array = DrownedAbyssData.NORMALS
	var out := isle_vars()
	out.merge(fox_vars(t))
	out.merge(_rule_vars(t, abyss_mobs))
	out.merge(fixed_vars())
	out.merge(now_vars(t))
	return out


## What the chat knows of เกาะลอยฟ้าเทพมังกร, from the game's own constants: its name and
## gate, the way in (the field before it, when it has one), the owner's drop rates in
## percent, the fragments a costume takes and the rare dragon's schedule.
static func isle_vars() -> Dictionary:
	ZoneData.ensure()
	var out := {
		"%isle": SkyIsleData.TITLE,
		"%islestar": str(SkyIsleData.ENTRY_STAR),
		"%isleweapon": ISLE_WEAPON,
		"%islewings": ISLE_WINGS,
		"%dweapon": IsleLuck.percent(SkyIsleLoot.WEAPON_DROP),
		"%dwing": IsleLuck.percent(SkyIsleLoot.WING_DROP),
		"%dfrag": IsleLuck.percent(SkyIsleLoot.FRAGMENT_DROP),
		"%degg": IsleLuck.percent(SkyIsleLoot.EGG_DROP),
		"%fragneed": str(SkyIsleLoot.COSTUME_FRAGMENTS),
		"%rare": WorldEvents.NAME_RARE,
		"%raretimes": "%d-%d" % [WorldEvents.RARE_MIN, WorldEvents.RARE_MAX],
		"%raremin": str(WorldEvents.RARE_LENGTH / 60),
	}
	var prev := StringName(ZoneData.get_zone(SkyIsleData.ID).get("prev", &""))
	if prev != &"" and prev != &"town" and ZoneData.ZONES.has(prev):
		out["%isleprev"] = String(ZoneData.ZONES[prev].get("name", ""))
	return out


## What the chat knows of the nine-tailed fox at time t, from the game's own constants: its
## map and gate, its hours, the orb and the mount made of it. %foxin (minutes to go) only in
## the last FOX_CALL minutes before it wakes, %foxleft only while it is awake.
const FOX_CALL := 30

static func fox_vars(t: float) -> Dictionary:
	var w := FoxShrineData.window_at(t)
	var s := WorldEvents.time_of_day(float(w.from))
	var out := {
		"%fox": FoxShrineData.BOSS_NAME,
		"%foxzone": FoxShrineData.TITLE,
		"%foxstar": str(FoxShrineData.ENTRY_STAR),
		"%foxevery": str(FoxShrineData.PERIOD / 3600),
		"%foxmin": str(FoxShrineData.LENGTH / 60),
		"%foxtime": "%02d:%02d" % [s / 3600, (s % 3600) / 60],
		"%foxorb": FoxLoot.orb_name(),
		"%foxorbs": str(FoxLoot.ORBS),
		"%foxtop": str(FoxLoot.RANK_ORBS.size()),
		"%foxodds": MountData.chance_text(FoxLoot.MOUNT).trim_suffix("%"),
		"%foxpiece": FoxLoot.pct(minf(0.95, FoxLoot.PIECE_CHANCE * WorldEvents.drop_multiplier(WorldPresence.clock()))),
	}
	var to_go := FoxShrineData.opens_in(t) / 60.0
	if to_go >= 1.0 and to_go <= float(FOX_CALL):
		out["%foxin"] = str(int(to_go))
	var left := int((float(w.until) - t) / 60.0)
	if t >= float(w.from) and left >= 2:
		out["%foxleft"] = str(left)
	return out


## The Dragon God's gear as the chat calls it (the pieces' own names differ by class).
const ISLE_WEAPON := "อาวุธเทพมังกร"
const ISLE_WINGS := "ปีกเทพมังกร"


static func _rule_vars(t: float, abyss_mobs: Array) -> Dictionary:
	return {
		"%abyss": DrownedAbyssData.TITLE,
		"%abyssstar": str(DrownedAbyssData.ENTRY_STAR),
		"%lotus": DivineRegionData.TITLE,
		"%setdivplus": str(SET_DIVINE_PLUS),
		"%deepmob": String(DrownedAbyssData.MONSTERS[abyss_mobs[absi(int(t)) % abyss_mobs.size()]].name),
		"%godstars": str(JobData.GOD_STARS),
		"%godfee": _thousands(int(JobData.TIER_COSTS[JobData.GOD_ADV - 1])),
		"%wbtime": "%02d:%02d" % [WorldEvents.BOSS_START / 3600, (WorldEvents.BOSS_START % 3600) / 60],
		"%expname": WorldEvents.NAME_EXP,
		"%exptime": "%02d:00-%02d:00" % [WorldEvents.EXP_START / 3600, WorldEvents.EXP_END / 3600],
		"%wartime": GuildLeague.clock_text(GuildLeague.next_slot(t)),
		"%regmin": str(GuildLeague.REGISTER_CLOSE / 60),
		"%warin": str(maxi(1, int(ceil((float(GuildLeague.call_slot(t)) - t) / 60.0)))),
		"%regleft": str(maxi(1, int(ceil((float(GuildLeague.call_slot(t) - GuildLeague.REGISTER_CLOSE) - t) / 60.0)))),
		"%setstars": str(SetGearData.STARS),
		"%setmax": str(SetGearData.SLOTS.size()),
		"%setbonus": str(int(round(float(SetGearData.BONUS[SET_BONUS_AT].atk) * 100.0))),
		"%craft": str(int(round(SetGearData.CRAFT_CHANCE * 100.0))),
		"%coreodds": str(snappedf(DrownedAbyssData.SET_CORE_DROP * 100.0, 0.01)),
		"%jewelx": str(int(round(float(DrownedAbyssData.JEWEL_DROP.purple) / float(ItemData.JEWEL_DROP.purple)))),
		"%pbonus": str(int(round(Game.PARTY_EXP_BONUS * 100.0))),
		"%wingdrop": str(ItemData.WING_DROP_LEVEL),
		"%starwing": str(StarWingData.REQUIRED_STARS),
		"%drake": String(MountData.info("fire_drake").get("name", "")),
	}


static func _thousands(n: int) -> String:
	var s := str(n)
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return s + out


## The topic player state s opens on `channel`, picked by its own state, its news (news:
## the news topics only with a real event) and rng.
static func topic_for(channel: String, s: Dictionary, rng: RandomNumberGenerator, n := {}) -> String:
	var level := int(s.get("level", 1))
	var stars := int(s.get("stars", 0)) if level >= Game.MAX_LEVEL else 0
	var guild := int(s.get("guild", 0))
	var g: Dictionary = n.get("gear", {})
	var now := WorldPresence.clock()
	var weights := {"greet": 0.7, "joke": 0.8, "chill": 0.5, "event": 0.4, "worldboss": 0.3, "pet": 0.3, "aura": 0.3, "skill": 0.4,
		"parasol": 0.7 if String(s.get("class", "")) == "parasol" else 0.4, "travel": 0.4, "build": 0.4, "town": 0.5}
	if not (n.get("drop", {}) as Dictionary).is_empty():
		weights["drop"] = 1.2
	if level < Game.MAX_LEVEL or stars < Game.PARAGON_MAX:
		weights["party"] = 1.4
	if level < 60:
		weights["level"] = 1.3
	if level < NEWBIE_LEVEL:
		weights["newbie"] = 1.6
	if level >= Game.MAX_LEVEL:
		weights["star"] = 0.7
		weights["castle"] = 0.3
	if WorldEvents.evening_exp(now) or WorldEvents.is_weekend(now):
		weights["event"] = 0.9
	var called_boss := now_vars(now).has("%wbzone")
	if called_boss and level >= 20:
		weights["worldboss"] = 1.8
	if Christmas.on(now):
		weights["xmas"] = 1.6
		if Christmas.new_year_on(now) or Christmas.countdown_on(now):
			weights.erase("xmas")
			weights["newyear"] = 2.6
	if level >= 8:
		weights["boss"] = 1.3
	if not (n.get("enhance_fail", {}) as Dictionary).is_empty():
		weights["enhance_fail"] = 0.8
	if not (n.get("enhance_ok", {}) as Dictionary).is_empty():
		weights["enhance_ok"] = 0.8
	if level >= 35:
		weights["mount"] = 0.7 + (0.5 if not (n.get("mount_up", {}) as Dictionary).is_empty() else 0.0)
	if not (n.get("wings_up", {}) as Dictionary).is_empty():
		weights["wings"] = 0.8
	elif int((g.get("wings", {}) as Dictionary).get("tier", 0)) > 0:
		weights["wings"] = 0.2
	if stars >= JobData.GOD_STARS:
		weights["god_done"] = 1.2 if stars < ChaturGear.STARS else 0.7
	elif stars >= 200:
		weights["god_soon"] = 1.0
	elif level >= Game.MAX_LEVEL:
		weights["god_soon"] = 0.3
	if stars >= JobData.GOD_STARS:
		weights["mentor"] = 0.4
	if stars >= 150:
		weights["abyss"] = 1.0 if stars < ChaturGear.STARS else 0.6
	if stars >= ChaturGear.STARS:
		weights["chatur"] = 1.5
	if stars >= SkyIsleData.ENTRY_STAR:
		weights["isle"] = 1.3 if String(s.get("place", "")) == String(SkyIsleData.ID) else 0.9
	elif stars >= 250:
		weights["isle"] = 0.4
	# The nine-tailed fox: talked of most as it is about to wake and while it is awake.
	if stars >= FoxShrineData.ENTRY_STAR:
		weights["fox"] = 2.0 if FoxShrineData.opens_in(WorldPresence.clock()) <= FOX_CALL * 60.0 else 0.5
	elif stars >= 250:
		weights["fox"] = 0.2
	if stars >= 200 or int(g.get("set_pieces", 0)) > 0:
		weights["set"] = 0.8 + (0.4 if not (n.get("set_piece", {}) as Dictionary).is_empty() else 0.0)
	# The guild war's talk (recruiting, the call) only in the CALL_AHEAD minutes before a
	# round (GuildLeague.call_slot): never for a round that is over or hours away.
	var called := GuildLeague.call_slot(WorldPresence.clock()) >= 0
	if guild > 0 and called:
		weights["war"] = 0.9
	if guild > 0:
		weights["warback"] = 0.2
	if not (n.get("maze", {}) as Dictionary).is_empty():
		weights["maze"] = 1.0 + (0.6 if String(s.get("place", "")) == String(MazeWar.ID) else 0.0)
	# The map plan's maps, points and events; more while it is at an event.
	if cond_ok("mapopen", s, n) and String(s.get("doing", "")) in ["hunt", "boss"]:
		weights["map"] = 1.8 if cond_ok("evhere", s, n) or not (n.get("swap", {}) as Dictionary).is_empty() else 0.8
	if channel == "guild":
		weights["help"] = 1.0
		weights["castle"] = 0.9
		if guild > 0 and called:
			weights["war"] = 1.8
	if channel == "party":
		weights["next"] = 1.6
	if CHANNEL_TOPICS.has(channel):
		for key in weights.keys():
			if not (CHANNEL_TOPICS[channel] as Array).has(key):
				weights.erase(key)
		if weights.is_empty():
			return String(CHANNEL_TOPICS[channel][0])
	var total := 0.0
	for key in weights:
		total += float(weights[key])
	var r := rng.randf() * total
	for key in weights:
		r -= float(weights[key])
		if r <= 0.0:
			return String(key)
	return String(weights.keys()[0])


## The talks said lately ({talk id: chat clock}), the ways of saying a line ({raw line: chat
## clock}) and what players promised ({index: {plan, at}}): note, resting, may_plan.
static var _held := {}
static var _raw_said := {}
static var _plans := {}


## Takes down a conversation that is being held (WorldPresence): its talk rests for
## TALK_REST seconds, each speaker keeps its promise for PLAN_KEEP. `lines`: make's, each
## with "pick" (the option said).
static func note(lines: Array, people: Array) -> void:
	var now := WorldPresence.chat_clock()
	for line in lines:
		_held[String(line.talk)] = now
		var k := int(line.get("pick", 0))
		if k < 0 or k >= (line.raw as Array).size():
			continue
		_raw_said[String(line.raw[k])] = now
		var plan := plan_of(String(line.raw[k]))
		var i := int((people[int(line.who)] as Dictionary).get("index", -1))
		if plan != "" and i >= 0:
			_plans[i] = {"plan": plan, "at": now}


## Seconds since talk `id` was held (INF: not in this run).
static func rested(id: String) -> float:
	return WorldPresence.chat_clock() - float(_held[id]) if _held.has(id) and WorldPresence.chat_clock() >= float(_held[id]) else INF


## Seconds since the raw line (ChatTalks) was said by anyone (INF: not in this run).
static func raw_age(raw: String) -> float:
	return WorldPresence.chat_clock() - float(_raw_said[raw]) if _raw_said.has(raw) and WorldPresence.chat_clock() >= float(_raw_said[raw]) else INF


## What player i promised in the last PLAN_KEEP seconds ("fox", "boss", "war"...), "".
static func plan_for(i: int) -> String:
	var p: Dictionary = _plans.get(i, {})
	var now := WorldPresence.chat_clock()
	return String(p.plan) if not p.is_empty() and now >= float(p.at) and now - float(p.at) <= PLAN_KEEP else ""


## The promise a raw line makes ("{foxgo,plan:fox}..." -> "fox"), "" for none.
static func plan_of(raw: String) -> String:
	var at := raw.find("plan:")
	if at < 0 or not raw.begins_with("{"):
		return ""
	return raw.substr(at + 5).split("}")[0].split(",")[0]


## Forgets the talks, promises and wordings (tests).
static func reset() -> void:
	_held.clear()
	_raw_said.clear()
	_plans.clear()
	_rivals.clear()


## A conversation on `channel` among `people` (player states, people[0] opens it): its
## lines in order, [{who (index in people), to (index it speaks to, -1 for all), options
## (texts to say), raw (each option's line in ChatTalks), delay (seconds after the line
## before), topic, talk (the talk's id)}]; every line has something true to say. ctx:
## {online, names, topic (to force one; a news topic without its news falls back to one of
## the opener's own), t (real time, WorldPresence.clock() by default), news (the opener's,
## tests), vars (facts of a forced topic), open_lines (a stall keeper's calls)}.
static func make(channel: String, people: Array, rng: RandomNumberGenerator, ctx := {}) -> Array[Dictionary]:
	var none: Array[Dictionary] = []
	if people.is_empty():
		return none
	var t := float(ctx.get("t", -1.0))
	if t < 0.0:
		t = WorldPresence.clock()
	var opener: Dictionary = people[0]
	var opener_news: Dictionary = ctx.get("news", news(index_of_state(opener), t))
	var cast := {"people": people, "t": t, "news": {0: opener_news}, "reps": {}, "vars": thread_vars(opener, rng, ctx, opener_news, t),
		"calls": ctx.get("open_lines", [])}
	var tried := {}
	var spare: Array[Dictionary] = []
	for n in 9:
		var topic := String(ctx.get("topic", "")) if n == 0 else topic_for(channel, opener, rng, opener_news)
		if tried.has(topic) or not ChatTalks.has(topic):
			continue
		tried[topic] = true
		if topic == "castle" and not (cast.vars as Dictionary).has("%king"):
			(cast.vars as Dictionary).merge(king_vars(t))
		var talks: Array = ChatTalks.of(topic).duplicate()
		_shuffle(talks, rng)
		var forced := n == 0
		# Those not held lately first.
		talks.sort_custom(func(x, y): return rested(String(x.id)) >= TALK_REST and rested(String(y.id)) < TALK_REST)
		for talk in talks:
			var fresh := rested(String(talk.id)) >= TALK_REST
			if not fresh and not forced and not spare.is_empty():
				break
			var lines := _hold(topic, talk, cast, rng)
			if lines.is_empty():
				continue
			if fresh or forced:
				return lines
			spare = lines
			break
	if spare.is_empty():
		# Nothing of its own fits: a word anyone can say.
		for talk in ChatTalks.of("greet"):
			spare = _hold("greet", talk, cast, rng)
			if not spare.is_empty():
				break
	return spare


## The guild holding the castle now (%king), {} when none does. A whole season of wars is
## worked out for it the first time: only the talk that names it reads it.
static func king_vars(t: float) -> Dictionary:
	var king := ChatFacts.castle_king(t)
	return {"%king": WorldPlayers.guild_name(king)} if king > 0 else {}


## `talk` cast with the people of `cast` and filled in, [] when it cannot be held truthfully.
static func _hold(topic: String, talk: Dictionary, cast: Dictionary, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var people: Array = cast.people
	var first: Dictionary = (talk.lines as Array)[0]
	var alone := people.size() < 2
	# (the opener speaks first: without a true opening there is no talk)
	if _says(first, 0, -1, {"a": 0}, cast).is_empty():
		return out
	var who := {"a": 0}
	if not alone:
		var order: Array = range(1, people.size())
		_shuffle(order, rng)
		if not _cast_roles(talk, (talk.roles as Array).filter(func(r): return r != "a"), order, who, cast):
			return out
		# Someone for the lines said now and then, when there is anyone left.
		for line in talk.lines:
			if who.has(line.who):
				continue
			for k in order:
				if not who.values().has(k) and not _says(line, k, 0, who, cast).is_empty():
					who[line.who] = k
					break
	var last := 0
	var said_above := true
	for line: Dictionary in talk.lines:
		var sure: bool = not line.maybe and not line.after
		var k := int(who.get(line.who, -1))
		var skip := (k < 0) or (bool(line.after) and not said_above) or (bool(line.maybe) and rng.randf() >= MAYBE)
		if skip and not sure:
			said_above = false
			continue
		var to := -1
		if String(line.to) != "":
			to = int(who.get(line.to, -1))
		elif k != 0:
			to = 0
		elif not out.is_empty():
			to = last
		var options := [] if skip else _says(line, k, to, who, cast)
		if options.is_empty():
			if sure:
				return [] as Array[Dictionary]
			said_above = false
			continue
		_shuffle(options, rng)
		var me: Dictionary = people[k]
		var plain: bool = String(line.say[0]) == "%call"
		out.append({"who": k, "to": to, "options": options.map(func(o): return String(o[0]) if plain else voice(String(o[0]), me, rng, String(o[1]))),
			"raw": options.map(func(o): return o[1]), "delay": 0.0 if out.is_empty() else rng.randf_range(GAP.x, GAP.y), "topic": topic, "talk": talk.id})
		said_above = true
		if k != 0:
			last = k
		if alone:
			return out
	return out


## Finds a person for each of `roles` who can say all its sure lines (the first that fits,
## in `order`).
static func _cast_roles(talk: Dictionary, roles: Array, order: Array, who: Dictionary, cast: Dictionary) -> bool:
	if roles.is_empty():
		# The opener's own sure lines hold too.
		return (talk.lines as Array).all(func(l): return l.who != "a" or l.maybe or l.after or not _says(l, 0, int(who.get("b", 0)), who, cast).is_empty())
	var role: String = roles[0]
	for k in order:
		if who.values().has(k):
			continue
		if (talk.lines as Array).all(func(l): return l.who != role or l.maybe or l.after or not _says(l, k, 0, who, cast).is_empty()):
			who[role] = k
			if _cast_roles(talk, roles.slice(1), order, who, cast):
				return true
			who.erase(role)
	return false


## What person k can truly say for `line` to person `to` (-1: everyone): [[text, raw]].
static func _says(line: Dictionary, k: int, to: int, who: Dictionary, cast: Dictionary) -> Array:
	var out: Array = []
	var people: Array = cast.people
	var me: Dictionary = people[k]
	if not (cast.news as Dictionary).has(k):
		cast.news[k] = news(index_of_state(me), float(cast.t))
	var mine: Dictionary = cast.news[k]
	if not (cast.reps as Dictionary).has(k):
		cast.reps[k] = person_vars(me, mine)
	var pair := {}
	if to >= 0:
		var them: Dictionary = people[to]
		if not (cast.news as Dictionary).has(to):
			cast.news[to] = news(index_of_state(them), float(cast.t))
		if not (cast.reps as Dictionary).has(to):
			cast.reps[to] = person_vars(them, cast.news[to])
		pair = _pair_vars(cast.reps[k], cast.reps[to], String(them.get("name", "")))
	for role in who:
		pair["%" + String(role)] = String((people[int(who[role])] as Dictionary).get("name", ""))
	for raw: String in line.say:
		if raw == "%call":
			for call in cast.calls:
				out.append([String(call), raw])
			continue
		var text := raw
		var ok := true
		while ok and text.begins_with("{"):
			var close := text.find("}")
			for cond in text.substr(1, close - 1).split(","):
				ok = ok and _holds(String(cond), me, mine, people[0], cast)
			text = text.substr(close + 1)
		if not ok:
			continue
		text = _apply(text, [pair, cast.reps[k], cast.vars])
		if text != "":
			out.append([text, raw])
	return out


## The one it speaks to, as placeholders (%to, %lvto, %jobto, %tostat, %tonext, %tonextlv,
## %toskill) and what the two make of each other's weapons (%cmpw).
static func _pair_vars(me: Dictionary, them: Dictionary, name: String) -> Dictionary:
	var out := {"%to": name if name != "" else "เพื่อน"}
	for row: Array in [["%lvto", "%lv"], ["%jobto", "%job"], ["%tostat", "%mystat"], ["%tonext", "%nextname"], ["%tonextlv", "%nextlv"], ["%toskill", "%mychskill"]]:
		if them.has(row[1]):
			out[row[0]] = them[row[1]]
	if me.has("%mywplus") and them.has("%mywplus"):
		var gap := int(them["%mywplus"]) - int(me["%mywplus"])
		out["%cmpw"] = "โห %s นำไปแล้ว" % name if gap > 0 else "เท่ากันเลย 555 สูสีมาก" if gap == 0 else "อีกนิดเดียวก็ทันแล้ว %s สู้ ๆ" % name
	return out


## The highest-starred hunting field a player may enter (its ★ gate), the field of its level
## below Lv.100: where it is sent when it asks.
static func fit_zone(level: int, stars: int) -> StringName:
	if level >= Game.MAX_LEVEL:
		if stars >= UnderworldData.ENTRY_STAR:
			return UnderworldData.ID
		if stars >= HeavenRealmData.ENTRY_STAR:
			return HeavenRealmData.ID
	return WorldPlayers.home_field(level, stars, WorldPresence.clock())


## What a thread keeps the same from line to line: the opener's field and its boss, its
## news (news_vars), the next mount's material, the game's rules...
static func thread_vars(s: Dictionary, rng: RandomNumberGenerator, ctx := {}, n := {}, t := -1.0) -> Dictionary:
	if t < 0.0:
		t = WorldPresence.clock()
	var level := int(s.get("level", 1))
	var stars := int(s.get("stars", 0)) if level >= Game.MAX_LEVEL else 0
	ZoneData.ensure()
	# The field it is in (from ★200 the abyss or the sanctum, a session each), else the
	# one that fits it.
	var here := StringName(s.get("place", ""))
	var field_id := here if here != &"" and here != &"town" else WorldPlayers.home_field(level, stars, t)
	var field: Dictionary = ZoneData.get_zone(field_id)
	var boss := ""
	var respawn := 0.0
	if field.has("boss"):
		boss = String(MonsterData.get_monster(StringName(field.boss.monster)).get("name", ""))
		respawn = float(field.boss.get("respawn", 0.0))
	var names: Array = ctx.get("names", [])
	var out := rule_vars(t)
	out["%field"] = String(field.get("name", "สนาม"))
	out["%boss"] = boss if boss != "" else "บอสสนาม"
	if respawn > 0.0:
		out["%respawn"] = str(maxi(1, int(round(respawn / 60.0))))
	out["%online"] = str(int(ctx.get("online", 0))) if int(ctx.get("online", 0)) > 0 else "หลาย"
	out["%name2"] = String(names[rng.randi() % names.size()]) if not names.is_empty() else "เพื่อน"
	out["%setname"] = String((n.get("gear", {}) as Dictionary).get("set_name", SetGearData.set_label(String(s.get("job", s.get("class", "warrior"))))))
	# The material a mount keeper gathers: its own mount's, while there is a level left (a
	# rare drop: not the fox's orb, which is certain).
	var ride: Dictionary = (n.get("gear", {}) as Dictionary).get("mount", {})
	var ride_id := String(ride.get("id", ""))
	if MountData.exists(ride_id) and not MountData.sure(ride_id) and int(ride.get("level", 0)) < MountData.MAX_LEVEL:
		out["%mat"] = String(ItemData.JEWELS[MountData.mat_of(ride_id)].name)
	out.merge(news_vars(n), true)
	out["%fit"] = String(ZoneData.get_zone(fit_zone(level, stars)).get("name", ""))
	for tier in [50, 100, 150, 200, SetGearData.STARS, Star350Gear.STARS, Star500Gear.STARS]:
		if stars < tier:
			out["%nexttier"] = str(tier)
			break
	# How the field's boss stands now: who brought it down, the minutes till it is back.
	out["_boss"] = ""
	if respawn > 0.0 and BossWorld.has_boss(field_id):
		var b := BossWorld.state(field_id, t)
		out["_boss"] = "up" if bool(b.alive) else "down"
		if not bool(b.alive):
			# (The one who brought it down does not tell of coming too late for it.)
			if BossWorld.killer_text(b) != "" and String(b.get("killer", "")) != String(s.get("name", "")):
				out["%bosskiller"] = BossWorld.killer_text(b)
			var to_go := float(b.respawn_at) - t
			if to_go >= 25.0:
				out["%bossin"] = str(maxi(1, int(round(to_go / 60.0))))
	var war_at := GuildLeague.next_slot(t)
	out["%warnext"] = GuildLeague.clock_text(war_at)
	# A stall keeper's place in the market and what it has for sale now.
	var keeper := index_of_state(s)
	if keeper >= 0 and String(s.get("doing", "")) == "stall":
		out["%stallat"] = ChatTrade.where_text(keeper)
		var goods := ChatFacts.stall(keeper, t)
		if goods != "":
			out["%mystock"] = goods
	# A forced topic's own facts (WorldPresence: a jackpot's item and rate).
	out.merge(ctx.get("vars", {}), true)
	return out


## What a speaker says of itself, as placeholders: its name for itself (%i), its polite word
## (%kha, %ka in a question), level, class, guild, place, gear (my_vars), what its class
## leans on (%mystat) and its next skill (%nextname %nextlv %nextin).
static func person_vars(me: Dictionary, mine := {}) -> Dictionary:
	var level := int(me.get("level", 1))
	var stars := int(me.get("stars", 0)) if level >= Game.MAX_LEVEL else 0
	var cls := StringName(me.get("class", ClassData.DEFAULT))
	var guild := int(me.get("guild", 0))
	var girl := int(me.get("gender", 0)) == 1
	var rep := {"%me": String(me.get("name", "")), "%i": pronoun(me), "%kha": "ค่ะ" if girl else "ครับ", "%ka": "คะ" if girl else "ครับ"}
	rep["%lv"] = "Lv.%d%s" % [level, " ★%d" % stars if stars > 0 else ""]
	rep["%mystars"] = str(stars)
	rep["%job"] = String(ClassData.get_class_data(cls).get("name", ""))
	rep["%myjob"] = rep["%job"]
	rep["%mystat"] = StatBuild.main_stat(cls).to_upper()
	rep["%god"] = JobData.god_name(cls if cls != ClassData.LEGACY else ClassData.DEFAULT)
	rep["%left"] = str(maxi(1, JobData.GOD_STARS - stars))
	var mine_name := WorldPlayers.guild_name(guild)
	rep["%guild"] = mine_name if mine_name != "" else "กิลด์เรา"
	rep["%rival"] = WorldPlayers.guild_name(_rival(guild)) if guild > 0 else "อีกกิลด์"
	var place := StringName(me.get("place", ""))
	rep["%zone"] = "หมู่บ้าน" if place == &"town" or place == &"" else String(ZoneData.get_zone(place).get("name", "สนาม"))
	if ChaturSkillData.NAMES.has(cls):
		rep["%mychskill"] = String(ChaturSkillData.NAMES[cls])
	var next := next_skill(cls, level)
	if not next.is_empty():
		rep["%nextname"] = "สกิล" + String(next.name)
		rep["%nextlv"] = str(int(next.level))
		rep["%nextin"] = str(int(next.level) - level)
	rep.merge(my_vars(mine), true)
	# The map it is in, its points and events, from the map plan's opening on.
	rep.merge(ChatMaps.vars(me, mine, WorldPresence.clock()), true)
	return rep


static var _rivals := {}


## Whom `guild` meets next (GuildLeague.next_rival, dear to work out), kept for a minute.
static func _rival(guild: int) -> int:
	var key := "%d|%d" % [guild, int(GuildLeague.now() / 60.0)]
	if not _rivals.has(key):
		if _rivals.size() > 32:
			_rivals.clear()
		_rivals[key] = GuildLeague.next_rival(guild)
	return int(_rivals[key])


## The next skill of class `cls` past `level` ({name, level}), {} when it has them all.
static func next_skill(cls: StringName, level: int) -> Dictionary:
	var best := {}
	for skill in ClassData.pool(cls):
		var at := int(skill.get("level", 0))
		if skill.has("star") or skill.has("ascend") or at <= level or at > Game.MAX_LEVEL:
			continue
		if best.is_empty() or at < int(best.level):
			best = {"name": skill.name, "level": at}
	return best


## The word player s says for itself, the same one always.
static func pronoun(s: Dictionary) -> String:
	var words: Array = ["เรา", "ฉัน"] if int(s.get("gender", 0)) == 1 else ["ผม", "เรา"]
	return words[absi(hash(String(s.get("name", "")) + "|i")) % words.size()]


## The way player s talks (PERSONAS), the same one always.
static func persona(s: Dictionary) -> String:
	return PERSONAS[absi(hash(String(s.get("name", "")) + "|persona")) % PERSONAS.size()]


## `line` with every placeholder of `rep` put in (a whole placeholder only, so %n never
## eats %newpiece), "" when a placeholder is left with no value.
static func apply(line: String, rep: Dictionary) -> String:
	return _apply(line, [rep])


## The same looking through several tables, the first that has the word.
static func _apply(line: String, reps: Array) -> String:
	var out := ""
	var at := 0
	for m in _placeholder().search_all(line):
		var key := m.get_string()
		var value: Variant = null
		for rep: Dictionary in reps:
			value = rep.get(key)
			if value != null:
				break
		if value == null:
			return ""
		var word := String(value)
		out += line.substr(at, m.get_start() - at)
		at = m.get_end()
		if word == "":
			continue
		# Written as Thai is: no gap between two Thai words of a clause (names keep theirs), one
		# between Thai and a Latin name.
		if out != "" and _thai(out.unicode_at(out.length() - 1)) and _latin(word.unicode_at(0)):
			out += " "
		out += word
		if at < line.length():
			var next := line.unicode_at(at)
			if _latin(word.unicode_at(word.length() - 1)) and _thai(next):
				out += " "
			elif next == 32 and at + 1 < line.length() and _thai(line.unicode_at(at + 1)) and _thai(word.unicode_at(word.length() - 1)) and not SPACED.has(key):
				at += 1
	return out + line.substr(at)


## Placeholders that keep the space after them: people's names and names with spaces in them.
const SPACED: Array[String] = ["%to", "%a", "%b", "%c", "%d", "%me", "%name2", "%leader", "%boss", "%bosskiller", "%mzlead", "%king", "%guild", "%rival", "%deepmob",
	"%kha", "%ka", "%expname", "%drop", "%mydrop", "%mystock", "%myset", "%cmpw", "%flost"]


static func _thai(c: int) -> bool:
	return c >= 0x0E01 and c <= 0x0E4E


static func _latin(c: int) -> bool:
	return (c >= 65 and c <= 90) or (c >= 97 and c <= 122)


static var _rx: RegEx


static func _placeholder() -> RegEx:
	if _rx == null:
		_rx = RegEx.new()
		_rx.compile("%[a-z][a-z0-9]*")
	return _rx


## Whether condition `cond` of a talk's line holds for speaker `me` (news `mine`) in the
## talk of `opener`: the talk's own ones, then the speaker's (cond_ok). same / away (in the
## opener's place or not), near (the same field), samejob, bossup / bossdown (the opener's
## field boss stands / was just brought down), plan:x (free to promise x), glowseen (someone
## else in the talk glows), beamseen (a parasol with its beam stands here), and of the opener:
## oksafe / okluck (its + came on a sure try or on luck), okweap (on its weapon), setpart /
## setwhole (its set after the piece it tells of), godnear (its last stars to the God step).
static func _holds(cond: String, me: Dictionary, mine: Dictionary, opener: Dictionary, cast: Dictionary) -> bool:
	var place := String(me.get("place", ""))
	var there := String(opener.get("place", ""))
	match cond:
		"same":
			return place != "" and place == there
		"away":
			return place != "" and there != "" and place != there
		"near":
			return place != "" and place != "town" and place == there
		"samejob":
			return String(me.get("class", "")) == String(opener.get("class", ""))
		"bossup":
			return String((cast.vars as Dictionary).get("_boss", "")) == "up"
		"bossdown":
			return String((cast.vars as Dictionary).get("_boss", "")) == "down"
		"glowseen", "beamseen":
			for k in (cast.people as Array).size():
				var other: Dictionary = cast.people[k]
				if int(other.get("index", -1)) == int(me.get("index", -1)):
					continue
				if cond == "beamseen":
					if place != "" and String(other.get("place", "")) == place and cond_ok("beam", other, {}):
						return true
					continue
				if not (cast.news as Dictionary).has(k):
					cast.news[k] = news(index_of_state(other), float(cast.t))
				if cond_ok("glow", other, cast.news[k]):
					return true
			return false
		"oksafe", "okluck", "okweap":
			var ok: Dictionary = (cast.news[0] as Dictionary).get("enhance_ok", {})
			if cond == "okweap":
				return String(ok.get("slot", "")) == "weapon"
			return not ok.is_empty() and (int(ok.get("to", 0)) <= ChatBrain.SAFE_PLUS) == (cond == "oksafe")
		"setpart", "setwhole":
			var piece: Dictionary = (cast.news[0] as Dictionary).get("set_piece", {})
			return not piece.is_empty() and (int(piece.get("to", 0)) >= SetGearData.SLOTS.size()) == (cond == "setwhole")
		"godnear":
			return cond_ok("waiting", opener, {}) and int(opener.get("stars", 0)) >= JobData.GOD_STARS - GOD_NEAR
	if cond.begins_with("plan:"):
		var plan := plan_for(int(me.get("index", -1)))
		return plan == "" or plan == cond.substr(5)
	return cond_ok(cond, me, mine)


## Whether condition `cond` holds for speaker state `me` with news `mine`: god / notgod /
## far (★300 still far) / waiting (Lv.100, not yet God) / stars (Lv.100) / abyss (can
## enter the drowned abyss) / inabyss / isle (can enter เกาะลอยฟ้าเทพมังกร) / inisle / fox (can
## enter the nine-tailed fox's shrine) / foxgo (takes part in its window that is on or next) / field (stands in its hunting field) / town /
## newbie / guild / set0 (no set piece) / setnear (4-5 of them) / nowings / nomount /
## boss (hunting bosses now) / aged (the world is days old: there is a yesterday to talk
## of) / levels (below Lv.100: no stars yet) / grows (still
## gains EXP) / newgod (just a God) / notisle / foxskip (does not go to the
## fox's window) / glow, noglow, weapglow (a piece, none, its weapon glows) / weekday / beam (a parasol that has its
## beam) / fullbar (more strikes than slots) / hasbuff / nodrop / failed (a + failed lately) /
## mapopen (the map plan runs, with its points and events) / evhere (it is at a field event) /
## petwater (its pet is that one) / night. With a number: lvmin:N, starmin:N, played:N (it
## has played N minutes since it came). What a line claims its speaker has or did needs its
## condition: in a world minutes old nobody has a glowing set, a yesterday or old friends.
static func cond_ok(cond: String, me: Dictionary, mine: Dictionary) -> bool:
	var level := int(me.get("level", 1))
	var stars := int(me.get("stars", 0)) if level >= Game.MAX_LEVEL else 0
	var god := level >= Game.MAX_LEVEL and stars >= JobData.GOD_STARS
	var place := String(me.get("place", ""))
	var g: Dictionary = mine.get("gear", {})
	if cond.contains(":"):
		var least := int(cond.get_slice(":", 1))
		match cond.get_slice(":", 0):
			"lvmin":
				return level >= least
			"starmin":
				return stars >= least
			"played":
				var i := index_of_state(me)
				var now := WorldPresence.clock()
				return (WorldPlayers.played_minutes(i, now) if i >= 0 else (now - float(WorldPlayers.START_UNIX)) / 60.0) >= float(least)
		return false
	match cond:
		"god":
			return god
		"newgod":
			return god and stars <= JobData.GOD_STARS + GOD_NEW
		"levels":
			return level < Game.MAX_LEVEL
		"grows":
			return level < Game.MAX_LEVEL or stars < Game.PARAGON_MAX
		"notisle":
			return stars < SkyIsleData.ENTRY_STAR
		"foxskip":
			return not cond_ok("foxgo", me, mine)
		"glow":
			return WorldGear.ENHANCE_SLOTS.any(func(slot): return int((g.get(slot, {}) as Dictionary).get("plus", 0)) >= EnhanceFx.GLOW_FROM)
		"noglow":
			return not g.is_empty() and not cond_ok("glow", me, mine)
		"weekday":
			return not WorldEvents.is_weekend(WorldPresence.clock())
		"weapglow":
			return int((g.get("weapon", {}) as Dictionary).get("plus", 0)) >= EnhanceFx.GLOW_FROM
		"beam", "fullbar", "hasbuff":
			var cls := StringName(me.get("class", ClassData.DEFAULT))
			var own := ClassData.kit(cls, level, 1 + JobData.adv_for_level(level)).filter(func(k): return int(k.level) <= level and int(k.get("star", 0)) <= stars)
			if cond == "beam":
				return own.any(func(k): return k.has("beam"))
			if cond == "hasbuff":
				return own.any(func(k): return ClassData.in_buff_slot(k))
			return own.filter(func(k): return not ClassData.in_buff_slot(k)).size() > ClassData.SLOTS
		"nodrop":
			return (mine.get("drop", {}) as Dictionary).is_empty()
		"failed":
			return not (mine.get("enhance_fail", {}) as Dictionary).is_empty()
		"petwater":
			return PetData.of_player(String(me.get("name", ""))) == "water"
		"night":
			var hour := WorldEvents.time_of_day(WorldPresence.clock()) / 3600
			return hour >= 21 or hour < 5
		"notgod":
			return not god
		"far":
			return not god and (level < Game.MAX_LEVEL or stars < JobData.GOD_STARS - FAR_STARS)
		"waiting":
			return level >= Game.MAX_LEVEL and not god
		"stars":
			return level >= Game.MAX_LEVEL
		"abyss":
			return stars >= DrownedAbyssData.ENTRY_STAR
		"inabyss":
			return place == String(DrownedAbyssData.ID)
		"isle":
			return stars >= SkyIsleData.ENTRY_STAR
		"inisle":
			return place == String(SkyIsleData.ID)
		"fox":
			return stars >= FoxShrineData.ENTRY_STAR
		"foxgo":
			var i := index_of_state(me)
			return i >= 0 and stars >= FoxShrineData.ENTRY_STAR and FoxLoot.attends(i, int(FoxShrineData.window_at(WorldPresence.clock()).window))
		"field":
			return place != "" and place != "town" and (place == String(WorldPlayers.hunting_zone(level, stars)) or place == String(WorldPlayers.home_field(level, stars, WorldPresence.clock())))
		"mapopen":
			return MapLife.has_points(WorldPresence.clock()) and MapLife.has_events(WorldPresence.clock())
		"evhere":
			return not ChatMaps.event_of(me, WorldPresence.clock()).is_empty()
		"town":
			return place == "town"
		"newbie":
			return level < NEWBIE_LEVEL
		"guild":
			return int(me.get("guild", 0)) > 0
		"lineup":
			return _in_lineup(me)
		"notlineup":
			return int(me.get("guild", 0)) > 0 and not _in_lineup(me)
		"regopen":
			var at := GuildLeague.call_slot(WorldPresence.clock())
			return at >= 0 and WorldPresence.clock() < float(at - GuildLeague.REGISTER_CLOSE)
		"set0":
			return not g.is_empty() and int(g.get("set_pieces", 0)) == 0
		"setnear":
			return int(g.get("set_pieces", 0)) >= 4 and int(g.get("set_pieces", 0)) < SetGearData.SLOTS.size()
		"nowings":
			return not g.is_empty() and int((g.get("wings", {}) as Dictionary).get("tier", 0)) <= 0
		"nomount":
			return not g.is_empty() and (g.get("mount", {}) as Dictionary).is_empty()
		"boss":
			return String(me.get("doing", "")) == "boss"
		"s500":
			return stars >= Game.PARAGON_MAX
		"under500":
			return level >= Game.MAX_LEVEL and stars < Game.PARAGON_MAX
		"hunting":
			return place != "" and place != "town" and String(me.get("doing", "")) in ["hunt", "boss"]
		"stall":
			return String(me.get("doing", "")) == "stall"
		"parasol":
			return String(me.get("class", "")) == "parasol"
		"nextskill":
			return not next_skill(StringName(me.get("class", "")), level).is_empty()
		"inunder":
			return place == String(UnderworldData.ID)
		"foxlast":
			var i := index_of_state(me)
			return i >= 0 and stars >= FoxShrineData.ENTRY_STAR and FoxLoot.attends(i, int(FoxShrineData.window_at(WorldPresence.clock()).window) - 1)
		"chatur0":
			return stars >= ChaturGear.STARS and not g.is_empty() and int(g.get("chatur_pieces", 0)) == 0
		"chaturhas":
			return int(g.get("chatur_pieces", 0)) > 0
		"chaturhalf":
			return int(g.get("chatur_pieces", 0)) > 0 and int(g.get("chatur_pieces", 0)) < ChaturSkillData.FULL
		"chaturfull":
			return int(g.get("chatur_pieces", 0)) >= ChaturSkillData.FULL
		"hasset":
			return set_words(g) != ""
		"hasweap":
			return int((g.get("weapon", {}) as Dictionary).get("plus", 0)) > 0
		"haswings":
			return int((g.get("wings", {}) as Dictionary).get("tier", 0)) > 0
		"hasmount":
			return not (g.get("mount", {}) as Dictionary).is_empty()
		"ridefox":
			return String((g.get("mount", {}) as Dictionary).get("id", "")) == FoxLoot.MOUNT
		"nofox":
			return not g.is_empty() and stars >= FoxShrineData.ENTRY_STAR and String((g.get("mount", {}) as Dictionary).get("id", "")) != FoxLoot.MOUNT
		"hasdrop":
			return not (mine.get("drop", {}) as Dictionary).is_empty()
		"aged":
			return WorldPresence.clock() >= float(WorldPlayers.START_UNIX) + 3.0 * 86400.0
		"xmas":
			return Christmas.on(WorldPresence.clock()) and not Christmas.new_year_on(WorldPresence.clock())
		"wbidle":
			return not now_vars(WorldPresence.clock()).has("%wbzone")
		"x3":
			return WorldEvents.festival3_on(WorldPresence.clock())
		"xmcount":
			return Christmas.countdown_on(WorldPresence.clock()) and not Christmas.new_year_on(WorldPresence.clock())
		"nyeve":
			return Christmas.on(WorldPresence.clock()) and WorldPresence.clock() < float(Christmas.COUNT_START) and WorldPresence.clock() >= float(WorldPlayers.START_UNIX)
		"nynew":
			return Christmas.new_year_on(WorldPresence.clock())
		"snow":
			return Christmas.snow_cover(WorldPresence.clock()) >= 0.9
		"weekjewel":
			return WorldEvents.is_weekend(WorldPresence.clock()) and is_equal_approx(WorldEvents.jewel_multiplier(WorldPresence.clock()), 2.0)
		"forgeday":
			return WorldEvents.forge_weekend_on(WorldPresence.clock())
		"ranked":
			return (mine.get("maze", {}) as Dictionary).has("%mzrank")
		"maze":
			return not (mine.get("maze", {}) as Dictionary).is_empty()
		"inmaze":
			return place == String(MazeWar.ID) and (mine.get("maze", {}) as Dictionary).has("%mzrank")
	return false


## Whether the speaker is in its guild's line-up for the round called or being fought
## (WorldPlayers.war_duty: it gathers at the commander or fights).
static func _in_lineup(me: Dictionary) -> bool:
	var doing := String(me.get("doing", ""))
	return doing == "war" or (doing == "errand" and String(me.get("errand", "")) == "guildwar")


## Words that end a question: a polite speaker's "คะ".
const ASKS: Array[String] = ["ไหม", "บ้าง", "ไหน", "อะไร", "เท่าไหร่", "ยังไง", "กี่โมง", "ดี", "ทำไง", "ใคร", "เหรอ", "หรือยัง"]
## Endings that take no more words.
const CLOSED: Array[String] = ["555", "~", "!", "?", "ครับ", "ค่ะ", "คะ", "จ้า", "น้า", "T_T", "อ่ะ"]


## Speaker s's own touch on some lines: its persona's, or a newcomer's politeness.
static func voice(text: String, s: Dictionary, rng: RandomNumberGenerator, raw := "") -> String:
	var kind := persona(s)
	var level := int(s.get("level", 1))
	if level < NEWBIE_LEVEL:
		kind = "polite"
	if rng.randf() >= float(VOICE_RATE[kind]):
		return text
	if kind == "veteran":
		# Few words, no fuss.
		return text.trim_suffix("~").trim_suffix("!").strip_edges()
	# (a question keeps its own ending wherever its question word stands)
	var asking := _asking(text)
	if text == "" or text.length() > 70 or CLOSED.any(func(w): return text.ends_with(w)):
		return text
	match kind:
		"polite":
			var girl := int(s.get("gender", 0)) == 1
			var asks := asking or ASKS.any(func(w): return text.ends_with(w)) or text.ends_with("นะ")
			if raw.ends_with("%to") and text.contains(" "):
				# ("ราว 10 นาทีครับ Rex": the polite word stands before the name it ends with)
				var stem := text.left(text.rfind(" "))
				if CLOSED.any(func(w): return stem.ends_with(w)):
					return text
				var soft := stem.ends_with("นะ") or _asking(stem)
				return "%s%s%s %s" % [stem, "" if _thai(stem.unicode_at(stem.length() - 1)) and not stem.ends_with("ๆ") else " ",
					("คะ" if soft else "ค่ะ") if girl else "ครับ", text.substr(text.rfind(" ") + 1)]
			var name_last := text.ends_with("ๆ") or not _thai(text.unicode_at(text.length() - 1))
			return text + (" " if name_last else "") + (("คะ" if asks else "ค่ะ") if girl else "ครับ")
		"chatty":
			if text.ends_with("นะ"):
				return text.trim_suffix("นะ") + "น้า"
			return text + ("~" if rng.randf() < 0.5 else "!") if not asking and not ASKS.any(func(w): return text.ends_with(w)) else text
		"joker":
			return text + " 555"
		"shy":
			return text + " แหะ ๆ"
	return text


## Whether the last words of `text` ask something ("เอาตัวไหนดี ตัวไหนเก่งสุด").
static func _asking(text: String) -> bool:
	var last := text.get_slice(" ", text.get_slice_count(" ") - 1)
	return ["กี่", "ไหน", "อะไร", "ใคร", "ยังไง", "ไหม", "เท่าไหร่", "ทำไม"].any(func(w): return last.contains(w)) and not last.begins_with("ไม่")


static func _shuffle(list: Array, rng: RandomNumberGenerator) -> void:
	for k in range(list.size() - 1, 0, -1):
		var j := rng.randi() % (k + 1)
		var tmp: Variant = list[k]
		list[k] = list[j]
		list[j] = tmp
