class_name ChaturSkillData
extends RefCounted

const KEY := "chatur"
const STAR := 500

const CHATUR_TIER := 5
const FULL := 7

const MP := 480
const CD := 120.0
const REACH := 12.0

const WAVES := [0.7, 1.1, 1.5]
const FINALE_AT := 2.2
const WAVE := 0.12
const FINALE := 0.64
const MAX_FOES := 12
## Classes whose skill strikes another number of foes than MAX_FOES (0: all within its reach).
const MAX_FOES_OF := {
	&"priest": 0,
}

const LEAD := 1.0

const IDS := {
	&"warrior": "chatur_infernal_sovereign", &"muaythai": "chatur_kalpa_tiger", &"priest": "chatur_brahma_radiance",
	&"gunslinger": "chatur_thunderbolt", &"archer": "chatur_emerald_garuda", &"summoner": "chatur_naga_king",
	&"lunar": "chatur_moon_goddess", &"lancer": "chatur_indra_vajra", &"mage": "chatur_infinite_arcana",
	&"assassin": "chatur_shadow_reaper", &"bard": "chatur_gandharva", &"defender": "chatur_four_guardians",
	&"darklord": "chatur_lord_yama", &"mechanic": "chatur_vishvakarman", &"parasol": "chatur_mekhala",
}
const NAMES := {
	&"warrior": "หงส์เพลิงหมื่นดาบ", &"muaythai": "หมัดพันพยัคฆ์", &"priest": "ฝ่ามือสวรรค์",
	&"gunslinger": "ล็อกเป้าจากฟ้า", &"archer": "ฝูงนกล่าเหยื่อ", &"summoner": "อัญเชิญจิ้งจอกเก้าหาง",
	&"lunar": "ระบำเสี้ยวจันทร์", &"lancer": "ร่างเทพสงครามสี่กร", &"mage": "เหมันต์ปะทะอัคคี",
	&"assassin": "พายุกลีบโลหิต", &"bard": "สายพิณตัดฟ้า", &"defender": "มังกรขดพิทักษ์",
	&"darklord": "ขี่อีกาจักรพรรดิถล่มฟ้า", &"mechanic": "ป้อมปราการเดินได้", &"parasol": "ผีเสื้อแก้วพันตัว",
}

const SCENES := {
	&"warrior": "หงส์เพลิงผุดจากรอยแยกรูปปีก บินวนลากวงไฟล้อมศัตรู สลัดขนปีกเป็นดาบเพลิง 3 ระลอก แล้วพุ่งเข้าดาบผู้ร่ายเป็นรอยฟันเดียวผ่าทั้งสนาม",
	&"muaythai": "พุ่งประชิดแล้วรัวหมัดพยัคฆ์เพลิง 30 หมัดใส่เป้าหมายเดียว หมัดสุดท้ายหัวพยัคฆ์เพลิงคำรามพุ่งทะลุร่าง",
	&"priest": "ฝ่ามือทองยักษ์ยื่นลงมาจากกลีบเมฆ กดทั้งวงสองครั้ง แล้วกำหมัดบีบจนแสงระเบิด",
	&"gunslinger": "ศูนย์เล็งล็อกทุกเป้า จรวดสายฟ้าโค้งลงจากฟ้า 2 ระลอก แล้วจรวดยักษ์ลงทุกเป้าพร้อมกัน",
	&"archer": "ธนูดอกเดียวพุ่งขึ้นฟ้า แตกเป็นฝูงนกแสง 40 ตัวไล่ล่าศัตรูเอง แล้วรวมร่างเป็นเหยี่ยวยักษ์ดิ่งโฉบลงกลางวง",
	&"summoner": "โคมไฟจิ้งจอกเก้าดวงเปิดประตูศาลแห่งแสง จิ้งจอกเก้าหางกระโจนลงกลางศัตรู แล้วอยู่สู้เคียงข้าง",
	&"lunar": "จันทร์เพ็ญแตกเป็นใบมีดจันทร์เสี้ยวแปดใบโคจรรอบตัว แล้วประกบกันเป็นจันทร์เพ็ญดวงใหญ่เหนือศีรษะ ร่วงลงแตกบนพื้น",
	&"lancer": "แปลงร่างเป็นเทพสงครามเกราะทองสี่กร แทงหอกไฟ น้ำแข็ง สายฟ้า และแสงสลับกัน แล้วแทงหอกทั้งสี่พร้อมกันส่งท้าย",
	&"mage": "ภูเขาน้ำแข็งผุดขึ้นปิดทับศัตรูทั้งกลุ่ม แล้วลูกไฟยักษ์จากฟ้าพุ่งชนจนภูเขาแตกกระจาย",
	&"assassin": "ร่างสลายเป็นกลีบดอกไม้สีดำแดง พัดเป็นพายุเชือดศัตรูรอบด้าน แล้วคืนร่างฟันปิดฉากเส้นเดียว",
	&"bard": "พิณหงส์ทองยักษ์คู่ขึงสายพิณเก้าสายพาดข้ามสนาม ดีดเป็นทำนองตัดศัตรู 5 ครั้ง แล้วปล่อยทั้งเก้าสายพร้อมกันเป็นกำแพงเสียงกวาดทั้งสนาม",
	&"defender": "มังกรหยกทองพุ่งออกจากโล่ ขดตัวล้อมคุ้มกันทั้งทีม แล้วคลายขดกวาดรอบสนามและโหม่งลงกลางฝูงศัตรู",
	&"darklord": "อีกาขยายร่างเป็นจักรพรรดิยักษ์ จอมราชันขี่หลังบินผ่าศัตรู 2 รอบ แล้วดิ่งลงมาคู่กันกลางวง และรวมร่างเป็นหนึ่ง",
	&"mechanic": "แผ่นเหล็กกับเฟืองทองบินมาประกอบเป็นป้อมปราการสี่ขารอบตัว เดินบัญชาการอยู่บนยอด ปืนรอบป้อมยิงเอง แล้วกระทืบพื้นยิงปืนทุกกระบอกพร้อมกัน",
	&"parasol": "ร่มกางเป็นปีกผีเสื้อแก้วยักษ์ ผีเสื้อแก้วนับพันบินเกาะศัตรูทุกตัว พอหุบร่มก็แตกระเบิดพร้อมกัน",
}

