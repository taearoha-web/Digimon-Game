extends Node3D
## The tutorial's gold arrow on the ground (Tutorial): it lies before a new hero's feet and
## points to the villager, or the camp, the step in progress sends it to; close to it, it
## goes away. A flat unshaded arrow with a dark rim, no shadow, freed with its zone; longer
## than it is wide, so it still points when the camera sees it from low behind the hero.

## How far before the hero it lies, and how near the goal it is no longer needed (metres).
const AHEAD := 2.0
const ARRIVED := 4.0
const GOLD := Color("ffc93c")
const RIM := Color("4a2c08")


func _ready() -> void:
	name = "GuideArrow"
	# [colour, height, head (width, from, to), shaft (width, from, to)], metres along +Z.
	for part in [[RIM, 0.05, Vector3(1.26, 0.0, 1.06), Vector3(0.54, -0.8, 0.2)], [GOLD, 0.075, Vector3(0.94, 0.08, 0.88), Vector3(0.36, -0.71, 0.2)]]:
		var head := PrismMesh.new()
		head.size = Vector3(part[2].x, part[2].z - part[2].y, 0.03)
		var shaft := BoxMesh.new()
		shaft.size = Vector3(part[3].x, part[3].z - part[3].y, 0.03)
		for piece in [[head, part[2]], [shaft, part[3]]]:
			var mi := MeshInstance3D.new()
			mi.mesh = piece[0]
			mi.material_override = MeshKit.toon(part[0], {"unshaded": true})
			mi.rotation_degrees = Vector3(90, 0, 0)
			mi.position = Vector3(0, part[1], (piece[1].y + piece[1].z) * 0.5)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
	visible = false


## Lies before [param from], pointing to [param goal]; on the way through a gate
## ([param passing]) it stays however near that is.
func point(from: Vector3, goal: Vector3, passing := false) -> void:
	var line := goal - from
	line.y = 0.0
	visible = line.length() > (0.3 if passing else ARRIVED)
	if visible:
		line = line.normalized()
		var beat := sin(Time.get_ticks_msec() * 0.006) * 0.12
		global_position = from + line * (AHEAD + beat)
		rotation.y = atan2(line.x, line.z)


## The next point to walk straight to on the shortest way from [param from] to [param to]
## through the town (TownPlan.way).
static func way(from: Vector3, to: Vector3) -> Vector3:
	return TownPlan.way(from, to)
