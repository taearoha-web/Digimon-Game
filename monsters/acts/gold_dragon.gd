extends BossActs
## มังกรทองเทพเจ้า, the old dragon of the sky: ten metres of body and one pearl. It fights with
## all of its length. It winds up like a spring, stands on its own tail like a pillar, lashes
## the tail round, and swims through the air as others swim in a river. The pearl in its left
## claw is what it loves best; what it calls out of it is the sun.
##   solar_wedge   coils down, then the tail goes once round and rays of the sun leap up where
##                 it passed; it stands tall and throws its whole body down for the second ring
##   sun_pillars   drinks the light of the pearl and barks it at the sky, three times: golden
##                 columns come up, a small dragon of light wound round each
##   gold_dragon:ult "มังกรเหินล้อมตะวัน": it takes off and swims one great ring through the air,
##                 fire standing up under it; then the sun it has ringed comes down in the middle

const CRIMSON := Color("b8243a")
const FLAME := Color("f0762c")
const AMBER := Color("ffb52e")
const GOLD := Color("ffd050")
const PALE := Color("fff3b8")
const PEARL := Color("8fdcff")

## The long tail, laid out: streaming behind a flying body, standing under a raised one,
## straight out behind, loose on the ground, wound tight. (Turns of each piece, foot first.)
const TAILS := {
	"stream": [Vector3(22, -3, -48), Vector3(-50, -101, 11), Vector3(-26, -87, -28), Vector3(-3, -42, 20), Vector3(47, 6, 42)],
	"stand": [Vector3(18, 6, -26), Vector3(-106, -56, 40), Vector3(-7, -51, -12), Vector3(-39, -2, -26), Vector3(18, -6, -25)],
	"whip": [Vector3(42, 64, 14), Vector3(-44, -58, 7), Vector3(-14, -91, -12), Vector3(18, -37, 28), Vector3(64, -5, 32)],
	"spread": [Vector3(31, 53, 15), Vector3(-37, -46, 2), Vector3(0, -43, 6), Vector3(-3, -70, 31), Vector3(-17, -8, 53)],
	"laid": [Vector3(17, 0, -37), Vector3(-105, -2, -35), Vector3(-7, -92, -2), Vector3(-40, -93, 32), Vector3(20, 1, 40)],
	"wound": [Vector3(-7, -8, 5), Vector3(6, -3, 1), Vector3(0, -6, -10), Vector3(22, 32, 7), Vector3(25, -14, -48)],
}

