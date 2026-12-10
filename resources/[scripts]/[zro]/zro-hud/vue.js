/* ZIRØ HUD (zro-hud). Handles the same NUI messages as the original EyesStore HUD (client.lua only adds CONFIG),
   and draws them in the ZIRØ style. Runs on the bundled Vue 2 (assets/data.js): no CDN scripts. */
(function () {
    'use strict';

    // ---------- speedometer geometry: 260 x 260 units, centre 130/130, 0 deg = up, clockwise ----------
    const C = 130;
    const rad = (a) => (a * Math.PI) / 180;
    const pt = (r, a) => [C + r * Math.sin(rad(a)), C - r * Math.cos(rad(a))];
    const P = (p) => `${p[0].toFixed(2)} ${p[1].toFixed(2)}`;
    const sector = (r1, r2, a0, a1) =>
        `M${P(pt(r2, a0))}A${r2} ${r2} 0 0 1 ${P(pt(r2, a1))}L${P(pt(r1, a1))}A${r1} ${r1} 0 0 0 ${P(pt(r1, a0))}Z`;
    const arc = (r, a0, a1) => `M${P(pt(r, a0))}A${r} ${r} 0 ${a1 - a0 > 180 ? 1 : 0} 1 ${P(pt(r, a1))}`;
    const place = (r, a) => `translate(${P(pt(r, a))})`;

    const START = -125, SWEEP = 250;            // dial runs from bottom-left, over the top, to bottom-right
    const SEGS = 25, SEG_GAP = 1.1, REDLINE = 21;
    const RPM_SEGS = [];
    for (let i = 0; i < SEGS; i++) {
        RPM_SEGS.push(sector(103, 116, START + (i * SWEEP) / SEGS + SEG_GAP, START + ((i + 1) * SWEEP) / SEGS - SEG_GAP));
    }
    let tickMinor = '', tickMajor = '';
    for (let i = 0; i <= 50; i++) {
        const a = START + i * 5, major = i % 5 === 0;
        const d = `M${P(pt(121, a))}L${P(pt(major ? 127.5 : 124, a))}`;
        if (major) tickMajor += d; else tickMinor += d;
    }

    const IDLE_RPM = 103, MAX_RPM = 510;        // client sends ceil(rpm * 510): idle (0.2) arrives as 103
    const clamp = (v, lo = 0, hi = 100) => Math.min(hi, Math.max(lo, Number(v) || 0));

    // gauge rings: length of the #zh-ring path in index.html, and the gap between the three voice steps
    const RING_LEN = 148.55;
    const MIC_GAP = 6;

    new Vue({
        el: '#app',

        data: {
            all: false,                         // true once the player is loaded, false while the pause menu is open
            speedometer: null,                  // 'car' | 'civilian'
            map: 'standart',
            bigmap: false,                      // the expanded radar is up: the minimap frame no longer fits it
            voice: { index: 2, mode: 'Normal' },// pma-voice range (LocalPlayer.state.proximity), sent by client.lua (VOICE)
            useStress: false,                   // Config.UseStress, sent by client.lua (CONFIG)
            unit: 'MPH',

            rpmSegs: RPM_SEGS,
            redFrom: REDLINE,
            tickMinor,
            tickMajor,
            fuelArc: arc(96.5, START, START + SWEEP),
            sat: {
                engine: place(80, 0),
                light: place(72, 120),
                belt: place(72, 240),
                fuel: place(96, 218),
                nitro: place(96, 142),
            },

            player: {
                account: { job: '', cash: 0, bank: 0, black: 0 },
                weapon: { armed: false, item: 'WEAPON_UNARMED', ammo: 0, clip: 0 },
                location1: '',                  // zone
                location2: '',                  // street
            },
            hud: {
                speedometer: { speed: 0, rpm: 0, fuel: 0, gear: 'N', light: false, seatbelt: false, engine: true, noss: 0 },
                status: { hunger: 100, water: 100, microphone: false, health: 100, armor: 0, oxygen: 100, stress: 0 },
            },

            locTick: 0,                         // bumps on a new street, replays the location animation
            ammoTick: 0,                        // bumps on a shot, replays the ammo animation
            imgTry: 0,                          // which weapon image source is in use (see weaponSrc)
        },

        computed: {
            stats() {
                const s = this.hud.status;
                const list = [
                    { key: 'hunger', icon: 'food', v: clamp(Math.floor(s.hunger)), warn: s.hunger <= 20 },
                    { key: 'water', icon: 'drop', v: clamp(Math.floor(s.water)), warn: s.water <= 20 },
                    { key: 'oxygen', icon: 'wind', v: clamp(Math.ceil(s.oxygen)), warn: s.oxygen <= 20 },
                ];
                if (this.useStress) {
                    list.push({ key: 'stress', icon: 'pulse', v: clamp(Math.floor(s.stress)), warn: s.stress >= 70 });
                }
                return list;
            },
            health() { return clamp(this.hud.status.health); },
            voiceSteps() { return Math.round(clamp(this.voice.index, 0, 3)); },
            micRing() {
                const seg = (RING_LEN - 3 * MIC_GAP) / 3;
                const n = this.voiceSteps;
                const dash = n >= 3 ? [seg, MIC_GAP]
                    : n === 2 ? [seg, MIC_GAP, seg, RING_LEN - 2 * seg - MIC_GAP]
                    : [seg, RING_LEN - seg];
                return { strokeDasharray: dash.map((x) => x.toFixed(3)).join(' ') };
            },
            voiceLabel() {
                const mode = String(this.voice.mode || '');
                return ({ whisper: 'WHISPER', normal: 'NORMAL', shouting: 'SHOUT', custom: 'CUSTOM' })[mode.toLowerCase()]
                    || mode.toUpperCase() || 'MIC';
            },
            armor() { return clamp(this.hud.status.armor); },

            speedText() {
                const digits = String(Math.max(0, Math.floor(Number(this.hud.speedometer.speed) || 0)));
                return { lead: '000'.slice(digits.length), digits };     // 45 -> dim "0" + "45"
            },
            litSegs() {
                const rpm = Number(this.hud.speedometer.rpm) || 0;
                const lit = Math.ceil(clamp((rpm - IDLE_RPM) / (MAX_RPM - IDLE_RPM), 0, 1) * SEGS);
                return this.rpmSegs.slice(0, lit);
            },
            fuel() { return clamp(this.hud.speedometer.fuel); },
            nitro() { return Math.round(clamp(this.hud.speedometer.noss)); },

            // the inventory's own picture first, so weapons look the same everywhere, then the HUD's copies
            weaponSrc() {
                const item = this.player.weapon.item;
                if (!this.player.weapon.armed || !item) return '';
                return [
                    `nui://ox_inventory/web/images/${item}.png`,
                    `./assets/itm/${item}.png`,
                    `./assets/itm/${item}.webp`,
                ][this.imgTry] || '';
            },
            showAmmo() {
                return (Number(this.player.weapon.ammo) || 0) + (Number(this.player.weapon.clip) || 0) > 0;
            },
        },

        watch: {
            'player.account'() { this.all = true; },
            'player.location1'() { this.locTick++; },
            'player.location2'() { this.locTick++; },
            'player.weapon.item'() { this.imgTry = 0; },
            'player.weapon.armed'() { this.imgTry = 0; },
            'player.weapon.ammo'() { this.ammoTick++; },
        },

        methods: {
            money(v) { return Math.floor(Number(v) || 0).toLocaleString('en-US'); },
            // the gauge ring shows v% of its length, starting at the top corner
            ring(v) { return { strokeDasharray: `${((clamp(v) / 100) * RING_LEN).toFixed(2)} ${RING_LEN}` }; },

            onMessage(event) {
                const item = event.data || {};
                const st = this.hud.status;
                switch (item.data) {
                    case 'CONFIG':
                        if (item.useStress !== undefined) this.useStress = !!item.useStress;
                        if (item.unit) this.unit = item.unit;
                        break;
                    case 'CAR': this.updateCar(item); break;
                    case 'CIVIL': this.speedometer = 'civilian'; break;
                    case 'MAP': this.map = item.type; break;
                    case 'STREET':
                        this.player.location1 = item.StreetName1;
                        this.player.location2 = item.StreetName2;
                        break;
                    case 'WEAPON': this.setWeapon(item); break;
                    case 'AMMO':
                        this.player.weapon.ammo = item.ammo;
                        this.player.weapon.clip = item.clip;
                        break;
                    case 'STATUS':
                        st.hunger = item.hunger;
                        st.water = item.thirst;
                        break;
                    case 'MICROPHONE': st.microphone = !!item.variable; break;
                    case 'VOICE': this.voice = { index: item.index, mode: item.mode }; break;
                    case 'BIGMAP': this.bigmap = !!item.active; break;
                    case 'HEALTH': st.health = item.health; break;
                    case 'ARMOR': st.armor = item.armor; break;
                    case 'OXYGEN': st.oxygen = item.oxygen; break;
                    case 'STRESS': st.stress = item.stress; break;
                    case 'PLAYER': this.player.account = item.player; break;
                    case 'QBSET_CRYPTO': this.player.account.black = item.amount; break;
                    case 'QBSET_CASH': this.player.account.cash = item.amount; break;
                    case 'QBSET_BANK': this.player.account.bank = item.amount; break;
                    case 'JOB': this.player.account.job = item.label; break;
                    case 'ACCOUNT':
                        if (item.type === 'BANK') this.player.account.bank = item.amount;
                        else if (item.type === 'CASH') this.player.account.cash = item.amount;
                        break;
                    case 'EXIT': this.all = !!item.args; break;
                    case 'NOSS': this.hud.speedometer.noss = item.noss; break;
                }
            },

            updateCar(item) {
                this.speedometer = 'car';
                this.hud.speedometer = {
                    speed: item.speed,
                    rpm: item.rpm,
                    fuel: item.fuel,
                    light: item.state,
                    seatbelt: item.seatbelt,
                    engine: item.engine,
                    noss: this.hud.speedometer.noss,
                    gear: item.gear === 0 ? 'N' : item.gear,
                };
            },

            setWeapon(item) {
                let name = String(item.weapon || '').toUpperCase();
                if (name && !name.startsWith('WEAPON_')) name = 'WEAPON_' + name;
                this.player.weapon.armed = !!item.stats && name !== 'WEAPON_UNARMED';
                this.player.weapon.item = name;
            },
        },

        created() {
            window.addEventListener('message', this.onMessage);
            // ask client.lua for the settings (CONFIG) now that the page is listening
            if (typeof GetParentResourceName === 'function') {
                fetch(`https://${GetParentResourceName()}/hudReady`, { method: 'POST', body: '{}' }).catch(() => {});
            }
        },
    });
})();
