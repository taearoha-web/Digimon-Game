extends BossActs
## เอเธอเรียน, king of the sky citadel: a general of light. Nothing in him is wasted: he
## stands at attention, moves in short exact strokes and holds each one like a statue. His six
## wings are his shield and his standard: they shut round him, they snap open rank by rank.
## The little sun in his left palm stretches into lances; the sceptre gives the orders.
##   sun_lances    the sun in his palm becomes a lance; a thrower's stance, one throw
##   radiant_wings the wings close over his head, then fan open: feathers of light stand up
##                 on both sides, front to back, and the sceptre brings the sun down
##   sky_celestial_king:ult "ราชโองการทลายฟ้า": he rises over the field with a rank of lances
##                 behind him, orders two volleys, then comes down himself, sceptre first

const PALE := Color("fff4cc")
const GOLD := Color("f2b234")
const LOW := Color("a8601a")
const IVORY := Color("f0ecf4")
const SKY := Color("8cb4f0")
const ROYAL := Color("2c52a8")

## "span": how wide he makes his wings (see poses()).
const POSES := {
	# At attention, the sceptre upright before his face.
	"salute": {"arm_r": Vector3(-62, 34, 0), "hand_r": Vector3(54, 0, -16), "arm_l": Vector3(8, 0, -6), "chest": Vector3(-6, 0, 0), "head": Vector3(6, 0, 0), "wings": Vector3(0, 26, -34), "up": 0.02, "squash": 1.03, "flap": 0.0, "sway": 0.3, "eyes": 0.6},
	# The thrower: side on, the lance far back, the sceptre arm pointing out the mark.
	"javelin": {"span": 1.15, "arm_l": Vector3(-140, 24, 52), "s:arm_l": Vector3(1.35, 1.35, 1.35), "hand_l": Vector3(-20, 0, 0), "arm_r": Vector3(-80, -48, 0), "hand_r": Vector3(100, 0, 0), "chest": Vector3(-12, 34, 0), "head": Vector3(4, -40, 0), "yaw": 20.0, "pitch": -9.0, "roll": -5.0, "fwd": -0.07, "up": 0.06, "wings": Vector3(0, 12, 0), "wings2": Vector3(0, 0, 6), "flap": 0.0, "sway": 0.3},
	"hurl": {"span": 1.2, "s:arm_l": Vector3(1.3, 1.3, 1.3), "arm_l": Vector3(-70, 44, 6), "hand_l": Vector3(-20, 0, 0), "arm_r": Vector3(46, 0, -24), "hand_r": Vector3(-30, 0, 0), "chest": Vector3(20, -46, 0), "head": Vector3(-8, 40, 0), "yaw": -14.0, "pitch": 14.0, "fwd": 0.12, "wings": Vector3(0, 48, 10), "wings2": Vector3(0, 26, 0), "flap": 0.0},
	# The gate: all six wings closed over his head like a spire, the sceptre in the middle of it.
	"spire": {"span": 1.3, "arm_r": Vector3(-70, 40, 0), "hand_r": Vector3(66, 0, -16), "arm_l": Vector3(-60, -40, 0), "chest": Vector3(-4, 0, 0), "head": Vector3(14, 0, 0), "wings": Vector3(0, 8, 52), "wings2": Vector3(0, 0, 14), "sway_mid_l": Vector3(0, 0, 34), "sway_mid_r": Vector3(0, 0, -34), "sway_low_l": Vector3(0, 0, 66), "sway_low_r": Vector3(0, 0, -66), "squash": 1.08, "up": 0.03, "flap": 0.0, "sway": 0.0, "eyes": 0.2},
	"open": {"span": 1.4, "arms": Vector3(-30, 0, 62), "hand_r": Vector3(20, 0, 30), "chest": Vector3(-14, 0, 0), "head": Vector3(-8, 0, 0), "wings": Vector3(0, -16, 2), "wings2": Vector3(0, -8, 6), "up": 0.08, "squash": 1.06, "flap": 0.0, "eyes": 1.2},
	"sweep": {"span": 1.45, "arms": Vector3(26, 0, 58), "hand_r": Vector3(-30, 0, 20), "chest": Vector3(-20, 0, 0), "head": Vector3(-2, 0, 0), "wings": Vector3(0, 30, -4), "wings2": Vector3(0, 18, 2), "sway_mid_l": Vector3(0, 14, 6), "sway_mid_r": Vector3(0, -14, -6), "up": 0.13, "squash": 1.05, "flap": 0.0},
	"verdict_up": {"span": 1.35, "arm_r": Vector3(-158, 10, 14), "hand_r": Vector3(130, 0, 0), "arm_l": Vector3(20, 0, 30), "chest": Vector3(-16, 0, 0), "head": Vector3(-6, 0, 0), "wings": Vector3(0, 10, 8), "wings2": Vector3(0, 0, 10), "up": 0.16, "flap": 0.0},
	"verdict": {"span": 1.25, "arm_r": Vector3(-72, 10, 0), "hand_r": Vector3(142, 0, 0), "arm_l": Vector3(38, 0, 26), "chest": Vector3(18, 12, 0), "head": Vector3(-14, 0, 0), "wings": Vector3(0, 30, -30), "wings2": Vector3(0, 10, -16), "pitch": 8.0, "fwd": 0.08, "squash": 0.95, "flap": 0.0},
	# Over the field: a cross of wings, the whole rank of lances behind him.
	"ascend": {"span": 1.5, "arms": Vector3(-24, 0, 88), "hand_r": Vector3(20, 0, 60), "chest": Vector3(-10, 0, 0), "head": Vector3(18, 0, 0), "wings": Vector3(0, 0, -6), "wings2": Vector3(0, 0, 0), "sway_low_l": Vector3(0, 0, -14), "sway_low_r": Vector3(0, 0, 14), "up": 0.4, "squash": 1.05, "flap": 0.35, "spin": 2.5},
	"order": {"span": 1.45, "arm_r": Vector3(-76, 0, 6), "hand_r": Vector3(150, 0, 0), "arm_l": Vector3(16, 0, 40), "chest": Vector3(12, 14, 0), "head": Vector3(8, -8, 0), "wings": Vector3(0, 6, 2), "up": 0.42, "pitch": 8.0, "flap": 0.0, "spin": 2.5},
	"order_l": {"span": 1.45, "arm_l": Vector3(-88, -10, 10), "arm_r": Vector3(20, 0, -46), "hand_r": Vector3(-20, 0, 0), "chest": Vector3(12, -20, 0), "head": Vector3(8, 14, 0), "wings": Vector3(0, 6, 2), "up": 0.44, "pitch": 8.0, "flap": 0.0, "spin": 2.5},
	"poise": {"span": 1.4, "arms": Vector3(-150, -16, 10), "hand_r": Vector3(150, 0, 0), "chest": Vector3(-20, 0, 0), "head": Vector3(26, 0, 0), "wings": Vector3(0, 34, 46), "wings2": Vector3(0, 10, 30), "up": 0.62, "pitch": -14.0, "fwd": -0.06, "flap": 0.0, "spin": 3.0},
	"dive": {"span": 1.4, "arm_r": Vector3(-86, 16, 0), "hand_r": Vector3(168, 0, 0), "arm_l": Vector3(50, 0, 20), "chest": Vector3(16, 0, 0), "head": Vector3(-34, 0, 0), "wings": Vector3(0, 66, 40), "wings2": Vector3(0, 20, 20), "fwd": 0.5, "up": 0.02, "pitch": 34.0, "squash": 1.04, "flap": 0.0, "eyes": 1.2},
	"landed": {"span": 1.3, "arm_r": Vector3(-70, 16, 0), "hand_r": Vector3(150, 0, 0), "arm_l": Vector3(30, 0, 40), "chest": Vector3(22, 0, 0), "head": Vector3(-20, 0, 0), "wings": Vector3(0, 14, -12), "wings2": Vector3(0, 0, -16), "fwd": 0.53, "up": -0.05, "pitch": 14.0, "squash": 0.9, "flap": 0.0},
	# The plain blows: a fencer's thrust, and three wings swung like a shield.
	"draw": {"arm_r": Vector3(44, 0, -30), "hand_r": Vector3(30, 0, 0), "arm_l": Vector3(-74, 40, 6), "chest": Vector3(-4, -44, 0), "head": Vector3(2, 40, 0), "yaw": -14.0, "fwd": -0.05, "wings": Vector3(0, 30, 6), "flap": 0.0},
	"thrust": {"span": 1.15, "s:arm_r": Vector3(1.25, 1.25, 1.25), "arm_r": Vector3(-88, -56, 0), "hand_r": Vector3(170, 0, 0), "arm_l": Vector3(48, 0, 30), "chest": Vector3(12, 46, 0), "head": Vector3(-4, -38, 0), "yaw": 12.0, "pitch": 10.0, "fwd": 0.17, "wings": Vector3(0, 46, 4), "flap": 0.0},
	"shield_in": {"span": 1.25, "wing_l": Vector3(0, 58, 20), "wing2_l": Vector3(0, 30, 10), "wing_r": Vector3(0, -20, 14), "arm_l": Vector3(20, 0, 50), "arm_r": Vector3(-30, 30, 0), "chest": Vector3(-6, 38, 0), "head": Vector3(4, -30, 0), "yaw": 24.0, "flap": 0.0},
	"shield": {"span": 1.4, "wing_l": Vector3(0, -72, -14), "wing2_l": Vector3(0, -30, 0), "wing_r": Vector3(0, -44, 10), "arm_l": Vector3(-70, -40, 20), "arm_r": Vector3(36, 0, -20), "chest": Vector3(12, -46, 0), "head": Vector3(-6, 32, 0), "yaw": -26.0, "fwd": 0.12, "pitch": 7.0, "flap": 0.0},
	# The standard unfurled: the low pair, the middle pair, the great pair.
	"furled": {"arm_r": Vector3(-62, 34, 0), "hand_r": Vector3(54, 0, -16), "head": Vector3(16, 0, 0), "chest": Vector3(6, 0, 0), "wings": Vector3(0, 10, -64), "wings2": Vector3(0, 0, -46), "sway_mid_l": Vector3(0, 0, -20), "sway_mid_r": Vector3(0, 0, 20), "flap": 0.0, "eyes": 0.1, "squash": 0.98},
	"unfurl_1": {"span": 1.1, "arm_r": Vector3(-62, 34, 0), "hand_r": Vector3(54, 0, -16), "head": Vector3(6, 0, 0), "chest": Vector3(0, 0, 0), "wings": Vector3(0, 4, -40), "wings2": Vector3(0, 0, -40), "sway_mid_l": Vector3(0, 0, 10), "sway_mid_r": Vector3(0, 0, -10), "sway_low_l": Vector3(0, 0, 34), "sway_low_r": Vector3(0, 0, -34), "flap": 0.0, "up": 0.02},
	"unfurl_2": {"span": 1.45, "arm_r": Vector3(-120, 10, 20), "hand_r": Vector3(100, 0, 0), "arm_l": Vector3(0, 0, 40), "head": Vector3(-4, 0, 0), "chest": Vector3(-10, 0, 0), "wings": Vector3(0, 0, 4), "wings2": Vector3(0, 0, 8), "sway_mid_l": Vector3(0, 0, 4), "sway_mid_r": Vector3(0, 0, -4), "flap": 0.0, "up": 0.06, "squash": 1.05, "eyes": 1.3},
	"planted": {"span": 1.35, "arm_r": Vector3(-70, 0, -10), "hand_r": Vector3(70, 0, 0), "arm_l": Vector3(0, 0, 56), "head": Vector3(-10, 0, 0), "chest": Vector3(-4, 0, 0), "wings": Vector3(0, -6, -2), "wings2": Vector3(0, 0, 0), "flap": 0.0, "squash": 0.95, "eyes": 1.2},
	# At rest: he looks into the sun he keeps; he dresses his feathers.
	"regard": {"arm_l": Vector3(-66, -30, 0), "hand_l": Vector3(-20, 0, 0), "head": Vector3(12, 16, 6), "chest": Vector3(4, 8, 0), "eyes": 0.7},
	"regard2": {"arm_l": Vector3(-84, -34, 0), "hand_l": Vector3(-20, 60, 0), "head": Vector3(4, 14, -4), "chest": Vector3(0, 6, 0), "eyes": 0.9},
	"ruffle": {"span": 1.15, "wings": Vector3(0, 24, 24), "wings2": Vector3(0, 10, 16), "chest": Vector3(-8, 0, 0), "head": Vector3(-6, 24, 0), "up": 0.02, "flap": 0.0},
	"settle": {"wings": Vector3(0, 20, -36), "wings2": Vector3(0, 0, -20), "head": Vector3(6, 24, 4), "flap": 0.0, "eyes": 0.4},
	# The fall: struck, he will not lie down: a knee, the sceptre, and the great wings on the ground.
	"struck": {"span": 1.2, "arms": Vector3(-10, 0, 70), "chest": Vector3(-26, 10, 0), "head": Vector3(-24, 0, 10), "wings": Vector3(0, -30, 40), "wings2": Vector3(0, -20, 30), "pitch": -14.0, "up": 0.05, "eyes": 1.3, "flap": 0.0},
	"knee": {"span": 1.2, "arm_r": Vector3(-64, 24, 0), "hand_r": Vector3(44, 0, -10), "arm_l": Vector3(-30, 0, 16), "chest": Vector3(18, 0, 0), "head": Vector3(-6, 0, 0), "wings": Vector3(0, 10, 10), "wings2": Vector3(0, 0, -20), "up": -0.13, "pitch": 6.0, "flap": 0.0, "eyes": 0.6},
	"fallen": {"span": 1.25, "arm_r": Vector3(-70, 28, 0), "hand_r": Vector3(42, 0, -10), "arm_l": Vector3(4, 0, 6), "chest": Vector3(20, 0, 0), "head": Vector3(30, 0, 8), "wings": Vector3(-8, 4, -60), "wings2": Vector3(0, 0, -26), "sway_mid_l": Vector3(0, 0, 26), "sway_mid_r": Vector3(0, 0, -26), "up": -0.2, "pitch": 5.0, "flap": 0.0, "sway": 0.2, "eyes": 0.06, "squash": 0.95},
}

