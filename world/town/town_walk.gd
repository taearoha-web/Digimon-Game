class_name TownWalk
extends RefCounted
## One walker's way through the town: the corners still ahead on TownPlan.route to its goal.
## The way is looked up when the walker sets out or its goal has moved on, and again now and
## then (it may have been pushed off it), never at every step; one walker a frame at most, so
## a town full of them costs a phone nothing. Used by the hero's auto-walk, the world
## players, the party and the arrows that point the way.

## The goal moved this far (metres): the way is looked up again, LOOK seconds after the last
## time at the soonest.
const MOVED := 1.5
const LOOK := 0.4
## Looked up again after this many seconds in any case.
const AGAIN := 4.0
## A corner nearer than this is passed.
const PASSED := 1.2
## The physics frame somebody last looked a way up in.
static var _busy_frame := -1

var _goal := Vector3.INF
var _points: Array[Vector3] = []
var _looked := 0


## The point to walk straight to now on the way from `from` to `goal` (`goal` itself on the
## last stretch).
func next(from: Vector3, goal: Vector3) -> Vector3:
	var now := Time.get_ticks_msec()
	var since := (now - _looked) * 0.001
	var moved := not _goal.is_finite() or _goal.distance_to(goal) > MOVED
	if _points.is_empty() or (moved and since > LOOK) or since > AGAIN:
		var frame := Engine.get_physics_frames()
		if frame != _busy_frame:
			_busy_frame = frame
			_points = TownPlan.route(from, goal)
			_goal = goal
			_looked = now
		elif _points.is_empty():
			return from
	_points[-1] = goal
	while _points.size() > 1 and Vector2(_points[0].x - from.x, _points[0].z - from.z).length() < PASSED:
		_points.pop_front()
	return _points[0]


## Metres still to walk from `from`.
func left(from: Vector3) -> float:
	var total := 0.0
	var here := from
	for p in _points:
		total += Vector2(p.x - here.x, p.z - here.z).length()
		here = p
	return total


## The corners still ahead, the goal last (the town map draws them).
func points() -> Array[Vector3]:
	return _points


func clear() -> void:
	_goal = Vector3.INF
	_points = []
