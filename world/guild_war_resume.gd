class_name GuildWarResume
extends RefCounted
## What a cut-off guild war needs to go on exactly as it stood, beside the numbers of
## Game.guildwar_save_checkpoint: who fights in which party (by name, so the same people
## come back together whatever order the line-up is rolled in), where everybody stood, their
## falls, each guild's captures and the hero's party picks. Kept in profile.gw_war with the
## checkpoint and cleared with it; anything malformed is simply not used (clean).
##
## {hero: [x, z] ([] fallen), picks: [names], caps: [captures a team],
##  sides: [team: [party: [[name, save slot of the player's own character or 0, kills,
##  deaths, x, z] (no x, z: fallen), ...]]]}; the hero is always the first of our first party
## and is not listed. Places are whole decimetres.

const KEY := "gw_war"
## The hero's place in a party member's war (a mirror keeps no checkpoint: the war itself
## goes on in the host's game): {at: the round, room, owner, x, z, t}.
const SPOT_KEY := "gw_spot"
## The last party picked on the party screen (names), offered again after a reload.
const PICKS_KEY := "gw_picks"
const NAME_MAX := 40
const MAX_TEAMS := 4
const MAX_SIDE := 60


# --- Writing ---------------------------------------------------------------------------

static func pack(war: GuildWarMatch) -> Dictionary:
	var lines: Array = []
	for t in war.team_count():
		var base := 0 if t == GuildFighter.TEAM_ALLY else GuildWarMatch.ENEMY_PARTY_BASE * t
		var parties: Array = []
		for p in (war.party_plan[t] as Array).size() if t < war.party_plan.size() else 0:
			parties.append([])
		for f in war.side(t):
			if not is_instance_valid(f):
				continue
			var p := f.party - base
			if p < 0 or p >= MAX_SIDE:
				continue
			while parties.size() <= p:
				parties.append([])
			var row: Array = [String(f.member.get("name", "")).left(NAME_MAX), f.alt_slot, f.kills, f.deaths]
			if not f.is_dead():
				row.append_array(_spot(f.global_position))
			(parties[p] as Array).append(row)
		lines.append(parties)
	var hero_at: Array = []
	if is_instance_valid(war.hero) and not war.hero.is_dead():
		hero_at = _spot(war.hero.global_position)
	return {"hero": hero_at, "picks": Array(war.rolled_picks), "caps": Array(war.captures), "sides": lines}


static func _spot(p: Vector3) -> Array:
	return [int(round(p.x * 10.0)), int(round(p.z * 10.0))]


static func place(x: float, z: float) -> Vector3:
	var p := Vector3(x / 10.0, 0.0, z / 10.0)
	if SiegeArena.in_moat(p):
		p = SiegeArena.out_of_moat(p)
	return SiegeArena.on_floor(p, 0.3)


# --- Reading ---------------------------------------------------------------------------

