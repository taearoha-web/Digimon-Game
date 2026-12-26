class_name ChatItems
extends RefCounted
## Reads which thing of the game a typed line asks to buy (ChatTrade answers it). Nothing
## is guessed: a line that names something no table knows comes back with `ask` set, and
## somebody asks which one is meant instead of offering another thing.
##
## The names are the game's own: every potion, jewel and material (ItemData), every piece
## of gear of every tier, class and slot (ItemData.NAMES, StarGearData, DivineGearData,
## SetGearData, Star350Gear, Star500Gear, ChaturGear, DragonGearData, the wings), the
## mounts, pets, costumes and skill books; beside them the words that narrow a request: a
## slot, a weapon's kind, a class, a set, a grade, a level, stars and a +.
##
## How a line is read (parse): cleaned (prep), its numbers taken out (_numbers), then cut
## into known words (_cut: the cut that explains the most letters with the fewest words, on
## letters without tone marks, so "เพชรมวง" reads as เพชรม่วง; a word never begins or ends
## inside a Thai syllable or an English word, so the "ยา" of "อยากได้" is no potion). The
## letters no word explains stay beside the words around them: a part of a name ("เขากวาง",
## "ดาบราชันเพลิง") or a slip of the finger finds the name (_resolve), anything else asks.
##
## A request: {label, kind ("jewel" / "potion": ids; "equip": slot, bases, class, family,
## names, stars, rarity, set, plus, level; "any": any = several requests; "mount", "pet",
## "costume", "book", "special": id, things no stall sells), count, budget, text} and, when
## it is not plain, ask: "which" (choices: the names it may mean) or "none" (the game has no
## such thing; choices: what it has instead).

## Words that make a line a buy request by themselves.
const STRONG := ["หาซื้อ", "อยากซื้อ", "จะซื้อ", "ขอซื้อ", "รับซื้อ", "ตามซื้อ", "ตั้งซื้อ", "ซื้อ", "มีใครขาย", "ใครขาย", "ใครมีขาย", "มีคนขาย", "คนขาย", "หาคนขาย", "ใครปล่อย",
	"มีใครปล่อย", "ใครมีปล่อย", "ใครแบ่งขาย", "ใครมีแบ่งขาย", "ใครลงขาย", "ใครวางขาย", "ใครตั้งขาย", "มีขาย", "ร้านไหนขาย", "ร้านไหนมี", "แผงไหนมี", "แผงไหนขาย", "ขอแบ่งซื้อ", "wtb", "wanttobuy", "buy", "buying", "lf", "lookingfor", "needtobuy"]
## Words that do only when a thing of the game follows ("หา", "มี" and "รับ": opening the line).
const WEAK := ["อยากได้", "ต้องการ", "ใครมี", "ใครพอมี", "พอมี", "มีใครพอมี", "มีใครมี", "ตามหา", "กำลังหา", "มองหา", "หา", "มี", "รับ", "ขอแบ่ง", "อยากหา", "need", "want"]
const OPENING := ["หา", "มี", "รับ", "need", "want"]
## Everyday words of buying: with a thing no table knows they are small talk ("ไปซื้อข้าว").
const EVERYDAY := ["ซื้อ", "จะซื้อ", "buy", "มีขาย", "คนขาย", "มีคนขาย"]
## A line saying one of these buys nothing: it sells, tells, refuses or asks how.
const NOT_BUYING := ["แหวนแต่งงาน", "แหวนหมั้น", "ไม่ซื้อ", "ไม่อยากซื้อ", "ไม่อยากได้", "ไม่ต้องการ", "ไม่ได้หา", "ไม่ได้ซื้อ", "ไม่หา", "เลิกหา", "เลิกซื้อ", "หยุดหา", "ไม่ขาย", "ไม่มีใครขาย", "ไม่มีคนขาย", "ไม่เห็นใครขาย", "ไม่ต้องซื้อ",
	"ซื้อมา", "ซื้อแล้ว", "ซื้อไปแล้ว", "ซื้อไป", "เพิ่งซื้อ", "เคยซื้อ", "ได้แล้ว", "ได้มา", "หาได้แล้ว", "หาเจอแล้ว", "ขายไป", "ขายแล้ว", "ขายได้", "ขายหมด", "ขายดี",
	"ใครซื้อ", "ใครจะซื้อ", "ใครอยากซื้อ", "ใครอยากได้", "ใครต้องการ", "ใครรับซื้อ", "ใครสนใจ", "สนใจ", "ใครเอา", "ใครหา", "ซื้อไหม", "ซื้อมั้ย", "เอาไหม", "เอามั้ย", "รับไหม", "รับมั้ย", "อยากได้ไหม", "อยากได้มั้ย", "wts", "selling", "ขายถูก",
	"ซื้ออะไร", "ซื้อขาย", "ควรซื้อ", "น่าซื้อ", "ซื้อดีไหม", "ดีไหม", "ดีมั้ย", "ดีกว่า", "คุ้มไหม", "คุ้มมั้ย", "เก็บเงินซื้อ", "เก็บทองซื้อ", "เก็บตังซื้อ", "เงินซื้อ", "ตังซื้อ", "แล้วบ้าง", "แล้วยัง", "หรือยัง", "รึยัง", "ทำไม"]
## With a weak word these ask how a thing is got (ChatMind answers that).
const ASKING := ["ดรอป", "ยังไง", "ทำไง", "วิธี", "ฟาร์ม", "ที่ไหน", "ตรงไหน", "จากไหน", "คืออะไร", "ใช้ทำอะไร", "อะไรดี", "แล้ว", "drop", "farm", "where", "how"]
## People, places and talk: after a weak word and before any thing, the line looks for them.
const PEOPLE := ["ปาร์ตี้", "ปาตี้", "ตี้", "party", "pt", "เพื่อน", "คนช่วย", "คนไป", "คน", "กิลด์", "กิล", "guild", "ทีม", "แฟน", "สมาชิก", "ฮีล", "ฮีลเลอร์", "แทงค์", "แทงก์", "ตัวช่วย", "เวลา", "เวล", "ว่าง", "เขาวงกต", "บอส", "boss",
	"มอน", "แมพ", "แมป", "เควส", "เควสต์", "เรื่อง", "คำตอบ", "ที่เก็บเวล", "แต้ม", "คะแนน", "ดวล", "มุก", "เพลง", "ลิงก์", "ลิงค์", "ดิส", "กำลังใจ", "ความรัก", "ใจ", "ตัง", "เงิน", "ทอง", "เลเวล"]
## What a thing is for: what follows is not asked for ("หาแก่นเทพไปทำแหวน").
const PURPOSE := ["ไปทำ", "ไว้ทำ", "มาทำ", "จะทำ", "จะได้ทำ", "ทำ", "ไปตี", "ไว้ตี", "มาตี", "จะตี", "ตีบวก", "ไปหลอม", "ไว้หลอม", "มาหลอม", "จะหลอม", "หลอม", "ไว้อัป", "ไปอัป", "มาอัป", "อัป", "ไปใส่กับ", "ใส่กับ", "ไว้ใส่กับ", "ไปแลก", "ไว้แลก", "มาแลก", "แทน", "ไปลง", "ไว้ลง", "ไปฟาร์ม", "ไว้ฟาร์ม"]
const SEPARATORS := ["กับ", "และ", "หรือ", "แล้วก็", "and", "or"]
## Talk that says nothing about the thing (left out).
const FILLERS := ["เหลือ", "เหลืออยู่", "ครับ", "คับ", "ค้าบ", "คร้าบ", "งับ", "ค่ะ", "คะ", "ค่า", "จ้า", "จ้ะ", "จ๊ะ", "จ๋า", "นะ", "น้า", "นะครับ", "นะคะ", "หน่อย", "ที", "ด้วย", "ด่วน", "ด่วนๆ", "บ้าง", "มั่ง", "ไหม", "มั้ย", "มั๊ย", "ไม๊", "ป่าว", "ปะ", "ป่ะ", "เปล่า", "หรือเปล่า", "รึเปล่า", "หรือป่าว", "รึป่าว",
	"อ่ะ", "อะ", "อ่า", "เลย", "มาก", "มากๆ", "มากเลย", "จัง", "จริงๆ", "สุดๆ", "ๆ", "ใคร", "ใครก็ได้", "มีใคร", "ใครมี", "มีไหม", "มีมั้ย", "มีบ้างไหม", "มี", "ขาย", "ปล่อย", "ปล่อยไหม", "แบ่ง", "ตอนนี้", "วันนี้", "อยู่", "ที่", "ของ", "ให้", "สัก", "ซัก", "ราคา", "ราคาดี", "ราคาถูก", "ถูกๆ", "ถูก", "แพงก็ได้", "เท่าไหร่ก็ได้", "เท่าไหร่", "เท่าไร",
	"เอา", "ไป", "มา", "ไว้", "ใส่", "ใช้", "กิน", "ตุน", "เยอะ", "เยอะๆ", "ทักมา", "ทัก", "ทักได้", "ทักแชท", "กระซิบมา", "กระซิบ", "ติดต่อ", "พร้อมจ่าย", "จ่ายหนัก", "ไม่เกี่ยงราคา", "ไม่เกี่ยง", "ไม่จำกัด", "ไม่อั้น", "รับ", "หา", "อีก", "เพิ่ม", "ก่อน", "เดี๋ยว", "หมด", "ช่วย", "ผม", "เรา", "ฉัน", "หนู", "พี่", "เพื่อน", "ทุกคน", "ท่านใด", "ท่านไหน", "คนไหน",
	"อัน", "ชิ้น", "เม็ด", "ขวด", "ลูก", "เล่ม", "คู่", "วง", "เส้น", "ใบ", "กล่อง", "ตัว", "อันนึง", "หนึ่ง", "นึง", "เดียว", "หลาย", "หลายๆ", "ดี", "ดีๆ", "สวย", "สวยๆ", "เท่", "เท่ๆ", "แรง", "แรงๆ", "เทพๆ", "โหดๆ", "เจ๋งๆ", "ระดับ", "เกรด", "แบบ", "ขั้น", "ขึ้นไป", "อย่างน้อย", "เป็นต้นไป", "สำหรับ", "เฉพาะ", "ก็ได้", "ก็", "แหละ", "ล่ะ", "ละ", "โว้ย", "เว้ย", "วะ", "ว่ะ", "ฮะ", "ฮับ", "อ้ะ", "โอเค", "อยาก", "ได้", "ต้องการ", "ซื้อ", "หาอยู่", "ร้าน", "แผง", "ตลาด", "ในตลาด", "หมู่บ้าน", "ยาก", "ยาว", "ยาม", "พยายาม", "ขนาด", "ขนม", "ภูเขา", "เขาว่า", "เขาบอก", "พวกเขา", "ให้เขา", "เสื้อผ้า", "ช่างตีเหล็ก", "น้อง", "พี่ๆ", "สวัสดี", "ดีครับ", "หวัดดี", "ถ้ามี", "ใครพอมี", "พอมี", "พอจะมี", "พอ", "จะ", "รบกวน", "ขอ", "ชั้น", "คุณภาพ", "ใหม่", "มือสอง", "แต่", "เก่า", "พัง", "พอดี", "เงินพร้อม", "ทองพร้อม", "งบ", "จ่าย", "ทอง", "เหรียญ",
	"pls", "plz", "please", "now", "asap", "any", "anyone", "someone", "a", "an", "the", "some", "for", "me", "to", "i", "have", "got", "pc", "pcs", "ea", "x", "hi", "hello", "good", "cheap", "sell", "sale", "price"]
