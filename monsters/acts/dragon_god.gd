extends BossActs
## เทพมังกร, the dragon who is a god: he does not fight, he judges. He listens with his eyes
## shut, slow as a cloud, the pearl offered up between his claws; then the eyes open and what
## he has decided is done at once, with nothing wasted.
##   dragon_breath   draws the breath in through his pearl, neck bent like a bow, and sweeps a
##                   river of golden fire from his left to his right
##   heavens_fall    lifts the pearl over his halo: three sentences, three falls of lightning
##   dragon_god:ult "หัตถ์เทพมังกรประทับพิภพ": he raises a claw, and out of the clouds comes
##                   heaven's own; as he lays his down, so does it. First one, then the other

const GOLD := Color("f2bc45")
const BRASS := Color("9a5a1c")
const GILT := Color("d99a2a")
const SUN := Color("fff2b8")
const AMBER := Color("ee7f1c")
const JADE := Color("1fb08e")
const MINT := Color("b4fbdc")

const POSES := {
	# The breath: the pearl at his lips, the neck drawn back, the whole of him still.
	"incense": {"arms": Vector3(-34, 0, -4), "p:sway_pearl": Vector3(0, 0.12, 0.02), "chest": Vector3(6, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(26, 0, 0), "eyes": 0.12, "tail": Vector3(0, 8, 0)},
	"draw": {"arms": Vector3(-52, 0, 4), "p:sway_pearl": Vector3(0, 0.21, 0.03), "s:sway_pearl": Vector3(1.35, 1.35, 1.35), "chest": Vector3(-12, 12, 0), "s:chest": Vector3(1.06, 1.02, 1.08), "neck": Vector3(-34, 8, 0), "head": Vector3(36, 6, 0), "jaw": Vector3(16, 0, 0), "up": 0.04, "pitch": -5.0, "eyes": 0.12, "shake": 0.25, "sway_wr": Vector3(20, 0, 0), "sway_wl": Vector3(20, 0, 0)},
	"breathe_l": {"arms": Vector3(8, 0, 34), "p:sway_pearl": Vector3(0, -0.03, -0.02), "chest": Vector3(16, 20, 0), "neck": Vector3(24, 16, 0), "head": Vector3(-16, 8, 0), "jaw": Vector3(46, 0, 0), "eyes": 1.35, "pitch": 7.0, "fwd": 0.05, "shake": 0.5, "sway_wr": Vector3(-26, 0, 0), "sway_wl": Vector3(-26, 0, 0), "ears": Vector3(-14, 0, 0)},
	"breathe_r": {"arms": Vector3(8, 0, 34), "p:sway_pearl": Vector3(0, -0.03, -0.02), "chest": Vector3(16, -20, 0), "neck": Vector3(24, -16, 0), "head": Vector3(-18, -8, 0), "jaw": Vector3(46, 0, 0), "eyes": 1.35, "pitch": 8.0, "fwd": 0.06, "shake": 0.5, "sway_wr": Vector3(-26, 0, 0), "sway_wl": Vector3(-26, 0, 0), "ears": Vector3(-14, 0, 0)},
	# The lightning: the pearl goes up over the halo; each sentence is one movement.
	"offer": {"arms": Vector3(-74, 0, 6), "p:sway_pearl": Vector3(0, 0.2, -0.02), "neck": Vector3(-6, 0, 0), "head": Vector3(-6, 0, 0), "up": 0.02, "eyes": 0.12},
	"lift": {"arms": Vector3(-116, 0, 30), "p:sway_pearl": Vector3(0, 0.64, -0.16), "s:sway_pearl": Vector3(1.7, 1.7, 1.7), "chest": Vector3(-8, 0, 0), "neck": Vector3(-10, 0, 0), "head": Vector3(-22, 0, 0), "up": 0.08, "squash": 1.05, "eyes": 0.12, "spin": 3.0, "tails": Vector3(-8, 0, 0)},
	"sentence": {"arms": Vector3(-34, 0, 70), "p:sway_pearl": Vector3(0, 0.62, -0.14), "s:sway_pearl": Vector3(2.1, 2.1, 2.1), "chest": Vector3(10, 0, 0), "neck": Vector3(10, 0, 0), "head": Vector3(12, 0, 0), "up": 0.05, "eyes": 1.35, "squash": 0.97, "spin": 3.0},
	"fall": {"arms": Vector3(-6, 0, 12), "p:sway_pearl": Vector3(0, 0.04, 0.16), "s:sway_pearl": Vector3(1.9, 1.9, 1.9), "chest": Vector3(24, 0, 0), "neck": Vector3(12, 0, 0), "head": Vector3(-14, 0, 0), "jaw": Vector3(34, 0, 0), "pitch": 6.0, "fwd": 0.03, "squash": 0.92, "eyes": 1.35, "spin": 3.0, "ears": Vector3(-14, 0, 0)},
	"amen": {"arms": Vector3(-46, 0, 78), "p:sway_pearl": Vector3(0, 0.1, 0.04), "s:sway_pearl": Vector3(1.5, 1.5, 1.5), "chest": Vector3(-14, 0, 0), "neck": Vector3(-8, 0, 0), "head": Vector3(6, 0, 0), "up": 0.06, "squash": 1.04, "eyes": 1.2, "spin": 3.0},
	# The hand of heaven: one claw raised to the end of its reach, held, laid down.
	"bless": {"arm_r": Vector3(-86, 0, -14), "arm_l": Vector3(-20, 0, 10), "p:sway_pearl": Vector3(0, 0.08, 0.0), "chest": Vector3(-4, -8, 0), "neck": Vector3(-4, 0, 0), "head": Vector3(10, 4, 0), "up": 0.03, "eyes": 0.1},
	"raise_r": {"arm_r": Vector3(-124, 0, -52), "s:arm_r": Vector3(1.55, 1.55, 1.55), "arm_l": Vector3(-30, 0, 4), "p:sway_pearl": Vector3(0.03, 0.1, 0.0), "s:sway_pearl": Vector3(1.4, 1.4, 1.4), "chest": Vector3(-14, -20, 5), "neck": Vector3(-10, 8, 0), "head": Vector3(12, 10, 0), "up": 0.09, "squash": 1.06, "eyes": 0.1, "spin": 2.0, "tails": Vector3(-6, 0, 0)},
	"lay_r": {"arm_r": Vector3(2, 12, -14), "s:arm_r": Vector3(1.55, 1.55, 1.55), "arm_l": Vector3(-24, 0, 30), "p:sway_pearl": Vector3(0.05, 0.04, -0.02), "chest": Vector3(24, 24, 0), "neck": Vector3(8, -8, 0), "head": Vector3(-16, -10, 0), "jaw": Vector3(22, 0, 0), "pitch": 8.0, "fwd": 0.04, "squash": 0.9, "eyes": 1.4, "ears": Vector3(-14, 0, 0)},
	"raise_l": {"arm_l": Vector3(-124, 0, 52), "s:arm_l": Vector3(1.55, 1.55, 1.55), "arm_r": Vector3(-24, 0, -20), "p:sway_pearl": Vector3(-0.03, 0.1, 0.0), "chest": Vector3(-14, 20, -5), "neck": Vector3(-10, -8, 0), "head": Vector3(6, -10, 0), "up": 0.09, "squash": 1.06, "eyes": 1.4},
	"lay_l": {"arm_l": Vector3(2, -12, 14), "s:arm_l": Vector3(1.55, 1.55, 1.55), "arm_r": Vector3(-24, 0, -30), "p:sway_pearl": Vector3(-0.05, 0.04, -0.02), "chest": Vector3(24, -24, 0), "neck": Vector3(8, 8, 0), "head": Vector3(-16, 10, 0), "jaw": Vector3(30, 0, 0), "pitch": 9.0, "fwd": 0.05, "squash": 0.88, "eyes": 1.4, "ears": Vector3(-14, 0, 0)},
	# The plain blows: the pearl sent out and called back; the back of a claw.
	"send_in": {"arms": Vector3(-24, 0, 10), "p:sway_pearl": Vector3(0, 0.03, -0.08), "chest": Vector3(-14, 0, 0), "neck": Vector3(-12, 0, 0), "head": Vector3(18, 0, 0), "eyes": 0.4, "pitch": -4.0},
	"send": {"arms": Vector3(-20, 0, -4), "p:sway_pearl": Vector3(0, -0.02, 0.34), "s:sway_pearl": Vector3(1.7, 1.7, 1.7), "chest": Vector3(20, 0, 0), "neck": Vector3(10, 0, 0), "head": Vector3(-14, 0, 0), "jaw": Vector3(20, 0, 0), "eyes": 1.3, "pitch": 6.0, "fwd": 0.05},
	"cuff_in": {"arm_l": Vector3(-96, 40, 40), "arm_r": Vector3(-10, 0, -20), "chest": Vector3(-6, 34, 0), "neck": Vector3(-6, -10, 0), "head": Vector3(6, -16, 0), "eyes": 0.6, "roll": -4.0},
	"cuff": {"arm_l": Vector3(-34, -56, 0), "arm_r": Vector3(-10, 0, -40), "chest": Vector3(16, -36, 0), "neck": Vector3(6, 14, 0), "head": Vector3(-10, 18, 0), "jaw": Vector3(24, 0, 0), "eyes": 1.3, "fwd": 0.08, "roll": 4.0},
	# Waking: head bowed over the pearl; the eyes open; he unrolls to his full height.
	"dream": {"arms": Vector3(-16, 0, -4), "chest": Vector3(18, 0, 0), "neck": Vector3(26, 0, 0), "head": Vector3(24, 0, 0), "eyes": 0.08, "up": -0.01, "squash": 0.95},
	"behold": {"arms": Vector3(-30, 0, 20), "chest": Vector3(2, 0, 0), "neck": Vector3(-4, 0, 0), "head": Vector3(10, 0, 0), "eyes": 1.4, "up": 0.02},
	"proclaim": {"arms": Vector3(-50, 0, 82), "p:sway_pearl": Vector3(0, 0.16, 0.1), "s:sway_pearl": Vector3(1.8, 1.8, 1.8), "chest": Vector3(-18, 0, 0), "s:chest": Vector3(1.06, 1.02, 1.08), "neck": Vector3(-14, 0, 0), "head": Vector3(-12, 0, 0), "jaw": Vector3(50, 0, 0), "up": 0.12, "squash": 1.08, "shake": 0.6, "eyes": 1.4, "sway": 2.5, "spin": 5.0, "tails": Vector3(-8, 0, 0), "ears": Vector3(-20, 0, 0)},
	# At rest: he listens to the pearl; he rolls it from claw to claw.
	"listen": {"arms": Vector3(-26, 0, 0), "p:sway_pearl": Vector3(0, 0.1, -0.04), "neck": Vector3(8, 0, 6), "head": Vector3(14, 10, 12), "eyes": 0.08, "up": 0.01},
	"listen2": {"arms": Vector3(-30, 0, 2), "p:sway_pearl": Vector3(0, 0.13, -0.04), "neck": Vector3(10, 0, 6), "head": Vector3(18, 12, 14), "eyes": 0.08, "up": 0.03},
	"roll_l": {"arm_l": Vector3(-26, 10, 20), "arm_r": Vector3(-6, 0, -8), "p:sway_pearl": Vector3(0.12, 0.05, -0.02), "chest": Vector3(0, 8, 0), "neck": Vector3(4, 4, 0), "head": Vector3(10, 16, -6), "eyes": 0.7},
	"roll_r": {"arm_r": Vector3(-26, -10, -20), "arm_l": Vector3(-6, 0, 8), "p:sway_pearl": Vector3(-0.12, 0.05, -0.02), "chest": Vector3(0, -8, 0), "neck": Vector3(4, -4, 0), "head": Vector3(10, -16, 6), "eyes": 0.7},
	# The fall: no crash; the light goes out of him, he bows, and lays the pearl down.
	"struck": {"arms": Vector3(-60, 0, 60), "chest": Vector3(-20, 0, 6), "neck": Vector3(-20, 0, 6), "head": Vector3(-24, 0, 6), "jaw": Vector3(40, 0, 0), "eyes": 1.4, "pitch": -8.0, "p:sway_pearl": Vector3(0, 0.12, 0.08)},
	"fade": {"arms": Vector3(-6, 0, 6), "chest": Vector3(22, 0, 8), "neck": Vector3(28, 0, 8), "head": Vector3(20, 0, 6), "jaw": Vector3(8, 0, 0), "eyes": 0.4, "p:sway_pearl": Vector3(0, -0.1, 0.02), "up": -0.02, "squash": 0.93, "sway": 0.4, "spin": 0.3},
	"bowed": {"arms": Vector3(30, 0, 8), "chest": Vector3(50, 0, 12), "neck": Vector3(44, 0, 10), "head": Vector3(14, 0, 10), "eyes": 0.08, "p:sway_pearl": Vector3(0, -0.12, -0.12), "pitch": 9.0, "roll": -5.0, "up": -0.05, "squash": 0.84, "sway": 0.2, "spin": 0.0, "tails": Vector3(12, 0, 0)},
}

const ACTS := {
	"dragon_breath": {"windup": [["incense", 0.4], ["draw", 0.6]], "release": [["breathe_l", 0.09, OUT], ["breathe_r", 0.72, LINE], ["breathe_r", 0.2], ["rest", 0.6]]},
	"heavens_fall": {"windup": [["offer", 0.35], ["lift", 0.65]], "release": [["sentence", 0.09, IN], ["sentence", 0.27], ["lift", 0.34], ["fall", 0.1, IN], ["fall", 0.3], ["amen", 0.4, BACK], ["amen", 0.35], ["rest", 0.5]]},
	"dragon_god:ult": {"windup": [["bless", 0.4], ["raise_r", 0.6]], "release": [["lay_r", 0.08, IN], ["lay_r", 0.42], ["raise_l", 0.38], ["lay_l", 0.12, IN], ["lay_l", 0.5], ["rest", 0.5]]},
	"attack": [
		{"windup": [["send_in", 1.0]], "release": [["send", 0.1, OUT], ["send", 0.16], ["rest", 0.42]]},
		{"windup": [["cuff_in", 1.0]], "release": [["cuff", 0.09, IN], ["cuff", 0.18], ["rest", 0.42]]},
	],
	"roar": {"play": [["dream", 0.24], ["behold", 0.12, OUT], ["behold", 0.24], ["proclaim", 0.26, BACK], ["proclaim", 0.62], ["rest", 0.45]]},
	"fidget": [
		{"play": [["listen", 0.6], ["listen2", 0.6], ["listen", 0.6], ["rest", 0.5]]},
		{"play": [["roll_l", 0.4], ["roll_l", 0.12], ["roll_r", 0.45], ["roll_r", 0.12], ["roll_l", 0.45], ["rest", 0.4]]},
	],
	"die": {"play": [["struck", 0.18, OUT], ["fade", 0.42], ["bowed", 0.4], ["bowed", 0.25]]},
	"rear": {"windup": [["incense", 0.4], ["draw", 0.6]], "release": [["breathe_l", 0.1, OUT], ["breathe_l", 0.3], ["rest", 0.45]]},
	"crouch": {"windup": [["dream", 0.5], ["lift", 0.5]], "release": [["fall", 0.1, IN], ["fall", 0.34], ["rest", 0.45]]},
	"raise": {"windup": [["offer", 0.4], ["lift", 0.6]], "release": [["sentence", 0.1, IN], ["sentence", 0.36], ["rest", 0.45]]},
}
## The print of the claw: the palm, and four talons before it.
const PALM := 2.4
const TALONS := [-1.08, -0.37, 0.37, 1.08]


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"dragon_god:ult": {"th": "หัตถ์เทพมังกรประทับพิภพ", "style": "heaven", "slow": 1.5}}


