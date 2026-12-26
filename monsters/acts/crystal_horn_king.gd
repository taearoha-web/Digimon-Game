extends BossActs
## ไครโอฮอร์น ราชันผลึกคราม, the horned king of the crystal valley: seven metres of bull
## with a lion's mane. It has no jaws to bite with and needs none: it scrapes the ground, puts
## its weight behind its horn, and what comes up is deep blue, cut in broad faces, edged in gold.
##   crystal_fault  scrapes twice, sits back, drives a horn of crystal into the earth: the
##                  ground splits ahead of it and walls of crystal lean out of the crack
##   frost_crown    rears under a spinning crown and stamps it into the ground round itself,
##                  then bucks: the hind kick throws up the outer points
##   crystal_horn_king:ult "โขลงผลึกครามถล่มหุบเขา": it calls the herd; bulls of crystal
##                  break out of the ground and stampede past it, one lane after another

const NAVY := Color("16307e")
const BLUE := Color("2478cc")
const ICE := Color("5cccf0")
const PALE := Color("d8faff")
const GOLD := Color("ffd05a")
const GOLD_LOW := Color("a8742a")
const GEM := Color("e04a9c")
## The herd: lanes (radians off its nose) and when each one breaks loose, the blows of a
## lane, the metres and the seconds from one to the next.
const LANES := [0.0, 0.6, -0.6]
const LOOSE := [1.4, 1.85, 2.3]
const BLOWS := 4
const STRIDE := 3.2
const PACE := 0.22

