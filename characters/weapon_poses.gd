class_name WeaponPoses
extends RefCounted
## Load equipment-aware upper-body clips baked offline for each rig/class.
## Runtime animation remains AnimationPlayer interpolation, without runtime IK.
## Legs, root motion, length and skill release times remain those of the source.

const SAMPLES := 30.0
const DIRECTORY := "res://assets/animations/weapon_poses/"
## The Bard's clips (besides the stance, Spellcasting) in which only the left hand is
## posed, holding the lute's neck below the chin.
const BARD_LEFT_CLIPS := ["Cheer", "Spellcast_Shoot", "Spellcast_Raise", "Spellcast_Long", "1H_Melee_Attack_Chop", "Martial_GroundSlam"]
## The gunslinger's clips in which its twin pistols are aimed (besides the carry clips):
## [right hand aims, left hand aims, arms out to the sides] for each (_gun_hold). Its basic
## shots alternate Spellcast_Shoot (the right pistol) and 1H_Melee_Attack_Stab (the left).
const GUN_CLIPS := {
	"Spellcast_Shoot": [true, false, false], "1H_Melee_Attack_Stab": [false, true, false],
	"Spellcast_Long": [true, true, false], "Dualwield_Melee_Attack_Chop": [true, true, false],
	"2H_Melee_Attack_Spin": [false, false, true],
}

const MOON_CLIPS := {
	"Spellcast_Shoot": [true, false, false], "1H_Melee_Attack_Slice_Horizontal": [false, true, false],
	"Spellcast_Long": [true, true, false], "Spellcast_Raise": [false, false, true],
}

## The Dark Lord's long chant: the scepter is raised out to his right, clear of his face, and
## comes back to the clip's own motion at both ends.
const LORD_CLIPS := ["Spellcast_Long"]

## The Defender's great shield: the handle from the left shoulder in arm lengths (+X the
## hero's left, +Y up, +Z ahead). It is carried ahead of the left hip, low enough to look
## over at a run; braced ("Blocking") or driven home ("Block_Attack") it stands upright
## before the hero like the wall it is; "Cheer" heaves it twice at his side: [share of the clip, handle, yaw (+ to the left)].
const SHIELD_CARRY := Vector3(0.16, -0.66, 0.62)
const SHIELD_CLIPS := {
	"Blocking": [[0.18, Vector3(-0.42, -0.72, 0.8), 0.0], [0.82, Vector3(-0.42, -0.72, 0.8), 0.0]],
	"Block_Attack": [[0.2, Vector3(-0.12, -0.62, 0.4), 24.0], [0.45, Vector3(-0.38, -0.62, 0.92), -4.0], [0.7, Vector3(-0.38, -0.68, 0.8), 0.0]],
	"Cheer": [[0.2, Vector3(0.34, -0.66, 0.6), 12.0], [0.4, Vector3(0.36, -0.44, 0.66), 12.0], [0.6, Vector3(0.34, -0.66, 0.6), 12.0], [0.8, Vector3(0.36, -0.44, 0.66), 12.0]],
}

## The Warrior's great blade beside his face, never before it. "Spellcast_Raise" is a lift of
## its own, out at his right and up: [seconds, hand from the right shoulder in arm lengths
## (+X the hero's left, +Y up, +Z ahead), the way the blade points]; null is the carry.
const SWORD_RAISE := [
	[0.0, null, null],
	[0.26, Vector3(-0.7, -0.36, 0.36), Vector3(-0.95, 0.3, 0.3)],
	[0.8, Vector3(-0.8, 0.5, -0.14), Vector3(-0.3, 1.0, 0.0)],
	[1.5, Vector3(-0.8, 0.52, -0.14), Vector3(-0.3, 1.0, 0.0)],
	[9.0, null, null],
]
## The wind-up of a cut held out at his right instead of before the face: [seconds of the
## blow, from which on the clip is its own again, the hand, the way of the blade].
const SWORD_OUT := {"1H_Melee_Attack_Slice_Diagonal": [0.42, Vector3(-0.68, -0.05, 0.05), Vector3(-0.62, 0.8, -0.3)]}

## The hammer (GearedHammer). Poses as the umbrella's below. Its great head never goes up before
## the face: from the carry it dips past the belt to his right side, and rises from there.
const HAMMER_CARRY := [Vector3(-0.2, -0.74, 0.56), 92.0, 34.0, 25.0]

const HAMMER_CLIPS := {
	"1H_Melee_Attack_Chop": [[0.1, Vector3(-0.44, -0.6, 0.42), -40.0, 0.0, 30.0], [0.18, Vector3(-0.56, -0.2, 0.22), -86.0, 48.0, 20.0], [0.24, Vector3(-0.26, 0.14, 0.12), -8.0, 98.0, 0.0], [0.43, Vector3(-0.14, -0.4, 0.72), 4.0, -34.0, 0.0], [0.6, Vector3(-0.14, -0.44, 0.68), 4.0, -40.0, 0.0]],
	"Martial_GroundSlam": [[0.1, Vector3(-0.44, -0.6, 0.42), -40.0, 0.0, 30.0], [0.18, Vector3(-0.56, -0.2, 0.22), -86.0, 48.0, 20.0], [0.25, Vector3(-0.24, 0.22, 0.1), -8.0, 106.0, 0.0], [0.46, Vector3(-0.1, -0.42, 0.66), 2.0, -42.0, 0.0], [0.66, Vector3(-0.1, -0.46, 0.64), 2.0, -46.0, 0.0]],
	"2H_Melee_Attack_Slice": [[0.12, Vector3(-0.34, -0.64, 0.46), -6.0, -12.0, 60.0], [0.28, Vector3(-0.62, -0.18, 0.18), -96.0, 12.0, 90.0], [0.44, Vector3(-0.14, -0.22, 0.8), -4.0, 6.0, 90.0], [0.62, Vector3(0.3, -0.38, 0.58), 74.0, -4.0, 90.0], [0.82, Vector3(0.0, -0.7, 0.54), 78.0, 2.0, 45.0]],
	"1H_Melee_Attack_Slice_Diagonal": [[0.12, Vector3(-0.34, -0.64, 0.46), -6.0, -12.0, 40.0], [0.25, Vector3(-0.62, -0.02, 0.1), -88.0, 42.0, 45.0], [0.34, Vector3(-0.5, -0.38, 0.46), -56.0, -14.0, 45.0], [0.42, Vector3(-0.12, -0.24, 0.76), 8.0, 4.0, 45.0], [0.6, Vector3(0.22, -0.46, 0.52), 46.0, -26.0, 45.0]],
	"2H_Melee_Attack_Spin": [[0.08, Vector3(-0.34, -0.64, 0.46), -6.0, -12.0, 60.0], [0.17, Vector3(-0.5, -0.3, 0.5), -72.0, 2.0, 90.0], [0.74, Vector3(-0.5, -0.32, 0.5), -72.0, 0.0, 90.0], [0.84, Vector3(-0.32, -0.68, 0.48), -6.0, -16.0, 60.0], [0.9, Vector3(-0.22, -0.74, 0.5), 60.0, 0.0, 40.0]],
	"Blocking": [[0.18, Vector3(-0.46, -0.16, 0.58), 84.0, 16.0, 0.0], [0.82, Vector3(-0.46, -0.16, 0.58), 84.0, 16.0, 0.0]],
	"Cheer": [[0.1, Vector3(-0.34, -0.64, 0.46), -6.0, -12.0, 60.0], [0.22, Vector3(-0.56, -0.06, 0.4), -62.0, 60.0, 90.0], [0.78, Vector3(-0.56, -0.01, 0.4), -62.0, 60.0, 90.0], [0.87, Vector3(-0.34, -0.64, 0.46), -6.0, -12.0, 60.0]],
	"Spellcast_Raise": [[0.22, Vector3(-0.44, -0.3, 0.6), 84.0, 22.0, 45.0], [0.82, Vector3(-0.44, -0.24, 0.6), 84.0, 22.0, 45.0]],
	"Spellcast_Long": [[0.2, Vector3(-0.4, -0.42, 0.62), 82.0, 20.0, 45.0], [0.86, Vector3(-0.4, -0.42, 0.62), 82.0, 20.0, 45.0]],
}

const HAMMER_BACK := 0.95

## The magic umbrella (GearedUmbrella). A pose: [share of the clip, the hand from the right
## shoulder in arm lengths (+X the hero's left, +Y up, +Z ahead), yaw (+ to the hero's
## left), pitch, roll]; "Spellcasting" (the beam) is one steady two-handed hold. Raised, it
## leans out over the right side: the face stays clear.
const UMBRELLA_CARRY := [Vector3(-0.42, -0.64, 0.36), -62.0, 58.0, 0.0]
const UMBRELLA_BEAM := [Vector3(-0.2, -0.74, 0.5), -10.0, -12.0, 0.0]
const UMBRELLA_CLIPS := {
	"Spellcast_Shoot": [[0.2, Vector3(-0.3, -0.1, 0.2), -12.0, 62.0, 0.0], [0.38, Vector3(0.02, -0.2, 0.95), 0.0, 4.0, 0.0], [0.62, Vector3(0.02, -0.22, 0.9), 0.0, 7.0, 0.0]],
	"1H_Melee_Attack_Stab": [[0.2, Vector3(-0.36, -0.42, -0.1), 0.0, 8.0, 0.0], [0.36, Vector3(0.06, -0.2, 0.96), 0.0, 20.0, 0.0], [0.6, Vector3(0.06, -0.22, 0.92), 0.0, 20.0, 0.0]],
	"1H_Melee_Attack_Chop": [[0.24, Vector3(-0.3, 0.3, 0.2), -10.0, 100.0, 0.0], [0.43, Vector3(0.0, -0.24, 0.92), 0.0, -6.0, 0.0], [0.62, Vector3(0.0, -0.3, 0.86), 0.0, -12.0, 0.0]],
	"1H_Melee_Attack_Slice_Horizontal": [[0.26, Vector3(-0.8, -0.1, 0.1), -80.0, 14.0, 0.0], [0.44, Vector3(-0.1, -0.2, 0.92), -5.0, 8.0, 0.0], [0.62, Vector3(0.3, -0.26, 0.7), 50.0, 10.0, 0.0]],
	"Spellcast_Raise": [[0.06, Vector3(-0.76, -0.2, 0.14), -104.0, 50.0, 0.0], [0.15, Vector3(-0.7, 0.42, 0.18), -128.0, 60.0, 0.0], [0.84, Vector3(-0.7, 0.48, 0.18), -128.0, 62.0, 0.0], [0.91, Vector3(-0.78, -0.1, 0.12), -108.0, 48.0, 0.0]],
	"Spellcast_Long": [[0.12, Vector3(-0.76, -0.2, 0.14), -104.0, 50.0, 0.0], [0.24, Vector3(-0.7, 0.4, 0.2), -124.0, 58.0, 0.0], [0.5, Vector3(-0.7, 0.5, 0.16), -134.0, 64.0, 0.0], [0.86, Vector3(-0.7, 0.44, 0.2), -124.0, 60.0, 0.0], [0.92, Vector3(-0.78, -0.1, 0.12), -108.0, 48.0, 0.0]],
	"2H_Melee_Attack_Spin": [[0.14, Vector3(-0.62, -0.18, 0.62), -36.0, 14.0, 0.0], [0.8, Vector3(-0.62, -0.18, 0.62), -36.0, 14.0, 0.0]],
	"Cheer": [[0.2, Vector3(-0.66, 0.2, 0.3), -70.0, 64.0, 0.0], [0.42, Vector3(-0.71, 0.5, 0.06), -84.0, 74.0, 0.0], [0.62, Vector3(-0.66, 0.2, 0.3), -70.0, 64.0, 0.0], [0.82, Vector3(-0.7, 0.55, 0.04), -86.0, 74.0, 0.0]],
	"Blocking": [[0.18, Vector3(-0.12, -0.42, 0.72), -4.0, -14.0, 0.0], [0.82, Vector3(-0.12, -0.42, 0.72), -4.0, -14.0, 0.0]],
	"Block_Attack": [[0.2, Vector3(-0.06, -0.3, 0.6), 6.0, 26.0, 0.0], [0.45, Vector3(-0.02, -0.22, 0.92), 4.0, 14.0, 0.0], [0.7, Vector3(-0.06, -0.28, 0.8), 6.0, 22.0, 0.0]],
	"Spellcasting": [],
}

