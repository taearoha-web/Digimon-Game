class_name GuildFighter
extends Rival
## One AI player of a guild war. It is a [Rival] (class skills, gear, hero model) that
## belongs to a team: the rival guild's fighters are Mobs (so the hero's targeting and
## skills hit them), our guild's fighters stand with the hero (group "companions"
## so heals and buffs reach them) and are only ever hit by the other side. Fighters
## pick targets like a person (focus the weak one, protect the healer, retreat
## when low), fall back to their camp to heal, and come back after a short respawn.
## In the castle siege (GuildWarMatch) they batter the front gate between fights, find
## their way over the bridge and through the gates (SiegeArena.route), go for whoever is
## taking the altar, and one of them at a time stands on the altar to take the castle.
## A fighter who owns a mount (its profile's mount: WorldPlayers.mount_of for a world
## player, GuildWarData.hired_mount for a hired one; HeroStats counts its bonus like
## everyone's) rides it the whole time it is up, like the hero: at its mark through the
## countdown, out of the camp, to the gates and rally points, into fights (attacks, skills
## and hits keep it seated), leaders and the one on the altar too. A fall puts it on
## foot; it comes back from the camp in the saddle.

const TEAM_ALLY := 0
const TEAM_ENEMY := 1
## After coming back the fighter cannot be hurt for a moment.
const SPAWN_GUARD := 2.5
const RETREAT_BELOW := 0.27
const RETURN_ABOVE := 0.65
## Standing in its own base heals this much of max HP per second.
const BASE_HEAL := 0.07
const BASE_RADIUS := 7.0
## A fighter's buff reaches its party members this close.
const BUFF_REACH := 12.0

## Counters for tests/tools/guild_war_sim.gd.
static var dbg := {"recv": 0, "dmg": 0, "dodged": 0, "guard": 0, "basic": 0, "cast": 0, "hits_out": 0}

## Area attacks in the air, so enemies can step out of them like a person (after a reaction time).
static var _dangers: Array = []

## The brains' budget. Eighty fighters on one field (a four-guild war) must run on a
## phone's single thread, so: (1) the field as the brains see it (every fighter by team,
## the hero's summons, the online players, who is on whom) is gathered once a physics
## frame by the first fighter that asks (_view), not by every fighter for itself;
## (2) a full decision (a target pick, _nearest_victim, or a skill choice, Rival._try_skill)
## takes a slot of the frame's budget (think_cap: a quarter of the field and a few) and
## the rest wait a frame; (3) the fighters' decision clocks are staggered by instance id
## so they do not all think on the same frame; (4) one with nobody in reach looks again
## a few times a second, not every frame. Steering and movement still run every frame.
## Who is a foe works for any number of guilds: anyone whose team differs.
static var _view_frame := -1
## _dangers as packed arrays (centre, radius + 0.5, until in ms, team), from the view.
static var _danger_at := PackedVector3Array()
static var _danger_reach := PackedFloat32Array()
static var _danger_until := PackedInt64Array()
static var _danger_team := PackedInt32Array()
## team -> Array of its fighters (the fallen too: check _up), in tree order. Read only.
static var _by_team := {}
## team -> its foes this frame (for every guild but ours the hero, its summons and the
## online players; every other guild's fighters), built on first ask. Read only.
static var _foes_of := {}
static var _summons_now: Array = []
static var _remotes_now: Array = []
## team -> {victim instance id: how many of that team have it as their victim}.
static var _on_victim := {}
static var _fighters_now := 0
## Full decisions taken this physics frame, the most taken in one frame so far, and in all.
static var thinks := 0
static var thinks_peak := 0
static var thinks_total := 0
## Views built so far (tests: one a physics frame).
static var view_builds := 0
const _NONE: Array = []
## One with nobody in reach looks again after this long.
const IDLE_LOOK := 0.25

signal fell(fighter: GuildFighter, killer: Node)
signal slew_hero(fighter: GuildFighter)

var team := TEAM_ENEMY
## Its brain's rate (GuildWarMatch._cull_far): 1 every physics frame; off the screen it
## thinks, fights and moves every think_step frames instead, on the time those frames add up
## to (its moves as far, its cooldowns and timers as long), so a war of 120 costs less
## where nobody is looking. Spread over the frames by instance (no frame takes them all).
var think_step := 1
var _step_n := 0
var _step_dt := 0.0
## The step the move is made on (move_and_slide moves by the physics frame's delta).
var _move_scale := 1.0
var spawn_point := Vector3.ZERO
## The war it fights in, the gate to break (null once all are down), where to stand
## between fights, and whether it is the one sent onto the altar (capture_role) or
## standing on it taking the castle (capturing).
var siege: GuildWarMatch
var objective: CastleGate
var goal_point := Vector3.ZERO
var capture_role := false
var capturing := false
## Holding a position (its guild's plan): it only turns on enemies this close (0: anyone).
var hold_range := 0.0
## The AI leader kept at its post right behind its guild's front (GuildWarCommander: the
## damage dealers lead): it fights only what comes within hold_range of its post (the
## gate its guild pushes too) (goal_point) and does not chase from it.
var keep_back := false
## Kept at its post with a front (the altar, in the assault on it; Vector3.INF none): it
## never steps nearer that front than its post (fighting from the post, it gives ground
## backwards only), and walks back when it stands nearer.
var keep_front := Vector3.INF
## The siege's focus (GuildWarMatch._assign_objectives): the castle's holder while it has
## one, for every other guild (-1: no focus, anyone of another guild).
## Its fighters go for the holder's; another attacking guild's they leave alone unless it
## strikes them (or goes for them, or for their leader) within RIVAL_REACH, and their area
## blows pass over it (_targets). The rivalry between the attackers waits for the throne room.
var holder_team := -1
## Every gate down (GuildWarMatch._assign_objectives): in the throne room the attackers
## fight each other too, over the altar (_in_rivalry).
var rivalry_open := false
const RIVAL_REACH := 8.0
const HOLDER_BONUS := 5.0
## Under the siege's focus a hurt attacker falls back to its guild's rear (rear_point: its
## leader's post, its healers round it: GuildWarCommander.apply) to be healed, not the long
## way to its camp; healed or after REAR_WAIT_MAX s there it goes on (home if still hurt).
var rear_point := Vector3.INF
const REAR_WAIT_MAX := 12.0
var _rear_wait := 0.0
var kills := 0
var deaths := 0
var assists := 0
var grade := 0
## How it is shown in the results: a world player's real level ("Lv.100 ★72"), else its gear grade.
var tag := ""
var guild_name := ""
var respawn_left := 0.0
## Its party in the war (GuildWarMatch: our parties from HERO_PARTY, the rivals' from
## ENEMY_PARTY_BASE; -1 outside a war). Its buffs reach only its own party.
var party := -1
## Its guild commander's orders (GuildWarCommander.apply): its role in the formation, the
## target the guild focuses, the back-liner its assassins dive (dive), and whom a tank
## keeps the enemy off (guard_node: its leader).
var role := -1
var focus: Node3D
var dive: Node3D
var guard_node: Node3D
## Its squad's rules (GuildWarDoctrine.apply; the old brain leaves them as they are):
## falls back below this share of HP, leans this much more on the called target, and
## aims its area skills where the other guild stands thick.
var retreat_below := RETREAT_BELOW
var focus_bonus := 0.0
var clump_aware := false
## Its strength as the line-ups rate it (GuildWarData.power_of), 1 when unknown.
var power := 1.0
## The doctrine's second brain (GuildWarDoctrine.smart2, set with the objectives; false
## for the measurement's baseline and the old brain): its own micro rules below
## (SUPPORT_HEAL_AT, _stun_worth, the area skills' single-target penalty, no skills
## spent on a gate with foes near).
var smart2 := false

## The mount it rides (MountVisual under its turning model; null on foot) and the one it
## owns ("" for none, or where riding is not allowed: MountData.zone_allows).
var mount: MountVisual
var ride_id := ""
## Its mount put away while it is down (brought back on respawn, not built again).
var _spare_mount: MountVisual
## How high the seat lifts the rider now (the name, HP bar, crown and hit point follow).
var _lift := 0.0
var _label_y := 0.0
var _bar_y := 0.0
var _alert_y := 0.0

var _last_attacker: Node
var _helpers: Dictionary = {}
var _guard_until := 0
var _retreating := false
var _grudge := 0.0
var _react_at := 0
var _ignore_danger := false
var _sings := -1
## The victim this fighter is counted on in _on_victim (instance id, 0 for none).
var _counted_on := 0
## With nobody in reach: seconds until it looks again.
var _idle_look := 0.0
## Its target pick was put off (the frame's budget was spent): it picks next frame.
var _pick_deferred := false
## Where its last movement step left it (_move).
var _rest_at := Vector3.INF


## info: GuildWarData.make_fighter(). `title` is the guild tag shown before the name.
## The save slot when it is another character of the player (Game.alt_war_fighter),
## played by the AI; 0 for everyone else.
var alt_slot := 0


## Its name over its head: tagged as the player's own character when it is one.
func shown_name() -> String:
	return String(member.name) + (" (%s)" % Game.ALT_WAR_TAG if alt_slot > 0 else "")


