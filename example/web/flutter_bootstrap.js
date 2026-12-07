{{flutter_js}}
{{flutter_build_config}}

// Run the WebAssembly build on every browser engine, not only Chromium (the
// default). The loader still probes for WasmGC and the other required features
// and falls back to the JavaScript build when they are missing.
// See https://docs.flutter.dev/platform-integration/web/wasm
_flutter.loader.load({
  config: {
    wasmAllowList: {
      blink: true, // Chrome, Edge, Opera, Brave
      webkit: true, // Safari, all iOS browsers
      gecko: true, // Firefox
      unknown: true,
    },
    // GitHub Pages can't send the COOP/COEP headers multi-threading needs, so
    // Wasm runs single-threaded there; skip the console warning about it.
    suppressMultithreadingWarning: true,
  },
});