## "tail" names one of TAILS (see poses()).
const POSES := {
	# Wound tight round the pearl, one eye over it.
	"coil": {"tail": "wound", "arm_l": Vector3(-24, -44, 0), "arm_r": Vector3(-20, 44, 0), "hand_l": Vector3(20, 0, 0), "chest": Vector3(20, 14, 0), "head": Vector3(14, -10, 8), "up": -0.1, "squash": 0.88, "yaw": -16.0, "eyes": 0.7},
	"cocked": {"tail": "whip", "arm_l": Vector3(-130, 0, 20), "arm_r": Vector3(10, 0, -30), "chest": Vector3(-10, -44, 0), "head": Vector3(-2, 60, 0), "jaw": Vector3(16, 0, 0), "yaw": -58.0, "up": 0.02, "squash": 1.03, "eyes": 1.2},
	"lash": {"tail": "whip", "arm_l": Vector3(-120, 0, 40), "arm_r": Vector3(-10, 0, -50), "chest": Vector3(14, 26, 0), "head": Vector3(-14, -20, 0), "jaw": Vector3(30, 0, 0), "turns": 1.0, "up": -0.06, "squash": 0.95, "eyes": 1.2},
	"tower": {"tail": "stand", "arms": Vector3(-120, 0, 30), "chest": Vector3(-14, 0, 0), "head": Vector3(-6, 0, 0), "jaw": Vector3(24, 0, 0), "up": 0.32, "squash": 1.08, "sway": 1.6, "eyes": 1.25},
	"crash": {"tail": "spread", "arms": Vector3(-50, 0, 30), "hands": Vector3(30, 0, 0), "chest": Vector3(34, 0, 0), "head": Vector3(-46, 0, 0), "jaw": Vector3(44, 0, 0), "up": -0.15, "pitch": 24.0, "fwd": -0.04, "squash": 0.84, "eyes": 1.3},
	# The pearl at its throat, its light going in; then out, at the sky.
	"drink": {"tail": "spread", "arm_l": Vector3(-74, -46, 0), "hand_l": Vector3(20, 0, 0), "arm_r": Vector3(-40, 40, 0), "chest": Vector3(-18, 0, 0), "head": Vector3(26, 0, 0), "jaw": Vector3(40, 0, 0), "up": 0.04, "squash": 1.04, "eyes": 0.5, "shake": 0.25},
	"swollen": {"tail": "stand", "arm_l": Vector3(-20, -30, 10), "arm_r": Vector3(-10, 30, 0), "chest": Vector3(-26, 0, 0), "s:chest": Vector3(1.1, 1.0, 1.12), "head": Vector3(30, 0, 0), "jaw": Vector3(2, 0, 0), "up": 0.17, "eyes": 0.3, "shake": 0.7},
	"bark_l": {"tail": "stand", "arms": Vector3(10, 0, 40), "chest": Vector3(-8, 22, 0), "head": Vector3(-46, 14, 0), "jaw": Vector3(54, 0, 0), "up": 0.27, "yaw": 10.0, "squash": 1.08, "sway": 2.0, "eyes": 1.2},
	"bark_r": {"tail": "stand", "arms": Vector3(10, 0, 40), "chest": Vector3(-8, -22, 0), "head": Vector3(-46, -14, 0), "jaw": Vector3(54, 0, 0), "up": 0.29, "yaw": -10.0, "squash": 1.08, "sway": 2.0, "eyes": 1.2},
	"gulp": {"tail": "stand", "arms": Vector3(-20, 0, 10), "chest": Vector3(-12, 0, 0), "head": Vector3(16, 0, 0), "jaw": Vector3(4, 0, 0), "up": 0.18, "squash": 0.97, "eyes": 0.6},
	# Flying: flat in the air, the tail streaming (poses() makes a ring of this one).
	"soar": {"tail": "stream", "arms": Vector3(34, 0, 14), "hands": Vector3(30, 0, 0), "chest": Vector3(-8, 24, 0), "head": Vector3(-52, 10, 0), "jaw": Vector3(20, 0, 0), "sway_sun": Vector3(-44, 0, 0), "sway_mane_l": Vector3(0, 40, 0), "sway_mane_r": Vector3(0, -40, 0), "pitch": 78.0, "squash": 1.04, "sway": 1.6, "eyes": 1.1},
	"beckon": {"tail": "stand", "arm_l": Vector3(-150, 0, 16), "arm_r": Vector3(-140, 0, -16), "chest": Vector3(-20, 0, 0), "head": Vector3(-30, 0, 0), "jaw": Vector3(20, 0, 0), "up": 0.34, "squash": 1.1, "eyes": 1.2},
	"bring": {"tail": "stand", "arms": Vector3(-40, 0, 10), "hands": Vector3(40, 0, 0), "chest": Vector3(26, 0, 0), "head": Vector3(-20, 0, 0), "jaw": Vector3(48, 0, 0), "up": 0.2, "pitch": 14.0, "fwd": 0.06, "squash": 0.94, "eyes": 1.3},
	# The plain blows: the neck draws back and shoots; the tail comes round.
	"draw": {"segs": Vector3(0, 8, 0), "arms": Vector3(-20, 0, 20), "chest": Vector3(-34, 0, 0), "head": Vector3(34, 0, 0), "jaw": Vector3(10, 0, 0), "pitch": -8.0, "fwd": -0.08, "up": 0.03, "eyes": 0.8},
	"bite": {"segs": Vector3(0, -8, 0), "arms": Vector3(30, 0, 30), "chest": Vector3(34, 0, 0), "head": Vector3(-38, 0, 0), "jaw": Vector3(-4, 0, 0), "pitch": 26.0, "fwd": 0.22, "up": -0.04, "squash": 1.04},
	"gape": {"segs": Vector3(0, 0, 0), "arms": Vector3(0, 0, 40), "chest": Vector3(10, 0, 0), "head": Vector3(-20, 0, 0), "jaw": Vector3(58, 0, 0), "pitch": 12.0, "fwd": 0.1, "up": 0.0},
	# It wakes: up on its tail, the mane standing, and it calls the day.
	"rise": {"tail": "stand", "arms": Vector3(-30, 0, 10), "chest": Vector3(20, 0, 0), "head": Vector3(24, 0, 0), "up": 0.2, "eyes": 0.2},
	"call": {"tail": "stand", "arm_l": Vector3(-150, 0, 40), "arm_r": Vector3(-40, 0, -70), "chest": Vector3(-26, 0, 0), "head": Vector3(-36, 0, 0), "jaw": Vector3(58, 0, 0), "sway_mane_l": Vector3(0, -24, 20), "sway_mane_r": Vector3(0, 24, -20), "up": 0.33, "squash": 1.1, "shake": 0.8, "sway": 2.4, "eyes": 1.3},
	# At rest: it turns the pearl to the light; it scratches its beard and yawns.
	"admire": {"arm_l": Vector3(-64, -30, 10), "hand_l": Vector3(10, 0, 0), "chest": Vector3(4, 10, 0), "head": Vector3(12, 22, -10), "eyes": 0.8},
	"admire2": {"arm_l": Vector3(-96, -20, 20), "hand_l": Vector3(10, 70, 0), "chest": Vector3(-6, 8, 0), "head": Vector3(-14, 20, 12), "eyes": 1.15},
	"yawn": {"arm_r": Vector3(-60, 40, 0), "chest": Vector3(-14, 0, 6), "head": Vector3(-26, 0, -8), "jaw": Vector3(56, 0, 0), "segs": Vector3(0, -10, 0), "up": 0.03, "eyes": 0.1, "squash": 1.05},
	"smack": {"arm_r": Vector3(-40, 30, 0), "chest": Vector3(8, 0, 4), "head": Vector3(10, 0, 8), "jaw": Vector3(4, 0, 0), "segs": Vector3(0, 4, 0), "eyes": 0.35},
	# The fall: it writhes up once, turns on itself, and lies down in all its length.
	"writhe": {"tail": "stand", "arms": Vector3(-60, 0, 50), "chest": Vector3(-30, 16, 0), "head": Vector3(-40, 0, 20), "jaw": Vector3(50, 0, 0), "up": 0.26, "pitch": -10.0, "eyes": 1.3, "shake": 1.0},
	"sink": {"tail": "stream", "arms": Vector3(-20, 0, 30), "chest": Vector3(10, 20, 0), "head": Vector3(-10, 20, 10), "jaw": Vector3(30, 0, 0), "up": 0.12, "pitch": 40.0, "turns": 0.5, "eyes": 0.6},
	"long": {"tail": "laid", "arms": Vector3(-20, 0, 50), "chest": Vector3(4, 10, 0), "head": Vector3(-56, 14, 10), "jaw": Vector3(14, 0, 0), "sway_sun": Vector3(-34, 0, 0), "up": -0.075, "pitch": 84.0, "turns": 1.0, "fwd": -0.1, "sway": 0.2, "eyes": 0.06, "squash": 1.0},
}

