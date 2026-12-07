{{flutter_js}}
{{flutter_build_config}}

// Niente service worker di Flutter: è deprecato e si disinstalla da solo.
// LEO usa il proprio (leo_sw.js, registrato in index.html) per funzionare
// anche senza rete.
_flutter.loader.load();
