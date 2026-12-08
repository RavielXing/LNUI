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
	[165047] = { min = 60, max = 180 }, -- Soulsmith Yol-Mattar
	[229853] = { min = 600, max = 900 }, -- Siris the Sea Scorpion
	[230940] = { min = 600, max = 1140 }, -- Tally Doublespeak <Chief Darkfuse Propagandist>
	[230946] = { min = 600, max = 1080 }, -- V.V. Goosworth <Disgraced Slimeologist>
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
	[151627] = { min = 1800, max = 3480 }, -- Mr. Fixthis
	[151933] = { min = 900, max = 1800 }, -- Malfunctioning Beastbot
	[152182] = { min = 900, max = 1800 }, -- Rustfeather
	[155055] = { min = 60, max = 180 }, -- Gurg the Hivethief
	[159155] = { exact = 60 }, -- High Inquisitor Dacian
	[162845] = { exact = 60 }, -- Orrholyn <Lord of Bloodletting>
	[179108] = { min = 300, max = 480 }, -- Kroke the Tormented
	[200885] = { min = 1140, max = 1920 }, -- Lady Shaz'ra
	[200960] = { min = 1140, max = 1920 }, -- Warden Entrix <Hand of Lapisagos>
	[231310] = { exact = 60 }, -- Darkfuse Precipitant
	[268049] = { min = 300, max = 600, final = true }, -- Siltmouth <The Unflappable>
	[72909] = { exact = 1200 }, -- Gu'chi the Swarmbringer
	[250321] = { min = 420, max = 900 }, -- Pterrock
	[256808] = { min = 300, max = 900 }, -- Ravengerus
	[268090] = { min = 300, max = 600 }, -- Kari'zah the Forgotten
	[50780] = { exact = 1200 }, -- Sahn Tidehunter
	[50783] = { exact = 1200 }, -- Salyin Warscout
	[50822] = { exact = 1200 }, -- Ai-Ran the Shifting Cloud
	[69769] = { exact = 1200 }, -- Zandalari Warbringer
	[70002] = { exact = 1200 }, -- Lu-Ban <The War Crafter>
	[72769] = { exact = 1200 }, -- Spirit of Jadefire
	[73169] = { exact = 1200 }, -- Jakur of Ordon
	[73170] = { exact = 1200 }, -- Watcher Osu
	[76380] = { exact = 60 }, -- Gorum
	[89016] = { exact = 60 }, -- Ravyn-Drath
	[96323] = { min = 180, max = 300 }, -- Arachnis
	[97388] = { min = 120, max = 360 }, -- Xullorax
	[98890] = { exact = 60 }, -- Slumber
	[110577] = { exact = 60 }, -- Oreth the Vile
	[111649] = { min = 60, max = 180 }, -- Ambassador D'vwinn
	[117090] = { exact = 60 }, -- Xorogun the Flamecarver
	[125497] = { exact = 60 }, -- Overseer Y'Sorna
	[126419] = { exact = 60 }, -- Naroua <King of the Forest>
	[126898] = { exact = 60 }, -- Sabuul
	[129181] = { exact = 60 }, -- Barman Bill
	[131718] = { exact = 60 }, -- Bramblewing
	[132701] = { exact = 60 }, -- T'zane <The Soul Terror>
	[138794] = { exact = 60 }, -- Dunegorger Kraulok
	[142433] = { exact = 60 }, -- Fozruk <Son of Fozruk>
	[142690] = { exact = 60 }, -- Singer
	[142692] = { exact = 60 }, -- Nimar the Slayer <Warband Leader>
	[142725] = { exact = 60 }, -- Horrific Apparition
	[147664] = { exact = 60 }, -- Zim'kaga <Shatterspear Tribe>
	[147897] = { exact = 60 }, -- Soggoth the Slitherer
	[149652] = { exact = 60 }, -- Agathe Wyrmwood
	[149654] = { exact = 60 }, -- Glimmerspine
	[151202] = { exact = 1200 }, -- Foul Manifestation
	[151623] = { min = 1800, max = 2700 }, -- The Scrap King
	[151625] = { min = 1800, max = 2700 }, -- The Scrap King
	[151870] = { min = 60, max = 240 }, -- Sandcastle
	[152113] = { exact = 60 }, -- The Kleptoboss
	[154739] = { exact = 60 }, -- Caustic Mechaslime <Devourer of Mechagnomes>
	[156676] = { exact = 60 }, -- Gork the Basher
	[162452] = { min = 300, max = 480 }, -- Dartanos <Flayer of Souls>
	[162586] = { min = 600, max = 1140 }, -- Tahonta
	[166521] = { min = 1860, max = 2100 }, -- Famu the Infinite
	[169102] = { exact = 60 }, -- Agonix
	[170692] = { exact = 60 }, -- Krala <Death's Wings>
	[171316] = { min = 300, max = 480 }, -- Malevolent Stygia
	[177903] = { min = 600, max = 1200 }, -- Dominated Protector
	[183925] = { min = 600, max = 1140 }, -- Tahkwitz
	[183927] = { min = 960, max = 1740 }, -- Sand Matriarch Ileus
	[200584] = { min = 1140, max = 1920 }, -- Vraken the Hunter
	[200600] = { min = 1140, max = 1920 }, -- Reisa the Drowned
	[200721] = { min = 1140, max = 1920 }, -- Grugoth the Hullcrusher <Scourge of the Coast>
	[200978] = { min = 1140, max = 1920 }, -- Pyrachniss
	[228151] = { min = 300, max = 480 }, -- Wreckwater
	[228547] = { exact = 300 }, -- Slaughtershell
	[229852] = { min = 600, max = 900 }, -- Coralweaver Calliso
	[230934] = { min = 660, max = 1140 }, -- Ratspit <Court of Rats>
	[230951] = { min = 600, max = 1200 }, -- Thwack <Darkfuse Debt Collector>
	[230979] = { min = 600, max = 1140 }, -- S.A.L. <Super Augmented Laborer>
	[231353] = { min = 300, max = 480 }, -- Tempest Talon
	[234480] = { exact = 60 }, -- M.A.G.N.O.
	[239864] = { min = 60, max = 360 }, -- Dripping Shadow
	[242034] = { min = 300, max = 900 }, -- Voidtouched Crustacean
	[256926] = { min = 1920, max = 3660 }, -- Queen o' War
	[257199] = { exact = 300 }, -- Hardin Steellock <Vidious' Proxy>
	[264866] = { min = 3900, max = 7020 }, -- Krilkan <The Crystal Bulwark>
	[61] = { min = 960, max = 1800 }, -- Thuros Lightfingers
	[62] = { min = 900, max = 1740 }, -- Gug Fatcandle
	[79] = { min = 1020, max = 1800 }, -- Narg the Taskmaster
	[99] = { min = 1080, max = 1800 }, -- Morgaine the Sly
	[100] = { min = 1140, max = 1800 }, -- Gruff Swiftbite
	[462] = { min = 900, max = 1800 }, -- Vultros
	[471] = { min = 960, max = 1800 }, -- Mother Fang
	[519] = { min = 900, max = 1800 }, -- Slark
	[1132] = { min = 1140, max = 1800 }, -- Timber
	[1944] = { min = 1140, max = 1800 }, -- Rot Hide Bruiser
	[6650] = { min = 1860, max = 3540 }, -- General Fangferror
	[8924] = { min = 300, max = 480 }, -- The Behemoth
	[14272] = { min = 2100, max = 3600 }, -- Snarlflare
	[50332] = { exact = 1200 }, -- Korda Torros
	[50333] = { exact = 1200 }, -- Lon the Bull
	[50336] = { exact = 1200 }, -- Yorik Sharpeye
	[50338] = { exact = 1200 }, -- Kor'nas Nightsavage
	[50339] = { exact = 1200 }, -- Sulik'shor
	[50340] = { exact = 1200 }, -- Gaarn the Toxic
	[50341] = { exact = 1200 }, -- Borginn Darkfist
	[50344] = { exact = 1200 }, -- Norlaxx
	[50347] = { exact = 1200 }, -- Karr the Darkener
	[50349] = { exact = 1200 }, -- Kang the Soul Thief
	[50350] = { exact = 1200 }, -- Morgrinn Crackfang
	[50351] = { exact = 1200 }, -- Jonn-Dar
	[50352] = { exact = 1200 }, -- Qu'nas
	[50354] = { exact = 1200 }, -- Havak
	[50358] = { exact = 1200 }, -- Haywire Sunreaver Construct
	[50359] = { exact = 1200 }, -- Urgolax
	[50363] = { exact = 1200 }, -- Krax'ik
	[50364] = { exact = 1200 }, -- Nal'lak the Ripper
	[50388] = { exact = 1200 }, -- Torik-Ethis
	[50733] = { exact = 1200 }, -- Ski'thik
	[50734] = { exact = 1200 }, -- Lith'ik the Stalker
	[50739] = { exact = 1200 }, -- Gar'lok
	[50749] = { exact = 1200 }, -- Kal'tik the Blight
	[50750] = { exact = 1200 }, -- Aethis
	[50766] = { exact = 1200 }, -- Sele'na
	[50768] = { exact = 1200 }, -- Cournith Waterstrider
	[50769] = { exact = 1200 }, -- Zai the Outcast
	[50772] = { exact = 1200 }, -- Eshelon
	[50776] = { exact = 1200 }, -- Nalash Verdantis
	[50782] = { exact = 1200 }, -- Sarnak
	[50787] = { exact = 1200 }, -- Arness the Scale
	[50791] = { exact = 1200 }, -- Siltriss the Sharpener
	[50805] = { exact = 1200 }, -- Omnis Grinlok
	[50806] = { exact = 1200 }, -- Moldo One-Eye
	[50808] = { exact = 1200 }, -- Urobi the Walker
	[50811] = { exact = 1200 }, -- Nasra Spothide
	[50816] = { exact = 1200 }, -- Ruun Ghostpaw
	[50821] = { exact = 1200 }, -- Ai-Li Skymirror
	[50823] = { exact = 1200 }, -- Mister Ferocious
	[50828] = { exact = 1200 }, -- Bonobos <The Bananamancer>
	[50831] = { exact = 1200 }, -- Scritch
	[50832] = { exact = 1200 }, -- The Yowler
	[50836] = { exact = 1200 }, -- Ik-Ik the Nimble
	[50840] = { exact = 1200 }, -- Major Nanners
	[50916] = { min = 960, max = 1800 }, -- Lamepaw the Whimperer
	[50926] = { min = 900, max = 1800 }, -- Grizzled Ben
	[50942] = { min = 1020, max = 1800 }, -- Snoot the Rooter
	[51014] = { min = 960, max = 1800 }, -- Terrapis
	[51059] = { exact = 1200 }, -- Blackhoof
	[51078] = { exact = 1200 }, -- Ferdinand
	[58474] = { exact = 1200 }, -- Bloodtip <Ashweb Matriarch>
	[58768] = { exact = 1200 }, -- Cracklefang
	[58769] = { exact = 1200 }, -- Vicejaw
	[58771] = { exact = 1200 }, -- Quid <Spirit of the Misty Falls>
	[58778] = { exact = 1200 }, -- Aetha <Spirit of the Golden Winds>
	[58817] = { min = 1800, max = 3600 }, -- Spirit of Lao-Fe <The Slavebinder>
	[58949] = { exact = 1200 }, -- Bai-Jin the Butcher <Shao-Tien Imperion>
	[62881] = { exact = 1200 }, -- Gaohun the Soul-Severer <Shao-Tien Imperion>
	[63101] = { exact = 1200 }, -- General Temuja <The Soul-Slaver>
	[63240] = { exact = 1200 }, -- Shadowmaster Sydow <The Soul-Gatherer>
	[63510] = { exact = 1200 }, -- Wulon <The Granite Sentinel>
	[63691] = { exact = 1200 }, -- Huo-Shuang <Shao-Tien Imperion>
	[63977] = { exact = 1200 }, -- Vyraxxis <Krik'thik Swarm-Lord>
	[69664] = { exact = 1200 }, -- Mumta <Thief of Souls>
	[69996] = { exact = 1200 }, -- Ku'lai the Skyclaw <Ward of Beasts>
	[69997] = { exact = 1200 }, -- Progenitus <The Firstborn>
	[69998] = { exact = 1200 }, -- Goda
	[69999] = { exact = 1200 }, -- God-Hulk Ramuk
	[70001] = { exact = 1200 }, -- Backbreaker Uru
	[70003] = { exact = 1200 }, -- Molthor <The Gatekeeper>
	[70096] = { exact = 1200 }, -- War-God Dokah <Ward of Beasts>
	[70530] = { exact = 1200 }, -- Ra'sha <Tender of Sacrifices>
	[72775] = { exact = 1200 }, -- Bufo
	[72808] = { exact = 1200 }, -- Tsavo'ka <Ghost in the Darkness>
	[73157] = { exact = 1200 }, -- Rock Moss
	[73172] = { exact = 1200 }, -- Flintlord Gairan
	[73173] = { exact = 1200 }, -- Urdur the Cauterizer
	[73174] = { exact = 1200 }, -- Archiereus of Flame
	[73175] = { exact = 1200 }, -- Cinderfall
	[73279] = { exact = 1200 }, -- Evermaw <Gnawing Hunger of the Deep>
	[73282] = { exact = 1200 }, -- Garnia
	[83008] = { min = 300, max = 480 }, -- Haakun the All-Consuming
	[83990] = { exact = 900 }, -- Solar Magnifier
	[86729] = { min = 1860, max = 3540 }, -- Direhoof
	[86732] = { min = 1800, max = 3540 }, -- Bergruu
	[86750] = { min = 1800, max = 3480 }, -- Thek'talon
	[89846] = { exact = 60 }, -- Captain Volo'ren
	[89865] = { exact = 60 }, -- Mrrgrl the Tide Reaver
	[89884] = { exact = 60 }, -- Flog the Captain-Eater
	[90024] = { min = 900, max = 1800 }, -- Sergeant Mor'grak
	[90057] = { exact = 60 }, -- Daggerbeak
	[90429] = { exact = 1800 }, -- Imp-Master Valessa
	[90884] = { min = 900, max = 1800 }, -- Bilkor the Thrower <Bleeding Hollow Spearmaster>
	[90885] = { min = 900, max = 1800 }, -- Rogond the Tracker <Bleeding Hollow Huntmaster>
	[90901] = { exact = 60 }, -- Pridelord Meowl
	[90936] = { min = 900, max = 1740 }, -- Bloodhunter Zulk <Bleeding Hollow Assassin>
	[91009] = { min = 900, max = 1800 }, -- Putre'thar
	[91093] = { exact = 1800 }, -- Bramblefell
	[91243] = { exact = 1800 }, -- Tho'gar Gorefist
	[91529] = { exact = 60 }, -- Glimar Ironfist
	[91795] = { exact = 60 }, -- Stormwing Matriarch
	[91803] = { exact = 60 }, -- Fathnyr
	[92152] = { exact = 60 }, -- Whitewater Typhoon
	[92274] = { min = 900, max = 1800 }, -- Painmistress Selora
	[92408] = { min = 900, max = 1800 }, -- Xanzith the Everlasting
	[92465] = { exact = 1800 }, -- The Blackfang <Warboss of the Blackfang>
	[92495] = { exact = 1800 }, -- Soulslicer <Corrupted Shaman>
	[92508] = { exact = 1800 }, -- Gloomtalon <Clawshaper of the Blackfang>
	[92647] = { min = 900, max = 1800 }, -- Felsmith Damorka
	[92751] = { exact = 60 }, -- Ivory Sentinel
	[93002] = { min = 900, max = 1800 }, -- Magwia
	[93057] = { exact = 1800 }, -- Grannok
	[93371] = { exact = 60 }, -- Mordvigbjorn
	[93401] = { exact = 60 }, -- Urgev the Flayer <Champion of the Runeaxes>
	[95123] = { exact = 60 }, -- Grelda the Hag
	[95318] = { exact = 60 }, -- Perrexx
	[96590] = { exact = 60 }, -- Gurbog da Basher
	[96621] = { exact = 60 }, -- Mellok, Son of Torok
	[97059] = { exact = 60 }, -- King Voras <Brood Queen Tyranna's Consort>
	[97203] = { exact = 60 }, -- Tenpak Flametotem <The Exiled Shaman>
	[97449] = { exact = 60 }, -- Bristlemaul
	[97504] = { exact = 60 }, -- Wraithtalon
	[97517] = { exact = 60 }, -- Dreadbog
	[97928] = { exact = 60 }, -- Tamed Coralback
	[98024] = { exact = 60 }, -- Luggut the Eggeater
	[98241] = { exact = 60 }, -- Lyrath Moonfeather
	[98268] = { exact = 60 }, -- Tarben <Jarl of Tideskorn Harbor>
	[98283] = { min = 300, max = 480 }, -- Drakum <Hollow's Spear>
	[98284] = { min = 300, max = 480 }, -- Gondar <Hollow's Eye>
	[98285] = { min = 300, max = 480 }, -- Smashum Grabb <Hollow's Fist>
	[98408] = { exact = 60 }, -- Fel Overseer Mudlump <Beater of Peons>
	[98503] = { exact = 60 }, -- Grrvrgull the Conqueror <Champion of the Bilgefin>
	[99899] = { exact = 60 }, -- Vicious Whale Shark
	[99929] = { exact = 60 }, -- Flotsam
	[100230] = { exact = 60 }, -- "Sure-Shot" Arnie <Amateur Hunter>
	[100232] = { exact = 60 }, -- Ryael Dawndrifter <Amateur Hunter>
	[101077] = { exact = 60 }, -- Sekhan
	[101649] = { exact = 60 }, -- Frostshard
	[105547] = { exact = 60 }, -- Rauren <Owlkitten Matron>
	[105739] = { exact = 60 }, -- Sanaar
	[106532] = { exact = 60 }, -- Inquisitor Volitix
	[106990] = { exact = 60 }, -- Chief Bitterbrine
	[107127] = { exact = 60 }, -- Brawlgoth
	[107487] = { exact = 60 }, -- Starbuck
	[107926] = { exact = 60 }, -- Hannval the Butcher
	[108885] = { exact = 60 }, -- Aegir Wavecrusher
	[110024] = { exact = 60 }, -- Mal'Dreth the Corruptor
	[110438] = { exact = 60 }, -- Siegemaster Aedrin
	[110562] = { exact = 60 }, -- Bahagar
	[110726] = { exact = 60 }, -- Cadraeus
	[110824] = { exact = 60 }, -- Tideclaw
	[110870] = { exact = 60 }, -- Apothecary Faldren
	[111007] = { exact = 60 }, -- Randril
	[111651] = { exact = 60 }, -- Degren
	[112497] = { exact = 60 }, -- Maia the White
	[112802] = { exact = 60 }, -- Mar'tura
	[117091] = { exact = 60 }, -- Felmaw Emberfiend
	[117095] = { exact = 60 }, -- Dreadblade Annihilator
	[117140] = { exact = 60 }, -- Salethan the Broodwalker
	[117141] = { exact = 60 }, -- Malgrazoth
	[119718] = { min = 60, max = 180 }, -- Imp Mother Bruva
	[120899] = { exact = 60 }, -- Kul'krazahn <Amani Champion>
	[122004] = { exact = 60 }, -- Umbra'jin <The Night Hunter>
	[122899] = { min = 3360, max = 3540 }, -- Death Metal Knight
	[122911] = { exact = 60 }, -- Commander Vecaya
	[123464] = { exact = 60 }, -- Sister Subversia <Coven of Shivarra>
	[123689] = { exact = 60 }, -- Talestra the Vile
	[124548] = { exact = 60 }, -- Betsy <Shelvey's Prized Pig>
	[124775] = { exact = 60 }, -- Commander Endaxis
	[125498] = { exact = 60 }, -- Overseer Y'Morna
	[126040] = { exact = 60 }, -- Puscilla
	[126056] = { exact = 60 }, -- Totem Maker Jash'ga
	[126115] = { exact = 60 }, -- Ven'orn
	[126187] = { exact = 60 }, -- Corpse Bringer Yal'kar
	[126208] = { exact = 60 }, -- Varga
	[126460] = { exact = 60 }, -- Tainted Guardian
	[126621] = { exact = 60 }, -- Bonesquall
	[126815] = { exact = 60 }, -- Soultwisted Monstrosity
	[126862] = { exact = 60 }, -- Baruut the Bloodthirsty
	[126865] = { exact = 60 }, -- Vigilant Thanos
	[126866] = { exact = 60 }, -- Vigilant Kuro
	[126868] = { exact = 60 }, -- Turek the Lucid
	[126887] = { exact = 60 }, -- Ataxon
	[126899] = { exact = 60 }, -- Jed'hin Champion Vorusk
	[126912] = { exact = 60 }, -- Skreeg the Devourer
	[126913] = { exact = 60 }, -- Slithon the Last
	[127290] = { exact = 60 }, -- Mugg
	[127300] = { exact = 60 }, -- Void Warden Valsuran
	[127376] = { exact = 60 }, -- Chief Alchemist Munculus
	[127776] = { exact = 60 }, -- Scaleclaw Broodmother
	[127939] = { exact = 60 }, -- Torraske the Eternal
	[128426] = { exact = 60 }, -- Gutrip <The Hungry>
	[128497] = { exact = 60 }, -- Bajiani the Slick <The Grogmaster>
	[128578] = { exact = 60 }, -- Zujothgul <The Terrace Guardian>
	[128686] = { exact = 60 }, -- Kamid the Trapper
	[128707] = { exact = 60 }, -- Rimestone
	[128935] = { exact = 60 }, -- Mala'kili <Rohnkor Keeper>
	[128973] = { exact = 60 }, -- Whargarble the Ill-Tempered <Harbor Patriarch>
	[129180] = { exact = 60 }, -- Warbringer Hozzik
	[129476] = { exact = 60 }, -- Bloated Krolusk
	[129835] = { exact = 60 }, -- Gorehorn <Trophy Buck>
	[129954] = { exact = 60 }, -- Gahz'ralka
	[129961] = { exact = 60 }, -- Atal'zul Gotaka
	[130138] = { exact = 60 }, -- Nevermore
	[130439] = { exact = 60 }, -- Ashmane
	[130897] = { exact = 60 }, -- Captain Razorspine
	[131404] = { exact = 60 }, -- Foreman Scripps
	[131476] = { exact = 60 }, -- Zayoos <Da'kani Witch Doctor>
	[132007] = { exact = 60 }, -- Galestorm
	[132086] = { exact = 60 }, -- Black-Eyed Bart <Scourge of the Great Sea>
	[132127] = { exact = 60 }, -- Foxhollow Skyterror
	[132211] = { exact = 60 }, -- Fowlmouth <The Last of His Crew>
	[133539] = { exact = 60 }, -- Lo'kuno
	[133812] = { exact = 60 }, -- Zanxib <The Engorged>
	[134106] = { exact = 60 }, -- Lumbergrasp Sentinel
	[134625] = { exact = 60 }, -- Warmother Captive
	[134638] = { exact = 60 }, -- Warlord Zothix
	[134738] = { exact = 60 }, -- Hakbi the Risen
	[134745] = { exact = 60 }, -- Skycarver Krakit
	[134884] = { exact = 60 }, -- Ragna
	[134897] = { exact = 60 }, -- Dagrus the Scorned
	[135852] = { exact = 60 }, -- Ak'tar <Slateclaw Matriarch>
	[137665] = { exact = 60 }, -- Soul Goliath
	[137704] = { exact = 60 }, -- Matron Morana
	[138299] = { exact = 60 }, -- Bloodmaw
	[139135] = { exact = 60 }, -- Squirgle of the Depths
	[139205] = { exact = 60 }, -- P4-N73R4
	[139235] = { exact = 60 }, -- Tort Jaw
	[139280] = { exact = 60 }, -- Sythian the Swift
	[139287] = { exact = 60 }, -- Sawtooth
	[139298] = { exact = 60 }, -- Pinku'shon
	[139321] = { exact = 60 }, -- Braedan Whitewall
	[139328] = { exact = 60 }, -- Sabertron
	[139968] = { exact = 60 }, -- Corrupted Tideskipper
	[140163] = { exact = 60 }, -- Warbringer Yenajz
	[140938] = { exact = 60 }, -- Croaker
	[141029] = { exact = 60 }, -- Kickers
	[141226] = { exact = 60 }, -- Haegol the Hammer
	[141616] = { exact = 60 }, -- Thundering Goliath
	[141620] = { exact = 60 }, -- Rumbling Goliath
	[142436] = { exact = 60 }, -- Ragebeak
	[142438] = { exact = 60 }, -- Venomarus
	[142508] = { exact = 60 }, -- Branchlord Aldrus
	[142683] = { exact = 60 }, -- Ruul Onestone
	[147222] = { min = 300, max = 480 }, -- Gnollfeaster
	[147435] = { exact = 60 }, -- Thelar Moonstrike
	[147744] = { exact = 60 }, -- Amberclaw <Glrglrr's Mount>
	[148037] = { exact = 60 }, -- Athil Dewfire
	[148103] = { exact = 60 }, -- Sapper Odette
	[149141] = { exact = 60 }, -- Burninator Mark V
	[149655] = { exact = 60 }, -- Croz Bloodrage
	[149659] = { exact = 60 }, -- Orwell Stevenson <Hunter Extraordinaire>
	[149660] = { exact = 60 }, -- Blackpaw
	[149662] = { exact = 60 }, -- Grimhorn
	[149663] = { exact = 60 }, -- Shadowclaw
	[150575] = { min = 1860, max = 3600 }, -- Rumblerocks
	[150937] = { min = 1200, max = 1800 }, -- Seaspit
	[151672] = { min = 1260, max = 2400 }, -- Mecharantula
	[151940] = { min = 1800, max = 3600 }, -- Uncle T'Rogg
	[152359] = { min = 1980, max = 3600 }, -- Siltstalker the Packmother
	[152360] = { min = 1860, max = 3600 }, -- Toxigore the Alpha
	[152397] = { min = 900, max = 1200 }, -- Oronu
	[152416] = { min = 2040, max = 3540 }, -- Allseer Oma'kil
	[152553] = { min = 2520, max = 3600 }, -- Garnetscale
	[152657] = { min = 900, max = 1800 }, -- Tat the Bonechewer
	[152795] = { min = 300, max = 480 }, -- Sandclaw Stoneshell
	[153226] = { min = 900, max = 1800 }, -- Steel Singer Freza
	[153658] = { min = 1920, max = 3540 }, -- Shiz'narasz the Consumer
	[154154] = { min = 300, max = 480 }, -- Honey Smasher
	[155583] = { min = 1200, max = 2400 }, -- Scrapclaw
	[156916] = { exact = 60 }, -- Inquisitor Sorin
	[156918] = { exact = 60 }, -- Inquisitor Otilia
	[156919] = { exact = 60 }, -- Inquisitor Petre
	[156986] = { min = 300, max = 480 }, -- Ogre Taskmaster
	[157160] = { min = 1800, max = 3540 }, -- Houndlord Ren
	[157171] = { min = 600, max = 900 }, -- Heixi the Stonelord
	[158406] = { min = 900, max = 1800 }, -- Scunner
	[159105] = { min = 1200, max = 1800 }, -- Collector Kash
	[159156] = { exact = 60 }, -- Grand Inquisitor Nicu
	[159157] = { exact = 60 }, -- Grand Inquisitor Aurica
	[160721] = { min = 600, max = 1200 }, -- Fallen Acolyte Erisne
	[161033] = { min = 480, max = 900 }, -- Shadowmaw
	[161105] = { min = 900, max = 1740 }, -- Indomitable Schmitd
	[161857] = { min = 1200, max = 1800 }, -- Nirvaska the Summoner
	[162147] = { min = 600, max = 1020 }, -- Corpse Eater
	[162588] = { min = 600, max = 1200 }, -- Gristlebeak
	[162690] = { min = 1860, max = 3600 }, -- Nerissa Heartless
	[162727] = { min = 300, max = 480 }, -- Bubbleblood
	[162741] = { exact = 60 }, -- Gieger <Experimental Construct>
	[162797] = { min = 900, max = 1800 }, -- Deepscar <Pit Hound>
	[162965] = { exact = 60 }, -- Huwerath
	[165290] = { exact = 60 }, -- Harika the Horrid
	[166138] = { min = 34, max = 120 }, -- Mi'kai, As Argus, the Unmaker <A Corrupted World Soul>
	[166679] = { min = 3600, max = 5100 }, -- Hopecrusher
	[170634] = { min = 1980, max = 3600 }, -- Shadeweaver Zeris
	[170787] = { exact = 60 }, -- Akros <Death's Hammer>
	[171189] = { min = 900, max = 1620 }, -- Bookkeeper Mnemis
	[171317] = { min = 1800, max = 3600 }, -- Conjured Death
	[172523] = { min = 300, max = 480 }, -- Houndmaster Vasanok
	[172524] = { min = 240, max = 480 }, -- Skittering Broodmother
	[173086] = { exact = 60 }, -- Valis the Cruel
	[175821] = { exact = 60 }, -- Ratgusher <10,000 Mawrats in a Suit of Armor>
	[178508] = { min = 600, max = 1200 }, -- Mother Phestis <Tarachnid Prime>
	[178778] = { min = 600, max = 1200 }, -- Gluttonous Overgrowth
	[178963] = { min = 1800, max = 3600 }, -- Gorkek <Bufonid Prime>
	[179043] = { min = 300, max = 480 }, -- Orixal <Gastropod Prime>
	[179565] = { min = 960, max = 1800 }, -- Relic Gorger
	[179823] = { min = 960, max = 1800 }, -- Relic Gatherer
	[180746] = { min = 1860, max = 3600 }, -- Protector of the First Ones
	[180924] = { min = 1260, max = 2460 }, -- Garudeon <Raptora Prime>
	[180978] = { min = 600, max = 1200 }, -- Hirukon <Aurelid Prime>
	[181249] = { min = 1800, max = 3420 }, -- Tethos
	[182318] = { min = 1800, max = 3600 }, -- General Zarathura <Army of the Endless>
	[183722] = { min = 1800, max = 3600 }, -- Sorranos <Vombata Prime>
	[183746] = { min = 600, max = 1200 }, -- Otiosen
	[183747] = { min = 1800, max = 3480 }, -- Vitiane
	[183764] = { min = 1800, max = 3600 }, -- Zatojin <Vespoid Prime>
	[184409] = { min = 1800, max = 3600 }, -- Euv'ouk
	[184413] = { min = 1800, max = 3600 }, -- Shifting Stargorger
	[186200] = { min = 2700, max = 5340 }, -- Harkyn Grymstone <Dragon Hunter>
	[191354] = { exact = 60 }, -- Ty'foon the Ascended
	[191713] = { exact = 60 }, -- Scytherin
	[191746] = { exact = 60 }, -- Ketess the Pillager
	[197409] = { min = 120, max = 180 }, -- Rhuzast the Tempest
	[197501] = { min = 120, max = 180 }, -- Krolkoth the Mountain
	[200537] = { min = 1140, max = 1920 }, -- Gahz'raxes <Spawn of Gahz'ragon>
	[200579] = { min = 1080, max = 1920 }, -- Ishyra <Maiden of Discernment>
	[200610] = { min = 1200, max = 1920 }, -- Duzalgor <Guardian of the Noxious Brood>
	[200717] = { min = 1200, max = 1920 }, -- Galakhad
	[200904] = { min = 1080, max = 1920 }, -- Veltrax
	[201535] = { min = 1920, max = 2700 }, -- Bloodbeak the Ravenous
	[201537] = { min = 1860, max = 2700 }, -- Groffnar
	[201538] = { min = 1920, max = 2700 }, -- Huntmaster Yrgena
	[201539] = { min = 1860, max = 2700 }, -- Stormcaller Narkena
	[201540] = { min = 1920, max = 2700 }, -- Lurgan <The Trampler>
	[201549] = { min = 1920, max = 2700 }, -- Morlash <The Unquenchable>
	[201550] = { min = 1860, max = 2700 }, -- Overloading Defense Matrix
	[201552] = { min = 1980, max = 2700 }, -- Overseer Stonetongue
	[201553] = { min = 1920, max = 2700 }, -- Grand Artificer Zeerak <The Sundered Flame>
	[201554] = { min = 1920, max = 2700 }, -- Unstable Arcanogolem
	[201555] = { min = 1980, max = 2700 }, -- Srivantor <The Sundered Flame>
	[201556] = { min = 1920, max = 2700 }, -- Waterpots <The Splasher>
	[201561] = { min = 1920, max = 2700 }, -- Motivator Krathos <The Sundered Flame>
	[203355] = { min = 2880, max = 4080 }, -- Captain Reykal
	[210161] = { min = 1200, max = 1800 }, -- Ristar the Rabid
	[216038] = { min = 600, max = 1200 }, -- The Groundskeeper
	[219266] = { min = 600, max = 1200 }, -- Escaped Cutthroat
	[219267] = { min = 600, max = 1200 }, -- Plaguehart
	[219268] = { min = 600, max = 1200 }, -- Gar'loc <High Sea Shaman>
	[219269] = { min = 600, max = 1200 }, -- Tempest Lord Incarnus
	[219270] = { min = 600, max = 1200 }, -- Kronolith, Might of the Mountain
	[219271] = { min = 600, max = 1200 }, -- Twice-Stinger the Wretched
	[219278] = { min = 600, max = 1200 }, -- Shallowshell the Clacker
	[219279] = { min = 600, max = 1200 }, -- Flamekeeper Graz
	[220269] = { min = 660, max = 1140 }, -- Cragmund <Guardian of the River>
	[220270] = { min = 600, max = 1200 }, -- Zilthara <The Deepflayer Devourer>
	[220271] = { min = 600, max = 1200 }, -- Terror of the Forge
	[220287] = { min = 600, max = 1200 }, -- Kelpmire
	[221327] = { min = 600, max = 1200 }, -- Kaheti Silk Hauler
	[221786] = { min = 600, max = 1140 }, -- Pride of Beledar
	[227545] = { min = 600, max = 900 }, -- Ikir the Flotsurge
	[228580] = { min = 600, max = 900 }, -- Plank-Master Bluebelly
	[228583] = { min = 600, max = 900 }, -- Chef Chum Platter <The Bilge Rats>
	[228608] = { min = 60, max = 180 }, -- Toxic Colossus
	[230137] = { min = 600, max = 900 }, -- Asbjorn the Bloodsoaked
	[231356] = { min = 600, max = 900 }, -- Brinebough
	[231368] = { min = 300, max = 480 }, -- Ksvir the Forgotten
	[232182] = { min = 1200, max = 1800 }, -- Prototype Mk-V
	[233471] = { exact = 60 }, -- Scrapchewer <Workplace Liability>
	[233472] = { exact = 60 }, -- Voltstrike the Charged
	[234499] = { exact = 60 }, -- Giovante <Unwitting Trial>
	[234845] = { exact = 3600 }, -- Sthaarbs <the Mindroiler>
	[241228] = { min = 600, max = 1200 }, -- Dissenter Oathland <Order of Night>
	[252465] = { min = 180, max = 300 }, -- Tarhu the Ransacker
	[257231] = { exact = 300 }, -- Gar'chak Skullcleave <Ziadan's Proxy>
	[200956] = { exact = 3720 }, -- Ookbeard <Irontide "Captain">
	[200681] = { exact = 3720 }, -- Bonesifter Marwak
	[200911] = { exact = 3720 }, -- Volcanakk
	[201013] = { exact = 3720 }, -- Wyrmslayer Angvardi
	[103575] = { exact = 30 }, -- Reef Lord Raj'his
	[261716] = { min = 4080, max = 7020 }, -- Glacial Broodmother <Frost-Hive Alpha>
	[261965] = { min = 3660, max = 7020 }, -- Sleet-Rune <The Void-Infused Watcher>
	[263947] = { min = 3660, max = 7020 }, -- Interminable Uarn <The Undying Stalk>
	[263950] = { min = 3720, max = 7020 }, -- Broxion <Contagious Anomaly>
	[264569] = { min = 3840, max = 7020 }, -- Auredar's Chassis <The Vacant Vigilant>
	[264571] = { min = 3720, max = 7020 }, -- Indomitable Mk XII <Blazing Reaver>
	[264576] = { min = 3960, max = 7020 }, -- Slaipaan <The Fel-Gorged>
	[264864] = { min = 3840, max = 7020 }, -- Xirah <Voracious Glutton>
	[264868] = { min = 4140, max = 7020 }, -- Opprimius <Reaper of Beasts>
	[264870] = { min = 3900, max = 7020 }, -- The Horror Below <The Living Whisper>
	[265698] = { min = 3720, max = 7920 }, -- Voidwarped Sporebat
	[267422] = { min = 3720, max = 7020 }, -- Warbringer Thal'kuur <The Mutinied>
	[472] = { min = 1020, max = 1800 }, -- Fedfennel
	[506] = { min = 2040, max = 3600 }, -- Sergeant Brashclaw
	[596] = { min = 2220, max = 3600 }, -- Brainwashed Noble
	[599] = { min = 2040, max = 3600 }, -- Marisa du'Paige
	[1552] = { min = 4860, max = 7200 }, -- Scale Belly
	[1910] = { min = 1020, max = 1800 }, -- Muad
	[1911] = { min = 1140, max = 1800 }, -- Deeb
	[3398] = { min = 1920, max = 3600 }, -- Gesharahan
	[7017] = { min = 300, max = 480 }, -- Lord Sinslayer
	[8503] = { min = 1020, max = 1800 }, -- Gibblewilt
	[10357] = { min = 960, max = 1800 }, -- Ressan the Needler
	[14490] = { min = 3660, max = 7200 }, -- Rippa
	[50331] = { exact = 1200 }, -- Go-Kan
	[50356] = { exact = 1200 }, -- Krol the Blade
	[50752] = { min = 1020, max = 1800 }, -- Tarantis
	[50817] = { exact = 1200 }, -- Ahone the Wanderer
	[51077] = { min = 960, max = 1800 }, -- Bushtail
	[63978] = { exact = 1200 }, -- Kri'chon <The Corpse-Reaver>
	[70000] = { exact = 1200 }, -- Al'tabim the All-Seeing
	[77519] = { min = 300, max = 480 }, -- Giantbane
	[86571] = { min = 1800, max = 3600 }, -- Durp the Hated
	[86743] = { min = 1800, max = 3420 }, -- Dekorhan
	[86835] = { min = 1800, max = 3600 }, -- Xelganak
	[87026] = { exact = 900 }, -- Mecha Plunderer
	[89675] = { min = 900, max = 1740 }, -- Commander Org'mok
	[90777] = { min = 900, max = 1800 }, -- High Priest Ikzan <Shadow Council>
	[90782] = { min = 900, max = 1800 }, -- Rasthe <Son of Sethe>
	[90888] = { min = 900, max = 1740 }, -- Drivnul <Master of Rituals>
	[91098] = { min = 900, max = 1800 }, -- Felspark
	[92517] = { exact = 1800 }, -- Krell the Serene <Blademaster of the Blackfang>
	[92887] = { min = 900, max = 1800 }, -- Steelsnout
	[92951] = { exact = 60 }, -- Houndmaster Ely
	[94413] = { exact = 60 }, -- Isel the Hammer <Forger of Shields>
	[95044] = { min = 3600, max = 7200 }, -- Terrorfist <Son of Kormrok>
	[97345] = { exact = 60 }, -- Crawshuk the Hungry
	[102303] = { exact = 60 }, -- Lieutenant Strathmar
	[106351] = { exact = 30 }, -- Artificer Lothaire
	[107269] = { exact = 60 }, -- Inquisitor Tivos
	[107846] = { exact = 60 }, -- Pinchshank <Evil Death Crab>
	[109281] = { exact = 60 }, -- Malisandra
	[109504] = { exact = 60 }, -- Ragemaw
	[111573] = { min = 300, max = 480 }, -- Kosumoth the Hungering
	[111653] = { exact = 60 }, -- Miasu <Fel Aspirant>
	[121242] = { exact = 60 }, -- Glompmaw
	[124722] = { exact = 60 }, -- Commodore Calhoun <Ashvane Trading Co.>
	[125250] = { exact = 60 }, -- Ancient Jawbreaker
	[125388] = { min = 60, max = 240 }, -- Vagath the Betrayed
	[125824] = { exact = 60 }, -- Khazaduum
	[126142] = { exact = 60 }, -- Bajiatha <The Scavenger Matriarch>
	[126889] = { exact = 60 }, -- Sorolis the Ill-Fated
	[126907] = { exact = 60 }, -- Wardrummer Zurula
	[126926] = { exact = 60 }, -- Venomjaw
	[127001] = { exact = 60 }, -- Gwugnug the Cursed
	[127090] = { exact = 60 }, -- Admiral Rel'var
	[127288] = { exact = 60 }, -- Houndmaster Kerrax
	[127291] = { exact = 60 }, -- Watcher Aival
	[128553] = { exact = 60 }, -- Azer'tor
	[128930] = { min = 41, max = 120 }, -- Rohnkor
	[131687] = { exact = 60 }, -- Tambano <The Clawed Horror>
	[131735] = { exact = 60 }, -- Idej the Wise
	[132068] = { exact = 60 }, -- Bashmu
	[132076] = { exact = 60 }, -- Totes
	[132179] = { exact = 60 }, -- Raging Swell
	[133163] = { exact = 60 }, -- Tia'Kawan <The Ill-Tempered>
	[134002] = { exact = 60 }, -- Underlord Xerxiz
	[134147] = { exact = 60 }, -- Beehemoth
	[134213] = { exact = 60 }, -- Executioner Blackwell
	[134298] = { exact = 60 }, -- Azerite-Infused Elemental
	[134694] = { exact = 60 }, -- Mor'fani the Exile
	[134754] = { exact = 60 }, -- Hyo'gi
	[134760] = { exact = 60 }, -- Darkspeaker Jo'la <Adherent of Zul>
	[136183] = { exact = 60 }, -- Crushtacean
	[136189] = { exact = 60 }, -- The Lichen King
	[136304] = { exact = 60 }, -- Songstress Nahjeen
	[136341] = { exact = 60 }, -- Jungleweb Hunter
	[137025] = { exact = 60 }, -- Broodmother
	[137708] = { exact = 60 }, -- Stone Golem
	[137825] = { exact = 60 }, -- Avalanche
	[138667] = { exact = 60 }, -- Blighted Monstrosity
	[138938] = { exact = 60 }, -- Seabreaker Skoloth
	[139322] = { exact = 60 }, -- Whitney "Steelclaw" Ramsay
	[141175] = { exact = 60 }, -- Song Mistress Dadalea
	[142088] = { exact = 60 }, -- Whirlwing
	[142716] = { exact = 60 }, -- Man-Hunter Rog
	[151702] = { min = 1860, max = 3600 }, -- Paol Pondwader
	[154330] = { min = 1860, max = 3600 }, -- Eternas the Tormentor
	[157291] = { min = 600, max = 900 }, -- Spymaster Hul'ach
	[158025] = { min = 1800, max = 3420 }, -- Darklord Taraxis
	[158594] = { min = 480, max = 900 }, -- Doomsayer Vathiris
	[158595] = { min = 600, max = 900 }, -- Thoughtstealer Vos
	[159886] = { min = 1800, max = 3540 }, -- Sister Chelicerae
	[162140] = { min = 540, max = 900 }, -- Skikx'traz
	[162141] = { min = 600, max = 900 }, -- Zuythiz
	[162711] = { min = 600, max = 1200 }, -- Deadly Dapperling
	[162767] = { min = 600, max = 1200 }, -- Pesticide
	[164388] = { min = 1200, max = 1800 }, -- Amalgamation of Light
	[166140] = { min = 35, max = 120 }, -- Senthii, As Gul'dan <From an Alternate Timeline>
	[166146] = { min = 35, max = 120 }, -- Niya, As Xavius <Some Kind of Evil Sylvar>
	[166710] = { min = 600, max = 1200 }, -- Executioner Aatron
	[167464] = { exact = 60 }, -- Grand Arcanist Dimitri
	[167851] = { min = 35, max = 120 }, -- Egg-Tender Leh'go
	[170711] = { min = 1800, max = 3600 }, -- Dolos <Death's Knife>
	[170932] = { min = 900, max = 1800 }, -- Cloudfeather Guardian
	[177336] = { min = 600, max = 1200 }, -- Zelnithop
	[177444] = { exact = 3600 }, -- Ylva <Mate of Guarm>
	[179931] = { min = 600, max = 1200 }, -- Relic Breaker Krelva
	[193688] = { min = 1800, max = 2700 }, -- Phenran
	[196535] = { min = 120, max = 180 }, -- Nezascar the Sightless
	[201181] = { exact = 3853 }, -- Mad-Eye Carrey <Irontide Captain>
	[201557] = { min = 1800, max = 2700 }, -- Graniteclaw
	[201558] = { min = 2040, max = 2700 }, -- Malgain Rockknell
	[201559] = { min = 1860, max = 2700 }, -- Shiobhan Waterborn
	[203468] = { min = 2880, max = 5160 }, -- Aquifon
	[206203] = { min = 1080, max = 2160 }, -- Moth'ethk
	[209898] = { min = 1920, max = 2760 }, -- Reefbreaker Moruud
	[210046] = { min = 3900, max = 7200 }, -- Keen-Eyed Cian
	[220266] = { min = 600, max = 1200 }, -- Coalesced Monstrosity
	[221128] = { min = 1800, max = 3540 }, -- Clawbreaker K'zithix
	[221217] = { min = 600, max = 1200 }, -- Spore-Infused Shalewing
	[228901] = { min = 120, max = 240 }, -- Dark Prophet Grshol
	[232098] = { min = 600, max = 1200 }, -- "Chowdar" <Escaped Auction Parcel #8675308>
	[232129] = { min = 600, max = 1200 }, -- Shadowhowl
}
