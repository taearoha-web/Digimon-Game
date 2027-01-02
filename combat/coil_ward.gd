class_name CoilWard
extends RefCounted
## The protection of มังกรขดพิทักษ์ (the Defender's Chatur skill, combat/chatur_ult/
## chatur_four_guardians.gd): who the coiled dragon guards, and what it keeps off them.
##
##   the wall    WALL s: what monsters and bosses deal is nothing at all; what a player deals
##               (hero, rival, guild fighter, online opponent, their summons) is cut to
##               PLAYER_KEEP.
##   the guard   GUARD s more: everything is cut to GUARD_KEEP.
##
## It is a factor of its own, after the victim's DEF, the trial guardian's floor and the
## party's roles and before its shields. Together with the victim's other cuts (roles, mantra
## rings, guard buffs, the Warrior's set) it never takes off more than WALL_CAP / GUARD_CAP:
## the others count first, the dragon only fills up to the cap. Two dragons never stack: the
## stronger one counts.
##
## Who is guarded is settled at the cast (team_of) and stays with them wherever they go. Each
## carries an entry {"coil": id} among its buffs (the HUD shows its time); "overheal" keeps it
## out of the buff slots (BuffBook: it evicts nothing and nothing evicts it). A body is
## guarded while it has that entry AND the dragon lives: a fall drops the entry, the dragon's
## end (time, its caster's fall, a map change) drops them all.

const SKILL := "chatur_four_guardians"
const WALL := 5.0
const GUARD := 15.0
const SECS := WALL + GUARD
## Metres round the caster at the cast.
const REACH := 14.0
const PLAYER_KEEP := 0.2
const GUARD_KEEP := 0.5
const WALL_CAP := 0.8
const GUARD_CAP := 0.75
## An AI (and the hero's auto) casts it with this many foes on the team, or one that hurts.
const PACK := 3
const HURT := 0.5
const WORD := "ป้องกัน"
const JADE := Color("7dffc4")

## Up while a real player's blow from the network is dealt, whoever stands for them here (the
## maze may know no body for them): it is a player's, not the world's.
static var real_hit := false
static var _live: Array[CoilWard] = []
static var _next := 1

var id := 0
var clock := 0.0
var ended := false
## Another real player's (picture): it guards nobody here.
var cosmetic := false
## Instance id -> WeakRef of each guarded body.
var members := {}
## The skill's node: it dies, the protection dies.
var owner_ref: WeakRef
## Called as (victim, source, blocked) for every blow on a guarded body.
var on_blow := Callable()

var _sync_in := 0.0
var _word_at := {}


# ---------------------------------------------------------------------------
# Its life (the skill's node drives it)
# ---------------------------------------------------------------------------

static func raise(owner: Node, caster: Node3D, by_hero: bool, label: String) -> CoilWard:
	var ward := CoilWard.new()
	ward.id = _next
	_next += 1
	ward.owner_ref = weakref(owner)
	_live.append(ward)
	for member in team_of(caster, by_hero):
		ward.members[member.get_instance_id()] = weakref(member)
		_give(member, {"coil": ward.id, "secs": SECS, "overheal": true, "team": true}, label, member != caster)
	return ward


## Another real player's (ChaturGhost): the small shields circle [param caster], its own game
## keeps the rules.
static func picture(owner: Node, caster: Node3D) -> CoilWard:
	var ward := CoilWard.new()
	ward.cosmetic = true
	ward.owner_ref = weakref(owner)
	ward.members[caster.get_instance_id()] = weakref(caster)
	return ward


func tick(delta: float) -> void:
	if ended:
		return
	clock += delta
	if clock >= SECS:
		end()
		return
	if cosmetic:
		return
	# The entries count on the wall clock, the dragon on the game's (hit-stop, a slow frame).
	_sync_in -= delta
	if _sync_in <= 0.0:
		_sync_in = 0.25
		var until := Time.get_ticks_msec() + int((SECS - clock) * 1000.0)
		for ref: WeakRef in members.values():
			var entry := entry_of(ref.get_ref(), id)
			if not entry.is_empty():
				entry["until"] = until


