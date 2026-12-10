'use strict';

const byId = id => document.getElementById(id);
const template = byId('template');
const bindings = byId('bindings');
const picker = byId('examples');
const run = byId('run');
const copy = byId('copy');
const output = byId('output');
const status = byId('status');
let worker;
let deadline;

// Each capture corresponds to a color. Unmatched text is always left verbatim.
const bracedToken = /\$\{(?:[^{}"\r\n]|"[^"\r\n]*")*\}\$/;
const pathSegment = /[\p{L}\p{Nd}_]+(?:\[[0-9]+\])?/u.source;
const pathSource = pathSegment + '(?:\\.' + pathSegment + ')*(?:\\(\\))?';
const scriptTokens = new RegExp(
    /(^[ \t]*\$-[^\n]*|\$-[^\n]*?-\$)|(\$\/[ \t]*(?:foreach|endfor|if|elif|else|endif|when|define|enddefine|use)\b)/.source +
    '|(' + bracedToken.source + "|\\$'" + pathSource + "'\\$|\\$\\|" + pathSource + "\\|\\$|\\$" + pathSource + '\\$)', 'gmiu');
const blockMarkers = new RegExp(bracedToken.source + '|' + /\/\*~|~\*\//.source, 'g');
const jsonTokens = /("(?:\\.|[^"\\\n])*"(?=\s*:))|("(?:\\.|[^"\\\n])*")|(-?\b\d+(?:\.\d+)?(?:e[+-]?\d+)?\b|\b(?:true|false|null)\b)/gi;

function colorText(fragment, text, regex, colors) {
    let start = 0;
    for (const match of text.matchAll(regex)) {
        fragment.append(text.slice(start, match.index));
        const span = document.createElement('span');
        span.className = 'tok-' + colors[match.slice(1).findIndex(group => group !== undefined)];
        span.textContent = match[0];
        fragment.append(span);
        start = match.index + match[0].length;
    }
    fragment.append(text.slice(start));
}

function highlight(area) {
    const text = area.value;
    const fragment = document.createDocumentFragment();
    if (area === bindings) {
        colorText(fragment, text, jsonTokens, ['key', 'string', 'value']);
    } else {
        const colors = ['comment', 'directive', 'path'];
        const markers = text.includes('/*~') ? [...text.matchAll(blockMarkers)].filter(m => !m[0].startsWith('${')) : [];
        if (!markers.some(m => m[0] === '/*~')) {
            colorText(fragment, text, scriptTokens, colors);
        } else {
            let depth = 0, start = 0;
            for (const match of markers) {
                if (!depth && match[0] === '~*/') continue;
                const part = text.slice(start, match.index);
                if (depth) colorText(fragment, part, scriptTokens, colors);
                else fragment.append(part);
                const marker = document.createElement('span');
                marker.className = 'tok-directive';
                marker.textContent = match[0];
                fragment.append(marker);
                depth += match[0] === '/*~' ? 1 : -1;
                start = match.index + match[0].length;
            }
            if (depth) colorText(fragment, text.slice(start), scriptTokens, colors);
            else fragment.append(text.slice(start));
        }
    }
    area.previousElementSibling.replaceChildren(fragment);
    const lines = text.split('\n').length;
    area.parentElement.querySelector('.gutter').textContent = Array.from({ length: lines }, (_, n) => n + 1).join('\n');
    syncScroll(area);
}

function syncScroll(area) {
    const mirror = area.previousElementSibling;
    mirror.scrollTop = area.scrollTop;
    mirror.scrollLeft = area.scrollLeft;
    area.parentElement.querySelector('.gutter').scrollTop = area.scrollTop;
}

function setStatus(message, state) {
    status.textContent = message;
    status.dataset.state = state;
}

function stopWorker() {
    clearTimeout(deadline);
    if (worker) worker.terminate();
    worker = null;
}

function showError(message) {
    stopWorker();
    output.textContent = message;
    output.classList.add('error');
    copy.disabled = true;
    setStatus('Render failed', 'error');
}

function render() {
    stopWorker();
    copy.disabled = true;
    output.textContent = '';
    output.classList.remove('error');
    setStatus('Rendering…', 'busy');
    try {
        const current = new Worker('playground/worker.js');
        worker = current;
        current.onmessage = ({ data }) => {
            if (worker !== current) return;
            if (data.error) {
                showError(data.error);
            } else {
                stopWorker();
                output.textContent = data.output;
                copy.disabled = data.output.length === 0;
                setStatus(data.output.length ? 'Rendered' : 'Empty output', 'done');
            }
        };
        current.onerror = event => {
            if (worker === current) showError(event.message || 'Could not load the Sisula renderer.');
        };
        deadline = setTimeout(() => {
            if (worker === current) showError('Rendering stopped after 5 seconds. Try fewer iterations or smaller bindings.');
        }, 5000);
        current.postMessage({ template: template.value, bindings: bindings.value });
    } catch (error) {
        showError(`Could not start the renderer: ${error.message}`);
    }
}

for (const area of [template, bindings]) {
    area.addEventListener('scroll', () => syncScroll(area));
    area.addEventListener('input', () => {
        stopWorker();
        highlight(area);
        copy.disabled = true;
        setStatus('Inputs changed', 'stale');
    });
}
run.addEventListener('click', render);
document.addEventListener('keydown', event => {
    if ((event.ctrlKey || event.metaKey) && event.key === 'Enter' && !run.disabled) {
        event.preventDefault();
        render();
    }
});
if (/Mac|iPhone|iPad/.test(navigator.platform)) byId('shortcut').textContent = '⌘ ↵';

copy.addEventListener('click', async () => {
    try {
        await navigator.clipboard.writeText(output.textContent);
        if (!copy.disabled) setStatus('Copied', 'done');
    } catch {
        setStatus('Copy unavailable — select the output', 'error');
        output.focus();
    }
});

byId('open-spec').addEventListener('click', async event => {
    if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    const text = byId('spec-text');
    byId('spec').showModal();
    if (text.dataset.loaded) return;
    text.textContent = 'Loading the specification…';
    try {
        const response = await fetch('docs/LANGUAGE.md');
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        text.textContent = await response.text();
        text.dataset.loaded = 'true';
    } catch (error) {
        text.textContent = `Could not load the language reference: ${error.message}`;
    }
});

async function loadExamples() {
    // Keep edits when browsing the library, but never store someone's inputs on disk.
    const drafts = new Map();
    let selected;
    template.disabled = bindings.disabled = true;
    try {
        const response = await fetch('tests/fixtures/playground.json');
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        const examples = await response.json();
        picker.replaceChildren(...examples.map((item, index) => new Option(item.name, index)));
        function select() {
            if (selected !== undefined) drafts.set(selected, [template.value, bindings.value]);
            selected = picker.selectedIndex;
            const item = examples[selected];
            [template.value, bindings.value] = drafts.get(selected) || [item.template, JSON.stringify(item.bindings, null, 2)];
            byId('example-note').textContent = item.description;
            for (const area of [template, bindings]) {
                area.scrollTop = area.scrollLeft = 0;
                highlight(area);
            }
            render();
        }
        picker.addEventListener('change', select);
        picker.disabled = false;
        select();
    } catch (error) {
        picker.replaceChildren(new Option('Custom template'));
        byId('example-note').textContent = `Examples could not be loaded: ${error.message}. You can still enter a template and bindings.`;
        bindings.value = '{}';
        highlight(bindings);
        setStatus('Ready', 'idle');
    } finally {
        template.disabled = bindings.disabled = run.disabled = false;
    }
}

loadExamples();
