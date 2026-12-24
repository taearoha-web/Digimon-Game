extends Node
## Every letter the game writes is in the fonts it brings along. A browser lends the page no
## font, so a letter none of them has is an empty box there, while a computer that runs the game
## from the editor quietly borrows it from its own fonts and nobody notices.
##   godot --headless --path . res://tests/integration/font_letters_test.tscn
const FONTS := ["body_font", "bold_font", "heading_font"]
const DIRS := ["characters", "combat", "data", "scenes", "systems", "ui", "world"]
## What phones type most: in the chat, a name or a guild's notice it is a face, not an empty box.
const TYPED := "😂🤣😍🥰😊😭😘😅😁😢😆😉😎😱😡🙂☺❤💕💖💙⭐☹✌☝"
## Letters without a shape.
const SHAPELESS := "\u200b\u200c\u200d\ufeff"
var failures: Array[String] = []
var checks := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		printerr("FAIL: ", message)


## The letters of a font and of the fallbacks in the game's own files (not the system's).
func _letters(font: Font) -> Dictionary:
	var out := {}
	if font is SystemFont:
		return out
	if font is FontVariation:
		out.merge(_letters((font as FontVariation).base_font))
	elif font is FontFile:
		for letter in (font as FontFile).get_supported_chars():
			out[letter] = true
	for other in font.fallbacks:
		out.merge(_letters(other))
	return out


func _files(dir: String, out: PackedStringArray) -> void:
	for sub in DirAccess.get_directories_at(dir):
		_files(dir.path_join(sub), out)
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() in ["gd", "tscn", "json"]:
			out.append(dir.path_join(file))


## Whether place `at` of a line of code is inside a text (and not in a comment).
func _in_text(line: String, at: int) -> bool:
	var quote := ""
	var i := 0
	while i < at:
		var c := line[i]
		if quote != "":
			if c == "\\":
				i += 1
			elif c == quote:
				quote = ""
		elif c == "\"" or c == "'":
			quote = c
		elif c == "#":
			return false
		i += 1
	return quote != ""


func _ready() -> void:
	var common := {}
	for id: String in FONTS:
		var letters := _letters(load("res://ui/theme/fonts/%s.tres" % id))
		check(letters.size() > 700 and letters.has("ก") and letters.has("★"), "%s has its letters (%d)" % [id, letters.size()])
		var boxes := ""
		for i in TYPED.length():
			boxes += TYPED[i] if not letters.has(TYPED[i]) else ""
		check(boxes == "", "%s has what phones type (%s)" % [id, boxes])
		if common.is_empty():
			common = letters
		else:
			for letter in common.keys():
				if not letters.has(letter):
					common.erase(letter)
	var known := ""
	for letter: String in common:
		if letter.unicode_at(0) > 126:
			known += "\\x{%x}" % letter.unicode_at(0)
	var strange := RegEx.create_from_string("[^\\x{0}-\\x{7e}%s]" % known)
	check(strange.is_valid() and strange.search("A ก ★ 「 」 ♛ ⚑ ↔") == null and strange.search("ก🐉") != null, "the search finds a letter no font has")
	var files := PackedStringArray()
	for dir: String in DIRS:
		_files("res://" + dir, files)
	check(files.size() > 400, "it reads the game's files (%d)" % files.size())
	for path in files:
		var text := FileAccess.get_file_as_string(path)
		var bad := {}
		for found in strange.search_all(text):
			var from := text.rfind("\n", found.get_start()) + 1
			var letter := found.get_string()
			if letter in SHAPELESS:
				continue
			if path.ends_with(".gd") and not _in_text(text.substr(from, found.get_start() - from + 1), found.get_start() - from):
				continue
			bad[letter] = text.count("\n", 0, from) + 1
		check(bad.is_empty(), "%s writes letters no font has: %s" % [path, bad])
	print("font_letters_test: %d checks, %d failures" % [checks, failures.size()])
	get_tree().quit(1 if not failures.is_empty() else 0)
