import 'package:flutter/widgets.dart';

import '../core/registry/widget_registry.dart';

/// Builds a Flutter [Column] from descriptor with [children] (array of widget descriptors).
Widget buildColumnWidget(DynamicBuildContext context) {
  final children = context.descriptor.children
      .map((d) => context.buildChild(d))
      .toList();
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: children,
  );
}
