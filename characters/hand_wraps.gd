class_name HandWraps
extends RefCounted
## The Muay Thai fighter's fists (สนับมือ): worn on both hands (HeroVisual holds the same
## look in each). The weapon kind stays "wraps" inside the game (saved items, looks,
## icons). regalia/arms/wraps_arms.gd draws them: rope-bound hands with an iron knuckle
## guard, up to golden gauntlets with claws and a mane of flame; this file knows the
## looks, the hand's measures and how a fist is fitted. pieces() keeps the bare dusters
## the Chatur fists are built over.
## Every look kind is handled here so the weapon reads the same whoever draws it:
##   wraps_<0-9>                the ten gear tiers (ItemData)
##   star_wraps_<50..200>       star gear (StarGearData)
##   set_wraps_muaythai         the 250-star class set (SetGearData)
##   sky_wraps_muaythai         the 350-star class set (Star350Gear, its sky tint)
##   divine_wraps_muaythai_200  the divine weapon (DivineGearData)
##   dragon_wraps_muaythai      the Dragon God weapon (DragonGearData), built by
##                              DragonGearArt (the same fists in jade and gold, the
##                              dragon rearing its head over the knuckles) in this layout
## Model convention: the grip (the hand slot, where a held handle would pass through the
## closed fingers) at the origin, as a RIGHT fist sits in the grip space every rig shares
## (HeroVisual's slot fix lines the chibi slots up with KayKit's): the forearm runs to
## -X (the wrist at about (-0.063, 0, 0.038) on the original chibi boy), the fingers'
## striking face looks +X, the knuckles stack along Y and the back of the hand faces +Z.
## The finger rings stand along that knuckle line (one per finger, the finger through
## each along Z) and the bar rides in front of them. HeroVisual mirrors the piece for the
## left fist and sizes it to each body's hand (fit).

const KIND := "wraps"
const ARMS := preload("res://characters/regalia/arms/wraps_arms.gd")

## The hand's middle in the grip space (the fist's centre line), its half-height (across
## the knuckles, Y) and half-thickness (palm to back, Z) on the reference hand, and the
## wrist's radius. fit centres the hand here; the tests measure the fit from it.
const HAND_CENTRE := Vector3(-0.062, -0.018, 0.028)
const HAND_RY := 0.088
const HAND_RZ := 0.058
const WRIST_R := 0.05
## The middle of the knuckle bar on the striking face.
const KNUCKLES := Vector3(-0.014, -0.016, -0.008)
## The four finger rings' spacing along the knuckle line (Y) and their centre behind
## the bar (X; the ring's front edge runs inside the bar).
const RING_STEP := 0.045
const RING_X := KNUCKLES.x - 0.024
## The palm grip's middle (in the palm, behind the curled fingers).
const GRIP := KNUCKLES + Vector3(-0.052, 0.0, -0.03)
## The reference hand: the distance from the grip to the hand bone's root (the chibi
## boy's RightHand) that the pieces are authored for.
const REF_HAND := 0.0735
## Where the fist's centre sits from the hand bone's root (reference hand units).
const CHIBI_FIST := Vector3(0.0, -0.018, -0.01)
const KAYKIT_FIST := Vector3(0.05, 0.0, -0.01)
## KayKit's round mitt is bigger than a chibi fist: the dusters grow to cover it.
const KAYKIT_SIZE := 1.25
## The icon's turn: the bar on top, the four rings in a row facing out, the grip below,
## turned a little to show the bar's depth (every icon path: tier, star, set, divine,
## dragon).
const ICON_ROTATION := Vector3(0, 28, 90)

## Mirrored in X: the left fist's.
const FLIP := Transform3D(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3.ZERO)

static var _ring: TorusMesh
static var _bump: CylinderMesh
static var _plate: BoxMesh
static var _grip: CapsuleMesh
static var _gem: SphereMesh


static func is_look(look: String) -> bool:
	return StarGearData.kind_from_look(look) == KIND