## The mage's staff and the summoner's lantern. [the hand from the right shoulder in arm
## lengths (+X the hero's left, +Y up, +Z ahead), degrees the head leans ahead, and out to
## the hero's right]. Carried far enough out that neither the shaft nor what hangs from it
## comes between the face and whoever stands before the hero, straight on or to a side.
const STAFF_CARRY := [Vector3(-0.63, -0.51, 0.41), 10.0, 0.0]
## The casts: a share of the clip before each pose; first and last it is the carry. The
## head is drawn back, thrust ahead or lifted beside the hero's own head, never across it.
const STAFF_CLIPS := {
	"Spellcast_Shoot": [[0.22, Vector3(-0.62, -0.22, 0.12), -14.0, 12.0], [0.4, Vector3(-0.62, -0.12, 0.62), 26.0, 16.0], [0.62, Vector3(-0.61, -0.18, 0.6), 23.0, 14.0]],
	"Spellcast_Long": [[0.2, Vector3(-0.64, -0.05, 0.16), -10.0, 14.0], [0.42, Vector3(-0.7, 0.12, 0.46), 18.0, 19.0], [0.82, Vector3(-0.7, 0.08, 0.46), 16.0, 18.0]],
	"Spellcast_Raise": [[0.28, Vector3(-0.67, 0.42, 0.32), 4.0, 16.0], [0.8, Vector3(-0.67, 0.48, 0.32), 6.0, 16.0]],
}
## The casts that loop: held steady, the hand rising and sinking by the last number.
const STAFF_LOOPS := {
	"Spellcasting": [Vector3(-0.68, -0.1, 0.48), 14.0, 16.0, 0.03],
	"Cheer": [Vector3(-0.62, 0.34, 0.34), 4.0, 14.0, 0.12],
}
## Set only by tools/bake_weapon_poses.gd. Shipping builds load small baked
## arm tracks; creating a hero never performs animation sampling or IK.
static var authoring := false
static var _libraries: Dictionary = {}


## The baked library's prefix for a body: "boy" / "girl" (the original chibis),
## "kaykit", or the other chibi bodies' own names (chibi_silver.glb -> "silver").
## Every body has its own bone lengths, so each holds its weapons with its own
## baked arms: the originals' arm turns put a shorter arm's hands off the weapon.
static func rig_name_of(cache_key: String) -> String:
	if cache_key.contains("chibi_boy"):
		return "boy"
	if cache_key.contains("chibi_girl"):
		return "girl"
	if cache_key.contains("/heroes/chibi_"):
		return cache_key.get_file().get_basename().trim_prefix("chibi_")
	return "kaykit"


static func install(player: AnimationPlayer, skeleton: Skeleton3D, family: StringName, cache_key: String, corrections: Dictionary, gear_scale: float) -> void:
	var key := cache_key + ":" + String(family)
	if not _libraries.has(key):
		var original := player.get_animation_library("")
		if authoring:
			var rig_name := rig_name_of(cache_key)
			var rig := _rig(skeleton, corrections, gear_scale)
			rig["name"] = rig_name
			var overlay := _bake(original, skeleton, family, rig)
			var path := DIRECTORY + rig_name + "_" + String(family) + ".res"
			DirAccess.make_dir_recursive_absolute(DIRECTORY)
			var saved := ResourceSaver.save(overlay, path, ResourceSaver.FLAG_COMPRESS)
			assert(saved == OK, "Could not save weapon poses: " + path)
			_libraries[key] = _Merge.new(original, overlay).run()
		else:
			var work := _merge(family, cache_key, original)
			if work == null:
				return
			_libraries[key] = work.run()
			_merging = null
	player.remove_animation_library("")
	player.add_animation_library("", _libraries[key])


## install's work for a class on a body nobody wears yet, in steps short enough to share a
## frame each (HeroVisual.dress_ahead): a hero put in the map after them finds its library.
## [param original]: the body's clips. None once the library is there, or while the body is
## new (its own first clips are made when it is first set up).
static func ahead(family: StringName, cache_key: String, original: AnimationLibrary) -> Array[Callable]:
	var steps: Array[Callable] = []
	var key := cache_key + ":" + String(family)
	if authoring or _libraries.has(key) or original == null or not original.has_animation("Fly_Hover"):
		return steps
	# (the reading alone is the first)
	steps.append(func() -> Variant: return null if _libraries.has(key) else _merge(family, cache_key, original))
	for i in MERGE_STEPS:
		steps.append(func() -> Variant: return _merge_on(key))
	return steps


## Clips a step of [method ahead] merges at most (the largest poses, the umbrella's, are 18
## clips); what is left after the steps, install() does.
const MERGE_CLIPS := 3
const MERGE_STEPS := 6
## The library being made by steps, one at a time.
static var _merging: _Merge


static func _merge(family: StringName, cache_key: String, original: AnimationLibrary) -> _Merge:
	var key := cache_key + ":" + String(family)
	if _merging != null and _merging.key == key and _merging.original == original:
		return _merging
	var path := DIRECTORY + rig_name_of(cache_key) + "_" + String(family) + ".res"
	var overlay := load(path) as AnimationLibrary
	if overlay == null:
		push_error("Missing weapon poses: " + path)
		return null
	_merging = _Merge.new(original, overlay)
	_merging.key = key
	return _merging


## Returns the library once it is whole: held by whoever asked, it stays until the hero is there.
static func _merge_on(key: String) -> Variant:
	if _merging != null and _merging.key == key:
		if not _libraries.has(key):
			if not _merging.some(MERGE_CLIPS):
				return null
			_libraries[key] = _merging.library
		_merging = null
	return _libraries.get(key)


## The body's clips with a class's arms laid over them, clip by clip.
class _Merge extends RefCounted:
	var key := ""
	var original: AnimationLibrary
	var library := AnimationLibrary.new()
	var _overlay: AnimationLibrary
	var _names: Array[StringName] = []

	func _init(p_original: AnimationLibrary, p_overlay: AnimationLibrary) -> void:
		original = p_original
		_overlay = p_overlay
		_names = original.get_animation_list()

	func run() -> AnimationLibrary:
		some(_names.size())
		return library

	## Merges up to [param count] clips more; returns whether that was all.
	func some(count: int) -> bool:
		while not _names.is_empty():
			var name := _names[0]
			var source := original.get_animation(name)
			if not _overlay.has_animation(name):
				library.add_animation(name, source)
				_names.pop_front()
				continue
			if count <= 0:
				return false
			count -= 1
			_names.pop_front()
			var merged := source.duplicate() as Animation
			var arms := _overlay.get_animation(name)
			for track in arms.get_track_count():
				var old := merged.find_track(arms.track_get_path(track), arms.track_get_type(track))
				if old >= 0:
					merged.remove_track(old)
				arms.copy_track(track, merged)
			library.add_animation(name, merged)
		return true


