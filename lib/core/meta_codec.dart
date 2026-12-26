/// Encodes the legacy key=value;key=value metadata format used by game
/// configs, round metadata, and backups.
abstract final class MetaCodec {
  static String encode(Map<String, String> values) => values.entries
      .map((entry) => '${entry.key}=${entry.value}')
      .join(';');

  static Map<String, String> decode(String? raw) {
    if (raw == null || raw.isEmpty || raw == '{}') return <String, String>{};

    final result = <String, String>{};
    for (final part in raw.split(';')) {
      final separator = part.indexOf('=');
      if (separator <= 0) continue;
      result[part.substring(0, separator)] = part.substring(separator + 1);
    }
    return result;
  }
}
