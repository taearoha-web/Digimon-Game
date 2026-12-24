extends Node
## The guild war end to end (headless): teams and groups, the camps, the countdown, the
## damage rules (war scale, hit cap, burst cap), a fall scoring and the fighter coming back,
## the hero falling and returning to camp, the castle siege (gates broken in order and for
## good, the way over the bridge, taking the altar and losing it, the holder winning at the
## bell), sudden death, the result and its pay-out, a resume with the castle as it was, and
## the ranked-duel opponent (Lv.100 / 200 stars, only the gear grows with the rank).
## godot --headless --path . res://tests/integration/guild_war_match_test.tscn
var failures: Array[String] = []
var checks := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		printerr("FAIL: ", message)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	Game.set_process(false)
	GameSettings.load_settings()
	Game.new_profile(&"warrior", "GW")
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.profile["paragon"] = {"level": 200, "exp": 0, "points": 0, "spent": 0, "tree": StarTree.auto(200, "บุก")}
	Game.profile.hp = Game.stats_now().max_hp
	await _arena_opponents()
	await _war(false)
	await _war(true)
	await _resume()
	print("GUILD WAR MATCH: %d checks, %d failures" % [checks, failures.size()])
	if failures.is_empty():
		print("PASS")
	get_tree().quit(1 if failures.size() > 0 else 0)


func _arena_opponents() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var last_grade := 0
	var skills := {}
	for step in range(0, PvpData.MAX_STEP + 1):
		var rp := step * PvpData.STEP_RP
		var info := PvpData.make_opponent(100, rp, rng, &"warrior")
		var grade := int(info.grade)
		check(int(info.member.level) == 100 and int(info.profile.paragon.level) == 200, "rank %d: the duel opponent is Lv.100 with 200 stars" % step)
		check(grade >= last_grade, "rank %d: gear never gets worse up the ladder" % step)
		check(grade == PvpData.grade_of(rp), "rank %d: grade follows the rank" % step)
		check(is_equal_approx(float(info.difficulty), GuildWarData.SKILL), "rank %d: same sharpness on every rank" % step)
		check(is_equal_approx(float(info.mults.hp), 1.0) and is_equal_approx(float(info.mults.atk), 1.0) and is_equal_approx(float(info.mults.def), 1.0), "rank %d: no stat handicap, like a real player" % step)
		check(info.profile.equip.has("wings") and StarWingData.is_wing(info.profile.equip.wings) == (grade >= StarWingData.REQUIRED_STARS), "rank %d: everyone in wings, star wings from the 100-star grade" % step)
		skills[grade] = true
		last_grade = grade
	check(PvpData.grade_of(0) == 50 and PvpData.grade_of(PvpData.STEP_RP * PvpData.MAX_STEP) == GuildWarData.DIVINE, "the ladder runs from the 50-star set to the divine set")
	check(skills.size() == GuildWarData.GRADES.size(), "every gear grade appears on the ladder")
	check(PvpData.MIN_LEVEL == 100, "ranked duels need Lv.100")


