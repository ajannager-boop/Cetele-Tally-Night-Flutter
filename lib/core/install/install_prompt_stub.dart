/// Web dışı: uygulama zaten kurulu (Android) ya da kurulum yok.
bool get isIosSafari => false;
bool get isStandalonePwa => true;
bool get canPromptInstall => false;
bool get isWebPlatform => false;
Future<bool> promptInstall() async => false;
