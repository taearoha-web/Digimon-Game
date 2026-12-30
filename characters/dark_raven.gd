class_name DarkRaven
extends Node3D
## The Dark Lord's raven. It perches upright on the Lord's raised left forearm,
## wings folded, turning its head to watch the field, and on command (the raven
## button on the HUD for the hero; always for an AI Lord in a fight) flies off and
## hunts on its own: it circles on spread wings, banking, folds them into a stoop,
## throws its talons forward and strikes (LordSkillArt.raven_peck), then climbs
## away to circle again. With nothing to fight, or called back, it flies home and
## flares its wings to land on the arm.
##
## Three ways to hunt (the mode button on the HUD, remembered with the character):
##   SINGLE (เดี่ยว)  the Lord's own target, one hard strike at a time
##   GROUP (หมู่)     the Lord's own target, every strike tearing into all the
##                    monsters around it
##   AUTO (ออโต้)     picks its own prey (the nearest monster) and strikes the
##                    pack when three or more stand together, else one alone
##
## The owner (Hero, Companion / FieldPlayer, or a Rival / GuildFighter, whose raven
## only perches) provides:
##   visual: HeroVisual or RivalVisual (perch_point(), equip, dressed)
##   raven_target() -> Mob             the monster to go for (by mode), or null
##   raven_strike(mob, group)          one strike (damage, credit)
## Built from simple shapes in code, one material per colour: blue-black plumage
## with a violet sheen, glowing red eyes under dark brows, a heavy black beak,
## shaggy throat feathers, a wedge-shaped tail, dark feet with black talons and a
## gold band and crimson jess on one leg.
##
## The bird grows grander with the Lord's scepter (Look, from the worn weapon, and
## rebuilt whenever the owner re-dresses):
##   Lv.10-40 scepters      the blue-black raven above
##   Lv.50-90 scepters      plumage in the scepter's theme: ember-red edges and
##                          flickering flame tips (fire dragon), frost-blue tips and
##                          ice crystals (ice), violet sheen in drifting smoke
##                          (shadow), pale gold edges and plumes (holy), electric
##                          glints crackling on the wings (thunder)
##   Lv.100 scepter         bigger and glossy, with a small gold crown
##   star scepters          glowing tips in the star set's colours and stardust
##                          trailing from the tail, more of both per star tier
##   divine scepter         the emperor raven: black-and-gold wings, violet fire in
##                          the eyes, a gold ring floating over the head
##   set scepter (250★)     the Abyss Emperor raven (อีกาจักรพรรดิอเวจี), 1.55x the
##                          emperor (wingspan ~1.8x): obsidian plumage edged in the set's emerald,
##                          seven long luminous primaries on each wing with an
##                          emerald afterimage trailing the beat, a crown of abyss
##                          horns round a hellfire gem, emerald eyes, a long tail
##                          with three flowing ribbons, a turning rune ring with
##                          floating shards, drifting emerald motes and (desktop,
##                          high quality, budget) a soft emerald light. It perches a
##                          little further out on the arm and circles wider and
##                          higher, and its strikes burst in emerald (LordSkillArt).
##   Dragon God scepter     the Dragon God raven (อีกาเทพมังกรอเวจี), the set raven's size and
##   (คทาเทพมังกรอเวจี)      flight dressed in the scepter's jade and gold (DragonGearData):
##                          jade plumage with glowing jade vanes and gold-tipped primaries,
##                          gold-rimmed jade scales down the breast, a gold dorsal ridge,
##                          branching gold dragon horns, a jade mane and two long gold
##                          whiskers on the head, eyes in the class's glow, a tail of two
##                          trailing dragon whiskers round a jade fin streamer, a dragon
##                          pearl circling it, the scepter's breath (DragonGearArt's jade
##                          wisp shell) round its body, jade-and-gold motes, a jade
##                          afterimage of the wingbeat and (budget) a soft jade light; its
##                          strikes burst in jade and gold (LordSkillArt.JADE).
## The glow, the moving extras and the stardust follow the graphics quality (none
## on the lowest, or while memory is tight; the stardust is one draw surface that
## counts as a VfxBudget decoration); the colours and shapes stay at every quality.

enum State { PERCH, FLY, RETURN }
enum Mode { SINGLE, GROUP, AUTO }

const MODE_NAMES := ["เดี่ยว", "หมู่", "ออโต้"]
const SIZE := 0.56
const SPEED := 13.0
const STRIKE_EVERY := 0.85
const LEASH := 22.0
## A group strike reaches every monster this close to the one it dives on.
const GROUP_RADIUS := 3.2
const VIOLET := Color("8a4dff")
## The bird's look, from the owner's weapon (look_for).
enum Look { PLAIN, FIRE, ICE, SHADOW, HOLY, THUNDER, CROWN, STAR_50, STAR_100, STAR_150, STAR_200, DIVINE, ABYSS, DRAGON }
const LOOK_NAMES := ["อีกาทมิฬ", "อีกามังกรเพลิง", "อีกาน้ำแข็ง", "อีกาเงามืด", "อีกาศักดิ์สิทธิ์", "อีกาสายฟ้า",
	"ราชาอีกา", "อีกาดารา ★50", "อีกาดารา ★100", "อีกาดารา ★150", "อีกาดารา ★200", "จักรพรรดิอีกาทมิฬ", "อีกาจักรพรรดิอเวจี", "อีกาเทพมังกรอเวจี"]
## The divine raven's size: bigger birds (the set look) circle wider and higher in
## proportion and reach further for the strike (reach()).
const DIVINE_SIZE := 1.24
## How far further out on the arm the set raven perches (it is too big for the wrist).
const PERCH_OUT := 0.24
## The set raven against the divine one (body; its longer primaries spread the wings ~1.8x).
const SET_SIZE := 1.55
## Stardust: seconds each mote lives, and how far it sinks.
const DUST_LIFE := 0.7
const DUST_SINK := 0.55
## The moving extras of a look (_animate_look).
enum Fx { FLAME, GLINT, SMOKE, RING, TWINKLE, ORBIT, SHARD }
static var _palettes: Dictionary = {}
static var _dust_material: StandardMaterial3D
## The set raven's static parts merged per moving pivot and material (_bake), by
## look, quality and place in the build: built once, shared by every set raven.
static var _baked: Dictionary = {}
static var _breath_mat: ShaderMaterial
const BAKE_LIMIT := 160

var owner_ref: WeakRef
var attack := false
var mode := Mode.AUTO
var state := State.PERCH
var _target_ref: WeakRef
## Taken by the full Chatur set's skill (chatur_lord_yama, RavenForm): FLOWN, off with its lord
## and out of every fight; MERGED, inside its lord: out of sight, its own strikes still fall.
enum Away { HERE, FLOWN, MERGED }
var away := Away.HERE
var _rouse_until := 0.0
## How far it has swollen on the arm (rouse): 1 its own size.
var _swell := 1.0
var _strike_timer := 0.0
var _retarget := 0.0
var _dive := 0.0
var _orbit := 0.0
var _flap := 0.0
var _clock := 0.0
## Smoothed pose: pitch (nose-down degrees), wings 0 folded..1 spread, legs -1 tucked..1 talons out.
var _pitch := -52.0
var _spread := 0.0
var _legs := 0.0
var _bank := 0.0
var _look := 0.0
var _body: Node3D
var _head: Node3D
var _tail: Node3D
var _wings: Array[Node3D] = []
var _hands: Array[Node3D] = []
var _feet: Array[Node3D] = []
var _tail_feathers: Array[Node3D] = []
var _eyes: StandardMaterial3D
## The look now worn and whether its glow and moving extras are on (quality).
var look := Look.PLAIN
var fancy := false
var _dressed := -1
var _root: Node3D
## The look's moving extras (Fx), side by side: node, kind, phase, rest scale and place.
var _fx: Array[Node3D] = []
var _fx_kind: PackedInt32Array = PackedInt32Array()
var _fx_phase: PackedFloat32Array = PackedFloat32Array()
var _fx_scale: PackedVector3Array = PackedVector3Array()
var _fx_at: PackedVector3Array = PackedVector3Array()
var _glow: StandardMaterial3D
var _glow_energy := 0.0
## Stardust: one MultiMesh in world space, a ring of motes dropped from the tail.
var _dust: MultiMeshInstance3D
var _dust_at: PackedVector3Array = PackedVector3Array()
var _dust_born: PackedFloat32Array = PackedFloat32Array()
var _dust_colors: PackedColorArray = PackedColorArray()
var _dust_head := 0
var _dust_timer := 0.0
var _dust_size := 0.1
var _dust_retry := 0.0
var _scale := 1.0
var _wants_dust := false
var _dust_sink := DUST_SINK
## Set and dragon looks: the flowing tail ribbons (every segment pivot with its wave
## phase), the wing afterimages (one shared fading material), the light, the beak tip.
var _ribbons: Array[Node3D] = []
var _ribbon_phase: PackedFloat32Array = PackedFloat32Array()
var _ghosts: Array[Node3D] = []
var _ghost_hands: Array[Node3D] = []
var _ghost_mat: StandardMaterial3D
var _flap_amp := 0.0
var _light: OmniLight3D
var _beak: Node3D
## Dragon look: the scepter's breath round the body (DragonGearArt's wisp shell), rich only.
var _breath: MeshInstance3D


## Gives `owner_node` a raven (once) and returns it.
static func ensure(owner_node: Node3D) -> DarkRaven:
	for child in owner_node.get_children():
		if child is DarkRaven:
			return child
	var raven := DarkRaven.new()
	raven.owner_ref = weakref(owner_node)
	raven.name = "DarkRaven"
	owner_node.add_child(raven)
	return raven


## Takes the raven away (another class).
static func remove(owner_node: Node3D) -> void:
	for child in owner_node.get_children():
		if child is DarkRaven:
			child.queue_free()


## Live monsters within [param radius] of [param at] (the pack a group strike reaches).
static func pack(tree: SceneTree, at: Vector3, radius: float) -> Array[Mob]:
	var out: Array[Mob] = []
	for node in tree.get_nodes_in_group("mobs"):
		var mob := node as Mob
		if mob and is_instance_valid(mob) and not mob.is_dead() and mob.hostile:
			var d := mob.global_position - at
			if Vector2(d.x, d.z).length() <= radius + mob.girth_slack():
				out.append(mob)
	return out


func _ready() -> void:
	top_level = true
	add_to_group("dark_ravens")
	var lord := _lord()
	var visual := _visual(lord) if lord != null else null
	if visual != null:
		_dressed = visual.dressed
		look = DarkRaven.look_for(visual.equip.get("weapon"))
	fancy = DarkRaven.rich()
	_build()
	_animate(1.0, "perch")
	if lord != null:
		global_position = _perch(lord)


## Which look a weapon gives the raven: the scepter's tier (Lv.50-90 themes, the
## Lv.100 crown), a star scepter's tier, the divine scepter, the set scepter or the
## Dragon God scepter.
static func look_for(weapon: Variant) -> int:
	if not (weapon is Dictionary) or (weapon as Dictionary).is_empty():
		return Look.PLAIN
	if DragonGearData.is_weapon(weapon):
		return Look.DRAGON
	if SetGearData.is_item(weapon):
		return Look.ABYSS
	if DivineGearData.is_item(weapon):
		return Look.DIVINE
	if StarGearData.is_star(weapon):
		return Look.STAR_50 + StarGearData.index(int(weapon.star_tier))
	var tier := ItemLook.tier_of(weapon)
	if tier >= 9:
		return Look.CROWN
	return Look.FIRE + tier - 4 if tier >= 4 else Look.PLAIN


## The glow, the moving extras and the stardust are drawn (medium and high
## quality, memory not tight).
static func rich() -> bool:
	return GameSettings.quality > 0 and MemoryGuard.pressure < 2


