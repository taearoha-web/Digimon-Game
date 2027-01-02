# Toon Tale online play: protocol and client API

Real players who are signed in (the account system, `hosting/accounts`) meet in the
same world: they see each other, chat, party up, fight the same monsters, trade, duel
and go to the guild war together. Everything else (AI world players, offline play)
keeps working; when the connection drops the game carries on alone.

Free tier only: one Cloudflare Worker with one Durable Object (`WorldRoom`, SQLite
backed, WebSocket Hibernation API), next to the existing D1 account database.

## Transport

- `GET /api/online/ws` with `Upgrade: websocket`, same origin as the game, so the
  `__Host-toon_session` cookie goes along. The Worker checks the session in D1
  (`currentSession` in `hosting/accounts/server/accounts.js`); no session: 401.
  It then forwards the request to the Durable Object named `world`
  (`env.WORLD.idFromName("world")`) with the headers `x-toon-user-id` and
  `x-toon-username`. One room holds everyone (a few dozen players at most).
- Frames are JSON text: `{"t": "<type>", ...fields}`. Unknown types are ignored on
  both sides (forward compatible).
- One socket per account. A second socket of the same account replaces the first
  (the old one gets `{"t":"kicked","reason":"elsewhere"}` and is closed).
- Limits enforced by the server: frame <= 8 KB; at most 30 frames a second per socket
  (excess dropped silently); chat text trimmed to 120 characters; names come from the
  account, never from the client.
- Client sends `state` at most 8 times a second (5 on phones), only when it changed,
  plus once every 2 s as a heartbeat. Server drops a socket silent for 30 s.

## Player identity

`id` is the account user id (string). `name` is the character name chosen in game
(client supplied, trimmed to 16 chars, shown with the account username as fallback);
`user` is the account username (server supplied, trusted).

## Client -> server

