--[[
    ZIRØ chop shop

    How it plays:
    1. Talk to the contact at the yard (zro-peds + zro-dialog). The group leader, or a solo
       player, picks a list. Everyone in the leader's lb-phone group works the same list.
    2. A burner number texts everyone the list of cars, the yard location and the rules.
       Text the burner LIST, TIP, TIME or OUT and it answers.
    3. Find those exact models anywhere in the city. A TIP spawns one at a lead spot with a
       search area on the map, sometimes with guards.
    4. Park it in the bay, get out and target the car: "Check it in".
    5. Target the doors, hood, trunk, wheels, engine and dash to pull them off. Each part ends up
       in your hands. Carry it to the bench and break it down for materials. G sets it down,
       anyone in the crew can pick it back up.
    6. When the car is bare, crush the shell. Crush every car on the list for a bonus.

    Setup:
    - While Setup is true the bay and bench zones are drawn and two helper commands exist:
        /chopcoords  prints your position as a vector4 and copies it to your clipboard
        /chopcarry   (while carrying a part) lets you tune how the part sits in your hands
    - Stand where you want the bay / bench, run /chopcoords, paste it into Yard below, restart.
      The height doesn't have to be exact: the bench prop and the bay marker go on the ground.
    - The bench is an ox_target box zone. The prop is only a visual example: set prop = false
      to use something that is already part of the map (then the coords are used as they are).
    - Admins: /chopreset [id] clears a player's cooldown and ends their list.
]]

Config = Config or {}
Config.Chop = {}
local Chop = Config.Chop

Chop.Setup = true -- draw the zones and enable /chopcoords and /chopcarry. Turn off once everything is placed.

-- The contact you talk to (spawned with zro-peds)
Chop.Contact = {
    id = 'mysterious_man',
    name = 'Mysterious Man',
    model = 'S_M_Y_XMech_02',
    coords = vector4(-512.19, -1698.82, 18.36, 160.61),
    spawnDistance = 50.0,
    target = { label = 'Talk with the Mysterious Man', icon = 'fas fa-person' },
    anim = { animDict = 'misscarstealfinalecar_5_ig_1', anim = 'waitloop_lamar', flag = 3 },
}

-- The yard. PLACEHOLDER spots next to the contact: check them in game with /chopcoords.
Chop.Yard = {
    blip = { sprite = 446, color = 1, scale = 0.8, label = 'Scrap Yard' },
    -- where a listed car has to be parked to check it in (ground level)
    bay = { coords = vector3(-515.51, -1708.25, 17.40), radius = 4.0 },
    -- where parts get broken down. coords = the spot and heading, size = the target box (from the ground up)
    bench = { coords = vector4(-518.20, -1699.70, 17.40, 250.61), size = vector3(2.4, 1.4, 1.8), prop = 'prop_tool_bench02' },
}

Chop.Phone = {
    required = true,                                  -- the person taking the list needs a phone on them
    prefixes = { '205', '907', '480', '520', '602' }, -- same as Config.PhoneNumber.Prefixes in lb-phone
    digits = 7,                                       -- same as Config.PhoneNumber.Length in lb-phone
    replyDelay = { 2500, 6000 },                      -- how long the burner "types" before it answers (ms)
}

Chop.Crew = {
    max = 4,       -- biggest group that can take a list
    cooldown = 30, -- minutes before someone can take another list
}

Chop.WarnAt = 10 -- minutes left when the burner warns the crew
Chop.WrapUp = 20 -- minutes after time runs out to finish stripping what is already in the bay

-- Car condition at check-in scales every material from that car (0.5 = a wreck gives half)
Chop.Quality = { min = 0.5, roughBelow = 0.75 }

