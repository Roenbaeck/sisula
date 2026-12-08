importScripts('../core/sisula.js');

self.onmessage = ({ data: { template, bindings } }) => {
    // The core tolerates malformed JSON; in an editor it should be a visible error.
    try {
        JSON.parse(bindings);
    } catch (error) {
        self.postMessage({ error: `Invalid JSON bindings: ${error.message}` });
        return;
    }

    try {
        self.postMessage({ output: sisulate(template, bindings) });
    } catch (error) {
        self.postMessage({ error: `Template error: ${error.message}` });
    }
};
