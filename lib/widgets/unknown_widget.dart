import 'package:flutter/widgets.dart';

import '../core/registry/widget_registry.dart';

/// Fallback widget for unknown types. Renders a placeholder message.
Widget buildUnknownWidget(DynamicBuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(8),
    child: Text(
      'Unknown widget: ${context.descriptor.type}',
      style: const TextStyle(color: Color(0xFF999999), fontSize: 14),
    ),
  );
}
