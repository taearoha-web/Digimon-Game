class_name Minimap
extends Control
## Round radar in the corner: the hero in the middle, monsters (red), the boss
## (big gold), the golden monster (gold), the rare dragon (a jade diamond, on the rim when far), the map's event (its own badge), your companion (cyan), portals (blue) and villagers (yellow);
## in the village each district's outline in its own colour, and a tap on it opens the town
## map (HUD.town_map_requested).
## The map turns with the camera so "up" is where you are looking.

const RADIUS := 66.0
const WORLD_RADIUS := 34.0
## In เขาวงกตหนึ่งในใต้หล้า the map reaches farther (the walls round the hero are drawn).
const MAZE_RADIUS := 46.0
const MAZE_WALL := Color(0.92, 0.88, 0.78, 0.85)
const MAZE_SHRINE := Color("8ff7ff")
var world_radius := WORLD_RADIUS

var zone: Zone
var _timer := 0.0
## What the last draw put down, [position in this control, radius] each (tests check
## that every marker stays inside the round map).
var drawn: Array = []


func _init() -> void:
	custom_minimum_size = Vector2(RADIUS * 2.0 + 8.0, RADIUS * 2.0 + 8.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0 and visible:
		_timer = 0.12
		queue_redraw()


func _to_map(world: Vector3, origin: Vector3, yaw: float) -> Vector2:
	var rel := world - origin
	var basis := Basis(Vector3.UP, yaw)
	var right := basis * Vector3.RIGHT
	var forward := basis * Vector3(0, 0, -1)
	return Vector2(rel.dot(right), -rel.dot(forward)) * (RADIUS / world_radius)


func _draw() -> void:
	var c := size * 0.5
	draw_circle(c, RADIUS + 3.0, Color(0.02, 0.04, 0.12, 0.35))
	draw_circle(c, RADIUS, Color(0.06, 0.1, 0.22, 0.55))
	draw_arc(c, RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.7), 2.5, true)
	drawn.clear()
	if zone == null or not is_instance_valid(zone) or zone.hero == null:
		return
	var origin := zone.hero.global_position
	var yaw := zone.camera_rig.yaw if zone.camera_rig else 0.0
	world_radius = MAZE_RADIUS if zone.maze_match != null else WORLD_RADIUS
	if zone.maze_match != null:
		_maze(c, origin, yaw)
	for camp in zone._camps:
		var p := _to_map(Vector3(camp.pos.x, 0, camp.pos.y), origin, yaw)
		_ring(c, p, float(camp.radius) * RADIUS / WORLD_RADIUS, Color(0.5, 1.0, 0.6, 0.35))
	if zone.is_town:
		for district in TownPlan.DISTRICTS:
			_district(c, district, origin, yaw)
	for portal in zone.portals:
		_dot(c, _to_map(portal.pos, origin, yaw), Color("5ad0ff"), 5.0, true)
	var pet_quest := zone.is_town and PetData.quest_open(Game.profile)
	var sent_to: Array[Vector2] = []
	for npc in zone.npcs:
		# The pet keeper while the starter quest is open: a big orange diamond (kept on the rim
		# when far, so it shows the way).
		if pet_quest and npc.role == "pet":
			_dot(c, _to_map(npc.global_position, origin, yaw), Color("ff9a3a"), 6.0, true)
		elif npc.role == Tutorial.target or (npc.role == "elder" and npc.marker != null and npc.marker.visible):
			# Where a new hero is sent next, and the elder with a quest to give or to pay: drawn
			# last (_sent_to), over every other dot.
			sent_to.append(_to_map(npc.global_position, origin, yaw))
		else:
			_dot(c, _to_map(npc.global_position, origin, yaw), Color("ffd84a"), 3.5)
	for node in zone.get_tree().get_nodes_in_group("mobs"):
		var mob := node as Mob
		if mob and not mob.is_dead():
			var mark := mob_marker(mob)
			if zone.maze_match != null and (mob is GuildFighter or mob is PvpProxy):
				# The maze: every player is a foe (red), one out of reach now in cyan.
				_dot(c, _to_map(mob.global_position, origin, yaw), MAZE_SHRINE if zone.maze_match.shields(mob) else Color("ff6a5a"), 3.6)
				continue
			if mob.has_meta(RareDragon.META):
				# The rare dragon: a white-rimmed jade diamond, always on the map.
				_dot(c, _to_map(mob.global_position, origin, yaw), Color.WHITE, float(mark[1]) + 2.0, true)
				_dot(c, _to_map(mob.global_position, origin, yaw), mark[0], mark[1], true)
				continue
			if mob.has_meta(FoxShrineData.META):
				continue
			_dot(c, _to_map(mob.global_position, origin, yaw), mark[0], mark[1])
	if FoxRaid.of(zone) != null:
		_fox(c, _to_map(FoxShrineArt.BOSS_POS, origin, yaw), FoxRaid.of(zone))
	var events := FieldEvents.of(zone)
	var event := events.mark() if events != null else {}
	if not event.is_empty():
		_event(c, _to_map(event.pos, origin, yaw), String(event.kind))
	for buddy in zone.companions:
		if is_instance_valid(buddy):
			_dot(c, _to_map(buddy.global_position, origin, yaw), Color("5af0ff") if not buddy.is_dead() else Color("667788"), 4.0)
	for node in zone.get_tree().get_nodes_in_group("world_players"):
		var other := node as FieldPlayer
		if other and other.visible and not other.is_dead():
			_dot(c, _to_map(other.global_position, origin, yaw), WorldPlayers.GUILD_COLORS.get(WorldPlayers.guild_at(other.world_index, int(other.member.level)), Color.WHITE), 3.5)
	# The castle siege: the altar (in its holder's colour) is always on the map, on the rim when far.
	if zone.gw_match != null:
		_dot(c, _to_map(SiegeArena.ALTAR, origin, yaw), zone.gw_match._owner_color(), 7.0, true)
		# Every other guild's leader in its crown's colour, on the rim when far: the ones to hunt down.
		for t in range(1, zone.gw_match.team_count()):
			var lead: GuildFighter = zone.gw_match.ai_leader(t)
			if lead != null and is_instance_valid(lead) and not lead.is_dead():
				_dot(c, _to_map(lead.global_position, origin, yaw), LeaderMark.guild_color(t), 6.5, true)
		# Ours when the player picked a member to lead it: the one to keep alive.
		var ours: GuildFighter = zone.gw_match.ally_leader
		if ours != null and is_instance_valid(ours) and not ours.is_dead():
			_dot(c, _to_map(ours.global_position, origin, yaw), LeaderMark.guild_color(GuildFighter.TEAM_ALLY), 6.0, true)
	for p in sent_to:
		_sent_to(c, p)
	# The hero: an arrow showing where they face relative to the camera.
	var facing := zone.hero._facing - yaw
	var dir := Vector2(sin(facing), -cos(facing))
	var side := Vector2(-dir.y, dir.x)
	draw_colored_polygon(PackedVector2Array([c + dir * 8.0, c - dir * 5.0 + side * 5.0, c - dir * 5.0 - side * 5.0]), Color("ffffff"))
	if zone.day_night != null:
		_draw_clock(c)
	if zone.is_town:
		_draw_map_tag(c)


