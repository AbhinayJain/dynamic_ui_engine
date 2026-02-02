import 'package:dynamic_ui_engine/dynamic_ui_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BindingEngine', () {
    late BindingEngine engine;

    setUp(() {
      engine = BindingEngine();
    });

    test('resolves single placeholder', () {
      final result = engine.resolve('Hello {{name}}', {'name': 'World'});
      expect(result, 'Hello World');
    });

    test('resolves nested key', () {
      final result = engine.resolve('Welcome {{user.name}}', {
        'user': {'name': 'Alice'},
      });
      expect(result, 'Welcome Alice');
    });

    test('uses missingKeyFallback for missing key', () {
      final e = BindingEngine(missingKeyFallback: '—');
      final result = e.resolve('Hello {{missing}}', {'other': 'x'});
      expect(result, 'Hello —');
    });

    test('resolveMap resolves string values in map', () {
      final data = {'value': 'Hi {{user}}', 'style': {'fontSize': 16}};
      final result = engine.resolveMap(data, {'user': 'Bob'});
      expect(result['value'], 'Hi Bob');
      expect(result['style'], {'fontSize': 16});
    });
  });
}