const ACTS := {
	"solar_wedge": {"windup": [["coil", 0.55, OUT], ["cocked", 0.45, BACK]], "release": [["lash", 0.4, OUT], ["lash_end", 0.001], ["tower", 0.42, OUT], ["crash", 0.17, IN], ["crash", 0.45], ["rest", 0.55]]},
	"sun_pillars": {"windup": [["drink", 0.6, OUT], ["swollen", 0.4]], "release": [["bark_l", 0.09, OUT], ["bark_l", 0.16], ["gulp", 0.2], ["bark_r", 0.09, OUT], ["bark_r", 0.16], ["gulp", 0.2], ["bark_l", 0.1, OUT], ["bark_l", 0.4], ["rest", 0.5]]},
	"attack": [
		{"windup": [["draw", 1.0, OUT]], "release": [["gape", 0.05, IN], ["bite", 0.07, OUT], ["bite", 0.18], ["rest", 0.4]]},
		{"windup": [["cocked", 1.0, OUT]], "release": [["lash", 0.3, OUT], ["lash_end", 0.001], ["lash_end", 0.1], ["rest", 0.4]]},
	],
	"roar": {"play": [["rise", 0.35, OUT], ["call", 0.25, BACK], ["call", 0.75], ["rest", 0.5]]},
	"fidget": [
		{"play": [["admire", 0.5], ["admire", 0.3], ["admire2", 0.5], ["admire2", 0.5], ["rest", 0.5]]},
		{"play": [["yawn", 0.6], ["yawn", 0.5], ["smack", 0.3], ["smack", 0.2], ["rest", 0.5]]},
	],
	"die": {"play": [["writhe", 0.18, OUT], ["sink", 0.3, LINE], ["long", 0.4, OUT], ["long", 0.35]]},
	"rear": {"windup": [["drink", 0.5], ["swollen", 0.5]], "release": [["bark_l", 0.09, OUT], ["bark_l", 0.35], ["rest", 0.45]]},
	"crouch": {"windup": [["coil", 0.4, OUT], ["tower", 0.6, BACK]], "release": [["crash", 0.12, IN], ["crash", 0.4], ["rest", 0.45]]},
	"raise": {"windup": [["rise", 0.3], ["beckon", 0.7, BACK]], "release": [["bring", 0.12, IN], ["bring", 0.35], ["rest", 0.45]]},
}

