extends Node
## The field events of the maps (FieldEvents, headless):
## - the schedule: one event a period in every map of the plan and in no other, EVENT_LENGTH
##   long and inside its period, each kind once in three, pinned to the clock (the same on
##   every device), its own in each map; nothing before MapPlan.OPEN_UNIX; never in a camp the
##   golden monster or the rare dragon visits then; a chest's spot is open ground;
## - what each is worth (PAY_MINUTES of the map's hunting) and the leader's roll of the map's
##   feature, never a sure find in the maps from ★300 on;
## - in the map: each kind comes, is done and pays once; its time runs out; the camps lend its
##   monsters' places and get them back (never more alive than without an event); a hero who
##   comes late; the star gate; world players leave it to the hero's side;
## - online: mirrors run nothing, show the host's, pay by their own part; the end is told;
##   a new host takes the monsters over;
## - leaving midway and the window's end leave nothing behind; what a tick costs.
##   godot --headless --path . res://tests/integration/field_events_test.tscn
var failures := 0
var checks := 0
var said: Array = []


## A zone that records its drops instead of putting them on the ground.
class LootZone:
	extends Zone
	var items: Array[Dictionary] = []
	var gold_piles: Array[int] = []
	func _spawn_loot(item: Dictionary, gold: int, _from: Vector3) -> void:
		if gold > 0:
			gold_piles.append(gold)
		if not item.is_empty():
			items.append(item)


## The online link, as this game's host or mirror.
class Link:
	extends EntitySync
	var told: Array = []
	func _process(_delta: float) -> void:
		pass
	func _event(_eid: int, ev: String, data: Dictionary) -> void:
		told.append([ev, data])


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func at(t: float) -> void:
	WorldPresence.clock_offset = t - WorldPlayers.now()


## The start of the first event of `kind` in `zone` after `from`.
func first(zone: StringName, kind: String, from: float) -> Dictionary:
	var t := from
	for i in 12:
		var e := FieldEvents.next(zone, t)
		if String(e.kind) == kind:
			return e
		t = float(e.start)
	return {}


