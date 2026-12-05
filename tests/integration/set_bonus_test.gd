extends Node3D
## The one set bonus of every class set from ★50 up (SetBonus): the ★50-★200 star
## collections, the ★200 ชุดประจำอาชีพ, the ★250 ชุดเซต and the ★500 ชุดเทวาลัย. Pieces of
## one set among the six slots give 2: HP, 4: ATK/DEF and the class's own line, 6: crit and
## crit damage (the ★500 wings a 7th step), growing tier by tier; the ordinary Lv.1-100 sets
## keep their flat 2/3/4 bonus and a class set piece is never counted twice. Set
## membership comes from what a piece is, so a star ring / amulet saved without a set id
## counts too. Names read with the tier first (ItemData.name_of), the tooltip shows the
## steps with the pieces worn, and the world players' sheets get the same bonus.
##   godot --headless --path . res://tests/integration/set_bonus_test.tscn
var checks := 0
var failures := 0
var _rng := RandomNumberGenerator.new()
const ORDER := ["s50", "s100", "s150", "s200", "divine", "s250", "s500"]


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	await get_tree().process_frame
	InputSetup.ensure_defaults()
	Game.set_process(false)
	GameSettings.load_settings()
	_rng.seed = 5150
	_table()
	_membership()
	_sheet()
	_class_line()
	_names()
	_details()
	_world()
	print("SET BONUS: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _hero(cls: StringName, stars: int) -> void:
	Game.new_profile(cls, "Bonus QA", FaceKit.default_look())
	Game.profile.level = Game.MAX_LEVEL
	Game.paragon()["level"] = stars
	Game.profile["inv"] = []
	Game.profile["storage"] = []
	Game.storage().clear()


func _spend() -> void:
	Game.profile.attrs = StatBuild.ai_attrs(StatBuild.points_for(int(Game.profile.level), int(Game.paragon().level)), Game.profile["class"], Game.adv(), Game.profile.equip, "บุก")


## The six pieces of [param cls]'s [param tier] set.
func _pieces(cls: String, tier: String) -> Dictionary:
	var out := {}
	for slot in SetBonus.SLOTS:
		match tier:
			"divine":
				out[slot] = DivineGearData.item(StringName(cls), slot, _rng)
			"s250":
				out[slot] = SetGearData.item(cls, slot)
			"s500":
				out[slot] = Star500Gear.item(cls, slot)
			_:
				out[slot] = StarProgression.item(StringName(cls), int(SetBonus.STARS[tier]), slot, _rng)
	return out


## The full set's factor on a sheet: every share as one multiplier.
func _weight(shares: Dictionary) -> float:
	var w := 1.0
	for key in shares:
		w *= 1.0 + float(shares[key])
	return w


func _table() -> void:
	check(SetGearData.BONUS == SetBonus.S250 and Star500Gear.BONUS == SetBonus.S500, "the ★250 and ★500 sets read the one table")
	var last := 1.0
	var prev := {}
	for tier in ORDER:
		var full := SetBonus.shares(tier, 6)
		check(SetBonus.shares(tier, 1).is_empty(), "%s: nothing for one piece" % tier)
		check(SetBonus.shares(tier, 2).keys() == ["hp"] and SetBonus.shares(tier, 3) == SetBonus.shares(tier, 2), "%s: two pieces give HP only" % tier)
		var four := SetBonus.shares(tier, 4)
		check(four.has("atk") and is_equal_approx(float(four.atk), float(four.def)) and not four.has("crit"), "%s: four pieces add ATK and DEF alike" % tier)
		check(full.has("crit") and full.has("crit_dmg") and SetBonus.shares(tier, 5) == four, "%s: six pieces add crit and crit damage" % tier)
		check(_weight(full) > last * 1.01, "%s: its full set clearly beats the tier below (x%.3f vs x%.3f)" % [tier, _weight(full), last])
		for key in prev:
			check(float(full.get(key, 0.0)) >= float(prev[key]), "%s: %s never falls under the tier below" % [tier, key])
		last = _weight(full)
		prev = full
	var seven := SetBonus.shares("s500", 7)
	check(is_equal_approx(float(seven.lifesteal), 0.02) and is_equal_approx(float(seven.atk), 0.17) and SetBonus.shares("s250", 7) == SetBonus.shares("s250", 6), "only the ★500 set has the 7th (wings) step")
	# Anchored on what ★250 / ★500 gave before: the full set within 3% on the sheet's power
	# (attack x HP x defence, crit left aside: it is the same).
	var old250 := 1.06 * 1.12 * 1.06
	var old500 := 1.08 * 1.14 * 1.08
	var new250 := SetBonus.shares("s250", 6)
	var new500 := SetBonus.shares("s500", 6)
	check(absf((1.0 + new250.hp) * (1.0 + new250.atk) * (1.0 + new250.def) / old250 - 1.0) < 0.03 and is_equal_approx(float(new250.crit), 0.04) and is_equal_approx(float(new250.crit_dmg), 0.15), "★250 keeps its full-set power")
	check(absf((1.0 + new500.hp) * (1.0 + new500.atk) * (1.0 + new500.def) / old500 - 1.0) < 0.03 and is_equal_approx(float(new500.crit), 0.05) and is_equal_approx(float(new500.crit_dmg), 0.2), "★500 keeps its full-set power")


func _membership() -> void:
	for cls in StarGearData.CLASSES:
		for stars in StarGearData.TIERS:
			for slot in SetBonus.SLOTS:
				var piece := StarProgression.item(StringName(cls), stars, slot, _rng)
				check(SetBonus.set_of(piece) == StarGearData.set_id(cls, stars) and String(piece.set) == SetBonus.set_of(piece), "%s ★%d %s is in its set" % [cls, stars, slot])
		# A ring / amulet saved before they joined the set (no set id) still counts, and loads.
		for slot in ["ring", "amulet"]:
			var old := StarProgression.item(StringName(cls), 150, slot, _rng)
			old["set"] = ""
			old.erase("star_set")
			check(SetBonus.set_of(old) == StarGearData.set_id(cls, 150) and Game._valid_item(old), "%s: an old ★150 %s without a set id counts and loads" % [cls, slot])
		for slot in SetBonus.SLOTS:
			check(SetBonus.set_of(DivineGearData.item(StringName(cls), slot, _rng)) == DivineGearData.set_id(cls), "%s divine %s" % [cls, slot])
			check(SetBonus.set_of(SetGearData.item(cls, slot)) == SetGearData.set_id(cls), "%s ★250 %s" % [cls, slot])
			check(SetBonus.set_of(Star500Gear.item(cls, slot)) == "heaven_%s_500" % cls, "%s ★500 %s" % [cls, slot])
		check(SetBonus.set_of(Star500Gear.item(cls, "wings")) == "heaven_%s_500" % cls, "%s: the ★500 wings are its 7th piece" % cls)
		check(SetBonus.set_of(DragonGearData.weapon(StringName(cls), _rng)) == SetGearData.set_id(cls), "%s: the Dragon God weapon stands in for the ★250 weapon" % cls)
		check(SetBonus.set_of(DragonGearData.wings(StringName(cls), _rng)) == "" and SetBonus.set_of(StarWingData.item(cls, _rng)) == "", "%s: other wings are in no set" % cls)
		check(SetBonus.set_of(ItemData.generate(60, StringName(cls), _rng, 3, "armor")) == "", "%s: an ordinary piece is in no class set" % cls)
	for id in ["star_warrior_50", "star_mage_200", "divine_bard_200", "setgear_lancer_250", "heaven_priest_500"]:
		check(SetBonus.tier_of(id) != "" and SetBonus.label(id).begins_with("★%d " % SetBonus.stars_of(id)), "%s reads as %s" % [id, SetBonus.label(id)])


func _sheet() -> void:
	for tier in ORDER:
		_hero(&"warrior", int(SetBonus.STARS[tier]))
		Game.profile.equip = _pieces("warrior", tier)
		_spend()
		var on := HeroStats.compute(Game.profile)
		SetBonus.enabled = false
		var off := HeroStats.compute(Game.profile)
		SetBonus.enabled = true
		var b := SetBonus.shares(tier, 6)
		check(is_equal_approx(float(on.atk) / float(off.atk), 1.0 + float(b.atk)) and is_equal_approx(float(on.def) / float(off.def), 1.0 + float(b.def)), "%s: six pieces lift ATK and DEF by the table" % tier)
		check(absf(float(on.max_hp) / float(off.max_hp) - (1.0 + float(b.hp))) < 0.001, "%s: and HP" % tier)
		check(is_equal_approx(float(on.crit_dmg) - float(off.crit_dmg), float(b.crit_dmg)) and float(on.crit) > float(off.crit), "%s: and crit / crit damage" % tier)
		check(HeroStats.set_gear_bonus(Game.profile) == b, "%s: HeroStats.set_gear_bonus is the table's" % tier)
		# The star / divine pieces' stored set id no longer adds the ordinary flat bonus.
		var plain := Game.profile.duplicate(true)
		for slot in plain.equip:
			plain.equip[slot]["set"] = ""
		var g1 := HeroStats.gear_bonus(Game.profile)
		var g2 := HeroStats.gear_bonus(plain)
		check(int(g1.hp) == int(g2.hp) and int(g1.atk) == int(g2.atk) and int(g1.def) == int(g2.def), "%s: no ordinary flat set bonus on top" % tier)
		# Another class's set gives nothing.
		var other := Game.profile.duplicate(true)
		other["class"] = "mage"
		check(SetBonus.bonus(other).is_empty(), "%s: another class's set gives nothing" % tier)
	# Two pieces each of three sets: three 2-piece bonuses.
	_hero(&"archer", 200)
	var mix := _pieces("archer", "s50")
	var b100 := _pieces("archer", "s100")
	var b200 := _pieces("archer", "s200")
	mix["helm"] = b100.helm
	mix["boots"] = b100.boots
	mix["ring"] = b200.ring
	mix["amulet"] = b200.amulet
	Game.profile.equip = mix
	check(is_equal_approx(float(SetBonus.bonus(Game.profile).hp), float(SetBonus.S50[2].hp) + float(SetBonus.S100[2].hp) + float(SetBonus.S200[2].hp)) and not SetBonus.bonus(Game.profile).has("atk"), "2+2+2 of three sets: three HP steps, no 4-piece step")
	# The ordinary Lv.1-100 sets keep their flat 2/3/4 piece bonus.
	_hero(&"warrior", 0)
	Game.profile.level = 60
	var a := ItemData.generate(60, &"warrior", _rng, 3, "armor")
	var h := ItemData.generate(60, &"warrior", _rng, 3, "helm")
	a["set"] = "set4"
	h["set"] = "set4"
	var flat := HeroStats.gear_bonus({"class": "warrior", "level": 60, "attrs": {"str": 999, "int": 999, "dex": 999, "vit": 999}, "equip": {"armor": a, "helm": h}})
	a["set"] = ""
	h["set"] = ""
	var none := HeroStats.gear_bonus({"class": "warrior", "level": 60, "attrs": {"str": 999, "int": 999, "dex": 999, "vit": 999}, "equip": {"armor": a, "helm": h}})
	check(int(flat.hp) - int(none.hp) == 15 * int(a.level), "an ordinary set still gives its 2-piece HP")


func _class_line() -> void:
	for tier in ORDER:
		_hero(&"mage", int(SetBonus.STARS[tier]))
		var full := _pieces("mage", tier)
		Game.profile.equip = {"weapon": full.weapon, "armor": full.armor, "ring": full.ring}
		check(not StarProgression.has_full_set(Game.profile, "mage"), "%s: three pieces are not the class line" % tier)
		Game.profile.equip["amulet"] = full.amulet
		check(StarProgression.has_full_set(Game.profile, "mage"), "%s: weapon, armour, ring and amulet make the class line" % tier)
		check(not StarProgression.has_full_set(Game.profile, "priest"), "%s: only the set's own class" % tier)
		var lines := SetBonus.step_lines(tier, "mage")
		check(lines.size() == (4 if tier == "s500" else 3) and lines[1].contains(StarProgression.set_bonus_text("mage").trim_prefix("4 ชิ้น: ")), "%s: the 4-piece line names the class line" % tier)


func _names() -> void:
	var w200 := StarProgression.item(&"warrior", 200, "weapon", _rng)
	check(ItemData.name_of(w200) == "★200 ดาบจักรพรรดิคราส", "a ★200 star weapon (%s)" % ItemData.name_of(w200))
	check(ItemData.name_of(DivineGearData.item(&"warrior", "weapon", _rng)) == "★200 ดาบพันดาบเทวะ", "a divine weapon")
	check(ItemData.name_of(SetGearData.item("warrior", "weapon")) == "★250 " + SetGearData.item_name("warrior", "weapon"), "a ★250 set weapon")
	check(ItemData.name_of(Star500Gear.item("warrior", "wings")) == "★500 " + Star500Gear.item_name("warrior", "wings"), "★500 wings")
	check(ItemData.name_of(StarProgression.item(&"bard", 50, "ring", _rng)).begins_with("★50 แหวน"), "a ★50 ring")
	w200["plus"] = 10
	check(ItemData.name_of(w200) == "+10 ★200 ดาบจักรพรรดิคราส", "the + before it")
	var named := w200.duplicate(true)
	named["name"] = "★200 ดาบจักรพรรดิคราส"
	named["plus"] = 0
	check(ItemData.name_of(named) == "★200 ดาบจักรพรรดิคราส", "never doubled")
	var dragon := DragonGearData.weapon(&"warrior", _rng)
	check(ItemData.name_of(dragon) == String(dragon.name), "the Dragon God weapon keeps its own name")
	var plain := ItemData.generate(80, &"warrior", _rng, 3, "weapon")
	check(not ItemData.name_of(plain).contains("★"), "an ordinary piece has no ★")
	# The stall's sale line and the trade read the same name.
	check(PlayerStall.chat_line("QA", w200, 100).contains("★200 ดาบจักรพรรดิคราส"), "the stall's sale line names it with its tier")


func _details() -> void:
	_hero(&"warrior", 200)
	var full := _pieces("warrior", "s200")
	Game.profile.equip = {"weapon": full.weapon, "armor": full.armor, "helm": full.helm, "ring": full.ring}
	_spend()
	var lines := ItemData.detail_lines(full.ring)
	var text := "\n".join(lines)
	check(text.contains("โบนัสเซต ★200 %s (สวมอยู่ 4/6 ชิ้น)" % StarGearData.set_label("warrior", 200)), "the tooltip names the set and the pieces worn (%s)" % text)
	check(text.contains("2 ชิ้น: HP สูงสุด +4% (ได้แล้ว)") and text.contains("(ได้แล้ว)\n6 ชิ้น") and not text.contains("6 ชิ้น: คริติคอล +2% ดาเมจคริติคอล +10% (ได้แล้ว)"), "steps reached are marked, the rest not")
	check(not text.contains("ใส่ 2/3/4 ชิ้น") and text.count("รับความเสียหายลด 10%") == 1, "no ordinary set line, the class line once")
	_hero(&"warrior", 500)
	Game.profile.equip = {"wings": Star500Gear.item("warrior", "wings")}
	_spend()
	text = "\n".join(ItemData.detail_lines(Star500Gear.item("warrior", "armor")))
	check(text.contains("(สวมอยู่ 1/7 ชิ้น)") and text.contains("7 ชิ้น (รวมปีก)") and text.count("โบนัสเซต") == 1, "the ★500 tooltip counts to seven")
	text = "\n".join(ItemData.detail_lines(SetGearData.item("mage", "armor")))
	check(text.contains("(สำหรับ%s)" % String(ClassData.get_class_data(&"mage").name)), "another class's piece says whose it is")
	text = "\n".join(ItemData.detail_lines(DragonGearData.weapon(&"warrior", _rng)))
	check(text.count("โบนัสเซต ★250") == 1, "the Dragon God weapon shows the ★250 set's bonus once")


func _world() -> void:
	# A world player's sheet (WorldPlayers.profile) gets the same bonus from HeroStats.
	var t := float(WorldPlayers.START_UNIX) + 25.0 * 86400.0
	var seen := 0
	for i in range(0, WorldPlayers.size(), 3):
		var sheet := WorldPlayers.profile(WorldPlayers.member(i, t))
		var b := SetBonus.bonus(sheet)
		if b.is_empty():
			continue
		seen += 1
		var on := HeroStats.compute(sheet)
		SetBonus.enabled = false
		var off := HeroStats.compute(sheet)
		SetBonus.enabled = true
		check(is_equal_approx(float(on.atk) / float(off.atk), 1.0 + float(b.get("atk", 0.0))) and absf(float(on.max_hp) / float(off.max_hp) - (1.0 + float(b.get("hp", 0.0)))) < 0.001, "world player %d: the set bonus on its sheet" % i)
	check(seen > 0, "world players wear class sets (%d)" % seen)