## A class whose skill has a shape of its own (ChaturUlt.stage_*: no seal, no four pillars, no
## three waves): its blows in order, [seconds after the release, share of the whole
## multiplier, which of its FX it carries (its place in FX)]. The shares add up to 1.
## multiplier, which of its FX it carries (the row in FX)]. The shares add up to 1.
## multiplier, which of its two FX it carries (0 or 1)]. The shares add up to 1.
## (The Summoner's is a creature: its entry is the blow of the fox's landing alone, half of the
## whole; the rest comes over the minute it fights, FoxSummon.SHARE.)
const BEATS := {
	&"gunslinger": [[2.0, 0.15, 0], [2.4, 0.15, 0], [3.0, 0.7, 1]],
	&"warrior": [[0.1, 0.08, 0], [1.6, 0.08, 0], [2.55, 0.08, 0], [2.75, 0.08, 0], [2.95, 0.08, 0], [3.55, 0.6, 1]],
	&"assassin": [[1.15, 0.07, 0], [1.65, 0.08, 0], [2.05, 0.08, 0], [2.45, 0.09, 0], [3.85, 0.68, 1]],
	# Thirty punches: 29 in five bursts, each faster than the last, then a breath and the last.
	&"muaythai": [[0.88, 0.1, 0], [1.38, 0.1, 0], [1.8, 0.1, 0], [2.15, 0.1, 0], [2.41, 0.1, 0], [3.15, 0.5, 1]],
	&"priest": [[1.40, 0.18, 0], [2.05, 0.22, 0], [2.90, 0.10, 0], [3.40, 0.50, 1]],
	# Six rounds of pecks, a second apart (each foe at its own moment in them), then the hawk.
	&"archer": [[1.7, 0.1, 0], [2.7, 0.1, 0], [3.7, 0.1, 0], [4.7, 0.1, 0], [5.7, 0.1, 0], [6.7, 0.1, 0], [9.0, 0.4, 1]],
	&"lunar": [[0.95, 0.1, 0], [2.2, 0.1, 0], [3.4, 0.1, 0], [4.5, 0.1, 0], [5.5, 0.1, 0], [7.6, 0.5, 1]],
	# The stamp, twelve thrusts (fire, ice, lightning, light in turn), the last fourfold one
	# (chatur_indra_vajra.gd runs them by its own clock: a thrust waits for a foe in reach).
	&"lancer": [[0.8, 0.12, 0], [1.37, 0.04, 2], [2.03, 0.04, 3], [2.69, 0.04, 4], [3.35, 0.04, 5], [4.01, 0.04, 2], [4.67, 0.04, 3], [5.33, 0.04, 4],
		[5.99, 0.04, 5], [6.65, 0.04, 2], [7.31, 0.04, 3], [7.97, 0.04, 4], [8.63, 0.04, 5], [10.3, 0.4, 1]],
	# Five strings plucked, faster and faster; all nine let go together.
	&"bard": [[0.8, 0.11, 0], [1.15, 0.11, 0], [1.47, 0.11, 0], [1.8, 0.11, 0], [2.28, 0.11, 0], [3.1, 0.45, 1]],
	# Two flushes of crystals, the mountain closing (it holds them, ICE), the star's blow,
	# the scalding steam (_ice_fire.gd keeps the same clock).
	&"mage": [[0.3, 0.08, 0], [0.75, 0.08, 0], [1.25, 0.14, 0], [3.4, 0.58, 1], [4.1, 0.12, 2]],
	# Built, five broadsides, the stamp, every gun at once (WalkingFort: ten seconds from built).
	&"mechanic": [[1.2, 0.05, 0], [2.3, 0.1, 0], [4.0, 0.1, 0], [5.7, 0.1, 0], [7.4, 0.1, 0], [9.1, 0.1, 0], [10.5, 0.15, 1], [11.2, 0.3, 0]],
	&"parasol": [[2.55, 0.08, 0], [2.95, 0.08, 0], [3.35, 0.09, 0], [4.0, 0.55, 1], [4.5, 0.2, 0]],
	# The ride only: the other 0.45 are the merged form's (RavenForm.SHADOWS, CROSSING).
	&"darklord": [[2.2, 0.15, 0], [3.45, 0.15, 0], [5.0, 0.25, 1]],
	# The end only: the coiled dragon guards the team for CoilWard.SECS first; its bites are extra.
	&"defender": [[21.0, 0.35, 0], [21.8, 0.65, 1]],
	&"summoner": [[0.55, 0.5, 1]],
}
## What such a skill does, in its own words (desc).
const HOW := {
	&"gunslinger": "ศูนย์เล็งล็อกศัตรูในระยะ 12 เมตร สูงสุด 12 ตัว (เป้าหมายก่อน แล้วตัวที่ใกล้ที่สุด) ปืนคู่ยิงจรวดสายฟ้าขึ้นฟ้า แล้วจรวดโค้งลงใส่ทุกเป้าพร้อมกัน 2 ระลอก ระลอกละ 15% ของพลังสกิล (ช้าลง 1 วิ) ปิดท้ายด้วยจรวดยักษ์ที่ลงทุกเป้าในจังหวะเดียว 70% ของพลังสกิล (มึน 2 วิ เกราะแตก 25% นาน 8 วิ)",
	&"warrior": "ปักดาบเพลิงลงพื้น หงส์เพลิงผุดจากรอยแยกรูปปีก (8%) บินวนเผาวงไฟล้อมศัตรู (8%) แล้วสลัดขนปีกเป็นดาบเพลิงพุ่งปัก 3 ระลอก (ระลอกละ 8%) ทุกครั้งติดไฟ 4 วิ ก่อนหงส์พุ่งเข้าดาบของผู้ร่าย ฟันขวางครั้งเดียวผ่าทั้งสนาม (60% ของพลังสกิล มึน 2 วิ เกราะแตก 30% นาน 10 วิ) · โดนศัตรูทุกตัวในระยะ 12 เมตรรอบตัว สูงสุด 12 ตัว",
	&"assassin": "ร่างสลายเป็นกลีบดอกไม้สีดำแดงนับร้อย พัดเป็นพายุล้อมศัตรูในระยะ 12 เมตรรอบตัว เชือดทุกตัว 4 ครั้ง (7% 8% 8% 9% ของพลังสกิล เลือดไหล 6 วิ) แล้วคืนร่างด้านหลังฝูงศัตรู ฟันปิดฉากเส้นเดียวอีก 68% (มึน 1.5 วิ เกราะแตก 35% นาน 10 วิ) ศัตรูสูงสุด 12 ตัว • ระหว่างเป็นกลีบดอกไม้ การโจมตีทำอันตรายคุณไม่ได้ แต่คุณขยับและใช้สกิลอื่นไม่ได้จนกว่าจะฟันจบ",
	&"muaythai": "พุ่งประชิดเป้าหมายแล้วรัวหมัดพยัคฆ์เพลิง 30 หมัด เร็วขึ้นเรื่อยๆ · 29 หมัดแรกลงเป็น 5 ชุด ชุดละ 10% ของพลังสกิล (ติดไฟ 4 วิ) หมัดสุดท้ายหัวพยัคฆ์พุ่งทะลุร่าง 50% (มึน 2 วิ เกราะแตก 25% นาน 8 วิ) เป้าหมายกระเด็น 6 เมตร (บอสและประตูปราสาทไม่กระเด็น) · ศัตรูอื่นในรัศมี 12 เมตรโดนคลื่นกรงเล็บแรงเท่ากันทุกจังหวะ รวมสูงสุด 12 ตัว",
	&"priest": "ฟ้าแยก ฝ่ามือทองยักษ์กดลงมาทั้งวงรัศมี 12 เมตรรอบตัว 18% ของพลังสกิล กดซ้ำจนแผ่นดินแตก 22% กำหมัดบีบแสง 10% (ทุกครั้งตรึงศัตรูให้มึน 1 วิ) แล้วหมัดระเบิด 50% (มึน 1.5 วิ เกราะแตก 20% นาน 8 วิ) · โดนศัตรูทุกตัวในวง ไม่จำกัดจำนวน",
	&"archer": "ยิงธนูดอกเดียวขึ้นฟ้า แตกเป็นฝูงนกแสง 40 ตัว ออกล่าศัตรูเองนาน 6 วิ ระหว่างนั้นเดิน โจมตี และใช้สกิลอื่นได้ตามปกติ · นกโฉบจิกศัตรูในระยะ 12 เมตร (เป้าหมายก่อน แล้วตัวที่ใกล้ที่สุด) ตัวละ 6 ครั้ง ครั้งละ 10% ของพลังสกิล (ช้าลง 1 วิ) ตัวไหนล้ม นกไปล่าตัวอื่นต่อ · จบด้วยฝูงนกรวมร่างเป็นเหยี่ยวยักษ์ดิ่งโฉบลงกลางวง 40% (มึน 1.5 วิ เกราะแตก 30% นาน 10 วิ) โดนศัตรูสูงสุด 12 ตัว",
	&"lunar": "จันทร์เพ็ญหลังเธอแตกเป็นใบมีดจันทร์เสี้ยว 8 ใบ โคจรรอบตัวราว 6 วินาที ระหว่างนั้นเดิน โจมตี และใช้สกิลอื่นได้ตามปกติ · ใบมีดเฉือนศัตรูทุกตัวในระยะ 5.5 เมตรพร้อมกัน 5 ครั้ง ครั้งละ 10% ของพลังสกิล (ช้าลง 1 วิ) · ปิดท้ายใบมีดประกบกันเป็นจันทร์เพ็ญดวงใหญ่ ร่วงลงกระแทกพื้นแตกออก 8 ทิศ โดนทุกตัวในระยะ 12 เมตร 50% (มึน 2.5 วิ เกราะแตก 25% นาน 8 วิ) · ศัตรูที่อยู่นอกระยะใบมีดจะไม่โดนครั้งนั้น ต้องเดินเข้าไปหาถึงจะโดน (อยู่ในระยะตลอดโดนครบ 100%) · สูงสุด 12 ตัวต่อการร่าย ใกล้ก่อน",
	&"lancer": "แปลงร่างเป็นเทพสงครามเกราะทองสี่กร ร่างสูงสามเท่าตัว ถือหอกสี่ธาตุ นาน 10 วิ • ลงสนามกระทืบพื้น ศัตรูในระยะ 6 เมตรโดน 12% ของพลังสกิล (มึน 0.8 วิ) • แทงหอกเองแทนการโจมตีปกติ ทุก 0.66 วิ เมื่อมีศัตรูในระยะ 8.5 เมตร สูงสุด 12 ครั้ง ครั้งละ 4% โดนทุกตัวตรงหน้า วนหอกไฟ (ติดไฟ 3 วิ) น้ำแข็ง (ช้าลง 1.5 วิ) สายฟ้า (กระโดดต่อไปหาตัวข้างเคียง) และแสง (เกราะแตก 20% นาน 6 วิ) เป้าหมายหลักโดนแรงตีปกติของช่วงนั้นรวมไปด้วย • ก่อนหมดเวลาแทงหอกทั้งสี่พร้อมกัน ศัตรูรอบตัว 12 เมตรโดน 40% (มึน 1.5 วิ เกราะแตก 30% นาน 10 วิ) • แต่ละครั้งโดนศัตรูสูงสุด 12 ตัว ระหว่างแปลงร่างใช้สกิลอื่นและยาได้ แต่ขี่สัตว์ไม่ได้",
	&"bard": "ไม่ใช่เพลง เพลงที่ร้องอยู่ไม่หยุด • พิณหงส์ทองยักษ์คู่หนึ่งผุดขึ้นสองข้างสนาม ขึงสายพิณเก้าสายพาดข้ามสนาม แล้วดีดเป็นทำนอง สายที่ถูกดีดตัดศัตรูในรัศมี 12 เมตรรอบตัว สูงสุด 12 ตัว พร้อมกัน 5 ครั้ง ครั้งละ 11% ของพลังสกิล (ช้าลง 1.5 วิ) จากนั้นรั้งทั้งเก้าสายแล้วปล่อยพร้อมกัน กำแพงเสียงกวาดทั้งสนาม 45% (มึน 2.5 วิ เกราะแตก 20% นาน 8 วิ)",
	&"mage": "ภูเขาน้ำแข็งปิดทับศัตรูในรัศมี 12 เมตรรอบตัว สูงสุด 12 ตัว แล้วลูกไฟยักษ์พุ่งชนจนภูเขาแตกกระจาย · น้ำแข็งโจมตี 3 ครั้ง 8% 8% และ 14% ของพลังสกิล (ช้าลง 1 วิ) · ครั้งที่ 3 แช่แข็งจนขยับไม่ได้ มอนสเตอร์ 10 วิ ผู้เล่นและบอส 4 วิ (ผู้เล่นจริงในเขาวงกตไม่ถูกแช่แข็ง) · ลูกไฟชน 58% (เกราะแตก 25% นาน 8 วิ ติดไฟ 3 วิ) · ไอร้อนปิดท้าย 12% (ติดไฟ 3 วิ)",
	&"mechanic": "แผ่นเหล็กกับเฟืองทองบินมาประกอบเป็นป้อมปราการสี่ขารอบตัว ขึ้นไปบัญชาการบนยอดป้อมและเดินไปไหนก็ได้ 10 วินาที ระหว่างนั้นคุณรับความเสียหายลดลง 40% เพื่อนฝ่ายเดียวกันที่อยู่ห่างป้อมไม่เกิน 6 เมตรรับลดลง 20% และการโจมตีปกติของคุณยิงจากปืนใหญ่หน้าป้อม ไกล 9 เมตร · ศัตรูในรัศมี 12 เมตรโดนไอน้ำระเบิดตอนประกอบเสร็จ 5% ปืนรอบป้อมยิงเอง 5 ชุด ชุดละ 10% (ติดไฟ 6 วิ) ป้อมกระทืบพื้น 15% (มึน 2 วิ เกราะแตก 25% นาน 8 วิ) แล้วยิงปืนทุกกระบอกพร้อมกัน 30% ของพลังสกิล ศัตรูสูงสุด 12 ตัวต่อครั้ง",
	&"parasol": "ร่มกางออกเป็นปีกผีเสื้อแก้วยักษ์ ผีเสื้อแก้วนับพันบินวนเป็นสายแล้วเกาะศัตรูในระยะ 12 เมตรพร้อมกันสูงสุด 12 ตัว · เรืองแสงพร้อมกัน 3 จังหวะ รวม 25% ของพลังสกิล (ช้าลง 1 วิ ทุกจังหวะ) · หุบร่มดังกริ๊ก ผีเสื้อทุกตัวแตกระเบิดพร้อมกัน 55% (มึน 2 วิ เกราะแตก 25% นาน 8 วิ) · เศษแก้วพุ่งรวมเป็นผีเสื้อยักษ์กลางวงแล้วระเบิดซ้ำ 20% (ช้าลง 1 วิ) · ทุกตัวที่โดนรับดาเมจเต็มทุกจังหวะ ไม่หารกัน",
	&"darklord": "อีกาคู่ใจขยายร่างเป็นอีกาจักรพรรดิยักษ์ ขี่หลังบินผ่าศัตรูในรัศมี 12 เมตร (สูงสุด 12 ตัว) 2 รอบ กรงเล็บไฟดำพร้อมสายฟ้าจากคทา รอบละ 15% ของพลังสกิล (ติดไฟ 6 วิ) แล้วดิ่งลงมาคู่กัน 25% (มึน 1.5 วิ เกราะแตก 30% นาน 10 วิ) · จากนั้นอีการวมร่างกับคุณ ลอยเหนือพื้น 20 วิ: ดาเมจ +30% เดินเร็ว +20% รับดาเมจน้อยลง 15% (ไม่กินช่องบัฟ) ทุกครั้งที่โจมตี เงาอีกายักษ์โฉบซ้ำใส่ศัตรูในรัศมี 8 เมตร (รวม 20%) · ก่อนหมดเวลา อีกาแยกร่างแล้วพุ่งไขว้กับคุณผ่าศัตรู 25% (ติดไฟ 6 วิ) บวกส่วนของเงาที่ไม่ได้ใช้ · ระหว่างบิน ขยับหรือใช้สกิลอื่นไม่ได้ และยังโดนโจมตีได้",
	# (Its numbers: CoilWard and chatur_four_guardians.gd.)
	&"defender": "บัฟคุ้มกันทีม 20 วิ: มังกรหยกทองพุ่งออกจากโล่ ขดล้อมทีมในรัศมี 14 เมตรและตามไปทุกที่ (ในกิลด์วอร์เฉพาะปาร์ตี้เดียวกัน) • 5 วิแรก ดาเมจจากมอนสเตอร์และบอสเป็น 0 ดาเมจจากผู้เล่นลดลง 80% (รวมการลดอื่นแล้ว) • 15 วิถัดมา ดาเมจทุกชนิดลดลง 50% (รวมกับการลดดาเมจอื่นสูงสุด 75%) • ไม่ใช้ช่องบัฟและไม่ดันบัฟอื่นออก • ใครตีทีมจะถูกมังกรฉกสวน ห่างกันอย่างน้อย 1.8 วิ ครั้งละ 1.2% ของพลังสกิล • จบแล้วมังกรคลายขดกวาดรอบสนาม 35% (ช้าลง 1 วิ) และโหม่งลงกลางฝูง 65% ของพลังสกิล (มึน 2.5 วิ ศัตรูหันมาโจมตีคุณ 5 วิ) ศัตรูสูงสุด 12 ตัวในรัศมี 12 เมตร",
	&"summoner": "ไฟจิ้งจอกเก้าดวงเปิดประตูศาลข้างตัว จิ้งจอกเก้าหางตัวเดียวกับบอสโลกแต่ตัวเท่าคนกระโจนลงกลางศัตรู กระแทกศัตรูในรัศมี 8 ม. จากจุดที่ลง (สูงสุด 12 ตัว) ดาเมจ 50% ของพลังสกิล มึน 2 วิ เกราะแตก 25% นาน 8 วิ • แล้วอยู่สู้เคียงข้าง 60 วิ (มีได้ทีละ 1 ตัว) กัดศัตรูและใช้ท่าของบอสโลกสลับกัน 5 ท่า โดนได้ท่าละไม่เกิน 12 ตัว ท่าละ 4-6% ของพลังสกิล: กรงเล็บฉีกจันทร์ ฝนเพลิงจิ้งจอก เก้าหางฟาดพสุธา (ช้าลง 1.5 วิ) ปลุกวิญญาณจิ้งจอก ลำแสงเก้าหางล้างผลาญ • ก่อนจากไปร่ายจันทร์สีเลือดล้างภพใส่ศัตรูรอบตัว 35% ของพลังสกิล • มอนสเตอร์ตัวที่มันเล็งอยู่โดนกัดและโดนทุกท่าแรง 2 เท่า (ไม่มีผลกับผู้เล่น) • ตัวโตขึ้นตามดาวสกิล สูงสุด 1.5 เท่า สู้กับผู้เล่นอื่นได้ และถูกโจมตีจนล้มก่อนเวลาได้",
}
## A skill that has to be cast close up, unlike its REACH: whoever casts it by itself (the
## hero's approach, an AI) goes by this radius (the skill's "near").
const NEAR := {
	&"lunar": 8.0,
}
## On a caster, metres: it fights from this near while its skill lasts (the crescent blades
## turning round a ranged Moon Goddess). See closing_in.
const CLOSE_IN := &"chatur_close_in"
## Seconds เหมันต์ปะทะอัคคี holds a monster in ice (Mob.ice_hold: a boss or a player 40 % of it).
const ICE := 10.0