| t | fields | meaning |
|---|---|---|
| `hello` | `w, name, cls, level, stars, look, zone, pos:[x,y,z], yaw, hp, max_hp, mount, acks?` | first frame after open; `acks: true` = this game answers a finished trade with `trade_ack` (see Trade); `w` = the world's opening this game knows (`WorldPlayers.START_UNIX`): missing or older than the server's (a page left open over a reopening) is answered `kicked` `old_world` and closed with 4000; `look` = the character's appearance dict (class, gear ids, colours, wings, plus levels) exactly as the game builds a FieldPlayer look |
| `state` | `pos, yaw, anim, hp, max_hp, zone, mount` | movement; `anim` is "idle", "run", "attack", "skill:<id>", "dead". For a จตุรเทพ skill the id, `pos`, `yaw` and the moment are all the others need to play its whole scene (`ChaturGhost`, a picture only) |
| `look` | `look, level, stars` | gear / appearance changed |
| `chat` | `ch:"world"\|"party"\|"whisper", text, to?` | `to` = target id for whisper |
| `who` | | ask for the full player list |
| `party_invite` | `to` | |
| `party_answer` | `from, ok:bool` | |
| `party_leave` | | |
| `party_kick` | `who` | leader only |
| `ent_snap` | `zone, ents:[[eid, x, z, yaw, hp, max_hp, flags]]` | zone host only, 4 per second: the shared monsters / fighters (see Shared combat) |
| `ent_hit` | `zone, eid, dmg, crit, skill?` | a party member hit a shared entity; relayed to the host |
| `pet_act` | `zone, k, e, p:[x,z]` | my own pet attacked (`k` "a") or cast skill `k` at shared entity `e` (0 none), hit point `p`; a picture for the others, never damage (see Pets) |
| `ent_event` | `zone, eid, ev, data` | host only: "spawn", "dead", "cast", "phase", "aggro", "ice" (`{s}`: held in ice that long), "ice_you" (`{to, s}`: an AI mage's ice closed on that player; 40 % of it, at most 4 s) ... relayed to the players the host serves in that zone |
| `wp_snap` | `zone, ps:[[index, x, z, yaw, anim, flags]]` | zone host only, 4 per second: the AI world players (see Shared world) |
| `wp_event` | `zone, index, ev, data` | zone host only: "skill", "bubble", "leave" (see Shared world) |
| `ai_chat` | `lines:[{ch:"world", speaker, text, color?, index?}]` | world host only: the AI world-channel chat (see Shared world) |
| `announce` | `kind, what, cls, zone` | my jackpot drop (`kind` "jackpot") or rare-dragon kill (`kind` "rare"), for everyone online; fields only, never text (see Announcements) |
| `boss_kill` | `zone, by, ai` | the field boss of my open zone fell in the game that runs its monsters (I host it, or I am alone there); `by` a real player's id in that zone who took it ("" me), `ai` a world player's name of my game (see Field bosses) |
| `maze_hit` | `to, dmg, crit` | my hit on another real player in เขาวงกตหนึ่งในใต้หล้า (both in zone `maze_war`), relayed at most 15 a second (see The maze) |
| `maze_kill` | `victim, ai, by?` | a kill in the maze my game saw: mine (no `by`), or, from the game running the maze's world players, a real player `by` taking one of them |
| `maze_down` | `by` | I fell in the maze to real player `by` (my game decides my falls) |
| `trade_req` | `to` | |
| `trade_answer` | `from, ok` | |
| `trade_offer` | `items:[item dict], gold` | replaces my offer; unlocks both sides |
| `trade_lock` | | |
| `trade_confirm` | | both locked, both confirm -> server sends `trade_done` |
| `trade_cancel` | | |
| `trade_ack` | `id, ok, undo?` | finished trade `id` is in my save (`ok` false: I no longer had what I gave, nothing changed here); `undo` true answers `trade_undo` (see Trade) |
| `duel_req` | `to` | |
| `duel_answer` | `from, ok` | |
| `pvp_hit` | `to, dmg, crit, skill?, fx?` | attacker-computed raw damage; the victim applies its own defence. `fx {ice: seconds}` (with `dmg` 0): the Mage's Chatur ice closed on it; its own game holds its hero 40 % of that, at most 4 s, not again within 30 s |
| `duel_over` | `loser` | sent by the side that fell |
| `gw_invite` | `room?` | party leader asks the party into the guild war (same match); `room`: a league round's room (below) |
| `gw_answer` | `ok` | |
| `gw_start` | `seed, plan` | leader (host) starts; relayed to accepted members |
| `stall_list` | `lots:[{lot, item, price}]` | publish my stall's current lots (PlayerStall) for real players; sent on connect and on every change |
| `stall_view` | `seller` | ask for a real player's stall |
| `stall_buy` | `seller, lot, price` | buy a lot (the buyer has the gold; it is taken on `stall_bought`) |
| `stall_sold` | `to, lot, item, price` | seller's answer: the lot is gone from my stall and I got the gold |
| `stall_refuse` | `to, lot` | seller's answer: already sold / unlisted |
| `friend_req` | `to` | ask a player who is online now to be friends; if that player already asked me we are friends at once (see Friends) |
| `friend_answer` | `from, ok:bool` | my answer to a waiting ask; the asker need not be online |
| `friend_del` | `id` | end a friendship (for both sides), or take back my own waiting ask |

## Server -> client

| t | fields |
|---|---|
| `welcome` | `you:{id,user}`, `players:[player]`, `party` (or null) |
| `join` | `player` = `{id, user, name, cls, level, stars, look, zone, pos, yaw, hp, max_hp, mount, party}` |
| `leave` | `id` |
| `state` | `id` + the state fields |
| `look` | `id, look, level, stars` |
| `chat` | `ch, from, user, name, text, to?` (whisper: only sender and target get it) |
| `players` | `players:[player]` (answer to `who`) |
| `party_invite` | `from, name` |
| `party` | `party:{id, leader, members:[id], away:[id]}` or `party:null` (sent to every member on any change); `away` = members whose connection dropped and who keep their place for the grace (below) |
| `host` | `zone, id` - who simulates the shared entities of my zone (open zone: everyone there; instanced zone: my party there); null: nobody shares, play alone |
| `whost` | `id` - the world host: whose game makes the AI world chat (null: nobody has said hello yet) |
| `ent_snap` / `ent_event` | relayed from the host, plus `from` |
| `ent_hit` | relayed to the host, plus `from` |
| `pet_act` | `from, zone, k, e, p` - another player's pet attacked / cast (see Pets) |
| `wp_snap` / `wp_event` | relayed from the zone host, plus `from` |
| `ai_chat` | relayed from the world host, plus `from` |
| `announce` | `from, user, name, kind, what, cls, zone` - another player's jackpot or rare-dragon kill; the client writes the line itself (see Announcements) |
| `boss_kill` | `zone, name, ago` - a field boss fell (see Field bosses) |
| `boss_state` | `bosses: [{zone, name, ago}]` - right after `welcome` when the server knows of any: each open zone's last field boss kill |
| `maze_hit` | `from, dmg, crit` - a real player's hit in the maze; my game applies my defence |
| `maze_kill` | `week, name, kills, ago, by, victim, ai` - a real player's kill credited by the server (not to the game that sent it) |
| `maze_board` | `week, rows: [{name, kills, ago}], champs` - right after `welcome` while the week's board has anyone |
| `trade_req` / `trade_answer` / `trade_offer` / `trade_lock` / `trade_confirm` / `trade_cancel` | relayed with `from`; the server keeps the trade session state |
| `trade_done` | `id, with, name, give:{items,gold}, get:{items,gold}` - apply it once: remove `give`, add `get`, answer `trade_ack` |
| `trade_undo` | the same fields - the other side no longer had its half of trade `id`: put mine back (or never apply it) |
| `duel_req` / `duel_answer` / `pvp_hit` / `duel_over` | relayed with `from` |
| `gw_invite` / `gw_answer` / `gw_start` | relayed with `from` within the party |
| `stall` | `seller, lots` (answer to `stall_view`; also pushed to viewers when the seller re-publishes) |
| `stall_buy` | relayed to the seller with `from` |
| `stall_bought` | `seller, lot, item, price` to the buyer (from the seller's `stall_sold`): pay `price`, add `item` |
| `stall_refuse` | relayed to the buyer with `from` |
| `friends` | `friends:[card], asks:[card], asked:[card]` - the whole of my lists: right after `welcome` (empty ones too) and after every change; `asks` = who asked me, `asked` = whom I asked, both still unanswered; card = `{id, name, cls, level, stars, online, ago}` (see Friends) |
| `error` | `code, text` (Thai, shown to the player) |
| `kicked` | `reason` (`elsewhere`, or `old_world`: reload the page) |

## Server behaviour in detail

What the server (`hosting/worker/online/room.mjs`) does where the tables above leave a
choice. The wire format is the one above; a few frames carry an extra field, which
clients may ignore.

- **Order.** `welcome` comes as soon as the socket opens, before the client's `hello`;
  its `players` (and `players` from `who`) never include yourself. Frames other than
  `hello` / `who` sent before `hello` are ignored. `join`, `state` and `look` are not
  echoed to the sender. `join` is sent again when a player sends `hello` again
  (treat it as an update).
- **`state` goes to everyone online**, whatever the zone; clients filter by `zone`.
- **Chat echo.** Every chat line, world and party included, comes back to its sender
  too: show chat lines from the server only. Whisper to someone not online:
  `error not_online`; party chat without a party: `error no_party`.
- **Party.** Any member may invite (the party fills at 5); only the leader kicks. The
  inviter gets `party_answer {from, ok}` (relayed) for a yes and a no. Invites, trade and
  duel requests expire after 60 s. A party left with one member ends (`party: null`).
  When the leader leaves or drops, the next connected member leads. A dropped
  connection (phone locked, app switched, network blip, idle drop, the room restarting)
  does **not** leave the party: the member is listed in `away` for 15 minutes
  (`PARTY_GRACE_MS`) and is back in the party as soon as the same account reconnects
  (its `welcome` has the party, the others get `party` with it out of `away`). Only
  `party_leave`, a kick or the grace running out remove a member. The parties are also
  kept in the Durable Object's storage, so they survive a deploy. A second socket of the
  same account (`kicked` on the old one) keeps the party and the player's place.
- **Zone host.** Open zones (every zone except `tower`, `pvp`, `guildwar`, `raid`, the
  instanced ones; `INSTANCED_ZONES` in room.mjs) have one host for every connected player
  in that zone (with a hello), party or not: the one that arrived in the zone first
  (re-elected when it changes zone, drops or goes away; a party or its leader arriving
  later does not take over). In an instanced zone the host is chosen among the party
  members in that zone: the leader when there, else the member who arrived first; a player
  without a party is alone there. `host {zone, id}` is sent to a player whenever its
  (zone, host) pair changes: on its first `hello`, when it changes zone, when its zone's
  host changes, and with `id: null` while fewer than two players share it (play alone);
  every player gets `host` now, not only party members. Joining or leaving a party only
  sends `host` when it changes something (instanced zones).
- **Relays from the zone host.** `ent_snap` / `ent_event` / `wp_snap` / `wp_event` are
  relayed only from the host of the sender's current zone, to every other player it
  serves (everyone in that open zone; the party members in that instanced zone), never to
  another zone; frames from anyone else, or with a `zone` that is not the sender's current
  zone, are dropped. `ent_hit` from any player the host serves goes to the host only; it
  is dropped when nobody else hosts the sender's zone (or the `zone` is not the sender's).
  The payloads are relayed as they are (8 KB frame limit), with `from`.
- **World host.** `whost {id}`: the connected player with a hello that has been online
  the longest (a second socket of the same account keeps the account's time; a reconnect
  after a drop starts anew). Every socket gets `whost` right after `welcome` (`id: null`
  while nobody has said hello) and again whenever it changes (the first hello in an empty
  room, the world host dropping, going idle). `ai_chat` from anyone but the world host is
  dropped; from the world host it goes to everyone else (whatever the zone) with `from`.
  Only the first 8 entries of `lines` are read; an entry that is not an object, has a
  `ch` other than "world" or an empty `text` is left out; `text` is cut to 200
  characters, `speaker` to 24, `color` is kept when it is a string (cut to 16) or
  `[r, g, b]` / `[r, g, b, a]` numbers, `index` when it is an integer >= 0; `ch` is always
  "world" in the relayed line. A frame with no line left is dropped.
- **Trade.** A player in a trade or a duel is busy (`error busy`). `trade_done` also
  carries `with` and `name` (the other player). A disconnect (or a second socket) sends the
  partner `trade_cancel` with `from` = the player who left.
  A finished trade has a number `id` (they only grow; a save can hold it). The server owes
  `trade_done` to every side whose `hello` said `acks: true` until its `trade_ack`, and
  sends it again after each `hello` of the hero (by name) that made the trade: a line that
  dies as the trade finishes loses and doubles nothing. The game keeps the last number it
  took in the hero's save, written with the items, so the same trade moves things once.
  `trade_ack` with `ok` false (the hero no longer had what it gave) calls the trade off: for
  10 minutes the other side is owed `trade_undo` instead (an older game without `acks` gets
  `trade_cancel`, reason `missing`). Deals wait at most 7 days, in the Durable Object's
  storage (key `deal:<id>`), so they survive a deploy.
- **Duel.** `pvp_hit` is relayed only when `to` is the sender's accepted duel opponent.
  `duel_over` is relayed with `loser` = the sender (whatever it wrote). If a duelist
  drops, the other gets `duel_over {from, loser}` with the dropped player as loser.
- **Guild war.** `gw_invite` (leader only) goes to every other member, with `room` when it
  is a league round's room (`guildwar_<digits>_<digits>`, else dropped); `gw_answer` goes to
  every other member (leader included); `gw_start` (leader only) goes to the members who
  answered yes since the last `gw_invite`.
- **League round rooms.** A zone `guildwar_<round start unix>_<guild id>` (regex
  `GUILD_ROOM` in room.mjs) is instanced like `guildwar` (party-scoped relays, no pets), but
  its host is the member who came in **first** (zoneSeq): a leader arriving later does not
  take it over (its war would start over).
- **Stalls.** `stall_list` with no valid lots closes the stall. `stall` answers
  `stall_view` with `lots: []` for a player without a stall. `stall_buy` to a player
  without a published stall: `error no_stall`; the relayed `stall_buy` also carries
  `seller`. `stall_sold` / `stall_refuse` are only accepted for an open `stall_buy` of
  that buyer and lot (open for 60 s), and `stall_bought.price` is the price the buyer
  sent in `stall_buy`. When a seller drops, its viewers of the last 5 minutes get
  `stall {seller, lots: []}` and its open purchases get `stall_refuse`.
- **Limits.** A frame over 8 KB gets `error too_large` and is dropped; frames past 30 in
  a second, bad JSON and unknown types are dropped silently. Every frame counts as a
  sign of life; a socket silent for 30 s is closed with code 4001 (no `kicked`; reconnect
  as usual). `kicked` is followed by close code 4000; do not reconnect by itself after it.
  The game goes online again when its player comes back to the page (the account then
  moves back to this device), and a kick that was waiting for a page that slept is
  answered the same way.
- **`error` codes:** `not_online`, `self`, `no_party`, `party_full`, `in_party`,
  `same_party`, `not_leader`, `no_invite`, `no_request`, `busy`, `no_trade`,
  `not_locked`, `no_stall`, `too_large`, `friend_gone`, `friend_already`, `friend_full`,
  `friend_asks_full`; `text` is Thai, ready to show.
- **Hibernation.** The room sleeps when nobody sends anything and wakes up with the
  same sockets, players, parties, hosts and stalls (positions come back with the next
  `state`; a very large `look` or stall may need the client's next `look` /
  `stall_list`). The zone hosts are rebuilt from the players' zones and arrival order,
  the world host from how long each has been online; `host` / `whost` are resent only to
  players whose host changed (a player whose socket did not survive the sleep is gone,
  so its zone or the world may get a new host). Trades, duels, guild-war invites and open requests do not survive a
  sleep; with the 2 s heartbeat a room with players in it does not sleep.
- `GET /api/online/status` (no sign-in) answers `{"online": <sockets connected>}`.

## Shared combat (party only)

(v1. Since v2 this party scope applies to the instanced zones only; open zones share
with everyone in them, see "Shared world (zone-wide, v2)" below.)

Players who are not in a party share nothing: each sees the other walk and chat, but
fights its own monsters (no stealing kills, no griefing). Players in the same party and
the same zone share the monsters:

- The server names a **host** per (party, zone): the leader when present, else the
  member who arrived first. It changes when the host leaves the zone or drops.
- The host's game runs the monsters as today and sends `ent_snap` 4 times a second
  plus `ent_event` for spawns, deaths, casts and boss phases. `eid` is the host's own
  stable id for the entity (an int it hands out at spawn).
- The other members do not spawn monsters in that zone; they build "mirror" entities
  from the snapshots (same model, interpolated movement, HP bar) and send `ent_hit`
  for every hit they land. The host applies it as `Mob.take_hit(dmg, crit, color,
  remote_player_node)`, so the threat system (`Mob.add_threat`) counts real players
  too and monsters chase whoever hits hardest.
- Monster attacks: the host resolves them against whatever it targets; when the target
  is a remote player the host sends `ent_event` `{ev:"hit", data:{to, dmg}}` and that
  player's game applies the damage (`Hero.take_damage`).
- A kill: the host sends `ent_event` `{ev:"dead", data:{killer, share:{id:damage}}}`.
  Every member in the zone rolls its own loot and EXP locally from that monster as if
  it had killed it (each gets its own drop - no loot fights).
- The same mechanism runs the guild war together: the party leader hosts the match,
  the AI fighters are shared entities, members fight on the leader's side.

## Guild league rounds together

The league's castle war (4 guilds, `GuildLeague` rounds at 12:00 / 18:00 / 20:30, the
waiting room from 5 minutes before) is entered by each player at its own desk
(`GuildWarScreen.enter_league`: registered, in the guild's top `GUILD_SIDE`). Online, the
party members of one guild in one round share **one** war:

- **Room.** The war is fought in the zone `GuildLeague.war_room(at, guild)` =
  `guildwar_<at>_<guild>` (`Zone.online_id`, `Zone.net_id()`; `Online.current_zone()`,
  EntitySync's key). A practice war stays `guildwar`; another round or guild is another
  room, so nobody is mixed into the wrong war.
- **Host / mirror.** The first member in builds its own war (the AI of every guild) and
  hosts it; a member arriving while a party member is in the room builds a mirror
  (`GuildWarMatch._build_league_mirror`: the castle, the four camps, the waiting room and
  the bell on the round's clock, no fighters of its own; fighters and gates come by
  `ent_event spawn`, hits go back as `ent_hit`). If both came in at once and the server
  names the other the host, the war of its own is swapped for a mirror
  (`GuildWarMatch.room_check`, `OnlineGuildWar.travel`; the server keeps hearing the room
  meanwhile: `Online.travel_room`). A mirror named the host, left alone or not hearing
  its host for 20 s fights the round on in a war of its own (a late arrival; nothing lost).
- **Line-up.** Each real member in the room before the bell takes the place of the host's
  weakest AI member of the guild (`GuildWarMatch.seat_partners`), so the guild still sends
  `GUILD_SIDE`; one arriving after the bell joins in addition.
- **Status.** `gw` also carries `sa` (every guild's falls) and `oa` (the holder's team) when
  more than two guilds fight; `gw_end` carries `lg {at, g, o, c, k, h, order, pl}` (the
  round as the host records it: guilds in team order, start holder, captures, falls, the
  holder at the bell, the placement). The mirror records exactly that round
  (`GuildLeague.war_finished`), so every member's league, coins and the result posted to
  `/api/league/round` are the host's (the server keeps the first one posted; a fought result, `f: 1`, replaces a seeded one for `FOUGHT_GRACE` after the bell).
- **Invite.** A party leader entering a league round sends `gw_invite {room}` (nothing
  held). A member gets a prompt only when it may come (same guild, registered for that
  round, in the line-up, Lv.100); otherwise a Thai line says why (`OnlineGuildWar.league_problem`).
  Yes takes it in through the same desk checks (`OnlineGuildWar.go_league`).

## Client API (Godot autoload `Online`, `systems/online/online.gd`)

```gdscript
signal connected
signal disconnected
signal message(type: String, data: Dictionary)   # every server frame, after Online's own handling
signal player_joined(id: String)
signal player_left(id: String)
signal party_changed
signal host_changed(zone: StringName)

func is_online() -> bool
func my_id() -> String
func send(type: String, data := {}) -> void       # no-op when offline
func players() -> Dictionary                      # id -> player dict (latest)
func players_in_zone(zone: StringName) -> Array   # [player dict]
func party() -> Dictionary                         # {} when none
func in_party() -> bool
func party_members_in_zone(zone: StringName) -> Array  # ids, me excluded
func zone_host(zone: StringName) -> String         # "" when nobody shares
func is_zone_host(zone: StringName) -> bool
func is_mirror_zone(zone: StringName) -> bool      # someone else hosts (party or not): do not spawn monsters
func zone_members(zone: StringName) -> Array       # ids of the other real players in that zone, party or not
func serves(zone: StringName) -> Array             # whom that zone's host serves: zone_members (open) or party_members_in_zone (instanced)
static func is_instanced(zone: StringName) -> bool # tower, pvp, guildwar, raid (INSTANCED_ZONES), league rooms guildwar_<at>_<guild>
func world_host() -> String                        # `whost` id ("" unknown / offline)
func is_world_host() -> bool                       # this game makes the AI world chat
func remote_node(id: String) -> Node3D             # the RemotePlayer in the current zone, or null
## Tests: swap the socket for an object with send_text(text) and poll() -> Array[String];
## `_dispatch(msg)` handles one server frame as if it came off the wire.
func use_transport(transport: Object) -> void
func _dispatch(msg: Dictionary) -> void
```

Online connects by itself on the web build once the account is signed in
(`window.toonCloudStatus()` has a user) and the hero is in the world; it reconnects
with backoff (2, 4, 8, 16, 30 s). The settings get a switch "เล่นออนไลน์" (on by
default). Desktop / headless builds stay offline unless a test injects a transport.

Remote players are `RemotePlayer` nodes (group `remote_players`, built with the same
look code as `FieldPlayer`, a "ผู้เล่นจริง" tag over the name, interpolated movement),
added to the current zone for every player whose `zone` matches.

## Shared world (zone-wide, v2)

Every real player in the same **open** zone (fields, star / divine regions, the abyss, the
village) sees the same monsters, the same AI world players in the same places doing the
same things, and the same AI world chat. **Instanced** zones (`tower`, `pvp`, `guildwar`,
`arena`, `raid`) keep the party scope of "Shared combat" above. Like the tower, the daily
party raid (`raid`, RaidData) does not share its monsters yet (EntitySync.supports is false
for tower-like zones): real party mates who enter see each other, but each game runs its own
floors with its own hero and AI party (world players in `Game.world_party`).

- **Zone host.** `host {zone, id}` now names the zone host for everyone in an open zone:
  the connected player who arrived in that zone first (re-elected when it leaves the zone,
  drops or goes away). `id` is null while only one real player is there. In instanced
  zones the host is chosen among the party as before. `Online.is_mirror_zone(zone)` is
  true whenever someone else hosts the hero's zone, party or not.
- **Monsters.** `ent_snap` / `ent_event` go from the zone host to every other player the
  host serves (everyone in an open zone; the party in an instanced one); `ent_hit` from
  any of them to the host. Loot and EXP on `ent_event dead {killer, share:{id: damage}}`:
  a player rolls its own drop and EXP when it dealt damage (its id in `share` with
  damage > 0), or when a member of its party in that zone did. Nobody else gets anything
  (no kill stealing: the one who hit gets the reward). The host's own damage is in `share`
  under its id, and the host follows the same rule (no reward for a kill it took no part
  in); field boss, world boss and golden monster rewards too. The client also counts its
  own hits that the host may not have counted yet.
- **Host hand-over.** A `spawn` also carries the monster's home (`hx`, `hz`) and its boss
  phase (`p`, when past 0). When the server names a new host, that player's game turns its
  mirrors into real monsters where they stand (HP, anger, boss phase) under the **same
  eids** and carries on sending `ent_snap` / `ent_event`; new monsters get eids past every
  eid seen. The other players keep their mirrors (frames from the new host only) and drop
  the ones the new host does not name within 10 s. When the host leaves and nobody else is
  left (`host` id null) the last player keeps the mirrored monsters the same way.
- **The nine-tailed fox** (zone `fox_shrine`, FoxRaid): an open zone like any other; its host
  makes the fox's moves and tells them as `ent_event` `ev` "fox" on the fox's `eid`:
  `{k, s, l, x, z}` a move (`k` its kind, `l` the seconds of warning, `x, z` its way, `s` its
  shapes: `["c", at, x, z, r]`, `["f", at, x, z, r, half, dx, dz]`, `["l", at, x, z, len, w, dx, dz]`,
  `["o", at, x, z, r, [[x, z, r], ...]]`, `at` seconds after the first blow); every game judges
  its own hero and party against them. Every 2 s `{b, r, n, win}` the damage board: rows
  `[key, name, dealt, rank]` (`o:<id>` a real player), `r` everyone else's damage, `n` how many
  fight; `{down}` the window whose fox already fell. Each game pays its own hero when the fox's
  `dead` comes; a new host carries fox, board and spirits on.
- **AI world players.** The zone host's game runs them (WorldPresence) and sends
  `wp_snap {zone, ps:[[index, x, z, yaw, anim, flags]]}` 4 times a second (index =
  WorldPlayers roster index; anim "idle"/"run"/"attack"/"skill:<id>"/"dead" (the client
  also sends "sit": a stall keeper sitting by its wares); flags bit 0 riding, bit 1 wings
  open, bit 2 flying (with bit 1); at most 40, only those near any served player) and
  `wp_event {zone, index, ev, data}` for "skill" (`{id, eid}`: the cast and its target
  monster, so the effect plays), "bubble" (`{text}`), "leave". Relayed exactly like
  `ent_snap` / `ent_event`. A mirror zone shows exactly the listed players as puppets
  (looks from WorldPlayers by index, no AI of their own, interpolated).
- **AI world chat.** `whost {id}` (server -> everyone, on connect and on change) names the
  world host: the connected player online the longest. Only the world host's game makes
  the AI world-channel chat (lines, conversations, buy requests and stall answers,
  milestone announcements stay local because they are already the same everywhere) and
  sends it with `ai_chat {lines:[{ch:"world", speaker, text, color?, index?}]}`; the
  server relays it to everyone else with `from`. Everyone else does not make world-channel
  AI chat of its own and shows the relayed lines (bubble over the speaker when it stands
  in the zone). Guild and party AI chat and the AI's answers to the hero stay local.

## Announcements (jackpot drops and the rare dragon, server-wide)

A jackpot on เกาะลอยฟ้าเทพมังกร and the rare dragon (มังกรแก้วเจ็ดสี) are told to everyone
playing: a banner across the top of the HUD (`ui/hud/announce_banner.gd`: gold for a
jackpot, jade for the dragon, queued) and a system line in the world chat
(`systems/core/announcer.gd`).

- What every game works out by itself, with nothing on the wire: the rare dragon's
  windows (`WorldEvents.rare_now`, read off the clock, the same on every device) and the
  AI world players' jackpots (`IsleLuck`, also read off the clock; a weapon or wings
  jackpot is a real drop of the winner's own forging, `WorldGear`). Their cheering in the
  world chat is ordinary `ai_chat` from the world host.
- What is relayed: a real player's own jackpot (`SkyIsleLoot.announce` ->
  `Announcer.broadcast`) and a real player bringing the rare dragon down
  (`Announcer.rare_slain`), as `announce {kind, what, cls, zone}`:
  - `kind` "jackpot": `what` is "weapon", "wings", "fragment", "egg", "chest" or ""
    (something this build has no word for); `cls` the class of a weapon or wings.
  - `kind` "rare": `what` is "slain".
- The frame carries **no text**. The server (`ANNOUNCE_*` in `room.mjs`) drops it unless
  `kind` and `what` are one of those fixed words (`ANNOUNCE_KINDS`, kept equal to
  `Announcer.WHATS` by a test), `zone` is the sender's own zone and one of
  `ANNOUNCE_ZONES` (the isle), and the sender's `stars` reach `ANNOUNCE_STARS` (300); a
  `cls` that is not one of the game's ten becomes "". At most `ANNOUNCE_PER_MINUTE` (4) a
  player a minute and never two within a second; a rare-dragon kill at most once in 5
  minutes. Whatever else the client wrote is not relayed. It goes on as
  `{t, from, user, name, kind, what, cls, zone}` to everyone else, `from` / `user` /
  `name` being the server's own record of the sender (as for `chat`). No error frames.
- Receivers (`Announcer.receive`) check the fields again, hear one player at most every
  1.5 s, rebuild the item from `what` / `cls` and write the Thai line themselves with
  their own constants (the same `SkyIsleLoot.announce` a local drop uses), so the channel
  cannot carry spam, markup, links or another player's name. A receiver never relays.
- The limits are per connection and reset when the room wakes from hibernation; a
  reconnect cannot be used to pass the per-second gap of the frame limit (30 a second).

## Field bosses (BossWorld, the same for every real player)

Each levelling field's boss is up until somebody brings it down, then down for its
respawn time (`data/boss_world.gd`). The world players' kills are worked out from the
roster and the clock on every game alike; the real players' kills go through the server:

- The game that runs the zone's monsters sends `boss_kill {zone, by, ai}` when the boss
  dies there. The server takes it only for the sender's own open zone (not instanced), from
  its host or from a player alone there, at most once in 30 s a zone, and writes the name
  itself (the sender's, the real player `by` standing in that zone, or `ai` cut to 24
  characters). It keeps the last kill of each zone (at most 64 zones, an hour; in storage
  key `bosses`, so a restart keeps them) and tells everyone else `boss_kill {zone, name, ago: 0}`.
- A new connection gets `boss_state {bosses: [{zone, name, ago}]}` after `welcome`.
- `ago` is milliseconds before now on the server's clock, so the games' clocks need not agree.
- Clients (`BossWorld.receive`) keep the latest kill of each zone; only the zone host
  spawns the boss, the others mirror it (EntitySync).

## The maze (เขาวงกตหนึ่งในใต้หล้า, MazeWar)

An open zone (`maze_war`): its host runs the world players for everyone (EntitySync), every
real player is everyone's foe.

- Hits between real players: `maze_hit`, relayed only while both stand in the maze, at most
  MAZE_HITS_PER_SECOND a second per sender; the victim's game applies its defence, its shrine
  and spawn guard, and decides its fall (`maze_down {by}`).
- The server keeps the week's board of the real players' kills (week = Monday 00:00 Thai
  time, as the guild league): a kill is credited once per MAZE_CREDIT_GAP_MS per player and
  once per MAZE_REKILL_MS per killer and victim; `maze_kill` (with `by`) goes to everyone but
  the sender. A new week keeps the old week's first as a champion (12 kept). Stored under
  storage key `maze`.
- The world players' kills are not the server's: every game works them out alike
  (MazeWar.sim); the hero's own are in its save.

## Friends (real players)

Friendships are between accounts, whichever hero is played. The server keeps them; a game
keeps nothing and shows the last `friends` frame.

- **Lists.** Every connection gets `friends` once, as the frame after `welcome` (so before
  the client's own `hello` is answered), also when all three lists are empty: that is how a
  game knows the server has friends. After every change each side that is connected gets its
  whole lists again; nothing else is sent, so a refusal, an ended friendship or an ask taken
  back shows only as someone missing from the list. Each list is in the order it grew.
- **Cards.** `name` is the hero's name from the last `hello`, `level` / `stars` the latest from
  `hello` / `look`; `online` is true for a player with a hello, `ago` the whole seconds since it
  left (0 while online). There is no zone and no account name in a card: an online friend is in
  `players` anyway. A friend coming or going sends no `friends`: follow `join` / `leave` (and
  `look`), and count `ago` on by yourself.
- **Asking.** `friend_req` to someone who asked me makes us friends at once. To someone I
  already asked, or to myself: nothing happens and nothing is sent. `friend_answer` works while
  the asker is offline (it finds out from its next first `friends`). A refused player may ask
  again. An ask nobody answers is dropped after 30 days (`FRIEND_ASK_KEEP_MS`), on both sides.
- **Errors.** `friend_gone`: the player asked is not online, or the ask answered is not there
  (any more). `friend_already`: we are friends. `friend_full`: one side has 100 friends
  (`FRIENDS_MAX`), when asking and when saying yes (the ask then waits on). `friend_asks_full`:
  50 asks (`FRIEND_ASKS_MAX`) of mine or to that player wait already, or I made 100 new asks this
  hour (`FRIEND_ASKS_PER_HOUR`, so a loop of asking and taking back cannot use up the free
  tier's storage writes). `friend_del` of someone in neither list is no error. A malformed
  frame (also an `ok` that is not a boolean) is dropped silently.
- **Storage.** One key per account in the Durable Object's storage, `friend:<account id>`: its
  friends' ids, the asks both ways with their times, and its last card. Only accounts with a
  friend or an ask have one. Written when a list changes, at the first `hello` and when the player leaves, never on
  `state` / `look`; after a restart with players online (a deploy) the card of one who does not
  come back is therefore the one from its last change or leave. If the lists cannot be read
  when the room starts, no `friends` is sent and the three frames are ignored until the alarm
  has read them (then everyone connected gets `friends`), so nothing is written over them.

## Pets (real players' pets fighting together)

- Each game simulates only its own hero's pet (`characters/pet.gd`). Its hits land on the
  zone's monsters like the hero's own: on a mirror they go to the host inside the hero's
  `ent_hit` (credited to that player once), on the host they are the hero's side's
  damage. No other game deals that damage again.
- So the others see it fight, the owner's game sends `pet_act {zone, k, e, p:[x, z]}`
  (`systems/online/pet_sync.gd`) for each attack (`k` "a") and skill (`k` = the PetData
  skill id): `e` the target's eid (0: none / its own spot), `p` the flat point (0.1 m).
  At most 3 a second (burst 4), only while someone else is in the zone.
- Server: dropped unless the sender has a pet (`hello` / `look` `pet`), `k` is "a" or one
  of that pet's skills (`PET_SKILLS`, kept equal to `data/pet_data.gd` by a test), `zone`
  is the sender's zone, `p` is two finite numbers within 5000, the zone is not "pvp" /
  "guildwar" and the sender is not duelling; at most 4 a second per player (the rest
  dropped silently). Relayed as `{t, from, zone, k, e, p}` (nothing else the client
  wrote) to the players the zone host would serve with the sender: everyone in an open
  zone, the party there in an instanced one.
- Viewers: the pet is a PetFollower (PetCrowd caps apply). It runs to the monster `e`
  names (a mirror, or one the viewer hosts; else to `p`), plays the clip of the skill and a
  cheap effect (one ring / flash / ball, VfxBudget and MemoryGuard gated, at most 6 a
  second for all followers), then walks back to its owner after 2.6 s without acts. It
  never calls take_hit: the monster's HP comes with the host's snapshots.

## Guild league: official round results (`/api/league/*`, plain HTTPS)

The castle's holder is a chain from the world's first round (`GuildLeague.holder_after`).
Each device used to work every past round out again from the guilds' fighter power, so a
code update that changed power (gear, balance, AI) rewrote old rounds, and devices that
fought or watched different rounds disagreed. Now an ended round is stored once on the
server and read by everyone; it never changes. Server: `hosting/worker/league.mjs`;
client: `data/league_rounds.gd` (`LeagueRounds`), read by `data/guild_league.gd`.

No account or session is needed. Storage: the D1 table `toon_league_rounds` (`at` integer
primary key, `result` JSON text, `created_at`), created by the migration
`hosting/accounts/drizzle/0001_league_rounds.sql`. The deploy workflow applies it with
the account migrations (`wrangler d1 migrations apply`, "apply_migrations" input on).

A round result has the shape `GuildLeague.sim_round` produces:

```json
{"at": 1795422600, "g": [1, 2, 3, 4], "k": [30, 12, 5, 8], "c": [2, 0, 1, 0], "held": 1, "own": 3}
```

`at` is the round's start (unix). `g` lists the guilds that fought (ids 1-4, each once,
none or 2-4 of them). `k` and `c` give each guild's falls (0-100000) and captures
(0-1000), in the order of `g`. `held` is the holder at the bell (0 nobody, else one of
`g`). `own` is the holder when the round began (0-4). A round nobody could fight (nobody
at Lv.100) has `g: []`.

### `GET /api/league/rounds?from=<unix>&to=<unix>`

Returns `200 {"rounds": [{"at", "result"}...], "extra": [<at>...], "now": <server unix>}`
with every stored round whose start is between `from` and `to` (inclusive, in time order, at
most 200). `to - from` may be at most 21 days. A malformed range is `400 invalid_range`.
`extra` lists the special rounds the owner opened (below) that start between `from` and
eight days from now, whatever `to` says. It is `[]` when the table is not there yet.

### `POST /api/league/round` with `{"w": <WorldPlayers.START_UNIX>, "at": <unix>, "result": {...}}` (content-type application/json)

- `w` missing or before the server's opening is `400 old_world` (a page left open over a
  reopening knows another world's castle and guilds). Rounds stored before the opening are
  never handed out.

- `at` must be a real round start: 12:00, 18:00 or 20:30 Thai time (21:30 before 11 Nov
  2026), one of `EXTRA_ROUNDS`, or a special round the owner opened, from the world's first
  round on (`GuildLeague.LEAGUE_START`). Otherwise `400 invalid_round`.
- The round must be over on the server's clock: `now >= at + 1200 - 60` (a minute of
  slack for device clocks). Otherwise `409 round_not_over`.
- The result is checked strictly: only the keys above, ints in range, `result.at == at`.
  Otherwise `400 invalid_round`. The body may be at most 2 KB (`413`).
- First writer wins: `201 {"stored": true, "round": {"at", "result"}}` when it was
  stored, else `200 {"stored": false, "round": <the stored one>}`.
- A cross-site `Origin` is `403 invalid_origin`.

Both routes are limited per IP (`CF-Connecting-IP`, buckets in `toon_rate_limits`): 120
requests per 10 minutes each for GET and POST. Over the limit gives `429
too_many_requests` with `Retry-After`.

### Client (`LeagueRounds`)

- An ended round is read from, in order: the server's result, the hero's own fought or
  watched round, this device's record of it, and only then seeded (`sim_round`). The
  seeded result is then recorded (`freeze`) and never worked out again. Server results and
  device records are kept in `user://toon_tale_league.json`, not in the save, so offline
  play keeps the frozen history. A round still running or yet to come is never shown as
  decided. It begins with the holder after the latest ended round.
- Web build only (same-origin `fetch` through `JavaScriptBridge`). The device fetches the
  ended rounds of this season and the last on startup, when the league page or the guild
  war desk opens (at most every 30 s), every 4 minutes (`FETCH_EVERY`), and after each bell.
- An ended round in that window that the server does not have is posted with this
  device's result. A round the hero fought or watched goes at once. Any other round waits
  90 s after the bell, so fighters' results come first. The answer is adopted in both
  cases. When the store started, devices posted the rounds of the two seasons as their
  code then computed them (first writer wins), which froze the history from then on.
- Native builds and moved world clocks (`TOON_WORLD_DAYS`, tests) never talk to the server.
  With a moved clock nothing is written to the file either.
- Results are stored raw. The season's deciding round (Sunday 20:30, รอบชี้ขาด) counts its
  placement and capture points ×2 from season `GuildLeague.FINAL_FROM_WEEK` on. HOLD and
  falls count once. The game applies this when it scores a round (`GuildLeague.side_points`).
  The server stores no multiplier and accepts none.

### Special rounds the owner opens (`hosting/worker/desk.mjs`)

One account is the owner of the game. It opens special rounds (รอบพิเศษ) from the guild war
desk in the game; until then each one was a code change (`EXTRA_ROUNDS`, which still
stand). Storage: the D1 table `toon_owner_desk` (`kind`, `at` primary key; `user_id`,
`created_at`), created by the migration `hosting/accounts/drizzle/0003_owner_desk.sql`: one
row `owner` (`at` 0) and one row `round` per opened round. Without the table there is no
owner and no opened round, and every other route works as before.

| route | body | answer |
|---|---|---|
| `GET /api/league/desk` | | `200 {owner, rounds, now}`; `owner`: the signed-in account is the owner |
| `POST /api/league/claim` | `{code}` | `200 {owner: true}`, `401 not_authenticated`, `403 wrong_code`, `409 already_claimed` |
| `POST /api/league/open` | `{at}` | `201` / `200 {ok, at, rounds, now}`, `400 invalid_at`, `401`, `403 not_owner`, `409 too_soon`, `too_far`, `too_close` (with `other`: the start of the round in the way), `week_end`, `day_full` |
| `POST /api/league/close` | `{at}` | `200 {ok, closed, at, rounds, now}`, `400`, `401`, `403`, `409 too_late` |

- `rounds` are the opened rounds from 21 days ago on. All four use the account session's
  cookie, refuse another site's `Origin`, and take at most 2 KB.
- **Claiming**: the code is `TOON-XXXX-XXXX-XXXX-XXXX` (X: A-Z, 2-9; case and spaces do not
  matter). The Worker holds its SHA-256 only (`OWNER_CODE_HASH`, all zeros: no code fits).
  The first account that sends it is the owner for good; the code is dead for everybody else.
  Ten tries an hour per IP and per account (`429 too_many_requests`).
- **Opening**: on the whole minute, 10 minutes to 7 days ahead, at least 40 minutes from the
  start of any other round, at most six a Thai day, on Sunday until 23:30 (the league week
  and its prizes close at midnight). Opening an open one again is `200`.
- **Withdrawing**: until 10 minutes before the start.
- An opened round is a round like any other: `POST /api/league/round` takes its result, it
  counts in the season's table and passes the castle on. The deciding round stays Sunday's
  20:30 one.

Client: the code is typed in the chat box. Any line of any channel that holds it
(`OwnerCode.find`; a mistyped one too) is sent to nobody but `claim`, and the answer is a
line only this player sees (`AiChat.submit`). `LeagueRounds.opened` keeps the opened rounds
in `user://toon_tale_league.json` too; each answer replaces those of the window it covers, so
a withdrawn round is gone from the schedule, the sign-ups and the scores at the next fetch.
A round is called ten minutes before it starts (`GuildLeague.call_slot`) only after a fetch
made once it can no longer be withdrawn (`LeagueRounds.certain`).

## Dragon tomb: weekly clear times (`/api/dungeon/*`, plain HTTPS)

The four-player mechanics dungeon สุสานมังกรโบราณ (`data/dungeon_data.gd`, `DungeonData`)
ranks the best clear time of each party leader's account in a week (Monday 00:00 Thai, the
guild league's week numbering, `GuildLeague.week_of`). Server: `hosting/worker/dungeon.mjs`;
client: `data/dungeon_ranking.gd` (`DungeonRanking`), shown on the keeper's screen
(`ui/dungeon_screen.gd`) with each party's class badges.

No account or session is needed. Storage: the D1 table `toon_dungeon_times` (`week`,
`leader` primary key; `name`, `secs`, `classes` JSON text, `at`), created by the migration
`hosting/accounts/drizzle/0002_dungeon_times.sql`, applied with the account migrations.

An entry:

```json
{"leader": "u:toonhero", "name": "น้องแมว", "secs": 271, "classes": ["warrior", "defender", "priest", "mage"], "at": 1794138300}
```

`leader` is the leader's account key (`u:<account>`, else `id:<online id>`; a device that
never signed in uses `local:<hero>` and never reaches the server). `secs` is the clear time
(30-3600). `classes` are the four party members' class ids, the leader first.