const QUESTION := ["ไหม", "มั้ย", "มั๊ย", "ไม๊", "ป่าว", "ปะ", "ป่ะ", "เปล่า", "บ้าง", "หรือเปล่า", "รึเปล่า", "หรือป่าว", "รึป่าว", "ปล่อยไหม", "มีไหม", "มีมั้ย", "มีบ้างไหม", "มั่ง"]
## Common slips read as the right word before anything else.
const SLIPS := [["เกร็ด", "เกล็ด"], ["เพรช", "เพชร"], ["เพ็ชร", "เพชร"], ["เเ", "แ"], ["ํา", "ำ"], ["ชื้อ", "ซื้อ"], ["ซื้ิอ", "ซื้อ"], ["จตุระเทพ", "จตุรเทพ"], ["จตุเทพ", "จตุรเทพ"], ["จัตุรเทพ", "จตุรเทพ"], ["เทวะลัย", "เทวาลัย"], ["แหวณ", "แหวน"], ["สล้อย", "สร้อย"], ["ส้อย", "สร้อย"], ["ลองเท้า", "รองเท้า"], ["เคออส", "ชาออส"], ["คาออส", "ชาออส"], ["เชาออส", "ชาออส"], ["กริฟฟอน", "กริฟฟิน"], ["กรีฟฟิน", "กริฟฟิน"], ["กริฟิน", "กริฟฟิน"], ["ปีค", "ปีก"], ["อัพ", "อัป"], ["_", " "]]

