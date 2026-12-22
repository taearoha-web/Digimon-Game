extends Node3D
## A pair of wings drawn in code (Lv.100 and ★100 of the mage, the summoner and the moon
## goddess): one mesh a wing and one for the clasp, with the regalia's shared materials.
## The wing clips (DragonWingArt._clips) drive beat, fold and air as they do every pair.
## Each class's file draws its right-hand wing: the shoulder at the origin, out along +X,
## in the units of GunslingerWingArt's arm.

const FIT := GunslingerWingArt.FIT
const BACK := GunslingerWingArt.BACK
const PIVOT := GunslingerWingArt.PIVOT
const ARTS := {
	"mage": preload("res://characters/regalia/wings/mage_wings.gd"),
	"summoner": preload("res://characters/regalia/wings/summoner_wings.gd"),
	"lunar": preload("res://characters/regalia/wings/lunar_wings.gd"),
}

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

var star := false
var _wings: Array[Node3D] = []


static func build(cls: String, p_star: bool) -> Node3D:
	var root: Node3D = (load("res://characters/regalia/wings/wing_rig.gd") as GDScript).new()
	root.name = ("Wings_star_" if p_star else "Wings_") + cls
	root.set("star", p_star)
	root.call("_make", cls)
	return root


func _make(cls: String) -> void:
	var fit := Node3D.new()
	fit.name = "Fit"
	fit.scale = Vector3.ONE * FIT
	fit.position = BACK
	add_child(fit)
	var art: GDScript = ARTS[cls]
	for part: String in ["WingL", "WingR", "Harness"]:
		var key := "wing|%s|%s|%s" % [cls, star, "clasp" if part == "Harness" else "wing"]
		if not StarGearArt._cache.has(key):
			var b := StarGearArt._builder()
			if part == "Harness":
				art.clasp(b, star)
			else:
				art.draw(b, star)
			StarGearArt._store(key, b)
		StarGearArt._attach(fit, key)
		var mi := fit.get_child(-1) as MeshInstance3D
		mi.name = part
		if part == "Harness":
			mi.position = Vector3(0, PIVOT.y - 0.02, PIVOT.z + 0.03)
		else:
			mi.set_meta("side", 1.0 if part == "WingL" else -1.0)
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
	var size := 0.6 * lerpf(1.0, 0.56, fold)
	var amp := 18.0 if star else 16.0
	var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold - 8.0 * air), deg_to_rad(24.0 + 30.0 * fold), deg_to_rad(beat * amp - 6.0 - 84.0 * fold)))
	open = open.scaled(Vector3.ONE * size)
	_wings[0].transform = Transform3D(open, PIVOT)
	_wings[1].transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, PIVOT * Vector3(-1, 1, 1))
