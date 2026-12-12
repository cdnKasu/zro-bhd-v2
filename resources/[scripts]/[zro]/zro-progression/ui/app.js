// ZIRØ Skills app for lb-phone. lb-phone gives the page fetchNui/getSettings once components load.

const ICONS = {
    house: '<path d="M3 11.5 12 4l9 7.5"/><path d="M5 10v10h14V10"/><path d="M10 20v-5h4v5"/>',
    lock: '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/><path d="M12 15v2"/>',
    chip: '<rect x="7" y="7" width="10" height="10" rx="1.5"/><path d="M10 3v4M14 3v4M10 17v4M14 17v4M3 10h4M3 14h4M17 10h4M17 14h4"/>',
    fish: '<path d="M3 12c3-5 9-6 13-3l5-3v12l-5-3c-4 3-10 2-13-3Z"/><circle cx="9" cy="11" r=".8"/>',
    car: '<path d="M5 16V11l2-5h10l2 5v5"/><path d="M3 16h18v3H3z"/><circle cx="7.5" cy="13.5" r=".8"/><circle cx="16.5" cy="13.5" r=".8"/>',
    truck: '<path d="M2 6h11v10H2z"/><path d="M13 9h5l3 3v4h-8"/><circle cx="6" cy="17.5" r="1.5"/><circle cx="17" cy="17.5" r="1.5"/>',
    wrench: '<path d="M14.5 5.5a4 4 0 0 0 5 5L11 19l-3-3 8.5-8.5Z"/>',
    leaf: '<path d="M5 19c0-9 6-14 15-14 0 9-5 15-14 15"/><path d="M5 19l7-7"/>',
    star: '<path d="m12 3 2.6 5.6 6 .7-4.5 4.1 1.3 6-5.4-3.1-5.4 3.1 1.3-6L3.4 9.3l6-.7Z"/>',
    check: '<path d="m5 12.5 4.5 4.5L19 7.5"/>',
};

const state = { skills: [], categories: [], tab: null, open: null, branch: {}, confirm: null, busy: false };
const $ = (id) => document.getElementById(id);

function icon(name) {
    return `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">${ICONS[name] || ICONS.star}</svg>`;
}

const fmt = (n) => Number(n || 0).toLocaleString('en-US');
const pct = (s) => (s.maxed ? 100 : Math.max(0, Math.min(100, (s.into / Math.max(1, s.need)) * 100)));
const escapeHtml = (t) => String(t ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

let toastTimer = null;
function toast(text, bad) {
    const el = $('toast');
    el.textContent = text;
    el.classList.toggle('bad', !!bad);
    el.classList.remove('hidden');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => el.classList.add('hidden'), 2600);
}

function nextUnlock(s) {
    return (s.unlocks || []).find((u) => !u.unlocked);
}

function renderTabs() {
    const used = state.categories.filter((c) => state.skills.some((s) => s.category === c.key));
    if (!used.find((c) => c.key === state.tab)) state.tab = used[0] ? used[0].key : null;
    $('tabs').classList.toggle('hidden', used.length < 2 || state.open);
    $('tabs').innerHTML = used.map((c) => `<button data-tab="${c.key}" class="${c.key === state.tab ? 'active' : ''}">${escapeHtml(c.label)}</button>`).join('');
}

function renderList() {
    const list = state.skills.filter((s) => !state.tab || s.category === state.tab);
    $('empty').classList.toggle('hidden', list.length > 0);
    $('list').innerHTML = list.map((s) => {
        const next = nextUnlock(s);
        let sub = s.maxed ? 'Max level' : next ? `Lv ${next.level}: ${escapeHtml(next.text)}` : `${fmt(s.need - s.into)} XP to level ${s.level + 1}`;
        const free = s.perks ? s.perks.free : 0;
        if (free > 0) sub = `<span class="hot">${free} perk point${free === 1 ? '' : 's'} to spend</span>`;
        return `
        <div class="card" data-skill="${escapeHtml(s.name)}">
            <div class="icon">${icon(s.icon)}</div>
            <div class="info">
                <div class="row"><span class="name">${escapeHtml(s.label)}</span><span class="lvl">LV <b>${s.level}</b></span></div>
                <div class="bar"><div style="width:${pct(s)}%"></div></div>
                <div class="sub">${sub}</div>
            </div>
        </div>`;
    }).join('');
}

