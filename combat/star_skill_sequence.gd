class_name StarSkillSequence
extends Node
## One owner-bound clock per cast. Leaving/dying cancels every pending contact.
var owner_ref: WeakRef
var victim_ref: WeakRef
var skill: Dictionary
var center := Vector3.ZERO
var origin := Vector3.ZERO
var forward := Vector3.FORWARD
var clock := 0.0
var events: Array[Dictionary] = []
var cursor := 0
var end := 0.0
var aerial := false
var old_wing_mode := 0
var hit_targets: Array[WeakRef] = []
## A finisher's dash (AscendSkillData.FINISHERS): where it aims (planned at the cast, so
## the art can draw the run), and while it runs, the clock it started at.
var dash_to := Vector3.INF
var dash_from := Vector3.ZERO
var dash_started := -1.0

var channel := false
var _lock := 0
var _posed := false
var _consecrated := false
## Share of the total multiplier per god-tier wave; the finale takes the remainder.
const GOD_WAVE_SHARE := 0.13

static func launch(hero: Hero, data: Dictionary, target: Mob, aim: Vector3) -> float:
	var seq := StarSkillSequence.new()
	seq.owner_ref=weakref(hero)
	seq.victim_ref=weakref(target) if is_instance_valid(target) else null
	seq.skill=data
	seq.center=Vector3(aim.x,0,aim.z)
	seq.origin=hero.global_position
	seq.forward=Vector3(sin(hero._facing),0,cos(hero._facing))
	seq.aerial = String(data.id) in ["celestial_swordfall", "heavens_bulwark", "eclipse_requiem", "imperial_cataclysm", "cosmic_encore", "sky_gun_waltz", "sea_of_stars", "sky_turret", "sky_of_umbrellas"]
	seq._plan()
	hero.add_child(seq)
	if seq.channel: return minf(seq.end, float(data.hit_delay) + 0.3)
	return seq.end


