extends BossActs
## นิรา ราชินีเงาแห่งห้วงลึก: she never hurries and never comes down to you. Her hands command,
## her eight arms obey: they stand up behind her like a second crown and come down where she
## points, and the dark she rules rises out of any floor like water.
##   shadow_queen:tails  "มงกุฎหนวดสมุทร": the crown of arms rises, then stabs by twos, left,
##                       right, left, right, and all of them at once
##   shadow_queen:drown  "บ่อเงากลืนวิญญาณ": the deep opens under you: she lifts it with both
##                       hands and presses it down; it leaps up again on three sides
##   shadow_queen:ult    "ราตรีคลื่นดำท่วมฟ้า": she draws the black tide in from one side and
##                       sweeps it over the whole hall to the other
## Beside them the story moves (StoryBoss: lance, nova, rain, veil).

const INK := Color("3c2c78")
const DEEP := Color("1e1846")
const CORAL := Color("d84a8a")
const TEAL := Color("38b8c0")
const FOAM := Color("a8f4ee")
const PEARL := Color("eafffa")

const ACTS := {
	"shadow_queen:tails": {"windup": [["hold_court", 0.35], ["crown", 0.65, BACK]], "release": [["stab_l", 0.08, IN], ["stab_l", 0.08], ["stab_r", 0.09, IN], ["stab_r", 0.16], ["stab_l", 0.09, IN], ["stab_l", 0.16], ["stab_r", 0.09, IN], ["stab_r", 0.08], ["crown", 0.2, OUT], ["stab_all", 0.12, IN], ["stab_all", 0.42], ["rest", 0.5]]},
	"shadow_queen:drown": {"windup": [["open_deep", 0.4], ["lift_deep", 0.6]], "release": [["press", 0.12, IN], ["press", 0.3], ["lift_deep", 0.2, OUT], ["press", 0.1, IN], ["press", 0.4], ["rest", 0.5]]},
	"shadow_queen:ult": {"windup": [["open_deep", 0.3], ["tide_in", 0.7]], "release": [["tide_mid", 0.55, LINE], ["tide_out", 0.75, LINE], ["tide_out", 0.45], ["rest", 0.6]]},
	"story_nova": {"windup": [["hold_court", 0.3], ["crown", 0.7, BACK]], "release": [["stab_all", 0.1, IN], ["stab_all", 0.4], ["rest", 0.45]]},
	"story_lance": {"windup": [["hold_court", 0.35], ["level_in", 0.65]], "release": [["level", 0.09, IN], ["level", 0.4], ["rest", 0.45]]},
	"story_rain": {"windup": [["open_deep", 0.4], ["lift_deep", 0.6]], "release": [["press", 0.12, IN], ["press", 0.38], ["rest", 0.45]]},
	"story_veil": {"windup": [["sunk", 1.0]], "release": [["reign", 0.16, OUT], ["reign", 0.42], ["rest", 0.45]]},
	"attack": [
		{"windup": [["rap_in", 1.0]], "release": [["rap", 0.09, IN], ["rap", 0.18], ["rest", 0.38]]},
		{"windup": [["lash_in", 1.0]], "release": [["lash", 0.12, IN], ["lash", 0.18], ["rest", 0.42]]},
	],
	"roar": {"play": [["sunk", 0.45], ["sunk", 0.1], ["reign", 0.24, BACK], ["reign", 0.72], ["rest", 0.45]]},
	"fidget": [
		{"play": [["pearl", 0.55], ["pearl_2", 0.7], ["pearl", 0.6], ["rest", 0.5]]},
		{"play": [["drum_a", 0.35], ["drum_b", 0.18], ["drum_a", 0.18], ["drum_b", 0.18], ["drum_a", 0.18], ["drum_b", 0.18], ["rest", 0.45]]},
	],
	"die": {"play": [["pierced", 0.18, OUT], ["sinking", 0.42], ["drowned", 0.5, IN], ["drowned", 0.15]]},
	"rear": {"windup": [["level_in", 1.0]], "release": [["level", 0.1, IN], ["level", 0.3], ["rest", 0.4]]},
	"crouch": {"windup": [["crown", 1.0, BACK]], "release": [["stab_all", 0.1, IN], ["stab_all", 0.4], ["rest", 0.4]]},
	"raise": {"windup": [["lift_deep", 1.0]], "release": [["press", 0.12, IN], ["press", 0.35], ["rest", 0.4]]},
}

