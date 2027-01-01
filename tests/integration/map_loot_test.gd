extends Node3D
## MapLoot: what each map is hunted for (MapPlan.feature) on top of its old drops, and the
## rows that tell everything a map drops. Seeded kills of every map of MapPlan.order() go
## through the real kill path (Zone._drop_loot), an hour before the plan opens and an hour
## after it (the same weekend, the same events), on the same dice:
## - before it opens nothing is added;
## - every find falls as often as MapLoot.rows says, before and after;
## - the old finds are the very same kills' finds, only the featured ones come more often, at
##   MapPlan's rate; no map lost any;
## - the field's boss adds what its row says and nothing else, a visiting boss adds nothing;
## - the boosts (luck, a Santa box, a candy) raise the extra rolls once.
## godot --headless --path . res://tests/integration/map_loot_test.tscn

const KILLS := 4000
const BOSS_KILLS := 500
## Standard deviations a sample may be off its rate.
const Z := 5.0
const BEFORE := MapPlan.OPEN_UNIX - 3600.0
const AFTER := MapPlan.OPEN_UNIX + 3600.0

var checks := 0
var failures := 0


class RecordingZone:
	extends Zone
	var items: Array[Dictionary] = []
	func _ready() -> void: pass
	func _spawn_loot(item: Dictionary, _coins: int, _from: Vector3) -> void:
		if not item.is_empty():
			items.append(item)
	## Everything of the last kill, the jackpots laid down as LootDrops too.
	func take() -> Array[Dictionary]:
		if get_child_count() > 1:
			for c in get_children():
				if c is LootDrop:
					items.append((c as LootDrop).item)
					c.free()
		var out := items.duplicate()
		items.clear()
		return out


class QuietMob:
	extends Mob
	func _ready() -> void: pass


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func pin(t: float) -> void:
	WorldPresence.clock_offset = t - WorldPlayers.now()


