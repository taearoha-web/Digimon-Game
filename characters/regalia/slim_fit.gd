class_name SlimFit
extends RefCounted
## Takes a worn piece in: what lies on the body stays where it is cut, what stands off it is
## drawn closer, the more the further out it reaches. Every point moves along its own line
## from the body's middle and none overtakes another, so layers, borders and patterns keep
## their order; skirts, capes, pauldrons, sleeves and greaves only lose their puff.
## Works on the finished mesh of a piece (StarGearArt._store), in the frame of its bone.

## Where the bones of the chest and the hips stand in the model: both pieces are taken in
## round the same line, so a coat still lies over the skirt under it.
const TRUNK := {"chest": Vector3(0, 0.51, 0.04), "amulet": Vector3(0, 0.51, 0.04), "belt": Vector3(0, 0.3, 0.04)}
const MIDDLE := 0.034               ## the trunk's middle, z in the model
const GIRTH := Vector2(0.146, 0.112)  ## half its width and depth, dressed
const TRUNK_KEEP := Vector2(0.5, 0.62)  ## the share kept of what stands out, sideways and in depth

const SLEEVE := Vector3(0.11, -0.21, 0.01)  ## from the shoulder joint to the hand (left)
const ARM := 0.062
const ARM_KEEP := 0.6

const SKULL := Vector3(0, 0.15, 0.0)
const HAIR := Vector3(0.215, 0.2, 0.21)
const HELM_KEEP := 0.74

const SHIN := 0.066
const SHIN_KEEP := 0.52


static func takes(part: String) -> bool:
	return TRUNK.has(part) or part in ["pauldron", "helm", "boots"]


## A finished surface of [param part], taken in.
static func fit(arrays: Array, part: String, side: float) -> void:
	var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var facing: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	if TRUNK.has(part):
		_trunk(at, facing, (TRUNK[part] as Vector3).z - MIDDLE)
	elif part == "pauldron":
		_arm(at, facing, Vector3(SLEEVE.x * side, SLEEVE.y, SLEEVE.z))
	elif part == "helm":
		_head(at, facing)
	elif part == "boots":
		_shin(at, facing)
	arrays[Mesh.ARRAY_VERTEX] = at
	arrays[Mesh.ARRAY_NORMAL] = facing


## The normal of a surface whose points were drawn in along [param out] ([param along] of a
## step that way is left) and with it closer round the middle ([param round]).
static func _turned(n: Vector3, out: Vector3, along: float, round: float, axis: Vector3) -> Vector3:
	var o := out * n.dot(out)
	var a := axis * n.dot(axis)
	return (o / along + (n - o - a) / round + a).normalized()


static func _trunk(at: PackedVector3Array, facing: PackedVector3Array, dz: float) -> void:
	for i in at.size():
		var v := at[i]
		var x := v.x
		var z := v.z + dz
		var u := x / GIRTH.x
		var w := z / GIRTH.y
		var q := u * u + w * w
		if q <= 1.0:
			continue
		var far := sqrt(q)
		var keep := (TRUNK_KEEP.x * u * u + TRUNK_KEEP.y * w * w) / q
		var s := (1.0 + (far - 1.0) * keep) / far
		at[i] = Vector3(x * s, v.y, z * s - dz)
		facing[i] = _turned(facing[i], Vector3(x, 0, z).normalized(), keep, s, Vector3.UP)


static func _arm(at: PackedVector3Array, facing: PackedVector3Array, hand: Vector3) -> void:
	var long := hand.length_squared()
	var axis := hand / sqrt(long)
	for i in at.size():
		var v := at[i]
		var foot := hand * clampf(v.dot(hand) / long, 0.0, 1.0)
		var off := v - foot
		var far := off.length()
		if far <= ARM:
			continue
		var s := (ARM + (far - ARM) * ARM_KEEP) / far
		at[i] = foot + off * s
		facing[i] = _turned(facing[i], off / far, ARM_KEEP, s, axis)


static func _head(at: PackedVector3Array, facing: PackedVector3Array) -> void:
	for i in at.size():
		var off := at[i] - SKULL
		var far := (off / HAIR).length()
		if far <= 1.0:
			continue
		var s := (1.0 + (far - 1.0) * HELM_KEEP) / far
		at[i] = SKULL + off * s
		facing[i] = _turned(facing[i], off.normalized(), HELM_KEEP, s, Vector3.ZERO)


## Greaves: the shoe at their foot keeps its size.
static func _shin(at: PackedVector3Array, facing: PackedVector3Array) -> void:
	for i in at.size():
		var v := at[i]
		var far := sqrt(v.x * v.x + v.z * v.z)
		if far <= SHIN:
			continue
		var keep := lerpf(1.0, SHIN_KEEP, smoothstep(-0.095, -0.05, v.y))
		var s := (SHIN + (far - SHIN) * keep) / far
		at[i] = Vector3(v.x * s, v.y, v.z * s)
		facing[i] = _turned(facing[i], Vector3(v.x, 0, v.z) / far, keep, s, Vector3.UP)
