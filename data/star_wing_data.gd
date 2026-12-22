class_name StarWingData
extends RefCounted
## Uploaded class wings, always unlocked at 100 stars. They never drop: the forge
## crafts Lv.100 wings into them with CRAFT_COST jewels (ItemData.JEWELS).
const REQUIRED_STARS := 100
const CRAFT_CHANCE := 0.30
const CRAFT_COST := {"chaos": 1, "feather": 1}
const MODEL := "res://assets/models/star_wings/wings_%s.glb"
const INFO := {
	"warrior": {"name":"ปีกพันดาบเทวะ", "stats":{"atk":[520,620],"hp":[2200,2800],"def":[240,300],"mp":[450,550],"crit":[0.06,0.075]}},
	"archer": {"name":"ปีกพฤกษาเทพ", "stats":{"atk":[540,650],"hp":[1500,1900],"def":[155,195],"mp":[500,620],"crit":[0.085,0.10]}},
	"lancer": {"name":"ปีกมังกรเทพเพลิง", "stats":{"atk":[560,680],"hp":[1900,2400],"def":[195,245],"mp":[470,590],"crit":[0.075,0.09]}},
	"mage": {"name":"ปีกนภาจักรวาล", "stats":{"matk":[580,700],"hp":[1450,1850],"def":[150,190],"mp":[850,1100],"crit":[0.07,0.085]}},
	"priest": {"name":"ปีกเซราฟิมหกปีก", "stats":{"matk":[510,620],"hp":[2100,2700],"def":[220,280],"mp":[800,1050],"crit":[0.06,0.075]}},
	"assassin": {"name":"ปีกราชันเงาสุริยคราส", "stats":{"atk":[550,670],"hp":[1700,2150],"def":[170,215],"mp":[460,570],"crit":[0.09,0.105]}},
	"defender": {"name":"ปีกเทพดาราจักรนิรันดร์", "stats":{"atk":[480,600],"hp":[2300,2800],"def":[240,300],"mp":[450,560],"crit":[0.06,0.075]}},
	"darklord": {"name":"ผ้าคลุมจักรพรรดิอีกาทมิฬ", "stats":{"atk":[540,660],"hp":[2000,2500],"def":[200,250],"mp":[480,600],"crit":[0.07,0.085]}},
	"summoner": {"name":"ปีกราชินีผีเสื้อวิญญาณ", "stats":{"matk":[550,670],"hp":[1850,2350],"def":[175,225],"mp":[900,1150],"crit":[0.065,0.08]}},
	"bard": {"name":"ปีกซิมโฟนีดารา", "stats":{"matk":[540,650],"hp":[1800,2300],"def":[180,225],"mp":[820,1050],"crit":[0.07,0.085]}},
	"muaythai": {"name":"ผ้าคลุมมนตราดารา", "stats":{"atk":[530,640],"hp":[2000,2500],"def":[200,240],"mp":[600,800],"crit":[0.06,0.075]}},
	"gunslinger": {"name":"ปีกลำกล้องดารา", "stats":{"matk":[550,660],"hp":[1700,2150],"def":[170,215],"mp":[780,1000],"crit":[0.075,0.09]}},
	"lunar": {"name": "ปีกจันทราดารา", "stats": {"matk": [540, 650], "hp": [1950, 2450], "def": [185, 230], "mp": [850, 1100], "crit": [0.065, 0.08]}},
	"mechanic": {"name": "ปีกเฟืองดารา", "stats": {"atk": [525, 635], "hp": [2050, 2550], "def": [215, 260], "mp": [560, 760], "crit": [0.055, 0.07]}},
	"parasol": {"name": "ปีกบุปผาดารา", "stats": {"matk": [540, 650], "hp": [1900, 2400], "def": [180, 225], "mp": [880, 1130], "crit": [0.065, 0.08]}},
}

static func is_wing(item: Dictionary) -> bool:
	return item.get("slot","")=="wings" and int(item.get("star_tier",0))>0

static func item_name(cls: String) -> String:
	return String(INFO.get(cls,INFO.warrior).name)

static func look(cls: String) -> String:
	return "star_wings_%s_100" % (cls if INFO.has(cls) else "warrior")