func _war(staged: bool) -> void:
	var label := "staged" if staged else "unstaged"
	Game.current_zone = &"guildwar"
	var gold_before := int(Game.profile.gold)
	var pink_before := Game.jewel_count("pink")
	var feather_before := Game.jewel_count("feather")
	var zone := Zone.new()
	zone.zone_id = &"guildwar"
	zone.staged = staged
	add_child(zone)
	if staged and not zone.is_built:
		await zone.built
	var m: GuildWarMatch = zone.gw_match
	check(m != null, "%s: the zone makes a match" % label)
	if m == null:
		return
	check(zone.is_built and zone.hero != null, "%s: zone is built" % label)
	var n := GuildWarData.TEAM_SIZE
	check(n == 8 and m.allies.size() == n - 1 and m.enemies.size() == n, "%s: hero + 7 allies against 8" % label)
	check(Game.potion_count(GuildWarData.SUPPLY_POTION) == GuildWarData.SUPPLY_COUNT and GuildWarData.SUPPLY_COUNT == 40, "%s: the hero gets the war rations (40)" % label)
	check(ItemData.POTIONS[GuildWarData.SUPPLY_POTION].hp == 5000, "%s: a war potion restores 5,000 HP" % label)
	check(get_tree().get_nodes_in_group("mobs").filter(func(x): return x is GuildFighter).size() == n, "%s: only the rival guild is a monster to the hero" % label)
	check(get_tree().get_nodes_in_group("castle_gates").size() == 5 and m.gates.size() == 5, "%s: the castle has five gates (two on each of the first two tiers)" % label)
	check(get_tree().get_nodes_in_group("companions").size() == n - 1, "%s: allies stand with the hero" % label)
	for f in m.allies:
		check(not f.is_in_group("mobs") and f.team == GuildFighter.TEAM_ALLY and f.is_in_group("gw_team0"), "ally is on our side only")
	for f in m.enemies:
		check(f.is_in_group("mobs") and f.is_in_group("gw_team1"), "rival is a monster on the other side")
	check(m.state == "intro", "%s: starts with the countdown" % label)
	var hero: Hero = zone.hero
	# Sixteen fighters stand alive in two rows of four per guild, nobody on top of anybody,
	# everybody well inside the wall, our guild behind the hero and the rivals across the line.
	var alive := 0
	var standing: Array[Node3D] = [hero]
	for f in m.all_fighters():
		if not f.is_dead() and f.hp == f.max_hp:
			alive += 1
		standing.append(f)
		check(f.global_position.distance_to(f.spawn_point) < 0.5, "%s: %s starts on its mark" % [label, f.rival_name])
		check(Vector2(f.global_position.x, f.global_position.z).length() < SiegeArena.RADIUS - 6.0, "%s: %s starts well inside the field" % [label, f.rival_name])
		check(Vector2(f.global_position.x - SiegeArena.camp(f.team).x, f.global_position.z - SiegeArena.camp(f.team).z).length() < SiegeArena.CAMP_RADIUS and (f.global_position.x < 0.0) == (f.team == GuildFighter.TEAM_ALLY), "%s: %s starts in its guild's camp" % [label, f.rival_name])
	check(hero.global_position.distance_to(GuildWarMatch.hero_camp()) < 1.0, "%s: the hero starts in our camp on the left" % label)
	check(alive == 2 * n - 1, "%s: all %d fighters are alive and whole at the start" % [label, 2 * n - 1])
	var closest := 1.0e9
	for a in standing.size():
		for b in range(a + 1, standing.size()):
			closest = minf(closest, standing[a].global_position.distance_to(standing[b].global_position))
	check(closest >= 2.5, "%s: nobody spawns on top of anybody (closest pair %.1f m)" % [label, closest])
	var rows := {}
	for f in m.enemies:
		var depth := snappedf((f.global_position - SiegeArena.camp(f.team)).dot(SiegeArena.camp_forward(f.team)), 0.1)
		rows[depth] = int(rows.get(depth, 0)) + 1
	check(rows.size() == ceili(float(n) / float(GuildWarMatch.ROW_SLOTS)) and int(rows.values().max()) == GuildWarMatch.ROW_SLOTS, "%s: the rivals stand in rows of %d (%s)" % [label, GuildWarMatch.ROW_SLOTS, rows])
	for side in [m.allies, m.enemies]:
		var has_support: bool = side == m.allies and GuildWarData.is_support(Game.class_id())
		for f in side:
			has_support = has_support or GuildWarData.is_support(f.fighter_class())
		check(has_support, "%s: each guild fields a support (a healer, a summoner or a bard)" % label)
	if not staged:
		await _riders_waiting(m, label)
	# The countdown, then the fight (the clock run out: a fast machine's six frames can
	# take less than any time left).
	m._timer = 0.0
	await _frames(6)
	check(m.state == "fight", "%s: the fight begins after the countdown" % label)
	if not staged:
		await _riders_marching(m, label)
	for f in m.all_fighters():
		f._guard_until = 0
		# Freeze the AI so the checks below see only what they cause (on a slow machine the
		# fighters would otherwise reach each other and score extra falls in between).
		f.set_physics_process(false)
	if not staged:
		await _team_buff(m, zone, hero, label)
	# A Dark Lord's Summon with a purpose: at the front, it pulls in a damage dealer of
	# its party who has just come back at the base; with the party around, it does not.
	var caller: GuildFighter = m.enemies[0]
	var mates := caller._recall_targets()
	var dealer: GuildFighter = null
	for f in mates:
		if not f.is_healer():
			dealer = f
	check(dealer != null, "%s: a fighter has a damage dealer in its party" % label)
	if dealer != null:
		var keep := {}
		for f in [caller] + mates:
			keep[f] = f.global_position
		caller.global_position = caller.spawn_point + ((SiegeArena.ALTAR - caller.spawn_point) * Vector3(1, 0, 1)).normalized() * 40.0
		for f in mates:
			f.global_position = caller.global_position + Vector3(1.5, 0.0, 0.0)
		check(not caller.rally_needed(), "%s: with its party around, a fighter does not Summon" % label)
		dealer.global_position = dealer.spawn_point
		check(caller.rally_needed(), "%s: a damage dealer back at the base is pulled in by Summon" % label)
		caller._recall_party()
		check(dealer.global_position.distance_to(caller.global_position) < 4.0, "%s: Summon brings the party to the caller (%.1f m)" % [label, dealer.global_position.distance_to(caller.global_position)])
		# Back from a fall at its camp while its party holds the altar: no Summon pulls them
		# out of the castle to it (it walks back in itself).
		var guard := {}
		for f in mates:
			f.global_position = SiegeArena.ALTAR + Vector3(randf_range(-6.0, 6.0), 0.3, randf_range(2.0, 6.0))
			guard[f] = f.global_position
		dealer.global_position = SiegeArena.ALTAR + Vector3(0, 0.3, 0)
		guard[dealer] = dealer.global_position
		check(not caller.rally_needed(), "%s: a Dark Lord back at its camp does not Summon its party off the altar" % label)
		caller._recall_party()
		var moved := 0
		for f in guard:
			moved += 1 if f.global_position.distance_to(guard[f]) > 0.5 else 0
		check(moved == 0, "%s: a Summon from behind moves nobody away from the altar (%d moved)" % [label, moved])
		# One of them left behind at the base while the Dark Lord is at the altar: pulled in.
		caller.global_position = SiegeArena.ALTAR + Vector3(0, 0.3, 8.0)
		dealer.global_position = dealer.spawn_point
		check(caller.rally_needed(), "%s: a Dark Lord at the altar Summons a mate back at the base" % label)
		caller._recall_party()
		check(dealer.global_position.distance_to(caller.global_position) < 4.0, "%s: the mate from the base is brought to the altar (%.1f m)" % [label, dealer.global_position.distance_to(caller.global_position)])
		var stayed := 0
		for f in guard:
			stayed += 1 if f == dealer or f.global_position.distance_to(guard[f]) < 0.5 else 0
		check(stayed == guard.size(), "%s: the mates already at the altar stay where they are" % label)
		for f in keep:
			f.global_position = keep[f]
	# Damage rules: the war scale applies; no cap on a hit or a combo (real damage).
	var enemy: GuildFighter = m.enemies[0]
	var max_hp := enemy.max_hp
	# Damage is counted from the HP it has now: เบ่งเลือด raises the ceiling without filling it.
	var start_hp := enemy.hp
	check(enemy.war_scale == GuildWarData.damage_scale and enemy.war_scale > 1.0, "%s: the war scale is on" % label)
	enemy._dodge = 0.0
	enemy.take_hit(1, false)
	check(start_hp - enemy.hp >= int(GuildWarData.damage_scale) - 1, "%s: damage is multiplied by the war scale (1 -> %d)" % [label, start_hp - enemy.hp])
	# Real damage (no per-hit or burst cap in the war since 27 Nov 2026): a hit of ten
	# times its max HP fells it at once, and the fall scores for the other guild.
	var feed_lines: Array[String] = []
	m.feed.connect(func(text: String, _t: int): feed_lines.append(text))
	var score_before := m.score[0]
	enemy.take_hit(max_hp * 10, false)
	check(enemy.is_dead() and m.score[0] == score_before + 1, "%s: a fall scores a point for our guild" % label)
	check(enemy.ride_id != "" and not enemy.is_riding() and enemy._lift == 0.0, "%s: a fall puts the rider on foot" % label)
	check(feed_lines.size() >= 1, "%s: the fall reaches the kill feed" % label)
	var ckpt := Game.guildwar_checkpoint()
	check(not ckpt.is_empty() and int(ckpt.seed) == m.roll_seed and int(ckpt.us) == m.score[0] and int(ckpt.them) == m.score[1], "%s: a score is kept in the save at once" % label)
	check(m.hero_kills == 1, "%s: our own fall is credited to the hero" % label)
	enemy.respawn_left = 0.0
	await _frames(4)
	await get_tree().create_timer(0.1).timeout
	check(not enemy.is_dead() and enemy.hp == enemy.max_hp, "%s: the fighter is back at full health" % label)
	check(enemy.under_guard(), "%s: with a short guard after returning" % label)
	check(enemy.global_position.distance_to(enemy.spawn_point) < 4.0, "%s: at its own base" % label)
	check(enemy.is_riding() and enemy.mount.visible and enemy.model().seated, "%s: and back in the saddle" % label)
	check(enemy.find_children("Mount_*", "MountVisual", true, false).size() == 1, "%s: on the same mount (put away while down, not built again)" % label)
	# Our hero falls and returns to base.
	var deaths_before := m.hero_deaths
	var enemy_score := m.score[1]
	hero._invulnerable_until = 0
	hero.stats["dodge"] = 0.0
	Game.profile.hp = 1
	hero.take_damage(1.0e9)
	check(hero.is_dead() and m.hero_deaths == deaths_before + 1 and m.score[1] == enemy_score + 1, "%s: the hero's fall scores for the rivals" % label)
	check(m.hero_respawn_left > 0.0, "%s: and the respawn clock runs" % label)
	m.hero_respawn_left = 0.02
	await _frames(6)
	check(not hero.is_dead() and int(Game.profile.hp) == int(hero.stats.max_hp), "%s: the hero returns at full health" % label)
	check(hero.global_position.distance_to(GuildWarMatch.hero_camp()) < 2.0, "%s: back in our camp" % label)
	await _siege(m, zone, hero, label, staged)
	var finished := {"done": false, "result": {}}
	m.finished.connect(func(r: Dictionary):
		finished.done = true
		finished.result = r)
	if staged:
		# The castle's holder wins at the bell, whatever the falls.
		m.score = [0, 9]
		m.time_left = 0.01
		await _frames(4)
		check(not m.overtime and m.state in ["ending", "done"], "%s: the bell ends a war with a holder" % label)
	else:
		# Nobody holds the castle and the falls are tied at the bell: the next fall wins.
		check(m.castle_owner == -1, "%s: nobody holds the castle yet" % label)
		m.score = [3, 3]
		m.time_left = 0.01
		await _frames(4)
		check(m.overtime and m.state == "fight", "%s: a tie at the bell goes to sudden death" % label)
		# A living rival (the leader may still be down from the altar checks above).
		var foe: GuildFighter = m.enemies[1]
		for f in m.enemies:
			if not f.is_dead():
				foe = f
				break
		for f in m.all_fighters():
			f._guard_until = 0
		foe._dodge = 0.0
		var tries := 0
		while not foe.is_dead() and tries < 60:
			BurstGuard.clear()
			foe.take_hit(foe.max_hp, false)
			tries += 1
		check(m.state in ["ending", "done"], "%s: the next fall ends the war" % label)
	m._end_timer = 0.05
	await get_tree().create_timer(0.4).timeout
	check(finished.done, "%s: the war reports its result" % label)
	var r: Dictionary = finished.result
	if staged:
		check(bool(r.get("won", false)) and int(r.get("score_us", 0)) < int(r.get("score_them", 0)) and bool(r.get("castle_ours", false)) and String(r.get("castle", "")) == m.ally_name, "%s: holding the castle wins with fewer falls" % label)
	else:
		check(bool(r.get("won", false)) and int(r.get("score_us", 0)) > int(r.get("score_them", 0)) and String(r.get("castle", "x")) == "", "%s: we won on the sudden-death fall" % label)
	check(int(r.get("gold", 0)) >= GuildWarData.gold_reward(true) and int(Game.profile.gold) >= gold_before + int(r.gold), "%s: the reward is paid" % label)
	check((r.get("rows", []) as Array).size() == 2 * n, "%s: the scoreboard lists the hero and fifteen fighters" % label)
	check(Game.guildwar_checkpoint().is_empty(), "%s: a finished war leaves nothing to resume" % label)
	check(GuildWarData.gold_reward(true) == 10000000 and GuildWarData.gold_reward(false) == 500000, "%s: 10,000,000 for a win, 500,000 for a loss" % label)
	check(int(r.gold) == 10000000 and Game.potion_count(GuildWarData.SUPPLY_POTION) == 0, "%s: a win pays 10,000,000 and the rations are handed back" % label)
	check(Game.jewel_count("pink") >= pink_before + 10 and Game.jewel_count("feather") >= feather_before + 2, "%s: a win pays 10 pink jewels and 2 feathers" % label)
	var last: Dictionary = Game.profile.get("gw_last", {})
	check(bool(last.get("won", false)) and (last.get("rows", []) as Array).size() == 2 * n and Game._valid_profile(Game.profile), "%s: the last war's scoreboard is saved with everyone's kills and deaths" % label)
	zone.queue_free()
	await _frames(3)