## The big birds (the set raven and the Dragon God raven): their size, perch, reach,
## long primaries, ribbons, afterimages and light.
static func grand(p_look: int) -> bool:
	return p_look == Look.ABYSS or p_look == Look.DRAGON


## The colours and extras of a look (built once per look).
static func palette(p_look: int) -> Dictionary:
	if _palettes.has(p_look):
		return _palettes[p_look]
	var p := {
		"black": Color("16111c"), "sheen": Color("2c2244"), "edge": Color("5a43a0"), "tip": Color("3d2d6e"),
		"dark": Color("0b080e"), "beak": Color("1f1d24"), "feet": Color("2a2630"), "eye": Color("ff3a3a"),
		"covert": Color("2c2244"), "second": Color("2c2244"), "glow": 0.0, "size": 1.0, "rim": false,
		"fx": "", "dust": 0, "dust_a": Color.WHITE, "dust_b": Color.WHITE, "accent": Color("f0c058"),
	}
	match p_look:
		Look.FIRE:
			p.merge({"black": Color("1c1010"), "sheen": Color("5a2218"), "edge": Color("e8482a"), "tip": Color("ff6a26"),
				"dark": Color("100808"), "eye": Color("ffb03a"), "covert": Color("7a2618"), "second": Color("8a2a16"),
				"glow": 1.5, "fx": "fire", "accent": Color("ffb03a")}, true)
		Look.ICE:
			p.merge({"black": Color("151c2a"), "sheen": Color("4a82b0"), "edge": Color("a8e4ff"), "tip": Color("d8f4ff"),
				"dark": Color("0c121c"), "eye": Color("8fe8ff"), "covert": Color("6aaad8"), "second": Color("4a86b8"),
				"glow": 0.8, "fx": "ice", "accent": Color("bff0ff")}, true)
		Look.SHADOW:
			p.merge({"black": Color("130b1c"), "sheen": Color("50288a"), "edge": Color("a466ff"), "tip": Color("b06bff"),
				"dark": Color("0a0612"), "eye": Color("d070ff"), "covert": Color("5e30a0"), "second": Color("47227c"),
				"glow": 1.4, "fx": "shadow", "accent": Color("8a4dff")}, true)
		Look.HOLY:
			p.merge({"black": Color("1e1824"), "sheen": Color("5a5064"), "edge": Color("f2d070"), "tip": Color("fff2c8"),
				"dark": Color("120e16"), "eye": Color("ffe27a"), "covert": Color("9a8c94"), "second": Color("6e6270"),
				"glow": 1.0, "fx": "holy", "accent": Color("f6d37a")}, true)
		Look.THUNDER:
			p.merge({"black": Color("12141e"), "sheen": Color("3a4458"), "edge": Color("5ad0ff"), "tip": Color("e8fbff"),
				"dark": Color("0a0c14"), "eye": Color("e8fbff"), "covert": Color("525e76"), "second": Color("2a303e"),
				"glow": 1.5, "fx": "thunder", "accent": Color("e8fbff")}, true)
		Look.CROWN:
			p.merge({"black": Color("140c20"), "sheen": Color("4a36a0"), "edge": Color("9a66f0"), "tip": Color("f2c45a"),
				"dark": Color("0c0716"), "eye": Color("ff3050"), "covert": Color("5a40b8"), "second": Color("46329a"),
				"glow": 0.6, "size": 1.15, "rim": true, "fx": "crown", "accent": Color("f2c45a")}, true)
		Look.STAR_50, Look.STAR_100, Look.STAR_150, Look.STAR_200:
			var i := p_look - Look.STAR_50
			var star := StarGearData.palette(50 * (i + 1), "darklord")
			var dark: Color = star.dark
			var cloth: Color = star.cloth
			p.merge({"black": Color("16111c").lerp(dark, 0.3), "sheen": cloth, "edge": star.metal,
				"tip": star.gem, "dark": Color("0b080e").lerp(dark, 0.25), "eye": star.gem,
				"covert": cloth.lerp(star.gem, 0.22), "second": dark.lerp(cloth, 0.6), "glow": 1.0 + 0.3 * i,
				"size": 1.0 + 0.04 * i, "rim": i >= 2, "fx": "star", "dust": [8, 12, 16, 24][i],
				"dust_a": star.gem, "dust_b": star.edge, "accent": star.metal, "star": i}, true)
		Look.DIVINE:
			p.merge({"black": Color("0e0a10"), "sheen": Color("2a1420"), "edge": Color("f2c45a"), "tip": Color("ffd870"),
				"dark": Color("08060a"), "beak": Color("1a1418"), "eye": Color("b06bff"), "covert": Color("e8b64a"),
				"second": Color("1c1418"), "glow": 1.2, "size": DIVINE_SIZE, "rim": true, "fx": "divine", "dust": 18,
				"dust_a": Color("ffd870"), "dust_b": Color("b06bff"), "accent": Color("e8b64a")}, true)
		Look.ABYSS:
			# The Abyss Emperor set (SetGearData "darklord"): obsidian, its emerald glow and gem.
			var s := SetGearData.palette("darklord")
			var horn: Color = s.dark
			p.merge({"black": Color("0a0810"), "sheen": Color("1d1532"), "edge": s.glow, "tip": s.gem,
				"dark": Color("050408"), "beak": Color("15121c"), "feet": Color("26222e"), "eye": Color("4dff2e"),
				"covert": Color("181022"), "second": Color("0e0a16"), "glow": 1.1, "size": DIVINE_SIZE * SET_SIZE, "rim": true,
				"fx": "abyss", "dust": 22, "dust_a": s.gem, "dust_b": s.edge, "dust_size": 0.2, "dust_sink": -0.45,
				"accent": s.glow, "metal": s.metal, "cloth": s.cloth, "pale": s.edge, "horn": horn.lightened(0.14)}, true)
		Look.DRAGON:
			# The Dragon God scepter (DragonGearArt.palette "darklord"): jade and gold, the
			# class's own glow in the eyes and its gem in the pearl.
			var d := DragonGearArt.palette("darklord")
			p.merge({"black": Color("0d3a33"), "sheen": Color("1f7f6a"), "edge": d.glow, "tip": DragonGearData.GOLD,
				"dark": Color("072622"), "beak": Color("143d36"), "feet": Color("8c6a2c"), "eye": d.eye,
				"covert": Color("17614f"), "second": Color("0b2e29"), "glow": 1.1, "size": DIVINE_SIZE * SET_SIZE, "rim": true,
				"fx": "dragon", "dust": 22, "dust_a": d.glow, "dust_b": DragonGearData.GOLD_LIGHT, "dust_size": 0.2, "dust_sink": -0.45,
				"accent": DragonGearData.GOLD, "metal": Color("d29a32"), "cloth": DragonGearData.JADE, "pale": DragonGearData.JADE_LIGHT,
				"scale": Color("1d8c70"), "pearl": d.pearl}, true)
	_palettes[p_look] = p
	return p


## The owner's HeroVisual (a Rival's sits inside its RivalVisual), or null.
static func _visual(lord: Node3D) -> HeroVisual:
	var visual: Variant = lord.get("visual")
	if not is_instance_valid(visual):
		return null
	if visual is RivalVisual:
		visual = (visual as RivalVisual).hero_visual
	return visual as HeroVisual if is_instance_valid(visual) and visual is HeroVisual else null


## Rebuilds the bird when the owner's weapon or the graphics quality has changed.
func _sync_look(lord: Node3D) -> void:
	var visual := _visual(lord)
	var now_rich := DarkRaven.rich()
	if visual != null and visual.dressed != _dressed:
		_dressed = visual.dressed
		var next := DarkRaven.look_for(visual.equip.get("weapon"))
		if next != look or now_rich != fancy:
			look = next
			fancy = now_rich
			_rebuild()
		return
	if now_rich != fancy:
		fancy = now_rich
		_rebuild()


## Frees the bird and builds it again in the current look, keeping its pose.
func _rebuild() -> void:
	if _root != null and is_instance_valid(_root):
		_root.free()
	if _dust != null and is_instance_valid(_dust):
		_dust.free()
	_root = null
	_dust = null
	_wings.clear()
	_hands.clear()
	_feet.clear()
	_tail_feathers.clear()
	_fx.clear()
	_fx_kind.clear()
	_fx_phase.clear()
	_fx_scale.clear()
	_fx_at.clear()
	_glow = null
	_ribbons.clear()
	_ribbon_phase.clear()
	_ghosts.clear()
	_ghost_hands.clear()
	_ghost_mat = null
	_light = null
	_beak = null
	_breath = null
	_build()
	_animate(0.0, "perch" if state == State.PERCH else "glide")


func _lord() -> Node3D:
	var lord := owner_ref.get_ref() as Node3D if owner_ref != null else null
	return lord if is_instance_valid(lord) and lord.is_inside_tree() else null


func _perch(lord: Node3D) -> Vector3:
	var visual := _visual(lord)
	if visual != null:
		var at := visual.perch_point()
		if DarkRaven.grand(look):
			# The big bird stands further out to the side of the arm, clear of the Lord.
			var side := visual.global_basis.x.normalized()
			at += side * signf((at - visual.global_position).dot(side)) * PERCH_OUT
		return at
	return lord.global_position + Vector3(-0.35, 1.2, 0.25)


## Spreads its wings on the arm for [param seconds] (called home first) and swells there.
func rouse(seconds: float) -> void:
	_rouse_until = _clock + seconds
	if state != State.PERCH:
		state = State.RETURN


func _grow(to: float, delta: float) -> void:
	if is_equal_approx(_swell, to) and is_equal_approx(to, 1.0):
		return
	_swell = move_toward(_swell, to, delta * 2.4)
	_root.scale = Vector3.ONE * SIZE * _scale * _swell
	global_position.y += 0.34 * _scale * (_swell - 1.0)


## Taken away ([enum Away]) or given back to the arm: its orders and its mode stay as they were.
func take(how: Away) -> void:
	away = how
	_rouse_until = 0.0
	_swell = 1.0
	if is_instance_valid(_root):
		_root.scale = Vector3.ONE * SIZE * _scale
	state = State.PERCH
	_target_ref = null
	_dive = 0.0
	var lord := _lord()
	if lord != null and is_inside_tree():
		global_position = _perch(lord)
	visible = how == Away.HERE


## The raven of [param unit], or null (another class, a freed unit).
static func of(unit: Variant) -> DarkRaven:
	if unit == null or not is_instance_valid(unit) or not (unit is Node):
		return null
	return (unit as Node).get_node_or_null(^"DarkRaven") as DarkRaven


## How much further than the divine raven this bird circles and reaches (1 up to
## the divine look, SET_SIZE for the set and dragon ravens).
func reach() -> float:
	return maxf(1.0, _scale / DIVINE_SIZE)


## Where a strike leaves the bird: its beak tip (the body without one).
func strike_point() -> Vector3:
	if _beak != null and is_instance_valid(_beak) and _beak.is_inside_tree():
		return _beak.global_position
	return global_position


## True when this strike should tear into the pack rather than one monster.
func strikes_pack(target: Mob) -> bool:
	match mode:
		Mode.GROUP:
			return true
		Mode.AUTO:
			return is_inside_tree() and DarkRaven.pack(get_tree(), target.global_position, GROUP_RADIUS).size() >= 3
	return false


