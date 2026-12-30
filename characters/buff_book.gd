class_name BuffBook
extends RefCounted
## Timed buffs on a companion or a summon: keeps the list, adds up their effect
## and shows / removes their lasting auras (see BuffAura). The hero keeps its own
## list in Hero because its stats are rebuilt from it.

var buffs: Array[Dictionary] = []
var auras: Dictionary = {} # kind -> BuffAura
## What tick last synced: the list, the life and the aura count.
var _synced: Array = []
var _synced_alive := false
var _synced_auras := -1


## Own buffs: three slots (one more replaces the oldest), as many as the bar has buff slots;
## more for the classes in OWN_LIMITS. Buffs from friends have no limit: every friend's
## buff is kept (each skill once, a recast refreshes it).
const GROUP_LIMIT := 3
## The Defender keeps four. The Priest and the Summoner can cast more than the bar's three
## buff slots hold: their heals that also buff (Prayer, Miracle; Life Bloom) sit among the
## attacks (ClassData.in_buff_slot), so a heal never pushes out one of the three.
const OWN_LIMITS := {&"defender": 4, &"priest": 5, &"summoner": 4}


## How many of its own buffs a class keeps at once.
static func own_limit(cls: Variant) -> int:
	return int(OWN_LIMITS.get(StringName(str(cls)), GROUP_LIMIT))


## Songs (the Bard's, "song" in the buff) keep slots of their own: two per
## recipient, whoever sang them, one per family (SONG_FAMILIES): an attack song and a
## ward song (defence, guard, shield; the healing songs) play together, two attack songs
## never stack: a new song takes over from the one of its own family. The same song sung
## again refreshes itself; a song never takes, evicts or loses one of the two self + two
## ally slots.
const SONG_LIMIT := 2
const SONG_FAMILIES := ["attack", "ward"]

## Each recipient has independent self / ally queues, oldest first. A multi-stat
## skill occupies ONE slot. Recasting refreshes and makes that skill newest.
static func identity(buff: Dictionary) -> String:
	return String(buff.get("skill_id", buff.get("name", "")))

static func is_song(buff: Dictionary) -> bool:
	return bool(buff.get("song", false))

## A stance (the Bard's Virtuoso, the Muay Thai rituals): it stays on its caster and is
## never shared, not even with the caster's own summons; its heal is the caster's too.
static func is_self_only(buff: Dictionary) -> bool:
	return bool(buff.get("self_only", false))

## A heal of the caster's own (the Priest's Prayer): kept to its caster like a stance, but a
## heal first: auto and the AI save it for their own low HP, not to keep its buff up.
static func is_own_heal(skill: Dictionary) -> bool:
	return bool(skill.get("own_heal", false))

## The party-buff rule: a buff reaches the caster's party only when it is the Priest's or
## the Bard's (songs too) or the Defender's เบ่งเลือด: ClassData marks those "team"
## (ClassData.PARTY_BUFF_CLASSES / PARTY_BUFF_SKILLS). Every other class's buff (the
## Warrior's, Iron Wall, the Dark Lord's commands, the Muay Thai rituals...) buffs its
## caster only, and its own summons (they are part of the caster's kit). Heals are no
## buffs: a skill's heal follows its own rules (a stance keeps it to its caster).
static func reaches_party(buff: Dictionary) -> bool:
	return not is_self_only(buff) and (bool(buff.get("team", false)) or is_song(buff))


## The Dark Lord's merged form (RavenForm, "form" in the buff): a state its caster is in, with
## a place of its own. Like a song it never takes, evicts or loses one of the own slots.
static func is_form(buff: Dictionary) -> bool:
	return bool(buff.get("form", false))


static func is_ascend(buff: Dictionary) -> bool:
	return bool(buff.get("ascend", false))


## What of [param buff] reaches the party: a buff naming "party" keys (เบ่งเลือด: only its
## max HP) shares just those and its duration; any other buff is shared whole.
static func party_part(buff: Dictionary) -> Dictionary:
	if not buff.get("party") is Array:
		return buff
	var keys: Array = buff.party
	var out := {}
	for key in buff:
		if key in keys or key in ["secs", "song", "team", "name", "skill_id", "party"]:
			out[key] = buff[key]
	return out

static func is_song_skill(skill: Dictionary) -> bool:
	var fx: Variant = skill.get("fx")
	return fx is Dictionary and (fx as Dictionary).get("buff") is Dictionary and is_song(fx.buff)