func _ready() -> void:
	Game.set_process(false)
	WorldEvents.festival_enabled = false
	DragonHunt.enabled = false
	Game.new_profile(&"warrior", "Event QA")
	ZoneData.ensure()
	Game.world_chat.connect(func(_who: String, text: String, _c: Color): said.append(text))
	_schedule()
	_places()
	_worth()
	_features()
	await _chest()
	await _horde()
	await _leader()
	await _online()
	await _gates()
	WorldPresence.clock_offset = 0.0
	print("FIELD EVENTS: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(0 if failures == 0 else 1)


# --- The plan -----------------------------------------------------------------------------

func _schedule() -> void:
	var open := float(MapPlan.OPEN_UNIX)
	var starts := {}
	var ok_in := true
	var ok_kinds := true
	var ok_now := true
	var ok_apart := true
	for zone: StringName in MapPlan.order():
		var list: Array = []
		for n in range(FieldEvents.number_at(open) + 1, FieldEvents.number_at(open) + 181):
			var s := FieldEvents.start_of(zone, n)
			list.append(s)
			ok_in = ok_in and FieldEvents.number_at(s) == n and FieldEvents.number_at(s + MapPlan.EVENT_LENGTH - 0.01) == n
			var e := FieldEvents.now(zone, s + 1.0)
			ok_now = ok_now and int(e.get("n", -1)) == n and float(e.start) == s and float(e.until) == s + MapPlan.EVENT_LENGTH \
				and FieldEvents.now(zone, s - 0.5).is_empty() and FieldEvents.now(zone, s + MapPlan.EVENT_LENGTH).is_empty() \
				and FieldEvents.next(zone, s - 0.5) == e and int(FieldEvents.next(zone, s).n) == n + 1
			if n % 3 == 0:
				var kinds := [FieldEvents.kind_of(zone, n), FieldEvents.kind_of(zone, n + 1), FieldEvents.kind_of(zone, n + 2)]
				kinds.sort()
				ok_kinds = ok_kinds and kinds == ["chest", "horde", "leader"]
		for other in starts:
			var same := 0
			for i in list.size():
				same += 1 if list[i] == starts[other][i] and FieldEvents.kind_of(zone, FieldEvents.number_at(list[i])) == FieldEvents.kind_of(other, FieldEvents.number_at(list[i])) else 0
			ok_apart = ok_apart and same < 12
		starts[zone] = list
	check(ok_in, "every event lies inside its own period")
	check(ok_now, "now and next hold from the start for EVENT_LENGTH")
	check(ok_kinds, "of three in a row in a map each kind is one")
	check(ok_apart, "no two maps keep the same hours")
	check(FieldEvents.chip_text(&"meadow", open - 1.0) == "" and FieldEvents.now(&"meadow", open - 1.0).is_empty() and float(FieldEvents.next(&"meadow", open - 9000.0).start) >= open, "nothing before the plan opens")
	var early := true
	for zone: StringName in MapPlan.order():
		for k in 24:
			var e := FieldEvents.now(zone, open + 10.0 * k)
			early = early and (e.is_empty() or float(e.start) >= open)
	check(early, "no event is under way at the opening already")
	for zone in [&"village", &"fox_shrine", &"arena", &"no_such_map"]:
		check(FieldEvents.now(zone, open + 99999.0).is_empty() and FieldEvents.next(zone, open).is_empty() and FieldEvents.chip_text(zone, open + 99999.0) == "", "no events in %s" % zone)
	# Pinned: a change of the hash would move every player's schedule.
	var pinned: Array = []
	for n in range(2497839, 2497842):
		pinned.append([int(FieldEvents.start_of(&"meadow", n)) % MapPlan.EVENT_PERIOD, FieldEvents.kind_of(&"meadow", n)])
	print("field_events_test: meadow's first three: %s" % str(pinned))
	check(pinned == PINNED, "meadow's events stand where they stood (%s)" % str(pinned))
	var e := first(&"desert", "chest", open)
	check(FieldEvents.chip_text(&"desert", float(e.start) + 110.0) == "หีบสมบัติ เหลือ 2:10", "the card tells the time left (%s)" % FieldEvents.chip_text(&"desert", float(e.start) + 110.0))
	check(FieldEvents.chip_text(&"desert", float(e.start) - 290.0) == "เหตุการณ์ถัดไปอีก 5 นาที" or not FieldEvents.now(&"desert", float(e.start) - 290.0).is_empty(), "or how long to the next")


const PINNED := [[170, "chest"], [410, "leader"], [370, "horde"]]


func _places() -> void:
	var open := float(MapPlan.OPEN_UNIX)
	var clash := 0
	var used := {}
	for zone: StringName in MapPlan.order():
		var camps: Array = ZoneData.get_zone(zone).camps
		for n in range(FieldEvents.number_at(open) + 1, FieldEvents.number_at(open) + 400):
			var e := FieldEvents.event(zone, n)
			if String(e.kind) == "chest":
				for c in camps:
					if (c.pos as Vector2).distance_to(e.spot) < float(c.radius) + 2.0:
						clash += 1
				continue
			used["%s|%d" % [zone, int(e.camp)]] = true
			for t in [float(e.start), (float(e.start) + float(e.until)) * 0.5, float(e.until) - 0.1]:
				var gold := WorldEvents.golden_now(t)
				if not gold.is_empty() and WorldEvents.golden_pick(int(gold.window), zone, camps.size(), 1).x == int(e.camp):
					clash += 1
				var rare := WorldEvents.rare_now(t)
				if bool(ZoneData.get_zone(zone).get("rare_dragon", false)) and not rare.is_empty() and WorldEvents.rare_camp(int(rare.window), camps.size()) == int(e.camp):
					clash += 1
		check(FieldEvents.chest_spots(zone).size() >= 8, "%s has places for a chest (%d)" % [zone, FieldEvents.chest_spots(zone).size()])
		for i in camps.size():
			check(used.has("%s|%d" % [zone, i]), "%s: camp %d has its turn" % [zone, i])
	check(clash == 0, "never in a camp of the golden monster or the rare dragon, a chest never in any (%d)" % clash)


func _worth() -> void:
	for zone: StringName in MapPlan.order():
		var rate := FieldEvents.minute(zone)
		for kind in MapPlan.EVENT_KINDS:
			var w := FieldEvents.worth(zone, kind)
			var minutes := float(w.gold) / float(rate.gold)
			check(minutes > 3.5 and minutes < 5.6, "%s %s: the gold of %.1f minutes" % [zone, kind, minutes])
			for id in rate.jewels:
				check(float(w.jewels[id]) >= float(rate.jewels[id]) * 3.9 and float(w.jewels[id]) <= maxf(float(rate.jewels[id]) * 5.1, 1.0), "%s %s: %s %.2f" % [zone, kind, id, float(w.jewels[id])])
	check(int(FieldEvents.worth(&"village", "chest").gold) == 0 and int(FieldEvents.worth(&"meadow", "nothing").gold) == 0, "nothing where there is no event")
	# The dice give what worth tells.
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	var got := {}
	for i in 4000:
		for item in FieldEvents.jewel_drops(&"desert", "chest", dice):
			got[item.id] = int(got.get(item.id, 0)) + int(item.get("count", 1))
	for id in FieldEvents.worth(&"desert", "chest").jewels:
		check(absf(float(got.get(id, 0)) / 4000.0 - float(FieldEvents.worth(&"desert", "chest").jewels[id])) < 0.06, "the dice keep to %s's average (%.3f)" % [id, float(got.get(id, 0)) / 4000.0])


func _features() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 11
	for zone: StringName in MapPlan.order():
		var hits := 0
		var kinds := {}
		var ok := true
		for i in 600:
			var items := FieldEvents.feature_drops(zone, &"warrior", int(ZoneData.get_zone(zone).level[1]), dice)
			hits += 1 if not items.is_empty() else 0
			for item in items:
				ok = ok and item is Dictionary and not (item as Dictionary).is_empty() and ItemData.name_of(item) != ""
				kinds[str(item.get("slot", item.get("id", "")))] = true
		var rate := float(hits) / 600.0
		print("field_events_test: %s leader's feature %.0f%% %s" % [zone, rate * 100.0, str(kinds.keys()).left(90)])
		check(ok, "%s: real items" % zone)
		check(hits > 0, "%s: the leader can drop what the map is hunted for" % zone)
		if FieldEvents.CAPPED.has(zone):
			check(rate < 0.6, "%s: never a sure find (%.2f)" % [zone, rate])
		var f := MapPlan.feature(zone)
		if String(f.kind) == "slot":
			check(kinds.keys() == [String(f.slot)] and absf(rate - float(f.chance) * 10.0) < 0.07, "%s: its slot at ten times the chance (%.2f)" % [zone, rate])


# --- In the map ---------------------------------------------------------------------------

func _build(id: StringName) -> LootZone:
	Game.current_zone = id
	Game.profile["spawn_override"] = ""
	var zone := LootZone.new()
	zone.zone_id = id
	zone.layout_seed = 7
	add_child(zone)
	zone.process_mode = Node.PROCESS_MODE_DISABLED
	for i in 600:
		if zone.is_built:
			break
		await get_tree().process_frame
	return zone


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func alive(zone: Zone) -> int:
	var n := 0
	for child in zone.get_children():
		if child is Mob and not (child as Mob).is_dead() and not child.is_queued_for_deletion() and not (child as Mob).is_boss:
			n += 1
	return n


func slots(zone: Zone) -> int:
	var n := 0
	for camp in zone._camps:
		n += int(camp.count)
	return n


## Ticks until the waiting monsters are all there; the most alive at once meanwhile.
func _gathered(node: FieldEvents) -> int:
	var most := alive(node.zone)
	for i in 40:
		node.tick(0.2)
		most = maxi(most, alive(node.zone))
		if node._pending == 0 and not node.mobs.is_empty():
			break
		await get_tree().process_frame
	return most


func _leftovers(zone: Zone) -> int:
	var n := 0
	for child in zone.get_children():
		if child.is_queued_for_deletion():
			continue
		if child.name.begins_with("EventChest") or child.name.begins_with("HordeFlag") or (child is Mob and child.has_meta(FieldEvents.ROLE) and not (child as Mob).is_dead()):
			n += 1
	return n


func _pays(zone: LootZone, node: FieldEvents, kind: String, e: Dictionary) -> void:
	check(node.paid.size() == 1 and String(node.paid[0].kind) == kind and int(node.paid[0].n) == int(e.n), "%s pays (%d)" % [kind, node.paid.size()])
	var sum := 0
	for g in zone.gold_piles:
		sum += g
	var worth := FieldEvents.worth(zone.zone_id, kind)
	check(sum >= int(worth.gold), "its gold lies there (%d of %d)" % [sum, int(worth.gold)])
	check(FieldEvents.done(zone.zone_id, int(e.n)), "the hero has had it")
	check(node.mark().is_empty(), "its mark goes")
	check(Game._valid_profile(JSON.parse_string(Marshalls.base64_to_utf8(Game.export_code())) as Dictionary), "the save with it is valid")
	# Once: coming back in the same window finds nothing.
	node.current = {}
	node.over = false
	node.tick()
	check(node.over and node.mobs.is_empty() and node.mark().is_empty() and node.paid.size() == 1, "not twice in a window")


func _chest() -> void:
	Game.profile.level = 20
	var e := first(&"desert", "chest", float(MapPlan.OPEN_UNIX) + 900.0)
	at(float(e.start) - 30.0)
	var zone := await _build(&"desert")
	var node := FieldEvents.of(zone)
	check(node != null, "the map has its events")
	if node == null:
		return
	node.tick()
	var before := slots(zone)
	var full := alive(zone)
	check(node.current.is_empty() and node.mark().is_empty() and node.chest == null, "nothing before its time")
	said.clear()
	at(float(e.start) + 5.0)
	node.tick()
	var most := await _gathered(node)
	check(node.chest != null and node.mobs.size() == FieldEvents.GUARDS and most <= full, "the chest and its watch, no more alive than before (%d of %d)" % [most, full])
	check(slots(zone) == before - FieldEvents.GUARDS, "the camps lent their places")
	check(said.size() == 1 and String(said[0]).contains("หีบสมบัติ"), "one line in the chat (%s)" % str(said))
	check(String(node.mark().get("kind", "")) == "chest", "marked on the map")
	check(_clear_ground(zone), "every place for a chest is open ground")
	zone.hero.global_position = node.chest.global_position + Vector3(1.0, 0.2, 0.0)
	node.tick(3.0)
	check(node.paid.is_empty() and node._sign.text.contains("เหลือ 3"), "shut while it is watched")
	for m in node.mobs.duplicate():
		(m as Mob).take_hit((m as Mob).hp + 1, false, Color.WHITE, zone.hero)
	zone.gold_piles.clear()
	zone.items.clear()
	zone.hero.global_position += Vector3(30.0, 0, 0)
	node.tick(1.0)
	check(node.paid.is_empty(), "nor from afar")
	zone.hero.global_position = node.chest.global_position + Vector3(1.0, 0.2, 0.0)
	node.tick(1.0)
	check(slots(zone) == before, "the camps have their places back")
	_pays(zone, node, "chest", e)
	check(said.size() == 1, "and says no more (%s)" % str(said))
	# The next event of this map, left midway.
	at(float(e.until) + 1.0)
	node.tick()
	var nodes_was := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	var later := FieldEvents.next(&"desert", float(e.until))
	at(float(later.start) + 5.0)
	await _gathered(node)
	zone.queue_free()
	await _frames(3)
	check(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) <= nodes_was, "left midway: nothing stays behind")