## The flown ring (highest at its far end, over the hero's head): how far ahead its middle
## lies and how wide it is (body heights), the seconds of one lap; the fire stands RING metres
## from the middle, AHEAD metres in front.
const MIDDLE := 0.78
const WIDE := 0.72
const LAP := 1.4
const AHEAD := 5.0
const RING := 5.2


## The tails spelled out; the ring in eight pieces, "orbit_0" .. "orbit_8"; and the turns
## that end where they began, so nothing unwinds.
func poses() -> Dictionary:
	var out := {}
	for name_: String in POSES:
		var p: Dictionary = (POSES[name_] as Dictionary).duplicate()
		if p.has("tail"):
			var tail: Array = TAILS[p.tail]
			for i in 5:
				p["seg%d" % (i + 1)] = tail[i]
			p.erase("tail")
		out[name_] = p
	for k in 9:
		var a := PI + TAU * float(k) / 8.0
		var p: Dictionary = (out.soar as Dictionary).duplicate()
		p.merge({"side": sin(a) * WIDE, "fwd": MIDDLE + cos(a) * WIDE, "yaw": rad_to_deg(a) - 252.0, "up": 0.5 + 0.13 * cos(a)}, true)
		out["orbit_%d" % k] = p
	out["lash_end"] = (out.lash as Dictionary).duplicate()
	out.lash_end.erase("turns")
	return out


func acts() -> Dictionary:
	var out := ACTS.duplicate()
	var lap: Array = []
	for k in range(1, 9):
		lap.append(["orbit_%d" % k, LAP / 8.0, LINE])
	out["gold_dragon:ult"] = {"windup": [["coil", 0.4, OUT], ["orbit_0", 0.6, BACK]], "release": lap + [["orbit_0", 0.001], ["beckon", 0.34, OUT], ["bring", 0.16, IN], ["bring", 0.5], ["rest", 0.6]]}
	return out


func moves() -> Dictionary:
	return {"gold_dragon:ult": {"th": "มังกรเหินล้อมตะวัน", "style": "dragonfire", "slow": 0.0}}


