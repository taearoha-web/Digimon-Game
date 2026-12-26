extends Node3D
## กล่องซานต้า (SantaBox), headless:
## - the exchange: the weekly collection's "santa" option takes 2 common, 1 rare and 1
##   precious piece of this week's theme for one Santa box (the same at every band), 3 a week;
## - opening: all three of EXP / item drop / jewel drop at once, x3 or x5 (50/50) over many
##   rolls, every pair seen through the real open(); a second box while one runs is
##   refused (kept) with the time left; one hour of real time, then gone; it saves and
##   loads back with the hero;
## - the effect: EXP x N in Game.add_exp, and the equipment / forge jewel drop
##   chances x N in the zone's real kill drop path (Zone._drop_loot, _drop_jewels), capped;
## - the bag's help line, the icon, the HUD line;
## - every other drop path (cover): the ★500 gear and its cores, Lotus Scales, the sky
##   isle's chests / eggs / fragments, the golden monster, mount materials, the weekly
##   pieces and the Christmas boxes, a boss's sure counts x N and the extra copies of a
##   sure piece;
## - the world players (ai): they exchange Santa boxes from their weekly pieces at the
##   cost, at most AI_BOXES a week, open them one at a time in their own play hours, and the boost
##   really moves their EXP, their weekly pieces and their gear simulation, the same
##   every time.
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
	_refund()
	_open()
	_save()
	_exp()
	_drops()
	_cover()
	_ai()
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
	check(help.contains("x3") and help.contains("x5") and help.contains("1 ชั่วโมง") and help.contains("ครบทั้ง 3 อย่าง") and help.contains("x10 โอกาส 10%") and help.contains("95%"), "the bag's help states the rules: " + help)
	check(SantaBox.help("xm_gift") == "", "no help for other items")
	Game.add_item(SantaBox.item(1))
	Game.add_item(SantaBox.item(1))
	check(Game.jewel_count(SantaBox.ID) == 2 and Game.profile.inv.filter(func(x): return SantaBox.is_box(x)).size() == 1, "two boxes stack in one slot")


func _exchange() -> void:
	var t := thai(2026, 11, 26, 12)
	pin(t)
	_hero(100)
	var e := WeeklyCollect.option(WeeklyCollect.SANTA)
	check(String(e.get("name", "")) == "กล่องซานต้า" and e.get("need") == [2, 1, 1, 0, 0] and not e.has("limit"), "the option: 2 common + 1 rare + 1 precious, as often as the pieces last")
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
	check(WeeklyCollect.used(WeeklyCollect.SANTA) == 3 and WeeklyCollect.problem(WeeklyCollect.SANTA) == "" and WeeklyCollect.most(WeeklyCollect.SANTA) == 1, "no weekly limit: a fourth is open while the pieces last")
	Game.add_item(WeeklyCollect.piece(th, 0, 60))
	Game.add_item(WeeklyCollect.piece(th, 1, 40))
	Game.add_item(WeeklyCollect.piece(th, 2, 24))
	check(WeeklyCollect.most(WeeklyCollect.SANTA) == 25, "the pieces allow 25 more (%d)" % WeeklyCollect.most(WeeklyCollect.SANTA))
	check(WeeklyCollect.exchange(WeeklyCollect.SANTA, -1.0, 26) != "ok" and Game.jewel_count(SantaBox.ID) == 3, "26 in one go is refused, nothing taken")
	check(WeeklyCollect.exchange(WeeklyCollect.SANTA, -1.0, 25) == "ok" and Game.jewel_count(SantaBox.ID) == 28 and WeeklyCollect.used(WeeklyCollect.SANTA) == 28, "25 in one go: 28 boxes")
	check(WeeklyCollect.owned(th, 0) == 13 and WeeklyCollect.owned(th, 1) == 16 and WeeklyCollect.owned(th, 2) == 0 and WeeklyCollect.owned(th, 3) == 1, "for exactly 25 times the cost")
	# The record's count stops where the save check does.
	(WeeklyCollect.data().ex as Dictionary)[WeeklyCollect.SANTA] = WeeklyCollect.EX_MAX
	Game.add_item(WeeklyCollect.piece(th, 2, 1))
	check(WeeklyCollect.exchange(WeeklyCollect.SANTA) == "ok" and WeeklyCollect.used(WeeklyCollect.SANTA) == WeeklyCollect.EX_MAX and Game._valid_profile(Game.profile), "past %d the count stands still and the save stays valid" % WeeklyCollect.EX_MAX)
	(WeeklyCollect.data().ex as Dictionary)[WeeklyCollect.SANTA] = 3
	Game._spend_jewels(SantaBox.ID, 26)
	var saved: Dictionary = Game.profile.duplicate(true)
	check(Game._valid_profile(saved), "the record with santa is a valid save")
	WeeklyCollect.repair(saved)
	check(int((saved[WeeklyCollect.KEY].ex as Dictionary).get(WeeklyCollect.SANTA, 0)) == 3, "repair keeps the santa count")
	# The next week it opens again.
	pin(WeeklyCollect.week_end(WeeklyCollect.week_of(t)) + 60.0)
	check(WeeklyCollect.used(WeeklyCollect.SANTA) == 0, "a new week starts the count over")
	check(WeeklyCollect.help(WeeklyCollect.piece_id(th, 0)).contains("กล่องซานต้า"), "the pieces' help names the box")