## The ground of every chest spot of the map, by its colliders.
func _clear_ground(zone: Zone) -> bool:
	var shape := SphereShape3D.new()
	shape.radius = 0.75
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.collision_mask = 1
	var ok := true
	for spot: Vector2 in FieldEvents.chest_spots(zone.zone_id):
		q.transform = Transform3D(Basis(), Vector3(spot.x, 1.0, spot.y))
		for hit in zone.get_world_3d().direct_space_state.intersect_shape(q, 8):
			ok = false
			printerr("  %s: a chest at %s stands in %s" % [zone.zone_id, str(spot), str(hit.collider)])
	return ok


func _horde() -> void:
	var e := first(&"snow", "horde", float(MapPlan.OPEN_UNIX) + 900.0)
	at(float(e.start) + 5.0)
	var zone := await _build(&"snow")
	var node := FieldEvents.of(zone)
	var before := slots(zone)
	zone.hero.global_position = Vector3(float(e.spot.x) + 60.0, 0.2, float(e.spot.y))
	var full := alive(zone)
	said.clear()
	var most := await _gathered(node)
	check(node.mobs.size() == FieldEvents.HORDE_SIZE and most <= full, "a pack of %d, no more alive than without it (%d of %d)" % [node.mobs.size(), most, full])
	var camp: Dictionary = zone._camps[int(e.camp)]
	check(int(camp.count) == 0 and slots(zone) + node._size == before, "its camp is the pack's, the rest is lent")
	check(node.mobs.all(func(m: Mob) -> bool: return (camp.monsters as Array).has(m.monster_id) and Vector2(m.home.x - camp.pos.x, m.home.z - camp.pos.y).length() <= float(camp.radius)), "the camp's own monsters, in the camp")
	check(said.size() == 1 and String(said[0]).contains(String(camp.name)) and String(node.mark().kind) == "horde", "told and marked (%s)" % str(said))
	# World players: not before the hero's side, two at most after.
	var helpers := _players(zone, node.mobs[0].global_position, 3)
	check(helpers[0]._pick_target() == null or not helpers[0]._pick_target().has_meta(FieldEvents.ROLE), "a world player leaves the pack to the hero first")
	# They fell before the hero's side had a part: more come.
	for m in node.mobs.duplicate():
		(m as Mob).take_hit((m as Mob).hp + 1, false, Color.WHITE, helpers[0])
	check(node.kills == 0 and node.paid.is_empty(), "kills of world players are theirs")
	node.tick()
	await _gathered(node)
	check(not node.over and node.mobs.size() == FieldEvents.HORDE_SIZE and alive(zone) <= full, "the pack is whole again for the hero (%d)" % node.mobs.size())
	var first_one := node.mobs[0]
	first_one.take_hit(first_one.hp + 1, false, Color.WHITE, zone.hero)
	check(node.kills == 1 and node.help_for(helpers[0]) != null, "then the world players help")
	helpers[0].target = node.mobs[0]
	helpers[1].target = node.mobs[0]
	check(node.help_for(helpers[2]) == null, "two at most")
	for p in helpers:
		p.queue_free()
	zone.gold_piles.clear()
	for k in 6:
		for m in node.mobs.duplicate():
			(m as Mob).take_hit((m as Mob).hp + 1, false, Color.WHITE, zone.hero)
		node.tick()
		await _gathered(node)
		if node.over:
			break
	check(slots(zone) == before, "the camps are whole again")
	_pays(zone, node, "horde", e)
	check(_leftovers(zone) == 0, "its flag is gone")
	# One that runs out of time: what is left of it is the camp's own again.
	var late := first(&"snow", "horde", float(e.until))
	at(float(late.start) + 5.0)
	node.tick()
	zone.hero.global_position = Vector3(float(late.spot.x) + 60.0, 0.2, float(late.spot.y))
	await _gathered(node)
	check(node.mobs.size() > 0, "the next horde")
	at(float(late.until) + 1.0)
	node.tick()
	await _frames()
	check(node.paid.size() == 1 and node.mobs.is_empty() and node.current.is_empty() and slots(zone) == before, "no pay for the time run out")
	check((zone._camps[int(late.camp)].mobs as Array).size() <= int(zone._camps[int(late.camp)].count) and alive(zone) <= full, "the camp keeps what it holds (%d)" % (zone._camps[int(late.camp)].mobs as Array).size())
	check(zone.find_children("HordeFlag*", "", true, false).is_empty(), "the flag goes with the time")
	zone.queue_free()
	await _frames(3)


