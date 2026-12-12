# House robberies v2: design

**Status:** first build done (2026-12-11): everything in sections 1-9. The server side starts clean (756 houses, no script errors). The client side hasn't been played yet. See [Built](#built-2026-12-11) for where everything lives, how to test it, and what to check before going live.
**Research data:** [interiors-found.json](interiors-found.json) holds every coordinate pulled from other scripts.

---

## Built (2026-12-11)

**Files.**

| Part | Server | Client |
|---|---|---|
| Core: Dee, leads, mail, doors and windows, fuse box, inside, owner, alarm panel, noise, crime scenes, setup commands | `server/sv_houserobbery.lua` | `client/cl_houserobbery.lua` |
| Buyers, hot serials, Dee's tools / respec / small safes / big score, cold-wallet USBs | `server/sv_hr_market.lua` | `client/cl_hr_market.lua` |
| Safes: dial, note, drill, carry out, small safes at home | `server/sv_hr_safes.lua` | `client/cl_hr_safes.lua`, `html/js/safe.js`, `html/css/safe.css` |
| Dogs, cameras, casing (binoculars), the spare key | `server/sv_hr_security.lua` | `client/cl_hr_security.lua` |
| Config (tiers, perks used, prices, loot, lines) | `shared/sh_houserobbery.lua` | |
| Shell spots (v2 interiors added) | `data/shells.json`, credits in `data/CREDITS.md` | |

Outside zro-crimes:
- **zro-progression:** perk points, the three branches, Lockpicking and Hacking, the Perks tab.
- **zro-keys:** Lockpicking XP for car locks.
- **zro-lockpick:** ESC now tells the script it was cancelled. Before, the script never heard back.
- **zro-weather:** a local blackout event, so a house with its power cut goes dark for the people inside.
- **ox_inventory:** the new items, `burglar_bag` container, YouTool stock.

The core loads first and the other files hook into it (`HRS` on the server, `HRC` on the client). The manifest lists the files in order for that reason.

**Testing a house quickly** (admin):
- `/hr_lead [houseId] [mail|vacation|nightshift|insider|collector]` gives you a lead for that house.
- `/hr_houses` shows every house on the map. `/hr_reset [houseId|all]` clears cooldowns, break-ins and who did the big score.
- `/hr_shell [shell]` walks you into an interior to place spots: `/hr_spot [type]` (also `bed`, `owner`, `panel`, `back`, `dog`, `camera`), `/hr_delspot`.
- Big score: needs the Big Fish perk, then Dee > "Something else" > "Got anything bigger?".

**Before going live:**
- Police minimums are 0 for testing. In `sh_houserobbery.lua`, set `HR.Tiers[2].police = 1`, `HR.Tiers[3].police = 2` and `HR.Loud.extraPolice = 1`.