const ACTS := {
	"sun_lances": {"windup": [["salute", 0.3, OUT], ["javelin", 0.7, BACK]], "release": [["hurl", 0.08, IN], ["hurl", 0.45], ["rest", 0.45]]},
	"radiant_wings": {"windup": [["salute", 0.35, OUT], ["spire", 0.65, OUT]], "release": [["open", 0.1, BACK], ["sweep", 0.55, LINE], ["verdict_up", 0.33, OUT], ["verdict", 0.12, IN], ["verdict", 0.35], ["rest", 0.45]]},
	"sky_celestial_king:ult": {"windup": [["salute", 0.3, OUT], ["ascend", 0.7, BACK]], "release": [["order", 0.08, IN], ["order", 0.3], ["order_l", 0.17, OUT], ["order_l", 0.2], ["poise", 0.45, OUT], ["poise", 0.15], ["dive", 0.15, IN], ["landed", 0.1, OUT], ["landed", 0.4], ["rest", 0.6]]},
	"attack": [
		{"windup": [["draw", 1.0, OUT]], "release": [["thrust", 0.07, IN], ["thrust", 0.2], ["rest", 0.35]]},
		{"windup": [["shield_in", 1.0, OUT]], "release": [["shield", 0.1, IN], ["shield", 0.2], ["rest", 0.35]]},
	],
	"roar": {"play": [["furled", 0.3, OUT], ["unfurl_1", 0.2, BACK], ["unfurl_1", 0.1], ["unfurl_2", 0.22, BACK], ["unfurl_2", 0.12], ["planted", 0.1, IN], ["planted", 0.5], ["rest", 0.35]]},
	"fidget": [
		{"play": [["regard", 0.5], ["regard2", 0.6], ["regard2", 0.5], ["rest", 0.5]]},
		{"play": [["ruffle", 0.35, BACK], ["settle", 0.35], ["settle", 0.5], ["rest", 0.4]]},
	],
	"die": {"play": [["struck", 0.14, OUT], ["knee", 0.36, IN], ["fallen", 0.4, OUT], ["fallen", 0.3]]},
	"rear": {"windup": [["salute", 0.3], ["javelin", 0.7, BACK]], "release": [["hurl", 0.08, IN], ["hurl", 0.35], ["rest", 0.4]]},
	"crouch": {"windup": [["spire", 1.0, OUT]], "release": [["open", 0.1, BACK], ["open", 0.35], ["rest", 0.4]]},
	"raise": {"windup": [["verdict_up", 1.0, BACK]], "release": [["verdict", 0.1, IN], ["verdict", 0.35], ["rest", 0.4]]},
}


