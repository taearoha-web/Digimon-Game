extends Button
## A small button that is easier to hit than it looks: `reach` canvas units around it count
## as the button (left, top, right, bottom). Its picture and its place stay the same.

var reach := Vector4.ZERO


func _has_point(point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).grow_individual(reach.x, reach.y, reach.z, reach.w).has_point(point)
