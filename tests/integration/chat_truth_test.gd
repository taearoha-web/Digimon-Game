extends Node
## The world players only say true things (headless). Thousands of lines across many
## players and times: the world players' conversations (ChatThreads.make on the world,
## guild and party chats), their single lines (WorldChat.line_for) and their answers to
## the hero (ChatBrain.reply: about their gear, set, enhancing, wings, mount, how they
## are). Every claim in every line that could be said is read back and checked against
## the game for the speaker (and the opener, for an answer or a word back):
## - Lv.N / Lv.N ★M: the real level and stars (or a rule's level);
## - ★N alone, "อีก N ดาว": a rule's stars or what it really lacks to ★300;
## - +N: a + its gear really has, or one of its enhance events of the news window;
##   "<slot> +N" by that slot;
## - "ชิ้นที่ N", "N ชิ้น": its set / divine pieces or a forged piece's number;
## - "เลเวล N": its mount's level or a mount levelling of the window;
## - item, mount and wing names after ได้ / ดรอป / ขี่ / ใส่ / อัป / ทำ / หลอม: its real
##   finds, mount and wings (WorldGear events and gear);
## - field and boss names: its own hunting field / where it stands and that field's boss;
## - a God title after เป็น: only from a player at ★300;
## - guild names: its guild or one it meets in the war;
## - party sizes, failed tries, the boss respawn, the war's next round, percentages;
## - เกาะลอยฟ้าเทพมังกร: its gate (★SkyIsleData.ENTRY_STAR), its drop rates (SkyIsleLoot.*_DROP,
##   in percent) and the rare dragon's schedule (WorldEvents.RARE_*) are the constants;
## - ศาลเจ้าจิ้งจอกเก้าหาง: its gate and hours (FoxShrineData), its orbs and odds (FoxLoot) are
##   the constants;
## - a rule's number or name (★, +, pieces, percent, a field, a boss) only when that very line
##   takes it from the game's data: the line's own template (option "raw") holds the
##   placeholder it came from (_rule_of), the placeholders' values are checked against the
##   data (_rules), and no template of the talks has a digit of its own;
## - what a line claims in plain words (CLAIMS: a glow, a yesterday, an evening of play, a
##   fight with the fox) only from one who has it, looked up here and not by the talk's own
##   conditions: ten minutes, an hour and six hours after the opening every topic is tried
##   (_young), when nobody has old friends, a second outfit or a glowing set yet;
## - gems are gone from the game: asked about them, it never claims any (no gem talk).
## A news topic (drop, enhance_ok, enhance_fail) is only opened with that news, and the
## old made-up lines never come back. The checks read WorldGear's answers, not how it
## makes them.
##   godot --headless --path . res://tests/integration/chat_truth_test.tscn
var checks := 0
var failures := 0
var lines_checked := 0
var stats := {}
var _rx := {}
var _zones: Array = []
var _bosses := {}
var _names := {}
var _gods := {}
## Phrases that were made up and must never come back.
const BANNED := ["ฝังอัญมณี", "เจาะช่อง", "ตายไปสามรอบ", "ฟาร์มทั้งวันไม่ได้สักชิ้น", "สามชั่วโมง", "ขาดอีก", "ห้ารอบ", "เน็ตกระตุก", "เป้าวันนี้", "เป้าอีก",
	"ซื้อไปรอบที่แล้ว", "ลดราคาช่วงนี้", "ของหายากเพิ่งได้มา", "เพิ่งเล่นได้ไม่กี่วัน", "กลางคืนคนน้อย", "ตื่นสาย", "วันนี้ดรอปไม่ค่อยดี"]
const SLOT_OF := {"อาวุธ": "weapon", "เกราะ": "armor", "หมวก": "helm", "รองเท้า": "boots"}
const VERBS := ["ได้", "ดรอป", "ขี่", "ใส่", "อัป", "ทำ", "หลอม"]
const QUESTIONS := ["ใส่อะไรอยู่", "ชุดเซตได้กี่ชิ้นแล้ว", "มีปีกไหม", "ขี่อะไรอยู่", "ฝังอัญมณีอะไรไว้บ้าง", "ตีบวกได้เท่าไหร่แล้ว", "เป็นไงบ้าง", "เลเวลเท่าไหร่", "สวัสดี", "อยู่ไหน"]


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 60:
			printerr("FAIL: ", message)