static func _bake(original: AnimationLibrary, skeleton: Skeleton3D, family: StringName, rig: Dictionary) -> AnimationLibrary:
	var library := AnimationLibrary.new()
	for name in original.get_animation_list():
		var source := original.get_animation(name)
		var carry := String(name) in ["Idle", "Running_A", "Running_B", "Walking_A", "Walking_B", "Fly_Hover", "Fly_Forward"] or (family == &"lancer" and String(name) == "2H_Melee_Idle") or (family in [&"lancer", &"warrior"] and String(name) == "Sit_Floor_Idle")
		var bow_shot := family == &"archer" and String(name) in ["2H_Ranged_Shoot", "2H_Ranged_Shooting"]
		var spear := family == &"lancer" and (String(name).begins_with("2H_Melee_") or String(name).begins_with("Martial_") or String(name) in ["Block_Attack", "Blocking", "Spellcasting"])
		# The Bard keeps playing while it casts: both hands on the lute in the stance
		# clip, the left hand alone on its neck in every other clip it plays (the right
		# arm keeps its conducting, casting or chopping motion).
		var bard_song := family == &"bard" and String(name) == "Spellcasting"
		var bard_left := family == &"bard" and String(name) in BARD_LEFT_CLIPS
		var gun := family == &"gunslinger" and GUN_CLIPS.has(String(name))
		var moon := family == &"lunar" and MOON_CLIPS.has(String(name))
		var hammer := family == &"mechanic" and HAMMER_CLIPS.has(String(name))
		var parasol := family == &"parasol" and UMBRELLA_CLIPS.has(String(name))
		var bow_cheer := family == &"archer" and String(name) == "Cheer"
		var lord := family == &"darklord" and String(name) in LORD_CLIPS
		var staff := family in [&"mage", &"summoner"] and (STAFF_CLIPS.has(String(name)) or STAFF_LOOPS.has(String(name)))
		var wall := family == &"defender" and SHIELD_CLIPS.has(String(name))
		var blade := family == &"warrior" and (String(name) == "Spellcast_Raise" or SWORD_OUT.has(String(name)))
		var stilled := false
		if family == &"lancer" and String(name) == "Spellcasting":
			# (the clip winds his chest, which would lay the right shoulder before the chin)
			source = _stilled(source, original.get_animation("Idle"), skeleton, 0.85)
			stilled = true
		if carry or bow_shot or bow_cheer or spear or bard_song or bard_left or gun or moon or hammer or parasol or lord or staff or wall or blade:
			library.add_animation(name, _build(source, original, skeleton, family, rig, String(name), carry, bow_shot, spear, bard_song, bard_left))
			if stilled:
				# (the libraries hold the arms alone: this one brings its own body along)
				var whole := library.get_animation(name)
				for t in source.get_track_count():
					if source.track_get_type(t) == Animation.TYPE_ROTATION_3D and whole.find_track(source.track_get_path(t), Animation.TYPE_ROTATION_3D) < 0:
						source.copy_track(t, whole)
	return library


## A copy of [param source] with every bone's turn drawn towards the stance of [param idle]
## by [param amount].
static func _stilled(source: Animation, idle: Animation, skeleton: Skeleton3D, amount: float) -> Animation:
	var result: Animation = source.duplicate(true)
	var stance := _frame(idle, skeleton, _track_map(idle, skeleton), 0.25)
	for t in result.get_track_count():
		var bone := skeleton.find_bone(String(result.track_get_path(t).get_concatenated_subnames()))
		if bone < 0 or result.track_get_type(t) != Animation.TYPE_ROTATION_3D:
			continue
		var goal := stance[bone].basis.get_rotation_quaternion()
		for k in result.track_get_key_count(t):
			result.track_set_key_value(t, k, (result.track_get_key_value(t, k) as Quaternion).slerp(goal, amount))
	return result


static func _rig(skeleton: Skeleton3D, corrections: Dictionary, gear_scale: float) -> Dictionary:
	var chibi := skeleton.find_bone("RightHand") >= 0
	var rig := {"scale": gear_scale, "chest": skeleton.find_bone("Chest" if chibi else "chest"),
		"hips": skeleton.find_bone("Hips" if chibi else "hips"), "neck": skeleton.find_bone("Neck" if chibi else "head"), "head": skeleton.find_bone("Head" if chibi else "head")}
	for side in ["r", "l"]:
		var prefix := "Right" if side == "r" else "Left"
		var arm := {
			"upper": skeleton.find_bone(prefix + "UpperArm" if chibi else "upperarm." + side),
			"lower": skeleton.find_bone(prefix + "LowerArm" if chibi else "lowerarm." + side),
			"hand": skeleton.find_bone(prefix + "Hand" if chibi else "wrist." + side),
			"slot": skeleton.find_bone("handslot." + side),
		}
		arm["slot_local"] = skeleton.get_bone_global_rest(arm.hand).affine_inverse() * skeleton.get_bone_global_rest(arm.slot)
		arm["correction"] = corrections.get(side, Basis.IDENTITY)
		arm["side"] = -1.0 if side == "r" else 1.0
		# The bones from the hand slot up to (not including) the wrist: KayKit
		# animates its hand and slot separately from the wrist.
		var chain: Array[int] = []
		var link: int = arm.slot
		while link >= 0 and link != int(arm.hand):
			chain.append(link)
			link = skeleton.get_bone_parent(link)
		arm["chain"] = chain if link == int(arm.hand) else []
		arm["length"] = skeleton.get_bone_rest(arm.lower).origin.length() + skeleton.get_bone_rest(arm.hand).origin.length()
		rig[side] = arm
	return rig


static func _track_map(animation: Animation, skeleton: Skeleton3D) -> Dictionary:
	var tracks := {}
	for t in animation.get_track_count():
		var path := animation.track_get_path(t)
		var index := skeleton.find_bone(String(path.get_concatenated_subnames()))
		if index < 0:
			continue
		if not tracks.has(index):
			tracks[index] = {}
		tracks[index][animation.track_get_type(t)] = t
	return tracks


static func _frame(animation: Animation, skeleton: Skeleton3D, tracks: Dictionary, time: float) -> Array[Transform3D]:
	var local: Array[Transform3D] = []
	for bone in skeleton.get_bone_count():
		var pose := skeleton.get_bone_rest(bone)
		var bone_tracks: Dictionary = tracks.get(bone, {})
		if bone_tracks.has(Animation.TYPE_ROTATION_3D):
			pose.basis = Basis(animation.rotation_track_interpolate(bone_tracks[Animation.TYPE_ROTATION_3D], time))
		if bone_tracks.has(Animation.TYPE_POSITION_3D):
			pose.origin = animation.position_track_interpolate(bone_tracks[Animation.TYPE_POSITION_3D], time)
		local.append(pose)
	return local


static func _globals(skeleton: Skeleton3D, local: Array[Transform3D]) -> Array[Transform3D]:
	var global: Array[Transform3D] = []
	for bone in local.size():
		var parent := skeleton.get_bone_parent(bone)
		global.append(global[parent] * local[bone] if parent >= 0 else local[bone])
	return global


static func _rotation(skeleton: Skeleton3D, local: Array[Transform3D], bone: int, rotation: Basis) -> void:
	var global := _globals(skeleton, local)
	var parent := skeleton.get_bone_parent(bone)
	local[bone].basis = (global[parent].basis.inverse() * rotation if parent >= 0 else rotation).orthonormalized()


## Offline two-bone solve in model space, with a stable outward elbow hint.
## Targets refer to the centre of the closed hand's grip, not the wrist joint.
static func _hold(skeleton: Skeleton3D, local: Array[Transform3D], arm: Dictionary, target: Vector3, item_basis: Basis, kind: String) -> void:
	var global := _globals(skeleton, local)
	# KayKit animates its hand-slot axes separately from its wrist. Evaluate
	# that chain for this frame, including the small hand bone between them.
	var slot_local := global[arm.hand].affine_inverse() * global[arm.slot]
	var hand_basis := item_basis * (slot_local.basis * (arm.correction as Basis) * WeaponGrip.mount(kind)).inverse()
	var wrist := target - hand_basis * slot_local.origin
	var shoulder: Vector3 = global[arm.upper].origin
	var elbow: Vector3 = global[arm.lower].origin
	var old_wrist: Vector3 = global[arm.hand].origin
	var first := shoulder.distance_to(elbow)
	var second := elbow.distance_to(old_wrist)
	var offset := wrist - shoulder
	var distance := clampf(offset.length(), absf(first - second) + 0.0001, (first + second) * 0.985)
	var forward := offset.normalized()
	var along := (first * first - second * second + distance * distance) / (2.0 * distance)
	var bend: Vector3 = arm.get("pole", elbow - shoulder)
	bend -= forward * bend.dot(forward)
	if bend.length_squared() < 0.000001:
		bend = Vector3.DOWN - forward * Vector3.DOWN.dot(forward)
	bend = bend.normalized()
	var elbow_target := shoulder + forward * along + bend * sqrt(maxf(0.0, first * first - along * along))
	var wrist_target := shoulder + forward * distance
	# Swing both bones so that the elbow's hinge axis follows the idle one: a
	# shortest arc alone rolls the elbow over (and the wrist with it) between
	# two neighbouring frames once the arm swings nearly opposite its idle
	# direction, as the KayKit rig's overhead chop and throw do.
	var hinge := (elbow_target - shoulder).cross(wrist_target - elbow_target)
	_rotation(skeleton, local, arm.upper, _swing(arm.upper_direction, arm.hinge, (elbow_target - shoulder).normalized(), hinge) * (arm.upper_basis as Basis))
	global = _globals(skeleton, local)
	_rotation(skeleton, local, arm.lower, _swing(arm.lower_direction, arm.hinge, (wrist_target - global[arm.lower].origin).normalized(), hinge) * (arm.lower_basis as Basis))
	_rotation(skeleton, local, arm.hand, hand_basis)


## Rotation taking the unit direction [param from] to [param to] whose roll
## also takes the bend-plane normal [param from_hinge] onto [param to_hinge].
## Fully determined by the two bend planes, so it stays continuous where a
## shortest arc would not; a straight (hinge-less) arm keeps the shortest arc.
static func _swing(from: Vector3, from_hinge: Vector3, to: Vector3, to_hinge: Vector3) -> Basis:
	var start := _bend_frame(from, from_hinge)
	var finish := _bend_frame(to, to_hinge)
	if start == Basis.IDENTITY or finish == Basis.IDENTITY:
		return Basis(Quaternion(from, to))
	return finish * start.inverse()


static func _bend_frame(direction: Vector3, hinge: Vector3) -> Basis:
	var x := direction.normalized()
	var y := hinge - x * hinge.dot(x)
	if y.length() < 0.001:
		return Basis.IDENTITY
	y = y.normalized()
	return Basis(x, y, x.cross(y))


## The chibi has short arms. Project a shared weapon grip into both arms'
## reachable spheres before solving either arm, keeping the support hand on
## the spear shaft or bow string after the main hand reaches its target.
static func _shared_grip(skeleton: Skeleton3D, local: Array[Transform3D], rig: Dictionary, target: Vector3, bases: Dictionary, offsets: Dictionary, kinds: Dictionary) -> Vector3:
	var global := _globals(skeleton, local)
	for iteration in 12:
		for side in ["r", "l"]:
			var arm: Dictionary = rig[side]
			var slot_local := global[arm.hand].affine_inverse() * global[arm.slot]
			var hand_basis: Basis = bases[side] * (slot_local.basis * (arm.correction as Basis) * WeaponGrip.mount(kinds[side])).inverse()
			var centre: Vector3 = global[arm.upper].origin + hand_basis * slot_local.origin - offsets[side]
			var offset := target - centre
			var reach := float(arm.length) * 0.965
			if offset.length() > reach:
				target = centre + offset.normalized() * reach
	return target