const HP_ALL := ["hp_s", "hp_m", "hp_l", "hp_xl", "hp_war", "hp_xxl", "hp_god"]
const MP_ALL := ["mp_s", "mp_m", "mp_l", "mp_xl", "mp_xxl"]
## Short names of goods players use: [words, kind, ids, label]. Several ids with the last
## field true: any of them will do ("ยาเลือด"); false: the line must say which.
const GOODS := [
	[["ยาแดง", "ยาเลือด", "ยาhp", "ยาเอชพี", "hppotion", "hppot", "โพชั่นแดง", "โพชั่นเลือด", "ยาฮีล", "น้ำแดง", "redpotion", "redpot"], "potion", HP_ALL, "ยาเลือด", true],
	[["ยาฟ้า", "ยามานา", "ยาmp", "ยาเอ็มพี", "mppotion", "mppot", "manapotion", "manapot", "โพชั่นฟ้า", "โพชั่นมานา", "ยาน้ำเงิน", "น้ำฟ้า", "bluepotion", "bluepot"], "potion", MP_ALL, "ยามานา", true],
	[["ยา", "potion", "potions", "โพชั่น", "pot", "pots"], "potion", ["hp_s", "hp_m", "hp_l", "hp_xl", "hp_war", "hp_xxl", "hp_god", "mp_s", "mp_m", "mp_l", "mp_xl", "mp_xxl"], "ยา", true],
	[["ยามหาเทพ", "ยาเลือดมหาเทพ", "ยาแดงมหาเทพ", "มหาเทพ", "godpotion", "godpot"], "potion", ["hp_god"], "", true],
	[["ยาสงคราม", "ยาแดงสงคราม"], "potion", ["hp_war"], "", true],
	[["ยาแดงเล็ก"], "potion", ["hp_s"], "", true], [["ยาแดงกลาง"], "potion", ["hp_m"], "", true], [["ยาแดงใหญ่"], "potion", ["hp_l"], "", true],
	[["ยาแดงยักษ์"], "potion", ["hp_xl"], "", true], [["ยาแดงเทพ"], "potion", ["hp_xxl"], "", true],
	[["ยาฟ้าเล็ก"], "potion", ["mp_s"], "", true], [["ยาฟ้ากลาง"], "potion", ["mp_m"], "", true], [["ยาฟ้าใหญ่"], "potion", ["mp_l"], "", true],
	[["ยาฟ้ายักษ์"], "potion", ["mp_xl"], "", true], [["ยาฟ้าเทพ"], "potion", ["mp_xxl"], "", true],
	[["ยาเล็ก"], "potion", ["hp_s", "mp_s"], "ยาขนาดเล็ก", true], [["ยากลาง"], "potion", ["hp_m", "mp_m"], "ยาขนาดกลาง", true], [["ยาใหญ่"], "potion", ["hp_l", "mp_l"], "ยาขนาดใหญ่", true],
	[["ยายักษ์"], "potion", ["hp_xl", "mp_xl"], "ยายักษ์", true], [["ยาเทพ"], "potion", ["hp_xxl", "mp_xxl"], "ยาเทพ", false],
	[["ยาexp", "ยาเอ็กซ์พี", "ยาฮาโลวีน", "น้ำยาฮาโลวีน"], "potion", ["halloween"], "", true], [["ลูกอม", "แคนดี้", "candy"], "potion", ["candy"], "", true],
	[["ใบวาร์ป", "ใบวาป", "ใบกลับเมือง", "สกอลวาร์ป", "ม้วนวาร์ป", "ม้วนกลับเมือง", "townscroll", "scroll"], "potion", ["town_scroll"], "", true],
	[["เพชรม่วง", "ม่วง", "purple"], "jewel", ["purple"], "", true], [["เพชรชมพู", "ชมพู", "pink"], "jewel", ["pink"], "", true],
	[["ชาออส", "เพชรเหลือง", "เพชรทอง", "chaos"], "jewel", ["chaos"], "", true],
	[["เพชร", "หินตีบวก", "เพชรตีบวก", "ของตีบวก", "jewel", "jewels", "gem"], "jewel", ["purple", "pink", "chaos"], "เพชรตีบวก", true],
	[["แก่นเทพ", "แก่นเซต", "แก่นหลอมเซต", "หลอมเซต", "setcore"], "jewel", ["set_core"], "", true],
	[["แก่นเทวา", "แก่น500", "heavencore"], "jewel", ["heaven_core"], "", true],
	[["แก่นอาชีพ", "แก่นจตุรเทพ", "แก่นอาชีพจตุรเทพ", "แก่นจตุ", "chaturcore"], "jewel", ["chatur_core"], "", true],
	[["แก่น", "core", "cores"], "jewel", ["set_core", "heaven_core", "chatur_core"], "แก่น", false],
	[["เขี้ยวหมาป่า", "เขี้ยวหมา", "wolffang", "fang"], "jewel", ["wolf_fang"], "", true], [["เขี้ยว"], "jewel", ["wolf_fang", "wk5_1"], "เขี้ยว", false],
	[["เขากวาง", "stagantler", "antler"], "jewel", ["stag_antler"], "", true], [["เขาม้า", "เขาม้าดำ", "darksteedhorn"], "jewel", ["dark_steed_horn"], "", true],
	[["เขา", "horn"], "jewel", ["dark_steed_horn", "stag_antler"], "เขา", false],
	[["ขนกริฟฟิน", "ปีกกริฟฟิน", "ขนปีก", "griffinplume", "plume"], "jewel", ["griffin_plume"], "", true],
	[["ขน", "feathers"], "jewel", ["feather", "griffin_plume"], "ขน", false],
	[["เกล็ดมังกร", "dragonscale"], "jewel", ["drake_scale", "dragon_scale"], "เกล็ดมังกร", false], [["เกล็ดเพลิง", "เกล็ดไฟ", "drakescale"], "jewel", ["drake_scale"], "", true],
	[["เกล็ดโบราณ"], "jewel", ["dragon_scale"], "", true], [["เกล็ดบัว", "เกล็ดดารา", "lotusscale"], "jewel", ["lotus_scale"], "", true],
	[["เกล็ด", "scale", "scales"], "jewel", ["drake_scale", "lotus_scale", "dragon_scale"], "เกล็ด", false],
	[["ลูกแก้ว", "ลูกแก้วจิ้งจอกเก้าหาง", "foxorb", "orb"], "jewel", ["fox_orb"], "", true],
	[["ไข่มังกร", "ไข่มังกรฟ้า", "dragonegg"], "jewel", ["sky_dragon_egg"], "", true], [["ไข่", "egg"], "jewel", ["sky_dragon_egg", "wk2_4"], "ไข่", false],
	[["กล่องเทพมังกร", "กล่องมังกร", "กล่องสมบัติ", "dragonchest"], "jewel", ["dragon_chest"], "", true],
	[["ชิ้นส่วนมังกรหยก", "ชิ้นส่วนชุดมังกรหยก", "ชิ้นส่วนมังกร"], "jewel", ["dragon_fragment"], "", true],
	[["ชิ้นส่วน"], "jewel", ["dragon_fragment", "xm_piece"], "ชิ้นส่วนชุด", false],
	[["ของทำมอนท์", "ของมอนท์", "วัตถุดิบมอนท์", "ของทำสัตว์ขี่", "ของสัตว์ขี่", "วัตถุดิบสัตว์ขี่", "วัตถุดิบทำสัตว์ขี่", "วัตถุดิบทำมอนท์"], "jewel", ["wolf_fang", "stag_antler", "griffin_plume", "drake_scale"], "วัตถุดิบสัตว์ขี่", true],
]
## Slot words and weapon words: [words, slot, bases].
const PIECES := [
	[["ปีก", "wing", "wings", "ผ้าคลุม"], "wings", []],
	[["ดาบ", "sword", "swords"], "weapon", ["sword"]], [["หอก", "spear", "lance"], "weapon", ["spear"]],
	[["มีดคู่", "มีด", "dagger", "daggers"], "weapon", ["dagger"]], [["ธนู", "bow"], "weapon", ["bow"]],
	[["คทาราชัน", "scepter"], "weapon", ["scepter"]], [["คทา", "ไม้เท้า", "staff", "wand"], "weapon", ["staff", "wand", "scepter"]],
	[["โคม", "โคมวิญญาณ", "ตะเกียง", "lantern"], "weapon", ["lantern"]], [["พิณ", "lute"], "weapon", ["lute"]],
	[["สนับมือ", "สนับ", "นวม", "ผ้าพันมือ", "knuckle", "knuckles", "duster", "wraps", "gloves"], "weapon", ["wraps"]],
	[["ร่มเวทย์", "ร่มเวท", "ร่ม", "umbrella", "parasol"], "weapon", ["umbrella"]], [["โล่", "shield", "greatshield"], "weapon", ["greatshield"]],
	[["ปืนคู่", "ปืน", "gun", "guns", "pistol", "pistols"], "weapon", ["pistol"]], [["ค้อนกลไก", "ค้อน", "hammer"], "weapon", ["hammer"]],
	[["ใบจันทร์คู่", "ใบจันทร์", "จันทร์คู่", "crescent", "crescents"], "weapon", ["crescent"]],
	[["อาวุธ", "weapon", "weapons"], "weapon", []], [["เกราะ", "เสื้อเกราะ", "ชุดเกราะ", "เสื้อ", "armor", "armour"], "armor", []],
	[["หมวก", "มงกุฎ", "มงกุฏ", "helm", "helmet", "crown"], "helm", []], [["รองเท้า", "boots", "boot", "shoes"], "boots", []],
	[["แหวน", "ring", "rings"], "ring", []], [["สร้อย", "สร้อยคอ", "จี้", "amulet", "necklace"], "amulet", []],
]
## Words that name a set or a tier: [words, constraint].
const SETS := [
	[["จตุรเทพ", "ชุดจตุรเทพ", "จตุร", "chatur"], {"family": "chatur"}], [["เทวาลัย", "ชุดเทวาลัย", "heaven"], {"family": "heaven"}],
	[["มังกรฟ้า", "ชุดมังกรฟ้า"], {"family": "sky"}], [["เทพมังกร", "ชุดเทพมังกร", "dragongod"], {"family": "dragon"}],
	[["เซต", "ชุดเซต", "ชิ้นเซต", "ของเซต", "เซ็ต", "ชุดเซ็ต", "set", "setpiece"], {"family": "setgear"}],
	[["ชุดเทพ", "ชุดเทพประจำอาชีพ", "ชุดประจำอาชีพ", "divine"], {"family": "divine"}],
	[["อรุณพฤกษา"], {"family": "star50"}], [["ผลึกคราม"], {"family": "star100"}], [["ราชันนภา"], {"family": "star150"}], [["สุริยคราส"], {"family": "star200"}],
	[["เทพนิยาย", "แห่งเทพนิยาย", "mythic"], {"rarity": 4}], [["ในตำนาน", "แห่งตำนาน", "ตำนาน", "legendary", "legend"], {"rarity": 3}],
	[["หายาก", "ล้ำค่า", "แรร์", "rare"], {"rarity": 2}], [["ชั้นดี"], {"rarity": 1}], [["ธรรมดา", "common"], {"rarity": 0}],
	[["สีแดง"], {"rarity": 4}], [["สีม่วง"], {"rarity": 3}], [["สีเหลือง", "สีทอง"], {"rarity": 2}], [["สีฟ้า"], {"rarity": 1}],
]
const CLASS_WORDS := {"warrior": ["สายดาบ", "นักดาบ", "นักรบ", "warrior"], "archer": ["สายธนู", "นักธนู", "อาเชอร์", "archer"], "mage": ["นักเวทย์", "นักเวท", "สายเวทย์", "สายเวท", "จอมเวท", "จอมเวทย์", "เมจ", "mage"],
	"priest": ["นักบวช", "พระ", "ฮีลเลอร์", "priest"], "summoner": ["ผู้เรียกอสูร", "ซัมมอน", "ซัมมอนเนอร์", "สายโคม", "summoner"], "lancer": ["นักหอก", "สายหอก", "lancer"], "defender": ["สายโล่", "แทงค์", "แทงก์", "defender"],
	"assassin": ["นักฆ่า", "แอสซาซิน", "สายมีด", "assassin"], "darklord": ["ดาร์กลอร์ด", "ดาร์คลอร์ด", "ดาร์ก", "darklord"], "bard": ["นักดนตรี", "บาร์ด", "สายพิณ", "bard"], "muaythai": ["นักมวยประเจียด", "นักมวย", "มวยไทย", "มวย", "สายมวย", "muaythai"],
	"gunslinger": ["นักแม่นปืน", "มือปืน", "นักปืน", "กันสลิงเกอร์", "กันเนอร์", "สายปืน", "gunslinger"], "lunar": ["เทพธิดาจันทรา", "เทพจันทรา", "เทพจันทร์", "ลูน่า", "ลูนาร์", "สายจันทร์", "lunar"],
	"mechanic": ["ช่างกล", "สายช่าง", "อาชีพช่าง", "เมคานิค", "แมคคานิค", "สายค้อน", "ช่าง", "mechanic"], "parasol": ["จอมเวทย์ร่ม", "จอมเวทร่ม", "นักร่ม", "สายร่ม", "อาชีพร่ม", "parasolmage"]}
## Words for gear of any slot: with a class, a grade, a level or stars they are a request
## ("ชุดนักดาบ", "อุปกรณ์ Lv.60"), alone they are asked back.
const SUITS := ["ชุด", "อุปกรณ์", "ไอเทม", "ของสวมใส่", "gear", "equipment"]
## Words for things no stall may sell that are not in any table by that name.
const SPECIALS := [[["มอนท์", "เมาท์", "สัตว์ขี่", "พาหนะ", "mount", "mounts"], "mount", "", "สัตว์ขี่"], [["สัตว์เลี้ยง", "เพ็ท", "เพท", "pet", "pets"], "pet", "", "สัตว์เลี้ยง"],
	[["คอสตูม", "costume", "ชุดคอสตูม"], "costume", "", "คอสตูม"], [["ปีกตำนาน", "ปีกตำนานแห่งกิลด์", "ปีกกิลด์"], "legend", "", "ปีกตำนานแห่งกิลด์"],
	[["ตำราสกิล", "ตำรา", "หนังสือสกิล", "สมุดสกิล", "skillbook", "book"], "book", "", "ตำราสกิล"]]