func _process(delta: float) -> void:
	_clock += delta
	var lord := _lord()
	if lord == null:
		return
	if not global_position.is_finite():
		state = State.PERCH
		global_position = _perch(lord) if _perch(lord).is_finite() else Vector3.ZERO
	var dead: bool = lord.call("is_dead") if lord.has_method("is_dead") else false
	visible = not dead and away == Away.HERE
	_sync_look(lord)
	if away == Away.FLOWN:
		return
	var target := _target_ref.get_ref() as Mob if _target_ref != null else null
	if target != null and (not is_instance_valid(target) or target.is_dead()):
		target = null
	match state:
		State.PERCH:
			global_position = _perch(lord)
			var body := _visual(lord)
			var facing: Vector3 = body.global_basis.z if body != null else lord.global_basis.z
			look_at(global_position + Vector3(facing.x, 0, facing.z), Vector3.UP, true)
			_animate(delta, "perch" if _clock > _rouse_until else "land")
			_grow(1.0 if _clock > _rouse_until else 2.1, delta)
			if attack and not dead and _clock > _rouse_until:
				var next := lord.call("raven_target") as Mob
				if next != null:
					_target_ref = weakref(next)
					state = State.FLY
					_dive = 0.0
		State.FLY:
			# Follow the Lord's choice: a new target (single, group) or new prey (auto).
			_retarget -= delta
			if attack and (target == null or _retarget <= 0.0) and _strike_timer > 0.0:
				_retarget = 0.3
				var next := lord.call("raven_target") as Mob
				if next != null:
					_target_ref = weakref(next)
					target = next
			if target == null and attack:
				var next := lord.call("raven_target") as Mob
				if next != null:
					_target_ref = weakref(next)
					target = next
			if target == null or not attack or dead or target.global_position.distance_to(lord.global_position) > LEASH:
				state = State.RETURN
				_animate(delta, "flap")
			else:
				_fight(lord, target, delta)
		State.RETURN:
			var home := _perch(lord)
			_fly_to(home, delta, SPEED * 1.2)
			var near := global_position.distance_to(home)
			_animate(delta, "land" if near < 1.2 else "flap")
			if near < 0.25:
				state = State.PERCH


## Circles over the target on spread wings and stoops on it every STRIKE_EVERY seconds.
func _fight(lord: Node3D, target: Mob, delta: float) -> void:
	_strike_timer -= delta
	var k := reach()
	_orbit += delta * 2.4 / k
	var center := target.global_position + Vector3(0, 1.0, 0)
	var goal := center + Vector3(cos(_orbit) * 1.6 * k, 1.6 * k, sin(_orbit) * 1.6 * k)
	var pose := "glide"
	if _strike_timer <= 0.0:
		# The stoop: wings folded, straight at the target's body, talons out on contact.
		_dive += delta * 4.0
		goal = target.hit_point() if target.has_method("hit_point") else center
		pose = "strike" if global_position.distance_to(goal) < 1.0 * k else "stoop"
		if global_position.distance_to(goal) < 0.45 * k or _dive > 1.0:
			var group := strikes_pack(target)
			var from := strike_point()
			# (Its own strikes are no strikes of its lord's: RavenForm answers only those.)
			RavenForm.quiet = true
			lord.call("raven_strike", target, group)
			RavenForm.quiet = false
			_strike_timer = STRIKE_EVERY
			_dive = 0.0
			_retarget = 0.0
			LordSkillArt.raven_peck(target.get_parent() as Node3D, goal, from, group, GROUP_RADIUS,
				LordSkillArt.ABYSS if look == Look.ABYSS else (LordSkillArt.JADE if look == Look.DRAGON else LordSkillArt.FORCE))
	_fly_to(goal, delta, SPEED * (1.5 if _strike_timer <= 0.0 else 0.8) * sqrt(k))
	_bank = lerpf(_bank, 28.0 if _strike_timer > 0.0 else 0.0, minf(1.0, delta * 4.0))
	_animate(delta, pose)


func _fly_to(goal: Vector3, delta: float, speed: float) -> void:
	var step := goal - global_position
	var move := step.limit_length(speed * delta)
	global_position += move
	if move.length_squared() > 0.000001:
		var flat := Vector3(move.x, move.y * 0.4, move.z)
		if flat.length_squared() > 0.000001 and absf(flat.normalized().dot(Vector3.UP)) < 0.98:
			look_at(global_position + flat, Vector3.UP, true)


## Poses the raven for a moment of its flight: "perch", "glide", "flap", "stoop",
## "strike" or "land". Every part eases towards its pose, so changes blend.
func _animate(delta: float, pose: String) -> void:
	var blend := minf(1.0, delta * 8.0)
	var pitch := 0.0
	var spread := 1.0
	var legs := -1.0
	var flap_speed := 0.0
	var flap_amp := 0.0
	match pose:
		"perch":
			pitch = -52.0; spread = 0.0; legs = 0.0
		"glide":
			pitch = 4.0; spread = 1.0; legs = -1.0; flap_speed = 3.0; flap_amp = 0.12
		"flap":
			pitch = -6.0; spread = 1.0; legs = -1.0; flap_speed = 13.0; flap_amp = 0.85
		"stoop":
			pitch = 32.0; spread = 0.25; legs = -1.0
		"strike":
			pitch = -24.0; spread = 0.8; legs = 1.0; flap_speed = 16.0; flap_amp = 0.5
		"land":
			pitch = -40.0; spread = 1.0; legs = 1.0; flap_speed = 10.0; flap_amp = 0.6
	if pose != "glide":
		_bank = lerpf(_bank, 0.0, blend)
	_pitch = lerpf(_pitch, pitch, blend)
	_spread = lerpf(_spread, spread, blend)
	_legs = lerpf(_legs, legs, blend)
	_flap += delta * flap_speed
	var flap := sin(_flap) * flap_amp * _spread
	# _pitch is nose-down degrees: perched it sits upright, stooping it points down.
	_body.rotation_degrees = Vector3(_pitch, 0, _bank)
	# The head stays level and, perched, looks about now and then.
	var watch := 0.0
	if pose == "perch":
		watch = clampf(sin(_clock * 0.7) * 1.6 + sin(_clock * 1.9) * 0.6, -1.0, 1.0) * 55.0
	_look = lerpf(_look, watch, minf(1.0, delta * 5.0))
	_head.rotation_degrees = Vector3(-_pitch * 0.9, _look, -_bank * 0.5)
	for i in _wings.size():
		var side := -1.0 if i == 0 else 1.0
		var fold := 1.0 - _spread
		var breathe := sin(_clock * 1.6) * 0.03 * fold
		# Folding rolls the wing upright onto the flank (leading edge up), then swings
		# it back along the body: the flight feathers end at the tail.
		_wings[i].rotation = Vector3(-1.45 * fold, side * 1.38 * fold, side * (flap + 0.18 * _spread + breathe))
		_hands[i].rotation = Vector3(0, side * 0.12 * fold, side * (sin(_flap - 0.7) * flap_amp * 0.6 * _spread))
	_flap_amp = lerpf(_flap_amp, flap_amp, blend)
	if _ghost_mat != null:
		# The afterimage: the same wing a beat behind, fading in with the strength of the beat.
		var fade := clampf(_flap_amp * _spread * 1.3, 0.0, 1.0)
		_ghost_mat.albedo_color.a = 0.3 * fade
		for i in _ghosts.size():
			var side := -1.0 if i == 0 else 1.0
			var fold := 1.0 - _spread
			_ghosts[i].visible = fade > 0.08
			_ghosts[i].rotation = Vector3(-1.45 * fold, side * 1.38 * fold, side * (sin(_flap - 1.15) * _flap_amp * _spread + 0.18 * _spread))
			_ghost_hands[i].rotation = Vector3(0, 0, side * (sin(_flap - 1.85) * _flap_amp * 0.6 * _spread))
	# The tail ribbons ripple, more when the bird is still, trailing straighter at speed.
	var ripple := 0.2 - 0.08 * _spread
	for i in _ribbons.size():
		var ph := _ribbon_phase[i]
		_ribbons[i].rotation = Vector3(sin(_clock * 2.1 - ph * 0.8) * ripple * 0.6 - 0.04, sin(_clock * 2.6 - ph) * ripple, 0)
	for i in _tail_feathers.size():
		_tail_feathers[i].rotation.y = (float(i) - 2.0) * deg_to_rad(4.0 + 8.0 * _spread)
	_tail.rotation_degrees.x = 10.0 * (1.0 - _spread) - 6.0 * _spread
	# Legs hang straight down whatever the body's pitch; tucked back in flight,
	# thrown forward for a strike.
	for foot in _feet:
		foot.rotation_degrees.x = -_pitch + 70.0 * maxf(0.0, -_legs) - 75.0 * maxf(0.0, _legs)
	var fierce := pose == "stoop" or pose == "strike"
	if _eyes:
		_eyes.emission_energy_multiplier = (2.6 if fierce else 1.3) * (1.4 if look == Look.DIVINE else (1.7 if DarkRaven.grand(look) else 1.0))
	_animate_look(delta, fierce)


## The look's moving extras, the glow's slow pulse and the stardust (no allocation).
func _animate_look(delta: float, fierce: bool) -> void:
	if _glow != null:
		_glow.emission_energy_multiplier = _glow_energy * (1.0 + 0.22 * sin(_clock * 3.1)) * (1.35 if fierce else 1.0)
	if _light != null:
		_light.light_energy = 0.55 * (1.0 + 0.2 * sin(_clock * 3.1)) * (1.5 if fierce else 1.0)
	for i in _fx.size():
		var node := _fx[i]
		var phase := _fx_phase[i]
		var base := _fx_scale[i]
		match _fx_kind[i]:
			Fx.FLAME:
				var f := 1.0 + 0.28 * sin(_clock * 17.0 + phase) + 0.14 * sin(_clock * 29.0 + phase * 2.3)
				node.scale = Vector3(base.x * (1.15 - 0.15 * f), base.y * f, base.z * (1.15 - 0.15 * f))
			Fx.GLINT:
				var t := fposmod(_clock * 1.25 + phase, 1.0)
				node.visible = t < 0.22 or (t > 0.3 and t < 0.4)
				node.scale = base * (0.8 + 0.4 * fposmod(phase * 7.3 + floorf(_clock * 1.25 + phase) * 0.37, 1.0))
			Fx.SMOKE:
				var t := fposmod(_clock * 0.55 + phase, 1.0)
				node.position = _fx_at[i] + Vector3(0, t * 0.05, -t * 0.16)
				node.scale = base * (0.25 + sin(t * PI) * 0.95)
			Fx.RING:
				node.position.y = _fx_at[i].y + sin(_clock * 2.0) * 0.018
				node.rotation.y = _clock * 0.9
			Fx.TWINKLE:
				node.scale = base * (0.6 + 0.5 * maxf(0.0, sin(_clock * 4.0 + phase)))
			Fx.ORBIT:
				# Drawn in close round the folded bird, opening out with the wings.
				node.rotation.y = phase + _clock * (0.7 if phase >= 0.0 else -0.45)
				node.position.y = _fx_at[i].y + sin(_clock * 1.7 + phase) * 0.02
				node.scale = base * (0.62 + 0.38 * _spread)
			Fx.SHARD:
				node.position = _fx_at[i] + Vector3(0, sin(_clock * 2.3 + phase) * 0.035, 0)
				node.rotation.y = _clock * 1.9 + phase
	if _dust != null:
		_update_dust(delta)
	elif _wants_dust:
		# The decoration budget was spent when the bird was built: try again now and then.
		_dust_retry -= delta
		if _dust_retry <= 0.0:
			_dust_retry = 2.0
			_make_dust(DarkRaven.palette(look))