func _ready() -> void:
	WorldPlayers.persist = false
	WorldPlayers.clear_bonus()
	Game.new_profile(&"warrior", "ความจริงQA", FaceKit.default_look())
	Game.profile.level = 60
	_setup()
	_rules()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var threads := 0
	# (TRUTH_DAYS=1: only the festival's evenings and one day, for a quick look)
	var days := int(OS.get_environment("TRUTH_DAYS")) if OS.get_environment("TRUTH_DAYS") != "" else 14
	# (The field bosses stand and fall as the clock has them: who brought one down is told too.)
	BossWorld.ai_mode = 1
	# The young world too: ten minutes, an hour, six, fourteen and 23 hours after the opening.
	for day in [-3, -2, -1, 0] + range(2, 2 + days):
		for hour: float in [0] if day < 0 else [0.17, 1, 6, 14, 23] if day == 0 else [11, 13, 19, 21, 23]:
			var t := float(WorldPlayers.START_UNIX) + float(day) * 86400.0 + hour * 3600.0 + rng.randf() * (1800.0 if day > 0 else 600.0)
			if day < 0:
				# Christmas Day's evening, the last hour of the year and New Year's afternoon.
				t = float([WorldPlayers.START_UNIX + 12 * 3600, Christmas.COUNT_START + 600, Christmas.COUNT_END + 14 * 3600][-day - 1]) + rng.randf() * 1200.0
			WorldPresence.clock_offset = t - WorldPlayers.now()
			var online: Array = []
			for i in WorldPlayers.size():
				var s := WorldPlayers.state(i, t)
				if bool(s.online):
					online.append(s)
			if online.size() < 2:
				continue
			threads += _threads(online, t, rng)
			if day == 0:
				threads += _young(online, t, rng)
			_singles(online, t, rng)
			_answers(online, t, rng)
	WorldPresence.clock_offset = 0.0
	BossWorld.ai_mode = -1
	print("chat_truth_test: %d threads, %d lines checked, claims %s" % [threads, lines_checked, stats])
	check(lines_checked >= 2000, "thousands of lines checked (%d)" % lines_checked)
	for key in ["Lv", "plus", "drop", "field", "boss", "town"]:
		check(int(stats.get(key, 0)) > 0, "lines with %s claims were checked (%d)" % [key, int(stats.get(key, 0))])
	print("CHAT TRUTH: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


## The names of every ★50-★500 class set piece as the game shows them, by their ★
## ({stars: [names]}: ItemData.name_of puts the tier first).
var _titled := {}


func _setup() -> void:
	var pieces: Array[Dictionary] = []
	pieces.append_array(StarGearData.catalogue())
	pieces.append_array(SetGearData.catalogue())
	pieces.append_array(Star500Gear.catalogue())
	pieces.append_array(Star350Gear.catalogue())
	for cls in DivineGearData.THEMES:
		for slot in DivineGearData.SLOTS:
			pieces.append({"kind": "equip", "slot": slot, "collection": DivineGearData.COLLECTION, "star_tier": DivineGearData.STARS, "star_class": cls, "class": cls,
				"base": StarGearData.WEAPON_KIND.get(cls, "sword") if slot == "weapon" else slot, "name": DivineGearData.item_name(String(cls), slot)})
	for piece in pieces:
		var stars := SetBonus.name_stars(piece)
		if stars > 0:
			var list: Array = _titled.get(stars, [])
			list.append(ItemData.name_of(piece))
			_titled[stars] = list
	for key in {"lv": "Lv\\.(\\d+)( ★(\\d+))?", "star": "★(\\d+)", "plus": "\\+(\\d+)", "slot_plus": "(อาวุธ|เกราะ|หมวก|รองเท้า) \\+(\\d+)",
			"nth": "ชิ้นที่ (\\d+)", "pieces": "(ครบ |จาก )?(\\d+) ชิ้น", "mountlv": "เลเวล (\\d+)", "left": "อีก (\\d+) ดาว",
			"fails": "พลาด (\\d+) รอบ", "party": "ตี้(?:เรา)? (\\d+) คน", "room": "อีก (\\d+) คน", "respawn": "ราว (\\d+) นาที",
			"regmin": "ถึง (\\d+) นาทีก่อนเริ่ม", "war": "กิลด์วอรอบหน้า (\\d\\d:\\d\\d)", "pct": "([\\d.]+) เปอร์เซ็นต์", "online": "เยอะเลย (\\d+) คน"}:
		var rx := RegEx.new()
		rx.compile(String({"lv": "Lv\\.(\\d+)( ★(\\d+))?", "star": "★(\\d+)", "plus": "\\+(\\d+)", "slot_plus": "(อาวุธ|เกราะ|หมวก|รองเท้า) \\+(\\d+)",
			"nth": "ชิ้นที่ (\\d+)", "pieces": "(ครบ |จาก )?(\\d+) ชิ้น", "mountlv": "เลเวล (\\d+)", "left": "อีก (\\d+) ดาว",
			"fails": "พลาด (\\d+) รอบ", "party": "ตี้(?:เรา)? (\\d+) คน", "room": "อีก (\\d+) คน", "respawn": "ราว (\\d+) นาที",
			"regmin": "ถึง (\\d+) นาทีก่อนเริ่ม", "war": "กิลด์วอรอบหน้า (\\d\\d:\\d\\d)", "pct": "([\\d.]+) เปอร์เซ็นต์", "online": "เยอะเลย (\\d+) คน"}[key]))
		_rx[key] = rx
	ZoneData.ensure()
	for id in ZoneData.ZONES:
		var z: Dictionary = ZoneData.ZONES[id]
		var name := String(z.get("name", ""))
		if name.length() >= 3:
			_zones.append([name, StringName(id)])
		if z.has("boss"):
			var boss := String(MonsterData.get_monster(StringName(z.boss.monster)).get("name", ""))
			if boss != "":
				# One boss may stand in more than one field.
				_bosses[boss] = (_bosses.get(boss, []) as Array) + [StringName(id)]
	_zones.sort_custom(func(a, b): return String(a[0]).length() > String(b[0]).length())
	# Names a claim may carry: every jewel and potion, every mount; wings, sets and
	# finds join as WorldGear names them.
	for id in ItemData.JEWELS:
		_names[String(ItemData.JEWELS[id].name)] = true
	for id in ItemData.POTIONS:
		_names[String(ItemData.POTIONS[id].name)] = true
	for id in MountData.ORDER:
		_names[String(MountData.info(id).name)] = true
	for cls in ClassData.IDS:
		_gods[JobData.god_name(cls)] = cls


## The rules the chat states, against the game's constants.
func _rules() -> void:
	check(ItemData.enhance_chance(ChatBrain.SAFE_PLUS - 1) >= 1.0 and ItemData.enhance_chance(ChatBrain.SAFE_PLUS) < 1.0, "enhancing is sure up to +%d only" % ChatBrain.SAFE_PLUS)
	check(int(round(ItemData.enhance_chance(9) * 100.0)) == int(round(ItemData.enhance_chance(ChatBrain.SAFE_PLUS) * 100.0)), "+7 to +10 share their odds, as the help says")
	check(float(DrownedAbyssData.JEWEL_DROP.purple) > float(ItemData.JEWEL_DROP.purple) and float(DrownedAbyssData.JEWEL_DROP.chaos) > float(ItemData.JEWEL_DROP.chaos), "the abyss drops jewels more often than elsewhere")
	check(StallStock.POTION_DISCOUNT < 1.0 and StallStock.SELL_BONUS > 1.0, "stall potions are cheaper and a stall pays more than the merchant")
	check(SetGearData.BONUS.has(4) and is_equal_approx(float(SetGearData.BONUS[4].atk), float(SetGearData.BONUS[4].def)), "the 4-piece set bonus lifts attack and defence alike")
	check(JobData.TIER_COSTS.size() >= JobData.GOD_ADV, "the God step has a fee")
	var help := ChatBrain.help_text("guild")
	for at in GuildLeague.SLOTS:
		check(help.contains("%02d:%02d" % [int(at) / 3600, (int(at) % 3600) / 60]), "the guild help names the war round at %d" % at)
	check(not help.contains("ข้างสนามประลอง"), "the guild registrar is not said to stand by the arena")
	check(ChatBrain.help_text("skill").contains("ปรมาจารย์สกิล"), "skills are learned from the skill master")
	check(ChatTrade.hint({"kind": "equip", "slot": "wings"}).contains("Lv.%d" % ItemData.WING_DROP_LEVEL), "wings drop from the boss at the wing level")
	_rule_values()
	_town_values()
	_no_digits()
	for text in ChatBrain.HELP_TOPICS.map(func(e): return ChatBrain.help_text(String(e[0]))):
		check(String(text).length() <= 160, "an explanation fits the bubble (%d: %s)" % [String(text).length(), text])


## What the talks' rule placeholders stand for, read from where the game itself uses it.
func _rule_values() -> void:
	var v := ChatThreads.rule_vars(float(Christmas.START) + 3600.0)
	var beam := {}
	for skill in ClassData.pool(&"parasol"):
		if skill.has("beam"):
			beam = skill
			break
	check(v["%beam"] == String(beam.name) and int(v["%beamsecs"]) == int(beam.beam.secs), "the parasol's beam is its skill's (%s %s)" % [v["%beam"], v["%beamsecs"]])
	check(int(v["%slots"]) == ClassData.SLOTS and int(v["%bslots"]) == ClassData.BUFF_SLOTS, "the skill slots are the bar's")
	check(EnhanceFx.GLOW_FROM == int(v["%glow"]) and EnhanceFx.BODY_FROM == int(v["%bodyfx"]), "the glow starts where the effects start")
	var rides := MountData.ALL.map(func(m): return MountData.info(m))
	check(rides.size() == int(v["%mountn"]) and rides.all(func(m): return is_equal_approx(float(m.speed), float(rides[0].speed)) and is_equal_approx(float(m.chance), float(rides[0].chance))), "all %s mounts are as fast and as hard to make, as the talk says" % v["%mountn"])
	# In strength the fox is first, then the steed, the others equal (every one of the stats).
	var steed := "dark_steed"
	var plain := MountData.ALL.filter(func(m): return m != steed and m != FoxLoot.MOUNT)
	var most := int(v["%mountmax"])
	var beats := func(a: String, la: int, b: String, lb: int) -> bool:
		var x := MountData.bonus(a, la)
		var y := MountData.bonus(b, lb)
		return x.keys().all(func(k): return float(x[k]) > float(y[k]))
	check(v["%steed"] == String(MountData.info(steed).name) and v["%foxmount"] == String(MountData.info(FoxLoot.MOUNT).name) and most == MountData.MAX_LEVEL, "the talk names them and the top level right")
	check(plain.all(func(m): return beats.call(steed, 1, m, most)), "a new dark steed beats the others at level %d, as the talk says" % most)
	check(range(1, most).all(func(n): return beats.call(FoxLoot.MOUNT, n, steed, n + 1)) and beats.call(FoxLoot.MOUNT, most, steed, most), "and the fox a dark steed one level above it")
	check(plain.all(func(m): return range(1, most + 1).all(func(n): return MountData.bonus(m, n) == MountData.bonus(plain[0], n))), "the other %d are equal" % plain.size())
	check(ChatFacts.pct(MountData.chance("dark_steed")) == v["%mountpct"], "the mounts' odds are the forge's (%s%%)" % v["%mountpct"])
	check(MountData.drop_place("dark_steed").contains(UnderworldData.TITLE), "the dark steed comes from the underworld")
	check(int(v["%chfull"]) == ChaturSkillData.FULL and int(v["%chcorew"]) == int(ChaturGear.FORGE_CORES.weapon) and int(v["%chcoreg"]) == int(ChaturGear.FORGE_CORES.wings) and int(v["%chcorea"]) == int(ChaturGear.FORGE_CORES.helm), "the จตุรเทพ cores are the forge's")
	check(is_equal_approx(float(v["%chforge"]), ChaturGear.FORGE_CHANCE * 100.0) and is_equal_approx(float(v["%chjewel"]), ChaturGear.CORE_CHANCE * WorldEvents.drop_multiplier(WorldPresence.clock()) * 100.0) and ChaturGear.CORE_CHANCE == ChaturGear.RING_CHANCE and ChaturGear.RING_CHANCE == ChaturGear.AMULET_CHANCE, "its odds, too (core, ring and amulet drop alike)")
	check(int(v["%gwback"]) * 60 == Game.GW_CKPT_LIFETIME, "the war can be joined again for %s minutes" % v["%gwback"])
	check(int(v["%hallmin"]) * 60 == int(GuildHallData.BUFF_TIME) and v["%steward"] == GuildHallData.STEWARD, "the hall's blessing lasts as it says")
	check(int(v["%moonsafe"]) == FoxMoves.MOON_SAFE and is_equal_approx(float(v["%spiritheal"]), FoxShrineData.SPIRIT_HEAL * 100.0), "the fox's rings and healing are its moves'")
	check(int(v["%xmneed"]) == Christmas.COSTUME_PIECES and is_equal_approx(float(v["%xmexp"]), Christmas.BONUS_EXP * 100.0) and is_equal_approx(float(v["%xmgift"]), Christmas.gift_chance(WorldPresence.clock()) * 100.0), "the season's numbers are its data's")
	check(Christmas.on(float(Christmas.END) - 60.0) and not Christmas.on(float(Christmas.END) + 60.0) and v["%xmend"] == Christmas.date_text(float(Christmas.END) - 60.0), "the season ends when the talk says (%s)" % v["%xmend"])
	check(int(v["%wbmin"]) * 60 == WorldEvents.BOSS_LENGTH and int(v["%goldevery"]) * 60 == WorldEvents.GOLDEN_PERIOD, "the world boss and the golden monster keep their times")
	check(int(v["%setbonus"]) == int(round(float(SetGearData.BONUS[int(v["%setbonusat"])].atk) * 100.0)), "the set bonus is that of its pieces")
	check(int(v["%chstar"]) == ChaturGear.STARS and int(v["%chplus"]) == ChaturGear.FORGE_PLUS and int(v["%maxstar"]) == Game.PARAGON_MAX, "the top stars are the game's")
	# The world boss's minutes: only while they are so.
	var day := floorf((float(Christmas.START) + 7.0 * 3600.0) / 86400.0) * 86400.0 - 7.0 * 3600.0
	for row: Array in [[-600, "%wbin", "10"], [300, "%wbleft", str(WorldEvents.BOSS_LENGTH / 60 - 5)]]:
		check(String(ChatThreads.now_vars(day + 86400.0 + WorldEvents.BOSS_START + int(row[0])).get(row[1], "")) == row[2], "the world boss's %s is counted" % row[1])
	check(not ChatThreads.now_vars(day + 86400.0 + 12.0 * 3600.0).has("%wbin"), "and not talked of at noon")
	for lv in [1, 20, 47, 80, 100]:
		for st in [0, 120, 260, 300, 420, 500]:
			var fit := ZoneData.get_zone(ChatThreads.fit_zone(lv, st if lv >= Game.MAX_LEVEL else 0))
			check(int(fit.get("star", 0)) <= (st if lv >= Game.MAX_LEVEL else 0), "%s lets a Lv.%d ★%d in" % [fit.name, lv, st])


## What the lines about the town stand for: every quarter's name and the way to it are the
## plan's, what they say stands there stands there, and the check of a town line (ChatTruth
## .town_problems) knows a wrong one.
func _town_values() -> void:
	var v := ChatThreads.rule_vars(WorldPresence.clock())
	var ways := {}
	for d in TownPlan.DISTRICTS:
		check(v["%tn" + String(d.id)] == String(d.name), "%s goes by its name" % d.id)
		# East is +x and north -z, whatever the guide makes of it.
		var c: Vector2 = d.center
		if String(d.id) != "plaza":
			var way := String(v["%tw" + String(d.id)])
			ways[way] = true
			check(not way.contains("ตะวันออก") or c.x > 0.0, "%s lies to the %s" % [d.id, way])
			check(not way.contains("ตะวันตก") or c.x < 0.0, "%s lies to the %s" % [d.id, way])
			check(not way.contains("เหนือ") or c.y < 0.0, "%s lies to the %s" % [d.id, way])
			check(not way.contains("ใต้") or c.y > 0.0, "%s lies to the %s" % [d.id, way])
	check(ways.size() == 8, "the quarters lie all round the tree (%s)" % [ways.keys()])
	var in_quarter := func(role: String, quarter: String) -> bool:
		return Zone._villagers().any(func(who: Array) -> bool: return who[0] == role and String(TownPlan.district_at(who[4]).get("id", "")) == quarter)
	# The talks' plain words about who stands where.
	for row in [["forge", "market"], ["shop", "market"], ["pet", "forest"], ["tower", "portals"], ["raid", "portals"], ["dungeon", "portals"], ["maze", "portals"], ["elder", "plaza"], ["skill", "academy"], ["job", "academy"], ["scholar", "temple"], ["guild", "arena"], ["guildwar", "arena"]]:
		check(in_quarter.call(row[0], row[1]), "%s stands in %s, as the lines say" % row)
	check(TownPlan.STALLS.all(func(at: Vector3) -> bool: return String(TownPlan.district_at(at).get("id", "")) == "market"), "every player's stall is on the market street, as they say")
	check(String(TownPlan.district_at(TownPlan.WARP).get("id", "")) == "plaza", "the warp crystal stands on the plaza, as they say")
	for p in TownGuide.places():
		for said in TownGuide.answers("town:" + String(p.id)):
			check(ChatTruth.town_problems(String(said)).is_empty(), "%s (%s)" % [said, ChatTruth.town_problems(String(said))])
	for said in TownGuide.answers("town:fast") + TownGuide.answers("town:photo"):
		check(String(said).length() <= ChatGuide.MAX and ChatTruth.town_problems(String(said)).is_empty(), "%s (%d)" % [said, String(said).length()])
	for wrong in ["%sอยู่ทางทิศใต้ของเมือง" % TownPlan.district("temple").name, "ร้านอยู่ถนนตลาดใกล้ลานกลางเมือง", "%s ไปทางทิศตะวันออกเลย" % TownPlan.district("lake").name]:
		check(not ChatTruth.town_problems(wrong).is_empty(), "a wrong way is caught (%s)" % wrong)


## No template says a number or a name of the data by itself.
func _no_digits() -> void:
	var digit := RegEx.create_from_string("[0-9]")
	var talks := 0
	for topic in ChatTalks.topics():
		for talk in ChatTalks.of(topic):
			talks += 1
			for line in talk.lines:
				for say in line.say:
					var bare := _template().sub(String(say), "", true).replace("555", "")
					# ("ที่ 1", "อันดับ 1": a first place is a first place)
					check(digit.search(bare.replace("อันดับ 1", "").replace("ที่ 1", "")) == null, "a talk's number is the data's (%s: %s)" % [talk.id, say])
	check(talks >= 100, "a hundred talks and more (%d)" % talks)
	for raw in _single_raws():
		check(digit.search(_template().sub(String(raw), "", true).replace("555", "")) == null, "a line's number is the data's (%s)" % raw)


var _tpl: RegEx

func _template() -> RegEx:
	if _tpl == null:
		_tpl = RegEx.create_from_string("^\\{[^}]*\\}|%[a-z]+[0-9]*")
	return _tpl


func _single_raws() -> Array:
	var out: Array = WorldChat.ANY + WorldChat.NEWS + WorldChat.LOW + WorldChat.JOB + WorldChat.MID + WorldChat.HIGH + WorldChat.TOP + WorldChat.ISLE + WorldChat.STALL + WorldChat.STALL_PLAIN + WorldChat.PARTY_IN + WorldChat.PARTY_LEAD + WorldChat.LFG + WorldChat.TOWN
	for key in WorldChat.ERRAND:
		out += WorldChat.ERRAND[key]
	return out


## Placeholders that hold a rule or a fact of the world, not of the speaker (each checked by
## its own rule here or in _rule_values).
const WORLD_KEYS := ["%fit", "%nexttier", "%bossin", "%king", "%tonextlv", "%nextlv", "%nextin"]


var _key_rx: RegEx
var _num_rx: RegEx
## [template, the words between its placeholders] of every single line.
var _single_bits: Array = []


## What the rule placeholders of template `raw` stand for now: {nums: {"7": true}, names: [...]}.
func _rule_of(raw: String, values: Dictionary) -> Dictionary:
	var out := {"nums": {}, "names": [], "keys": {}}
	if _key_rx == null:
		_key_rx = RegEx.create_from_string("%[a-z]+[0-9]*")
		_num_rx = RegEx.create_from_string("[0-9]+(?:\\.[0-9]+)?")
	for m in _key_rx.search_all(raw):
		var key := m.get_string()
		if not values.has(key):
			continue
		out.keys[key] = true
		var value := String(values[key])
		var nums := _num_rx.search_all(value)
		for n in nums:
			out.nums[n.get_string()] = true
		if nums.is_empty():
			out.names.append(value)
	return out


## The rule placeholders a single line was made of: those of every template it can be.
func _rule_of_single(text: String, values: Dictionary) -> Dictionary:
	if _single_bits.is_empty():
		for raw in _single_raws():
			var bits: Array = []
			for piece in _template().sub(String(raw), "\n", true).split("\n"):
				if String(piece).strip_edges() != "":
					bits.append(String(piece).strip_edges())
			_single_bits.append([String(raw), bits])
	for row in _single_bits:
		var at := 0
		var fits := true
		for bit: String in row[1]:
			var hit := text.find(bit, at)
			if hit < 0:
				fits = false
				break
			at = hit + bit.length()
		if fits:
			return _rule_of(String(row[0]), values)
	return {}


## Words that claim something of the speaker (or of the world) -> what must be so (_has).
const CLAIMS := {
	"glow": ["ตัวเรืองแสงด้วย ใคร", "แสงบนตัวเปลี่ยนสี", "ออร่าเปลี่ยนสี", "ออร่าสีเดียวกับชุด", "เสียเพชรกับความสวย"],
	"seen": ["เห็นคนตัวเรืองแสง"],
	"days": ["เมื่อวาน", "วันก่อน", "หลายวัน", "ปีที่แล้ว", "ปีก่อน", "มานาน", "ตั้งนาน", "ทุกที", "ทีไร", "เคย!", "เคยเลย", "เคยวิ่ง", "เคยลืม", "เคยกด", "เคยโดนมา", "เคยเหมือน",
		"ไม่เคยทัน", "ไม่เคยเงียบ", "ได้เพื่อนเยอะ", "ในนี้ได้ทุกวัน", "ซีซัน", "สัปดาห์ก่อน", "สัปดาห์ที่แล้ว", "เพื่อนเก่า", "เทพเจ้ากันเยอะ", "ตลอดเลย"],
	"hour": ["คิดถึงเกมมาก", "คิดถึงทุกคนแล้ว", "ลืมเวลา", "ไปกินข้าวมา", "กินข้าวเสร็จ", "ในที่สุดก็ได้"],
	"fox": ["รอบก่อน", "จะไม่ล้มแล้ว"],
	"stars": ["ดาวขึ้นช้า", "ยิ่งดาวเยอะ"],
	"starred": ["เก็บดาวไปเรื่อย", "หาเพื่อนเก็บดาว"],
	"nobody": ["ชุดหลายสี", "เปลี่ยนชุดวนไปวนมา", "แต่งตัวไปครึ่งชั่วโมง"],
}


## Whether player state `who` of the group has what a claim of kind `kind` says.
func _has(kind: String, who: Dictionary, group: Array, t: float) -> bool:
	var i := int(who.index)
	match kind:
		"glow":
			var g := WorldGear.gear(i, t)
			return ["weapon", "armor", "helm", "boots", "wings"].any(func(slot): return int(g[slot].plus) >= EnhanceFx.GLOW_FROM)
		"seen":
			return group.any(func(o): return int(o.index) != i and _has("glow", o, [], t))
		"days":
			return t >= float(WorldPlayers.START_UNIX) + 3.0 * 86400.0
		"hour":
			# (By the clock that ran on since `t`: a line is held to the moment it was said.)
			return WorldPlayers.played_minutes(i, maxf(t, WorldPresence.clock())) >= 60.0
		"fox":
			return int(who.get("stars", 0)) >= FoxShrineData.ENTRY_STAR and FoxLoot.attends(i, int(FoxShrineData.window_at(t).window) - 1)
		"stars":
			return int(who.get("stars", 0)) >= 30
		"starred":
			return int(who.level) >= Game.MAX_LEVEL and int(who.get("stars", 0)) < Game.PARAGON_MAX
	return false


func _claims(text: String, who: Dictionary, group: Array, t: float) -> void:
	for kind: String in CLAIMS:
		for words: String in CLAIMS[kind]:
			# ("ทุกที่": everywhere)
			if text.replace("ทุกที่", "").contains(words):
				_count("claim " + kind)
				check(_has(kind, who, group, t), "%s (Lv.%d, %.1f h into the world) says \"%s\" (%s)" % [who.name, int(who.level), (t - float(WorldPlayers.START_UNIX)) / 3600.0, text, kind])


## Every topic tried by some openers of a young world: nobody tells of what it has not got.
func _young(online: Array, t: float, rng: RandomNumberGenerator) -> int:
	var made := 0
	for topic in ChatTalks.topics():
		for n in 6:
			var pool := online.duplicate()
			pool.shuffle()
			var group := pool.slice(0, mini(4, pool.size()))
			var opener: Dictionary = group[0]
			var lines := ChatThreads.make("world", group, rng, {"online": online.size(), "names": [], "t": t, "topic": topic})
			if lines.is_empty():
				continue
			made += 1
			var said := String(lines[0].topic)
			if said in ["god_done", "mentor"]:
				check(int(opener.stars) >= JobData.GOD_STARS or (said == "mentor" and int(opener.level) >= Game.MAX_LEVEL), "%s opens %s only as one (Lv.%d ★%d)" % [opener.name, said, int(opener.level), int(opener.stars)])
			if said == "wings":
				check(int(WorldGear.gear(int(opener.index), t).wings.tier) > 0, "%s talks of its wings with wings" % opener.name)
			if said == "aura":
				check(_has("glow", opener, group, t) or _has("seen", opener, group, t), "%s talks of the glow when somebody glows" % opener.name)
			for line in lines:
				for text in line.options:
					_claims(String(text), group[int(line.who)], group, t)
	return made


## Conversations among the online players; returns how many.
func _threads(online: Array, t: float, rng: RandomNumberGenerator) -> int:
	var made := 0
	var names: Array = online.map(func(o): return String(o.name))
	var rules := ChatThreads.rule_vars(t)
	for n in 24:
		var pool := online.duplicate()
		pool.shuffle()
		var group := pool.slice(0, mini(4, pool.size()))
		var channel: String = ["world", "world", "guild", "party"][n % 4]
		var ctx := {"online": online.size(), "names": names, "t": t}
		if n % 6 == 5:
			ctx["topic"] = ["drop", "enhance_ok", "enhance_fail", "set", "mount", "wings"][rng.randi() % 6]
		var lines := ChatThreads.make(channel, group, rng, ctx)
		if lines.is_empty():
			continue
		made += 1
		var opener: Dictionary = group[0]
		var topic := String(lines[0].get("topic", ""))
		var news := ChatThreads.news(int(opener.index), t)
		if topic in ["drop", "enhance_ok", "enhance_fail"]:
			check(not (news.get(topic, {}) as Dictionary).is_empty(), "%s opens %s only with that news" % [opener.name, topic])
		if topic == "wings" and not ctx.has("topic"):
			check(not (news.get("wings_up", {}) as Dictionary).is_empty() or int((news.gear.get("wings", {}) as Dictionary).get("tier", 0)) > 0, "%s talks of wings only with wings" % opener.name)
		var vars := ChatThreads.thread_vars(opener, rng, {"names": names, "online": online.size()}, news, t)
		check(vars.get("%bosskiller", "") != String(opener.name), "%s does not tell of coming too late for the boss it brought down" % opener.name)
		if topic == "castle":
			vars.merge(ChatThreads.king_vars(t))
		for key in vars.keys():
			if not rules.has(key) and not key in WORLD_KEYS:
				vars.erase(key)
		for other in group:
			var next := ChatThreads.next_skill(StringName(other["class"]), int(other.level))
			if not next.is_empty():
				vars["%tonextlv"] = "%s %s" % [vars.get("%tonextlv", ""), int(next.level)]
				vars["%nextlv"] = vars["%tonextlv"]
		for k in lines.size():
			var line: Dictionary = lines[k]
			var who: Dictionary = group[int(line.who)]
			var people := [who] if int(line.who) == 0 and k == 0 else [who, opener]
			# (a line may speak of the one it is said to, too)
			if int(line.get("to", -1)) >= 0 and int(line.to) != int(line.who):
				people.append(group[int(line.to)])
			for k2 in line.options.size():
				_claims(String(line.options[k2]), who, group, t)
				_verify(String(line.options[k2]), people, t, {"online": online.size(), "topic": topic, "opener": opener, "rule": _rule_of(String(line.raw[k2]), vars)})
	return made


## Single lines (WorldChat.line_for) of every online player.
func _singles(online: Array, t: float, rng: RandomNumberGenerator) -> void:
	var rules := ChatThreads.rule_vars(t)
	for s in online:
		rules["%nexttier"] = ""
		for tier in [50, 100, 150, 200, SetGearData.STARS, Star350Gear.STARS, Star500Gear.STARS]:
			if int(s.get("stars", 0)) < tier:
				rules["%nexttier"] = str(tier)
				break
		for k in 4:
			var text := WorldChat.line_for(s, rng.randi(), t)
			_claims(text, s, [s], t)
			_verify(text, [s], t, {"single": true, "rule": _rule_of_single(text, rules)})


## Answers to the hero (ChatBrain.reply) about gear and how they are.
func _answers(online: Array, t: float, rng: RandomNumberGenerator) -> void:
	var hero := {"name": "ความจริงQA", "class": "นักรบ", "level": 60, "stars": 0}
	for n in mini(10, online.size()):
		var s: Dictionary = online[rng.randi() % online.size()]
		var place := String(s.place)
		var player := {"index": int(s.index), "name": String(s.name), "class": String(ClassData.get_class_data(StringName(s["class"])).get("name", "")),
			"level": int(s.level), "stars": int(s.stars), "style": "", "doing": String(s.doing),
			"place": "หมู่บ้าน" if place == "town" else String(ZoneData.get_zone(StringName(place)).get("name", "")) if place != "" else "",
			"guild": WorldPlayers.guild_name(int(s.guild)), "gender": int(s.gender), "inParty": false}
		var g: Dictionary = WorldGear.gear(int(s.index), t)
		for q in QUESTIONS:
			var said := ChatBrain.reply({"text": q, "player": player, "hero": hero, "history": [], "t": t, "channel": "direct"})
			var text := String(said.reply)
			_verify(text, [s], t, {"brain": true})
			match q:
				"ขี่อะไรอยู่":
					var m: Dictionary = g.get("mount", {})
					check(text.contains(String(m.name)) and text.contains("เลเวล %d" % int(m.level)) if not m.is_empty() else text.contains("ยังไม่มี"), "%s tells its real mount (%s: %s)" % [s.name, m, text])
				"ใส่อะไรอยู่":
					for slot in ["weapon", "armor", "helm", "boots"]:
						check(text.contains("%s +%d" % [ItemData.SLOT_NAMES[slot], int(g[slot].plus)]), "%s tells its real %s (+%d: %s)" % [s.name, slot, int(g[slot].plus), text])
				"ชุดเซตได้กี่ชิ้นแล้ว":
					check(text.contains("%d ชิ้น" % int(g.set_pieces)) if int(g.set_pieces) > 0 else text.contains("ยังไม่มี"), "%s tells its real set (%d: %s)" % [s.name, int(g.set_pieces), text])
				"ฝังอัญมณีอะไรไว้บ้าง":
					check(not text.contains("เม็ด") and not text.contains("ฝัง"), "%s claims no gems (the gem system is gone: %s)" % [s.name, text])
					_count("gems")
				"มีปีกไหม":
					check(text.contains(String(g.wings.name)) if int(g.wings.tier) > 0 else text.contains("ยังไม่มี"), "%s tells its real wings (%s: %s)" % [s.name, g.wings, text])


## What a person really has, for the checks: its level, stars, gear and news.
func _facts(s: Dictionary, t: float) -> Dictionary:
	var i := int(s.get("index", -1))
	var level := int(s.get("level", 1))
	var stars := int(s.get("stars", 0)) if level >= Game.MAX_LEVEL else 0
	var g: Dictionary = WorldGear.gear(i, t)
	var ev: Array = WorldGear.events(i, t - ChatThreads.window(), t)
	var pluses := {}
	var slot_plus := {}
	for slot in ["weapon", "armor", "helm", "boots"]:
		var p := int((g.get(slot, {}) as Dictionary).get("plus", 0))
		pluses[p] = true
		slot_plus[slot] = {p: true}
	pluses[int(g.get("divine_plus", 0))] = true
	var pieces := {}
	for worn in ["set_pieces", "divine_pieces", "heaven_pieces", "sky_pieces", "chatur_pieces"]:
		pieces[int(g.get(worn, 0))] = true
	var mount_lv := {}
	var named := {}
	var swapped := {}
	var mount: Dictionary = g.get("mount", {})
	if not mount.is_empty():
		mount_lv[int(mount.level)] = true
		named[String(mount.name)] = true
	if int((g.get("wings", {}) as Dictionary).get("tier", 0)) > 0:
		named[String(g.wings.name)] = true
	named[String(g.get("set_name", ""))] = true
	var fails := 0
	var fchance := {}
	for e in ev:
		var kind := String(e.kind)
		match kind:
			"enhance_ok", "enhance_fail":
				for v in [int(e.from), int(e.to), int(e.from) + 1]:
					pluses[v] = true
					if SLOT_OF.values().has(String(e.slot)):
						(slot_plus[String(e.slot)] as Dictionary)[v] = true
				if kind == "enhance_fail":
					fails += 1
					fchance[str(int(round(ItemData.enhance_chance(int(e.from)) * 100.0)))] = true
			"set_piece", "divine_piece":
				pieces[int(e.to)] = true
			"mount_up":
				mount_lv[int(e.to)] = true
				named[String(e.item)] = true
			"wings_up", "drop", "spare":
				named[String(e.item)] = true
			"swap":
				# (An exchange of hunt points tells of the map whose points they were.)
				swapped[StringName(e.zone)] = true
	for n in named.keys():
		if String(n) != "":
			_names[String(n)] = true
	# (From the map plan's opening on, the field its level and stars call home is the plan's.)
	var fields := {WorldPlayers.home_field(level, stars, WorldPresence.clock()): true}
	fields.merge(swapped)
	var place := StringName(s.get("place", ""))
	if place != &"" and place != &"town":
		fields[place] = true
	return {"level": level, "stars": stars, "pluses": pluses, "slot_plus": slot_plus, "pieces": pieces, "mount_lv": mount_lv,
		"named": named, "fails": fails, "fchance": fchance, "fields": fields, "guild": int(s.get("guild", 0)),
		"god": WorldPlayers.is_god({"level": level, "stars": stars}), "class": StringName(s.get("class", "")),
		"party": (s.get("party_members", []) as Array).size(), "doing": String(s.get("doing", ""))}


## Checks every claim of `text` said by people[0] (people[1]: the opener it answers).
## What is said of the nine-tailed fox: its next hour, the minutes to go or left, and a promise
## to come only from a player who takes part in that window (FoxLoot.attends, as the crowd).
func _fox(text: String, i: int, tag: String) -> void:
	if not text.contains(FoxShrineData.BOSS_NAME):
		return
	_count("fox")
	var t := WorldPresence.clock()
	var w := FoxShrineData.window_at(t)
	if text.contains("จะไปตี" + FoxShrineData.BOSS_NAME) or text.contains("เจอกันที่" + FoxShrineData.TITLE):
		_count("fox_promise")
		check(FoxLoot.attends(i, int(w.window)), "who says it comes to the fox does (%s)" % tag)
	for rule: Array in [["รอบ(?:หน้า)? (\\d\\d:\\d\\d)", func(said: String) -> bool:
			var s := WorldEvents.time_of_day(float(w.from))
			return said == "%02d:%02d" % [s / 3600, (s % 3600) / 60]],
		["อีก (\\d+) นาที", func(said: String) -> bool: return absf(FoxShrineData.opens_in(t) / 60.0 - float(said)) <= 1.5],
		["เหลือ (\\d+) นาที", func(said: String) -> bool: return t >= float(w.from) and absf((float(w.until) - t) / 60.0 - float(said)) <= 1.5],
		["ทุก (\\d+) ชั่วโมง", func(said: String) -> bool: return int(said) == FoxShrineData.PERIOD / 3600]]:
		for m in RegEx.create_from_string(String(rule[0])).search_all(text):
			_count("fox_time")
			check((rule[1] as Callable).call(m.get_string(1)), "the fox's hours are the real ones (%s)" % tag)


func _verify(text: String, people: Array, t: float, ctx: Dictionary) -> void:
	lines_checked += 1
	var facts: Array = people.map(func(p): return _facts(p, t))
	var me: Dictionary = facts[0]
	var who := String(people[0].get("name", ""))
	var tag := "%s: %s" % [who, text]
	check(not text.contains("%"), "no placeholder left (%s)" % tag)
	for word in BANNED:
		check(not text.contains(word), "a made-up phrase is gone (%s)" % tag)
	var astray := ChatTruth.town_problems(text)
	check(astray.is_empty(), "what it says of the town is so (%s) %s" % [tag, astray])
	if text.contains("ของเมือง") or text.contains("ในเมือง"):
		_count("town")
	var stall := String(me.doing) == "stall"
	# The rules this very line states (_rule_of): their numbers and names are the data's.
	var rule: Dictionary = (ctx.get("rule", {}) as Dictionary).get("nums", {})
	var rule_names: Array = (ctx.get("rule", {}) as Dictionary).get("names", [])
	var rule_lv := [Game.GUILD_LEVEL, Game.MAX_LEVEL, ItemData.WING_DROP_LEVEL]
	for m in (_rx.lv as RegEx).search_all(text):
		_count("Lv")
		var lv := int(m.get_string(1))
		var st := int(m.get_string(3)) if m.get_string(3) != "" else 0
		var ok := facts.any(func(f): return int(f.level) == lv and int(f.stars) == st) or (st == 0 and lv in rule_lv)
		check(ok or (st == 0 and rule.has(str(lv))), "Lv.%d%s is the speaker's own (or a rule's) (%s)" % [lv, " ★%d" % st if st > 0 else "", tag])
	var plain := (_rx.lv as RegEx).sub(text, "", true)
	for m in (_rx.star as RegEx).search_all(plain):
		var st := int(m.get_string(1))
		# A class set piece's name starts with its tier (ItemData.name_of: "★150 แหวน...").
		var at := m.get_start()
		if (_titled.get(st, []) as Array).any(func(n): return plain.substr(at).begins_with(String(n))):
			continue
		check(st in [SkyIsleData.ENTRY_STAR, DrownedAbyssData.ENTRY_STAR, JobData.GOD_STARS, SetGearData.STARS, StarWingData.REQUIRED_STARS, ItemData.FEATHER_STARS] or rule.has(str(st)) or facts.any(func(f): return int(f.stars) == st), "★%d is a rule's or the speaker's (%s)" % [st, tag])
	for m in (_rx.left as RegEx).search_all(text):
		check(int(m.get_string(1)) == maxi(1, JobData.GOD_STARS - int(me.stars)), "the stars it lacks are real (%s)" % tag)
	if not stall and not ChatBrain.ENHANCE.any(func(x): return text.begins_with(String(x))) and not text.contains("ต้องใช้ชิ้นชุดเทพ +%d" % ChatThreads.SET_DIVINE_PLUS):
		for m in (_rx.plus as RegEx).search_all(text):
			_count("plus")
			var v := int(m.get_string(1))
			check(rule.has(str(v)) or facts.any(func(f): return (f.pluses as Dictionary).has(v)), "+%d is in its gear or its enhance news (%s)" % [v, tag])
		for m in (_rx.slot_plus as RegEx).search_all(text):
			var slot := String(SLOT_OF[m.get_string(1)])
			var v := int(m.get_string(2))
			check(facts.any(func(f): return ((f.slot_plus as Dictionary).get(slot, {}) as Dictionary).has(v)), "%s +%d is that slot's real + (%s)" % [slot, v, tag])
		for m in (_rx.nth as RegEx).search_all(text):
			_count("pieces")
			check(facts.any(func(f): return (f.pieces as Dictionary).has(int(m.get_string(1)))), "piece no. %s is real (%s)" % [m.get_string(1), tag])
		for m in (_rx.pieces as RegEx).search_all(text):
			var v := int(m.get_string(2))
			var of_set := m.get_string(1) != "" and v in SetGearData.BONUS.keys() + [SetGearData.SLOTS.size()]
			check(of_set or rule.has(str(v)) or facts.any(func(f): return (f.pieces as Dictionary).has(v)), "%d pieces are real (%s)" % [v, tag])
		for m in (_rx.mountlv as RegEx).search_all(text):
			_count("mount")
			check(rule.has(m.get_string(1)) or facts.any(func(f): return (f.mount_lv as Dictionary).has(int(m.get_string(1)))), "mount level %s is real (%s)" % [m.get_string(1), tag])
	for m in (_rx.fails as RegEx).search_all(text):
		check(int(m.get_string(1)) == int(me.fails) or (people.size() > 1 and int(m.get_string(1)) == int(facts[1].fails)), "the failed tries are counted (%s)" % tag)
	for m in (_rx.party as RegEx).search_all(text):
		check(int(m.get_string(1)) == int(me.party), "the party size is real (%s)" % tag)
	for m in (_rx.room as RegEx).search_all(text):
		check(int(m.get_string(1)) == WorldParties.SIZE_MAX - int(me.party), "the places left are real (%s)" % tag)
	for m in (_rx.regmin as RegEx).search_all(text):
		check(int(m.get_string(1)) == GuildLeague.REGISTER_CLOSE / 60, "the registration closes as the rules say (%s)" % tag)
	for m in (_rx.war as RegEx).search_all(text):
		check(m.get_string(1) == GuildLeague.clock_text(GuildLeague.next_slot(t)), "the next war round is the real one (%s)" % tag)
	for m in (_rx.online as RegEx).search_all(text):
		check(int(m.get_string(1)) == int(ctx.get("online", -1)), "the players online are counted (%s)" % tag)
	for m in (_rx.pct as RegEx).search_all(text):
		var allowed := {str(int(round(Game.PARTY_EXP_BONUS * 100.0))): true, str(int(round(float(SetGearData.BONUS[4].atk) * 100.0))): true,
			str(int(round(SetGearData.CRAFT_CHANCE * 100.0))): true, str(snappedf(DrownedAbyssData.SET_CORE_DROP * 100.0, 0.01)): true,
			IsleLuck.percent(SkyIsleLoot.WEAPON_DROP): true, IsleLuck.percent(SkyIsleLoot.WING_DROP): true, IsleLuck.percent(SkyIsleLoot.FRAGMENT_DROP): true, IsleLuck.percent(SkyIsleLoot.EGG_DROP): true,
			FoxLoot.pct(minf(0.95, FoxLoot.PIECE_CHANCE * WorldEvents.drop_multiplier(t))): true, FoxLoot.pct(MountData.chance(FoxLoot.MOUNT)): true, ChatFacts.pct(Christmas.BONUS_EXP): Christmas.countdown_on(t), ChatFacts.pct(Christmas.gift_chance(t)): true}
		check(bool(allowed.get(m.get_string(1), false)) or rule.has(m.get_string(1)) or facts.any(func(f): return (f.fchance as Dictionary).has(m.get_string(1))), "a percentage is the game's (%s)" % tag)
	if ctx.has("opener") and String(ctx.get("topic", "")) == "boss":
		for m in (_rx.respawn as RegEx).search_all(text):
			var o: Dictionary = ctx.opener
			var here := StringName(o.get("place", ""))
			var z: Dictionary = ZoneData.get_zone(here if here != &"" and here != &"town" else WorldPlayers.home_field(int(o.level), int(o.stars), t))
			check(int(m.get_string(1)) == maxi(1, int(round(float(z.boss.get("respawn", 0.0)) / 60.0))), "the boss respawn is the field's (%s)" % tag)
	# Names: fields and bosses (its own), finds / mounts / wings after a claim verb.
	var rest := text
	# (its own things may hold a field's name: "โคมยมโลก")
	for f in facts:
		for own in (f.named as Dictionary):
			if String(own) != "":
				rest = rest.replace(String(own), "#")
	for z in _zones:
		if rest.contains(String(z[0])):
			_count("field")
			var id: StringName = z[1]
			check(rule_names.has(String(z[0])) or id == SkyIsleData.ID or id == DrownedAbyssData.ID or id == DivineRegionData.ID or id == FoxShrineData.ID or facts.any(func(f): return (f.fields as Dictionary).has(id)), "%s is the speaker's field (%s)" % [z[0], tag])
			rest = rest.replace(String(z[0]), "#")
	_fox(text, int(people[0].get("index", -1)), tag)
	# The Dragon God's name is also part of his gear's names (อาวุธเทพมังกร, ปีกเทพมังกร)
	# and of the isle's goods a ★300 stall sells (กล่องสมบัติเทพมังกร): those are items, not
	# a claim about the boss. (The isle's costume is ชุดคอสตูมมังกรหยก: no เทพมังกร in it.)
	for item_word in ["อาวุธเทพมังกร", "ปีกเทพมังกร", "ผ้าคลุมจักรพรรดิเทพมังกร", String(ItemData.JEWELS[SkyIsleLoot.CHEST].name)]:
		rest = rest.replace(item_word, "#")
	# The pieces the world players really drop there by their own names (WorldGear:
	# มีดคู่เทพมังกรโลหิต, คทาเทพมังกรอรุณ ...).
	for cls in DragonGearData.EPITHETS:
		rest = rest.replace(DragonGearData.weapon_name(String(cls)), "#").replace(DragonGearData.wing_name(String(cls)), "#")
	for boss in _bosses:
		if rest.contains(String(boss)):
			_count("boss")
			var zones: Array = _bosses[boss]
			check(rule_names.has(String(boss)) or facts.any(func(f): return zones.any(func(zone): return (f.fields as Dictionary).has(zone))), "%s is the boss of the speaker's field (%s)" % [boss, tag])
	if not stall:
		for name in _names:
			for verb in VERBS:
				if text.contains(String(verb) + String(name)) and not text.contains("ใคร" + String(verb) + String(name)) and not text.contains("ถ้า" + String(verb)):
					_count("drop" if verb in ["ได้", "ดรอป"] else "named")
					# A name may be the start of a longer one ("ปีกอาร์เคน" of "ปีกอาร์เคน แห่งตำนาน"):
					# the speaker's own longer name said in full counts.
					check(rule_names.has(String(name)) or facts.any(func(f): return (f.named as Dictionary).has(String(name)) or (f.named as Dictionary).keys().any(func(k): return String(k).begins_with(String(name)) and text.contains(String(verb) + String(k)))), "%s really has %s (%s)" % [who, name, tag])
	for title in _gods:
		if text.contains("เป็น" + String(title)):
			check(bool(me.god) and _gods[title] == me["class"], "only a God says it is %s (%s)" % [title, tag])
	# (a skill may hold a guild's name: the summoner's "Alpha Wolves")
	if _guild_like.is_empty():
		for cls in ClassData.IDS:
			for skill in ClassData.pool(cls):
				if WorldPlayers.GUILDS.any(func(x): return String(skill.name).contains(WorldPlayers.guild_name(x))):
					_guild_like.append(String(skill.name))
	var of_guilds := text
	for skill_name in _guild_like:
		of_guilds = of_guilds.replace(String(skill_name), "#")
	for g in WorldPlayers.GUILDS:
		var gname := WorldPlayers.guild_name(g)
		if of_guilds.contains(gname):
			var ok := facts.any(func(f): return int(f.guild) == g or (int(f.guild) > 0 and GuildLeague.next_rivals(int(f.guild), t).has(g)))
			check(ok or (rule_names.has(gname) and WorldPlayers.guild_name(ChatFacts.castle_king(t)) == gname), "%s is its guild or one it meets (%s)" % [gname, tag])


var _guild_like: Array = []


func _count(key: String) -> void:
	stats[key] = int(stats.get(key, 0)) + 1