## Shaft clearance (in torso radii) wanted when baking, and the most the spear
## may turn further across the body to get it.
const SPEAR_CLEARANCE := 1.15
## The furthest the drawing hand pulls behind the bow's resting string, in held-gear
## units (0.11 of a hero's 2-unit height; the boy's and girl's draws stay shorter).
const BOW_DRAW_MAX := 0.121
## The spear adjustments tried (turns, lifts, outward shifts, grip widths, forward
## shifts), the
## wider grid only when nothing in the first clears the torso.
const SPEAR_GRIDS := [
	[[0.0, 10.0, 20.0, 30.0, 40.0], [0.0, 10.0, -10.0, 20.0], [0.0, 0.1, 0.2, 0.3], [0.62, 0.5, 0.4], [0.0]],
	[[0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0], [0.0, 10.0, -10.0, 20.0, -20.0, 30.0], [0.0, 0.1, 0.2, 0.3, 0.4, 0.5], [0.62, 0.5, 0.4, 0.3], [0.0]],
	[[0.0, 15.0, 30.0, 45.0, 60.0], [0.0, -10.0, -20.0, 10.0], [0.0, 0.15, 0.3], [0.62, 0.5], [0.12, 0.25, 0.4]],
]
## The thrust: level with the ground, as low and as straight as the support arm allows.
const SPEAR_THRUST := "2H_Melee_Attack_Stab"
## How far (in arm lengths) the support hand may leave the shaft in it, and how far (radians)
## a joint may turn from one baked key to the next.
const SPEAR_THRUST_SLACK := 0.002
const SPEAR_THRUST_SNAP := 0.45
const SPEAR_THRUST_GRIDS := [
	[[0.0, 5.0, 10.0, 15.0, 20.0, 25.0, 30.0], [0.0, -5.0, -10.0, -15.0, -20.0], [0.0, 0.1, 0.2, 0.3, 0.4], [0.62, 0.5, 0.4], [0.0, 0.12, 0.25]],
	[[0.0, 10.0, 20.0, 30.0, 40.0, 50.0], [0.0, -10.0, -20.0], [0.0, 0.15, 0.3, 0.45], [0.62, 0.5, 0.4, 0.3], [0.3, 0.45, 0.6]],
]
## In these casts the broad head comes towards the viewer: they keep further off the face.
const SPEAR_BROAD: Array[String] = [SPEAR_THRUST, "2H_Melee_Attack_Slice", "Spellcasting"]
## Above this cost a fighting hold still crosses the face, and the wider grids are tried too.
const SPEAR_POOR := 130.0
## Carrying it, the spear must also leave the face free: these are tried instead, and
## FACE_CLEARANCE (held units: the face is about 0.32 across the cheek) is how far the
## shaft should pass from the middle of the face, seen from the front and both quarters.
const SPEAR_CARRY_GRIDS := [
	[[0.0, 10.0, 20.0, 30.0, 40.0], [0.0, -5.0, -10.0, -15.0, -20.0, -25.0], [0.0, 0.1, 0.2, 0.3], [0.62, 0.5, 0.4], [0.0, 0.1, 0.2, 0.3]],
	[[0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0], [0.0, 10.0, -10.0, 20.0, -20.0, 30.0], [0.0, 0.1, 0.2, 0.3, 0.4, 0.5], [0.62, 0.5, 0.4, 0.3], [0.0]],
]
const FACE_CLEARANCE := 0.36
## Fighting it may come nearer, for the length of a swing.
const FACE_CLEARANCE_FIGHT := 0.2
const FACE_VIEWS := [-45.0, -30.0, 0.0, 30.0, 45.0]


## One adjustment per clip, (extra turn across the body in degrees, extra lift
## of the spear head in degrees, outward shift of the main hand in arm units,
## grip width in arm lengths, forward shift of the main hand in arm units):
## the smallest change that keeps the whole shaft out of the torso in every
## sampled frame, or the clearest one when none fully does.
static func _spear_tune(source: Animation, skeleton: Skeleton3D, tracks: Dictionary, rig: Dictionary, idle_globals: Array[Transform3D], name: String, steps: int, carry: bool, spear: bool) -> Array[float]:
	var best: Array[float] = [0.0, 0.0, 0.0, 0.62, 0.0]
	var best_cost := INF
	var clearest: Array[float] = [0.0, 0.0, 0.0, 0.62, 0.0]
	var clearest_value := -INF
	var thrust := name == SPEAR_THRUST
	var stride := 1 if name.begins_with("Martial_") or thrust else 3
	# The boy and the girl keep their first skill swings (the first two grids alone), whose
	# hands weapon_motion_test measures.
	var first := name.begins_with("Martial_") and String(rig.get("name", "")) in ["boy", "girl"]
	# (the thrust's own limits: the hand on the shaft, and no wrist snapping round)
	var slack := SPEAR_THRUST_SLACK if thrust else 0.05
	var snap := cos((SPEAR_THRUST_SNAP if thrust else 0.45) / 2.0) if stride == 1 else 0.0
	var arm_bones: Array[int] = []
	for side in ["r", "l"]:
		for key in ["upper", "lower", "hand"]:
			arm_bones.append(int(rig[side][key]))
	# The original grid first (the boy, girl and KayKit libraries were baked with it);
	# a body whose short arms find no clear hold there tries a wider one.
	for grid in (SPEAR_CARRY_GRIDS if carry else (SPEAR_THRUST_GRIDS if thrust else (SPEAR_GRIDS.slice(0, 2) if first else SPEAR_GRIDS))):
		if best_cost < (INF if carry or first else SPEAR_POOR):
			break
		for turn in grid[0]:
			for lift in grid[1]:
				for out in grid[2]:
					for grip in grid[3]:
						for ahead in grid[4]:
							var tune: Array[float] = [float(turn), float(lift), float(out), float(grip), float(ahead)]
							var worst := INF
							var face := INF
							var steady := true
							var last: Array[Quaternion] = []
							for k in range(0, steps + 1, stride):
								var time := source.length * float(k) / float(steps)
								var local := _frame(source, skeleton, tracks, time)
								var global := _globals(skeleton, local)
								var chest: Transform3D = global[rig.chest]
								var body := (chest.basis * skeleton.get_bone_global_rest(rig.chest).basis.inverse()).orthonormalized()
								_prepare_arms(rig, body, chest.basis * idle_globals[rig.chest].basis.inverse(), idle_globals)
								var result := _spear_hold(skeleton, local, rig, body, chest, name, time, float(k) / float(steps), source.length, carry, spear, tune)
								worst = minf(worst, result.x)
								face = minf(face, result.z)
								# The support hand must stay on the shaft and no elbow may
								# flip between neighbouring samples.
								if result.y > slack:
									steady = false
								var now: Array[Quaternion] = []
								for bone in arm_bones:
									now.append(local[bone].basis.get_rotation_quaternion())
								if not last.is_empty():
									for i in now.size():
										if absf(now[i].dot(last[i])) < snap:
											steady = false
								last = now
								if not steady:
									break
							if not steady:
								continue
							if worst > clearest_value:
								clearest_value = worst
								clearest = tune
							# (a thrust should go forward, not to the side)
							var cost: float = turn * (2.0 if name == SPEAR_THRUST else 1.0) + absf(lift) + out * 100.0 + (0.62 - grip) * 60.0 + ahead * 60.0
							if not first:
								cost += maxf(0.0, (FACE_CLEARANCE if carry else (0.3 if name in SPEAR_BROAD else FACE_CLEARANCE_FIGHT)) - face) * 2000.0
							if worst >= SPEAR_CLEARANCE and cost < best_cost:
								best_cost = cost
								best = tune
	if best_cost == INF and clearest_value == -INF:
		# Every adjustment flipped an elbow or lost the support hand: the baked
		# clip will fail weapon_motion_test, so say so at bake time.
		push_warning("WeaponPoses: no steady spear hold for %s on this rig" % name)
	elif best_cost == INF:
		push_warning("WeaponPoses: no spear hold clears the torso in %s on this rig (clearest %.2f)" % [name, clearest_value])
	return best if best_cost < INF else clearest


static func _prepare_arms(rig: Dictionary, body: Basis, reference_turn: Basis, idle_globals: Array[Transform3D]) -> void:
	for side in ["r", "l"]:
		var arm: Dictionary = rig[side]
		arm["pole"] = body * Vector3(float(arm.side), -0.7, -0.6)
		# A stable reference twist prevents the shortest-arc solve from
		# rolling an elbow when the original attack crosses 180 degrees.
		arm["upper_basis"] = reference_turn * idle_globals[arm.upper].basis
		arm["lower_basis"] = reference_turn * idle_globals[arm.lower].basis
		arm["upper_direction"] = reference_turn * (idle_globals[arm.lower].origin - idle_globals[arm.upper].origin).normalized()
		arm["lower_direction"] = reference_turn * (idle_globals[arm.hand].origin - idle_globals[arm.lower].origin).normalized()
		# The idle elbow's hinge axis (its arm bends 30-55 degrees on every rig).
		arm["hinge"] = reference_turn * (idle_globals[arm.lower].origin - idle_globals[arm.upper].origin).cross(idle_globals[arm.hand].origin - idle_globals[arm.lower].origin).normalized()