## Drops a mote from the tail now and then; each one sinks, drifts and fades.
func _update_dust(delta: float) -> void:
	var n := _dust_at.size()
	var multi := _dust.multimesh
	_dust_timer -= delta
	if _dust_timer <= 0.0 and _tail != null:
		_dust_timer = DUST_LIFE / float(n) * (1.6 if state == State.PERCH else 1.0)
		var from := _tail.global_transform * Vector3(0, 0, -0.3)
		if DarkRaven.grand(look) and _hands.size() == 2 and _dust_head % 3 != 0:
			# The set and dragon ravens shed motes from both wing tips as well as the tail.
			var side := -1.0 if _dust_head % 3 == 1 else 1.0
			from = _hands[(_dust_head % 3) - 1].global_transform * Vector3(side * 0.42, 0, -0.12)
		_dust_at[_dust_head] = from
		_dust_born[_dust_head] = _clock
		_dust_head = (_dust_head + 1) % n
	for i in n:
		var t := (_clock - _dust_born[i]) / DUST_LIFE
		if t < 0.0 or t >= 1.0:
			multi.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), _dust_at[i]))
			continue
		var k := float(i)
		var pos := _dust_at[i] + Vector3(sin(k * 2.1 + _clock * 3.0) * 0.06 * t, -_dust_sink * t * t, cos(k * 1.3 + _clock * 2.0) * 0.06 * t)
		var s := _dust_size * (1.0 - t * 0.8) * (0.75 + 0.35 * sin(_clock * 11.0 + k * 1.7))
		multi.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(s, s, s)), pos))
		var c := _dust_colors[i % 2]
		c.a = 1.0 - t * t
		multi.set_instance_color(i, c)


## The stardust: one billboard MultiMesh in world space, one budget decoration.
func _make_dust(p: Dictionary) -> void:
	if not VfxBudget.can_decorate():
		return
	var n := clampi(VfxBudget.count(int(p.dust), 4), 4, 32)
	if _dust_material == null:
		_dust_material = StandardMaterial3D.new()
		_dust_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_dust_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_dust_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_dust_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		_dust_material.billboard_keep_scale = true
		_dust_material.vertex_color_use_as_albedo = true
		_dust_material.albedo_texture = VfxArt.texture("flare")
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = MeshKit.quad()
	multi.instance_count = n
	_dust = MultiMeshInstance3D.new()
	_dust.name = "Stardust"
	_dust.multimesh = multi
	_dust.material_override = _dust_material
	_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dust.custom_aabb = AABB(Vector3(-4000, -400, -4000), Vector3(8000, 800, 8000))
	_dust.top_level = true
	add_child(_dust)
	_dust.global_transform = Transform3D.IDENTITY
	VfxBudget.track_decoration(_dust)
	_dust_at.resize(n)
	_dust_born.resize(n)
	_dust_born.fill(-100.0)
	var star := int(p.get("star", 2))
	_dust_size = float(p.get("dust_size", 0.26 + 0.05 * star)) * _scale
	_dust_sink = float(p.get("dust_sink", DUST_SINK))
	_dust_colors = PackedColorArray([p.dust_a, p.dust_b])
	_dust_head = 0
	_dust_timer = 0.0
	for i in n:
		multi.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), global_position))
		multi.set_instance_color(i, _dust_colors[i % 2])


## A look material: glossy (rim) for the grander looks, glowing only when rich.
func _mat(color: Color, rim := false, glow := 0.0) -> StandardMaterial3D:
	var opts := {}
	if rim:
		opts["rim"] = true
	if glow > 0.0 and fancy:
		opts["emission"] = glow
	return MeshKit.toon(color, opts)


## A raven of simple shapes, facing +Z, its feet at the origin: body, head with a
## heavy beak, brows and throat hackles, two wings (a shoulder pivot and a hand
## pivot carrying the five fingered flight feathers), a wedge tail and two legs,
## then the extras of its look (look_for).
func _build() -> void:
	var p := DarkRaven.palette(look)
	var fx: String = p.fx
	var rim: bool = p.rim
	var glow: float = p.glow
	var abyss := fx == "abyss"
	var big := DarkRaven.grand(look)
	_scale = float(p.size)
	_root = Node3D.new()
	_root.name = "Raven"
	_root.scale = Vector3.ONE * SIZE * _scale
	add_child(_root)
	var black := _mat(p.black, rim)
	var sheen := _mat(p.sheen, rim)
	var covert := _mat(p.covert, rim)
	var second := _mat(p.second, rim)
	var edge := _mat(p.edge, rim, glow * 0.3)
	var dark := _mat(p.dark, rim)
	var beak := _mat(p.beak, rim)
	var feet := MeshKit.toon(p.feet, {"rim": true} if big else {})
	var gold := MeshKit.toon(p.accent, {"emission": 0.15 if not big else (0.9 if abyss else 0.35), "rim": big})
	var jess := MeshKit.toon(Color("a01e30"))
	var tip := _mat(p.tip, rim)
	if glow > 0.0 and fancy:
		_glow = (MeshKit.toon(p.tip, {"emission": glow}) as StandardMaterial3D).duplicate()
		_glow_energy = glow
		tip = _glow
	_eyes = (MeshKit.toon(p.eye, {"emission": 1.3}) as StandardMaterial3D).duplicate()
	if big:
		# Edge and tip glow at every quality on the big birds (the colour is their plumage).
		edge = MeshKit.toon(p.edge, {"rim": true, "emission": glow * (0.45 if fancy else 0.25)})
		if _glow == null:
			tip = MeshKit.toon(p.tip, {"emission": 0.6 if abyss else 0.3, "rim": true})
	_body = Node3D.new()
	_body.name = "Body"
	_body.position = Vector3(0, 0.2, 0)
	_root.add_child(_body)
	# Body, a sheen on the back and a deep breast.
	_piece(_body, MeshKit.sphere_low(), black, Vector3(0, 0.02, 0), Vector3(0.3, 0.27, 0.56))
	_piece(_body, MeshKit.sphere_low(), sheen, Vector3(0, 0.08, -0.04), Vector3(0.24, 0.16, 0.44))
	_piece(_body, MeshKit.sphere_low(), black, Vector3(0, -0.04, 0.09), Vector3(0.25, 0.24, 0.4))
	if look != Look.PLAIN:
		# A chevron of the look's colour down the breast (seen when it perches).
		for side in [-1.0, 1.0]:
			_piece(_body, MeshKit.sphere_low(), edge, Vector3(side * 0.035, -0.1, 0.27), Vector3(0.022, 0.12, 0.018), Vector3(0, 0, side * -30.0))
			_piece(_body, MeshKit.sphere_low(), tip, Vector3(side * 0.03, -0.15, 0.25), Vector3(0.02, 0.09, 0.016), Vector3(18, 0, side * -34.0))
	# Head on a level-keeping pivot.
	_head = Node3D.new()
	_head.name = "Head"
	_head.position = Vector3(0, 0.1, 0.27)
	_body.add_child(_head)
	_piece(_head, MeshKit.sphere_low(), black, Vector3(0, 0.03, 0), Vector3(0.22, 0.21, 0.25))
	_piece(_head, MeshKit.sphere_low(), sheen, Vector3(0, 0.08, -0.02), Vector3(0.15, 0.08, 0.18))
	# Shaggy throat hackles under the beak.
	for k in 3:
		_piece(_head, MeshKit.cone(), black, Vector3((float(k) - 1.0) * 0.04, -0.07, 0.07), Vector3(0.05, 0.08, 0.04), Vector3(160, 0, (float(k) - 1.0) * 12.0))
	# Brows over glowing eyes (gold brows on the emperor).
	var brow := gold if fx in ["divine", "abyss", "dragon"] else dark
	for side in [-1.0, 1.0]:
		_piece(_head, MeshKit.box(), brow, Vector3(side * 0.07, 0.075, 0.075), Vector3(0.07, 0.022, 0.06), Vector3(0, 0, side * -18.0))
		_piece(_head, MeshKit.sphere_low(), _eyes, Vector3(side * 0.078, 0.04, 0.08), Vector3(0.045, 0.045, 0.04) * (1.25 if fx in ["divine", "abyss", "dragon"] else 1.0))
	# The heavy beak: a thick base, a long ridge curving down to the tip, a lower mandible.
	_piece(_head, MeshKit.sphere_low(), beak, Vector3(0, 0.01, 0.12), Vector3(0.085, 0.075, 0.08))
	_piece(_head, MeshKit.cone(), beak, Vector3(0, 0.012, 0.19), Vector3(0.07, 0.15, 0.06), Vector3(96, 0, 0))
	_piece(_head, MeshKit.cone(), beak, Vector3(0, -0.018, 0.17), Vector3(0.05, 0.1, 0.04), Vector3(84, 0, 0))
	_piece(_head, MeshKit.cone(), gold if fx in ["holy", "divine", "abyss", "dragon"] else beak, Vector3(0, -0.006, 0.262), Vector3(0.025, 0.035, 0.02), Vector3(150, 0, 0))
	_beak = Node3D.new()
	_beak.name = "BeakTip"
	_beak.position = Vector3(0, -0.006, 0.27)
	_head.add_child(_beak)
	# Wings.
	for side in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.name = "Wing"
		wing.position = Vector3(side * 0.12, 0.08, 0.08)
		_body.add_child(wing)
		# Coverts over the arm, a sheened leading edge, secondaries trailing behind.
		_piece(wing, MeshKit.sphere_low(), covert, Vector3(side * 0.2, 0.0, -0.02), Vector3(0.42, 0.05, 0.2))
		_piece(wing, MeshKit.sphere_low(), edge, Vector3(side * 0.2, 0.012, 0.06), Vector3(0.38, 0.03, 0.05))
		for k in 6:
			_piece(wing, MeshKit.sphere_low(), black if k % 2 == 0 else second, Vector3(side * (0.04 + k * 0.066), -0.008 - k * 0.001, -0.13),
				Vector3(0.12, 0.018, 0.27), Vector3(0, side * -6.0, 0))
		var hand := Node3D.new()
		hand.name = "Hand"
		hand.position = Vector3(side * 0.4, 0, 0)
		wing.add_child(hand)
		_piece(hand, MeshKit.sphere_low(), covert, Vector3(side * 0.04, 0.0, -0.03), Vector3(0.16, 0.026, 0.19))
		if look != Look.PLAIN:
			_piece(hand, MeshKit.sphere_low(), edge, Vector3(side * 0.05, 0.008, 0.055), Vector3(0.14, 0.022, 0.04))
		# The five fingered flight feathers, the look's colour towards the tips (the
		# set bird spreads seven longer ones).
		var primaries := 7 if big else 5
		for k in primaries:
			var ang: float = side * ((10.0 - k * 11.0) if big else (4.0 - k * 15.0))
			var feather := Node3D.new()
			feather.position = Vector3(side * 0.05, -0.004 * k, -0.01 - k * (0.03 if big else 0.035))
			feather.rotation_degrees = Vector3(0, ang, 0)
			hand.add_child(feather)
			var length := (0.58 - k * 0.035) if big else (0.42 - k * 0.04)
			_piece(feather, MeshKit.sphere_low(), dark if k % 2 == 0 else black, Vector3(side * length * 0.5, 0, 0), Vector3(length, 0.016, 0.105))
			_piece(feather, MeshKit.sphere_low(), tip, Vector3(side * (length - 0.07), 0.003, 0), Vector3(0.12, 0.017, 0.08))
			_feather_extra(feather, fx, side, length, k)
		_wing_extra(wing, hand, fx, side)
		_wings.append(wing)
		_hands.append(hand)
	# The wedge tail: the middle feathers longest.
	_tail = Node3D.new()
	_tail.name = "Tail"
	_tail.position = Vector3(0, 0.0, -0.24)
	_body.add_child(_tail)
	for k in 5:
		var feather := Node3D.new()
		_tail.add_child(feather)
		var length := 0.36 - absf(float(k) - 2.0) * 0.05 + (0.14 if big else 0.0)
		_piece(feather, MeshKit.sphere_low(), black if k != 2 else sheen, Vector3(0, -0.002 * absf(k - 2.0), -length * 0.5), Vector3(0.08, 0.016, length))
		_piece(feather, MeshKit.sphere_low(), tip, Vector3(0, 0.001, -length + 0.06), Vector3(0.07, 0.017, 0.1))
		_tail_extra(feather, fx, length, k)
		_tail_feathers.append(feather)
	# Legs: feathered thighs, dark shanks, three toes forward and one back, black talons.
	for side in [-1.0, 1.0]:
		var foot := Node3D.new()
		foot.name = "Leg"
		foot.position = Vector3(side * 0.07, -0.08, 0.06)
		_body.add_child(foot)
		_piece(foot, MeshKit.sphere_low(), black, Vector3(0, -0.02, 0), Vector3(0.1, 0.12, 0.1))
		_piece(foot, MeshKit.cylinder(), feet, Vector3(0, -0.1, 0.0), Vector3(0.032, 0.1, 0.032))
		for k in 3:
			var toe := (float(k) - 1.0) * 25.0
			_piece(foot, MeshKit.box(), feet, Vector3(sin(deg_to_rad(toe)) * 0.04, -0.15, cos(deg_to_rad(toe)) * 0.04),
				Vector3(0.02, 0.02, 0.08), Vector3(0, toe, 0))
			_piece(foot, MeshKit.cone(), dark, Vector3(sin(deg_to_rad(toe)) * 0.085, -0.16, cos(deg_to_rad(toe)) * 0.085),
				Vector3(0.018, 0.04, 0.018), Vector3(120, toe, 0))
		_piece(foot, MeshKit.box(), feet, Vector3(0, -0.15, -0.035), Vector3(0.02, 0.02, 0.06))
		if side > 0.0:
			# A band (gold, or the look's metal) and a crimson jess: the Lord's own bird.
			_piece(foot, MeshKit.cylinder(), gold, Vector3(0, -0.075, 0.0), Vector3(0.05, 0.022, 0.05))
			_piece(foot, MeshKit.box(), jess, Vector3(0.0, -0.12, -0.03), Vector3(0.018, 0.09, 0.008), Vector3(14, 0, 0))
		_feet.append(foot)
	_head_extra(fx, p)
	if abyss:
		_abyss_extras(p, edge)
	elif big:
		_dragon_extras(p, edge)
	if big:
		_bake()
	_wants_dust = fancy and int(p.dust) > 0
	if _wants_dust:
		_make_dust(p)