const FX := {
	&"warrior": [{"burn": [0.3, 4.0]}, {"stun": 2.0, "shred": [0.3, 10.0]}],
	&"muaythai": [{"burn": [0.4, 4.0]}, {"stun": 2.0, "shred": [0.25, 8.0]}],
	&"priest": [{"stun": 1.0}, {"stun": 1.5, "shred": [0.2, 8.0]}],
	&"gunslinger": [{"slow": 1.0}, {"stun": 2.0, "shred": [0.25, 8.0]}],
	&"archer": [{"slow": 1.0}, {"stun": 1.5, "shred": [0.3, 10.0]}],
	&"summoner": [{"slow": 1.5}, {"stun": 2.0, "shred": [0.25, 8.0]}],
	&"lunar": [{"slow": 1.0}, {"stun": 2.5, "shred": [0.25, 8.0]}],
	# The lancer: the stamp, the last thrust, then the four spears.
	&"lancer": [{"stun": 0.8}, {"stun": 1.5, "shred": [0.3, 10.0]}, {"burn": [0.3, 3.0]}, {"slow": 1.5}, {}, {"shred": [0.2, 6.0]}],
	&"mage": [{"slow": 1.0}, {"burn": [0.3, 3.0], "shred": [0.25, 8.0]}, {"burn": [0.3, 3.0]}],
	&"assassin": [{"burn": [0.4, 6.0]}, {"stun": 1.5, "shred": [0.35, 10.0]}],
	&"bard": [{"slow": 1.5}, {"stun": 2.5, "shred": [0.2, 8.0]}],
	&"defender": [{"slow": 1.0}, {"stun": 2.5, "taunt": 5.0}],
	&"darklord": [{"burn": [0.5, 6.0]}, {"stun": 1.5, "shred": [0.3, 10.0]}],
	&"mechanic": [{"burn": [0.4, 6.0]}, {"stun": 2.0, "shred": [0.25, 8.0]}],
	&"parasol": [{"slow": 1.0}, {"stun": 2.0, "shred": [0.25, 8.0]}],
}