## Two-handed spear hold for one frame. Returns (x) how far the whole shaft,
## tail included, stays from the hips-neck axis, in units of a torso radius
## (0.3 x shoulder span), and (y) how far the support hand is off the shaft,
## in arm lengths, and (z) how far it passes from the face in the usual views
## (_face_clearance), so the bake can pick an adjustment that keeps all right.
static func _spear_hold(skeleton: Skeleton3D, local: Array[Transform3D], rig: Dictionary, body: Basis, chest: Transform3D, name: String, time: float, phase: float, length: float, carry: bool, spear: bool, tune: Array[float]) -> Vector3:
	# Both hands close on the shaft: the source's one-handed hand and slot
	# twists (a sword chop snaps the slot 0.5 rad in one frame) would only
	# have to be undone at the wrist, flipping it and dragging the arm along.
	for side in ["r", "l"]:
		for bone in rig[side].chain:
			local[bone].basis = skeleton.get_bone_rest(bone).basis
	var global := _globals(skeleton, local)
	# Measured in the torso's size, not the arm's: a short-armed rig reaches
	# as far as it can rather than holding the spear closer to its chest.
	var arm_length: float = maxf(rig.r.length, 0.76 * global[rig.l.upper].origin.distance_to(global[rig.r.upper].origin))
	var extra_turn := tune[0]
	var lift := tune[1]
	# The chibi's arms are shorter than the spear's tail behind the main
	# grip, so a spear pointing straight ahead always ran through the
	# torso. Both holds turn the shaft across the body instead: the tail
	# passes the right hip, the head points forward-left, and the support
	# hand takes a wide grip further up the shaft.
	var shaft := func(yaw_deg: float, pitch_deg: float) -> Vector3:
		var yaw := deg_to_rad(yaw_deg)
		var pitch := deg_to_rad(pitch_deg)
		return (body * Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))).normalized()
	var pulse := sin(PI * phase) if spear and not carry else 0.0
	# Carry: a diagonal port-arms hold. Fight: a low forward guard.
	var axis: Vector3 = shaft.call(52.0 + extra_turn, 50.0 + lift) if carry else shaft.call(50.0 + extra_turn, 20.0 + lift)
	var right := chest.origin + body * (Vector3(-0.20, -0.25, 0.60) if carry else Vector3(-0.45, -0.18, 0.36)) * arm_length
	right += axis * pulse * 0.10 * arm_length
	if name == SPEAR_THRUST:
		# Level and low, whatever way he leans; across the chest only as far as both arms
		# reach (held to the hero's own front, the twisting chest tore the hands off the shaft).
		var wound := rad_to_deg(atan2(body.z.x, body.z.z))
		var yaw := deg_to_rad(wound + 50.0 + extra_turn)
		var pitch := deg_to_rad(3.0 + lift)
		axis = Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	elif name == "Spellcasting":
		# Held low in both hands, the head drawing a small wave.
		axis = shaft.call(50.0 + extra_turn, 14.0 + lift + 9.0 * sin(TAU * phase))
	if name=="Martial_GroundSlam":
		var gather := smoothstep(0.0,0.25,time)
		var strike := smoothstep(0.25,0.46,time)
		var recover := smoothstep(0.55,length,time)
		# Raised to head height, not overhead, and struck down at a shallow angle:
		# steeper swings brought the tail through the neck and flipped the elbows.
		var pitch := lerpf(0.85*gather,-0.30,strike)*(1.0-recover) + 0.35*recover
		axis=shaft.call(50.0 + extra_turn, rad_to_deg(pitch) + lift)
		right=chest.origin+body*Vector3(-0.45,-0.16+0.30*gather*(1.0-strike),0.30+0.10*strike)*arm_length
	elif name=="Martial_SpearThrow":
		var gather := smoothstep(0.0,0.44,time)
		var strike := smoothstep(0.44,0.72,time)
		var recover := smoothstep(0.80,length,time)
		var pitch := lerpf(0.52*gather,0.10,strike)*(1.0-recover) + 0.35*recover
		axis=shaft.call(lerpf(50.0, 42.0, strike*(1.0-recover)) + extra_turn, rad_to_deg(pitch) + lift)
		right=chest.origin+body*Vector3(-0.45,lerpf(-0.18+0.30*gather,-0.18,strike),lerpf(0.34-0.10*gather,0.48,strike))*arm_length
	right += body * Vector3(-tune[2], 0, tune[4]) * arm_length
	var item_basis := _along(axis, body * Vector3.RIGHT)
	# The support hand slides up the shaft only as far as its own arm reaches.
	var spacing := float(rig.r.length) * tune[3]
	right = _shared_grip(skeleton, local, rig, right, {"r": item_basis, "l": item_basis}, {"r": Vector3.ZERO, "l": axis * spacing}, {"r": "spear", "l": "spear"})
	_hold(skeleton, local, rig.r, right, item_basis, "spear")
	# Resolve the support hand from the actual main grip after reach clamping.
	global = _globals(skeleton, local)
	var grip: Vector3 = global[rig.r.slot].origin
	var support := grip + axis * spacing
	_hold(skeleton, local, rig.l, support, item_basis, "spear")
	global = _globals(skeleton, local)
	var low: Vector3 = global[rig.hips].origin
	var high: Vector3 = global[rig.neck].origin
	var radius := 0.3 * global[rig.l.upper].origin.distance_to(global[rig.r.upper].origin)
	var grip_now: Vector3 = global[rig.r.slot].origin
	var nearest := INF
	# Spear models: 0.65 (scaled) behind the grip, up to 2.0 ahead.
	for k in 41:
		var along := lerpf(-0.65, 2.0, float(k) / 40.0) * float(rig.scale)
		var p := grip_now + axis * along
		nearest = minf(nearest, p.distance_to(Geometry3D.get_closest_point_to_segment(p, low, high)) / radius)
	# How far the support hand ended up from the shaft line (reach clamping).
	var offset: Vector3 = global[rig.l.slot].origin - grip_now
	var miss := (offset - axis * offset.dot(axis)).length() / arm_length
	return Vector3(nearest, miss, _face_clearance(global[rig.head], grip_now, axis, float(rig.scale), 0.35 if name.begins_with("Running") else (0.3 if name in SPEAR_BROAD else 0.1)))


## How near the carried spear comes to the middle of the face in the picture, from the
## front and both quarters, in held units. The head of the spear counts as [param wide]:
## running, the body leans in behind it, so it needs more room.
static func _face_clearance(head: Transform3D, grip: Vector3, axis: Vector3, scale: float, wide: float) -> float:
	var face := head * (Vector3(0, 0.35, 0.27) * scale)
	var nearest := INF
	for view in FACE_VIEWS:
		var yaw := deg_to_rad(view)
		var camera := Vector3(sin(yaw), 0.2, cos(yaw)).normalized()
		var right := Vector3.UP.cross(camera).normalized()
		var top := camera.cross(right)
		for k in 30:
			var along := 0.1 * float(k)
			var p := (grip + axis * along * scale - face) / scale
			nearest = minf(nearest, Vector2(p.dot(right), p.dot(top)).length() - (wide if along > 1.75 else 0.0))
	return nearest


static func _along(axis: Vector3, right := Vector3.RIGHT) -> Basis:
	var y := axis.normalized()
	var x := (right - y * right.dot(y)).normalized()
	return Basis(x, y, x.cross(y)).orthonormalized()


## The Priest's wand on the march: the hand from the right shoulder (arm lengths), the way
## the shaft leans, and where the wand's own +X points (its face looks along x cross y).
const PRIEST_WAND := {"hand": Vector3(-0.36, -0.60, 0.44), "lean": Vector3(-0.42, 1.0, 0.26), "side": Vector3(0.7, 0.0, -0.7)}


## The frame of a fist in HandWraps' layout (knuckles along +X on the right hand, mirrored on
## the left): striking towards [param aim], the back of the hand up and out ([param out]: -1
## the right hand, 1 the left).
static func _fist(aim: Vector3, out: float) -> Basis:
	var x := aim * -out
	var row := Vector3(-out * 0.75, 0.66, 0)
	var y := (row - x * row.dot(x)).normalized()
	return Basis(x, y, x.cross(y))


## Where the Bard holds its lute, per rig kind (the chibi's arms are short for its
## torso, the KayKit body's long): "rose" is the rosette from the point between the
## shoulders in the chest's frame (skeleton units), "neck" the direction of the neck,
## "strum" where the right hand plays on the lute (held lute units from the neck grip).
const BARD_HOLD := {
	"chibi": {"rose": Vector3(-0.09, -0.135, 0.16), "neck": Vector3(0.86, 0.5, -0.08), "strum": Vector3(0.0, -0.31, 0.06)},
	"kaykit": {"rose": Vector3(-0.2, -0.24, 0.64), "neck": Vector3(0.86, 0.5, -0.12), "strum": Vector3(0.0, -0.36, 0.07)},
}


## The Bard's lute, held across the body for one frame: the left hand on the neck, the
## bowl before the belly and right hip, the neck up and out to the hero's left (never
## across the face) and the soundboard facing forward. In the carry and stance clips
## the right hand strums the strings; in [param bard_left] clips only the left arm is
## posed and the right keeps its own motion. Placed in the chest's frame (+X the hero's
## left, +Y up, +Z forward), so the lute turns with the body; all motion follows
## [param phase], so loops close.
static func _bard_hold(skeleton: Skeleton3D, local: Array[Transform3D], rig: Dictionary, body: Basis, name: String, phase: float, sway: float, moving: bool, bard_song: bool, bard_left: bool) -> void:
	var global := _globals(skeleton, local)
	var hold: Dictionary = BARD_HOLD["chibi" if skeleton.find_bone("RightHand") >= 0 else "kaykit"]
	var centre: Vector3 = (global[rig.l.upper].origin + global[rig.r.upper].origin) * 0.5
	var span: float = global[rig.l.upper].origin.distance_to(global[rig.r.upper].origin)
	var rose: Vector3 = hold.rose
	var neck: Vector3 = hold.neck
	match name:
		"Cheer":
			# Held up at the chest, bouncing with the cheer; the right arm conducts.
			rose += Vector3(0.02, 0.06 + 0.03 * sin(TAU * phase), 0.0) * span
			neck = neck.lerp(Vector3(0.7, 0.7, -0.05), 0.5)
		"Spellcast_Raise", "Spellcast_Long":
			# Lifted out to the hero's left at chest height, tilted outward (at most 45 degrees).
			var lift := smoothstep(0.12, 0.38, phase) * (1.0 - smoothstep(0.80, 0.96, phase))
			rose += Vector3(0.3, 0.2, -0.05) * span * lift
			neck = neck.lerp(Vector3(0.82, 0.55, 0.1), lift)
		"Spellcast_Shoot":
			# A small recoil as the note leaves the sound hole.
			rose.z -= 0.08 * span * exp(-pow((phase - 0.41) / 0.08, 2.0))
		"1H_Melee_Attack_Chop", "Martial_GroundSlam":
			# Dips with the stomp of the war drum.
			rose.y -= 0.1 * span * exp(-pow((phase - 0.43) / 0.10, 2.0))
		_:
			rose.y += sway * span * (0.04 if moving else 0.015)
	# x points down to the hero's left, so z = x × y faces forward.
	var lute_basis := body * _along(neck.normalized(), Vector3(0.7, -0.7, 0.0))
	var scale := float(rig.scale)
	var grip := centre + body * rose - lute_basis * WeaponKit.LUTE_ROSETTE * scale
	if bard_left:
		_hold(skeleton, local, rig.l, grip, lute_basis, "lute")
		return
	# The right hand over the strings, strumming (twice a loop in the stance).
	var beat := sin(TAU * phase * (2.0 if bard_song else 1.0))
	var strum := lute_basis * ((hold.strum as Vector3) + Vector3((0.05 if bard_song else 0.025) * beat, 0.0, 0.0)) * scale
	var right_item: Basis = global[rig.r.slot].basis * (rig.r.correction as Basis) * WeaponGrip.mount("sword")
	grip = _shared_grip(skeleton, local, rig, grip, {"l": lute_basis, "r": right_item}, {"l": Vector3.ZERO, "r": strum}, {"l": "lute", "r": "sword"})
	_hold(skeleton, local, rig.l, grip, lute_basis, "lute")
	_hold(skeleton, local, rig.r, grip + strum, right_item, "sword")