## Mounts (GuildWarData.hired_mount, HeroStats.mount_bonus): every hired fighter brings
## the mount of its grade, both guilds' stats count it by the same rule, and during the
## countdown they sit in the saddle on their marks.
func _riders_waiting(m: GuildWarMatch, label: String) -> void:
	await _frames(4)
	for side in [m.allies, m.enemies]:
		var riders := 0
		for f in side:
			var p: Dictionary = f._profile
			var bonus := HeroStats.mount_bonus(p)
			var bare := p.duplicate(true)
			bare["mount"] = ""
			check(not bonus.is_empty() and HeroStats.compute(p).max_hp > HeroStats.compute(bare).max_hp, "%s: %s's mount counts in its stats" % [label, f.rival_name])
			check(f.max_hp == int(HeroStats.compute(p).max_hp), "%s: %s has the stats of its sheet, no extra" % [label, f.rival_name])
			var pick := GuildWarData.hired_mount(f.fighter_class(), f.grade)
			check(String(p.mount) == String(pick.id) and int(p.mounts[pick.id]) == int(pick.level), "%s: %s rides the mount of its grade" % [label, f.rival_name])
			if f.is_riding():
				riders += 1
			check(f.global_position.distance_to(f.spawn_point) < 0.5, "%s: %s holds its mark in the saddle through the countdown" % [label, f.rival_name])
			check(f._label.position.y > f._label_y + 0.8 and f._bar.position.y > f._bar_y + 0.8, "%s: %s's name and bar ride up with the seat" % [label, f.rival_name])
			if f.is_leader:
				var mark := f.get_node(LeaderMark.NAME) as Node3D
				check(mark.position.y > float(mark.get_meta(&"base_y")) + 0.8, "%s: the leader's crown rides over the seat" % label)
		check(riders == side.size(), "%s: every fighter waits mounted (%d/%d)" % [label, riders, side.size()])
	var fair := HeroStats.mount_bonus({"mount": "griffin", "mounts": {"griffin": 2}})
	check(GuildWarData.hired_mount(&"warrior", 50).id in ["thunder_wolf", "glow_stag"] and GuildWarData.hired_mount(&"warrior", GuildWarData.DIVINE).id in ["griffin", "fire_drake"]
		and is_equal_approx(float(fair.hp), 0.20), "%s: lower grades ride the wolf or stag, the top grade up to the drake" % label)