func end() -> void:
	if ended:
		return
	ended = true
	_live.erase(self)
	on_blow = Callable()
	for ref: WeakRef in members.values():
		_take(ref.get_ref(), id)
	members.clear()


func holds() -> bool:
	return not ended and clock < SECS and owner_ref != null and is_instance_valid(owner_ref.get_ref())


func walled() -> bool:
	return clock < WALL


func covers(unit: Variant) -> bool:
	if unit == null or not is_instance_valid(unit) or not members.has((unit as Object).get_instance_id()):
		return false
	return cosmetic or unit is SummonMob or not entry_of(unit, id).is_empty()


## The guarded still standing.
func guarded() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for ref: WeakRef in members.values():
		var unit := ref.get_ref() as Node3D
		if unit != null and unit.is_inside_tree() and covers(unit) and not (unit.has_method("is_dead") and unit.is_dead()):
			out.append(unit)
	return out


# ---------------------------------------------------------------------------
# The blows (Hero, Companion, Rival, GuildFighter, Summon, Pet, SummonMob, dark fire)
# ---------------------------------------------------------------------------

## The dragon that guards [param unit]: the one still walling first, then the freshest.
static func over(unit: Variant) -> CoilWard:
	var best: CoilWard = null
	for ward in _live:
		if ward.holds() and ward.covers(unit) and (best == null or ward.clock < best.clock):
			best = ward
	return best


## A blow is about to land: true when the wall lets nothing of it through (a monster's, in
## the first WALL seconds). Told to the dragon either way.
static func blocks(unit: Node, source: Node) -> bool:
	if _live.is_empty():
		return false
	var ward := over(unit)
	if ward == null:
		return false
	var nothing := ward.walled() and not from_player(unit, source)
	if ward.on_blow.is_valid():
		ward.on_blow.call(unit, source, nothing)
	if nothing:
		ward._say(unit as Node3D)
	return nothing


## [param amount] (after DEF and the party's roles) as the dragon lets it through.
## [param entries] and [param own]: the victim's guard buffs and its own guard, which still
## come after it (BuffBook.absorb); [param rest] what any other cut leaves (1 none).
static func soften(unit: Node, amount: int, source: Node, entries: Array = [], own := 0.0, rest := 1.0) -> int:
	if _live.is_empty():
		return amount
	var ward := over(unit)
	if ward == null:
		return amount
	var others := clampf(ClassRoles.taken(unit) * MuayThai.ring_guard(unit) * (1.0 - BuffBook.guard_cut(entries, own)) * rest, 0.01, 1.0)
	return maxi(1, int(ceil(float(amount) * ward.keep(from_player(unit, source), others))))


## What the dragon lets through of a blow the victim's other cuts bring down to
## [param others] of itself: its own share, stopped at the cap both make together.
func keep(player: bool, others := 1.0) -> float:
	var share := GUARD_KEEP
	var cap := GUARD_CAP
	if walled():
		if not player:
			return 0.0
		share = PLAYER_KEEP
		cap = WALL_CAP
	return minf(1.0, maxf(share, (1.0 - cap) / others))


## A burn (the dark fire, a mark that ticks): it was a player who lit it.
static func burn(unit: Node, amount: int) -> int:
	if _live.is_empty():
		return amount
	var ward := over(unit)
	return amount if ward == null else maxi(1, int(ceil(float(amount) * ward.keep(true))))


## Whether a player is behind the blow. An AI player struck by nobody known was struck by a
## player (nothing else reaches it); a member of the hero's team by the world.
static func from_player(unit: Variant, source: Variant) -> bool:
	if real_hit:
		return true
	if source == null or not is_instance_valid(source):
		return unit is Rival or unit is SummonMob
	if source is Mob:
		return source is Rival or source is PvpProxy or source is SummonMob
	return true


