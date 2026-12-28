// PWA kurulum yardımcıları (Elver örneği): Chrome beforeinstallprompt +
// iOS Safari ana ekrana ekleme yönlendirmesi. Web dışı inert.
export 'install_prompt_stub.dart'
    if (dart.library.js_interop) 'install_prompt_web.dart';
