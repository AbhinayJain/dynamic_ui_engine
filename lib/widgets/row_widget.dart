import 'package:flutter/widgets.dart';

import '../core/registry/widget_registry.dart';

/// Builds a Flutter [Row] from descriptor with [children] (array of widget descriptors).
Widget buildRowWidget(DynamicBuildContext context) {
  final children = context.descriptor.children
      .map((d) => context.buildChild(d))
      .toList();
  return Row(children: children);
}
