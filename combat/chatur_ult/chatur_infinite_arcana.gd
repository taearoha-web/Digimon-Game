extends "res://combat/chatur_ult/_chatur_ult.gd"
## เหมันต์ปะทะอัคคี (the Mage's Chatur skill): crystals spring under the foes, one mountain of
## ice closes over them and holds them (Mob.ice_hold), then a burning star falls on it and it
## flies apart. The scene is _ice_fire.gd; here are its blows, the hold, sound and light.

const IceFire := preload("res://combat/chatur_ult/_ice_fire.gd")
const IceHold := preload("res://combat/ice_hold.gd")
## The blow with which the mountain closes, and the star's (ChaturSkillData.BEATS).
const SHUTS := 2
const STRIKES := 3
## The picture darkens as the fire runs into the ice and this long past the blow.
const HUSH := 0.03
## What the light over the field turns to (it multiplies the picture: top, bottom).
const COLD := [Color("b4cdf4"), Color("dce8ff")]
const RED := [Color("ffb08c"), Color("d8cdf0")]
const DARK := [Color("a0809a"), Color("8f8fc4")]
const BACK := [Color("ffd2a8"), Color("fff0e0")]

var scene: Node3D
var _held: Array[WeakRef] = []
var _closed := false
var _roared := false


static func warm(slicer: SceneTree = null) -> void:
	await IceFire.warm(slicer)
	await IceHold.warm(slicer)


func linger() -> float:
	return IceFire.GONE - ChaturSkillData.ends_at(cls)


func stage_open() -> void:
	if not is_instance_valid(_field):
		return
	scene = IceFire.raise(_field as Node3D, mid, cam_dir, _spots(), not IceFire.lean() and (own or by_hero), self)
	if own:
		_light_field()


## Where the struck foes stand now: [feet, height, radius].
func _spots() -> Array:
	return live_foes().map(func(foe): return [foot(foe), height(foe) * 1.7, Kit.body(foe)])


func stage_beat(index: int, _live: Array[Node3D]) -> void:
	if index < SHUTS and is_instance_valid(scene):
		scene.call("spring", index, _spots())
	match index:
		0: Kit.sound(own, mid, &"ice", -7.0)
		1: Kit.sound(own, mid, &"ice", -4.0)
		SHUTS:
			Kit.sound(own, mid, &"ice", 0.0)
			Kit.sound(own, mid, &"shield_quake", -5.0)
			_shake(0.45, 0.35)
		STRIKES:
			Kit.sound(own, mid, &"drum_boom", 1.0)
			Kit.sound(own, mid, &"fire", -1.0)
			Kit.sound(own, mid, &"crit", -4.0)
			_shake(1.0, 0.6)
		4: Kit.sound(own, mid, &"mech_steam", -6.0)


func _process(delta: float) -> void:
	super._process(delta)
	if gone:
		return
	if not _closed and clock >= IceFire.SHUT - IceFire.CLOSING:
		_closed = true
		if is_instance_valid(scene):
			scene.call("close_over", _spots())
	if cosmetic and is_instance_valid(scene) and clock >= IceFire.SHUT and clock < IceFire.HIT:
		_hide_blocks()
	if shown and not _roared and clock >= IceFire.FALL:
		_roared = true
		Kit.sound(own, mid, &"fire", -5.0)
		Kit.sound(own, mid, &"wind", -4.0)


## Another player's: the ice that holds a shared monster here comes from the map's host; its
## block waits under the mountain as it does for the mage.
func _hide_blocks() -> void:
	for foe in live_foes():
		var hold := IceHold.on(foe) if foe is Mob else null
		if hold and not _held.any(func(r: WeakRef) -> bool: return r.get_ref() == foe) and bool(scene.call("holds", foe.global_position)):
			hold.call("cover", IceFire.HIT - clock)
			_held.append(weakref(foe))


## The closing ice holds whom it strikes; the later blows never renew it.
func _blow(foe: Node3D, share: float, fx: Dictionary) -> void:
	super._blow(foe, share, fx)
	if cosmetic or waves_done != SHUTS or finished or not Kit.valid(caster, by_hero, foe) or not foe.has_method("ice_hold"):
		return
	# Its own block shows when the mountain round it is gone; the hero always sees its own.
	var under := is_instance_valid(scene) and not (foe is Hero) and bool(scene.call("holds", foe.global_position))
	foe.call("ice_hold", ChaturSkillData.ICE, IceFire.HIT - IceFire.SHUT if under else 0.0)
	_held.append(weakref(foe))


func _end() -> void:
	if not gone and clock < IceFire.HIT:
		for ref in _held:
			var foe := ref.get_ref() as Node3D
			var hold := IceHold.on(foe) if foe else null
			if hold:
				hold.call("uncover")
	super._end()


func _shake(power: float, seconds: float) -> void:
	if not own:
		return
	var cam := SkillFeel._camera(caster)
	if cam:
		cam.feel_shake(Vector3(0.1, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET * power, seconds, 0.12)


## The own cast's light: cold while the ice grows, red from above as the star comes, a dark
## breath at the blow, warm for a moment after. It only shades, it never whitens.
func _light_field() -> void:
	var layer := CanvasLayer.new()
	layer.name = "ChaturTint"
	layer.layer = 5
	var sheet := Polygon2D.new()
	sheet.name = "Tint"
	var size := get_viewport().get_visible_rect().size
	sheet.polygon = PackedVector2Array([Vector2(-size.x, 0), Vector2(size.x * 2.0, 0), Vector2(size.x * 2.0, size.y), Vector2(size.x * 2.0, size.y * 2.0), Vector2(-size.x, size.y * 2.0), Vector2(-size.x, size.y)])
	var mul := CanvasItemMaterial.new()
	mul.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	sheet.material = mul
	layer.add_child(sheet)
	_field.add_child(layer)
	_tint = weakref(layer)
	var white := [Color.WHITE, Color.WHITE]
	var tw := layer.create_tween()
	_shade(tw, sheet, white, COLD, 0.6)
	tw.tween_interval(IceFire.FALL - 0.6)
	_shade(tw, sheet, COLD, RED, IceFire.HIT - IceFire.FALL - 0.16)
	_shade(tw, sheet, RED, DARK, 0.05)
	tw.tween_interval(HUSH + 0.11)
	_shade(tw, sheet, DARK, BACK, 0.12)
	_shade(tw, sheet, BACK, white, 1.3)
	tw.tween_callback(layer.queue_free)
	_dye(sheet, white, white, 0.0)


static func _shade(tw: Tween, sheet: Polygon2D, from: Array, to: Array, seconds: float) -> void:
	tw.tween_method(func(k: float): _dye(sheet, from, to, k), 0.0, 1.0, seconds)


static func _dye(sheet: Polygon2D, from: Array, to: Array, k: float) -> void:
	var top := (from[0] as Color).lerp(to[0], k)
	var low := (from[1] as Color).lerp(to[1], k)
	sheet.vertex_colors = PackedColorArray([top, top, low, low, low, low])
