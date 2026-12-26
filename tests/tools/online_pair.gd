extends Node
## One of two real games playing together over the real room (hosting/worker/tests/
## online_pair.mjs starts the local worker and both of them): the whole game, headless, with
## the game's own socket. The two walk through the same steps side by side (a small file per
## finished step in the shared folder keeps them together): meeting in the village, chat, a
## party, a trade, hunting the same monsters, a duel, a dropped line and the return, the host
## leaving the field.
##   -- role=a|b url=ws://... cookie=... dir=<shared folder>
const STEP_SECONDS := 60.0

var args := {}
var role := "a"
var main: Node
var said: Array = []
var heard: Array = []
var failures := 0
var checks := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("[%s] %s %s" % [role, "ok  " if ok else "FAIL", message])


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.contains("="):
			args[arg.get_slice("=", 0)] = arg.substr(arg.find("=") + 1)
	role = String(args.get("role", "a"))
	WorldPlayers.persist = false
	WorldPresence.enabled = true
	if args.has("at"):
		WorldPresence.clock_offset = float(args.at) - WorldPlayers.now()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await _secs(0.5)
	Game.new_profile(&"mage" if role == "a" else &"warrior", "ลูน่า" if role == "a" else "ไททัน", FaceKit.default_look())
	Game.profile["level"] = 24
	Game.profile["adv"] = JobData.adv_for_level(24)
	Game.profile["gold"] = 5000
	Game.fill_loadout()
	Game.add_item(ItemData.jewel("purple", 9) if role == "a" else ItemData.jewel("pink", 9))
	main.title_screen.queue_free()
	main.title_screen = null
	main.hud.visible = true
	Game.playing = true
	Game.toast.connect(func(text: String, _k: StringName): said.append(text))
	Online.message.connect(func(type: String, data: Dictionary): heard.append([type, data]))
	await main.go(&"town", true)
	await _secs(1.0)
	await _run()
	print("[%s] ONLINE PAIR: %s | %d checks, %d failures" % [role, "PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


## Kept on its feet between the steps: the field's monsters hunt the hero while it waits.
var tough := true
var _fallen: Hero = null


func _process(_delta: float) -> void:
	if not tough or main == null or not Game.playing or main.zone == null or not is_instance_valid(main.zone):
		return
	var hero: Hero = main.zone.hero
	if hero != null and is_instance_valid(hero) and not hero.is_dead():
		Game.profile["hp"] = int(hero.stats.get("max_hp", 1))
		# (A bare Lv.24 mage has 390 HP and one dash takes 316 of it: two in one frame are a fall.)
		hero._invulnerable_until = Time.get_ticks_msec() + 500
	elif hero != null and is_instance_valid(hero) and hero != _fallen:
		# A fall between the steps sends the hero to the village and spoils the rest: say why.
		_fallen = hero
		var near: Array = []
		for m in get_tree().get_nodes_in_group("mobs"):
			if is_instance_valid(m) and (m as Node3D).global_position.distance_to(hero.global_position) < 12.0:
				near.append("%s %.1f m" % [m.name, (m as Node3D).global_position.distance_to(hero.global_position)])
		print("[%s] the hero fell in %s (max hp %d, duel %s), near: %s, last said: %s" % [role, main.zone.zone_id, int(hero.stats.get("max_hp", 1)), main.duel.state, near, said.slice(-4)])


func _secs(s: float) -> void:
	await get_tree().create_timer(s).timeout


## Waits until `f` holds (true) or `s` seconds are over (false).
func _until(f: Callable, s := 20.0) -> bool:
	var end := Time.get_ticks_msec() + int(s * 1000.0)
	while Time.get_ticks_msec() < end:
		if bool(f.call()):
			return true
		await get_tree().process_frame
	return bool(f.call())


func _path(who: String, step: String) -> String:
	return String(args.dir).path_join("%s.%s" % [who, step])


## This side has done `step` (with what the other may read of it); returns the other's word.
func _meet(step: String, data := {}) -> Dictionary:
	var f := FileAccess.open(_path(role, step) + ".tmp", FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	DirAccess.rename_absolute(_path(role, step) + ".tmp", _path(role, step))
	var theirs := _path("b" if role == "a" else "a", step)
	if not await _until(func(): return FileAccess.file_exists(theirs), STEP_SECONDS):
		check(false, "the other game reaches '%s'" % step)
		return {}
	var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(theirs))
	return got if got is Dictionary else {}


func _connect() -> void:
	var s := OnlineSocket.new()
	s._ws.handshake_headers = PackedStringArray(["Cookie: " + String(args.cookie), "Origin: " + String(args.url).replace("ws://", "http://").get_slice("/api", 0)])
	check(s.open(String(args.url)) == OK, "the socket opens")
	Online.use_transport(s)
	check(await _until(func(): return Online.is_online() and Online.my_id() != ""), "online, with an id")


func _other() -> String:
	for id in Online.players():
		return String(id)
	return ""


func _count(key: String) -> int:
	var n := 0
	for item in Game.profile.inv:
		if String(item.get("id", "")) == key:
			n += int(item.get("count", 1))
	return n


func _run() -> void:
	# --- Meeting ---
	await _connect()
	await _meet("online")
	check(await _until(func(): return _other() != ""), "the other player is known")
	var other := _other()
	check(await _until(func(): return Online.remote_node(other) != null), "and stands in the village")
	check(Online.display_name(Online.player(other)) == ("ไททัน" if role == "a" else "ลูน่า"), "with its own name (%s)" % Online.display_name(Online.player(other)))
	var hero: Hero = main.zone.hero
	if role == "a":
		hero.global_position += Vector3(3.0, 0.2, 2.0)
	await _secs(2.0)
	var where := await _meet("walked", {"x": hero.global_position.x, "z": hero.global_position.z})
	var node := Online.remote_node(other)
	check(node != null and Vector2(node.global_position.x - float(where.get("x", 0.0)), node.global_position.z - float(where.get("z", 0.0))).length() < 1.5, "seen where it stands")
	# --- Chat ---
	Online.chat("world", "สวัสดี %s" % role)
	check(await _until(func(): return heard.any(func(h): return h[0] == "chat" and String(h[1].get("from", "")) == other and String(h[1].text).begins_with("สวัสดี"))), "the other's world chat is heard")
	Online.chat("whisper", "กระซิบ", other)
	check(await _until(func(): return heard.any(func(h): return h[0] == "chat" and String(h[1].get("ch", "")) == "whisper" and String(h[1].get("from", "")) == other)), "and its whisper")
	# --- The living world: the same world players for both, one game leading them ---
	await _secs(6.0)
	var shown: Array = main.zone.presence.shown.keys() if main.zone.presence != null else []
	shown.sort()
	var seen := await _meet("world", {"shown": shown, "mode": main.zone.presence.mode if main.zone.presence != null else -1})
	var both: Array = (seen.get("shown", []) as Array).map(func(k): return int(k))
	check(shown.size() > 0 and both.size() > 0, "world players in the village for both (%d / %d, modes %s / %s)" % [shown.size(), both.size(), main.zone.presence.mode, seen.get("mode")])
	var same := shown.filter(func(k): return both.has(int(k))).size()
	check(same >= mini(shown.size(), both.size()) - 2, "the same ones (%d of %d / %d)" % [same, shown.size(), both.size()])
	# --- A party ---
	if role == "a":
		Online.invite(other)
	else:
		check(await _until(func(): return not Online.pending_invite().is_empty()), "the invitation comes")
		Online.answer_invite(true)
	check(await _until(func(): return Online.in_party()), "in a party together")
	check(Online.is_leader() == (role == "a"), "led by the one who asked")
	await _meet("party")
	# --- Friends: asked, answered, both lists the server's ---
	var pals := Online.friends
	check(await _until(func(): return pals.ready_now) and pals.list.is_empty(), "the server knows friends, none yet")
	if role == "a":
		check(pals.ask(other) == "", "asked to be friends")
		check(await _until(func(): return pals.is_asked(other)), "waiting for the answer")
	else:
		check(await _until(func(): return pals.asks.has(other)) and pals._cards.has(other), "the request comes, with its card")
		pals.answer(other, true)
	check(await _until(func(): return pals.has(other)), "friends")
	check(pals.is_here(other) and pals.online_count() == 1 and pals.asks.is_empty() and pals.asked.is_empty(), "online, nothing left to answer")
	check(String(pals.card(other).name) == ("ไททัน" if role == "a" else "ลูน่า") and int(pals.card(other).level) == 24, "with its name and level (%s Lv.%d)" % [pals.card(other).name, int(pals.card(other).level)])
	await _meet("friends")
	# --- A trade ---
	var trade: OnlineTrade = main.trade
	if role == "a":
		trade.request(other)
	else:
		check(await _until(func(): return trade.asking == other), "the trade request comes")
		trade.answer(true)
	check(await _until(func(): return trade.is_open()), "the trade opens")
	await _meet("trade open")
	var mine := "purple" if role == "a" else "pink"
	var theirs := "pink" if role == "a" else "purple"
	var at := -1
	for i in Game.profile.inv.size():
		if String(Game.profile.inv[i].get("id", "")) == mine:
			at = i
	var before := [_count(mine), _count(theirs), int(Game.profile.gold)]
	check(at >= 0 and trade.offer(at, 4), "4 of 9 offered")
	trade.set_gold(300 if role == "a" else 50)
	check(await _until(func(): return trade.theirs.size() == 1 and trade.their_gold == (50 if role == "a" else 300)), "the other's offer arrives")
	await _meet("offered")
	trade.lock()
	check(await _until(func(): return trade.can_confirm()), "both locked")
	await _meet("locked")
	trade.confirm()
	check(await _until(func(): return not trade.is_open()), "the trade is done")
	await _secs(1.0)
	var gold := -250 if role == "a" else 250
	check(_count(mine) == before[0] - 4 and _count(theirs) == before[1] + 4 and int(Game.profile.gold) == before[2] + gold, "goods and gold changed hands once (%d, %d, %d)" % [_count(mine), _count(theirs), int(Game.profile.gold)])
	await _meet("traded")
	# --- The field: the same monsters, a kill shared ---
	await main.go(&"desert", true)
	hero = main.zone.hero
	await _meet("desert")
	check(await _until(func(): return Online.remote_node(other) != null, 30.0), "the friend is in the field too")
	await _secs(4.0)
	var sync := EntitySync.current
	check(sync != null and is_instance_valid(sync), "the field is shared")
	var hosting := sync.is_host()
	var view := await _meet("field", {"host": hosting, "ids": sync.ents.keys() if hosting else sync.mirrors.keys()})
	check(hosting != bool(view.get("host", hosting)), "one game runs the monsters, the other mirrors them")
	var here: Array = sync.ents.keys() if hosting else sync.mirrors.keys()
	var there: Array = (view.get("ids", []) as Array).map(func(k): return int(k))
	var shared := here.filter(func(k): return there.has(int(k)))
	check(shared.size() > 5 and shared.size() >= mini(here.size(), there.size()) - 4, "the same monsters (%d of %d / %d)" % [shared.size(), here.size(), there.size()])
	if not hosting and not sync.mirrors.is_empty():
		var victim: Mob = null
		for eid in sync.mirrors:
			var m: Mob = sync.mirrors[eid]
			if is_instance_valid(m) and not m.is_dead() and not m.is_boss:
				victim = m
				break
		var eid := int(sync.mirrors.find_key(victim))
		var exp_before := [int(Game.profile.level), float(Game.profile.get("exp", 0))]
		hero.global_position = victim.global_position + Vector3(1.5, 0.3, 0)
		await _secs(0.5)
		victim.take_hit(victim.hp * 3, false, Color.WHITE, hero)
		check(await _until(func(): return not is_instance_valid(victim) or victim.is_dead() or not sync.mirrors.has(eid)), "a monster hit in the mirror falls on the host")
		await _secs(1.0)
		check([int(Game.profile.level), float(Game.profile.get("exp", 0))] != exp_before, "and the one who hit it is paid")
	await _meet("hunted")
	# --- A duel ---
	var duel: OnlineDuel = main.duel
	if role == "a":
		duel.request(other)
	else:
		if await _until(func(): return duel.asking == other):
			duel.answer(true)
	check(await _until(func(): return duel.is_active()), "the duel starts on both sides")
	check(await _until(func(): return duel.state == "fight", 15.0), "after the count")
	var results: Array = []
	duel.finished.connect(func(r: Dictionary): results.append(r))
	await _meet("fight")
	# (until now the field's monsters could still take a hero during the count)
	tough = false
	if role == "a":
		for i in 40:
			if not duel.is_active():
				break
			duel.send_hit(100000, false)
			await _secs(0.25)
	check(await _until(func(): return not duel.is_active(), 30.0), "the duel ends")
	tough = true
	check(results.size() == 1 and String(results[0].result) == ("win" if role == "a" else "lose"), "with one winner (%s)" % str(results))
	await _secs(5.0)
	check(not hero.is_dead(), "and the loser stands again")
	await _meet("duelled")
	# --- The line drops, and comes back ---
	if role == "b":
		(Online._transport as OnlineSocket)._ws.close(-1)
		check(await _until(func(): return not Online.is_online()), "the line is gone")
		check(pals.has(other) and not pals.is_here(other), "a friend's name stays, its status is not known")
		await _secs(3.0)
		await _connect()
		check(await _until(func(): return Online.in_party()), "back in the party after the drop")
		check(await _until(func(): return Online.remote_node(other) != null), "and the friend is seen again")
		check(await _until(func(): return pals.ready_now and pals.is_here(other)), "still friends by the server's list")
	else:
		check(await _until(func(): return Online.party_away().has(other) or not Online.players().has(other)), "the friend is gone for the moment")
		check(Online.in_party(), "the party waits")
		check(pals.has(other) and (pals.is_here(other) or pals.ago(pals.card(other)) < 10.0), "the friend was here seconds ago")
		check(await _until(func(): return Online.players().has(other) and not Online.party_away().has(other)), "the friend is back")
	check(Online.is_leader() == (role == "a"), "the leader is still the leader")
	await _secs(8.0)
	sync = EntitySync.current
	var known: Array = [] if sync == null else sync.ents.keys() if sync.is_host() else sync.mirrors.keys()
	view = await _meet("returned", {"ids": known})
	there = (view.get("ids", []) as Array).map(func(k): return int(k))
	shared = known.filter(func(k): return there.has(int(k)))
	check(shared.size() > 5 and shared.size() >= maxi(known.size(), there.size()) - 6, "the same monsters for both again, all of them (%d of %d / %d)" % [shared.size(), known.size(), there.size()])
	# --- The host leaves the field: the other game carries on with the monsters ---
	sync = EntitySync.current
	check(sync != null and is_instance_valid(sync), "still in the shared field (%s)" % main.zone.zone_id)
	hosting = sync.is_host()
	var alive := (sync.ents if hosting else sync.mirrors).size()
	var presence: WorldPresence = main.zone.presence
	var ais := presence.shown.size()
	await _meet("before leaving", {"host": hosting})
	if hosting:
		await main.go(&"town", true)
		await _meet("left")
	else:
		await _meet("left")
		check(await _until(func(): return EntitySync.current != null and not EntitySync.current.is_mirror()), "the one who stays takes the monsters over")
		await _secs(2.0)
		var mobs := get_tree().get_nodes_in_group("mobs").filter(func(m): return is_instance_valid(m) and not (m is MirrorMob)).size()
		check(mobs >= alive - 4, "and they are all still there (%d of %d)" % [mobs, alive])
		check(presence.mode != WorldPresence.MIRROR and presence.shown.values().all(func(p): return is_instance_valid(p) and not (p as FieldPlayer).puppet), "the world players here are its own now (%d, %d before)" % [presence.shown.size(), ais])
	await _meet("end")
	if role == "a":
		pals.remove(other)
	check(await _until(func(): return pals.list.is_empty()), "no longer friends, on both sides")
	await _meet("parted")
