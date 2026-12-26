extends Node3D
## A boss's own acting (BossActs) as strips of pictures: every move of its kit cast for real
## (Mob, BossAttack, BossCast) at a standing victim, its plain blows, roar, fidgets, walk and
## fall, in the light and on the ground of its own field. One picture per act: OUT/<look>_<act>.png, eight moments,
## read left to right, top to bottom.
##   XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##     --audio-driver Dummy --fixed-fps 20 --path . res://tests/tools/boss_acts_shots.tscn -- \
##     OUT_DIR MONSTER_ID[,MONSTER_ID...] [ACT,ACT...|all] [VIEW] [frames]
## ACT: "poses" (every pose of the file held still, one cell each, their names printed), a move's key (spore_bloom, mush_king:ult), or attack attack2 roar rage fidget fidget2
##   walk idle die rear crouch raise; "moves" is the whole kit, "all" everything.
## VIEW: body (close, three quarters: default), game (the fighting camera behind the hero),
##   front, side, dusk (body, in the darkest field's light).
## frames: also every frame as OUT/<look>_<act>/NNN.jpg (for a moving picture).
## Prints COST: the most draw calls and nodes any act added.

const CELL := Vector2i(480, 300)

class Victim:
	extends Node3D
	func is_dead() -> bool: return false
	func take_damage(_a: float, _s: Node) -> void: pass
	func apply_slow(_s: float) -> void: pass
	func apply_freeze(_s: float) -> void: pass


var cam: Camera3D
var victim: Victim
var out := ""
var view := "body"
var frames := false
var _field: Node3D


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	var ids := args[1].split(",")
	var wanted: PackedStringArray = args[2].split(",") if args.size() > 2 else PackedStringArray(["all"])
	view = args[3] if args.size() > 3 else "body"
	frames = "frames" in args
	DirAccess.make_dir_recursive_absolute(out)
	GameSettings.quality = 1
	Game.set_process(false)
	get_window().size = CELL * 2
	get_window().content_scale_size = CELL * 2
	Game.new_profile(&"warrior", "ทดสอบ")
	ZoneData.ensure()
	cam = Camera3D.new()
	cam.far = 200.0
	add_child(cam)
	cam.make_current()
	victim = Victim.new()
	add_child(victim)
	victim.position = Vector3(0, 0, 6.5)
	var hero := HeroVisual.new()
	victim.add_child(hero)
	hero.setup(&"warrior", "", true, {}, FaceKit.default_look())
	hero.rotation.y = PI
	for id in ids:
		await _boss(StringName(id), wanted)
	get_tree().quit()


## The field the boss lives in: its real sky, air, light and ground colour.
func _stage(id: StringName) -> void:
	if _field != null:
		_field.free()
	_field = Node3D.new()
	add_child(_field)
	var zone: Dictionary = ZoneData.ZONES[&"meadow"]
	if view == "dusk":
		zone = ZoneData.ZONES[&"void"]
	elif id == &"raid_king":
		zone = RaidData.zone()
	elif id == &"dungeon_dragon":
		zone = DungeonData.zone()
	else:
		for zone_id: StringName in ZoneData.ZONES:
			if StringName(ZoneData.ZONES[zone_id].get("boss", {}).get("monster", &"")) == id:
				zone = ZoneData.ZONES[zone_id]
	var sky: Color = zone.sky
	var look := {"theme": StringName(zone.get("theme", &"meadow")), "sun_size": float(zone.get("sun_size", 1.0))}
	if zone.has("sky_palette"):
		look["palette"] = zone.sky_palette
	Scenery.environment(_field, sky, zone.get("fog", sky.lerp(Color.WHITE, 0.35)), zone.get("ambient", Color(0.9, 0.95, 1.0)), zone.get("sun", Color(1.0, 0.96, 0.88)), look)
	var g := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(120, 120)
	g.mesh = plane
	g.material_override = MeshKit.toon(zone.ground)
	_field.add_child(g)


