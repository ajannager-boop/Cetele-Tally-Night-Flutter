import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../model/player.dart';
import '../text_normalize.dart';
import '../../features/account/profile_service.dart';

class PlayerRepository {
  const PlayerRepository(this._dao);

  static const colorCount = 8;
  final PlayerDao _dao;

  Stream<List<PlayerRecord>> get players =>
      _dao.watchActive().map((items) => items.map(_toRecord).toList());

  Stream<int> get playerCount => _dao.watchActiveCount();

  Future<int> addPlayer(String firstName, String lastName) async {
    final normalizedFirst = normalizeSpaces(firstName);
    final normalizedLast = normalizeSpaces(lastName);
    final existing = await _dao.getAllOnce();
    final colorIndex = existing.isEmpty
        ? 0
        : (existing
                    .map((player) => player.colorIndex)
                    .reduce((a, b) => a > b ? a : b) +
                1) %
            colorCount;
    return _dao.insertPlayer(
      PlayersCompanion.insert(
        firstName: normalizedFirst,
        lastName: Value(normalizedLast),
        colorIndex: Value(colorIndex),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  /// Hesaba bağlı oyuncu ekler (§4.2); aynı hesap ikinci kez eklenemez,
  /// mevcut oyuncunun id'si döner.
  Future<int> addLinkedPlayer(UserProfile profile) async {
    final existing = await _dao.getAllOnce();
    final linked =
        existing.where((p) => p.linkedUid == profile.uid).firstOrNull;
    if (linked != null) {
      await _dao.updatePlayer(linked.copyWith(
        archived: false,
        firstName: profile.username,
        lastName: '',
        linkedUsername: Value(profile.username),
        linkedCode: Value(profile.code),
      ));
      return linked.id;
    }
    // Yerel kayıt da yalnız nickname taşır; isim-soyisim saklanmaz.
    final id = await addPlayer(profile.username, '');
    final row = await _dao.getById(id);
    if (row != null) {
      try {
        await _dao.updatePlayer(row.copyWith(
          linkedUid: Value(profile.uid),
          linkedUsername: Value(profile.username),
          linkedCode: Value(profile.code),
        ));
      } catch (_) {
        // Eşzamanlı ekleme benzersiz indekse takıldı: mevcut kaydı dön.
        final now = await _dao.getAllOnce();
        final winner = now.where((p) => p.linkedUid == profile.uid).firstOrNull;
        if (winner != null) return winner.id;
        rethrow;
      }
    }
    return id;
  }

  /// Sahibin kendi oyuncusunu hesabına otomatik bağlar: kendini
  /// kayıtlı kullanıcı olarak ayrıca eklemesi/etiketlemesi gerekmez.
  /// Zaten bağlı kayıt varsa tazelenir; yoksa görünen adıyla veya
  /// kullanıcı adıyla birebir eşleşen tek bağlantısız oyuncu (kendi
  /// elle açtığı kaydı) bağlanır, o da yoksa profilden oluşturulur.
  /// Eşleşme birden çoksa tahmin yürütülmez, yeni bağlı kayıt açılır.
  Future<int> ensureSelfPlayer(UserProfile profile) async {
    final existing = await _dao.getAllOnce();
    final linked =
        existing.where((p) => p.linkedUid == profile.uid).firstOrNull;
    if (linked != null) {
      await _dao.updatePlayer(linked.copyWith(
        archived: false,
        firstName: profile.username,
        lastName: '',
        linkedUsername: Value(profile.username),
        linkedCode: Value(profile.code),
      ));
      return linked.id;
    }
    final displayKey = profile.displayName == null
        ? ''
        : normalizedNameKey(profile.displayName!, '');
    final usernameKey = normalizedNameKey(profile.username, '');
    final matches = existing.where((p) {
      if (p.linkedUid != null) return false;
      final key = normalizedNameKey(p.firstName, p.lastName);
      return key.isNotEmpty &&
          (key == displayKey || key == usernameKey || key == '@$usernameKey');
    }).toList();
    if (matches.length == 1) {
      final row = matches.single;
      await _dao.updatePlayer(row.copyWith(
        archived: false,
        firstName: profile.username,
        lastName: '',
        linkedUid: Value(profile.uid),
        linkedUsername: Value(profile.username),
        linkedCode: Value(profile.code),
      ));
      return row.id;
    }
    return addLinkedPlayer(profile);
  }

  /// Bağlı oyuncuların kullanıcı adını canlı profilden tazeler:
  /// karşı taraf adını değiştirince bu cihazdaki kayıt da güncellenir
  /// (başkasının kaydı uzaktan yazılamaz, kurallar engeller).
  /// Değişen kayıt sayısı döner.
  Future<int> refreshLinkedUsernames(
    Future<UserProfile?> Function(String uid) loadProfile, {
    Future<UserProfile> Function(String code)? resolveByCode,
  }) async {
    final all = await _dao.getAllOnce();
    var changed = 0;
    for (final row in all) {
      final uid = row.linkedUid;
      if (uid == null) continue;
      UserProfile? profile;
      try {
        profile = await loadProfile(uid);
      } catch (_) {
        profile = null;
      }
      if (profile == null && resolveByCode != null && row.linkedCode != null) {
        // searchable=false profil kapalıysa kart koddan tazelenir.
        try {
          profile = await resolveByCode(row.linkedCode!);
        } catch (_) {
          continue; // çevrimdışı: eski ad kalır
        }
      }
      if (profile == null) continue;
      if (profile.username != row.linkedUsername ||
          profile.code != row.linkedCode ||
          row.firstName != profile.username ||
          row.lastName.isNotEmpty) {
        await _dao.updatePlayer(row.copyWith(
          firstName: profile.username,
          lastName: '',
          linkedUsername: Value(profile.username),
          linkedCode: Value(profile.code),
        ));
        changed++;
      }
    }
    return changed;
  }

  /// Hesap bağlantısını kaldırır (§4.2); geçmiş oyunlar kalır.
  /// Sahibin kendi oyuncusunun bağlantısı koparılamaz ([selfUid]):
  /// kimlik tazeleme aynı kaydı geri bağlar. Kaldırıldıysa true.
  Future<bool> unlinkPlayer(PlayerRecord player, {String? selfUid}) async {
    if (player.isSelfOf(selfUid)) return false;
    final row = await _dao.getById(player.id);
    if (row != null && selfUid != null && row.linkedUid == selfUid) {
      return false;
    }
    if (row == null) return false;
    await _dao.updatePlayer(row.copyWith(
      linkedUid: const Value(null),
      linkedUsername: const Value(null),
      linkedCode: const Value(null),
    ));
    return true;
  }

  Future<void> updatePlayer(PlayerRecord player) async {
    final current = await _dao.getById(player.id);
    if (current == null) return;
    await _dao.updatePlayer(current.copyWith(
      firstName: normalizeSpaces(player.firstName),
      lastName: normalizeSpaces(player.lastName),
    ));
  }

  /// Oyuncuyu listeden kaldırır (arşiv). Sahibin kendi oyuncusu
  /// kaldırılamaz ([selfUid]): silinse bile kimlik tazeleme geri
  /// oluşturur, o yüzden seçenek yüzeylerde de gösterilmez.
  /// Kaldırıldıysa true.
  Future<bool> archive(PlayerRecord player, {String? selfUid}) async {
    if (player.isSelfOf(selfUid)) return false;
    if (selfUid != null) {
      // Bayat kayıt: satır sonradan sahibe bağlanmış olabilir.
      final row = await _dao.getById(player.id);
      if (row == null || row.linkedUid == selfUid) return false;
    }
    await _dao.archive(player.id);
    return true;
  }

  Future<bool> isDuplicate(String firstName, String lastName,
      {int? excludeId}) async {
    final key = normalizedNameKey(firstName, lastName);
    if (key.isEmpty) return false;
    final all = await _dao.getAllOnce();
    return all.any((existing) =>
        !existing.archived &&
        existing.id != excludeId &&
        normalizedNameKey(existing.firstName, existing.lastName) == key);
  }

  Future<List<PlayerRecord>> loadActiveOnce() async => (await _dao.getAllOnce())
      .where((player) => !player.archived)
      .map(_toRecord)
      .toList();

  static String normalizeSpaces(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String normalizedNameKey(String firstName, String lastName) {
    final normalized = normalizeSpaces('$firstName $lastName');
    return turkishLower(normalized);
  }

  static PlayerRecord _toRecord(Player player) => PlayerRecord(
        id: player.id,
        firstName: player.firstName,
        lastName: player.lastName,
        colorIndex: player.colorIndex,
        archived: player.archived,
        linkedUid: player.linkedUid,
        linkedUsername: player.linkedUsername,
        linkedCode: player.linkedCode,
      );
}

/// Ekran açılışında kimlik tazeleme: önce sahibin kendi oyuncusu
/// hesabına bağlanır (kurulumda bağlı işaretli görünür), sonra bağlı
/// oyuncuların kullanıcı adları canlı profilden güncellenir.
/// Hata yutulur; çevrimdışı/eski kayıtla ekran çalışmaya devam eder.
Future<void> refreshIdentityPlayers({
  required PlayerRepository repo,
  required ProfileService profiles,
  required String uid,
}) async {
  try {
    final own = await profiles.loadProfile(uid);
    if (own != null) await repo.ensureSelfPlayer(own);
  } catch (_) {
    // Profil yok/çevrimdışı: kendi oyuncusu sonraki açılışta bağlanır.
  }
  try {
    await repo.refreshLinkedUsernames(profiles.loadProfile,
        resolveByCode: profiles.resolveCode);
  } catch (_) {
    // Tazeleme best-effort; snapshot adlar gösterilmeye devam eder.
  }
}
