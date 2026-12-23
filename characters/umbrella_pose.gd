class_name UmbrellaPose
extends RefCounted
## Opens, closes and spins a held magic umbrella (GearedUmbrella). [param weapon] may be
## the umbrella itself, any node above it (the hand's attachment, the HeroVisual) or its
## meshes. Everything is a Tween on the umbrella: nothing runs while it rests, and nothing
## happens (no error) when there is no umbrella.
##   UmbrellaPose.set_open(weapon, 1.0, 0.15)      snap open (0 furled .. 1 open)
##   UmbrellaPose.spin(weapon, 3.0, 1.2)           three turns of the canopy in 1.2 s
##   UmbrellaPose.spin_loop(weapon, 1.5)           turn for as long as it lasts (0 stops)
##   UmbrellaPose.hide_for(weapon, 1.4)            it left the hand (thrown) for 1.4 s
##   UmbrellaPose.tip_of(weapon) / axis_of(weapon) global place and direction of its tip
##   UmbrellaPose.hold_open(visual, true)          kept open and turning, whatever clips
##                                                 play, until hold_open(visual, false)
## HeroVisual calls cue() with every clip it plays, so attacks and casts need no code.

## How far open it is carried.
const CARRY := 0.0
## How far open it is held through the ten-second beam: her eyes look over its rim.
const BEAM_OPEN := 0.84
const TWEEN := &"umbrella_tween"
const SPIN := &"umbrella_spin"
const HELD := &"umbrella_held_open"
## What a clip does with it: "bolt" snaps shut and blooms for an instant as it shoots;
## "open" bursts open for the clip: [mode, share of the way to the release it opens at,
## turns a second].
const CUES := {
	"Spellcast_Shoot": ["bolt", 0.0, 0.0], "1H_Melee_Attack_Stab": ["bolt", 0.0, 0.0], "1H_Melee_Attack_Chop": ["bolt", 0.0, 0.0],
	"1H_Melee_Attack_Slice_Horizontal": ["open", 0.35, 2.0], "1H_Melee_Attack_Slice_Diagonal": ["open", 0.35, 2.0],
	"Spellcast_Raise": ["open", 0.45, 1.0], "Spellcast_Long": ["open", 0.4, 0.8], "2H_Melee_Attack_Spin": ["open", 0.08, 2.6],
	"Cheer": ["open", 0.3, 1.2], "Blocking": ["open", 0.35, 0.8], "Block_Attack": ["open", 0.3, 0.8],
	"Spellcasting": ["open", 0.3, 0.7],
}


## The umbrella in, over or under [param node]; null when there is none.
static func of(node: Node) -> Node3D:
	if node == null or not is_instance_valid(node):
		return null
	if node is HeroVisual:
		var held: Node3D = (node as HeroVisual).umbrella
		return held if is_instance_valid(held) else null
	var up := node
	while up != null:
		if up.has_meta(&"umbrella"):
			return up as Node3D
		if up is Skeleton3D:
			break
		up = up.get_parent()
	for n in node.find_children("*", "Node3D", true, false):
		if n.has_meta(&"umbrella"):
			return n as Node3D
	return null


static func _canopy(weapon: Node) -> MeshInstance3D:
	var root := of(weapon)
	return root.get_node_or_null("Canopy") as MeshInstance3D if root != null else null


## How far open it is now.
static func openness(weapon: Node) -> float:
	return _now_open(_canopy(weapon))


static func _now_open(c: MeshInstance3D) -> float:
	return c.get_blend_shape_value(0) if c != null and c.get_blend_shape_count() > 0 else 0.0


static func _apply(value: float, c: MeshInstance3D) -> void:
	c.set_blend_shape_value(0, value)


static func _kill(c: MeshInstance3D, key: StringName) -> void:
	if c.has_meta(key):
		var t := c.get_meta(key) as Tween
		if t != null and t.is_valid():
			t.kill()
		c.remove_meta(key)


static func _fresh(c: MeshInstance3D, key: StringName) -> Tween:
	_kill(c, key)
	var t := c.create_tween()
	c.set_meta(key, t)
	return t


static func set_open(weapon: Node, amount: float, seconds := 0.16) -> void:
	var c := _canopy(weapon)
	if c == null or c.get_blend_shape_count() == 0:
		return
	_kill(c, TWEEN)
	if seconds <= 0.0 or not c.is_inside_tree():
		_apply(amount, c)
		return
	_move(_fresh(c, TWEEN), c, _now_open(c), amount, seconds)


static func _move(t: Tween, c: MeshInstance3D, from: float, to: float, seconds: float) -> void:
	var step := t.tween_method(_apply.bind(c), from, to, seconds)
	# It bursts open past its span and settles; it shuts like a trap.
	if to > from:
		step.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		step.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


