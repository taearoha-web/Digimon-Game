extends RefCounted
## A fighter's body on loan for a flight (chatur_lord_yama, RavenForm's last crossing): the
## fighter itself stays where it is and does nothing else; only its HeroVisual is flown. give()
## puts everything back as it was, whatever happened on the way, and may be called twice.
const HID := &"raven_hid"

var on := false
var lord: HeroVisual
var home := Transform3D.IDENTITY
var _who: WeakRef
var _hid: Array[Node3D] = []
var _held := 0


func take(who: Node3D, visual: HeroVisual) -> void:
	if on or not is_instance_valid(visual) or not is_instance_valid(who):
		return
	on = true
	lord = visual
	_who = weakref(who)
	home = Transform3D(visual.transform.basis, Vector3(visual.position.x, 0.0, visual.position.z))
	who.set_meta("star_airborne", true)
	# The plate, the bar and the rings on the ground belong to the spot, not to the sky.
	for key in ["_label", "_tag", "_bar", "_name_plate"]:
		if key in who:
			_hide(who.get(key) as Node3D)
	for label in ["Circle", "Orbs"]:
		for node in visual.find_children(label, "", true, false):
			_hide(node as Node3D)


func _hide(node: Node3D) -> void:
	if is_instance_valid(node) and node.visible:
		node.visible = false
		_hid.append(node)


## Where its body belongs, in the world.
func spot() -> Transform3D:
	var who := _who.get_ref() as Node3D if _who else null
	return who.global_transform * home if is_instance_valid(who) else Transform3D.IDENTITY


## Flies the body: [param basis] without its size.
func put(basis: Basis, at: Vector3) -> void:
	if on and is_instance_valid(lord):
		lord.global_transform = Transform3D(basis.orthonormalized() * Basis.from_scale(home.basis.get_scale()), at)


func give() -> void:
	if not on:
		return
	on = false
	if is_instance_valid(lord):
		lord.set_seated(false)
		lord.transform = home
		lord.release()
	var who := _who.get_ref() as Node3D if _who else null
	if is_instance_valid(who):
		who.remove_meta("star_airborne")
	for node in _hid:
		if is_instance_valid(node):
			node.visible = true
	_hid.clear()


## The fighter waits a moment longer (called every frame it is held) ...
func hold(who: Node3D) -> void:
	if who is Rival:
		_held = GameClock.msec() + 120
	else:
		_held = Time.get_ticks_msec() + 120
	if who is Hero or who is Companion or who is Rival:
		who.set("_cast_until", maxi(int(who.get("_cast_until")), _held))
	if who is Companion or who is Rival:
		who.set("_attack_timer", maxf(float(who.get("_attack_timer")), 0.12))


## ... and is free again (unless a cast of its own holds it longer).
func free_hold(who: Variant) -> void:
	if who == null or not is_instance_valid(who) or _held == 0:
		return
	if (who is Hero or who is Companion or who is Rival) and int(who.get("_cast_until")) <= _held:
		who.set("_cast_until", mini(int(who.get("_cast_until")), GameClock.msec() if who is Rival else Time.get_ticks_msec()))
	_held = 0


## Its own wings or cape put away ([param off]) or worn again: under the raven's they would
## only hide it. What was hidden here, and only that, is shown again.
static func bare(visual: Variant, off: bool) -> void:
	if visual == null or not is_instance_valid(visual):
		return
	for node in visual.find_children("Wings_*", "", true, false):
		var worn := node as Node3D
		if worn == null:
			continue
		if off and worn.visible:
			worn.visible = false
			worn.set_meta(HID, true)
		elif not off and worn.has_meta(HID):
			worn.visible = true
			worn.remove_meta(HID)


## The follow camera drawn back by [param back] metres in all; [param was]: what it moved so
## far. Returns what it has moved now (its zoom is clamped: only that is ever given back).
static func zoom(cam: Variant, back: float, was: float) -> float:
	if cam == null or not is_instance_valid(cam):
		return 0.0
	var before := float(cam._target_distance)
	cam.zoom(-(back - was))
	return was + float(cam._target_distance) - before
