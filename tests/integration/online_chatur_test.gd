extends Node3D
## Another real player's จตุรเทพ skill on this screen (RemotePlayer, docs/ONLINE_PROTOCOL.md
## "state"), with a fake transport: for all fifteen classes the wind-up stands at the caster,
## the scene follows at the release in the right place, its after-state (the coiled dragon, the
## raven's form, the war god, the fortress, the fox) stays as long as it does for its owner, and
## nothing is left behind. It is a picture only: no monster here loses HP, moves, turns, freezes
## or burns, the watcher's own hero gets no buff, and nothing goes out on the wire. A caster that
## falls, leaves the map or goes offline in the middle takes its scene along; several at once
## keep to the limit; the low quality still shows one; a duel's watcher sees the blows at itself.
## godot --headless --path . res://tests/integration/online_chatur_test.tscn [-- CLASS ...]
const SPEED := 3.0
const AHEAD := 5.0
## Seconds after the release something of the skill is still to be seen (its own after-state).
const AFTER := {&"darklord": 24.0, &"lancer": 10.5, &"defender": 21.5, &"mechanic": 10.8, &"summoner": 58.0}

var checks := 0
var failures := 0
var zone: Zone
var hero: Hero
var base := Vector3.ZERO
var foes: Array[Mob] = []
var link: FakeLink
var table: Array = []
## Game seconds (a timer at a high time scale overshoots).
var now := 0.0


class FakeLink:
	extends RefCounted
	var sent: Array = []
	func send_text(text: String) -> void:
		sent.append(JSON.parse_string(text))
	func poll() -> Array:
		return []


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _process(delta: float) -> void:
	now += delta


func seconds(s: float) -> void:
	var end := now + s
	while now < end:
		await get_tree().process_frame


