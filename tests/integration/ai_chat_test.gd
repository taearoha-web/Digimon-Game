extends Node
## Talking to the world players (AiChat) without the web page or the server: a stand-in
## transport records what would be sent to the account server and answers like it. The
## request carries who the player is and the talk so far, the answer shows in the world
## chat, its action goes through the game's own party rules, errors and silence are told.
## ChatBrain: the intents, the memory of the talk (a second greeting, a yes after the
## player's own question), the tones by play style, questions back and the explanations.

var checks := 0
var failures := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


## Records sends; answers each id with what `answers` holds for it (none = still waiting).
class FakeTransport:
	extends RefCounted
	var sent: Array = []
	var answers := {}

	func send(json: String) -> int:
		sent.append(JSON.parse_string(json))
		return sent.size()

	func poll(id: int) -> String:
		if not answers.has(id):
			return ""
		var value: String = answers[id]
		answers.erase(id)
		return value


func _ready() -> void:
	Game.set_process(false)
	GameSettings.load_settings()
	WorldPlayers.persist = false
	WorldPresence.enabled = true
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + 2.4 * 86400.0 - WorldPlayers.now()
	Game.new_profile(&"mage", "แชทQA", FaceKit.default_look())
	var t := WorldPresence.clock()
	# An online player to talk to; the hero at its level so a stranger may join.
	var target := -1
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t)
		if bool(s.online):
			target = i
			break
	check(target >= 0, "someone is online to talk to")
	if target < 0:
		_finish()
		return
	var st := WorldPlayers.state(target, t)
	Game.profile.level = int(st.level)
	var lines: Array = []
	Game.world_chat.connect(func(speaker: String, text: String, _c: Color): lines.append([speaker, text]))
	var chat := AiChat.new()
	add_child(chat)
	# The game's own answers (ChatBrain): free and offline, after a short pause.
	check(chat.transport is ChatBrain.LocalTransport, "the chat answers in the game by default")
	(chat.transport as ChatBrain.LocalTransport).delay = Vector2.ZERO
	var local := []
	var on_local := func(i: int, text: String, action: String): local.append([i, text, action])
	chat.replied.connect(on_local)
	check(chat.submit("สวัสดี", {"index": target, "channel": "direct"}) == "", "a line is sent to the game's own answers")
	await get_tree().process_frame
	chat._process(0.1)
	check(local.size() == 1 and String(local[0][1]) != "" and String(local[0][2]) == "none", "a greeting is answered (%s)" % str(local))
	chat.replied.disconnect(on_local)
	chat.history.clear()
	var fake := FakeTransport.new()
	chat.transport = fake
	lines.clear()
	# A direct line: what is sent, and the world chat shows it.
	check(chat.submit("ไปปาร์ตี้กันไหม", {"index": target, "channel": "direct"}) == "", "a direct line is sent")
	check(fake.sent.size() == 1, "one request (%d)" % fake.sent.size())
	var body: Dictionary = fake.sent[0]
	check(String(body.text) == "ไปปาร์ตี้กันไหม" and String(body.channel) == "direct", "the line and channel are sent")
	check(String(body.player.name) == String(st.name) and int(body.player.level) == int(st.level), "the player is described (%s)" % JSON.stringify(body.player))
	check(String(body.player.class) != "" and String(body.player.style) != "", "with its class and play style")
	check(String(body.hero.name) == "แชทQA" and int(body.hero.level) == int(st.level), "and the hero (%s)" % JSON.stringify(body.hero))
	check((body.history as Array).is_empty(), "the first line has no history")
	check(lines.size() == 1 and String(lines[0][1]).contains("ไปปาร์ตี้กันไหม"), "the hero's line shows in the world chat (%s)" % str(lines))
	# The answer: shown, remembered, and the player joins through the party rules.
	var got := []
	chat.replied.connect(func(i: int, text: String, action: String): got.append([i, text, action]))
	fake.answers[1] = JSON.stringify({"reply": "ได้เลย ไปล่าด้วยกัน!", "action": "join_party"})
	chat._process(0.1)
	check(got.size() == 1 and int(got[0][0]) == target and String(got[0][2]) == "join_party", "the answer arrives (%s)" % str(got))
	check(Game.in_party(target), "the player joined the hero's party")
	check(lines.size() == 2 and String(lines[1][1]) == "ได้เลย ไปล่าด้วยกัน!", "the answer shows in the world chat (%s)" % str(lines))
	# The next line carries the talk so far, and the party is told.
	chat.submit("ขอบคุณนะ ไปก่อนนะ", {"index": target, "channel": "direct"})
	var second: Dictionary = fake.sent[1]
	check((second.history as Array).size() == 2 and String(second.history[0].who) == "hero" and String(second.history[1].who) == "player", "the talk so far is sent (%s)" % JSON.stringify(second.history))
	check(String(second.player.doing) == "party" and bool(second.player.inParty), "a party member is told it is in the party")
	fake.answers[2] = JSON.stringify({"reply": "ไว้เจอกันนะ", "action": "leave_party"})
	chat._process(0.1)
	check(not Game.in_party(target), "a goodbye lets the player leave")
	# A refused or failed answer is told, nothing else happens.
	var fails := []
	chat.failed.connect(func(i: int, message: String): fails.append([i, message]))
	chat.submit("สวัสดีอีกที", {"index": target, "channel": "direct"})
	fake.answers[3] = JSON.stringify({"error": "too_many_messages", "message": "คุยเร็วไปหน่อย"})
	chat._process(0.1)
	check(fails.size() == 1 and String(fails[0][1]) == "คุยเร็วไปหน่อย", "an error is told (%s)" % str(fails))
	# Silence: given up after the wait limit.
	chat.submit("มีใครอยู่ไหม", {"index": target, "channel": "direct"})
	chat._process(AiChat.WAIT_LIMIT + 1.0)
	check(fails.size() == 2, "no answer in time is told")
	# The world chat: a player named in the line answers, otherwise someone near the level.
	check(chat.responder("%s อยู่ไหน" % st.name) == target, "a named player answers in the world chat")
	var someone := chat.responder("มีใครไปสนามถัดไปบ้าง")
	check(someone >= 0 and bool(WorldPlayers.state(someone, t).online), "someone online answers an open line")
	chat.submit("มีใครไปสนามถัดไปบ้าง", {"index": -1, "channel": "world"})
	var world: Dictionary = fake.sent[-1]
	check(String(world.channel) == "world", "a world line goes out as one")
	# The game's own answers read what a line is after.
	var hunter := {"name": "Tor_Warrior", "class": "สายดาบ", "level": 20, "stars": 0, "doing": "hunt", "place": "ป่าเงาม่วง", "guild": "", "inParty": false}
	var seller := hunter.duplicate()
	seller["doing"] = "stall"
	var hero := {"name": "แชทQA", "class": "นักเวทย์", "level": 9, "stars": 0}
	var ask := func(text: String, who: Dictionary) -> Dictionary:
		return ChatBrain.reply({"text": text, "player": who, "hero": hero, "history": []})
	check(String(ask.call("ไปปาร์ตี้กันไหม", hunter).action) == "join_party", "a hunter agrees to party")
	check(String(ask.call("ไปปาร์ตี้กันไหม", seller).action) == "none", "a stall keeper stays at its stall")
	check(String(ask.call("มีอะไรขายบ้าง", seller).action) == "open_stall", "a stall keeper opens its stall")
	check(String(ask.call("มีอะไรขายบ้าง", hunter).action) == "none", "a hunter has no stall")
	var mate := hunter.duplicate()
	mate["inParty"] = true
	check(String(ask.call("บาย ไปก่อนนะ", mate).action) == "leave_party", "a goodbye lets a member leave")
	check(String(ask.call("ไปปาร์ตี้ไหม", mate).action) == "none", "a member is already in the party")
	check(String(ask.call("เลเวลเท่าไหร่แล้ว", hunter).reply).contains("Lv.20"), "a player tells its level")
	var fit := String(ZoneData.get_zone(WorldPlayers.hunting_zone(9, 0)).get("name", ""))
	check(fit != "" and String(ask.call("เก็บเลเวลที่ไหนดี", hunter).reply).contains(fit), "where to hunt names the field for the hero's level (%s)" % fit)
	check(String(ask.call("เป็นบอทเหรอ", hunter).reply).contains("AI"), "a player says it is one of the game's AI players")
	check(String(ask.call("อากาศดีจัง", hunter).reply) != "", "anything else gets small talk")
	check(ask.call("อากาศดีจัง", hunter) == ask.call("อากาศดีจัง", hunter), "the same line gets the same answer")
	# Memory of the talk: a second greeting is noticed; a yes completes the player's own
	# question (read back from its last line), a no lets it go.
	var talk := func(text: String, who: Dictionary, history: Array) -> Dictionary:
		return ChatBrain.reply({"text": text, "player": who, "hero": hero, "history": history})
	var first := String(ask.call("สวัสดี", hunter).reply)
	var again: Dictionary = talk.call("หวัดดี", hunter, [{"who": "hero", "text": "สวัสดี"}, {"who": "player", "text": first}])
	check(not first.contains("ทักอีกแล้ว") and String(again.reply).contains("ทักอีกแล้ว 555 มีอะไรให้ช่วยไหม"), "a second greeting in a row is noticed (%s / %s)" % [first, again.reply])
	var offered: Array = [{"who": "hero", "text": "ไปไหนดี"}, {"who": "player", "text": "เลเวลคุณไปทุ่งหญ้าเลย อยากให้พาไปสนามไหนไหม?"}]
	var yes: Dictionary = talk.call("ได้เลยครับ", hunter, offered)
	check(String(yes.action) == "join_party" and String(yes.reply) == "งั้นไปกัน!", "a yes after the party question joins (%s)" % [yes])
	check(String(talk.call("ได้", seller, offered).action) == "none", "a keeper still keeps its stall")
	check(String(talk.call("ไม่เอา", hunter, offered).action) == "none" and ChatBrain.NO.has(String(talk.call("ไม่เอา", hunter, offered).reply)), "a no lets it go")
	check(String(talk.call("ไปปาร์ตี้กันไหม", hunter, offered).action) == "join_party", "a longer line after a question is read as itself")
	var stall_offer: Array = [{"who": "hero", "text": "ตี้ไหม"}, {"who": "player", "text": ChatBrain.BUSY_STALL[0]}]
	check(String(talk.call("โอเค", seller, stall_offer).action) == "open_stall", "a yes after the stall offer opens the stall")
	var help_offer: Array = [{"who": "hero", "text": "หวัดดี"}, {"who": "player", "text": ChatBrain.GREET_AGAIN}]
	check(String(talk.call("เอาสิ", hunter, help_offer).reply) == ChatBrain.HELP_READY, "a yes after 'anything I can help with' asks for the question")
	var lv_q: Array = [{"who": "hero", "text": "ดีจ้า"}, {"who": "player", "text": "สวัสดีจ้า! แล้วคุณเลเวลเท่าไหร่แล้ว?"}]
	check(String(talk.call("25 แล้ว", hunter, lv_q).reply).contains("Lv.25") and String(talk.call("9", hunter, lv_q).reply).contains("Lv.9"), "a level answered is compared with the player's own")
	check(ChatBrain.short_answer("ได้เลยครับ") == "yes" and ChatBrain.short_answer("โอเคๆ") == "yes" and ChatBrain.short_answer("ไม่ล่ะ") == "no" and ChatBrain.short_answer("ได้ไหม") == "" and ChatBrain.short_answer("เอาของมาขายไหม") == "", "short answers are read, questions are not")
	# Personality by play style: the same line, another tone.
	var hard := hunter.duplicate()
	hard["style"] = "ขาโหด"
	var chill := hunter.duplicate()
	chill["style"] = "เล่นชิลล์"
	var hard_hi := String(ask.call("สวัสดี", hard).reply)
	var chill_hi := String(ask.call("สวัสดี", chill).reply)
	check(hard_hi != chill_hi and ChatBrain.TONE_GREET.hardcore.any(func(g): return hard_hi.contains(g)) and ChatBrain.TONE_GREET.casual.any(func(g): return chill_hi.contains(g)), "a hardcore and a casual player greet differently (%s / %s)" % [hard_hi, chill_hi])
	check(String(ask.call("เลเวลเท่าไหร่", hard).reply).contains("ลุย"), "a hardcore player talks in numbers and ลุย")
	var newbie := hunter.duplicate()
	newbie["level"] = 5
	check(ChatBrain.tone_of(newbie) == "newbie" and ChatBrain.TONE_GREET.newbie.any(func(g): return String(ask.call("สวัสดี", newbie).reply).contains(g)), "a newcomer is humble")
	check(ChatBrain.tone_of(seller) == "stall" and ChatBrain.TONE_GREET.stall.any(func(g): return String(ask.call("สวัสดี", seller).reply).contains(g)), "a keeper pitches its wares")
	var owl := hunter.duplicate()
	owl["style"] = "สายนอนดึก"
	var sleepy := 0
	var awake := 0
	for n in 40:
		var who := owl.duplicate()
		who["name"] = "Owl%d" % n
		var late := String(ChatBrain.reply({"text": "อากาศดีจัง", "player": who, "hero": hero, "history": [], "hour": 1}).reply)
		var day := String(ChatBrain.reply({"text": "อากาศดีจัง", "player": who, "hero": hero, "history": [], "hour": 14}).reply)
		if ChatBrain.SUFFIX.night_late.any(func(x): return late.contains(x)):
			sleepy += 1
		if ChatBrain.SUFFIX.night_late.any(func(x): return day.contains(x)):
			awake += 1
	check(sleepy > 0 and awake == 0, "a night owl is sleepy late at night, not by day (%d/%d)" % [sleepy, awake])
	# Questions back: on some plain answers, never on orders.
	var asked := 0
	var ordered := 0
	for n in 60:
		var who := hunter.duplicate()
		who["name"] = "Hunter%d" % n
		if String(ask.call("อากาศดีจัง", who).reply).ends_with("?"):
			asked += 1
		for line in ["ไปปาร์ตี้กันไหม", "บาย ไปก่อนนะ", "โง่"]:
			var out: Dictionary = ask.call(line, who)
			if String(out.reply).ends_with("?") or String(out.reply).ends_with("ไหม"):
				ordered += 1
	check(asked >= 8 and asked <= 30, "about 30%% of plain answers ask back (%d of 60)" % asked)
	check(ordered == 0, "orders and deflections never ask back (%d)" % ordered)
	# Explaining the game, and the new intents.
	var plus := String(ask.call("ตีบวกยังไง", hunter).reply)
	check(plus.contains("+6") and plus.contains("+%d" % ItemData.MAX_PLUS) and plus.contains("50%"), "how to enhance mentions the safe + and the odds (%s)" % plus)
	var events := String(ask.call("อีเวนต์มีตอนไหน", hunter).reply)
	check(events.contains(WorldEvents.NAME_EXP) and events.contains("19:00-21:00") and events.contains(WorldEvents.NAME_BOSS) and events.contains("19:30"), "events are explained with their times (%s)" % events)
	check(String(ask.call("กิลด์เข้ายังไง", hunter).reply).contains("Lv.%d" % Game.GUILD_LEVEL), "how to join a guild names the level")
	check(String(ask.call("ฝากขายทำไง", hunter).reply).contains("1.5"), "how stalls work names the consignment bonus")
	check(String(ask.call("ดาวคืออะไร", hunter).reply).contains("★") and String(ask.call("ปาร์ตี้ทำยังไง", hunter).reply).contains("ตามมา"), "stars and parties are explained")
	check(String(ask.call("ทำยังไงดี", hunter).reply) == ChatBrain.HELP_ANY, "a how without a topic lists them")
	for text in ChatBrain.HELP_TOPICS.map(func(e): return ChatBrain.help_text(String(e[0]))):
		check(String(text).length() <= 150, "an explanation fits the bubble (%d: %s)" % [String(text).length(), text])
	check(String(ask.call("อยู่ไหน", hunter).reply).contains("ป่าเงาม่วง"), "where are you names the place")
	check(String(ask.call("ตอนนี้อยู่ที่ไหน", seller).reply).contains("ร้าน"), "a keeper is at its stall")
	check(String(ask.call("มาหาหน่อย", hunter).reply).contains("ป่าเงาม่วง") and String(ask.call("มาหาหน่อย", hunter).action) == "none", "come here: meet where it really is (no promise to come)")
	check(String(ask.call("มาเจอกันหน่อย เทรดของ", seller).action) == "open_stall", "come and trade with a keeper opens its stall")
	var rude: Dictionary = ask.call("โง่จัง", hunter)
	check(ChatBrain.RUDE.has(String(rude.reply)) and String(rude.action) == "none", "rudeness is deflected politely (%s)" % rude.reply)
	check(ChatBrain.THANKS_PARTY.any(func(x): return String(ask.call("ขอบคุณที่พาไปนะ", mate).reply).begins_with(x)), "thanks for the party is answered as such (%s)" % ask.call("ขอบคุณที่พาไปนะ", mate).reply)
	check(ChatBrain.HOWRU.any(func(x): return String(ask.call("เป็นยังไงบ้าง", hunter).reply).contains(x)), "how are you is small talk, not a how-to")
	check(String(ask.call("บาย ไปก่อนนะ", mate).action) == "leave_party" and String(ask.call("ไปปาร์ตี้กันไหม", hunter).action) == "join_party", "orders still act as before")
	# Long lines are cut before they leave.
	chat.submit("ก".repeat(500), {"index": target, "channel": "direct"})
	check(String((fake.sent[-1] as Dictionary).text).length() == 200, "a long line is cut to 200 characters")
	_follow_ups(chat, target)
	_one_talk()
	_held_whole()
	_finish()