func _plan() -> void:
	var release := float(skill.hit_delay)
	var id := String(skill.id)
	var beats: Array = [0.0]
	# God-tier (300 stars): four waves 0.32 s apart, a held breath, then the finale; a
	# finisher ultimate (AscendSkillData.FINISHERS) lands as one blow, dashing in first.
	if StarSkillData.is_god(skill): beats=AscendSkillData.god_beats(skill)
	if float(skill.get("dash",0.0))>0.0:
		events.append({"at":maxf(0.0,release-AscendSkillData.DASH_LEAD-AscendSkillData.DASH_TIME),"dash":true})
	# A ★500 ultimate with mechanics of its own (AscendUlt): one event at the release hands
	# the cast to its script, which owns its blows and art from then on.
	if AscendUlt.handles(skill):
		events.append({"at":release,"ult":true})
		end=release+AscendUlt.lead(skill)
		return
	match id:
		"lionfang_cleave": beats=[0.0,0.26]
		"titan_shieldbreak": beats=[0.0,0.42]
		"judgment_rebound": beats=[0.0,0.30,0.60]
		"heavens_bulwark": beats=[0.0,0.36,0.72,1.2]
		"umbral_lacerate": beats=[0.0,0.26]
		"shadow_execution": beats=[0.0,0.12,0.24,0.36,0.48,0.86]
		"eclipse_requiem": beats=[0.0,0.32,0.64,0.96,1.36]
		"chaos_inferno": beats=[0.0,0.3]
		"raven_sovereign": beats=[0.0,0.14,0.28,0.42,0.56,0.94]
		"imperial_cataclysm": beats=[0.0,0.32,0.64,0.96,1.36]
		"starlight_overture": beats=[0.0,0.30,0.60]
		"heartbreak_sonata": beats=[0.0,0.14,0.28,0.42,0.56,0.94]
		"cosmic_encore": beats=[0.0,0.32,0.64,0.96,1.36]
		"naga_coil_fist": beats=[0.0,0.28]
		"rune_meteor_salvo": beats=[0.0,0.30,0.60]
		"hexa_execution": beats=[0.0,0.14,0.28,0.42,0.56,0.94]
		"sky_gun_waltz": beats=[0.0,0.32,0.64,0.96,1.36]
		"thousand_crescents": beats = [0.0, 0.3, 0.6]
		"triple_moon_beam": beats = [0.0, 0.14, 0.28, 0.42, 0.56, 0.94]
		"sea_of_stars": beats = [0.0, 0.32, 0.64, 0.96, 1.36]
		"bomb_barrage": beats = [0.0, 0.3, 0.6]
		"piston_crusher": beats = [0.0, 0.14, 0.28, 0.42, 0.56, 0.94]
		"sky_turret": beats = [0.0, 0.32, 0.64, 0.96, 1.36]
		"petal_blizzard": beats = [0.0, 0.3, 0.6]
		"thousand_petal_lance": beats = [0.0, 0.14, 0.28, 0.42, 0.56, 0.94]
		"sky_of_umbrellas": beats = [0.0, 0.32, 0.64, 0.96, 1.36]
		"solar_knee_barrage": beats=[0.0,0.12,0.24,0.36,0.48,0.86]
		# A companion (หนุมาน, HanumanAvatar) is called at the release and deals its own blows.
		"heaven_ring_cataclysm":
			events.append({"at":release,"companion":true})
			end=release+0.5
			return
		"crown_breaker": beats=[0.0,0.46]
		"hunters_verdict": beats=[0.0,0.26,0.68]
		"heartseeker": beats=[0.0,0.17,0.34,0.51,0.68,1.12]
		"spiral_impaler","leviathan_surge","astral_convergence": beats=[0.0,0.36,0.72]
		"arcane_prism": beats=[0.0,0.22,0.44,0.66]
		"crystal_prison": beats=[0.0,0.85]
		"celestial_hunt","worldsplitter","genesis_nova": beats=[0.0,0.40,0.80,1.3]
		"dawn_salvation": beats=[0.0,0.65,1.3]
		"sacred_sanctuary": beats = SacredSanctuary.BEATS
		"three_realms_fist":
			# ทศกัณฐ์'s form (ThotsakanForm): one event on the release turns the hero; the
			# form owns its punches and its finisher from then on.
			events.append({"at":release,"form":true})
			end=release+0.35
			return
		"celestial_swordfall":
			for i in 10:
				events.append({"at":release+i*0.24,"index":i,"drop":true})
				events.append({"at":release+i*0.24+0.42,"index":i,"count":10})
			end=release+9*0.24+0.42+0.8
			return
	var carriers := id in ["judgment_rebound","moonpiercer","hunters_verdict","arcane_prism","sanctified_chain","spiral_impaler","leviathan_surge","celestial_hunt","starlight_overture","heartbreak_sonata","hexa_execution"]
	var flight := 0.28 if carriers else 0.0
	for i in beats.size():
		var at := release+float(beats[i])
		if i > 0 and id in ["heartseeker", "hunters_verdict", "crown_breaker", "spiral_impaler", "shadow_execution", "raven_sovereign", "heartbreak_sonata", "hexa_execution", "piston_crusher"]:
			var windup := 0.13 if id in ["heartseeker","shadow_execution"] and i<5 else 0.24
			events.append({"at":at-windup,"motion":true,"windup":windup})
		if carriers: events.append({"at":at,"launch":true,"index":i,"flight":flight})
		events.append({"at":at+flight,"index":i,"count":beats.size()})
	end=release+float(beats.back())+flight+0.6
	if id == SacredSanctuary.ID:
		channel = true
		events.append({"at": release + SacredSanctuary.POSE_AT, "pose": true})
		events.append({"at": release + SacredSanctuary.HOLD - SacredSanctuary.FINALE_LEAD, "finale": true})
		end = release + SacredSanctuary.HOLD


func _ready() -> void:
	var h := owner_ref.get_ref() as Hero
	if not is_instance_valid(h): queue_free(); return
	name="StarCast_"+String(skill.id)
	if channel: SacredSanctuary.pin(h,self)
	if String(skill.shape) in ["burst","self","summon"]: center=origin
	if float(skill.get("dash",0.0))>0.0 and not h.is_riding(): dash_to=_dash_goal(h)
	# From the saddle the rider stays seated on the mount: no rise into the sky.
	if h.is_riding(): aerial=false
	h.visual.skill_action(skill,float(skill.hit_delay))
	StarSkillArt.telegraph(h,skill,center,float(skill.hit_delay))
	SkillLayers.anticipate(h.field,skill,h.global_position,float(skill.hit_delay),center,h.visual)
	if aerial:
		h.set_meta("star_airborne",true)
		old_wing_mode=h.visual.wing_mode
		h.visual.set_wing_mode(HeroVisual.WING_FLY)
	# Stable sort makes carrier precede contact if low FPS advances over both.
	events.sort_custom(func(a,b):return float(a.at)<float(b.at))

