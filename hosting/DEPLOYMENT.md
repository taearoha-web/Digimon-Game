# วิธีนำ Toon Tale ขึ้นระบบ

เว็บที่อยู่ใน `game-source/docs/play` เป็นเกม v0.9.4 build afb9ddca สำเร็จรูป ไม่ต้องรัน Godot เพื่อใช้งานเว็บชุดนี้

## 1. ระบบครบ: Cloudflare Worker + D1 + Static Assets

ใช้ `hosting/worker` ซึ่ง import API ตัวจริงจาก `hosting/accounts/server/accounts.js` แล้วเสิร์ฟไฟล์เกมจาก `game-source/docs/play` ทั้งเกมและ `/api/account/*` อยู่บนโดเมน HTTPS เดียวกัน

```sh
cd hosting/worker
npm install
cp wrangler.example.jsonc wrangler.jsonc
```

กำหนด `name` เป็น Worker ปลายทางที่เจ้าของอนุญาต และใส่ D1 `database_id`/`database_name` ของปลายทางจริง โดยรักษาชื่อ binding **DB** หากปรับปรุงระบบเดิมต้องชี้ฐานข้อมูลเดิมก่อน deploy ไม่ใช่สร้างฐานข้อมูลว่างทับ

สำหรับฐานข้อมูลใหม่เท่านั้น: สร้าง D1 ผ่านบัญชีเจ้าของ นำ ID ที่แพลตฟอร์มคืนมาใส่ config จากนั้นใช้ migration:

```sh
npx wrangler d1 migrations apply toon-tale-accounts --remote
npx wrangler deploy
```

ชื่อฐานข้อมูลในคำสั่งต้องตรงกับ `database_name` ที่เลือกไว้จริง ถ้าเป็นฐานข้อมูลเดิมที่มีตารางเหล่านี้อยู่แล้ว ห้ามรัน CREATE TABLE ชุดแรกซ้ำ ให้ตรวจ migration journal และ schema ก่อน

ทดสอบ API แบบ unauthenticated `/api/account/session` ต้องได้ `{"user":null}` และทดสอบ signup/login/save/history ด้วยบัญชี QA แยก ตามชุดทดสอบและสัญญา API ไม่ใช้ข้อมูลผู้เล่นจริงเป็น fixture

```sh
cd ../accounts
node tests/account.test.mjs
```

ต้องใช้ Node 24+ สำหรับ SQLite built-in ของชุดทดสอบ

ชุดทดสอบนี้เล่นเซฟที่เกมสร้างเองของทุกอาชีพ (`tests/fixtures/game_profiles.json` สร้างโดย `tests/tools/save_fixtures.tscn`: Vagabond, ทุกอาชีพที่ Lv.1 / Lv.23 หลังเปลี่ยนอาชีพ / Lv.100 พร้อมดาว เพื่อน AI ของสวมใส่ ปีก เควสต์รายวัน ดวล หอคอย กิลด์วอร์) ผ่านตัวตรวจเซฟของเซิร์ฟเวอร์ ถ้าเปลี่ยนรูปแบบเซฟหรือเพิ่มอาชีพ ให้สร้างไฟล์ใหม่แล้ว commit:

```sh
XDG_DATA_HOME=$(mktemp -d) godot --headless --path . res://tests/tools/save_fixtures.tscn
```

สำคัญ: การแก้ `server/accounts.js` (เช่นเพิ่มอาชีพใน `CLASSES`) มีผลกับผู้เล่นก็ต่อเมื่อรัน workflow "Deploy to Cloudflare" ใหม่เท่านั้น จนกว่าจะ deploy ผู้เล่นจะเห็น "เซิร์ฟเวอร์ไม่รับเซฟนี้ (HTTP 400 invalid_save: ...)" ในหน้าบัญชี

ข้อกำหนดสำคัญ: Secure/HttpOnly/SameSite cookie, exact Origin check และ X-Toon-Account-ID ต้องคงไว้ ทั้ง frontend/backend ที่แนบมารองรับแล้ว ไม่เปลี่ยนเป็นการส่งพาสเวิร์ดหรือ token ผ่าน URL และไม่เปิด cross-origin wildcard เพื่อแก้ login

## 2. ใช้ hosting เดิมแบบ Sites/Vinext

`hosting/sites-vinext` เก็บซอร์ส hosting เดิมครบ ยกเว้น public assets และ deployment identity ที่ต้องกำหนดตามโครงการปลายทาง

1. รัน `python3 handoff-tools/prepare_sites_source.py` จากรากแพ็ก เพื่อคัดลอก static assets ไปยัง `hosting/sites-vinext/public`
2. เตรียม `hosting/sites-vinext/.openai/hosting.json` โดยใช้ project ID จริงที่ได้จากระบบ Sites ของเจ้าของ คง `d1: "DB"` และฐานข้อมูลเดิม
3. `hosting.reference.json` เป็นข้อมูลอ้างอิงโครงการเดิม ไม่ใช่คำสั่งให้สร้างหรือเปลี่ยน Site โดยอัตโนมัติ
4. ติดตั้ง dependency ตาม `package-lock.json` แล้ว build จากโฟลเดอร์นี้ด้วย `node --import ./scripts/sites-env.mjs ./node_modules/vinext/dist/cli.js build`
5. ใช้ workflow save/deploy ของระบบปลายทาง และคง audience/database binding เดิม

README ฝั่ง backend เดิมมีชื่อไฟล์เก่าบางจุด (`account.mjs`, `migrations/`): ไฟล์จริงคือ `server/accounts.js` และ schema migration `drizzle/0000_quick_turbo.sql`

## 3. GitHub Pages / โฮสต์ static