static func _number(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and absf(float(v)) < 1e7


## The saved line-up with every value checked, {} when there is none that can be used.
static func clean(v: Variant) -> Dictionary:
	if not v is Dictionary:
		return {}
	var d: Dictionary = v
	if not d.get("sides") is Array or (d.sides as Array).size() < 2 or (d.sides as Array).size() > MAX_TEAMS:
		return {}
	var lines: Array = []
	for team in d.sides:
		if not team is Array or (team as Array).size() > MAX_SIDE:
			return {}
		var parties: Array = []
		var n := 0
		for party in team:
			if not party is Array:
				return {}
			var rows: Array = []
			for row in party:
				if not row is Array or not (row as Array).size() in [4, 6] or not row[0] is String:
					return {}
				var out: Array = [String(row[0]).left(NAME_MAX)]
				for k in range(1, (row as Array).size()):
					if not _number(row[k]):
						return {}
					out.append(int(row[k]))
				rows.append(out)
				n += 1
			parties.append(rows)
		if n > MAX_SIDE:
			return {}
		lines.append(parties)
	var hero_at: Array = []
	if d.get("hero") is Array and (d.hero as Array).size() == 2 and _number(d.hero[0]) and _number(d.hero[1]):
		hero_at = [int(d.hero[0]), int(d.hero[1])]
	var caps: Array = []
	if d.get("caps") is Array:
		for c in d.caps:
			caps.append(clampi(int(c), 0, 9999) if _number(c) else 0)
	return {"hero": hero_at, "picks": names(d.get("picks")), "caps": caps, "sides": lines}


## At most a party's worth of names from saved data.
static func names(v: Variant) -> Array:
	var out: Array = []
	if v is Array:
		for name in v:
			if name is String and name != "" and not out.has(name) and out.size() < GuildWarMatch.PARTY_SIZE - 1:
				out.append(String(name).left(NAME_MAX))
	return out


static func _key(name: String, alt: int) -> String:
	return "%s|%d" % [name.left(NAME_MAX), alt]


## The saved parties as roster indices (GuildWarMatch.party_plan's shape) over the line-ups
## of this war: everybody beside the people it stood beside. Someone who is no longer in
## the line-up leaves a gap; a newcomer takes the emptiest party (not the one the player
## picked, while there is another). [] when the save is of another war.
static func plan(line: Dictionary, lineups: Array, chosen: bool) -> Array:
	var saved: Array = line.get("sides", [])
	if saved.size() != lineups.size():
		return []
	var out: Array = []
	for t in lineups.size():
		var lineup: Array = lineups[t]
		var free := {}
		for i in lineup.size():
			var k := _key(String((lineup[i].member as Dictionary).get("name", "")), int(lineup[i].get("alt", 0)))
			if not free.has(k):
				free[k] = []
			(free[k] as Array).append(i)
		var parties: Array = []
		var known := 0
		for p in (saved[t] as Array).size():
			var members: Array = [-1] if t == GuildFighter.TEAM_ALLY and p == 0 else []
			for row in saved[t][p]:
				var at: Array = free.get(_key(row[0], row[1]), [])
				if not at.is_empty() and members.size() < GuildWarMatch.PARTY_SIZE:
					members.append(at.pop_front())
					known += 1
			if not members.is_empty():
				parties.append(members)
		if known == 0 and not lineup.is_empty():
			return []
		if t == GuildFighter.TEAM_ALLY and parties.is_empty():
			parties.append([-1])
		var rest: Array = []
		for k in free:
			rest.append_array(free[k])
		rest.sort()
		for i in rest:
			var best := -1
			for p in parties.size():
				if t == GuildFighter.TEAM_ALLY and p == 0 and chosen:
					continue
				if (parties[p] as Array).size() < GuildWarMatch.PARTY_SIZE and (best < 0 or (parties[p] as Array).size() < (parties[best] as Array).size()):
					best = p
			if best < 0:
				parties.append([])
				best = parties.size() - 1
			(parties[best] as Array).append(i)
		out.append(parties)
	return out


## Everybody back where they stood (the fallen where they would come back), with their falls.
static func stand(war: GuildWarMatch, line: Dictionary) -> void:
	var saved: Array = line.get("sides", [])
	if saved.size() != war.team_count():
		return
	for t in war.team_count():
		var rows := {}
		for party in saved[t]:
			for row in party:
				var k := _key(row[0], row[1])
				if not rows.has(k):
					rows[k] = []
				(rows[k] as Array).append(row)
		var list := war.side(t)
		for i in list.size():
			var f := list[i]
			var mine: Array = rows.get(_key(String(f.member.get("name", "")), f.alt_slot), [])
			var row: Array = mine.pop_front() if not mine.is_empty() else []
			if row.size() >= 4:
				f.kills = maxi(0, row[2])
				f.deaths = maxi(0, row[3])
			f.position = place(row[4], row[5]) if row.size() == 6 else GuildWarMatch.spawn_slot(t, i, list.size(), war.keeps_inside(t))
	if is_instance_valid(war.hero):
		var at: Array = line.get("hero", [])
		war.hero.velocity = Vector3.ZERO
		war.hero.global_position = place(at[0], at[1]) if at.size() == 2 else war.hero_camp_now()
	var caps: Array = line.get("caps", [])
	for t in mini(caps.size(), war.captures.size()):
		war.captures[t] = maxi(war.captures[t], int(caps[t]))


# --- A party member's war (a mirror) ---------------------------------------------------

static func keep_spot(war: GuildWarMatch) -> void:
	if not Game.has_profile or war.league_room == &"" or not is_instance_valid(war.hero):
		return
	if war.hero.is_dead():
		Game.profile.erase(SPOT_KEY)
	else:
		var at := _spot(war.hero.global_position)
		Game.profile[SPOT_KEY] = {"room": String(war.league_room), "owner": war.castle_owner, "x": at[0], "z": at[1], "t": int(Time.get_unix_time_from_system())}
	Game.mark_dirty()


## The hero's place in the room it dropped out of ({owner, at: Vector3}), {} when it was
## not there a moment ago (Game.GW_CKPT_LIFETIME). Taken once.
static func take_spot(room: StringName) -> Dictionary:
	var v: Variant = Game.profile.get(SPOT_KEY) if Game.has_profile else null
	if v == null:
		return {}
	Game.profile.erase(SPOT_KEY)
	if not v is Dictionary or not v.get("room") is String or String(v.room) != String(room):
		return {}
	for key in ["owner", "x", "z"]:
		if not _number(v.get(key)):
			return {}
	if not (v.get("t") is int or v.get("t") is float) or absf(Time.get_unix_time_from_system() - float(v.t)) > float(Game.GW_CKPT_LIFETIME):
		return {}
	return {"owner": int(v.owner), "at": place(float(v.x), float(v.z))}