const POSES := {
	# The hoof scrapes, the brow low: it is taking aim.
	"scrape_out": {"leg_f_r": Vector3(-40, 0, 0), "head": Vector3(24, 0, 0), "pitch": 2.0, "fwd": -0.02, "tail": Vector3(20, 0, 0)},
	"scrape_in": {"leg_f_r": Vector3(40, 0, 0), "head": Vector3(36, 0, 0), "pitch": 6.0, "up": 0.02, "fwd": -0.045, "roll": -3.0, "tail": Vector3(34, 0, 0), "shake": 0.3},
	"sit_back": {"pitch": -17.0, "up": 0.055, "fwd": -0.1, "head": Vector3(-22, 0, 0), "legs_f": Vector3(-20, 0, 0), "legs_b": Vector3(4, 0, 0), "tails": Vector3(14, 0, 0), "spin": 3.0, "eyes": 1.2},
	"drive": {"pitch": 24.0, "up": -0.005, "fwd": 0.1, "head": Vector3(52, 0, 0), "legs_f": Vector3(-54, 0, 10), "s:leg_f_l": Vector3(1, 0.74, 1), "s:leg_f_r": Vector3(1, 0.74, 1), "legs_b": Vector3(10, 0, 0), "tails": Vector3(24, 0, 0), "eyes": 1.2},
	"drive_on": {"pitch": 25.0, "up": -0.005, "fwd": 0.14, "head": Vector3(51, 0, 7), "legs_f": Vector3(-52, 0, 10), "s:leg_f_l": Vector3(1, 0.74, 1), "s:leg_f_r": Vector3(1, 0.74, 1), "legs_b": Vector3(14, 0, 0), "tails": Vector3(24, 10, 0), "shake": 0.7, "eyes": 1.2},
	# Up on its haunches, down on its hooves, then the hind kick.
	"rear_up": {"pitch": -36.0, "up": 0.13, "fwd": -0.03, "head": Vector3(26, 0, 0), "leg_f_l": Vector3(-44, 0, 0), "leg_f_r": Vector3(-70, 0, 0), "legs_b": Vector3(18, 0, 0), "tails": Vector3(18, 0, 0), "spin": 5.0},
	"pound": {"pitch": 10.0, "up": 0.02, "fwd": 0.03, "head": Vector3(22, 0, 0), "legs_f": Vector3(-10, 0, 10), "squash": 0.88, "tails": Vector3(34, 0, 0), "spin": 0.2},
	"bunch": {"pitch": 12.0, "up": 0.03, "head": Vector3(36, 0, 0), "legs_f": Vector3(-20, 0, 8), "legs_b": Vector3(-44, 0, 0), "squash": 0.92, "tails": Vector3(-6, 0, 0)},
	"buck": {"pitch": 33.0, "up": 0.112, "fwd": 0.02, "head": Vector3(20, 0, 0), "legs_f": Vector3(-34, 0, 8), "leg_b_l": Vector3(72, 0, 8), "leg_b_r": Vector3(58, 0, -8), "tails": Vector3(40, 0, 0), "spin": 6.0},
	# Calling the herd: stamps, bellows, digs in, flings it on to either side.
	"stomp_l": {"leg_f_l": Vector3(-52, 0, 0), "pitch": -4.0, "roll": -5.0, "head": Vector3(10, 10, 6), "up": 0.02, "tail": Vector3(20, 12, 0)},
	"stomp_r": {"leg_f_r": Vector3(-52, 0, 0), "pitch": -4.0, "roll": 5.0, "head": Vector3(10, -10, -6), "up": 0.02, "tail": Vector3(20, -12, 0)},
	"bellow": {"pitch": -13.0, "up": 0.03, "fwd": -0.03, "head": Vector3(-34, 0, 0), "p:head": Vector3(0, 0.02, 0.03), "legs_f": Vector3(-8, 0, 12), "legs_b": Vector3(6, 0, 0), "tails": Vector3(26, 0, 0), "squash": 1.05, "shake": 1.0, "spin": 5.0, "eyes": 0.5},
	"fling_l": {"yaw": 30.0, "pitch": -5.0, "roll": 7.0, "up": 0.02, "fwd": 0.06, "head": Vector3(-12, 26, -22), "leg_f_l": Vector3(-34, 0, 0), "leg_b_r": Vector3(20, 0, 0), "tail": Vector3(24, -20, 0)},
	"fling_r": {"yaw": -30.0, "pitch": -5.0, "roll": -7.0, "up": 0.02, "fwd": 0.06, "head": Vector3(-12, -26, 22), "leg_f_r": Vector3(-34, 0, 0), "leg_b_l": Vector3(20, 0, 0), "tail": Vector3(24, 20, 0)},
	# The plain blows: the ram, and a sweep of the great horns.
	"ram_in": {"pitch": -9.0, "up": 0.02, "fwd": -0.08, "head": Vector3(-20, 0, 0), "legs_f": Vector3(-26, 0, 0), "legs_b": Vector3(-14, 0, 0), "tails": Vector3(12, 0, 0)},
	"ram": {"pitch": 10.0, "up": 0.02, "fwd": 0.15, "head": Vector3(48, 0, 0), "legs_f": Vector3(18, 0, 0), "legs_b": Vector3(26, 0, 0), "tails": Vector3(30, 0, 0)},
	"sweep_in": {"yaw": 30.0, "up": 0.018, "pitch": 6.0, "fwd": -0.03, "head": Vector3(38, 18, 14), "leg_f_l": Vector3(16, 0, 0), "leg_f_r": Vector3(-20, 0, 0), "tail": Vector3(20, 20, 0)},
	"sweep": {"yaw": -34.0, "pitch": 2.0, "roll": -6.0, "fwd": 0.09, "head": Vector3(12, -24, -30), "leg_f_l": Vector3(-28, 0, 0), "leg_b_r": Vector3(16, 0, 0), "tail": Vector3(20, -24, 0)},
	# At rest: it snuffs along the ground; it shakes out its mane.
	"snuff_l": {"head": Vector3(48, 16, 0), "pitch": 6.0, "up": 0.016, "leg_f_l": Vector3(-14, 0, 0), "tail": Vector3(14, 14, 0), "eyes": 0.6},
	"snuff_r": {"head": Vector3(48, -16, 0), "pitch": 6.0, "up": 0.016, "leg_f_l": Vector3(-14, 0, 0), "tail": Vector3(14, -14, 0), "eyes": 0.6},
	"mane_l": {"head": Vector3(14, 14, 20), "roll": 3.0, "sway": 5.0, "eyes": 0.2, "tail": Vector3(18, 22, 0)},
	"mane_r": {"head": Vector3(14, -14, -20), "roll": -3.0, "sway": 5.0, "eyes": 0.2, "tail": Vector3(18, -22, 0)},
	# The fall: it staggers, its knees go, it keels over on its own horn.
	"stagger": {"pitch": -10.0, "up": 0.045, "roll": -9.0, "head": Vector3(-26, 0, 14), "leg_f_l": Vector3(-24, 0, 14), "leg_b_r": Vector3(14, 0, 0), "spin": 0.3, "eyes": 1.3},
	"knees": {"pitch": 19.0, "up": -0.035, "roll": 4.0, "head": Vector3(26, 0, 0), "legs_f": Vector3(62, 0, 8), "legs_b": Vector3(-14, 0, 0), "s:spin_0": Vector3(1, 0.4, 1), "s:spin_1": Vector3(1, 0.4, 1), "spin": 0.0, "eyes": 0.6},
	"keeled": {"pitch": 4.0, "roll": 64.0, "up": 0.065, "side": 0.12, "head": Vector3(14, 0, 8), "legs_f": Vector3(34, 0, 0), "legs_b": Vector3(-30, 0, 0), "s:spin_0": Vector3.ONE * 0.02, "s:spin_1": Vector3.ONE * 0.02, "spin": 0.0, "sway": 0.0, "eyes": 0.08},
}

