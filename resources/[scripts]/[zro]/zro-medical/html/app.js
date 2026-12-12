// Messages from client/screen.lua:
//   { action: 'hide' }
//   { action: 'downed', time, max, ems }            ems = true once EMS have been alerted
//   { action: 'dead', time, max, hold, holdMax, cost }  time = seconds until respawn is allowed
(() => {
    const $ = (id) => document.getElementById(id);
    const body = document.body;

    const fmt = (s) => {
        s = Math.max(0, Math.ceil(s));
        return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0');
    };

    function show(mode) {
        body.classList.add('on');
        body.classList.toggle('dead', mode === 'dead');
    }

    function downed(d) {
        show('downed');
        const frac = d.max > 0 ? d.time / d.max : 0;
        document.documentElement.style.setProperty('--k', (0.55 + 0.45 * (1 - frac)).toFixed(3));
        $('title').textContent = 'DOWNED';
        $('time').textContent = fmt(d.time);
        $('time').classList.toggle('low', d.time <= 15);
        $('fill').classList.remove('fast');
        $('fill').style.width = (frac * 100) + '%';
        $('hint').innerHTML =
            '<span><kbd>W</kbd>Crawl</span>' +
            (d.ems ? '<span class="ok">EMS notified</span>' : '<span><kbd>G</kbd>Alert EMS</span>');
    }

    function dead(d) {
        show('dead');
        $('title').textContent = 'UNCONSCIOUS';
        $('time').classList.remove('low');
        if (d.time > 0) {
            $('time').textContent = fmt(d.time);
            $('fill').classList.remove('fast');
            $('fill').style.width = (d.max > 0 ? d.time / d.max * 100 : 0) + '%';
            $('hint').innerHTML = '<span>Respawn available soon</span>';
        } else {
            const held = d.holdMax > 0 ? (d.holdMax - d.hold) / d.holdMax : 0;
            $('time').textContent = 'RESPAWN';
            $('fill').classList.add('fast');
            $('fill').style.width = (held * 100) + '%';
            $('hint').innerHTML = '<span>Hold<kbd>E</kbd>to respawn &middot; $' + d.cost + '</span>';
        }
    }

    window.addEventListener('message', (e) => {
        const d = e.data || {};
        if (d.action === 'downed') downed(d);
        else if (d.action === 'dead') dead(d);
        else if (d.action === 'hide') body.classList.remove('on', 'dead');
    });
})();
