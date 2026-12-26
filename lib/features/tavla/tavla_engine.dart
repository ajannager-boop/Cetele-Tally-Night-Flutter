/// Pure point and rules helpers for Tavla.
class TavlaRules {
  const TavlaRules(
      {required this.cube, required this.katmerli, required this.crawford});
  final bool cube, katmerli, crawford;
}

class TavlaPoints {
  const TavlaPoints({this.normal = 1, this.mars = 2, this.katmerli = 3});
  final int normal, mars, katmerli;
}

class TavlaEngine {
  TavlaEngine._();
  static const typeNormal = 'normal';
  static const typeMars = 'mars';
  static const typeKatmerli = 'katmerli';
  static const typeDrop = 'drop';
  static const types = [typeNormal, typeMars, typeKatmerli, typeDrop];
  static const cubeValues = [1, 2, 4, 8, 16, 32, 64];
  static const presetTraditional = 'traditional';
  static const presetModern = 'modern';
  static const presetCustom = 'custom';
  static const traditional =
      TavlaRules(cube: false, katmerli: false, crawford: false);
  static const modern = TavlaRules(cube: true, katmerli: true, crawford: true);

  static TavlaRules? rulesForPreset(String preset) => switch (preset) {
        presetTraditional => traditional,
        presetModern => modern,
        _ => null
      };
  static String presetForRules(TavlaRules rules) =>
      rules.cube == traditional.cube &&
              rules.katmerli == traditional.katmerli &&
              rules.crawford == traditional.crawford
          ? presetTraditional
          : rules.cube == modern.cube &&
                  rules.katmerli == modern.katmerli &&
                  rules.crawford == modern.crawford
              ? presetModern
              : presetCustom;
  static TavlaRules rulesFromConfig(Map<String, String> config) => TavlaRules(
      cube: (config['cube'] ?? 'on') == 'on',
      katmerli: (config['katmerli'] ?? 'on') == 'on',
      crawford: (config['crawford'] ?? 'on') == 'on');
  static TavlaPoints pointsFromConfig(Map<String, String> config) {
    int read(String key, int fallback) =>
        (int.tryParse(config[key] ?? '') ?? fallback).clamp(0, 20).toInt();
    return TavlaPoints(
        normal: read('tavlaNormalPoints', 1),
        mars: read('tavlaMarsPoints', 2),
        katmerli: read('tavlaKatmerliPoints', 3));
  }

  static int pointsFor(String type, int cube,
      [TavlaPoints points = const TavlaPoints()]) {
    if (!types.contains(type)) {
      throw ArgumentError.value(type, 'type', 'Unknown Tavla game type');
    }
    if (!cubeValues.contains(cube)) {
      throw ArgumentError.value(cube, 'cube', 'Invalid doubling cube');
    }
    final base = switch (type) {
      typeMars => points.mars,
      typeKatmerli => points.katmerli,
      _ => points.normal
    };
    return base.clamp(0, 20).toInt() * cube;
  }
}
