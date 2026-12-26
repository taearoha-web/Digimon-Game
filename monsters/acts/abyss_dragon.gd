extends BossActs
## ราชามังกรอเวจี, the king of hell's dragons: it stands in the air wrapped in its own wings
## like a king in his cloak, and does not hurry. It never bites and hardly moves: it orders,
## with real hands, and the black fire of hell obeys.
##   inferno_spiral throws the cloak open and turns once round itself, one claw pointing:
##                  wherever it points the ground opens its fangs, further and further out
##   inferno_twin   both claws crossed on the heart, then flung wide: two rows of twisted
##                  fire wheel round it, one at each hand
##   abyss_dragon:ult "ราชโองการเปิดประตูอเวจี": shut in its wings, it decrees: six gates of
##                  hell stand up round the one it points at, a claw as big as the king closes
##                  between them, and the king himself splits the ground from his feet

const BLACK := Color("1e1428")
const HIDE := Color("4a3a58")
const BLOOD := Color("b81c30")
const EMBER := Color("ff5a1c")
const GOLD := Color("eaa630")
const HOT := Color("ffd257")
const BONE := Color("e6d8ba")

const POSES := {
	# How it waits: wrapped in its wings, the hands folded, looking down its nose.
	"cloak": {"pitch": 2.0, "wings": Vector3(0, -34, -66), "wings2": Vector3(0, -26, -20), "arms": Vector3(-6, -30, -6), "hands": Vector3(-10, -20, 0), "chest": Vector3(-4, 0, 0), "neck": Vector3(-6, 0, 0), "head": Vector3(12, 0, 0), "legs": Vector3(14, 0, -4), "tail": Vector3(-14, 0, 0), "flap": 0.05},
	"shroud": {"up": -0.03, "pitch": 8.0, "squash": 0.95, "wings": Vector3(0, -58, -74), "wings2": Vector3(0, -40, -30), "arms": Vector3(-20, -60, -10), "hands": Vector3(-30, -20, 0), "chest": Vector3(12, 0, 0), "neck": Vector3(18, 0, 0), "head": Vector3(18, 0, 0), "legs": Vector3(-20, 0, -6), "tail": Vector3(-30, 14, 0), "tail2": Vector3(-20, 20, 0), "eyes": 0.3, "flap": 0.03},
	# The spiral: one claw drawn back and up, the other hand still under the cloak.
	"summon": {"up": 0.04, "yaw": 26.0, "pitch": -6.0, "wing_r": Vector3(0, 10, 10), "wing2_r": Vector3(0, 6, -8), "wing_l": Vector3(0, -40, -60), "wing2_l": Vector3(0, -30, -20), "arm_r": Vector3(-118, 0, -52), "hand_r": Vector3(-24, 0, 0), "arm_l": Vector3(-10, -50, -6), "chest": Vector3(-10, -18, 0), "neck": Vector3(-8, 0, 0), "head": Vector3(22, -10, 0), "legs": Vector3(10, 0, 4), "tail": Vector3(-6, 24, 0), "flap": 0.05, "s:arm_r": Vector3(1.35, 1.35, 1.35)},
	"point": {"up": 0.06, "yaw": -8.0, "pitch": 4.0, "wings": Vector3(0, 8, 2), "wings2": Vector3(0, 6, 4), "arm_r": Vector3(-44, 10, -14), "hand_r": Vector3(10, 0, 0), "arm_l": Vector3(20, 0, 44), "chest": Vector3(4, 10, 0), "neck": Vector3(0, 6, 0), "head": Vector3(8, 6, 0), "jaw": Vector3(20, 0, 0), "legs": Vector3(26, 0, 6), "tail": Vector3(10, 20, 0), "tail2": Vector3(0, 18, 0), "flap": 0.12, "s:arm_r": Vector3(1.4, 1.4, 1.4), "s:arm_l": Vector3(1.15, 1.15, 1.15)},
	"pointed": {"up": 0.1, "yaw": -341.0, "pitch": 4.0, "wings": Vector3(0, 8, 8), "wings2": Vector3(0, 6, 6), "arm_r": Vector3(-52, 10, -14), "hand_r": Vector3(14, 0, 0), "arm_l": Vector3(20, 0, 54), "chest": Vector3(0, 10, 0), "neck": Vector3(0, 6, 0), "head": Vector3(2, 6, 0), "jaw": Vector3(30, 0, 0), "legs": Vector3(30, 0, 8), "tail": Vector3(14, 26, 0), "tail2": Vector3(0, 24, 0), "flap": 0.12, "s:arm_r": Vector3(1.4, 1.4, 1.4), "s:arm_l": Vector3(1.15, 1.15, 1.15)},
	# The twin fires: claws crossed on the burning heart; flung open, the king is the wheel.
	"cross": {"up": 0.02, "pitch": 6.0, "wings": Vector3(0, -30, -50), "wings2": Vector3(0, -30, -10), "arms": Vector3(-46, -74, 0), "hands": Vector3(-44, 0, 0), "chest": Vector3(10, 0, 0), "neck": Vector3(10, 0, 0), "head": Vector3(14, 0, 0), "legs": Vector3(-16, 0, 0), "eyes": 0.4, "tail": Vector3(-20, 0, 0), "flap": 0.04, "shake": 0.3},
	"fling": {"up": 0.08, "yaw": 90.0, "pitch": -4.0, "wings": Vector3(0, 0, -6), "wings2": Vector3(0, 0, 14), "arms": Vector3(-14, 14, 52), "hands": Vector3(-30, 0, 20), "chest": Vector3(-10, 0, 0), "neck": Vector3(-6, 0, 0), "head": Vector3(4, 0, 0), "jaw": Vector3(44, 0, 0), "legs": Vector3(16, 0, 14), "tail": Vector3(6, 0, 0), "eyes": 1.25, "flap": 0.1, "s:arm_l": Vector3(1.3, 1.3, 1.3), "s:arm_r": Vector3(1.3, 1.3, 1.3)},
	"wheel": {"up": 0.12, "yaw": -116.0, "pitch": -4.0, "wings": Vector3(0, 0, 4), "wings2": Vector3(0, 0, 14), "arms": Vector3(-14, 14, 60), "hands": Vector3(-30, 0, 20), "chest": Vector3(-12, 0, 0), "neck": Vector3(-8, 0, 0), "head": Vector3(4, 0, 0), "jaw": Vector3(50, 0, 0), "legs": Vector3(20, 0, 16), "tail": Vector3(10, 24, 0), "tail2": Vector3(0, 20, 0), "eyes": 1.25, "flap": 0.1, "s:arm_l": Vector3(1.3, 1.3, 1.3), "s:arm_r": Vector3(1.3, 1.3, 1.3)},
	# The decree: the cloak thrown wide, both claws up; down; the fist; the blow.
	"decree": {"up": 0.1, "pitch": -8.0, "squash": 1.05, "wings": Vector3(0, -6, 12), "wings2": Vector3(0, 0, 14), "arms": Vector3(-104, 0, 58), "hands": Vector3(-20, 0, 0), "chest": Vector3(-14, 0, 0), "neck": Vector3(-6, 0, 0), "head": Vector3(16, 0, 0), "jaw": Vector3(16, 0, 0), "legs": Vector3(16, 0, 6), "tail": Vector3(4, 0, 0), "eyes": 1.25, "flap": 0.08, "s:arm_l": Vector3(1.3, 1.3, 1.3), "s:arm_r": Vector3(1.3, 1.3, 1.3)},
	"obey": {"up": 0.0, "fwd": 0.03, "pitch": 6.0, "squash": 0.95, "wings": Vector3(0, -10, -8), "wings2": Vector3(0, 0, -10), "arms": Vector3(-24, 0, 40), "hands": Vector3(44, 0, 0), "chest": Vector3(14, 0, 0), "neck": Vector3(-6, 0, 0), "head": Vector3(4, 0, 0), "jaw": Vector3(40, 0, 0), "legs": Vector3(10, 0, 10), "tail": Vector3(16, 0, 0), "flap": 0.08, "s:arm_l": Vector3(1.3, 1.3, 1.3), "s:arm_r": Vector3(1.3, 1.3, 1.3)},
	"reach": {"up": 0.05, "yaw": 16.0, "pitch": 2.0, "wings": Vector3(0, 0, 2), "wings2": Vector3(0, 0, 4), "arm_r": Vector3(-48, 16, -10), "hand_r": Vector3(-30, 0, 0), "arm_l": Vector3(26, 0, 30), "chest": Vector3(2, 0, 0), "head": Vector3(8, -8, 0), "neck": Vector3(0, -8, 0), "legs": Vector3(16, 0, 8), "flap": 0.08, "s:arm_r": Vector3(1.45, 1.45, 1.45)},
	"clench": {"up": 0.09, "yaw": -8.0, "pitch": -6.0, "wings": Vector3(0, 0, 8), "wings2": Vector3(0, 0, 10), "arm_r": Vector3(-96, 0, -26), "hand_r": Vector3(-90, 0, 0), "s:hand_r": Vector3(0.8, 0.8, 0.8), "arm_l": Vector3(30, 0, 34), "chest": Vector3(-8, 8, 0), "neck": Vector3(-4, 0, 0), "head": Vector3(6, 0, 0), "jaw": Vector3(26, 0, 0), "legs": Vector3(12, 0, 6), "eyes": 0.7, "flap": 0.08, "shake": 0.5, "s:arm_r": Vector3(1.45, 1.45, 1.45)},
	"doom_up": {"up": 0.16, "fwd": -0.04, "pitch": -14.0, "squash": 1.06, "wings": Vector3(0, 0, 20), "wings2": Vector3(0, 0, 16), "arms": Vector3(-128, 0, 40), "hands": Vector3(-20, 0, 0), "chest": Vector3(-22, 0, 0), "head": Vector3(14, 0, 0), "jaw": Vector3(30, 0, 0), "legs": Vector3(30, 0, 4), "tail": Vector3(-10, 0, 0), "flap": 0.08, "s:arm_l": Vector3(1.35, 1.35, 1.35), "s:arm_r": Vector3(1.35, 1.35, 1.35)},
	"doom": {"up": -0.09, "fwd": 0.12, "pitch": 16.0, "squash": 0.9, "wings": Vector3(0, 16, -18), "wings2": Vector3(0, 0, -20), "arms": Vector3(-40, 0, 10), "hands": Vector3(20, 0, 0), "chest": Vector3(26, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(-20, 0, 0), "jaw": Vector3(50, 0, 0), "legs": Vector3(-10, 0, 14), "tail": Vector3(30, 0, 0), "flap": 0.06, "s:arm_l": Vector3(1.35, 1.35, 1.35), "s:arm_r": Vector3(1.35, 1.35, 1.35)},
	# The plain blows: a rake of the claws from above, a flick of two fingers.
	"rake_in": {"yaw": 16.0, "pitch": -4.0, "wings": Vector3(0, -10, -24), "wings2": Vector3(0, -10, -10), "arm_l": Vector3(-124, 0, 58), "hand_l": Vector3(-20, 0, 0), "arm_r": Vector3(-10, 40, 0), "chest": Vector3(-10, 20, 0), "head": Vector3(12, -8, 0), "legs": Vector3(14, 0, 0), "flap": 0.05, "s:arm_l": Vector3(1.35, 1.35, 1.35)},
	"rake": {"yaw": -16.0, "fwd": 0.1, "pitch": 10.0, "wings": Vector3(0, 10, -10), "wings2": Vector3(0, 0, -10), "arm_l": Vector3(-34, 30, -6), "hand_l": Vector3(20, 0, 0), "arm_r": Vector3(16, 0, -34), "chest": Vector3(16, -24, 0), "head": Vector3(-8, 10, 0), "jaw": Vector3(36, 0, 0), "legs": Vector3(20, 0, 6), "tail": Vector3(10, -20, 0), "flap": 0.06, "s:arm_l": Vector3(1.35, 1.35, 1.35)},
	"flick_in": {"pitch": 0.0, "yaw": -14.0, "wings": Vector3(0, -34, -60), "wings2": Vector3(0, -26, -16), "arm_l": Vector3(-60, -56, 0), "hand_l": Vector3(-80, 0, 0), "arm_r": Vector3(-6, 30, 6), "chest": Vector3(-6, 0, 0), "head": Vector3(14, 10, 6), "legs": Vector3(14, 0, -4), "flap": 0.05, "s:arm_l": Vector3(1.2, 1.2, 1.2)},
	"flick": {"pitch": 4.0, "yaw": 14.0, "wings": Vector3(0, -30, -44), "wings2": Vector3(0, -20, -14), "arm_l": Vector3(-46, 0, 10), "hand_l": Vector3(26, 0, 0), "arm_r": Vector3(-6, 30, 6), "chest": Vector3(6, 0, 0), "head": Vector3(6, -6, 0), "jaw": Vector3(24, 0, 0), "legs": Vector3(18, 0, 0), "flap": 0.05, "s:arm_l": Vector3(1.35, 1.35, 1.35)},
	# It wakes: the cloak bursts open, then one finger for the one who dared.
	"majesty": {"up": 0.12, "pitch": -12.0, "squash": 1.08, "wings": Vector3(0, -8, 6), "wings2": Vector3(0, -4, 18), "arms": Vector3(-40, 0, 66), "hands": Vector3(-40, 0, 0), "chest": Vector3(-12, 0, 0), "neck": Vector3(-8, 0, 0), "head": Vector3(0, 0, 0), "jaw": Vector3(58, 0, 0), "legs": Vector3(14, 0, 14), "tail": Vector3(20, 0, 0), "eyes": 1.3, "shake": 1.0, "sway": 2.0, "flap": 0.1, "s:arm_l": Vector3(1.3, 1.3, 1.3), "s:arm_r": Vector3(1.3, 1.3, 1.3)},
	"accuse": {"up": 0.04, "pitch": 6.0, "yaw": 8.0, "wings": Vector3(0, 0, -6), "wings2": Vector3(0, 0, 0), "arm_r": Vector3(-46, 14, -8), "hand_r": Vector3(12, 0, 0), "arm_l": Vector3(10, 0, 20), "chest": Vector3(6, 6, 0), "neck": Vector3(6, 0, 0), "head": Vector3(10, 0, 0), "jaw": Vector3(16, 0, 0), "legs": Vector3(16, 0, 4), "flap": 0.08, "s:arm_r": Vector3(1.45, 1.45, 1.45)},
	# At rest (laid over the cloak): it looks over its claws; it beckons.
	"admire": {"arm_r": Vector3(-104, 0, 0), "hand_r": Vector3(-50, 0, 0), "head": Vector3(4, -14, -8), "neck": Vector3(0, -10, 0), "eyes": 0.6, "s:arm_r": Vector3(1.2, 1.2, 1.2)},
	"admire2": {"arm_r": Vector3(-104, 20, 0), "hand_r": Vector3(-10, 60, 0), "head": Vector3(4, -14, 8), "neck": Vector3(0, -10, 0), "eyes": 0.45, "s:arm_r": Vector3(1.2, 1.2, 1.2)},
	"beckon": {"arm_l": Vector3(-76, 40, 10), "hand_l": Vector3(20, 0, 0), "head": Vector3(-8, 8, 6), "chest": Vector3(-4, 0, 0), "jaw": Vector3(8, 0, 0), "s:arm_l": Vector3(1.25, 1.25, 1.25)},
	"beckon2": {"arm_l": Vector3(-86, 40, 10), "hand_l": Vector3(-84, 0, 0), "head": Vector3(-12, 8, 8), "chest": Vector3(-6, 0, 0), "jaw": Vector3(14, 0, 0), "s:arm_l": Vector3(1.25, 1.25, 1.25)},
	# The fall: hands to the heart, the wings flung out once more, then the king kneels.
	"heart": {"pitch": 12.0, "up": 0.02, "wings": Vector3(0, -20, -40), "wings2": Vector3(0, -20, -10), "arms": Vector3(-46, -74, 0), "hands": Vector3(-50, 0, 0), "chest": Vector3(18, 0, 0), "neck": Vector3(10, 0, 0), "head": Vector3(10, 0, 0), "jaw": Vector3(30, 0, 0), "eyes": 1.3, "shake": 1.0, "flap": 0.05},
	"undone": {"up": 0.12, "pitch": -20.0, "wings": Vector3(0, 0, 20), "wings2": Vector3(0, 0, 24), "arms": Vector3(-20, 0, 86), "hands": Vector3(-20, 0, 0), "chest": Vector3(-20, 0, 0), "neck": Vector3(-22, 0, 0), "head": Vector3(-12, 0, 0), "jaw": Vector3(60, 0, 0), "legs": Vector3(20, 0, 10), "eyes": 1.3, "shake": 1.0, "flap": 0.05},
	"kneel": {"up": -0.2, "pitch": 14.0, "wings": Vector3(0, -10, -40), "wings2": Vector3(0, 0, -30), "arms": Vector3(-20, 0, 20), "hands": Vector3(20, 0, 0), "chest": Vector3(20, 0, 0), "neck": Vector3(20, 0, 0), "head": Vector3(10, 0, 0), "legs": Vector3(-70, 0, 14), "tail": Vector3(30, 0, 0), "eyes": 0.5, "flap": 0.0},
	"bowed": {"up": -0.2, "fwd": 0.04, "pitch": 40.0, "wings": Vector3(0, -30, -60), "wings2": Vector3(0, -10, -30), "arms": Vector3(-60, 0, 26), "hands": Vector3(-20, 0, 0), "chest": Vector3(20, 0, 0), "neck": Vector3(14, 0, 10), "head": Vector3(16, 0, 12), "legs": Vector3(-60, 0, 20), "tail": Vector3(20, 0, 0), "eyes": 0.08, "flap": 0.0, "sway": 0.2},
}


func poses() -> Dictionary:
	return POSES


## Everything starts and ends wrapped in the cloak, which is also how live() leaves it.
func acts() -> Dictionary:
	return {
		"inferno_spiral": {"windup": [["cloak", 0.001], ["shroud", 0.36], ["summon", 0.64, BACK]], "release": [["point", 0.07, OUT], ["pointed", 1.37, LINE], [POSES.pointed.merged({"yaw": 19.0}, true), 0.001], [POSES.pointed.merged({"yaw": 19.0}, true), 0.25], ["cloak", 0.55], ["rest", 0.001]]},
		"inferno_twin": {"windup": [["cloak", 0.001], ["cross", 0.7], ["cross", 0.3]], "release": [["fling", 0.07, OUT], ["wheel", 0.96, LINE], ["wheel", 0.3], ["cloak", 0.6], ["rest", 0.001]]},
		"abyss_dragon:ult": {"windup": [["cloak", 0.001], ["shroud", 0.42], ["decree", 0.58, BACK]], "release": [["obey", 0.1, IN], ["obey", 0.36], ["reach", 0.32], ["clench", 0.12, IN], ["clench", 0.3], ["doom_up", 0.32, OUT], ["doom", 0.1, IN], ["doom", 0.45], ["cloak", 0.6], ["rest", 0.001]]},
		"attack": [
			{"windup": [["cloak", 0.001], ["rake_in", 1.0, OUT]], "release": [["rake", 0.1, IN], ["rake", 0.2], ["cloak", 0.4], ["rest", 0.001]]},
			{"windup": [["cloak", 0.001], ["flick_in", 1.0]], "release": [["flick", 0.07, IN], ["flick", 0.25], ["cloak", 0.4], ["rest", 0.001]]},
		],
		"roar": {"play": [["cloak", 0.001], ["shroud", 0.3], ["majesty", 0.16, BACK], ["majesty", 0.7], ["accuse", 0.2, OUT], ["accuse", 0.28], ["cloak", 0.34], ["rest", 0.001]]},
		"fidget": [
			{"play": [["admire", 0.6], ["admire", 0.4], ["admire2", 0.5], ["admire2", 0.5], ["rest", 0.6]]},
			{"play": [["beckon", 0.5], ["beckon2", 0.25], ["beckon", 0.25], ["beckon2", 0.25], ["beckon2", 0.3], ["rest", 0.5]]},
		],
		"die": {"play": [["cloak", 0.001], ["heart", 0.2, OUT], ["heart", 0.12], ["undone", 0.14, OUT], ["undone", 0.14], ["kneel", 0.28, IN], ["bowed", 0.3], ["bowed", 0.3]]},
		"rear": {"windup": [["cloak", 0.001], ["shroud", 0.4], ["summon", 0.6, BACK]], "release": [["reach", 0.1, OUT], ["reach", 0.3], ["cloak", 0.4], ["rest", 0.001]]},
		"crouch": {"windup": [["cloak", 0.001], ["cross", 1.0]], "release": [["majesty", 0.1, OUT], ["majesty", 0.3], ["cloak", 0.4], ["rest", 0.001]]},
		"raise": {"windup": [["cloak", 0.001], ["decree", 1.0]], "release": [["doom", 0.12, IN], ["doom", 0.3], ["cloak", 0.4], ["rest", 0.001]]},
	}


func moves() -> Dictionary:
	return {"abyss_dragon:ult": {"th": "ราชโองการเปิดประตูอเวจี", "style": "fire", "slow": 0.0, "color": Color("ff3a3a")}}


## The gates round the hero (there is room between them), the claw where the hero stood,
## the king's own cut from his feet outward.
func plan(_key: String, o: Vector3, f: Vector3, h: Vector3, _heading: Vector3, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in 6:
		out.append(BossAttack._shot(h + f.rotated(Vector3.UP, TAU * (float(i) + 0.5) / 6.0) * 4.8, 1.6, 1.6 + 0.04 * float(i), 1.2, 0))
	out.append(BossAttack._shot(h, 2.6, 2.5, 1.35, 1))
	for i in 3:
		out.append(BossAttack._shot(o + f * (2.8 + 2.6 * float(i)), 1.5, 3.2 + 0.13 * float(i), 1.4, 2))
	return out


## It does not flap: it hangs in the air in its cloak, breathing; on its way it lets the
## cloak trail behind and leans its brow at the enemy.
func live(v: ToonMonsterVisual, out: Dictionary, walk: float, run: float, beat: float) -> void:
	var how := pose("cloak", v._bone)
	for key: String in how:
		out[key] = how[key]
	var t := v._breath
	var open := walk * (0.7 + 0.3 * run)
	out["up"] = -sin(t * 2.1) * 0.02 + sin(t * 1.2) * 0.012
	out["roll"] = -sin(t * 1.1) * 0.04 + sin(beat * 0.5) * 0.05 * walk
	out["pitch"] = float(how.pitch) + 0.06 * run
	var wing := Quaternion(Vector3.BACK, -sin(t * 9.0 + v._clock * 3.0 * walk) * 0.42)
	var tip := Quaternion(Vector3.BACK, -sin(t * 9.0 + v._clock * 3.0 * walk - 0.9) * 0.336)
	var breath := sin(t * 1.2) * 0.03
	for side: float in [1.0, -1.0]:
		var tag := "_l" if side > 0.0 else "_r"
		var fold := (how["wing" + tag] as Vector3).lerp(Vector3(0, 0.9 * side, -0.5 * side), open) + Vector3(0, 0, breath * side)
		out["wing" + tag] = ((wing if side > 0.0 else wing.inverse()) * Quaternion.from_euler(fold)).get_euler()
		out["wing2" + tag] = ((tip if side > 0.0 else tip.inverse()) * Quaternion.from_euler((how["wing2" + tag] as Vector3) * (1.0 - open))).get_euler()
	out["head"] = (how.head as Vector3) + Vector3(-0.1 * walk, 0, 0)
	out["arm_l"] = (how.arm_l as Vector3) + Vector3(0.5 * walk, 0, 0.2 * walk)
	out["arm_r"] = (how.arm_r as Vector3) + Vector3(0.5 * walk, 0, -0.2 * walk)


# ---------------------------------------------------------------------------
# What obeys it
# ---------------------------------------------------------------------------

## The ground's own jaw: a ring of black fangs closing on a black and red fire.
static func _maw() -> ArrayMesh:
	return BossProps.mesh("abyss_dragon_maw", func(b: BossProps.Build) -> void:
		for i in 9:
			var a := TAU * float(i) / 9.0
			var way := Vector3(cos(a), 0, sin(a))
			var tall := 1.1 if i % 3 == 0 else 0.78
			b.limb([way * 0.92 + Vector3(0, -0.1, 0), way * 1.0 + Vector3(0, tall * 0.5, 0)], 0.17, 0.13, BLACK, HIDE, 5)
			b.limb([way * 1.0 + Vector3(0, tall * 0.5, 0), way * 0.86 + Vector3(0, tall * 0.85, 0), way * 0.58 + Vector3(0, tall, 0)], 0.13, 0.0, HIDE, BONE, 5))


## Hell's fire: tongues that wind as they rise, black outside, lit within.
static func _hellfire() -> ArrayMesh:
	return BossProps.mesh("abyss_dragon_hellfire", func(b: BossProps.Build) -> void:
		b.disc(0.0, 0.92, Color(HOT, 0.95), Color(BLOOD, 0.8), 14, 0.06)
		for i in 8:
			var lit := i >= 5
			var turn := TAU * float(i) / 3.0 + 0.6 if lit else TAU * float(i) / 5.0
			var tall := 0.4 + 0.3 * float(i) if lit else 1.5 + 0.3 * float(i % 2)
			var line: Array = []
			for k in 5:
				var u := float(k) / 4.0
				line.append(Vector3(cos(turn), 0, sin(turn)) * (0.2 if lit else 0.4) + Vector3(cos(turn + u * 3.6), 0, sin(turn + u * 3.6)) * 0.55 * u * (1.2 - u) + Vector3(0, tall * u, 0))
			b.limb(line, 0.21, 0.0, BLOOD if lit else BLACK, HOT if lit else BLOOD, 5))


## The twin fires: two ropes of flame, one black and one red, wound about a white-hot core.
static func _pyre() -> ArrayMesh:
	return BossProps.mesh("abyss_dragon_pyre", func(b: BossProps.Build) -> void:
		b.disc(0.0, 0.98, Color(HOT, 0.9), Color(BLOOD, 0.35), 16, 0.06)
		b.limb([Vector3.ZERO, Vector3(0, 1.3, 0), Vector3(0, 2.7, 0)], 0.17, 0.0, HOT, EMBER, 6)
		for k in 2:
			var line: Array = []
			for i in 15:
				var u := float(i) / 14.0
				var a := TAU * 1.5 * u + PI * float(k)
				line.append(Vector3(cos(a), 0, sin(a)) * lerpf(0.62, 0.06, pow(u, 1.3)) + Vector3(0, 2.9 * u, 0))
			b.limb(line.slice(0, 5), 0.12, 0.29, BLACK if k == 0 else BLOOD, HIDE if k == 0 else BLOOD.lerp(EMBER, 0.4), 5)
			b.limb(line.slice(4), 0.29, 0.0, HIDE if k == 0 else BLOOD.lerp(EMBER, 0.4), BLOOD if k == 0 else HOT, 5)
			for i in 4:
				# Licks torn off the outside of the rope.
				var p: Vector3 = line[2 + i * 2]
				b.limb([p, p + p * Vector3(0.22, 0, 0.22) + Vector3(0, 0.22, 0), p + p * Vector3(0.18, 0, 0.18) + Vector3(0, 0.55, 0)], 0.12, 0.0, BLACK if k == 0 else EMBER, BLOOD if k == 0 else HOT, 4))


## A gate of hell, facing +Z: two black posts, a horned lintel shod with gold.
static func _gate() -> ArrayMesh:
	return BossProps.mesh("abyss_dragon_gate", func(b: BossProps.Build) -> void:
		for side: float in [-1.0, 1.0]:
			b.shard(Vector3(side * 0.78, -0.1, 0), 0.24, 2.7, BLACK, HIDE, Vector3(side * -0.1, 0, 0), 6, 0.86)
			b.ball(Vector3(side * 0.77, 0.12, 0), Vector3(0.33, 0.2, 0.33), Color("8c481c"), GOLD, 7, 3)
			b.ball(Vector3(side * 0.7, 1.86, 0), Vector3(0.3, 0.16, 0.3), Color("8c481c"), GOLD, 7, 3)
			b.limb([Vector3(side * 0.6, 2.1, 0), Vector3(side * 1.05, 2.4, 0), Vector3(side * 1.22, 2.85, 0), Vector3(side * 1.0, 3.3, 0)], 0.17, 0.0, HIDE, BONE, 6)
		b.limb([Vector3(-0.8, 2.06, 0), Vector3(0, 2.36, 0), Vector3(0.8, 2.06, 0)], 0.2, 0.2, BLACK, HIDE, 6)
		b.shard(Vector3(0, 2.3, 0.05), 0.2, 0.7, GOLD, HOT, Vector3.ZERO, 5, 0.4))


## The fire that stands in a gate.
static func _veil() -> ArrayMesh:
	return BossProps.mesh("abyss_dragon_veil", func(b: BossProps.Build) -> void:
		for i in 6:
			var x := (float(i) - 2.5) * 0.23
			b.leaf(Vector3(x, 0, 0), Vector3(x * 0.8, 2.15 - absf(x) * 0.5, 0), Vector3(0.44, 0, 0.0), Color(HOT, 0.95), Color(BLOOD, 0.75), 0.35)
		b.disc(0.0, 1.0, Color(EMBER, 0.85), Color(BLOOD, 0.0), 16, 0.06))


## The claw under the hero: five fingers as thick as trees, ring of gold on each.
static func _claw() -> ArrayMesh:
	return BossProps.mesh("abyss_dragon_claw", func(b: BossProps.Build) -> void:
		for i in 5:
			var a := TAU * float(i) / 5.0 + 0.3
			var way := Vector3(cos(a), 0, sin(a))
			b.limb([way * 0.86 + Vector3(0, -0.15, 0), way * 1.02 + Vector3(0, 0.5, 0), way * 0.94 + Vector3(0, 1.0, 0)], 0.21, 0.17, BLACK, HIDE, 6)
			b.ball(way * 0.94 + Vector3(0, 1.0, 0), Vector3(0.22, 0.13, 0.22), Color("8c481c"), GOLD, 6, 3)
			b.limb([way * 0.94 + Vector3(0, 1.02, 0), way * 0.66 + Vector3(0, 1.42, 0), way * 0.16 + Vector3(0, 1.5, 0)], 0.17, 0.0, HIDE, BONE, 6))


## A blade of black fire, edged with embers: the king's cut, and his halo.
static func _blade_into(b: BossProps.Build, tall: float) -> void:
	b.shard(Vector3.ZERO, 0.17, tall, BLACK, BLOOD, Vector3.ZERO, 4, 0.55)
	for side: float in [-1.0, 1.0]:
		b.limb([Vector3(side * 0.12, tall * 0.12, 0), Vector3(side * 0.32, tall * 0.42, 0), Vector3(side * 0.2, tall * 0.74, 0)], 0.1, 0.0, BLOOD, HOT, 4)


static func _blades() -> ArrayMesh:
	return BossProps.mesh("abyss_dragon_blades", func(b: BossProps.Build) -> void:
		for i in 5:
			var x := (float(i) - 2.0) * 0.42
			b.at = Transform3D(Basis(Vector3.BACK, -x * 0.42) * Basis(Vector3.RIGHT, 0.28), Vector3(x, -0.05, 0.16 * float(i % 2)))
			_blade_into(b, 2.3 - absf(x) * 0.9))


static func _halo() -> ArrayMesh:
	return BossProps.mesh("abyss_dragon_halo", func(b: BossProps.Build) -> void:
		for i in 11:
			var a := (float(i) - 5.0) * 0.36
			b.at = Transform3D(Basis(Vector3.BACK, -a), Vector3(sin(a), cos(a), 0) * 0.62)
			_blade_into(b, 1.15 if i % 2 == 1 else 0.8))


## The leash between a claw and what it calls up (+Z, one metre): cords of black and red
## fire twisted together.
static func _leash() -> ArrayMesh:
	return BossProps.mesh("abyss_dragon_leash", func(b: BossProps.Build) -> void:
		for k in 3:
			var line: Array = []
			for i in 19:
				var u := float(i) / 18.0
				var a := TAU * 3.0 * u + TAU * float(k) / 3.0
				line.append(Vector3(cos(a), sin(a), 0) * 0.13 * sin(PI * minf(u * 1.05, 1.0)) + Vector3(0, 0.42 * sin(PI * u), u))
			b.limb(line, [0.07, 0.07, 0.035][k], [0.09, 0.09, 0.045][k], [BLACK, BLOOD, HOT][k], [BLOOD, EMBER, HOT][k], 4))


## Holds a leash from [param hand] to a point led along [param spots] for [param secs].
static func _lead(parent: Node3D, v: ToonMonsterVisual, hand: String, spots: Array, secs: float) -> void:
	var rope := BossProps.put(parent, _leash(), Vector3.ZERO, {"world": true, "mat": BossProps.glow()})
	var t := rope.create_tween()
	t.tween_method(func(u: float) -> void:
		if not is_instance_valid(v) or not v.is_inside_tree():
			rope.hide()
			return
		var along := clampf(u * 1.1, 0.0, 1.0) * float(spots.size() - 1)
		var i := mini(int(along), maxi(spots.size() - 2, 0))
		var goal: Vector3 = (spots[i] as Vector3).lerp(spots[mini(i + 1, spots.size() - 1)], along - float(i)) + Vector3(0, 0.2, 0)
		var from := v.bone_at(hand, Vector3(0, 0, 0.03))
		var way := goal - from
		var wide := 1.7 * minf(u * 10.0, 1.0) * (1.0 - smoothstep(0.9, 1.0, u)) + 0.02
		rope.global_transform = Transform3D(Basis.looking_at(-way.normalized(), Vector3.UP) * Basis.from_scale(Vector3(wide, wide, way.length())), from), 0.0, 1.0, secs)
	t.tween_callback(rope.queue_free)


## The halo of a king: blades fanned out behind his shoulders, for [param secs].
static func _throne(parent: Node3D, v: ToonMonsterVisual, wait: float, secs: float) -> void:
	var halo := BossProps.put(parent, _halo(), Vector3.ZERO, {"world": true})
	var full := v.height * 0.4
	halo.scale = Vector3.ONE * 0.01
	var t := halo.create_tween()
	t.tween_interval(wait)
	t.tween_method(func(at: float) -> void:
		halo.visible = is_instance_valid(v) and v.is_inside_tree() and v.act_key != "die"
		if not halo.visible:
			return
		var wide := eased(at / 0.5, BACK) * (1.0 - smoothstep(secs - 0.3, secs, at))
		halo.global_transform = Transform3D(v.global_basis * Basis.from_scale(Vector3.ONE * maxf(full * wide, 0.01)), v.bone_at("neck") - v.global_basis.z * v.height * 0.13), 0.0, secs, secs)
	t.tween_callback(halo.queue_free)


func windup(cast: BossCast) -> void:
	var v := cast.mob.visual as ToonMonsterVisual
	var grow := cast.windup * 0.8
	match cast.key:
		"inferno_spiral":
			BossProps.follow(cast, _hellfire(), func() -> Vector3: return v.bone_at("hand_r", Vector3(0, 0.03, 0.05)), {"size": v.height * 0.1, "rise": grow, "spin": 2.0, "mat": BossProps.glow()})
		"inferno_twin":
			for hand: String in ["hand_l", "hand_r"]:
				BossProps.follow(cast, _hellfire(), func() -> Vector3: return v.bone_at(hand, Vector3(0, 0.03, 0.04)), {"size": v.height * 0.08, "rise": grow, "spin": 2.0, "mat": BossProps.glow()})
		"abyss_dragon:ult":
			_throne(cast, v, 0.25, cast.windup + 0.2)


func release(cast: BossCast) -> bool:
	var parent := cast.mob.get_parent() as Node3D
	var v := cast.mob.visual as ToonMonsterVisual
	var spots: Array = cast.shots.map(func(s: Dictionary) -> Vector3: return s.pos)
	match cast.key:
		"inferno_spiral":
			_lead(parent, v, "hand_r", spots, 1.5)
		"inferno_twin":
			_lead(parent, v, "hand_r", spots.slice(0, 5), 1.08)
			_lead(parent, v, "hand_l", spots.slice(5), 1.08)
		"abyss_dragon:ult":
			VfxKit.shockwave(parent, cast.mob.global_position * Vector3(1, 0, 1) + Vector3(0, 0.1, 0), BLOOD, v.height * 0.5)
	for held in cast.get_children():
		if held is MeshInstance3D:
			held.create_tween().tween_property(held, "scale", Vector3.ONE * 0.02, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	return true


func strike(parent: Node3D, key: String, shot: Dictionary, i: int, mob: Mob) -> bool:
	var pos: Vector3 = shot.pos
	var r: float = shot.r
	var out := (pos - mob.global_position) * Vector3(1, 0, 1)
	var yaw := atan2(out.x, out.z)
	var glow := BossProps.glow()
	match key:
		"inferno_spiral":
			BossProps.pop(parent, _maw(), pos, {"size": r, "yaw": yaw + float(i), "hold": 0.8, "rise": 0.12, "sink": 0.4})
			BossProps.pop(parent, _hellfire(), pos, {"size": r * 0.86, "yaw": yaw, "hold": 0.55, "rise": 0.2, "sink": 0.4, "spin": 0.5, "mat": glow})
		"inferno_twin":
			BossProps.pop(parent, _pyre(), pos, {"size": r * Vector3(0.98, 1.05, 0.98), "yaw": yaw, "hold": 0.6, "rise": 0.2, "sink": 0.4, "spin": -0.8 if i < 5 else 0.8, "mat": glow})
		"abyss_dragon:ult":
			if i < 6:
				var turn := mob.visual.rotation.y + TAU * (float(i) + 0.5) / 6.0 + PI
				BossProps.pop(parent, _gate(), pos, {"size": r * Vector3(1.0, 0.78, 1.0), "yaw": turn, "hold": 1.35, "rise": 0.2, "sink": 0.4})
				BossProps.pop(parent, _veil(), pos, {"size": r * Vector3(1.0, 0.78, 1.0), "yaw": turn, "hold": 1.3, "rise": 0.3, "sink": 0.35, "mat": glow})
			elif i == 6:
				# It comes up open and shuts as the king makes his fist.
				var claw := BossProps.pop(parent, _claw(), pos, {"size": r * 1.12, "yaw": yaw, "hold": 0.5, "rise": 0.12, "sink": 0.4, "must": true})
				var t := claw.create_tween()
				t.tween_interval(0.2)
				t.tween_property(claw, "scale", r * Vector3(0.74, 1.2, 0.74), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				BossProps.pop(parent, _hellfire(), pos, {"size": r * 0.9, "hold": 0.4, "rise": 0.25, "sink": 0.35, "spin": 0.6, "mat": glow})
				VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), BLOOD, r * 1.1)
			else:
				BossProps.pop(parent, _blades(), pos, {"size": r * 1.0, "yaw": yaw, "hold": 0.5, "rise": 0.12, "sink": 0.4})
		_:
			return false
	return true


func blow(mob: Mob, at: Vector3) -> void:
	var away := (at - mob.global_position) * Vector3(1, 0, 1)
	BossProps.pop(mob.get_parent(), _hellfire(), at * Vector3(1, 0, 1), {"size": 0.8, "hold": 0.12, "sink": 0.25, "delay": clampf(away.length() / 13.0, 0.15, 0.6), "mat": BossProps.glow()})


## The halo opens behind the open wings, and fires stand up on either hand like the lamps of
## a throne: two, then four, then six.
func roar(mob: Mob, phase: int) -> void:
	var v := mob.visual as ToonMonsterVisual
	_throne(mob.get_parent(), v, 0.3, 1.45)
	for i in 2 * (phase + 1):
		var way := Vector3.BACK.rotated(Vector3.UP, v.rotation.y + (1.25 + 0.55 * float(i >> 1)) * (1.0 if i % 2 == 0 else -1.0))
		BossProps.pop(mob.get_parent(), _pyre(), mob.global_position * Vector3(1, 0, 1) + way * (4.2 + 0.4 * float(i >> 1)), {"size": 1.25, "delay": 0.3 + 0.12 * float(i >> 1), "rise": 0.22, "hold": 0.85, "sink": 0.35, "spin": 1.2 if i % 2 == 0 else -1.2, "mat": BossProps.glow()})