## A song's family: "ward" when it guards (defence, damage cut, shield), else "attack".
static func song_family(buff: Dictionary) -> String:
	for key in ["def", "guard", "shield"]:
		if float(buff.get(key, 0.0)) > 0.0:
			return "ward"
	return "attack"


## The family of a song skill ("" for anything else).
static func skill_song_family(skill: Dictionary) -> String:
	return song_family(skill.fx.buff) if is_song_skill(skill) else ""


## The songs still playing on a recipient, oldest first.
static func songs_of(entries: Array, now := -1) -> Array:
	if now < 0:
		now = Time.get_ticks_msec()
	var out: Array = []
	for buff in entries:
		if int(buff.until) > now and is_song(buff):
			out.append(buff)
	return out

## The newest song still playing on a recipient, or {}.
static func song_of(entries: Array, now := -1) -> Dictionary:
	var list := songs_of(entries, now)
	return {} if list.is_empty() else list[-1]

## Seconds left of song `id` on a recipient (0 when it is not playing).
static func song_left_of(entries: Array, id: String, now := -1) -> float:
	if now < 0:
		now = Time.get_ticks_msec()
	for buff in songs_of(entries, now):
		if identity(buff) == id:
			return (float(buff.until) - float(now)) / 1000.0
	return 0.0

## Whether a song slot is free on a recipient.
static func song_slot_free(entries: Array, now := -1) -> bool:
	return songs_of(entries, now).size() < SONG_LIMIT

## The song a new one would take over from: the one of `family` playing ({} when that
## family's slot is free); without a family, the oldest song once both slots are taken.
static func song_to_replace(entries: Array, family := "", now := -1) -> Dictionary:
	var list := songs_of(entries, now)
	if family != "":
		for buff in list:
			if song_family(buff) == family:
				return buff
		return {}
	return {} if list.size() < SONG_LIMIT else list[0]

## Seconds left of the song playing on a recipient (0 without one).
static func song_left(entries: Array, now := -1) -> float:
	if now < 0:
		now = Time.get_ticks_msec()
	var song := song_of(entries, now)
	return 0.0 if song.is_empty() else (float(song.until) - float(now)) / 1000.0

## A song with every number (not its length) raised by [param factor] (the Bard's star set).
static func boost_song(buff: Dictionary, factor: float) -> Dictionary:
	var out := buff.duplicate()
	for key in out:
		if key != "secs" and (out[key] is float or out[key] is int):
			out[key] = float(out[key]) * factor
	return out

static func group_count(entries: Array, ally: bool, now := -1) -> int:
	if now < 0:
		now = Time.get_ticks_msec()
	var count := 0
	for buff in entries:
		if int(buff.until) > now and bool(buff.get("ally", false)) == ally and not bool(buff.get("overheal", false)) and not is_song(buff) and not is_form(buff):
			count += 1
	return count

static func contains(entries: Array, id: String, ally: bool, now := -1) -> bool:
	if now < 0:
		now = Time.get_ticks_msec()
	for buff in entries:
		if int(buff.until) > now and bool(buff.get("ally", false)) == ally and identity(buff) == id:
			return true
	return false

static func insert(entries: Array, data: Dictionary, color: Color, label: String, ally := false, skill_id := "", now := -1, limit := GROUP_LIMIT) -> Array[Dictionary]:
	if now < 0:
		now = Time.get_ticks_msec()
	var id := skill_id if not skill_id.is_empty() else label
	var next: Array[Dictionary] = []
	for entry in entries:
		if int(entry.until) > now and not (bool(entry.get("ally", false)) == ally and identity(entry) == id):
			next.append(entry)
	if is_song(data):
		# One song per family: the same song sung again (by anyone) refreshes itself and a
		# new song takes over from the one of its family; the limit is a safety net.
		var family := song_family(data)
		next = next.filter(func(b): return not (is_song(b) and (identity(b) == id or song_family(b) == family)))
		var songs := next.filter(func(b): return is_song(b)).size()
		while songs >= SONG_LIMIT:
			for i in next.size():
				if is_song(next[i]):
					next.remove_at(i)
					break
			songs -= 1
	else:
		while not ally and group_count(next, ally, now) >= limit and not bool(data.get("overheal", false)) and not is_form(data):
			var gave_way := false
			for i in next.size():
				if bool(next[i].get("ally", false)) == ally and not bool(next[i].get("overheal", false)) and not is_song(next[i]) and not is_form(next[i]) and not is_ascend(next[i]):
					next.remove_at(i)
					gave_way = true
					break
			if not gave_way:
				break
	var buff := data.duplicate(true)
	buff.merge({"until": now + int(float(data.get("secs", 10.0)) * 1000.0),
		"total": float(data.get("secs", 10.0)), "name": label, "skill_id": id,
		"ally": ally, "color": color}, true)
	next.append(buff)
	return next

