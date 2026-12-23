{{flutter_js}}
{{flutter_build_config}}

// Load Flutter WITHOUT Flutter's deprecated self-unregistering service worker
// so our custom offline-first /sw.js stays active on iOS Safari & Chrome.
_flutter.loader.load();