## Families in the order they are offered when a line may mean several.
const FAMILY_ORDER := ["chatur", "heaven", "sky", "dragon", "setgear", "divine", "star200", "star150", "star100", "star50", "starwing", "wings", "tier"]
const FAMILY_TAGS := {"chatur": "จตุรเทพ", "heaven": "เทวาลัย", "sky": "มังกรฟ้า", "dragon": "เทพมังกร", "setgear": "ชุดเซต", "divine": "ชุดเทพ", "star50": "อรุณพฤกษา", "star100": "ผลึกคราม", "star150": "ราชันนภา", "star200": "สุริยคราส"}
const FAMILY_STARS := {"chatur": 500, "heaven": 500, "sky": 350, "dragon": 300, "setgear": 250, "divine": 200, "star50": 50, "star100": 100, "star150": 150, "star200": 200, "starwing": 100, "wings": 0, "tier": 0}
const STAR_STEPS := [50, 100, 150, 200, 250, 300, 350, 500]
const BASE_WORD := {"sword": "ดาบ", "spear": "หอก", "dagger": "มีดคู่", "bow": "ธนู", "scepter": "คทาราชัน", "staff": "คทา", "wand": "คทา", "lantern": "โคม", "lute": "พิณ", "wraps": "สนับมือ", "umbrella": "ร่มเวทย์", "greatshield": "โล่", "pistol": "ปืนคู่", "hammer": "ค้อน", "crescent": "ใบจันทร์คู่"}
## Letters that hang on the one before them, and vowels written before theirs.
const TAILS := "ะาำิีึืุูๅ"
const LEADS := "เแโใไ"
const MAX_CHOICES := 3
## A word this short must be typed with its own tone marks and stand clear of unknown letters.
const SHORT := 4
## Thai words of the game that begin or stand for everyday ones ("ยาว", "เขาบอก", "ปีกไก่"):
## in everyday talk, with unknown letters glued to them, they name nothing.
const SLIPPERY := ["ยา", "เขา", "ขน", "ไข่", "ปีก", "เสื้อ", "ร่ม", "มีด", "โคม", "ปืน", "ค้อน", "นวม", "จี้", "หมวก", "รองเท้า", "หนังสือ"]

## Every named thing: {name, skel, kind, id} and for gear {slot, base, cls, family, tier}.
static var _entries: Array[Dictionary] = []
## The goods among them, and the gear by its slot and by its set.
static var _goods: Array = []
static var _by_slot := {}
static var _by_family := {}
static var _by_name := {}
## The pieces a set of words allows (pieces), once worked out.
static var _pieces := {}
## Spaceless word without tone marks -> {t (what it is), word, ...}.
static var _words := {}
## The first letter of a word -> the lengths words starting with it have, longest first.
static var _lengths := {}
static var _rx := {}


# --- The names -----------------------------------------------------------------------------

## Builds the tables once (some 1,500 names; a few milliseconds, at the first request).
static func ensure() -> void:
	if not _words.is_empty():
		return
	for w in STRONG:
		_word(w, {"t": "buy"})
	for w in WEAK:
		_word(w, {"t": "weak"})
	for w in NOT_BUYING:
		_word(w, {"t": "no"})
	for w in ASKING:
		_word(w, {"t": "asking"})
	for w in PEOPLE:
		_word(w, {"t": "people"})
	for w in PURPOSE:
		_word(w, {"t": "purpose"})
	for w in SEPARATORS:
		_word(w, {"t": "sep"})
	# The table's own words before the full names (a short name players use may be one).
	for g in GOODS:
		var ids: Array = g[2]
		var label := String(g[3]) if String(g[3]) != "" else _goods_name(String(g[1]), String(ids[0]))
		for w in g[0]:
			_word(w, {"t": "goods", "kind": g[1], "ids": ids, "label": label, "open": g[4], "head": ids.size() > 1})
	for p in PIECES:
		for w in p[0]:
			_word(w, {"t": "piece", "slot": p[1], "bases": p[2]})
	for s in SETS:
		for w in s[0]:
			_word(w, {"t": "set", "with": s[1]})
	for cls in CLASS_WORDS:
		for w in CLASS_WORDS[cls]:
			_word(w, {"t": "class", "class": cls})
	for w in SUITS:
		_word(w, {"t": "suit"})
	for s in SPECIALS:
		for w in s[0]:
			_word(w, {"t": "special", "kind": s[1], "id": s[2], "label": s[3]})
	_build_goods()
	_build_gear()
	for n in ItemData.SET_NAMES.size():
		if String(ItemData.SET_NAMES[n]) != "":
			_word(String(ItemData.SET_NAMES[n]), {"t": "set", "with": {"set": "set%d" % n}, "set_name": String(ItemData.SET_NAMES[n])})
	for w in FILLERS:
		_word(w, {"t": "fill"})
	for key in _lengths:
		(_lengths[key] as Array).sort_custom(func(a, b): return int(a) > int(b))


static func _goods_name(kind: String, id: String) -> String:
	return String((ItemData.POTIONS if kind == "potion" else ItemData.JEWELS)[id].name)


static func _build_goods() -> void:
	for id in ItemData.POTIONS:
		_goods_entry("potion", String(id))
	for id in ItemData.JEWELS:
		_goods_entry("jewel", String(id))
	for id in MountData.ALL:
		_thing("mount", String(id), String(MountData.info(id).name))
	for id in PetData.PETS:
		_thing("pet", String(id), String(PetData.PETS[id].name))
	for id in RewardShop.COSTUMES:
		_thing("costume", String(id), String(RewardShop.COSTUMES[id].name))
	for cls in ClassData.IDS:
		for s in SkillBook.stages(cls):
			var name := SkillBook.name_of({"id": s.id})
			_thing("book", String(s.id), name)
			_word(name.replace("ตำรา ", "สกิล"), {"t": "special", "kind": "book", "id": String(s.id), "label": name})


static func _goods_entry(kind: String, id: String) -> void:
	var name := _goods_name(kind, id)
	_entries.append({"name": name, "kind": kind, "id": id})
	_goods.append(_entries[-1])
	_word(name, {"t": "goods", "kind": kind, "ids": [id], "label": name, "open": true, "head": false})
	if not id.begins_with("wk"):
		_word(id.replace("_", ""), {"t": "goods", "kind": kind, "ids": [id], "label": name, "open": true, "head": false})


static func _thing(kind: String, id: String, name: String) -> void:
	_entries.append({"name": name, "kind": kind, "id": id})
	_word(name, {"t": "special", "kind": kind, "id": id, "label": name})


static func _build_gear() -> void:
	var kinds := {}
	for cls in ClassData.IDS:
		var c := String(cls)
		var base := ItemData.base_for("weapon", cls)
		kinds[base] = c
		for stars in StarGearData.TIERS:
			for slot in SetBonus.SLOTS:
				_gear(StarGearData.item_name(slot, c, stars), slot, base, c, "star%d" % stars)
			_set_word(StarGearData.set_label(c, stars), c, "star%d" % stars)
		for slot in SetBonus.SLOTS:
			_gear(DivineGearData.item_name(c, slot), slot, base, c, "divine")
			_gear(SetGearData.item_name(c, slot), slot, base, c, "setgear")
			_gear(Star350Gear.item_name(c, slot), slot, base, c, "sky")
		for slot in Star500Gear.SLOTS:
			_gear(Star500Gear.item_name(c, slot), slot, base, c, "heaven")
			_gear(ChaturGear.item_name(c, slot), slot, base, c, "chatur")
		_gear(DragonGearData.weapon_name(c), "weapon", base, c, "dragon")
		_gear(DragonGearData.wing_name(c), "wings", base, c, "dragon")
		_gear(StarWingData.item_name(c), "wings", base, c, "starwing")
		_gear(String(ItemData.WING_INFO[c].name), "wings", base, c, "wings")
		_set_word(DivineGearData.set_label(c), c, "divine")
		_set_word(SetGearData.set_label(c), c, "setgear")
		_set_word(Star350Gear.set_label(c), c, "sky")
		_set_word(Star500Gear.set_label(c), c, "heaven")
		_set_word(ChaturGear.set_label(c), c, "chatur")
	for base in ItemData.NAMES:
		var slot := String(base) if ItemData.SLOTS.has(String(base)) else "weapon"
		for n in (ItemData.NAMES[base] as Array).size():
			_gear(String(ItemData.NAMES[base][n]), slot, String(base), String(kinds.get(base, "")) if slot == "weapon" else "", "tier", n)


