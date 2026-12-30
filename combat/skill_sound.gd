class_name SkillSound
extends RefCounted
## Which dedicated sound a skill plays: the Defender's shield arts, the
## Assassin's dagger arts and the Bard's lute, songs and drums by family, the star skills by their star flag. Everything else keeps the generic skill_start /
## hit sounds, and a missing file falls back the same way (AudioManager.has_sound),
## so sound choice never changes gameplay timing.

## Defender, Assassin, Dark Lord, Bard and Muay Thai skill ids by sound family (tools/generate_skill_sfx.py renders the files).
const FAMILIES := {
	&"shield_bash": ["shield_bash", "shield_slam", "aegis_strike", "bastion_crush", "bulwark_charge", "shield_wave", "jab_cross", "flame_hook", "sun_fist", "back_elbow", "flying_knee", "thunder_elbow", "push_kick", "solar_knee_barrage"],
	&"shield_quake": ["ground_quake", "quake_slam", "titan_quake", "shockwave_wall", "meteor_shield", "titan_shieldbreak", "heavens_bulwark", "pantheon_bastion", "earthshake", "earth_dominion", "chaos_inferno", "body_throw", "earth_kick", "muay_king", "heaven_ring_cataclysm", "three_realms_fist", "chatur_kalpa_tiger"],
	&"shield_taunt": ["provoke", "grand_provoke"],
	&"shield_throw": ["shield_toss", "rebound_storm", "judgment_rebound"],
	&"shield_holy": ["holy_rampart", "judgment_shield", "world_bastion", "guardian_oath", "aegis_of_ages", "sanctuary_wall", "eternal_aegis", "critical_damage", "iron_defense", "commanders_aura", "lord_of_command", "emperors_command", "lords_dominion", "imperial_judgment", "wai_khru", "ram_muay", "sacred_mongkhon", "ring_guard", "iron_prajiad", "vow_of_the_ring"],
	&"blade_swish": ["twin_fang", "crimson_cut", "blade_flurry", "night_raid", "thousand_cuts", "shadow_dance", "eclipse_fang", "umbral_lacerate", "shadow_execution", "sweep_kick", "flame_ring_spin", "fire_dragon_circle", "naga_coil_fist"],
	&"blade_throw": ["fan_of_knives", "phantom_daggers", "phantom_legion", "eclipse_requiem", "death_gods_eclipse", "birds", "raven_storm", "raven_sovereign", "ring_throw", "twin_rings", "mantra_storm"],
	&"shadow_vanish": ["shadow_veil", "shadow_step", "smoke_bomb", "shadow_clone", "veil_of_night", "summon"],
	&"venom_hiss": ["venom_edge", "deadly_venom"],
	&"shadow_dark": ["killing_focus", "backstab", "throat_slit", "death_mark", "night_lord", "abyss_vortex", "midnight_execution", "shadow_sovereign", "oblivion_requiem", "force", "force_wave", "chaos_strike", "chaotic_diseier", "royal_crush", "dark_comet", "chaos_sovereign", "abyssal_throne"],
	&"lute_strum": ["staccato_shot", "resonance", "sorrow_note", "triad_chord", "echo_chain", "heartstring", "cascade", "aria_of_ruin", "eternal_echo", "heartbreak_sonata"],
	&"song_rise": ["valor_march", "iron_ballad", "virtuoso", "heroic_anthem", "slumber_lullaby", "sanctuary_serenade", "maestro_fervor", "hymn_of_legends", "celestial_stage"],
	&"song_discord": ["discord", "lament", "shattering_rhapsody", "grand_dissonance"],
	&"drum_boom": ["war_drum", "fortissimo", "thunder_crescendo", "grand_finale", "starlight_overture", "cosmic_encore", "divine_symphony", "thousand_ring_fist"],
	# The gunslinger's rune pistols (tools/generate_skill_sfx.py gun_*): one crack for a single
	# round, a rapid burst for the barrages and the kata, whining ricochets, a charged heavy
	# boom for the rails and the six rounds, the ticking clock and crushing boom of bullet
	# time, a scatter of falling shots for the glyph rain, a converging volley for the god
	# skill and the cylinder spun and cocked for the draw buffs.
	&"gun_shot": ["rune_shot", "time_mark"],
	&"gun_burst": ["twin_spin", "barrage_waltz", "cyclone_requiem", "gun_kata", "phantom_kata", "hexa_execution"],
	&"gun_ricochet": ["ricochet_shot", "ricochet_storm", "infinite_ricochet"],
	&"gun_rail": ["rune_railshot", "astral_railgun", "six_rune_judgment"],
	&"gun_execute": ["bullet_time_execution", "chrono_six_judgment", "chatur_thunderbolt"],
	&"gun_rain": ["glyph_rain", "glyph_downpour", "triple_glyph", "rune_meteor_salvo", "sky_gun_waltz", "revolver_apocalypse"],
	&"gun_volley": ["heavens_barrel_judgment"],
	&"gun_reload": ["quick_draw", "deadeye_focus", "gunslinger_soul", "chamber_overdrive", "eternal_chamber"],
	&"moon_throw": ["crescent_throw", "twin_crescent", "crescent_reaper", "thousand_crescents"],
	&"moon_chime": ["moonlight_balm", "lunar_dew", "fullmoon_revival", "moonveil_aegis", "twin_moon_blessing"],
	&"moon_orbit": ["crescent_dance", "lunar_orbit", "satellite_waltz", "moon_moth", "night_moth_swarm"],
	&"moon_beam": ["moonbeam", "moonlight_rain", "moonfall", "triple_moon_beam", "sea_of_stars", "moon_goddess_descent"],
	&"moon_flip": ["moon_flip", "eternal_night", "moon_goddess_form"],
	&"moon_night": ["night_field", "new_moon_dominion", "dark_moon_slash", "lunar_cataclysm", "lunar_eclipse_stasis", "chatur_moon_goddess"],
	&"mech_clank": ["spark_hammer", "forge_breaker", "grand_hammer", "world_forge", "piston_crusher", "forge_god_hammer", "iron_titan_judgment", "chatur_vishvakarman"],
	&"mech_steam": ["steel_plating", "reinforced_frame", "titan_plating", "war_machine_frame", "iron_golem", "titan_golem"],
	&"mech_bomb": ["gear_bomb", "cluster_bomb", "furnace_blast", "bomb_barrage"],
	&"mech_cannon": ["steam_cannon", "pressure_cannon", "siege_cannon"],
	&"mech_zap": ["thunder_hammer", "magnet_spark", "magnetic_storm", "sky_turret"],
	&"mech_engine": ["overdrive", "redline_engine", "god_engine", "eternal_engine"],
	# The umbrella caster (tools/generate_skill_sfx.py parasol_*): a plucked khim note and a
	# flutter for the petal bolts, a glass glissando for the rainbow, a flick of paper and a
	# chime as an umbrella opens, its whirr for the whirls and the flying ones, rain on oiled
	# paper, a ranat waltz for the dances, a held chord of light for the beams, and the great
	# umbrella's thump and bell.
	&"parasol_petal": ["petal_bolt", "celestial_petal", "thousand_petal_lance"],
	&"parasol_rainbow": ["rainbow_bolt"],
	&"parasol_open": ["umbrella_shade", "silken_canopy", "heavenly_canopy", "jade_canopy"],
	&"parasol_spin": ["petal_whirl", "blossom_tempest", "hundred_blossom_vortex", "flying_parasol", "twin_parasols", "nine_parasols", "petal_blizzard"],
	&"parasol_rain": ["petal_rain", "star_petal_rain", "rain_dance"],
	&"parasol_dance": ["rainbow_waltz", "sky_dancer", "undying_blossom"],
	&"parasol_beam": ["prism_ray", "aurora_ray"],
	&"parasol_drop": ["grand_parasol", "blossom_heaven", "sky_of_umbrellas", "rain_goddess_parasol", "myriad_parasol_heaven", "chatur_mekhala"],
}
## The gunslinger's basic shot: the right pistol a touch lower than the left (base pitch),
## each with the usual random variation, so a stream of shots never sounds machine-made.
const GUN_SIDE_PITCH := {1: 0.94, -1: 1.07}
## The basic shot sits with the other classes' basic hits (hit_special at -6 dB).
const GUN_SHOT_DB := -7.0