func _players(zone: Zone, where: Vector3, n: int) -> Array[FieldPlayer]:
	var out: Array[FieldPlayer] = []
	for i in n:
		var p := FieldPlayer.new()
		p.setup_world(i, WorldPlayers.member(i, WorldPresence.clock()), zone.hero, zone)
		zone.add_child(p)
		p.global_position = where + Vector3(2.0 + i, 0.3, 1.0)
		out.append(p)
	return out


func _leader() -> void:
	Game.profile.level = Game.MAX_LEVEL
	Game.paragon().level = 500
	for id: StringName in [&"volcano", &"eclipse_realm", &"lotus_sanctum", &"underworld"]:
		var e := first(id, "leader", float(MapPlan.OPEN_UNIX) + 900.0)
		at(float(e.start) + 5.0)
		var zone := await _build(id)
		var node := FieldEvents.of(zone)
		var before := slots(zone)
		var full := alive(zone)
		said.clear()
		var most := await _gathered(node)
		check(node.mobs.size() == 1 and most <= full, "%s: one leader in a lent place (%d of %d)" % [id, most, full])
		if node.mobs.is_empty():
			continue
		var m := node.mobs[0]
		var plain := MonsterData.get_monster(m.monster_id)
		check(String(m.template.name) == "จ่าฝูง" + String(plain.name) and float(m.template.height) > float(plain.height) * 1.25, "%s: %s, bigger" % [id, String(m.template.name)])
		check(m.get_node_or_null("LeaderCrown") != null and m.get_node_or_null("LeaderRing") != null and not m.is_boss, "%s: crowned" % id)
		check(m.max_hp >= int(float(MonsterData.stats_for(m.monster_id, m.level).hp) * (1.0 if id == &"underworld" else 10.0)), "%s: %d HP" % [id, m.max_hp])
		var moves: Array = m.get_meta("fevent_moves")
		check(moves.size() == 2 and moves.all(func(k: String) -> bool: return MobAttack.MOB_MOVES.has(k) or StarMoves.knows({"behavior": k, "elite": false})), "%s: two telegraphed moves %s" % [id, str(moves)])
		check(said.size() == 1 and String(said[0]).contains("จ่าฝูง") and String(node.mark().kind) == "leader", "%s: told and marked" % id)
		var helpers := _players(zone, m.global_position, 3)
		check(node.help_for(helpers[0]) == null and not FieldEvents.open_to_all(m, zone), "%s: a world player leaves it alone" % id)
		m.take_hit(m.max_hp / 3, false, Color.WHITE, helpers[0])
		node.tick()
		check(m.hp == m.max_hp and m.others_damage == 0, "%s: nobody takes it before the hero's side" % id)
		m.take_hit(m.max_hp / 10, false, Color.WHITE, zone.hero)
		node.tick()
		check(m.hp < m.max_hp and node.help_for(helpers[0]) == m, "%s: then they help" % id)
		m.others_damage = m.party_damage
		check(node.help_for(helpers[0]) == null, "%s: and hold back after their share" % id)
		for p in helpers:
			p.queue_free()
		zone.gold_piles.clear()
		m.take_hit(m.hp + 1, false, Color.WHITE, zone.hero)
		node.tick()
		check(slots(zone) == before, "%s: the place is given back" % id)
		_pays(zone, node, "leader", e)
		zone.queue_free()
		await _frames(3)


