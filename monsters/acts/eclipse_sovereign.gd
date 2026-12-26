extends BossActs
## น็อกซ์ออเรล, the king of the eclipse: a duellist. One sword, and never a wasted step. He
## salutes before he kills, draws from the hip, and lets the black sun behind his head do
## the shouting. Every cut leaves a black crescent with a gold edge that opens the ground.
##   eclipse_crown   the sword to the sky, the black sun on its point; driven into the ground,
##                   the crown of the eclipse rises round him
##   eclipse_cleave  down at the hip, hand on the sword; one draw that splits the ground as far
##                   as the hero, then a full turn with the blade held out
##   eclipse_sovereign:ult "เพลงดาบดับสุริยัน": his halo leaves him and climbs over the hero, three
##                   cuts cross on that spot, he turns his back, and the sun goes down

const NIGHT := Color("1c1030")
const DARK := Color("33205c")
const ROYAL := Color("7a3ab0")
const GOLD_LOW := Color("a0601e")
const GOLD := Color("ffc24a")
const TIP := Color("fff0b0")
## The way the three cuts of the last song cross, from the way he faces.
const CUTS := [0.6, -0.6, PI * 0.5]

const POSES := {
	# The salute: the blade upright before his face, the eyes nearly shut.
	"salute": {"arm_r": Vector3(-92, 44, 0), "arm_l": Vector3(18, 0, 16), "chest": Vector3(-4, 0, 0), "head": Vector3(12, 0, 0), "eyes": 0.35, "up": 0.005, "hand_r": Vector3(61, 35, 1)},
	# Swept out and down to his side: he is ready.
	"bare": {"arm_r": Vector3(-14, 0, -58), "arm_l": Vector3(20, 0, 26), "chest": Vector3(-10, -14, 0), "head": Vector3(-8, 10, 0), "sway_cape": Vector3(24, 0, 0), "leg_r": Vector3(-14, 0, -4), "leg_l": Vector3(12, 0, 4), "up": -0.008, "sway": 1.6, "hand_r": Vector3(122, 36, -49)},
	# The crown: the sword held to the sky in both hands, then driven into the ground.
	"sky": {"arm_r": Vector3(-172, 0, 8), "arm_l": Vector3(-166, 0, -14), "chest": Vector3(-16, 0, 0), "head": Vector3(-26, 0, 0), "sway_cape": Vector3(20, 0, 0), "s:sway_halo": Vector3(1.16, 1.16, 1.16), "leg_r": Vector3(-10, 0, -4), "leg_l": Vector3(12, 0, 4), "pitch": -5.0, "up": 0.03, "hand_r": Vector3(166, 36, -47)},
	"planted": {"arm_r": Vector3(-92, 14, 0), "arm_l": Vector3(-92, -16, 0), "chest": Vector3(22, 0, 0), "head": Vector3(-16, 0, 0), "leg_r": Vector3(-46, 0, -6), "leg_l": Vector3(44, 0, 6), "sway_cape": Vector3(38, 0, 0), "s:sway_halo": Vector3(1.3, 1.3, 1.3), "pitch": 8.0, "fwd": 0.06, "up": -0.06, "eyes": 1.2, "sway": 2.0, "hand_r": Vector3(203, 7, -47)},
	# The draw: sideways and low, the hand across to the hip; then the blade is already up.
	"iai_low": {"arm_r": Vector3(-44, 66, 16), "arm_l": Vector3(2, -14, 8), "chest": Vector3(26, 42, 0), "head": Vector3(-12, -44, 0), "yaw": 18.0, "leg_r": Vector3(-44, 0, -8), "leg_l": Vector3(42, 0, 8), "pitch": 11.0, "up": -0.07, "fwd": -0.05, "squash": 0.95, "eyes": 0.4, "sway_cape": Vector3(10, 0, 0), "sway": 0.3, "hand_r": Vector3(1, 1, 143)},
	"draw": {"arm_r": Vector3(-138, 0, -44), "arm_l": Vector3(44, 0, 34), "chest": Vector3(-10, -14, 0), "head": Vector3(0, 12, 0), "yaw": -4.0, "leg_r": Vector3(-52, 0, -4), "leg_l": Vector3(48, 0, 6), "pitch": 10.0, "up": -0.055, "fwd": 0.2, "sway_cape": Vector3(46, 0, 0), "eyes": 1.25, "sway": 2.4, "hand_r": Vector3(21, 2, 147)},
	# The turn: wound up with the blade behind him, once round, and still.
	"coil": {"arm_r": Vector3(26, 0, -46), "arm_l": Vector3(-66, 20, 10), "chest": Vector3(14, -54, 0), "head": Vector3(-6, 46, 0), "leg_r": Vector3(26, 0, -8), "leg_l": Vector3(-28, 0, 8), "pitch": 6.0, "up": -0.045, "fwd": 0.1, "sway_cape": Vector3(8, 0, 0), "hand_r": Vector3(43, 2, 102)},
	"spin": {"arm_r": Vector3(-26, 0, -84), "arm_l": Vector3(10, 0, 76), "chest": Vector3(4, 26, 0), "head": Vector3(0, -14, 0), "leg_r": Vector3(-22, 0, -8), "leg_l": Vector3(24, 0, 8), "turns": 1.0, "up": -0.01, "fwd": 0.1, "sway_cape": Vector3(58, 0, 0), "sway": 3.0, "hand_r": Vector3(48, 1, 118)},
	"spun": {"arm_r": Vector3(-26, 0, -84), "arm_l": Vector3(10, 0, 76), "chest": Vector3(4, 26, 0), "head": Vector3(0, -14, 0), "leg_r": Vector3(-22, 0, -8), "leg_l": Vector3(24, 0, 8), "up": -0.01, "fwd": 0.1, "sway_cape": Vector3(50, 0, 0), "sway": 3.0, "hand_r": Vector3(48, 1, 118)},
	# The last song: the halo leaves his back and climbs over the raised sword; three cuts; he turns away.
	"call": {"arm_r": Vector3(-160, 0, -22), "arm_l": Vector3(-158, 0, 26), "chest": Vector3(-18, 0, 0), "head": Vector3(-30, 0, 0), "p:sway_halo": Vector3(0, 0.66, 0.16), "s:sway_halo": Vector3(1.45, 1.45, 1.45), "sway_cape": Vector3(30, 0, 0), "pitch": -4.0, "up": 0.05, "eyes": 1.3, "sway": 2.4, "hand_r": Vector3(39, -1, 152)},
	"cut_a": {"arm_r": Vector3(-74, 50, 0), "arm_l": Vector3(40, 0, 30), "chest": Vector3(20, 44, 0), "head": Vector3(-8, -36, 0), "yaw": 16.0, "leg_r": Vector3(-50, 0, -4), "leg_l": Vector3(44, 0, 6), "pitch": 9.0, "up": -0.05, "fwd": 0.16, "side": 0.07, "s:sway_halo": Vector3(0.04, 0.04, 0.04), "sway_cape": Vector3(44, 0, 0), "sway": 2.4, "hand_r": Vector3(27, -1, 68)},
	"cut_a2": {"arm_r": Vector3(-96, 70, 0), "arm_l": Vector3(20, 0, 20), "chest": Vector3(8, 54, 0), "head": Vector3(-4, -46, 0), "yaw": 20.0, "leg_r": Vector3(-34, 0, -4), "leg_l": Vector3(30, 0, 6), "up": -0.03, "fwd": 0.13, "side": 0.07, "s:sway_halo": Vector3(0.04, 0.04, 0.04), "sway_cape": Vector3(24, 0, 0), "hand_r": Vector3(-0, 1, 109)},
	"cut_b": {"arm_r": Vector3(-70, -40, -30), "arm_l": Vector3(34, 0, 44), "chest": Vector3(16, -48, 0), "head": Vector3(-6, 40, 0), "yaw": -16.0, "leg_l": Vector3(-50, 0, 4), "leg_r": Vector3(44, 0, -6), "pitch": 9.0, "up": -0.05, "fwd": 0.18, "side": -0.07, "s:sway_halo": Vector3(0.04, 0.04, 0.04), "sway_cape": Vector3(44, 0, 0), "sway": 2.4, "hand_r": Vector3(-1, 5, 212)},
	"cut_b2": {"arm_r": Vector3(-168, 0, -10), "arm_l": Vector3(-120, 0, 10), "chest": Vector3(-22, -10, 0), "head": Vector3(-6, 8, 0), "leg_r": Vector3(-20, 0, -4), "leg_l": Vector3(18, 0, 6), "pitch": -6.0, "up": 0.04, "fwd": 0.12, "s:sway_halo": Vector3(0.04, 0.04, 0.04), "sway_cape": Vector3(14, 0, 0), "hand_r": Vector3(3, 0, 132)},
	"cut_c": {"arm_r": Vector3(-52, 10, 0), "arm_l": Vector3(-46, -14, 0), "chest": Vector3(32, 0, 0), "head": Vector3(-22, 0, 0), "leg_r": Vector3(-54, 0, -4), "leg_l": Vector3(46, 0, 6), "pitch": 12.0, "up": -0.06, "fwd": 0.22, "squash": 0.95, "s:sway_halo": Vector3(0.04, 0.04, 0.04), "sway_cape": Vector3(54, 0, 0), "sway": 2.4, "hand_r": Vector3(-22, -1, 129)},
	"away": {"yaw": 158.0, "arm_r": Vector3(-10, 0, -34), "arm_l": Vector3(14, 0, 12), "chest": Vector3(-6, 0, 0), "head": Vector3(14, -16, 0), "eyes": 0.2, "up": 0.0, "s:sway_halo": Vector3(0.04, 0.04, 0.04), "sway_cape": Vector3(10, 0, 0), "hand_r": Vector3(106, -23, 132)},
	# The plain blows: a cut from the shoulder, a lunge.
	"over_in": {"arm_r": Vector3(-158, 0, -16), "arm_l": Vector3(-64, 8, 6), "chest": Vector3(-14, -26, 0), "head": Vector3(0, 20, 0), "leg_r": Vector3(16, 0, -4), "leg_l": Vector3(-16, 0, 4), "pitch": -5.0, "up": 0.0, "sway_cape": Vector3(10, 0, 0), "hand_r": Vector3(-8, -21, 132)},
	"over": {"arm_r": Vector3(-62, 30, 0), "arm_l": Vector3(36, 0, 26), "chest": Vector3(24, 30, 0), "head": Vector3(-14, -24, 0), "leg_r": Vector3(-42, 0, -4), "leg_l": Vector3(36, 0, 6), "pitch": 10.0, "up": -0.035, "fwd": 0.16, "sway_cape": Vector3(42, 0, 0), "sway": 2.0, "hand_r": Vector3(-15, -20, 112)},
	"thrust": {"arm_r": Vector3(-90, 18, 0), "arm_l": Vector3(52, 0, 30), "chest": Vector3(14, 44, 0), "head": Vector3(-8, -38, 0), "yaw": 6.0, "leg_r": Vector3(-56, 0, -4), "leg_l": Vector3(50, 0, 6), "pitch": 10.0, "up": -0.055, "fwd": 0.26, "sway_cape": Vector3(48, 0, 0), "eyes": 1.2, "sway": 2.0, "hand_r": Vector3(-15, -20, 78)},
	# The roar he does not need: arms open, the corona flares.
	"reign": {"arm_r": Vector3(-148, 0, -30), "arm_l": Vector3(-28, 0, 82), "chest": Vector3(-24, 8, 0), "head": Vector3(-20, -6, 0), "s:sway_halo": Vector3(1.55, 1.55, 1.55), "p:sway_halo": Vector3(0, 0.05, 0), "sway_cape": Vector3(48, 0, 0), "leg_r": Vector3(-16, 0, -6), "leg_l": Vector3(16, 0, 6), "up": 0.02, "eyes": 1.35, "sway": 3.0, "hand_r": Vector3(32, -19, 138)},
	# At rest: the eclipse in his palm, tossed and caught; the blade flicked clean and looked along.
	"orb": {"arm_l": Vector3(-98, 6, 0), "arm_r": Vector3(4, 0, -16), "chest": Vector3(0, 14, 0), "head": Vector3(10, 16, -6), "eyes": 0.6, "hand_r": Vector3(4, -18, 126)},
	"orb_up": {"arm_l": Vector3(-124, 10, 0), "hand_l": Vector3(-26, 0, 0), "arm_r": Vector3(4, 0, -16), "chest": Vector3(-6, 16, 0), "head": Vector3(-14, 18, -6), "eyes": 1.1, "hand_r": Vector3(10, -18, 124)},
	"flick_in": {"arm_r": Vector3(-86, 40, 0), "arm_l": Vector3(16, 0, 12), "chest": Vector3(0, 22, 0), "head": Vector3(0, -10, 0), "eyes": 0.5, "hand_r": Vector3(-31, 5, 126)},
	"flick": {"arm_r": Vector3(-20, 0, -62), "arm_l": Vector3(16, 0, 14), "chest": Vector3(0, -18, 0), "head": Vector3(4, 12, 0), "eyes": 0.4, "sway_cape": Vector3(14, 0, 0), "hand_r": Vector3(10, 6, 159)},
	"edge": {"arm_r": Vector3(-104, 34, 0), "arm_l": Vector3(-60, -10, 0), "chest": Vector3(-2, 4, 0), "head": Vector3(6, 22, 8), "eyes": 0.5, "hand_r": Vector3(10, 10, 32)},
	# The fall: struck, down on one knee on his sword, and the corona goes out.
	"struck": {"arm_r": Vector3(-60, 0, -86), "arm_l": Vector3(-40, 0, 80), "chest": Vector3(-32, -10, 0), "head": Vector3(-34, 0, 0), "pitch": -14.0, "fwd": -0.06, "s:sway_halo": Vector3(1.4, 1.4, 1.4), "eyes": 1.35, "sway": 3.0, "shake": 0.6, "hand_r": Vector3(9, 71, 91)},
	"knee": {"arm_r": Vector3(-104, 14, 0), "arm_l": Vector3(-58, -22, 0), "chest": Vector3(20, 0, 0), "head": Vector3(-6, 0, 0), "leg_r": Vector3(-72, 0, -8), "leg_l": Vector3(62, 0, 6), "pitch": 8.0, "up": -0.12, "fwd": 0.04, "s:sway_halo": Vector3(0.6, 0.6, 0.6), "eyes": 0.7, "hand_r": Vector3(93, -28, 103)},
	"fallen": {"arm_r": Vector3(-108, 14, 0), "arm_l": Vector3(-30, -14, 0), "chest": Vector3(27, 0, 0), "head": Vector3(36, 0, 0), "leg_r": Vector3(-74, 0, -8), "leg_l": Vector3(64, 0, 6), "pitch": 9.0, "up": -0.125, "fwd": 0.05, "s:sway_halo": Vector3(0.04, 0.04, 0.04), "sway_cape": Vector3(-8, 0, 0), "eyes": 0.08, "sway": 0.2, "hand_r": Vector3(92, -71, 58)},
}