func _aim(tall: float) -> void:
	var t := maxf(tall, 2.5)
	match view:
		"game":
			cam.fov = 52.0
			cam.position = Vector3(0, 8.2, 16.5)
			cam.look_at(Vector3(0, 1.6, 3.0))
		"front":
			cam.fov = 45.0
			cam.position = Vector3(0, t * 0.75, t * 2.6 + 3.0)
			cam.look_at(Vector3(0, t * 0.5, 0))
		"side":
			cam.fov = 45.0
			cam.position = Vector3(t * 2.6 + 3.0, t * 0.7, 2.0)
			cam.look_at(Vector3(0, t * 0.5, 2.0))
		_:
			cam.fov = 44.0
			cam.position = Vector3(t * 1.35 + 1.6, t * 0.75 + 0.8, t * 1.35 + 3.0)
			cam.look_at(Vector3(0.2, t * 0.47, 0.9))


## The party bosses (raid_king, dungeon_dragon) wear their body over another monster's.
func _make(id: StringName) -> Mob:
	var mob := Mob.new()
	var base: StringName = {&"raid_king": &"void_emperor", &"dungeon_dragon": &"abyss_dragon"}.get(id, id)
	mob.setup(base, 60, Vector3.ZERO, victim)
	mob.is_boss = true
	if id == &"raid_king":
		mob.template = RaidData.boss_template(mob.template)
	elif id == &"dungeon_dragon":
		mob.template = DungeonData.boss_template(mob.template)
	add_child(mob)
	mob.set_physics_process(false)
	mob._victim = victim
	mob.hostile = true
	mob._label.visible = false
	for i in 12:
		await get_tree().process_frame
	mob.visual.scale = Vector3.ONE
	return mob


func _boss(id: StringName, wanted: PackedStringArray) -> void:
	_stage(id)
	var mob: Mob = await _make(id)
	var toon := mob.visual as ToonMonsterVisual
	if toon == null or toon.acts == null:
		print("SHOTS %s: no acts" % id)
		mob.queue_free()
		return
	_aim(toon.height)
	var kit := toon.acts.kit(mob.template)
	var list: Array[String] = []
	for w in wanted:
		if w == "all" or w == "moves":
			list.append_array(kit)
		else:
			list.append(w)
		if w == "all":
			for extra in ["attack", "attack2", "roar", "fidget", "fidget2", "walk", "die"]:
				list.append(extra)
	print("SHOTS %s: kit %s" % [id, kit])
	for act in list:
		if not is_instance_valid(mob) or mob.is_dead():
			mob = await _make(id)
		if act == "poses":
			await _poses(mob)
		else:
			await _act(mob, act)
	if is_instance_valid(mob):
		mob.queue_free()
	await get_tree().process_frame


## Every pose of the file, held still, four in a row.
func _poses(mob: Mob) -> void:
	var v := mob.visual as ToonMonsterVisual
	var names: Array = ["rest"] + v.acts.poses().keys()
	var rows := ceili(float(names.size()) / 4.0)
	var sheet := Image.create_empty(CELL.x * 4, CELL.y * rows, false, Image.FORMAT_RGB8)
	for i in names.size():
		v._go("cast", [[names[i], 0.05], [names[i], 60.0]])
		for f in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.resize(CELL.x, CELL.y, Image.INTERPOLATE_BILINEAR)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, CELL), Vector2i((i % 4) * CELL.x, (i / 4) * CELL.y))
	sheet.save_png(out.path_join("%s_poses.png" % v.look))
	print("POSES %s: %s" % [v.look, " | ".join(names)])
	v._drop_act()