var _court := {}


## [param pose_] with her eight arms: each lifted from its root by [param a] degrees and from its
## middle by [param b] (up and in; less than 0 down), all of them swept [param y] degrees round;
## [param own] tail -> [a, b] for the ones that do something else.
static func _arms(pose_: Dictionary, a: float, b: float, y := 0.0, own := {}) -> Dictionary:
	for i in 8:
		var turn := TAU * (float(i) + 0.5) / 8.0
		var hinge := Vector3(-sin(turn), 0, cos(turn))
		var to: Array = own.get(i, [a, b])
		for k in 2:
			var bend := Basis(Vector3.UP, deg_to_rad(y * (1.0 - 0.4 * float(k)))) * Basis(hinge, deg_to_rad(float(to[k])))
			pose_["tail_%d%s" % [i, "ab"[k]]] = bend.get_euler() * (180.0 / PI)
	return pose_


func poses() -> Dictionary:
	if not _court.is_empty():
		return _court
	_court = {
		"hold_court": _arms({"arm_r": Vector3(-34, 0, -10), "hand_r": Vector3(34, 0, 0), "arm_l": Vector3(-30, 0, 40), "chest": Vector3(-6, 0, 0), "head": Vector3(-8, 0, 0), "up": 0.02}, 34, 20),
		"crown": _arms({"arm_r": Vector3(-118, 0, -20), "hand_r": Vector3(112, 0, 14), "arm_l": Vector3(-96, 0, 44), "chest": Vector3(-18, 0, 0), "head": Vector3(-12, 0, 0), "up": 0.08, "squash": 1.05, "eyes": 1.2, "sway": 1.6}, 84, 52),
		"stab_l": _arms({"arm_l": Vector3(-66, -8, 0), "arm_r": Vector3(-100, 0, -24), "hand_r": Vector3(96, 0, 14), "chest": Vector3(12, -20, 0), "head": Vector3(-4, 16, 0), "yaw": -8.0, "roll": -5.0, "up": 0.04}, 80, 50, 0, {0: [-30, -44], 1: [-34, -46]}),
		"stab_r": _arms({"arm_r": Vector3(-66, 8, 0), "hand_r": Vector3(80, 0, 0), "arm_l": Vector3(-100, 0, 34), "chest": Vector3(12, 20, 0), "head": Vector3(-4, -16, 0), "yaw": 8.0, "roll": 5.0, "up": 0.04}, 80, 50, 0, {2: [-34, -46], 3: [-30, -44]}),
		"stab_all": _arms({"arms": Vector3(-58, 0, 14), "hand_r": Vector3(74, 0, 0), "chest": Vector3(28, 0, 0), "head": Vector3(-18, 0, 0), "up": -0.02, "squash": 0.93, "pitch": 5.0, "eyes": 1.25}, -28, -42),
		# The deep: hands open low, lifted as if they carried it, pressed flat.
		"open_deep": _arms({"arms": Vector3(-24, 0, 56), "hand_r": Vector3(24, 0, 30), "chest": Vector3(12, 0, 0), "head": Vector3(16, 0, 0), "up": -0.03, "eyes": 0.45}, 14, -18),
		"lift_deep": _arms({"arms": Vector3(-128, 0, 36), "hand_r": Vector3(122, 0, 26), "chest": Vector3(-20, 0, 0), "head": Vector3(-24, 0, 0), "up": 0.1, "squash": 1.06, "eyes": 1.1, "sway": 1.6}, -34, -26),
		"press": _arms({"arms": Vector3(-48, 0, 26), "hand_r": Vector3(52, 0, 24), "chest": Vector3(30, 0, 0), "head": Vector3(-14, 0, 0), "up": -0.05, "squash": 0.91, "pitch": 5.0, "eyes": 1.25}, 30, 40),
		# The tide: drawn in on her left, led across, let go on her right.
		"tide_in": _arms({"arm_l": Vector3(-64, 0, 74), "arm_r": Vector3(-86, 62, 0), "hand_r": Vector3(60, 0, 0), "chest": Vector3(-6, 40, 6), "head": Vector3(-6, 14, 0), "yaw": 24.0, "roll": 7.0, "up": 0.05, "sway": 1.6}, 48, 34, 26),
		"tide_mid": _arms({"arms": Vector3(-98, 0, 24), "hand_r": Vector3(84, 0, 0), "chest": Vector3(6, 0, 0), "head": Vector3(-10, 0, 0), "up": 0.08, "eyes": 1.25, "sway": 2.4}, 66, 40),
		"tide_out": _arms({"arm_r": Vector3(-64, 0, -74), "hand_r": Vector3(50, 0, 20), "arm_l": Vector3(-86, -62, 0), "chest": Vector3(10, -42, -6), "head": Vector3(-6, 10, 0), "yaw": -26.0, "roll": -8.0, "up": 0.02, "sway": 2.0}, 30, -6, -28),
		# The plain blows: a rap of the sceptre; the arms thrown round like a skirt.
		"rap_in": _arms({"arm_r": Vector3(-132, 0, -16), "hand_r": Vector3(96, 0, 0), "arm_l": Vector3(-20, 0, 34), "chest": Vector3(-12, -18, 0), "head": Vector3(2, 14, 0), "up": 0.02}, 18, 10),
		"rap": _arms({"arm_r": Vector3(-58, 10, 0), "hand_r": Vector3(124, 0, 0), "arm_l": Vector3(14, 0, 40), "chest": Vector3(18, 20, 0), "head": Vector3(-10, -14, 0), "fwd": 0.08, "pitch": 5.0}, -8, -14),
		"lash_in": _arms({"arms": Vector3(-20, 0, 40), "chest": Vector3(4, 26, 0), "head": Vector3(-4, 20, 0), "yaw": -46.0, "up": 0.03}, 26, 34, -34),
		"lash": _arms({"arms": Vector3(-34, 0, 66), "hand_r": Vector3(30, 0, 0), "chest": Vector3(8, -26, 0), "head": Vector3(-6, -18, 0), "yaw": 46.0, "up": 0.0, "fwd": 0.07, "sway": 2.4}, 6, -20, 34),
		"level_in": _arms({"arm_r": Vector3(42, 0, -20), "hand_r": Vector3(38, 0, 0), "arm_l": Vector3(-84, 0, 4), "chest": Vector3(-4, -36, 0), "head": Vector3(-2, 32, 0), "fwd": -0.06, "up": 0.04}, 58, 44),
		"level": _arms({"arm_r": Vector3(-86, 6, 0), "hand_r": Vector3(172, 0, 0), "arm_l": Vector3(26, 0, 34), "chest": Vector3(14, 32, 0), "head": Vector3(-12, -26, 0), "fwd": 0.12, "pitch": 6.0, "eyes": 1.25}, 6, -24, 0, {4: [40, 20], 5: [40, 20], 6: [40, 20], 7: [40, 20]}),
		# She wakes out of her own arms, and the whole court stands up.
		"sunk": _arms({"arms": Vector3(-74, -34, 0), "hand_r": Vector3(74, 0, 0), "chest": Vector3(18, 0, 0), "head": Vector3(26, 0, 0), "up": -0.07, "squash": 0.95, "eyes": 0.08, "sway": 0.5}, 96, 46),
		"reign": _arms({"arms": Vector3(-52, 0, 72), "hand_r": Vector3(46, 0, 34), "chest": Vector3(-22, 0, 0), "head": Vector3(-24, 0, 0), "up": 0.09, "grow": 1.06, "squash": 1.05, "eyes": 1.35, "shake": 0.4, "sway": 3.0}, 58, 12),
		# At rest: she looks into the pearl; her arms drum on the floor while she waits.
		"pearl": _arms({"arm_r": Vector3(-62, 34, 0), "hand_r": Vector3(48, 0, 0), "arm_l": Vector3(-40, -10, 0), "chest": Vector3(2, -8, 0), "head": Vector3(6, -20, -6), "eyes": 0.7}, 10, 12),
		"pearl_2": _arms({"arm_r": Vector3(-70, 40, 0), "hand_r": Vector3(54, 0, 10), "arm_l": Vector3(-86, -24, 0), "chest": Vector3(6, -12, 0), "head": Vector3(12, -24, 8), "eyes": 0.45}, 4, 22),
		"drum_a": _arms({"arm_l": Vector3(-112, -44, 0), "chest": Vector3(2, 8, 0), "head": Vector3(4, 10, 10), "eyes": 0.6}, 20, 14, 0, {1: [-8, -16], 3: [-8, -16], 5: [-8, -16], 7: [-8, -16]}),
		"drum_b": _arms({"arm_l": Vector3(-112, -44, 0), "chest": Vector3(2, 8, 0), "head": Vector3(6, 10, 10), "eyes": 0.6}, -8, -16, 0, {1: [20, 14], 3: [20, 14], 5: [20, 14], 7: [20, 14]}),
		# The end: the dark she called takes her: she goes down into it, a hand up to the last.
		"pierced": _arms({"arms": Vector3(-20, 0, 74), "chest": Vector3(-32, 0, 0), "head": Vector3(-36, 0, 0), "pitch": -10.0, "up": 0.05, "eyes": 1.35, "sway": 2.0}, 44, -50),
		"sinking": _arms({"arm_l": Vector3(-158, 0, 8), "arm_r": Vector3(-30, 0, -40), "hand_r": Vector3(-30, 0, -40), "chest": Vector3(-10, 0, 0), "head": Vector3(-28, 14, 0), "up": -0.24, "eyes": 0.8, "sway": 2.4}, 70, 6),
		"drowned": _arms({"arm_l": Vector3(-168, 0, 10), "arm_r": Vector3(-10, 0, -50), "hand_r": Vector3(-20, 0, -40), "chest": Vector3(-16, 0, -8), "head": Vector3(-20, 24, 12), "up": -0.5, "roll": 6.0, "eyes": 0.08, "sway": 0.6}, 92, 24),
	}
	return _court