**Check in game** (taken from other scripts or worked out from coordinates, never seen):
- Pawn shop counter (`HR.Buyers.pawn.coords`), and where the art dealer and tech buyer stand (front doors of houses 731 and 12).
- Franklin's house: the front door outside, where you stand inside, the dog spot and the two cameras.
- Homeowner positions in the four high-rise apartments and 2862 Hillcrest.
- Which way the camera prop faces, and where the drill sits on a safe (both placed from the spot's heading).
- Dogs in prop shells: shells have no navmesh, so dogs and owners walk in straight lines there. Real interiors use the navmesh.

**Not built, or built differently:**
- Garage break-ins (fivem-burglary has the data). Not in scope.
- Pack Mule lets you jog with big items. Faster trunk loading isn't in.
- 4 Integrity Way 30, Del Perro 7, the Eclipse penthouses, the other stilt houses and Michael's / Floyd's / Lester's / Trevor's still need spots placed in game.
- No PolyZones. Each break-in has its own routing bucket, so "inside" means "in the bucket".

---

## Where we are (v1, built)

- **Leads.** Dee hands out mail leads by tier, gated by Burglary level (L1 / L5 / L10). The mail says when the owners are out, by the in-game clock.
- **Occupancy.** Inside the window the house is empty. Outside it someone's home: asleep at night, awake by day.
- **Entry.**
  - Lockpick the door.
  - Pry a window with a screwdriver set.
  - Crowbar the door (loud).
- **Alarms (tier 2/3).** An alarm panel gives you 25 s to disable it with the screwdriver set and skill checks.
- **Owners and pressure.**
  - Noise depends on how you move.
  - Owners have sight lines; tier-3 owners can be armed.
  - Loud mode has a timer and a cap on searches.
- **Loot.**
  - 7 spot types, with a loot table per tier.
  - Big items are carried out to a trunk.
  - Dee buys the loot, and prices swing daily.
- **World.**
  - 756 doors.
  - 6 interiors in rotation: 4 real GTA interiors, 2 furnished shells.
  - Crews through slrn_groups.
  - Each break-in gets its own routing bucket.
- **Perks** unlock automatically at Burglary L3, L7, L12 and L15.

## The pitch

Every house can be played two ways. Both should feel good, and both level you.

- **Ghost: plan it.**
  - Case the house and bring the right tools.
  - Kill the alarm, crack the safe, leave no prints.
  - Slow, with more prep, but you get the rarest loot and nobody ever knows you were there.
- **Smash: wing it.**
  - Kick the door, rummage, drill the safe.
  - Carry the TV out with a police timer running.
  - Fast, no prep, guaranteed heat, capped loot.

How it all fits together:
- You get better at the style you play, through perk branches.
- Houses fight back harder as tiers go up: alarms, then dogs, then cameras, then armed owners.
- Police get real evidence to work with.

---

## 1. Before the job

**Lead types from Dee.** More open up as your reputation with him grows.

| Lead | What you get | Catch |
|---|---|---|
| Mail (now) | When the house is empty | Nothing else |
| Vacation | Empty for a longer window | Alarm always armed |
| Night shift | Owner gone 22:00 to 06:00 | Can come home early (see 4) |
| Insider | The alarm code, from the cleaner | Costs money up front |
| Collector | "Bring me a painting from a tier-3 house" | Bonus only for that item |

**Casing (binoculars).**
- Stand within about 60 m of the house with line of sight. Use the binoculars and hold still a few seconds.
- Each look reveals one card on your document:
  - alarm or none
  - dog
  - camera over the door
  - spare key
  - which room the safe is in
  - owner's car in the driveway
- 3 XP per card. The Ghost perk *Keen Eye* reveals two cards per look.

**Spare key.** Some owners hide one.
- Casing tells you; otherwise there's a 10% blind chance.
- Search the doormat or plant pot. It's silent and leaves no evidence.

## 2. Getting in

| Method | Tool | Time | Noise | Leaves | Tiers |
|---|---|---|---|---|---|
| Spare key | none | 3 s | none | nothing | 1-3 |
| Bump key (new) | `bumpkey` | 4 s | low | lock tampering | 1-2 |
| Lockpick door (now) | lockpick | minigame | low | lock tampering | 1-3 |
| Pry window (now) | screwdriver set | 12 s | medium | tampering | 1-2 |
| Cut window (new) | `glasscutter` | 15 s | low | nothing | 3 (tier-3 windows are reinforced) |
| Kick door (new) | none | 1-3 kicks | huge | forced door | 1-2 |
| Crowbar door (now) | crowbar | 4 s | high | forced door | 1-3 |

Tampering goes through r14-evidence, which already has a lock-tampering event, so police can find it at the door.

## 3. Security

### Alarm keypad (rework)

It beeps a countdown from the moment the door opens. Ways to kill it:

1. **Type the code.** You get it from an insider lead, casing, or a code note found earlier. Instant and clean.
2. **Bypass kit** (new `alarm_bypass`, 3 uses). An easier minigame than the screwdriver set.
3. **Screwdriver set** (now). The hard minigame.
4. **Cut the power first.**
   - Use wire cutters on the fuse box outside the house.
   - The alarm is dead, and the inside is pitch black, so bring a flashlight.
   - Darkness halves how far owners and cameras can see you.

**If you fail, it's a silent alarm.**
- The keypad goes red, and police get the call 60 to 90 s later.
- You know you're on the clock, but not exactly how long you have.

### Guard dogs

They show up in some tier 2/3 houses, and casing reveals them.
- Big dogs bark and bite. Small dogs just bark, which wakes everyone.
- **Counter:** throw a laced `dog_treat` near it. It eats, then sleeps.
- The Ghost perk *Dog Whisperer* makes dogs take twice as long to notice you.

### Cameras (tier 3)

- If one spots you without a mask, police get your description with the dispatch.
- **Counters:**
  - wear a mask
  - spray-paint the lens (`spray_can`)
  - loop the cameras at the panel (Hacking)

## 4. Inside

**Careful or rummage, at every spot.**
- Careful is quiet, at normal speed.
- Rummage takes half the time, makes noise, and can break fragile loot.
- "Fast vs rich" becomes a choice per drawer, not per house.

**Wake stages for sleeping owners:**
1. They stir. This is your warning.
2. They sit up and look around. Freeze or hide, and they settle back down.
3. They're properly awake: they call police, run, or grab a gun.

**Hiding.**
- Wardrobes and beds get a Hide option.
- While you're hidden, the owner searches, gives up and goes back to bed.

**Owner comes home (empty-window leads).**
- Near the end of the window you hear a car pull up and keys at the door. That's about 10 seconds' warning.
- Hide, or get out the back.

**Back exits.** Interiors with a second way out let you leave somewhere other than the front door: stilt-house balconies, some apartments.

**Hold-up** *(open question)*.
- Aim at a woken owner and they freeze.
- Zip ties stop the call completely, but turn it into an armed home invasion.

## 5. Loot

**Safes, four ways in:**
1. **Crack the dial.**
   - Listen for the clicks.
   - The `stethoscope` widens the sweet spot.
   - Tier-3 safes need the stethoscope unless you have *Safecracker*.
2. **Find the combination.** A drawer can turn up a sticky note (`safe_note`) for that house's safe.
3. **Drill it** (`safe_drill`, loud).
   - Takes 45 to 60 s.
   - Works in loud mode too; today, safes are stealth-only.
4. **Carry it out.** Small safes become a big item. Crack it at home, with no clock.

**Hidden stashes.**
- Take a painting in a tier-3 house and there may be a wall safe behind it.
- Loose floorboards and freezer cash only show up with intel or *Keen Eye*.

**Display cases (tier 3).** Smash one with a melee weapon for fast, loud jewelry.

**Paper-trail loot that leads somewhere:**
- **Cold-wallet USB.** Cash it out at a laptop (Hacking).
- **Safe deposit key.** A hook for a future bank-box job.
- **Compromising photos.** Sell them to the right buyer.
- **The owner's car keys.** Their car is in the driveway, and you have a chop shop.

**New collectibles per tier,** so each tier feels different. The list is in section 8.

## 6. After the job

**Buyers** *(open question).*
- Dee buys everything at base price.
- An art dealer pays more for paintings and statues, nights only.
- An electronics buyer pays more for tech.
- A pawn shop pays less, and only takes goods that have cooled off.

**Hot goods** *(open question).*
- Jewelry and electronics carry a serial. They show as reported stolen for about 2 real hours.
- Selling hot goods pays less, and police who search you can see the serial.
- Wait them out, or take the hit.

**Fingerprints** *(open question).*
- Searching without gloves leaves prints.
- r14-evidence already works out gloves from your clothing.

**Crime scene** *(open question).*
- A reported job keeps the house open for 15 minutes, in the same bucket.
- Police can walk in, see the opened drawers, and collect prints and the tampered lock.

---

## 7. Progression

**Tiers.** Burglary still gates them: L1, L5, L10.

**Perk points (new).**
- You get one point per level from L2, to spend in three branches.
- Each node needs the one above it, and a capstone needs 4 nodes from its branch.
- There aren't enough points to take everything, so you build a Ghost, a Smasher or a Fixer.
- Respec costs money at Dee.
- The phone's Skills app gets a Perks tab.

| Cost | Ghost (stealth) | Smash (loud) | Fixer (business) |
|---|---|---|---|
| 1 | **Soft Steps**: footsteps 40% quieter *(today's L7 perk)* | **Breacher**: crowbar entry 40% faster, one fewer kick | **Haggler**: +10% at buyers *(today's L12)* |
| 1 | **Steady Hands**: picks and bump keys break half as often *(today's L3)* | **Quick Hands**: rummaging 30% faster and quieter | **Cool Hands**: hot goods cool twice as fast |
| 1 | **Light Fingers**: careful searches 25% faster | **Pack Mule**: jog with big items, faster trunk loading | |
| 2 | **Keen Eye**: two casing cards per look, hidden stashes glint | **Adrenaline**: loud timer +20 s | **Lucky Find**: +1 roll on safes *(today's L15)* |
| 2 | **Alarm Whisperer**: +10 s on keypads, one fewer check | **Drill Sergeant**: drilling 35% faster, no jams | **Insider**: Dee sometimes throws in the alarm code |
| 2 | **Safecracker**: wider dial sweet spot, no stethoscope needed | **Hot Exit**: police called 15 s later on loud jobs | **Connected**: unlocks the specialty buyers |
| 2 | **Dog Whisperer**: dogs take twice as long to notice you | **Grab Bag**: +1 roll on rummaged spots | |
| 3 | **Phantom**: wake meters fill half as fast; a job with no alarm, no wake-up and no evidence pays +50% XP | **Wrecking Ball**: +2 searches on loud jobs, display cases drop double | **Big Fish**: unlocks big-score contracts |

**New XP sources:**

| Action | XP |
|---|---|
| Casing card | 3 |
| Alarm killed | 5-10, by method |
| Dog handled | 6 |
| Hiding until the owner gives up | 10 |
| Safe cracked | 20 / 35 / 50 by tier (drilled: half) |
| Hidden stash found | 15 |
| Clean-job bonus | as now |

**Separate skills** *(open question).*
- **Lockpicking:** picking any lock, in houses or cars (zro-keys), levels it.
- **Hacking:** alarm bypass, camera loops and the USB cash-out level it. Banks and heists can reuse it later.

---

## 8. Items

### Tools

| Item | Use | Sold by | $ |
|---|---|---|---|
| `binoculars` | Casing | YouTool | 150 |
| `bumpkey` | Fast quiet door, tier 1-2, breaks 40% | Dee | 75 |
| `glasscutter` | Quiet window, tier 3 | Dee | 350 |
| `alarm_bypass` | Easier keypad bypass, 3 uses | Dee | 500 |
| `wirecutters` | Cut the fuse box | YouTool | 90 |
| `stethoscope` | Safe dial helper | Dee | 250 |
| `safe_drill` | Drill safes, loud, 3 safes per battery | YouTool | 800 |
| `dog_treat` | Puts a dog to sleep | Dee | 60 |
| `spray_can` | Blind a camera | YouTool | 40 |
| `zipties` | Tie up an owner *(open question)* | YouTool | 25 |
| `burglar_bag` | Duffel: 12 slots / 30 kg, robbery loot only (ox_inventory container) | Dee | 400 |

Already in: lockpick, advanced lockpick, screwdriver set, crowbar, flashlight.

### Intel

- `house_document`: now also collects your casing cards.
- `safe_note`: the combination for one house's safe.
- `alarm_code`: the keypad code for one house.

### New loot

| Tier | Item | Fence $ |
|---|---|---|
| 1 | `pills_rx` prescription pills | 60 |
| 1 | `vinyl_record` rare vinyl | 90 |
| 1 | `coin_collection` | 150 |
| 1 | `microwave` (big item, mostly a joke) | 80 |
| 2 | `designer_bag` | 350 |
| 2 | `whiskey_rare` | 280 |
| 2 | `drone_stolen` camera drone | 400 |
| 2 | `cufflinks` gold cufflinks | 220 |
| 2 | `golf_clubs` (big item) | 450 |
| 3 | `signed_guitar` (big item) | 1400 |
| 3 | `gold_record` framed gold record | 900 |
| 3 | `jeweled_egg` (safes only, rare) | 3000 |
| 3 | `bearer_bonds` | 2000 |
| 3 | `crypto_usb` cold wallet: $500 locked, $1-4k cracked (Hacking) | 500 |
| 3 | `blackmail_photos` | 600 |
| 3 | `deposit_key` safe deposit key (future bank job) | - |
| 2-3 | `small_safe` (big item, crack it later) | - |

---

## 9. Interiors

**About PolyZones.**
- I looked for PolyZones people drew for GTA interiors. Nobody publishes those for robberies.
- Scripts use target points. fivem-burglary uses a box (two corners) per interior.
- We don't need PolyZones anyway: every break-in runs in its own routing bucket, so "inside" just means "in the bucket".
- For noise range and owner patrols, I'll derive a box per interior from its spots, the same idea as fivem-burglary's boxes.

| Interior | Tier | Data found | Status |
|---|---|---|---|
| Low-end apartment | 1 | bl + fivem-burglary (owner on the bed) | in |
| Mid-range apartment | 2 | bl + Mek91 room labels + fivem-burglary (owner on the bed) | in |
| 3655 Wild Oats (stilt) | 3 | bl, cross-checked with 6x / kz / mint | in |
| 2868 Hillcrest (stilt) | 3 | bl | in |
| **Motel room** | 1 | fivem-burglary (MIT): entry, 3 props, owner bed | built |
| **2-car garage** | 1, side job | fivem-burglary (MIT): 2 props | not built |
| **2862 Hillcrest (stilt)** | 3 | kz (MIT): entry and 7 loot points | built |
| **High-rise apartments x4**: Tinsel Towers 42, Del Perro 4, Richard Majestic 2, 4 Integrity Way 28 | 2-3 | Qbox: door / wardrobe / stash / bed for all four. kz: 6 loot points in Integrity 28. Same layout (fit within 0.5 m), so spots copy across all four. | built (Tinsel and Del Perro tier 2, Integrity and Majestic tier 3) |
| 4 Integrity Way 30, Del Perro 7 | 3 | Qbox + esx_property: 4-5 points each | spots still to place |
| Eclipse Towers penthouses (4 styles) | big score | esx_property: wardrobe and storage | spots still to place |
| Franklin's Vinewood house | big score | nts (GPL-3.0): front door, alarm panel, code note, 4 gold spots | built (dog and camera spots worked out from the door) |
| Other 5 stilt houses | 3 | nothing published | place in game, or clone from a same-layout house |
| Michael's, Floyd's, Lester's, Trevor's | big score / 1 | zro-ipls loads them; no loot data published | place in game |

**Exterior culling.** The high-rise apartments sit in the real towers, so the building's outside has to be culled while you're in. That uses Qbox's list of models and `EnableExteriorCullModelThisFrame`.

---

## 10. Suggested build order

1. **Core depth.**
   - careful / rummage
   - safes: crack, note, drill, carry out
   - alarm rework and the fuse box
   - dogs
   - hiding, and the owner coming home
   - new tools and loot
   - evidence hooks
   - new interiors
2. **Meta.**
   - perk tree and the phone's Perks tab
   - Lockpicking and Hacking skills
   - casing
   - lead types and Dee reputation
   - buyers
   - hot goods
3. **Big scores.**
   - landmark houses as rare crew contracts
   - crime scenes for police

## Decisions (answered 2026-12-11)

| Question | Decision |
|---|---|
| Perks | Perk points, 3 branches (Ghost / Smash / Fixer). 1 point per level from L2. Respec costs money. Perks tab in the phone Skills app. |
| Skills | New **Lockpicking** and **Hacking** skills. Burglary still gates tiers. |
| Woken owner | Gunpoint (they freeze while you aim) + zip ties (no call, but it becomes an armed home invasion). |
| Gun loot | Rare pistol + ammo in tier-3 safes. |
| Before the job | All four: casing (binoculars), lead types from Dee, spare keys, bump keys + glass cutter. |
| Stealth | All four: alarm rework + fuse box, guard dogs, hiding + owner comes home, security cameras. |
| Loud | All four: drill safes, carry the safe out, kick doors, smash display cases. |
| Police | All four: fingerprints, lock tampering, hot serials, crime scene. |
| Interiors | All four: high-rise apartments x4, 2862 Hillcrest, motel room, Franklin's house. |
| Buyers | Dee + specialty buyers (art dealer at night, electronics buyer, pawn shop for cooled-off goods). |
| Crew XP | Everyone earns their own XP; the whole crew gets the clean-job bonus. |
| Item images | Copy the matching PNGs from the FightHub server, draw placeholders for the rest. |
| Franklin's house | Needs the Fixer capstone (Big Fish) and a buy-in from Dee. **Once per player per server restart**, and taking part in a crew counts as your once. |

Everything in sections 1-9 is in scope for the first build.

## Appendix: sources

| Script | License | Used for |
|---|---|---|
| [fivem-burglary](https://github.com/TheIndra55/fivem-burglary) | MIT | Motel, garage, owner bed positions, interior boxes |
| [kz-houserobbery](https://github.com/kaczza/kz-houserobbery) | MIT | 2862 Hillcrest, Integrity 28 loot |
| [Mek91-HouseRobbery](https://github.com/Mek91/Mek91-HouseRobbery) | Apache-2.0 | Room labels, underground high-end apartment |
| [qbx_properties](https://github.com/Qbox-project/qbx_properties) | GPL-3.0 | High-rise apartment points, exterior cull lists |
| [esx_property](https://github.com/esx-framework/ESX-Legacy-Addons) | GPL-3.0 | Eclipse penthouse points |
| [nts_houserobbery](https://github.com/Nitesam/nts_houserobbery) | GPL-3.0 | Franklin's house alarm-code idea and points |
| [6x_houserobbery](https://github.com/6xDev/6x_houserobbery) | GPL-3.0 | Wild Oats cross-check |

Credited in [../data/CREDITS.md](../data/CREDITS.md): bl_houserobbery (MIT), qb-houserobbery and qbx_houserobbery (GPL-3.0), md-houserobberies, and for v2 fivem-burglary and kz-houserobbery (MIT), qbx_properties and nts_houserobbery (GPL-3.0).