## The gunslinger's twin pistols for one frame (TwinPistols: barrel along the item's +X,
## grip along +Y): at the ready (both low before the hips, barrels forward and a little
## out and down), aimed (the arm out before the shoulder, the barrel straight ahead, a
## recoil kick at the clip's release) or out to the sides (the spin). Placed in the chest's
## frame (+X the hero's left, +Y up, +Z forward), so the guns turn with the body.
static func _gun_hold(skeleton: Skeleton3D, local: Array[Transform3D], rig: Dictionary, body: Basis, name: String, phase: float, sway: float, moving: bool, carry: bool) -> void:
	var global := _globals(skeleton, local)
	var arm_length: float = rig.r.length
	var plan: Array = GUN_CLIPS.get(name, [false, false, false])
	# The recoil: a quick kick up and back at the release (about 40% into the clip).
	var kick := exp(-pow((phase - 0.42) / 0.07, 2.0)) if not carry else 0.0
	for side in ["r", "l"]:
		var arm: Dictionary = rig[side]
		var out := -1.0 if side == "r" else 1.0
		var shoulder: Vector3 = global[arm.upper].origin
		var aims := bool(plan[0]) if side == "r" else bool(plan[1])
		var target: Vector3
		var barrel: Vector3
		if bool(plan[2]):
			# The spin: both arms out to the sides, the barrels pointing outward.
			target = shoulder + body * Vector3(out * 0.92, -0.12, 0.2) * arm_length
			barrel = body * Vector3(out, -0.05, 0.25)
		elif aims:
			# At chest height, the arm out before its own shoulder (never across the face).
			target = shoulder + body * Vector3(out * 0.06, -0.34 + 0.06 * kick, 0.92 - 0.1 * kick) * arm_length
			barrel = body * Vector3(0.0, 0.3 * kick, 1.0)
		else:
			# The ready: low before the hips, a light bounce with the step.
			target = shoulder + body * Vector3(out * 0.04, -0.6, 0.5) * arm_length
			target.y += sway * out * arm_length * (0.035 if moving else 0.01)
			barrel = body * Vector3(out * 0.06, -0.08, 1.0)
		var x := barrel.normalized()
		var z := x.cross(body * Vector3.UP).normalized()
		var y := z.cross(x).normalized()
		_hold(skeleton, local, arm, target, Basis(x, y, z), "pistol")


static func _moon_hold(skeleton: Skeleton3D, local: Array[Transform3D], rig: Dictionary, body: Basis, name: String, phase: float, sway: float, moving: bool, carry: bool) -> void:
	var global := _globals(skeleton, local)
	var arm_length: float = rig.r.length
	var plan: Array = MOON_CLIPS.get(name, [false, false, false])
	for side in ["r", "l"]:
		var arm: Dictionary = rig[side]
		var out := -1.0 if side == "r" else 1.0
		var shoulder: Vector3 = global[arm.upper].origin
		var throws := not carry and (bool(plan[0]) if side == "r" else bool(plan[1]))
		var rest := Vector3(out * 0.26, -0.86, 0.14)
		var rest_edge := Vector3(out * 0.08, -0.2, 1.0)
		rest.z += sway * out * (0.07 if moving else 0.012)
		var at := rest
		var edge := rest_edge
		var face := 0.0
		if throws:
			var p := phase - (0.06 if bool(plan[0]) and bool(plan[1]) and side == "l" else 0.0)
			var keys := [
				[0.0, rest, rest_edge],
				[0.3, Vector3(out * 0.34, 0.2, -0.3), Vector3(out * 0.1, 1.0, -0.5)],
				[0.45, Vector3(out * 0.12, -0.26, 0.92), Vector3(out * 0.05, 0.0, 1.0)],
				[0.62, Vector3(-out * 0.08, -0.42, 0.74), Vector3(-out * 0.2, -0.45, 1.0)],
				[0.95, rest, rest_edge],
			]
			for k in keys.size() - 1:
				var a: Array = keys[k]
				var b: Array = keys[k + 1]
				if p >= float(a[0]) and p <= float(b[0]) or (k == 0 and p < float(a[0])) or (k == keys.size() - 2 and p > float(b[0])):
					var w := smoothstep(0.0, 1.0, clampf((p - float(a[0])) / (float(b[0]) - float(a[0])), 0.0, 1.0))
					at = (a[1] as Vector3).lerp(b[1], w)
					edge = (a[2] as Vector3).lerp(b[2], w)
					break
		elif bool(plan[2]) and not carry:
			var lift := smoothstep(0.1, 0.34, phase) * (1.0 - smoothstep(0.8, 0.97, phase))
			at = rest.lerp(Vector3(out * 0.66, 0.68, 0.02), lift)
			edge = rest_edge.lerp(Vector3(out * 0.9, 1.0, 0.0), lift)
			face = lift
		var target := shoulder + body * at * arm_length
		var x := (body * edge).normalized()
		var z := x.cross(body * Vector3.UP).normalized()
		var held := Basis(x, z.cross(x).normalized(), z)
		if face > 0.0:
			var y := (body * Vector3(0, 0, 1)).cross(x).normalized()
			held = held.slerp(Basis(x, y, x.cross(y).normalized()), face)
		_hold(skeleton, local, arm, target, held.orthonormalized(), "crescent")


static func _yaw_pitch(yaw: float, pitch: float) -> Vector3:
	var y := deg_to_rad(yaw)
	var p := deg_to_rad(pitch)
	return Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p)).normalized()


static func _hammer_basis(yaw: float, pitch: float, roll: float) -> Basis:
	var y := _yaw_pitch(yaw, pitch)
	var x := _yaw_pitch(yaw, pitch - 90.0).rotated(y, deg_to_rad(roll))
	return Basis(x, y, x.cross(y)).orthonormalized()


static func _hammer_hold(skeleton: Skeleton3D, local: Array[Transform3D], rig: Dictionary, body: Basis, chest: Transform3D, name: String, phase: float, sway: float, moving: bool, carry: bool) -> void:
	for side in ["r", "l"]:
		for bone in rig[side].chain:
			local[bone].basis = skeleton.get_bone_rest(bone).basis
	rig.l["pole"] = body * Vector3(float(rig.l.side), -0.5, 0.8)
	rig.r["pole"] = body * Vector3(float(rig.r.side), -0.5, 0.8)
	var global := _globals(skeleton, local)
	var arm_length: float = maxf(rig.r.length, 0.76 * global[rig.l.upper].origin.distance_to(global[rig.r.upper].origin))
	var keys: Array = [[0.0] + HAMMER_CARRY]
	if not carry:
		keys.append_array(HAMMER_CLIPS.get(name, []))
		keys.append([HAMMER_BACK] + HAMMER_CARRY)
	var first: Array = keys[0]
	var at: Vector3 = first[1]
	var turn := _hammer_basis(float(first[2]), float(first[3]), float(first[4]))
	for k in keys.size() - 1:
		var a: Array = keys[k]
		var b: Array = keys[k + 1]
		if phase <= float(b[0]) or k == keys.size() - 2:
			var w := smoothstep(0.0, 1.0, clampf((phase - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001), 0.0, 1.0))
			at = (a[1] as Vector3).lerp(b[1], w)
			var qa := _hammer_basis(float(a[2]), float(a[3]), float(a[4])).get_rotation_quaternion()
			var qb := _hammer_basis(float(b[2]), float(b[3]), float(b[4])).get_rotation_quaternion()
			turn = Basis(qa.slerp(qb, w))
			break
	if carry:
		at += Vector3(0.0, sway * (0.035 if moving else 0.012), 0.0)
	var item_basis := (body * turn).orthonormalized()
	var axis := item_basis.y
	var right := chest.origin + body * at * arm_length
	var spacing := minf(float(rig.r.length) * 0.62, GearedHammer.SUPPORT * float(rig.scale))
	var start := local.duplicate()
	for attempt in 4:
		if attempt > 0:
			local.assign(start)
		var target := _shared_grip(skeleton, local, rig, right, {"r": item_basis, "l": item_basis}, {"r": Vector3.ZERO, "l": axis * spacing}, {"r": GearedHammer.KIND, "l": GearedHammer.KIND})
		_hold(skeleton, local, rig.r, target, item_basis, GearedHammer.KIND)
		global = _globals(skeleton, local)
		var grip: Vector3 = global[rig.r.slot].origin
		_hold(skeleton, local, rig.l, grip + axis * spacing, item_basis, GearedHammer.KIND)
		global = _globals(skeleton, local)
		var offset: Vector3 = global[rig.l.slot].origin - grip
		if (offset - axis * offset.dot(axis)).length() < 0.015 * arm_length:
			break
		spacing *= 0.8


