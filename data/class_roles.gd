class_name ClassRoles
extends RefCounted
## Party roles: every class carries ONE trait that helps its whole party (itself included)
## in a way no other class does, so a party wants one of each. A trait counts once per
## party however many of that class are in it (two Warriors do not double it) and only
## while a member of that class is alive.
##
## Who is a party: outside a guild war the hero and its companions (group "companions");
## in a guild war the party GuildWarMatch.party_of gives (the same reach as buffs,
## GuildWarMatch.buff_reaches); a fighter or rival outside a war is a party of one.
##
## The hooks (the hero, companions, rivals and guild fighters call them):
##   outgoing(attacker, target)   damage multiplier of a hit (Warrior, Mage mark, Assassin,
##                                Gunslinger)
##   crit_bonus(attacker)         added crit chance (Archer)
##   pierce(attacker)             share of the target's DEF ignored (Lancer)
##   taken(victim)                damage taken multiplier (Defender)
##   dodge_bonus(victim)          added dodge chance (Parasol), under HeroStats.MAX_DODGE
##   after_hit(attacker, target, dealt)  Mage mark, Dark Lord lifesteal
##   cd_rate(unit)                cooldown speed (Bard)
##   regen(unit, delta)           HP (Priest) and MP (Summoner) over time

## The traits. "value" is the number the effect uses; "text" its short Thai line.
const TRAITS := {
	&"warrior": {"name": "แนวหน้า", "value": 0.08,
		"text": "ทั้งปาร์ตี้ทำดาเมจ +8%"},
	&"defender": {"name": "กำแพงเหล็ก", "value": 0.10,
		"text": "ทั้งปาร์ตี้รับดาเมจ -10%"},
	&"priest": {"name": "พรแห่งแสง", "value": 0.005,
		"text": "ทั้งปาร์ตี้ฟื้น HP 0.5%/วิ แม้กำลังสู้"},
	&"mage": {"name": "ตราเวท", "value": 0.10, "secs": 6.0,
		"text": "ศัตรูที่โดนเวทนักเวทย์ รับดาเมจจากปาร์ตี้ +10% (6 วิ)"},
	&"archer": {"name": "ตาเหยี่ยว", "value": 0.08,
		"text": "ทั้งปาร์ตี้คริติคอล +8%"},
	&"assassin": {"name": "จุดตาย", "value": 0.12, "below": 0.35,
		"text": "ทั้งปาร์ตี้ตีศัตรูที่ HP ต่ำกว่า 35% แรงขึ้น 12%"},
	&"lancer": {"name": "ทะลวงเกราะ", "value": 0.10,
		"text": "ทั้งปาร์ตี้เจาะเกราะศัตรู 10%"},
	&"summoner": {"name": "พันธะวิญญาณ", "value": 0.006,
		"text": "ทั้งปาร์ตี้ฟื้น MP +0.6%/วิ"},
	&"darklord": {"name": "เงามืด", "value": 0.04,
		"text": "ทั้งปาร์ตี้ดูดเลือด 4% ของดาเมจที่ทำ"},
	&"bard": {"name": "ประสานเสียง", "value": 0.10,
		"text": "ทั้งปาร์ตี้คูลดาวน์สกิลสั้นลง 10%"},
	&"muaythai": {"name": "หมัดปลุกใจ", "value": 0.003, "every": 0.5,
		"text": "ทั้งปาร์ตี้ตีโดนแล้วฟื้น HP 0.3% ของ HP สูงสุด (ไม่เกิน 2 ครั้ง/วิ)"},
	&"gunslinger": {"name": "นัดเปิดฉาก", "value": 0.10, "above": 0.8,
		"text": "ทั้งปาร์ตี้ตีศัตรูที่ HP มากกว่า 80% แรงขึ้น 10%"},
	&"lunar": {"name": "แสงจันทร์โอบ", "value": 0.01, "below": 0.5,
		"text": "ทั้งปาร์ตี้ฟื้น HP 1%/วิ ขณะ HP ต่ำกว่า 50%"},
	&"mechanic": {"name": "เกราะเฟืองกล", "value": 0.08, "below": 0.5,
		"text": "ทั้งปาร์ตี้รับดาเมจ -8% ขณะ HP ต่ำกว่า 50%"},
	&"parasol": {"name": "ใต้ร่มเงา", "value": 0.06,
		"text": "ทั้งปาร์ตี้หลบหลีก +6%"},
}

