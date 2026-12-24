class_name FoxMoves
extends RefCounted
## The nine-tailed fox's moves as shapes on the ground, shared by the fight (FoxRaid: who is
## hit, where the world players run), the warning and the art (FoxFx).
## A shape: {type, c, at, ...} with `at` the seconds after the first blow that it lands:
##   circle {c, r} · fan {c, dir, r, half} (half angle, radians) · line {c, dir, len, w} ·
##   outside {c, r, safe: [[Vector3, r], ...]} (everything inside r except the safe circles)

## kind -> [Thai name, seconds of warning, share of the victim's max HP].
const MOVES := {
	"claw": ["กรงเล็บฉีกจันทร์", 1.5, 0.55],
	"tails": ["เก้าหางฟาดพสุธา", 2.0, 0.75],
	"rain": ["ฝนเพลิงจิ้งจอก", 1.8, 0.45],
	"beam": ["ลำแสงเก้าหางล้างผลาญ", 2.4, 1.0],
	"spirits": ["ปลุกวิญญาณจิ้งจอก", 2.0, 0.0],
	"moon": ["จันทร์สีเลือดล้างภพ", 5.0, 2.5],
}
const CLAW_R := 17.0
const CLAW_HALF := 0.95
const TAIL_LEN := 34.0
const TAIL_W := 4.0
const TAIL_STEP := 0.12
const RAIN_N := 14
const RAIN_R := 4.2
const RAIN_STEP := 0.14
const BEAM_LEN := 62.0
const BEAM_W := 10.0
const SPIRITS := 6
const MOON_R := 60.0
const MOON_SAFE := 4
const MOON_SAFE_R := 6.5
const MOON_SAFE_AT := 21.0
const SPIRIT_AT := 23.0

## Its health at the start of each phase (1: the first roar and moon, 2: the second, 3: the
## last rage), and what each phase (0 to 3) does: the order of its moves, the seconds of
## rest between two, the warning's length and the blow's strength against the table above.
const PHASES := [0.66, 0.33, 0.15]
const CYCLES := [
	["claw", "rain", "tails", "claw", "beam", "rain", "spirits"],
	["rain", "claw", "beam", "tails", "spirits", "rain", "claw", "beam"],
	["beam", "tails", "rain", "claw", "spirits", "tails", "beam", "rain"],
	["claw", "rain", "beam", "tails", "rain", "claw", "beam", "spirits"],
]
const REST := [3.2, 2.5, 1.9, 1.1]
const HASTE := [1.0, 0.94, 0.88, 0.8]
const FURY := [1.0, 1.06, 1.12, 1.25]
## How many blows of one move can land on the same body (the tails' strips cross at the
## fox's feet, the fire falls where people crowd).
const MOST_HITS := {"rain": 2}


static func title(kind: String) -> String:
	return String(MOVES[kind][0])


static func lead(kind: String) -> float:
	return float(MOVES[kind][1])


static func share(kind: String) -> float:
	return float(MOVES[kind][2])


## The shapes of `kind` cast by the fox at `at`, facing `dir`, with `targets` the fighters'
## places (the rain falls on them first).
static func plan(kind: String, at: Vector3, dir: Vector3, targets: Array, rng: RandomNumberGenerator) -> Array:
	var c := Vector3(at.x, 0, at.z)
	var d := Vector3(dir.x, 0, dir.z).normalized() if Vector2(dir.x, dir.z).length() > 0.01 else Vector3.BACK
	var out: Array = []
	match kind:
		"claw":
			out.append({"type": "fan", "c": c, "dir": d, "r": CLAW_R, "half": CLAW_HALF, "at": 0.0})
		"tails":
			# Nine strips fanned round the front, one tail after the other from its right (the viewer's left) over.
			for i in 9:
				out.append({"type": "line", "c": c, "dir": d.rotated(Vector3.UP, (float(i) - 4.0) * TAU / 13.0), "len": TAIL_LEN, "w": TAIL_W, "at": float(i) * TAIL_STEP})
		"rain":
			for i in RAIN_N:
				var spot := c + Vector3.BACK.rotated(Vector3.UP, rng.randf() * TAU) * rng.randf_range(8.0, 26.0)
				if i < targets.size():
					spot = targets[i]
				out.append({"type": "circle", "c": Vector3(spot.x, 0, spot.z), "r": RAIN_R, "at": float(i) * RAIN_STEP})
		"beam":
			out.append({"type": "line", "c": c, "dir": d, "len": BEAM_LEN, "w": BEAM_W, "at": 0.0})
		"spirits":
			for i in SPIRITS:
				out.append({"type": "circle", "c": c + d.rotated(Vector3.UP, TAU * float(i) / float(SPIRITS)) * SPIRIT_AT, "r": 2.0, "at": float(i) * 0.1})
		"moon":
			var safe: Array = []
			# Two of them always before it, on the gate's side.
			var turn := TAU / 8.0 + rng.randf_range(-0.35, 0.35)
			for i in MOON_SAFE:
				safe.append([c + Vector3.BACK.rotated(Vector3.UP, turn + TAU * float(i) / float(MOON_SAFE)) * MOON_SAFE_AT, MOON_SAFE_R])
			out.append({"type": "outside", "c": c, "r": MOON_R, "safe": safe, "at": 0.0})
	return out


## The phase a fox with this share of its health left is in.
static func phase_at(ratio: float) -> int:
	var n := 0
	for at in PHASES:
		if ratio < float(at):
			n += 1
	return n


## The `n`th move of phase `phase`.
static func pick(phase: int, n: int) -> String:
	var cycle: Array = CYCLES[clampi(phase, 0, CYCLES.size() - 1)]
	return String(cycle[posmod(n, cycle.size())])


static func most_hits(kind: String) -> int:
	return int(MOST_HITS.get(kind, 1))


## The seconds from the first blow to the last.
static func span(shapes: Array) -> float:
	var last := 0.0
	for s in shapes:
		last = maxf(last, float(s.at))
	return last


## Whether someone standing at `p` is hit by `shape`.
static func hits(shape: Dictionary, p: Vector3) -> bool:
	return near(shape, p, 0.0)


## Whether `p` is in `shape` or within `margin` metres of its edge (who wants to be sure).
static func near(shape: Dictionary, p: Vector3, margin: float) -> bool:
	var c: Vector3 = shape.c
	var d := Vector2(p.x - c.x, p.z - c.z)
	match String(shape.type):
		"circle":
			return d.length() <= float(shape.r) + margin
		"fan":
			var f: Vector3 = shape.dir
			var far := d.length()
			return far <= float(shape.r) + margin and (far < 0.5 or absf(d.angle_to(Vector2(f.x, f.z))) <= float(shape.half) + margin / maxf(far, 1.0))
		"line":
			var l: Vector3 = shape.dir
			var along := d.dot(Vector2(l.x, l.z))
			return along >= -margin and along <= float(shape.len) + margin and absf(d.cross(Vector2(l.x, l.z))) <= float(shape.w) * 0.5 + margin
		"outside":
			if d.length() > float(shape.r) + margin:
				return false
			for s in shape.safe:
				if Vector2(p.x - (s[0] as Vector3).x, p.z - (s[0] as Vector3).z).length() <= float(s[1]) - margin:
					return false
			return true
	return false
