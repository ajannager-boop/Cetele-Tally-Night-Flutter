import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'backup_manager.dart';

/// Dosya okunmadan boyut sınırını aşarsa fırlatılır.
class BackupTooLargeException implements Exception {
  const BackupTooLargeException();
}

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
    // Boyut okumadan önce: karakter sınırı bayt olarak da üst sınırdır
    // (UTF-8'de karakter başına en az 1 bayt); 4 katı pay çok baytlı
    // karakterler için bırakılır, kesin kontrol metin uzunluğuyla yapılır.
    final knownSize = file.lengthSync() ?? await file.xFile.length();
    if (knownSize > maxBackupBytes * 4) {
      throw const BackupTooLargeException();
    }
    final bytes = await file.xFile.readAsBytes();
    return utf8.decode(bytes, allowMalformed: true);
  }
}

final backupFileServiceProvider = Provider<BackupFileService>(
  (ref) => const FilePickerBackupFileService(),
);
