# Common brief for a new four-guardian ("จตุรเทพ") skill of one class
S=/tmp/claude-0/s/005203036985/scratchpad, Godot: G=$S/godot/Godot_v4.3-stable_linux.x86_64, python with PIL+numpy: $S/v/bin/python.
"Toon Tale" is a Godot 4.3 Thai chibi cartoon RPG (GL Compatibility renderer, played on phones in Safari).

WHY: until now all 15 classes shared one shape (a seal on the ground, four pillars, a giant that strikes three waves, a finale) and the owner complained that they all look the same. Each new one must be nothing like that and unlike the other classes' new ones: Warrior = a phoenix of sword feathers + one screen-wide cut; Muay Thai = a storm of 30 punches + a tiger's head; Gunslinger = sights on every foe + rockets from a storm cloud; Priest = a giant golden hand from the clouds.

Defender = a jade-gold dragon coils round the whole team as a living wall of shields for 20 s, bites back, then uncoils and sweeps the field.
Parasol = the umbrella opens into giant butterfly wings, a thousand glass butterflies settle on every foe, the umbrella snaps shut and all burst at once.
Mechanic = a walking four-legged iron fortress builds itself round him; he commands from its top for 10 s, cannons fire on their own, allies near are guarded.
Dark Lord = rides his own raven grown to a giant (claws, black fire + scepter lightning), dives with it, then merges with it: black fire wings for 8 s, raven shadows repeat every strike.
Mage = freezes all foes inside a mountain of ice, then a giant fireball smashes it to pieces.
Assassin = the body dissolves into a storm of black-red petals that slices the field, then re-forms for the last cut.
Bard = giant harp strings strung across the whole field; plucked strings cut.
Lancer = turns into a four-armed war god with four elemental spears for 10 s.
Moon Goddess (lunar) = eight crescent blades dancing round the walking caster.
Summoner = summons the nine-tailed fox of the world boss (smaller) as a beast for 60 s.
Archer = one arrow bursts into 40 birds of light that hunt by themselves for 6 s.

FRAMEWORK (last commit of your branch): ChaturSkillData.BEATS / HOW (add your class's entries; change its NAMES, and SCENES if anything still reads it) and in combat/chatur_ult/_chatur_ult.gd shaped(), stage_open(), stage_beat(), struck(), linger(). Rewrite combat/chatur_ult/<id>.gd and combat/god_art/<id>.gd (the wind-up). Keep the id (saved skill bars use it). Leave the base file alone unless you must: other agents work on other classes with it. The skill is cast by the hero, companions, rivals and guild fighters: all must work (Kit.*, begin_*). Useful kits: combat/god_art/_kit_ranged.gd, combat/ascend_ult/_ult_kit.gd.
Damage: at most 6 blows; every struck foe takes the whole (shares add up to 1, the biggest in the climax); the total multiplier is unchanged, so it stays the strongest skill of its class on one foe AND on a pack (data/skill_ladder.gd, skill_ladder_test).

QUALITY: the owner's bar is the ★500 Warrior skill's golden spirit dragon (combat/ascend_ult/_sky_dragon.gd + shaders/ascend_sky_dragon*): sculpted in code, clear edges, translucent, moving. "Grand", "not cluttered, but powerful"; must read in full daylight and from the game's own camera; never a white-out (the old finales covered a third of the screen in white): numbers, hero and foes stay visible. Cheap for phones: few draws, batched parts, meshes built once and kept, a lean version for AI casts/low quality (K.lean(), VfxBudget), warm() like the other kits.
Film it: $S/cfilm.sh shows how (tests/tools/chatur_film.tscn with xvfb; that script uses another worktree and output folder, so write your own copy with your worktree and your temp folder). LOOK at the frames with the Read tool as a harsh art critic and iterate several rounds.

DELIVER: the skill, committed; a film (15 fps or more, 960x540, H.264 yuv420p) and a sheet of its 6 best moments (paths in your task); a new integration test (.gd+.tscn, same style as its neighbours, exit code) covering: shares add up to 1; one foe and a pack each take the whole; how many of 20 foes are struck; a foe that dies, a caster that falls or changes map mid-cast stops cleanly; nothing left on the field afterwards; HOW's Thai text agrees with the numbers. Run it plus the existing tests that touch this: skill_ladder_test, vfx_layers_test, ascend_finisher_test and your class's own. Run tests like: T=500 INLANE=1 bash $S/dtest.sh YOUR_WORKTREE +0d testname
Make sure nothing in player-visible Thai text still describes the old skill (grep its old name; chat_guide / chat_threads read ChaturSkillData.NAMES).

RULES
- Code comments: this project's style (English, short). Player-visible text: Thai and true. Nothing may pop up over the play field.
- No git stash, no git fetch, no push. Commit on your branch only, with trailers:
  Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
  Claude-Session: https://claude.ai/code/session_01ChQaFnB71xav6sR6yvCTFA
- First, and after adding a new class_name or shader: re-import (XDG_DATA_HOME=tmpdir $G --headless --editor --import --path . , about 2 min). Script check: XDG_DATA_HOME=tmpdir $G --headless --path . -s res://tools/check_scripts.gd. Always wrap in `timeout`; own check scripts should take about a minute.
- The machine has 4 CPUs, 16 GB and about 8 GB of free disk, shared with other agents: one Godot process at a time; delete your temp dirs. Stop only processes you started.
- Report briefly; everything in it must be true, and say what you did not check.