func setup_fighter(info: Dictionary, p_team: int, p_hero: Node3D, p_spawn: Vector3, title: String) -> void:
	team = p_team
	grade = int(info.get("grade", 0))
	power = maxf(1.0, float(info.get("power", 1.0)))
	tag = String(info.get("tag", ""))
	guild_name = title
	spawn_point = p_spawn
	goal_point = SiegeArena.PLAZA
	setup_rival(info, p_spawn, p_hero, title)
	alt_slot = int(info.get("alt", 0))
	if alt_slot > 0:
		rival_name = "%s (%s)" % [rival_name, Game.ALT_WAR_TAG]
		template["name"] = rival_name
	war_scale = GuildWarData.damage_scale
	announce_skills = false
	_potions = 3
	# Its sheet's dodge: a faithful fighter's (the player's own character) under the hero's
	# cap (Rival.setup_rival); every other fighter's under 18%, the war's balance of world
	# players against the hero (their generated sheets were tuned to that ceiling).
	_dodge = clampf(float(rstats.get("dodge", 0.0)), 0.0, HeroStats.MAX_DODGE if faithful else 0.18)


func _ready() -> void:
	super._ready()
	add_to_group("gw_fighters")
	add_to_group("gw_team%d" % team)
	forget_view()
	# Staggered clocks: the fighters' picks and skill choices spread over the frames.
	var phase := float(get_instance_id() % 997) / 997.0
	_victim_timer = 0.8 * phase
	_think = 0.05 + 0.3 * phase
	_role_wait = ROLE_STEP * phase
	if team == TEAM_ALLY:
		remove_from_group("mobs")
		add_to_group("companions")
	# Just the name, coloured by guild (the full "[guild] name" overlapped when fighters bunched up).
	_label.font_size = 36
	refresh_name_color()
	_label.visibility_range_end = 30.0
	# Fifty fighters on one field: far ones stop animating like far monsters do.
	if _rv != null and _rv.hero_visual != null:
		_rv.hero_visual.add_to_group("anim_lod")
	_label_y = _label.position.y
	_bar_y = _bar.position.y
	_alert_y = _alert.position.y
	ride_id = _owned_mount()
	ride()
	_start_guard()


## Its name plate: the hero's party a diamond before the name; coloured by its guild in a
## war between real guilds (GuildWarMatch.team_color: the same as its camp and crown, so
## 3DLnw is green on every side), else the party's green / ally blue / enemy rose.
func refresh_name_color() -> void:
	if _label == null or is_leader:
		return
	var party_mark := in_hero_party()
	_label.text = ("◆ " if party_mark else "") + shown_name()
	if siege != null and is_instance_valid(siege) and siege.guild_colored():
		_label.modulate = siege.team_color(team).lerp(Color.WHITE, 0.2)
	elif party_mark:
		_label.modulate = GuildWarMatch.PARTY_COLOR
	else:
		_label.modulate = Color("8fd0ff") if team == TEAM_ALLY else Color("ff9a8a")


## Makes it its guild's leader (หัวหน้ากิลด์): the one of its side who may take the
## altar, shown in gold with the title before its name.
var is_leader := false


func make_leader() -> void:
	is_leader = true
	# The target bar names it (it is tough by its own build: GuildWarData.tank_build).
	template["name"] = "%s · ผู้นำกิลด์" % rival_name
	if _label != null:
		_label.text = "หัวหน้ากิลด์ " + shown_name()
		_label.modulate = LeaderMark.guild_color(team).lerp(Color.WHITE, 0.2)
		# Seen from across the field, not only up close like the others' names.
		_label.visibility_range_end = 0.0
	LeaderMark.attach(self, LeaderMark.guild_color(team), (_label_y if _label != null else 2.6) + 0.9)
	LeaderMark.raise(self, _lift)


## Its guild's commander (null outside a war).
func commander() -> GuildWarCommander:
	if siege == null or not is_instance_valid(siege) or siege.commanders.size() <= team:
		return null
	return siege.commanders[team]


## Its character model (null before the visual is built): the war's level of detail.
func model() -> HeroVisual:
	return _rv.hero_visual if _rv != null and is_instance_valid(_rv.hero_visual) else null


## True for a member of the hero's own party in the war.
func in_hero_party() -> bool:
	return team == TEAM_ALLY and party == GuildWarMatch.HERO_PARTY


## Its party members (the hero too, when in it) standing within `radius`: whom its buffs reach.
func party_near(radius: float) -> int:
	var n := 0
	for f in _crew():
		if f != self and _up(f) and GuildWarMatch.buff_reaches(self, f) and _flat_distance((f as Node3D).global_position) <= radius:
			n += 1
	if team == TEAM_ALLY and _alive(hero) and GuildWarMatch.buff_reaches(self, hero) and _flat_distance(hero.global_position) <= radius:
		n += 1
	return n


func fighter_class() -> StringName:
	return StringName(member["class"])


func is_healer() -> bool:
	return fighter_class() == &"priest"


## A Bard (its class plays songs): the other guild goes for it, a little less than for
## a healer, and it is not the one sent onto the altar.
func sings() -> bool:
	if _sings < 0:
		_sings = 0
		for skill in class_data.get("skills", []):
			if BuffBook.is_song_skill(skill):
				_sings = 1
				break
	return _sings == 1


func is_ranged() -> bool:
	return float(class_data.attack.range) > 5.0


func hp_ratio() -> float:
	return float(hp) / float(maxi(max_hp, 1))


## Falling back to its camp to heal (not heading to the fight).
func is_retreating() -> bool:
	return _retreating


func _leash() -> float:
	return 1.0e9


func set_dormant(_on: bool) -> void:
	pass


func start_fight() -> void:
	super.start_fight()
	_start_guard()


func _start_guard() -> void:
	_guard_until = GameClock.msec() + int(SPAWN_GUARD * 1000.0)


func under_guard() -> bool:
	return GameClock.msec() < maxi(_guard_until, untouchable_until)


## Nothing freezes a fighter fresh from its base.
func ice_hold(seconds: float, cover := 0.0) -> void:
	if not under_guard():
		super.ice_hold(seconds, cover)


## A fighter fresh from its base (spawn guard) shrugs off marks as it shrugs off hits.
func _markable() -> bool:
	return super._markable() and not under_guard()


## The tag keeps its team colour (the only friend-or-foe cue in a guild war); the
## floating words and the flash still show a mark.
func _tint_marks() -> void:
	pass


func _summons_are_enemies() -> bool:
	return team != TEAM_ALLY


func _exit_tree() -> void:
	forget_view()


# ---------------------------------------------------------------------------
# The field as the brains see it (built once a physics frame) and the budget
# ---------------------------------------------------------------------------

## Drops the shared view (a fighter came or went): the next ask builds it again.
static func forget_view() -> void:
	_view_frame = -1


## Builds the shared view once a physics frame (the first fighter to ask builds it).
func _view() -> void:
	var frame := Engine.get_physics_frames()
	if frame == _view_frame or not is_inside_tree():
		return
	_view_frame = frame
	view_builds += 1
	thinks_peak = maxi(thinks_peak, thinks)
	thinks = 0
	_by_team = {}
	_foes_of = {}
	_on_victim = {}
	_fighters_now = 0
	var tree := get_tree()
	for node in tree.get_nodes_in_group("gw_fighters"):
		var f := node as GuildFighter
		if f == null:
			continue
		_fighters_now += 1
		var list: Variant = _by_team.get(f.team)
		if list == null:
			list = []
			_by_team[f.team] = list
			_on_victim[f.team] = {}
		(list as Array).append(f)
		f._counted_on = 0
		if not f._dead and is_instance_valid(f._victim):
			var id := f._victim.get_instance_id()
			var counts: Dictionary = _on_victim[f.team]
			counts[id] = int(counts.get(id, 0)) + 1
			f._counted_on = id
	_summons_now = tree.get_nodes_in_group("summons")
	_remotes_now = tree.get_nodes_in_group("remote_players") if EntitySync.hosting() else _NONE
	# Area warnings that ran out leave the list, and the rest are read from packed
	# arrays (every fighter looks through them every frame).
	if not _dangers.is_empty():
		var now := GameClock.msec()
		var live: Array = []
		for d in _dangers:
			if now <= int(d.until):
				live.append(d)
		_dangers = live
	_danger_at.resize(_dangers.size())
	_danger_reach.resize(_dangers.size())
	_danger_until.resize(_dangers.size())
	_danger_team.resize(_dangers.size())
	for i in _dangers.size():
		var d: Dictionary = _dangers[i]
		_danger_at[i] = d.center
		_danger_reach[i] = float(d.radius) + 0.5
		_danger_until[i] = int(d.until)
		_danger_team[i] = int(d.team)


## Its own guild's fighters this frame (itself and the fallen too). Read only.
func _crew() -> Array:
	_view()
	return _by_team.get(team, _NONE)


## Everyone it may strike this frame but the gate (the fallen too: check _up). Read only.
func _foes() -> Array:
	_view()
	var known: Variant = _foes_of.get(team)
	if known != null:
		return known
	var out: Array = []
	# For every guild but ours: the hero first, then the other guilds' fighters, the
	# hero's summons and the leader's online party (EntitySync).
	var against_hero := team != TEAM_ALLY
	if against_hero and hero != null:
		out.append(hero)
	var teams := _by_team.keys()
	teams.sort()
	for t in teams:
		if int(t) != team:
			out.append_array(_by_team[t])
	if against_hero:
		out.append_array(_summons_now)
		out.append_array(_remotes_now)
	_foes_of[team] = out
	return out