## Seven fires in a ring as it flies over them, then the sun in the middle; the ground
## between the sun and the ring stays clear.
func plan(_key: String, o: Vector3, f: Vector3, _h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var c := o + f * AHEAD
	for i in 7:
		out.append(BossAttack._shot(c + f.rotated(Vector3.UP, deg_to_rad(222.0 + 360.0 * float(i) / 7.0)) * RING, 1.65, 1.5 + LAP / 7.0 * float(i), 1.35, 0))
	out.append(BossAttack._shot(c, 2.3, 3.4, 1.5, 1))
	return out


## It swims: a wave from the neck to the tail; at full speed the coil opens and streams.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var slow := sin(_v._breath * 1.1)
	var s := sin(beat)
	var go := walk * (0.45 + 0.4 * run)
	var tail: Array = TAILS.stream
	for i in 5:
		out["seg%d" % (i + 1)] = (tail[i] as Vector3) * (PI / 180.0) * go + Vector3(0, sin(beat - float(i) * 0.9) * 0.14 * walk, 0)
	out["chest"] = Vector3(0, s * 0.2 * walk + slow * 0.12 * (1.0 - walk), slow * 0.05)
	out["head"] = Vector3(-0.75 * go, -s * 0.2 * walk - slow * 0.1, 0)
	out["arm_l"] = Vector3(0.4 * go, 0, 0)
	out["arm_r"] = Vector3(0.4 * go, 0, 0)
	out["pitch"] = 0.75 * go
	out["roll"] = s * 0.08 * walk
	out["side"] = s * 0.04 * walk + slow * 0.015
	out["up"] = 0.09 * go + sin(beat * 2.0) * 0.015 * walk


## A flame of the sun: a hooked blade from [param foot], leaning [param out], dark at the foot.
static func _tongue(b: BossProps.Build, foot: Vector3, out: Vector3, tall: float, r: float, c0: Color, c1: Color) -> void:
	b.limb([foot, foot + Vector3(0, tall * 0.36, 0) + out * 0.5, foot + Vector3(0, tall * 0.72, 0) + out * 0.62, foot + Vector3(0, tall, 0) + out * 0.2], r, 0.0, c0, c1, 5)


## A piece of the crown it wears, standing on the ground: a bent rim and five rays leaning
## away, the middle one tallest.
static func _ray() -> ArrayMesh:
	return BossProps.mesh("gold_dragon_ray", func(b: BossProps.Build) -> void:
		b.limb([Vector3(-1.0, 0.1, -0.12), Vector3(-0.5, 0.16, 0.04), Vector3(0, 0.18, 0.1), Vector3(0.5, 0.16, 0.04), Vector3(1.0, 0.1, -0.12)], 0.12, 0.12, AMBER, AMBER, 5)
		for i in 5:
			var u := float(i) - 2.0
			var tall: float = [1.9, 1.35, 0.85][absi(i - 2)]
			_tongue(b, Vector3(u * 0.42, 0.1, 0.08 - 0.05 * absf(u)), Vector3(u * 0.16, 0, 0.62), tall, 0.24 - 0.03 * absf(u), FLAME if i % 2 == 0 else CRIMSON, PALE if i % 2 == 0 else GOLD))


## The mark a blow leaves: a ring and flames bent all one way, one metre wide each way.
static func _wheel() -> ArrayMesh:
	return BossProps.mesh("gold_dragon_wheel", func(b: BossProps.Build) -> void:
		b.disc(0.72, 0.8, FLAME, GOLD, 28, 0.05)
		for i in 14:
			var a := TAU * float(i) / 14.0
			var foot := Vector3(cos(a), 0, sin(a)) * 0.74 + Vector3(0, 0.06, 0)
			var tip := Vector3(cos(a + 0.42), 0, sin(a + 0.42)) * (1.0 if i % 2 == 0 else 0.9) + Vector3(0, 0.08, 0)
			b.leaf(foot, tip, Vector3(cos(a + 0.2), 0, sin(a + 0.2)) * 0.17, CRIMSON, AMBER, 0.4))


## A shaft of light, open at the top.
static func _shaft() -> ArrayMesh:
	return BossProps.mesh("gold_dragon_shaft", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(0.6, 0.0), Vector2(0.34, 0.25), Vector2(0.27, 2.2), Vector2(0.2, 4.0)], [Color(FLAME, 0.5), Color(AMBER, 0.38), Color(GOLD, 0.3), Color(PALE, 0.0)], 12))


