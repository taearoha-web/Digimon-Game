class_name BossActs
extends RefCounted
## How one boss acts: its own poses, how it winds up and lets go of each of its moves, how it
## roars, fidgets, swings and falls, and the art of its blows. One file per body,
## monsters/acts/<look>.gd (the "toon" of the monster), extending this; a look without a file
## keeps the shared gestures (ToonMonsterVisual._swing) and the shared art (BossAttack,
## BossCast). One object per look, made when the body is built: it keeps no state of a fight.
##
## A pose is a Dictionary of what differs from rest:
##   a bone's name -> Vector3, degrees added to its turn (x: + bows forward / swings a limb
##     back, z: + lifts a left limb outward); "arms" "hands" "legs" "wings" "wings2" "ears"
##     "legs_f" "legs_b" turn both sides, the right one mirrored; "tails" every tail bone,
##     "segs" every body segment (each on top of the one before: small angles curl a lot)
##   "s:<bone>" -> Vector3 its scale, "p:<bone>" -> Vector3 its shift, in body heights
##   the whole body: "up" "fwd" "side" (body heights), "pitch" "yaw" "roll" (degrees),
##     "turns" (whole turns: a spin), "squash" (1 at rest, less is flatter), "grow" (1),
##     "eyes" (1 open), "shake" (0..1), "sway" "flap" "spin" (1: how lively the hair, the
##     wings and the spinning parts are)
## An act is {"windup": [[pose, share, ease]...], "release": [[pose, seconds, ease]...]}: the
## wind-up's shares are of the time there is, its last pose is held until the blow; the
## release starts on the first blow. Or {"play": [[pose, seconds, ease]...]} for a roar, a
## fidget. A pose is a name from poses() or a Dictionary; "rest" is always there.

const DIR := "res://monsters/acts/"
enum { SOFT, IN, OUT, BACK, LINE }
## What the channels that are not 0 at rest rest at.
const RESTS := {"squash": 1.0, "grow": 1.0, "eyes": 1.0, "sway": 1.0, "flap": 1.0, "spin": 1.0}
const PAIRS := {"arms": "arm", "hands": "hand", "legs": "leg", "wings": "wing", "wings2": "wing2", "ears": "ear", "legs_f": "leg_f", "legs_b": "leg_b"}

static var _made := {}

var look := ""
var _poses := {}


## The acts of a body, null when it has none of its own (the name may come from another
## player's game, a move's key: only a plain one is looked for).
static func of(p_look: String) -> BossActs:
	if not p_look.is_valid_identifier():
		return null
	if not _made.has(p_look):
		var path := DIR + p_look + ".gd"
		var made: BossActs = null
		if ResourceLoader.exists(path):
			made = (load(path) as GDScript).new() as BossActs
			made.look = p_look
		_made[p_look] = made
	return _made[p_look]


static func of_mob(mob: Node) -> BossActs:
	if mob == null or not is_instance_valid(mob):
		return null
	var v: Variant = mob.get("visual")
	return (v as ToonMonsterVisual).acts if v is ToonMonsterVisual else null


## A move of a boss's own is named "<look>:<move>": what it is ({} for any other move).
static func info(key: String) -> Dictionary:
	if not key.contains(":"):
		return {}
	var owner := of(key.get_slice(":", 0))
	return owner.moves().get(key, {}) if owner != null else {}


# ---------------------------------------------------------------------------
# What a boss's file fills in
# ---------------------------------------------------------------------------

## name -> pose.
func poses() -> Dictionary:
	return {}


## What it does, name -> act: the key of each of its moves; "attack" (one act or an Array of
## them, taken in turn); "roar" (it wakes, it rages); "fidget" (one or an Array, now and then
## at rest); "die" ("play": how it goes down); "rear", "crouch", "raise": the wind-ups of
## scripted casts (raid, tomb, story and world bosses wearing this body).
func acts() -> Dictionary:
	return {}


## Its own moves, "<look>:<move>" -> {"th": Thai name, "style": BossAttack.STYLE_COLORS key,
## "slow": seconds, "freeze"?: true, "color"?: Color}.
func moves() -> Dictionary:
	return {}