## Plays the basic shot of the [param side] pistol (1 right, -1 left) for [param shooter]:
## the hero's own in full, an AI's from its place on the field (AudioManager.play_sfx_at).
static func gun_shot(shooter: Node3D, side: float, own: bool) -> void:
	var pitch := float(GUN_SIDE_PITCH[1 if side > 0.0 else -1])
	if own:
		AudioManager.play_sfx(_or(&"gun_shot", &"hit_special"), GUN_SHOT_DB, 0.05, pitch)
	elif is_instance_valid(shooter):
		AudioManager.play_sfx_at(shooter.global_position, _or(&"gun_shot", &"hit_special"), GUN_SHOT_DB, pitch)

const MOON_THROW_DB := -9.0


static func moon_throw(thrower: Node3D, own: bool) -> void:
	if own:
		AudioManager.play_sfx(_or(&"moon_throw", &"hit_special"), MOON_THROW_DB)
	elif is_instance_valid(thrower):
		AudioManager.play_sfx_at(thrower.global_position, _or(&"moon_throw", &"hit_special"), MOON_THROW_DB)

const PETAL_FLICK_DB := -10.0


## The umbrella caster's basic bolt (its pitch wanders over three notes of the scale).
static func petal_flick(caster: Node3D, own: bool) -> void:
	var pitch: float = [1.0, 1.122, 1.335].pick_random()
	if own:
		AudioManager.play_sfx(_or(&"parasol_petal", &"hit_special"), PETAL_FLICK_DB, 0.02, pitch)
	elif is_instance_valid(caster):
		AudioManager.play_sfx_at(caster.global_position, _or(&"parasol_petal", &"hit_special"), PETAL_FLICK_DB, pitch)