static func _gear(name: String, slot: String, base: String, cls: String, family: String, tier := -1) -> void:
	_entries.append({"name": name, "kind": "equip", "slot": slot, "base": base if slot == "weapon" else slot, "cls": cls, "family": family, "tier": tier})
	var e: Dictionary = _entries[-1]
	for pair in [[_by_slot, slot], [_by_family, family], [_by_name, name]]:
		if not (pair[0] as Dictionary).has(pair[1]):
			pair[0][pair[1]] = []
		(pair[0][pair[1]] as Array).append(e)
	_word(name, {"t": "gear", "at": _entries.size() - 1})


static func _set_word(label: String, cls: String, family: String) -> void:
	_word(label, {"t": "set", "with": {"family": family, "class": cls}, "set_name": label})


## Adds word `text` (the first meaning of a word stays).
static func _word(text: String, what: Dictionary) -> void:
	var plain := text.to_lower().replace(" ", "").replace(".", "")
	var key := skeleton(plain)
	if key == "" or _words.has(key):
		return
	what["word"] = plain
	what["short"] = plain.length() <= SHORT or key.length() <= 3
	what["latin"] = _latin(key[0])
	_words[key] = what
	var first := key[0]
	if not _lengths.has(first):
		_lengths[first] = []
	if not (_lengths[first] as Array).has(key.length()):
		(_lengths[first] as Array).append(key.length())


## The piece of gear called `name` ({} when there is none).
static func entry_named(name: String) -> Dictionary:
	ensure()
	var w: Dictionary = _words.get(skeleton(name.to_lower().replace(" ", "")), {})
	return _entries[int(w.at)] if String(w.get("t", "")) == "gear" else {}


## `s` without its tone marks (a hurried typist leaves them out).
static func skeleton(s: String) -> String:
	for m in ChatLexicon.MARKS:
		s = s.replace(m, "")
	return s


static func _latin(ch: String) -> bool:
	return ch >= "a" and ch <= "z"


static func _re(pattern: String) -> RegEx:
	if not _rx.has(pattern):
		var r := RegEx.new()
		r.compile(pattern)
		_rx[pattern] = r
	return _rx[pattern]


# --- Reading a line ------------------------------------------------------------------------

## The line cleaned up: lower case, no invisible marks, Thai digits as 0-9, the common slips.
static func prep(text: String) -> String:
	var s := text.to_lower().strip_edges()
	for ch in ["​", "‌", "‍", "﻿", "\"", "'", "“", "”"]:
		s = s.replace(ch, "")
	for pair in SLIPS:
		s = s.replace(String(pair[0]), String(pair[1]))
	if _re("[๐-๙]").search(s) != null:
		for d in 10:
			s = s.replace(String.chr(0x0E50 + d), str(d))
	return s


## Takes the numbers of `s` out into `out` (plus, level, stars, budget, count, bare); the
## line without them.
static func _numbers(s: String, out: Dictionary) -> String:
	if _re("\\d").search(s) == null:
		return s
	var rules := [
		["plus", "(?:\\+|บวก)\\s*(\\d{1,2})(?!\\d)(\\s*ขึ้นไป|\\s*\\+)?"],
		["stars", "(?:★|⭐|ดาว|stars?)\\s*(\\d{2,3})(?!\\d)"], ["stars", "(\\d{2,3})\\s*(?:★|⭐|ดาว(?!น)|stars?)"],
		["level", "(?:lvl?\\.?|level|เลเวล|เวล|เลเว่ล)\\s*(\\d{1,3})(?!\\d)"],
		["budget", "(?:ไม่เกิน|งบ|ให้|ราคา|ละ|จ่าย|@)\\s*(\\d[\\d,]*(?:\\.\\d+)?)\\s*(k|m|พัน|หมื่น|แสน|ล้าน)?\\s*(?:ทอง|เหรียญ|โกลด์|gold|g\\b)?"],
		["budget", "(\\d[\\d,]*(?:\\.\\d+)?)\\s*(k|m|พัน|หมื่น|แสน|ล้าน)\\s*(?:ทอง|เหรียญ|โกลด์|gold)?"], ["budget", "(\\d[\\d,]*)()\\s*(?:ทอง|เหรียญ|โกลด์|gold)"],
		["count", "(\\d{1,4})\\s*(?:เม็ด|ขวด|ชิ้น|อัน|ลูก|ใบ|เล่ม|กล่อง|แก่น|คู่|วง|เส้น|ตัว|pcs?|ea|x\\b)"], ["count", "\\bx\\s*(\\d{1,4})"],
		["bare", "(\\d{1,4})"]]
	for r in rules:
		var m := _re(String(r[1])).search(s)
		if m == null:
			continue
		var key := String(r[0])
		if not out.has(key):
			out[key] = int(m.get_string(1).replace(",", ""))
			if key == "plus" and m.get_string(2) != "":
				out["plus_min"] = true
			if key == "budget":
				out[key] = int(float(m.get_string(1).replace(",", "")) * float({"k": 1000, "พัน": 1000, "m": 1000000, "หมื่น": 10000, "แสน": 100000, "ล้าน": 1000000}.get(m.get_string(2), 1)))
		s = s.substr(0, m.get_start()) + " " + s.substr(m.get_end())
	return s


## `s` cut into words: [{t, ...the word's meaning, from, to, gap (a space before it)}] in
## order, unknown letters as {t: "?", text (without tone marks), gap, tail (a space after)}.
static func _cut(s: String) -> Array[Dictionary]:
	ensure()
	# The letters without spaces, points and tone marks; where a space stood; the marks kept.
	var letters := PackedStringArray()
	var full := PackedStringArray()
	var gaps := PackedByteArray()
	var gap := 1
	for ch in s:
		if ch in ChatLexicon.MARKS:
			if not full.is_empty():
				full[full.size() - 1] += ch
			continue
		var u := ch.unicode_at(0)
		if u == 0x0E46 or ch == "ฯ":
			gap = 1
			continue
		if u < 48 or (u > 57 and u < 97) or (u > 122 and u < 0x0E01) or u > 0x0E5B:
			gap = 2 if ch in [",", "/", "&"] and not letters.is_empty() else maxi(gap, 1)
			continue
		letters.append(ch)
		full.append(ch)
		gaps.append(gap)
		gap = 0
	var n := letters.size()
	var line := "".join(letters)
	# best[i]: how well the letters from i on are explained; pick[i]: the word taken at i.
	var best := PackedInt32Array()
	best.resize(n + 1)
	var pick := PackedInt32Array()
	pick.resize(n + 1)
	for i in range(n - 1, -1, -1):
		best[i] = best[i + 1]
		var ch := letters[i]
		if not _lengths.has(ch) or (gaps[i] == 0 and i > 0 and letters[i - 1] in LEADS):
			continue
		var latin := _latin(ch)
		if latin and gaps[i] == 0 and i > 0 and _latin(letters[i - 1]):
			continue
		for size in _lengths[ch]:
			var to: int = i + int(size)
			if to > n:
				continue
			var score := best[to] + int(size) * 10 - 4
			if score <= best[i]:
				continue
			var key := line.substr(i, size)
			if not _words.has(key):
				continue
			if to < n and gaps[to] == 0 and (letters[to] in TAILS or (latin and _latin(letters[to]))):
				continue
			if bool(_words[key].short) and "".join(full.slice(i, to)) != String(_words[key].word):
				continue
			best[i] = score
			pick[i] = size
	var out: Array[Dictionary] = []
	var at := 0
	while at < n:
		if gaps[at] == 2:
			out.append({"t": "sep", "gap": true})
		if pick[at] > 0:
			var w: Dictionary = (_words[line.substr(at, pick[at])] as Dictionary).duplicate()
			w["gap"] = gaps[at] > 0
			w["key"] = line.substr(at, pick[at])
			out.append(w)
			at += pick[at]
			continue
		var from := at
		while at < n and pick[at] == 0 and (at == from or gaps[at] == 0):
			at += 1
		out.append({"t": "?", "text": line.substr(from, at - from), "raw": "".join(full.slice(from, at)), "gap": gaps[from] > 0, "tail": at >= n or gaps[at] > 0})
	return out