static func _meshes() -> void:
	if _ring != null:
		return
	_ring = TorusMesh.new()
	_ring.inner_radius = 0.013
	_ring.outer_radius = 0.022
	_ring.rings = 12
	_ring.ring_segments = 5
	_bump = CylinderMesh.new()
	_bump.top_radius = 0.0165
	_bump.bottom_radius = 0.0165
	_bump.height = 0.05
	_bump.radial_segments = 8
	_bump.rings = 1
	_plate = BoxMesh.new()
	_plate.size = Vector3.ONE
	_grip = CapsuleMesh.new()
	_grip.radius = 0.011
	_grip.height = 0.15
	_grip.radial_segments = 6
	_grip.rings = 1
	_gem = SphereMesh.new()
	_gem.radius = 0.5
	_gem.height = 1.0
	_gem.radial_segments = 6
	_gem.rings = 3


## A transform laying a mesh's own Y axis along [param axis] at [param at], scaled by
## [param size] (x, y along the axis, z).
static func _along(at: Vector3, axis: Vector3, size: Vector3) -> Transform3D:
	var y := axis.normalized()
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(y).normalized()
	return Transform3D(Basis(x * size.x, y * size.y, z * size.z), at)


## The y of finger ring [param k] (0 the little finger's .. 3 the index's).
static func ring_y(k: int) -> float:
	return KNUCKLES.y + (float(k) - 1.5) * RING_STEP


## Every piece of the dusters as [mesh, role, transform]; role is "metal", "accent",
## "gem" or "glow".
static func pieces() -> Array:
	_meshes()
	var out: Array = []
	var top := ring_y(3) + RING_STEP * 0.5
	var bottom := ring_y(0) - RING_STEP * 0.5
	for k in 4:
		var y := ring_y(k)
		# The finger ring (axis Z: the finger passes through it), a flat band of metal.
		out.append([_ring, "metal", Transform3D(Basis(Vector3.RIGHT, Vector3.BACK * 2.6, Vector3.DOWN), Vector3(RING_X, y, KNUCKLES.z))])
		# Its bump on the knuckle bar (a flattened cylinder): the bar's scalloped face.
		out.append([_bump, "metal", Transform3D(Basis(Vector3.RIGHT * 0.52, Vector3.BACK, Vector3.DOWN * 1.27), Vector3(KNUCKLES.x, y, KNUCKLES.z))])
	# The web joining the rings to the bar, along the whole knuckle line.
	out.append([_plate, "metal", Transform3D(Basis.from_scale(Vector3(0.012, top - bottom - 0.006, 0.04)), Vector3(KNUCKLES.x - 0.007, KNUCKLES.y, KNUCKLES.z))])
	# The palm grip (in the palm, behind the curled fingers), bound in the accent colour,
	# and the two ends of the frame joining it to the bar.
	var grip_at := GRIP
	out.append([_grip, "accent", Transform3D(Basis.from_scale(Vector3(1.0, 1.05, 1.0)), grip_at)])
	for y in [top - 0.004, bottom + 0.004]:
		var from := Vector3(KNUCKLES.x - 0.01, y, KNUCKLES.z - 0.004)
		var to := Vector3(grip_at.x, y, grip_at.z)
		out.append([_plate, "metal", _along((from + to) * 0.5, to - from, Vector3(0.016, from.distance_to(to) + 0.012, 0.03))])
		# The grip's metal caps.
		out.append([_gem, "metal", Transform3D(Basis.from_scale(Vector3.ONE * 0.026), Vector3(grip_at.x, y, grip_at.z))])
	return out