func _process(delta: float) -> void:
	var h := owner_ref.get_ref() as Hero
	if not is_instance_valid(h) or h._dead or not is_instance_valid(h.field) or h.field.is_queued_for_deletion():
		queue_free(); return
	clock+=delta
	if channel:
		if _consecrated and not BuffBook.contains(h._buffs, String(skill.id), false):
			queue_free(); return
		_lock = maxi(_lock, Time.get_ticks_msec() + int(maxf(0.0, end - clock) * 1000.0))
		h._cast_until = maxi(h._cast_until, _lock)
		if _posed: SacredSanctuary.keep_pose(h.visual)
	if aerial:
		var rise := smoothstep(0.0,1.15,clock)
		var fall := smoothstep(end-0.75,end,clock)
		h.visual.position.y=5.0*rise*(1.0-fall)
		h.visual.set_wing_moving(false)
	# The hero's star cast keeps the hero's own effect room (VfxBudget) on every beat.
	VfxBudget.hero_begin()
	while cursor<events.size() and float(events[cursor].at)<=clock:
		var event:Dictionary=events[cursor]
		cursor+=1
		if bool(event.get("motion",false)):
			h.visual.skill_action(skill,float(event.windup))
		elif bool(event.get("dash",false)):
			if dash_to!=Vector3.INF and not h.is_riding():
				dash_from=h.global_position
				dash_started=clock
		elif bool(event.get("pose", false)):
			_posed = true
			SacredSanctuary.keep_pose(h.visual)
		elif bool(event.get("finale", false)):
			SacredSanctuary.show(h.field, self, skill, center, SacredSanctuary.FINALE, origin)
			AudioManager.play_sfx(SkillSound.star_beat(0), -6.0)
		elif bool(event.get("form",false)):
			ThotsakanForm.begin(h,skill)
		elif bool(event.get("ult",false)):
			AscendUlt.hero_cast(h,skill,center,victim_ref.get_ref() as Mob if victim_ref!=null else null)
		elif bool(event.get("launch",false)):
			_launch(h,int(event.index),float(event.flight))
		elif bool(event.get("companion",false)):
			HanumanAvatar.summon(h,skill)
			StarSkillArt.strike(h.field,skill,center,0,origin)
		elif bool(event.get("drop",false)):
			if int(event.index)==0: StarSkillArt.sword_canopy(h.field,center,float(skill.radius),3.4)
			var spot := _sword_spot(h,int(event.index))
			# Reuse the exact landing point selected at launch, even if victim moves.
			set_meta("landing_%d" % int(event.index),spot)
			StarSkillArt.sword_drop(h,h.field,spot,int(event.index),0.42)
		else: _hit(h,int(event.index),int(event.count))
	VfxBudget.hero_end()
	if dash_started>=0.0: _dash_step(h)
	if clock>=end: queue_free()

## Where a finisher's dash ends: towards the aimed point, at most "dash" metres, stopping
## short of the struck body (in front of it, never inside or past it); INF when it is too
## close to bother.
func _dash_goal(h: Hero) -> Vector3:
	var from := h.global_position
	var to := Vector3(center.x,from.y,center.z)
	var target:=victim_ref.get_ref() as Mob if victim_ref!=null else null
	var stop := 1.1
	if h._valid_target(target) and h._flat(target.global_position-center).length()<0.5: stop+=target.body_radius()
	var gap := h._flat(to-from)
	var reach := minf(gap.length()-stop,float(skill.dash))
	if reach<0.6: return Vector3.INF
	return from+gap.normalized()*reach

## One frame of the dash: the hero is carried along its run by move_and_collide (the
## world's walls, gates and rocks stop it, as walking would) and kept on the field; it
## faces the run. Ends on arrival, on a wall, or with the cast.
func _dash_step(h: Hero) -> void:
	var t := clampf((clock-dash_started)/AscendSkillData.DASH_TIME,0.0,1.0)
	var eased := 1.0-pow(1.0-t,3.0)
	var want := dash_from.lerp(dash_to,eased)
	var step := h._flat(want-h.global_position)
	if step.length()>0.001:
		h._face(step.normalized(),1.0,60.0)
		var hit := h.move_and_collide(step)
		if hit!=null:
			var n := hit.get_normal()
			# The ground or a slope underfoot: carry on along it; a wall ends the run.
			if n.y>0.6: h.move_and_collide(hit.get_remainder().slide(n))
			else: dash_started=-1.0
		h._clamp_to_field()
	if t>=1.0: dash_started=-1.0

func _exit_tree() -> void:
	var h := owner_ref.get_ref() as Hero if owner_ref!=null else null
	if channel and is_instance_valid(h):
		if _posed and is_instance_valid(h.visual): SacredSanctuary.drop_pose(h.visual)
		if h._cast_until <= _lock + 250: h._cast_until = mini(h._cast_until, Time.get_ticks_msec())
	if aerial and is_instance_valid(h) and is_instance_valid(h.visual):
		h.remove_meta("star_airborne")
		h.visual.position.y=0.0
		h.visual.set_wing_mode(old_wing_mode)