## After the countdown the fighters ride out for the gate, fight from the saddle, and
## the far ones' mounts are simplified; the mounts stay within a node and draw budget.
func _riders_marching(m: GuildWarMatch, label: String) -> void:
	for f in m.all_fighters():
		f._guard_until = 0
	await get_tree().create_timer(0.6).timeout
	var moving := 0
	var on_foot := 0
	for f in m.all_fighters():
		var speed := Vector2(f.velocity.x, f.velocity.z).length()
		if f.objective != null and speed > 0.5:
			moving += 1
			if not f.is_riding():
				on_foot += 1
	check(moving >= 4 and on_foot == 0, "%s: the fighters ride out for the gate (%d moving, %d on foot)" % [label, moving, on_foot])
	var rider: GuildFighter = m.enemies[0]
	check(is_equal_approx(rider._pace(), 1.0 + MountData.speed_bonus(rider.ride_id)), "%s: a rider moves at its mount's speed, like the hero" % label)
	rider._basic_attack(m.allies[0])
	rider._dodge = 0.0
	rider.take_hit(1, false)
	check(rider.is_riding() and rider.model().seated, "%s: attacks and hits keep a fighter in the saddle" % label)
	check(rider.top_point().y > rider.global_position.y + rider.visual.height + 1.0, "%s: damage numbers float over the rider, not the mount" % label)
	# The far LOD: a fighter far from the camera poses its mount every other frame without
	# the small parts or shadows; near, the whole mount.
	var camera := get_viewport().get_camera_3d()
	var far_one: GuildFighter = null
	var near_one: GuildFighter = null
	var mount_nodes := 0
	if camera != null:
		m._cull_far()
		for f in m.all_fighters():
			if f.mount == null:
				continue
			mount_nodes += f.mount.find_children("*", "", true, false).size() + 1
			var d := f.global_position.distance_to(camera.global_position)
			if d > GuildWarMatch.POSE_NEAR and not f.in_hero_party():
				far_one = f
			elif d < GuildWarMatch.POSE_NEAR:
				near_one = f
	check(far_one != null, "%s: someone rides far from the camera" % label)
	if far_one != null:
		# On the screen it is posed every other frame (every third past POSE_FAR), off it
		# every OFF_SCREEN_STEP and not drawn; its mount steps with it.
		var d := far_one.global_position.distance_to(camera.global_position)
		var want := (3 if d > GuildWarMatch.POSE_FAR else 2) if far_one.visual.visible else GuildWarMatch.OFF_SCREEN_STEP
		check(far_one.mount.is_far() and far_one.mount.lod_step == mini(want, 3) and far_one.model().anim_lod == want, "%s: a far fighter's mount uses the far LOD with its rider (lod %d, want %d)" % [label, far_one.model().anim_lod, want])
	if near_one != null:
		check(not near_one.mount.is_far(), "%s: a near fighter's mount is whole" % label)
	var shadows := 0
	for f in m.all_fighters():
		if f.mount != null:
			for mi in f.mount.find_children("*", "MeshInstance3D", true, false):
				if (mi as MeshInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					shadows += 1
	check(shadows == 0, "%s: the fighters' mounts cast only their blob shadows (%d real casters)" % [label, shadows])
	# Draw budget of every kind of mount: the fighters' build never draws more than the one
	# the hero rides (the sculpted bodies are one mesh a limb in both), near and far.
	var worst_near := 0
	var worst_far := 0
	for id in MountData.ORDER:
		var full := MountVisual.new()
		add_child(full)
		full.build(id)
		var lean := MountVisual.new()
		lean.merged = true
		add_child(lean)
		lean.build(id)
		var whole := lean.drawn_parts()
		lean.set_far(true)
		var far_parts := lean.drawn_parts()
		check(whole <= full.drawn_parts() and far_parts < whole, "%s: a fighter's %s draws %d meshes (far %d), the full one %d" % [label, id, whole, far_parts, full.drawn_parts()])
		check(lean.seat != null and is_equal_approx(lean.seat_height(), full.seat_height()), "%s: the merged %s seats its rider at the same height" % [label, id])
		worst_near = maxi(worst_near, whole)
		worst_far = maxi(worst_far, far_parts)
		full.free()
		lean.free()
	# Budget: fifteen riders' mounts in under 800 nodes, at most 24 meshes near, 16 far.
	check(mount_nodes > 0 and mount_nodes <= 800, "%s: the mounts stay within the node budget (%d)" % [label, mount_nodes])
	check(worst_near <= 24 and worst_far <= 16, "%s: a mount stays within the draw budget (%d near, %d far)" % [label, worst_near, worst_far])
	print("RIDERS %s: mount nodes %d, merged mount meshes near %d far %d" % [label, mount_nodes, worst_near, worst_far])


## The castle: the front gate only takes hits (with the war scale), a standing gate blocks
## the way, broken gates stay broken; the way over the bridge; the hero takes the altar from
## the interact button, leaving it breaks the hold, a rival on it is stopped by felling it,
## and (when `take`) a full minute gives our guild the castle.
func _siege(m: GuildWarMatch, zone: Zone, hero: Hero, label: String, take: bool) -> void:
	var gates := m.gates
	# Five gates: tier 1 left / right (0, 1), tier 2 left / right (2, 3), tier 3 (4).
	check(gates.size() == 5 and gates[0].tier == 0 and gates[1].tier == 0 and gates[2].tier == 1 and gates[3].tier == 1 and gates[4].tier == 2 and gates[0].lane == 0 and gates[1].lane == 1, "%s: two gates on each of the first two tiers, one on the third" % label)
	check(m.front_gates() == [gates[0], gates[1]] and gates[0].breakable and gates[1].breakable and not gates[2].breakable and not gates[4].breakable, "%s: only the front tier's two gates can be battered" % label)
	check(is_instance_valid(gates[0]._blocker), "%s: a standing gate blocks the way" % label)
	# No way round a standing gate: the door, its stone jambs and the walls close the hall.
	await get_tree().physics_frame
	var space := zone.get_world_3d().direct_space_state
	var gaps: Array[float] = []
	for k in SiegeArena.GATE_Z.size():
		var z: float = SiegeArena.GATE_Z[k]
		for i in int(SiegeArena.HALL_HALF * 2.0):
			var x := -SiegeArena.HALL_HALF + 0.5 + float(i)
			var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 1.0, z + 4.0), Vector3(x, 1.0, z - 4.0), 1)
			if space.intersect_ray(ray).is_empty():
				gaps.append(x)
	check(gaps.is_empty(), "%s: the gates and walls leave no gap (%s)" % [label, gaps])
	var hp1 := gates[2].hp
	gates[2].take_hit(1000, false)
	check(gates[2].hp == hp1, "%s: a gate behind another takes no hits" % label)
	var hp0 := gates[0].hp
	gates[0].take_hit(100, false)
	check(hp0 - gates[0].hp == int(ceil(100.0 * GuildWarData.damage_scale)), "%s: the war scale applies to the gate" % label)
	m.plans.assign(["rush", "rush"])
	# Both commanders pushing the gate (gathering at the rally point first is checked in
	# guild_war_tactics_test).
	for c in m.commanders:
		c.tactic = GuildWarCommander.PUSH
	m._assign_objectives()
	# A fighter of the front (the leader comes right behind it with its healers:
	# guild_leader_rear_test).
	var f0: GuildFighter = m.enemies[3]
	for f in m.enemies:
		if not f.is_leader and not f.is_healer() and not f.sings():
			f0 = f
			break
	var lead: GuildFighter = m.enemy_leader
	check(lead == null or (lead.keep_back and lead.objective in [gates[0], gates[1]] and lead.goal_point.is_finite()), "%s: their leader comes with the push, the gate its objective too (behind its front: %s)" % [label, lead.goal_point.round() if lead != null else Vector3.ZERO])
	check(f0.objective in [gates[0], gates[1]] and f0._targets().has(f0.objective), "%s: the fighters go for a front gate" % label)
	var f0_gate: CastleGate = f0.objective
	check(f0_gate != null and f0.goal_point.distance_to(SiegeArena.gate_front(0, f0_gate.lane)) < 7.0, "%s: and gather in front of it" % label)
	# Each guild plans for itself: outnumbered it holds the bridge, worn down it regroups.
	check(m.plan_for(GuildFighter.TEAM_ENEMY) in ["rush", "hold"], "%s: with the gates up a guild rushes them or holds the bridge" % label)
	for f in m.allies:
		f._dead = true
	check(m.plan_for(GuildFighter.TEAM_ALLY) == "regroup", "%s: most of a guild down: it pulls back to regroup" % label)
	for f in m.allies:
		f._dead = false
	m.plans.assign(["hold", "rush"])
	m._assign_objectives()
	var holders := m.allies.filter(func(f): return f.objective == null and f.hold_range > 0.0).size()
	check(holders >= m.allies.size() / 2, "%s: holding the bridge, most keep their post instead of the gate (%d)" % [label, holders])
	m.plans.assign(["rush", "rush"])
	m._assign_objectives()
	check((SiegeArena.CONNECTORS[0] as Array).has(SiegeArena.route(Vector3(SiegeArena.BASE_X, 0, SiegeArena.BASE_Z), SiegeArena.ALTAR)), "%s: from a camp the way to the altar starts at the bridge" % label)
	check((SiegeArena.CONNECTORS[2] as Array).has(SiegeArena.route(Vector3(0, 0, -24.0), SiegeArena.ALTAR)) and (SiegeArena.CONNECTORS[1] as Array).has(SiegeArena.route(Vector3(0, 0, -24.0), Vector3(-30, 0, 10))), "%s: inside, the way runs through the gates" % label)
	# The tiers stand 36 m apart and the throne room is 76 x 48 m; the hero can walk all of it.
	check(is_equal_approx(SiegeArena.GATE_Z[0] - SiegeArena.GATE_Z[1], 36.0) and is_equal_approx(SiegeArena.GATE_Z[1] - SiegeArena.GATE_Z[2], 36.0), "%s: the tiers are 36 m apart" % label)
	check(is_equal_approx(SiegeArena.THRONE_HALF * 2.0, 76.0) and is_equal_approx(SiegeArena.GATE_Z[2] - SiegeArena.BACK_Z, 48.0) and SiegeArena.section(SiegeArena.ALTAR) == 4, "%s: the throne room is 76 x 48 m with the altar inside" % label)
	var corner := Vector2(SiegeArena.THRONE_HALF - 2.0, SiegeArena.BACK_Z + 2.0)
	check(hero.field_hall.has_point(corner) and hero.field_hall.has_point(Vector2(SiegeArena.ALTAR.x, SiegeArena.ALTAR.z)), "%s: the hero may stand anywhere in the throne room" % label)
	var lines: Array[String] = []
	m.feed.connect(func(text: String, _t: int): lines.append(text))
	# Either gate of a doubled tier opens it: the right one of tier 1, the left one of tier 2.
	for g in [gates[1], gates[2], gates[4]]:
		g.take_damage(float(g.max_hp) * 2.0)
		check(g.is_dead() and (not is_instance_valid(g._blocker) or g._blocker.is_queued_for_deletion()), "%s: %s breaks and opens" % [label, CastleGate.gate_label(g.tier, g.lane)])
		check(g.tier == 2 or (m.front_tier() == g.tier + 1 and m.front_gate() != null and m.front_gate().tier == g.tier + 1 and m.front_gate().breakable), "%s: the next tier is the one to batter" % label)
		check(g.tier == 2 or not gates[0 if g.tier == 0 else 3].breakable, "%s: the other gate of an open tier is left standing, not battered" % label)
	await _frames(2)
	check(m.front_gate() == null and m.gates_left() == 2 and lines.size() >= 3, "%s: every tier open and told (two gates still stand)" % label)
	check(SiegeArena.lane_open == [[false, true], [true, false]], "%s: the way follows the broken gates (%s)" % [label, SiegeArena.lane_open])
	check(SiegeArena.route(Vector3(-12.0, 0, -10.0), Vector3(-12.0, 0, -30.0)).x > 0.0, "%s: from the left of the bridge the way goes through the broken right gate" % label)
	check(gates[4].max_hp > gates[2].max_hp and gates[2].max_hp > gates[0].max_hp, "%s: each tier is tougher than the one before" % label)
	check(m.plan_for(GuildFighter.TEAM_ENEMY) in ["storm", "split", "regroup"], "%s: with the gates down a guild goes for the altar" % label)
	check((Game.guildwar_checkpoint().gates as Array).size() == 5 and int(Game.guildwar_checkpoint().gates[1]) == 0 and int(Game.guildwar_checkpoint().gates[0]) > 0, "%s: broken gates are kept in the save" % label)
	for g in gates:
		if not g.is_dead():
			g.set_broken_quietly()
	gates[1].take_hit(1000, false)
	check(gates[1].is_dead() and gates[1].hp == 0, "%s: a broken gate stays broken" % label)
	# Far from the camera a fighter is posed every other frame without shadows; near, in full.
	var cam := get_viewport().get_camera_3d()
	var far_one: GuildFighter = null
	for f in m.enemies:
		if f.model() != null:
			far_one = f
			break
	if cam != null and far_one != null:
		var keep := far_one.global_position
		# Straight ahead of the camera (on the screen), past POSE_NEAR.
		far_one.global_position = cam.global_position - cam.global_basis.z * (GuildWarMatch.POSE_NEAR + 8.0)
		m._cull_far()
		check(far_one.model().anim_lod == 2 and far_one.model()._far and far_one.visual.visible, "%s: a far fighter is posed less often (lod %d)" % [label, far_one.model().anim_lod])
		# Behind the camera (off the screen): not drawn, posed only now and then.
		far_one.global_position = cam.global_position + cam.global_basis.z * (GuildWarMatch.POSE_NEAR + 8.0)
		m._cull_far()
		check(far_one.model().anim_lod == GuildWarMatch.OFF_SCREEN_STEP and not far_one.visual.visible, "%s: an off-screen fighter is not drawn (lod %d)" % [label, far_one.model().anim_lod])
		far_one.global_position = cam.global_position + Vector3(3.0, 0, 0)
		m._cull_far()
		check(far_one.model().anim_lod == 1 and not far_one.model()._far, "%s: a near one in full" % label)
		far_one.global_position = keep
		m._cull_far()
	# The hero on the altar (no switch to hold first): the interact button takes it;
	# stepping off breaks the hold.
	hero.global_position = SiegeArena.ALTAR + Vector3(0, 0.3, 0)
	await _frames(2)
	check(m.hero_can_capture(), "%s: standing on the altar the hero may take it" % label)
	zone._update_interact()
	check(zone.current_interact.has("altar"), "%s: the interact button offers the altar" % label)
	zone.interact()
	check(not m.capture.is_empty() and int(m.capture.team) == GuildFighter.TEAM_ALLY and m.capturer() == hero, "%s: the hero starts taking the castle" % label)
	await _frames(3)
	check(float(m.capture.progress) > 0.0 and m.siege_status().contains("กำลังยึด"), "%s: the hold counts up and the HUD tells" % label)
	# Off the yellow circle (still in the throne room) the count waits; back on it goes on;
	# leaving the throne room starts it over.
	m.capture["progress"] = 30.0
	hero.global_position = SiegeArena.ALTAR + Vector3(9.0, 0.3, 0)
	await _frames(3)
	check(not m.capture.is_empty() and bool(m.capture.paused) and int(m.capture.progress) == 30 and m.capture_line().contains("หยุดนับ"), "%s: off the circle the count waits at 30/60 (%s)" % [label, m.capture])
	hero.global_position = SiegeArena.ALTAR + Vector3(0, 0.3, 0)
	await _frames(3)
	check(not m.capture.is_empty() and not bool(m.capture.paused) and float(m.capture.progress) > 30.0 and m.capturer() == hero, "%s: back on the circle the count goes on from 30 (%s)" % [label, m.capture])
	hero.global_position = Vector3(0, 0.3, SiegeArena.GATE_Z[2] + 6.0)
	await _frames(3)
	check(m.capture.is_empty() and m.castle_owner == -1, "%s: leaving the throne room starts the count over" % label)
	# Only the rival guild's leader takes the altar: another of theirs on it does nothing.
	var leader: GuildFighter = m.enemy_leader
	check(leader != null and leader.is_leader and m.enemies.filter(func(f): return f.is_leader).size() == 1, "%s: the rival guild has one leader" % label)
	check(leader.get_node_or_null(LeaderMark.NAME) != null and hero.get_node_or_null(LeaderMark.NAME) != null, "%s: both leaders wear the crown over their heads" % label)
	check(m.enemies.filter(func(f): return f.get_node_or_null(LeaderMark.NAME) != null).size() == 1, "%s: only the leader of theirs wears it" % label)
	var other: GuildFighter = null
	for f in m.enemies:
		if f != leader and not f.is_dead():
			other = f
			break
	if other != null:
		other.global_position = SiegeArena.ALTAR + Vector3(0, 0.3, 0)
		other.capture_role = true
		await _frames(3)
		check(m.capture.is_empty(), "%s: a rival who is not the leader cannot take the altar" % label)
		other.capture_role = false
		other.global_position = SiegeArena.ALTAR + Vector3(12.0, 0.3, 0)
	m._assign_objectives()
	check(m.allies.all(func(f): return not f.capture_role), "%s: none of our fighters is sent onto the altar (only the hero, our leader)" % label)
	# Tapping a rival on the screen makes it the hero's target.
	GameSettings.tap_target_mode = 0
	hero.tap_target(leader)
	check(hero.target == leader and hero.engaged, "%s: a tapped rival becomes the hero's target" % label)
	hero.set_target(null)
	hero.engaged = false
	# The tap setting: select only marks the target, off ignores the tap.
	GameSettings.tap_target_mode = 1
	hero.tap_target(leader)
	check(hero.target == leader and not hero.engaged, "%s: 'select only' marks the rival without charging in" % label)
	hero.set_target(null)
	GameSettings.tap_target_mode = 2
	hero.tap_target(leader)
	check(hero.target == null, "%s: with tapping off the tap does nothing" % label)
	GameSettings.tap_target_mode = 0
	var foe: GuildFighter = leader
	foe._guard_until = 0
	foe._dodge = 0.0
	foe.global_position = SiegeArena.ALTAR + Vector3(0, 0.3, 0)
	foe.capture_role = true
	await _frames(3)
	check(not m.capture.is_empty() and int(m.capture.team) == GuildFighter.TEAM_ENEMY and foe.capturing, "%s: the rival leader on the altar starts taking the castle" % label)
	check(m.allies.is_empty() or m.allies[0]._targets().has(foe), "%s: our guild can strike the one on the altar" % label)
	var tries := 0
	while not foe.is_dead() and tries < 60:
		BurstGuard.clear()
		foe.take_hit(foe.max_hp, false)
		tries += 1
	await _frames(3)
	check(foe.is_dead() and m.capture.is_empty() and m.castle_owner == -1, "%s: felling the leader starts its count over" % label)
	if not take:
		hero.global_position = GuildWarMatch.hero_camp()
		return
	hero.global_position = SiegeArena.ALTAR + Vector3(0, 0.3, 0)
	await _frames(2)
	check(m.hero_can_capture(), "%s: back on the altar the hero may take it again (cap %s owner %d dead %s at %s)" % [label, m.capture, m.castle_owner, hero.is_dead(), hero.global_position])
	# The top bar: nobody holds the castle yet; the war's news goes to the chat box.
	var hud := GuildWarHud.new()
	add_child(hud)
	var said: Array[String] = []
	var tell := func(channel: String, speaker: String, text: String, _c: Color):
		if channel == GuildWarHud.CHAT_CHANNEL and speaker == "":
			said.append(text)
	Game.channel_chat.connect(tell)
	hud.bind(m)
	check(hud.bar_texts()[0] == "ยังไม่มีผู้ครองปราสาท" and hud.bar_texts()[1] == "", "%s: the top bar says nobody holds the castle (%s)" % [label, hud.bar_texts()])
	check(hud.find_child("CastleOwner", true, false) is Label, "%s: the owner line is on the board" % label)
	# The rivals stand about the throne room; they lose the race and go back to their base.
	var near: Array[GuildFighter] = []
	for f in m.enemies:
		if not f.is_dead():
			f.global_position = SiegeArena.ALTAR + Vector3(4.0, 0.3, 3.0)
			near.append(f)
	m.start_hero_capture()
	hud._update(0.0, false)
	check(hud.bar_texts()[1].contains("กำลังยึดแท่น") and hud.bar_texts()[1].contains("คุณ"), "%s: the top bar shows who takes the altar (%s)" % [label, hud.bar_texts()[1]])
	m.capture["progress"] = GuildWarMatch.CAPTURE_TIME - 0.05
	await get_tree().create_timer(0.25).timeout
	check(m.castle_owner == GuildFighter.TEAM_ALLY and m.capture.is_empty(), "%s: a full minute on the altar takes the castle (owner %d capture %s state %s)" % [label, m.castle_owner, m.capture, m.state])
	check(int(Game.guildwar_checkpoint().owner) == GuildFighter.TEAM_ALLY, "%s: the holder is kept in the save" % label)
	var home := near.filter(func(f): return f.is_dead() or f._flat_distance(f.spawn_point) < 3.0).size()
	check(not near.is_empty() and home == near.size(), "%s: the losers are sent back to their base (%d/%d)" % [label, home, near.size()])
	check(near.all(func(f): return not f.capturing), "%s: none of them is still taking the altar" % label)
	hud._update(0.0, false)
	check(hud.bar_texts()[0] == "ผู้ครองปราสาท: กิลด์ %s" % m.ally_name and hud.bar_texts()[1].contains("ป้องกันแท่น"), "%s: the top bar names the holder and tells it to guard the altar (%s)" % [label, hud.bar_texts()])
	# The holder never takes the altar again: neither the hero nor a fighter of ours on it.
	var ours: GuildFighter = null
	for f in m.allies:
		if not f.is_dead():
			ours = f
			break
	if ours != null:
		ours.global_position = SiegeArena.ALTAR + Vector3(1.0, 0.3, 0)
		ours.capture_role = true
		await _frames(3)
		check(m.capture.is_empty() and m.castle_owner == GuildFighter.TEAM_ALLY, "%s: the holder's fighter on the altar does not start a hold" % label)
		ours.capture_role = false
	m._assign_objectives()
	check(m.allies.all(func(f): return not f.capture_role), "%s: the holder sends nobody onto the altar, it defends" % label)
	check(said.any(func(t): return t.contains("ยึดปราสาทได้")) and said.any(func(t): return t.contains("ส่งกลับฐาน")), "%s: the capture is told in the chat (%s)" % [label, said])
	Game.channel_chat.disconnect(tell)
	hud.queue_free()
	check(not m.hero_can_capture(), "%s: nothing to take while we hold it" % label)


