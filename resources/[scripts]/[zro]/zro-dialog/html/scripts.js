// zro-dialog UI. Lua sends { action: 'open', data } for every line and { action: 'close' } at the end.
// The line types itself out (any key or a click skips that), then the replies slide in.
// Picking a reply posts 'answer' and dims the box until the next line or the close arrives.

const container = document.querySelector('.container');
const nameEl = document.querySelector('.name');
const questionEl = document.querySelector('.question');
const lineEl = document.querySelector('.question .line');
const optionsEl = document.querySelector('.options-container');

const TYPE_MS = 16;          // per character
const TYPE_MAX_MS = 1100;    // long lines speed up so they never take longer than this

let current = null;          // the line on screen
let locked = true;           // no reply can be picked (typing, or already answered)
let typing = null;           // { timer, text }
let hideTimer = null;

const resourceName = window.GetParentResourceName ? window.GetParentResourceName() : 'zro-dialog';

function post(event, data) {
    fetch(`https://${resourceName}/${event}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data || {}),
    }).catch(() => {});
}

function buildOptions(options) {
    optionsEl.innerHTML = '';
    optionsEl.classList.remove('locked', 'shown');
    options.forEach((text, index) => {
        const option = document.createElement('div');
        option.className = 'option';
        option.style.setProperty('--i', index);
        if (index < 9) {
            const key = document.createElement('span');
            key.className = 'key';
            const num = document.createElement('b');
            num.textContent = index + 1;
            key.appendChild(num);
            option.appendChild(key);
        }
        const label = document.createElement('span');
        label.className = 'text';
        label.textContent = text;
        option.appendChild(label);
        option.addEventListener('click', () => choose(index));
        optionsEl.appendChild(option);
    });
}

function revealOptions() {
    optionsEl.classList.add('shown');
    locked = false;
}

function finishTyping() {
    if (!typing) return;
    clearInterval(typing.timer);
    lineEl.textContent = typing.text;
    typing = null;
    questionEl.classList.remove('typing');
    revealOptions();
}

function typeLine(text) {
    if (typing) clearInterval(typing.timer);
    lineEl.textContent = '';
    questionEl.classList.add('typing');
    const chars = Array.from(text);
    const step = Math.max(1, Math.ceil((chars.length * TYPE_MS) / TYPE_MAX_MS));
    let shown = 0;
    typing = {
        text,
        timer: setInterval(() => {
            shown = Math.min(chars.length, shown + step);
            lineEl.textContent = chars.slice(0, shown).join('');
            if (shown >= chars.length) finishTyping();
        }, TYPE_MS),
    };
}

function open(data) {
    clearTimeout(hideTimer);
    const continuing = container.classList.contains('visible') && !container.classList.contains('closing');
    current = data;
    locked = true;

    if (nameEl.textContent !== data.asker) nameEl.textContent = data.asker;
    buildOptions(data.options || []);

    container.classList.remove('closing', 'waiting');
    if (continuing) {
        // same conversation: just swap the line
        questionEl.classList.remove('swap');
        void questionEl.offsetWidth;
        questionEl.classList.add('swap');
    } else {
        container.classList.add('visible');
        container.classList.remove('open');
        void container.offsetWidth;
        container.classList.add('open');
    }
    typeLine(String(data.question || ''));
}

function close() {
    if (typing) { clearInterval(typing.timer); typing = null; }
    current = null;
    locked = true;
    if (!container.classList.contains('visible')) return;
    container.classList.add('closing');
    hideTimer = setTimeout(() => {
        container.classList.remove('visible', 'closing', 'waiting', 'open');
    }, 260);
}

function choose(index) {
    if (!current) return;
    if (typing) { finishTyping(); return; } // the first press just finishes the line
    if (locked || index >= current.options.length) return;
    locked = true;
    const picked = optionsEl.children[index];
    if (picked) picked.classList.add('chosen');
    optionsEl.classList.add('locked');
    container.classList.add('waiting');
    current = null;
    post('answer', { option: index + 1 });
}

function leave() {
    if (!current && !container.classList.contains('waiting')) return;
    current = null;
    locked = true;
    post('answer', { option: 'none' });
}

document.addEventListener('keydown', (event) => {
    if (!container.classList.contains('visible')) return;
    if (event.key === 'Escape' || event.key === 'Backspace') { leave(); return; }
    if (/^[1-9]$/.test(event.key)) { choose(parseInt(event.key, 10) - 1); return; }
    if (typing && (event.key === ' ' || event.key === 'Enter')) finishTyping();
});

questionEl.addEventListener('click', () => { if (typing) finishTyping(); });

window.addEventListener('message', (event) => {
    const msg = event.data;
    if (!msg) return;
    if (msg.action === 'open' && msg.data) open(msg.data);
    else if (msg.action === 'close') close();
});