## "ป้องกัน" over a body that let nothing through, now and then.
func _say(unit: Node3D) -> void:
	var now := Time.get_ticks_msec()
	var key := unit.get_instance_id()
	if now < int(_word_at.get(key, 0)) or not unit.is_inside_tree():
		return
	_word_at[key] = now + 900
	BattleVfx.floating_text(unit.get_parent(), unit.global_position + Vector3(0, 2.5, 0), WORD, JADE, 0.8)


# ---------------------------------------------------------------------------
# Who, and their entries
# ---------------------------------------------------------------------------

## The team a cast reaches (within REACH m): the hero's and a party member's the whole party,
## companions, pets and summons; a world player's its own party; a rival's itself and its
## summons; in a guild war the caster's party alone (GuildWarMatch.buff_reaches).
static func team_of(caster: Node3D, by_hero: bool) -> Array[Node3D]:
	var pool: Array = [caster]
	if by_hero:
		if caster is Companion and not caster.is_in_group("companions"):
			if caster is FieldPlayer:
				pool.append_array((caster as FieldPlayer).mates())
			pool.append_array((caster as Companion)._summons)
		else:
			var tree := caster.get_tree()
			if caster is Companion:
				pool.append((caster as Companion).hero)
			pool.append_array(tree.get_nodes_in_group("companions"))
			pool.append_array(tree.get_nodes_in_group("summons"))
	elif caster is GuildFighter:
		var fighter := caster as GuildFighter
		pool.append_array(caster.get_tree().get_nodes_in_group("gw_team%d" % fighter.team))
		if fighter.team == GuildFighter.TEAM_ALLY:
			pool.append(fighter.hero)
			pool.append_array(caster.get_tree().get_nodes_in_group("summons"))
	elif caster is Rival:
		pool.append_array((caster as Rival)._summons)
	var out: Array[Node3D] = []
	for node: Variant in pool:
		if node == null or not is_instance_valid(node) or not (node is Node3D) or node in out:
			continue
		var body := node as Node3D
		if not body.is_inside_tree() or (body.has_method("is_dead") and body.is_dead()):
			continue
		if body != caster and (Vector2(body.global_position.x - caster.global_position.x, body.global_position.z - caster.global_position.z).length() > REACH or not GuildWarMatch.buff_reaches(caster, body)):
			continue
		out.append(body)
	return out


static func is_skill(skill: Dictionary) -> bool:
	return String(skill.get("id", "")) == SKILL


## Whether an AI (or the hero's auto) should call the dragon now: no other guards it, and
## the fight is worth it: a boss, PACK foes on the team, or a foe and somebody badly hurt.
static func worth(caster: Node3D, foes: int, boss: bool, lowest: float) -> bool:
	if foes <= 0 or over(caster) != null:
		return false
	return boss or foes >= PACK or lowest < HURT


static func entry_of(unit: Variant, ward_id: int) -> Dictionary:
	for buff: Dictionary in AscendBuffsB.entries(unit):
		if int(buff.get("coil", 0)) == ward_id:
			return buff
	return {}


static func _book(unit: Variant) -> BuffBook:
	if unit is Rival:
		return (unit as Rival)._buff_art
	if unit is Companion:
		return (unit as Companion)._book
	return (unit as Summon)._book if unit is Summon else null


static func _give(unit: Node3D, data: Dictionary, label: String, ally: bool) -> void:
	if unit is Hero:
		(unit as Hero)._buffs = BuffBook.insert((unit as Hero)._buffs, data, JADE, label, ally, SKILL)
	elif _book(unit) != null:
		_book(unit).add(data, JADE, label, ally, SKILL)


static func _take(unit: Variant, ward_id: int) -> void:
	if unit == null or not is_instance_valid(unit):
		return
	if unit is Hero:
		(unit as Hero)._buffs = (unit as Hero)._buffs.filter(func(b): return int(b.get("coil", 0)) != ward_id)
	elif _book(unit) != null:
		_book(unit).buffs = _book(unit).buffs.filter(func(b): return int(b.get("coil", 0)) != ward_id)
