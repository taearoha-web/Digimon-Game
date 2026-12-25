extends Node
## A world player in the hero's party levels by the party's shared EXP only: its own
## schedule stops counting while it is in the party (it used to keep both, so a Lv.12
## friend reached Lv.22 while the hero went from 13 to 20), and carries on from where the
## party left it once it leaves.

var checks := 0
var failures := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	WorldPlayers.clear_bonus()
	WorldPresence.enabled = true
	var t0 := float(WorldPlayers.START_UNIX) + 2.4 * 86400.0
	WorldPresence.clock_offset = t0 - WorldPlayers.now()
	Game.new_profile(&"warrior", "ปาร์ตี้QA", FaceKit.default_look())
	# Someone online now who keeps playing over the next three hours.
	var who := -1
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t0)
		# (One in a world party of its own may politely say no: WorldParties.refuses. And one
		# whose next forge trip is not about to come due: the party EXP past a trip's start is
		# held for it, WorldPlayers.add_exp and ai_forge_errand_test, and this one gets the
		# 40 x 20000 EXP below all at once. Which player that is moved with the pace: the
		# candies and Santa boxes from the 5 Dec reopening's first minute double it.)
		var w := WorldPlayers.work_at(i, t0)
		var room := WorldGear.forge_hold(i, w) - w
		# (And one with stars left to earn: by its third day the New Year festival's x3 has
		# taken some to ★500.)
		if bool(s.online) and int(s.stars) < Game.PARAGON_MAX - 50 and WorldPlayers.played_minutes(i, t0 + 3.0 * 3600.0) > WorldPlayers.played_minutes(i, t0) + 30.0 and not WorldParties.refuses(i, t0) \
				and room >= 40.0 * 20000.0 / WorldPlayers.rate(int(s.level), int(s.stars)):
			who = i
			break
	check(who >= 0, "a player who keeps playing is online")
	if who < 0:
		_finish()
		return
	var level0 := int(WorldPlayers.state(who, t0).level)
	Game.profile.level = level0
	check(Game.party_invite(who) == "", "the player joins")
	var own0 := WorldPlayers.own_minutes(who, t0)
	# Three hours in the party with no kills: no progress from its own schedule.
	var t1 := t0 + 3.0 * 3600.0
	WorldPresence.clock_offset = t1 - WorldPlayers.now()
	check(is_equal_approx(WorldPlayers.own_minutes(who, t1), own0), "its own play stops counting in the party (%.1f -> %.1f min)" % [own0, WorldPlayers.own_minutes(who, t1)])
	check(int(WorldPlayers.state(who, t1).level) == level0, "its level stays where the party found it (Lv.%d -> Lv.%d)" % [level0, int(WorldPlayers.state(who, t1).level)])
	# The party's kills: its share of the EXP levels it (past Lv.100 it earns stars; the
	# Halloween potions can carry a player there before the test starts).
	var before := WorldPlayers.state(who, t1)
	var point0 := int(before.level) + int(before.stars)
	var lvl := int(before.level)
	# (Some 1.6 stars' worth where a star takes more than the 40 x 20000.)
	var each := maxf(20000.0, float(HeroStats.star_need(int(before.stars))) / 25.0 if lvl >= Game.MAX_LEVEL else 0.0)
	for k in 40:
		var now_s := WorldPlayers.state(who, t1)
		WorldPlayers.add_exp(who, each, int(now_s.level), int(now_s.stars))
		lvl = int(WorldPlayers.state(who, t1).level)
	var after := WorldPlayers.state(who, t1)
	check(int(after.level) + int(after.stars) > point0, "the party's shared EXP levels it (Lv.%d+★%d -> Lv.%d+★%d)" % [int(before.level), int(before.stars), int(after.level), int(after.stars)])
	# It leaves: the party time is skipped and its schedule carries on from there.
	Game.party_kick(who)
	check(not WorldPlayers.paused.has(String(WorldPlayers.entry(who).name)), "leaving resumes its schedule")
	check(int(WorldPlayers.state(who, t1).level) == lvl, "it keeps the level the party gave it (Lv.%d)" % int(WorldPlayers.state(who, t1).level))
	var t2 := t1 + 3600.0
	var gained := WorldPlayers.own_minutes(who, t2) - WorldPlayers.own_minutes(who, t1)
	var played := WorldPlayers.played_minutes(who, t2) - WorldPlayers.played_minutes(who, t1)
	check(gained >= 0.0 and is_equal_approx(gained, played), "after the party only the minutes it plays count (%.1f of %.1f)" % [gained, played])
	# Letting the whole party go resumes everyone.
	WorldPresence.clock_offset = t2 - WorldPlayers.now()
	Game.party_invite(who, true)
	Game.dismiss_party()
	check(WorldPlayers.paused.is_empty(), "dismissing the party resumes every schedule")
	# A kill a party member makes on its own, however far from the hero, is the party's
	# (all its EXP shared); only an outsider's damage takes a share away.
	var mob := Mob.new()
	var member := Node.new()
	mob._credit(member, 500)
	check(is_equal_approx(mob.party_share(), 1.0), "a party member's lone kill is all the party's")
	var outsider := Node.new()
	outsider.add_to_group("world_players")
	mob._credit(outsider, 500)
	check(is_equal_approx(mob.party_share(), 0.5), "an outsider's damage takes its share")
	check(Companion.ROAM_REACH >= 60.0, "บุกลุย members hunt across the field (%.0f m)" % Companion.ROAM_REACH)
	mob.free()
	member.free()
	outsider.free()
	_finish()


func _finish() -> void:
	print("PARTY EXP: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)