## A war cut off by the phone throwing the page away comes back with the same guilds,
## clock and score, the broken gates and the castle's holder.
func _resume() -> void:
	Game.current_zone = &"guildwar"
	Game.guildwar_save_checkpoint(123456, 777.0, false, [7, 5], 3, 2)
	var ckpt := Game.guildwar_checkpoint()
	check(int(ckpt.seed) == 123456 and int(ckpt.time_left) == 777 and int(ckpt.us) == 7 and int(ckpt.them) == 5 and not ckpt.overtime, "resume: the checkpoint reads back")
	check(GuildWarData.DURATION == 1200.0 and Game.GW_CKPT_LIFETIME == 600, "a war lasts 20 minutes and can be rejoined for 10")
	check(Game.guildwar_rejoin_left() > 590, "resume: just cut off, nearly ten minutes to rejoin (%d s)" % Game.guildwar_rejoin_left())
	Game.profile.flags["gw_r_at"] = int(Time.get_unix_time_from_system()) - Game.GW_CKPT_LIFETIME + 60
	check(not Game.guildwar_checkpoint().is_empty() and Game.guildwar_rejoin_left() <= 60, "resume: nine minutes later it can still be rejoined")
	Game.profile.flags["gw_r_at"] = int(Time.get_unix_time_from_system()) - Game.GW_CKPT_LIFETIME - 5
	check(Game.guildwar_checkpoint().is_empty() and Game.guildwar_rejoin_left() == 0, "resume: after ten minutes the war is gone")
	Game.guildwar_save_checkpoint(123456, 777.0, false, [7, 5], 3, 2)
	var lineups: Array = []
	for round_no in 2:
		Game.guildwar_resuming = true
		var zone := Zone.new()
		zone.zone_id = &"guildwar"
		add_child(zone)
		var m: GuildWarMatch = zone.gw_match
		check(m != null and m.resumed and not Game.guildwar_resuming, "resume %d: the match knows it is a resume" % round_no)
		check(m.roll_seed == 123456 and int(m.time_left) == 777 and m.score == [7, 5] and m.hero_kills == 3 and m.hero_deaths == 2, "resume %d: clock and score are back" % round_no)
		check(m.state == "intro" and m._timer < GuildWarMatch.COUNTDOWN, "resume %d: a short countdown" % round_no)
		var names := []
		for f in m.all_fighters():
			names.append("%s|%s|%d" % [f.rival_name, String(f.member["class"]), f.grade])
		lineups.append(names)
		zone.queue_free()
		await _frames(3)
	check(lineups[0] == lineups[1], "resume: the same seed brings the same two guilds")
	# The castle as it was: tier 1's left gate down, tier 2's left gate half broken, the rivals holding it.
	Game.guildwar_save_checkpoint(123456, 777.0, false, [7, 5], 3, 2, 0, {"gates": [0, 1000, 500, 1000, 1000], "owner": GuildFighter.TEAM_ENEMY})
	Game.guildwar_resuming = true
	var back := Zone.new()
	back.zone_id = &"guildwar"
	add_child(back)
	var bm: GuildWarMatch = back.gw_match
	check(bm != null and bm.gates[0].is_dead() and not bm.gates[1].is_dead() and absi(bm.gates[2].hp - bm.gates[2].max_hp / 2) <= 2 and bm.gates[3].hp == bm.gates[3].max_hp and bm.gates[4].hp == bm.gates[4].max_hp, "resume: the gates come back as they were")
	check(bm != null and bm.castle_owner == GuildFighter.TEAM_ENEMY and bm.front_gate() == bm.gates[2], "resume: and so does the castle's holder")
	# A two-guild war keeps the holder in its own camp; only the league's war of 3-4 guilds
	# brings it back inside the castle (GuildWarMatch.holds_keep, guild_war_4way_test).
	check(bm != null and not bm.holds_keep() and bm.enemies.all(func(f): return f.spawn_point.distance_to(SiegeArena.camp(GuildFighter.TEAM_ENEMY)) < 20.0), "resume: a two-guild war's holder comes back to its own camp")
	back.queue_free()
	await _frames(3)
	Game.guildwar_save_checkpoint(123456, 777.0, false, [7, 5], 3, 2)
	# The desk (for a hero in a guild) offers the unfinished war next to a new one, on a day
	# when the other guild has members at Lv.100 to fight.
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + 20.0 * 86400.0 - WorldPlayers.now()
	Game.join_guild(WorldPlayers.ALPHA)
	var screen := GuildWarScreen.new()
	add_child(screen)
	await _frames(2)
	screen.open_lobby()
	await _frames(2)
	var texts: Array[String] = []
	_collect_buttons(screen, texts)
	check(texts.any(func(t: String): return t.begins_with("ต่อสงครามเดิม · 7 : 5 · เหลือ 12:57")), "resume: the lobby offers the unfinished war")
	check(texts.any(func(t: String): return t.begins_with("ซ้อมรบ")), "resume: and a fresh (practice) one")
	screen.close_screen()
	screen.queue_free()
	await _frames(2)
	# A new war starts clean.
	Game.guildwar_resuming = false
	var fresh := Zone.new()
	fresh.zone_id = &"guildwar"
	add_child(fresh)
	check(fresh.gw_match != null and not fresh.gw_match.resumed and fresh.gw_match.score == [0, 0] and fresh.gw_match.time_left == GuildWarData.DURATION, "resume: a new war starts from zero")
	check(Game.guildwar_checkpoint().is_empty(), "resume: starting a new war drops the old checkpoint")
	fresh.queue_free()
	WorldPresence.clock_offset = 0.0
	await _frames(3)