func _launch(h: Hero, index: int, flight: float) -> void:
	var point := center+Vector3.UP
	var target := victim_ref.get_ref() as Mob if victim_ref!=null else null
	if bool(skill.get("line",false)): point=origin+forward*float(skill.length)+Vector3.UP
	elif String(skill.id)=="leviathan_surge": point=origin+forward*float(skill.radius)+Vector3.UP
	elif String(skill.id)=="sanctified_chain":
		for mob in _area(h,center,float(skill.radius)).slice(0,5): StarSkillArt.launch(h,skill,mob.hit_point(),flight)
		return
	elif h._valid_target(target): point=target.hit_point()
	StarSkillArt.launch(h,skill,point,flight)

## The Priest's star skills heal the team on every beat (sanctified_chain only when it struck).
const CASTER_HEALS := {"sanctified_chain": 0.12, "dawn_salvation": 0.10, "seraphic_judgment": 0.08}


## What one cast of `skill` heals its caster in all (CASTER_HEALS x its beats): an AI
## fighter casting the same skill heals the same (Rival._resolve, faithful).
static func caster_heal(skill: Dictionary) -> float:
	var per := float(CASTER_HEALS.get(String(skill.get("id", "")), 0.0))
	if per <= 0.0:
		return 0.0
	var seq := StarSkillSequence.new()
	seq.skill = skill
	seq._plan()
	var beats := 0
	for e in seq.events:
		if e.has("count"):
			beats += 1
	seq.free()
	return per * float(beats)


func _team_heal(h: Hero, fraction: float) -> void:
	h._heal(fraction,false)
	var bonus := 1.2 if StarProgression.has_full_set(Game.profile,"priest") else 1.0
	for ally in h.get_tree().get_nodes_in_group("companions"):
		if is_instance_valid(ally) and not ally.is_dead() and ally.global_position.distance_to(center)<=float(skill.radius): ally.heal_fraction(fraction*bonus)

func _sword_spot(h: Hero, index: int) -> Vector3:
	var list := _area(h,center,float(skill.radius))
	if not list.is_empty(): return list[index % list.size()].global_position * Vector3(1,0,1)
	var angle := TAU*float(index)/10.0
	return center+Vector3(cos(angle),0,sin(angle))*float(skill.radius)*0.62

func _area(h: Hero, point: Vector3, radius: float) -> Array[Mob]:
	var list: Array[Mob]=[]
	for node in h.get_tree().get_nodes_in_group("mobs"):
		var mob:=node as Mob
		if mob and not mob.is_dead() and Vector2(mob.global_position.x-point.x,mob.global_position.z-point.z).length()<=radius+mob.body_radius(): list.append(mob)
	list.sort_custom(func(a,b):return a.global_position.distance_squared_to(point)<b.global_position.distance_squared_to(point))
	return list

