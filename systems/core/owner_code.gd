class_name OwnerCode
extends RefCounted
## The game owner's code, typed once in the chat box (AiChat.submit): "TOON-XXXX-XXXX-XXXX-XXXX",
## each X a letter or 2-9 (hosting/worker/desk.mjs OWNER_CODE). `find` picks it out of a typed
## line, so that the line is sent to nobody; what is found is never written to a log or kept.

const SPACES := "[\\s\\x{200b}-\\x{200d}\\x{2060}\\x{feff}\\x{00a0}\\x{00ad}]"
## What phones and copied texts make of a hyphen.
const DASHES := "[\\x{2010}-\\x{2015}\\x{2212}\\x{fe58}\\x{fe63}\\x{ff0d}_]"
## The code itself, spaces taken out.
const EXACT := "TOON(-[A-Z2-9]{4}){4}"
## A slip of the finger in it (a letter too many or too few, 0 for O): as secret as the code.
const NEARLY := "TOON(-+[A-Z0-9]{2,6}){3,5}"
## The code without its hyphens: words may look like that ("toon tale very good game"), so
## only with a digit in it or typed in capitals.
const BARE := "(?<![A-Z0-9])TOON[ -]*([A-Z2-9]{4})[ -]*([A-Z2-9]{4})[ -]*([A-Z2-9]{4})[ -]*([A-Z2-9]{4})(?![A-Z0-9])"


## The code in `text` as the server hashes it (upper case, no spaces), "" when there is none.
## A mistyped one is given back as it is: the server refuses it.
static func find(text: String) -> String:
	var line := _re(DASHES).sub(text, "-", true)
	var tight := _re(SPACES).sub(line, "", true).to_upper()
	for pattern: String in [EXACT, NEARLY]:
		var hit := _re(pattern).search(tight)
		if hit != null:
			return hit.get_string(0)
	var loose := _re(SPACES + "+").sub(line, " ", true)
	var bare := _re(BARE).search(loose.to_upper())
	if bare == null:
		return ""
	var typed := loose.substr(bare.get_start(0), bare.get_end(0) - bare.get_start(0))
	if _re("[2-9]").search(typed) == null and typed != typed.to_upper():
		return ""
	return "TOON-%s-%s-%s-%s" % [bare.get_string(1), bare.get_string(2), bare.get_string(3), bare.get_string(4)]


static func _re(pattern: String) -> RegEx:
	return RegEx.create_from_string(pattern)


## What the player is told of LeagueRounds.claim's answer.
static func answer(result: Dictionary) -> String:
	if bool(result.get("ok", false)):
		return "ตั้งบัญชีนี้เป็นเจ้าของเกมแล้ว เปิดรอบพิเศษได้ที่หน้าสงครามกิลด์"
	match String(result.get("code", "")):
		"not_authenticated":
			return "ยังไม่ได้เข้าสู่ระบบบัญชีออนไลน์ เข้าสู่ระบบก่อน แล้วพิมพ์รหัสอีกครั้ง"
		"already_claimed":
			return "รหัสนี้ถูกใช้ไปแล้ว เกมนี้มีเจ้าของแล้ว"
		"wrong_code":
			return "รหัสไม่ถูกต้อง ตรวจตัวอักษรแล้วพิมพ์ใหม่อีกครั้ง (ข้อความนี้ไม่ได้ส่งถึงใคร)"
		"too_many_requests":
			return "ลองรหัสบ่อยเกินไป รอสัก 1 ชั่วโมงแล้วพิมพ์ใหม่"
		"offline":
			return "เชื่อมต่อเซิร์ฟเวอร์ไม่ได้ ตรวจอินเทอร์เน็ตแล้วพิมพ์รหัสอีกครั้ง"
	return "เซิร์ฟเวอร์ยังไม่พร้อม ลองพิมพ์รหัสใหม่อีกครั้งภายหลัง"
