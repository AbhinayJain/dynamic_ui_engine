import 'dart:convert';

/// Descriptor for a single widget node in the JSON tree.
class WidgetDescriptor {
  const WidgetDescriptor({
    required this.type,
    this.data = const {},
    this.children = const [],
  });

  final String type;
  final Map<String, dynamic> data;
  final List<WidgetDescriptor> children;

  @override
  String toString() => 'WidgetDescriptor(type: $type, data: $data, children: ${children.length})';
}

/// Result of parsing root JSON (may include schemaVersion and ui wrapper).
class ParsedUi {
  const ParsedUi({
    this.schemaVersion,
    required this.root,
  });

  final String? schemaVersion;
  final WidgetDescriptor root;
}

/// Supported schema versions. If [schemaVersion] is present in JSON and not in
/// this list, [JsonParser.parseMap] throws [JsonParserException].
const List<String> supportedSchemaVersions = ['1.0'];

/// Parses JSON into a tree of [WidgetDescriptor]. Supports optional
/// [schemaVersion] and [ui] wrapper. Normalizes to [children] for layout nodes.
/// Validates [schemaVersion] when present; backward compatibility within major version.
class JsonParser {
  JsonParser({this.supportedVersions = supportedSchemaVersions});

  /// Schema versions accepted when [schemaVersion] is present in JSON.
  final List<String> supportedVersions;

  /// Parse from a JSON string. Throws on invalid JSON or missing [type].
  ParsedUi parseString(String jsonString) {
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>?;
    if (decoded == null) {
      throw JsonParserException('Root JSON must be an object');
    }
    return parseMap(decoded);
  }

  /// Parse from a decoded map. Throws [JsonParserException] on invalid structure.
  /// When [schemaVersion] is present, it must be in [supportedVersions].
  ParsedUi parseMap(Map<String, dynamic> json) {
    String? schemaVersion = json['schemaVersion'] as String?;
    if (schemaVersion != null &&
        schemaVersion.isNotEmpty &&
        !supportedVersions.contains(schemaVersion)) {
      throw JsonParserException(
        'Unsupported schemaVersion: "$schemaVersion". Supported: $supportedVersions',
      );
    }

    final rootMap = json['ui'] as Map<String, dynamic>? ?? json;

    WidgetDescriptor root = _parseNode(rootMap);
    return ParsedUi(schemaVersion: schemaVersion, root: root);
  }

  WidgetDescriptor _parseNode(Map<String, dynamic> node) {
    final type = node['type'];
    if (type == null || type is! String) {
      throw JsonParserException('Each widget must have a string "type"');
    }

    final data = node['data'] as Map<String, dynamic>? ?? {};
    final childrenRaw = node['children'] as List<dynamic>? ?? [];
    final children = childrenRaw
        .map((e) {
          if (e is! Map<String, dynamic>) return null;
          return _parseNode(e);
        })
        .whereType<WidgetDescriptor>()
        .toList();

    return WidgetDescriptor(type: type, data: Map<String, dynamic>.from(data), children: children);
  }
}

class JsonParserException implements Exception {
  JsonParserException(this.message);
  final String message;
  @override
  String toString() => 'JsonParserException: $message';
}
