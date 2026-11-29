extends Node3D
## กล่องซานต้า (SantaBox), headless:
## - the exchange: the weekly collection's "santa" option takes 2 common, 1 rare and 1
##   precious piece of this week's theme for one Santa box (the same at every band), 3 a week;
## - opening: one of EXP / item drop / jewel drop (1/3 each) x3 or x5 (50/50) over many
##   rolls, every pair seen through the real open(); a second box while one runs is
##   refused (kept) with the time left; one hour of real time, then gone; it saves and
##   loads back with the hero;
## - the effect: EXP x N in Game.add_exp, and the equipment / gem / forge jewel drop
##   chances x N in the zone's real kill drop path (Zone._drop_loot, _drop_jewels), capped;
## - the bag's help line, the icon, the HUD line.
##   XDG_DATA_HOME=$(mktemp -d) godot --headless --path . res://tests/integration/santa_box_test.tscn
var checks := 0
var failures := 0


class RecordingZone:
	extends Zone
	var items: Array[Dictionary] = []
	func _ready() -> void: pass
	func _spawn_loot(item: Dictionary, _coins: int, _from: Vector3) -> void:
		if not item.is_empty():
			items.append(item)


class QuietMob:
	extends Mob
	func _ready() -> void: pass


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func thai(year: int, month: int, day: int, hour: int, minute := 0) -> float:
	return float(Time.get_unix_time_from_datetime_dict({"year": year, "month": month, "day": day, "hour": hour, "minute": minute, "second": 0}) - WorldPlayers.TZ)


func pin(t: float) -> void:
	WorldPresence.clock_offset = t - WorldPlayers.now()


func _hero(level := 60) -> void:
	Game.new_profile(&"warrior", "ซานต้าQA", FaceKit.default_look())
	Game.profile.level = level


