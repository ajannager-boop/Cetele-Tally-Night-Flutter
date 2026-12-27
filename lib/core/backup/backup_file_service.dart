import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Yedek dosyası için ince dosya seçici/kaydedici katmanı (§3.4).
/// Gerçek uygulamada `file_picker` kullanır; testlerde sahte servis geçilir.
abstract class BackupFileService {
  /// `cetele-yedek.json` olarak kaydeder; kullanıcı iptal ettiyse `false`.
  Future<bool> save({required String fileName, required String text});

  /// Seçilen dosyanın metnini döner; iptalde `null`.
  Future<String?> pick();
}

class FilePickerBackupFileService implements BackupFileService {
  const FilePickerBackupFileService();

  @override
  Future<bool> save({required String fileName, required String text}) async {
    final bytes = Uint8List.fromList(utf8.encode(text));
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/json',
    );
    return uri != null;
  }

  @override
  Future<String?> pick() async {
    final file = await FilePicker.pickFile(type: FileType.any);
    if (file == null) return null;
    final bytes = await file.xFile.readAsBytes();
    return utf8.decode(bytes, allowMalformed: true);
  }
}

final backupFileServiceProvider = Provider<BackupFileService>(
  (ref) => const FilePickerBackupFileService(),
);
