class_name FoxFx
extends RefCounted
## The art of the nine-tailed fox's fight: the warnings on the ground, the wind-ups at its
## mouth, tails and paws, and the blows (FoxMoves' shapes). Pictures only: nothing here hurts.
## Every call is safe on any device: it draws less, or nothing, at low quality, in the safe
## picture and under memory pressure. `fox`: the boss's Mob (its visual is a NineTailFoxVisual).


## The warning of a move: every shape on the ground, filling up until it lands (`lead`
## seconds plus the shape's own `at`). Frees itself. null when nothing is drawn.
static func telegraph(_parent: Node3D, _kind: String, _shapes: Array, _lead: float) -> Node3D:
	return null


## The gathering of power on the fox itself while the warning fills.
static func windup(_fox: Node3D, _kind: String, _shapes: Array, _lead: float) -> void:
	pass


## The blow of one shape, at the moment it lands.
static func strike(_parent: Node3D, _fox: Node3D, _kind: String, _shape: Dictionary) -> void:
	pass


## The seal breaking and the fox coming out at `at`.
static func emerge(_parent: Node3D, _at: Vector3) -> void:
	pass


## A roar at the start of a phase (1, 2), or the last rage (3).
static func roar(_fox: Node3D, _phase: int) -> void:
	pass


## The fox falling: it breaks up into foxfire that rises to the moon.
static func fall(_parent: Node3D, _fox: Node3D) -> void:
	pass


## The fox going back into its stone when the hour ends.
static func seal(_parent: Node3D, _at: Vector3) -> void:
	pass
