extends RefCounted
## The hero pieces of the จอมเวทย์ร่ม's greatest skills (star, god and ★500 art) for god_solid:
## the rain goddess and the sea of clouds. Umbrellas, petals and silk come from ParasolMeshes.
## Built once and cached.
const K := preload("res://combat/god_art/_kit_ranged.gd")
const Goddess := preload("res://combat/parasol_art/thai_goddess.gd")
## The rainbow the class paints with: soft enough to stay pretty on grass in daylight.
const RAINBOW: Array[Color] = [Color("ff5a6e"), Color("ff9a5a"), Color("ffd866"), Color("7fe89a"), Color("6fd0ff"), Color("8f9cff"), Color("d08aff")]

static var _meshes := {}


static func get_mesh(kind: String) -> ArrayMesh:
	if not _meshes.has(kind):
		_meshes[kind] = _build(kind)
	return _meshes[kind]


static func _build(kind: String) -> ArrayMesh:
	var b := K.Build.new()
	match kind:
		"cloud":
			_cloud(b)
		"rain_goddess":
			Goddess.build(b, Goddess.RAIN)
	return b.commit()


## A toon cloud: a bank of round billows, bright on top and coloured under (radius ~1.6).
static func _cloud(b: K.Build) -> void:
	b.emit = 0.45
	var billows := [[0.0, 0.0, 0.0, 0.72], [-0.75, -0.08, 0.12, 0.55], [0.8, -0.06, 0.08, 0.58], [-1.35, -0.2, 0.02, 0.36], [1.4, -0.18, 0.0, 0.38], [0.35, 0.18, -0.35, 0.55], [-0.4, 0.1, -0.35, 0.5], [0.25, -0.18, 0.5, 0.42], [-0.45, -0.2, 0.48, 0.36]]
	for c in billows:
		var r := float(c[3])
		b.ball(Vector3(c[0], c[1], c[2]), Vector3(r, r * 0.78, r), Color.WHITE, Color(0.62, 0.86, 0.9), 9, 6)