## An extra on one flight feather: a flame tongue (fire), smoke (shadow), a glint (thunder).
func _feather_extra(feather: Node3D, fx: String, side: float, length: float, k: int) -> void:
	if fx == "ice" and k % 2 == 0:
		# Ice crystals are part of the plumage, kept at every quality.
		_piece(feather, MeshKit.prism(), _ice(), Vector3(side * (length - 0.02), 0.01, 0.02), Vector3(0.035, 0.09, 0.02), Vector3(0, 0, -side * 70.0))
	if fx == "abyss":
		# A luminous emerald vane down each flight feather's trailing edge.
		_piece(feather, MeshKit.sphere_low(), _mat(DarkRaven.palette(look).edge, true, 1.1), Vector3(side * length * 0.56, 0.009, -0.036), Vector3(length * 0.86, 0.012, 0.022))
		if fancy and k % 3 == 0:
			_add_fx(Fx.TWINKLE, _piece(feather, MeshKit.sphere_low(), _flame(DarkRaven.palette(look).pale), Vector3(side * (length - 0.02), 0.014, 0), Vector3(0.026, 0.026, 0.026)), k * 1.1 + side)
	if fx == "dragon":
		# A glowing jade vane down each flight feather and a gold quill to its tip.
		var p := DarkRaven.palette(look)
		_piece(feather, MeshKit.sphere_low(), _mat(p.edge, true, 1.0), Vector3(side * length * 0.56, 0.009, -0.036), Vector3(length * 0.86, 0.012, 0.022))
		_piece(feather, MeshKit.sphere_low(), _mat(p.metal, true, 0.35), Vector3(side * length * 0.5, 0.011, 0.004), Vector3(length * 0.9, 0.01, 0.012))
		if fancy and k % 3 == 0:
			_add_fx(Fx.TWINKLE, _piece(feather, MeshKit.sphere_low(), _flame(DragonGearData.GOLD_LIGHT), Vector3(side * (length - 0.02), 0.014, 0), Vector3(0.026, 0.026, 0.026)), k * 1.1 + side)
	if not fancy:
		return
	match fx:
		"fire":
			_add_fx(Fx.FLAME, _piece(feather, MeshKit.cone(), _flame(Color("ff7a2a")), Vector3(side * (length + 0.04), 0.004, 0), Vector3(0.05, 0.13, 0.03), Vector3(0, 0, -side * 90.0)), k * 1.7)
		"shadow":
			if k % 2 == 0:
				_add_fx(Fx.SMOKE, _piece(feather, MeshKit.sphere_low(), _smoke(), Vector3(side * (length - 0.02), 0.0, -0.02), Vector3(0.12, 0.08, 0.12)), k * 0.33)
		"thunder":
			if k == 1 or k == 3:
				_add_fx(Fx.GLINT, _bolt(feather, Vector3(side * length * 0.55, 0.014, 0), side, 0.22), k * 0.29 + (0.5 if side > 0.0 else 0.0))
		"star":
			if k == 0 or k == 3:
				_add_fx(Fx.TWINKLE, _piece(feather, MeshKit.sphere_low(), _flame(DarkRaven.palette(look).dust_b), Vector3(side * (length - 0.03), 0.012, 0), Vector3(0.03, 0.03, 0.03)), k * 1.3 + side)
		"divine":
			if k == 0:
				_add_fx(Fx.TWINKLE, _piece(feather, MeshKit.sphere_low(), _flame(Color("fff0b0")), Vector3(side * (length - 0.03), 0.012, 0), Vector3(0.032, 0.032, 0.032)), side * 2.0)


## Extras on the arm of a wing: ice crystals on the coverts, a bolt, plumes of smoke.
func _wing_extra(wing: Node3D, hand: Node3D, fx: String, side: float) -> void:
	match fx:
		"ice":
			for k in 3:
				_piece(wing, MeshKit.prism(), _ice(), Vector3(side * (0.1 + k * 0.1), 0.04, -0.03 + k * 0.01),
					Vector3(0.04, 0.1 - k * 0.015, 0.03), Vector3(-30, 0, -side * (15.0 + k * 12.0)))
			_piece(hand, MeshKit.prism(), _ice(), Vector3(side * 0.02, 0.03, 0.04), Vector3(0.045, 0.12, 0.03), Vector3(-20, 0, -side * 35.0))
		"thunder":
			if fancy:
				_add_fx(Fx.GLINT, _bolt(wing, Vector3(side * 0.24, 0.035, -0.04), side, 0.26), 0.62 + (0.4 if side > 0.0 else 0.0))
		"shadow":
			if fancy:
				_add_fx(Fx.SMOKE, _piece(wing, MeshKit.sphere_low(), _smoke(), Vector3(side * 0.3, 0.0, -0.2), Vector3(0.16, 0.1, 0.16)), 0.5 + side * 0.2)
		"holy", "crown":
			# A rim of the look's metal along the leading edge.
			_piece(wing, MeshKit.sphere_low(), _mat(DarkRaven.palette(look).accent, true, 0.25), Vector3(side * 0.2, 0.02, 0.085), Vector3(0.36, 0.022, 0.025))
		"divine":
			_piece(wing, MeshKit.sphere_low(), _mat(Color("fff0b0"), true, 0.4), Vector3(side * 0.2, 0.02, 0.085), Vector3(0.38, 0.024, 0.028))
			_piece(hand, MeshKit.sphere_low(), _mat(Color("e8b64a"), true, 0.2), Vector3(side * 0.03, 0.012, -0.02), Vector3(0.12, 0.02, 0.1))
		"abyss":
			var p := DarkRaven.palette(look)
			var bright := MeshKit.toon(p.pale, {"rim": true, "emission": 0.9})
			var glow := MeshKit.toon(p.edge, {"rim": true, "emission": 0.7})
			var scale_mat := _mat(p.sheen, true)
			# A bright leading edge, a second layer of scale-like coverts each rimmed in
			# emerald, and glowing tips on the secondaries.
			_piece(wing, MeshKit.sphere_low(), bright, Vector3(side * 0.21, 0.022, 0.088), Vector3(0.42, 0.026, 0.03))
			for k in 4:
				var x := side * (0.06 + k * 0.095)
				_piece(wing, MeshKit.sphere_low(), scale_mat, Vector3(x, 0.024, 0.01), Vector3(0.13, 0.032, 0.15), Vector3(0, side * -10.0, 0))
				_piece(wing, MeshKit.sphere_low(), glow, Vector3(x, 0.022, -0.062), Vector3(0.12, 0.02, 0.028), Vector3(0, side * -10.0, 0))
			for k in 6:
				_piece(wing, MeshKit.sphere_low(), glow, Vector3(side * (0.04 + k * 0.066), -0.004, -0.255), Vector3(0.1, 0.02, 0.05), Vector3(0, side * -6.0, 0))
			_piece(hand, MeshKit.sphere_low(), bright, Vector3(side * 0.06, 0.014, 0.06), Vector3(0.16, 0.022, 0.026))
			_piece(hand, MeshKit.sphere_low(), glow, Vector3(side * 0.04, 0.012, -0.08), Vector3(0.14, 0.02, 0.03))
		"dragon":
			var p := DarkRaven.palette(look)
			var gold := _mat(p.metal, true)
			var scale_mat := _mat(p.scale, true)
			var glow := MeshKit.toon(p.edge, {"rim": true, "emission": 0.7})
			# A gold leading edge, jade scale coverts each rimmed in gold (a gold scale a
			# little bigger behind each jade one), and glowing jade tips on the secondaries.
			_piece(wing, MeshKit.sphere_low(), gold, Vector3(side * 0.21, 0.022, 0.088), Vector3(0.42, 0.028, 0.032))
			for k in 4:
				var x := side * (0.06 + k * 0.095)
				_piece(wing, MeshKit.sphere_low(), gold, Vector3(x, 0.02, 0.006), Vector3(0.145, 0.03, 0.165), Vector3(0, side * -10.0, 0))
				_piece(wing, MeshKit.sphere_low(), scale_mat, Vector3(x, 0.028, 0.014), Vector3(0.12, 0.032, 0.14), Vector3(0, side * -10.0, 0))
			for k in 6:
				_piece(wing, MeshKit.sphere_low(), glow, Vector3(side * (0.04 + k * 0.066), -0.004, -0.255), Vector3(0.1, 0.02, 0.05), Vector3(0, side * -6.0, 0))
			_piece(hand, MeshKit.sphere_low(), gold, Vector3(side * 0.06, 0.014, 0.06), Vector3(0.16, 0.024, 0.028))
			_piece(hand, MeshKit.sphere_low(), glow, Vector3(side * 0.04, 0.012, -0.08), Vector3(0.14, 0.02, 0.03))