## Boxes opened when a box gave one boost come back once: the week's exchanged boxes less
## those held (bag and storage), at least the one running (that old boost ends); a new
## hero gets nothing, and it never runs twice.
func _refund() -> void:
	_hero(60)
	check(SantaBox.refund_old() == 0 and Game.jewel_count(SantaBox.ID) == 0, "a new hero has nothing given back")
	Game.profile.flags.erase(SantaBox.REFUND_FLAG)
	Game.profile[WeeklyCollect.KEY] = {"week": SantaBox.REFUND_WEEK, "pts": 0, "got": [0, 0, 0, 0, 0], "ex": {WeeklyCollect.SANTA: 3}}
	Game.add_item(SantaBox.item(1))
	Game.profile.flags[SantaBox.UNTIL] = int(WorldPresence.clock()) + 1200
	Game.profile.flags[SantaBox.KIND] = 1
	Game.profile.flags[SantaBox.MULT] = 5
	check(SantaBox.refund_old() == 2 and Game.jewel_count(SantaBox.ID) == 3, "3 exchanged, 1 still held: 2 given back (%d in the bag)" % Game.jewel_count(SantaBox.ID))
	check(SantaBox.kind() == "" and SantaBox.left() == 0.0, "the old one-kind boost is ended")
	check(SantaBox.refund_old() == 0 and Game.jewel_count(SantaBox.ID) == 3, "and only once")
	Game.profile.flags.erase(SantaBox.REFUND_FLAG)
	Game.profile[WeeklyCollect.KEY] = {"week": SantaBox.REFUND_WEEK + 1, "pts": 0, "got": [0, 0, 0, 0, 0], "ex": {}}
	Game.profile.flags[SantaBox.UNTIL] = int(WorldPresence.clock()) - 60
	Game.profile.flags[SantaBox.KIND] = 0
	Game.profile.flags[SantaBox.MULT] = 3
	check(SantaBox.refund_old() == 1 and Game.jewel_count(SantaBox.ID) == 4, "an old box opened, its week gone: that one comes back")
	var r := SantaBox.open()
	check(bool(r.ok) and String(r.kind) == "all" and SantaBox.exp_mult() > 1.0 and SantaBox.mult_of("gear") > 1.0 and SantaBox.mult_of("jewel") > 1.0, "opened again: all three boosts (%s)" % r.text)
	Game.profile.flags.erase(SantaBox.UNTIL)


func _rolls() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2412
	var all := 0
	var mults := {3: 0, 5: 0, 10: 0}
	var n := 30000
	for i in n:
		var r := SantaBox.roll(rng)
		all += 1 if int(r[0]) == SantaBox.ALL else 0
		mults[int(r[1])] += 1
	check(all == n, "every box gives all three boosts, EXP, items and jewels (%d of %d)" % [all, n])
	check(mults.size() == 3 and absf(float(mults[10]) / n - 0.10) < 0.01 and absf(float(mults[3]) / n - 0.45) < 0.015 and absf(float(mults[5]) / n - 0.45) < 0.015, "x3 45%%, x5 45%%, x10 10%% (%d / %d / %d)" % [mults[3], mults[5], mults[10]])


func _open() -> void:
	var t := thai(2026, 11, 26, 13)
	pin(t)
	_hero(60)
	# The real open(), many times (each an hour apart): all three boosts every time, every N turns up.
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
	check(seen.size() == 3 and seen.has("all3") and seen.has("all5") and seen.has("all10"), "every box all three boosts, x3, x5 and x10 seen (%s)" % str(seen.keys()))
	check(int(counts.get("all", 0)) == 600, "all 600 opens give all three (%d)" % int(counts.get("all", 0)))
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
	check(SantaBox.kind() == "all" and SantaBox.exp_mult() == float(first.mult) and SantaBox.mult_of("gear") == float(first.mult) and SantaBox.mult_of("jewel") == float(first.mult), "one box: EXP, item drops and jewel drops all x%d" % int(first.mult))
	check(String(first.text).contains(SantaBox.ALL_NAME), "its line names all three (%s)" % first.text)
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


