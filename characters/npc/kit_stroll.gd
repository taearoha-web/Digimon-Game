extends RefCounted
## A walk for people who carry something: the rig's own Walking_A, but the right arm is held
## as it is in Idle, so that a parasol, a stick or a watering can (drawn for that hand)
## neither swings round nor cuts into the clothes. Made once for each rig's shared library
## (HeroVisual lets every clip named Chibi_ run round and round).
const CLIP := &"Chibi_Stroll"
const HELD := ["RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand"]


static func add_to(player: AnimationPlayer) -> void:
	if player == null or player.has_animation(CLIP) or not player.has_animation("Idle") or not player.has_animation("Walking_A"):
		return
	var library := player.get_animation_library("")
	if library == null:
		return
	var idle := player.get_animation("Idle")
	var clip := player.get_animation("Walking_A").duplicate(true) as Animation
	clip.loop_mode = Animation.LOOP_LINEAR
	for t in idle.get_track_count():
		var path := idle.track_get_path(t)
		if idle.track_get_type(t) != Animation.TYPE_ROTATION_3D or not String(path.get_concatenated_subnames()) in HELD:
			continue
		var to := clip.find_track(path, Animation.TYPE_ROTATION_3D)
		if to < 0:
			to = clip.add_track(Animation.TYPE_ROTATION_3D)
			clip.track_set_path(to, path)
		while clip.track_get_key_count(to) > 0:
			clip.track_remove_key(to, 0)
		var held := idle.rotation_track_interpolate(t, idle.length * 0.5)
		clip.rotation_track_insert_key(to, 0.0, held)
		clip.rotation_track_insert_key(to, clip.length, held)
	library.add_animation(CLIP, clip)