## Two prints of a claw on the ground: the right one over the hero, the left one beside it.
func plan(_key: String, _o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var side := Vector3(-f.z, 0, f.x) * (1.0 if rng.randf() < 0.5 else -1.0)
	for k in 2:
		var c := h + (side * 6.4 - f * 0.6) * float(k)
		var palm := BossAttack._shot(c, PALM, 1.6 + float(k), 1.5, k)
		palm["yaw"] = atan2(f.x, f.z)
		out.append(palm)
		for a: float in TALONS:
			out.append(BossAttack._shot(c + f.rotated(Vector3.UP, a) * 3.55, 1.1, 1.6 + float(k), 1.3, k))
	return out


## He floats, and nothing hurries him: the neck writes a slow S, the pearl bobs before him.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	out["up"] = 0.008 * sin(beat)
	out["chest"] = Vector3(0.1 * walk, sin(beat) * (0.06 + 0.08 * walk), sin(beat) * 0.03)
	out["neck"] = Vector3(0.12 * walk + 0.1 * run, -sin(beat - 0.7) * (0.09 + 0.08 * walk), 0)
	out["head"] = Vector3(-0.2 * walk - 0.08 * run, sin(beat - 1.4) * 0.07, 0)
	out["p:sway_pearl"] = Vector3(0.012 * sin(beat - 0.5), 0.014 * sin(beat * 2.0), 0.03 * walk)
	out["arms"] = Vector3(-0.1 + 0.05 * sin(beat), 0, 0.06)


## Tongues of temple fire: each licks up, leans out along its own way and curls at the tip.
static func _fire(b: BossProps.Build, n: int, r: float, tall: float, thick: float) -> void:
	for i in n:
		var a := TAU * float(i) / float(n)
		var k := 1.0 - 0.28 * float(i % 2)
		b.at = Transform3D(Basis(Vector3.UP, a).scaled(Vector3(1, k, 1)), Vector3(sin(a), 0, cos(a)) * r)
		var path: Array = []
		for j in 8:
			var t := float(j) / 7.0
			path.append(Vector3(sin(t * 5.4) * 0.13 * (0.4 + t), t, 0.2 * sin(PI * t)) * tall)
		b.limb(path, thick, 0.0, Color("e8661a") if i % 2 == 0 else AMBER, SUN, 6)
	b.at = Transform3D.IDENTITY


static func _blaze() -> ArrayMesh:
	return BossProps.mesh("dragon_god_blaze", func(b: BossProps.Build) -> void:
		_fire(b, 8, 0.62, 0.75, 0.2)
		_fire(b, 4, 0.2, 1.25, 0.24))


## What goes on burning: low tongues in a ring, jade at the heart.
static func _ember() -> ArrayMesh:
	return BossProps.mesh("dragon_god_ember", func(b: BossProps.Build) -> void:
		_fire(b, 9, 0.72, 0.55, 0.12)
		b.disc(0.0, 0.95, Color(AMBER, 0.75), Color(AMBER, 0.0), 24, 0.04))


## The breath itself, 1 long, leading +Z: ribbons of gold and jade wound round a bright heart,
## opening from the lips.
static func _breath() -> ArrayMesh:
	return BossProps.mesh("dragon_god_breath", func(b: BossProps.Build) -> void:
		for i in 6:
			var path: Array = []
			var a0 := TAU * float(i) / 6.0
			for k in 8:
				var t := float(k) / 7.0
				var a := a0 + 3.4 * t
				path.append(Vector3(sin(a), cos(a), 0) * lerpf(0.02, 0.8, pow(t, 1.2)) + Vector3(0, 0, t))
			b.limb(path, 0.05, 0.13, Color(SUN if i % 3 != 0 else MINT, 0.95), Color(AMBER if i % 3 != 0 else JADE, 0.12), 4)
		b.limb([Vector3.ZERO, Vector3(0, 0, 0.5), Vector3(0, 0, 0.96)], 0.05, 0.5, Color(SUN, 0.9), Color(GOLD, 0.05), 7))


## Heaven's lightning, 10 high: a white-gold bolt with jade forks.
static func _bolt() -> ArrayMesh:
	return BossProps.mesh("dragon_god_bolt", func(b: BossProps.Build) -> void:
		var path: Array = [Vector3.ZERO]
		for i in 9:
			path.append(Vector3((0.34 + 0.05 * float(i % 3)) * (1.0 if i % 2 == 0 else -1.0), 0.7 + 1.1 * float(i), 0.22 * sin(float(i) * 2.2)))
		# The gold edge first, the white heart over it.
		for fork: Array in [[2, 1.0], [4, -1.0], [6, 1.0]]:
			var p: Vector3 = path[fork[0]]
			b.limb([p, p + Vector3(fork[1] * 0.75, -0.35, 0.2), p + Vector3(fork[1] * 0.7, -1.0, 0.1), p + Vector3(fork[1] * 1.3, -1.7, 0.2)], 0.15, 0.0, MINT, JADE, 4)
		b.limb(path, 0.24, 0.36, AMBER, GOLD, 6)
		b.limb(path, 0.11, 0.2, Color.WHITE, SUN, 5))


## His seal, burnt into the ground: two rings and eight flames pointing out.
static func _seal() -> ArrayMesh:
	return BossProps.mesh("dragon_god_seal", func(b: BossProps.Build) -> void:
		b.disc(0.0, 0.6, Color(SUN, 0.85), Color(GOLD, 0.25), 24, 0.05)
		b.disc(0.6, 0.68, GOLD, SUN, 28, 0.07)
		b.disc(0.92, 1.0, JADE, MINT, 32, 0.07)
		for i in 8:
			b.at = Transform3D(Basis(Vector3.UP, TAU * float(i) / 8.0), Vector3(0, 0.09, 0))
			b.leaf(Vector3(0, 0, 0.62), Vector3(0.07, 0, 0.98), Vector3(0.3, 0, 0), AMBER, SUN, 0.35))


## A ring of light with flames on its rim, face up.
static func _halo() -> ArrayMesh:
	return BossProps.mesh("dragon_god_halo", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(0.9, 0.0), Vector2(1.0, 0.05), Vector2(0.9, 0.1), Vector2(0.84, 0.05), Vector2(0.9, 0.0)], [BRASS, GOLD, SUN, GOLD], 24)
		for i in 8:
			b.at = Transform3D(Basis(Vector3.UP, TAU * float(i) / 8.0), Vector3(0, 0.05, 0))
			b.limb([Vector3(0, 0, 0.98), Vector3(0.1, 0.05, 1.22), Vector3(-0.04, 0.12, 1.5)], 0.09, 0.0, GOLD, SUN, 4))