## The kill path: equipment from Zone._drop_loot, forge jewels from _drop_jewels (never a gem).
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
	var kills := 6000
	var base := _run(kills)
	check(absf(float(base.gear) / kills - gear_rate) < 0.02, "plain gear drops at %.2f (%d)" % [gear_rate, base.gear])
	check(int(base.gem) == 0, "a kill never drops a gem (the gem system is gone)")
	for n in SantaBox.MULTS:
		_boost("gear", n)
		var g := _run(kills)
		var want_gear := minf(SantaBox.CHANCE_CAP, gear_rate * n)
		check(absf(float(g.gear) / kills - want_gear) < 0.03, "item drop x%d: gear chance %.3f -> %.3f (want %.3f)" % [n, gear_rate, float(g.gear) / kills, want_gear])
		check(absf(float(g.forge) - float(base.forge)) < float(base.forge) * 0.35 + 10.0, "item drop x%d leaves jewels alone (%d jewels)" % [n, g.forge])
		_boost("jewel", n)
		var j := _run(kills)
		check(int(j.gem) == 0, "jewel drop x%d: still no gems" % n)
		check(float(j.forge) > float(base.forge) * n * 0.75 and float(j.forge) < float(base.forge) * n * 1.25, "jewel drop x%d: forge jewels %d -> %d" % [n, base.forge, j.forge])
		check(absf(float(j.gear) / kills - gear_rate) < 0.02, "jewel drop x%d leaves gear alone (%d)" % [n, j.gear])
	# The cap: a big chance never passes 95%, and never drops.
	_boost("gear", 5)
	check(is_equal_approx(SantaBox.gear(0.5), SantaBox.CHANCE_CAP) and is_equal_approx(SantaBox.gear(0.98), 0.98) and is_equal_approx(SantaBox.gear(0.01), 0.05) and SantaBox.jewel(0.01) == 0.01, "x5 of 50% is capped at 95%, 98% stays, 1% -> 5%; jewels untouched")
	Game.profile.flags.erase(SantaBox.UNTIL)


## Share of `tries` rolls of `f` (a Callable returning true for a hit).
func _rate(tries: int, f: Callable) -> float:
	var hits := 0
	for k in tries:
		if f.call():
			hits += 1
	return float(hits) / float(tries)


func _count_of(items: Array, id: String) -> int:
	var n := 0
	for it in items:
		if String((it as Dictionary).get("id", "")) == id:
			n += int((it as Dictionary).get("count", 1))
	return n


