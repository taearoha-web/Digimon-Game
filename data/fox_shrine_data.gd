class_name FoxShrineData
extends RefCounted
## ศาลเจ้าจิ้งจอกเก้าหาง (zone "fox_shrine"): the world boss's own map. Outside its hours the
## nine-tailed fox sleeps sealed in its stone; every PERIOD (from FIRST after Thai midnight)
## the seal breaks for LENGTH and the fox fights whoever is there: the hero, the party, the
## world players who gathered (from GATHER before) and other real players. Read off the
## clock, so every device opens the same windows. FoxRaid runs the fight, FoxMoves its moves,
## FoxShrineArt the map, FoxLoot the prizes.

const ID: StringName = &"fox_shrine"
const TITLE := "ศาลเจ้าจิ้งจอกเก้าหาง"
const BOSS: StringName = &"nine_tail_fox"
const BOSS_NAME := "จิ้งจอกเก้าหาง"
## The small spirits it calls (FoxMoves "spirits"): one that reaches it heals it SPIRIT_HEAL.
const SPIRIT: StringName = &"fox_spirit"
const SPIRIT_HEAL := 0.01
const ENTRY_STAR := 300
const BOSS_LEVEL := 360

const PERIOD := 3 * 3600
const FIRST := 1 * 3600
const LENGTH := 20 * 60
## Seconds before the seal breaks that the world players start to gather.
const GATHER := 5 * 60

## Mob.set_meta(META, window) marks the fox (its window's number).
const META := "fox_boss"
## profile.flags[FLAG]: the last window whose prize the hero was paid.
const FLAG := "fox_window"
## profile.flags[DOWN]: the last window whose fox this hero saw fall (it stays down).
const DOWN := "fox_down"
const COLOR := Color("ff5a3c")
const FIRE := Color("7fd8ff")

const TUNING := [1.0, 1.0, 1.0, 1.0]
const LATE_HP := 1.0

const MONSTERS := {
	&"nine_tail_fox": {"fox": "nine_tail", "name": BOSS_NAME, "model": "remaster/star/Wolf", "height": 15.0, "girth": 5.0, "hit_y": 4.5,
		"hp": 8400.0, "atk": 12.0, "def": 3.4, "speed": 0.0, "aggro": true, "attack": "melee", "boss": true,
		"color": COLOR, "exp": 1200.0, "gold": 900.0},
	&"fox_spirit": {"toon": "dawn_spirit_fox", "toon_tint": Color(0.62, 0.95, 1.5), "name": "วิญญาณจิ้งจอก", "model": "dawn/Slime", "height": 2.0, "hover": 0.35,
		"hp": 2.0, "atk": 1.0, "def": 1.2, "speed": 1.9, "aggro": true, "attack": "melee", "color": FIRE},
}


static func has_monster(id: StringName) -> bool:
	return MONSTERS.has(id)


static func monster(id: StringName) -> Dictionary:
	return (MONSTERS.get(id, {}) as Dictionary).duplicate(true)


static func zone() -> Dictionary:
	return {"name": TITLE, "scene": "field", "theme": ID,
		"level": [100, 100], "music": ID, "ambience": &"fire", "weather": ID,
		"sky": Color("1c1a4a"), "fog": Color("3a2f6e"), "ambient": Color("b9b4f0"), "sun": Color("dfe4ff"), "ground": Color("3a3560"),
		"sky_palette": [Color("0a0c2c"), Color("3a2a78"), Color("e8688a")], "sun_size": 0.0, "moon": true,
		# Lower and longer than the fields' view, and looking over the hero's head: at the
		# distance it fights from, the whole fox is under the bar at the top (its face, its
		# nine tails, the moon behind it) and the warnings on the floor still read.
		"face_north": true, "camera": {"pitch_degrees": -16.0, "min_pitch": -56.0, "max_pitch": 2.0, "distance": 29.0, "max_distance": 36.0, "base_fov": 57.0, "height_offset": 3.4, "far_plane": 300.0},
		"camps": [], "star": ENTRY_STAR, "divine_region": true, "world_boss": false, "fox_raid": true,
		"revive_here": true, "prev": &"town", "next": &""}


# --- The hours ------------------------------------------------------------------------

## The window whose gathering or fight is on at `t`, or the next one:
## {window, from, until}.
static func window_at(t: float) -> Dictionary:
	var shift := float(WorldPlayers.TZ - FIRST)
	var n := int(floor((t + shift) / float(PERIOD)))
	var from := float(n) * float(PERIOD) - shift
	if t >= from + float(LENGTH):
		n += 1
		from += float(PERIOD)
	return {"window": n, "from": from, "until": from + float(LENGTH)}


## The open window at `t`, {} while the fox sleeps.
static func now(t: float) -> Dictionary:
	var w := window_at(t)
	return w if t >= float(w.from) else {}


## Whether the world players are gathering or fighting at `t`.
static func gathering(t: float) -> bool:
	return t >= float(window_at(t).from) - float(GATHER)


## Seconds until the seal breaks (0 while it is open).
static func opens_in(t: float) -> float:
	return maxf(0.0, float(window_at(t).from) - t)


static func done(window: int) -> bool:
	return Game.has_profile and int(Game.profile.flags.get(FLAG, -1)) == window


# --- Texts ----------------------------------------------------------------------------

static func span(secs: float) -> String:
	var s := maxi(0, int(ceil(secs)))
	if s >= 3600:
		return "%d ชม. %d นาที" % [s / 3600, s % 3600 / 60]
	return "%d:%02d นาที" % [s / 60, s % 60]


static func hours_text() -> String:
	var out: Array[String] = []
	var h := FIRST / 3600
	while h < 24:
		out.append("%02d:00" % h)
		h += PERIOD / 3600
	return " ".join(out)


static func state_text(t: float) -> String:
	var w := now(t)
	if not w.is_empty():
		return "%sตื่นแล้ว! เหลือ %s" % [BOSS_NAME, span(float(w.until) - t)]
	return "%sจะตื่นในอีก %s" % [BOSS_NAME, span(opens_in(t))]


static func warp_text(t: float) -> String:
	return "บอสโลก · ดาว %d+ · %s" % [ENTRY_STAR, state_text(t)]


static func sign_board() -> String:
	return "%s • ดาว %d ขึ้นไป\nตื่นทุก %d ชั่วโมง: %s\nดรอป: %s" % [TITLE, ENTRY_STAR, PERIOD / 3600, hours_text(), FoxLoot.drop_text()]