## Heaven's claw, palm down, talons toward +Z, its arm coming down out of a ring of cloud. One
## unit is the palm's radius.
static func _claw() -> ArrayMesh:
	return BossProps.mesh("dragon_god_claw", func(b: BossProps.Build) -> void:
		var skin := Color("f2ede4")
		var low := Color("c2a47e")
		b.ball(Vector3(0, 0.42, 0), Vector3(0.82, 0.46, 0.8), low, skin, 14, 6)
		for a: float in TALONS + [PI]:
			b.at = Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (1.0 if absf(a) < 2.0 else 0.74)), Vector3.ZERO)
			b.limb([Vector3(0, 0.44, 0.45), Vector3(0, 0.68, 0.78), Vector3(0, 0.62, 1.02), Vector3(0, 0.38, 1.22)], 0.29, 0.2, skin, GILT, 8)
			b.limb([Vector3(0, 0.44, 1.14), Vector3(0, 0.36, 1.38), Vector3(0, 0.16, 1.5), Vector3(0, -0.02, 1.48)], 0.21, 0.0, BRASS, SUN, 7)
		b.at = Transform3D.IDENTITY
		# The arm in rings of scale, a gold bracelet, a cuff of jade mane.
		for i in 5:
			var foot := Vector3(0, 0.62 + 0.52 * float(i), -0.22 - 0.19 * float(i))
			b.limb([foot, foot + Vector3(0, 0.68, -0.24)], 0.52 + 0.03 * float(i), 0.4 + 0.03 * float(i), low, skin, 12)
		b.limb([Vector3(0, 0.98, -0.32), Vector3(0, 1.2, -0.4)], 0.6, 0.56, BRASS, GOLD, 12)
		for i in 9:
			var d := Vector3.BACK.rotated(Vector3.UP, TAU * float(i) / 9.0)
			var root := Vector3(0, 1.22, -0.42) + d * 0.42
			b.limb([root, root + d * 0.36 + Vector3(0, 0.22, 0), root + d * 0.44 + Vector3(0, 0.78, 0)], 0.2, 0.0, JADE, MINT, 5)
		for i in 8:
			var d := Vector3.BACK.rotated(Vector3.UP, TAU * float(i) / 8.0)
			b.ball(Vector3(0, 3.1, -1.1) + d * 0.72, Vector3.ONE * (0.5 if i % 2 == 0 else 0.4), Color("8f9fd0"), Color("ffffff"), 8, 5)
		b._st.generate_normals())


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	if v == null:
		return
	var host := cast.get_parent()
	var pearl := func() -> Vector3: return v.bone_at("sway_pearl", Vector3(0, 0.0, 0.026))
	match cast.key:
		"dragon_breath":
			BossProps.follow(cast, _halo(), pearl, {"size": v.height * 0.15, "rise": cast.windup * 0.8, "spin": 1.0})
		"heavens_fall":
			# The ring of judgement opens over his crown, and he raises the pearl into it.
			var over := func() -> Vector3:
				var p := v.bone_at("sway_pearl", Vector3(0, 0.0, 0.026))
				return Vector3(p.x, maxf(p.y, cast.mob.global_position.y + v.height * 1.02), p.z)
			BossProps.follow(cast, _halo(), over, {"size": v.height * 0.26, "rise": cast.windup * 0.9, "spin": 1.0})
		"dragon_god:ult":
			for i in range(0, cast.shots.size(), 5):
				var c: Vector3 = cast.shots[i].pos
				_reach(host, c, float(cast.shots[i].get("yaw", atan2(c.x - cast.global_position.x, c.z - cast.global_position.z))), float(cast.shots[i].at))