const ACTS := {
	"eclipse_crown": {"windup": [["salute", 0.3], ["sky", 0.7, BACK]], "release": [["planted", 0.09, IN], ["planted", 0.6], ["bare", 0.3], ["rest", 0.4]]},
	"eclipse_cleave": {"windup": [["iai_low", 0.5, OUT], ["iai_low", 0.5]], "release": [["draw", 0.08, OUT], ["draw", 0.3], ["coil", 0.42], ["spin", 0.3, IN], ["spun", 0.001], ["spun", 0.34], ["bare", 0.25], ["rest", 0.4]]},
	"eclipse_sovereign:ult": {"windup": [["salute", 0.2], ["call", 0.8]], "release": [
		["cut_a", 0.08, OUT], ["cut_a", 0.27], ["cut_a2", 0.17], ["cut_b", 0.08, IN], ["cut_b", 0.25], ["cut_b2", 0.17], ["cut_c", 0.08, IN], ["cut_c", 0.2],
		["away", 0.4], ["away", 0.55], ["rest", 0.6]]},
	"attack": [
		{"windup": [["over_in", 1.0]], "release": [["over", 0.08, IN], ["over", 0.18], ["rest", 0.38]]},
		{"windup": [["coil", 1.0]], "release": [["thrust", 0.07, OUT], ["thrust", 0.2], ["rest", 0.38]]},
	],
	"roar": {"play": [["salute", 0.3], ["salute", 0.25], ["bare", 0.14, OUT], ["reign", 0.2, BACK], ["reign", 0.55], ["rest", 0.4]]},
	"fidget": [
		{"play": [["orb", 0.5], ["orb_up", 0.35], ["orb", 0.3], ["orb_up", 0.35], ["rest", 0.5]]},
		{"play": [["flick_in", 0.35], ["flick", 0.08, OUT], ["flick", 0.35], ["edge", 0.4], ["edge", 0.5], ["rest", 0.45]]},
	],
	"die": {"play": [["struck", 0.14, OUT], ["struck", 0.12], ["knee", 0.34, IN], ["knee", 0.18], ["fallen", 0.42], ["fallen", 0.1]]},
	"rear": {"windup": [["coil", 1.0]], "release": [["thrust", 0.08, OUT], ["thrust", 0.3], ["rest", 0.4]]},
	"crouch": {"windup": [["iai_low", 0.6, OUT], ["iai_low", 0.4]], "release": [["draw", 0.08, OUT], ["draw", 0.35], ["rest", 0.45]]},
	"raise": {"windup": [["sky", 1.0, BACK]], "release": [["planted", 0.09, IN], ["planted", 0.4], ["rest", 0.4]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"eclipse_sovereign:ult": {"th": "เพลงดาบดับสุริยัน", "style": "eclipse", "slow": 0.0}}


## Three cuts through the hero's place, one after the other, crossing like a star; then the
## black sun comes down on the middle. The wedges between the cuts are safe.
func plan(_key: String, _o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for cut in 3:
		var way := f.rotated(Vector3.UP, float(CUTS[cut]))
		for k in 3:
			out.append(BossAttack._shot(h + way * (3.3 * float(k - 1)), 1.55, 1.4 + 0.52 * float(cut), 1.25, 0))
	out.append(BossAttack._shot(h, 2.9, 3.35, 1.55, 1))
	return out


## He does not hurry: the chest up, the sword trailing low behind him, the cape doing the rest.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	if walk <= 0.0:
		return
	var k := walk * (0.8 + 0.4 * run)
	out["chest"] = Vector3(-0.05 - 0.06 * run, -0.16, 0) * k
	out["head"] = Vector3(0.02, 0.16, 0) * k
	out["arm_r"] = Vector3(0.5 + sin(beat) * 0.1, 0, -0.42) * k
	out["hand_r"] = Vector3(0.9, 0, 0.0) * k
	out["arm_l"] = Vector3(-0.55 - sin(beat) * 0.1, -0.1, 0.12) * k
	out["sway_cape"] = Vector3(0.22 + 0.12 * run + sin(beat * 2.0) * 0.05, 0, 0) * k
	out["pitch"] = 0.07 * run


# ---------------------------------------------------------------------------
# What his blows are made of
# ---------------------------------------------------------------------------

## The cut itself: a black crescent, gold along its outer edge, its middle at +Z.
static func _crescent() -> ArrayMesh:
	return BossProps.mesh("eclipse_sovereign_crescent", func(b: BossProps.Build) -> void:
		for i in 16:
			var row := []
			for e in 2:
				var u := float(i + e) / 8.0 - 1.0
				row.append([Vector3(sin(u * 1.35), 0, cos(u * 1.35)), pow(1.0 - absf(u), 0.6)])
			for k: Array in [[-0.62, -0.42, Color(ROYAL, 0.0), Color(ROYAL, 0.75)], [-0.42, -0.1, Color(NIGHT, 0.95), NIGHT], [-0.1, 0.05, GOLD, TIP]]:
				var at := func(e: int, side: int) -> Vector3: return row[e][0] * (1.0 + float(k[side]) * float(row[e][1]))
				b._quad(at.call(0, 0), at.call(1, 0), at.call(1, 1), at.call(0, 1), k[2], k[3]))


## What a cut leaves: the ground open along Z, black inside, gold at the lips, slabs prised up.
static func _scar() -> ArrayMesh:
	return BossProps.mesh("eclipse_sovereign_scar", func(b: BossProps.Build) -> void:
		var bend := [0.0, 0.1, -0.08, 0.07, -0.1, 0.06, 0.0]
		for layer: Array in [[0.24, 0.05, GOLD, TIP], [0.15, 0.065, NIGHT, DARK]]:
			for i in 6:
				var z0 := float(i) / 3.0 - 1.0
				var z1 := float(i + 1) / 3.0 - 1.0
				var w0 := float(layer[0]) * sin(PI * float(i) / 6.0)
				var w1 := float(layer[0]) * sin(PI * float(i + 1) / 6.0)
				b._quad(Vector3(bend[i] - w0, layer[1], z0), Vector3(bend[i] + w0, layer[1], z0), Vector3(bend[i + 1] + w1, layer[1], z1), Vector3(bend[i + 1] - w1, layer[1], z1), layer[2], layer[3])
		for k: Array in [[0.24, -0.45, 0.4], [-0.26, -0.1, 0.52], [0.27, 0.3, 0.46], [-0.2, 0.6, 0.32]]:
			b.shard(Vector3(k[0], 0, k[1]), 0.12, k[2], NIGHT, GOLD, Vector3(float(k[0]) * 0.9, 0, 0), 4))


## One point of the crown: a tall spire between two horns on a black band, a black sun on it.
static func _spire() -> ArrayMesh:
	return BossProps.mesh("eclipse_sovereign_spire", func(b: BossProps.Build) -> void:
		b.shard(Vector3.ZERO, 0.26, 1.5, NIGHT, ROYAL, Vector3(0, 0, 0.12), 6, 0.7)
		b.limb([Vector3(0, 1.0, 0.08), Vector3(0, 1.6, 0.14), Vector3(0, 2.9, 0.34)], 0.2, 0.0, GOLD_LOW, TIP, 6)
		for k: float in [-1.0, 1.0]:
			b.limb([Vector3(k * 0.26, 0, 0), Vector3(k * 0.6, 0.62, 0.06), Vector3(k * 0.64, 1.2, 0.14), Vector3(k * 0.46, 1.8, 0.26)], 0.15, 0.0, NIGHT, GOLD, 5)
			b.limb([Vector3(k * 0.62, 0, -0.04), Vector3(k * 0.96, 0.4, 0.02), Vector3(k * 1.02, 0.95, 0.1)], 0.12, 0.0, NIGHT, GOLD, 5)
		# The black sun at its heart, the same from both sides.
		b.at = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.05, 0.1))
		b.lathe([Vector2(0.0, -0.36), Vector2(0.2, -0.3), Vector2(0.2, 0.3), Vector2(0.0, 0.36)], [DARK, NIGHT, NIGHT, DARK], 10)
		b.lathe([Vector2(0.2, -0.3), Vector2(0.33, -0.24), Vector2(0.33, 0.24), Vector2(0.2, 0.3)], [TIP, GOLD, GOLD_LOW, TIP], 10))


## The band that joins them, a metre round.
static func _band() -> ArrayMesh:
	return BossProps.mesh("eclipse_sovereign_band", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(1.03, 0.0), Vector2(1.02, 0.3), Vector2(1.035, 0.34), Vector2(1.03, 0.5), Vector2(0.985, 0.5), Vector2(0.97, 0.0)], [NIGHT, DARK, GOLD, TIP, GOLD, NIGHT], 32))