## Extras on a tail feather.
func _tail_extra(feather: Node3D, fx: String, length: float, k: int) -> void:
	match fx:
		"fire":
			if fancy:
				_add_fx(Fx.FLAME, _piece(feather, MeshKit.cone(), _flame(Color("ff7a2a")), Vector3(0, 0.003, -length - 0.04), Vector3(0.05, 0.12, 0.03), Vector3(-90, 0, 0)), k * 2.1)
		"ice":
			if k % 2 == 1:
				_piece(feather, MeshKit.prism(), _ice(), Vector3(0, 0.02, -length * 0.55), Vector3(0.035, 0.08, 0.02), Vector3(-60, 0, 0))
		"shadow":
			if fancy and k % 2 == 0:
				_add_fx(Fx.SMOKE, _piece(feather, MeshKit.sphere_low(), _smoke(), Vector3(0, 0, -length), Vector3(0.12, 0.08, 0.12)), k * 0.21 + 0.1)
		"thunder":
			if fancy and k == 2:
				_add_fx(Fx.GLINT, _bolt(feather, Vector3(0, 0.012, -length * 0.6), 1.0, 0.16, true), 0.81)
		"dragon":
			# A gold quill down every tail feather (the streamers are _dragon_extras).
			_piece(feather, MeshKit.sphere_low(), _mat(DarkRaven.palette(look).metal, true, 0.4), Vector3(0, 0.006, -length * 0.55), Vector3(0.016, 0.012, length * 0.8))
		"abyss":
			# An emerald quill down every tail feather (the ribbons are _abyss_extras).
			_piece(feather, MeshKit.sphere_low(), _mat(DarkRaven.palette(look).edge, true, 1.0), Vector3(0, 0.006, -length * 0.55), Vector3(0.018, 0.012, length * 0.8))
		"holy", "star", "divine":
			# The middle pair grows long streamers.
			if (k == 1 or k == 3) and (fx != "star" or int(DarkRaven.palette(look).get("star", 0)) >= 2):
				var streamer := _mat(DarkRaven.palette(look).tip, true, 0.6)
				_piece(feather, MeshKit.sphere_low(), streamer, Vector3((float(k) - 2.0) * 0.02, -0.004, -length - 0.08), Vector3(0.05, 0.014, 0.3), Vector3(0, (float(k) - 2.0) * -6.0, 0))
				_piece(feather, MeshKit.sphere_low(), streamer, Vector3((float(k) - 2.0) * 0.045, -0.004, -length - 0.24), Vector3(0.1, 0.015, 0.11))


## Extras on the head: the crown (Lv.100), plumes (holy), a crest (ice, star ★150+),
## violet fire over the eyes and a floating ring (divine).
func _head_extra(fx: String, p: Dictionary) -> void:
	match fx:
		"crown":
			var gold := _mat(Color("f2c45a"), true, 0.35)
			_piece(_head, MeshKit.cylinder(), gold, Vector3(0, 0.13, -0.01), Vector3(0.12, 0.025, 0.12))
			for k in 5:
				var a := TAU * float(k) / 5.0
				_piece(_head, MeshKit.cone(), gold, Vector3(sin(a) * 0.055, 0.165, -0.01 + cos(a) * 0.055), Vector3(0.028, 0.06, 0.028))
				_piece(_head, MeshKit.sphere_low(), gold, Vector3(sin(a) * 0.055, 0.2, -0.01 + cos(a) * 0.055), Vector3(0.016, 0.016, 0.016))
			_piece(_head, MeshKit.sphere_low(), _mat(Color("b06bff"), false, 0.9), Vector3(0, 0.135, 0.052), Vector3(0.03, 0.03, 0.02))
			# Two crest feathers sweeping back from under the crown.
			for side in [-1.0, 1.0]:
				_piece(_head, MeshKit.sphere_low(), _mat(p.edge, true), Vector3(side * 0.03, 0.12, -0.1), Vector3(0.03, 0.02, 0.16), Vector3(-28, side * 12.0, 0))
		"holy":
			for k in 3:
				var off := float(k) - 1.0
				_piece(_head, MeshKit.sphere_low(), _mat(p.tip, true, 0.5), Vector3(off * 0.03, 0.13 - absf(off) * 0.015, -0.08), Vector3(0.025, 0.018, 0.2 - absf(off) * 0.04), Vector3(-38, off * 14.0, 0))
		"ice":
			for k in 3:
				var off := float(k) - 1.0
				_piece(_head, MeshKit.prism(), _ice(), Vector3(off * 0.04, 0.12 - absf(off) * 0.02, -0.05), Vector3(0.03, 0.09 - absf(off) * 0.025, 0.02), Vector3(-35, 0, off * -25.0))
		"star":
			var i := int(p.get("star", 0))
			if i >= 2:
				_piece(_head, MeshKit.sphere_low(), _mat(p.dust_a, false, 1.2), Vector3(0, 0.1, 0.07), Vector3(0.03, 0.03, 0.018))
			if i >= 3:
				for k in 3:
					var off := float(k) - 1.0
					_piece(_head, MeshKit.sphere_low(), _mat(p.tip, true, 1.0), Vector3(off * 0.03, 0.13 - absf(off) * 0.015, -0.08), Vector3(0.022, 0.016, 0.18 - absf(off) * 0.04), Vector3(-34, off * 16.0, 0))
		"abyss":
			_abyss_crown(p)
		"dragon":
			_dragon_crown(p)
		"divine":
			if fancy:
				for side in [-1.0, 1.0]:
					_add_fx(Fx.FLAME, _piece(_head, MeshKit.cone(), _flame(Color("c080ff")), Vector3(side * 0.09, 0.085, 0.065), Vector3(0.045, 0.12, 0.03), Vector3(-35, 0, side * -30.0)), side * 1.9)
			var halo := Node3D.new()
			halo.name = "Halo"
			halo.position = Vector3(0, 0.21, -0.02)
			_head.add_child(halo)
			_piece(halo, MeshKit.torus(), _mat(Color("f2c45a"), true, 1.1), Vector3.ZERO, Vector3(0.3, 0.16, 0.3))
			for k in 4:
				var a := TAU * float(k) / 4.0 + PI * 0.25
				_piece(halo, MeshKit.sphere_low(), _mat(Color("b06bff"), false, 1.3), Vector3(sin(a) * 0.132, 0, cos(a) * 0.132), Vector3(0.026, 0.026, 0.026))
			if fancy:
				_add_fx(Fx.RING, halo, 0.0)


## The set raven's crown: two abyss horns sweeping back from the brow (the set's
## sigil), each with an emerald flame along its inner curve, a dark circlet with
## three emerald spikes round a hellfire gem, a crest of three long glowing plumes,
## and (rich) emerald fire over the eyes.
func _abyss_crown(p: Dictionary) -> void:
	var horn := _mat(p.horn, true)
	var glow := MeshKit.toon(p.edge, {"rim": true, "emission": 1.2})
	var gem := MeshKit.toon(p.tip, {"unshaded": true, "emission": 2.0})
	var metal := _mat(p.metal, true)
	for side in [-1.0, 1.0]:
		var pts := [Vector3(side * 0.06, 0.1, 0.03), Vector3(side * 0.13, 0.15, 0.0), Vector3(side * 0.18, 0.2, -0.07),
			Vector3(side * 0.175, 0.235, -0.15), Vector3(side * 0.13, 0.245, -0.23)]
		var widths := [0.072, 0.06, 0.046, 0.034]
		for k in 4:
			_segment(_head, MeshKit.cone() if k == 3 else MeshKit.cylinder(), horn, pts[k], pts[k + 1], widths[k])
		for k in 3:
			var inward := Vector3(-side * 0.016, 0.004, 0.012)
			_segment(_head, MeshKit.cone() if k == 2 else MeshKit.cylinder(), glow, pts[k] + inward, pts[k + 1] + inward, 0.016 if k < 2 else 0.012)
	_piece(_head, MeshKit.torus(), metal, Vector3(0, 0.112, 0.0), Vector3(0.21, 0.16, 0.24), Vector3(-12, 0, 0))
	_piece(_head, MeshKit.cone(), glow, Vector3(0, 0.17, 0.085), Vector3(0.03, 0.09, 0.03), Vector3(14, 0, 0))
	for side in [-1.0, 1.0]:
		_piece(_head, MeshKit.cone(), glow, Vector3(side * 0.06, 0.15, 0.06), Vector3(0.022, 0.06, 0.022), Vector3(10, 0, side * -14.0))
	_piece(_head, MeshKit.box(), gem, Vector3(0, 0.122, 0.112), Vector3(0.042, 0.042, 0.02), Vector3(-12, 0, 45))
	for k in 3:
		var off := float(k) - 1.0
		_piece(_head, MeshKit.sphere_low(), _mat(p.sheen, true), Vector3(off * 0.032, 0.125 - absf(off) * 0.015, -0.1), Vector3(0.03, 0.02, 0.26 - absf(off) * 0.05), Vector3(-30, off * 15.0, 0))
		_piece(_head, MeshKit.sphere_low(), glow, Vector3(off * 0.045, 0.165 - absf(off) * 0.015, -0.21), Vector3(0.028, 0.016, 0.1), Vector3(-30, off * 15.0, 0))
	if fancy:
		for side in [-1.0, 1.0]:
			_add_fx(Fx.FLAME, _piece(_head, MeshKit.cone(), _flame(p.edge), Vector3(side * 0.09, 0.085, 0.065), Vector3(0.045, 0.13, 0.03), Vector3(-40, 0, side * -32.0)), side * 1.9)