## The claw comes down out of the sky over [param at], waits there, and is laid down at
## [param due].
static func _reach(host: Node, at: Vector3, yaw: float, due: float) -> void:
	var claw := BossProps.put(host, _claw(), at + Vector3(0, 14.0, 0), {"size": PALM, "yaw": yaw, "world": true})
	claw.hide()
	var t := claw.create_tween()
	t.tween_interval(maxf(due - 0.9, 0.0))
	t.tween_callback(claw.show)
	t.tween_property(claw, "position:y", 6.6, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.3)
	t.tween_property(claw, "position:y", 0.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(claw.queue_free)


func release(cast: BossCast) -> bool:
	var v := cast.mob.visual as ToonMonsterVisual
	if v == null or cast.key != "dragon_breath" or cast.shots.is_empty():
		return true
	# The river of fire, from his lips to the row it has reached, swept with the neck.
	var o := cast.mob.global_position * Vector3(1, 0, 1)
	var f: Vector3 = (cast.shots[0].pos - o).normalized()
	var stream := BossProps.put(cast.get_parent(), _breath(), v.bone_at("jaw"), {"size": 0.1, "world": true, "mat": BossProps.glow()})
	var t := stream.create_tween()
	t.tween_method(func(u: float) -> void:
		var lips := v.bone_at("jaw", Vector3(0, 0.02, 0.09))
		var to := o + f.rotated(Vector3.UP, lerpf(0.26, -0.26, u)) * lerpf(4.0, 13.5, u) + Vector3(0, 0.7, 0)
		var way := to - lips
		var wide := lerpf(1.5, 2.6, u) * minf(1.0, (1.0 - u) * 6.0)
		stream.global_transform = Transform3D(Basis.looking_at(-way.normalized(), Vector3.UP) * Basis(Vector3.BACK, u * 9.0) * Basis.from_scale(Vector3(wide, wide, way.length())), lips), 0.0, 1.0, 0.88)
	t.tween_callback(stream.queue_free)
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	match key:
		"dragon_breath":
			var out := (pos - mob.global_position) * Vector3(1, 0, 1)
			BossProps.pop(parent, _blaze(), pos, {"size": Vector3(r, r * 1.25, r), "yaw": atan2(out.x, out.z), "spin": 0.12, "hold": 0.34, "rise": 0.12, "sink": 0.3, "mat": BossProps.glow()})
			if float(shot.get("linger", 0.0)) > 0.0:
				BossProps.pop(parent, _ember(), pos, {"size": r, "flat": true, "spin": 0.5, "delay": 0.4, "hold": float(shot.linger) - 0.7, "sink": 0.3, "must": true, "mat": BossProps.glow()})
		"heavens_fall":
			var tall := 1.1 if r < 2.5 else 1.35
			var bolt := BossProps.pop(parent, _bolt(), pos, {"size": Vector3(r * 0.5, tall, r * 0.5), "yaw": float(i) * 1.9, "rise": 0.03, "hold": 0.14, "sink": 0.12, "mat": BossProps.glow()})
			if bolt != null:
				bolt.scale = Vector3(r * 0.5, tall, r * 0.5)
			BossProps.pop(parent, _seal(), pos, {"size": r, "flat": true, "spin": 0.2, "rise": 0.12, "hold": 0.4, "sink": 0.3, "mat": BossProps.glow()})
		"dragon_god:ult":
			if r < 2.0:
				return true
			# The claw lies where it was laid, then is taken back up.
			var claw := BossProps.put(parent, _claw(), pos, {"size": PALM, "yaw": float(shot.get("yaw", 0.0))})
			VfxBudget.track_decoration(claw)
			var t := claw.create_tween()
			t.tween_property(claw, "scale:y", PALM * 0.86, 0.06)
			t.tween_property(claw, "scale:y", PALM, 0.12)
			t.tween_interval(0.24)
			t.tween_property(claw, "position:y", 15.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_callback(claw.queue_free)
			BossProps.pop(parent, _seal(), pos, {"size": 4.6, "flat": true, "spin": 0.15, "rise": 0.16, "hold": 0.55, "sink": 0.35, "mat": BossProps.glow()})
			VfxKit.shockwave(parent, pos + Vector3(0, 0.12, 0), GOLD, 4.8)
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _seal(), at * Vector3(1, 0, 1), {"size": 1.2, "flat": true, "spin": 0.2, "hold": 0.1, "sink": 0.28, "mat": BossProps.glow()})


## His seal opens under him; in his anger lightning stands round its rim.
func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	var at := mob.global_position
	var wide := mob.body_radius() + 2.4 + 0.8 * float(phase)
	BossProps.pop(parent, _seal(), at, {"size": wide, "flat": true, "spin": 0.5, "rise": 0.35, "hold": 0.9, "sink": 0.4, "must": true, "mat": BossProps.glow()})
	var places: Array = []
	for i in 3 + 2 * phase:
		var a := TAU * float(i) / float(3 + 2 * phase)
		places.append(Transform3D(Basis(Vector3.UP, a * 2.3).scaled(Vector3(0.8, 0.7, 0.8)), Vector3(sin(a), 0, cos(a)) * wide))
	BossProps.crowd(parent, _bolt(), at, places, 0.5, {"rise": 0.05, "hold": 0.25, "sink": 0.12, "mat": BossProps.glow()})
