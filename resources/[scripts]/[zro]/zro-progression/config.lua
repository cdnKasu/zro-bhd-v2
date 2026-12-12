--[[
    ZIRØ progression
    Every skill has its own XP and level. Other resources add XP with
        exports['zro-progression']:AddXP(source, 'burglary', 50, 'House robbery')
    and gate content with
        exports['zro-progression']:HasLevel(source, 'burglary', 5)
        exports['zro-progression']:HasPerk(source, 'burglary', 'soft_steps')

    A skill can live here or be registered at runtime by the resource that owns it:
        exports['zro-progression']:RegisterSkill('fishing', { label = 'Fishing', category = 'civilian', ... })
]]

Config = Config or {}

Config.Debug = false

-- XP needed to go from level n to n + 1 = base * growth ^ (n - 1), rounded.
-- With these numbers: level 5 = 663 XP total, level 10 = ~3,970, level 15 = ~19,000.
Config.Curve = { base = 100, growth = 1.35 }

-- Show "+25 Burglary XP" every time XP is given (level-ups always show).
Config.XPToasts = true

-- Admin commands (ACE group). /givexp [id] [skill] [amount], /setlevel [id] [skill] [level], /resetskill [id] [skill],
-- /resetperks [id] [skill]
Config.AdminGroup = 'admin'

-- Categories in the phone app, in this order.
Config.Categories = {
    { key = 'crime', label = 'Criminal' },
    { key = 'civilian', label = 'Civilian' },
}

-- unlocks: [level] = what that level opens up (shown in the phone app; the owning resource enforces it)
Config.Skills = {
    burglary = {
        label = 'Burglary',
        category = 'crime',
        icon = 'house',
        maxLevel = 20,
        description = 'Breaking into homes. Every level from 2 gives a perk point to spend in the Ghost, Smash or Fixer branch.',
        unlocks = {
            [1] = 'Southside houses (Tier 1)',
            [5] = 'Mid-tier houses: Mirror Park, Vespucci Canals, Chumash (Tier 2)',
            [10] = 'High-end houses: Rockford Hills, Vinewood Hills (Tier 3)',
        },
    },
    lockpicking = {
        label = 'Lockpicking',
        category = 'crime',
        icon = 'lock',
        maxLevel = 20,
        description = 'Front doors, car doors, display cases and safe dials. Every level makes picks a little less likely to snap.',
        unlocks = {
            [1] = 'Pick doors, cars and display cases',
            [5] = 'Lockpicks break about 10% less often',
            [10] = 'Safe dials are easier to read',
            [15] = 'Lockpicks break about a third less often',
            [20] = 'Lockpicks break half as often',
        },
    },
    hacking = {
        label = 'Hacking',
        category = 'crime',
        icon = 'chip',
        maxLevel = 20,
        description = 'Alarm panels, security cameras and cold-wallet USBs.',
        unlocks = {
            [1] = 'Bypass alarm panels with a bypass kit',
            [3] = 'Loop security cameras from the alarm panel',
            [5] = 'Crack cold-wallet USBs with a laptop · easier bypass',
            [10] = 'Alarm bypass is easy',
            [15] = 'Bigger cold-wallet payouts',
        },
    },
}

-- Perk trees. A skill with a tree gives one point per level from `pointsFrom`. A node costs `cost` points and
-- needs every node in `requires`; a `capstone = n` node needs n other nodes from its own branch. The resource that
-- owns the skill decides what each perk does (zro-crimes for burglary). Respec: exports ResetPerks (Dee charges for it).
Config.Perks = {
    burglary = {
        pointsFrom = 2,
        branches = {
            {
                key = 'ghost', label = 'Ghost', blurb = 'In and out, nobody ever knows.',
                nodes = {
                    { key = 'soft_steps', label = 'Soft Steps', cost = 1, text = 'Footsteps make 40% less noise.' },
                    { key = 'steady_hands', label = 'Steady Hands', cost = 1, text = 'Lockpicks and bump keys break half as often.' },
                    { key = 'light_fingers', label = 'Light Fingers', cost = 1, text = 'Careful searches are 25% faster.' },
                    { key = 'keen_eye', label = 'Keen Eye', cost = 2, requires = { 'light_fingers' }, text = 'Casing reveals two things per look, and hidden stashes catch your eye.' },
                    { key = 'alarm_whisperer', label = 'Alarm Whisperer', cost = 2, requires = { 'steady_hands' }, text = '+10 seconds on alarm keypads, and one fewer check to bypass them.' },
                    { key = 'safecracker', label = 'Safecracker', cost = 2, requires = { 'steady_hands' }, text = 'Wider sweet spot on safe dials, and no stethoscope needed on tier-3 safes.' },
                    { key = 'dog_whisperer', label = 'Dog Whisperer', cost = 2, requires = { 'soft_steps' }, text = 'Dogs take twice as long to notice you.' },
                    { key = 'phantom', label = 'Phantom', cost = 3, capstone = 4, text = 'Sleepers wake half as fast. A job with no alarm, no wake-up and no police pays +50% XP.' },
                },
            },
            {
                key = 'smash', label = 'Smash', blurb = 'Kick it in, grab it, gone.',
                nodes = {
                    { key = 'breacher', label = 'Breacher', cost = 1, text = 'Crowbar entry 40% faster, and doors need one kick fewer.' },
                    { key = 'quick_hands', label = 'Quick Hands', cost = 1, text = 'Rummaging is 30% faster and 30% quieter.' },
                    { key = 'pack_mule', label = 'Pack Mule', cost = 1, text = 'Jog while carrying big items.' },
                    { key = 'adrenaline', label = 'Adrenaline', cost = 2, requires = { 'quick_hands' }, text = 'Searches on loud jobs are 25% faster.' },
                    { key = 'drill_sergeant', label = 'Drill Sergeant', cost = 2, requires = { 'breacher' }, text = 'Drilling safes is 35% faster and the drill never jams.' },
                    { key = 'hot_exit', label = 'Hot Exit', cost = 2, requires = { 'pack_mule' }, text = 'On loud jobs the police get the call 15 seconds later.' },
                    { key = 'grab_bag', label = 'Grab Bag', cost = 2, requires = { 'quick_hands' }, text = 'One extra loot roll on every spot you rummage.' },
                    { key = 'wrecking_ball', label = 'Wrecking Ball', cost = 3, capstone = 4, text = 'One extra loot roll on every search on a loud job, and smashed display cases drop double.' },
                },
            },
            {
                key = 'fixer', label = 'Fixer', blurb = 'Contacts, prices, the big jobs.',
                nodes = {
                    { key = 'haggler', label = 'Haggler', cost = 1, text = '+10% from every buyer.' },
                    { key = 'cool_hands', label = 'Cool Hands', cost = 1, text = 'Stolen goods cool off twice as fast.' },
                    { key = 'lucky_find', label = 'Lucky Find', cost = 2, requires = { 'haggler' }, text = 'One extra roll on every safe.' },
                    { key = 'insider', label = 'Insider', cost = 2, requires = { 'haggler' }, text = 'Dee sometimes throws in the alarm code with a lead.' },
                    { key = 'connected', label = 'Connected', cost = 2, requires = { 'cool_hands' }, text = 'Unlocks the art dealer and the electronics buyer.' },
                    { key = 'big_fish', label = 'Big Fish', cost = 3, capstone = 4, text = 'Dee offers you the big score: Franklin\'s place in Vinewood Hills.' },
                },
            },
        },
    },
}