### `GET /api/dungeon/times?week=<n>`

Returns `200 {"week": n, "times": [entry...], "now": <server unix>}`: the week's stored
times, fastest first (ties by who posted first), at most 50; a time from before the world
opened (`START_UNIX`) is never among them and gives way to any new one. A week before the world
opened or more than one ahead is `400 invalid_week`.

### `POST /api/dungeon/time` with `{"w", "week", "leader", "name", "secs", "classes"}` (content-type application/json)

- Checked strictly: only those keys, `w` (`WorldPlayers.START_UNIX`) not before the
  server's opening, `week` in range, `leader` 1-64 characters, `secs` an
  int in 30-3600, exactly four known classes. Otherwise `400 invalid_time`. The body may be
  at most 2 KB (`413`); `name` is cut to 32 characters.
- The best time per (week, leader) is kept: `201 {"stored": true, "time": entry}` when
  this one was stored (new or faster), else `200 {"stored": false, "time": <the stored one>}`.
- A cross-site `Origin` is `403 invalid_origin`.

Both routes are limited per IP (`CF-Connecting-IP`, buckets in `toon_rate_limits`): 120
GETs and 60 POSTs per 10 minutes. Over the limit gives `429 too_many_requests` with
`Retry-After`.

### Client (`DungeonRanking`)

- The board is the best time per leader from three sources: the week's seeded
  world-player parties (deterministic from the week alone, so every device shows the same
  board and it is never empty; they post nothing), the server's times, and this device's
  own best of the week (`record_clear`, kept in `user://toon_tale_dungeon.json`, not in the
  save). The hero's real time slots in among them; the top 20 are shown.
- Web build only (same-origin `fetch` through `JavaScriptBridge`, `LeagueRounds.WebLink`).
  The week's times are fetched when the keeper's screen opens (at most every 30 s) and every
  10 minutes; a clear is posted once when it beats the device's best of the week, retried
  after 5 minutes when the server could not be reached, never again after a `400`. Native
  builds, moved world clocks and offline pages skip the server and keep the local best.
