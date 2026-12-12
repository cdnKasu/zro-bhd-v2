/*
    ZIRØ house robberies: the safe dial.
    Lua opens it with SendNUIMessage({ action: 'safe:open', code, window, feel, seconds, strikes, title, sub, stethoscope })
    and gets exactly one POST to https://<resource>/safeResult:
        { ok: true, numbers: [..] }  or  { ok: false, reason: 'strikes' | 'time' | 'cancel' }
    SendNUIMessage({ action: 'safe:close' }) hides it without a result (Lua already gave up on it).

    Turning right (clockwise) counts the numbers down, left counts them up, like a real dial.
    The first number is dialled to the right, then left, then right...
    The listen meter only reacts while you turn the right way, and rises as you get within `feel` of the number.
    Inside `window` it clunks: set the number there. A miss costs a strike.
*/
(function () {
    'use strict';

    const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'zro-crimes';
    const NOTCH = 3.6; // degrees per number
    const SVGNS = 'http://www.w3.org/2000/svg';

    const S = { open: false };
    let el = null;

    function post(name, data) {
        return fetch(`https://${RES}/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(data || {}),
        }).catch(() => {});
    }

    function dist(a, b) {
        const d = Math.abs(a - b) % 100;
        return Math.min(d, 100 - d);
    }

    // +1 = right (clockwise), -1 = left
    function dirFor(i) {
        return i % 2 === 0 ? 1 : -1;
    }

    // ---------------------------------------------------------------------------------------------
    // Sound (WebAudio, no files)
    // ---------------------------------------------------------------------------------------------

    const Sound = (() => {
        let ctx = null;
        let noise = null;

        function ac() {
            if (!ctx) {
                try {
                    ctx = new (window.AudioContext || window.webkitAudioContext)();
                } catch (e) {
                    return null;
                }
                const len = Math.floor(ctx.sampleRate * 0.5);
                noise = ctx.createBuffer(1, len, ctx.sampleRate);
                const data = noise.getChannelData(0);
                for (let i = 0; i < len; i++) data[i] = Math.random() * 2 - 1;
            }
            if (ctx.state === 'suspended') ctx.resume();
            return ctx;
        }

        function burst(dur, vol, freq, q) {
            const c = ac();
            if (!c) return;
            const t = c.currentTime;
            const src = c.createBufferSource();
            src.buffer = noise;
            const f = c.createBiquadFilter();
            f.type = 'bandpass';
            f.frequency.value = freq;
            f.Q.value = q || 3;
            const g = c.createGain();
            g.gain.setValueAtTime(vol, t);
            g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
            src.connect(f);
            f.connect(g);
            g.connect(c.destination);
            src.start(t);
            src.stop(t + dur + 0.02);
        }

        function tone(freq, dur, vol, type, slide) {
            const c = ac();
            if (!c) return;
            const t = c.currentTime;
            const o = c.createOscillator();
            o.type = type || 'triangle';
            o.frequency.setValueAtTime(freq, t);
            if (slide) o.frequency.exponentialRampToValueAtTime(slide, t + dur);
            const g = c.createGain();
            g.gain.setValueAtTime(vol, t);
            g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
            o.connect(g);
            g.connect(c.destination);
            o.start(t);
            o.stop(t + dur + 0.02);
        }

        return {
            wake: ac,
            tick(close, sweet) {
                burst(0.03, 0.05 + close * 0.32, 2600 - close * 1300, 4);
                if (sweet) {
                    tone(120, 0.15, 0.3, 'triangle', 80);
                    burst(0.06, 0.25, 480, 2);
                }
            },
            lock() {
                burst(0.1, 0.5, 700, 1.5);
                tone(95, 0.2, 0.35, 'square', 60);
            },
            strike() {
                tone(160, 0.3, 0.22, 'sawtooth', 70);
            },
            open() {
                burst(0.35, 0.45, 380, 1);
                setTimeout(() => tone(220, 0.25, 0.22, 'triangle', 440), 120);
            },
            fail() {
                tone(110, 0.5, 0.28, 'sawtooth', 55);
            },
        };
    })();

    // ---------------------------------------------------------------------------------------------
    // DOM
    // ---------------------------------------------------------------------------------------------

    function svg(tag, attrs, parent) {
        const node = document.createElementNS(SVGNS, tag);
        for (const k in attrs) node.setAttribute(k, attrs[k]);
        if (parent) parent.appendChild(node);
        return node;
    }

    function polar(r, deg) {
        const a = (deg * Math.PI) / 180;
        return [(r * Math.sin(a)).toFixed(2), (-r * Math.cos(a)).toFixed(2)];
    }

    function build() {
        const root = document.createElement('div');
        root.id = 'safe-root';
        root.className = 'safe-hidden safe-gone';
        root.innerHTML = `
            <div class="safe-panel">
                <div class="safe-head"><div class="safe-title">Safe</div><div class="safe-sub"></div></div>
                <div class="safe-code"></div>
                <div class="safe-stage">
                    <div class="safe-dir safe-left">&larr; Left</div>
                    <div class="safe-dir safe-right">Right &rarr;</div>
                    <svg class="safe-dial" viewBox="-110 -110 220 220">
                        <defs>
                            <radialGradient id="safe-steel" cx="35%" cy="30%" r="80%">
                                <stop offset="0%" stop-color="#9aa0a8"/>
                                <stop offset="55%" stop-color="#4a4f57"/>
                                <stop offset="100%" stop-color="#1c1e22"/>
                            </radialGradient>
                            <radialGradient id="safe-knob" cx="40%" cy="35%" r="75%">
                                <stop offset="0%" stop-color="#7d838b"/>
                                <stop offset="100%" stop-color="#25282d"/>
                            </radialGradient>
                        </defs>
                        <circle class="dial-rim" r="106"></circle>
                        <g class="safe-face">
                            <circle class="dial-plate" r="96"></circle>
                            <g class="dial-ticks"></g>
                            <circle class="dial-knob" r="44"></circle>
                            <g class="dial-grips"></g>
                        </g>
                    </svg>
                    <div class="safe-index"></div>
                    <div class="safe-value">0</div>
                </div>
                <div class="safe-listen">
                    <div class="safe-listen-label">LISTEN</div>
                    <div class="safe-meter"><div class="safe-meter-fill"></div></div>
                </div>
                <div class="safe-row"><div class="safe-strikes"></div><div class="safe-gear"></div></div>
                <div class="safe-timer"><div class="safe-timer-fill"></div></div>
                <div class="safe-help"><b>A</b> / <b>D</b> or drag to turn &middot; <b>Shift</b> slow &middot; <b>Space</b> set &middot; <b>Esc</b> stop</div>
            </div>`;
        document.body.appendChild(root);

        const ticks = root.querySelector('.dial-ticks');
        for (let i = 0; i < 100; i++) {
            const deg = i * NOTCH;
            const major = i % 5 === 0;
            const [x1, y1] = polar(94, deg);
            const [x2, y2] = polar(major ? 84 : 89, deg);
            svg('line', { x1, y1, x2, y2, class: major ? 'dial-tick dial-major' : 'dial-tick' }, ticks);
            if (i % 10 === 0) {
                const [x, y] = polar(74, deg);
                const t = svg('text', { x, y, class: 'dial-label', transform: `rotate(${deg} ${x} ${y})` }, ticks);
                t.textContent = String(i);
            }
        }
        const grips = root.querySelector('.dial-grips');
        for (let i = 0; i < 24; i++) {
            const [x1, y1] = polar(36, i * 15);
            const [x2, y2] = polar(43, i * 15);
            svg('line', { x1, y1, x2, y2, class: 'dial-grip' }, grips);
        }

        el = {
            root,
            panel: root.querySelector('.safe-panel'),
            title: root.querySelector('.safe-title'),
            sub: root.querySelector('.safe-sub'),
            code: root.querySelector('.safe-code'),
            dial: root.querySelector('.safe-dial'),
            face: root.querySelector('.safe-face'),
            value: root.querySelector('.safe-value'),
            left: root.querySelector('.safe-dir.safe-left'),
            right: root.querySelector('.safe-dir.safe-right'),
            meter: root.querySelector('.safe-meter-fill'),
            strikes: root.querySelector('.safe-strikes'),
            gear: root.querySelector('.safe-gear'),
            timer: root.querySelector('.safe-timer'),
            timerFill: root.querySelector('.safe-timer-fill'),
        };

        // drag the dial with the mouse
        let drag = null;
        const angleAt = (e) => {
            const r = el.dial.getBoundingClientRect();
            const dx = e.clientX - (r.left + r.width / 2);
            const dy = e.clientY - (r.top + r.height / 2);
            return (Math.atan2(dx, -dy) * 180) / Math.PI;
        };
        el.dial.addEventListener('mousedown', (e) => {
            if (!S.open) return;
            Sound.wake();
            drag = { last: angleAt(e), acc: 0 };
        });
        window.addEventListener('mouseup', () => {
            drag = null;
        });
        window.addEventListener('mousemove', (e) => {
            if (!drag || !S.open) return;
            const a = angleAt(e);
            let d = a - drag.last;
            if (d > 180) d -= 360;
            if (d < -180) d += 360;
            drag.last = a;
            drag.acc += d;
            while (drag.acc >= NOTCH) {
                drag.acc -= NOTCH;
                turn(1);
            }
            while (drag.acc <= -NOTCH) {
                drag.acc += NOTCH;
                turn(-1);
            }
        });
        el.dial.addEventListener('wheel', (e) => {
            if (!S.open) return;
            e.preventDefault();
            turn(e.deltaY > 0 ? 1 : -1);
        }, { passive: false });
    }

    // ---------------------------------------------------------------------------------------------
    // State
    // ---------------------------------------------------------------------------------------------

    function render() {
        el.face.style.transform = `rotate(${S.angle}deg)`;
        el.value.textContent = String(S.value);
        const slots = el.code.children;
        for (let i = 0; i < slots.length; i++) {
            const slot = slots[i];
            slot.className = 'safe-slot' + (i < S.digit ? ' safe-done' : i === S.digit ? ' safe-current' : '');
            slot.textContent = i < S.digit ? String(S.locked[i]).padStart(2, '0') : '--';
        }
        const dir = dirFor(S.digit);
        el.right.classList.toggle('safe-active', dir === 1);
        el.left.classList.toggle('safe-active', dir === -1);
        const used = el.strikes.children;
        for (let i = 0; i < used.length; i++) used[i].classList.toggle('safe-used', i < S.strikes);
    }

    function meter(close, sweet) {
        el.meter.style.width = `${Math.round(close * 100)}%`;
        el.meter.classList.toggle('safe-sweet', sweet);
    }

    function shake() {
        el.panel.classList.remove('safe-shake');
        void el.panel.offsetWidth;
        el.panel.classList.add('safe-shake');
    }

    // dir: +1 right (clockwise, numbers go down), -1 left (numbers go up)
    function turn(dir) {
        if (!S.open || S.digit >= S.code.length) return;
        S.value = (S.value - dir + 100) % 100;
        S.angle += dir * NOTCH;
        const target = S.code[S.digit];
        const d = dist(S.value, target);
        const rightWay = dir === dirFor(S.digit);
        const close = rightWay && d <= S.feel ? 1 - d / (S.feel + 1) : 0;
        const sweet = rightWay && d <= S.window;
        meter(close, sweet);
        Sound.tick(close, sweet);
        render();
    }

    function setNumber() {
        if (!S.open || S.digit >= S.code.length) return;
        if (dist(S.value, S.code[S.digit]) <= S.window) {
            S.locked.push(S.value);
            S.digit += 1;
            Sound.lock();
            meter(0, false);
            render();
            if (S.digit >= S.code.length) finish(true);
            return;
        }
        S.strikes += 1;
        Sound.strike();
        shake();
        render();
        if (S.maxStrikes > 0 && S.strikes >= S.maxStrikes) finish(false, 'strikes');
    }

    // holding a key keeps turning
    let held = null;
    function startTurning(dir) {
        stopTurning();
        held = { dir };
        turn(dir);
        const step = () => {
            if (!held || !S.open) return;
            turn(held.dir);
            held.timer = setTimeout(step, S.slow ? 120 : 45);
        };
        held.timer = setTimeout(step, 230);
    }

    function stopTurning() {
        if (held && held.timer) clearTimeout(held.timer);
        held = null;
    }

    function tickTimer() {
        if (!S.open) return;
        if (S.endsAt) {
            const left = S.endsAt - performance.now();
            const pct = Math.max(0, left / (S.seconds * 1000));
            el.timerFill.style.width = `${(pct * 100).toFixed(1)}%`;
            el.timerFill.classList.toggle('safe-low', pct < 0.25);
            if (left <= 0) {
                finish(false, 'time');
                return;
            }
        }
        S.raf = requestAnimationFrame(tickTimer);
    }

    function show() {
        el.root.classList.remove('safe-gone');
        requestAnimationFrame(() => el.root.classList.remove('safe-hidden'));
    }

    function hide() {
        el.root.classList.add('safe-hidden');
        setTimeout(() => {
            if (!S.open) el.root.classList.add('safe-gone');
        }, 260);
    }

    function finish(ok, reason) {
        if (!S.open) return;
        S.open = false;
        stopTurning();
        if (S.raf) cancelAnimationFrame(S.raf);
        if (ok) {
            Sound.open();
            el.panel.classList.add('safe-win');
        } else if (reason !== 'cancel') {
            Sound.fail();
            shake();
        }
        post('safeResult', ok ? { ok: true, numbers: S.locked.slice() } : { ok: false, reason });
        setTimeout(hide, ok ? 700 : 380);
    }

    function open(data) {
        if (!el) build();
        const code = Array.isArray(data.code) ? data.code.map((n) => Number(n) || 0) : [];
        if (code.length === 0) {
            post('safeResult', { ok: false, reason: 'cancel' });
            return;
        }
        Object.assign(S, {
            open: true,
            code,
            window: Math.max(0, Number(data.window) || 1),
            feel: Math.max(1, Number(data.feel) || 3),
            seconds: Math.max(0, Number(data.seconds) || 0),
            maxStrikes: Math.max(0, Number(data.strikes) || 0),
            strikes: 0,
            digit: 0,
            locked: [],
            value: Math.floor(Math.random() * 100),
            slow: false,
        });
        S.angle = -S.value * NOTCH;
        S.endsAt = S.seconds > 0 ? performance.now() + S.seconds * 1000 : null;

        el.title.textContent = data.title || 'Safe';
        el.sub.textContent = data.sub || `${code.length} numbers`;
        el.code.innerHTML = '';
        for (let i = 0; i < code.length; i++) {
            const slot = document.createElement('div');
            slot.className = 'safe-slot';
            el.code.appendChild(slot);
        }
        el.strikes.innerHTML = '';
        for (let i = 0; i < S.maxStrikes; i++) {
            const dot = document.createElement('div');
            dot.className = 'safe-strike';
            el.strikes.appendChild(dot);
        }
        el.gear.innerHTML = `<span class="${data.stethoscope ? 'safe-on' : ''}">Stethoscope ${data.stethoscope ? 'on' : 'off'}</span><span>&plusmn;${S.window}</span>`;
        el.timer.style.visibility = S.endsAt ? 'visible' : 'hidden';
        el.timerFill.style.width = '100%';
        el.timerFill.classList.remove('safe-low');
        el.panel.classList.remove('safe-win', 'safe-shake');
        meter(0, false);
        render();
        show();
        Sound.wake();
        S.raf = requestAnimationFrame(tickTimer);
    }

    // ---------------------------------------------------------------------------------------------
    // Input and messages
    // ---------------------------------------------------------------------------------------------

    window.addEventListener('keydown', (e) => {
        if (!S.open) return;
        S.slow = e.shiftKey;
        if (e.repeat) {
            e.preventDefault();
            return;
        }
        switch (e.code) {
            case 'KeyA':
            case 'ArrowLeft':
                startTurning(-1);
                break;
            case 'KeyD':
            case 'ArrowRight':
                startTurning(1);
                break;
            case 'Space':
            case 'Enter':
            case 'NumpadEnter':
                setNumber();
                break;
            case 'Escape':
            case 'Backspace':
                finish(false, 'cancel');
                break;
            default:
                return;
        }
        e.preventDefault();
    });

    window.addEventListener('keyup', (e) => {
        S.slow = e.shiftKey;
        if (!held) return;
        if ((held.dir === -1 && (e.code === 'KeyA' || e.code === 'ArrowLeft')) || (held.dir === 1 && (e.code === 'KeyD' || e.code === 'ArrowRight'))) {
            stopTurning();
        }
    });

    window.addEventListener('message', (e) => {
        const data = e.data || {};
        if (data.action === 'safe:open') {
            open(data);
        } else if (data.action === 'safe:close' && el) {
            S.open = false;
            stopTurning();
            if (S.raf) cancelAnimationFrame(S.raf);
            hide();
        }
    });
})();
