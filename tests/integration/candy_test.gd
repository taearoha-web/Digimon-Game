extends Node3D
## ลูกกวาด (Candy), headless:
## - the item: a named, stackable, valid potion with its own icon, never in the chat's
##   shop words;
## - the drop: every kill of the real kill path (Zone._drop_loot) rolls it at 1%;
## - eating it (Game.use_potion_at): one used, EXP x2 in Game.add_exp, every item and jewel
##   drop chance x1.5 (SantaBox.gear / jewel), times a Santa box's N, never past the cap; a
##   second candy while one runs is refused and kept; one hour of real time, then gone;
## - the HUD line;
## - the world players: from Candy.FROM their play runs under candies (EXP x2 in their work,
##   half the kills and x1.5 finds in the forge's simulation), nothing before.
##   XDG_DATA_HOME=$(mktemp -d) godot --headless --path . res://tests/integration/candy_test.tscn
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


func pin(t: float) -> void:
	WorldPresence.clock_offset = t - WorldPlayers.now()


func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	Announcer.ticking = false
	ZoneData.ensure()
	pin(float(Candy.FROM) + 86400.0)
	Game.new_profile(&"warrior", "ลูกกวาดQA", FaceKit.default_look())
	Game.profile.level = 40
	_item()
	_drop()
	_eat()
	_ai()
	WorldPresence.clock_offset = 0.0
	print("CANDY: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _item() -> void:
	var c := Candy.item(3)
	check(ItemData.POTIONS.has(Candy.ID) and ItemData.name_of(c) == "ลูกกวาด", "the candy is a named potion")
	check(ItemData.is_stackable(c) and Game._valid_item(c) and ItemLook.icon(c) != null, "it stacks, is valid and has its icon")
	check(String(ItemData.POTIONS[Candy.ID].desc).contains("x2") and String(ItemData.POTIONS[Candy.ID].desc).contains("x1.5") and String(ItemData.POTIONS[Candy.ID].desc).contains("1%"), "its description states the rules")


func _drop() -> void:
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
	var kills := 20000
	for i in kills:
		zone._drop_loot(mob)
	var n := 0
	for it in zone.items:
		if String(it.get("kind", "")) == "potion" and String(it.id) == Candy.ID:
			n += int(it.get("count", 1))
	zone.free()
	check(absf(float(n) / kills - Candy.DROP_CHANCE) < 0.003, "candies drop at 1%% a kill (%d of %d)" % [n, kills])


func _eat() -> void:
	Game.profile.exp = 0
	Game.add_exp(100)
	var plain := int(Game.profile.exp)
	check(is_equal_approx(SantaBox.gear(0.1), 0.1) and is_equal_approx(SantaBox.jewel(0.1), 0.1), "no candy: chances as they are")
	Game.profile.inv = []
	Game.add_item(Candy.item(2))
	var at := -1
	for k in Game.profile.inv.size():
		if String(Game.profile.inv[k].get("id", "")) == Candy.ID:
			at = k
	check(Game.use_potion_at(at) == Candy.ID and Candy.left() > 3590.0, "eaten: an hour runs")
	var left := 0
	for it in Game.profile.inv:
		if String(it.get("id", "")) == Candy.ID:
			left += int(it.get("count", 1))
	check(left == 1, "one candy used, one left (%d)" % left)
	Game.profile.exp = 0
	Game.add_exp(100)
	check(absi(int(Game.profile.exp) - plain * 2) <= 2, "EXP x2 (%d vs %d)" % [int(Game.profile.exp), plain])
	check(is_equal_approx(SantaBox.gear(0.1), 0.15) and is_equal_approx(SantaBox.jewel(0.02), 0.03), "item and jewel chances x1.5 (%.3f, %.3f)" % [SantaBox.gear(0.1), SantaBox.jewel(0.02)])
	check(is_equal_approx(SantaBox.gear(0.8), SantaBox.CHANCE_CAP), "never past the cap")
	Game.profile.flags[SantaBox.UNTIL] = int(WorldPresence.clock()) + 3600
	Game.profile.flags[SantaBox.KIND] = SantaBox.ALL
	Game.profile.flags[SantaBox.MULT] = 3
	check(is_equal_approx(SantaBox.gear(0.01), 0.045), "with a Santa x3 box: x4.5 (%.4f)" % SantaBox.gear(0.01))
	Game.profile.exp = 0
	Game.add_exp(100)
	check(absi(int(Game.profile.exp) - plain * 6) <= 6, "EXP x2 and Santa x3 multiply (%d)" % int(Game.profile.exp))
	Game.profile.flags.erase(SantaBox.UNTIL)
	at = -1
	for k in Game.profile.inv.size():
		if String(Game.profile.inv[k].get("id", "")) == Candy.ID:
			at = k
	check(Game.use_potion_at(at) == "" and at >= 0 and int(Game.profile.inv[at].get("count", 1)) == 1, "a second candy while one runs is refused and kept")
	check(Candy.text().begins_with("ลูกกวาด: EXP x2 ดรอป x1.5 เหลือ 60 นาที"), "HUD line: " + Candy.text())
	pin(WorldPresence.clock() + 3601.0)
	check(Candy.left() == 0.0 and Candy.exp_mult() == 1.0 and Candy.drop_mult() == 1.0 and Candy.text() == "", "gone after one hour of real time")


func _ai() -> void:
	# Candies came in before this world opened: each of its players eats them from the first one
	# it finds, by the hero's own chance a kill (WorldPlayers._candy_from).
	var from := maxf(float(Candy.FROM), float(WorldPlayers.START_UNIX))
	var now := from + 3.0 * 86400.0
	pin(now)
	WorldPlayers.ensure_until(now)
	var grew := 0
	var first: Array[float] = []
	var before_zero := true
	var right := true
	var fested := false
	for i in range(0, WorldPlayers.size(), maxi(1, WorldPlayers.size() / 40)):
		before_zero = before_zero and WorldPlayers.candy_work(i, from - 60.0) == 0.0
		first.append(WorldPlayers._candy_from(i) * WorldPlayers.HAND_KILLS * WorldPlayers.efficiency(i) / WorldPlayers.HAND_EFF)
		var played := WorldPlayers.played_minutes(i, now) - WorldPlayers._candy_from(i)
		var cw := WorldPlayers.candy_work(i, now)
		if played > 1.0:
			grew += 1
			# (The New Year festival's EXP x3 multiplies a candy's x2 on the minutes inside it.)
			var fest := maxf(0.0, minf(WorldPlayers.played_minutes(i, now), WorldPlayers.played_minutes(i, float(WorldEvents.FESTIVAL3_END))) - maxf(WorldPlayers._candy_from(i), WorldPlayers.played_minutes(i, float(WorldEvents.FESTIVAL3_START))))
			fested = fested or fest > 1.0
			var want := (played + fest * (WorldEvents.FESTIVAL3_EXP - 1.0)) * WorldPlayers.efficiency(i) * (1.0 + WorldParties.taste(i) * WorldParties.EXP_BONUS) * (Candy.EXP - 1.0)
			right = right and absf(cw - want) <= 0.01 * want + 0.01
	check(before_zero, "no candy work before candies came in")
	check(grew > 5 and right and fested, "after its first candy, every played minute runs under one: EXP x2, on the festival's x3 (%d players)" % grew)
	first.sort()
	check(first[0] >= 0.99, "nobody finds one before its first kill (%.1f)" % first[0])
	var mid := first[first.size() / 2]
	# (The world opens inside the New Year festival: its drop x3 is on the candies too.)
	var odds := Candy.DROP_CHANCE * WorldEvents.drop_multiplier(from)
	check(is_equal_approx(odds, Candy.DROP_CHANCE * 3.0) and mid > 0.35 / odds and mid < 1.3 / odds, "half of them have it after some %d kills, as the hero would (%.0f)" % [int(0.69 / odds), mid])
	var who := -1
	for i in WorldPlayers.size():
		if WorldPlayers.played_minutes(i, now) - WorldPlayers._candy_from(i) > 60.0:
			who = i
			break
	check(who >= 0, "a player who played since")
	if who >= 0:
		var sim := WorldGear._new_sim(who)
		var w0 := WorldPlayers.candy_from_work(who)
		var w1 := WorldPlayers.work_at(who, now)
		var before := WorldGear.santa_shares(who, WorldGear._new_sim(who), maxf(0.0, w0 - 50.0), w0)
		check(is_equal_approx(float(before[1]) / float(before[1]), 1.0) and float(before[0]) >= 0.0, "the forge sim reads before (%s)" % [before])
		var sh := WorldGear.santa_shares(who, sim, w0, w1)
		var plain_sim := WorldGear._new_sim(who)
		plain_sim.cd_work = INF
		var plain := WorldGear.santa_shares(who, plain_sim, w0, w1)
		check(absf(float(sh[0]) / float(plain[0]) - 0.5) < 0.01 and absf(float(sh[1]) / float(plain[1]) - 1.5) < 0.01 and absf(float(sh[2]) / float(plain[2]) - 1.5) < 0.01, "the forge sim after it: half the kills for the work, finds x1.5 (%s vs %s)" % [sh, plain])