## The rest of the set raven: the hellfire sigil on the breast and emerald lines
## along the flanks, the three tail ribbons (every quality), and when rich the
## wing afterimages, the turning rune ring with its floating shards and the light.
func _abyss_extras(p: Dictionary, edge: Material) -> void:
	var horn := _mat(p.horn, true)
	var gem := MeshKit.toon(p.tip, {"unshaded": true, "emission": 2.0})
	_piece(_body, MeshKit.box(), gem, Vector3(0, -0.02, 0.29), Vector3(0.06, 0.06, 0.026), Vector3(-20, 0, 45))
	# An emerald ruff of hackles round the neck, under the head.
	for k in 7:
		var a := PI * (float(k) / 6.0 - 0.5) * 1.5
		_piece(_body, MeshKit.cone(), edge, Vector3(sin(a) * 0.12, 0.09 + cos(a) * 0.03, 0.2 + cos(a) * 0.03), Vector3(0.04, 0.1, 0.03), Vector3(-95, 0, -rad_to_deg(a) * 0.8))
	for side in [-1.0, 1.0]:
		_segment(_body, MeshKit.cylinder(), horn, Vector3(side * 0.04, -0.06, 0.28), Vector3(side * 0.085, 0.0, 0.26), 0.022)
		_segment(_body, MeshKit.cone(), horn, Vector3(side * 0.085, 0.0, 0.26), Vector3(side * 0.07, 0.06, 0.24), 0.02)
		# Emerald-rimmed scales down the back, in chevrons.
		for k in 3:
			_piece(_body, MeshKit.sphere_low(), edge, Vector3(side * 0.045, 0.165 - k * 0.012, 0.1 - k * 0.11), Vector3(0.016, 0.014, 0.12 - k * 0.015), Vector3(0, side * 32.0, 0))
		for k in 2:
			_piece(_body, MeshKit.sphere_low(), edge, Vector3(side * (0.14 - k * 0.012), 0.03 - k * 0.06, -0.04 - k * 0.06), Vector3(0.016, 0.024, 0.26 - k * 0.06), Vector3(0, side * 6.0, 0))
	# Three long ribbons stream from the tail, the middle one longest, each a chain of
	# pivots (rippled in _animate) of dark cloth with an emerald core and a gem at the end.
	var cloth := _mat(p.cloth, true)
	var core := MeshKit.toon(p.edge, {"rim": true, "emission": 1.0})
	for r in 3:
		var off := float(r) - 1.0
		var parent: Node3D = _tail
		var segments := 7 if r == 1 else 6
		var seg := 0.13 if r == 1 else 0.115
		for j in segments:
			var pivot := Node3D.new()
			pivot.position = Vector3(off * 0.035, -0.012, -0.12) if j == 0 else Vector3(0, 0, -seg)
			if j == 0:
				pivot.rotation_degrees.y = off * 14.0
			parent.add_child(pivot)
			var w := lerpf(0.075, 0.035, float(j) / float(segments - 1))
			_piece(pivot, MeshKit.sphere_low(), cloth, Vector3(0, 0, -seg * 0.5), Vector3(w, 0.008, seg * 1.3))
			_piece(pivot, MeshKit.sphere_low(), core, Vector3(0, 0.003, -seg * 0.5), Vector3(w * 0.32, 0.01, seg * 1.25))
			_ribbons.append(pivot)
			_ribbon_phase.append(float(j) * 0.9 + float(r) * 1.3)
			parent = pivot
		_piece(parent, MeshKit.box(), gem, Vector3(0, 0, -seg - 0.02), Vector3(0.045, 0.01, 0.045), Vector3(0, 45, 0))
	if not fancy:
		return
	# The wing afterimages: emerald silhouettes of arm and hand a beat behind the wing.
	_ghost_mat = (MeshKit.toon(p.edge, {"unshaded": true, "alpha": 0.3}) as StandardMaterial3D).duplicate()
	_ghost_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_ghost_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	for side in [-1.0, 1.0]:
		var ghost := Node3D.new()
		ghost.name = "WingGhost"
		ghost.position = Vector3(side * 0.12, 0.08, 0.08)
		ghost.visible = false
		_body.add_child(ghost)
		_piece(ghost, MeshKit.sphere_low(), _ghost_mat, Vector3(side * 0.21, -0.01, -0.08), Vector3(0.46, 0.01, 0.38))
		var hand := Node3D.new()
		hand.position = Vector3(side * 0.4, 0, 0)
		ghost.add_child(hand)
		for k in 3:
			var feather := Node3D.new()
			feather.position = Vector3(side * 0.05, 0, -0.02 - k * 0.07)
			feather.rotation_degrees.y = side * (8.0 - k * 26.0)
			hand.add_child(feather)
			_piece(feather, MeshKit.sphere_low(), _ghost_mat, Vector3(side * 0.27, -0.01, 0), Vector3(0.6 - k * 0.06, 0.01, 0.17))
		_ghosts.append(ghost)
		_ghost_hands.append(hand)
	# The rune ring round the bird, level, turning; five shards counter-turning outside it.
	var ring := Node3D.new()
	ring.name = "RuneRing"
	ring.position = Vector3(0, 0.24, -0.02)
	_root.add_child(ring)
	var band := MeshKit.toon(p.edge, {"unshaded": true, "alpha": 0.7, "emission": 1.4})
	_piece(ring, MeshKit.torus(), band, Vector3.ZERO, Vector3(1.2, 0.12, 1.2))
	for k in 8:
		var a := TAU * float(k) / 8.0
		_piece(ring, MeshKit.box(), gem, Vector3(sin(a), 0.0, cos(a)) * 0.6, Vector3(0.03, 0.022, 0.07), Vector3(0, rad_to_deg(a), 0))
	_add_fx(Fx.ORBIT, ring, 0.0)
	var shards := Node3D.new()
	shards.name = "RuneShards"
	shards.position = ring.position
	_root.add_child(shards)
	for k in 5:
		var a := TAU * float(k) / 5.0
		var shard := Node3D.new()
		shard.position = Vector3(sin(a), 0.05 * sin(a * 2.0), cos(a)) * 0.78
		shards.add_child(shard)
		_piece(shard, MeshKit.prism(), gem, Vector3(0, 0.04, 0), Vector3(0.05, 0.09, 0.05))
		_piece(shard, MeshKit.prism(), gem, Vector3(0, -0.025, 0), Vector3(0.05, 0.05, 0.05), Vector3(180, 0, 0))
		_add_fx(Fx.SHARD, shard, float(k) * 1.3)
	_add_fx(Fx.ORBIT, shards, -0.01)
	# A soft emerald light (desktop, high quality, no memory pressure, a light free).
	if not MemoryGuard.phone() and VfxBudget.can_light():
		_light = OmniLight3D.new()
		_light.name = "AbyssLight"
		_light.light_color = p.edge
		_light.light_energy = 0.55
		_light.omni_range = 2.2
		_light.position = Vector3(0, 0.22, 0)
		_root.add_child(_light)
		VfxBudget.track_light(_light)


## The Dragon God raven's head: branching gold dragon horns sweeping back from the
## brow, a jade mane down the nape, two long gold whiskers curling from the beak, the
## class's gem on the brow and (rich) jade fire over the eyes.
func _dragon_crown(p: Dictionary) -> void:
	var gold := _mat(p.metal, true)
	var glow := MeshKit.toon(p.edge, {"rim": true, "emission": 1.1})
	var jade := _mat(p.scale, true)
	var gem := MeshKit.toon(p.pearl, {"unshaded": true, "emission": 1.8})
	for side in [-1.0, 1.0]:
		# The horn: a gold antler sweeping back from the brow, one tine rising from it.
		var pts := [Vector3(side * 0.05, 0.11, 0.03), Vector3(side * 0.075, 0.16, -0.02), Vector3(side * 0.09, 0.2, -0.09), Vector3(side * 0.085, 0.225, -0.17)]
		var widths := [0.05, 0.04, 0.028]
		for k in 3:
			_segment(_head, MeshKit.cone() if k == 2 else MeshKit.cylinder(), gold, pts[k], pts[k + 1], widths[k])
		_segment(_head, MeshKit.cone(), gold, pts[1], pts[1] + Vector3(side * 0.03, 0.06, 0.015), 0.02)
		for k in 2:
			var inward := Vector3(-side * 0.014, 0.006, 0.01)
			_segment(_head, MeshKit.cone() if k == 1 else MeshKit.cylinder(), glow, pts[k] + inward, pts[k + 1] + inward, 0.014)
		# The whisker: a thin gold strand curling out and down from the base of the beak.
		var w := [Vector3(side * 0.035, -0.005, 0.17), Vector3(side * 0.09, -0.025, 0.16), Vector3(side * 0.14, -0.07, 0.1), Vector3(side * 0.16, -0.13, 0.02), Vector3(side * 0.15, -0.18, -0.05)]
		for k in 4:
			_segment(_head, MeshKit.cone() if k == 3 else MeshKit.cylinder(), gold, w[k], w[k + 1], 0.01 - k * 0.0012)
		_piece(_head, MeshKit.sphere_low(), glow, w[4], Vector3(0.018, 0.018, 0.018))
	# The jade mane: glowing spikes down the nape, longest in the middle.
	for k in 5:
		var off := float(k) - 2.0
		_piece(_head, MeshKit.cone(), glow if k % 2 == 0 else jade, Vector3(off * 0.028, 0.1 - absf(off) * 0.012, -0.09 - absf(off) * 0.01),
			Vector3(0.03, 0.15 - absf(off) * 0.025, 0.02), Vector3(-120 + absf(off) * 6.0, off * 14.0, 0))
	# A gold brow crest round the class's gem.
	_piece(_head, MeshKit.torus(), gold, Vector3(0, 0.1, 0.075), Vector3(0.07, 0.05, 0.07), Vector3(-70, 0, 0))
	_piece(_head, MeshKit.sphere_low(), gem, Vector3(0, 0.1, 0.085), Vector3(0.034, 0.034, 0.03))
	if fancy:
		for side in [-1.0, 1.0]:
			_add_fx(Fx.FLAME, _piece(_head, MeshKit.cone(), _flame(p.eye), Vector3(side * 0.09, 0.085, 0.065), Vector3(0.04, 0.11, 0.03), Vector3(-40, 0, side * -32.0)), side * 1.9)


