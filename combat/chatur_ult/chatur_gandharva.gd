extends "res://combat/chatur_ult/_chatur_ult.gd"
## Bard จตุรเทพ: สายพิณตัดฟ้า, the strings that cut the sky. Two colossal swan harps stand at
## the two sides of the field, nine strings are strung across it, and the bard plays it: five
## plucks strike every foe picked (ChaturSkillData.BEATS), then all nine are drawn back in one
## silent breath and let go together. Not a song: it touches no song and takes no song's slot.
##
## The instrument is _sky_harp.gd (all the drawing); here are who is struck, what each string
## is laid and pulled through, and the notes. The melody has nine notes and five blows: a
## string that strikes lies low through a body and is heard with its blow; the four between are
## the run-up to the next one, their crescents dive and land with it.

const SkyHarp := preload("res://combat/chatur_ult/_sky_harp.gd")
## The strings' tuning, in semitones from the sample's E5 (A major without its fourth and
## seventh, from A4 to E6).
const TUNING := [-7, -5, -3, 0, 2, 5, 7, 9, 12]
const STRING_SOUND := &"harp_string"
const CHORD_SOUND := &"harp_chord"

var harp: Node3D
var _before := 0.0
## The foes as the strings were laid through them.
var _laid: Array[Node3D] = []


static func warm(slicer: SceneTree = null) -> void:
	await SkyHarp.warm(slicer)


## One note of the harp: [param string] low (0) to high (8).
static func note(own_cast: bool, at: Vector3, string: int, db: float) -> void:
	var pitch := pow(2.0, float(TUNING[string]) / 12.0)
	var id: StringName = STRING_SOUND if AudioManager.has_sound(STRING_SOUND) else &"lute_strum"
	if own_cast:
		AudioManager.play_sfx(id, db, 0.0, pitch)
	else:
		AudioManager.play_sfx_at(at, id, db - 4.0, pitch)


func stage_open() -> void:
	if not is_instance_valid(_field) or not is_instance_valid(caster):
		return
	harp = SkyHarp.claim(caster, mid)
	if harp == null:
		harp = SkyHarp.stand(_field as Node3D, mid, atan2(cam_dir.x, cam_dir.z), own and not K.lean())
	if harp == null:
		return
	var spots: Array[Vector3] = []
	for foe in live_foes():
		_laid.append(foe)
		spots.append(Kit.hit_point(foe))
	harp.string_up(spots)
	harp.draw_to(_hand())
	harp.play(0.0)


## Where the bard's hand is on the instrument.
func _hand() -> Vector3:
	return caster.global_position + Vector3.UP * 1.25 + Kit.facing(caster) * 0.35


func _process(delta: float) -> void:
	super(delta)
	if gone:
		return
	_play(_before, clock)
	_before = clock


## What happens between the blows: the strings pulled, plucked and heard, drawn and let go.
func _play(from: float, to: float) -> void:
	var played := is_instance_valid(harp)
	if played:
		if to >= SkyHarp.DRAW_AT - 0.1 and from < SkyHarp.LOOSE_AT:
			harp.draw_to(_hand())
		for i: int in harp.due(to, from):
			var foe := _under(i)
			if foe:
				harp.pull(i, Kit.hit_point(foe))
		harp.play(to)
	for pluck: Array in SkyHarp.MELODY:
		if float(pluck[1]) > from and float(pluck[1]) <= to:
			var string := int(pluck[0])
			# An AI's harp is heard with its blows only: fewer voices at once.
			if own or string in SkyHarp.LOW:
				note(own, mid, string, -3.0 if string in SkyHarp.LOW else -5.0)
			if played:
				harp.draw_to(_hand())
				harp.strum(string)
	if SkyHarp.LOOSE_AT > from and SkyHarp.LOOSE_AT <= to:
		Kit.sound(own, mid, CHORD_SOUND, -1.0)
		if played:
			harp.strum(-1)


## The living foe string [param i] is pulled through: the one it was laid through, or another.
func _under(i: int) -> Node3D:
	var k := int(harp.aims.get(i, i))
	if k < _laid.size() and Kit.valid(caster, by_hero, _laid[k]):
		return _laid[k]
	var live := live_foes()
	return live[i % live.size()] if not live.is_empty() else null


func stage_beat(index: int, live: Array[Node3D]) -> void:
	var last := index == _beats.size() - 1
	if is_instance_valid(harp):
		var points := []
		var girths := []
		for foe in live:
			points.append(Kit.hit_point(foe))
			girths.append(Kit.body(foe))
		harp.play(clock)
		harp.cut(points, -1 if last else SkyHarp.LOW[index], girths)
	if last:
		for foe in live:
			_throw(foe)
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Vector3(1, 0, 0.2) if not last else Vector3(0.1, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET * (1.0 if last else 0.45), 0.55 if last else 0.18, 0.1 if last else 0.02)


## The last chord throws a common monster into the air; what does not budge staggers.
func _throw(foe: Node3D) -> void:
	var mob := foe as Mob
	if mob == null or cosmetic or not is_instance_valid(mob.visual):
		return
	if SkillFeel.resists(mob):
		SkillFeel.stagger(mob, 0.16)
	else:
		SkillFeel.launch(caster, mob, Kit.flat(mob.global_position - mid).normalized(), 1.7, false)


## It rings on after the last blow, its strings break, it goes.
func linger() -> float:
	return maxf(SkyHarp.OVER - ChaturSkillData.ends_at(cls), 0.0)


## The instrument goes with its cast: at once when it is played out, in a breath when the
## caster fell or left.
func _exit_tree() -> void:
	super()
	if is_instance_valid(harp) and not harp.is_queued_for_deletion():
		if harp.over:
			harp.queue_free()
		else:
			harp.let_go()
	harp = null