## The team-buff button (บัฟทีม): only in a guild war, clear of the other buttons on a
## phone, it makes the hero's war party cast its buffs (the hero gets the team buffs),
## rests 30 s with a countdown, and toasts the result. And the AI keeps its buffs up.
func _team_buff(m: GuildWarMatch, zone: Zone, hero: Hero, label: String) -> void:
	var toasts: Array[String] = []
	var listen := func(text: String, _k: StringName): toasts.append(text)
	Game.toast.connect(listen)
	var hud := HUD.new()
	add_child(hud)
	hud.set_process(false)
	hud._update_team_buff()
	check(not hud.team_buff_button.visible, "%s: no team-buff button outside a guild war" % label)
	hud.zone = zone
	hud.hero = hero
	hud._update_team_buff()
	var button := hud.team_buff_button
	check(button.visible and button.text == "บัฟทีม" and not button.disabled, "%s: the guild war shows the บัฟทีม button" % label)
	check(button.radius * 2.0 >= 56.0 and button.custom_minimum_size.x >= 56.0, "%s: the button is thumb-sized (%.0f px)" % [label, button.radius * 2.0])
	# On a phone (844x390 -> 1558x720 canvas), 16:9 and a 4:3 tablet it keeps clear of every
	# other button's touch circle and stays below the minimap.
	for canvas in [Vector2(1558, 720), Vector2(1280, 720), Vector2(1280, 960)]:
		var lay := HUD.action_layout(canvas)
		var me: Vector2 = lay.team_buff
		var others: Array = []
		for c in lay.skills:
			others.append([c, HUD.SKILL_RADIUS, "skill"])
		for c in lay.utility:
			others.append([c, 28.0, "utility"])
		others.append([lay.raven, 28.0, "raven"])
		others.append([lay.raven_mode, 28.0, "raven mode"])
		others.append([lay.attack, HUD.ATTACK_RADIUS, "attack"])
		var clear := true
		for o in others:
			if me.distance_to(o[0]) < (HUD.TEAM_BUFF_RADIUS + float(o[1])) * 1.1:
				clear = false
				printerr("  overlaps ", o[2], " at ", canvas)
		check(clear, "%s: บัฟทีม keeps clear of the skills, potions, auto, target, raven and attack (%s)" % [label, canvas])
		check(canvas.y + me.y - HUD.TEAM_BUFF_RADIUS > 242.0 + 20.0 and canvas.x + me.x + HUD.TEAM_BUFF_RADIUS < canvas.x - 10.0, "%s: and below the minimap (%s)" % [label, canvas])
		check(canvas.x + me.x - HUD.TEAM_BUFF_RADIUS > canvas.x * 0.32 + 200.0, "%s: far from the joystick and the ride chip on the left (%s)" % [label, canvas])
	# The party gathers by the hero, ready to cast.
	var members := m.hero_party_members()
	check(members.size() >= 1, "%s: the hero has war mates in its party (%d)" % [label, members.size()])
	var keep := {}
	var k := 0
	hero._buffs.clear()
	hero.refresh_stats()
	for f in members:
		keep[f] = f.global_position
		f.global_position = hero.global_position + Vector3(2.0 + k, 0.0, 1.5)
		f.cooldowns.clear()
		f.mp = float(f.rstats.max_mp)
		f._buff_art.clear(f)
		k += 1
	var mp_before: float = members[0].mp if not members.is_empty() else 0.0
	hud.press_team_buff()
	await get_tree().create_timer(1.6).timeout
	var buffed := 0
	for f in members:
		if not f._buff_art.buffs.is_empty():
			buffed += 1
	check(buffed == members.size(), "%s: every party member has its buffs on after บัฟทีม (%d/%d)" % [label, buffed, members.size()])
	var shared := hero._buffs.filter(func(b): return bool(b.get("ally", false)))
	# Only a priest's, a bard's or the defender's เบ่งเลือด reach the party (ClassData.PARTY_BUFF_CLASSES).
	var sharer := members.any(func(f): return f.class_data.skills.any(func(sk): return ClassData.is_party_buff_skill(StringName(f.member["class"]), sk)))
	check(shared.is_empty() != sharer, "%s: the party's team buffs reach the hero only from a party buffer (%d, buffer in party %s)" % [label, shared.size(), sharer])
	check(not members.is_empty() and members[0].mp < mp_before and not members[0].cooldowns.is_empty(), "%s: the casts paid MP and started cooldowns" % label)
	check(toasts.has("ทีมบัฟแล้ว %d คน" % members.size()), "%s: a toast tells who buffed (%s)" % [label, toasts])
	# The rest: greyed with a countdown, a second press does nothing.
	hud._update_team_buff()
	check(m.team_buff_left > 25.0 and button.disabled and button.text.is_valid_int(), "%s: the button rests greyed with a countdown (%s)" % [label, button.text])
	var mp_after: float = members[0].mp
	for f in members:
		f.cooldowns.clear()
	hud._team_buff_tap = -1000000
	toasts.clear()
	hud.press_team_buff()
	check(m.team_buff() == -1 and is_equal_approx(members[0].mp, mp_after), "%s: a second press while it rests casts nothing" % label)
	check(toasts.size() == 1 and toasts[0].contains("พร้อมในอีก"), "%s: and says when it is ready (%s)" % [label, toasts])
	# Ready again with nobody able to cast: it says so and does not rest.
	m.team_buff_left = 0.0
	for f in members:
		f.mp = 0.0
	hud._team_buff_tap = -1000000
	toasts.clear()
	hud.press_team_buff()
	check(toasts.has("ยังไม่มีใครบัฟได้") and is_equal_approx(m.team_buff_left, 0.0), "%s: nobody able to buff is told, and the button stays ready (%s)" % [label, toasts])
	# A war mate's rally takes the hero along (MU style) when the hero is far off.
	if not members.is_empty():
		var mate: GuildFighter = members[0]
		var was := hero.global_position
		var ahead := (SiegeArena.ALTAR - mate.spawn_point) * Vector3(1, 0, 1)
		mate.global_position = mate.spawn_point + ahead.normalized() * 40.0 + Vector3(0, 0.3, 0)
		hero.global_position = mate.spawn_point + Vector3(0, 0.3, 0)
		check(mate.rally_needed(), "%s: a war mate away from base wants a rally with the hero far off behind it" % label)
		mate._recall_party()
		check(hero.global_position.distance_to(mate.global_position) < 4.0, "%s: the rally pulls the hero to the Dark Lord (%.1f m)" % [label, hero.global_position.distance_to(mate.global_position)])
		# The hero nearer the castle's altar than the Dark Lord (or on it): never pulled back.
		hero.global_position = SiegeArena.ALTAR + Vector3(0, 0.3, 0)
		check(not mate.rally_needed(), "%s: with the hero on the altar the Dark Lord behind it does not rally" % label)
		mate._recall_party()
		check(SiegeArena.on_altar(hero.global_position), "%s: a Summon from behind leaves the hero on the altar" % label)
		hero.global_position = was
		mate.global_position = keep.get(mate, mate.global_position)
	# The rally button (รวมพล) is for a Dark Lord of the hero's war party.
	var lords := hud.rally_lords()
	for f in lords:
		check(f is GuildFighter and (f as GuildFighter).in_hero_party(), "%s: รวมพล counts only the hero's war party" % label)
	# The AI keeps its buffs up by itself, on both sides alike: a missing buff with the other
	# guild within 25 m goes before any attack; not while it runs, not from far off, and a
	# party mate's other buff does not hold it back.
	var sides := 0
	for side in [m.allies, m.enemies]:
		var f: GuildFighter = null
		var skill := {}
		for cand in side:
			for sk in cand.class_data.skills:
				if String(sk.shape) == "self" and sk.get("fx", {}).get("buff") is Dictionary and not sk.fx.has("heal") and not BuffBook.is_song_skill(sk) \
						and not LunarPhase.is_flip(sk) and not SacredSanctuary.is_skill(sk) and cand._knows(sk):  # (those two have rules of their own)
					f = cand
					skill = sk
					break
			if f != null:
				break
		if f == null:
			continue
		sides += 1
		var who := "ally" if f.team == GuildFighter.TEAM_ALLY else "rival"
		f._buff_art.clear(f)
		f._buff_until = 0.0
		f.receive_party_buff({"atk": 0.1, "secs": 20.0}, Color.WHITE, "x", "someone_elses_buff")
		var best_attack := 0.0
		for sk in f.class_data.skills:
			if not (String(sk.shape) == "self"):
				best_attack = maxf(best_attack, f._score(sk, String(sk.shape), 2.0, 1.0))
		var up := f._score(skill, "self", 20.0, 1.0)
		check(up > best_attack, "%s %s: a missing buff (%s) outranks every attack with enemies near (%.1f > %.1f)" % [label, who, skill.name, up, best_attack])
		check(is_zero_approx(f._score(skill, "self", 30.0, 1.0)), "%s %s: no buff with nobody within 25 m" % [label, who])
		f._resolve(skill, f, f.global_position)
		check(is_zero_approx(f._score(skill, "self", 20.0, 1.0)), "%s %s: no recast while the buff runs" % [label, who])
		f._buff_art.clear(f)
		f._buff_until = 0.0
		f._atk_boost = 1.0
		f._def_boost = 1.0
		f._sync_def()
	check(sides == 2, "%s: the buff upkeep was checked on both sides (%d)" % [label, sides])
	for f in members:
		f.global_position = keep[f]
		f.mp = float(f.rstats.max_mp)
		f.cooldowns.clear()
	hero._buffs.clear()
	hero.refresh_stats()
	Game.toast.disconnect(listen)
	hud.queue_free()
	await _frames(2)


func _collect_buttons(node: Node, out: Array[String]) -> void:
	if node is Button:
		out.append((node as Button).text)
	for child in node.get_children():
		_collect_buttons(child, out)