## Still standing (the quick test for a fighter, Mob._alive for anyone else).
func _up(node: Variant) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	if node is GuildFighter:
		return not (node as GuildFighter)._dead and (node as Node).is_inside_tree()
	return _alive(node)


## How many fighters of its guild, itself left out, have `t` as their victim now.
func _on_count(t: Node) -> int:
	var counts: Dictionary = _on_victim.get(team, {})
	var id := t.get_instance_id()
	var n := int(counts.get(id, 0))
	if _counted_on == id:
		n -= 1
	return n


## Keeps _on_victim right when this fighter changes victim.
func _recount(pick: Node3D) -> void:
	var id := pick.get_instance_id() if pick != null else 0
	if id == _counted_on:
		return
	var counts: Variant = _on_victim.get(team)
	if counts == null:
		return
	if _counted_on != 0:
		counts[_counted_on] = int(counts.get(_counted_on, 1)) - 1
	if id != 0:
		counts[id] = int(counts.get(id, 0)) + 1
	_counted_on = id


## The most full decisions all the fighters may take in one physics frame.
static func think_cap(fighters: int) -> int:
	return fighters / 4 + 3


## Takes a slot of this frame's budget for a full decision (false: decide next frame).
func _take_think() -> bool:
	_view()
	if thinks >= think_cap(_fighters_now):
		return false
	thinks += 1
	thinks_total += 1
	return true


## Rival._chase asks before it scores its skills (refused: it asks again next frame).
func _may_think() -> bool:
	return _take_think()


## The target pick (Mob asks every 0.8 s, or when its victim fell): from the shared
## view, within the frame's budget; one with nobody in reach looks again after IDLE_LOOK.
func _pick_victim() -> Node3D:
	var standing: Node3D = _victim if _up(_victim) else null
	if standing == null and _idle_look > 0.0:
		return null
	if not _take_think():
		_pick_deferred = true
		return standing
	var pick := _nearest_victim()
	_recount(pick)
	_idle_look = IDLE_LOOK if pick == null else 0.0
	return pick


# ---------------------------------------------------------------------------
# Who it can hurt, and who it chooses
# ---------------------------------------------------------------------------

## Everyone of another guild (any number of guilds: whoever's team differs); for every
## guild but ours also the hero, its summons and the leader's online party (EntitySync).
## (Asked rarely: an area skill landing, tests. The hero's summons and the online players
## are read from their groups now, so one who came this very frame counts too; the
## target pick reads them from the frame's view.)
func _targets() -> Array[Node3D]:
	var out: Array[Node3D] = []
	var against_hero := team != TEAM_ALLY
	# Under the siege's focus its area blows (aimed at the holder or its gate) pass over the
	# other attacking guilds round it (the hero's side among them), but for the one it fights.
	var spare_ours := holder_team >= 0 and holder_team != TEAM_ALLY
	if against_hero and _alive(hero) and (not spare_ours or hero == _victim):
		out.append(hero)
	for t in _foes():
		if _up(t) and t is GuildFighter:
			if holder_team >= 0 and (t as GuildFighter).team != holder_team and t != _victim and not _in_rivalry(t):
				continue
			out.append(t as Node3D)
	if against_hero:
		for node in get_tree().get_nodes_in_group("summons"):
			if _alive(node) and (not spare_ours or node == _victim):
				out.append(node as Node3D)
		if EntitySync.hosting() and not spare_ours:
			_add_remote_targets(out)
	# Every guild batters the same gate.
	if _gate_up():
		out.append(objective)
	return out


func _gate_up() -> bool:
	return objective != null and is_instance_valid(objective) and objective.breakable and not objective.is_dead()


## True for someone of the other side standing in its own camp (where it heals and comes back).
## Any number of guilds: its own guild's camp (SiegeArena.camp), or the keep inside the
## castle while its guild holds it (GuildWarMatch.home_of, safe only close by).
func _in_own_camp(t: Node3D) -> bool:
	if t is CastleGate:
		return false
	var their := TEAM_ALLY
	if t is GuildFighter:
		their = (t as GuildFighter).team
	elif t is SummonMob:
		var caster: Variant = (t as SummonMob).caster
		their = (caster as GuildFighter).team if is_instance_valid(caster) and caster is GuildFighter else TEAM_ENEMY
	if siege != null and is_instance_valid(siege) and their == siege.castle_owner and siege.holds_keep():
		return keep_shelters(t)
	return _flat_distance_from(t.global_position, SiegeArena.camp(their)) < SiegeArena.CAMP_RADIUS


## The keep (the holder's camp in the second yard, a few steps before the third gate)
## shelters the holder's own coming back from a fall or falling back hurt, not its guards
## standing at the third gate in front of it while that gate stands (they would be out of
## everyone's reach); with every gate down it shelters all of them, like any camp.
static func keep_shelters(who: Node3D) -> bool:
	var p := who.global_position
	if Vector2(p.x - SiegeArena.KEEP_CAMP.x, p.z - SiegeArena.KEEP_CAMP.z).length() >= SiegeArena.KEEP_SAFE:
		return false
	var g := who as GuildFighter
	if g == null or g.is_retreating() or g.under_guard():
		return true
	return g.siege != null and is_instance_valid(g.siege) and g.siege.front_gate() == null


func _teammates() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for f in _crew():
		if f != self and _up(f):
			out.append(f as Node3D)
	if team == TEAM_ALLY and _alive(hero):
		out.append(hero)
	return out


## Closest enemy, but like a person: finish the weak, go for the healer, share the
## attention (not all eight on one) and do not flip target every moment.
func _nearest_victim() -> Node3D:
	var best: Node3D = null
	var best_score := -1.0e9
	var taker := siege.capturer() if siege != null else null
	# At the gate it keeps battering: only an enemy close by draws it away.
	var at_gate := objective != null and is_instance_valid(objective) and objective.breakable and _flat_distance(objective.global_position) < 11.0
	var reach_leader := smart2 and not GuildWarDoctrine.off.has("leader_reach")
	var my_section := SiegeArena.section(global_position)
	var called := focus if _alive(focus) else null
	var diving := dive if _alive(dive) else null
	var guarding := guard_node if _alive(guard_node) else null
	# The shared view (no list built per pick), then the gate.
	var foes := _foes()
	var gate: Node3D = objective if _gate_up() else null
	var count := foes.size() + (1 if gate != null else 0)
	for i in count:
		var seen: Variant = foes[i] if i < foes.size() else gate
		if i < foes.size() and not _up(seen):
			continue
		var t := seen as Node3D
		var d := _flat_distance(t.global_position)
		if d > 48.0:
			continue
		# The one sent to the altar only fights what is right in its way.
		if capture_role and d > 6.0 and t != taker:
			continue
		# The leader behind its guild: only what comes to its post.
		if keep_back and not capture_role and (_flat_distance_from(t.global_position, goal_point) > hold_range + 2.0):
			continue
		# The assassin goes round to its mark (the guild's healer, bard or a leader left
		# alone) wherever its post is.
		if t == diving and d < GuildWarCommander.DIVE_RANGE and not _in_own_camp(t):
			var dive_score := 40.0 - d * 0.3
			if dive_score > best_score:
				best_score = dive_score
				best = t
			continue
		# Nobody is chased into the safety of its own camp.
		if t != taker and _in_own_camp(t):
			continue
		if at_gate and not (t is CastleGate) and t != taker and d > 7.0:
			continue
		if hold_range > 0.0 and t != taker and not (t is CastleGate) and d > hold_range and not (t == called and d < hold_range + (CALLED_LEADER_REACH if reach_leader and t is GuildFighter and (t as GuildFighter).is_leader else 6.0)):
			continue
		var bias := 0.0
		if holder_team >= 0 and t != taker and not (t is CastleGate):
			if siege.team_of(t) == holder_team:
				bias = HOLDER_BONUS
			elif not _rival_on_me(t, d, guarding) and not _in_rivalry(t):
				continue
		# Inside the castle it presses on: it does not go back out for someone far behind.
		if t != taker and SiegeArena.section(t.global_position) < my_section and d > 9.0:
			continue
		var score := -d + bias
		# The guild's called target: everyone leans on it, ranged and assassins the most.
		if t == called:
			score += (12.0 if role == GuildWarCommander.ROLE_RANGED or role == GuildWarCommander.ROLE_ASSASSIN else 8.0) + focus_bonus
		# A tank peels whoever is on its leader.
		if guarding != null and role == GuildWarCommander.ROLE_TANK and not (t is CastleGate) and _flat_distance_from(t.global_position, guarding.global_position) < 7.0:
			score += 9.0
		if t is CastleGate:
			# The gate waits: anyone of the other guild close by comes first (less so
			# battering the holder's gates: its guards come back from the keep at once).
			score -= 10.0 if holder_team < 0 else 5.0
		elif t == taker:
			# Whoever is taking the altar must be stopped.
			score += 30.0
		var ratio := 1.0
		if t is GuildFighter:
			ratio = (t as GuildFighter).hp_ratio()
			if (t as GuildFighter).is_healer():
				score += 4.0
			elif (t as GuildFighter).sings():
				score += 2.0
			if (t as GuildFighter).under_guard():
				score -= 14.0
		elif t == hero:
			ratio = float(Game.profile.hp) / maxf(float(hero.stats.max_hp), 1.0)
		if ratio < 0.4:
			score += 9.0 * (0.4 - ratio) / 0.4 + 3.0
		var on_it := _on_count(t)
		if smart2 and not (t is CastleGate):
			# Second brain: focus fire. A fresh target takes many of the guild at once (the
			# quickest kill ends its damage soonest); only the attackers past what its HP
			# needs are spread off it (no overkill on the nearly dead).
			var room := FOCUS_ROOM_MIN + int(round(ratio * float(FOCUS_ROOM_HP)))
			score += 3.0 * minf(on_it, 3.0) - 4.0 * maxf(on_it - float(room), 0.0)
			if t is GuildFighter:
				var g := t as GuildFighter
				if g.is_healer():
					score += 4.0
				elif g.sings():
					score += 2.0
				if g.is_leader and not g.under_guard() and ratio < 0.6:
					score += 5.0
		else:
			score += 2.5 * minf(on_it, 2.0) - 5.0 * maxf(on_it - 2.0, 0.0)
		if t == _victim:
			score += 4.5
		if t == _last_attacker and _grudge > 0.0:
			score += 3.0
		if score > best_score:
			best_score = score
			best = t
	return best