## Every other drop path the boost covers (Task: "ครอบคลุมทั้งหมด").
func _cover() -> void:
	var t := thai(2026, 11, 26, 16)
	pin(t)
	_hero(40)
	Game.profile.flags.erase(SantaBox.UNTIL)
	var r := RandomNumberGenerator.new()
	var help := SantaBox.help(SantaBox.ID)
	check(help.contains("ครอบคลุมทุกการดรอป") and help.contains("500 ดาว") and help.contains("เกล็ดบัวดารา") and help.contains("ของอีเว้น") and help.contains("x3/x5"), "the help says every drop is covered: " + help)
	# Copies of a sure piece: 1 without a boost (no roll drawn), 1..N and about 1+(N-1)/2 with one.
	r.seed = 5
	var st := r.state
	check(SantaBox.copies(r) == 1 and r.state == st, "no boost: one piece, no roll")
	for n in SantaBox.MULTS:
		_boost("gear", n)
		var total := 0
		var lo := 99
		var hi := 0
		for k in 4000:
			var c := SantaBox.copies(r)
			total += c
			lo = mini(lo, c)
			hi = maxi(hi, c)
		var mean := float(total) / 4000.0
		check(lo == 1 and hi == n and absf(mean - (1.0 + float(n - 1) * SantaBox.COPY_CHANCE)) < 0.08, "x%d: a sure piece drops 1-%d copies, %.2f on average" % [n, n, mean])
		_boost("jewel", n)
		check(SantaBox.copies(r) == 1, "x%d jewel boost adds no copies" % n)
	for n in SantaBox.MULTS:
		# ★500 gear (Star500Gear.drop): the piece under the item boost, the cores under the jewel one.
		Game.profile.flags.erase(SantaBox.UNTIL)
		r.seed = 11
		var piece := func() -> bool: return Star500Gear.is_item(Star500Gear.drop(r, &"warrior", false))
		var core := func() -> bool: return String(Star500Gear.drop(r, &"warrior", false).get("id", "")) == Star500Gear.CORE
		var p0 := _rate(60000, piece)
		var c0 := _rate(60000, core)
		_boost("gear", n)
		var p1 := _rate(60000, piece)
		_boost("jewel", n)
		var c1 := _rate(60000, core)
		check(p1 > p0 * n * 0.75 and p1 < p0 * n * 1.3 + 0.001, "x%d: ★500 piece %.4f -> %.4f" % [n, p0, p1])
		check(c1 > c0 * n * 0.8 and c1 < c0 * n * 1.2, "x%d: แก่นเทวาลัย %.4f -> %.4f" % [n, c0, c1])
		Game.profile.flags.erase(SantaBox.UNTIL)
		var boss_cores := 0
		for k in 400:
			var d := Star500Gear.drop(r, &"warrior", true)
			if String(d.get("id", "")) == Star500Gear.CORE:
				boss_cores = maxi(boss_cores, int(d.count))
		_boost("jewel", n)
		var boss_cores_n := 0
		for k in 400:
			var d := Star500Gear.drop(r, &"warrior", true)
			if String(d.get("id", "")) == Star500Gear.CORE:
				boss_cores_n = maxi(boss_cores_n, int(d.count))
		check(boss_cores == int(Star500Gear.BOSS_CORES[1]) and boss_cores_n == int(Star500Gear.BOSS_CORES[1]) * n, "x%d: a boss's cores %d -> %d at most" % [n, boss_cores, boss_cores_n])
		# Lotus Scales: the jewel boost (a chance; a boss's sure count x N).
		Game.profile.flags.erase(SantaBox.UNTIL)
		var sc := func() -> bool: return EndgameFields.scale_count(false, false, 0.0, r) > 0
		var s0 := _rate(60000, sc)
		_boost("jewel", n)
		var s1 := _rate(60000, sc)
		check(s1 > s0 * n * 0.8 and s1 < s0 * n * 1.2 and EndgameFields.scale_count(true, false, 0.0, r) == EndgameFields.SCALE_BOSS * n, "x%d: Lotus Scales %.4f -> %.4f, a boss's %d" % [n, s0, s1, EndgameFields.scale_count(true, false, 0.0, r)])
		_boost("gear", n)
		check(EndgameFields.scale_count(true, false, 0.0, r) == EndgameFields.SCALE_BOSS, "x%d item boost leaves the scales alone" % n)
		# The sky isle: fragments (a material: jewel), chests and eggs (items: gear); a boss's sure ones x N.
		var isle := {}
		for k in ["off", "gear", "jewel"]:
			if k == "off":
				Game.profile.flags.erase(SantaBox.UNTIL)
			else:
				_boost(k, n)
			r.seed = 21
			var got := {SkyIsleLoot.FRAGMENT: 0, SkyIsleLoot.CHEST: 0, SkyIsleLoot.EGG: 0}
			for m in 40000:
				var items := SkyIsleLoot.kill_drops(&"warrior", false, false, 0.0, r)
				for id in got:
					got[id] = int(got[id]) + _count_of(items, String(id))
			isle[k] = got
			var boss := SkyIsleLoot.kill_drops(&"warrior", true, false, 0.0, r)
			isle[k + "_boss"] = [_count_of(boss, SkyIsleLoot.CHEST), _count_of(boss, SkyIsleLoot.FRAGMENT)]
		var off: Dictionary = isle.off
		var ratio := func(k: String, id: String) -> float: return float((isle[k] as Dictionary)[id]) / maxf(1.0, float(off[id]))
		# Fragments are rare (about 40 in 40,000 kills): measured against the published rate,
		# not against one small unboosted sample.
		var frag := func(k: String) -> float: return float((isle[k] as Dictionary)[SkyIsleLoot.FRAGMENT]) / (SkyIsleLoot.FRAGMENT_DROP * 40000.0)
		check(frag.call("off") > 0.6 and frag.call("off") < 1.4 and frag.call("jewel") > n * 0.7 and frag.call("jewel") < n * 1.35 and frag.call("gear") < 1.4, "x%d: isle fragments under the jewel boost (%s)" % [n, isle])
		check(ratio.call("gear", SkyIsleLoot.CHEST) > n * 0.8 and ratio.call("gear", SkyIsleLoot.CHEST) < n * 1.2 and ratio.call("jewel", SkyIsleLoot.CHEST) < 1.2, "x%d: isle chests under the item boost" % n)
		check(ratio.call("gear", SkyIsleLoot.EGG) > n * 0.6 and ratio.call("gear", SkyIsleLoot.EGG) < n * 1.5, "x%d: dragon eggs under the item boost" % n)
		check(int(isle.gear_boss[0]) >= SkyIsleLoot.CHEST_BOSS * n and int(isle.jewel_boss[1]) >= SkyIsleLoot.BOSS_FRAGMENTS * n and int(isle.off_boss[0]) < SkyIsleLoot.CHEST_BOSS * n, "x%d: the isle boss's sure chests and fragments x N (%s)" % [n, [isle.off_boss, isle.gear_boss, isle.jewel_boss]])
		# The golden monster: its sure jewels x N, its chances raised (jewel boost).
		Game.profile.flags.erase(SantaBox.UNTIL)
		var gold0 := Zone.golden_drops(r)
		_boost("jewel", n)
		var gold1 := Zone.golden_drops(r)
		var chaos := _rate(20000, func() -> bool: return _count_of(Zone.golden_drops(r), "chaos") > 0)
		check(_count_of(gold0, "purple") == 1 and _count_of(gold1, "purple") == n and _count_of(gold1, "pink") == n and absf(chaos - minf(SantaBox.CHANCE_CAP, WorldEvents.GOLDEN_CHAOS * n)) < 0.03, "x%d: the golden monster's jewels x N, chaos %.2f" % [n, chaos])
		# Mount materials: the jewel boost.
		Game.profile.flags.erase(SantaBox.UNTIL)
		var wolf := MountData.mat_of(MountData.ORDER[0])
		var m0 := _rate(40000, func() -> bool: return _count_of(Zone.mount_mat_drops(0.0, r), wolf) > 0)
		_boost("jewel", n)
		var m1 := _rate(40000, func() -> bool: return _count_of(Zone.mount_mat_drops(0.0, r), wolf) > 0)
		check(m1 > m0 * n * 0.8 and m1 < m0 * n * 1.2, "x%d: mount materials %.4f -> %.4f" % [n, m0, m1])
		# The weekly pieces and the Christmas boxes: event items under the item boost.
		var field := ZoneData.get_zone(&"volcano")
		var wt := WeeklyCollect.week_start(WeeklyCollect.week_of(t)) + 3600.0
		Game.profile.flags.erase(SantaBox.UNTIL)
		var w0 := _rate(30000, func() -> bool: return not WeeklyCollect.kill_drops(field, "", 0.0, wt, r).is_empty())
		_boost("gear", n)
		var w1 := _rate(30000, func() -> bool: return not WeeklyCollect.kill_drops(field, "", 0.0, wt, r).is_empty())
		check(w1 > w0 * n * 0.75 and w1 < w0 * n * 1.25, "x%d: weekly pieces %.4f -> %.4f" % [n, w0, w1])
		var xt := float(Christmas.START) + 3600.0
		Game.profile.flags.erase(SantaBox.UNTIL)
		var x0 := _rate(30000, func() -> bool: return not Christmas.kill_drops(field, false, xt, r).is_empty())
		var xb0 := _count_of(Christmas.kill_drops(field, true, xt, r), Christmas.GIFT)
		_boost("gear", n)
		var x1 := _rate(30000, func() -> bool: return not Christmas.kill_drops(field, false, xt, r).is_empty())
		var xb1 := _count_of(Christmas.kill_drops(field, true, xt, r), Christmas.GIFT)
		check(x1 > x0 * n * 0.75 and x1 < x0 * n * 1.25 and xb1 == xb0 * n, "x%d: Christmas boxes %.4f -> %.4f, a boss's %d -> %d" % [n, x0, x1, xb0, xb1])
		# ดินแดนเทวาลัย's boss: its sure set core and scales x N (jewel), its sure potions x N (item).
		Game.profile.flags.erase(SantaBox.UNTIL)
		var h0 := HeavenRealmData.kill_drops(&"warrior", true, false, 0.0, r)
		_boost("jewel", n)
		var h1 := HeavenRealmData.kill_drops(&"warrior", true, false, 0.0, r)
		_boost("gear", n)
		var h2 := HeavenRealmData.kill_drops(&"warrior", true, false, 0.0, r)
		check(_count_of(h1, HeavenRealmData.SET_CORE) == _count_of(h0, HeavenRealmData.SET_CORE) * n and _count_of(h1, EndgameFields.SCALE) == HeavenRealmData.SCALE_BOSS * n and _count_of(h2, "hp_god") == _count_of(h0, "hp_god") * n and _count_of(h2, EndgameFields.SCALE) == HeavenRealmData.SCALE_BOSS, "x%d: the heavenly boss's sure drops x N by kind" % n)
		# A boss's sure 200★ jewellery: further copies under the item boost.
		var rings := 0
		for k in 2000:
			rings += EndgameFields.jewelry(&"warrior", true, false, r).size()
		check(absf(float(rings) / 2000.0 - (1.0 + float(n - 1) * SantaBox.COPY_CHANCE)) < 0.12, "x%d: a boss's sure ring / amulet %.2f copies" % [n, float(rings) / 2000.0])
	Game.profile.flags.erase(SantaBox.UNTIL)


