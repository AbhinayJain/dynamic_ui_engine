/// Dynamic UI Engine for Flutter – JSON-driven UI at runtime.
///
/// Render Flutter widgets from JSON configurations. Supports server-driven UI,
/// navigation, API calls (sequential/parallel), and data binding. State-management
/// agnostic; use optional adapters (GetX, Bloc, Riverpod) for integration.
library dynamic_ui_engine;

import 'package:flutter/widgets.dart';

import 'core/engine.dart';
import 'interfaces/action_handler.dart';
import 'interfaces/state_adapter.dart';

export 'core/engine.dart';
export 'core/parser/json_parser.dart';
export 'core/registry/widget_registry.dart';
export 'core/bindings/binding_engine.dart';
export 'core/actions/action_engine.dart';
export 'interfaces/action_handler.dart';
export 'interfaces/state_adapter.dart';

/// Default engine instance used by [DynamicWidgetBuilder.build].
final _defaultEngine = DynamicUiEngine();

/// Public API: build a Flutter widget tree from JSON.
class DynamicWidgetBuilder {
  DynamicWidgetBuilder._();

  /// Build a widget from a JSON map. Supports [schemaVersion] and [ui] wrapper.
  static Widget build(
    Map<String, dynamic> json, {
    required ActionHandler actionHandler,
    StateAdapter? stateAdapter,
    Map<String, dynamic>? bindingContext,
    DynamicUiEngine? engine,
  }) {
    final e = engine ?? _defaultEngine;
    return e.buildFromMap(
      json,
      actionHandler: actionHandler,
      bindingContext: bindingContext,
      stateAdapter: stateAdapter,
    );
  }

  /// Build a widget from a JSON string.
  static Widget buildFromString(
    String jsonString, {
    required ActionHandler actionHandler,
    StateAdapter? stateAdapter,
    Map<String, dynamic>? bindingContext,
    DynamicUiEngine? engine,
  }) {
    final e = engine ?? _defaultEngine;
    return e.buildFromString(
      jsonString,
      actionHandler: actionHandler,
      bindingContext: bindingContext,
      stateAdapter: stateAdapter,
    );
  }
}