## Every gate down, this fighter and `t` both in the throne room: rivals again.
func _in_rivalry(t: Node3D) -> bool:
	return rivalry_open and SiegeArena.section(global_position) == 4 and SiegeArena.section(t.global_position) == 4


## Under the siege's focus (holder_team): another attacking guild's `t`, `d` m off, is
## fought only when it struck this fighter lately or goes for it (or for its leader,
## `guarding`) close by.
func _rival_on_me(t: Node3D, d: float, guarding: Node3D) -> bool:
	if d > RIVAL_REACH:
		return false
	if t == _last_attacker and _grudge > 0.0:
		return true
	var mob := t as Mob
	if mob == null:
		return false
	return mob._victim == self or (guarding != null and mob._victim == guarding)


# ---------------------------------------------------------------------------
# Taking damage
# ---------------------------------------------------------------------------

## Damage already worked out by the hero, a summon or an ally (the Mob interface).
func take_hit(amount: int, crit: bool, _color := Color.WHITE, attacker: Node = null) -> bool:
	if _dead or _frozen or under_guard():
		dbg.guard += 1
		return false
	if CoilWard.blocks(self, attacker):
		return false
	if randf() < dodge_now():
		dbg.dodged += 1
		BattleVfx.floating_text(get_parent(), top_point(), "หลบ!", Color("9fe8ff"), 0.9)
		return false
	amount = AscendBuffsB.intercept_fighter(self, _buff_art.buffs, amount, attacker)
	return _receive(int(ceil(float(amount) * war_scale)), crit, attacker if attacker != null else hero)


## Raw damage from another fighter or a monster's strike (defence still to apply).
func take_damage(raw: float, attacker: Node = null) -> void:
	if _dead or _frozen or under_guard() or CoilWard.blocks(self, attacker):
		return
	if randf() < dodge_now():
		dbg.dodged += 1
		BattleVfx.floating_text(get_parent(), top_point(), "หลบ!", Color("9fe8ff"), 0.9)
		return
	## ★500 buff: aegis_of_eternity — a guardian of its party takes its share (AscendBuffsB).
	raw = AscendBuffsB.intercept(self, _buff_art.buffs, raw, attacker)
	var amount := maxi(1, int(round(HeroStats.mitigate(raw, ClassRoles.pierced(attacker, float(stats.def))))))
	_receive(amount, false, attacker)


func _receive(amount: int, crit: bool, attacker: Node) -> bool:
	var now := GameClock.msec() * 0.001
	_since_hurt = 0.0
	# Vulnerable (Mob.apply_vulnerable: the Bard's ★500 dance) before the guards.
	amount = int(ceil(float(amount) * taken_mult()))
	# กำแพงเหล็ก: a Defender in its party takes the edge off every blow.
	amount = ClassRoles.guard(self, amount)
	# The player's own character: its guard and shield buffs work as the hero's do. Every
	# fighter's own ★301+ guard (rstats "guard") cuts with them, under the same cap.
	var own_guard := float(rstats.get("guard", 0.0))
	amount = CoilWard.soften(self, amount, attacker, _buff_art.buffs if faithful else [], own_guard)
	if faithful:
		amount = maxi(1, BuffBook.absorb(_buff_art.buffs, amount, own_guard))
	elif own_guard > 0.0 or RavenForm.of(self) != null:
		amount = maxi(1, BuffBook.absorb(RavenForm.entries(self), amount, own_guard))
	# Nobody is deleted by one hit or one combo, however many enemies pile on.
	amount = BurstGuard.take(get_instance_id(), amount, max_hp)
	dbg.recv += 1
	dbg.dmg += amount
	hp = maxi(0, hp - amount)
	_bar.set_ratio(float(hp) / float(max_hp))
	_bar.visible = true
	_bar_until = now + 6.0
	# Eighty on one field: a fighter culled from the view (GuildWarMatch._cull_far) shows
	# no number and no flash (nobody would see them, they still cost a node and a tween).
	if visual.visible:
		BattleVfx.damage_number(get_parent(), top_point(), str(amount) + ("!" if crit else ""), team == TEAM_ALLY, 1.35 if crit else 1.0)
		visual.flash(Color(1, 1, 1))
	if attacker != null and is_instance_valid(attacker):
		if attacker is GuildFighter and siege != null and is_instance_valid(siege):
			siege.note_blow((attacker as GuildFighter).team, team)
		_last_attacker = attacker
		_grudge = 4.0
		_helpers[attacker.get_instance_id()] = attacker
	if hp <= 0:
		_die()
		return true
	if GameClock.msec() >= _cast_until:
		visual.action("hurt", 320)
	return false


func _die() -> void:
	if _dead:
		return
	if AscendBuffsB.hold_on(self):
		return
	# ★500 เทวทูตคุ้มชีวิต (EternalDawnJudgment): a guarded fighter gets back up instead.
	if EternalDawnJudgment.spare(self):
		return
	_dead = true
	hostile = false
	set_targeted(false)
	_bar.visible = false
	_alert.visible = false
	_label.visible = false
	collision_layer = 0
	_buff_art.clear(self)
	deaths += 1
	dismount()
	visual.hold("die")
	VfxKit.flash(get_parent(), hit_point(), Color("ffe9a0"), 1.6)
	VfxKit.sparks(get_parent(), hit_point(), Color("ffe27a"), 14, 5.0, 0.7)
	respawn_left = GuildWarData.RESPAWN
	var killer := _last_attacker
	var helpers: Array = []
	for id in _helpers:
		var helper: Variant = _helpers[id]
		if is_instance_valid(helper) and helper != killer:
			helpers.append(helper)
	_helpers.clear()
	fell.emit(self, killer)
	for helper in helpers:
		if helper is GuildFighter:
			(helper as GuildFighter).assists += 1


## Back to the base without falling (the other guild just took the castle): the fighter
## regroups there and storms up again. The fallen come back at the base anyway.
func send_home() -> void:
	if _dead:
		return
	SacredSanctuary.release(self)
	_retreating = false
	capturing = false
	_victim = null
	velocity = Vector3.ZERO
	global_position = spawn_point + Vector3(randf_range(-1.2, 1.2), 0.3, randf_range(-1.2, 1.2))


func respawn() -> void:
	_dead = false
	hp = max_hp
	mp = float(rstats.max_mp)
	_potions = 3
	_potion_cd = 0.0
	_retreating = false
	capturing = false
	_victim = null
	BurstGuard.forget(get_instance_id())
	cooldowns.clear()
	_slow = 0.0
	_stun = 0.0
	_atk_boost = 1.0
	_def_boost = 1.0
	_buff_until = 0.0
	_drop_hp_bonus()
	_clear_marks()
	hostile = true
	collision_layer = 1 << 2
	velocity = Vector3.ZERO
	# A small step off the mark: the slots are ROW_GAP apart, so neighbours never overlap.
	global_position = spawn_point + Vector3(randf_range(-1.2, 1.2), 0.3, randf_range(-1.2, 1.2))
	_label.visible = true
	_bar.set_ratio(1.0)
	_bar.visible = false
	if _rv and _rv.hero_visual:
		_rv.hero_visual.release()
		_rv.hero_visual.play("Idle")
	# Back in the saddle at the camp.
	ride()
	VfxKit.flash(get_parent(), global_position + Vector3(0, 1.0, 0), Color("bfe8ff"), 1.8)
	_start_guard()


# ---------------------------------------------------------------------------
# Moving and fighting
# ---------------------------------------------------------------------------

## A repel (the hero's, a party member's skill: Mob.shove_out) throws a player too in a
## war, with the war's limits (WarPush); a monster's own knock-backs still leave it be.
func shove_out(center: Vector3, radius: float) -> void:
	WarPush.repel(null, self, center, radius)


## A pull (Imperial Judgment: Mob.pull_in) gathers a player in too in a war (WarPush).
func pull_in(center: Vector3, radius: float) -> void:
	WarPush.pull(null, self, center, radius)