func players_first() -> int:
	return _ai_players(1)[0]


## Hardcore roster players (they play every day: they get their boxes).
func _ai_players(count: int) -> Array[int]:
	var out: Array[int] = []
	for i in WorldPlayers.ROSTER.size():
		if String(WorldPlayers.entry(i).style) == "hardcore" and not WorldPlayers.entry(i).has("join"):
			out.append(i)
		if out.size() >= count:
			break
	return out



## The forge simulation's shares (WorldGear.santa_shares: kills, item finds, jewel finds)
## for each box's hour, each x `c` (the candies' factors, or 1s without them).
func _sim_shares(exp_box: Dictionary, gear_box: Dictionary, jewel_box: Dictionary, who: Dictionary, c: Array, how: String) -> void:
	if not exp_box.is_empty():
		var i := int(who[0])
		var m := float(exp_box.m)
		# The gear simulation reads a 1/N share of the kills for that boosted work.
		var sim := WorldGear._new_sim(i)
		var sh := WorldGear.santa_shares(i, sim, WorldPlayers.work_at(i, float(exp_box.t0)), WorldPlayers.work_at(i, float(exp_box.t1)))
		check(absf(float(sh[0]) - float(c[0]) / m) < 0.02 * float(c[0]) and absf(float(sh[1]) - m * float(c[1])) < 0.02 * float(c[1]) and absf(float(sh[2]) - m * float(c[2])) < 0.02 * float(c[2]), "the forge sim, %s: the hour's kills as many as ever (share 1/N), its items and jewels x N (%s)" % [how, sh])
	if not gear_box.is_empty():
		var i := int(who[1])
		var m := float(gear_box.m)
		var sim := WorldGear._new_sim(i)
		var wa := WorldPlayers.work_at(i, float(gear_box.t0))
		var wz := WorldPlayers.work_at(i, float(gear_box.t1))
		var sh := WorldGear.santa_shares(i, sim, wa, wz)
		check(absf(float(sh[1]) - m * float(c[1])) < 0.02 * float(c[1]), "the forge sim, %s: its item finds x N in that hour (%s)" % [how, sh])
		# Twice the hour's work, the hour last (never reaching back past its first minute in
		# the world: a box early in its play has less before it).
		var w0 := maxf(wa - (wz - wa), WorldPlayers.work_at(i, WorldPlayers.joined_at(i)))
		var f := (wz - wa) / (wz - w0)
		var half := WorldGear.santa_shares(i, sim, w0, wz)
		check(absf(float(half[1]) - (1.0 + (m - 1.0) * f) * float(c[1])) < 0.05 * float(c[1]), "%s, %.0f%% of a stretch boosted: that share of the extra (%s)" % [how, 100.0 * f, half])
		var before := WorldGear.santa_shares(i, sim, wa - 50.0, wa - 1.0)
		check(before == c or float(before[1]) == float(c[1]), "%s, before the hour nothing is boosted by a box (%s)" % [how, before])
	if not jewel_box.is_empty():
		var i := int(who[2])
		var sim := WorldGear._new_sim(i)
		var sh := WorldGear.santa_shares(i, sim, WorldPlayers.work_at(i, float(jewel_box.t0)), WorldPlayers.work_at(i, float(jewel_box.t1)))
		check(absf(float(sh[2]) - float(jewel_box.m) * float(c[2])) < 0.02 * float(c[2]), "the forge sim, %s: its jewels and materials x N in that hour (%s)" % [how, sh])

