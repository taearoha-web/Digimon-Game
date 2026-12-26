class_name GearFinish
extends RefCounted
## What a part of worn gear or a weapon is made of, carried in its colour's alpha through
## every shade, blend and cut (Color.lightened and lerp keep it): shaders/gear_finish.
## Tag a colour once where a class sets its palette: GearFinish.metal(Color("f0b23c")).
const CLOTH := 1.0
const METAL := 0.92
const SATIN := 0.84     ## the class's motif woven tone on tone
const BROCADE := 0.76   ## the motif embroidered in gold (or the class's own thread)
const GEM := 0.68
const PEARL := 0.6
const SCALE := 0.52
const FEATHER := 0.44

const SHADER := preload("res://shaders/gear_finish.gdshader")
const MOTIF := "res://assets/textures/gear/%s.png"
## The embroidery's thread where it is not gold.
const THREADS := {"midnight": Color("dfe8ff"), "seafoam": Color("f6fbff"), "shadow": Color("ff4fd8")}

## How much of the sun comes through a wing's feather.
const THIN := 0.8
## What the keys of baked wings begin with (StarGearArt._cache).
const WINGS: Array[String] = ["wing|", "steel_wing|", "archer_wing_", "heavenwing_", "chaturwing_", "chaturspin_", "dragonpair|", "clockwork|", "gunslinger_wing_"]

static var _materials := {}


static func tag(c: Color, code: float) -> Color:
	return Color(c, code)


static func metal(c: Color) -> Color:
	return Color(c, METAL)


static func satin(c: Color) -> Color:
	return Color(c, SATIN)


static func brocade(c: Color) -> Color:
	return Color(c, BROCADE)


static func gem(c: Color) -> Color:
	return Color(c, GEM)


static func pearl(c: Color) -> Color:
	return Color(c, PEARL)


static func scale(c: Color) -> Color:
	return Color(c, SCALE)


static func feather(c: Color) -> Color:
	return Color(c, FEATHER)


## Whether [param mat] is this finish: its colours are in the vertices.
static func is_on(mat: Material) -> bool:
	return mat is ShaderMaterial and (mat as ShaderMaterial).shader == SHADER


## The motif of a wing (StarGearArt's builder: b["motif"] = GearFinish.wing(tint)): the plain
## finish with the sun coming through its thin feathers; white ones shade to [param tint].
static func wing(tint := Color(1.0, 0.90, 0.76)) -> String:
	return "wing#" + tint.to_html(false)


## The motif a mesh is stored with: its builder's own, or a wing's for every pair of wings.
static func motif_of(key: String, b: Dictionary) -> String:
	if b.has("motif"):
		return String(b.motif)
	for mark: String in WINGS:
		if key.begins_with(mark):
			return wing()
	return ""


## The material of a piece cut for [param motif] (a class's name; "" plain; wing()).
static func material(motif: String) -> ShaderMaterial:
	if not _materials.has(motif):
		var mat := ShaderMaterial.new()
		mat.shader = SHADER
		if motif != "" and not motif.contains("#") and ResourceLoader.exists(MOTIF % motif):
			mat.set_shader_parameter("motif", load(MOTIF % motif))
		if motif.begins_with("wing#"):
			var w := Color(motif.trim_prefix("wing#"))
			mat.set_shader_parameter("thin", THIN)
			mat.set_shader_parameter("white_shade", Vector3(w.r, w.g, w.b))
		if THREADS.has(motif):
			var t: Color = THREADS[motif]
			mat.set_shader_parameter("thread", Vector3(t.r, t.g, t.b))
		MaterialKeeper.keep(mat)
		_materials[motif] = mat
	return _materials[motif]


## The palette's own metals and stones tagged, whatever a class does with them.
static func palette(p: Dictionary) -> Dictionary:
	var q := p.duplicate()
	for key in ["metal", "edge", "gold"]:
		if q.get(key) is Color:
			q[key] = metal(q[key])
	for key in ["gem", "pearl"]:
		if q.get(key) is Color:
			q[key] = gem(q[key])
	return q
