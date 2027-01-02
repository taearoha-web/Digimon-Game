class_name Pierce
extends RefCounted
## Spear thrusts that run on through the monsters lined up behind the target.
## A skill opts in with  "pierce": {"n": extra victims, "len": reach, "w": half width, "k": damage kept per victim}.


## The extra monsters on the line from [param from] through [param through], nearest first.
static func victims(tree: SceneTree, from: Vector3, through: Vector3, spec: Dictionary, exclude: Node) -> Array[Mob]:
	var out: Array[Mob] = []
	var line := Vector3(through.x - from.x, 0.0, through.z - from.z)
	if line.length() < 0.05:
		return out
	var dir := line.normalized()
	var reach := float(spec.get("len", 6.0))
	var width := float(spec.get("w", 1.3))
	var found: Array = []
	for node in tree.get_nodes_in_group("mobs"):
		var mob := node as Mob
		if mob == null or mob == exclude or mob.is_dead():
			continue
		var rel := Vector3(mob.global_position.x - from.x, 0.0, mob.global_position.z - from.z)
		var along := rel.dot(dir)
		if along <= 0.0 or along > reach:
			continue
		if absf(rel.cross(dir).y) <= width + mob.body_radius():
			found.append([along, mob])
	found.sort_custom(func(a, b): return a[0] < b[0])
	for entry in found:
		if out.size() >= int(spec.get("n", 2)):
			break
		out.append(entry[1])
	return out


## A line arrow whose light breaks round its mark ("line" + "splash": the archer's Moonpiercer)
## as an AI plays it: what [param foe] takes of it beside the mark, the whole on the line, the
## splash within the radius, 0 out of both (the hero's rule: StarSkillSequence._hit).
static func splash_share(skill: Dictionary, from: Vector3, mark: Vector3, foe: Node3D) -> float:
	var body := float(foe.body_radius()) if foe.has_method("body_radius") else 0.5
	var dir := Vector3(mark.x - from.x, 0.0, mark.z - from.z).normalized()
	var rel := Vector3(foe.global_position.x - from.x, 0.0, foe.global_position.z - from.z)
	var along := rel.dot(dir)
	if along >= -body and along <= float(skill.length) and (rel - dir * along).length() <= float(skill.width) + body:
		return 1.0
	var off := Vector3(foe.global_position.x - mark.x, 0.0, foe.global_position.z - mark.z)
	return float(skill.splash) if off.length() <= float(skill.radius) + body else 0.0


## The same line for an AI fighter's thrust (Rival): the extra foes among [param candidates]
## (the hero, fighters, summons) on the line, nearest first, by the same rule as [method victims].
static func line_victims(candidates: Array, from: Vector3, through: Vector3, spec: Dictionary, exclude: Node) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var line := Vector3(through.x - from.x, 0.0, through.z - from.z)
	if line.length() < 0.05:
		return out
	var dir := line.normalized()
	var reach := float(spec.get("len", 6.0))
	var width := float(spec.get("w", 1.3))
	var found: Array = []
	for node in candidates:
		var foe := node as Node3D
		if foe == null or foe == exclude or not is_instance_valid(foe) or (foe.has_method("is_dead") and foe.is_dead()):
			continue
		var rel := Vector3(foe.global_position.x - from.x, 0.0, foe.global_position.z - from.z)
		var along := rel.dot(dir)
		if along <= 0.0 or along > reach:
			continue
		var body := float(foe.body_radius()) if foe.has_method("body_radius") else 0.5
		if absf(rel.cross(dir).y) <= width + body:
			found.append([along, foe])
	found.sort_custom(func(a, b): return a[0] < b[0])
	for entry in found:
		if out.size() >= int(spec.get("n", 2)):
			break
		out.append(entry[1])
	return out