function lockedText(node, branch) {
    if (node.locked === 'requires') return `Needs ${node.requires.join(' + ')}`;
    if (node.locked === 'capstone') return `Needs ${node.capstone} other ${branch.label} perks`;
    return 'Not enough points';
}

function renderPerks(s) {
    const perks = s.perks;
    $('d-perks').classList.toggle('hidden', !perks);
    if (!perks) return;
    const pointsText = perks.total === 0
        ? `First point at level ${perks.pointsFrom}`
        : `${perks.free} to spend · ${perks.spent} used`;
    $('d-points').textContent = pointsText;
    $('d-points').classList.toggle('hot', perks.free > 0);

    const branches = perks.branches || [];
    let current = branches.find((b) => b.key === state.branch[s.name]) || branches[0];
    if (!current) return;
    state.branch[s.name] = current.key;

    $('d-branches').innerHTML = branches.map((b) =>
        `<button data-branch="${escapeHtml(b.key)}" class="${b.key === current.key ? 'active' : ''}">${escapeHtml(b.label)}<small>${b.have}/${b.nodes.length}</small></button>`
    ).join('');
    $('d-blurb').textContent = current.blurb || '';

    $('d-nodes').innerHTML = current.nodes.map((n) => {
        let status;
        let cls = 'node';
        if (n.unlocked) {
            cls += ' on';
            status = `<span class="badge on">${icon('check')}</span>`;
        } else if (n.available) {
            cls += ' open';
            const confirming = state.confirm === `${s.name}:${n.key}`;
            status = `<button class="buy ${confirming ? 'confirm' : ''}" data-perk="${escapeHtml(n.key)}">${confirming ? 'Tap to confirm' : `Unlock · ${n.cost}`}</button>`;
        } else {
            cls += ' off';
            status = `<span class="why">${escapeHtml(lockedText(n, current))}</span>`;
        }
        return `
        <div class="${cls}${n.capstone ? ' cap' : ''}">
            <div class="node-top">
                <span class="cost">${n.cost}</span>
                <span class="node-name">${escapeHtml(n.label)}</span>
                ${status}
            </div>
            <p>${escapeHtml(n.text)}</p>
        </div>`;
    }).join('');
}

function renderDetail() {
    const s = state.skills.find((x) => x.name === state.open);
    if (!s) { state.open = null; return render(); }
    $('heading').textContent = s.label;
    $('d-icon').innerHTML = icon(s.icon);
    $('d-level').textContent = s.level;
    $('d-fill').style.width = pct(s) + '%';
    $('d-xp').textContent = s.maxed ? `${fmt(s.xp)} XP · max level` : `${fmt(s.into)} / ${fmt(s.need)} XP to level ${s.level + 1}`;
    $('d-desc').textContent = s.description || '';
    $('d-unlocks').innerHTML = (s.unlocks || []).map((u) =>
        `<li class="${u.unlocked ? 'on' : 'off'}"><span class="tag">LV ${u.level}</span><span>${escapeHtml(u.text)}</span></li>`
    ).join('') || '<li class="off">Nothing to unlock yet.</li>';
    renderPerks(s);
}

function render() {
    const inDetail = !!state.open;
    $('list').classList.toggle('hidden', inDetail);
    $('detail').classList.toggle('hidden', !inDetail);
    $('back').classList.toggle('hidden', !inDetail);
    renderTabs();
    if (inDetail) {
        $('empty').classList.add('hidden');
        renderDetail();
    } else {
        $('heading').textContent = 'Skills';
        renderList();
    }
}

function setData(data) {
    if (!data) return;
    state.skills = data.skills || [];
    state.categories = data.categories || [];
    render();
}

async function buyPerk(skill, perk) {
    if (state.busy || typeof window.fetchNui !== 'function') return;
    state.busy = true;
    try {
        const result = await window.fetchNui('unlockPerk', { skill, perk });
        state.confirm = null;
        if (result && result.data) setData(result.data);
        if (result && result.ok) toast('Perk unlocked');
        else toast((result && result.error) || 'Could not unlock that.', true);
    } catch (err) {
        console.error('[zro-skills]', err);
        toast('Could not reach the server.', true);
    }
    state.busy = false;
}

