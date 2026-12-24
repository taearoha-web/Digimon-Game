class_name StarSkillData
extends RefCounted
## Authored post-cap skills. `mult` is TOTAL damage for the timed sequence.
## Skill rank never changes the promised ten swords or six Heartseeker contacts.
## The fifth skill of each class is its god-tier skill, unlocked at GOD_STAR stars.
const GOD_STAR := 300
## Base TOTAL multiplier of the god-tier skills before ClassData.skill_tune (the class's
## star-skill pair, TUNE's fourth). 50 is the 50/100/150/200 curve (15, 23, 25, 38)
## carried on (+32% over 38). Each class's number is the lever of its ★300 step (and of
## its ★500 ultimate, AscendSkillData.ult_power x this): set with
## tests/tools/class_dps_probe.tscn at ★300 / ★500 (30 Nov 2026) toward the role bands
## (see ClassData.TUNE), and never below what keeps the god skill the strongest
## multiplier of its class (star300_skills_test): the warrior's 39 stays over Celestial
## Swordfall, the mage's 95 over Judgment Ray, the priest's 51 over Divine Judgment, the
## defender's 115 over Judgment Shield, the Dark Lord's 80 over Raven Sovereign, the
## Muay Thai's 40 over Solar Knee Barrage, the parasol's 60 over the ten seconds
## of Aurora Ray (its 50 fell short of it, 25 Dec 2026). Before: warrior 50, lancer 50, mage 62,
## priest 50 (x its 3.4 band: 2-3x every other class per cast), summoner 50, defender 50,
## assassin 50, Dark Lord 92, bard 78, Muay Thai 90 (its Thotsakan form hit 5.7M per cast
## on the probe's dummy, 3-5x the other god skills).
const GOD_MULT := {
	&"warrior": 39.0, &"archer": 50.0, &"lancer": 40.0, &"mage": 95.0, &"priest": 51.0,
	&"summoner": 37.0, &"defender": 115.0, &"assassin": 45.0, &"darklord": 80.0, &"bard": 80.0, &"muaythai": 40.0,
	&"gunslinger": 56.0,
	&"lunar": 50.0,
	&"mechanic": 100.0,
	&"parasol": 60.0,
}
## Contact beats of a god-tier cast (StarSkillSequence): four waves and the finale.
const GOD_BEATS := [0.0, 0.32, 0.64, 0.96, 1.5]
const IDS := {
	&"warrior": ["lionfang_cleave", "crown_breaker", "royal_vanguard", "celestial_swordfall", "divine_edict"],
	&"archer": ["moonpiercer", "hunters_verdict", "sylph_step", "celestial_hunt", "sunfall_volley"],
	&"lancer": ["spiral_impaler", "heartseeker", "aegis_formation", "worldsplitter", "heavenrend_spear"],
	&"mage": ["arcane_prism", "crystal_prison", "astral_convergence", "genesis_nova", "astral_apocalypse"],
	&"priest": ["sanctified_chain", "seraph_aegis", "sacred_sanctuary", "dawn_salvation", "seraphic_judgment"],
	&"summoner": ["moonwolf_pact", "leviathan_surge", "spirit_court", "eclipse_sovereign", "celestial_dragon_emperor"],
	&"defender": ["titan_shieldbreak", "judgment_rebound", "eternal_aegis", "heavens_bulwark", "pantheon_bastion"],
	&"assassin": ["umbral_lacerate", "shadow_execution", "veil_of_night", "eclipse_requiem", "death_gods_eclipse"],
	&"darklord": ["chaos_inferno", "raven_sovereign", "lords_dominion", "imperial_cataclysm", "abyssal_throne"],
	&"bard": ["starlight_overture", "heartbreak_sonata", "celestial_stage", "cosmic_encore", "divine_symphony"],
	&"muaythai": ["naga_coil_fist", "solar_knee_barrage", "vow_of_the_ring", "heaven_ring_cataclysm", "three_realms_fist"],
	&"gunslinger": ["rune_meteor_salvo", "hexa_execution", "chamber_overdrive", "sky_gun_waltz", "heavens_barrel_judgment"],
	&"lunar": ["thousand_crescents", "triple_moon_beam", "moonveil_aegis", "sea_of_stars", "moon_goddess_descent"],
	&"mechanic": ["bomb_barrage", "piston_crusher", "war_machine_frame", "sky_turret", "forge_god_hammer"],
	&"parasol": ["petal_blizzard", "thousand_petal_lance", "jade_canopy", "sky_of_umbrellas", "rain_goddess_parasol"],
}
const NAMES := {
	&"warrior": ["Lionfang Cleave", "Crown Breaker", "Royal Vanguard", "Celestial Swordfall", "ดาบเทพประกาศิต"],
	&"archer": ["Moonpiercer", "Hunter's Verdict", "Sylph Step", "Celestial Hunt", "ศรเทพสุริยาพิโรธ"],
	&"lancer": ["Spiral Impaler", "Heartseeker", "Aegis Formation", "Worldsplitter", "หอกเทพทะลวงฟ้า"],
	&"mage": ["Arcane Prism", "Crystal Prison", "Astral Convergence", "Genesis Nova", "อวสานแห่งดวงดาว"],
	&"priest": ["Sanctified Chain", "Seraph's Aegis", "Sacred Sanctuary", "Dawn of Salvation", "พิพากษาแห่งเทวทูต"],
	&"summoner": ["Wind Monkey King", "Leviathan's Surge", "Spirit Court", "Poseidon, Lord of Tides", "จักรพรรดิมังกรสวรรค์"],
	&"defender": ["Titan Shieldbreak", "Judgment Rebound", "Eternal Aegis", "Heaven's Bulwark", "ปราการแห่งทวยเทพ"],
	&"assassin": ["Umbral Lacerate", "Shadow Execution", "Veil of Night", "Eclipse Requiem", "สุริยคราสเทพมรณะ"],
	&"darklord": ["Chaos Inferno", "Raven Sovereign", "Lord's Dominion", "Imperial Cataclysm", "บัลลังก์จักรพรรดิอเวจี"],
	&"bard": ["Starlight Overture", "Heartbreak Sonata", "Celestial Stage", "Cosmic Encore", "ซิมโฟนีแห่งทวยเทพ"],
	&"muaythai": ["นาคาพันหมัด", "เข่าสุริยะพันครั้ง", "ปฏิญาณวงประเจียด", "หนุมานแผลงฤทธิ์", "สิบเศียรสิบกรสะท้านสามภพ"],
	&"gunslinger": ["ดาวตกกระสุนรูน", "หกนัดประหาร", "ลูกโม่เกินพิกัด", "วอลทซ์ปืนเหนือเมฆา", "พิพากษาลำกล้องสวรรค์"],
	&"lunar": ["จันทร์เสี้ยวพันดวง", "จันทร์ซ้อนจันทร์", "ม่านแสงจันทร์", "ทะเลดาว", "เทพีจันทราเสด็จ"],
	&"mechanic": ["ห่าระเบิดเหล็กกล้า", "ค้อนลูกสูบพันตัน", "เกราะจักรกลสงคราม", "ป้อมปืนเหนือเมฆา", "ค้อนเทพหลอมสวรรค์"],
	&"parasol": ["พายุหิมะบุปผา", "ศรพันกลีบ", "ฉัตรหยกคุ้มกาย", "ฟ้าร้อยร่ม", "ร่มเทพีสายฝน"],
}
const DESCS := {
	&"warrior": ["คมเขี้ยวราชสีห์ • ฟันรูปพัดด้านหน้า 2 จังหวะ", "ดาบทำลายราชัน • 2 ฮิตเดี่ยว ลดเกราะ 20% นาน 6 วิ", "แนวหน้าราชัน • รับความเสียหายลด 22% ป้องกัน +60% นาน 1 นาที (เฉพาะตัว)", "ฝนดาบราชันสวรรค์ • ต้องสวมปีก บินสูง 5 เมตร เรียกดาบที่ถือ 10 เล่มโจมตีพื้นที่", "สกิลเทพ • ดาบเทพยักษ์ลอยเหนือวงเทพ ห่าดาบฟันพื้นที่ 4 ระลอก ปิดด้วยดาบเทพปักกลางสนาม มึน 1.5 วิ เกราะแตก 25% นาน 8 วิ"],
	&"archer": ["ศรทะลวงจันทรา • ศรเงินทะลุศัตรูเป็นแนวตรง", "ศรตัดสินนักล่า • ยิงเป้าหมายเดียว 3 นัด นัดสุดท้ายแรงเป็นสองเท่า", "ก้าวแห่งภูตลม • วิ่งเร็ว +25% หลบ +15% โจมตี +35% นาน 1 นาที", "ล่าหมู่ดาว • ล็อกศัตรูในวง ยิง 3 ระลอก ก่อนศรปิดฉากใส่เป้าหมายหลัก", "สกิลเทพ • ตะวันเทพลอยเหนือสนาม ห่าศรสุริยะ 4 ระลอก ปิดด้วยศรมังกรเทพ 1 ดอก ศัตรูช้าลง 4 วิ"],
	&"lancer": ["หอกเกลียวทะลวง • แทงผ่านแนวศัตรู 3 จังหวะ", "หอกเจาะหัวใจ • แทงเร็ว 5 ครั้ง ปิดด้วยแทงหนัก 1 ครั้ง รวม 6 ฮิต", "กระบวนทัพพิทักษ์ • ลดความเสียหาย 28% ป้องกัน +45% นาน 1 นาที (เฉพาะตัว)", "หอกแยกพิภพ • หอกปะทุตามแนวรอยแยก 4 ระลอก", "สกิลเทพ • วงหอกเทพผุดรอบตัว 4 ระลอก ปิดด้วยหอกเทพยักษ์ทะลวงลงจากฟ้า เกราะแตก 25% นาน 8 วิ"],
	&"mage": ["ปริซึมเวท • ยิงพลัง 4 ธาตุใส่เป้าหมายเดียว", "คุกผลึกเหมันต์ • ชะลอในวง ผลึกระเบิด 2 จังหวะ", "บรรจบแห่งดวงดาว • ดึงศัตรูทั่วไปเข้าศูนย์กลาง ระเบิด 3 ระลอก", "โนวากำเนิดธาตุ • รวม 4 ธาตุเป็นแกนพลัง ปล่อยคลื่น 4 ระลอก", "สกิลเทพ • วงแหวนจักรวาลซ้อนสามชั้น ดาวตกถล่ม 4 ระลอก ปิดด้วยแกนกำเนิดจักรวาลระเบิด มึน 1.5 วิ"],
	&"priest": ["สายใยศักดิ์สิทธิ์ • แสงเชื่อมศัตรูสูงสุด 5 ตัว ฟื้น HP ทีม 12%", "ปีกพิทักษ์เซราฟ • โล่ทีมดูดซับ 25% ของ HP สูงสุด นาน 1 นาที", "วิหารศักดิ์สิทธิ์ • ร่ายค้าง 10 วิ (ระหว่างนั้นขยับ โจมตี ใช้สกิลอื่นไม่ได้) วงรัศมี 8 ม. ฟื้น HP 6% ทุก 2 วิ รวม 5 ครั้ง ให้ตัวเอง ปาร์ตี้ และสมาชิกกิลด์ทุกคนที่ยืนในวง • ทีมต้านความเสียหาย 15% นาน 1 นาที", "รุ่งอรุณแห่งการกอบกู้ • คลื่นศักดิ์สิทธิ์ 3 ครั้ง ทำดาเมจหมู่และฟื้น HP ทีมรวม 30%", "สกิลเทพ • เทวทูตเสด็จลงพร้อมเสาแสง 5 ระลอก ทำดาเมจหมู่ ฟื้น HP ทีม 8% ทุกระลอก (รวม 40%)"],
	&"summoner": ["ราชาวานรวายุ • อัญเชิญราชาวานรแห่งสายลม 2 นาที ฟาดกระบองระยะประชิด • สกิล 1 พายุวานร โจมตีหมู่รอบตัว • สกิล 2 กระบองฟาดพื้น โจมตีหมู่และมึน 5 วิ", "กระแสเลวีอาธาน • อสูรทะเลและคลื่นกวาดด้านหน้า 3 ครั้ง", "ราชสำนักภูต • ผู้ร่ายและอสูรของตัวเองโจมตี +55% ป้องกัน +40% นาน 1 นาที", "โพไซดอนจ้าวสมุทร • อัญเชิญจ้าวสมุทร 2 นาที ยิงลูกน้ำระยะไกล • สกิล 1 คลื่นน้ำวน โจมตีหมู่และมึน 5 วิ • สกิล 2 ผลึกน้ำแข็ง โจมตีหมู่และแช่แข็ง 5 วิ • คลื่นยักษ์ก่อนจากไป", "สกิลเทพ • อัญเชิญจักรพรรดิมังกรสวรรค์โฉบวนสนาม 4 ระลอก ปิดด้วยมังกรพุ่งลงกลางวง มึน 1.5 วิ"],
	&"defender": ["โล่ไททันพิฆาต • ทุบพื้นด้วยโล่ยักษ์ 2 จังหวะ มึน 1.5 วิ", "โล่พิพากษาเด้ง • ขว้างโล่แสงถล่มพื้นที่ 3 ครั้ง ลดเกราะ 20% นาน 6 วิ", "อีจิสอมตะ • ฟื้น HP 40% ลดความเสียหาย 35% ป้องกัน +120% โล่ดูดซับ 35% ของ HP สะท้อนความเสียหาย 30% นาน 1 นาที (เฉพาะตัว)", "ปราการสวรรค์ • ต้องสวมปีก บินขึ้นแล้วกระแทกโล่แสงยักษ์ลงพื้น 4 ระลอก ศัตรูมึนและหันมาโจมตีคุณ", "สกิลเทพ • กำแพงโล่ทวยเทพล้อมรอบตัว โล่เทพยักษ์กระแทก 5 ระลอก มึน 2 วิ ศัตรูหันมาโจมตีคุณ"],
	&"assassin": ["คมเงาฉีกสะบั้น • ฟันมีดคู่ไขว้เป็นกากบาทรอบตัว 2 จังหวะ ศัตรูติดเลือดไหล 5 วิ", "ประหารเงา • ฟันเป้าหมายเดียวต่อเนื่อง 6 ฮิต ฮิตสุดท้ายแรงสุด ลดเกราะ 20% นาน 6 วิ", "ม่านราตรี • คริติคอล +20% หลบ +15% โจมตี +40% นาน 1 นาที (เฉพาะตัว)", "บทเพลงสุริยคราส • ต้องสวมปีก บินขึ้นกลางฟ้ามืด โปรยมีดเงาลงพื้นที่ 5 ระลอก ศัตรูมึน 1.5 วิ", "สกิลเทพ • สุริยคราสมืดเหนือรอบตัว คมเงาไขว้ฟัน 4 ระลอก ปิดด้วยจันทร์เสี้ยวมรณะ ศัตรูเลือดไหล 6 วิ"],
	&"darklord": ["นรกโกลาหล • คทาปักพื้น เพลิงมืดปะทุเป็นวงรอบตัว 2 จังหวะ ศัตรูติดไฟ 5 วิ", "ราชันอีกา • อีกาเงายักษ์โฉบเป้าหมายเดียว 6 ครั้ง ครั้งสุดท้ายแรงสุด ลดเกราะ 20% นาน 6 วิ", "อาณาจักรแห่งลอร์ด • โจมตี +45% ป้องกัน +35% คริติคอล +10% นาน 1 นาที (เฉพาะตัว)", "มหาวิบัติจักรพรรดิ • ต้องสวมผ้าคลุม ลอยขึ้นกลางฟ้า ฟาดสายฟ้าและเพลิงมืดลงพื้นที่ 5 ระลอก ศัตรูมึน 1.5 วิ", "สกิลเทพ • บัลลังก์อเวจีผุดขึ้น สายฟ้าและเพลิงมืด 4 ระลอก ปิดด้วยมงกุฎจักรพรรดิถล่มสนาม มึน 1.5 วิ ศัตรูติดไฟ 5 วิ"],
	&"bard": ["โหมโรงแสงดาว • โน้ตดาวตกถล่มพื้นที่เป้าหมาย 3 จังหวะ ศัตรูอ่อนแรง 15% นาน 6 วิ", "โซนาตาสลายใจ • ยิงโน้ตใส่เป้าหมายเดียวต่อเนื่อง 6 จังหวะ จังหวะสุดท้ายแรงสุด เกราะแตก 25% นาน 8 วิ", "เวทีสรวงสวรรค์ • ไม่ใช่เพลง ใช้คู่กับเพลงได้ ทีมในระยะโจมตี +45% ป้องกัน +35% คริ +10% ลดดาเมจ 8% นาน 1 นาที", "อังกอร์แห่งจักรวาล • ต้องสวมปีก บินขึ้นบรรเลงกลางฟ้า ห่าดาวโน้ต 5 ระลอกถล่มพื้นที่ มึน 1.5 วิ ศัตรูอ่อนแรง 20% นาน 8 วิ", "สกิลเทพ • ไม่ใช่เพลง ใช้คู่กับเพลงได้ วงดุริยางค์ทวยเทพบรรเลงเหนือสนาม คลื่นเสียง 5 ระลอก มึน 1.5 วิ ศัตรูอ่อนแรง 20% นาน 8 วิ"],
	&"muaythai": ["นาคาพันหมัด • หมัดเพลิงพันรอบตัว 2 จังหวะ ศัตรูติดไฟ 5 วิ", "เข่าสุริยะพันครั้ง • เข่าและศอกใส่เป้าหมายเดียวต่อเนื่อง 6 ฮิต ฮิตสุดท้ายแรงสุด มึน 1.5 วิ", "ปฏิญาณวงประเจียด • ATK +90% คริ +20% วิ่งเร็ว +15% ลดความเสียหาย 20% ตีแล้วฟื้นเลือดเพิ่ม 8% ของดาเมจ นาน 1 นาที (เฉพาะตัว)", "หนุมานแผลงฤทธิ์ • ต้องสวมผ้าคลุม อัญเชิญหนุมานตัวจริงมาสู้ข้างตัว 20 วิ เหาะไล่ตีศัตรูรอบตัวทีละตัวด้วยตรีเพชรและแม่ไม้มวยไทย หาวเป็นดาวเป็นเดือน ปิดท้ายด้วยตรีเพชรทุบพื้น มึน 1.5 วิ ศัตรูกระเด็น 4 เมตร", "สิบเศียรสิบกรสะท้านสามภพ • แปลงร่างเป็นทศกัณฐ์ 20 วิ ตัวใหญ่ขึ้น ทุกหมัดธรรมดาแรงขึ้น 3 เท่า โดนศัตรูรอบตัว 5 เมตรและติดไฟ ครบเวลาปิดท้ายด้วยหมัดยักษ์ทุบพื้นรอบตัว มึน 1.5 วิ ศัตรูติดไฟ 6 วิ ใช้คอมโบทั้งหมดเพิ่มพลัง"],
	&"gunslinger": ["ดาวตกกระสุนรูน • ยิงกระสุนรูนขึ้นฟ้าแตกเป็นดาวตกถล่มพื้นที่เป้าหมาย 3 จังหวะ ศัตรูช้าลง 2 วิ", "หกนัดประหาร • รัวปืนคู่ใส่เป้าหมายเดียว 6 นัด นัดสุดท้ายแรงสุด เกราะแตก 20% นาน 6 วิ (ใช้กระสุนรูนในลูกโม่ +4% ต่อนัด)", "ลูกโม่เกินพิกัด • บรรจุกระสุนรูนเต็มลูกโม่ โจมตี +45% คริ +12% วิ่งเร็ว +10% นาน 1 นาที (เฉพาะตัว)", "วอลทซ์ปืนเหนือเมฆา • ต้องสวมปีก ลอยขึ้นกลางฟ้าหมุนตัวยิงห่ากระสุนรูนลงพื้นที่ 5 ระลอก ศัตรูมึน 1.5 วิ", "สกิลเทพ • ปืนวิญญาณนับร้อยกระบอกลอยเต็มฟ้าเหนือวงเวทลำกล้อง ยิงระดมเข้าหาจุดเดียว 4 ระลอก ปิดด้วยลำกล้องสวรรค์ยักษ์ยิงพิพากษาลงกลางสนาม มึน 1.5 วิ เกราะแตก 25% นาน 8 วิ"],
	&"lunar": ["จันทร์เสี้ยวพันดวง • ห่าใบจันทร์เสี้ยวพุ่งเป็นรูปพัดถล่มพื้นที่เป้าหมาย 3 จังหวะ ศัตรูช้าลง 2 วิ (จันทร์เพ็ญ: ฟื้น HP ทีม 3% · จันทร์ดับ: แรงขึ้น 20%)", "จันทร์ซ้อนจันทร์ • ดวงจันทร์ 3 ดวงเรียงซ้อนกัน ยิงลำแสงรวมใส่เป้าหมายเดียว 6 จังหวะ จังหวะสุดท้ายแรงสุด เกราะแตก 20% นาน 6 วิ (จันทร์ดับ: แรงขึ้น 25%)", "ม่านแสงจันทร์ • ม่านจันทร์เสี้ยวกางคลุมทีมในระยะ โล่ดูดซับ 20% ของ HP สูงสุด พลังป้องกัน +30% ฟื้นฟู HP 20% นาน 1 นาที", "ทะเลดาว • ต้องสวมปีก ลอยขึ้นกลางฟ้าเปลี่ยนสนามเป็นทะเลดาว ห่าดาวตก 5 ระลอกถล่มพื้นที่ ศัตรูมึน 1.5 วิ ทีมในวงฟื้น HP ทุกระลอก", "สกิลเทพ • ร่างเทพีจันทรายักษ์โปร่งแสงเสด็จลงเหนือสนาม ฟันใบจันทร์ทั้งสนาม 4 ระลอก ปิดด้วยจันทร์เต็มดวงระเบิดกลางสนาม มึน 1.5 วิ เกราะแตก 25% นาน 8 วิ ทีมฟื้น HP ทุกระลอก"],
	&"mechanic": ["ห่าระเบิดเหล็กกล้า • ยิงระเบิดเฟืองขึ้นฟ้าแตกเป็นห่าระเบิดถล่มพื้นที่เป้าหมาย 3 จังหวะ ศัตรูติดไฟ 5 วิ", "ค้อนลูกสูบพันตัน • ลูกสูบในหัวค้อนอัดแรงแล้วทุบเป้าหมายเดียวต่อเนื่อง 6 จังหวะ จังหวะสุดท้ายแรงสุด เกราะแตก 20% นาน 6 วิ", "เกราะจักรกลสงคราม • สวมโครงเกราะจักรกลทั้งตัว พลังป้องกัน +80% ลดความเสียหาย 20% โล่ดูดซับ 20% ของ HP พลังโจมตี +30% นาน 1 นาที (ตัวเองและเพื่อนในปาร์ตี้)", "ป้อมปืนเหนือเมฆา • ต้องสวมปีก บินขึ้นกลางฟ้ากางป้อมปืนกลไก ยิงห่ากระสุนลงพื้นที่ 5 ระลอก ศัตรูมึน 1.5 วิ", "สกิลเทพ • ทั่งตีเหล็กยักษ์ของทวยเทพลอยเหนือสนาม ค้อนเทพทุบทั่งส่งคลื่นเหล็กหลอมถล่มพื้นที่ 4 ระลอก ปิดด้วยค้อนเทพยักษ์ทุบกลางสนาม มึน 1.5 วิ เกราะแตก 25% นาน 8 วิ"],
	&"parasol": ["พายุหิมะบุปผา • พายุกลีบดอกไม้ขาวชมพูถล่มพื้นที่เป้าหมาย 3 จังหวะ ศัตรูอ่อนแรง 15% นาน 6 วิ", "ศรพันกลีบ • กลีบดอกไม้พันกลีบรวมเป็นศรแสงพุ่งใส่เป้าหมายเดียว 6 จังหวะ จังหวะสุดท้ายแรงสุด เกราะแตก 20% นาน 6 วิ", "ฉัตรหยกคุ้มกาย • ฉัตรหยกลอยเหนือหัว พลังป้องกัน +50% ลดความเสียหาย 15% หลบหลีก +8% พลังโจมตี +30% นาน 1 นาที", "ฟ้าร้อยร่ม • ร่มเวทย์ร้อยคันลอยเต็มฟ้าแล้วทิ้งตัวถล่มพื้นที่กว้างทีละระลอก ศัตรูมึนงง 1.5 วิ", "ร่มเทพีสายฝน • เทพีสายฝนกางร่มยักษ์เหนือสนาม ฝนแสงสายรุ้งถล่ม 4 ระลอกแล้วร่มยักษ์ปิดฉาก ศัตรูมึนงง 1.5 วิ เกราะแตก 25% นาน 8 วิ"],
}