-- Lists. rep = cars crushed before the contact offers the tier.
Chop.TierOrder = { 'D', 'C', 'B' }
Chop.Tiers = {
    D = {
        label = 'Street junk',
        blurb = "Beaters nobody's gonna miss.",
        rep = 0,
        cars = { min = 3, max = 4, perExtraMember = 1, maxExtra = 2 },
        time = 40,
        multiplier = 1.0,
        guards = { chance = 35, count = { 1, 2 }, weapons = { 'WEAPON_BAT', 'WEAPON_CROWBAR', 'WEAPON_KNIFE' } },
        models = {
            emperor = 'Albany Emperor', panto = 'Benefactor Panto', futo = 'Karin Futo',
            asea = 'Declasse Asea', ingot = 'Vulcar Ingot', premier = 'Declasse Premier',
            stanier = 'Vapid Stanier', regina = 'Dundreary Regina', primo = 'Albany Primo',
            washington = 'Albany Washington', blista = 'Dinka Blista', issi2 = 'Weeny Issi',
            dilettante = 'Karin Dilettante', glendale = 'Benefactor Glendale', intruder = 'Karin Intruder',
            manana = 'Albany Manana', surge = 'Cheval Surge', fugitive = 'Cheval Fugitive',
        },
    },
    C = {
        label = 'Daily drivers',
        blurb = 'Clean, common, worth a little more.',
        rep = 6,
        cars = { min = 3, max = 4, perExtraMember = 1, maxExtra = 2 },
        time = 50,
        multiplier = 1.3,
        guards = { chance = 60, count = { 2, 3 }, weapons = { 'WEAPON_PISTOL', 'WEAPON_SNSPISTOL', 'WEAPON_BAT' } },
        models = {
            sultan = 'Karin Sultan', buffalo = 'Bravado Buffalo', schafter2 = 'Benefactor Schafter',
            tailgater = 'Obey Tailgater', felon = 'Lampadati Felon', jackal = 'Ocelot Jackal',
            f620 = 'Ocelot F620', exemplar = 'Dewbauchee Exemplar', zion = 'Ubermacht Zion',
            fusilade = 'Schyster Fusilade', penumbra = 'Maibatsu Penumbra', dominator = 'Vapid Dominator',
            gauntlet = 'Bravado Gauntlet', baller = 'Gallivanter Baller', cavalcade = 'Albany Cavalcade',
            granger = 'Declasse Granger', rocoto = 'Obey Rocoto', serrano = 'Benefactor Serrano',
        },
    },
    B = {
        label = 'Sports cars',
        blurb = 'The good stuff. People notice these.',
        rep = 15,
        cars = { min = 2, max = 3, perExtraMember = 1, maxExtra = 2 },
        time = 60,
        multiplier = 1.6,
        guards = { chance = 100, count = { 2, 3 }, weapons = { 'WEAPON_PISTOL', 'WEAPON_MICROSMG', 'WEAPON_PISTOL50' } },
        models = {
            banshee = 'Bravado Banshee', comet2 = 'Pfister Comet', coquette = 'Invetero Coquette',
            elegy2 = 'Annis Elegy RH8', feltzer2 = 'Benefactor Feltzer', ninef = 'Obey 9F',
            carbonizzare = 'Grotti Carbonizzare', massacro = 'Dewbauchee Massacro', rapidgt = 'Dewbauchee Rapid GT',
            surano = 'Benefactor Surano', jester = 'Dinka Jester', schwarzer = 'Benefactor Schwartzer',
        },
    },
}