## The black sun: a dark ball, its corona and its rays standing in one plane, facing +Z.
static func _sun() -> ArrayMesh:
	return BossProps.mesh("eclipse_sovereign_sun", func(b: BossProps.Build) -> void:
		var up := Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)
		b.at = up
		b.disc(0.9, 1.75, Color(GOLD, 0.7), Color("ff8ccc", 0.0), 28, 0.0)
		b.at = Transform3D.IDENTITY
		for i in 16:
			var a := TAU * float(i) / 16.0
			var out := Vector3(cos(a), sin(a), 0)
			b.leaf(out * 0.92, out * (1.95 if i % 2 == 0 else 1.45), Vector3(-out.y, out.x, 0) * 0.26, GOLD, TIP, 0.25)
		b.ball(Vector3.ZERO, Vector3.ONE * 0.94, NIGHT, Color("4a2c78"), 16, 8)
		b.at = up
		b.disc(0.93, 1.1, TIP, GOLD, 28, 0.02))


static func _flat(v: Vector3) -> Vector3:
	return v * Vector3(1, 0, 1)


## Spires in a circle, leaning out of it.
static func _ring(n: int, far: float, size: float, lean: float) -> Array:
	var places: Array = []
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D((Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, lean)).scaled(Vector3.ONE * size), Vector3(sin(a), 0, cos(a)) * far))
	return places