const COLORS := {
	"chatur_infernal_sovereign": ["ff2a40", "fff0c8", "3a0610"], "chatur_kalpa_tiger": ["ff8a1a", "fff2c0", "4a1606"],
	"chatur_brahma_radiance": ["ffd93d", "ffffff", "6a4a10"], "chatur_thunderbolt": ["b0ff2a", "f8ffe0", "1a3a08"],
	"chatur_emerald_garuda": ["2ad04a", "f0ffe8", "063a14"], "chatur_naga_king": ["ff6e48", "fff3dc", "4a0e1c"],
	"chatur_moon_goddess": ["6ad0ff", "f4fbff", "10284a"], "chatur_indra_vajra": ["ffc02e", "fff8dc", "14246e"],
	"chatur_infinite_arcana": ["3aa8ff", "ff9a3c", "0a2050"], "chatur_shadow_reaper": ["e0142e", "ffe2dc", "1a0408"],
	"chatur_gandharva": ["ffa8e0", "fff8fc", "5a1a4a"], "chatur_four_guardians": ["3fd894", "fff2b8", "0a3a2a"],
	"chatur_lord_yama": ["9a4bff", "ecd8ff", "0d0518"], "chatur_vishvakarman": ["ffb43c", "fff4d8", "3a2008"],
	"chatur_mekhala": ["8f6cff", "eef8ff", "141a5c"],
}