func _physics_process(frame_delta: float) -> void:
	_step_dt += frame_delta
	_step_n += 1
	if _step_n < think_step and (get_instance_id() + Engine.get_physics_frames()) % think_step != 0:
		return
	var delta := _step_dt
	_step_dt = 0.0
	_step_n = 0
	_move_scale = delta / maxf(frame_delta, 0.0001)
	_view()
	if _dead:
		respawn_left = maxf(0.0, respawn_left - delta)
		return
	_grudge = maxf(0.0, _grudge - delta)
	_idle_look = maxf(0.0, _idle_look - delta)
	if _flat_distance(spawn_point) < BASE_RADIUS and hp < max_hp and not _frozen:
		hp = mini(max_hp, hp + int(ceil(float(max_hp) * BASE_HEAL * delta)))
		_bar.set_ratio(float(hp) / float(max_hp))
	_pick_deferred = false
	super._physics_process(delta)
	# Pushed into the moat's bank (a knock-back or a pull at its edge left it inside the
	# collider, where it could stand pressed for the rest of the war): back onto the bank.
	if siege != null and SiegeArena.in_moat(global_position):
		global_position = SiegeArena.out_of_moat(global_position)
		velocity = Vector3.ZERO
	if _pick_deferred:
		# The frame's budget was spent: it picks next frame.
		_victim_timer = 0.0


## Standing still on the floor where its last step left it (not put somewhere since: a
## respawn, Summon, send_home), it has nothing to slide: the collision step is skipped.
func _move() -> void:
	if velocity.x == 0.0 and velocity.z == 0.0 and is_on_floor() and global_position == _rest_at:
		return
	if _move_scale != 1.0:
		# A step for several frames (think_step): it goes as far as those frames would have.
		var v := velocity
		velocity = v * _move_scale
		move_and_slide()
		velocity = velocity / _move_scale
	else:
		move_and_slide()
	_rest_at = global_position


func _chase(target: Node3D, delta: float, speed_factor: float) -> Vector3:
	return _chase_on(target, delta, speed_factor) * _pace()


func _chase_on(target: Node3D, delta: float, speed_factor: float) -> Vector3:
	if capturing:
		if smart2 and not _frozen and not GuildWarDoctrine.off.has("altar"):
			# Second brain: on the count it fights back from where it stands (its swings
			# and skills, never a step off the circle) and drinks.
			super._chase(target, delta, speed_factor)
			_altar_potion(delta)
			return Vector3.ZERO
		_tick(delta)
		return Vector3.ZERO
	# The one sent to the altar fights only what blocks its way; close to the altar (its
	# escort round it) it steps on and holds, whoever swings at it.
	if capture_role and not _frozen and (_flat_distance(target.global_position) > 4.0 or (_flat_distance(SiegeArena.ALTAR) < 14.0 and not SiegeArena.on_altar(global_position))):
		return _run_to(SiegeArena.route(global_position, SiegeArena.ALTAR), delta)
	var dodge_step := _dodge_area(delta)
	if dodge_step != Vector3.ZERO:
		return dodge_step
	var ratio := hp_ratio()
	if not _retreating and ratio < retreat_below and (_potions <= 0 or _potion_cd > 0.0):
		_retreating = true
		_rear_wait = 0.0
	elif _retreating and (ratio > (RETURN_ABOVE2 if smart2 and GuildWarDoctrine.trial.has("bodyrear") else RETURN_ABOVE) or (_flat_distance(spawn_point) < BASE_RADIUS * 0.6 and ratio > 0.5)):
		_retreating = false
	if _retreating and not _frozen:
		return _fall_back(delta)
	# A hurt leader steps back behind its tanks (its post, GuildWarCommander.apply) and
	# fights only what reaches it there.
	if is_leader and not capture_role and not _frozen and ratio < 0.45 and _flat_distance(goal_point) > 3.0 and _flat_distance(target.global_position) > 3.5:
		return _run_to(SiegeArena.route(global_position, goal_point), delta)
	if keep_back and not capture_role and not _frozen:
		return _hold_post(target, delta, speed_factor)
	# Across the moat or behind a gate: the way round, unless already in reach.
	var way := SiegeArena.route(global_position, target.global_position)
	if not _frozen and _flat_distance_from(way, target.global_position) > 0.5:
		var reach := WalkingFort.reach(self, float(class_data.attack.range)) * 0.85 + (float(target.call("body_radius")) if target.has_method("body_radius") else 0.0)
		if _flat_distance(target.global_position) > reach + 1.0:
			return _run_to(way, delta)
	return super._chase(target, delta, speed_factor)



## The leader at its post behind its guild: back to it when it strayed (unless the target
## is on it), else it fights from there without stepping more than KEEP_SLACK off it.
const KEEP_SLACK := 3.5
## How far off its post the leader may step to fight (GuildWarCommander: KEEP_SLACK, more
## for a leader far stronger than anyone of the other guilds, LEADER_STRONG_SLACK).
var keep_slack := KEEP_SLACK


func _hold_post(target: Node3D, delta: float, speed_factor: float) -> Vector3:
	var reach := WalkingFort.reach(self, float(class_data.attack.range)) * 0.85 + (float(target.call("body_radius")) if target.has_method("body_radius") else 0.0)
	var in_reach := _flat_distance(target.global_position) <= reach + 0.4
	var ahead := _ahead_of_post(global_position)
	if (_flat_distance(goal_point) > keep_slack and not in_reach) or ahead > 1.0:
		return _run_to(SiegeArena.route(global_position, goal_point), delta)
	var way := SiegeArena.route(global_position, target.global_position)
	if _flat_distance_from(way, target.global_position) > 0.5 and not in_reach:
		# Behind a wall from it: it stays.
		_tick(delta)
		return Vector3.ZERO
	var step := super._chase(target, delta, speed_factor)
	if step != Vector3.ZERO and (_flat_distance_from(global_position + step * 0.35, goal_point) > keep_slack + 0.5 or _ahead_of_post(global_position + step * 0.35) > 0.5):
		if _attack_timer <= 0.0 and GameClock.msec() >= _cast_until and in_reach:
			_basic_attack(target)
		return Vector3.ZERO
	return step


## How much nearer keep_front than its post `p` is (0 with no front).
func _ahead_of_post(p: Vector3) -> float:
	if not keep_front.is_finite():
		return 0.0
	return maxf(0.0, _flat_distance_from(goal_point, keep_front) - _flat_distance_from(p, keep_front))


## A person sees the warning ring and walks out of it after a beat; sometimes does not.
func _dodge_area(delta: float) -> Vector3:
	if _frozen or GameClock.msec() < _cast_until:
		return Vector3.ZERO
	if _dangers.is_empty():
		_react_at = 0
		return Vector3.ZERO
	var now := GameClock.msec()
	_view()
	for i in _danger_at.size():
		if _danger_team[i] == team or now > _danger_until[i]:
			continue
		var from_center := global_position - _danger_at[i]
		from_center.y = 0.0
		if from_center.length() > _danger_reach[i]:
			continue
		if _react_at == 0:
			_react_at = now + randi_range(250, 480)
			_ignore_danger = randf() < 0.15
		if now < _react_at or _ignore_danger:
			return Vector3.ZERO
		_tick(delta)
		var away := from_center.normalized() if from_center.length() > 0.05 else Vector3(1, 0, 0)
		_yaw = lerp_angle(_yaw, atan2(away.x, away.z), 1.0 - exp(-10.0 * delta))
		visual.rotation.y = _yaw
		return away * float(rstats.speed)
	_react_at = 0
	return Vector3.ZERO


func _cast(skill: Dictionary, target: Node3D) -> void:
	var shape := String(skill.shape)
	if shape in ["burst", "blast"] and is_instance_valid(target):
		var at := target.global_position if shape == "blast" else global_position
		var wait := area_wait(_ranked(skill))
		_dangers.append({"center": Vector3(at.x, 0.0, at.z), "radius": float(skill.radius), "until": GameClock.msec() + int(wait * 1000.0) + 250, "team": team})
		if _dangers.size() > 40:
			_dangers = _dangers.filter(func(d): return GameClock.msec() <= int(d.until))
	super._cast(skill, target)


## A Dark Lord's Summon (recall) with a purpose: away from its own base (at the front,
## in the castle), it calls its party to it when a damage dealer has just come back
## at the base (no long run back in) or when two or more are far off (a rally
## before an assault). Never as a reflex. It only ever brings a mate (or the hero)
## nearer the castle's altar, the war's goal: one already as near as the caster or
## nearer (RALLY_AHEAD), on the altar, or holding the castle inside it stays where it
## is (a Dark Lord back from a fall at its camp outside never pulls the castle's
## defenders out to it: it walks back in itself).
const RALLY_FROM_BASE := 25.0
const RALLY_FAR := 15.0
const RALLY_AHEAD := 8.0
## The next Summon is the rally button's (รวมพล): the hero's war party to the hero.
var _summon_to_hero := false


## The Summon (recall) skill it knows, {} for none.
func summon_skill() -> Dictionary:
	for skill in usable():
		if (skill as Dictionary).get("fx", {}).has("recall"):
			return skill
	return {}