## The Mage's mark on a target: meta {party key: until (ms)}.
const MARK_META := &"role_arcane"
## The Dark Lord's raven mark (Birds, Raven Storm) on a target: meta {party key:
## [until (ms), bonus]}. The party that marked it deals +bonus to it until then.
const RAVEN_META := &"raven_mark"

## Off only in tests that measure a skill's own numbers (armageddon_test).
static var enabled := true
## The parties' classes, built at most once a frame and then only read: every hit of
## every fighter and every unit's frame (regen, cooldown speed) asks, so the lookups
## build no keys and no arrays (a guild war of 16 asked about 100 times a frame).
static var _stamp := -1
static var _hero_party := {}       # the hero's party: {class: true}
static var _hero_built := false
static var _war := {}              # war party index -> {class: true}
static var _war_built := false
static var _solo := {}             # a lone rival's instance id -> {class: true}
static var _by_unit := {}          # this frame's answers: instance id -> {class: true}
## What a body outside every party reads (read-only, shared).
const NONE := {}
## Party builds so far (tests: at most one of each kind a frame).
static var builds := 0


## The trait of a class ({} for an unknown one or the old Vagabond).
static func trait_of(cls: StringName) -> Dictionary:
	return TRAITS.get(cls, {})


## "แนวหน้า: ทั้งปาร์ตี้ทำดาเมจ +8%" (empty for a class without one).
static func line(cls: StringName) -> String:
	var t := trait_of(cls)
	return "" if t.is_empty() else "%s: %s" % [t.name, t.text]


## The tooltip of a party member's card: its class and its party role.
static func tooltip(cls: StringName) -> String:
	var t := trait_of(cls)
	if t.is_empty():
		return ""
	return "%s\nบทบาทในปาร์ตี้ — %s" % [String(ClassData.get_class_data(cls).name), line(cls)]


## The roles a party of [param classes] brings, each once, and how many are missing:
## "บทบาทในปาร์ตี้: แนวหน้า · ตราเวท (ขาดอีก 8 บทบาท)".
static func summary(classes: Array) -> String:
	var names: PackedStringArray = []
	var seen := {}
	for cls in classes:
		var id := StringName(cls)
		if TRAITS.has(id) and not seen.has(id):
			seen[id] = true
			names.append(String(TRAITS[id].name))
	if names.is_empty():
		return ""
	var missing := TRAITS.size() - names.size()
	return "บทบาทในปาร์ตี้: %s%s" % [" · ".join(names), (" (ขาดอีก %d บทบาท — อาชีพซ้ำไม่ทบกัน)" % missing) if missing > 0 else " (ครบทุกบทบาท!)"]


## Forget the cached parties (they are rebuilt once a frame anyway).
static func invalidate() -> void:
	_stamp = -1
	_hero_party = {}
	_hero_built = false
	_war = {}
	_war_built = false
	_solo = {}
	_by_unit = {}


# ---------------------------------------------------------------------------
# Parties
# ---------------------------------------------------------------------------

## The class of a body ("" for monsters and anything else).
static func class_of(unit: Variant) -> StringName:
	if unit == null or not is_instance_valid(unit):
		return &""
	if unit is Hero:
		return Game.class_id()
	if (unit is Companion or unit is Rival) and (unit.member is Dictionary) and unit.member.has("class"):
		return StringName(unit.member["class"])
	return &""


## The party a body counts in: "" for none (monsters, summons, world players).
static func party_key(unit: Variant) -> String:
	if unit == null or not is_instance_valid(unit):
		return ""
	if not (unit is Hero or unit is Companion or unit is Rival):
		return ""
	if GuildWarMatch.in_war():
		var p := GuildWarMatch.HERO_PARTY if unit is Companion else GuildWarMatch.party_of(unit)
		if p >= 0:
			return "w%d" % p
		return "u%d" % unit.get_instance_id() if unit is Rival else ""
	if unit is Hero:
		return "hero"
	if unit is Companion:
		return "hero" if (unit as Node).is_in_group("companions") else ""
	return "u%d" % unit.get_instance_id()


static func _alive(node: Variant) -> bool:
	return node != null and is_instance_valid(node) and node.is_inside_tree() and node.has_method("is_dead") and not node.is_dead()


