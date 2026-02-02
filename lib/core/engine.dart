import 'dart:convert';

import 'package:flutter/widgets.dart';

import 'bindings/binding_engine.dart';
import 'parser/json_parser.dart';
import 'registry/widget_registry.dart';
import '../interfaces/action_handler.dart';
import '../interfaces/state_adapter.dart';
import '../widgets/button_widget.dart';
import '../widgets/column_widget.dart';
import '../widgets/row_widget.dart';
import '../widgets/text_widget.dart';
import '../widgets/unknown_widget.dart';

/// Orchestrates parser, registry, bindings, and widget factory.
class DynamicUiEngine {
  DynamicUiEngine({
    WidgetRegistry? registry,
    BindingEngine? bindingEngine,
  })  : _registry = registry ?? WidgetRegistry(),
        _bindingEngine = bindingEngine ?? BindingEngine() {
    _registerBuiltIns();
  }

  final WidgetRegistry _registry;
  final BindingEngine _bindingEngine;

  void _registerBuiltIns() {
    _registry.register('text', buildTextWidget);
    _registry.register('button', buildButtonWidget);
    _registry.register('row', buildRowWidget);
    _registry.register('column', buildColumnWidget);
    _registry.register('unknown', buildUnknownWidget);
  }

  /// Build a widget tree from a parsed UI root. Used internally and for testing.
  Widget buildFromDescriptor({
    required WidgetDescriptor root,
    required ActionHandler actionHandler,
    Map<String, dynamic>? bindingContext,
    StateAdapter? stateAdapter,
  }) {
    return _build(root, actionHandler, bindingContext, stateAdapter);
  }

  Widget _build(
    WidgetDescriptor descriptor,
    ActionHandler actionHandler,
    Map<String, dynamic>? bindingContext,
    StateAdapter? stateAdapter,
  ) {
    final resolvedData = _bindingEngine.resolveMap(descriptor.data, bindingContext);
    final context = DynamicBuildContext(
      descriptor: descriptor,
      resolvedData: resolvedData,
      bindingContext: bindingContext,
      actionHandler: actionHandler,
      stateAdapter: stateAdapter,
      buildChild: (childDescriptor) =>
          _build(childDescriptor, actionHandler, bindingContext, stateAdapter),
    );
    final builder = _registry.get(descriptor.type);
    return builder(context);
  }

  /// Parse JSON map and build widget tree. Supports [schemaVersion] and [ui] wrapper.
  Widget buildFromMap(
    Map<String, dynamic> json, {
    required ActionHandler actionHandler,
    Map<String, dynamic>? bindingContext,
    StateAdapter? stateAdapter,
  }) {
    final parsed = JsonParser().parseMap(json);
    return buildFromDescriptor(
      root: parsed.root,
      actionHandler: actionHandler,
      bindingContext: bindingContext,
      stateAdapter: stateAdapter,
    );
  }

  /// Parse JSON string and build widget tree.
  Widget buildFromString(
    String jsonString, {
    required ActionHandler actionHandler,
    Map<String, dynamic>? bindingContext,
    StateAdapter? stateAdapter,
  }) {
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>?;
    if (decoded == null) {
      throw JsonParserException('Root JSON must be an object');
    }
    return buildFromMap(
      decoded,
      actionHandler: actionHandler,
      bindingContext: bindingContext,
      stateAdapter: stateAdapter,
    );
  }

  /// Access the registry for custom widget registration.
  WidgetRegistry get registry => _registry;
}