## The rally button (รวมพล, HUD), for a Dark Lord in the hero's war party: Summon now,
## the party to the hero. "" when it was cast, else why not (Thai).
func order_summon() -> String:
	var skill := summon_skill()
	if skill.is_empty():
		return "ยังไม่มีสกิล Summon"
	if _dead or duel_over:
		return "ล้มอยู่"
	_flush_cooldowns()
	var wait := float(cooldowns.get(skill.id, 0.0))
	if wait > 0.0:
		return "พร้อมในอีก %d วินาที" % ceili(wait)
	if mp < skill_mp(skill):
		return "มานาไม่พอ"
	_summon_to_hero = true
	_cast(skill, self)
	return ""


## The hero, when it is in this fighter's party, alive and far off: a rally takes it too.
func _rally_hero() -> bool:
	return in_hero_party() and _alive(hero) and _flat_distance(hero.global_position) >= RALLY_FAR and rally_moves(hero.global_position)


## Whether Summon may move one standing at `p`: only towards the castle's altar (from
## farther than the caster by RALLY_AHEAD), never off the altar, never one of the
## castle's holder out of the castle (the throne room hall) while the caster is outside.
func rally_moves(p: Vector3) -> bool:
	if siege == null or not is_instance_valid(siege):
		return true
	if SiegeArena.on_altar(p):
		return false
	if team == siege.castle_owner and SiegeArena.hall_rect().has_point(Vector2(p.x, p.z)) and not SiegeArena.hall_rect().has_point(Vector2(global_position.x, global_position.z)):
		return false
	return _altar_flat(p) > _altar_flat(global_position) + RALLY_AHEAD


static func _altar_flat(p: Vector3) -> float:
	return Vector2(p.x - SiegeArena.ALTAR.x, p.z - SiegeArena.ALTAR.z).length()


## Its party in the war (its whole team outside one), the hero never counted.
func _recall_targets() -> Array[GuildFighter]:
	var out: Array[GuildFighter] = []
	for node in _crew():
		var f := node as GuildFighter
		if f != null and f != self and _up(f) and GuildWarMatch.buff_reaches(self, f):
			out.append(f)
	return out


func rally_needed() -> bool:
	if _flat_distance(spawn_point) < RALLY_FROM_BASE:
		return false
	if _rally_hero():
		return true
	for ally in _recall_targets():
		if _flat_distance(ally.global_position) < RALLY_FAR or ally.capturing or not rally_moves(ally.global_position):
			continue
		# Anyone far off: one back at the base (no long run in) or out of the fight.
		return true
	return false


## Summon: the party appears round the caster, a flash where each left and arrived.
func _recall_party() -> void:
	var k := 0
	for ally in _recall_targets():
		if ally.capturing or not rally_moves(ally.global_position) or SacredSanctuary.holds(ally):
			continue
		var angle := _yaw + PI + (float(k) - 1.5) * 0.7
		var spot := global_position + Vector3(sin(angle), 0, cos(angle)) * 2.2
		VfxKit.flash(get_parent(), ally.global_position + Vector3(0, 1.0, 0), Color("b06bff"), 1.6)
		ally.global_position = spot + Vector3(0, 0.3, 0)
		ally.velocity = Vector3.ZERO
		VfxKit.flash(get_parent(), spot + Vector3(0, 1.0, 0), Color("ffd36b"), 1.8)
		k += 1
	# Its party in the war is the hero's: the hero comes too (MU style).
	if _rally_hero() and not SacredSanctuary.holds(hero):
		var angle := _yaw + PI + (float(k) - 1.5) * 0.7
		var spot := global_position + Vector3(sin(angle), 0, cos(angle)) * 2.2
		VfxKit.flash(get_parent(), hero.global_position + Vector3(0, 1.0, 0), Color("b06bff"), 1.6)
		hero.global_position = spot + Vector3(0, 0.3, 0)
		if hero is CharacterBody3D:
			(hero as CharacterBody3D).velocity = Vector3.ZERO
		VfxKit.flash(get_parent(), spot + Vector3(0, 1.0, 0), Color("ffd36b"), 1.8)
		Game.say("%s ใช้ Summon เรียกปาร์ตี้ไปรวมพล" % rival_name, &"info")
	VfxKit.shockwave(get_parent(), global_position + Vector3(0, 0.1, 0), Color("ffd36b"), 4.0)


## Second brain: the leader holding the altar drinks its potions there (the old brain
## stood on the count and never drank: it only drinks while it chases or falls back).
func _altar_potion(delta: float) -> void:
	if not smart2:
		return
	_think -= delta
	if _think <= 0.0:
		_think = 0.3
		_try_potion()


func _try_potion() -> bool:
	if not smart2:
		return super._try_potion()
	if _potions <= 0 or _potion_cd > 0.0 or hp_ratio() > (POTION_LEADER if is_leader else POTION_AT):
		return false
	_potions -= 1
	_potion_cd = 5.0
	_heal(0.35)
	BattleVfx.floating_text(get_parent(), top_point() + Vector3(0, 0.5, 0), "ดื่มยา!", Color("ff8a9a"), 0.9)
	AudioManager.play_sfx_at(global_position, &"heal", -4.0)
	return false


## A healer casts when an ally nearby is hurt, not only when it is; buffs are kept up
## (see _upkeep_score) and a song or team buff is worth a little more with teammates
## around to take it.
func _score(skill: Dictionary, shape: String, distance: float, own_ratio: float) -> float:
	var fx: Dictionary = skill.get("fx", {})
	if fx.has("recall"):
		return 9.5 if rally_needed() else 0.0
	var is_buff := shape == "self" and fx.get("buff") is Dictionary
	if CoilWard.is_skill(skill):
		# The coiled dragon goes up as the push meets (over every attack), never for one foe.
		return UPKEEP_SCORE + 4.0 if CoilWard.worth(self, _foes_around(global_position, CoilWard.REACH), false, _lowest_near(own_ratio)) else 0.0
	if SacredSanctuary.is_skill(skill):
		return 10.0 if SacredSanctuary.worth_casting(self, skill) else 0.0
	if LunarPhase.is_flip(skill):
		return LunarPhase.flip_score(self, _lowest_near(own_ratio))
	# The Priest's Prayer heals its caster alone: for its own low HP only.
	if BuffBook.is_own_heal(skill):
		return 10.0 if own_ratio < 0.55 else 0.0
	if shape == "self" and fx.has("heal"):
		var heal := 10.0 if _lowest_near(own_ratio) < 0.55 else 0.0
		# A heal that also buffs (Miracle, Godly Shield...) is kept up like any buff.
		return maxf(heal, _upkeep_score(skill, distance)) if is_buff else heal
	if is_buff:
		return _upkeep_score(skill, distance)
	var score := super._score(skill, shape, distance, own_ratio)
	if smart2 and score > 0.0 and _victim is CastleGate and _foes_around(global_position, GATE_SKILL_CLEAR) > 0:
		# Second brain: the gate waits while a foe is near (its cooldowns are for them).
		return 0.0
	if smart2 and score > 0.0 and fx.has("stun") and _victim != null and not (_victim is CastleGate) and not _stun_worth(_victim):
		score *= STUN_SPARE
	if score > 0.0 and _victim != null:
		# Stuns and taunts go first on the other guild's leader taking the altar (each one
		# holds it off the count).
		if (fx.has("stun") or fx.has("taunt")) and _victim is GuildFighter and not ((_victim as GuildFighter)._stun > 0.2 or (commander() != null and commander().cc_fresh(_victim))):
			if (_victim as GuildFighter).capturing:
				score += 6.0
		# Stuns take turns: one already holds the target (or the guild just stunned it),
		# so this one waits for the next opening.
		if fx.has("stun") and _victim is GuildFighter and ((_victim as GuildFighter)._stun > 0.2 or (commander() != null and commander().cc_fresh(_victim))):
			score *= 0.25
		# Everyone bursts the called target together.
		if _victim == focus and shape != "summon":
			score += 2.5
		# Its squad's rule: an area skill where the other guild stands thick.
		if clump_aware and (shape == "burst" or shape == "blast"):
			var at := _victim.global_position if shape == "blast" else global_position
			var caught := _foes_around(at, float(skill.get("radius", 3.0)) + 0.5)
			score += 1.2 * float(mini(caught, 5) - 1)
			if smart2 and caught <= 1 and not (_victim is CastleGate):
				score = maxf(0.1, score - AREA_SINGLE_PENALTY)
	return score


## Second brain: back in the fight from falling back at this share of HP (a potion on the
## way back brings most there; the old rule's RETURN_ABOVE kept them out longer).
const RETURN_ABOVE2 := 0.58
## Second brain: an enemy leader called as the guild's target is gone for from this many
## metres past its hold range (the old rule's 6: a leader waiting behind its front was out of
## everyone's reach until it stepped on the altar inside its guard).
const CALLED_LEADER_REACH := 16.0
## Second brain's focus fire: a target takes FOCUS_ROOM_MIN of the guild plus FOCUS_ROOM_HP
## more at full health before the extra ones look elsewhere.
const FOCUS_ROOM_MIN := 2
const FOCUS_ROOM_HP := 5
## Second brain: the leader drinks under this share of HP (the others from Rival.POTION_AT,
## half HP), so a potion is not lost unused in a fall.
const POTION_LEADER := 0.55
## Second brain: a healer heals an ally within heal reach under this share of its HP even
## with nobody to fight (_support_idle), looking again every SUPPORT_LOOK s.
const SUPPORT_HEAL_AT := 0.6
const SUPPORT_LOOK := 0.4
## A stun is kept for a priority foe (the one on the altar, a leader, a healer, a diving
## assassin) standing within STUN_SAVE_RADIUS: on anyone else it is worth STUN_SPARE of itself.
const STUN_SAVE_RADIUS := 14.0
const STUN_SPARE := 0.3
## An area skill that would catch only one foe gives way to a single-target one.
const AREA_SINGLE_PENALTY := 2.5
## No skill on a gate while a foe stands within this many metres (the gate waits).
const GATE_SKILL_CLEAR := 14.0


