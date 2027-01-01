import '../text_normalize.dart';

class PlayerRecord {
  const PlayerRecord({
    required this.id,
    required this.firstName,
    this.lastName = '',
    this.colorIndex = 0,
    this.archived = false,
    this.linkedUid,
    this.linkedUsername,
    this.linkedCode,
  });

  final int id;
  final String firstName;
  final String lastName;
  final int colorIndex;
  final bool archived;
  final String? linkedUid;
  final String? linkedUsername;
  final String? linkedCode;

  bool get isLinked => linkedUid != null;

  /// Sahibin kendi oyuncusu mu? Kendi oyuncusu silinemez/bağlantısı
  /// koparılamaz: silinse bile kimlik tazeleme geri oluşturur.
  bool isSelfOf(String? uid) => uid != null && linkedUid == uid;

  PlayerRecord copyWith({
    String? firstName,
    String? lastName,
    String? linkedUsername,
  }) =>
      PlayerRecord(
        id: id,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        colorIndex: colorIndex,
        archived: archived,
        linkedUid: linkedUid,
        linkedUsername: linkedUsername ?? this.linkedUsername,
        linkedCode: linkedCode,
      );

  /// Bağlı oyuncuda yalnız nickname görünür; Google isim-soyisimi
  /// (yerel kayıtta eski snapshot kalsa bile) hiçbir yüzeyde çıkmaz.
  String get fullName {
    final handle = linkedUsername?.trim();
    if (isLinked && handle != null && handle.isNotEmpty) return '@$handle';
    return [firstName, lastName]
        .where((part) => part.trim().isNotEmpty)
        .join(' ');
  }

  String get initials {
    final handle = linkedUsername?.trim();
    if (isLinked && handle != null && handle.isNotEmpty) {
      return turkishUpper(String.fromCharCode(handle.runes.first));
    }
    return [firstName, lastName]
        .where((part) => part.trim().isNotEmpty)
        .map((part) =>
            turkishUpper(String.fromCharCode(part.trim().runes.first)))
        .join()
        .ifEmpty('?');
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