## The point of the sword, in the world.
static func _point(v: ToonMonsterVisual, along := 1.72) -> Vector3:
	return v.bone_at("hand_r", (Vector3(0, -0.07, 0.1) + Vector3(-0.614, 0.614, 0.495) * along) / 3.152)


## A crescent on its way: from [param from] over [param run] metres along [param yaw].
static func _cut(parent: Node3D, from: Vector3, yaw: float, run: float, secs: float, size: float, lean: float, tilt := 0.0) -> void:
	if VfxBudget.can_decorate():
		var way := Vector3(sin(yaw), 0, cos(yaw))
		BossProps.throw(parent, _crescent(), from, from + way * run, secs, 0.0, {"size": size, "yaw": yaw, "lean": lean, "tilt": tilt, "mat": BossProps.glow(), "keep": 0.08})


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	match cast.key:
		"eclipse_crown":
			# The black sun gathers on the point of the sword.
			BossProps.follow(cast, _sun(), func() -> Vector3: return _point(v, 1.95), {"size": v.height * 0.1, "rise": cast.windup * 0.9, "yaw": v.rotation.y, "mat": BossProps.glow()})
		"eclipse_cleave":
			# The light goes into the sword at his hip: a gold edge, thinner and thinner.
			var eye := BossProps.follow(cast, _crescent(), func() -> Vector3: return _point(v, 0.7), {"size": v.height * 0.34, "rise": cast.windup * 0.25, "lean": PI * 0.5, "yaw": v.rotation.y + PI, "mat": BossProps.glow()})
			eye.create_tween().tween_property(eye, "scale", Vector3(v.height * 0.05, 1.0, v.height * 0.2), cast.windup * 0.6).set_delay(cast.windup * 0.36).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var v := cast.mob.visual as ToonMonsterVisual
	var at := _flat(cast.mob.global_position)
	var yaw := v.rotation.y
	match cast.key:
		"eclipse_crown":
			# The band runs just inside the circles, so that whoever stands in one is seen before it.
			var far := 5.4 if cast.shots.is_empty() else _flat(cast.shots[0].pos - at).length() - float(cast.shots[0].r) * 0.6
			BossProps.pop(parent, _band(), at, {"size": Vector3(far, 1.2, far), "yaw": yaw, "rise": 0.16, "hold": 0.34, "sink": 0.35})
			BossProps.pop(parent, _scar(), at + Vector3(sin(yaw), 0, cos(yaw)) * v.height * 0.3, {"size": Vector3(1.6, 1.4, 1.6), "yaw": yaw, "flat": true, "hold": 0.9, "mat": BossProps.glow()})
			VfxKit.shockwave(parent, at + Vector3(0, 0.1, 0), GOLD, 5.0)
		"eclipse_cleave":
			_cut(parent, at + Vector3(0, v.height * 0.36, 0), yaw, 2.4, 0.2, v.height * 0.5, PI * 0.5 - 0.35)
		_:
			# The halo has left him: it climbs over the place he chose, and waits.
			if cast.shots.is_empty():
				return true
			var last: Dictionary = cast.shots.back()
			var over: Vector3 = last.pos + Vector3(0, 6.2, 0)
			var wait := maxf(float(last.at) - float(cast.shots[0].at), 0.6)
			var sun := BossProps.put(parent, _sun(), v.bone_at("sway_halo"), {"size": v.height * 0.2, "yaw": yaw, "mat": BossProps.glow()})
			VfxBudget.track_decoration(sun)
			var t := sun.create_tween()
			t.tween_property(sun, "global_position", over, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(sun, "scale", Vector3.ONE * 1.35, 0.6)
			t.tween_interval(maxf(wait - 0.85, 0.05))
			t.tween_property(sun, "global_position", last.pos + Vector3(0, 0.6, 0), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_property(sun, "scale", Vector3.ONE * 0.05, 0.16)
			t.tween_callback(sun.queue_free)
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := _flat(pos - mob.global_position)
	var yaw := atan2(out.x, out.z)
	match key:
		"eclipse_crown":
			BossProps.pop(parent, _spire(), pos - out.normalized() * r * 0.6, {"size": Vector3(r * 0.62, r * (0.64 if i % 2 == 0 else 0.5), r * 0.62), "yaw": yaw, "rise": 0.12, "hold": 0.38, "sink": 0.35, "must": true})
		"eclipse_cleave":
			if i < 5:
				BossProps.pop(parent, _scar(), pos, {"size": Vector3(r * 0.95, r * 0.8, r * 0.95), "yaw": yaw, "flat": true, "rise": 0.08, "hold": 1.1, "sink": 0.35, "mat": BossProps.glow(), "must": true})
				_cut(parent, pos + Vector3(0, 0.2, 0) - out.normalized() * 1.4, yaw, 1.6, 0.16, r * 1.45, PI * 0.5)
			else:
				if i == 5:
					# The turn: the blade's whole circle, once.
					var ring := BossProps.pop(parent, _crescent(), _flat(mob.global_position) + Vector3(0, 1.3, 0), {"size": 5.4, "yaw": yaw - 2.2, "flat": true, "rise": 0.1, "hold": 0.12, "sink": 0.2, "mat": BossProps.glow()})
					if ring != null:
						ring.create_tween().tween_property(ring, "rotation:y", yaw + TAU, 0.42).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
				BossProps.pop(parent, _spire(), pos, {"size": Vector3(r * 0.7, r * 0.42, r * 0.7), "yaw": yaw, "tilt": 0.35, "rise": 0.12, "hold": 0.45, "must": true})
		"eclipse_sovereign:ult":
			if i >= 9:
				# The sun is down: a crown of rays bursts out from under it, lying outwards.
				BossProps.crowd(parent, _spire(), pos, _ring(9, r * 0.42, 0.72, 0.62), 0.0, {"yaw": yaw, "rise": 0.12, "hold": 0.6, "sink": 0.35, "must": true})
				VfxKit.pillar(parent, pos, ROYAL, 9.0, r * 0.7, 0.5, GOLD)
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), GOLD, r * 1.1)
				return true
			var way := mob.visual.rotation.y + float(CUTS[i / 3])
			BossProps.pop(parent, _scar(), pos, {"size": Vector3(r, r * 0.9, r * 1.12), "yaw": way, "flat": true, "rise": 0.07, "hold": 1.0, "sink": 0.3, "mat": BossProps.glow(), "must": true})
			if i % 3 == 1:
				# The cut that opened it crosses the whole star.
				var along := Vector3(sin(way), 0, cos(way))
				_cut(parent, pos + Vector3(0, 0.4, 0) - along * 4.2, way, 8.4, 0.2, 2.3, PI * 0.5)
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	var out := _flat(at - mob.global_position)
	var yaw := atan2(out.x, out.z)
	_cut(mob.get_parent(), at + Vector3(0, 1.0, 0) - out.normalized() * 1.6, yaw, 1.6, 0.16, 1.7, PI * 0.5 - 0.5)


## The blade goes up and the corona flares: a black sun lies open on the ground round him.
func roar(mob: Mob, phase: int) -> void:
	var parent := mob.get_parent() as Node3D
	var at := _flat(mob.global_position)
	BossProps.crowd(parent, _spire(), at, _ring(7 + 2 * phase, mob.body_radius() + 1.7 + 0.4 * float(phase), 0.55 + 0.16 * float(phase), 0.0), 0.35, {"yaw": mob.visual.rotation.y, "hold": 0.8, "rise": 0.14})
	VfxKit.shockwave(parent, at + Vector3(0, 0.1, 0), GOLD, 4.0 + 1.5 * float(phase))
