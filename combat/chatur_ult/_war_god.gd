extends RefCounted
## Who stands on the field as the Lancer's four-armed war god (chatur_indra_vajra.gd) right
## now, and what that changes in how a Hero, a Companion or a Rival fights: the giant's
## spears strike by themselves in place of the normal attack, and its target is good from
## further off. Named by a mark on the caster alone, so the fighters' scripts need no more.
const MARK := &"war_god"
## The giant comes no nearer than this to whom it fights (m, from the foe's edge).
const KEEP := 6.4


static func enter(caster: Node, form: Node) -> void:
	caster.set_meta(MARK, weakref(form))


static func leave(caster: Variant, form: Node) -> void:
	if is_instance_valid(caster) and of(caster) == form:
		(caster as Node).remove_meta(MARK)


## The form [param caster] stands in, or null.
static func of(caster: Variant) -> Node:
	if not is_instance_valid(caster) or not (caster as Node).has_meta(MARK):
		return null
	var ref := (caster as Node).get_meta(MARK) as WeakRef
	return ref.get_ref() as Node if ref != null else null


static func active(caster: Variant) -> bool:
	return of(caster) != null


## How near [param caster] walks to its target: [param own_reach], or the giant's.
static func reach(caster: Variant, own_reach: float) -> float:
	return maxf(own_reach, KEEP) if active(caster) else own_reach