func _ready() -> void:
	await get_tree().process_frame
	InputSetup.ensure_defaults()
	Game.set_process(false)
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.combat_hitstop = false
	Game.new_profile(&"warrior", "Watcher QA", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.party = []
	Game.profile.hp = Game.stats_now().max_hp
	link = FakeLink.new()
	Online.use_transport(link)
	await _field()
	var only := OS.get_cmdline_user_args()
	for cls: StringName in ChaturSkillData.IDS:
		if only.is_empty() or String(cls) in only:
			await _one(cls)
			await _cut_short(cls)
	if only.is_empty() or "rest" in only:
		await _ready_before()
		await _walks()
		await _landing()
		await _dragon_bites()
		await _raven_answers()
		await _under_the_ice()
		await _party()
		await _low_quality()
		await _duel()
	print("SEEN %-11s %-9s %-9s %-7s %s" % ["class", "wind-up", "scene", "after", "drawn"])
	for row in table:
		print("SEEN %-11s %-9s %-9s %-7s %s" % row)
	Online.use_transport(null)
	zone.queue_free()
	await zone.tree_exited
	await get_tree().process_frame
	await get_tree().process_frame
	check(VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}, "the budget is back %s" % VfxBudget.counters())
	Engine.time_scale = 1.0
	print("ONLINE CHATUR: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


## The watcher's own field: nothing on it but three monsters that stand still.
func _field() -> void:
	Game.current_zone = &"meadow"
	zone = Zone.new()
	zone.zone_id = &"meadow"
	zone.layout_seed = 777
	add_child(zone)
	for i in 3:
		await get_tree().process_frame
	hero = zone.hero
	hero.set_physics_process(false)
	hero.set_process(false)
	zone._boss_timer = 1.0e9
	zone.set_process(false)
	for camp in zone._camps:
		camp.count = 0
		camp.mobs = []
	for node in get_tree().get_nodes_in_group("mobs"):
		node.remove_from_group("mobs")
		node.queue_free()
	base = zone._boss_spot
	base.y = 0.0
	hero.global_position = base + Vector3(-9, hero.global_position.y, 3)
	for at: Vector3 in [Vector3(0, 0, 0), Vector3(1.6, 0, 1.4), Vector3(1.4, 0, -1.6)]:
		var mob := Mob.new()
		mob.setup(&"dawn_stag", 100, base + at, hero)
		mob.position = base + at
		zone.add_child(mob)
		mob.set_physics_process(false)
		mob.set_process(false)
		foes.append(mob)
	await get_tree().process_frame


func _look(cls: StringName) -> Dictionary:
	var equip := {}
	for slot in ChaturGear.SLOTS:
		equip[slot] = ChaturGear.item(String(cls), slot)
	return {"class": String(cls), "adv": JobData.ASCEND_ADV, "face": FaceKit.default_look(), "equip": PlayerLook.wire_equip(equip), "wing_mode": 1, "level": 100, "stars": 500}


func _join(id: String, cls: StringName, at: Vector3, yaw: float) -> RemotePlayer:
	Online._dispatch({"t": "join", "player": {"id": id, "user": "u_" + id, "name": "Mali", "cls": String(cls), "level": 100, "stars": 500, "look": _look(cls),
		"zone": "meadow", "pos": [at.x, at.y, at.z], "yaw": yaw, "hp": 1000, "max_hp": 1000, "mount": "", "party": null}})
	return Online.remote_node(id) as RemotePlayer


func _says(id: String, what: Dictionary) -> void:
	Online._dispatch({"t": "state", "id": id}.merged(what))


func skill(cls: StringName) -> Dictionary:
	return ClassData.find_skill(cls, String(ChaturSkillData.IDS[cls]))


func ult_of(cls: StringName) -> Node:
	for node in zone.get_children():
		if node.name.begins_with("AscendUlt_" + String(ChaturSkillData.IDS[cls])) and not node.is_queued_for_deletion():
			return node
	return null


## Every node of the field and of the caster that was not there before the cast.
func _ids(caster: Node) -> Dictionary:
	var out := {}
	for node in zone.get_children():
		if not node.is_queued_for_deletion():
			out[node.get_instance_id()] = node
	if is_instance_valid(caster):
		for node in caster.get_children():
			out[node.get_instance_id()] = node
	return out


func _new(before: Dictionary, caster: Node) -> Array:
	return _ids(caster).values().filter(func(n: Node) -> bool: return not before.has(n.get_instance_id()))


static func _drawn(nodes: Array) -> int:
	var n := 0
	for node: Node in nodes:
		for part in [node] + node.find_children("*", "GeometryInstance3D", true, false):
			if part is GeometryInstance3D and (part as GeometryInstance3D).is_visible_in_tree() and not part is Label3D:
				n += 1
	return n


## What a picture must leave alone.
func _world() -> Dictionary:
	var out := {"hero": Game.profile.hp, "buffs": hero._buffs.size(), "summons": get_tree().get_nodes_in_group("summons").size(), "mobs": get_tree().get_nodes_in_group("mobs").size()}
	for i in foes.size():
		var m := foes[i]
		out["mob%d" % i] = [m.hp, m.global_position.snapped(Vector3.ONE * 0.001), m.rotation.snapped(Vector3.ONE * 0.001), m.visual.visible, m.iced(), m._stun_left() if m.has_method("_stun_left") else 0]
	return out


func _one(cls: StringName) -> void:
	var label := String(cls)
	var data := skill(cls)
	var at := base + Vector3(-AHEAD, 0, 0)
	var yaw := PI / 2
	var r := _join("p2", cls, at, yaw)
	check(r != null, "%s: the other player stands here" % label)
	if r == null:
		return
	await seconds(0.5)
	link.sent.clear()
	var world := _world()
	var before := _ids(r)
	var wind := float(data.hit_delay)
	var beats: Array = ChaturSkillData.beats(cls)
	var ends := float(beats.back()[0])
	Engine.time_scale = SPEED
	_says("p2", {"anim": "skill:" + String(data.id), "pos": [at.x, at.y, at.z], "yaw": yaw})
	await seconds(wind * 0.6)
	var wound := _drawn(_new(before, r))
	check(r.visual.busy_until > Time.get_ticks_msec() or r.visual.current != "Idle", "%s: the body winds up" % label)
	check(wound > 0, "%s: the wind-up is drawn" % label)
	await seconds(0.9 - wind * 0.6 if wind * 0.6 < 0.9 else 0.01)
	_says("p2", {"anim": "idle"})
	await seconds(maxf(wind - maxf(0.9, wind * 0.6), 0.0) + 0.35)
	var ult := ult_of(cls)
	var opened := ult != null
	check(opened, "%s: the scene opens at the release" % label)
	# (Some scenes are laid out from the field's origin: the skill's own middle counts.)
	var near := Vector2(ult.mid.x - at.x, ult.mid.z - at.z).length() if opened else INF
	if opened:
		check(ult.shown and ult.cosmetic and ult.caster == r, "%s: drawn in full, as theirs" % label)
	var most := 0
	var clock := 0.35
	var from := now
	var after := float(AFTER.get(cls, ends))
	var last := 0.0
	while clock < after + 6.0:
		if clock > ends + 3.0 and Engine.time_scale < 9.0:
			Engine.time_scale = 9.0
		await seconds(0.15)
		clock = 0.35 + now - from
		var art := _new(before, r)
		var n := _drawn(art)
		if n > 0:
			last = clock
		most = maxi(most, n)
		if n == 0 and clock > after and ult_of(cls) == null:
			break
	Engine.time_scale = 1.0
	check(most > 0 and near < 1.0, "%s: drawn round the caster (%d pieces, %.1f m)" % [label, most, near])
	check(last >= minf(after, ends) - 0.3 and last >= after - 1.0, "%s: seen until its end (%.1f of %.1f s)" % [label, last, after])
	await seconds(0.6)
	var left := _new(before, r).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	check(left.is_empty(), "%s: nothing is left of it %s" % [label, str(left.map(func(n: Node) -> String: return String(n.name)))])
	check(r.visible and is_instance_valid(r.visual) and r.visual.visible and r.visual.position.y < 1.2, "%s: the caster stands as before" % label)
	var since := _world()
	check(since == world, "%s: a picture only, nothing here is touched\n  %s\n  %s" % [label, str(world), str(since)])
	var told := link.sent.filter(func(f) -> bool: return String(f.get("t", "")) in ["ent_hit", "ent_event", "duel_hit", "pet_act"])
	check(told.is_empty(), "%s: nothing goes out for it %s" % [label, str(told.slice(0, 2))])
	table.append([label, "%d drawn" % wound if wound else "pose only", "yes" if opened else "nothing", "%.1f s" % last if last > 0.0 else "-", "%d at most" % most])
	Online._dispatch({"t": "leave", "id": "p2"})
	await get_tree().process_frame
	await get_tree().process_frame


## Nothing of a cast is on the field or on its caster any more.
func _clean(before: Dictionary, caster: Variant, note: String) -> void:
	var left := _new(before, caster if is_instance_valid(caster) else null).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	check(left.is_empty(), "%s: nothing is left %s" % [note, str(left.map(func(n: Node) -> String: return String(n.name)))])


func _leave(id: String) -> void:
	Online._dispatch({"t": "leave", "id": id})
	await get_tree().process_frame
	await get_tree().process_frame


func _cast(id: String, cls: StringName, at: Vector3, yaw := PI / 2) -> void:
	_says(id, {"anim": "skill:" + String(ChaturSkillData.IDS[cls]), "pos": [at.x, at.y, at.z], "yaw": yaw})


## The caster falls in the wind-up, falls in the scene, goes offline in the wind-up and in the
## scene, or leaves the map: its picture goes with it.
func _cut_short(cls: StringName) -> void:
	var at := base + Vector3(-AHEAD, 0, 0)
	var wind := float(skill(cls).hit_delay)
	var deep := wind + minf(float(ChaturSkillData.beats(cls).back()[0]) * 0.6, 4.0)
	var world := _world()
	Engine.time_scale = SPEED
	for how: String in ["falls", "offline", "map"]:
		for when: float in [wind * 0.5, deep]:
			var before := _ids(null)
			var r := _join("p3", cls, at, PI / 2)
			var body := r.get_instance_id()
			var own := _ids(r)
			await seconds(0.15)
			_cast("p3", cls, at)
			await seconds(when)
			check(not _new(own, r).is_empty(), "%s: under way after %.1f s" % [cls, when])
			match how:
				"falls": _says("p3", {"anim": "dead", "hp": 0})
				"offline": Online._dispatch({"t": "leave", "id": "p3"})
				"map": _says("p3", {"zone": "town"})
			await seconds(0.1)
			check(ult_of(cls) == null or ult_of(cls).get("finished") == true, "%s %s at %.1f s: no blow is still to come" % [cls, how, when])
			await seconds(2.6)
			_clean(own if how == "falls" else before, r if how == "falls" else null, "%s %s at %.1f s" % [cls, how, when])
			if how == "falls":
				check(r.visible and r.visual.visible and r.visual.position.y < 0.7 and absf(r._lift) < 0.1, "%s falls at %.1f s: the body lies there" % [cls, when])
			else:
				check(not is_instance_id_valid(body), "%s %s: the player is gone" % [cls, how])
			await _leave("p3")
	Engine.time_scale = 1.0
	check(_world() == world, "%s cut short: nothing here is touched" % cls)


## The war god walks where its caster walks.
func _walks() -> void:
	var at := base + Vector3(-AHEAD, 0, 0)
	var r := _join("p4", &"lancer", at, PI / 2)
	_cast("p4", &"lancer", at)
	await seconds(float(skill(&"lancer").hit_delay) + 1.5)
	var ult := ult_of(&"lancer")
	check(ult != null and is_instance_valid(ult.figure) and not r.visual.visible and r._lift > 3.0, "the giant stands for the lancer, the name over it")
	for i in 8:
		_says("p4", {"anim": "run", "pos": [at.x, at.y, at.z + 0.5 * i], "yaw": 0.0})
		await seconds(0.125)
	await seconds(0.3)
	check(ult.figure.global_position.distance_to(at + Vector3(0, 0, 3.5)) < 0.3, "the giant walked along")
	await _leave("p4")


## The assassin stands again where its own game put it, its picture moves it nowhere.
func _landing() -> void:
	var at := base + Vector3(-AHEAD, 0, 0)
	var there := base + Vector3(4.0, 0, 0.5)
	var r := _join("p4", &"assassin", at, PI / 2)
	_cast("p4", &"assassin", at)
	await seconds(float(skill(&"assassin").hit_delay) + 1.0)
	check(not r.visible, "the assassin is petals")
	await seconds(2.3)
	check(r.global_position.distance_to(at) < 0.05, "its picture moves it nowhere")
	# Their game's word comes a little late.
	await seconds(0.2)
	_says("p4", {"anim": "idle", "pos": [there.x, there.y, there.z], "yaw": PI / 2})
	var ult := ult_of(&"assassin")
	await seconds(0.35)
	check(ult._spot.distance_to(there) < 0.4, "the petals fall where it lands (%.2f m off)" % ult._spot.distance_to(there))
	await seconds(0.3)
	check(r.visible and r.global_position.distance_to(there) < 0.05, "it stands behind them")
	await _leave("p4")


## The coiled dragon snaps at whoever is in a fight close to its caster; the picture hurts nobody.
func _dragon_bites() -> void:
	var near := foes[0].global_position + Vector3(-2.5, 0, 0)
	var r := _join("p4", &"defender", near, PI / 2)
	var full := foes[0].hp
	foes[0].hp = full - 10
	Engine.time_scale = 2.0
	_cast("p4", &"defender", near)
	await seconds(float(skill(&"defender").hit_delay) + 8.0)
	var ult := ult_of(&"defender")
	check(ult != null and ult.bites > 0, "the dragon snaps at the monster in the fight (%d)" % (ult.bites if ult else -1))
	check(ult != null and not ult.bitten.has(foes[1].get_instance_id()), "and at no other")
	check(foes[0].hp == full - 10, "its teeth take nothing here")
	check(CoilWard.over(hero) == null and CoilWard.over(r) == null and CoilWard._live.is_empty(), "nobody is guarded by the picture")
	Engine.time_scale = 1.0
	foes[0].hp = full
	await _leave("p4")


## In the raven's form every blow of theirs is answered by the giant shadow.
func _raven_answers() -> void:
	var at := base + Vector3(-AHEAD, 0, 0)
	var r := _join("p4", &"darklord", at, PI / 2)
	Engine.time_scale = SPEED
	_cast("p4", &"darklord", at)
	await seconds(0.9)
	_says("p4", {"anim": "idle"})
	await seconds(float(skill(&"darklord").hit_delay) + 6.2)
	var form := RavenForm.of(r)
	check(form != null and is_instance_valid(form._wings) and r.visual.position.y > 0.3, "he hovers on wings of black fire")
	check(r._bar.visible == (r.hp < r.max_hp) and r._label.visible and r._tag.visible, "his name is back over him")
	_says("p4", {"anim": "attack"})
	await seconds(1.0)
	check(form != null and form.strikes > 0, "his blows are answered")
	Engine.time_scale = 1.0
	await _leave("p4")


## The host's word that a monster is frozen comes as ever; its block waits under the mountain.
func _under_the_ice() -> void:
	var at := base + Vector3(-AHEAD, 0, 0)
	_join("p4", &"mage", at, PI / 2)
	_cast("p4", &"mage", at)
	await seconds(float(skill(&"mage").hit_delay) + 1.4)
	var foe := foes[0]
	check(not foe.iced(), "the picture freezes nobody")
	foe._stun = 3.0
	foe._ice_block(3.0)
	await seconds(0.3)
	var hold: Node3D = preload("res://combat/ice_hold.gd").on(foe)
	check(hold != null and not hold._shell.visible, "a block that the host tells of waits under the mountain")
	await seconds(2.0)
	check(hold != null and is_instance_valid(hold) and hold._shell.visible, "and stands when it has burst")
	if is_instance_valid(hold):
		hold.queue_free()
	foe._stun = 0.0
	await seconds(0.6)
	await _leave("p4")


## Five of them at once: as many scenes as there is room for, the others' poses; all end.
func _party() -> void:
	var before := _ids(null)
	var world := _world()
	var who := [&"priest", &"warrior", &"bard", &"gunslinger", &"lunar"]
	for i in who.size():
		_join("q%d" % i, who[i], base + Vector3(-5, 0, -4 + 2 * i), PI / 2)
	await seconds(0.3)
	for i in who.size():
		_cast("q%d" % i, who[i], base + Vector3(-5, 0, -4 + 2 * i))
	await seconds(2.2)
	var open := who.filter(func(c: StringName) -> bool: return ult_of(c) != null).size()
	check(open == ChaturGhost.SHOWN[2], "five at once: %d scenes drawn" % open)
	_join("q9", &"mechanic", base + Vector3(-7, 0, 0), PI / 2)
	_cast("q9", &"mechanic", base + Vector3(-7, 0, 0))
	await seconds(2.0)
	check(WalkingFort.of(Online.remote_node("q9")) != null, "the fortress, which guards its party, stands all the same")
	await seconds(8.0)
	Online._dispatch({"t": "leave", "id": "q9"})
	for i in who.size():
		Online._dispatch({"t": "leave", "id": "q%d" % i})
	# (The fortress comes apart for a breath.)
	await seconds(2.6)
	_clean(before, null, "five at once")
	check(_world() == world, "five at once: nothing here is touched")


## The low quality still shows every class's wind-up and scene, the lean way.
func _low_quality() -> void:
	GameSettings.quality = 0
	var at := base + Vector3(-AHEAD, 0, 0)
	Engine.time_scale = 2.0
	for cls: StringName in ChaturSkillData.IDS:
		var r := _join("p4", cls, at, PI / 2)
		var own := _ids(r)
		await seconds(0.15)
		_cast("p4", cls, at)
		await seconds(float(skill(cls).hit_delay) * 0.7)
		var wound := _drawn(_new(own, r))
		await seconds(float(skill(cls).hit_delay) * 0.3 + 0.9)
		var ult := ult_of(cls)
		check(wound > 0 and (ult != null and ult.shown or GhostFox.of(r) != null) and _drawn(_new(own, r)) > 0, "low quality, %s: seen (%d drawn, then %d)" % [cls, wound, _drawn(_new(own, r))])
		await _leave("p4")
		await seconds(0.3)
	Engine.time_scale = 1.0
	GameSettings.quality = 2


## A duel: their stand-in (PvpProxy) is no foe of theirs, this hero is; each scene plays at it
## and hurts it no more than the duel's own frames do.
func _duel() -> void:
	for m in foes:
		m.remove_from_group("mobs")
	var at := hero.global_position + Vector3(5.0, 0, 0)
	at.y = 0.0
	var hp := int(Game.profile.hp)
	var stood := hero.global_position
	for cls: StringName in ChaturSkillData.IDS:
		var r := _join("p5", cls, at, -PI / 2)
		var proxy := PvpProxy.new()
		proxy.setup_proxy(null, "p5", r, hero, {"level": 100, "max_hp": 100000, "hp": 100000})
		zone.add_child(proxy)
		await seconds(0.15)
		var whole := proxy.hp
		var seen := ChaturGhost.foes(r)
		check(seen.size() == 1 and seen[0] == hero and ChaturGhost.target(r) == hero, "duel, %s: this hero is the one it looks at" % cls)
		Engine.time_scale = 2.0
		_cast("p5", cls, at, -PI / 2)
		await seconds(float(skill(cls).hit_delay) + 0.5)
		check(ult_of(cls) != null, "duel, %s: the scene opens" % cls)
		await seconds(minf(float(ChaturSkillData.beats(cls).back()[0]), 11.0) + 0.3)
		Engine.time_scale = 1.0
		check(int(Game.profile.hp) == hp and proxy.hp == whole and hero._buffs.is_empty() and hero.global_position.distance_to(stood) < 0.01 and not hero.iced(), "duel, %s: the picture hurts, moves and holds nobody" % cls)
		proxy.queue_free()
		await _leave("p5")
		await seconds(0.2)
	for m in foes:
		m.add_to_group("mobs")


## Who can cast the skill (the whole set on) has its meshes made as they come near, one class
## after the other; who cannot has not.
func _ready_before() -> void:
	ChaturGhost._warmed.clear()
	var at := base + Vector3(-AHEAD, 0, 0)
	_join("w1", &"warrior", at, PI / 2)
	_join("w2", &"bard", at + Vector3(0, 0, 2), PI / 2)
	check(ChaturGhost._warmed.size() == 2 and ChaturGhost._to_warm.size() == 2, "the two who wear the set are got ready")
	var start := now
	while not ChaturGhost._to_warm.is_empty() and now < start + 10.0:
		await get_tree().process_frame
	check(ChaturGhost._to_warm.is_empty(), "and it ends")
	var equip := {}
	for slot in ChaturGear.SLOTS.slice(1):
		equip[slot] = ChaturGear.item("mage", slot)
	Online._dispatch({"t": "look", "id": "w2", "look": {"class": "mage", "adv": JobData.ASCEND_ADV, "face": FaceKit.default_look(), "equip": PlayerLook.wire_equip(equip), "wing_mode": 0, "level": 100, "stars": 500}})
	await get_tree().process_frame
	check(not ChaturGhost._warmed.has(&"mage"), "one piece short: nothing is made for it")
	MemoryGuard.pressure = 1
	_join("w3", &"archer", at, PI / 2)
	check(not ChaturGhost._warmed.has(&"archer"), "nothing is made ahead when memory is short")
	MemoryGuard.pressure = 0
	for id in ["w1", "w2", "w3"]:
		await _leave(id)
