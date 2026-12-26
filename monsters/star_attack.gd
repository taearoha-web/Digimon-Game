class_name StarAttack
extends Node
## Owner-bound, dodgeable attacks: warnings lock their positions before impact.
## The region kings' plain blow (their signature moves are BossAttack's); ordinary and
## elite monsters run their own signature move instead (MonsterMove, StarMoves).
var mob: Mob
var victim: WeakRef
var age := 0.0
var contact := 0.70
var end := 1.5
var fired := false
var points: Array[Vector3] = []
var origin := Vector3.ZERO
var forward := Vector3.FORWARD
var radius := 2.0
var behavior := ""
var warned: Node3D
var seed_skill: Dictionary

static func start(actor: Mob) -> void:
	if not actor._alive(actor._victim): return
	if MonsterMove.start(actor, 2.4): return
	var attack := StarAttack.new()
	attack.mob=actor
	attack.victim=weakref(actor._victim)
	actor._winding=true
	actor._attack_timer=2.4 if not actor.is_boss else 1.8
	actor.add_child(attack)

func _ready() -> void:
	origin=mob.global_position*Vector3(1,0,1)
	var target:=victim.get_ref() as Node3D
	forward=((target.global_position-origin)*Vector3(1,0,1)).normalized()
	behavior=String(mob.template.get("behavior","cleave"))
	var motif: String = {"root_ring":"lionfang_cleave","crystal_fault":"crystal_prison","sun_lances":"dawn_salvation","eclipse_crown":"eclipse_sovereign"}.get(behavior,"crown_breaker")
	seed_skill={"id":motif,"star":50,"radius":3.0,"color":mob.template.get("color",Color.ORANGE),"class":&"warrior","shape":"blast"}
	if String(mob.template.attack)=="ranged":
		contact=1.0;radius=2.3
		points.append(target.global_position*Vector3(1,0,1))
	else:
		radius=2.0+mob.body_radius()*0.6
		points.append(origin+forward*1.8)
	warned=Node3D.new()
	warned.name="StarEnemyWarnings"
	mob.get_parent().add_child(warned)
	for spot in points: VfxKit.danger_circle(warned,spot,radius,contact)
	if EntitySync.hosting():
		var circles: Array = []
		for spot in points: circles.append([spot, radius, contact])
		EntitySync.cast(mob, circles)
	if mob.visual is ToonMonsterVisual: (mob.visual as ToonMonsterVisual).lands_in=contact
	mob.visual.action("attack",int(end*1000.0))
	mob._anim_lock=GameClock.msec()+int(end*1000.0)

func _process(delta: float) -> void:
	if not is_instance_valid(mob) or mob.is_dead() or mob._stun>0.0 or mob._returning:
		queue_free();return
	age+=delta
	if not fired and age>=contact:
		fired=true
		var acts:=BossActs.of_mob(mob)
		for spot in points:
			if acts!=null:
				acts.blow(mob,spot)
				continue
			var contact_skill := seed_skill.duplicate()
			contact_skill.id="arcane_prism"
			StarSkillArt.strike(mob.get_parent(),contact_skill,spot,1,origin)
		# Each actor is hit once even if adjacent warning circles overlap.
		for ally in mob._targets():
			for spot in points:
				if ((ally.global_position-spot)*Vector3(1,0,1)).length()<=radius:
					Mob.strike(ally, float(mob.stats.atk)*mob._atk_scale, mob)
					break
	if age>=end: queue_free()

func _exit_tree() -> void:
	if is_instance_valid(warned): warned.queue_free()
	if is_instance_valid(mob): mob._winding=false