func acts() -> Dictionary:
	return ACTS


func moves() -> Dictionary:
	var color := Color("9a7aff")
	return {
		"shadow_queen:tails": {"th": "มงกุฎหนวดสมุทร", "style": "void", "slow": 0.0, "color": color},
		"shadow_queen:drown": {"th": "บ่อเงากลืนวิญญาณ", "style": "void", "slow": 1.5, "color": color},
		"shadow_queen:ult": {"th": "ราตรีคลื่นดำท่วมฟ้า", "style": "void", "slow": 1.5, "color": color},
	}


func kit(_template: Dictionary) -> Array[String]:
	return ["shadow_queen:tails", "shadow_queen:drown", "shadow_queen:ult"]


func plan(key: String, _o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var left := Vector3(f.z, 0, -f.x)
	match key:
		"shadow_queen:tails":
			for i in 4:
				out.append(BossAttack._shot(h + left * (2.7 if i % 2 == 0 else -2.7) + f * (-1.3 if i < 2 else 2.3), 1.8, 1.2 + 0.25 * float(i), 1.2, i))
			out.append(BossAttack._shot(h, 2.2, 2.35, 1.3, 4))
		"shadow_queen:drown":
			out.append(BossAttack._shot(h, 2.5, 1.4, 1.3, 0))
			for p in BossAttack._ring(h, 4.9, 3, rng.randf() * TAU, []):
				out.append(BossAttack._shot(p, 2.2, 2.12, 1.2, 1))
		_:
			for i in 4:
				for row: float in [-1.7, 1.7]:
					out.append(BossAttack._shot(h + left * (6.4 - 3.2 * float(i)) + f * row, 2.3, 1.5 + 0.4 * float(i), 1.3, i))
	return out


## She floats: her arms row in turn, front to back, and the sceptre stays upright.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, _beat: float) -> void:
	for i in 8:
		var turn := TAU * (float(i) + 0.5) / 8.0
		var row := sin(v._breath * (1.3 + 1.6 * walk) - float(i) * 0.8) * (0.1 + 0.16 * walk)
		out["tail_%da" % i] = Vector3(-sin(turn), 0, cos(turn)) * row
	out["arm_l"] = Vector3(-0.2, 0, 0.14 + sin(v._breath * 0.8) * 0.06)
	out["head"] = Vector3(-0.05 - 0.12 * walk, 0, 0)
	out["up"] = 0.02 * run


## What she fights with, each one mesh.
static func _prop(thing: String) -> ArrayMesh:
	return BossProps.mesh("shadow_queen_" + thing, func(b: BossProps.Build) -> void: _shape(thing, b))


static func _shape(thing: String, b: BossProps.Build) -> void:
	match thing:
		"arm":  # one of her arms out of the floor, its tip curled over +Z
			var spine: Array[Vector3] = [Vector3(0, -0.15, -0.1), Vector3(0, 0.5, -0.24), Vector3(0, 1.1, -0.2), Vector3(0, 1.6, 0.04), Vector3(0, 1.72, 0.42), Vector3(0, 1.5, 0.66), Vector3(0, 1.26, 0.6)]
			b.limb(spine, 0.32, 0.03, INK, CORAL, 7)
			for i in 5:
				var p: Vector3 = spine[i].lerp(spine[i + 1], 0.6)
				var way := (spine[i + 1] - spine[i]).normalized()
				var r := 0.27 - 0.045 * float(i)
				for side: float in [-1.0, 1.0]:
					b.ball(p + Vector3(side * 0.09, 0, 0) + Vector3(0, -way.z, way.y) * r, Vector3.ONE * r * 0.36, CORAL, Color("ffd0e4"), 5, 3)
			b.lathe([Vector2(0.62, 0.0), Vector2(0.48, 0.16), Vector2(0.32, 0.1)], [DEEP, TEAL, FOAM], 9)
		"pool":  # the deep, seen through a hole: dark, turning, a rim of foam
			b.disc(0.0, 0.84, Color("120c30"), DEEP, 28, 0.06)
			b.disc(0.84, 1.0, TEAL, FOAM, 28, 0.07)
			for i in 4:
				for k in 5:
					var a := TAU * float(i) / 4.0 + 0.42 * float(k)
					var r := 0.2 + 0.13 * float(k)
					b.disc(r, r + 0.05 + 0.02 * float(k), INK.lerp(TEAL, 0.2 * float(k)), TEAL.lerp(FOAM, 0.2 * float(k)), 3, 0.08, a, 0.55)
		"pearls":  # what answers her sceptre: pearls on a thread of dark water
			for i in 9:
				var a := TAU * float(i) / 9.0
				var c := Vector3(cos(a), 0.16 * sin(a * 3.0), sin(a))
				b.ball(c, Vector3.ONE * (0.17 if i % 3 == 0 else 0.1), TEAL, PEARL, 7, 4)
				b.limb([c, Vector3(cos(a + 0.7), 0.16 * sin(a * 3.0 + 2.1), sin(a + 0.7))], 0.05, 0.02, INK, CORAL, 4)
		"spout":  # black water wrung upward, a pearl on top
			for i in 3:
				var strand: Array = []
				for k in 8:
					var u := float(k) / 7.0
					var a := TAU * (float(i) / 3.0 + u * 0.8)
					strand.append(Vector3(cos(a) * (0.6 - 0.46 * u), -0.1 + 2.3 * u, sin(a) * (0.6 - 0.46 * u)))
				b.limb(strand, 0.3, 0.06, DEEP, TEAL, 5)
			b.lathe([Vector2(0.95, 0.0), Vector2(0.72, 0.34), Vector2(0.5, 0.1)], [INK, FOAM, TEAL], 10)
			b.ball(Vector3(0, 2.36, 0), Vector3.ONE * 0.2, TEAL, PEARL, 8, 5)
		"splash":  # a crown of dark water
			for i in 8:
				var a := TAU * float(i) / 8.0
				var out := Vector3(cos(a), 0, sin(a))
				var tall := 1.0 if i % 2 == 0 else 0.62
				b.limb([out * 0.5 - Vector3(0, 0.1, 0), out * 0.62 + Vector3(0, 0.5 * tall, 0), out * 0.84 + Vector3(0, 0.86 * tall, 0), out * 1.0 + Vector3(0, 0.8 * tall, 0)], 0.2, 0.0, INK, FOAM, 5)
				b.ball(out * 1.02 + Vector3(0, 0.86 * tall, 0), Vector3.ONE * 0.06, TEAL, PEARL, 5, 3)
		"coral":  # black coral, as in her crown
			for i in 4:
				var a := TAU * float(i) / 4.0 + 0.4
				var out := Vector3(cos(a), 0, sin(a))
				var tall := 1.5 - 0.22 * float(i)
				b.limb([out * 0.1 - Vector3(0, 0.1, 0), out * 0.26 + Vector3(0, tall * 0.5, 0), out * 0.34 + Vector3(0, tall, 0)], 0.13, 0.0, DEEP, CORAL, 5)
				b.limb([out * 0.24 + Vector3(0, tall * 0.4, 0), out * 0.52 + Vector3(-out.z, 0, out.x) * 0.16 + Vector3(0, tall * 0.72, 0)], 0.08, 0.0, INK, Color("ff8ab8"), 4)
				b.ball(out * 0.3 + Vector3(0, 0.08, 0), Vector3.ONE * 0.1, TEAL, PEARL, 6, 4)
		"wave":  # the tide: a wall across X that breaks toward +Z
			var side: Array[Vector2] = [Vector2(-1.0, -0.1), Vector2(-0.55, 0.4), Vector2(-0.2, 0.86), Vector2(0.16, 1.08), Vector2(0.44, 0.98), Vector2(0.5, 0.78), Vector2(0.24, 0.62), Vector2(0.12, 0.3), Vector2(0.3, -0.1)]
			var hue := [DEEP, INK, Color("3c4a9c"), Color("3a8cc0"), FOAM, TEAL, TEAL, INK, DEEP]
			var n := 12
			var at := func(j: int, k: int) -> Vector3:
				var x := float(j) / float(n) * 2.0 - 1.0
				var tall := (1.0 - 0.55 * x * x) * (1.0 + 0.09 * sin(float(j) * 2.1))
				return Vector3(x, side[k].y * tall, side[k].x * (0.8 + 0.2 * tall) - 0.3 * x * x)
			for j in n:
				for k in side.size() - 1:
					b._quad(at.call(j, k), at.call(j + 1, k), at.call(j + 1, k + 1), at.call(j, k + 1), hue[k], hue[k + 1])
				if j > 0:
					b.ball(at.call(j, 4), Vector3(0.05, 0.07, 0.09) * (1.0 + 0.45 * float(j % 2)), FOAM, PEARL, 6, 4)


## A story move's shapes (StoryBoss warns of them on the ground) as the cast's circles; a
## lance's keeps its way in "dir".
static func _story(cast: BossCast) -> void:
	if not cast.key.begins_with("story_") or not cast.shots.is_empty():
		return
	var boss := StoryBoss.of(cast.mob)
	for s: Dictionary in (boss.telegraph.get("shapes", []) if boss != null else []):
		cast.shots.append({"pos": s.center, "r": float(s.get("radius", 0.0)), "at": cast.windup, "dir": s.get("dir", Vector3.ZERO)})
	if cast.shots.is_empty():
		cast.shots.append({"pos": cast.mob.global_position * Vector3(1, 0, 1), "r": StoryBoss.NOVA_RADIUS, "at": cast.windup, "dir": cast.mob.visual.global_basis.z.normalized()})


## The black tide runs over the ranks of circles, each at its hour, and on past the last.
static func _tide(cast: BossCast) -> void:
	if cast.shots.size() < 8:
		return
	var from: Vector3 = (cast.shots[0].pos + cast.shots[1].pos) * 0.5
	var to: Vector3 = (cast.shots[6].pos + cast.shots[7].pos) * 0.5
	var pace := (to - from) / (float(cast.shots[7].at) - float(cast.shots[0].at))
	var lead := 0.55
	var full := Vector3(4.6, 2.3, 2.5)
	var wave := BossProps.put(cast.get_parent(), _prop("wave"), from - pace * lead, {"size": Vector3(4.6, 0.05, 2.5), "yaw": atan2(pace.x, pace.z), "world": true})
	wave.hide()
	var t := wave.create_tween()
	t.tween_interval(maxf(float(cast.shots[0].at) - lead, 0.01))
	t.tween_callback(wave.show)
	t.tween_property(wave, "position", to + pace * 0.35, lead + float(cast.shots[7].at) - float(cast.shots[0].at) + 0.35)
	t.parallel().tween_property(wave, "scale", full, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(wave, "scale", Vector3(5.0, 0.05, 3.4), 0.25)
	t.tween_callback(wave.queue_free)


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	_story(cast)
	# Pearls gather round the head of her sceptre, and the deep opens under her.
	BossProps.follow(cast, _prop("pearls"), func() -> Vector3: return v.bone_at("hand_r", Vector3(-0.018, 0.23, 0.026)), {"size": v.height * 0.12, "rise": cast.windup * 0.7, "spin": 1.0})
	BossProps.follow(cast, _prop("pool"), func() -> Vector3: return cast.mob.global_position, {"size": v.height * 0.42, "rise": cast.windup * 0.8, "spin": 1.0, "mat": BossProps.glow()})
	if cast.key == "shadow_queen:ult":
		_tide(cast)


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var at := cast.mob.global_position
	var places: Array = []
	match cast.key:
		"story_nova", "story_veil":
			for i in 10:
				var a := TAU * float(i) / 10.0
				places.append(Transform3D(Basis(Vector3.UP, PI * 0.5 - a).scaled(Vector3.ONE * 1.35), Vector3(cos(a), 0, sin(a)) * float(cast.shots[0].r) * 0.82))
			BossProps.crowd(parent, _prop("arm" if cast.key == "story_nova" else "coral"), at, places, 0.12, {"hold": 0.5, "rise": 0.12})
		"story_lance":
			# Her arms come up all along the line.
			var way: Vector3 = cast.shots[0].dir
			for i in 8:
				places.append(Transform3D(Basis(Vector3.UP, atan2(way.x, way.z)).scaled(Vector3.ONE * 1.3), way * (3.0 + 2.3 * float(i))))
			BossProps.crowd(parent, _prop("arm"), at, places, 0.2, {"hold": 0.4, "rise": 0.1})
		"story_rain":
			for shot: Dictionary in cast.shots:
				BossProps.pop(parent, _prop("spout"), shot.pos, {"size": 1.5, "hold": 0.4, "rise": 0.1, "spin": 0.5})
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	match key:
		"shadow_queen:tails":
			if r < 2.0:
				BossProps.pop(parent, _prop("arm"), pos, {"size": r * 1.15, "yaw": yaw + (1.9 if i % 2 == 0 else -1.9), "hold": 1.0 - 0.2 * float(i), "rise": 0.1, "sink": 0.3})
				BossProps.pop(parent, _prop("pool"), pos, {"size": r, "flat": true, "hold": 0.4, "spin": 0.3, "mat": BossProps.glow()})
			else:
				var places: Array = []
				# Open toward the far side: whoever is caught in them is still seen.
				for turn: float in [0.95, -0.95, 2.1, -2.1]:
					var a := yaw + turn
					places.append(Transform3D(Basis(Vector3.UP, a + PI).scaled(Vector3.ONE * r * 0.8), Vector3(sin(a), 0, cos(a)) * r * 0.8))
				BossProps.crowd(parent, _prop("arm"), pos, places, 0.05, {"hold": 0.35, "rise": 0.1, "sink": 0.25})
				BossProps.pop(parent, _prop("pool"), pos, {"size": r, "flat": true, "hold": 0.6, "spin": 0.4, "mat": BossProps.glow()})
		"shadow_queen:drown":
			BossProps.pop(parent, _prop("pool"), pos, {"size": r, "flat": true, "hold": 0.75, "spin": 0.7, "mat": BossProps.glow()})
			BossProps.pop(parent, _prop("spout"), pos, {"size": r * 0.62, "yaw": yaw, "hold": 0.2 if i == 0 else 0.4, "rise": 0.12, "sink": 0.25, "spin": 0.8})
			BossProps.pop(parent, _prop("splash"), pos, {"size": r * 0.9, "hold": 0.05, "rise": 0.12, "sink": 0.3})
		"shadow_queen:ult":
			BossProps.pop(parent, _prop("pool"), pos, {"size": r, "flat": true, "hold": 0.6, "spin": 0.4, "mat": BossProps.glow()})
			BossProps.pop(parent, _prop("splash"), pos, {"size": r * 0.85, "yaw": float(i), "hold": 0.12, "rise": 0.12, "sink": 0.35})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	BossProps.pop(mob.get_parent(), _prop("splash"), at * Vector3(1, 0, 1), {"size": 1.0, "hold": 0.05, "rise": 0.1, "sink": 0.25})


## Black coral breaks out round her: a crown for the floor.
func roar(mob: Mob, phase: int) -> void:
	var places: Array = []
	var n := 8 + 3 * phase
	for i in n:
		var a := TAU * float(i) / float(n)
		places.append(Transform3D(Basis(Vector3.UP, 2.4 * float(i)).scaled(Vector3.ONE * (1.0 + 0.45 * float(i % 2) + 0.15 * float(phase))), Vector3(cos(a), 0, sin(a)) * (mob.body_radius() + 2.6)))
	BossProps.crowd(mob.get_parent(), _prop("coral"), mob.global_position, places, 0.45, {"hold": 0.8, "rise": 0.16})