static var _pools := {}


static func pool(cls: StringName) -> Array:
	if _pools.has(cls):
		return _pools[cls]
	var out: Array = []
	if not IDS.has(cls):
		return out
	var star_pool := StarSkillData.pool(cls)
	var god: Dictionary = star_pool[star_pool.size() - 1]
	var id: String = IDS[cls]
	var skill := god.duplicate(true)
	skill.erase("dash")
	skill.merge({"id": id, "name": NAMES[cls], "desc": desc(cls), "star": STAR, "ascend": true, KEY: true,
		"mp": MP, "cd": CD, "mult": SkillLadder.great(cls, SkillLadder.CHATUR), SkillLadder.PVP_KEY: SkillLadder.pvp(cls, SkillLadder.CHATUR), "shape": "burst", "radius": REACH, "range": REACH,
		"art": String(AscendSkillData.GOD_OF.get(cls, god.get("id", ""))), "icon": "star", "color": Color(COLORS[id][0]),
		"fx": (FX[cls][1] as Dictionary).duplicate(true)}, true)
	if NEAR.has(cls):
		skill["near"] = NEAR[cls]
	out.append(skill)
	_pools[cls] = out
	return out


## How near [param caster] now fights at most: [param usual], or less while its own skill wants
## its foe within reach (CLOSE_IN).
static func closing_in(caster: Node, usual: float) -> float:
	return minf(usual, float(caster.get_meta(CLOSE_IN))) if caster.has_meta(CLOSE_IN) else usual