## The small dragon of gold that winds up the shaft, its head at the top.
static func _climber() -> ArrayMesh:
	return BossProps.mesh("gold_dragon_climber", func(b: BossProps.Build) -> void:
		var coil: Array = []
		for i in 27:
			var u := float(i) / 26.0
			var a := -TAU * 2.1 * u
			coil.append(Vector3(cos(a), 0, sin(a)) * lerpf(0.52, 0.36, u) + Vector3(0, 0.12 + 2.7 * u * (0.7 + 0.3 * u), 0))
		coil.reverse()
		b.limb(coil, 0.16, 0.03, AMBER, FLAME, 6)
		for i in range(1, 25):
			var p: Vector3 = coil[i]
			var out := (p * Vector3(1, 0, 1)).normalized()
			b.leaf(p + out * 0.08, p + out * 0.27 + Vector3(0, 0.22, 0), (coil[i - 1] - coil[i + 1]) * 0.55, CRIMSON, GOLD, 0.3)
		var head: Vector3 = coil[0]
		var on := (head - (coil[1] as Vector3)).normalized()
		b.ball(head + on * 0.1, Vector3(0.21, 0.17, 0.21), AMBER, GOLD, 8, 4)
		b.ball(head + on * 0.34, Vector3(0.15, 0.1, 0.15), FLAME, PALE, 6, 3)
		for side: float in [-1.0, 1.0]:
			var horn := head + on.cross(Vector3.UP) * 0.1 * side
			b.limb([horn, horn + Vector3(0, 0.3, 0) - on * 0.1, horn + Vector3(0, 0.5, 0) - on * 0.02], 0.045, 0.0, CRIMSON, PALE, 4))


## Fire that stands up where it flew over: a wave of tongues bent along the way it goes (+Z).
static func _wake() -> ArrayMesh:
	return BossProps.mesh("gold_dragon_wake", func(b: BossProps.Build) -> void:
		for i in 7:
			var a := TAU * float(i) / 7.0
			_tongue(b, Vector3(cos(a), 0, sin(a)) * 0.62, Vector3(cos(a) * 0.2, 0, 0.7), 1.0 + 0.35 * sin(a * 2.0), 0.22, CRIMSON, AMBER)
		_tongue(b, Vector3(0, 0, -0.1), Vector3(0, 0, 0.8), 1.7, 0.3, FLAME, PALE))


## The sun it rings: a burning heart with hooked flames on every side.
static func _sun() -> ArrayMesh:
	return BossProps.mesh("gold_dragon_sun", func(b: BossProps.Build) -> void:
		b.ball(Vector3.ZERO, Vector3.ONE * 0.5, AMBER, PALE, 9, 6)
		for i in 18:
			var y := 1.0 - 2.0 * (float(i) + 0.5) / 18.0
			var a := 2.4 * float(i)
			var out := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
			var on := Vector3.UP.cross(out).normalized()
			var far := 1.0 if i % 2 == 0 else 0.82
			b.limb([out * 0.4, out * 0.66 + on * 0.1, out * far - on * 0.06], 0.17, 0.0, CRIMSON if i % 3 == 0 else FLAME, GOLD, 4))


## [param n] places in a ring, facing out.
static func _round(n: int, wide: float, size: float) -> Array:
	var places: Array = []
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * size), Vector3(sin(a), 0, cos(a)) * wide))
	return places