-- Leads ("TIP"): the contact spawns one of the listed cars at a free spot and marks a search area
Chop.Tips = {
    perList = 2,          -- leads per list
    wait = 3,             -- minutes between leads
    radius = 80.0,        -- search area size on the map
    guards = true,        -- false turns guards off everywhere (chance per tier above)
    guardRange = 120.0,   -- guards spawn when someone from the crew gets this close
    guardModels = {
        'S_M_Y_Robber_01', 'A_M_Y_BreakDance_01', 'A_M_Y_CarClub_01', 'A_M_Y_Salton_01', 'cs_ashley', 'CS_Brad',
        'CS_Josef', 'G_M_M_Fooliganz_01', 'G_M_M_Goons_01', 'G_M_M_GenThug_01', 'G_M_Y_MexGang_01', 'G_M_Y_StrPunk_01',
        'G_M_Y_StrPunk_02', 'IG_Chef_03', 'IG_ClayPain', 'IG_DJTalAurelia', 'IG_Entourage_B', 'IG_Fooliganz_01',
    },
    -- add as many as you like: car = where the car spawns, guards = where guards stand
    spots = {
        {
            car = vector4(-730.70, -1063.85, 11.81, 212.40),
            guards = { vector3(-752.05, -1057.71, 11.95), vector3(-717.21, -1055.87, 14.64), vector3(-731.46, -1035.71, 12.72) },
        },
        {
            car = vector4(-849.44, -1274.81, 4.48, 120.21),
            guards = { vector3(-876.71, -1237.54, 5.66), vector3(-812.99, -1257.95, 5.59), vector3(-849.05, -1308.51, 5.0) },
        },
    },
}

-- Breaking parts down at the bench: one skill check per step, every miss costs yield
Chop.Bench = {
    steps = 3,
    difficulty = { 'easy', 'easy', 'medium' },
    keys = { 'w', 'a', 's', 'd' },
    missPenalty = 0.2,
    minYield = 0.4,
    height = 0.95, -- where parts sit on the bench (above the ground under it)
}

