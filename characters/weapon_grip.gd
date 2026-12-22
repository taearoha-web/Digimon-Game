class_name WeaponGrip
extends RefCounted
## Model geometry is normalized at its actual handle. This is the separate
## conversion from that model convention into KayKit's hand-slot axes.


static func mount(kind: String) -> Basis:
	match kind:
		"greatshield":
			# The Defender braces its great shield in front: face forward, not out to the side.
			return Basis(Vector3.FORWARD, PI * 0.5) * Basis(Vector3.UP, -PI * 0.5)
		"shield", "book", "tome":
			# Face away from the left arm; top points towards the elbow.
			return Basis(Vector3.FORWARD, PI * 0.5)
		"bow", "lute":
			# The left arm holds the bow (the lute's neck); the right hand draws its
			# string (strums the lute).
			return Basis(Vector3.RIGHT, PI * 0.5)
		"wraps":
			# A fist in knuckle dusters (HandWraps): the knuckle bar faces forward on either hand.
			return Basis.IDENTITY
		"pistol":
			# A twin pistol (TwinPistols): the barrel points where the knuckles face.
			return Basis.IDENTITY
		"crescent":
			return Basis.IDENTITY
		"umbrella":
			# The shaft along +Y; the furled silk is round, so only the hook has a side.
			return Basis(Vector3.UP, PI)
		"scepter":
			# The raven on the Dark Lord's scepter looks ahead, its wings to his either side.
			return Basis(Vector3.UP, PI * 0.5)
		"hammer":
			return Basis(Vector3.UP, PI)
	return Basis(Vector3.UP, PI)


static func hand_for(kind: String) -> String:
	return "handslot.l" if kind in ["bow", "shield", "greatshield", "book", "tome", "lute"] else "handslot.r"