func poses() -> Dictionary:
	var out := {}
	for name_: String in POSES:
		var p: Dictionary = (POSES[name_] as Dictionary).duplicate()
		if p.has("span"):
			p["s:wing_l"] = Vector3.ONE * float(p.span)
			p["s:wing_r"] = p["s:wing_l"]
			p.erase("span")
		out[name_] = p
	return out


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"sky_celestial_king:ult": {"th": "ราชโองการทลายฟ้า", "style": "light", "slow": 0.0}}


## Two volleys in line across the hero, the second between the first; then he lands in front
## of where he stood.
func plan(_key: String, o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var side := Vector3(-f.z, 0, f.x)
	for i in 3:
		out.append(BossAttack._shot(h + side * 4.4 * float(i - 1), 1.8, 1.4 + 0.06 * absf(float(i - 1)), 1.3, 0))
	for i in 4:
		out.append(BossAttack._shot(h + f * 1.2 + side * (4.4 * float(i) - 6.6), 1.8, 1.95 + 0.04 * float(i), 1.3, 1))
	out.append(BossAttack._shot(o + f * 4.0, 3.1, 3.02, 1.5, 2))
	return out


## Upright and still: he glides, the wings laid back like a cloak, one beat to a step.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var back := walk * (0.35 + 0.35 * run)
	var stroke := sin(beat) * 0.16 * walk
	out["wing_l"] = Vector3(0, back, 0.06 * (1.0 - walk) + stroke)
	out["wing_r"] = Vector3(0, -back, -0.06 * (1.0 - walk) - stroke)
	out["head"] = Vector3(-0.1 - 0.06 * run, 0, 0) * walk
	out["arm_l"] = Vector3(0.45, 0, -0.1) * walk
	out["arm_r"] = Vector3(-0.35, 0.3, 0) * walk
	out["up"] = absf(sin(beat)) * 0.02 * walk
	out["pitch"] = -0.05 * walk + 0.12 * run


## A lance of sunlight, one metre long, leading +Z.
static func _build_lance(b: BossProps.Build) -> void:
	b.limb([Vector3(0, 0, -0.5), Vector3(0, 0, 0.18)], 0.013, 0.02, LOW, GOLD, 5)
	b.leaf(Vector3(0, 0, 0.1), Vector3(0, 0, 0.5), Vector3(0.12, 0, 0), GOLD, PALE, 0.3)
	b.leaf(Vector3(0, 0, 0.1), Vector3(0, 0, 0.5), Vector3(0, 0.12, 0), LOW, PALE, 0.3)
	for i in 6:
		var a := TAU * float(i) / 6.0
		var out := Vector3(cos(a), sin(a), 0)
		b.leaf(Vector3(0, 0, 0.1), out * 0.11 + Vector3(0, 0, 0.05), Vector3(-out.y, out.x, 0) * 0.05, LOW, PALE)
	for i in 3:
		var a := TAU * float(i) / 3.0
		var out := Vector3(cos(a), sin(a), 0)
		b.leaf(Vector3(0, 0, -0.34), out * 0.09 + Vector3(0, 0, -0.56), out * 0.07, ROYAL, SKY, 0.6)


static func _lance() -> ArrayMesh:
	return BossProps.mesh("sky_celestial_king_lance", _build_lance)


## Seven of them in a rank, fanned behind him.
static func _rank() -> ArrayMesh:
	return BossProps.mesh("sky_celestial_king_rank", func(b: BossProps.Build) -> void:
		for i in 7:
			var a := (float(i) - 3.0) * 0.36
			var way := Vector3(sin(a), cos(a), 0)
			b.at = Transform3D(Basis(Vector3.BACK.cross(way), Vector3.BACK, way).scaled(Vector3.ONE * 0.8), way * 0.75)
			_build_lance(b))


## His seal on the ground: a ring and the rays of the sun, one metre wide each way.
static func _seal() -> ArrayMesh:
	return BossProps.mesh("sky_celestial_king_seal", func(b: BossProps.Build) -> void:
		b.disc(0.9, 1.0, GOLD, PALE, 32, 0.05)
		b.disc(0.82, 0.86, ROYAL, ROYAL, 32, 0.05)
		for i in 12:
			var a := TAU * float(i) / 12.0
			var out := Vector3(cos(a), 0, sin(a))
			var far := 0.8 if i % 2 == 0 else 0.58
			b.leaf(out * 0.16 + Vector3(0, 0.06, 0), out * far + Vector3(0, 0.07, 0), Vector3(-out.z, 0, out.x) * 0.17, GOLD if i % 2 == 0 else ROYAL, PALE if i % 2 == 0 else SKY, 0.35))


## A crown of light standing on the rim of the seal.
static func _crown() -> ArrayMesh:
	return BossProps.mesh("sky_celestial_king_crown", func(b: BossProps.Build) -> void:
		for i in 10:
			var a := TAU * float(i) / 10.0
			var out := Vector3(cos(a), 0, sin(a))
			b.shard(out * 0.78, 0.07, 0.62 if i % 2 == 0 else 0.36, LOW, PALE, out * 0.2, 4, 0.4))


## A piece of a wing standing on the ground: long feathers swept to [param back] (its left 1,
## its right -1), white with gold ends over a row of blue ones.
static func _plume(back: float) -> ArrayMesh:
	return BossProps.mesh("sky_celestial_king_plume_%s" % ("l" if back > 0.0 else "r"), func(b: BossProps.Build) -> void:
		for i in 7:
			var u := float(i) / 6.0
			var lean := lerpf(-0.12, 0.95, u)
			var way := Vector3(sin(lean) * back, cos(lean), 0.16)
			var wide := Vector3(cos(lean), -sin(lean) * back, 0) * 0.34
			var foot := Vector3(lerpf(-0.6, 0.4, u) * back, 0, 0)
			var tall := 1.25 + 0.65 * sin(PI * (0.15 + 0.7 * u))
			b.leaf(foot, foot + way * tall, wide, SKY, IVORY, 0.62, Vector3(0, 0, -0.1))
			for face: float in [-0.02, 0.02]:
				b.leaf(foot + way * tall * 0.6 + Vector3(0, 0, face - 0.09), foot + way * tall * 1.04 + Vector3(0, 0, face), wide * 0.72, GOLD, PALE, 0.35)
			if i < 6:
				b.leaf(foot + Vector3(0, 0, 0.1), foot + way * tall * 0.56 + Vector3(0, 0, 0.14), wide * 0.95, ROYAL, SKY, 0.6))


## The sun he calls down: a thick disc and its rays, facing +Z.
static func _sun() -> ArrayMesh:
	return BossProps.mesh("sky_celestial_king_sun", func(b: BossProps.Build) -> void:
		b.ball(Vector3.ZERO, Vector3(0.5, 0.5, 0.3), GOLD, PALE, 12, 6)
		for i in 12:
			var a := TAU * float(i) / 12.0
			var out := Vector3(cos(a), sin(a), 0)
			b.leaf(out * 0.4, out * (1.0 if i % 2 == 0 else 0.72), Vector3(-out.y, out.x, 0) * 0.24, LOW, GOLD, 0.35))


## Lets a lance fly from [param from] so that its point stands in [param pos], and stay there.
static func _strike_lance(parent: Node3D, from: Vector3, pos: Vector3, long: float, keep: float) -> void:
	var way := (pos - from).normalized()
	BossProps.throw(parent, _lance(), from, pos - way * long * 0.36, 0.09, 0.0, {"size": long, "point": true, "keep": keep})


static func _facing(mob: Mob) -> float:
	return mob.visual.global_rotation.y


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	match cast.key:
		"sun_lances":
			# The sun in his palm draws out into a lance, held in the air over his crown.
			BossProps.follow(cast, _lance(), func() -> Vector3: return v.bone_at("hand_l") + v.global_basis.z * 0.9 + Vector3(0, 2.8, 0), {"size": 5.6, "rise": cast.windup * 0.7, "yaw": _facing(cast.mob) - 0.7, "tilt": -0.1})
		"radiant_wings":
			BossProps.follow(cast, _seal(), func() -> Vector3: return cast.mob.global_position, {"size": 2.4, "rise": cast.windup * 0.8, "spin": 0.25, "mat": BossProps.glow()})
		"sky_celestial_king:ult":
			BossProps.follow(cast, _rank(), func() -> Vector3: return v.bone_at("chest") + v.global_basis.z * -1.2, {"size": 4.2, "rise": cast.windup * 0.85, "yaw": _facing(cast.mob)})


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	if cast.key == "radiant_wings":
		VfxKit.shockwave(parent, cast.mob.global_position + Vector3(0, 0.1, 0), GOLD, 3.4)
		# The sun the sceptre will bring down comes up over his head.
		var top := (cast.mob.visual as ToonMonsterVisual).bone_at("chest") + Vector3(0, 5.0, 0)
		BossProps.pop(parent, _sun(), top, {"size": 1.5, "yaw": _facing(cast.mob), "delay": 0.45, "rise": 0.35, "hold": 0.26, "sink": 0.04})
	if cast.key != "sky_celestial_king:ult":
		for prop in cast.get_children():
			if prop is MeshInstance3D:
				prop.hide()
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	var v := mob.visual as ToonMonsterVisual
	var chest := v.bone_at("chest") if v != null else mob.global_position + Vector3(0, 3, 0)
	match key:
		"sun_lances":
			var hand := v.bone_at("hand_l") if v != null and i == 0 else pos - out.normalized() * 3.0 + Vector3(0, 8, 0)
			_strike_lance(parent, hand, pos, 5.0, 0.9)
			BossProps.pop(parent, _seal(), pos, {"size": r, "flat": true, "hold": 0.8, "mat": BossProps.glow(), "yaw": yaw})
			BossProps.pop(parent, _crown(), pos, {"size": r, "hold": 0.6, "delay": 0.05, "yaw": yaw})
		"radiant_wings":
			if i < 8:
				BossProps.pop(parent, _plume(1.0 if i % 2 == 1 else -1.0), pos, {"size": r, "yaw": yaw, "hold": 0.65, "rise": 0.14})
			else:
				BossProps.throw(parent, _sun(), chest + Vector3(0, 5.0, 0), pos + Vector3(0, 0.4, 0), 0.12, 0.0, {"size": 1.5, "yaw": yaw})
				BossProps.pop(parent, _seal(), pos, {"size": r, "flat": true, "hold": 0.7, "mat": BossProps.glow(), "yaw": yaw})
				BossProps.pop(parent, _crown(), pos, {"size": r, "hold": 0.5, "delay": 0.08, "yaw": yaw})
		"sky_celestial_king:ult":
			BossProps.pop(parent, _seal(), pos, {"size": r, "flat": true, "hold": 0.6, "mat": BossProps.glow(), "yaw": yaw})
			if i < 7:
				_strike_lance(parent, chest + Vector3(0, 1.5, 0), pos, 4.2, 0.8)
			else:
				# He lands himself.
				BossProps.pop(parent, _crown(), pos, {"size": r, "hold": 0.6, "yaw": yaw})
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), GOLD, r)
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _crown(), at * Vector3(1, 0, 1), {"size": 0.8, "hold": 0.12, "rise": 0.08, "sink": 0.25})


## Lances stand to attention round him.
func roar(mob: Mob, phase: int) -> void:
	var places: Array = []
	var n := 6 + 2 * phase
	for i in n:
		var a := _facing(mob) + TAU * (float(i) + 0.5) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -PI * 0.5) * Basis.from_scale(Vector3.ONE * (2.8 + 0.5 * float(phase))), Vector3(sin(a), 0, cos(a)) * (mob.body_radius() + 2.0) + Vector3(0, 1.3, 0)))
	BossProps.crowd(mob.get_parent(), _lance(), mob.global_position, places, 0.5, {"hold": 0.8, "rise": 0.12})