## The magic umbrella for one frame, in the right hand; the left keeps the clip's own motion
## but for the beam's two-handed hold. Its keys blend like the hammer's.
static func _umbrella_hold(skeleton: Skeleton3D, local: Array[Transform3D], rig: Dictionary, body: Basis, name: String, phase: float, sway: float, moving: bool, carry: bool) -> void:
	for bone in rig.r.chain:
		local[bone].basis = skeleton.get_bone_rest(bone).basis
	rig.r["pole"] = body * Vector3(-0.9, -0.7, -0.3)
	var global := _globals(skeleton, local)
	var shoulder: Vector3 = global[rig.r.upper].origin
	var arm_length: float = rig.r.length
	if name == "Spellcasting":
		for bone in rig.l.chain:
			local[bone].basis = skeleton.get_bone_rest(bone).basis
		rig.l["pole"] = body * Vector3(0.9, -0.7, -0.2)
		var beam := (body * _hammer_basis(UMBRELLA_BEAM[1], UMBRELLA_BEAM[2], UMBRELLA_BEAM[3])).orthonormalized()
		var at_beam: Vector3 = UMBRELLA_BEAM[0]
		at_beam.y += 0.012 * sway
		var spacing := minf(arm_length * 0.5, GearedUmbrella.SUPPORT * float(rig.scale))
		var target := _shared_grip(skeleton, local, rig, shoulder + body * at_beam * arm_length, {"r": beam, "l": beam}, {"r": Vector3.ZERO, "l": beam.y * spacing}, {"r": GearedUmbrella.KIND, "l": GearedUmbrella.KIND})
		_hold(skeleton, local, rig.r, target, beam, GearedUmbrella.KIND)
		global = _globals(skeleton, local)
		_hold(skeleton, local, rig.l, global[rig.r.slot].origin + beam.y * spacing, beam, GearedUmbrella.KIND)
		return
	var keys: Array = [[0.0] + UMBRELLA_CARRY]
	if not carry:
		keys.append_array(UMBRELLA_CLIPS[name])
		keys.append([HAMMER_BACK] + UMBRELLA_CARRY)
	var at: Vector3 = keys[0][1]
	var turn := _hammer_basis(keys[0][2], keys[0][3], keys[0][4])
	for k in keys.size() - 1:
		var a: Array = keys[k]
		var b: Array = keys[k + 1]
		if phase <= float(b[0]) or k == keys.size() - 2:
			var w := smoothstep(0.0, 1.0, clampf((phase - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001), 0.0, 1.0))
			at = (a[1] as Vector3).lerp(b[1], w)
			turn = Basis(_hammer_basis(a[2], a[3], a[4]).get_rotation_quaternion().slerp(_hammer_basis(b[2], b[3], b[4]).get_rotation_quaternion(), w))
			break
	if carry:
		at += Vector3(0.0, 0.0, sway * (0.05 if moving else 0.012))
	_hold(skeleton, local, rig.r, shoulder + body * at * arm_length, (body * turn).orthonormalized(), GearedUmbrella.KIND)


## The staff in the right hand for one frame. Held upright in the hero's own frame (a turn
## of the torso moves the shoulder, not the staff); the left arm keeps the clip's gesture.
static func _staff_hold(skeleton: Skeleton3D, local: Array[Transform3D], rig: Dictionary, body: Basis, name: String, phase: float, sway: float, moving: bool, carry: bool) -> void:
	var global := _globals(skeleton, local)
	var arm_length: float = rig.r.length
	var at: Vector3 = STAFF_CARRY[0]
	var lean := Vector2(STAFF_CARRY[1], STAFF_CARRY[2])
	if carry:
		at.z += sway * (0.045 if moving else 0.015)
		lean.x += rad_to_deg(sway * 0.035)
	elif STAFF_LOOPS.has(name):
		var loop: Array = STAFF_LOOPS[name]
		at = (loop[0] as Vector3) + Vector3(0, sway * float(loop[3]), 0)
		lean = Vector2(loop[1], loop[2]) + Vector2(sway * 2.0, 0)
	else:
		var keys: Array = [[0.0] + STAFF_CARRY] + STAFF_CLIPS[name] + [[HAMMER_BACK] + STAFF_CARRY]
		for k in keys.size() - 1:
			var a: Array = keys[k]
			var b: Array = keys[k + 1]
			if phase <= float(b[0]) or k == keys.size() - 2:
				var w := smoothstep(0.0, 1.0, clampf((phase - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001), 0.0, 1.0))
				at = (a[1] as Vector3).lerp(b[1], w)
				lean = Vector2(a[2], a[3]).lerp(Vector2(b[2], b[3]), w)
				break
	rig.r["pole"] = body * Vector3(-0.7, -0.9, -0.35)
	var ahead := deg_to_rad(lean.x)
	var out := deg_to_rad(lean.y)
	var axis := Vector3(-sin(out), cos(ahead) * cos(out), sin(ahead) * cos(out))
	_hold(skeleton, local, rig.r, (global[rig.r.upper] as Transform3D).origin + at * arm_length, _along(axis, Vector3.FORWARD), "staff")


static func _shield_rest(rig: Dictionary, idle_globals: Array[Transform3D]) -> Basis:
	return idle_globals[rig.l.slot].basis * (rig.l.correction as Basis) * WeaponGrip.mount("greatshield")


## One frame of the Defender's braced shield (SHIELD_CLIPS): upright and square to the
## front whichever way the torso turns, from the carry and back to it.
static func _shield_hold(skeleton: Skeleton3D, local: Array[Transform3D], rig: Dictionary, idle_globals: Array[Transform3D], name: String, phase: float) -> void:
	for bone in rig.l.chain:
		local[bone].basis = skeleton.get_bone_rest(bone).basis
	var rest := _shield_rest(rig, idle_globals).get_rotation_quaternion()
	var keys: Array = [[0.0, SHIELD_CARRY, null]]
	keys.append_array(SHIELD_CLIPS[name])
	keys.append([HAMMER_BACK, SHIELD_CARRY, null])
	var at := SHIELD_CARRY
	var turn := rest
	for k in keys.size() - 1:
		var a: Array = keys[k]
		var b: Array = keys[k + 1]
		if phase <= float(b[0]) or k == keys.size() - 2:
			var w := smoothstep(0.0, 1.0, clampf((phase - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001), 0.0, 1.0))
			at = (a[1] as Vector3).lerp(b[1], w)
			var from: Quaternion = rest if a[2] == null else Quaternion(Vector3.UP, deg_to_rad(float(a[2])))
			var to: Quaternion = rest if b[2] == null else Quaternion(Vector3.UP, deg_to_rad(float(b[2])))
			turn = from.slerp(to, w)
			break
	var global := _globals(skeleton, local)
	_hold(skeleton, local, rig.l, global[rig.l.upper].origin + at * float(rig.r.length), Basis(turn), "greatshield")


## One frame of the Warrior's lift (SWORD_RAISE).
static func _sword_raise(skeleton: Skeleton3D, local: Array[Transform3D], rig: Dictionary, idle_globals: Array[Transform3D], time: float, length: float) -> void:
	var arm: Dictionary = rig.r
	for bone in arm.chain:
		local[bone].basis = skeleton.get_bone_rest(bone).basis
	var reach := float(arm.length)
	var home: Vector3 = (idle_globals[arm.slot].origin - idle_globals[arm.upper].origin) / reach
	var rest := (idle_globals[arm.slot].basis * (arm.correction as Basis) * WeaponGrip.mount("sword")).get_rotation_quaternion()
	for k in SWORD_RAISE.size() - 1:
		var a: Array = SWORD_RAISE[k]
		var b: Array = SWORD_RAISE[k + 1]
		if time > float(b[0]) and k < SWORD_RAISE.size() - 2:
			continue
		var w := smoothstep(0.0, 1.0, clampf((time - float(a[0])) / maxf(minf(float(b[0]), length) - float(a[0]), 0.001), 0.0, 1.0))
		var from := rest if a[2] == null else _along(a[2], Vector3.RIGHT).get_rotation_quaternion()
		var to := rest if b[2] == null else _along(b[2], Vector3.RIGHT).get_rotation_quaternion()
		var at: Vector3 = (home if a[1] == null else a[1] as Vector3).lerp(home if b[1] == null else b[1] as Vector3, w)
		_hold(skeleton, local, arm, _globals(skeleton, local)[arm.upper].origin + at * reach, Basis(from.slerp(to, w)), "sword")
		return


## A cut's wind-up drawn out to his right (SWORD_OUT); from the blow on the clip is its own.
static func _sword_out(skeleton: Skeleton3D, local: Array[Transform3D], rig: Dictionary, name: String, time: float) -> void:
	var spec: Array = SWORD_OUT[name]
	var w := smoothstep(-0.02, 0.05, time) * (1.0 - smoothstep(float(spec[0]) * 0.66, float(spec[0]), time))
	if w <= 0.0:
		return
	var arm: Dictionary = rig.r
	var own := {}
	for joint in ["upper", "lower", "hand"]:
		own[int(arm[joint])] = local[int(arm[joint])].basis.get_rotation_quaternion()
	_hold(skeleton, local, arm, _globals(skeleton, local)[arm.upper].origin + (spec[1] as Vector3) * float(arm.length), _along(spec[2], Vector3.RIGHT), "sword")
	for bone: int in own:
		local[bone].basis = Basis((own[bone] as Quaternion).slerp(local[bone].basis.get_rotation_quaternion(), w))