## "แผนที่เมือง" on a small gold-rimmed pill over the map: it opens at a tap.
func _draw_map_tag(c: Vector2) -> void:
	var font := get_theme_default_font()
	if font == null:
		return
	var text := "แผนที่เมือง"
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	var pill := Rect2(c.x - width * 0.5 - 8.0, c.y - RADIUS - 4.0, width + 16.0, 19.0)
	draw_rect(pill, Color(0.03, 0.05, 0.14, 0.82))
	draw_rect(pill, Color("f5d692"), false, 1.5)
	draw_string(font, pill.position + Vector2(8.0, 14.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("ffe9a8"))


## The villager to visit next: a big gold diamond with a white rim, as bright on the rim of
## the map (far away, when it shows the way) as inside it.
func _sent_to(c: Vector2, p: Vector2) -> void:
	var at := c + p.limit_length(RADIUS - 12.0)
	drawn.append([at, 11.0])
	for ring in [[11.0, Color(0.05, 0.08, 0.2, 0.9)], [9.5, Color.WHITE], [7.0, Color("ffb800")]]:
		var r := float(ring[0])
		draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0)]), ring[1])


## The nine-tailed fox (a fiery ring as wide as its body) or the stone it sleeps in (a pale
## diamond), on the rim when far.
func _fox(c: Vector2, p: Vector2, raid: FoxRaid) -> void:
	if not raid.alive():
		_dot(c, p, FoxShrineData.FIRE, 5.5, true)
		return
	_dot(c, p, Color.WHITE, 9.5, true)
	_dot(c, p, FoxShrineData.COLOR, 7.5, true)
	for s in raid.living_spirits():
		_dot(c, _to_map(s.global_position, zone.hero.global_position, zone.camera_rig.yaw if zone.camera_rig else 0.0), FoxShrineData.FIRE, 3.5)


