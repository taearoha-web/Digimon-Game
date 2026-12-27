class_name Villager
extends Node3D
## A background villager walking a loop along the streets or standing at its work (TownFolk),
## or an animal pottering about one spot. Visual only: no collider, not in
## Zone.npcs, so the Talk button and the role NPC count are unchanged. The
## model joins the "anim_lod" group like every other character; the blob shadow
## grounds it, its meshes skip the shadow pass.

const Stroll := preload("res://characters/npc/kit_stroll.gd")
## A chibi's own pace in Walking_A, metres a second: the clip runs as fast as the feet go.
const PACE := 1.5

var waypoints: Array[Vector2] = []
var speed := 1.5
var visual: Node3D
var _index := 0
var _pause := 0.0
var _yaw := 0.0
var _animal := false
var _rng := RandomNumberGenerator.new()
var _home := Vector2.ZERO
var _roam := 0.0


## A person of the town in the clothes of characters/npc/<id>.gd (Npc.dress), walking round
## `loop`. What they carry stays upright on the way (kit_stroll.gd's clip).
func setup_person(id: String, loop: Array, p_speed: float, rng: RandomNumberGenerator) -> void:
	_rng.seed = rng.randi()
	visual = _dressed(id)
	Stroll.add_to((visual as HeroVisual).anim)
	waypoints.assign(loop)
	_index = _rng.randi() % waypoints.size()
	position = Vector3(waypoints[_index].x, 0, waypoints[_index].y)
	_pause = _rng.randf_range(0.5, 3.0)
	speed = p_speed
	_play(false)


## One who stays at `spot`, turned to `yaw`, in the clip its clothes are drawn for.
func setup_standing(id: String, spot: Vector3, yaw: float) -> void:
	visual = _dressed(id)
	position = spot
	visual.rotation.y = yaw


func _dressed(id: String) -> HeroVisual:
	var hero := HeroVisual.new()
	add_child(hero)
	Npc.dress(hero, id)
	hero.add_to_group("anim_lod")
	for mesh in hero.find_children("*", "MeshInstance3D", true, false):
		(mesh as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	MeshKit.blob_shadow(self, 0.8 * hero.scale.x)
	return hero


## An animal (MonsterVisual model) wandering within `roam` metres of `home`.
func setup_animal(model: String, height: float, home: Vector2, roam: float, p_speed: float, rng: RandomNumberGenerator) -> void:
	_rng.seed = rng.randi()
	_animal = true
	var mob := MonsterVisual.new()
	add_child(mob)
	mob.setup(model, height)
	mob.add_to_group("anim_lod")
	visual = mob
	_home = home
	_roam = roam
	speed = p_speed
	position = Vector3(home.x, 0, home.y)
	waypoints = [_next_spot()]
	MeshKit.blob_shadow(self, 0.45)
	_play(false)


func _next_spot() -> Vector2:
	var a := _rng.randf() * TAU
	return _home + Vector2(cos(a), sin(a)) * sqrt(_rng.randf()) * _roam


func _play(walking: bool) -> void:
	if visual is MonsterVisual:
		(visual as MonsterVisual).play("walk" if walking else "idle")
	elif visual is HeroVisual:
		(visual as HeroVisual).play(String(Stroll.CLIP) if walking else "Idle", 0.25, speed / PACE if walking else 1.0)


func _process(delta: float) -> void:
	if waypoints.is_empty():
		return
	if _pause > 0.0:
		_pause -= delta
		if _pause <= 0.0:
			_play(true)
		return
	var goal := waypoints[_index]
	var d := Vector3(goal.x - position.x, 0, goal.y - position.z)
	if d.length() < 0.2:
		if _animal:
			waypoints[0] = _next_spot()
		else:
			_index = (_index + 1) % waypoints.size()
		_pause = _rng.randf_range(1.5, 5.0) if not _animal else _rng.randf_range(1.0, 4.0)
		_play(false)
		return
	var step := d.normalized() * speed * delta
	position += step if step.length() < d.length() else d
	_yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1.0 - exp(-8.0 * delta))
	visual.rotation.y = _yaw