func _act(mob: Mob, act: String) -> void:
	var v := mob.visual as ToonMonsterVisual
	var look := v.look
	v._drop_act()
	v.busy_until = 0
	v.play("idle")
	mob._winding = false
	for i in 8:
		await get_tree().process_frame
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var nodes := get_tree().get_node_count()
	var secs := 1.6
	# The moments worth seeing, seconds from the start.
	var at: Array = []
	match act:
		"attack", "attack2":
			v._swings = 1 if act == "attack" else 0
			v.swing_windup(Mob.WINDUP)
			at = [0.2, 0.4, 0.5, 0.55, 0.6, 0.7, 0.85, 1.05]
		"roar", "rage":
			mob.phase = 0 if act == "roar" else 2
			secs = v.roar()
			if secs > 0.0:
				v.acts.roar(mob, mob.phase)
			for i in 8:
				at.append(secs * (float(i) + 0.6) / 8.0)
			mob.phase = 0
		"fidget", "fidget2":
			v._fidgets = -1 if act == "fidget" else 0
			var idle := v._act_of("fidget")
			if idle.is_empty():
				return
			v._go("fidget", idle.play)
			secs = 0.0
			for s: Array in idle.play:
				secs += float(s[1])
			for i in 8:
				at.append(secs * (float(i) + 0.5) / 8.0)
		"walk", "idle":
			v.play("run" if act == "walk" else "idle")
			for i in 8:
				at.append(0.5 + 0.12 * float(i))
		"die":
			mob._die()
			at = [0.1, 0.2, 0.3, 0.45, 0.6, 0.75, 0.9, 1.1]
		"rear", "crouch", "raise":
			v.cast_windup(1.0, 0.4, "attack", act)
			at = [0.3, 0.6, 0.95, 1.3, 1.45, 1.55, 1.7, 2.0]
		_:
			if BossAttack.is_move(act):
				BossAttack.start(mob, act)
				var attack := mob.get_children().filter(func(n: Node) -> bool: return n is BossAttack).back() as BossAttack
				if attack == null:
					return
				var first := 99.0
				for shot in attack.shots:
					first = minf(first, float(shot.at))
				var last := attack.last_impact
				at = [first * 0.35, first * 0.7, first * 0.97, first + 0.07, first + 0.2, lerpf(first, last, 0.6) + 0.12, last + 0.12, last + 0.5]
			else:
				BossCast.begin(mob, null, act, 1.8)
				at = [0.5, 1.0, 1.4, 1.75, 1.87, 2.0, 2.2, 2.6]
	at.sort()
	var sheet := Image.create_empty(CELL.x * 4, CELL.y * 2, false, Image.FORMAT_RGB8)
	var folder := out.path_join("%s_%s" % [look, act.replace(":", "-")])
	if frames:
		DirAccess.make_dir_recursive_absolute(folder)
	var t := 0.0
	var shot_no := 0
	var n := 0
	var most_draws := 0
	var most_nodes := 0
	while shot_no < at.size():
		await RenderingServer.frame_post_draw
		t += get_process_delta_time()
		most_draws = maxi(most_draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		most_nodes = maxi(most_nodes, get_tree().get_node_count())
		if act in ["attack", "attack2"] and t >= Mob.WINDUP and v.act_key == "attack":
			v.action("attack", 450)
			v.acts.blow(mob, victim.global_position)
		if act in ["rear", "crouch", "raise"] and t >= 1.4 and v.casting:
			v.cast_release(0.45)
		var due := t >= float(at[shot_no]) - 0.001
		if due or frames:
			var img := get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			if frames:
				img.save_jpg(folder.path_join("%03d.jpg" % n), 0.85)
				n += 1
			if due:
				img.resize(CELL.x, CELL.y, Image.INTERPOLATE_BILINEAR)
				sheet.blit_rect(img, Rect2i(Vector2i.ZERO, CELL), Vector2i((shot_no % 4) * CELL.x, (shot_no / 4) * CELL.y))
				shot_no += 1
	sheet.save_png(out.path_join("%s_%s.png" % [look, act.replace(":", "-")]))
	print("COST %s %s: +%d draws, +%d nodes" % [look, act, most_draws - draws, most_nodes - nodes])
	# What is left of it burns out before the next one.
	for i in 30:
		await get_tree().process_frame
		if act == "die" and i > 26:
			break
