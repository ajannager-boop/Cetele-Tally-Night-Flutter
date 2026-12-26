import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/meta_codec.dart';

void main() {
  group('MetaCodec', () {
    test('encodes entries as a semicolon separated key-value string', () {
      expect(
        MetaCodec.encode({'mode': 'SELECTABLE', 'tasks': 'one,two'}),
        'mode=SELECTABLE;tasks=one,two',
      );
      expect(MetaCodec.encode({}), isEmpty);
    });

    test('decodes empty values and the legacy empty object sentinel', () {
      expect(MetaCodec.decode(null), isEmpty);
      expect(MetaCodec.decode(''), isEmpty);
      expect(MetaCodec.decode('{}'), isEmpty);
    });

    test('splits at the first equals sign and keeps the last duplicate', () {
      expect(
        MetaCodec.decode('broken;=empty;key=old;key=new;value=a=b'),
        {'key': 'new', 'value': 'a=b'},
      );
    });
  });
}