## The map's event (FieldEvents) on a dark round badge rimmed in its colour: a chest, two
## crossed swords (the horde) or a crown (the leader); on the rim when far.
func _event(c: Vector2, p: Vector2, kind: String) -> void:
	var at := c + p.limit_length(RADIUS - 12.0)
	var color: Color = FieldEvents.COLORS[kind]
	drawn.append([at, 11.0])
	draw_circle(at, 11.0, Color(0.05, 0.06, 0.16, 0.95))
	draw_arc(at, 10.0, 0, TAU, 24, color, 2.0, true)
	match kind:
		"chest":
			draw_rect(Rect2(at.x - 6.0, at.y - 0.5, 12.0, 5.5), color)
			draw_colored_polygon(PackedVector2Array([at + Vector2(-6.0, -1.8), at + Vector2(-5.0, -4.8), at + Vector2(-2.5, -6.0), at + Vector2(2.5, -6.0), at + Vector2(5.0, -4.8), at + Vector2(6.0, -1.8)]), color)
			draw_rect(Rect2(at.x - 1.5, at.y - 2.6, 3.0, 4.6), Color.WHITE)
		"horde":
			for s: float in [-1.0, 1.0]:
				draw_line(at + Vector2(-5.5 * s, 5.5), at + Vector2(5.5 * s, -5.5), Color.WHITE, 2.4, true)
				draw_line(at + Vector2(-5.2 * s, 1.0), at + Vector2(-1.0 * s, 5.2), color, 2.2, true)
		_:
			draw_colored_polygon(PackedVector2Array([at + Vector2(-5.5, 4.5), at + Vector2(-6.5, -3.5), at + Vector2(-3.0, 0.0), at + Vector2(0.0, -6.0), at + Vector2(3.0, 0.0), at + Vector2(6.5, -3.5), at + Vector2(5.5, 4.5)]), Color("ffd84a"))
			draw_line(at + Vector2(-5.5, 5.4), at + Vector2(5.5, 5.4), color, 2.0, true)


## The maze round the hero: its walls (MazeLayout.segments near enough to show) and the
## shrines (a cyan ring; the nearest one by the maze's ways always shown, on the rim when far).
func _maze(c: Vector2, origin: Vector3, yaw: float) -> void:
	var reach := world_radius * 1.45
	for s in MazeLayout.segments():
		var a: Vector3 = s[0]
		var b: Vector3 = s[1]
		var lo := Vector2(minf(a.x, b.x) - reach, minf(a.z, b.z) - reach)
		var hi := Vector2(maxf(a.x, b.x) + reach, maxf(a.z, b.z) + reach)
		if origin.x < lo.x or origin.x > hi.x or origin.z < lo.y or origin.z > hi.y:
			continue
		var steps := maxi(1, int(a.distance_to(b) / 4.0))
		var points := PackedVector2Array()
		for k in steps + 1:
			points.append(_to_map(a.lerp(b, float(k) / float(steps)), origin, yaw))
		_clipped(c, points, MAZE_WALL, 2.0)
	var near := MazeLayout.nearest_safe(origin)
	for k in MazeLayout.safe_count():
		var at := MazeLayout.safe_center(k)
		var p := _to_map(at, origin, yaw)
		if p.length() < RADIUS - 8.0:
			_ring(c, p, MazeLayout.SAFE_RADIUS * RADIUS / world_radius, MAZE_SHRINE)
			_dot(c, p, MAZE_SHRINE, 3.0, true)
		elif k == near:
			_dot(c, p, MAZE_SHRINE, 5.0, true)


