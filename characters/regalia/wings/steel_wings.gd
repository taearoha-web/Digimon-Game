extends Node3D
## The heavy classes' wings drawn in code (Lv.100 and ★100 of the warrior, the defender and
## the lancer): one mesh a wing and one for the clasp, with the regalia's shared materials.
## The wing clips (DragonWingArt._clips) drive beat, fold and air as they do every pair.
## Each class's file draws its right-hand wing: the shoulder at the origin, out along +X,
## in the units of GunslingerWingArt's arm; -Z is the side seen from behind the hero.

const FIT := GunslingerWingArt.FIT
const BACK := GunslingerWingArt.BACK
const PIVOT := GunslingerWingArt.PIVOT
const ARTS := {
	"warrior": preload("res://characters/regalia/wings/warrior_wings.gd"),
	"defender": preload("res://characters/regalia/wings/defender_wings.gd"),
	"lancer": preload("res://characters/regalia/wings/lancer_wings.gd"),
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


static func wears(cls: String) -> bool:
	return ARTS.has(cls)


static func build(cls: String, p_star: bool) -> Node3D:
	var root: Node3D = (load("res://characters/regalia/wings/steel_wings.gd") as GDScript).new()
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
	for part: String in ["WingL", "WingR", "Harness"]:
		var key := "steel_wing|%s|%s|%s" % [cls, star, "clasp" if part == "Harness" else "wing"]
		if not StarGearArt._cache.has(key):
			var b := StarGearArt._builder()
			if part == "Harness":
				ARTS[cls].clasp(b, star)
			else:
				ARTS[cls].draw(b, star)
			StarGearArt._store(key, b)
		StarGearArt._attach(fit, key)
		var mi := fit.get_child(-1) as MeshInstance3D
		mi.name = part
		mi.set_meta("no_outline", true)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	var size := (0.66 if star else 0.58) * lerpf(1.0, 0.54, fold)
	var amp := 18.0 if star else 16.0
	var open := Basis.from_euler(Vector3(deg_to_rad(-6.0 + 6.0 * fold - 8.0 * air), deg_to_rad(24.0 + 30.0 * fold), deg_to_rad(beat * amp - 6.0 - 88.0 * fold)))
	open = open.scaled(Vector3.ONE * size)
	_wings[0].transform = Transform3D(open, PIVOT)
	_wings[1].transform = Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * open, PIVOT * Vector3(-1, 1, 1))