## With nobody to fight: a self heal (it reaches the allies round it) when one of them
## within heal reach is under SUPPORT_HEAL_AT. True when it cast.
func _support_idle(delta: float) -> bool:
	if not is_healer():
		return false
	_think -= delta
	if _think > 0.0 or GameClock.msec() < _cast_until:
		return false
	_think = SUPPORT_LOOK
	if _lowest_near(hp_ratio()) >= SUPPORT_HEAL_AT or not _take_think():
		return false
	_flush_cooldowns()
	for skill in usable():
		var fx: Dictionary = skill.get("fx", {})
		if String(skill.shape) != "self" or not fx.has("heal") or fx.has("recall"):
			continue
		if BuffBook.is_own_heal(skill) and hp_ratio() >= SUPPORT_HEAL_AT:
			continue
		if float(cooldowns.get(skill.id, 0.0)) > 0.0 or mp < skill_mp(skill):
			continue
		_cast(skill, self)
		return true
	return false


## Whether `t` is worth a stun now: the one taking the altar, a leader, a healer or an
## assassin of the other guild; or nobody of those stands within STUN_SAVE_RADIUS (then
## anyone is).
func _stun_worth(t: Node3D) -> bool:
	if t is GuildFighter:
		var g := t as GuildFighter
		if g.capturing or g.is_leader or g.is_healer() or g.fighter_class() == &"assassin":
			return true
	elif t == hero:
		return true
	if siege == null or not is_instance_valid(siege):
		return true
	var r2 := STUN_SAVE_RADIUS * STUN_SAVE_RADIUS
	for k in siege.leaders.size():
		var lead: Variant = siege.leaders[k]
		if k == team or lead == null or not is_instance_valid(lead) or not _up(lead):
			continue
		var p := (lead as Node3D).global_position
		if (p.x - global_position.x) * (p.x - global_position.x) + (p.z - global_position.z) * (p.z - global_position.z) < r2:
			return false
	return true


## How many of the other guilds stand within `radius` m of `at` (the frame's shared view).
func _foes_around(at: Vector3, radius: float) -> int:
	var n := 0
	var r2 := radius * radius
	for t in _foes():
		if _up(t):
			var p := (t as Node3D).global_position
			if (p.x - at.x) * (p.x - at.x) + (p.z - at.z) * (p.z - at.z) <= r2:
				n += 1
	return n


## The lowest HP share among the fighter and its teammates within heal reach.
func _lowest_near(own_ratio: float) -> float:
	var lowest := own_ratio
	for f in _crew():
		if f != self and _up(f) and _flat_distance((f as Node3D).global_position) < 9.0:
			lowest = minf(lowest, (f as GuildFighter).hp_ratio())
	if team == TEAM_ALLY and _alive(hero) and _flat_distance(hero.global_position) < 9.0 and "stats" in hero:
		lowest = minf(lowest, float(Game.profile.hp) / maxf(float(hero.stats.max_hp), 1.0))
	return lowest


## Buff upkeep: with the other guild within UPKEEP_RANGE a fighter recasts each of its
## buffs (self buffs, team buffs, songs) that is not running on it, before it swings.
## Rival's own rule scored a buff 6 (below nearly every attack, 3 + its multiplier, so
## a buff only went out while nothing was in reach), cast it only within 16 m, and not
## at all while ANY buff ran on the fighter (a party mate's buff blocked its own); heals
## that also buff were held back for a hurt ally. Both guilds share this rule. The score
## stands over the strongest attack's (SkillLadder's highest multiplier, 156).
const UPKEEP_RANGE := 25.0
const UPKEEP_SCORE := 200.0


func _upkeep_score(skill: Dictionary, distance: float) -> float:
	if distance > UPKEEP_RANGE or _buff_running(skill):
		return 0.0
	var buff: Dictionary = skill.fx.buff
	# The strongest first (a song by Rival._song_score's order); a team buff a little ahead
	# with the party around to take it.
	var score := UPKEEP_SCORE + (_song_score(skill) - 6.0 if BuffBook.is_song_skill(skill) else 0.01 * float(skill.get("level", 0)))
	# The class's signature buff (the Defender's เบ่งเลือด) always goes up first.
	if ClassData.is_signature(skill):
		score += 2.0
	if BuffBook.reaches_party(buff) and party_near(BUFF_REACH) >= 2:
		score += 0.5 if BuffBook.is_song_skill(skill) else 0.8
	return score


## Whether the buff of `skill` already runs on the fighter (its own or a party mate's
## cast): a song of its family plays, the same buff runs, or both of the fighter's own
## buff slots (BuffBook.own_limit: three for a Defender) are taken.
func _buff_running(skill: Dictionary) -> bool:
	# The buff icons (BuffBook) keep the wall clock, as the hero's do.
	var now := Time.get_ticks_msec()
	var entries := _buff_art.buffs
	if BuffBook.is_song_skill(skill):
		return not BuffBook.song_to_replace(entries, BuffBook.skill_song_family(skill), now).is_empty()
	var id := String(skill.id)
	if BuffBook.contains(entries, id, false, now) or BuffBook.contains(entries, id, true, now):
		return true
	return BuffBook.group_count(entries, false, now) >= BuffBook.own_limit(member.get("class", ""))


## Whether the fighter may use `skill` at all (it is on its bar: Rival.usable).
func _knows(skill: Dictionary) -> bool:
	return usable().any(func(s): return String(s.id) == String(skill.id))


## The team-buff button (บัฟทีม): every buff skill it knows that is off cooldown and
## affordable goes out now, through the normal cast (effects, MP, cooldowns), wherever
## the fighter stands; a self heal too when it or a party mate near is hurt. Returns
## how many skills it cast.
func cast_team_buffs() -> int:
	if _dead or duel_over:
		return 0
	var cast := 0
	_flush_cooldowns()
	var hurt := _lowest_near(hp_ratio()) < 0.9
	for skill in usable():
		var fx: Dictionary = skill.get("fx", {})
		if String(skill.shape) != "self" or fx.has("recall"):
			continue
		if not (fx.get("buff") is Dictionary or (fx.has("heal") and hurt)):
			continue
		if BuffBook.is_own_heal(skill) and hp_ratio() >= 0.55:
			continue
		if SacredSanctuary.is_skill(skill) and not hurt:
			continue
		if LunarPhase.is_flip(skill) and not LunarPhase.wants_flip(self, _lowest_near(hp_ratio())):
			continue
		if float(cooldowns.get(skill.id, 0.0)) > 0.0 or mp < skill_mp(skill):
			continue
		_cast(skill, self)
		cast += 1
	return cast


func _run_to(point: Vector3, delta: float) -> Vector3:
	_tick(delta)
	var to := point - global_position
	to.y = 0.0
	if to.length_squared() > 0.01:
		_yaw = lerp_angle(_yaw, atan2(to.x, to.z), 1.0 - exp(-10.0 * delta))
		visual.rotation.y = _yaw
	if GameClock.msec() < _cast_until or to.length() < 1.0:
		return Vector3.ZERO
	return to.normalized() * float(rstats.speed)


## Low on health: run home, drink if possible, heal in the base, then return.
func _fall_back(delta: float) -> Vector3:
	_tick(delta)
	var back := spawn_point
	if rear_point.is_finite() and _rear_wait < REAR_WAIT_MAX:
		back = rear_point
		# (Second brain: the wait runs from the moment it falls back, so one at a rear
		# point that moves with its guild goes home in the end, not loiters hurt.)
		if _flat_distance(rear_point) < 4.0 or (smart2 and GuildWarDoctrine.trial.has("bodyrear")):
			_rear_wait += delta
	var to := SiegeArena.route(global_position, back) - global_position
	to.y = 0.0
	if to.length_squared() > 0.01:
		_yaw = lerp_angle(_yaw, atan2(to.x, to.z), 1.0 - exp(-10.0 * delta))
		visual.rotation.y = _yaw
	_think -= delta
	if _think <= 0.0:
		_think = 0.3
		_try_potion()
	if GameClock.msec() < _cast_until or to.length() < 2.0:
		return Vector3.ZERO
	return to.normalized() * float(rstats.speed) * 1.05


## With nobody to fight it walks to its post: the front gate, round the altar, or (the
## one sent) onto the altar, the way round the moat and through the broken gates.
func _wander(delta: float) -> Vector3:
	return _wander_on(delta) * _pace()


