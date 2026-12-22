extends Node3D
## A class's own Dragon God pair (★300), drawn by <class>_dragon.gd beside this file: one
## mesh a wing (two surfaces: solid and glow) and one for the clasp, in the regalia's
## shared materials. DragonWingArt's clips drive beat, fold and air as for every pair.
## The class file's functions, all static:
##   draw(b)     its right-hand wing: the shoulder at the origin, out along +X, up +Y, the
##               back of the hero towards -Z, in metres on the hero (b: StarGearArt._builder)
##   clasp(b)    (optional) what joins the pair on the back, at the shoulder blades
## and constants, each optional: SIZE (0.84), TILT (degrees the pair is raised, 0), BEAT (16)

const DIR := "res://characters/regalia/wings/dragon/%s_dragon.gd"

@export var beat := 0.0:
	set(value):
		beat = value
		_place()
@export var fold := 0.0:
	set(value):
		fold = value
		_place()
@export var air := 0.0:
	set(value):
		air = value
		_place()

var size := 0.84
var tilt := 0.0
var swing := 16.0
var _wings: Array[Node3D] = []


static func has(cls: String) -> bool:
	return ResourceLoader.exists(DIR % cls)


static func build(cls: String) -> Node3D:
	var root: Node3D = (load("res://characters/regalia/wings/dragon/dragon_rig.gd") as GDScript).new()
	root.name = "Wings_dragon_" + cls
	root.call("_make", cls)
	return root


func _make(cls: String) -> void:
	var art: GDScript = load(DIR % cls)
	var own := art.get_script_constant_map()
	size = float(own.get("SIZE", size))
	tilt = float(own.get("TILT", tilt))
	swing = float(own.get("BEAT", swing))
	var fit := Node3D.new()
	fit.name = "Fit"
	fit.scale = Vector3.ONE * DragonWingArt.FIT
	fit.position = DragonWingArt.BACK
	add_child(fit)
	var parts := ["WingR", "WingL"]
	for m in art.get_script_method_list():
		if String(m.name) == "clasp":
			parts.append("Clasp")
			break
	for part: String in parts:
		var key := "dragonpair|%s|%s" % [cls, "clasp" if part == "Clasp" else "wing"]
		if not StarGearArt._cache.has(key):
			var b := StarGearArt._builder()
			art.call("clasp" if part == "Clasp" else "draw", b)
			StarGearArt._store(key, b)
		StarGearArt._attach(fit, key)
		var mi := fit.get_child(-1) as MeshInstance3D
		mi.name = part
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("no_outline", true)
		if part == "Clasp":
			mi.position = Vector3(0, DragonWingArt.PIVOT.y, DragonWingArt.PIVOT.z)
		else:
			_wings.append(mi)
	_place()
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	add_child(player)
	player.add_animation_library("", DragonWingArt._clips())
	player.play("Idle")


func _place() -> void:
	if _wings.size() < 2:
		return
	var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold - 6.0 * air), deg_to_rad(24.0 + 30.0 * fold), deg_to_rad(beat * swing + tilt * (1.0 - fold) - 6.0 - 92.0 * fold)))
	open = open.scaled(Vector3.ONE * size * lerpf(1.0, 0.5, fold))
	_wings[0].transform = Transform3D(open, DragonWingArt.PIVOT)
	_wings[1].transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, DragonWingArt.PIVOT * Vector3(-1, 1, 1))
