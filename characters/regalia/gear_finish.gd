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
const THREADS := {"seafoam": Color("f6fbff"), "shadow": Color("ff4fd8")}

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


## The material of a piece cut for [param motif] (a class's name; "" plain).
static func material(motif: String) -> ShaderMaterial:
	if not _materials.has(motif):
		var mat := ShaderMaterial.new()
		mat.shader = SHADER
		if motif != "" and ResourceLoader.exists(MOTIF % motif):
			mat.set_shader_parameter("motif", load(MOTIF % motif))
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