# --- Online ---------------------------------------------------------------------------------

func _online() -> void:
	var e := first(&"volcano", "leader", float(MapPlan.OPEN_UNIX) + 20000.0)
	at(float(e.start) + 5.0)
	var zone := await _build(&"volcano")
	var node := FieldEvents.of(zone)
	var link := Link.new()
	link.mode = EntitySync.HOST
	link.zone = zone
	link.key = &"volcano"
	zone.sync = link
	await _gathered(node)
	var m := node.mobs[0]
	var d := link.describe(m)
	check(String(d.k) == "fevent" and int(d.win) == int(e.n) and String(d.r) == "leader", "the host describes it")
	var was := {"name": String(m.template.name), "height": float(m.template.height), "atk": int(m.stats.atk), "exp": int(m.stats.exp)}
	m.take_hit(m.hp + 1, false, Color.WHITE, zone.hero)
	check(link.told.size() == 1 and String(link.told[0][0]) == "fev" and int(link.told[0][1].n) == int(e.n), "and tells when it is over")
	for i in 16:
		node.tick(1.0)
	check(link.told.size() == 2, "again now and then, for who comes later (%d)" % link.told.size())
	# The same window in another game, as a mirror.
	Game.profile.flags.erase(FieldEvents.flag_of(&"volcano"))
	node.current = {}
	node.over = false
	node._told = -1
	node.paid.clear()
	link.mode = EntitySync.MIRROR
	said.clear()
	zone.enter_shared_mirror()
	await _frames()
	for i in 5:
		node.tick()
	check(alive(zone) == 0 and node.mobs.is_empty() and node.mark().is_empty() and said.is_empty(), "a mirror runs none of its own and tells nothing it does not see")
	var mirror := MirrorMob.new()
	d["hp"] = 900
	d["mhp"] = 1000
	mirror.setup_mirror(link, 77, d, zone.hero)
	zone.add_child(mirror)
	node.tick()
	check(String(node.mark().get("kind", "")) == "leader" and said.size() == 1, "the host's leader is marked and told")
	check(mirror.get_node_or_null("LeaderCrown") != null and String(mirror.template.name) == String(was.name) and is_equal_approx(float(mirror.template.height), float(was.height)), "and looks the same")
	# This game becomes the host: it takes it over as it stands.
	var real := link._real_mob(mirror, zone.hero)
	mirror.remove_from_group("mobs")
	mirror.queue_free()
	zone.add_child(real)
	zone.adopt_shared(real, "fevent")
	link.mode = EntitySync.HOST
	zone.resume_shared_takeover()
	node.tick()
	check(node.mobs == [real] and real.hp == 900 and real.max_hp == 1000 and String(real.template.name) == String(was.name) and is_equal_approx(float(real.template.height), float(was.height)) and real.get_node_or_null("LeaderCrown") != null, "a new host takes it over as it stands, once")
	check(int(real.stats.atk) == int(was.atk) and int(real.stats.exp) == int(was.exp), "as strong")
	node.tick()
	check(node.living("leader") == 1 and node.help_for(_players(zone, real.global_position, 1)[0]) == null, "no second one")
	real.party_damage = 0
	real.take_hit(real.hp + 1, false, Color.WHITE, zone.hero)
	check(node.paid.size() == 1, "and it pays")
	# A mirror whose host ended it starts no new one.
	Game.profile.flags.erase(FieldEvents.flag_of(&"volcano"))
	node.current = {}
	node.over = false
	link.mode = EntitySync.MIRROR
	node.tick()
	node.from_host({"n": int(e.n), "done": 1})
	link.mode = EntitySync.HOST
	node.tick()
	node.tick()
	check(node.over and node.mobs.is_empty() and node.paid.size() == 1, "what the host ended does not come again")
	# A horde seen as a mirror: paid by this game's own kills.
	var h := first(&"volcano", "horde", float(e.until))
	at(float(h.start) + 5.0)
	link.mode = EntitySync.MIRROR
	node.tick()
	for i in 4:
		var one := MirrorMob.new()
		one.setup_mirror(link, 100 + i, {"m": String(zone._camps[int(h.camp)].monsters[0]), "lv": 30, "x": h.spot.x + i, "z": h.spot.y, "k": "fevent", "win": int(h.n), "r": "horde", "hp": 50, "mhp": 50}, zone.hero)
		zone.add_child(one)
		one._reward = 1.0 if i < 3 else 0.0
	node.tick()
	check(String(node.mark().get("kind", "")) == "horde", "the host's pack is marked")
	for child in zone.get_children():
		if child is MirrorMob and not child.is_queued_for_deletion() and not child.is_dead():
			child._die()
	check(node.kills == 3 and node.paid.size() == 1, "its own kills counted, not paid yet (%d)" % node.kills)
	node.from_host({"n": int(h.n), "done": 1})
	node.from_host({"n": int(h.n), "done": 1})
	check(node.paid.size() == 2 and String(node.paid[1].kind) == "horde", "paid once when the host says it is down")
	# The host's own pack, brought down by another real player: over for everyone, not paid here.
	var g := first(&"volcano", "horde", float(h.until))
	at(float(g.start) + 5.0)
	link.mode = EntitySync.HOST
	var was_current := EntitySync.current
	EntitySync.current = link
	node.tick()
	await _gathered(node)
	link.told.clear()
	link._hitting = "p2"
	var fell := 0
	for k in 5:
		for one in node.mobs.duplicate():
			fell += 1
			(one as Mob).set_meta("eid", 500 + fell)
			link._share[500 + fell] = {"p2": 100}
			(one as Mob).take_hit((one as Mob).hp + 1, false, Color.WHITE, null)
		node.tick(0.2)
	link._hitting = ""
	EntitySync.current = was_current
	check(node.over and node.theirs == fell and node.kills == 0 and fell >= FieldEvents.HORDE_SIZE and fell < FieldEvents.HORDE_SIZE * 2, "another player's pack ends, and comes no more (%d fell)" % fell)
	check(node.paid.size() == 2 and not FieldEvents.done(&"volcano", int(g.n)) and link.told.any(func(x: Array) -> bool: return String(x[0]) == "fev"), "paid to who fought it, told to all")
	zone.sync = null
	link.free()
	zone.queue_free()
	await _frames(3)