## The classes alive in [param unit]'s party, each once: {class: true} (read it only;
## it is rebuilt the next frame).
static func party_classes(unit: Variant) -> Dictionary:
	if not enabled or unit == null or not is_instance_valid(unit):
		return NONE
	var stamp := Engine.get_process_frames()
	if stamp != _stamp:
		_stamp = stamp
		_hero_built = false
		_war_built = false
		if not _solo.is_empty():
			_solo = {}
		if not _by_unit.is_empty():
			_by_unit = {}
	var uid: int = (unit as Object).get_instance_id()
	var known: Variant = _by_unit.get(uid)
	if known != null:
		return known
	var found := _classes_for(unit)
	_by_unit[uid] = found
	return found


static func _classes_for(unit: Variant) -> Dictionary:
	var hero := unit is Hero
	var companion := unit is Companion
	if not (hero or companion or unit is Rival):
		return NONE
	if GuildWarMatch.in_war():
		var p := GuildWarMatch.HERO_PARTY if companion else GuildWarMatch.party_of(unit)
		if p >= 0:
			if not _war_built:
				_build_war(unit as Node)
			return _war.get(p, NONE)
		return _solo_classes(unit) if unit is Rival else NONE
	if hero or companion:
		if companion and not (unit as Node).is_in_group("companions"):
			return NONE
		if not _hero_built:
			_build_hero(unit as Node)
		return _hero_party
	return _solo_classes(unit)


static func _solo_classes(unit: Variant) -> Dictionary:
	var id: int = (unit as Object).get_instance_id()
	var found: Variant = _solo.get(id)
	if found == null:
		found = {}
		if _alive(unit):
			var cls := class_of(unit)
			if TRAITS.has(cls):
				found[cls] = true
		_solo[id] = found
	return found


static func _add_member(found: Dictionary, m: Variant) -> void:
	if _alive(m):
		var cls := class_of(m)
		if TRAITS.has(cls):
			found[cls] = true


static func _build_hero(unit: Node) -> void:
	_hero_built = true
	builds += 1
	var found := {}
	var tree := unit.get_tree() if unit.is_inside_tree() else null
	if tree == null:
		_add_member(found, unit)
	else:
		for m in tree.get_nodes_in_group("hero"):
			_add_member(found, m)
		for m in tree.get_nodes_in_group("companions"):
			if m is Companion:
				_add_member(found, m)
	_hero_party = found


## Every war party at once: one pass over the fighters (and the hero for its party).
static func _build_war(unit: Node) -> void:
	_war_built = true
	builds += 1
	var parties := {}
	var tree := unit.get_tree() if unit.is_inside_tree() else null
	if tree == null:
		var p := GuildWarMatch.HERO_PARTY if unit is Companion else GuildWarMatch.party_of(unit)
		var one := {}
		_add_member(one, unit)
		parties[p] = one
		_war = parties
		return
	for m in tree.get_nodes_in_group("gw_fighters"):
		if m is GuildFighter:
			var p: int = (m as GuildFighter).party
			var found: Variant = parties.get(p)
			if found == null:
				found = {}
				parties[p] = found
			_add_member(found, m)
	var mine: Variant = parties.get(GuildWarMatch.HERO_PARTY)
	if mine == null:
		mine = {}
		parties[GuildWarMatch.HERO_PARTY] = mine
	for m in tree.get_nodes_in_group("hero"):
		_add_member(mine, m)
	_war = parties


## Whether [param unit]'s party has a living member of [param cls].
static func has(unit: Variant, cls: StringName) -> bool:
	return party_classes(unit).has(cls)


static func value(cls: StringName) -> float:
	return float(TRAITS[cls].value)


# ---------------------------------------------------------------------------
# Effects
# ---------------------------------------------------------------------------

## HP share of a body (1 when unknown).
static func hp_ratio(unit: Variant) -> float:
	if unit == null or not is_instance_valid(unit):
		return 1.0
	if unit is Hero:
		return float(Game.profile.hp) / maxf(float((unit as Hero).stats.get("max_hp", 1)), 1.0)
	if "hp" in unit and "max_hp" in unit:
		return float(unit.hp) / maxf(float(unit.max_hp), 1.0)
	return 1.0


## Damage multiplier of a hit by [param attacker] on [param target]: แนวหน้า (Warrior),
## ตราเวท (a Mage of the party marked the target), จุดตาย (target under 35% HP), นัดเปิดฉาก
## (the Gunslinger's: target above 80% HP); all of it times the Dark Lord's merged form.
static func outgoing(attacker: Variant, target: Variant) -> float:
	return _outgoing(attacker, target) * RavenForm.dealt(attacker)