## `words` with a short word that is only a piece of a longer unknown one ("ยา" + "ม") put
## back into it.
static func _whole(words: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for k in words.size():
		var w := words[k]
		if bool(w.get("short", false)) and String(w.t) in ["goods", "piece", "special", "class"]:
			var before := not out.is_empty() and String(out[-1].t) == "?" and not bool(w.gap)
			var after := k + 1 < words.size() and String(words[k + 1].t) == "?" and not bool(words[k + 1].gap) and String(words[k + 1].text).length() == 1
			if before or after:
				w = {"t": "?", "text": String(w.key), "raw": String(w.word), "gap": bool(w.gap), "tail": k + 1 >= words.size() or bool(words[k + 1].gap)}
		if String(w.t) == "?" and not out.is_empty() and String(out[-1].t) == "?" and not bool(w.gap):
			out[-1].text = String(out[-1].text) + String(w.text)
			out[-1].raw = String(out[-1].raw) + String(w.raw)
			out[-1].tail = w.tail
			continue
		out.append(w)
	return out


## What a line asks to buy (see the top), or {} when it is not a buy request. `context`:
## a buy talk is open, so "แล้วเพชรชมพูล่ะ" asks for that too, and a name alone does.
static func parse(text: String, context := false) -> Dictionary:
	# Goods of the past festival are nobody's to sell: ChatBrain says so.
	if ChatBrain.KRATHONG.any(func(w): return text.contains(String(w))):
		return {}
	var numbers := {}
	var s := _numbers(prep(text), numbers)
	if s == "":
		return {}
	var words := _whole(_cut(s))
	var strong := false
	# A word of buying that can only mean the game's trade: what follows is a thing's name.
	var firm := false
	var weak := ""
	var thing := false
	var opened := false
	var asks := text.contains("?")
	var sells := false
	var asking := false
	var people := false
	for w in words:
		var word := String(w.get("word", ""))
		match String(w.t):
			"no":
				return {}
			"buy":
				strong = true
				firm = firm or not EVERYDAY.has(word)
				opened = true
			"weak":
				if weak == "" and (not OPENING.has(word) or not opened):
					weak = word
			"asking":
				asking = true
				if word == "แล้ว" and thing and not firm:
					return {}  # "ซื้อเพชรม่วงมาแล้ว": bought already.
			"people":
				people = people or (weak != "" and not thing)
			"goods", "piece", "gear", "special", "set":
				thing = true
				opened = true
			"fill":
				asks = asks or QUESTION.has(word)
				sells = sells or word == "ขาย"
			"?":
				opened = true
	# "ขาย…ไหม" asks a seller; "มี…ไหม" too, a bare "มี…" tells.
	if sells and not strong:
		if not asks or numbers.has("budget"):
			return {}
		strong = true
	if weak == "มี" and not strong and not asks:
		return {}
	if not strong and weak == "" and not context:
		return {}
	if not strong and (asking or people):
		return {}
	var out := _things(words, numbers, strong, firm)
	if out.is_empty():
		return {}
	if (out.get("choices", ["-"]) as Array).is_empty() and String(out.kind) == "unknown" and words.any(func(w): return String(w.get("word", "")) == "อยากซื้อ"):
		return {}  # "อยากซื้อบ้าน": no thing of the game.
	out["text"] = text
	return out


## The things the cut line names, with its numbers, as one request ({} for none).
static func _things(words: Array[Dictionary], numbers: Dictionary, strong: bool, firm: bool) -> Dictionary:
	var parts: Array[Dictionary] = []
	var part := _new_part()
	var last := {}
	for w in words:
		var kind := String(w.t)
		var glued := not bool(w.gap)
		match kind:
			"purpose":
				if _named(part) or not parts.is_empty():
					break
			"sep":
				if _named(part):
					parts.append(part)
					part = _new_part()
			"goods":
				if _named(part) and (part.has("goods") or part.has("slot") or part.has("special")):
					parts.append(part)
					part = _new_part()
				part["goods"] = w
			"special":
				if not _named(part):
					part["special"] = w
			"piece":
				if part.has("slot") or part.has("goods") or part.has("special"):
					parts.append(part)
					part = _new_part()
				part["slot"] = String(w.slot)
				part["bases"] = w.bases
				part["piece_word"] = String(w.word)
			"gear":
				if part.has("slot") or part.has("goods") or part.has("special"):
					parts.append(part)
					part = _new_part()
				var e: Dictionary = _entries[int(w.at)]
				part["slot"] = String(e.slot)
				part["bases"] = []
				part["names"] = [String(e.name)]
			"set":
				if part.has("goods") or part.has("special"):
					continue
				for key in w["with"]:
					part[key] = w["with"][key]
				if w.has("set_name"):
					part["set_name"] = String(w.set_name)
			"class":
				part["class"] = String(w["class"])
			"suit":
				part["suit"] = String(w.word)
			"?":
				# Unknown letters belong to the thing they stand by ("เพชรดำ", "เพชร ดำ").
				if String(last.get("t", "")) in ["goods", "piece", "gear", "set", "class", "special"]:
					(part.unknown as Array).append({"text": w.text, "raw": w.raw, "glued": glued, "after": last})
				elif not _named(part) and parts.is_empty():
					(part.unknown as Array).append({"text": w.text, "raw": w.raw, "glued": not bool(w.tail), "after": {}})
		last = w
	if _named(part) or (parts.is_empty() and not (part.unknown as Array).is_empty()):
		parts.append(part)
	elif parts.is_empty() and firm and part.has("suit") and not (part.has("rarity") or part.has("class") or numbers.has("level") or numbers.has("stars") or STAR_STEPS.has(int(numbers.get("bare", 0)))):
		return {"kind": "unknown", "label": String(part.suit), "ask": "which", "choices": ["ชุดจตุรเทพ", "ชุดเทวาลัย", "ชุดมังกรฟ้า"]}
	elif parts.is_empty() and strong and (part.has("rarity") or part.has("class") or numbers.has("level") or numbers.has("stars") or part.has("suit")):
		# "ของสายธนู", "ของเทพนิยาย": any piece of that class, of that grade.
		part["slot"] = ""
		parts.append(part)
	# "แหวนกับสร้อยเทวาลัย": the set, the class and the grade are for both.
	for k in range(parts.size() - 2, -1, -1):
		if parts[k].has("slot") and not parts[k].has("names") and not parts[k].has("family"):
			for key in ["family", "class", "rarity", "set"]:
				if parts[k + 1].has("slot") and parts[k + 1].has(key) and not parts[k].has(key):
					parts[k][key] = parts[k + 1][key]
	var reqs: Array[Dictionary] = []
	for p in parts:
		var r := _resolve(p, numbers, strong, firm)
		if not r.is_empty():
			reqs.append(r)
	if reqs.is_empty():
		return {}
	var out: Dictionary = reqs[0]
	if reqs.size() > 1:
		# Jewels or potions together stay one kind; a part nobody knows is asked about first.
		for r in reqs:
			if r.has("ask"):
				return _with_numbers(r, numbers)
		var same := reqs.all(func(r): return String(r.kind) == String(out.kind) and r.has("ids"))
		var label := "กับ".join(PackedStringArray(reqs.map(func(r): return String(r.label))))
		if same:
			var ids: Array = []
			for r in reqs:
				for id in r.ids:
					if not ids.has(id):
						ids.append(id)
			out = {"kind": String(out.kind), "ids": ids, "label": label, "each": reqs}
		else:
			out = {"kind": "any", "any": reqs, "label": label}
	return _with_numbers(out, numbers)


static func _new_part() -> Dictionary:
	return {"unknown": []}


static func _named(part: Dictionary) -> bool:
	return part.has("goods") or part.has("slot") or part.has("special") or part.has("family") or part.has("set")


static func _with_numbers(req: Dictionary, numbers: Dictionary) -> Dictionary:
	req["level"] = int(req.get("level", 0))
	if numbers.has("budget"):
		req["budget"] = int(numbers.budget)
	if numbers.has("count"):
		req["count"] = int(numbers.count)
	elif numbers.has("bare") and String(req.get("kind", "")) in ["jewel", "potion"]:
		req["count"] = int(numbers.bare)
	return req


## One named thing as a request (see the top); {} when the letters name nothing.
static func _resolve(part: Dictionary, numbers: Dictionary, strong: bool, firm: bool) -> Dictionary:
	var unknown: Array = part.unknown
	if part.has("special"):
		return {"kind": String(part.special.kind), "id": String(part.special.id), "label": String(part.special.label)}
	if part.has("goods"):
		return _resolve_goods(part.goods, unknown, strong)
	if part.has("slot") or part.has("family") or part.has("set"):
		return _resolve_gear(part, unknown, numbers, strong)
	# No word the tables know: a part of one name, a slip, or nothing of the game.
	var letters := ""
	var raw := ""
	for u in unknown:
		letters += String(u.text)
		raw += String(u.raw)
	if letters.length() < 3:
		return {}
	var hits := _entries_with(letters, _entries)
	if letters.length() < 4:
		# Three letters are found in names that have nothing to do with them ("บ้าน").
		hits = hits.filter(func(e): return _skel(e).begins_with(letters))
	if hits.is_empty():
		hits = _near(letters, _entries)
	if not firm:
		# In everyday talk only (nearly) a whole name counts.
		hits = hits.filter(func(e): return letters.length() * 5 >= skeleton(String(e.name)).length() * 3)
		if hits.is_empty():
			return {}
	if hits.is_empty():
		return {"kind": "unknown", "label": raw, "ask": "which", "unknown": true, "choices": []}
	return _from_entries(hits, raw, numbers, {})


static func _resolve_goods(goods: Dictionary, unknown: Array, strong: bool) -> Dictionary:
	var req := {"kind": String(goods.kind), "ids": (goods.ids as Array).duplicate(), "label": String(goods.label)}
	var pool := _goods
	for u in unknown:
		var letters := String(u.text)
		if (u.after as Dictionary).is_empty():
			# Letters in front: "ดำเพชร" is no name, only glued ones count.
			if bool(u.glued) and letters.length() > 1 and strong:
				return _which(String(u.raw) + String(goods.word), req, goods)
			continue
		if letters.length() < 2 and not (bool(goods.short) and bool(u.glued)):
			continue
		# "เขา" + "กวาง": the names holding both.
		var phrase := skeleton(String(goods.word)) + letters
		var hits := _entries_with(phrase, pool)
		if hits.is_empty() and bool(goods.head):
			hits = pool.filter(func(e): return (goods.ids as Array).has(String(e.id)) and _skel(e).contains(letters) and letters.length() >= 2)
		if hits.is_empty():
			hits = _near(phrase, pool)
		if hits.is_empty() and letters.length() >= 3:
			var other := _entries_with(letters, pool)
			if other.size() == 1 and not bool(u.glued) and not bool(goods.head):
				req.ids.append(String(other[0].id))
				req.label = "%sกับ%s" % [req.label, String(other[0].name)]
				continue
		if not hits.is_empty():
			return _from_entries(hits, String(goods.word) + String(u.raw), {}, {})
		if not bool(goods.head) and not bool(u.glued):
			continue  # A whole name, then talk nobody reads.
		if bool(u.glued) and not strong and _slippery(String(goods.word)):
			return {}  # "ยาม…", "เขาบอก…": another word.
		return _which(String(goods.word) + String(u.raw), req, goods)
	if not bool(goods.open):
		if not strong and String(goods.word) == "เขา":
			return {}
		req["ask"] = "which"
		req["choices"] = _choice_names(String(goods.kind), goods.ids)
	return req


static func _slippery(word: String) -> bool:
	return SLIPPERY.has(word) or (word.length() <= SHORT and word.unicode_at(0) < 128)


static func _which(typed: String, req: Dictionary, goods: Dictionary) -> Dictionary:
	return {"kind": "unknown", "label": typed, "ask": "which", "unknown": true, "choices": _choice_names(String(req.kind), goods.ids) if bool(goods.head) else [String(goods.label)]}


static func _choice_names(kind: String, ids: Array) -> Array:
	return ids.slice(0, MAX_CHOICES).map(func(id): return _goods_name(kind, String(id)))


## Gear: the pieces of the game its words allow, narrowed by the letters no word explained.
static func _resolve_gear(part: Dictionary, unknown: Array, numbers: Dictionary, strong: bool) -> Dictionary:
	var req := {"kind": "equip"}
	for key in ["slot", "bases", "class", "family", "names", "rarity", "set", "set_name"]:
		if part.has(key):
			req[key] = part[key]
	if not req.has("slot"):
		req["slot"] = ""
	if not req.has("bases"):
		req["bases"] = []
	if numbers.has("plus"):
		req["plus"] = int(numbers.plus)
		req["plus_min"] = bool(numbers.get("plus_min", false))
	if numbers.has("stars"):
		req["stars"] = int(numbers.stars)
	if numbers.has("level"):
		req["level"] = int(numbers.level)
	elif numbers.has("bare"):
		# "แหวน 350", "ดาบ 80": the stars of a set, or a level.
		if int(numbers.bare) > 100 and STAR_STEPS.has(int(numbers.bare)):
			req["stars"] = int(numbers.bare)
		elif int(numbers.bare) >= 10 and int(numbers.bare) <= 100:
			req["level"] = int(numbers.bare)
	var word := String(part.get("piece_word", ""))
	var pool := pieces(req)
	for u in unknown:
		var letters := String(u.text)
		if letters.length() < 2 and not (word.length() <= SHORT and bool(u.glued)):
			continue
		if (u.after as Dictionary).is_empty():
			if bool(u.glued) and strong and letters.length() > 1:
				return {"kind": "unknown", "label": String(u.raw) + word, "ask": "which", "unknown": true, "choices": _family_choices(req)}
			continue
		if req.has("names"):
			# A whole name, and letters after it: a longer name ("ดาบมังกรเพลิง…") or talk.
			if not bool(u.glued):
				continue
			pool = pieces({"slot": req.slot, "bases": [], "class": req.get("class", "")})
		var hits := _entries_with(letters, pool)
		if hits.is_empty():
			hits = _near_rest(letters, pool)
		if hits.is_empty() and req.has("names"):
			continue
		if hits.is_empty():
			if not strong and bool(u.glued) and _slippery(word) and not letters.begins_with("ที"):
				return {}
			# "แหวนที่มีคริ": a wish about it, no name.
			var said := "แบบนั้น" if letters.begins_with("ที") else ("" if bool(u.glued) else " ") + String(u.raw)
			return {"kind": "unknown", "label": (word if word != "" else "ของ") + said, "ask": "which", "unknown": true, "choices": _family_choices(req)}
		# All the pieces of one set there are: the set's name, not quite spelled.
		var family := String(hits[0].family)
		if hits.size() > 1 and hits.all(func(e): return String(e.family) == family) and hits.size() == pool.filter(func(e): return String(e.family) == family).size():
			req["family"] = family
			pool = hits
			continue
		return _from_entries(hits, word + String(u.raw), numbers, req)
	if pool.is_empty():
		# Nothing in the game is all of that ("แหวนเทพมังกร").
		req["label"] = label_of(req)
		req["ask"] = "none"
		req["choices"] = _family_choices(req)
		return req
	if not strong and word == "เสื้อ" and not req.has("names") and not req.has("family") and not req.has("level"):
		return {}  # "อยากได้เสื้อใหม่".
	if not req.has("names") and pool.size() == 1:
		req["names"] = [String(pool[0].name)]
	req["label"] = label_of(req)
	return req


## The request the entries `hits` stand for: one thing, one set's pieces, or a question
## naming them (at most MAX_CHOICES, one of each family).
static func _from_entries(hits: Array, typed: String, numbers: Dictionary, base: Dictionary) -> Dictionary:
	var kinds := {}
	for e in hits:
		kinds[String(e.kind)] = true
	# The week's pieces come after what is always there.
	if hits.size() > 1 and kinds.size() == 1 and kinds.has("jewel"):
		var usual := hits.filter(func(e): return not String(e.id).begins_with("wk"))
		if not usual.is_empty():
			hits = usual
	var first: Dictionary = hits[0]
	if hits.size() == 1 and String(first.kind) != "equip":
		if String(first.kind) in ["jewel", "potion"]:
			return {"kind": String(first.kind), "ids": [String(first.id)], "label": String(first.name)}
		return {"kind": String(first.kind), "id": String(first.id), "label": String(first.name)}
	var names: Array = hits.map(func(e): return String(e.name))
	if kinds.size() == 1 and kinds.has("equip"):
		var families := {}
		var classes := {}
		for e in hits:
			families[String(e.family)] = true
			classes[String(e.cls)] = true
		if hits.size() == 1 or (families.size() == 1 and classes.size() == 1):
			var req := base.duplicate()
			req["kind"] = "equip"
			req["names"] = names
			req["family"] = String(first.family)
			req["slot"] = String(first.slot) if hits.size() == 1 else String(base.get("slot", ""))
			req["bases"] = base.get("bases", [])
			for key in ["plus", "stars", "level"]:
				if numbers.has(key):
					req[key] = int(numbers[key])
			req["plus_min"] = bool(numbers.get("plus_min", false))
			req["label"] = label_of(req) if hits.size() == 1 else typed
			return req
	var choices: Array = []
	var seen := {}
	hits.sort_custom(func(a, b): return FAMILY_ORDER.find(String(a.get("family", ""))) < FAMILY_ORDER.find(String(b.get("family", ""))))
	for e in hits:
		var key := String(e.get("family", e.name))
		if not seen.has(key) and choices.size() < MAX_CHOICES:
			seen[key] = true
			choices.append(String(e.name))
	for e in hits:
		if choices.size() < mini(MAX_CHOICES, hits.size()) and not choices.has(String(e.name)):
			choices.append(String(e.name))
	return {"kind": "unknown", "label": typed, "ask": "which", "choices": choices}


## The pieces of gear of the game that request `req`'s words allow (its numbers aside, but
## for the stars of a set).
static func pieces(req: Dictionary) -> Array:
	var slot := String(req.get("slot", ""))
	var bases: Array = req.get("bases", [])
	var cls := String(req.get("class", ""))
	var family := String(req.get("family", ""))
	var names: Array = req.get("names", [])
	var stars := int(req.get("stars", 0))
	var tier := int(String(req.get("set", "set-1")).trim_prefix("set")) if req.has("set") else -1
	if not names.is_empty():
		var named: Array = []
		for name in names:
			named.append_array(_by_name.get(String(name), []))
		return _allowed(named, slot, bases, cls, family, stars, tier)
	var key := "%s|%s|%s|%s|%d|%d" % [slot, ",".join(PackedStringArray(bases)), cls, family, stars, tier]
	if not _pieces.has(key):
		if _pieces.size() > 200:
			_pieces.clear()
		var from: Array = _by_slot.get(slot, []) if slot != "" else (_by_family.get(family, []) if family != "" else _entries)
		_pieces[key] = _allowed(from, slot, bases, cls, family, stars, tier)
	return (_pieces[key] as Array).duplicate()


static func _allowed(from: Array, slot: String, bases: Array, cls: String, family: String, stars: int, tier: int) -> Array:
	return from.filter(func(e):
		if String(e.kind) != "equip" or (family != "" and String(e.family) != family) or (slot != "" and String(e.slot) != slot):
			return false
		if not bases.is_empty() and String(e.slot) == "weapon" and not bases.has(String(e.base)):
			return false
		if cls != "" and String(e.cls) != cls and String(e.cls) != "":
			return false
		if tier >= 0 and (int(e.tier) != tier or not ItemData.SET_SLOTS.has(String(e.slot))):
			return false
		return stars == 0 or not STAR_STEPS.has(stars) or int(FAMILY_STARS[String(e.family)]) == stars)


## What there is of a slot, in words, when a line names what nobody knows: the set names.
static func _family_choices(req: Dictionary) -> Array:
	var slot := String(req.get("slot", ""))
	if slot == "":
		return []
	var word := piece_word(req)
	var out: Array = []
	for family in ["chatur", "heaven", "sky", "dragon"]:
		if out.size() >= MAX_CHOICES or family == String(req.get("family", "")):
			continue
		if not pieces({"slot": slot, "bases": req.get("bases", []), "family": family}).is_empty():
			out.append(word + String(FAMILY_TAGS[family]))
	return out


## The word for the slot (or weapon) of request `req`.
static func piece_word(req: Dictionary) -> String:
	var bases: Array = req.get("bases", [])
	if not bases.is_empty():
		return String(BASE_WORD.get(bases[0], "อาวุธ")) if bases.size() == 1 else "คทา"
	return String(ItemData.SLOT_NAMES.get(String(req.get("slot", "")), "ของ"))


## What request `req` asks for, in full words ("+9 ดาบ Lv.80", "แหวนเทวาลัยวายุสวรรค์").
static func label_of(req: Dictionary) -> String:
	var names: Array = req.get("names", [])
	var out := ""
	if names.size() == 1:
		out = String(names[0])
	elif req.has("set_name"):
		out = String(req.set_name) if String(req.get("slot", "")) == "" else "%sของ%s" % [piece_word(req), String(req.set_name)]
	else:
		var family := String(req.get("family", ""))
		if String(req.get("slot", "")) == "":
			out = "ของ" if family == "" else String({"setgear": "ชุดเซต", "divine": "ชุดเทพ"}.get(family, "ชุด" + String(FAMILY_TAGS.get(family, ""))))
		else:
			out = piece_word(req) + String(FAMILY_TAGS.get(family, ""))
		if String(req.get("class", "")) != "":
			out += String(ClassData.get_class_data(StringName(req["class"])).name)
	if req.has("rarity"):
		out += " ระดับ" + String(ItemData.RARITY_NAMES[int(req.rarity)])
	if int(req.get("stars", 0)) > 0 and not (names.size() == 1 and STAR_STEPS.has(int(req.stars))):
		out += " ★%d" % int(req.stars)
	if int(req.get("level", 0)) > 0:
		out += " Lv.%d" % int(req.level)
	if int(req.get("plus", 0)) > 0:
		out = "+%d %s" % [int(req.plus), out]
	return out


static func _skel(e: Dictionary) -> String:
	if not e.has("skel"):
		e["skel"] = skeleton(String(e.name).to_lower().replace(" ", ""))
	return e.skel


## The entries whose name holds `letters`.
static func _entries_with(letters: String, pool: Array) -> Array:
	if letters.length() < 2:
		return []
	var out := pool.filter(func(e): return _skel(e).contains(letters))
	# The whole name typed is that one thing.
	var whole := out.filter(func(e): return _skel(e) == letters)
	return whole if whole.size() == 1 else out


## The entries one slip away from `letters` (two for a long name, three for a very long one).
static func _near(letters: String, pool: Array) -> Array:
	if letters.length() < 5:
		return []
	var limit := 1 if letters.length() < 9 else (2 if letters.length() < 16 else 3)
	return _closest(letters, pool, limit, 0)


## As _near, for what stands after the slot word of a piece's name ("แหวน" + "เทวลัย").
static func _near_rest(letters: String, pool: Array) -> Array:
	if letters.length() < 4 or pool.is_empty():
		return []
	for family in FAMILY_TAGS:
		var tag := skeleton(String(FAMILY_TAGS[family]))
		if absi(tag.length() - letters.length()) <= 1 and ChatLexicon.distance(letters, tag, 1) <= 1:
			var of := pool.filter(func(e): return String(e.family) == String(family))
			if not of.is_empty():
				return of
	var limit := 1 if letters.length() < 9 else (2 if letters.length() < 16 else 3)
	return _closest(letters, pool, limit, 1)


static func _closest(letters: String, pool: Array, limit: int, rest: int) -> Array:
	var best := limit + 1
	var out: Array = []
	var head := letters.substr(0, 2)
	var tail := letters.substr(letters.length() - 2)
	var mid := letters.substr(letters.length() / 2 - 1, 2)
	for e in pool:
		var name := _skel(e)
		if rest == 1:
			name = name.substr(skeleton(_slot_prefix(e)).length())
		# Close names share their beginning, their middle or their end (cheap to see first).
		if absi(name.length() - letters.length()) > limit or not (name.begins_with(head) or name.ends_with(tail) or name.contains(mid)):
			continue
		var d := ChatLexicon.distance(letters, name, limit)
		if d < best:
			best = d
			out = [e]
		elif d == best and d <= limit:
			out.append(e)
	return out


static func _slot_prefix(e: Dictionary) -> String:
	var name := String(e.name)
	for word in ["คทาราชัน", "ค้อนกลไก", "เสื้อเกราะ", "ผ้าคลุมนักมวย", "ผ้าคลุม", String(BASE_WORD.get(String(e.base), "")), "เกราะ", "เสื้อ", "ชุด", "มงกุฎ", "หมวก", "รองเท้า", "แหวน", "สร้อย", "ปีก"]:
		if String(word) != "" and name.begins_with(String(word)):
			return String(word)
	return ""


# --- Matching ------------------------------------------------------------------------------

## Whether `item` is exactly what request `req` asks for.
static func matches(req: Dictionary, item: Dictionary) -> bool:
	if req.has("ask"):
		return false
	var kind := String(item.get("kind", ""))
	match String(req.get("kind", "")):
		"potion", "jewel":
			return kind == String(req.kind) and (req.get("ids", []) as Array).has(String(item.get("id", "")))
		"any":
			return (req.any as Array).any(func(r): return matches(r, item))
		"equip":
			if kind != "equip":
				return false
			if String(req.get("slot", "")) != "" and String(item.get("slot", "")) != String(req.slot):
				return false
			var bases: Array = req.get("bases", [])
			if not bases.is_empty() and String(item.get("slot", "")) == "weapon" and not bases.has(String(item.get("base", ""))):
				return false
			if String(req.get("class", "")) != "" and String(item.get("class", "")) != String(req["class"]):
				return false
			if req.has("rarity") and int(item.get("rarity", 0)) != int(req.rarity):
				return false
			if String(req.get("set", "")) != "" and String(item.get("set", "")) != String(req.set):
				return false
			if int(req.get("level", 0)) > 0 and int(item.get("level", 0)) != int(req.level):
				return false
			if int(req.get("stars", 0)) > 0 and stars_of(item) != int(req.stars):
				return false
			if int(req.get("plus", 0)) > 0:
				var plus := int(item.get("plus", 0))
				if plus < int(req.plus) or (plus > int(req.plus) and not bool(req.get("plus_min", false))):
					return false
			if String(req.get("family", "")) != "" and family_of(item) != String(req.family):
				return false
			return (req.get("names", []) as Array).is_empty() or (req.names as Array).has(plain_name(item))
	return false


## The set or tier a piece of gear is of (FAMILY_ORDER).
static func family_of(item: Dictionary) -> String:
	if LegendWings.is_item(item):
		return "legend"
	if DragonGearData.is_item(item):
		return "dragon"
	if ChaturGear.is_item(item):
		return "chatur"
	if Star500Gear.is_item(item):
		return "heaven"
	if Star350Gear.is_item(item):
		return "sky"
	if SetGearData.is_item(item):
		return "setgear"
	if DivineGearData.is_item(item):
		return "divine"
	if StarWingData.is_wing(item):
		return "starwing"
	if String(item.get("slot", "")) == "wings":
		return "wings"
	if StarGearData.is_star(item):
		return "star%d" % StarGearData.item_tier(item)
	return "tier"


## The stars a piece is of: its set's, or those over Lv.100 of ordinary gear.
static func stars_of(item: Dictionary) -> int:
	var stars := int(FAMILY_STARS.get(family_of(item), 0))
	return stars if stars > 0 else maxi(0, int(item.get("level", 0)) - Game.MAX_LEVEL)


## A piece's name without its +, its stars and its grade: the name of the tables.
static func plain_name(item: Dictionary) -> String:
	var bare := item.duplicate()
	bare["plus"] = 0
	var name := ItemData.name_of(bare)
	if name.begins_with("★"):
		name = name.substr(name.find(" ") + 1)
	for adj in ItemData.RARITY_ADJ:
		if String(adj) != "" and name.ends_with(" " + String(adj)):
			name = name.trim_suffix(" " + String(adj))
	return name