document.addEventListener('click', (e) => {
    const tab = e.target.closest('[data-tab]');
    if (tab) { state.tab = tab.dataset.tab; return render(); }
    const branch = e.target.closest('[data-branch]');
    if (branch && state.open) { state.branch[state.open] = branch.dataset.branch; state.confirm = null; return render(); }
    const perk = e.target.closest('[data-perk]');
    if (perk && state.open) {
        const key = `${state.open}:${perk.dataset.perk}`;
        if (state.confirm === key) return buyPerk(state.open, perk.dataset.perk);
        state.confirm = key;
        return render();
    }
    const card = e.target.closest('[data-skill]');
    if (card) { state.open = card.dataset.skill; state.confirm = null; $('detail').scrollTop = 0; return render(); }
    if (e.target.closest('#back')) { state.open = null; state.confirm = null; return render(); }
});

window.addEventListener('message', (e) => {
    if (e.data === 'componentsLoaded') return init();
    const msg = e.data;
    if (msg && msg.action === 'skills') setData(msg.data);
});

function applyTheme(settings) {
    const theme = settings && settings.display && settings.display.theme;
    document.body.classList.toggle('light', theme === 'light');
    document.body.classList.toggle('dark', theme !== 'light');
}

let started = false;
async function init() {
    if (started || typeof window.fetchNui !== 'function') return;
    started = true;
    try {
        if (window.getSettings) applyTheme(await window.getSettings());
        if (window.onSettingsChange) window.onSettingsChange(applyTheme);
    } catch (_) { /* theme is optional */ }
    try {
        setData(await window.fetchNui('getSkills'));
    } catch (err) {
        console.error('[zro-skills]', err);
    }
}

// lb-phone may have loaded its components before this script ran
init();

// browser preview without the phone
if (!window.invokeNative && !window.fetchNui) {
    const node = (key, label, cost, text, extra = {}) => ({ key, label, cost, text, unlocked: false, available: false, requires: [], ...extra });
    setTimeout(() => setData({
        categories: [{ key: 'crime', label: 'Criminal' }, { key: 'civilian', label: 'Civilian' }],
        skills: [{
            name: 'burglary', label: 'Burglary', category: 'crime', icon: 'house', level: 6, xp: 1100, into: 74, need: 446, maxed: false,
            description: 'Breaking into homes. Every level from 2 gives a perk point to spend in the Ghost, Smash or Fixer branch.',
            unlocks: [
                { level: 1, text: 'Southside houses (Tier 1)', unlocked: true },
                { level: 5, text: 'Mid-tier houses (Tier 2)', unlocked: true },
                { level: 10, text: 'High-end houses (Tier 3)', unlocked: false },
            ],
            perks: {
                total: 5, spent: 2, free: 3, pointsFrom: 2,
                branches: [
                    { key: 'ghost', label: 'Ghost', blurb: 'In and out, nobody ever knows.', have: 2, nodes: [
                        node('soft_steps', 'Soft Steps', 1, 'Footsteps make 40% less noise.', { unlocked: true }),
                        node('steady_hands', 'Steady Hands', 1, 'Lockpicks and bump keys break half as often.', { unlocked: true }),
                        node('light_fingers', 'Light Fingers', 1, 'Careful searches are 25% faster.', { available: true }),
                        node('keen_eye', 'Keen Eye', 2, 'Casing reveals two things per look.', { locked: 'requires', requires: ['Light Fingers'] }),
                        node('safecracker', 'Safecracker', 2, 'Wider sweet spot on safe dials.', { available: true }),
                        node('phantom', 'Phantom', 3, 'Sleepers wake half as fast.', { locked: 'capstone', capstone: 4 }),
                    ] },
                    { key: 'smash', label: 'Smash', blurb: 'Kick it in, grab it, gone.', have: 0, nodes: [node('breacher', 'Breacher', 1, 'Crowbar entry 40% faster.', { available: true })] },
                    { key: 'fixer', label: 'Fixer', blurb: 'Contacts, prices, the big jobs.', have: 0, nodes: [node('haggler', 'Haggler', 1, '+10% from every buyer.', { available: true })] },
                ],
            },
        }, {
            name: 'lockpicking', label: 'Lockpicking', category: 'crime', icon: 'lock', level: 3, xp: 300, into: 65, need: 182, maxed: false, unlocks: [],
        }],
    }), 50);
}