func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	Announcer.ticking = false
	ZoneData.ensure()
	_item()
	_exchange()
	_rolls()
	_open()
	_save()
	_exp()
	_drops()
	WorldPresence.clock_offset = 0.0
	print("SANTA BOX: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _item() -> void:
	_hero()
	var box := SantaBox.item(2)
	check(ItemData.JEWELS.has(SantaBox.ID) and ItemData.name_of(box) == "กล่องซานต้า", "the box is a named jewel stack")
	check(ItemData.is_stackable(box) and Game._valid_item(box), "it stacks and is a valid item")
	check(ItemLook.icon(box) != null, "it has its own icon")
	check(ItemData.sell_price(SantaBox.item()) > 0, "it sells")
	var help := SantaBox.help(SantaBox.ID)
	check(help.contains("x3") and help.contains("x5") and help.contains("1 ชั่วโมง") and help.contains("1 ใน 3 อย่าง") and help.contains("95%"), "the bag's help states the rules: " + help)
	check(SantaBox.help("xm_gift") == "", "no help for other items")
	Game.add_item(SantaBox.item(1))
	Game.add_item(SantaBox.item(1))
	check(Game.jewel_count(SantaBox.ID) == 2 and Game.profile.inv.filter(func(x): return SantaBox.is_box(x)).size() == 1, "two boxes stack in one slot")


func _exchange() -> void:
	var t := thai(2026, 11, 26, 12)
	pin(t)
	_hero(100)
	var e := WeeklyCollect.option(WeeklyCollect.SANTA)
	check(String(e.get("name", "")) == "กล่องซานต้า" and e.get("need") == [2, 1, 1, 0, 0] and int(e.get("limit", 0)) == 3, "the option: 2 common + 1 rare + 1 precious, 3 a week")
	check(WeeklyCollect.OPTIONS.size() == 7 and String(WeeklyCollect.OPTIONS[0].id) == "set" and String(WeeklyCollect.OPTIONS[5].id) == "p0", "the six options before it stay")
	for tier in WeeklyCollect.TIER_NAMES.size():
		var r := WeeklyCollect.rewards(WeeklyCollect.SANTA, tier, "mage")
		check(int(r.gold) == 0 and (r.items as Array).size() == 1 and SantaBox.is_box(r.items[0]) and int(r.items[0].count) == 1, "one Santa box at band %d" % tier)
	var th := WeeklyCollect.theme_index(WeeklyCollect.week_of(t))
	check(WeeklyCollect.problem(WeeklyCollect.SANTA).contains("ไม่พอ"), "no pieces: refused")
	for k in 3:
		Game.add_item(WeeklyCollect.piece(th, k, [9, 4, 4][k]))
	Game.add_item(WeeklyCollect.piece(th, 3, 1))
	for n in 3:
		var before := [WeeklyCollect.owned(th, 0), WeeklyCollect.owned(th, 1), WeeklyCollect.owned(th, 2), WeeklyCollect.owned(th, 3)]
		check(WeeklyCollect.exchange(WeeklyCollect.SANTA) == "ok", "exchange %d" % (n + 1))
		check(WeeklyCollect.owned(th, 0) == int(before[0]) - 2 and WeeklyCollect.owned(th, 1) == int(before[1]) - 1 and WeeklyCollect.owned(th, 2) == int(before[2]) - 1 and WeeklyCollect.owned(th, 3) == int(before[3]), "it takes exactly 2 / 1 / 1 pieces")
		check(Game.jewel_count(SantaBox.ID) == n + 1, "and gives one box (%d)" % Game.jewel_count(SantaBox.ID))
	check(WeeklyCollect.used(WeeklyCollect.SANTA) == 3 and WeeklyCollect.problem(WeeklyCollect.SANTA).contains("ครบ 3"), "the weekly limit of 3: " + WeeklyCollect.problem(WeeklyCollect.SANTA))
	check(WeeklyCollect.exchange(WeeklyCollect.SANTA) != "ok" and WeeklyCollect.owned(th, 0) == 3 and Game.jewel_count(SantaBox.ID) == 3, "a fourth is refused, nothing taken")
	var saved: Dictionary = Game.profile.duplicate(true)
	check(Game._valid_profile(saved), "the record with santa is a valid save")
	WeeklyCollect.repair(saved)
	check(int((saved[WeeklyCollect.KEY].ex as Dictionary).get(WeeklyCollect.SANTA, 0)) == 3, "repair keeps the santa count")
	# The next week it opens again.
	pin(WeeklyCollect.week_end(WeeklyCollect.week_of(t)) + 60.0)
	check(WeeklyCollect.used(WeeklyCollect.SANTA) == 0, "a new week starts the count over")
	check(WeeklyCollect.help(WeeklyCollect.piece_id(th, 0)).contains("กล่องซานต้า"), "the pieces' help names the box")


func _rolls() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2412
	var kinds := [0, 0, 0]
	var mults := {3: 0, 5: 0}
	var n := 30000
	for i in n:
		var r := SantaBox.roll(rng)
		kinds[int(r[0])] += 1
		mults[int(r[1])] += 1
	for k in 3:
		var share := float(kinds[k]) / n
		check(absf(share - 1.0 / 3.0) < 0.015, "%s about 1/3 (%.3f)" % [SantaBox.KINDS[k], share])
	check(mults.size() == 2 and absf(float(mults[3]) / n - 0.5) < 0.015, "x3 / x5 half and half (%d / %d)" % [mults[3], mults[5]])


func _open() -> void:
	var t := thai(2026, 11, 26, 13)
	pin(t)
	_hero(60)
	# The real open(), many times (each an hour apart): every kind and N turns up.
	var seen := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var counts := {"exp": 0, "gear": 0, "jewel": 0}
	for i in 600:
		Game.add_item(SantaBox.item())
		var r := SantaBox.open(rng)
		if not bool(r.ok):
			check(false, "open %d: %s" % [i, String(r.text)])
		seen["%s%d" % [r.kind, int(r.mult)]] = true
		counts[String(r.kind)] = int(counts.get(String(r.kind), 0)) + 1
		pin(t + float(i + 1) * 3601.0)
	check(seen.size() == 6, "every kind x3 and x5 seen (%s)" % str(seen.keys()))
	for k in counts:
		check(int(counts[k]) > 160 and int(counts[k]) < 240, "%s about a third of 600 opens (%d)" % [k, int(counts[k])])
	check(Game.jewel_count(SantaBox.ID) == 0, "each open takes one box")
	# Refused while one runs.
	t = thai(2026, 11, 27, 20)
	_hero(60)
	pin(t)
	Game.add_item(SantaBox.item(2))
	check(SantaBox.text() == "" and SantaBox.kind() == "" and SantaBox.mult() == 1, "no boost before opening")
	var toasts: Array = []
	var sink := func(text: String, _kind: StringName): toasts.append(text)
	Game.toast.connect(sink)
	var first := SantaBox.open()
	check(bool(first.ok) and String(first.text).begins_with("เปิดกล่องซานต้า ได้ ") and String(first.text).ends_with("นาน 1 ชั่วโมง!"), "the opening message: " + String(first.text))
	check(SantaBox.kind() == String(first.kind) and SantaBox.mult() == int(first.mult) and Game.jewel_count(SantaBox.ID) == 1, "the boost runs, one box used")
	check(SantaBox.text().begins_with("กล่องซานต้า: %s x%d เหลือ 60 นาที" % [SantaBox.kind_name(SantaBox.kind()), SantaBox.mult()]), "HUD line: " + SantaBox.text())
	pin(t + 18 * 60)
	var second := SantaBox.open()
	check(not bool(second.ok) and String(second.text).contains("เหลือ 42 นาที") and Game.jewel_count(SantaBox.ID) == 1, "a second box is refused with the time left, kept: " + String(second.text))
	check(SantaBox.text().contains("เหลือ 42 นาที"), "42 minutes left after 18: " + SantaBox.text())
	# The bag's button does the same (GameMenu._open_santa_box): a toast either way.
	var menu := GameMenu.new()
	add_child(menu)
	menu._open_santa_box()
	check(toasts.size() > 0 and String(toasts[-1]).contains("ยังทำงานอยู่"), "the bag's button says why it waits")
	menu.queue_free()
	pin(t + 3599)
	check(SantaBox.kind() != "" and SantaBox.text().contains("1 นาที"), "one minute left at 59:59")
	pin(t + 3600)
	check(SantaBox.kind() == "" and SantaBox.mult() == 1 and SantaBox.text() == "" and SantaBox.exp_mult() == 1.0, "gone after one hour of real time")
	check(SantaBox.gear(0.1) == 0.1 and SantaBox.jewel(0.1) == 0.1, "drop chances back to normal")
	menu = GameMenu.new()
	add_child(menu)
	menu._open_santa_box()
	check(SantaBox.kind() != "" and Game.jewel_count(SantaBox.ID) == 0 and String(toasts[-1]).begins_with("เปิดกล่องซานต้า"), "the next box opens from the bag's button once it ran out")
	menu.queue_free()
	Game.toast.disconnect(sink)
	check(SantaBox.open().text == "ไม่มีกล่องซานต้า" or not bool(SantaBox.open().ok), "no box: nothing opens")


func _save() -> void:
	var t := thai(2026, 11, 28, 10)
	pin(t)
	Game.slot = 3
	_hero(60)
	Game.add_item(SantaBox.item(2))
	Game.profile.flags[SantaBox.UNTIL] = 0
	var r := SantaBox.open()
	check(bool(r.ok), "opened before saving")
	check(Game._valid_profile(Game.profile), "the boost is a valid save")
	check(Game.save(), "saved")
	Game.profile.flags.erase(SantaBox.UNTIL)
	check(SantaBox.kind() == "", "(the live profile forgets it)")
	# Closed for 40 minutes, then loaded again: the boost kept running.
	pin(t + 40 * 60)
	check(Game.load_game(3), "loaded")
	check(SantaBox.kind() == String(r.kind) and SantaBox.mult() == int(r.mult) and SantaBox.text().contains("เหลือ 20 นาที"), "the boost came back with 20 minutes left: " + SantaBox.text())
	check(Game.jewel_count(SantaBox.ID) == 1, "the box left over came back")
	pin(t + 3600)
	check(SantaBox.kind() == "", "and ran out on time")


## EXP x N with every other multiplier.
func _exp() -> void:
	var t := thai(2026, 11, 26, 14)
	pin(t)
	_hero(30)
	Game.profile.exp = 0
	Game.add_exp(100)
	var plain := int(Game.profile.exp)
	check(plain > 0, "plain EXP %d" % plain)
	for n in SantaBox.MULTS:
		for k in ["exp", "gear"]:
			Game.profile.flags[SantaBox.UNTIL] = int(t) + 3600
			Game.profile.flags[SantaBox.KIND] = SantaBox.KINDS.find(k)
			Game.profile.flags[SantaBox.MULT] = n
			Game.profile.exp = 0
			Game.add_exp(100)
			var want := plain * n if k == "exp" else plain
			check(absi(int(Game.profile.exp) - want) <= n, "%s x%d: EXP %d (want %d)" % [k, n, int(Game.profile.exp), want])
	# With the Halloween potion too: both multiply.
	Game.profile.flags[SantaBox.KIND] = 0
	Game.profile.flags[SantaBox.MULT] = 5
	Game.profile.flags[Game.BOOST_UNTIL] = int(t) + 3600
	Game.profile.flags[Game.BOOST_MULT] = 2
	Game.profile.exp = 0
	Game.add_exp(100)
	check(absi(int(Game.profile.exp) - plain * 10) <= 10, "Halloween x2 and Santa x5 multiply: %d" % int(Game.profile.exp))
	Game.profile.flags.erase(Game.BOOST_UNTIL)
	Game.profile.flags.erase(SantaBox.UNTIL)


func _boost(k: String, n: int) -> void:
	Game.profile.flags[SantaBox.UNTIL] = int(round(WorldPresence.clock())) + 3600
	Game.profile.flags[SantaBox.KIND] = SantaBox.KINDS.find(k)
	Game.profile.flags[SantaBox.MULT] = n


## The kill path: equipment and gems from Zone._drop_loot, forge jewels from _drop_jewels.
func _run(kills: int) -> Dictionary:
	var zone := RecordingZone.new()
	zone.zone_id = &"volcano"
	zone.data = ZoneData.get_zone(&"volcano")
	zone.rng.seed = 7
	add_child(zone)
	zone.set_process(false)
	var mob := QuietMob.new()
	mob.setup(StringName(zone.data.camps[0].monsters[0]), 40, Vector3.ZERO, null)
	zone.add_child(mob)
	mob.set_physics_process(false)
	for i in kills:
		zone._drop_loot(mob)
	var out := {"gear": 0, "gem": 0, "forge": 0}
	for it in zone.items:
		match String(it.get("kind", "")):
			"equip":
				out.gear += 1
			"gem":
				out.gem += 1
			"jewel":
				if String(it.id) in ["purple", "pink", "chaos"]:
					out.forge += 1
	zone.free()
	return out


func _drops() -> void:
	var t := thai(2026, 11, 26, 15)
	pin(t)
	_hero(40)
	Game.profile.flags["loot_mask"] = 31
	var loot: Dictionary = ZoneData.get_zone(&"volcano").get("loot", {})
	var gear_rate := float(loot.get("gear", Zone.DROP_RATE_GEAR))
	var gem_rate := float(loot.get("gem", Zone.DROP_RATE_GEM))
	var kills := 6000
	var base := _run(kills)
	check(absf(float(base.gear) / kills - gear_rate) < 0.02, "plain gear drops at %.2f (%d)" % [gear_rate, base.gear])
	for n in SantaBox.MULTS:
		_boost("gear", n)
		var g := _run(kills)
		var want_gear := minf(SantaBox.CHANCE_CAP, gear_rate * n)
		check(absf(float(g.gear) / kills - want_gear) < 0.03, "item drop x%d: gear chance %.3f -> %.3f (want %.3f)" % [n, gear_rate, float(g.gear) / kills, want_gear])
		check(absf(float(g.gem) / kills - gem_rate) < 0.02 and absf(float(g.forge) - float(base.forge)) < float(base.forge) * 0.35 + 10.0, "item drop x%d leaves gems and jewels alone (%d gems, %d jewels)" % [n, g.gem, g.forge])
		_boost("jewel", n)
		var j := _run(kills)
		var want_gem := minf(SantaBox.CHANCE_CAP, gem_rate * n)
		check(absf(float(j.gem) / kills - want_gem) < 0.03, "jewel drop x%d: gem chance %.3f -> %.3f (want %.3f)" % [n, gem_rate, float(j.gem) / kills, want_gem])
		check(float(j.forge) > float(base.forge) * n * 0.75 and float(j.forge) < float(base.forge) * n * 1.25, "jewel drop x%d: forge jewels %d -> %d" % [n, base.forge, j.forge])
		check(absf(float(j.gear) / kills - gear_rate) < 0.02, "jewel drop x%d leaves gear alone (%d)" % [n, j.gear])
	# The cap: a big chance never passes 95%, and never drops.
	_boost("gear", 5)
	check(is_equal_approx(SantaBox.gear(0.5), SantaBox.CHANCE_CAP) and is_equal_approx(SantaBox.gear(0.98), 0.98) and is_equal_approx(SantaBox.gear(0.01), 0.05) and SantaBox.jewel(0.01) == 0.01, "x5 of 50% is capped at 95%, 98% stays, 1% -> 5%; jewels untouched")
	Game.profile.flags.erase(SantaBox.UNTIL)