static func _build(source: Animation, library: AnimationLibrary, skeleton: Skeleton3D, family: StringName, rig: Dictionary, name: String, carry: bool, bow_shot: bool, spear: bool, bard_song := false, bard_left := false) -> Animation:
	var result := Animation.new()
	result.length = source.length
	result.loop_mode = source.loop_mode
	var tracks := _track_map(source, skeleton)
	var idle := library.get_animation("Idle")
	var idle_tracks := _track_map(idle, skeleton)
	var idle_globals := _globals(skeleton, _frame(idle, skeleton, idle_tracks, 0.25))
	var arm_bones: Array[int] = []
	for side in ["r", "l"]:
		for key in ["upper", "lower", "hand"]:
			arm_bones.append(int(rig[side][key]))
		if family in [&"lancer", &"mechanic", &"parasol"]:
			arm_bones.append_array(rig[side].chain)
	var output_tracks := {}
	var prefix := String(source.track_get_path(0)).split(":")[0]
	for bone in arm_bones:
		var path := NodePath("%s:%s" % [prefix, skeleton.get_bone_name(bone)])
		var track := result.find_track(path, Animation.TYPE_ROTATION_3D)
		if track < 0:
			track = result.add_track(Animation.TYPE_ROTATION_3D)
			result.track_set_path(track, path)
		while result.track_get_key_count(track) > 0:
			result.track_remove_key(track, 0)
		output_tracks[bone] = track
	var steps := maxi(12, ceili(source.length * SAMPLES * (2.0 if (family == &"mechanic" and HAMMER_CLIPS.has(name)) or (family == &"lancer" and name == SPEAR_THRUST) else 1.0)))
	var moving := name.begins_with("Running") or name.begins_with("Walking") or name == "Fly_Forward"
	# The spear turns further across the body when this clip's torso motion
	# would bring the shaft through it. One turn per clip keeps the arms steady.
	var spear_tune: Array[float] = [0.0, 0.0, 0.0, 0.62, 0.0]
	if family == &"lancer":
		spear_tune = _spear_tune(source, skeleton, tracks, rig, idle_globals, name, steps, carry, spear)
	for k in steps + 1:
		var time := source.length * float(k) / float(steps)
		var phase := float(k) / float(steps)
		var sway := sin(TAU * phase)
		var local := _frame(source, skeleton, tracks, time)
		var global := _globals(skeleton, local)
		var chest: Transform3D = global[rig.chest]
		var body := (chest.basis * skeleton.get_bone_global_rest(rig.chest).basis.inverse()).orthonormalized()
		var arm_length: float = rig.r.length
		_prepare_arms(rig, body, chest.basis * idle_globals[rig.chest].basis.inverse(), idle_globals)
		if carry:
			# Restrained arm swing leaves the original hips, breathing and gait.
			for side in ["r", "l"]:
				var arm: Dictionary = rig[side]
				var sign_side := -1.0 if side == "r" else 1.0
				var amplitude := 0.13 if moving else 0.015
				if side == "l" and family in [&"warrior", &"priest", &"summoner", &"defender", &"darklord"]:
					amplitude *= 0.35
				for joint in ["upper", "lower", "hand"]:
					var bone: int = arm[joint]
					var turn := Basis(Vector3.RIGHT, sway * amplitude * sign_side)
					_rotation(skeleton, local, bone, turn * idle_globals[bone].basis)
			if family == &"priest":
				global = _globals(skeleton, local)
				var shoulder: Vector3 = global[rig.r.upper].origin
				# The wand's jewelled head stands at the height of the face: carried out at
				# the hero's right, leaning away from the face and turned to be seen.
				var target := shoulder + PRIEST_WAND.hand * arm_length
				target.z += sway * arm_length * (0.045 if moving else 0.015)
				_hold(skeleton, local, rig.r, target, _along(PRIEST_WAND.lean + Vector3(0, 0, sway * 0.035), PRIEST_WAND.side), "wand")
		if family in [&"mage", &"summoner"]:
			_staff_hold(skeleton, local, rig, body, name, phase, sway, moving, carry)
		if family == &"darklord" and carry:
			# The scepter upright in the right hand like a staff; the left forearm
			# raised level across the body, fist closed: the raven's perch.
			global = _globals(skeleton, local)
			var shoulder: Vector3 = global[rig.r.upper].origin
			# (Well out to his right and leaning away, so its head never hangs before his face.)
			var target := shoulder + Vector3(-0.44, -0.58, 0.46) * arm_length
			target.z += sway * arm_length * (0.045 if moving else 0.015)
			var pitch := deg_to_rad(9.0) + sway * 0.03
			_hold(skeleton, local, rig.r, target, _along(Vector3(-0.17, cos(pitch), sin(pitch)), Vector3.FORWARD), "staff")
			var left: Vector3 = global[rig.l.upper].origin
			var perch := left + Vector3(-0.22, -0.42, 0.62) * arm_length
			perch.y += sway * arm_length * (0.02 if moving else 0.008)
			_hold(skeleton, local, rig.l, perch, _along(Vector3(-0.9, 0.1, 0.4), Vector3.UP), "sword")
		if family == &"darklord" and name in LORD_CLIPS:
			var arm: Dictionary = rig.r
			var own := {}
			for joint in ["upper", "lower", "hand"]:
				own[int(arm[joint])] = local[int(arm[joint])].basis.get_rotation_quaternion()
			var shoulder: Vector3 = global[arm.upper].origin
			var target := shoulder + body * Vector3(-0.66, -0.2 + 0.05 * sway, 0.4) * arm_length
			_hold(skeleton, local, arm, target, body * _along(Vector3(-0.26, 1.0, 0.16), Vector3.FORWARD), "staff")
			var held := smoothstep(0.0, 0.2, phase) * (1.0 - smoothstep(0.84, 1.0, phase))
			for bone: int in own:
				local[bone].basis = Basis((own[bone] as Quaternion).slerp(local[bone].basis.get_rotation_quaternion(), held))
		if family == &"bard" and (carry or bard_song or bard_left):
			_bard_hold(skeleton, local, rig, body, name, phase, sway, moving, bard_song, bard_left)
		if family == &"assassin" and carry:
			# Twin daggers held low in front, points forward and a little out,
			# edges up and down: the stance of a hunter ready to lunge.
			global = _globals(skeleton, local)
			for side in ["r", "l"]:
				var arm: Dictionary = rig[side]
				var out := -1.0 if side == "r" else 1.0
				var shoulder: Vector3 = global[arm.upper].origin
				var target := shoulder + Vector3(out * 0.08, -0.6, 0.48) * arm_length
				target.y += sway * out * arm_length * (0.04 if moving else 0.012)
				var blade_basis := _along(Vector3(out * 0.32, -0.18, 1.0), Vector3.UP)
				_hold(skeleton, local, arm, target, blade_basis, "dagger")
		if family == &"gunslinger" and (carry or GUN_CLIPS.has(name)):
			_gun_hold(skeleton, local, rig, body, name, phase, sway, moving, carry)
		if family == &"lunar" and (carry or MOON_CLIPS.has(name)):
			_moon_hold(skeleton, local, rig, body, name, phase, sway, moving, carry)
		if family == &"mechanic" and (carry or HAMMER_CLIPS.has(name)):
			_hammer_hold(skeleton, local, rig, body, chest, name, phase, sway, moving, carry)
		if family == &"parasol" and (carry or UMBRELLA_CLIPS.has(name)):
			_umbrella_hold(skeleton, local, rig, body, name, phase, sway, moving, carry)
		if family == &"muaythai" and carry:
			# The Muay Thai guard: both fists (in knuckle dusters) up before the breast, the left
			# leading, elbows in, bouncing lightly with the step (nothing is held: the dusters
			# sit on the fists, HandWraps). The wrists stay straight, the backs of the hands turn
			# up and out; the fists stop short of the chin, so the face is seen.
			global = _globals(skeleton, local)
			for side in ["r", "l"]:
				var arm: Dictionary = rig[side]
				var out := -1.0 if side == "r" else 1.0
				var shoulder: Vector3 = global[arm.upper].origin
				var target := shoulder + (Vector3(-out * 0.1, -0.34, 0.5) if side == "r" else Vector3(-out * 0.14, -0.26, 0.66)) * arm_length
				target.y += sway * out * arm_length * (0.04 if moving else 0.012)
				var aim := Vector3(-out * 0.2, 0.24, 1.0).normalized()
				_hold(skeleton, local, arm, target, _fist(aim, out), "wraps")
				var posed := _globals(skeleton, local)
				var fore: Vector3 = (posed[arm.hand].origin - posed[arm.lower].origin).normalized()
				_hold(skeleton, local, arm, target, _fist(aim.lerp(fore, 0.6).normalized(), out), "wraps")
		if family == &"archer":
			global = _globals(skeleton, local)
			var shoulder: Vector3 = global[rig.l.upper].origin
			var target := shoulder + Vector3(-0.1, -0.45, 0.64) * arm_length
			var bow_basis := Basis(Vector3.BACK, -0.08 + sway * 0.03)
			if bow_shot:
				# The torso turns to draw, but the bow aims along the hero's
				# actual facing direction, rather than into the rotated torso.
				target = (shoulder + global[rig.r.upper].origin) * 0.5 + Vector3(0.08, -0.10, 0.86) * arm_length
				bow_basis = Basis.IDENTITY
				# A fifth of the arm, but no further behind the (unbending) string
				# than the original bodies draw: the same held-gear distance on every body.
				var pull := sin(PI * clampf(time / 0.46, 0.0, 1.0)) * minf(arm_length * 0.20, BOW_DRAW_MAX * float(rig.scale))
				var draw := Vector3(0, 0, -0.095 * 2.2 * float(rig.scale) - pull)
				var right_item: Basis = global[rig.r.slot].basis * (rig.r.correction as Basis) * WeaponGrip.mount("sword")
				target = _shared_grip(skeleton, local, rig, target, {"r": right_item, "l": bow_basis}, {"r": draw, "l": Vector3.ZERO}, {"r": "sword", "l": "bow"})
				_hold(skeleton, local, rig.l, target, bow_basis, "bow")
				_hold(skeleton, local, rig.r, target + draw, right_item, "sword")
			elif name == "Cheer":
				# The bow is raised beside the head, never across the face: the hand
				# goes out to the side and up, and pumps the bow twice.
				var pump := 0.5 - 0.5 * cos(2.0 * TAU * phase)
				target = shoulder + Vector3(0.74 - 0.08 * pump, 0.1 + 0.36 * pump, 0.34) * arm_length
				_hold(skeleton, local, rig.l, target, Basis(Vector3.BACK, -0.2 + 0.1 * pump), "bow")
			else:
				_hold(skeleton, local, rig.l, target, bow_basis, "bow")
		if family == &"lancer":
			_spear_hold(skeleton, local, rig, body, chest, name, time, phase, source.length, carry, spear, spear_tune)
		if family == &"defender" and carry:
			# The great shield is carried out in front of the left shoulder, its
			# face forward as at rest, so it never lies across the arm or the hip.
			global = _globals(skeleton, local)
			var shoulder: Vector3 = global[rig.l.upper].origin
			var target := shoulder + SHIELD_CARRY * arm_length
			target.z += sway * arm_length * (0.03 if moving else 0.01)
			_hold(skeleton, local, rig.l, target, _shield_rest(rig, idle_globals), "greatshield")
		if family == &"warrior" and name == "Spellcast_Raise":
			_sword_raise(skeleton, local, rig, idle_globals, time, source.length)
		elif family == &"warrior" and SWORD_OUT.has(name):
			_sword_out(skeleton, local, rig, name, time)
		if family == &"defender" and SHIELD_CLIPS.has(name):
			_shield_hold(skeleton, local, rig, idle_globals, name, phase)
		for bone in arm_bones:
			result.rotation_track_insert_key(output_tracks[bone], time, local[bone].basis.get_rotation_quaternion())
	return result