static func _facing(mob: Mob) -> float:
	return mob.visual.global_rotation.y


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	match cast.key:
		"solar_wedge":
			# The pearl lights up: a small sun over the claw.
			BossProps.follow(cast, _sun(), func() -> Vector3: return v.bone_at("hand_l") + Vector3(0, 0.75, 0), {"size": 1.0, "rise": cast.windup * 0.85, "spin": 0.5})
		"sun_pillars":
			# What it drinks burns in its open mouth.
			BossProps.follow(cast, _sun(), func() -> Vector3: return v.bone_at("jaw") + v.global_basis.z * 1.1 + Vector3(0, 0.1, 0), {"size": 0.75, "rise": cast.windup * 0.6, "spin": 1.0})
		"gold_dragon:ult":
			BossProps.follow(cast, _wheel(), func() -> Vector3: return cast.mob.global_position, {"size": 2.6, "rise": cast.windup * 0.5, "spin": 1.0, "mat": BossProps.glow()})


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var v := cast.mob.visual as ToonMonsterVisual
	match cast.key:
		"sun_pillars":
			BossProps.throw(parent, _sun(), v.bone_at("jaw"), v.bone_at("jaw") + Vector3(0, 12, 0), 0.35, 0.0, {"size": 0.9, "yaw": _facing(cast.mob)})
		"gold_dragon:ult":
			# The sun comes out in the middle of the ring while it flies.
			if not cast.shots.is_empty():
				var last: Dictionary = cast.shots.back()
				BossProps.throw(parent, _sun(), last.pos + Vector3(0, 9.5, 0), last.pos + Vector3(0, 6.2, 0), float(last.at) - cast.windup - 0.05, 0.0, {"size": 1.84, "yaw": _facing(cast.mob)})
	for prop in cast.get_children():
		if prop is MeshInstance3D:
			prop.hide()
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	match key:
		"solar_wedge":
			if out.length() < 1.0:
				# Its whole weight comes down.
				BossProps.pop(parent, _wheel(), pos, {"size": r * 1.15, "flat": true, "hold": 0.5, "spin": 0.3, "mat": BossProps.glow()})
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), AMBER, r)
			else:
				BossProps.pop(parent, _ray(), pos, {"size": r * 0.95, "yaw": yaw, "hold": 0.6, "rise": 0.13})
		"sun_pillars":
			BossProps.pop(parent, _shaft(), pos, {"size": r, "hold": 0.45, "rise": 0.1, "mat": BossProps.glow()})
			BossProps.pop(parent, _climber(), pos, {"size": r, "yaw": yaw, "hold": 0.5, "rise": 0.16, "spin": 0.4})
			BossProps.pop(parent, _wheel(), pos, {"size": r, "flat": true, "hold": 0.45, "spin": 0.4, "mat": BossProps.glow()})
		"gold_dragon:ult":
			if i < 7:
				var c := mob.global_position + Vector3(sin(_facing(mob)), 0, cos(_facing(mob))) * AHEAD
				var way := (pos - c).rotated(Vector3.UP, PI * 0.5)
				BossProps.pop(parent, _wake(), pos, {"size": r * 0.95, "yaw": atan2(way.x, way.z), "hold": 1.5 - 0.14 * float(i), "rise": 0.15})
			else:
				BossProps.throw(parent, _sun(), pos + Vector3(0, 6.2, 0), pos + Vector3(0, 0.9, 0), 0.1, 0.0, {"size": r * 0.8, "yaw": _facing(mob), "keep": 0.1})
				BossProps.pop(parent, _wheel(), pos, {"size": r * 1.05, "flat": true, "hold": 0.6, "spin": 0.4, "mat": BossProps.glow()})
				BossProps.crowd(parent, _ray(), pos, _round(6, r * 0.62, r * 0.4), 0.0, {"hold": 0.45, "rise": 0.14})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _wheel(), at * Vector3(1, 0, 1), {"size": 1.1, "flat": true, "hold": 0.1, "sink": 0.25, "spin": 0.3, "mat": BossProps.glow()})


## The rays of the sun stand up round it as it calls.
func roar(mob: Mob, phase: int) -> void:
	BossProps.crowd(mob.get_parent(), _ray(), mob.global_position, _round(7 + 2 * phase, mob.body_radius() + 2.1, 0.8 + 0.2 * float(phase)), 0.45, {"hold": 0.75, "rise": 0.16})