นำ `game-source` ไปอัปเดต repo Godot แล้วตั้ง Pages ให้เสิร์ฟ `docs` โดยเกมจะอยู่ที่ `/play/` หรือจัด deploy directory ให้เสิร์ฟ `docs/play` เป็นรากเว็บตามโฮสต์นั้น

Pages ไม่มี backend `/api/account/*` จึงเล่นเกม/ใช้เซฟในเครื่องได้ แต่ระบบไอดี/พาสเวิร์ดและเซฟข้ามเครื่องต้องจัด backend ใน origin เดียวกัน เช่น Worker ที่ route โดเมนเกมทั้งหมด ไม่ใช่เอา API ไปคนละโดเมนแล้วปิด Origin protection

หน้ารวมภาพใน `docs/play/divine-sanctum` และ `star-expansion` มีลิงก์บางส่วนเริ่มด้วย `/` ตามโดเมนเกมเดิม หากเผยแพร่ใต้ subpath ของ GitHub Pages ให้ปรับเป็น relative URL ตามปลายทางก่อนเผยแพร่ URL `og:url`/`og:image` ในหน้าเกมต้องเปลี่ยนให้ตรงกับโดเมนปลายทางด้วย

## ตรวจหลังขึ้นระบบ

- หน้าโหลดแสดง v0.9.4 build afb9ddca สำหรับเว็บที่ไม่ได้ rebuild
- engine.*.gz.wasm และชิ้นส่วน pack.*.wasm ทุกชิ้นใน `window.TOON_PACK` ของหน้าเกมเปิดได้ครบ ขนาดตรง และไม่ถูกแปลง (ชิ้นที่ไม่เปลี่ยนใช้ชื่อเดิมข้ามบิลด์ ผู้เล่นจึงโหลดเฉพาะชิ้นที่เปลี่ยน)
- หน้าเกมโหลดไอคอน iPhone และภาพชุดย้อมสีใหม่ได้
- เข้าแมพวิหารบัวดาราด้วยตัวละครเลเวล 100 / 200 ดาว, ชุดตรงตามอาชีพ และบอสให้ 2 ชิ้นต่างช่อง
- ปีก 100 ดาว โหลดเซฟเดิมและสวมอุปกรณ์แยกชิ้นได้
- ทดสอบ login/save บนสองเครื่องและกรณี revision conflict; หากย้าย DB ต้องยืนยันการเล่นต่อด้วยบัญชีเดิม

รายละเอียดทรัพย์สินและใบอนุญาตอยู่ใน `game-source/ASSET_CREDITS.md` และ `game-source/assets/vendor/` โมเดลที่ผู้ใช้ส่งมาไม่ถูกระบุว่าเป็น CC0

## เปิดโลกใหม่ (ลบตัวละครทุกคน)

โลกเปิดใหม่ ศุกร์ 25 ธ.ค. 2026 เวลา 08:00 น. (WorldPlayers.START_UNIX = `START_UNIX` ใน hosting/worker/league.mjs, dungeon.mjs และ online/room.mjs = 1798160400)
ตัวละครและคลังรวมที่สร้างก่อน 06:00 น. วันนั้น (Game.WORLD_EPOCH = `WORLD_EPOCH` ใน hosting/accounts/server/accounts.js และ tools/web/accounts.js = 1798153200) ถูกลบเองทั้งในเครื่อง (Game.reopen_world), ตอนล็อกอิน (tools/web/accounts.js) และเซิร์ฟเวอร์ไม่ส่งคืน/ไม่รับเซฟเก่า (old_world)
ตัวละครที่สร้างด้วยบิลด์ใหม่ก่อนเวลาเปิดใช้ได้เลย แต่ปุ่มเล่นรอถึง 08:00 น. (บนเว็บไม่มีทางเข้าก่อน ทุกคนเริ่มพร้อมกัน; รันบนเดสก์ท็อปเข้าก่อนได้ด้วย TOON_EARLY=1 และเทสต์ในเบราว์เซอร์ใช้การเลื่อนนาฬิกาของหน้าเว็บ)
ผลศึกกิลด์ สถิติเวลาดันเจี้ยน ห้องออนไลน์ (บอสที่ล้ม แผงขายของ เขาวงกต) ของโลกก่อนไม่ถูกนับและไม่ถูกส่งออก หน้าเกมเก่าที่ยังเปิดค้างถูกตัดออกจากห้องออนไลน์พร้อมข้อความให้โหลดใหม่ หน้าเกมกับ worker จึงต้องขึ้นพร้อมกัน

ลำดับตอนเปิดโลกใหม่
1. ขึ้นบิลด์ใหม่ (หน้าเกม + worker ในครั้งเดียว)
2. Actions → "World reopening - remove every account's old characters" โหมด dry-run อ่านจำนวนที่จะลบ
3. รันอีกครั้งโหมด apply พร้อมพิมพ์ REOPEN: ล้างเซฟออนไลน์ทุกบัญชี ผลศึกกิลด์ และสถิติดันเจี้ยนของโลกก่อน (ไม่จำเป็นต่อการเล่น เพราะโค้ดไม่ใช้ของเก่าอยู่แล้ว)
   (หรือ `CLOUDFLARE_API_TOKEN=… CLOUDFLARE_ACCOUNT_ID=… DB_NAME=toon-tale-accounts node hosting/worker/boost-character.mjs reopen-all [--apply]`)
4. ตรวจหน้าเกม: ประกาศและตัวนับถอยหลังถูกต้อง ไม่มีตัวละครเก่า สร้างตัวละครใหม่ได้

ทุกเซฟที่เปลี่ยนถูกเก็บเป็น snapshot ก่อน บัญชี รหัสผ่าน และรหัสกู้คืนไม่ถูกแตะ ตัวละครที่สร้างหลังเปิดโลกใหม่ไม่ถูกลบ