func _wander_on(delta: float) -> Vector3:
	# During the countdown everybody holds their mark.
	if capturing and not _frozen and smart2:
		_tick(delta)
		_altar_potion(delta)
		return Vector3.ZERO
	if _frozen or capturing:
		return Vector3.ZERO
	if capture_role:
		return _run_to(SiegeArena.route(global_position, SiegeArena.ALTAR), delta)
	_tick(delta)
	# Second brain: a healer with nobody in reach still heals the hurt round it (the old
	# rule healed only while it had someone to fight).
	if smart2 and _support_idle(delta):
		return Vector3.ZERO
	var way := SiegeArena.route(global_position, goal_point)
	var to := way - global_position
	to.y = 0.0
	# The leader keeping behind its guild goes right to its post, at its full pace (it
	# comes back from ahead of them; stopping short would leave it ahead).
	if _flat_distance(goal_point) < (1.0 if keep_back else 2.5):
		return Vector3.ZERO
	_yaw = lerp_angle(_yaw, atan2(to.x, to.z), 1.0 - exp(-10.0 * delta))
	visual.rotation.y = _yaw
	return to.normalized() * float(rstats.speed) * (1.0 if keep_back else 0.9)


# ---------------------------------------------------------------------------
# Riding (MountData, MountVisual): the same seated riding as the hero and world players
# ---------------------------------------------------------------------------

## The mount its profile has active and owns ("" for none, or in a field without riding).
func _owned_mount() -> String:
	var id := String(_profile.get("mount", ""))
	var owned: Variant = _profile.get("mounts", {})
	if not MountData.exists(id) or not owned is Dictionary or int((owned as Dictionary).get(id, 0)) <= 0:
		return ""
	var field := get_parent()
	if field is Zone and not MountData.zone_allows((field as Zone).data):
		return ""
	return id


func is_riding() -> bool:
	return mount != null


## Gets on its mount (nothing without one, or while down). The mount sits under the
## turning model (RivalVisual), so it is drawn, culled and turned with the rider.
func ride(_quiet := false) -> bool:
	if mount != null:
		return true
	if ride_id == "" or _dead or WalkingFort.of(self) != null or WarGod.active(self) or _rv == null or not is_instance_valid(_rv.hero_visual):
		return false
	# Merged build: a field of riders draws a few dozen meshes each, not eighty.
	mount = MountVisual.mount_up(self, _rv, _rv.hero_visual, ride_id, 0.0, _spare_mount, true)
	_spare_mount = null
	var hv := _rv.hero_visual
	mount.lod_step = hv.anim_lod
	mount.set_far(hv.anim_lod >= 2)
	# Only its blob shadow: a real one would draw every mount of the field again.
	mount.set_shadows(false)
	_seat(0.0)
	return true


## Back on foot (a fall).
func dismount() -> void:
	if mount == null:
		return
	MountVisual.step_down(self, mount, model(), false, true)
	_spare_mount = mount
	mount = null
	_raise_tags(0.0)


## Its pace: the mount's speed bonus while riding (MountData.speed_bonus, as for the hero).
func _pace() -> float:
	return 1.0 + MountData.speed_bonus(mount.id) if mount != null else 1.0


## A riding frame (MountVisual.carry): the mount gallops with its speed, the rider sits
## on the saddle in its ready stance; attacks and skills play over it.
func _seat(speed: float) -> void:
	var hv := model()
	if hv == null:
		return
	# The mount turns with the model (it is its child): no turn of its own.
	_raise_tags(MountVisual.carry(mount, hv, 0.0, speed, float(rstats.speed) * _pace(), "Idle"))


## The name, HP bar, alert and the leader's crown ride up with the seat.
func _raise_tags(lift: float) -> void:
	if is_equal_approx(lift, _lift):
		return
	_lift = lift
	if _label != null:
		_label.position.y = _label_y + lift
	if _bar != null:
		_bar.position.y = _bar_y + lift
	if _alert != null:
		_alert.position.y = _alert_y + lift
	if is_leader:
		LeaderMark.raise(self, lift)


func hit_point() -> Vector3:
	return super.hit_point() + Vector3(0, _lift, 0)


func top_point() -> Vector3:
	return super.top_point() + Vector3(0, _lift, 0)


func _animate(horizontal: Vector3, delta: float, chase: Node3D) -> void:
	if mount == null:
		super._animate(horizontal, delta, chase)
		return
	if horizontal.length() > 0.25 and chase == null:
		_yaw = lerp_angle(_yaw, atan2(horizontal.x, horizontal.z), 1.0 - exp(-7.0 * delta))
		visual.rotation.y = _yaw
	_seat(horizontal.length())


# ---------------------------------------------------------------------------
# Team play: heals and buffs reach the allies like the hero's do
# ---------------------------------------------------------------------------

## HP this fighter's heals gave back, itself and its allies (a war's measure for tools).
var healed := 0

func _heal(fraction: float) -> void:
	var before := hp
	super._heal(fraction)
	healed += maxi(0, hp - before)
	for ally in _teammates():
		if _flat_distance(ally.global_position) < 9.0:
			if ally is GuildFighter:
				healed += (ally as GuildFighter).heal_fraction(fraction * 0.6)
			elif ally.has_method("receive_heal"):
				ally.receive_heal(fraction * 0.6)


## Heals a share of the max HP; returns the HP given back.
func heal_fraction(fraction: float) -> int:
	if _dead:
		return 0
	var before := hp
	hp = mini(max_hp, hp + int(float(max_hp) * fraction * AscendBuffsB.heal_mult(self)))
	_bar.set_ratio(float(hp) / float(max_hp))
	if hp > before:
		VfxKit.heal(get_parent(), global_position)
		BattleVfx.floating_text(get_parent(), top_point(), "+%d" % (hp - before), Color("6dff9a"), 0.9)
	return hp - before


func receive_heal(fraction: float) -> void:
	heal_fraction(fraction)


func receive_party_buff(buff: Dictionary, color: Color, label := "", skill_id := "") -> void:
	if _dead:
		return
	_atk_boost = maxf(_atk_boost, 1.0 + float(buff.get("atk", 0.0)))
	_def_boost = maxf(_def_boost, 1.0 + float(buff.get("def", 0.0)))
	_sync_def()
	_buff_until = maxf(_buff_until, GameClock.msec() * 0.001 + minf(float(buff.get("secs", 20.0)), 30.0))
	var display := buff.duplicate()
	display.secs = minf(float(buff.get("secs", 20.0)), 30.0)
	_buff_art.add(display, color, label, true, skill_id)


func _resolve(skill: Dictionary, target: Node3D, aim: Vector3) -> void:
	super._resolve(skill, target, aim)
	if skill.get("fx", {}).has("recall"):
		if _summon_to_hero and is_instance_valid(hero) and hero.has_method("recall_party"):
			hero.recall_party()
		else:
			_recall_party()
		_summon_to_hero = false
	if String(skill.shape) == "self" and skill.get("fx", {}).has("buff"):
		# The party-buff rule (BuffBook.reaches_party): only a Priest's or a Bard's buff and
		# เบ่งเลือด (its max HP: BuffBook.party_part) reach the fighter's mates; any other
		# class's buff (and a stance) stays on the fighter who cast it.
		if not BuffBook.reaches_party(skill.fx.buff):
			return
		## ★500 buffs (AscendBuffsB): a song under aria_of_eternity, aegis_of_eternity's guardian.
		var buff := BuffBook.party_part(AscendBuffsB.cast_buff(self, _buff_art.buffs, skill.fx.buff))
		for ally in _teammates():
			if _flat_distance(ally.global_position) > BUFF_REACH and not buff.has("bond"):
				continue
			# In a war a buff stays inside the caster's party.
			if not GuildWarMatch.buff_reaches(self, ally):
				continue
			if ally.has_method("receive_party_buff"):
				ally.receive_party_buff(buff, skill.color, String(skill.name), String(skill.id))
			elif ally == hero and ally.has_method("receive_buff") and (BuffBook.is_song(buff) or GuildWarMatch.in_war()):
				# A song of our guild's Bard reaches the hero too (never over the hero's own
				# song), and in a war any buff of the hero's party, for at most 30 s like any fighter's buff.
				if BuffBook.is_song(buff) and _hero_own_song():
					continue
				var shared := buff.duplicate()
				shared["secs"] = minf(float(buff.get("secs", 20.0)), 30.0)
				ally.receive_buff(shared, skill.color, String(skill.name), true, String(skill.id))


## Whether the hero plays its own song (a Bard): an AI fighter never sings over it.
func _hero_own_song() -> bool:
	if not hero.has_method("song_entry"):
		return false
	var song: Dictionary = hero.song_entry()
	return not song.is_empty() and not bool(song.get("ally", false))


## A strike at `victim` (scale, the hero's burst cap and marks are in Rival._hit).
func _hit(victim: Node3D, mult: float, color: Color, fx := {}) -> void:
	var was_alive := _alive(victim)
	dbg.hits_out += 1
	super._hit(victim, mult, color, fx)
	# A stunning skill stuns another player too (Mob.apply_stun: shorter on a player),
	# one stun at a time; the guild remembers it (staggered stuns).
	if fx.has("stun") and victim is GuildFighter and _alive(victim):
		var foe := victim as GuildFighter
		if foe._stun <= 0.0 and not foe.under_guard():
			foe.apply_stun(float(fx.stun))
			var chief := commander()
			if chief != null:
				chief.note_cc(foe, float(fx.stun) * 0.4)
	if was_alive and victim == hero and not _alive(victim):
		slew_hero.emit(self)


## The war never ends a fighter's life for good: no EXP, gold or loot, nothing to free.
func _vanish() -> void:
	pass
