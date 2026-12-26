class PlayerRecord {
  const PlayerRecord({
    required this.id,
    required this.firstName,
    this.lastName = '',
    this.colorIndex = 0,
    this.archived = false,
  });

  final int id;
  final String firstName;
  final String lastName;
  final int colorIndex;
  final bool archived;

  String get fullName => [firstName, lastName].where((part) => part.trim().isNotEmpty).join(' ');

  String get initials => [firstName, lastName]
      .where((part) => part.trim().isNotEmpty)
      .map((part) => String.fromCharCode(part.runes.first).toUpperCase())
      .join()
      .ifEmpty('?');
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