func _hit(h: Hero, index: int, count: int) -> void:
	var id:=String(skill.id)
	var target:=victim_ref.get_ref() as Mob if victim_ref!=null else null
	# The release lands on the first beat, every later beat gets a lighter hit; a Defender's
	# shield art adds its own clang / quake / ring under the release.
	# A god-tier finale lands with the full release again (and its landing sound).
	var god := StarSkillData.is_god(skill)
	var finale := god and index==count-1
	# The shared layer stack (SkillLayers) under the star art: presentation only.
	var beat_at:=center
	if String(skill.shape)=="single" and is_instance_valid(target): beat_at=target.global_position
	elif bool(skill.get("line",false)): beat_at=origin+forward*float(skill.get("length",15.0))*0.55
	SkillLayers.star_beat(h.field,skill,beat_at,index,count,origin)
	AudioManager.play_sfx(SkillSound.star_beat(0 if finale else index), -3.0 if index==0 or finale else -8.0)
	if (index==0 or finale) and SkillSound.landing(skill)!=&"": AudioManager.play_sfx(SkillSound.landing(skill), -6.0)
	if String(skill.shape)=="summon":
		h._summon(skill,float(skill.mult)*h.rank_mult(skill))
		StarSkillArt.strike(h.field,skill,center,index,origin)
		return
	if String(skill.shape)=="self":
		if index==0:
			var fx:Dictionary=skill.get("fx",{})
			if fx.has("buff"):
				## ★500 buffs (AscendBuffsB): a song under aria_of_eternity, aegis_of_eternity's guardian.
				var buff:Dictionary=AscendBuffsB.cast_buff(h,h._buffs,fx.buff)
				h.receive_buff(buff,skill.color,skill.name,false,skill.id)
				h.spread_buff(buff, skill.color, skill.name, skill.id, origin, INF if buff.has("bond") else 12.0)
				## ★500 buff: covenant_of_beasts — the Titan, the summons out now last longer.
				AscendBuffsB.after_cast(h,buff)
		if id == SacredSanctuary.ID:
			if not BuffBook.contains(h._buffs, id, false):
				queue_free()
				return
			_consecrated = true
			if index == 0: h.message.emit("วิหารศักดิ์สิทธิ์ • ร่ายค้าง %d วิ ขยับไม่ได้จนวิหารปิด" % int(SacredSanctuary.HOLD))
			SacredSanctuary.breathe(h, center, float(skill.radius))
			SacredSanctuary.show(h.field, self, skill, center, index, origin)
			return
		StarSkillArt.strike(h.field,skill,center,index,origin)
		return
	var victims:Array[Mob]=[]
	var splashed:Array[Mob]=[]
	var point:=center
	var share:=1.0/float(count)
	if id=="celestial_swordfall":
		point=get_meta("landing_%d" % index,center)
		victims=_area(h,point,2.0)
	elif bool(skill.get("line",false)):
		for m in _area(h,origin,float(skill.get("length",15.0))):
			var offset:Vector3=(m.global_position-origin)*Vector3(1,0,1)
			var along:=offset.dot(forward)
			if along>=-m.body_radius() and along<=float(skill.length) and (offset-forward*along).length()<=float(skill.width)+m.body_radius(): victims.append(m)
		point=origin+forward*float(skill.length)*0.55
		# The moon arrow's light breaks round its mark: those off the line take a share ("splash").
		if skill.has("splash") and h._valid_target(target) and victims.has(target):
			for m in _area(h,target.global_position,float(skill.radius)):
				if not victims.has(m): victims.append(m);splashed.append(m)
	elif String(skill.shape)=="single":
		if h._valid_target(target) and h._flat(target.global_position-h.global_position).length()<=float(skill.range)+3.0:
			victims.append(target);point=target.global_position
		if id in ["heartseeker", "shadow_execution", "raven_sovereign", "hexa_execution", "triple_moon_beam", "piston_crusher", "thousand_petal_lance"]: share = 0.1 if index < 5 else 0.5
		elif id=="crown_breaker": share=0.32 if index==0 else 0.68
		elif id=="hunters_verdict": share=0.25 if index<2 else 0.5
	elif id=="sanctified_chain":
		victims=_area(h,center,float(skill.radius)).slice(0,5)
	else:
		victims=_area(h,center,float(skill.radius))
		if id in ["lionfang_cleave","leviathan_surge"]:
			victims= victims.filter(func(m):return ((m.global_position-origin)*Vector3(1,0,1)).normalized().dot(forward)>=0.25)
		if id=="celestial_hunt" and index==count-1:
			victims.clear()
			if h._valid_target(target): victims.append(target);point=target.global_position
	# God-tier: 13% per wave, the finale carries the rest (48%).
	if god: share=GOD_WAVE_SHARE if not finale else 1.0-GOD_WAVE_SHARE*float(count-1)
	StarSkillArt.strike(h.field,skill if splashed.is_empty() else skill.merged({"mark_at":target.global_position}),point,index,origin)
	# Presentation only (SkillFeel): the beat's punch, shake, hit-stop and ground mark;
	# area hits are thrown away from the beat's centre.
	SkillFeel.impact(h,skill,point,float(skill.get("radius",3.0)) if id!="celestial_swordfall" else 2.0,index,count)
	var area_hit:=String(skill.shape)!="single" and not bool(skill.get("line",false))
	if area_hit: SkillFeel.area_from(point)
	for mob in victims:
		if id=="astral_convergence" and not mob.is_boss:
			mob.global_position=mob.global_position.move_toward(Vector3(center.x,mob.global_position.y,center.z),1.3)
		var damage:=float(skill.mult)*share*h.rank_mult(skill)
		if id in ["heartseeker","spiral_impaler"] and index>=2 and StarProgression.has_full_set(Game.profile,"lancer"): damage*=1.15
		if splashed.has(mob): damage*=float(skill.splash)
		if id=="sanctified_chain": StarSkillArt.strike(h.field,skill,mob.global_position,0,origin)
		h._deal(mob,damage,skill.color,skill.vfx,false,skill)
	if area_hit: SkillFeel.area_done()
	SkillFeel.beat_done()
	var heal:=float(CASTER_HEALS.get(id,0.0))
	if heal>0.0 and (id!="sanctified_chain" or not victims.is_empty()): _team_heal(h,heal)