## The blows of a class's skill (BEATS; without an entry the seal's three waves and finale).
static func beats(cls: StringName) -> Array:
	if BEATS.has(cls):
		return BEATS[cls]
	var out := WAVES.map(func(at): return [at, WAVE, 0])
	out.append([FINALE_AT, FINALE, 1])
	return out


## Seconds from the release to the last blow.
static func ends_at(cls: StringName) -> float:
	return float(beats(cls).back()[0])


## How many foes a class's skill may strike at most.
static func max_foes(cls: StringName) -> int:
	var cap := int(MAX_FOES_OF.get(cls, MAX_FOES))
	return cap if cap > 0 else 1 << 30


static func desc(cls: StringName) -> String:
	if HOW.has(cls):
		return "สกิลจตุรเทพ (ใช้ได้เมื่อสวมชุดจตุรเทพของอาชีพตัวเองครบ %d ชิ้น) • %s" % [FULL, HOW[cls]]
	var fx: Array = FX[cls]
	return "สกิลจตุรเทพ (ใช้ได้เมื่อสวมชุดจตุรเทพของอาชีพตัวเองครบ %d ชิ้น) • ผนึกมณฑลจตุรเทพกางรัศมี %d เมตรรอบตัว เสาเทพทั้งสี่ทิศปักลง %s · ศัตรูในผนึกโดน 3 ระลอก ระลอกละ %d%% (%s) ระลอกสุดท้าย %d%% ของพลังสกิล (%s) ศัตรูสูงสุด %d ตัว" % [
		FULL, int(REACH), SCENES[cls], int(round(WAVE * 100.0)), fx_text(fx[0]), int(round(FINALE * 100.0)), fx_text(fx[1]), MAX_FOES]


