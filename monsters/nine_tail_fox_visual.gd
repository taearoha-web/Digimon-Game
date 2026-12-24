class_name NineTailFoxVisual
extends MonsterVisual
## The nine-tailed fox's body.


static func make(parent: Node, template: Dictionary) -> NineTailFoxVisual:
	var v := NineTailFoxVisual.new()
	parent.add_child(v)
	v.build(float(template.height))
	return v


func build(target_height: float) -> void:
	setup("remaster/star/Wolf", target_height)


## Where a part is now, in the world: "mouth", "head", "chest", "paw_l", "paw_r",
## "tail0".."tail8" (the tails' tips, its left to its right).
func part_at(_part: String) -> Vector3:
	return global_position + Vector3(0, height * 0.6, 0)


## The body's part of a move (FoxMoves.MOVES): the wind-up over `lead` seconds, held at its
## top until move_release.
func move_windup(_kind: String, _lead: float) -> void:
	pass


## The strike of the move wound up (`secs`: how long its blows go on).
func move_release(_kind: String, _secs := 0.6) -> void:
	pass


func roar() -> void:
	pass


## The last rage: burning eyes, crimson fire along the tails.
func set_enraged(_on: bool) -> void:
	pass


## Coming out of the seal over `secs`, from nothing to its full size.
func emerge(_secs: float) -> void:
	pass