-- Parts. carry.auto works the hold out from the prop's size: 'panel' = stood upright in front of you,
-- bottom edge in your hands; 'block' = at your waist. Or give bone/pos/rot yourself (bone 0 = root:
-- x right, y forward, z up). /chopcarry tunes it live and copies the exact line.
-- place = how the part lies on the bench. materials: chance in percent, no chance = always.
Chop.Parts = {
    door = {
        label = 'door',
        prop = 'prop_car_door_01',
        remove = { label = 'Unbolting the door', time = 7000, anim = { dict = 'mini@repair', clip = 'fixing_a_ped' } },
        carry = { auto = 'panel' },
        place = vector3(0.0, 90.0, 0.0),
        bench = { label = 'Cutting the door down', time = 9000, scenario = 'WORLD_HUMAN_WELDING' },
        materials = {
            { item = 'steel', min = 2, max = 4 },
            { item = 'glass', min = 1, max = 2 },
            { item = 'plastic', min = 1, max = 2 },
            { item = 'screws', min = 1, max = 3, chance = 50 },
        },
    },
    hood = {
        label = 'hood',
        prop = 'prop_car_bonnet_01',
        remove = { label = 'Unbolting the hood', time = 6000, anim = { dict = 'mini@repair', clip = 'fixing_a_player' } },
        carry = { auto = 'panel' },
        place = vector3(0.0, 0.0, 0.0),
        bench = { label = 'Cutting the hood down', time = 9000, scenario = 'WORLD_HUMAN_WELDING' },
        materials = {
            { item = 'steel', min = 3, max = 5 },
            { item = 'aluminum', min = 1, max = 2 },
        },
    },
    trunk = {
        label = 'trunk lid',
        prop = 'prop_car_bonnet_02',
        remove = { label = 'Unbolting the trunk lid', time = 6000, anim = { dict = 'mini@repair', clip = 'fixing_a_player' } },
        carry = { auto = 'panel' },
        place = vector3(0.0, 0.0, 0.0),
        bench = { label = 'Cutting the trunk lid down', time = 8000, scenario = 'WORLD_HUMAN_WELDING' },
        materials = {
            { item = 'steel', min = 2, max = 4 },
            { item = 'plastic', min = 1, max = 2 },
        },
    },
    wheel = {
        label = 'wheel',
        prop = 'prop_wheel_tyre',
        skill = { 'easy', 'easy', 'medium' }, -- lug nuts
        remove = { label = 'Pulling the wheel', time = 5000, anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer' } },
        carry = { bone = 60309, pos = vector3(-0.05, 0.16, 0.32), rot = vector3(-130.0, -55.0, 150.0) },
        place = vector3(0.0, 90.0, 0.0),
        bench = { label = 'Splitting the tire off the rim', time = 8000, anim = { dict = 'mini@repair', clip = 'fixing_a_ped' } },
        materials = {
            { item = 'rubber', min = 2, max = 4 },
            { item = 'aluminum', min = 1, max = 2 },
            { item = 'steel', min = 1, max = 1, chance = 40 },
        },
    },
    engine = {
        label = 'engine',
        prop = 'prop_car_engine_01',
        heavy = true, -- slows you down while you carry it
        skill = { 'easy', 'medium' },
        remove = { label = 'Pulling the engine', time = 12000, anim = { dict = 'mini@repair', clip = 'fixing_a_player' } },
        carry = { auto = 'block' },
        place = vector3(0.0, 0.0, 0.0),
        bench = { label = 'Tearing the engine apart', time = 12000, anim = { dict = 'mini@repair', clip = 'fixing_a_player' } },
        materials = {
            { item = 'aluminum', min = 3, max = 5 },
            { item = 'steel', min = 2, max = 4 },
            { item = 'copper', min = 1, max = 3 },
            { item = 'scrapmetal', min = 2, max = 3 },
        },
    },
    electronics = {
        label = 'electronics',
        prop = 'hei_prop_heist_box',
        remove = { label = 'Ripping out the stereo and wiring', time = 8000, anim = { dict = 'mini@repair', clip = 'fixing_a_ped' } },
        carry = { bone = 60309, pos = vector3(0.025, 0.08, 0.255), rot = vector3(-145.0, 290.0, 0.0) },
        place = vector3(0.0, 0.0, 0.0),
        bench = { label = 'Stripping the wiring', time = 8000, anim = { dict = 'mini@repair', clip = 'fixing_a_ped' } },
        materials = {
            { item = 'electronics', min = 1, max = 3 },
            { item = 'copper', min = 1, max = 2 },
            { item = 'plastic', min = 1, max = 2 },
        },
    },
}

-- Crushing the bare shell, in the bay
Chop.Crush = {
    label = 'Feeding the shell to the crusher',
    time = 12000,
    scenario = 'WORLD_HUMAN_WELDING',
    materials = {
        { item = 'scrapmetal', min = 6, max = 10 },
        { item = 'steel', min = 3, max = 5 },
        { item = 'glass', min = 1, max = 2, chance = 60 },
    },
}

-- Every crew member gets this when the whole list is crushed
Chop.Bonus = {
    rep = 2,
    materials = {
        { item = 'scrapmetal', min = 5, max = 8 },
        { item = 'copper', min = 2, max = 3 },
        { item = 'electronics', min = 1, max = 2 },
    },
}

-- Car parts the script knows how to take off. You shouldn't need to touch this.
Chop.Slots = {
    door_dside_f = { part = 'door', door = 0, bone = 'door_dside_f', seat = 'seat_dside_f' },
    door_pside_f = { part = 'door', door = 1, bone = 'door_pside_f', seat = 'seat_pside_f' },
    door_dside_r = { part = 'door', door = 2, bone = 'door_dside_r', seat = 'seat_dside_r' },
    door_pside_r = { part = 'door', door = 3, bone = 'door_pside_r', seat = 'seat_pside_r' },
    bonnet = { part = 'hood', door = 4, bone = 'bonnet' },
    boot = { part = 'trunk', door = 5, bone = 'boot' },
    wheel_lf = { part = 'wheel', bone = 'wheel_lf', left = true, front = true, tyre = 0 },
    wheel_rf = { part = 'wheel', bone = 'wheel_rf', left = false, front = true, tyre = 1 },
    wheel_lr = { part = 'wheel', bone = 'wheel_lr', left = true, front = false, tyre = 4 },
    wheel_rr = { part = 'wheel', bone = 'wheel_rr', left = false, front = false, tyre = 5 },
    engine = { part = 'engine', bone = 'engine' },
    dash = { part = 'electronics', bone = 'seat_dside_f' },
}
Chop.SlotOrder = {
    'door_dside_f', 'door_pside_f', 'door_dside_r', 'door_pside_r', 'bonnet', 'boot',
    'wheel_lf', 'wheel_rf', 'wheel_lr', 'wheel_rr', 'engine', 'dash',
}

-- What the contact says (zro-dialog shows plain text, one paragraph)
Chop.Lines = {
    greet = {
        "I got some cars I need you to bring to me. You interested or just wasting my time?",
        "There's some vehicles I need. You in or out?",
        "I have a list of cars that need to disappear. Care to help?",
        "I have a job for you, if you can handle it. Interested?",
        "I've got a car list that needs filling. Up for it or not?",
        "I need some vehicles, and I think you're the right person for the job. What do you say?",
    },
    yes = "Yeah, just tell me what car you want and I'll get it done.",
    how = 'How does this work?',
    no = "No, I'm not interested.",
    bye = { 'Then quit wasting my time.', 'Your loss. Beat it.' },
    explain = {
        "Simple. I text you a list from a burner. You find those exact cars. Parked, on the street, I don't care how you get them.",
        'Bring each one to the bay out front. Park it, kill the engine, get out and check it in.',
        'Then you strip it. Doors, wheels, hood, trunk, engine, the stereo. Carry every piece to the bench and break it down. Whatever you pull off is yours.',
        "When the frame's bare it goes in the crusher. Bring your crew if you want: make a group on your phone and the leader talks to me. Everybody eats.",
    },
    tierAsk = { 'Depends what you can handle. What are we moving?', 'What kind of metal you after?' },
    back = 'Never mind.',
    locked = { "You? Nah. Bring me some junk first, then we'll talk.", "You're not ready for that. Start small." },
    accepted = {
        "Burner's gonna hit your phone. Don't make me regret this.",
        "Check your phone in a minute. And don't bring me anything with a tracker in it.",
    },
    refuse = {
        no_phone = "No phone? How am I supposed to reach you, smoke signals? Come back with one on you.",
        cooldown = "I got nothing for you right now. Lay low, come back in about {time}.",
        not_leader = "You're not the one calling the shots in your crew. Send me whoever is.",
        group_busy = "Your crew's already busy with something. Finish that first.",
        member_busy = "Somebody in your crew's already running a list for me.",
        member_cooldown = "Somebody in your crew's too hot right now. Give it time.",
        too_many = "That's too many people. Four, max. I don't do parades.",
        busy = 'You already have a list. Get to work.',
        locked = "You're not ready for that. Start small.",
        too_far = 'Come closer, I am not shouting.',
        no_burner = "I'm out of burners. Come back later.",
        default = 'Not now.',
    },
    active = { "Cars don't find themselves. What?", 'You again. Something wrong with the list?', 'Talk fast.' },
    remindAsk = 'Remind me what you need.',
    tipAsk = 'Got any leads?',
    timeAsk = 'How long have I got?',
    quitAsk = 'I want out.',
    leave = 'Nothing. Just checking in.',
    ok = 'Got it.',
    remind = "Still need {cars}. It's on your phone.",
    remindNone = "That's every car. Finish what's in the bay.",
    time = "You've got about {time}.",
    timeWrap = "Clock's done. Finish what's in the bay and we're square.",
    tipGiven = { 'Heard about a {car} sitting out somewhere. Check your phone.', "A {car}. Somebody's careless. Check your phone." },
    tipRefuse = {
        no_tips = 'I already gave you what I had. Go look.',
        tip_wait = "Give me a minute, I'm still asking around.",
        no_car = 'Nothing left to find. Get to stripping.',
        no_spot = "Nothing on my radar right now. Try the streets.",
        expired = 'Too late for that.',
        default = 'Nothing right now.',
    },
    quitConfirm = "You sure? Walk away now and you don't come back for a while.",
    quitYes = "Yeah, I'm out.",
    quitNo = 'No. Forget I said that.',
    quitDone = 'Figures. Lose my number.',
}

-- What the burner texts. {car}, {left} and {time} get filled in.
Chop.Texts = {
    intro = { "it's me. from the yard.", 'new phone. same guy.', 'you know who this is.' },
    listHead = { "here's what i need:", 'this is the list:', 'need these:' },
    listFoot = 'you got {time}. any color, any condition.',
    yard = 'bring em here. park in the bay, check em in, strip em to the frame. what you pull off is yours.',
    commands = 'text me LIST, TIP, TIME or OUT. nothing else.',
    joined = { "your crew's on one of my lists. you're in now.", "heard you're with them. here's the list." },
    left = { "you're off the list.", "you're out. lose this number." },
    checkedIn = { 'got the {car}. strip it. {left} to go.', "{car}'s in. {left} left on the list.", "that's the {car}. {left} more." },
    allIn = { "that's the whole list. finish stripping and we're square.", "every car's in. get to work." },
    rough = { "that thing's rough. you'll get less out of it.", 'did you drive it through a wall? less metal for you.' },
    crushed = { "{car}'s gone. clean.", "{car}'s a cube now.", 'crushed the {car}. nice.' },
    warn = { "{time} left. clock's ticking.", '{time}. move.' },
    expired = { "time's up. finish what's in the bay, forget the rest.", "clock's done. strip what you brought, that's it." },
    complete = { "that's all of it. pleasure doing business.", "whole list. didn't think you had it in you." },
    bonus = { 'left something extra for you. lose this number.', 'a little extra for the trouble. now lose this number.' },
    partial = { "not the whole list, but it'll do. lose this number.", "half a job. don't make it a habit. lose this number." },
    failed = { 'you brought me nothing. lose this number.', "waste of a burner. don't call me." },
    closed = { "yard's closing. whatever's left goes in the crusher without you.", "took too long. i'll crush the rest myself." },
    quit = { "your loss. don't call me again.", 'figures. lose this number.' },
    disband = { 'your crew fell apart? deal is off.', 'no crew, no deal.' },
    vanished = { 'the {car} walked off my lot. somebody is gonna answer for that.' },
    tip = { "heard there's a {car} sitting around here. not the exact spot, look around.", 'somebody left a {car} out. somewhere around here.' },
    tipGuards = { "careful. it's not just sitting there alone.", "it's got company. bring something." },
    tipRefuse = {
        no_tips = 'i already gave you what i had.',
        tip_wait = 'give me a few, still asking around.',
        no_car = 'nothing left to find.',
        no_spot = 'nothing on my radar right now. try the streets.',
        expired = 'too late for that.',
        default = 'nothing right now.',
    },
    time = '{time} left.',
    timeWrap = "clock's done. finish what's in the bay.",
    notLeader = "not your call. have whoever's running it text me.",
    unknown = { "LIST, TIP, TIME or OUT. that's all i read.", 'what? LIST, TIP, TIME or OUT.' },
    stranger = { 'wrong number.', 'who is this?' },
}

-- Short notifications
Chop.Notify = {
    no_list = "You're not working a list.",
    closed = "The clock ran out. Nothing new gets checked in.",
    not_in_bay = 'Park it inside the bay first.',
    owned = "This one's got papers. The yard won't touch it.",
    not_listed = "That car isn't on the list.",
    occupied = 'Get everyone out of the car first.',
    already = "That car's already checked in.",
    too_far = "You're too far away.",
    hands_full = 'Your hands are full.',
    gone = "That part's already gone.",
    taken = "Someone's already on that.",
    busy = 'Someone is still working on that car.',
    crushing = "That car's going in the crusher.",
    not_yours = "That isn't yours.",
    not_ours = "That's not from your list.",
    too_fast = 'Slow down.',
    invalid = "That won't work.",
    checked_in = '{car} checked in. Strip it.',
    stripped = 'Took the {part} off. Carry it to the bench.',
    slipped = 'Your wrench slipped. Try again.',
    picked_up = 'Picked up the {part}.',
    set_down = 'Set the {part} down.',
    lost = 'You lost your grip on the {part}.',
    nothing = 'Nothing worth keeping came off that one.',
    no_bench_part = 'Bring a part over to break it down.',
}