## The world's time of day on a small pill at the foot of the map (zones that follow the
## clock, DayNight): a drawn sun or crescent moon, then "เช้า 07:30" and the like.
func _draw_clock(c: Vector2) -> void:
	var font := get_theme_default_font()
	if font == null:
		return
	var h := DayNight.hour()
	var text := "%s %s" % [DayNight.phase_label(h), DayNight.clock_text(h)]
	var font_size := 12
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var pill := Rect2(c.x - (width + 22.0) * 0.5, c.y + RADIUS - 13.0, width + 22.0, 17.0)
	draw_rect(pill, Color(0.03, 0.05, 0.14, 0.78))
	var icon := pill.position + Vector2(8.5, 8.5)
	var night := DayNight.phase(h) == &"night"
	if night:
		draw_circle(icon, 5.0, Color("f4ecc8"))
		draw_circle(icon + Vector2(2.4, -1.6), 4.2, Color(0.03, 0.05, 0.14, 1.0))
	else:
		draw_circle(icon, 4.2, Color("ffcf4a") if DayNight.phase(h) == &"day" else Color("ff9c52"))
	var at := Vector2(pill.position.x + 17.0, pill.position.y + 13.0)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("e8efff") if night else Color("fff4dc"))


## A monster's dot, [colour, radius]: the boss big gold, the golden monster (มอนทองคำ,
## WorldEvents) a bright gold dot, others red (darker while not hostile).
static func mob_marker(mob: Mob) -> Array:
	if mob.has_meta("golden"):
		return [WorldEvents.GOLDEN_COLOR, 5.0]
	if mob.has_meta(RareDragon.META):
		return [WorldEvents.RARE_COLOR, 7.0]
	if mob.is_boss:
		return [Color("ffcf3a"), 6.0]
	return [Color("ff5a5a") if mob.hostile else Color("c46a6a"), 3.0]


## A hunting camp's ring, only the part that lies inside the round map (a camp near
## the edge shows as an arc; one beyond it is not drawn).
func _ring(c: Vector2, p: Vector2, ring_r: float, color: Color) -> void:
	var inner := RADIUS - 2.5
	if p.length() - ring_r >= inner:
		return
	var run := PackedVector2Array()
	for i in 33:
		var q := p + Vector2.from_angle(TAU * float(i) / 32.0) * ring_r
		if q.length() <= inner:
			run.append(c + q)
			drawn.append([c + q, 0.75])
			continue
		if run.size() >= 2:
			draw_polyline(run, color, 1.5, true)
		run.clear()
	if run.size() >= 2:
		draw_polyline(run, color, 1.5, true)


## A village district's outline (its rect, or the plaza's circle), only where it lies
## inside the round map.
func _district(c: Vector2, district: Dictionary, origin: Vector3, yaw: float) -> void:
	var world := PackedVector2Array()
	if district.has("radius"):
		var centre: Vector2 = district.center
		for i in 33:
			world.append(centre + Vector2.from_angle(TAU * float(i) / 32.0) * float(district.radius))
	else:
		var r: Rect2 = district.rect
		var corners := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
		for k in 4:
			var a: Vector2 = corners[k]
			var b: Vector2 = corners[k + 1]
			var steps := maxi(1, int(a.distance_to(b) / 3.0))
			for i in steps:
				world.append(a.lerp(b, float(i) / float(steps)))
		world.append(r.position)
	var points := PackedVector2Array()
	for w in world:
		points.append(_to_map(Vector3(w.x, 0, w.y), origin, yaw))
	_clipped(c, points, Color(district.color, 0.6), 2.0)


## Draws a map-space polyline, only the parts inside the round map.
func _clipped(c: Vector2, points: PackedVector2Array, color: Color, width: float) -> void:
	var inner := RADIUS - 2.5
	var run := PackedVector2Array()
	for q in points:
		if q.length() <= inner:
			run.append(c + q)
			drawn.append([c + q, 0.75])
			continue
		if run.size() >= 2:
			draw_polyline(run, color, width, true)
		run.clear()
	if run.size() >= 2:
		draw_polyline(run, color, width, true)


func _dot(c: Vector2, p: Vector2, color: Color, r: float, diamond := false) -> void:
	if p.length() > RADIUS - r - 1.0:
		p = p.normalized() * (RADIUS - r - 1.0)   # keep far things on the rim
		color.a = 0.6
	drawn.append([c + p, r])
	if diamond:
		draw_colored_polygon(PackedVector2Array([c + p + Vector2(0, -r), c + p + Vector2(r, 0), c + p + Vector2(0, r), c + p + Vector2(-r, 0)]), color)
	else:
		draw_circle(c + p, r, color)