## The danger circles of one of moves() (BossAttack.plan's arguments and shots).
func plan(_key: String, _o: Vector3, _f: Vector3, _h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	return []


## [first move, second, last resort]: the first opens the fight, the second joins at 70% of
## its health, the last one at 40% (BossAttack.pick). By default the template's two and
## "<look>:ult".
func kit(template: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for key in ["behavior", "behavior2", "special2", "behavior3"]:
		var move := String(template.get(key, ""))
		if move != "" and BossAttack.is_move(move):
			out.append(move)
	if moves().has(look + ":ult"):
		out.append(look + ":ult")
	return out


## The shared pieces of BossCast it keeps for a move: "rune", "ring", "motes", "orb".
func aura(_key: String) -> Array:
	return []


## A cast begins: what gathers round the boss while it winds up. Children of [param cast] go
## with it (a stun, a death); `cast.windup` seconds to the blow, `cast.key` the move.
func windup(_cast: BossCast) -> void:
	pass


## Every frame of the wind-up; charge 0..1, held: the held breath before the blow.
func tick(_cast: BossCast, _charge: float, _held: bool) -> void:
	pass


## The first blow lands: true when the boss's own art says it all (no shared flash and wave).
func release(_cast: BossCast) -> bool:
	return false


## One danger circle lands ([param shot]: pos, r, linger?; the [param i]th of the move) on
## [param parent]: its art. False: the shared one.
func strike(_parent: Node3D, _key: String, _shot: Dictionary, _i: int, _mob: Mob) -> bool:
	return false


## A plain blow on somebody at [param at].
func blow(_mob: Mob, _at: Vector3) -> void:
	pass


## It wakes (phase 0) or a new phase begins (1, 2): art round the body, with the roar.
func roar(_mob: Mob, _phase: int) -> void:
	pass


## The life of the body at rest and on the move, each frame when no act plays: channels to
## add to the pose ([param out]), e.g. a waddle. walk 0..1, run 0..1, beat: the stride's phase.
func live(_v: ToonMonsterVisual, _out: Dictionary, _walk: float, _run: float, _beat: float) -> void:
	pass


# ---------------------------------------------------------------------------
# Poses made ready for the body
# ---------------------------------------------------------------------------

## A pose by name or as it is, pairs and chains spelled out, angles in radians.
func pose(what: Variant, bones: Dictionary) -> Dictionary:
	if what is String:
		if not _poses.has(what):
			var given: Dictionary = poses().get(what, {})
			if given.is_empty() and what != "rest":
				push_error("BossActs %s: no pose %s" % [look, what])
			_poses[what] = _spell(given, bones)
		return _poses[what]
	return _spell(what as Dictionary, bones)


static func _spell(given: Dictionary, bones: Dictionary) -> Dictionary:
	var out := {}
	# Pairs and chains first, so a side named on its own has the last word.
	for key: String in given:
		if PAIRS.has(key):
			var e: Vector3 = given[key] * (PI / 180.0)
			out[PAIRS[key] + "_l"] = e
			out[PAIRS[key] + "_r"] = Vector3(e.x, -e.y, -e.z)
		elif key == "tails" or key == "segs":
			for bone: String in bones:
				if bone.begins_with("tail" if key == "tails" else "seg"):
					out[bone] = given[key] * (PI / 180.0)
	for key: String in given:
		if PAIRS.has(key) or key == "tails" or key == "segs":
			continue
		var value: Variant = given[key]
		if key in ["pitch", "yaw", "roll"]:
			out[key] = deg_to_rad(float(value))
		elif value is Vector3 and not key.contains(":"):
			out[key] = value * (PI / 180.0)
		else:
			out[key] = float(value) if value is int else value
	return out


static func rest_of(key: String, like: Variant) -> Variant:
	if like is Vector3:
		return Vector3.ONE if key.begins_with("s:") else Vector3.ZERO
	return RESTS.get(key, 0.0)


static func eased(t: float, ease_: int) -> float:
	t = clampf(t, 0.0, 1.0)
	match ease_:
		IN:
			return t * t * t
		OUT:
			return 1.0 - pow(1.0 - t, 3.0)
		BACK:
			var u := t - 1.0
			return 1.0 + 2.4 * u * u * u + 1.4 * u * u
		LINE:
			return t
	return t * t * (3.0 - 2.0 * t)