static func _outgoing(attacker: Variant, target: Variant) -> float:
	# The Muay Thai fighter's own combo (MuayThai) counts with or without a party.
	var combo := MuayThai.damage_mult(attacker)
	var classes := party_classes(attacker)
	if classes.is_empty():
		return combo
	var mult := combo
	if classes.has(&"warrior"):
		mult += value(&"warrior")
	if classes.has(&"mage") and marked(target, party_key(attacker)):
		mult += value(&"mage")
	if classes.has(&"assassin") and hp_ratio(target) < float(TRAITS[&"assassin"].below):
		mult += value(&"assassin")
	if classes.has(&"gunslinger") and hp_ratio(target) > float(TRAITS[&"gunslinger"].above):
		mult += value(&"gunslinger")
	mult += raven_bonus(attacker, target)
	return mult


## The raven's mark: [param target] marked by [param attacker]'s party for
## [param spec] = [bonus, seconds] (a fresh mark replaces the old one).
static func raven_mark(attacker: Variant, target: Variant, spec: Array) -> void:
	var key := party_key(attacker)
	if key == "" or target == null or not is_instance_valid(target) or spec.size() < 2:
		return
	var obj := target as Object
	var marks: Dictionary = obj.get_meta(RAVEN_META) if obj.has_meta(RAVEN_META) else {}
	marks[key] = [Time.get_ticks_msec() + int(float(spec[1]) * 1000.0), float(spec[0])]
	obj.set_meta(RAVEN_META, marks)


## The extra share [param attacker]'s hits deal to [param target] under its party's
## raven mark (0 without one).
static func raven_bonus(attacker: Variant, target: Variant) -> float:
	if target == null or not is_instance_valid(target) or not (target as Object).has_meta(RAVEN_META):
		return 0.0
	var mark: Variant = ((target as Object).get_meta(RAVEN_META) as Dictionary).get(party_key(attacker))
	if mark is Array and int(mark[0]) > Time.get_ticks_msec():
		return float(mark[1])
	return 0.0


## Crit chance the party adds (ตาเหยี่ยว).
static func crit_bonus(attacker: Variant) -> float:
	return value(&"archer") if has(attacker, &"archer") else 0.0


## Dodge the party adds (ใต้ร่มเงา, the Parasol's).
static func dodge_bonus(victim: Variant) -> float:
	return value(&"parasol") if has(victim, &"parasol") else 0.0


## Share of the target's DEF the attacker's hits ignore (ทะลวงเกราะ).
static func pierce(attacker: Variant) -> float:
	return value(&"lancer") if has(attacker, &"lancer") else 0.0


## [param defence] after the attacker's party pierces it, and then the attacker's own
## ★301+ เจาะเกราะ (own_pierce), and then its armour penetration (AscendBuffs.armor_pen:
## the ★500 หอกทะลวงเกราะ buff's "armor_pen", or a share a skill sets on its caster).
static func pierced(attacker: Variant, defence: float) -> float:
	## ★500 buff: celestial_phalanx (general armor_pen, shared by any skill that sets META_PEN)
	return defence * (1.0 - pierce(attacker)) * (1.0 - own_pierce(attacker)) * (1.0 - AscendBuffs.armor_pen(attacker))


## The attacker's own เจาะเกราะ from the special star pool (HeroStats.compute "pierce"):
## the hero's and a companion's stats, a rival's or a guild fighter's rstats.
static func own_pierce(attacker: Variant) -> float:
	if attacker == null or not is_instance_valid(attacker):
		return 0.0
	var obj := attacker as Object
	var sheet: Variant = obj.get("rstats") if obj is Rival else obj.get("stats")
	return clampf(float((sheet as Dictionary).get("pierce", 0.0)), 0.0, 0.5) if sheet is Dictionary else 0.0


## Multiplier of the damage [param victim] takes (กำแพงเหล็ก).
static func taken(victim: Variant) -> float:
	var classes := party_classes(victim)
	if classes.is_empty():
		return 1.0
	var m := 1.0
	if classes.has(&"defender"):
		m *= 1.0 - value(&"defender")
	if classes.has(&"mechanic") and hp_ratio(victim) < float(TRAITS[&"mechanic"].below):
		m *= 1.0 - value(&"mechanic")
	return m


## [param amount] of damage after the victim's party guard (never below 1).
static func guard(victim: Variant, amount: int) -> int:
	# The Muay Thai fighter's mantra rings (MuayThai.ring_guard) cut with or without a party.
	# So does the Mechanic's walking fortress (its commander and his friends beside it).
	var m := taken(victim) * MuayThai.ring_guard(victim) * WalkingFort.taken(victim)
	return amount if m >= 1.0 else maxi(1, int(ceil(float(amount) * m)))