## The world chat's "แล้วบอสล่ะ" goes to the player who answered last; a new subject does not.
func _follow_ups(chat: AiChat, target: int) -> void:
	var first := chat._next_speaker("ยมโลกเข้ายังไง")
	check(first >= 0 and chat._next_speaker("แล้วบอสล่ะ") == first and chat._next_speaker("มันดรอปอะไร") == first, "a follow-up is answered by the same player")
	var other := String(WorldPlayers.entry(target).name)
	check(chat._next_speaker("%s มันอยู่ไหน" % other) == target, "unless it names another")
	chat._clock += AiChat.FOLLOW_TIME + 1.0
	check(chat._next_speaker("แล้วบอสล่ะ") == chat.responder("แล้วบอสล่ะ"), "nor after a long while")


## Every conversation is one written talk said in its order: its lines answer each other
## about the same thing, name the one they are said to, and hold nobody to two plans.
func _one_talk() -> void:
	var t := 1798719600.0 # New Year's Eve 2026, 19:20 in Thailand: a week into the world
	WorldPresence.clock_offset = t - WorldPlayers.now()
	WorldPresence.chat_clock_override = 5000.0
	ChatThreads.reset()
	var online: Array = []
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t)
		if bool(s.online):
			online.append(s)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var names: Array = online.map(func(o): return String(o.name))
	var topics := {}
	var sizes := {}
	var made := 0
	var named := 0
	var promised := {}
	for n in 400:
		WorldPresence.chat_clock_override += 9.0
		var people: Array = []
		while people.size() < 5:
			var s: Dictionary = online[rng.randi() % online.size()]
			if not people.has(s):
				people.append(s)
		var channel: String = ["world", "world", "world", "guild", "party"][n % 5]
		var lines := ChatThreads.make(channel, people, rng, {"online": online.size(), "names": names})
		if lines.is_empty():
			continue
		made += 1
		var topic := String(lines[0].topic)
		topics[topic] = int(topics.get(topic, 0)) + 1
		var talk := {}
		for one in ChatTalks.of(topic):
			if String(one.id) == String(lines[0].talk):
				talk = one
		check(not talk.is_empty(), "the conversation is a written one (%s %s)" % [topic, lines[0].talk])
		var at := -1
		var speakers := {}
		for k in lines.size():
			var line: Dictionary = lines[k]
			speakers[int(line.who)] = true
			line["pick"] = 0
			check(String(line.topic) == topic and String(line.talk) == String(lines[0].talk), "its lines share their subject (%s)" % topic)
			# Each line stands in the talk after the one before it.
			var from := at + 1
			while from < talk.lines.size() and not (talk.lines[from].say as Array).has(line.raw[0]):
				from += 1
			check(from < talk.lines.size(), "and its order (%s)" % line.raw[0])
			at = from
			if k > 0:
				check(int(line.who) != int(lines[k - 1].who), "nobody answers himself (%s)" % line.raw[0])
			for k2 in line.options.size():
				if String(line.raw[k2]).contains("%to") and not String(line.raw[k2]).contains("%tonext") and not String(line.raw[k2]).contains("%tostat") and not String(line.raw[k2]).contains("%toskill"):
					named += 1
					check(int(line.to) >= 0 and String(line.options[k2]).contains(String(people[int(line.to)].name)), "a line names the one it is said to (%s)" % line.options[k2])
		sizes[speakers.size()] = int(sizes.get(speakers.size(), 0)) + 1
		ChatThreads.note(lines, people)
		for line in lines:
			var plan := ChatThreads.plan_of(String(line.raw[0]))
			var i := int(people[int(line.who)].index)
			var before: Dictionary = promised.get(i, {})
			if plan == "":
				continue
			check(before.is_empty() or String(before.plan) == plan or WorldPresence.chat_clock_override - float(before.at) > ChatThreads.PLAN_KEEP, "a player keeps to its plan (%s)" % line.raw[0])
			promised[i] = {"plan": plan, "at": WorldPresence.chat_clock_override}
	print("ai_chat_test: %d conversations, %d subjects, speakers %s, %d lines by name, %d plans" % [made, topics.size(), sizes, named, promised.size()])
	check(made >= 200 and topics.size() >= 18, "many conversations on many subjects (%d, %d)" % [made, topics.size()])
	check(int(sizes.get(2, 0)) > 0 and int(sizes.get(3, 0)) > 0, "of two people and of more (%s)" % sizes)
	check(named >= 100, "people are spoken to by name (%d)" % named)
	# The same person talks the same way, at any hour; the world has every way of talking.
	var kinds := {}
	for s in online:
		kinds[ChatThreads.persona(s)] = true
		check(ChatThreads.persona(s) == ChatThreads.persona({"name": s.name}) and ChatMind.voice_of({"name": s.name}) == ChatMind.VOICES[ChatThreads.persona(s)], "%s has one way of talking" % s.name)
	check(kinds.size() == ChatThreads.PERSONAS.size(), "every way of talking is heard (%s)" % [kinds.keys()])
	ChatThreads.reset()