const ACTS := {
	"crystal_fault": {"windup": [["scrape_out", 0.16], ["scrape_in", 0.16, OUT], ["scrape_out", 0.15], ["scrape_in", 0.16, OUT], ["sit_back", 0.37, BACK]], "release": [["drive", 0.08, IN], ["drive_on", 0.5], ["sweep", 0.2, OUT], ["rest", 0.5]]},
	# The buck comes on the second ring, 0.8 s after the first.
	"frost_crown": {"windup": [["bunch", 0.3], ["rear_up", 0.7, BACK]], "release": [["pound", 0.08, IN], ["pound", 0.22], ["bunch", 0.36], ["buck", 0.14, OUT], ["buck", 0.24], ["pound", 0.16, IN], ["rest", 0.45]]},
	"crystal_horn_king:ult": {"windup": [["stomp_l", 0.2], ["stomp_r", 0.2], ["bellow", 0.4, BACK], ["bellow", 0.2]], "release": [["drive", 0.08, IN], ["drive_on", 0.2], ["fling_l", 0.17, OUT], ["fling_l", 0.2], ["fling_r", 0.24, OUT], ["fling_r", 0.3], ["bellow", 0.2, BACK], ["bellow", 0.3], ["rest", 0.45]]},
	"attack": [{"windup": [["ram_in", 1.0]], "release": [["ram", 0.08, IN], ["ram", 0.18], ["rest", 0.4]]},
		{"windup": [["sweep_in", 1.0]], "release": [["sweep", 0.1, OUT], ["sweep", 0.18], ["rest", 0.4]]}],
	"roar": {"play": [["stomp_l", 0.18], ["stomp_r", 0.18], ["stomp_l", 0.18], ["pound", 0.1, IN], ["bellow", 0.2, BACK], ["bellow", 0.6], ["rest", 0.35]]},
	"fidget": [{"play": [["snuff_l", 0.5], ["snuff_r", 0.5], ["scrape_out", 0.3], ["scrape_in", 0.2, OUT], ["scrape_out", 0.22], ["scrape_in", 0.2, OUT], ["rest", 0.4]]},
		{"play": [["mane_l", 0.2], ["mane_r", 0.12], ["mane_l", 0.12], ["mane_r", 0.12], ["mane_l", 0.12], ["mane_r", 0.12], ["rest", 0.4]]}],
	"die": {"play": [["stagger", 0.22, OUT], ["knees", 0.3, IN], ["knees", 0.1], ["keeled", 0.34, IN], ["keeled", 0.32]]},
	"rear": {"windup": [["scrape_in", 0.4], ["sit_back", 0.6, BACK]], "release": [["drive", 0.09, IN], ["drive_on", 0.35], ["rest", 0.45]]},
	"crouch": {"windup": [["bunch", 0.35], ["rear_up", 0.65, BACK]], "release": [["pound", 0.08, IN], ["pound", 0.35], ["rest", 0.45]]},
	"raise": {"windup": [["stomp_l", 0.3], ["stomp_r", 0.3], ["bellow", 0.4, BACK]], "release": [["pound", 0.1, IN], ["pound", 0.3], ["rest", 0.4]]},
}