func add(data: Dictionary, color: Color, label := "", ally := true, skill_id := "", limit := GROUP_LIMIT) -> void:
	buffs = insert(buffs, data, color, label, ally, skill_id, -1, limit)


## Sum of one effect ("atk", "def", "speed", "crit") over the buffs still running.
func total(key: String) -> float:
	# Asked every frame (speed) and every hit: no list is built (same sum as stack()).
	if buffs.is_empty():
		return 0.0
	var now := Time.get_ticks_msec()
	var best := 0.0
	var sum := 0.0
	for buff in buffs:
		if int(buff.until) > now:
			var v := float(buff.get(key, 0.0))
			best = maxf(best, v)
			sum += maxf(v, 0.0)
	return best + 0.25 * (sum - best)


## Buffs of one stat don't simply add up: the strongest counts in full, every
## other one adds a quarter of its value (four attack buffs: x2.1, not x3.3).
static func stack(values: Array) -> float:
	var best := 0.0
	var sum := 0.0
	for v in values:
		best = maxf(best, float(v))
		sum += maxf(float(v), 0.0)
	return best + 0.25 * (sum - best)


## Drops expired buffs and keeps the auras in step. [param top] returns the
## height of the body (called only when an aura has to be created).
func tick(host: Node3D, alive: bool, top: Callable) -> void:
	if buffs.is_empty() and auras.is_empty():
		return
	var now := Time.get_ticks_msec()
	# Nothing changed since the last look (the same list, nothing expired, the same
	# life and auras): the auras are in step already. Every buffed body asks every
	# frame, and the sync builds keys and lists.
	if is_same(buffs, _synced) and alive == _synced_alive and auras.size() == _synced_auras:
		var expired := false
		for b in buffs:
			if int(b.until) <= now:
				expired = true
				break
		if not expired:
			return
	if not buffs.is_empty():
		buffs = buffs.filter(func(b): return int(b.until) > now)
	BuffAura.sync(host, auras, buffs, now, alive, top)
	_synced = buffs
	_synced_alive = alive
	_synced_auras = auras.size()


func clear(host: Node3D) -> void:
	buffs.clear()
	BuffAura.sync(host, auras, buffs, Time.get_ticks_msec(), false, func(): return 2.0)

## A protection skill occupies its existing self/ally slot, including its shield.
## Share of damage taken that active buffs send back (thorns); the strongest wins, at most 40%.
static func reflect(entries: Array, now := -1) -> float:
	if now < 0:
		now = Time.get_ticks_msec()
	var best := 0.0
	for entry in entries:
		if int(entry.get("until", 0)) > now:
			best = maxf(best, float(entry.get("reflect", 0.0)))
	return minf(best, 0.4)


## [param extra]: the victim's own guard (the special star pool's ลดความเสียหาย,
## HeroStats.compute "guard"), a separate cut on top of the buffs', all under GUARD_CAP.
const GUARD_CAP := 0.45


## The share of a blow the guard buffs in [param entries] and [param extra] take off (0..GUARD_CAP).
static func guard_cut(entries: Array, extra := 0.0) -> float:
	var now := Time.get_ticks_msec()
	var guards: Array=[]
	for entry in entries:
		if int(entry.until)>now: guards.append(float(entry.get("guard",0.0)))
	var cut := clampf(stack(guards),0.0,GUARD_CAP)
	if extra > 0.0:
		cut = minf(1.0 - (1.0 - cut) * (1.0 - clampf(extra, 0.0, 1.0)), GUARD_CAP)
	return cut


static func absorb(entries: Array, incoming: int, extra := 0.0) -> int:
	var now := Time.get_ticks_msec()
	var amount := int(ceil(incoming*(1.0-guard_cut(entries, extra))))
	for entry in entries:
		if int(entry.until)<=now or not entry.has("shield_left"): continue
		var absorbed := mini(amount,int(entry.shield_left))
		entry.shield_left=int(entry.shield_left)-absorbed
		amount-=absorbed
		if int(entry.shield_left)<=0: entry.until=0
	return maxi(0,amount)
