import 'package:flutter/widgets.dart';

import '../../core/parser/json_parser.dart';
import '../../interfaces/action_handler.dart';
import '../../interfaces/state_adapter.dart';

/// Context passed to every widget builder: descriptor, resolved data, binding context, and handler.
class DynamicBuildContext {
  const DynamicBuildContext({
    required this.descriptor,
    this.resolvedData = const {},
    this.bindingContext,
    required this.actionHandler,
    this.stateAdapter,
    required this.buildChild,
  });

  final WidgetDescriptor descriptor;

  /// Widget [data] with all {{...}} placeholders resolved. Use this in builders.
  final Map<String, dynamic> resolvedData;

  final Map<String, dynamic>? bindingContext;
  final ActionHandler actionHandler;
  final StateAdapter? stateAdapter;

  /// Build a child widget by descriptor (used by Row/Column and future parents).
  final Widget Function(WidgetDescriptor descriptor) buildChild;
}

/// Signature for a widget builder: given context, return a Flutter Widget.
typedef WidgetBuilder = Widget Function(DynamicBuildContext context);

/// Registry mapping widget [type] string to a [WidgetBuilder].
/// Supports default (unknown) builder for graceful fallback.
class WidgetRegistry {
  WidgetRegistry() {
    _builders = <String, WidgetBuilder>{};
  }

  late final Map<String, WidgetBuilder> _builders;

  /// Register a builder for [type]. Overwrites existing.
  void register(String type, WidgetBuilder builder) {
    _builders[type] = builder;
  }

  /// Get the builder for [type], or the default (unknown) builder if not found.
  WidgetBuilder get(String type) {
    return _builders[type] ?? _builders['unknown'] ?? _defaultUnknownBuilder;
  }

  static Widget _defaultUnknownBuilder(DynamicBuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        'Unknown widget: ${context.descriptor.type}',
        style: const TextStyle(color: Color(0xFF999999), fontSize: 14),
      ),
    );
  }
}