## In the chat itself a conversation comes whole, close together and with nothing between its
## lines; with no room left under the rate cap it is not begun.
func _held_whole() -> void:
	var t := 1798719600.0
	WorldPresence.chat_clock_override = 20000.0
	var said: Array = []
	var hear := func(who: String, text: String, _c: Color): said.append([WorldPresence.chat_clock_override, who, text])
	Game.world_chat.connect(hear)
	Game.channel_chat.connect(func(_ch: String, who: String, text: String, _c: Color): said.append([WorldPresence.chat_clock_override, who, text]))
	var presence := WorldPresence.new()
	for i in WorldPlayers.size():
		var s := WorldPlayers.state(i, t)
		if bool(s.online):
			presence._online.append(s)
	var talks: Array = []
	var seen := 0
	for n in 4 * 60 * 14:
		WorldPresence.chat_clock_override += 0.25
		var before := said.size()
		presence.chat_tick(0.25)
		if presence._talk_n > seen:
			seen = presence._talk_n
			var rest: Array = presence._queue.filter(func(q): return int(q.get("talk", 0)) == seen)
			if not rest.is_empty() and said.size() > before:
				talks.append({"from": before, "lines": [String(said[before][2])] + rest.map(func(q): return String(q.options[0]))})
	var whole := 0
	var cut := 0
	for talk in talks:
		if int(talk.from) + talk.lines.size() > said.size():
			continue
		whole += 1
		for k in talk.lines.size():
			var heard: Array = said[int(talk.from) + k]
			if String(heard[2]) != String(talk.lines[k]):
				cut += 1
				check(false, "line %d of a conversation comes next (%s, heard %s)" % [k + 1, talk.lines[k], heard[2]])
				break
			if k > 0:
				check(float(heard[0]) - float(said[int(talk.from) + k - 1][0]) <= 20.0, "close behind the one before (%s)" % heard[2])
	check(whole >= 20, "conversations are held in the chat (%d)" % whole)
	print("ai_chat_test: %d lines in 14 minutes, %d conversations whole, %d cut" % [said.size(), whole, cut])
	# No room: nothing is begun.
	presence._queue.clear()
	presence._posted.clear()
	for k in WorldPresence.RATE_CAP - 1:
		presence._posted.append(WorldPresence.chat_clock_override)
	var had := said.size()
	var people := presence._online.slice(0, 5)
	for k in 20:
		check(not presence._start_thread("world", people), "no conversation is begun without room for all of it")
	check(said.size() == had and presence._queue.is_empty(), "and none of it is said")
	presence.free()
	WorldPresence.chat_clock_override = -1.0


func _finish() -> void:
	print("AI CHAT: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAILED", checks, failures])
	get_tree().quit(1 if failures > 0 else 0)