# --- Gates, lateness, cost -------------------------------------------------------------------

func _gates() -> void:
	# Before the plan opens.
	at(float(MapPlan.OPEN_UNIX) - 5000.0)
	Game.paragon().level = 500
	var zone := await _build(&"heaven_realm")
	var node := FieldEvents.of(zone)
	var t0 := Time.get_ticks_usec()
	for i in 300:
		node.tick()
	var idle := float(Time.get_ticks_usec() - t0) / 300.0
	check(node.current.is_empty() and node.mobs.is_empty() and node.chest == null, "nothing before the opening")
	# Too late in the window.
	var e := first(&"heaven_realm", "horde", float(MapPlan.OPEN_UNIX) + 900.0)
	at(float(e.until) - FieldEvents.LATE + 3.0)
	node.tick()
	check(node.over and node.mobs.is_empty() and node.mark().is_empty(), "a hero too late is not called")
	at(float(e.until) + 1.0)
	node.tick()
	# Midway: it is there.
	var l := first(&"heaven_realm", "leader", float(e.until))
	at(float(l.until) - FieldEvents.LATE - 20.0)
	await _gathered(node)
	check(node.mobs.size() == 1, "a hero who comes midway finds it")
	var left := node.mobs[0]
	at(float(l.until) + 1.0)
	node.tick()
	await _frames()
	check(node.mobs.is_empty() and not is_instance_valid(left), "it is gone with its time")
	# Under the star gate.
	var c := first(&"heaven_realm", "chest", float(l.until))
	Game.paragon().level = 10
	at(float(c.start) + 3.0)
	node.tick()
	check(node.over and node.chest == null, "nothing under the map's star gate")
	Game.paragon().level = 500
	node.current = {}
	node.over = false
	await _gathered(node)
	t0 = Time.get_ticks_usec()
	for i in 300:
		node.tick()
	var busy := float(Time.get_ticks_usec() - t0) / 300.0
	print("field_events_test: a tick costs %.0f usec between events, %.0f with a chest and its watch up" % [idle, busy])
	check(idle < 400.0 and busy < 1200.0, "a tick a second is cheap")
	at(float(c.until) + 1.0)
	node.tick()
	check(node.chest == null and slots(zone) == slots(zone), "an unopened chest goes")
	zone.queue_free()
	await _frames(3)
	# Every map's chest stands on open ground, and a town has no events.
	for id: StringName in [&"meadow", &"graveyard", &"storm", &"dawn_forest", &"sky_citadel", &"drowned_abyss", &"sky_dragon_isle", &"underworld"]:
		at(float(MapPlan.OPEN_UNIX) - 5000.0)
		var other := await _build(id)
		await get_tree().physics_frame
		await get_tree().physics_frame
		check(_clear_ground(other), "%s: a chest never stands in a tree or a wall" % id)
		other.queue_free()
		await _frames(3)
	var town := await _build(&"village")
	check(FieldEvents.of(town) == null and FieldEvents.attach(town) == null, "the village has none")
	town.queue_free()
	await _frames(3)