static var _family_of: Dictionary = {}


static func family(skill_id: String) -> StringName:
	if _family_of.is_empty():
		for fam in FAMILIES:
			for id in FAMILIES[fam]:
				_family_of[id] = fam
	return _family_of.get(skill_id, &"")


## The wind-up sound: a rising shimmer for star skills, the horn call for a taunt
## (the call is the skill), a pluck of the lute as a Bard's song begins (it swells
## at the release), the generic skill_start for everything else.
static func cast(skill: Dictionary) -> StringName:
	if skill.has("star"):
		return _or(&"star_charge", &"skill_start")
	var fam := family(String(skill.get("id", "")))
	if fam == &"shield_taunt":
		return _or(&"shield_taunt", &"skill_start")
	if fam == &"song_rise":
		return _or(&"lute_strum", &"skill_start")
	if fam == &"gun_rail":
		# The rail charges on the wind-up (the whine is the first beat of its sound).
		return &"skill_start"
	return &"skill_start"


## The sound when a shield or dagger art lands (clang, quake, ring, chime, swish, smoke); empty for other skills.
static func landing(skill: Dictionary) -> StringName:
	var fam := family(String(skill.get("id", "")))
	if fam == &"" or fam == &"shield_taunt":
		return &""
	return _or(fam, &"")


## Star skill contacts: the big release on the first beat, a lighter hit on each later beat.
static func star_beat(index: int) -> StringName:
	return _or(&"star_release" if index == 0 else &"star_beat", &"")


static func _or(preferred: StringName, fallback: StringName) -> StringName:
	return preferred if AudioManager.has_sound(preferred) else fallback
