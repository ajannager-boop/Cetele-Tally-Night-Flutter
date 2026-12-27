// iOS AppIcon setini tek kaynaktan (assets/images/cetele_icon.png) üretir.
// Kullanım: dart run tool/generate_ios_icons.dart
import 'dart:io';

import 'package:image/image.dart' as img;

void main() {
  final sourceFile = File('assets/images/cetele_icon.png');
  if (!sourceFile.existsSync()) {
    stderr.writeln('Kaynak ikon bulunamadı: ${sourceFile.path}');
    exitCode = 1;
    return;
  }
  final source = img.decodeImage(sourceFile.readAsBytesSync())!;
  final dir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
  if (!dir.existsSync()) {
    stderr.writeln('AppIcon.appiconset bulunamadı: ${dir.path}');
    exitCode = 1;
    return;
  }
  final pattern = RegExp(r'Icon-App-([0-9.]+)x([0-9.]+)@([0-9]+)x\.png$');
  for (final entity in dir.listSync()) {
    if (entity is! File) continue;
    final name = entity.uri.pathSegments.last;
    final match = pattern.firstMatch(name);
    if (match == null) continue;
    final base = double.parse(match.group(1)!);
    final scale = int.parse(match.group(3)!);
    final size = (base * scale).round();
    final resized = img.copyResize(
      source,
      width: size,
      height: size,
      interpolation: img.Interpolation.average,
    );
    // iOS uygulama ikonları alfa kanalı içermez; kaynak RGB.
    File('${dir.path}/$name').writeAsBytesSync(img.encodePng(resized));
    stdout.writeln('$name -> ${size}x$size');
  }
}
