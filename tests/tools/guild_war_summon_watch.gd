extends Node
## A whole guild war (the league's four guilds of `per_side`, the hero on auto in ours),
## watching every AI Dark Lord's Summon: who was moved, from how far off the castle's altar
## to how far, and whether anyone was taken farther from it or off it ("AWAY").
##   godot --headless --audio-driver Dummy --fixed-fps 60 --path . res://tests/tools/guild_war_summon_watch.tscn -- [per_side] [time_scale] [seed]
const JUMP := 6.0

var _last := {}
var _was_dead := {}
var _cd := {}
var _casts: Array = []
var _recent := {}


func _ready() -> void:
	Game.set_process(false)
	GameSettings.load_settings()
	InputSetup.ensure_defaults()
	var args := OS.get_cmdline_user_args()
	var per_side := int(args[0]) if args.size() > 0 else 30
	Engine.time_scale = float(args[1]) if args.size() > 1 else 3.0
	var seed := int(args[2]) if args.size() > 2 else 2024
	Game.new_profile(&"warrior", "SummonQA")
	Game.profile.level = 100
	Game.profile.adv = 4
	Game.profile["paragon"] = {"level": 300, "exp": 0, "points": 0, "spent": 0, "alloc": Game.party_star_alloc(300)}
	var gear_rng := RandomNumberGenerator.new()
	gear_rng.seed = 11
	for slot in ItemData.SLOTS:
		Game.profile.equip[slot] = StarProgression.item(&"warrior", 150, slot, gear_rng)
	Game.profile.hp = Game.stats_now().max_hp
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var info := GuildWarSpectate.demo_war(rng, per_side)
	Game.current_zone = &"guildwar"
	var ours: Array = info.sides[0].lineup
	ours.resize(per_side - 1)
	GuildWarMatch.next_roster = info
	var zone := Zone.new()
	zone.zone_id = &"guildwar"
	zone.layout_seed = 77
	add_child(zone)
	var m: GuildWarMatch = zone.gw_match
	zone.hero.set_auto(true)
	var lords := 0
	for f in m.all_fighters():
		lords += 1 if f.fighter_class() == &"darklord" else 0
	print("WATCH guilds=%d fighters=%d darklords=%d time_scale=%.1f" % [m.team_count(), m.all_fighters().size(), lords, Engine.time_scale])
	var frame := 0
	var war_t := 0.0
	while m.state != "done" and m.state != "ending":
		await get_tree().physics_frame
		frame += 1
		if m.state == "fight":
			war_t += get_physics_process_delta_time()
		_step(m, zone.hero, war_t)
		if frame % 3600 == 0:
			print("… %.0f s of war, castle %d, score %s, casts %d" % [war_t, m.castle_owner, m.score, _casts.size()])
	_report(m)
	get_tree().quit(0)


func _altar(p: Vector3) -> float:
	return Vector2(p.x - SiegeArena.ALTAR.x, p.z - SiegeArena.ALTAR.z).length()


func _step(m: GuildWarMatch, hero: Node3D, t: float) -> void:
	# Summon casts: a Dark Lord's Summon cooldown starting.
	for f in m.all_fighters():
		if f.fighter_class() != &"darklord":
			continue
		var skill := f.summon_skill()
		if skill.is_empty():
			continue
		var cd := float(f.cooldowns.get(skill.id, 0.0))
		if cd > float(_cd.get(f, 0.0)) + 1.0:
			var c := {"t": t, "caster": f.rival_name, "team": f.team, "owner": m.castle_owner, "caster_altar": _altar(f.global_position), "order": f._summon_to_hero, "moved": []}
			_casts.append(c)
			_recent[f.team] = c
		_cd[f] = cd
	# Who jumped (alive both frames: not a fall and a comeback at the camp).
	var bodies: Array = m.all_fighters()
	bodies.append(hero)
	for b in bodies:
		if not is_instance_valid(b):
			continue
		var dead: bool = b.is_dead()
		var p: Vector3 = b.global_position
		if _last.has(b) and not dead and not bool(_was_dead.get(b, true)):
			var before: Vector3 = _last[b]
			if Vector2(p.x - before.x, p.z - before.z).length() > JUMP:
				var team: int = 0 if b == hero else int(b.team)
				var c: Variant = _recent.get(team)
				if c != null and t - float(c.t) < 3.0:
					(c.moved as Array).append({"who": "ฮีโร่ (คุณ)" if b == hero else String(b.rival_name), "from": _altar(before), "to": _altar(p), "on_altar": SiegeArena.on_altar(before), "in_hall": SiegeArena.hall_rect().has_point(Vector2(before.x, before.z))})
		_last[b] = p
		_was_dead[b] = dead


func _report(m: GuildWarMatch) -> void:
	var away := 0
	var nearer := 0
	var none := 0
	var hero_pulled := 0
	for c in _casts:
		var line := "[%5.0f s] %s (กิลด์ %d, ครองปราสาท: %d) ห่างแท่น %.0f m%s ดึง %d คน" % [c.t, c.caster, c.team, c.owner, c.caster_altar, " (ปุ่มรวมพล)" if c.order else "", (c.moved as Array).size()]
		if (c.moved as Array).is_empty():
			none += 1
		for mv in c.moved:
			var bad: bool = float(mv.to) > float(mv.from) + 1.0 or bool(mv.on_altar)
			away += 1 if bad else 0
			nearer += 0 if bad else 1
			hero_pulled += 1 if String(mv.who).begins_with("ฮีโร่") else 0
			line += "\n      %s %s: %.0f → %.0f m%s%s" % ["AWAY" if bad else "ok", mv.who, mv.from, mv.to, " (บนแท่น)" if mv.on_altar else "", " (ในห้องบัลลังก์)" if mv.in_hall else ""]
		print(line)
	print("SUMMARY casts=%d pulled_nearer=%d pulled_away=%d casts_moving_nobody=%d hero_pulled=%d castle=%d score=%s" % [_casts.size(), nearer, away, none, hero_pulled, m.castle_owner, m.score])
