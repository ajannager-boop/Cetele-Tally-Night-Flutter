import 'package:material_ui/material_ui.dart';

import 'google_button_stub.dart'
    if (dart.library.js_interop) 'google_button_web.dart' as impl;

/// Web'de GIS'in kendi çizdiği Google giriş düğmesi; diğer
/// platformlarda boş (Android kendi düğmesini kullanır).
class GoogleWebSignInButton extends StatelessWidget {
  const GoogleWebSignInButton({super.key, required this.locale});

  final String locale;

  @override
  Widget build(BuildContext context) => impl.buildGoogleButton(locale);
}