func _ready() -> void:
	Game.set_process(false)
	ZoneData.ensure()
	Game.new_profile(&"warrior", "แผนที่QA", FaceKit.default_look())
	Game.profile.level = 100
	check(WorldEvents.is_weekend(BEFORE) and WorldEvents.is_weekend(AFTER) and Christmas.on(BEFORE) == Christmas.on(AFTER), "the two hours compared share their events")
	for id in MapPlan.order():
		_kills(id)
		_boss(id)
	_visitor(&"lotus_sanctum")
	_visitor(&"meadow")
	_rates()
	_boosts()
	_row_shape()
	_texts()
	print("MAP LOOT: %s (%d checks, %d failures)" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


# --- Helpers ----------------------------------------------------------------------------

## The rows a drop counts under.
func _ids(item: Dictionary, zone: StringName, rows: Dictionary) -> Array:
	var id := String(item.get("id", ""))
	match String(item.get("kind", "")):
		"potion":
			return [id if rows.has(id) else "potion"]
		"jewel":
			return ["weekly" if WeeklyCollect.is_piece(item) else id]
		"book":
			return ["book"]
	var slot := String(item.slot)
	if ChaturGear.is_item(item): return ["chatur_" + slot]
	if Star500Gear.is_item(item): return ["star500"]
	if DragonGearData.is_item(item): return ["dragon_wings" if slot == "wings" else "dragon_weapon"]
	if slot == "wings": return ["wing100"]
	if Star350Gear.is_item(item): return ["star350"]
	if DivineGearData.is_item(item): return ["divine"]
	if StarGearData.is_star(item): return ["star_gear" if StarProgression.is_region(zone) else "jewelry"]
	var f := MapPlan.feature(zone)
	if f.kind == "slot" and f.slot == slot and int(item.rarity) >= int(f.rarity):
		return ["gear", "slot"]
	return ["gear"]


func _by_id(rows: Array) -> Dictionary:
	var out := {}
	for r in rows:
		out[String(r.id)] = r
	return out


func _zone(id: StringName) -> RecordingZone:
	var zone := RecordingZone.new()
	zone.zone_id = id
	zone.data = ZoneData.get_zone(id)
	add_child(zone)
	zone.set_process(false)
	return zone


func _seed(zone: Zone) -> void:
	var i := 0
	for r in [zone.rng, zone._event_rng, zone._weekly_rng, zone._festival_rng, zone._book_rng, zone._feature_rng]:
		i += 1
		r.seed = hash("%s|%d" % [zone.zone_id, i])


func _mob(zone: Zone, id: StringName, level: int) -> Mob:
	var mob := QuietMob.new()
	mob.setup(id, level, Vector3.ZERO, null)
	zone.add_child(mob)
	mob.set_physics_process(false)
	return mob


## Kills at `t`: {row id: [drops, pieces, fewest pieces a kill, most pieces a kill]}.
func _sample(zone: RecordingZone, mob: Mob, kills: int, t: float, levels: Array = []) -> Dictionary:
	pin(t)
	_seed(zone)
	zone.take()
	var rows := _by_id(MapLoot.rows(zone.zone_id, AFTER))
	var out := {}
	var shards := int(Game.tower().shards)
	for i in kills:
		if not levels.is_empty():
			mob.level = levels[i % levels.size()]
		zone._drop_loot(mob)
		var now := {}
		for item in zone.take():
			for id in _ids(item, zone.zone_id, rows):
				var c: Array = now.get(id, [0, 0])
				now[id] = [c[0] + 1, c[1] + int(item.get("count", 1))]
		var got := int(Game.tower().shards) - shards
		if got > 0:
			now["shard"] = [1, got]
			shards += got
		for id in now:
			if not out.has(id):
				out[id] = [0, 0, 999 if i == 0 else 0, 0]
			var o: Array = out[id]
			out[id] = [o[0] + now[id][0], o[1] + now[id][1], mini(o[2], now[id][1]), maxi(o[3], now[id][1])]
		for id in out:
			if not now.has(id):
				out[id][2] = 0
	return out


func _near(got: int, kills: int, rate: float) -> bool:
	return absf(float(got) - rate * kills) <= Z * sqrt(rate * kills) + 1.0


## The levels of a field's monsters, each camp by its size (MapLoot's book share).
func _levels(zone: Zone) -> Array:
	var out: Array = []
	for camp in zone.data.camps:
		for k in int(camp.count):
			for level in range(int(camp.levels[0]), int(camp.levels[1]) + 1):
				out.append(level)
	var r := RandomNumberGenerator.new()
	r.seed = 77
	for i in range(out.size() - 1, 0, -1):
		var j := r.randi_range(0, i)
		var keep: int = out[i]
		out[i] = out[j]
		out[j] = keep
	return out


# --- The kill path ----------------------------------------------------------------------

func _kills(id: StringName) -> void:
	var zone := _zone(id)
	var mob := _mob(zone, StringName(zone.data.camps[0].monsters[0]), int(zone.data.camps[0].levels[0]))
	check(not bool(mob.template.get("elite", false)) and not mob.is_boss, "%s: an ordinary monster" % id)
	var levels := _levels(zone)
	var before := _sample(zone, mob, KILLS, BEFORE, levels)
	var after := _sample(zone, mob, KILLS, AFTER, levels)
	for pair in [[before, BEFORE, "before"], [after, AFTER, "after"]]:
		var rows := _by_id(MapLoot.rows(id, pair[1]))
		for rid in rows:
			var got := int((pair[0] as Dictionary).get(rid, [0])[0])
			check(_near(got, KILLS, float(rows[rid].chance)), "%s %s: %s %.4f a kill, the row says %.4f" % [id, pair[2], rid, float(got) / KILLS, float(rows[rid].chance)])
		for rid in pair[0]:
			check(rows.has(rid) or (rid == "slot" and pair[2] == "before"), "%s %s: %s drops and has a row" % [id, pair[2], rid])
	# The old finds stay the same kills' finds; the featured ones come more often.
	var old := _by_id(MapLoot.rows(id, BEFORE))
	var new := _by_id(MapLoot.rows(id, AFTER))
	var plan := _plan(id)
	for rid in new:
		var was := int(before.get(rid, [0])[0])
		var now := int(after.get(rid, [0])[0])
		var want := float(plan.get(rid, 0.0))
		if want > 0.0:
			check(_near(now - was, KILLS, want), "%s: the feature gives %.4f more %s a kill (want %.4f)" % [id, float(now - was) / KILLS, rid, want])
			check(float(new[rid].chance) > float(old[rid].chance) if old.has(rid) else true, "%s: the row of %s rose" % [id, rid])
		else:
			check(now == was, "%s: %s as before (%d, %d)" % [id, rid, was, now])
			check(is_equal_approx(float(new[rid].chance), float(old[rid].chance)), "%s: the row of %s as before" % [id, rid])
	for rid in old:
		check(new.has(rid), "%s still drops %s" % [id, rid])
	zone.free()


## What the plan adds to one ordinary kill on the weekend compared, by row id.
func _plan(id: StringName) -> Dictionary:
	var f := MapPlan.feature(id)
	match String(f.kind):
		"slot": return {"slot": float(f.chance), "gear": float(f.chance)}
		"book": return {"book": 0.004 * (float(f.times) - 1.0)}
		"wing": return {"wing100": float(f.chance)}
		"double":
			var all := {"divine": {"divine": 0.005}, "scale": {"lotus_scale": 0.005}, "core": {"set_core": 0.001},
				"jewel": {"purple": 0.03 * 2.0, "pink": 0.01 * 2.0, "chaos": 0.03 * 2.0}}
			var out := {}
			for w in f.what:
				out.merge(all[w])
			return out
	return {}


func _boss(id: StringName) -> void:
	var zone := _zone(id)
	var mob := _mob(zone, StringName(zone.data.boss.monster), int(zone.data.boss.level))
	check(mob.is_boss, "%s: its boss" % id)
	zone._boss = mob
	var runs: Array = []
	for t in [BEFORE, AFTER]:
		# (The chase pieces' pity counter starts afresh, so both runs roll alike.)
		Game.boss_pity().clear()
		runs.append(_sample(zone, mob, BOSS_KILLS, t))
	var before: Dictionary = runs[0]
	var after: Dictionary = runs[1]
	for pair in [[before, BEFORE], [after, AFTER]]:
		var rows := _by_id(MapLoot.rows(id, pair[1]))
		for rid in rows:
			var sure := String(rows[rid].boss).get_slice("–", 0)
			var least := int((pair[0] as Dictionary).get(rid, [0, 0, 0])[2])
			if sure == "":
				check(least == 0, "%s: the boss is not sure to give %s" % [id, rid])
			else:
				check(least == sure.to_int(), "%s: the boss gives at least %d %s, the row says %s" % [id, least, rid, sure])
	var f := MapPlan.feature(id)
	var extra := {}
	match String(f.kind):
		"slot": extra = {"slot": 1.0, "gear": 1.0}
		"book": extra = {"book": 0.08}
		"wing": extra = {"wing100": 0.003}
		"double": extra = {"divine": 0.30, "lotus_scale": 1.0} if id == &"lotus_sanctum" else {"purple": 0.06, "pink": 0.02, "chaos": 0.06, "set_core": 0.001}
	for rid in after:
		var more := int(after[rid][0]) - int(before.get(rid, [0])[0])
		if extra.has(rid):
			var want := float(extra[rid])
			check(more == BOSS_KILLS if want == 1.0 else _near(more, BOSS_KILLS, want), "%s: the boss's feature gives %.4f more %s (want %.4f)" % [id, float(more) / BOSS_KILLS, rid, want])
		else:
			check(more == 0 and int(after[rid][1]) == int(before[rid][1]), "%s: the boss's %s are not doubled" % [id, rid])
	if id == &"lotus_sanctum":
		check(int(after.lotus_scale[1]) == BOSS_KILLS * 4 and int(after.lotus_scale[3]) == 4, "the sanctum's boss gives 4 scales, always")
	zone.free()


## A boss that only visits (the world boss): its old drops, none of the map's feature.
func _visitor(id: StringName) -> void:
	var zone := _zone(id)
	var mob := _mob(zone, StringName(zone.data.boss.monster), int(zone.data.boss.level))
	check(_sample(zone, mob, 400, BEFORE) == _sample(zone, mob, 400, AFTER), "%s: a visiting boss drops as before" % id)
	zone.free()


# --- MapLoot.extra alone ----------------------------------------------------------------

func _count(id: StringName, kills: int, t: float, fortune := 0.0, elite := false, boss := false) -> Dictionary:
	pin(t)
	var r := RandomNumberGenerator.new()
	r.seed = 4242
	var out := {}
	var rows := _by_id(MapLoot.rows(id, AFTER))
	for i in kills:
		for item in MapLoot.extra(id, 60, &"mage", boss, elite, fortune, r, t):
			for rid in _ids(item, id, rows):
				out[rid] = int(out.get(rid, 0)) + 1
	return out


func _rates() -> void:
	for id in MapPlan.order():
		check(_count(id, 300, float(MapPlan.OPEN_UNIX) - 1.0, 3.0, false, true).is_empty(), "%s: nothing a second before the plan opens" % id)
		if MapPlan.feature(id).kind == "own":
			check(_count(id, 2000, AFTER, 3.0).is_empty(), "%s: its own table, nothing added" % id)
	for id in [&"town", &"tower", &"arena", FoxShrineData.ID]:
		check(MapLoot.extra(id, 50, &"mage", true, true, 9.0, RandomNumberGenerator.new(), AFTER).is_empty() and MapLoot.rows(id, AFTER).is_empty(), "%s is not on the plan" % id)
	# Every extra piece is of the slot and at least the grade promised, of any class.
	pin(AFTER)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for id in MapPlan.order():
		var f := MapPlan.feature(id)
		if f.kind != "slot":
			continue
		var n := 0
		var own := 0
		var good := true
		for i in 20000:
			for item in MapLoot.extra(id, 30, &"mage", false, false, 0.0, r, AFTER):
				n += 1
				good = good and item.slot == f.slot and int(item.rarity) >= int(f.rarity) and int(item.level) == 30 and Game._valid_item(item)
				own += 1 if String(item["class"]) == "mage" else 0
		check(good and _near(n, 20000, 0.03), "%s: %d pieces in 20000 kills, all %s of grade %d or better" % [id, n, f.slot, f.rarity])
		if f.slot == "weapon":
			check(absf(float(own) / n - ItemData.OWN_CLASS_DROP) < 0.1, "%s: weapons of any class (%d of %d own)" % [id, own, n])
	# An elite's doubled finds roll at the elite's own chance.
	var e := _count(&"lotus_sanctum", 20000, AFTER, 0.0, true)
	check(_near(int(e.divine), 20000, DivineGearData.DROP_ELITE) and _near(int(e.lotus_scale), 20000, EndgameFields.SCALE_ELITE) and e.size() == 2, "an elite: %s" % [e])


## Luck, a Santa box and a candy reach each extra roll once, as they reach the old one.
func _boosts() -> void:
	var n := 8000
	var wd := AFTER + 3 * 86400.0
	check(not WorldEvents.is_weekend(wd), "a weekday")
	# (divine pieces take no luck, as in the old table)
	for row in [[&"meadow", "slot", 0.03, true, "gear"], [&"swamp", "book", 0.004, true, ""], [&"abyss", "wing100", 0.003, true, "gear"],
			[&"lotus_sanctum", "divine", 0.005, false, "gear"], [&"lotus_sanctum", "lotus_scale", 0.005, true, "jewel"],
			[&"drowned_abyss", "purple", 0.03, true, "jewel"], [&"drowned_abyss", "set_core", 0.001, true, "jewel"]]:
		var id: StringName = row[0]
		var rid := String(row[1])
		var base := float(row[2])
		pin(wd)
		_clear_boosts()
		check(_near(int(_count(id, n, wd).get(rid, 0)), n, base), "%s %s: %.3f plain" % [id, rid, base])
		check(_near(int(_count(id, n, wd, 1.0).get(rid, 0)), n, base * (2.0 if row[3] else 1.0)), "%s %s: luck counts once" % [id, rid])
		for kind in ["gear", "jewel"]:
			Game.profile.flags[SantaBox.UNTIL] = int(wd) + 3600
			Game.profile.flags[SantaBox.KIND] = SantaBox.KINDS.find(kind)
			Game.profile.flags[SantaBox.MULT] = 5
			var got := int(_count(id, n, wd).get(rid, 0))
			check(_near(got, n, base * (5.0 if row[4] == kind else 1.0)), "%s %s under a x5 %s box: %.4f" % [id, rid, kind, float(got) / n])
		_clear_boosts()
		Game.profile.flags[Candy.UNTIL] = int(wd) + 3600
		check(_near(int(_count(id, n, wd).get(rid, 0)), n, base * (1.0 if rid == "book" else Candy.DROP)), "%s %s under a candy" % [id, rid])
		_clear_boosts()
	# The rows leave the hero's own luck out.
	pin(wd)
	var plain := MapLoot.rows(&"drowned_abyss", wd)
	Game.profile.flags[Candy.UNTIL] = int(wd) + 3600
	check(MapLoot.rows(&"drowned_abyss", wd) == plain, "a candy does not change what the rows say")
	_clear_boosts()
	# And take the world's events in: the weekend's jewels.
	check(is_equal_approx(float(_by_id(MapLoot.rows(&"meadow", AFTER)).purple.chance), 0.02) and is_equal_approx(float(_by_id(MapLoot.rows(&"meadow", wd)).purple.chance), 0.01), "the weekend doubles the jewels' rows")


func _clear_boosts() -> void:
	for key in [SantaBox.UNTIL, SantaBox.KIND, SantaBox.MULT, Candy.UNTIL]:
		Game.profile.flags.erase(key)


# --- The rows and the texts ---------------------------------------------------------------

func _row_shape() -> void:
	for id in MapPlan.order():
		var rows := MapLoot.rows(id, AFTER)
		var ids := {}
		var others := false
		for r in rows:
			check(r.name is String and r.name != "" and r.chance is float and r.chance >= 0.0 and r.chance <= 1.0 and r.boss is String and r.featured is bool, "%s: a full row (%s)" % [id, r])
			check(not ids.has(r.id), "%s: one row for %s" % [id, r.id])
			ids[r.id] = true
			check(not (r.featured and others), "%s: the featured rows come first" % id)
			others = others or not r.featured
		check(rows.size() >= 10 and rows[0].featured, "%s: %d rows, the first is what it is hunted for" % [id, rows.size()])
		pin(AFTER)
		var text := MapLoot.text(id)
		check(text.begins_with(rows[0].name) and not text.contains("\n") and text.length() < 110, "%s: %s" % [id, text])
		print("  ", id, ": ", text)


func _texts() -> void:
	pin(BEFORE)
	check(EndgameFields.drop_text(&"lotus_sanctum") == EndgameFields.drop_text(&"drowned_abyss") and not EndgameFields.drop_text().contains("x2"), "before the plan both ★200-300 fields read alike")
	check(MapLoot.fields_text("divine") == "วิหารบัวดาราและห้วงสมุทรอสูร" and MapLoot.boss_scales_text() == "2", "and the item help as it was")
	pin(AFTER)
	var lotus := EndgameFields.drop_text(&"lotus_sanctum")
	var abyss := EndgameFields.drop_text(&"drowned_abyss")
	check(lotus.contains("ชุดประจำอาชีพ x2") and lotus.contains("เกล็ดบัวดารา x2") and not lotus.contains("เซต x2"), lotus)
	check(abyss.contains("เซต x2") and abyss.contains("เพชรดรอปเยอะ x2") and not abyss.contains("เกล็ดบัวดารา x2"), abyss)
	check(EndgameFields.sign_text(&"lotus_sanctum") != EndgameFields.sign_text(&"drowned_abyss"), "each field's sign names its own")
	check(MapLoot.fields_text("scale") == "วิหารบัวดารา (โอกาส x2) และห้วงสมุทรอสูร" and MapLoot.fields_text("core") == "วิหารบัวดาราและห้วงสมุทรอสูร (โอกาส x2)" and MapLoot.boss_scales_text() == "4 หรือ 2", "the item help names where the chance is doubled")
