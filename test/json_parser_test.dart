import 'package:dynamic_ui_engine/dynamic_ui_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JsonParser', () {
    late JsonParser parser;

    setUp(() {
      parser = JsonParser();
    });

    test('parses root with type and children', () {
      final parsed = parser.parseMap({
        'type': 'column',
        'children': [
          {'type': 'text', 'data': {'value': 'Hello'}},
        ],
      });
      expect(parsed.root.type, 'column');
      expect(parsed.root.children.length, 1);
      expect(parsed.root.children[0].type, 'text');
      expect(parsed.root.children[0].data['value'], 'Hello');
    });

    test('parses schemaVersion and ui wrapper', () {
      final parsed = parser.parseMap({
        'schemaVersion': '1.0',
        'ui': {'type': 'row', 'children': []},
      });
      expect(parsed.schemaVersion, '1.0');
      expect(parsed.root.type, 'row');
    });

    test('throws on missing type', () {
      expect(
        () => parser.parseMap({'data': {}}),
        throwsA(isA<JsonParserException>()),
      );
    });

    test('throws on unsupported schemaVersion when provided', () {
      expect(
        () => parser.parseMap({'schemaVersion': '99.0', 'ui': {'type': 'column', 'children': []}}),
        throwsA(isA<JsonParserException>()),
      );
    });
  });
}
