/// Resolves {{key.path}} placeholders in strings using a binding context.
/// Missing keys: replaced with empty string (configurable later).
class BindingEngine {
  BindingEngine({this.missingKeyFallback = ''});

  /// Value to use when a binding key is not found. Default: empty string.
  final String missingKeyFallback;

  static final _placeholderPattern = RegExp(r'\{\{([^}]+)\}\}');

  /// Resolve all {{...}} placeholders in [value] using [context].
  /// Nested keys use dot notation (e.g. user.name).
  String resolve(String value, Map<String, dynamic>? context) {
    if (value.isEmpty) return value;
    if (context == null || context.isEmpty) {
      return value.replaceAllMapped(_placeholderPattern, (_) => missingKeyFallback);
    }
    return value.replaceAllMapped(_placeholderPattern, (match) {
      final key = match.group(1)?.trim() ?? '';
      return _getNested(context, key) ?? missingKeyFallback;
    });
  }

  /// Get a nested value by dot-separated key (e.g. "user.name"). Returns string for substitution.
  String? _getNested(Map<String, dynamic> map, String key) {
    final parts = key.split('.');
    dynamic current = map;
    for (final part in parts) {
      if (current is! Map) return null;
      current = current[part];
    }
    if (current == null) return null;
    if (current is String) return current;
    if (current is num || current is bool) return current.toString();
    return null; // Map/List: no string representation for placeholder
  }

  /// Resolve all string values in a [data] map (recursively for nested maps).
  /// Used to process widget [data] before building.
  Map<String, dynamic> resolveMap(Map<String, dynamic> data, Map<String, dynamic>? context) {
    final result = <String, dynamic>{};
    for (final entry in data.entries) {
      final value = entry.value;
      if (value is String) {
        result[entry.key] = resolve(value, context);
      } else if (value is Map<String, dynamic>) {
        result[entry.key] = resolveMap(value, context);
      } else {
        result[entry.key] = value;
      }
    }
    return result;
  }
}