## Lv.100 wings that the forge can craft into 100★ wings.
static func can_craft(item: Dictionary) -> bool:
	return item.get("kind", "") == "equip" and item.get("slot", "") == "wings" and not is_wing(item) and not DragonGearData.is_item(item) and not Star500Gear.is_item(item) and not ChaturGear.is_item(item) and int(item.get("level", 0)) >= ItemData.WING_DROP_LEVEL


static func item(cls: String, rng: RandomNumberGenerator, rarity := -1) -> Dictionary:
	if not INFO.has(cls): cls="warrior"
	if rarity<0: rarity=4 if rng.randf()<0.25 else 3
	rarity=clampi(rarity,0,4)
	var result:=ItemData.wings(rng,cls,rarity)
	var stats:Dictionary={}
	var factor:=1.08 if rarity==4 else 1.0
	for key in INFO[cls].stats:
		var span:Array=INFO[cls].stats[key]
		stats[key]=snappedf(rng.randf_range(span[0],span[1])*factor,0.001) if key=="crit" else int(round(rng.randf_range(span[0],span[1])*factor))
	result.merge({"star_tier":100,"star_class":cls,"star_wing_revision":1,"level":200,"class":cls,
		"name":("%s %s" % [item_name(cls),ItemData.RARITY_ADJ[rarity]]).strip_edges(),
		"look":look(cls),"stats":stats,"price":80000 if rarity<4 else 110000},true)
	return result

## Replace retired star wings exactly once; preserve uid and enhancement.
## A worn pre-100-star pair becomes a Lv.100 pair, so full bags never lose gear
## and a locked 100-star item cannot bypass the equipment requirement on load.
static func migrate_profile(profile: Dictionary) -> void:
	var cls:=String(profile.get("class","warrior"))
	var worn:Variant=profile.get("equip",{}).get("wings")
	for piece in profile.get("inv",[])+profile.get("storage",[])+profile.get("equip",{}).values():
		if not piece is Dictionary or not is_wing(piece) or int(piece.get("star_wing_revision",0))==1: continue
		var rng:=RandomNumberGenerator.new()
		rng.seed=hash(String(piece.get("uid",""))+"star-wings-v1")
		var locked_worn:bool=is_same(piece,worn) and (int(profile.get("level",1))<100 or int(profile.get("paragon",{}).get("level",0))<100)
		var fresh:=ItemData.wings(rng,cls,int(piece.get("rarity",3))) if locked_worn else item(cls,rng,int(piece.get("rarity",3)))
		for key in ["star_tier","star_class","star_set","look","star_wing_revision"]: piece.erase(key)
		for key in fresh:
			if key not in ["uid","plus"]: piece[key]=fresh[key]

static func build(cls: String) -> Node3D:
	if not INFO.has(cls): cls="warrior"
	# The cape wearers' star "wings" are capes, built in code (the Dark Lord's imperial
	# cape, the Muay Thai fighter's star robe).
	if CapeArt.wears_cape(cls): return CapeArt.build(true,cls)
	# The gunslinger's star pair: its white-and-black devil wings (GunslingerWingArt).
	if cls=="gunslinger": return GunslingerWingArt.build("star100")
	if cls == "archer": return preload("res://characters/regalia/wings/archer_wings.gd").build("star100")
	if cls in ["mage", "summoner", "lunar"]: return preload("res://characters/regalia/wings/wing_rig.gd").build(cls, true)
	if cls == "mechanic": return MechanicWingArt.build("star100")
	if cls == "parasol": return ParasolWingArt.build("star100")
	if cls == "priest": return load("res://characters/regalia/wings/priest_wings.gd").build("star100")
	if cls in ["warrior", "defender", "lancer"]: return preload("res://characters/regalia/wings/steel_wings.gd").build(cls, true)
	var root:Node3D=(load(MODEL % cls) as PackedScene).instantiate()
	root.name="Wings_star_"+cls
	for mesh in root.find_children("*","MeshInstance3D",true,false):
		mesh.set_meta("no_outline",true)
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if cls=="assassin": ShadowWingArt.dress(root,true)
	elif cls=="bard": SongWingArt.dress(root,true)
	var player:=root.find_child("AnimationPlayer",true,false) as AnimationPlayer
	if player!=null:
		for clip in ["Idle","Flap","Glide"]:
			if player.has_animation(clip): player.get_animation(clip).loop_mode=Animation.LOOP_LINEAR
		if player.has_animation("Idle"): player.play("Idle")
	return root
