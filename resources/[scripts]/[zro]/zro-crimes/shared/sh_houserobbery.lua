--[[
    ZIRØ house robberies (config)

    The loop:
      1. Talk to Dee. Pick a tier you've unlocked (Burglary level, zro-progression) and a kind of lead
         (more open up as Dee trusts you). Buy tools from him.
      2. He names a mailbox. Check the mail there: you get a document saying when the owners are away
         (in-game time). Case the house with binoculars to learn more (alarm, dog, cameras, spare key, safe).
      3. Break in during that window and the house is empty. Outside it, someone is home:
         asleep at night, awake during the day. Owners on a mail lead come home when the window ends.
      4. Ghost: spare key, bump key, lockpick or glass cutter. Cut the power, kill the alarm, search carefully,
         crack the safe, hide when someone comes. Smash: kick the door or crowbar it, rummage, drill the safe,
         smash the display cases, carry the TV out. Police show up either way if it goes wrong.
      5. Leave through the front, or the back if the house has one. Sell to Dee or a specialty buyer.
         Jewelry and electronics carry serials and stay hot for a while.

    Perks come from zro-progression (Ghost / Smash / Fixer branches, see zro-progression/config.lua).
    Houses and loot spots are recorded in game and saved to data/houses.json and data/shells.json.
    See the setup commands at the bottom of this file.
]]

Config.HouseRobbery = {}
local HR = Config.HouseRobbery

HR.Skill = 'burglary'        -- zro-progression skill that gates tiers and holds the perk tree
HR.LockSkill = 'lockpicking' -- picks, bump keys, safe dials
HR.HackSkill = 'hacking'     -- alarm bypass, camera loops, cold-wallet USBs

-- The contact: leads, tools, the big score. Buys loot too.
HR.Contact = {
    id = 'houserobbery_contact',
    name = 'Dee',
    model = 'g_m_m_mexboss_01',
    -- To move him: stand where you want him and run /hr_coords to get a line to paste here.
    -- z is the ground: zro-peds puts his feet exactly there and freezes him.
    coords = vector4(909.21, -1943.45, 29.28, 269.14),
    spawnDistance = 60.0,
    anim = { scenario = 'WORLD_HUMAN_SMOKING' },
    target = { label = 'Talk to Dee', icon = 'fas fa-envelope-open-text' },
}

-- Tiers. level = Burglary level needed. police = on-duty police needed (loud adds HR.Loud.extraPolice).
-- shells = interiors this tier uses (keys of HR.Shells, only ones with loot spots in data/shells.json).
-- dogChance / cameras / keyChance / stashChance: what a house of this tier can have (rolled with the lead).
-- reinforced = windows can't be pried (glass cutter only), doors can't be kicked or bumped.
HR.Tiers = {
    [1] = {
        label = 'Southside', blurb = 'Davis, Strawberry, Grove, or out in the county. Easy money, not much of it.',
        level = 1, police = 0,
        shells = { 'lowapt', 'motel_modern', 'motel' },
        alarm = false, dogChance = 0.0, cameras = 0, keyChance = 0.20, stashChance = 0.25,
        searchXP = 8, cleanXP = 40, loudXP = 15,
    },
    [2] = {
        label = 'Mid-tier', blurb = 'Mirror Park, Vespucci Canals, the beach. Alarms, dogs, better stuff.',
        level = 5, police = 0, -- TESTING: was 1
        shells = { 'midapt', 'midapart', 'hl_tinsel42', 'hl_delperro4' },
        alarm = true, dogChance = 0.25, cameras = 0, keyChance = 0.12, stashChance = 0.4,
        searchXP = 14, cleanXP = 90, loudXP = 30,
    },
    [3] = {
        label = 'High-end', blurb = 'Rockford Hills, Vinewood Hills. Cameras, dogs, armed owners, real money.',
        level = 10, police = 0, -- TESTING: was 2
        shells = { 'stilt_wildoats', 'stilt_hillcrest', 'stilt_hillcrest2862', 'hl_integrity28', 'hl_majestic2' },
        alarm = true, dogChance = 0.4, cameras = 2, keyChance = 0.06, stashChance = 0.6, reinforced = true,
        searchXP = 22, cleanXP = 160, loudXP = 50,
    },
}