static func pool(cls: StringName) -> Array:
	var out: Array = []
	if not IDS.has(cls): return out
	for i in IDS[cls].size():
		var melee := cls in [&"warrior", &"lancer", &"defender", &"assassin", &"darklord", &"muaythai", &"mechanic"]
		var gun := cls == &"gunslinger"
		var s := {"id": IDS[cls][i], "name": NAMES[cls][i], "desc": DESCS[cls][i], "class": cls,
			"level": 100, "star": (i + 1) * 50 if i < 4 else GOD_STAR, "mp": [100, 140, 170, 240, 300][i], "cd": [14.0, 19.0, 32.0, 48.0, 60.0][i],
			"shape": "blast", "range": 12.0, "radius": 6.5 + i * 0.6, "mult": [15.0, 23.0, 25.0, 38.0, float(GOD_MULT[cls])][i],
			"hit_delay": [0.48, 0.62, 0.8, 1.2, 1.5][i], "anim": "2H_Melee_Attack_Stab" if cls == &"lancer" else "Block_Attack" if cls == &"defender" else "Dualwield_Melee_Attack_Chop" if cls == &"assassin" else "Spellcast_Raise" if cls == &"darklord" else "Spellcast_Raise" if cls == &"bard" else "Unarmed_Melee_Attack_Punch_A" if cls == &"muaythai" else "Spellcast_Shoot" if gun else "1H_Melee_Attack_Chop" if melee else "2H_Ranged_Shoot" if cls == &"archer" else "Spellcast_Raise",
			"vfx": &"light", "color": Color("ffc85a") if cls == &"mechanic" else Color("ff8aa8") if cls == &"parasol" else Color("ffd36b") if cls == &"warrior" else Color("a8d0ff") if cls == &"defender" else Color("b58cff") if cls == &"assassin" else Color("e8b64a") if cls == &"darklord" else Color("ff9ad2") if cls == &"bard" else Color("ffa040") if cls == &"muaythai" else Color("5ae8f0") if gun else Color("86e4ff") if cls in [&"archer", &"lancer"] else Color("c4a1ff") if cls == &"mage" else Color("fff0b0") if cls == &"priest" else Color("79dfce"),
			"icon": "star", "gesture": "thrust" if cls == &"lancer" else "cleave" if melee else "aim" if cls in [&"archer", &"gunslinger"] else "raise"}
		match String(s.id):
			"lionfang_cleave": s.merge({"shape":"burst", "range":5.0, "radius":7.0, "gesture":"cross_cut"}, true)
			"crown_breaker": s.merge({"shape":"single", "range":3.5, "mult":27.0, "gesture":"execution", "fx":{"shred": [0.2,6.0]}}, true)
			"royal_vanguard": s.merge({"shape":"self", "mult":0.0, "gesture":"ward", "fx":{"buff":{"def":0.6,"guard":0.22,"secs":60.0}}},true)
			"celestial_swordfall": s.merge({"requires_wings":true,"hit_delay":1.6,"gesture":"raise", "radius":8.0},true)
			"moonpiercer": s.merge({"shape":"single","range":14.0,"line":true,"width":1.5,"length":18.0},true)
			"hunters_verdict": s.merge({"shape":"single","range":14.0,"mult":27.0,"gesture":"volley"},true)
			"sylph_step": s.merge({"shape":"self","mult":0.0,"gesture":"weave","fx":{"buff":{"atk":0.35,"speed":0.25,"dodge":0.15,"secs":60.0}}},true)
			"celestial_hunt": s["gesture"]="skyshot"
			"spiral_impaler": s.merge({"shape":"single","range":6.0,"line":true,"width":1.7,"length":13.0},true)
			"heartseeker": s.merge({"shape":"single","range":4.8,"mult":27.0},true)
			"aegis_formation": s.merge({"shape":"self","mult":0.0,"gesture":"ward","fx":{"buff":{"def":0.45,"guard":0.28,"secs":60.0}}},true)
			"worldsplitter": s.merge({"shape":"burst","radius":10.0,"gesture":"ground_slam"},true)
			"arcane_prism": s.merge({"shape":"single","range":12.0,"gesture":"bolt"},true)
			"crystal_prison": s["fx"]={"slow":4.0}
			"astral_convergence": s["gesture"]="channel"
			"genesis_nova": s["gesture"]="channel"
			"sanctified_chain": s.merge({"shape":"chain","hits":5,"mult":17.0,"gesture":"bolt"},true)
			"seraph_aegis": s.merge({"shape":"self","mult":0.0,"gesture":"prayer","fx":{"buff":{"shield":0.25,"secs":60.0}}},true)
			"sacred_sanctuary": s.merge({"shape":"self","mult":0.0,"gesture":"prayer","radius":8.0,"fx":{"buff":{"guard":0.15,"secs":60.0}}},true)
			"dawn_salvation": s["gesture"]="channel"
			"moonwolf_pact": s.merge({"shape":"summon","gesture":"invoke","mult":16.0,"summon":{"kind":"wind_king","count":1,"secs":120.0}},true)
			"leviathan_surge": s.merge({"shape":"burst","radius":10.0,"mult":28.0,"gesture":"raise"},true)
			"spirit_court": s.merge({"shape":"self","mult":0.0,"gesture":"invoke","fx":{"buff":{"atk":0.55,"def":0.4,"secs":60.0}}},true)
			"titan_shieldbreak": s.merge({"shape":"burst", "range":5.0, "radius":7.0, "gesture":"ground_slam", "fx":{"stun":1.5}}, true)
			"judgment_rebound": s.merge({"shape":"blast", "range":12.0, "radius":6.0, "gesture":"cleave", "fx":{"shred":[0.2,6.0]}}, true)
			"eternal_aegis": s.merge({"shape":"self", "mult":0.0, "gesture":"ward", "radius":8.0, "fx":{"heal":0.4, "buff":{"guard":0.35, "def":1.2, "shield":0.35, "reflect":0.3, "secs":60.0}}}, true)
			"heavens_bulwark": s.merge({"shape":"burst", "requires_wings":true, "hit_delay":1.3, "radius":10.0, "gesture":"ground_slam", "fx":{"stun":1.5, "taunt":4.0}}, true)
			"umbral_lacerate": s.merge({"shape":"burst", "range":5.0, "radius":5.0, "mult":7.5, "gesture":"cross_cut", "fx":{"burn":[0.35,5.0]}}, true)
			"shadow_execution": s.merge({"shape":"single", "range":3.6, "mult":27.0, "gesture":"execution", "fx":{"shred":[0.2,6.0]}}, true)
			"veil_of_night": s.merge({"shape":"self", "mult":0.0, "gesture":"weave", "radius":8.0, "anim":"Dodge_Backward", "fx":{"buff":{"crit":0.2, "dodge":0.15, "atk":0.4, "secs":60.0}}}, true)
			"eclipse_requiem": s.merge({"shape":"burst", "requires_wings":true, "hit_delay":1.4, "radius":6.5, "mult":18.0, "gesture":"raise", "fx":{"stun":1.5}}, true)
			"chaos_inferno": s.merge({"shape":"burst", "range":5.0, "radius":6.0, "mult":7.5, "gesture":"ground_slam", "fx":{"burn":[0.4,5.0]}}, true)
			"raven_sovereign": s.merge({"shape":"single", "range":10.0, "mult":27.0, "gesture":"bolt", "fx":{"shred":[0.2,6.0]}}, true)
			"lords_dominion": s.merge({"shape":"self", "mult":0.0, "gesture":"invoke", "radius":8.0, "anim":"Cheer", "fx":{"buff":{"atk":0.45, "def":0.35, "crit":0.1, "secs":60.0}}}, true)
			"imperial_cataclysm": s.merge({"shape":"blast", "requires_wings":true, "hit_delay":1.4, "radius":7.5, "mult":38.0, "gesture":"raise", "fx":{"stun":1.5}}, true)
			# Bard: the overture calls star-notes from the sky (raise), the sonata is a tense strum,
			# the stage a song (serenade) and the encore a long crescendo.
			"starlight_overture": s.merge({"shape":"blast", "range":12.0, "radius":6.5, "mult":14.0, "gesture":"raise", "fx":{"weaken":[0.15,6.0]}}, true)
			"heartbreak_sonata": s.merge({"shape":"single", "range":12.0, "mult":27.0, "gesture":"strum", "fx":{"shred":[0.25,8.0]}}, true)
			"celestial_stage": s.merge({"shape":"self", "mult":0.0, "gesture":"serenade", "radius":8.0, "anim":"Cheer", "fx":{"buff":{"atk":0.45, "def":0.35, "crit":0.1, "guard":0.08, "secs":60.0}}}, true)
			"cosmic_encore": s.merge({"shape":"blast", "requires_wings":true, "hit_delay":1.4, "radius":7.5, "mult":36.0, "gesture":"crescendo", "fx":{"stun":1.5, "weaken":[0.2,8.0]}}, true)
			# The Muay Thai fighter: a burning coil of punches, a barrage of knees, the ring vow
			# (the fighter's own guard), หนุมาน called to fight beside it for 20 s ("companion":
			# HanumanAvatar: the whole multiplier spread over his blows, the stun and kick his
			# last), and the god fist.
			"naga_coil_fist": s.merge({"shape":"burst", "range":5.0, "radius":6.5, "mult":7.5, "gesture":"storm_spin", "fx":{"burn":[0.4,5.0]}}, true)
			"solar_knee_barrage": s.merge({"shape":"single", "range":3.6, "mult":27.0, "gesture":"dual_chop", "fx":{"stun":1.5, "combo":6}}, true)
			"vow_of_the_ring": s.merge({"shape":"self", "mult":0.0, "gesture":"resolve", "radius":8.0, "anim":"Cheer", "fx":{"buff":{"atk":0.9, "crit":0.2, "speed":0.15, "guard":0.2, "hit_heal":0.08, "secs":60.0, "self_only":true}}}, true)
			"heaven_ring_cataclysm": s.merge({"shape":"blast", "requires_wings":true, "hit_delay":1.4, "radius":7.5, "mult":38.0, "gesture":"raise", "fx":{"stun":1.5, "kick":4.0}, "companion":{"kind":"hanuman", "secs":20.0}}, true)
			# The gunslinger: rune meteors on the target, six rounds on one foe (spending the
			# chamber), the overdrive (fills the chamber), the aerial waltz and the god volley.
			"rune_meteor_salvo": s.merge({"shape":"blast", "range":12.0, "radius":6.5, "mult":14.0, "gesture":"skyshot", "fx":{"slow":2.0}}, true)
			"hexa_execution": s.merge({"shape":"single", "range":12.0, "mult":20.0, "gesture":"volley", "fx":{"shred":[0.2,6.0], "rune":0.04}}, true)
			"chamber_overdrive": s.merge({"shape":"self", "mult":0.0, "gesture":"weave", "radius":8.0, "anim":"Cheer", "fx":{"load":6, "buff":{"atk":0.45, "crit":0.12, "speed":0.1, "secs":60.0}}}, true)
			"sky_gun_waltz": s.merge({"shape":"blast", "requires_wings":true, "hit_delay":1.4, "radius":7.5, "mult":30.0, "gesture":"raise", "fx":{"stun":1.5}}, true)
			"eclipse_sovereign": s.merge({"shape":"summon","gesture":"channel","mult":22.0,"summon":{"kind":"poseidon","count":1,"secs":120.0}},true)
			# Three Realms Fist's burn is the old 0.45 ATK/s scaled with its multiplier (56.7 ->
			# 21: GOD_MULT 90 -> 40 and the Muay Thai star pair), so ThotsakanForm's 14 s of
			# burn keeps the same share of the form beside its blows (thotsakan_form_test).
			# God-tier (GOD_STAR): each an area finale of five contacts (GOD_BEATS) and the
			# strongest skill of its class; the Bard's is an attack, never a song.
			"divine_edict": s.merge({"shape":"blast", "range":13.0, "radius":9.0, "gesture":"raise", "fx":{"stun":1.5, "shred":[0.25,8.0]}}, true)
			"sunfall_volley": s.merge({"shape":"blast", "range":15.0, "radius":9.0, "gesture":"skyshot", "fx":{"slow":4.0}}, true)
			"heavenrend_spear": s.merge({"shape":"burst", "range":5.0, "radius":9.0, "gesture":"ground_slam", "fx":{"shred":[0.25,8.0]}}, true)
			"astral_apocalypse": s.merge({"shape":"blast", "range":14.0, "radius":9.5, "gesture":"channel", "fx":{"stun":1.5}}, true)
			"seraphic_judgment": s.merge({"shape":"blast", "range":13.0, "radius":9.0, "gesture":"channel"}, true)
			"celestial_dragon_emperor": s.merge({"shape":"blast", "range":14.0, "radius":9.5, "gesture":"invoke", "fx":{"stun":1.5}}, true)
			"pantheon_bastion": s.merge({"shape":"burst", "range":5.0, "radius":10.0, "gesture":"ground_slam", "fx":{"stun":2.0, "taunt":4.0}}, true)
			"death_gods_eclipse": s.merge({"shape":"burst", "range":5.0, "radius":9.0, "gesture":"raise", "fx":{"burn":[0.45,6.0]}}, true)
			"abyssal_throne": s.merge({"shape":"blast", "range":13.0, "radius":9.0, "gesture":"raise", "fx":{"stun":1.5, "burn":[0.4,5.0]}}, true)
			"three_realms_fist": s.merge({"shape":"burst", "range":5.0, "radius":9.0, "gesture":"ground_slam", "fx":{"stun":1.5, "burn":[0.17,6.0], "combo_power":0.02}}, true)
			"bomb_barrage": s.merge({"shape": "blast", "range": 12.0, "radius": 6.5, "gesture": "raise", "fx": {"burn": [0.35, 5.0]}}, true)
			"piston_crusher": s.merge({"shape": "single", "range": 3.5, "mult": 20.0, "gesture": "execution", "fx": {"shred": [0.2, 6.0]}}, true)
			"war_machine_frame": s.merge({"shape": "self", "mult": 0.0, "gesture": "ward", "fx": {"buff": {"def": 0.8, "guard": 0.2, "shield": 0.2, "atk": 0.3, "secs": 60.0}}}, true)
			"sky_turret": s.merge({"shape": "blast", "requires_wings": true, "hit_delay": 1.4, "radius": 8.0, "gesture": "raise", "fx": {"stun": 1.5}}, true)
			"forge_god_hammer": s.merge({"shape": "burst", "range": 5.0, "radius": 9.0, "gesture": "ground_slam", "fx": {"stun": 1.5, "shred": [0.25, 8.0]}}, true)
			"petal_blizzard": s.merge({"shape": "blast", "range": 12.0, "radius": 6.5, "mult": 14.0, "gesture": "raise", "fx": {"weaken": [0.15, 6.0]}}, true)
			"thousand_petal_lance": s.merge({"shape": "single", "range": 12.0, "mult": 25.0, "gesture": "bolt", "fx": {"shred": [0.2, 6.0]}}, true)
			"jade_canopy": s.merge({"shape": "self", "mult": 0.0, "gesture": "ward", "anim": "Spellcast_Raise", "fx": {"buff": {"def": 0.5, "guard": 0.15, "dodge": 0.08, "atk": 0.3, "secs": 60.0}}}, true)
			"sky_of_umbrellas": s.merge({"shape": "blast", "requires_wings": true, "hit_delay": 1.4, "radius": 7.5, "mult": 34.0, "gesture": "raise", "fx": {"stun": 1.5}}, true)
			"rain_goddess_parasol": s.merge({"shape": "blast", "range": 13.0, "radius": 9.0, "gesture": "channel", "fx": {"stun": 1.5, "shred": [0.25, 8.0]}}, true)
			"thousand_crescents": s.merge({"shape": "blast", "range": 12.0, "radius": 6.5, "mult": 14.0, "gesture": "raise", "fx": {"slow": 2.0, "moon_heal": 0.03, "moon_edge": 0.2}}, true)
			"triple_moon_beam": s.merge({"shape": "single", "range": 12.0, "mult": 24.0, "gesture": "bolt", "fx": {"shred": [0.2, 6.0], "moon_edge": 0.25}}, true)
			"moonveil_aegis": s.merge({"shape": "self", "mult": 0.0, "gesture": "prayer", "radius": 8.0, "anim": "Spellcast_Raise", "fx": {"heal": 0.2, "buff": {"shield": 0.2, "def": 0.3, "secs": 60.0}}}, true)
			"sea_of_stars": s.merge({"shape": "blast", "requires_wings": true, "hit_delay": 1.4, "radius": 7.5, "mult": 32.0, "gesture": "raise", "fx": {"stun": 1.5, "moon_heal": 0.04, "moon_edge": 0.2}}, true)
			"moon_goddess_descent": s.merge({"shape": "blast", "range": 13.0, "radius": 9.0, "gesture": "channel", "fx": {"stun": 1.5, "shred": [0.25, 8.0], "moon_heal": 0.04, "moon_edge": 0.2}}, true)
			"heavens_barrel_judgment": s.merge({"shape":"blast", "range":13.0, "radius":9.0, "gesture":"skyshot", "fx":{"stun":1.5, "shred":[0.25,8.0], "rune":0.03}}, true)
			"divine_symphony": s.merge({"shape":"blast", "range":13.0, "radius":9.0, "gesture":"crescendo", "fx":{"stun":1.5, "weaken":[0.2,8.0]}}, true)
		s["mult"] = float(s.mult) * ClassData.skill_tune(cls, 100, true, String(s.shape))
		out.append(s)
	return out

## A god-tier skill: the fifth and strongest star skill of its class (GOD_STAR stars), and
## the Ascension's ultimate above it (AscendSkillData); the Ascension's buff (shape "self")
## plays as a star buff, never a god-tier attack.
static func is_god(skill: Dictionary) -> bool:
	return int(skill.get("star", 0)) >= GOD_STAR and String(skill.get("shape", "")) != "self"

static func unlock_label(skill: Dictionary) -> String:
	return "ดาว %d" % int(skill.star) if skill.has("star") else "Lv.%d" % int(skill.get("level",1))