## Speed cooldowns run at (ประสานเสียง: 10% shorter cooldowns).
static func cd_rate(unit: Variant) -> float:
	return 1.0 / (1.0 - value(&"bard")) if has(unit, &"bard") else 1.0


## Whether a Mage of party [param key] marked [param target] and the mark still holds.
static func marked(target: Variant, key: String) -> bool:
	if key == "" or target == null or not is_instance_valid(target) or not (target as Object).has_meta(MARK_META):
		return false
	var marks: Dictionary = (target as Object).get_meta(MARK_META)
	return int(marks.get(key, 0)) > Time.get_ticks_msec()


## After a hit landed: a Mage marks the target for its party (ตราเวท) and a party with a
## Dark Lord drinks its share of the damage (เงามืด).
static func after_hit(attacker: Variant, target: Variant, dealt: int) -> void:
	if dealt <= 0:
		return
	# The Muay Thai fighter's combo and hit-heal (its own, party or not).
	MuayThai.after_hit(attacker, dealt)
	# A running buff's "hit_heal" for everyone else (the Dark Lord's ★500 สัญญาโลหิต drains
	# life for 10 s); the Muay Thai fighter's own counts it in MuayThai.heal_share.
	if not MuayThai.is_fighter(attacker):
		_gain(attacker, &"buff_leech", float(dealt) * MuayThai.buff_total(attacker, "hit_heal"), "hp")
	var classes := party_classes(attacker)
	if classes.is_empty():
		return
	# The mark's party key is text: built only for a Mage's own hits.
	var key := party_key(attacker) if classes.has(&"mage") and class_of(attacker) == &"mage" else ""
	if key != "" and target != null and is_instance_valid(target):
		var obj := target as Object
		var marks: Dictionary = obj.get_meta(MARK_META) if obj.has_meta(MARK_META) else {}
		marks[key] = Time.get_ticks_msec() + int(float(TRAITS[&"mage"].secs) * 1000.0)
		obj.set_meta(MARK_META, marks)
	if classes.has(&"darklord"):
		_gain(attacker, &"role_leech", float(dealt) * value(&"darklord"), "hp")
	# หมัดปลุกใจ: a hit heals the hitter a share of its maximum, at most every "every" s.
	if classes.has(&"muaythai") and attacker is Object:
		var now := Time.get_ticks_msec()
		if now - int((attacker as Object).get_meta(&"role_rally", -100000)) >= int(float(TRAITS[&"muaythai"].every) * 1000.0):
			(attacker as Object).set_meta(&"role_rally", now)
			_gain(attacker, &"role_rally_hp", _max_of(attacker, "hp") * value(&"muaythai"), "hp")


## Over time: พรแห่งแสง (HP) and พันธะวิญญาณ (MP), for a living member.
static func regen(unit: Variant, delta: float) -> void:
	var classes := party_classes(unit)
	if classes.is_empty() or not _alive(unit):
		return
	if classes.has(&"priest"):
		_gain(unit, &"role_hp", _max_of(unit, "hp") * value(&"priest") * delta, "hp")
	if classes.has(&"lunar") and hp_ratio(unit) < float(TRAITS[&"lunar"].below):
		_gain(unit, &"role_moon_hp", _max_of(unit, "hp") * value(&"lunar") * delta, "hp")
	if classes.has(&"summoner"):
		_gain(unit, &"role_mp", _max_of(unit, "mp") * value(&"summoner") * delta, "mp")


static func _max_of(unit: Variant, kind: String) -> float:
	if unit is Hero:
		return float((unit as Hero).stats.get("max_hp" if kind == "hp" else "max_mp", 0))
	if kind == "hp":
		return float(unit.max_hp)
	if unit is Companion:
		return float((unit as Companion).stats.get("max_mp", 0))
	if unit is Rival:
		return float((unit as Rival).rstats.get("max_mp", 0))
	return 0.0


## Adds a fraction-carrying gain of HP or MP to a body (whole points only).
static func _gain(unit: Variant, meta: StringName, amount: float, kind: String) -> void:
	if amount <= 0.0 or not unit.has_method("role_restore"):
		return
	var obj := unit as Object
	var left := float(obj.get_meta(meta, 0.0)) + amount
	var whole := int(left)
	obj.set_meta(meta, left - float(whole))
	if whole > 0:
		unit.role_restore(kind, whole)