func _plain(plan: Array) -> String:
	var rows: Array = []
	for b in plan:
		rows.append([b.n, b.x, b.p0, b.p1, b.k, b.m, b.w])
	return JSON.stringify(rows)


## The world players' Santa boxes (SantaBox.ai_plan and what reads it).
func _ai() -> void:
	WorldPlayers.clear_bonus()
	WorldPlayers.reset_roster()
	SantaBox.ai_reset()
	SantaBox.ai_on = true
	# The week before the world opened, its first week and the one after, read a day later.
	var first := WeeklyCollect.week_of(float(WorldPlayers.START_UNIX))
	var weeks := [first - 1, first, first + 1]
	var now := WeeklyCollect.week_end(first + 1) + 28.0 * 3600.0
	pin(now)
	var need: Array = WeeklyCollect.option(WeeklyCollect.SANTA).need
	var limit := SantaBox.AI_BOXES
	var players := _ai_players(40)
	check(SantaBox.ai_plan(players_first(), 0).is_empty(), "no world player had a box before it came into the game")
	var boxes := 0
	var full := 0
	var kinds := {}
	var mults := {}
	var cost_ok := true
	var asap_ok := true
	var order_ok := true
	var play_ok := true
	var spent_ok := true
	var cost_bad := ""
	for i in players:
		var last_p1 := -INF
		for w in weeks:
			var plan := SantaBox.ai_plan(i, w)
			check(plan.size() <= limit, "%s week %d: %d boxes, at most %d" % [WorldPlayers.entry(i).name, w, plan.size(), limit])
			if plan.size() == limit:
				full += 1
			var t_end := WeeklyCollect.week_end(w) - 1.0
			check(SantaBox.ai_exchanged(i, t_end) == plan.size(), "the week's exchanges are its plan")
			for b in plan:
				boxes += 1
				kinds[int(b.k)] = true
				mults[int(b.m)] = true
				var n := int(b.n)
				var tx := SantaBox.real_of_minute(i, float(b.x), WeeklyCollect.week_start(w))
				var at := WeeklyCollect.ai_counts(i, tx)
				var before := WeeklyCollect.ai_counts(i, tx - 5.0)
				var had := true
				var had_before := true
				for k in WeeklyCollect.PIECES:
					had = had and int(at[k]) >= int(need[k]) * n
					had_before = had_before and int(before[k]) >= int(need[k]) * n
				if not had:
					cost_ok = false
					cost_bad = "%s w%d box %d: %s at %.0f" % [WorldPlayers.entry(i).name, w, n, at, tx]
				# As soon as it could: the pieces were not all in just before (or the box had only
				# just come into the game).
				if had_before and tx - 5.0 > float(SantaBox.AI_FROM) and float(b.x) - WorldPlayers.played_minutes(i, tx - 5.0) > 0.01:
					asap_ok = false
				if tx < float(SantaBox.AI_FROM):
					cost_ok = false
				if tx < WeeklyCollect.week_start(w) or tx >= WeeklyCollect.week_end(w):
					cost_ok = false
				# One at a time, in its own play: an hour of played minutes, opened when got or
				# when the one before ran out.
				order_ok = order_ok and float(b.p0) >= float(b.x) - 1e-6 and float(b.p0) >= last_p1 - 1e-6 and is_equal_approx(float(b.p1) - float(b.p0), SantaBox.AI_MINUTES)
				order_ok = order_ok and (is_equal_approx(float(b.p0), float(b.x)) or is_equal_approx(float(b.p0), last_p1))
				last_p1 = float(b.p1)
				SantaBox.ai_times(i, b)
				var mid := SantaBox.real_of_minute(i, float(b.p0) + 30.0, float(b.t0))
				play_ok = play_ok and absf(WorldPlayers.played_minutes(i, float(b.t0)) - float(b.p0)) < 1e-3 and absf(WorldPlayers.played_minutes(i, float(b.t1)) - float(b.p1)) < 1e-3
				play_ok = play_ok and not WorldPlayers.session_at(i, mid).is_empty() and not SantaBox.ai_running(i, mid).is_empty()
			var spent := WeeklyCollect.ai_spent(i, t_end)
			var counts := WeeklyCollect.ai_counts(i, t_end)
			for k in WeeklyCollect.PIECES:
				spent_ok = spent_ok and int(spent[k]) <= int(counts[k])
	print("world players: %d players x %d weeks: %d boxes, %d weeks at the limit, kinds %s, N %s" % [players.size(), weeks.size(), boxes, full, kinds.keys(), mults.keys()])
	check(boxes > 40 and full > 10, "world players get their boxes (%d boxes, %d full weeks)" % [boxes, full])
	check(cost_ok, "every box was paid for with the week's pieces (2 common, 1 rare, 1 precious a box) " + cost_bad)
	check(asap_ok, "each is taken as soon as the pieces are in")
	check(order_ok, "one at a time, an hour each, opened when got or when the last ran out")
	check(play_ok, "every boosted hour is an hour of its own play (online, the box running)")
	check(spent_ok, "it never spends pieces it has not found")
	check(kinds.keys() == [SantaBox.ALL] and mults.size() == 3, "every box all three boosts, x3, x5 and x10 come up (%s, %s)" % [kinds.keys(), mults.keys()])
	# Deterministic: worked out again from nothing, the very same.
	var saved := {}
	for i in players.slice(0, 10):
		for w in weeks:
			saved["%d|%d" % [i, w]] = _plain(SantaBox.ai_plan(i, w))
	SantaBox.ai_reset()
	WeeklyCollect._week_minutes.clear()
	var same := true
	for i in players.slice(0, 10):
		for w in [weeks[2], weeks[0], weeks[1]]:
			same = same and _plain(SantaBox.ai_plan(i, w)) == String(saved["%d|%d" % [i, w]])
	check(same, "the same boxes when worked out again, in any order")
	# The boosts really move its progress, by the right factor.
	var exp_box := {}
	var gear_box := {}
	var jewel_box := {}
	var who := {}
	for i in players:
		for w in weeks:
			for b in SantaBox.ai_plan(i, w):
				for k in 3:
					var slot: Dictionary = [exp_box, gear_box, jewel_box][k]
					if SantaBox.covers(int(b.k), k) and slot.is_empty() and float(SantaBox.ai_times(i, b).t1) < now:
						slot.merge(b)
						who[k] = i
	check(not exp_box.is_empty() and not gear_box.is_empty() and not jewel_box.is_empty(), "boxes of every kind to look at")
	if not exp_box.is_empty():
		var i := int(who[0])
		var a := float(exp_box.t0)
		var z := float(exp_box.t1)
		var boosted := WorldPlayers.work_at(i, z) - WorldPlayers.work_at(i, a)
		var level_on := WorldPlayers.progress_at(i, z)
		SantaBox.ai_on = false
		SantaBox.ai_reset()
		var plain_gain := WorldPlayers.work_at(i, z) - WorldPlayers.work_at(i, a)
		var level_off := WorldPlayers.progress_at(i, z)
		SantaBox.ai_on = true
		SantaBox.ai_reset()
		var ratio := boosted / maxf(0.001, plain_gain)
		print("EXP x%d hour of %s: %.1f probe minutes vs %.1f without (x%.3f)" % [int(exp_box.m), WorldPlayers.entry(i).name, boosted, plain_gain, ratio])
		check(absf(ratio - float(exp_box.m)) < 0.05 * float(exp_box.m), "an EXP x%d hour: its progress x%.2f (%.1f vs %.1f probe minutes)" % [int(exp_box.m), ratio, boosted, plain_gain])
		check(WorldPlayers.santa_work(i, a - 1.0) <= WorldPlayers.santa_work(i, a) and WorldPlayers.santa_work(i, z + 3600.0) >= WorldPlayers.santa_work(i, z) - 1e-6, "its Santa EXP only ever grows")
		check(int(level_on.level) * 1000 + int(level_on.stars) >= int(level_off.level) * 1000 + int(level_off.stars), "and its level is never behind a world without boxes")
	if not gear_box.is_empty():
		var i := int(who[1])
		var w := int(gear_box.w)
		var gained := SantaBox.ai_hunt_minutes(i, w, float(gear_box.p1)) - SantaBox.ai_hunt_minutes(i, w, float(gear_box.p0))
		# (The New Year festival's drop x3 is on the minutes inside it, as on the hero's rolls.)
		var fest := maxf(0.0, minf(float(gear_box.p1), WorldPlayers.played_minutes(i, float(WorldEvents.FESTIVAL3_END))) - maxf(float(gear_box.p0), WorldPlayers.played_minutes(i, float(WorldEvents.FESTIVAL3_START))))
		var worth := (SantaBox.AI_MINUTES + fest * (WorldEvents.FESTIVAL3_DROP - 1.0)) * float(gear_box.m)
		check(absf(gained - worth) < 0.01, "an item x%d hour hunts its weekly pieces N times, the festival's x3 on top (%.1f minutes' worth of %.1f)" % [int(gear_box.m), gained, worth])
	# The forge's simulation of those hours: the boxes alone (the world players' candies off),
	# then with the candies they play under from the first one they find (every minute after it:
	# EXP x Candy.EXP, so that share of the kills, and every find x Candy.DROP), which multiply with a box's N.
	check(float(WorldPlayers.START_UNIX) >= float(Candy.FROM), "the world opens after the candies came in")
	Candy.ai_on = false
	SantaBox.ai_reset()
	_sim_shares(exp_box, gear_box, jewel_box, who, [1.0, 1.0, 1.0], "the boxes alone")
	Candy.ai_on = true
	SantaBox.ai_reset()
	_sim_shares(exp_box, gear_box, jewel_box, who, [1.0 / Candy.EXP, Candy.DROP, Candy.DROP], "under a candy")
	# The world gear is the same however it is read, with the boxes in it.
	var i0 := int(who.get(2, players[0]))
	WorldGear.clear()
	var g1 := JSON.stringify(WorldGear.events(i0, float(WorldPlayers.START_UNIX), now))
	WorldGear.clear()
	SantaBox.ai_reset()
	WorldGear.gear(i0, now - 3.0 * 86400.0)
	var g2 := JSON.stringify(WorldGear.events(i0, float(WorldPlayers.START_UNIX), now))
	check(g1 == g2, "the gear simulation with the boxes is the same read in one go or in steps")
	# The chat: a player whose box runs says so, truly; one without says nothing of it.
	var said := 0
	var quiet := true
	for i in players:
		for w in weeks:
			for b in SantaBox.ai_plan(i, w):
				SantaBox.ai_times(i, b)
				var mid := (float(b.t0) + float(b.t1)) * 0.5
				if WorldPlayers.session_at(i, mid).is_empty():
					continue
				var line := SantaBox.chat_line({"index": i}, 3, mid)
				if line != "" and (line.contains(SantaBox.kind_name(SantaBox._kind_of(int(b.k)))) or line.contains(SantaBox.NAME)):
					said += 1
				quiet = quiet and (SantaBox.chat_line({"index": i}, 3, float(b.t1) + 1.0) == "" or not SantaBox.ai_running(i, float(b.t1) + 1.0).is_empty())
	print("santa chat lines: %d" % said)
	check(said > 20 and quiet, "the chat tells of a running box only (%d lines)" % said)
	WorldGear.clear()