## The rest of the Dragon God raven: gold-rimmed jade scales down the breast, a gold
## dorsal ridge, a ruff of jade and gold hackles, its tail streamers (every quality: two
## trailing gold whiskers round a jade fin streamer), and when rich the jade wing
## afterimages, the dragon pearl circling it, the scepter's breath round its body and
## the light.
func _dragon_extras(p: Dictionary, edge: Material) -> void:
	var gold := _mat(p.metal, true)
	var jade := _mat(p.scale, true)
	var gem := MeshKit.toon(p.pearl, {"unshaded": true, "emission": 1.8})
	# Breast scales: overlapping rows of jade plates, each on a slightly bigger gold one
	# (its rim), offset row to row like a dragon's belly.
	for r in 6:
		var n := 4 if r % 2 == 0 else 3
		var y := 0.06 - r * 0.042
		for i in n:
			var x := (float(i) - float(n - 1) * 0.5) * 0.046
			var at := Vector3(x, y, 0.292 - absf(x) * 0.5 - absf(y + 0.04) * 0.25)
			var turn := Vector3(-18, x * 260.0, 0)
			_piece(_body, MeshKit.sphere_low(), gold, at, Vector3(0.05, 0.046, 0.014), turn)
			_piece(_body, MeshKit.sphere_low(), jade, at + Vector3(0, 0.005, 0.004), Vector3(0.04, 0.036, 0.014), turn)
	_piece(_body, MeshKit.sphere_low(), gem, Vector3(0, 0.1, 0.27), Vector3(0.04, 0.04, 0.03))
	# A ruff of hackles round the neck, jade and gold in turn.
	for k in 7:
		var a := PI * (float(k) / 6.0 - 0.5) * 1.5
		_piece(_body, MeshKit.cone(), edge if k % 2 == 0 else gold, Vector3(sin(a) * 0.12, 0.09 + cos(a) * 0.03, 0.2 + cos(a) * 0.03), Vector3(0.04, 0.1, 0.03), Vector3(-95, 0, -rad_to_deg(a) * 0.8))
	# The dorsal ridge: gold spines down the back, a jade glow along their foot.
	for k in 5:
		var z := 0.12 - k * 0.075
		_piece(_body, MeshKit.cone(), gold, Vector3(0, 0.155 - k * 0.006, z), Vector3(0.03, 0.07 - k * 0.006, 0.04), Vector3(-30, 0, 0))
	_piece(_body, MeshKit.sphere_low(), edge, Vector3(0, 0.15, -0.03), Vector3(0.02, 0.016, 0.36))
	# Gold chevrons down the back either side of the ridge, a jade line along each flank.
	for side in [-1.0, 1.0]:
		for k in 3:
			_piece(_body, MeshKit.sphere_low(), gold, Vector3(side * 0.05, 0.16 - k * 0.012, 0.09 - k * 0.11), Vector3(0.016, 0.014, 0.12 - k * 0.015), Vector3(0, side * 32.0, 0))
		_piece(_body, MeshKit.sphere_low(), edge, Vector3(side * 0.14, 0.02, -0.06), Vector3(0.016, 0.022, 0.26), Vector3(0, side * 6.0, 0))
	# The tail: two long whiskers (gold strand, a jade glow, a gold tuft) round a wide jade
	# fin streamer ending in a gold-edged fin, each a chain of pivots rippled in _animate.
	var core := MeshKit.toon(p.edge, {"rim": true, "emission": 1.0})
	var cloth := _mat(p.cloth, true)
	for r in 3:
		var off := float(r) - 1.0
		var fin := r == 1
		var parent: Node3D = _tail
		var segments := 7 if fin else 6
		var seg := 0.12 if fin else 0.13
		for j in segments:
			var pivot := Node3D.new()
			pivot.position = Vector3(off * 0.05, -0.012, -0.12) if j == 0 else Vector3(0, 0, -seg)
			if j == 0:
				pivot.rotation_degrees.y = off * 20.0
			parent.add_child(pivot)
			var t := float(j) / float(segments - 1)
			if fin:
				var w := lerpf(0.08, 0.05, t)
				_piece(pivot, MeshKit.sphere_low(), cloth, Vector3(0, 0, -seg * 0.5), Vector3(w, 0.008, seg * 1.3))
				_piece(pivot, MeshKit.sphere_low(), core, Vector3(0, 0.003, -seg * 0.5), Vector3(w * 0.3, 0.01, seg * 1.25))
				for side in [-1.0, 1.0]:
					_piece(pivot, MeshKit.sphere_low(), gold, Vector3(side * w * 0.5, 0.0, -seg * 0.5), Vector3(0.012, 0.009, seg * 1.2))
			else:
				_piece(pivot, MeshKit.sphere_low(), gold, Vector3(0, 0, -seg * 0.5), Vector3(0.022 - t * 0.008, 0.016 - t * 0.006, seg * 1.25))
				_piece(pivot, MeshKit.sphere_low(), core, Vector3(0, 0.004, -seg * 0.5), Vector3(0.01, 0.018, seg * 1.1))
			_ribbons.append(pivot)
			_ribbon_phase.append(float(j) * 0.9 + float(r) * 1.3)
			parent = pivot
		if fin:
			# The dragon's tail fin: three gold-edged jade lobes fanned out.
			for k in 3:
				var a := (float(k) - 1.0) * 34.0
				var lobe := Vector3(sin(deg_to_rad(a)) * 0.07, 0, -seg - 0.07 * cos(deg_to_rad(a)))
				_piece(parent, MeshKit.sphere_low(), gold, lobe, Vector3(0.075, 0.01, 0.17), Vector3(0, a, 0))
				_piece(parent, MeshKit.sphere_low(), jade, lobe + Vector3(0, 0.004, 0.005), Vector3(0.055, 0.012, 0.14), Vector3(0, a, 0))
		else:
			_piece(parent, MeshKit.cone(), core, Vector3(0, 0, -seg - 0.04), Vector3(0.05, 0.1, 0.02), Vector3(-90, 0, 0))
	if not fancy:
		return
	# The wing afterimages: jade silhouettes of arm and hand a beat behind the wing.
	_ghost_mat = (MeshKit.toon(p.edge, {"unshaded": true, "alpha": 0.3}) as StandardMaterial3D).duplicate()
	_ghost_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_ghost_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	for side in [-1.0, 1.0]:
		var ghost := Node3D.new()
		ghost.name = "WingGhost"
		ghost.position = Vector3(side * 0.12, 0.08, 0.08)
		ghost.visible = false
		_body.add_child(ghost)
		_piece(ghost, MeshKit.sphere_low(), _ghost_mat, Vector3(side * 0.21, -0.01, -0.08), Vector3(0.46, 0.01, 0.38))
		var hand := Node3D.new()
		hand.position = Vector3(side * 0.4, 0, 0)
		ghost.add_child(hand)
		for k in 3:
			var feather := Node3D.new()
			feather.position = Vector3(side * 0.05, 0, -0.02 - k * 0.07)
			feather.rotation_degrees.y = side * (8.0 - k * 26.0)
			hand.add_child(feather)
			_piece(feather, MeshKit.sphere_low(), _ghost_mat, Vector3(side * 0.27, -0.01, 0), Vector3(0.6 - k * 0.06, 0.01, 0.17))
		_ghosts.append(ghost)
		_ghost_hands.append(hand)
	# The dragon pearl circling the bird in a gold ring, a trail of two jade wisps behind it.
	var orbit := Node3D.new()
	orbit.name = "DragonPearl"
	orbit.position = Vector3(0, 0.3, -0.02)
	_root.add_child(orbit)
	var pearl := Vector3(0.66, 0, 0)
	_piece(orbit, MeshKit.sphere_low(), gem, pearl, Vector3(0.075, 0.075, 0.075))
	_piece(orbit, MeshKit.sphere_low(), MeshKit.toon(Color.WHITE, {"unshaded": true, "emission": 2.0}), pearl + Vector3(0.012, 0.02, 0.02), Vector3(0.022, 0.022, 0.022))
	_piece(orbit, MeshKit.torus(), _mat(p.metal, true, 0.6), pearl, Vector3(0.13, 0.08, 0.13), Vector3(0, 0, 90))
	var wisp := MeshKit.toon(p.edge, {"unshaded": true, "alpha": 0.55, "emission": 1.2})
	for k in 2:
		var a := -0.22 * float(k + 1)
		_piece(orbit, MeshKit.sphere_low(), wisp, Vector3(cos(a), 0, sin(a)) * 0.66, Vector3(0.05, 0.03, 0.05) * (1.0 - 0.3 * k))
	_add_fx(Fx.ORBIT, orbit, 0.0)
	# The scepter's breath: its jade wisp shell (DragonGearArt) curling up round the body.
	_breath = MeshInstance3D.new()
	_breath.name = "DragonBreath"
	_breath.mesh = DragonGearArt._breath_shell()
	_breath.position = Vector3(0, -0.05, 0.0)
	_breath.scale = Vector3(0.95, 0.85, 1.25)
	_breath.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_breath.set_meta("no_outline", true)
	_breath.material_override = DarkRaven._breath_material()
	_root.add_child(_breath)
	# A soft jade light (desktop, high quality, no memory pressure, a light free).
	if not MemoryGuard.phone() and VfxBudget.can_light():
		_light = OmniLight3D.new()
		_light.name = "DragonLight"
		_light.light_color = p.edge
		_light.light_energy = 0.55
		_light.omni_range = 2.2
		_light.position = Vector3(0, 0.22, 0)
		_root.add_child(_light)
		VfxBudget.track_light(_light)


## The Dragon God raven's breath: DragonGearArt's wisp shader, softer round a body.
static func _breath_material() -> ShaderMaterial:
	if _breath_mat == null:
		_breath_mat = ShaderMaterial.new()
		_breath_mat.shader = DragonGearArt.BREATH_SHADER
		_breath_mat.render_priority = 1
		_breath_mat.set_shader_parameter("opacity", 0.3)
		MaterialKeeper.keep(_breath_mat)
	return _breath_mat


## Merges the set raven's static parts: under each moving pivot (body, head, wings,
## hands, legs, tail feathers, ribbon segments, afterimages, the extras that move)
## every part of one material becomes one mesh, so the grand bird costs about as
## many draws as the emperor raven. The merged meshes are cached (_baked).
func _bake() -> void:
	var pivots: Array[Node3D] = [_root, _body, _head, _tail]
	pivots.append_array(_wings)
	pivots.append_array(_hands)
	pivots.append_array(_feet)
	pivots.append_array(_tail_feathers)
	pivots.append_array(_ribbons)
	pivots.append_array(_ghosts)
	pivots.append_array(_ghost_hands)
	pivots.append_array(_fx)
	if _beak != null:
		pivots.append(_beak)
	var moving := {}
	for pivot in pivots:
		moving[pivot] = true
	for i in pivots.size():
		var pivot := pivots[i]
		var parts: Array[MeshInstance3D] = []
		var places: Array[Transform3D] = []
		_gather(pivot, Transform3D.IDENTITY, moving, parts, places)
		var groups: Array[Material] = []
		var group_of := PackedInt32Array()
		for part in parts:
			if not groups.has(part.material_override):
				groups.append(part.material_override)
			group_of.append(groups.find(part.material_override))
		for g in groups.size():
			var mat := groups[g]
			var picked: Array[int] = []
			for k in parts.size():
				if group_of[k] == g:
					picked.append(k)
			if picked.size() < 2:
				continue
			var key := "%d|%d|%d|%d" % [look, int(fancy), i, g]
			if not _baked.has(key):
				if _baked.size() >= BAKE_LIMIT:
					_baked.erase(_baked.keys()[0])
				_baked[key] = _merge(parts, places, picked)
			var merged := MeshInstance3D.new()
			merged.name = "Baked"
			merged.mesh = _baked[key]
			merged.material_override = mat
			merged.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pivot.add_child(merged)
			for k in picked:
				parts[k].free()
	_prune(_root, moving)


## The static parts under [param node] down to the next moving pivot, with their
## places relative to the pivot.
func _gather(node: Node, at: Transform3D, moving: Dictionary, parts: Array[MeshInstance3D], places: Array[Transform3D]) -> void:
	for child in node.get_children():
		if moving.has(child) or not (child is Node3D):
			continue
		var place := at * (child as Node3D).transform
		if child is MeshInstance3D:
			parts.append(child)
			places.append(place)
		_gather(child, place, moving, parts, places)


## Frees the empty static holders (feather pivots) a bake has left behind.
func _prune(node: Node, moving: Dictionary) -> void:
	for child in node.get_children():
		_prune(child, moving)
		if child.get_child_count() == 0 and not moving.has(child) and child.get_class() == "Node3D":
			child.free()


## One mesh of the picked parts, each in its place (vertices, normals, indices).
static func _merge(parts: Array[MeshInstance3D], places: Array[Transform3D], picked: Array[int]) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var index := PackedInt32Array()
	for k in picked:
		var mesh := parts[k].mesh
		var arrays: Array = MeshArrays.of(mesh)
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var place := places[k]
		var turn := place.basis.inverse().transposed()
		var base := verts.size()
		for j in v.size():
			verts.append(place * v[j])
			normals.append((turn * n[j]).normalized() if j < n.size() else Vector3.UP)
		var idx: Variant = arrays[Mesh.ARRAY_INDEX]
		if idx is PackedInt32Array and not (idx as PackedInt32Array).is_empty():
			for j in (idx as PackedInt32Array):
				index.append(base + j)
		else:
			for j in v.size():
				index.append(base + j)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_INDEX] = index
	var merged := ArrayMesh.new()
	merged.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	return merged


## A part stretched from [param a] to [param b] (its Y axis), [param width] across.
func _segment(parent: Node3D, mesh: Mesh, mat: Material, a: Vector3, b: Vector3, width: float) -> MeshInstance3D:
	var d := b - a
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var basis := Basis(Quaternion(Vector3.UP, d.normalized())) if d.length_squared() > 0.000001 else Basis.IDENTITY
	mi.transform = Transform3D(basis * Basis.from_scale(Vector3(width, d.length(), width)), (a + b) * 0.5)
	parent.add_child(mi)
	return mi


## A zigzag lightning glint of three thin bars.
func _bolt(parent: Node3D, at: Vector3, side: float, size: float, along := false) -> Node3D:
	var bolt := Node3D.new()
	bolt.position = at
	if along:
		bolt.rotation_degrees = Vector3(0, 90, 0)
	parent.add_child(bolt)
	var mat := _flame(Color("e8fbff"))
	var zig := [Vector3(-0.32, 0, 0.1), Vector3(0, 0, -0.06), Vector3(0.32, 0, 0.08)]
	var ang := [side * 35.0, side * -40.0, side * 35.0]
	for k in 3:
		_piece(bolt, MeshKit.box(), mat, zig[k] * size, Vector3(size * 0.46, 0.012, 0.032), Vector3(0, ang[k], 0))
	return bolt


func _add_fx(kind: int, node: Node3D, phase: float) -> void:
	_fx.append(node)
	_fx_kind.append(kind)
	_fx_phase.append(phase)
	_fx_scale.append(node.scale)
	_fx_at.append(node.position)


## Bright unshaded fire / spark material.
func _flame(color: Color) -> StandardMaterial3D:
	return MeshKit.toon(color, {"unshaded": true, "emission": 2.2})


func _ice() -> StandardMaterial3D:
	return MeshKit.toon(Color("c8f0ff"), {"alpha": 0.82, "emission": 0.45} if fancy else {"alpha": 0.82})


func _smoke() -> StandardMaterial3D:
	return MeshKit.toon(Color(0.66, 0.4, 1.0), {"unshaded": true, "alpha": 0.42})


func _piece(parent: Node3D, mesh: Mesh, mat: Material, at: Vector3, size: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshKit.part(parent, mesh, mat, at, size, rot)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