## Fits a built dusters [param root] (build / DragonGearArt) to a hand: [param hand] is
## the hand bone's root in the grip space as for a right hand (HeroVisual._hand_in_grip),
## [param left] mirrors it. The piece is sized to the hand (its distance from the grip
## against REF_HAND) and the fist centred on the hand's root, where every chibi body's
## fist sits (a little toward the palm); KayKit's round mitt sits further out (kaykit).
static func fit(root: Node3D, hand: Vector3, left: bool, kaykit := false) -> void:
	var k := clampf(hand.length() / REF_HAND, 0.5, 3.0) if hand != Vector3.ZERO else 1.0
	if kaykit:
		k *= KAYKIT_SIZE
	var at := Vector3.ZERO
	if hand != Vector3.ZERO:
		var want := hand + (KAYKIT_FIST if kaykit else CHIBI_FIST) * k
		at = want - HAND_CENTRE * k
	var flip := Vector3(-1, 1, 1) if left else Vector3.ONE
	root.transform = Transform3D(Basis.from_scale(Vector3.ONE * k * flip), at * flip)
	if left:
		_mirror(root)


## A mirrored node turns a double-sided surface's normals inside out (the left fist would lie
## in the dark): what hangs under [param root] is mirrored in its mesh as well, so that every
## surface is drawn the right way round again, in the same place.
static func _mirror(root: Node3D) -> void:
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		if part.has_meta(&"mirrored") or not part.mesh is ArrayMesh:
			continue
		part.set_meta(&"mirrored", true)
		part.mesh = _mirrored(part.mesh)
		part.transform *= FLIP


## [param mesh] mirrored in X, its faces wound the right way round (cached beside it).
static func _mirrored(mesh: ArrayMesh) -> ArrayMesh:
	if mesh.has_meta(&"mirrored"):
		return mesh.get_meta(&"mirrored")
	var out := ArrayMesh.new()
	for k in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(k)
		for layer in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL]:
			var points: PackedVector3Array = arrays[layer]
			for i in points.size():
				points[i].x = -points[i].x
			arrays[layer] = points
		var order: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()))
		for i in range(0, order.size() - 2, 3):
			var first := order[i]
			order[i] = order[i + 1]
			order[i + 1] = first
		arrays[Mesh.ARRAY_INDEX] = order
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		out.surface_set_material(k, mesh.surface_get_material(k))
	mesh.set_meta(&"mirrored", out)
	return out


## The rank (Regalia) and the palette a look is drawn in (wraps_arms.gd).
static func _spec(look: String) -> Array:
	if look.begins_with("star_"):
		var stars := StarGearData.stars_from_look(look)
		return [Regalia.STAR + StarGearData.index(stars), StarGearData.palette(stars, "muaythai")]
	if look.begins_with("divine_"):
		return [Regalia.DIVINE, {"metal": Color("ffd24a"), "cloth": Color("fff8e8"), "gem": Color("ff7a1a")}]
	if look.begins_with("set_") or look.begins_with("sky_"):
		var sky := look.begins_with("sky_")
		return [Regalia.SKY if sky else Regalia.SET, SetGearArt._palette("muaythai", sky)]
	if look.begins_with("heaven_"):
		return [Regalia.HEAVEN, Star500GearArt.palette("muaythai")]
	var tier := clampi(int(look.rsplit("_", true, 1)[-1]), 0, 9)
	return [Regalia.PLAIN + tier, Regalia.plain_palette(tier)]


## The dusters of [param look]: a root (named after the look) holding one model node
## (a single baked mesh, see _bake).
static func build(look: String) -> Node3D:
	# The Dragon God's dusters are a dragon weapon (DragonGearArt: two surfaces, the
	# dragon over the knuckles, its pulse of light and breath), laid out in this grip space.
	if look.begins_with("dragon_"):
		return DragonGearArt.build(look)
	if ChaturGearArt.is_look(look):
		return ChaturGearArt.build(look)
	var root := Node3D.new()
	root.name = look
	# Baked into ONE cached mesh (metal and cloth, and light), so a crowd of fighters stays
	# inside the phone's node budget (phone_budget_test).
	var key := "arms_" + look
	if not StarGearArt._cache.has(key):
		var spec := _spec(look)
		var b := StarGearArt._builder()
		ARMS.draw(b, spec[1], spec[0])
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	return root