-- Shells: either a zro-interiors export that builds a prop shell under the house, or a real GTA interior.
-- A loot spot in data/shells.json is { type, x, y, z, h } relative to the shell's origin, plus optional:
--   prop  = model spawned there (furniture, a TV, a painting...)   take  = true: the prop goes when searched
--   item  = always gives this item instead of rolling the loot table   label = target text   tz = target height
--   hide  = (real interiors) model already in the room that disappears when taken   ground = drop the prop to the floor
-- Per shell, also optional: bed / owner (where the owner sleeps / stands), bedAnim, panel (alarm panel),
-- back (a back door: leaving there puts you at the house's back window), dog, cameras = { {x,y,z,h} }.
HR.Shells = {
    frankaunt = { label = "Franklin's aunt", export = 'CreateFranklinAunt' },
    trailer   = { label = 'Trailer', export = 'CreateCaravanShell' },
    v16low    = { label = 'Small apartment', export = 'CreateApartmentShell' },
    v16mid    = { label = 'Mid house', export = 'CreateTier1House' },
    lester    = { label = "Lester's", export = 'CreateLesterShell' },
    trevor    = { label = "Trevor's", export = 'CreateTrevorsShell' },
    midapart  = { label = 'Furnished apartment', export = 'CreateHouseRobbery' },
    motel_modern = { label = 'Modern studio', export = 'CreateFurniMotelModern' },
    michael   = { label = "Michael's", export = 'CreateMichael' },
    ranch     = { label = 'Ranch', export = 'CreateRanchShell' },

    -- Real GTA interiors, fully furnished. origin = reference point for the spots, door = where you stand
    -- inside the front door, exit = the Leave target (defaults to door). Every break-in gets its own routing
    -- bucket, so any number of crews can be in one at once. zro-ipls loads all of these except the motel
    -- (ipl = requested by this script). cull = models of the tower around a high-rise apartment, hidden
    -- while you're inside so the windows show the city.
    lowapt          = { label = 'Low-end apartment', origin = vector3(261.4586, -998.8196, -99.00863), door = vector4(266.11, -1007.61, -101.01, 357.68) },
    midapt          = { label = 'Mid-range apartment', origin = vector3(347.2686, -999.2955, -99.19622), door = vector4(346.55, -1012.83, -99.2, 5.8) },
    stilt_wildoats  = { label = '3655 Wild Oats Drive', origin = vector3(-169.286, 486.4938, 137.4436), door = vector4(-174.27, 497.71, 137.65, 191.5) },
    stilt_hillcrest = { label = '2868 Hillcrest Avenue', origin = vector3(-763.107, 615.906, 144.1401), door = vector4(-758.22, 619.05, 144.14, 105.59) },
    -- v2 (spots from fivem-burglary, kz-houserobbery, qbx_properties, nts_houserobbery: see data/CREDITS.md)
    motel = {
        label = 'Motel room', origin = vector3(152.0, -1004.0, -99.0), door = vector4(151.85, -1005.84, -99.0, 331.0),
        ipl = 'hei_hw1_blimp_interior_v_motel_mp_milo_',
    },
    stilt_hillcrest2862 = { label = '2862 Hillcrest Avenue', origin = vector3(-676.127, 588.612, 145.1698), door = vector4(-682.43, 592.71, 145.37, 224.91) },
    hl_integrity28 = {
        label = '4 Integrity Way, Apt 28', origin = vector3(-26.66, -596.81, 79.03), door = vector4(-26.66, -596.81, 80.03, 67.54),
        exit = vector3(-30.58, -595.4, 80.03), cull = { 'hei_dt1_03_build1x', 'DT1_Emissive_DT1_03_b1', 'dt1_03_dt1_Emissive_b1' },
    },
    hl_tinsel42 = {
        label = 'Tinsel Towers, Apt 42', origin = vector3(-607.7, 58.84, 97.2), door = vector4(-607.7, 58.84, 98.2, 264.63),
        exit = vector3(-604.06, 58.99, 98.2), cull = { 'apa_ss1_02_building01', 'SS1_02_Building01_LOD' },
    },
    hl_delperro4 = {
        label = 'Del Perro Heights, Apt 4', origin = vector3(-1454.73, -537.03, 73.04), door = vector4(-1454.73, -537.03, 74.04, 212.89),
        exit = vector3(-1453.02, -539.5, 74.04), cull = { 'sm_14_emissive', 'hei_sm_14_bld2' },
    },
    hl_majestic2 = {
        label = 'Richard Majestic, Apt 2', origin = vector3(-916.66, -367.19, 113.27), door = vector4(-916.66, -367.19, 114.27, 294.44),
        exit = vector3(-913.99, -365.81, 114.27), cull = { 'hei_bh1_08_bld2', 'bh1_emissive_bh1_08', 'bh1_08_bld2_LOD', 'bh1_08_em' },
    },
    -- the big score (HR.BigScores): only reachable through Dee's contract
    franklin = { label = '3671 Whispymound Drive', origin = vector3(0.0, 530.0, 175.0), door = vector4(7.12, 536.62, 176.03, 158.0), bigScore = true },
}

-- Break-in n uses routing bucket BucketBase + house id.
HR.BucketBase = 7000

-- Shells are built this far below the front door. Houses being robbed at the same time get spread out.
HR.ShellDepth = 45.0
HR.ShellSpacing = 60.0

---------------------------------------------------------------------------------------------------
-- Leads, mail and Dee
---------------------------------------------------------------------------------------------------

HR.Lead = {
    cooldown = 5,          -- real minutes between leads from the contact (per character)
    expires = 90,          -- real minutes a lead/document stays good (about two in-game days)
    -- the owners leave between `startIn` in-game minutes from now, for `length` in-game minutes
    -- (zro-weather: 1 in-game minute = 2 real seconds, so 180 = 6 real minutes)
    startIn = { 60, 240 },
    length = 180,
    mailTime = 4000,       -- ms to go through the mail
    mailWitness = 0.05,    -- chance a neighbour reports you going through the mail
    mailProp = 'prop_letterbox_04', -- spawned at the mailbox spot if the house has one
    countyChance = 0.25,   -- chance a lead is out in the county (Sandy, Paleto...) when the tier has both
}

-- Kinds of lead. rep = how much Dee has to trust you (HR.Rep). The owners of a 'mail' or 'nightshift' house
-- come home; vacation houses stay empty but always have the alarm on.
HR.LeadTypes = {
    { key = 'mail', label = 'Mail', rep = 0, text = "Regular mail. It'll say when they're out." },
    { key = 'vacation', label = 'Vacation', rep = 2, text = "They're away for days. Long window, but the alarm is always on.", length = 420, alarm = true, noReturn = true },
    { key = 'nightshift', label = 'Night shift', rep = 4, text = 'Works nights, 22:00 to 06:00. Sometimes comes home early.', fixed = { 22 * 60, 6 * 60 }, earlyChance = 0.3 },
    { key = 'insider', label = 'Insider', rep = 6, text = 'The cleaner sold me the alarm code. Costs you up front.', price = { 400, 900, 1600 }, code = true },
    { key = 'collector', label = 'Collector', rep = 8, text = 'A buyer wants one thing out of a house. Pays double for it.', collector = true },
}

-- Things the collector asks for, by tier (one at random). Dee pays `mult` times his price for the first one.
HR.Collector = {
    mult = 2.0,
    hours = 3, -- real hours to bring it
    items = {
        [1] = { 'coin_collection', 'vinyl_record', 'gameconsole' },
        [2] = { 'designer_bag', 'whiskey_rare', 'drone_stolen', 'golf_clubs', 'painting' },
        [3] = { 'painting', 'signed_guitar', 'gold_record', 'jeweled_egg', 'bearer_bonds' },
    },
}

-- Dee's trust, kept on the character (metadata). Clean jobs count more than loud ones.
HR.Rep = {
    meta = 'hr_rep',
    clean = 2, loud = 1, collector = 3, bigScore = 4,
    titles = { { 0, 'Stranger' }, { 2, 'Known face' }, { 4, 'Trusted' }, { 6, 'Partner' }, { 8, 'Family' } },
}

-- Dee's tools (cash). rep = trust needed, level = Burglary level needed.
HR.DeeShop = {
    { item = 'bumpkey', price = 75, rep = 0 },
    { item = 'dog_treat', price = 60, rep = 0 },
    { item = 'burglar_bag', price = 400, rep = 0 },
    { item = 'stethoscope', price = 250, rep = 2 },
    { item = 'alarm_bypass', price = 500, rep = 2, metadata = { uses = 3 } },
    { item = 'glasscutter', price = 350, rep = 4, level = 10 },
}

-- Respec: Dee knows people who'll forget how you used to work. Costs base + perPoint for every point spent.
HR.Respec = { base = 1000, perPoint = 250 }

-- Night (in-game hours): someone home outside the window is asleep. During the day they're awake.
HR.Night = { from = 22, to = 6 }

---------------------------------------------------------------------------------------------------
-- Casing (binoculars)
---------------------------------------------------------------------------------------------------

HR.Casing = {
    item = 'binoculars',
    range = 70.0,   -- metres from the front door
    hold = 3.0,     -- seconds to hold still on the house for one card
    xp = 3,
    codeChance = 0.35, -- someone awake by day, alarm in the house: the chance a look catches them punching in the code
    -- what a look can reveal (in this order of preference when there's a choice)
    cards = { 'alarm', 'dog', 'camera', 'key', 'safe', 'stash' },
}

---------------------------------------------------------------------------------------------------
-- Getting in
---------------------------------------------------------------------------------------------------

HR.Entry = {
    lockpickItems = { 'lockpick', 'advancedlockpick' },
    breakChance = 0.35,        -- lockpick breaks on a failed attempt (less with Lockpicking and Steady Hands)
    neighbourChance = { [1] = 0.10, [2] = 0.15, [3] = 0.25 }, -- a failed pick gets reported
    windowItem = 'screwdriverset',
    windowTime = 12000,
    cutItem = 'glasscutter',   -- reinforced (tier 3) windows
    cutTime = 15000,
    forceItem = 'WEAPON_CROWBAR',
    forceTime = 4000,
    bumpItem = 'bumpkey',      -- not on reinforced doors
    bumpTime = 4000,
    bumpBreak = 0.4,           -- a bump key breaks this often (less with Lockpicking and Steady Hands)
    keyItem = 'house_key',
    keyTime = 3000,
    matTime = 3500,            -- check under the mat / plant pot for a spare key
    kicks = { 1, 3 },          -- kicks a door needs (Breacher: one fewer)
    kickTime = 1400,
}

-- Alarms: armed when you come in (tiers with alarm = true or a vacation lead, and only when nobody's home).
-- Kill it at the panel: the code (instant), a bypass kit (Hacking), or a screwdriver set (hard). Fail and it
-- goes silent: police get the call silentDelay seconds later and you don't know exactly when.
HR.Alarm = {
    time = 25,
    item = 'screwdriverset',
    checks = { [1] = { 'easy', 'medium', 'medium' }, [2] = { 'easy', 'medium', 'medium' }, [3] = { 'medium', 'medium', 'hard', 'hard' } },
    bypassItem = 'alarm_bypass',
    bypassUses = 3,
    bypassChecks = { -- by Hacking level: the highest level you have
        [1] = { 'easy', 'medium', 'medium' },
        [5] = { 'easy', 'easy', 'medium' },
        [10] = { 'easy', 'easy' },
    },
    codeItem = 'alarm_code',
    silentDelay = { 60, 90 },
    -- loop the cameras from the panel (Hacking level 3+)
    loop = { level = 3, checks = { 'easy', 'medium', 'medium' } },
    beep = { name = 'Beep_Red', set = 'DLC_HEIST_HACKING_SNAKE_SOUNDS' },
}

-- The fuse box outside (the door, or a spot set with /hr_setfuse). Cut it and the alarm, the lights and the
-- cameras are dead until the house closes. Owners and cameras see half as far in the dark.
HR.Power = {
    item = 'wirecutters',
    time = 6000,
    checks = { 'easy', 'medium' },
    lasts = 15, -- real minutes the cut stays good if nobody goes in
    darkSight = 0.5,
}

HR.Loud = {
    extraPolice = 0, -- TESTING: was 1
    -- No clock and no search limit: police get the call (alarm, owner, neighbours) and roleplay does the rest.
    searchSpeed = 0.5,                            -- search times are multiplied by this
    adrenaline = 0.75,                            -- Adrenaline perk: loud searches take this much of the time
}

---------------------------------------------------------------------------------------------------
-- Inside
---------------------------------------------------------------------------------------------------

-- Noise: per second while inside, by how you move. Goes down by `decay` every second.
HR.Noise = {
    max = 100,
    sprint = 7, run = 3, walk = 0.6, crouch = 0, jump = 5,
    softSteps = 0.6,         -- Soft Steps perk
    phantom = 0.5,           -- Phantom perk: sleepers wake half as fast
    decay = 1.5,
    failedSearch = 15,
    failedSafe = 25,
    awakeHears = 60,         -- an awake owner comes to look at this much noise... and catches you at max
}

-- Someone home and awake: they see you if you're this close and in their line of sight (crouching halves it).
HR.Sight = { range = 8.0, touch = 2.0, seconds = 1.0 }

HR.Owner = {
    models = { 'a_m_m_bevhills_01', 'a_f_y_bevhills_02', 'a_m_y_hipster_01', 'a_f_m_downtown_01', 'a_m_m_soucent_02', 'a_f_y_soucent_01' },
    sleepAnim = { dict = 'timetable@tracy@sleep@', clip = 'idle_c' },  -- on the bed, when the shell has a bed spot
    sleepScenario = 'WORLD_HUMAN_BUM_SLUMPED',                     -- passed out on the floor, when it doesn't
    sitAnim = { dict = 'amb@world_human_picnic@male@base', clip = 'base' }, -- sitting up, looking around
    awakeScenarios = { 'WORLD_HUMAN_STAND_MOBILE', 'WORLD_HUMAN_AA_COFFEE', 'WORLD_HUMAN_SMOKING' },
    callDelay = 8,                                  -- seconds after they run before police get the call
    armedChance = { [1] = 0.0, [2] = 0.15, [3] = 0.5 },
    weapon = 'WEAPON_PISTOL',
    -- sleepers: noise this high and they stir (a warning), this high and they sit up and look around.
    -- Sitting up, they lie back down once it's quiet; if they see you, or it hits max, they're awake.
    stir = 40, sit = 70, settle = 25,
    search = 15,          -- seconds an owner looks for the noise before giving up (hiding pays off)
    homeWarning = 10,     -- seconds between "a car pulls up" and the owner walking in
    -- hold-up: aim a gun at a woken owner from this close and they freeze. Zip ties stop the call for good,
    -- but once they get free (invasionDelay seconds after the house closes) it's reported as an armed home invasion.
    holdRange = 12.0,
    holdFor = 8,          -- seconds they stay frozen after you look away
    zipItem = 'zipties',
    zipTime = 4000,
    invasionDelay = 120,
}

-- Guard dogs (tier dogChance). Big ones bark then bite, small ones just bark (which wakes everyone).
-- A treat puts either to sleep. Dog Whisperer: they take twice as long to notice you.
HR.Dogs = {
    big = { 'a_c_rottweiler', 'a_c_shepherd' },
    small = { 'a_c_pug', 'a_c_westy', 'a_c_poodle' },
    bigChance = 0.5,
    notice = 2.0,          -- seconds in range and sight before it notices you
    range = 7.0,
    barkNoise = 8,         -- noise per second while it barks
    biteAfter = 5,         -- seconds of barking before a big dog goes for you
    neighbourAfter = 15,   -- an empty house with a barking dog: a neighbour calls it in after this long
    treatItem = 'dog_treat',
    treatRange = 6.0,
}

-- Cameras (tier cameras). They see you without a mask: the footage goes to police with any report, and the
-- owner reports it later even if nothing else went wrong. Mask, spray paint, a loop at the panel, or no power.
HR.Cameras = {
    prop = 'prop_cctv_cam_06a',
    range = 10.0,
    cone = 0.45,          -- how wide they look (dot product, lower is wider)
    seconds = 1.0,
    sprayItem = 'spray_can',
    sprayTime = 3000,
    reportDelay = 180,    -- seconds after the house closes that the owner finds unmasked footage
}

-- Searching. Careful = quiet, normal speed. Rummage = faster, noisy when someone's home, breaks fragile stuff.
HR.Search = {
    lightFingers = 0.75,   -- careful search time with Light Fingers
    rummageSpeed = 0.5,
    quickHands = 0.7,      -- rummage time and noise with Quick Hands
    rummageNoise = 25,
    fragileChance = 0.35,
    fragile = { perfume = true, camera_stolen = true, whiskey_rare = true, vinyl_record = true, drone_stolen = true },
    noteChance = 0.15,     -- a drawer turns up the safe combination (houses with a safe)
    wallSafeChance = 0.35, -- tier 3: a wall safe behind a painting you take
    stashXP = 15,
}

-- Safes: crack the dial (zro-crimes NUI), punch in the combination from a note, drill it, or (tier 1-2)
-- carry the whole thing out and open it later.
HR.Safe = {
    digits = { [1] = 2, [2] = 3, [3] = 4 },
    seconds = { [1] = 60, [2] = 75, [3] = 90 },
    window = 1,            -- how close (on the 0-99 dial) counts as right; stethoscope, Safecracker and
    stethoscope = 1,       -- Lockpicking level add to it
    safecracker = 1,
    lockLevel = { level = 10, bonus = 1 },
    feel = { base = 3, stethoscope = 7 }, -- how far away you can feel it getting close
    strikes = 3,
    stethoscopeItem = 'stethoscope',
    noteItem = 'safe_note',
    drillItem = 'safe_drill',
    drillUses = 3,
    drillTime = { 45, 60 }, -- seconds (Drill Sergeant: 35% faster, never jams)
    jamChance = 0.3,
    drillNoise = 60,
    carry = { [1] = true, [2] = true },
    carryItem = 'small_safe',
    openFee = 250,         -- Dee cracks a small safe for you
    xp = { [1] = 20, [2] = 35, [3] = 50 },
    lockXP = 15,           -- Lockpicking XP for a cracked dial
}

-- Tier 3: jewelry spots are glass cases. Smash one with a melee weapon: fast, loud, double loot.
HR.Display = { tiers = { [3] = true }, time = 2500, noise = 50, rolls = 2 }

HR.Instance = {
    emptyClose = 60,  -- seconds with nobody inside before the house closes up
    maxTime = 20,     -- real minutes a break-in can stay open
    cooldown = 45,    -- real minutes before the same house can be hit again
    scene = 15,       -- real minutes a reported house stays open for police (crime scene)
}

-- Spot types for loot. time in ms (careful search).
HR.SpotTypes = {
    drawer      = { label = 'Search drawers', icon = 'fas fa-box-open', time = 6000, anim = { dict = 'anim@gangops@facility@servers@bodysearch@', clip = 'player_search' } },
    wardrobe    = { label = 'Search wardrobe', icon = 'fas fa-shirt', time = 7000, anim = { dict = 'anim@gangops@facility@servers@bodysearch@', clip = 'player_search' }, hide = 'Hide in the wardrobe' },
    cabinet     = { label = 'Search cabinet', icon = 'fas fa-door-closed', time = 6000, anim = { dict = 'anim@gangops@facility@servers@bodysearch@', clip = 'player_search' } },
    jewelry     = { label = 'Check jewelry box', icon = 'fas fa-gem', time = 5000, anim = { dict = 'anim@gangops@facility@servers@bodysearch@', clip = 'player_search' } },
    electronics = { label = 'Grab electronics', icon = 'fas fa-laptop', time = 6000, anim = { dict = 'anim@gangops@facility@servers@bodysearch@', clip = 'player_search' } },
    safe        = { label = 'Safe', icon = 'fas fa-vault', time = 12000, safe = true, anim = { dict = 'mini@safe_cracking', clip = 'dial_turn_anti_fast_1' } },
    big         = { label = 'Take it', icon = 'fas fa-tv', time = 4000, anim = { dict = 'anim@heists@box_carry@', clip = 'idle' }, noRummage = true },
    gold        = { label = 'Grab the gold', icon = 'fas fa-coins', time = 5000, anim = { dict = 'anim@gangops@facility@servers@bodysearch@', clip = 'player_search' }, noRummage = true },
    note        = { label = 'Read the note', icon = 'fas fa-note-sticky', time = 2000, anim = { dict = 'amb@prop_human_bum_bin@base', clip = 'base' }, noRummage = true, noLoot = true },
    stash       = { label = 'Something is loose here', icon = 'fas fa-magnifying-glass', time = 6000, anim = { dict = 'anim@gangops@facility@servers@bodysearch@', clip = 'player_search' }, noRummage = true },
}

-- Loot. Each search rolls `rolls` times on the table for its tier and spot type.
-- entry = { item, min, max, weight }. item 'money' is cash. chance = chance the roll gives anything.
HR.Loot = {
    [1] = {
        drawer      = { rolls = 1, chance = 0.8, { 'money', 40, 160, 40 }, { 'goldchain', 1, 1, 15 }, { 'phone_stolen', 1, 1, 15 }, { 'perfume', 1, 1, 20 }, { 'lockpick', 1, 1, 10 }, { 'pills_rx', 1, 2, 15 }, { 'coin_collection', 1, 1, 4 } },
        wardrobe    = { rolls = 1, chance = 0.7, { 'money', 20, 120, 40 }, { 'perfume', 1, 1, 30 }, { 'goldchain', 1, 1, 15 }, { 'rolex', 1, 1, 5 }, { 'vinyl_record', 1, 2, 10 } },
        cabinet     = { rolls = 1, chance = 0.7, { 'money', 20, 100, 40 }, { 'phone_stolen', 1, 1, 25 }, { 'electronics', 1, 3, 35 }, { 'pills_rx', 1, 2, 15 }, { 'vinyl_record', 1, 1, 10 } },
        jewelry     = { rolls = 1, chance = 0.9, { 'goldchain', 1, 2, 50 }, { 'rolex', 1, 1, 15 }, { 'diamond_ring', 1, 1, 8 }, { 'coin_collection', 1, 1, 10 } },
        electronics = { rolls = 1, chance = 1.0, { 'phone_stolen', 1, 1, 40 }, { 'tablet_stolen', 1, 1, 25 }, { 'gameconsole', 1, 1, 20 }, { 'laptop', 1, 1, 10 } },
        safe        = { rolls = 2, chance = 1.0, { 'money', 300, 700, 50 }, { 'rolex', 1, 1, 25 }, { 'diamond_ring', 1, 1, 15 }, { 'coin_collection', 1, 1, 10 } },
        big         = { rolls = 1, chance = 1.0, { 'speaker_stolen', 1, 1, 50 }, { 'flatscreen_tv', 1, 1, 35 }, { 'microwave', 1, 1, 15 } },
        stash       = { rolls = 1, chance = 1.0, { 'money', 200, 500, 60 }, { 'goldchain', 1, 2, 20 }, { 'pills_rx', 2, 4, 20 } },
    },
    [2] = {
        drawer      = { rolls = 1, chance = 0.85, { 'money', 120, 380, 40 }, { 'goldchain', 1, 2, 20 }, { 'rolex', 1, 1, 10 }, { 'phone_stolen', 1, 1, 15 }, { 'perfume', 1, 2, 15 }, { 'cufflinks', 1, 1, 10 }, { 'pills_rx', 1, 3, 8 } },
        wardrobe    = { rolls = 1, chance = 0.8, { 'money', 80, 260, 40 }, { 'perfume', 1, 2, 25 }, { 'rolex', 1, 1, 15 }, { 'pearl_necklace', 1, 1, 10 }, { 'designer_bag', 1, 1, 12 } },
        cabinet     = { rolls = 1, chance = 0.8, { 'money', 80, 240, 35 }, { 'tablet_stolen', 1, 1, 25 }, { 'electronics', 2, 4, 30 }, { 'laptop', 1, 1, 10 }, { 'whiskey_rare', 1, 1, 12 } },
        jewelry     = { rolls = 2, chance = 0.9, { 'goldchain', 1, 2, 40 }, { 'rolex', 1, 1, 25 }, { 'pearl_necklace', 1, 1, 20 }, { 'diamond_ring', 1, 1, 15 }, { 'cufflinks', 1, 1, 15 } },
        electronics = { rolls = 1, chance = 1.0, { 'laptop', 1, 1, 35 }, { 'tablet_stolen', 1, 1, 30 }, { 'gameconsole', 1, 1, 25 }, { 'camera_stolen', 1, 1, 10 }, { 'drone_stolen', 1, 1, 12 } },
        safe        = { rolls = 2, chance = 1.0, { 'money', 700, 1600, 50 }, { 'rolex', 1, 2, 20 }, { 'diamond_ring', 1, 1, 20 }, { 'goldbar', 1, 1, 10 }, { 'crypto_usb', 1, 1, 5 } },
        big         = { rolls = 1, chance = 1.0, { 'flatscreen_tv', 1, 1, 45 }, { 'speaker_stolen', 1, 1, 25 }, { 'painting', 1, 1, 15 }, { 'golf_clubs', 1, 1, 15 } },
        stash       = { rolls = 1, chance = 1.0, { 'money', 600, 1400, 60 }, { 'rolex', 1, 1, 20 }, { 'whiskey_rare', 1, 1, 20 } },
    },
    [3] = {
        drawer      = { rolls = 2, chance = 0.85, { 'money', 250, 700, 40 }, { 'rolex', 1, 1, 20 }, { 'diamond_ring', 1, 1, 15 }, { 'pearl_necklace', 1, 1, 15 }, { 'perfume', 1, 2, 10 }, { 'cufflinks', 1, 1, 12 }, { 'blackmail_photos', 1, 1, 4 } },
        wardrobe    = { rolls = 1, chance = 0.85, { 'money', 200, 500, 35 }, { 'rolex', 1, 1, 25 }, { 'pearl_necklace', 1, 1, 20 }, { 'diamond_ring', 1, 1, 20 }, { 'designer_bag', 1, 1, 15 } },
        cabinet     = { rolls = 1, chance = 0.85, { 'money', 150, 450, 35 }, { 'laptop', 1, 1, 30 }, { 'camera_stolen', 1, 1, 20 }, { 'electronics', 2, 5, 15 }, { 'whiskey_rare', 1, 2, 15 }, { 'gold_record', 1, 1, 4 } },
        jewelry     = { rolls = 2, chance = 1.0, { 'diamond_ring', 1, 2, 35 }, { 'rolex', 1, 2, 30 }, { 'pearl_necklace', 1, 1, 25 }, { 'goldbar', 1, 1, 10 } },
        electronics = { rolls = 2, chance = 1.0, { 'laptop', 1, 1, 40 }, { 'camera_stolen', 1, 1, 30 }, { 'tablet_stolen', 1, 1, 30 }, { 'drone_stolen', 1, 1, 20 } },
        safe        = { rolls = 3, chance = 1.0, { 'money', 1500, 3500, 45 }, { 'goldbar', 1, 2, 25 }, { 'diamond_ring', 1, 2, 20 }, { 'rolex', 1, 2, 10 }, { 'bearer_bonds', 1, 1, 8 }, { 'crypto_usb', 1, 1, 8 }, { 'blackmail_photos', 1, 1, 6 }, { 'deposit_key', 1, 1, 4 }, { 'jeweled_egg', 1, 1, 2 }, { 'WEAPON_PISTOL', 1, 1, 3 }, { 'ammo-9', 12, 24, 6 } },
        big         = { rolls = 1, chance = 1.0, { 'painting', 1, 1, 40 }, { 'flatscreen_tv', 1, 1, 25 }, { 'speaker_stolen', 1, 1, 10 }, { 'signed_guitar', 1, 1, 15 }, { 'golf_clubs', 1, 1, 10 } },
        stash       = { rolls = 1, chance = 1.0, { 'money', 1500, 3000, 55 }, { 'goldbar', 1, 1, 20 }, { 'bearer_bonds', 1, 1, 15 }, { 'blackmail_photos', 1, 1, 10 } },
        gold        = { rolls = 1, chance = 1.0, { 'goldbar', 1, 3, 80 }, { 'diamond_ring', 1, 2, 15 }, { 'jeweled_egg', 1, 1, 5 } },
    },
}

-- Big items: carried in both hands (no sprinting, no driving) until they're put in a trunk.
-- You can only carry one at a time. Pack Mule: you can jog with them.
HR.BigItems = {
    flatscreen_tv = { prop = 'prop_tv_flat_01', bone = 28422, offset = vector3(0.0, -0.25, 0.1), rot = vector3(0.0, 0.0, 180.0) },
    painting = { prop = 'ch_prop_vault_painting_01a', bone = 28422, offset = vector3(0.0, -0.1, 0.0), rot = vector3(0.0, 0.0, 90.0) },
    speaker_stolen = { prop = 'prop_speaker_06', bone = 28422, offset = vector3(0.0, -0.18, -0.1), rot = vector3(0.0, 0.0, 0.0) },
    microwave = { prop = 'prop_micro_01', bone = 28422, offset = vector3(0.0, -0.1, -0.05), rot = vector3(0.0, 0.0, 180.0) },
    golf_clubs = { prop = 'prop_golf_bag_01b', bone = 28422, offset = vector3(0.0, -0.2, -0.3), rot = vector3(0.0, 0.0, 0.0) },
    signed_guitar = { prop = 'prop_acc_guitar_01', bone = 28422, offset = vector3(0.0, -0.15, 0.05), rot = vector3(0.0, 90.0, 0.0) },
    small_safe = { prop = 'prop_ld_int_safe_01', bone = 28422, offset = vector3(0.0, -0.25, -0.2), rot = vector3(0.0, 0.0, 180.0) },
}

---------------------------------------------------------------------------------------------------
-- Selling: Dee buys everything; specialty buyers pay more for their thing. Hot goods (serials still
-- reported stolen) sell for less, and the pawn shop won't touch them.
---------------------------------------------------------------------------------------------------

HR.Fence = {
    swing = 0.2,           -- prices move up/down by up to this once per real day
    haggler = 0.10,        -- Haggler perk
    hotMult = 0.6,         -- Dee pays this much for hot goods
    prices = {
        goldchain = 180, rolex = 420, diamond_ring = 650, pearl_necklace = 380, perfume = 45,
        phone_stolen = 90, tablet_stolen = 160, laptop = 300, gameconsole = 220, camera_stolen = 260,
        goldbar = 1500, flatscreen_tv = 550, painting = 1200, speaker_stolen = 280, statue = 450,
        pills_rx = 60, vinyl_record = 90, coin_collection = 150, microwave = 80,
        designer_bag = 350, whiskey_rare = 280, drone_stolen = 400, cufflinks = 220, golf_clubs = 450,
        signed_guitar = 1400, gold_record = 900, jeweled_egg = 3000, bearer_bonds = 2000,
        crypto_usb = 500, blackmail_photos = 600, deposit_key = 350,
    },
}

-- Hot goods: these items get a serial when they're found, reported stolen for `minutes` real minutes
-- (Cool Hands: half). Police can run a serial with /serialcheck.
HR.Hot = {
    minutes = 120,
    items = {
        goldchain = true, rolex = true, diamond_ring = true, pearl_necklace = true, cufflinks = true,
        phone_stolen = true, tablet_stolen = true, laptop = true, gameconsole = true, camera_stolen = true,
        drone_stolen = true, flatscreen_tv = true, speaker_stolen = true,
    },
    keep = 48, -- real hours a serial stays on file for police
}

-- Specialty buyers. perk = zro-progression burglary perk needed. hours = in-game hours they're around.
-- items = price multiplier on Dee's base price for what they buy (everything else they won't touch).
HR.Buyers = {
    art = {
        name = 'Vivian', label = 'Art dealer', model = 'a_f_y_bevhills_04',
        coords = vector3(-913.54, 108.5, 55.03), -- front door of a Rockford Hills house (taken off the robbery list)
        houseId = 731, perk = 'connected', hours = { 20, 5 },
        hotMult = 1.0, -- art doesn't carry serials
        items = { painting = 1.4, statue = 1.4, gold_record = 1.4, jeweled_egg = 1.3, signed_guitar = 1.4, coin_collection = 1.3, vinyl_record = 1.3, blackmail_photos = 1.5 },
        lines = { greet = 'Quietly, please. What have you brought me?', closed = "I don't do business in daylight.", nothing = "Nothing here I'd hang on a wall." },
    },
    tech = {
        name = 'Ziggy', label = 'Electronics buyer', model = 'a_m_y_hipster_02',
        coords = vector3(-122.86, -1590.89, 34.21), -- front door of a Carson Ave house (taken off the robbery list)
        houseId = 12, perk = 'connected',
        hotMult = 0.8, -- wipes them himself
        items = { laptop = 1.3, tablet_stolen = 1.3, phone_stolen = 1.3, gameconsole = 1.3, camera_stolen = 1.3, drone_stolen = 1.3, crypto_usb = 1.2, flatscreen_tv = 1.2, speaker_stolen = 1.2 },
        lines = { greet = 'Talk fast. What tech you got?', nothing = "That's not tech, man." },
    },
    pawn = {
        name = 'Pawn shop', label = 'Pawn shop', model = 's_m_m_highsec_01',
        coords = vector4(412.34, 314.81, 103.13, 207.0), -- check this spot in game (qb-pawnshop's default counter)
        hours = { 8, 20 }, mult = 0.85, coldOnly = true,
        lines = { greet = "Pawn and jewelry. What are we looking at?", closed = "We're closed. Come back in the morning.", hot = "This is on a stolen list. Get it out of my shop.", nothing = 'Nothing I can take.' },
    },
}

---------------------------------------------------------------------------------------------------
-- Paper trail
---------------------------------------------------------------------------------------------------

-- Cold-wallet USB: crack it with a laptop (Hacking level 5). Three wrong tries and it wipes itself.
HR.Crypto = {
    item = 'crypto_usb', laptop = 'laptop', level = 5,
    payout = { 1000, 4000 }, bonusLevel = 15, bonus = 1.25,
    tries = 3, time = 15000,
    checks = { [5] = { 'medium', 'medium', 'hard' }, [10] = { 'easy', 'medium', 'medium' }, [15] = { 'easy', 'easy', 'medium' } },
    xp = 40,
}

---------------------------------------------------------------------------------------------------
-- The big score: a landmark house as a contract from Dee. Needs the Fixer capstone (Big Fish) and a buy-in.
-- Each character can take part once per server restart (going in with a crew counts as your once).
---------------------------------------------------------------------------------------------------

HR.BigScores = {
    franklin = {
        id = 9001,
        label = '3671 Whispymound Drive',
        blurb = "Big place up in the hills. Owner's out of town. Gold in the house, alarm on a one-minute timer, and word is the code's written down somewhere inside.",
        tier = 3,
        shell = 'franklin',
        perk = 'big_fish',
        buyIn = 5000,
        door = { x = 8.59, y = 540.22, z = 176.03, w = 158.0 }, -- outside the front door
        alarmTime = 60,
        cameras = 2,
        dog = true,
        cleanXP = 500, loudXP = 150,
    },
}

---------------------------------------------------------------------------------------------------
-- XP (Burglary unless it says otherwise)
---------------------------------------------------------------------------------------------------

HR.XP = {
    casing = 3,
    alarm = { code = 5, bypass = 8, screwdriver = 10, power = 6 },
    dog = 6,
    hide = 10,
    safeDrilled = 0.5,  -- drilled safes give half
    phantom = 1.5,      -- Phantom: clean job with no alarm, no wake-up and no police
    ownerHome = 1.5,    -- clean job with someone home
    lockpick = 15, bump = 8, pickFail = 2, -- Lockpicking
    bypass = 15, loop = 12,                -- Hacking
}

---------------------------------------------------------------------------------------------------
-- What the contact says
---------------------------------------------------------------------------------------------------

HR.Lines = {
    greet = { "You look like someone who likes other people's stuff.", 'Need some mail picked up?', "What's up. Looking for work?" },
    ask = 'Got any work for me?',
    sell = "I've got some stuff to move.",
    tools = 'I need tools.',
    other = 'Something else.',
    how = 'How does this work?',
    leave = 'Never mind.',
    tierAsk = 'Depends where you want to work.',
    typeAsk = 'What kind of job?',
    locked = "You're not ready for that side of town. Come back when you've done a few.",
    lead = "Mailbox at {street}. Read what's in there, it'll tell you when nobody's home. Don't make me regret this.",
    leadInsider = "Mailbox at {street}. And here's the alarm code, straight from the cleaner. Don't lose it.",
    leadCollector = "Mailbox at {street}. My buyer wants a {item} out of a place like that. Bring me one and I pay double.",
    insiderFree = "And... here. The alarm code. Don't ask how.",
    haveLead = "You've already got mail to check, {street}. Go do it.",
    cooldown = 'Nothing right now. Come back in {time}.',
    none = "Nothing open in that area right now. Try later.",
    police = "Too hot out there right now. Wait a bit.",
    poor = "That's ${price}. Come back when you have it.",
    sellNothing = "You've got nothing I want.",
    sold = 'Pleasure. ${total} for the lot.',
    hot = "Some of this is still hot. I'll take it, but I'm paying less for those.",
    respecAsk = "Want to change how you work? I know people who'll forget your old habits. ${price}.",
    respecNone = "You haven't learned anything to forget yet.",
    respecDone = "Done. Clean slate.",
    safeAsk = "A whole safe? Ha. I'll crack it for ${price}.",
    bigLocked = "Big jobs are for people I trust with big money. You're not there.",
    bigDone = "You already did one of those. Wait for things to cool down.",
    bigOffer = "There's a job. {blurb} The buy-in's ${price}. You in?",
    bigTaken = "Somebody's already working that one.",
    bigGo = "Address is on the paper. Don't come back empty-handed.",
    explain = {
        "I hear things. Who's on vacation, who works nights. I'll point you at a mailbox.",
        "Go through their mail. Bills, notices, whatever. It'll say when the house is empty.",
        "Take binoculars. Look at the place first: alarm, dogs, cameras, a key under the mat if they're dumb.",
        "Go in then and nobody's home. Go in any other time... someone is. Asleep if you're lucky. And people come home.",
        "Quiet pays. Pick the lock, kill the alarm, don't run around. Kick the door and the whole street hears it.",
        "Jewelry and electronics have serials. Sit on them a while or I pay less. Bring me what you find.",
    },
}

---------------------------------------------------------------------------------------------------
-- Setup (admin, in game). Saved to data/houses.json and data/shells.json, no restart needed.
--   Houses:  stand at the front door facing it.
--     /hr_addhouse [tier] [shell]   add a house here (shell optional: random from the tier)
--     /hr_setmail                   set the nearest house's mailbox to where you stand
--     /hr_setwindow                 set the nearest house's back window to where you stand
--     /hr_setfuse                   set the nearest house's fuse box to where you stand (default: the door)
--     /hr_delhouse                  delete the nearest house
--     /hr_houses                    show/hide every house on the map
--   Loot spots (per shell):
--     /hr_shell [shell]             go into a shell to edit it (/hr_shell again to leave)
--     /hr_spot [type]               add a spot where you stand: drawer, wardrobe, cabinet, jewelry,
--                                   electronics, safe, big, gold, note, or bed / owner / panel / back / dog / camera
--     /hr_delspot                   delete the nearest spot
--   Testing:
--     /hr_lead [houseId] [type]     give yourself a document for a house, window starting now
--     /hr_reset [houseId|all]       clear cooldowns, break-ins and the big-score list
--     /hr_coords                    print a vector4 of where you stand (z = the ground under your feet)
--   Police:
--     /serialcheck [serial]         run a serial number
---------------------------------------------------------------------------------------------------