func poses() -> Dictionary:
	return POSES


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	return {"crystal_horn_king:ult": {"th": "โขลงผลึกครามถล่มหุบเขา", "style": "ice", "slow": 0.0, "color": ICE}}


## Three lanes fanned out from its brow: straight on, then to its left, then to its right.
func plan(_key: String, o: Vector3, f: Vector3, _h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for lane in LANES.size():
		var way := f.rotated(Vector3.UP, LANES[lane])
		for i in BLOWS:
			out.append(BossAttack._shot(o + way * (3.8 + STRIDE * float(i)), 1.75, LOOSE[lane] + PACE * float(i), 1.35, lane))
	return out


## The swagger of a thing that never had to step aside: the brow low, swinging, the
## shoulders rolling over each foot.
func live(_v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	out["tail"] = Vector3(0.12, sin(beat * 0.9) * 0.3, 0)
	if walk <= 0.0:
		return
	var s := sin(beat)
	out["head"] = Vector3(0.3 + 0.18 * run, s * 0.16, s * 0.08) * walk
	out["roll"] = s * 0.055 * walk
	out["yaw"] = -s * 0.05 * walk
	out["pitch"] = (0.03 + 0.05 * run) * walk
	var step := 0.022 * walk * (1.0 + 0.6 * run)
	out["p:leg_f_l"] = Vector3(0, maxf(-cos(beat), 0.0) * step, 0)
	out["p:leg_f_r"] = Vector3(0, maxf(cos(beat), 0.0) * step, 0)


## One broad slab: [param wide] metres across the lean, its foot at [param at].
static func _slab(b: BossProps.Build, at: Vector3, tall: float, wide: float, lean: Vector3, tip: Color, foot := NAVY) -> void:
	b.at = Transform3D(Basis(Vector3.UP, atan2(lean.x, lean.z)) * Basis.from_scale(Vector3(wide, 1.0, wide * 0.5)), at)
	b.shard(Vector3(0, -0.12, 0), 0.5, tall + 0.12, foot, tip, Vector3(0.12, 0, lean.length() / (wide * 0.5)), 6, 0.72)
	b.at = Transform3D.IDENTITY


## The split earth along Z, a wall of slabs leaning out on each side. Radius 1.
static func _fault() -> ArrayMesh:
	return BossProps.mesh("crystal_horn_king_fault", func(b: BossProps.Build) -> void:
		var line := [Vector3(0.1, 0.03, -1.15), Vector3(-0.12, 0.03, -0.5), Vector3(0.12, 0.03, 0.05), Vector3(-0.08, 0.03, 0.6), Vector3(0.04, 0.03, 1.15)]
		for i in 4:
			b.leaf(line[i] - Vector3(0, 0, 0.12), line[i + 1] + Vector3(0, 0, 0.12), Vector3(0.52, 0, 0), NAVY.darkened(0.45), NAVY.darkened(0.45), 0.5)
			b.leaf(line[i] + Vector3(0, 0.02, 0), line[i + 1] + Vector3(0, 0.02, 0), Vector3(0.17, 0, 0), ICE, PALE, 0.5)
		for side: float in [-1.0, 1.0]:
			for i in 4:
				var z := -0.78 + 0.5 * float(i) + 0.12 * side
				_slab(b, Vector3(side * (0.36 + 0.05 * float(i % 2)), 0, z), [0.78, 1.3, 1.02, 0.6][i if side > 0.0 else (i + 2) % 4], 0.62, Vector3(side * 0.46, 0, 0.12 * float(i - 1)), PALE if (i + int(side)) % 2 == 0 else ICE, NAVY)
			_slab(b, Vector3(side * 0.74, 0, 0.1 * side), 0.42, 0.4, Vector3(side * 0.34, 0, 0.0), ICE, BLUE.darkened(0.3)))


## A point of the crown: a cut obelisk in a gold collar, a stone set in it, leaning to +Z.
static func _spire() -> ArrayMesh:
	return BossProps.mesh("crystal_horn_king_spire", func(b: BossProps.Build) -> void:
		b.shard(Vector3(0, -0.15, 0), 0.36, 2.05, NAVY, PALE, Vector3(0, 0, 0.62), 6, 0.68)
		for side: float in [-1.0, 1.0]:
			_slab(b, Vector3(side * 0.46, 0, -0.02), 0.95, 0.5, Vector3(side * 0.3, 0, 0.16), ICE)
		b.at = Transform3D(Basis(Vector3.RIGHT, 0.3), Vector3(0, 0.02, 0.0))
		b.lathe([Vector2(0.36, 0.42), Vector2(0.47, 0.46), Vector2(0.47, 0.64), Vector2(0.36, 0.7)], [GOLD_LOW, GOLD, GOLD, GOLD_LOW], 6)
		b.ball(Vector3(0, 0.55, 0.44), Vector3(0.11, 0.15, 0.09), GEM.darkened(0.35), GEM.lightened(0.35), 6, 4)
		b.at = Transform3D.IDENTITY)


## The crown itself, radius 1: a gold hoop set with crystal.
static func _crown() -> ArrayMesh:
	return BossProps.mesh("crystal_horn_king_crown", func(b: BossProps.Build) -> void:
		b.lathe([Vector2(0.96, 0.0), Vector2(1.03, 0.02), Vector2(1.05, 0.26), Vector2(1.0, 0.34), Vector2(0.96, 0.26), Vector2(0.96, 0.0)], [GOLD_LOW, GOLD_LOW, GOLD, GOLD, GOLD_LOW, GOLD_LOW], 18)
		for i in 12:
			var way := Vector3.BACK.rotated(Vector3.UP, TAU * float(i) / 12.0)
			var tall := 0.85 if i % 2 == 0 else 0.55
			b.leaf(way + Vector3(0, 0.22, 0), way * 1.08 + Vector3(0, tall, 0), way.cross(Vector3.UP) * 0.26, BLUE, PALE, 0.4, way * 0.03))


## The horn that grows on its brow, along +Y.
static func _horn() -> ArrayMesh:
	return BossProps.mesh("crystal_horn_king_horn", func(b: BossProps.Build) -> void:
		b.shard(Vector3.ZERO, 0.19, 1.5, BLUE, PALE, Vector3.ZERO, 6, 0.3)
		b.lathe([Vector2(0.18, 0.04), Vector2(0.26, 0.08), Vector2(0.26, 0.17), Vector2(0.18, 0.21)], [GOLD_LOW, GOLD, GOLD, GOLD_LOW], 6))


## Chips and splinters thrown outward, radius 1.
static func _chips() -> ArrayMesh:
	return BossProps.mesh("crystal_horn_king_chips", func(b: BossProps.Build) -> void:
		for i in 9:
			var way := Vector3.BACK.rotated(Vector3.UP, TAU * float(i) / 9.0 + 0.3 * float(i % 2))
			b.leaf(way * 0.05 + Vector3(0, 0.03, 0), way * (0.9 - 0.2 * float(i % 2)) + Vector3(0, 0.03, 0), way.cross(Vector3.UP) * 0.2, NAVY.darkened(0.45), NAVY.darkened(0.45), 0.35)
			_slab(b, way * (0.44 + 0.16 * float(i % 3)), 0.34 + 0.2 * float(i % 3), 0.3, way * 0.4, PALE if i % 2 == 0 else ICE, NAVY))


## A bull of crystal at full gallop to +Z, 1.4 high at the horns.
static func _bull() -> ArrayMesh:
	return BossProps.mesh("crystal_horn_king_bull", func(b: BossProps.Build) -> void:
		b.ball(Vector3(0, 0.76, -0.38), Vector3(0.33, 0.35, 0.6), NAVY, BLUE, 6, 4)
		b.ball(Vector3(0, 0.92, 0.12), Vector3(0.4, 0.42, 0.44), NAVY, ICE, 6, 4)
		b.ball(Vector3(0, 0.78, 0.64), Vector3(0.25, 0.27, 0.32), NAVY.lightened(0.1), ICE.lightened(0.2), 6, 4)
		b.ball(Vector3(0, 0.62, 0.9), Vector3(0.16, 0.14, 0.15), BLUE, PALE, 6, 3)
		for side: float in [-1.0, 1.0]:
			b.limb([Vector3(side * 0.16, 0.98, 0.62), Vector3(side * 0.5, 1.02, 0.66), Vector3(side * 0.64, 1.18, 0.92), Vector3(side * 0.5, 1.38, 1.16)], 0.1, 0.0, BLUE, Color.WHITE, 5)
			b.limb([Vector3(side * 0.24, 0.66, 0.24), Vector3(side * 0.26, 0.36, 0.6), Vector3(side * 0.24, 0.24, 0.94)], 0.13, 0.08, BLUE, NAVY, 5)
			b.limb([Vector3(side * 0.22, 0.66, -0.66), Vector3(side * 0.24, 0.34, -0.96), Vector3(side * 0.22, 0.3, -1.3)], 0.14, 0.08, BLUE, NAVY, 5)
			b.leaf(Vector3(side * 0.12, 0.84, 0.9), Vector3(side * 0.24, 0.92, 0.8), Vector3(0, 0.08, 0.02), GOLD, GOLD)
		for i in 4:
			b.shard(Vector3(0, 1.14 - 0.1 * float(i), 0.16 - 0.3 * float(i)), 0.13, 0.52 - 0.07 * float(i), BLUE, PALE, Vector3(0, 0, -0.34), 5, 0.5))


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var at := cast.mob.global_position
	var way := v.global_basis.z
	if cast.key == "frost_crown":
		# A crown turns over its head; it will come down with the hooves.
		BossProps.follow(cast, _crown(), func() -> Vector3: return v.bone_at("head", Vector3(0, 0.3, 0.04)), {"size": Vector3(1.5, 1.9, 1.5), "rise": cast.windup * 0.8, "spin": 1.0}).name = "Crown"
		return
	# The horn it will put into the earth, growing on its brow.
	var horn := BossProps.put(cast, _horn(), at, {"world": true})
	var head := v.skeleton.find_bone("head")
	var grown := [0.02]
	horn.create_tween().tween_method(func(u: float) -> void: grown[0] = u, 0.02, 0.82, cast.windup * 0.85).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	horn.create_tween().set_loops().tween_method(func(_u: float) -> void:
		horn.global_transform = v.skeleton.global_transform * v.skeleton.get_bone_global_pose(head) * Transform3D(Basis(Vector3.RIGHT, 1.0).scaled(Vector3.ONE * float(grown[0])), Vector3(0, 0.46, 0.46)), 0.0, 1.0, 1.0)
	if cast.key == "crystal_fault":
		# Splinters fly from the scraping hoof.
		for i in 2:
			BossProps.pop(cast, _chips(), way * 1.6 + way.cross(Vector3.UP) * 0.6, {"size": 0.7, "flat": true, "delay": cast.windup * (0.2 + 0.22 * float(i)), "rise": 0.12, "hold": 0.05, "sink": 0.15})
	elif cast.key == "crystal_horn_king:ult":
		# Two of the herd break the ground at its flanks and wait for their turn.
		for lane in [1, 2]:
			var out := way.rotated(Vector3.UP, LANES[lane])
			var from := at + way.rotated(Vector3.UP, signf(LANES[lane]) * 1.35) * 3.6
			var bull := BossProps.put(cast.get_parent(), _bull(), from, {"world": true, "yaw": atan2(out.x, out.z), "size": Vector3(1.2, 0.05, 1.2)})
			var t := bull.create_tween()
			t.tween_interval(0.35)
			t.tween_property(bull, "scale", Vector3.ONE * 1.8, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.tween_interval(float(LOOSE[lane]) - 0.35 - 0.7 - 0.2)
			t.tween_property(bull, "position", at + out * 3.8, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_callback(bull.queue_free)


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var way := cast.mob.visual.global_basis.z
	var at := cast.mob.global_position
	var crown := cast.get_node_or_null("Crown")
	if crown != null:
		crown.queue_free()
		VfxKit.shockwave(parent, at + Vector3(0, 0.08, 0), ICE, 4.6)
	else:
		BossProps.pop(parent, _chips(), at + way * 3.4, {"size": 1.5, "flat": true, "hold": 0.25})
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	match key:
		"crystal_fault":
			# The crack runs out: each length of it a breath after the one before.
			BossProps.pop(parent, _fault(), pos, {"size": Vector3(r * 0.86, r * (0.5 + 0.05 * float(i)), r * 0.86), "yaw": yaw, "delay": 0.04 * float(i), "rise": 0.12, "hold": 0.85, "sink": 0.4})
		"frost_crown":
			if i % 6 == 0:
				BossProps.pop(parent, _crown(), mob.global_position * Vector3(1, 0, 1), {"size": Vector3(out.length(), 0.95 + 0.4 * float(i / 6), out.length()), "flat": true, "rise": 0.16, "hold": 0.75, "sink": 0.3, "yaw": yaw})
			BossProps.pop(parent, _spire(), pos, {"size": r * (0.62 + 0.14 * float(i / 6)), "yaw": yaw, "rise": 0.13, "hold": 0.8, "sink": 0.35})
		"crystal_horn_king:ult":
			# A bull comes through, one bound from blow to blow; at the end of its lane it breaks.
			var way := out.normalized()
			var last := i % BLOWS == BLOWS - 1
			var to := pos + way * (STRIDE if not last else 2.2)
			BossProps.throw(parent, _bull(), pos, to, PACE, 0.55, {"size": r * 1.03, "yaw": yaw, "point": true}, func(there: Vector3) -> void:
				if last:
					BossProps.pop(parent, _fault(), there, {"size": 1.3, "yaw": yaw + 0.6, "rise": 0.1, "hold": 0.4}))
			BossProps.pop(parent, _chips(), pos, {"size": r * 0.98, "yaw": yaw + float(i), "flat": true, "rise": 0.12, "hold": 0.7, "sink": 0.35})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _chips(), at * Vector3(1, 0, 1), {"size": 0.95, "flat": true, "rise": 0.1, "hold": 0.12, "sink": 0.25})


## The valley rises round it like a crown, a taller one each time.
func roar(mob: Mob, phase: int) -> void:
	var places: Array = []
	var n := 6 + 2 * phase
	for i in n:
		var a := TAU * (float(i) + 0.5) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * (1.25 + 0.3 * float(phase) - 0.35 * float(i % 2))), Vector3(sin(a), 0, cos(a)) * (mob.body_radius() + 2.4 + 0.5 * float(phase))))
	BossProps.crowd(mob.get_parent(), _spire(), mob.global_position, places, 0.45, {"hold": 0.9, "rise": 0.16})
