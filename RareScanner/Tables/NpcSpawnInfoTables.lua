-------------------------------------------------------------------------------
-- AddOn namespace.
-------------------------------------------------------------------------------
local FOLDER_NAME, private = ...

---============================================================================
-- NPC Spawn Information Database
-- 
-- Supported fields for each NPC entry:
--   min    (number): Minimum respawn time in seconds (e.g. 1800 = 30m).
--   max    (number): Maximum respawn time in seconds (e.g. 3600 = 1h).
--   exact  (number): Exact fixed respawn time in seconds (translated as min=exact, max=exact).
--   event  (boolean): True if the NPC requires a manual trigger/summon/event/puzzle to spawn.
--   final  (boolean): True if the information of the NPC is definitive. The telemetry stops learning it (it doesn't save,
--            send or receive samples of the NPC). Without it, the telemetry keeps refining the NPC, but it discards the
--            samples that are far from min/max (less than min / 2 or more than max * 2).
--   onTime (number|table): Server clock schedule.
--            number: Period in minutes aligned to the hour (e.g. 15, 30, 60), or specific minute mark (e.g. 0 -> :00; 45 -> :45).
--            table: Explicit clock minutes within the hour (e.g. { 0, 15, 30, 45 } or { 10, 40 })
--                   or structured definition with server hours / weekdays:
--                   { minutes = { 0 }, hours = { 12, 18, 20 } }
--                   { minutes = { 0 }, hours = { 20 }, weekdays = { 4 } } -- Wednesday 20:00 server time
---============================================================================

private.NPC_SPAWN_INFO = {
	-- [npcID] = { min = 1800, max = 3600 },
	-- [npcID] = { exact = 900 },
	-- [npcID] = { event = true },
	-- [npcID] = { onTime = 30 },
	-- [npcID] = { onTime = 0 },
	-- [npcID] = { onTime = { hours = { 19, 21 }, minutes = { 0 } } },
	[62346] = { exact = 900 }, -- Galleon
	[69099] = { min = 600, max = 900 }, -- Nalak <The Storm Lord>
	[69161] = { exact = 900 }, -- Oondasta
	[73167] = { exact = 1200 }, -- Huolon <The Black Wind>
	[73171] = { exact = 1200 }, -- Champion of the Black Flame
	[93030] = { exact = 60 }, -- Ironbranch <Ancient of War>
	[110378] = { exact = 60 }, -- Drugon the Frostblood
	[121124] = { exact = 120 }, -- Apocron
	[122958] = { exact = 60 }, -- Blistermaw
	[129805] = { exact = 60 }, -- Beshol
	[132047] = { exact = 60 }, -- Reinforced Hullbreaker
	[141615] = { exact = 60 }, -- Burning Goliath
	[148025] = { exact = 60 }, -- Commander Ral'esh
	[148146] = { exact = 60 }, -- Zul'aki the Headhunter
	[148787] = { exact = 60 }, -- Alash'anir <Venom and Storm>
	[149657] = { exact = 60 }, -- Madfeather
	[151684] = { min = 960, max = 1800 }, -- Jawbreaker
	[151934] = { min = 900, max = 1800 }, -- Arachnoid Harvester
	[152671] = { exact = 60 }, -- Wekemara
	[154701] = { exact = 60 }, -- Gorged Gear-Cruncher
	[158314] = { exact = 60 }, -- Drifting Sorrow
	[162829] = { exact = 60 }, -- Razkazzar <Lord of Axes>
	[165047] = { exact = 60 }, -- Soulsmith Yol-Mattar
	[229853] = { min = 600, max = 840 }, -- Siris the Sea Scorpion
	[230940] = { min = 600, max = 1140 }, -- Tally Doublespeak <Chief Darkfuse Propagandist>
	[230946] = { min = 600, max = 960 }, -- V.V. Goosworth <Disgraced Slimeologist>
	[230995] = { min = 600, max = 1200 }, -- Nitro <Black Blood Hound>
	[231012] = { min = 600, max = 1200 }, -- Candy Stickemup <Gutter Thief>
	[231357] = { min = 300, max = 480 }, -- Zek'ul the Shipbreaker
	[248068] = { event = true },
	[248459] = { event = true },
	[248700] = { event = true },
	[248791] = { event = true },
	[248823] = { event = true },
	[250231] = { min = 480, max = 900 }, -- Dracaena
	[255087] = { event = true },
	[255088] = { event = true },
	[255927] = { event = true },
	[256631] = { min = 300, max = 600, final = true }, -- Big Mon <Ancient Amani Warband>
	[256821] = { min = 300, max = 480 }, -- Far'thana the Mad
	[257863] = { event = true },
	[257906] = { min = 300, max = 600, final = true }, -- Coin-Eye Skully
	[258254] = { event = true },
	[258916] = { min = 300, max = 600 }, -- Garsecg <The Hull Render>
	[258920] = { min = 300, max = 600, final = true }, -- Nar'zira <The Omnilegent>
	[260897] = { event = true },
	[260898] = { event = true },
	[260900] = { event = true },
	[260903] = { event = true },
	[261109] = { min = 300, max = 600 }, -- Sss'alik <The Rotten Claw>
	[261142] = { min = 300, max = 600 }, -- Destra
	[263456] = { min = 300, max = 600, final = true }, -- Szarith the Fanged
	[265237] = { min = 300, max = 600 }, -- Lockjaw <The Snapper>
	[73277] = { exact = 1200 }, -- Leafmender
	[82998] = { min = 300, max = 480 }, -- Matron of Sin
	[105632] = { exact = 60 }, -- Broodmother Shu'malis
	[111197] = { exact = 60 }, -- Anax
	[120393] = { exact = 60 }, -- Siegemaster Voraan
	[126199] = { exact = 60 }, -- Vrax'thul
	[147260] = { exact = 60 }, -- Conflagros
	[151627] = { min = 1800, max = 3060 }, -- Mr. Fixthis
	[151933] = { min = 1140, max = 1800 }, -- Malfunctioning Beastbot
	[152182] = { min = 900, max = 1800 }, -- Rustfeather
	[155055] = { min = 60, max = 180 }, -- Gurg the Hivethief
	[159155] = { exact = 60 }, -- High Inquisitor Dacian
	[162845] = { exact = 60 }, -- Orrholyn <Lord of Bloodletting>
	[179108] = { min = 300, max = 480 }, -- Kroke the Tormented
	[200885] = { min = 1380, max = 1920 }, -- Lady Shaz'ra
	[200960] = { min = 1500, max = 1920 }, -- Warden Entrix <Hand of Lapisagos>
	[231310] = { exact = 60 }, -- Darkfuse Precipitant
	[268049] = { min = 300, max = 600, final = true }, -- Siltmouth <The Unflappable>
	[72909] = { exact = 1200 }, -- Gu'chi the Swarmbringer
	[250321] = { min = 420, max = 900 }, -- Pterrock
	[256808] = { min = 300, max = 900 }, -- Ravengerus
	[268090] = { min = 300, max = 600 }, -- Kari'zah the Forgotten
}