static func spin(weapon: Node, turns: float, seconds: float) -> void:
	var c := _canopy(weapon)
	if c == null or not c.is_inside_tree() or seconds <= 0.0:
		return
	c.rotation.y = fposmod(c.rotation.y, TAU)
	_fresh(c, SPIN).tween_property(c, "rotation:y", c.rotation.y + TAU * turns, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


static func spin_loop(weapon: Node, turns_per_second: float) -> void:
	var c := _canopy(weapon)
	if c == null or not c.is_inside_tree():
		return
	c.rotation.y = fposmod(c.rotation.y, TAU)
	_kill(c, SPIN)
	if is_zero_approx(turns_per_second):
		return
	_fresh(c, SPIN).set_loops().tween_property(c, "rotation:y", TAU * signf(turns_per_second), 1.0 / absf(turns_per_second)).as_relative()


static func hide_for(weapon: Node, seconds: float) -> void:
	var root := of(weapon)
	if root == null or not root.is_inside_tree():
		return
	root.visible = false
	var t := root.create_tween()
	t.tween_interval(seconds)
	t.tween_callback(root.show)


## The tip in global space, from the hand bone's pose of this very moment (an attachment
## follows its bone a frame late).
static func tip_of(weapon: Node) -> Vector3:
	var root := of(weapon)
	if root == null:
		return (weapon as Node3D).global_position if weapon is Node3D else Vector3.ZERO
	return _now(root) * (root.get_meta(&"tip", Vector3(0, GearedUmbrella.TIP_Y, 0)) as Vector3)


## The way the tip points, in global space.
static func axis_of(weapon: Node) -> Vector3:
	var root := of(weapon)
	return _now(root).basis.y.normalized() if root != null else Vector3.FORWARD


static func _now(root: Node3D) -> Transform3D:
	var here := Transform3D.IDENTITY
	var n: Node = root
	while n is Node3D and not n is BoneAttachment3D:
		here = (n as Node3D).transform * here
		n = n.get_parent()
	if not n is BoneAttachment3D or not n.get_parent() is Skeleton3D:
		return root.global_transform if root.is_inside_tree() else root.transform
	var skeleton := n.get_parent() as Skeleton3D
	var bone := skeleton.find_bone((n as BoneAttachment3D).bone_name)
	var seat := Transform3D.IDENTITY
	var saddle := skeleton.get_node_or_null("SaddlePose") as SaddlePose
	if saddle != null:
		seat = saddle.seat_offset(skeleton)
	return skeleton.global_transform * seat * skeleton.get_bone_global_pose(bone) * here


## Held open and turning (the ten-second beam) until switched off; cues wait meanwhile.
static func hold_open(visual: Node, on: bool, turns_per_second := 0.7) -> void:
	if visual == null or not is_instance_valid(visual):
		return
	if on:
		visual.set_meta(HELD, turns_per_second)
		set_open(visual, BEAM_OPEN, 0.18)
		spin_loop(visual, turns_per_second)
	elif visual.has_meta(HELD):
		visual.remove_meta(HELD)
		rest(visual)


## Back to how it is carried.
static func rest(visual: Node, seconds := 0.24) -> void:
	if visual == null or visual.has_meta(HELD):
		return
	var c := _canopy(visual)
	if c == null:
		return
	_kill(c, SPIN)
	_kill(c, TWEEN)
	if not is_equal_approx(_now_open(c), CARRY):
		set_open(c, CARRY, seconds)


## A fresh umbrella in the hand (HeroVisual._hold): carried, or still held open.
static func taken(visual: Node) -> void:
	var held := visual.has_meta(HELD)
	set_open(visual, BEAM_OPEN if held else CARRY, 0.0)
	if held:
		spin_loop(visual, float(visual.get_meta(HELD)))


## The umbrella's part in a clip: [param release] when the move lands, [param total] the
## clip's length (0: until rest()), in seconds.
static func cue(visual: HeroVisual, clip: String, release: float, total: float) -> void:
	if visual.has_meta(HELD):
		return
	var c := _canopy(visual)
	if c == null or not c.is_inside_tree():
		return
	if not CUES.has(clip):
		rest(visual)
		return
	var plan: Array = CUES[clip]
	_kill(c, SPIN)
	var t := _fresh(c, TWEEN)
	if String(plan[0]) == "bolt":
		var shut := minf(0.07, release * 0.5)
		_move(t, c, _now_open(c), 0.0, shut)
		t.tween_interval(maxf(0.01, release - shut))
		_move(t, c, 0.0, 0.6, 0.07)
		_move(t, c, 0.6, CARRY, clampf(total - release - 0.07, 0.1, 0.26))
		return
	var wait := maxf(0.01, release * float(plan[1]))
	var burst := clampf(release - wait, 0.08, 0.2)
	t.tween_interval(wait)
	_move(t, c, _now_open(c), 1.0, burst)
	var rate := float(plan[2])
	if total <= 0.0:
		spin_loop(visual, rate)
		return
	spin(visual, maxf(1.0, roundf(rate * total)), total)
	t.tween_interval(maxf(0.01, total - wait - burst - 0.2))
	_move(t, c, 1.0, CARRY, 0.2)