static func fx_text(fx: Dictionary) -> String:
	var parts: Array[String] = []
	if fx.has("stun"):
		parts.append("มึน %s วิ" % _num(float(fx.stun)))
	if fx.has("taunt"):
		parts.append("ศัตรูหันมาโจมตีคุณ %s วิ" % _num(float(fx.taunt)))
	if fx.has("shred"):
		parts.append("เกราะแตก %d%% นาน %s วิ" % [int(round(float(fx.shred[0]) * 100.0)), _num(float(fx.shred[1]))])
	if fx.has("burn"):
		parts.append("ติดไฟ %s วิ" % _num(float(fx.burn[1])))
	if fx.has("slow"):
		parts.append("ช้าลง %s วิ" % _num(float(fx.slow)))
	return " ".join(parts)


static func _num(v: float) -> String:
	return str(int(v)) if is_equal_approx(v, roundf(v)) else "%.1f" % v


static func is_chatur(skill: Dictionary) -> bool:
	return bool(skill.get(KEY, false))


static func wears_full(profile: Dictionary) -> bool:
	return worn(profile) >= FULL


static func worn(profile: Dictionary) -> int:
	return ChaturGear.worn_count(profile.get("equip", {}), String(profile.get("class", "")))


static func id_of(cls: StringName) -> String:
	return String(IDS.get(cls, ""))


static func script_path(id: String) -> String:
	return "res://combat/chatur_ult/%s.gd" % id


static func all_ids() -> Array:
	return IDS.values()


static func class_of(id: String) -> StringName:
	for cls in IDS:
		if IDS[cls] == id:
			return cls
	return &""
