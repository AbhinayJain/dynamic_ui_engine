/// Action types supported by the Dynamic UI Engine.
enum ActionType {
  /// Navigate to a named route with optional arguments.
  navigate,

  /// Perform an HTTP API call and optionally bind result to state.
  apiCall,

  /// Execute a group of actions (sequential or parallel).
  actionGroup,
}

/// Execution mode for [ActionType.actionGroup].
enum ActionExecutionMode {
  /// Run actions one after another.
  sequential,

  /// Run all actions simultaneously.
  parallel,
}

/// HTTP methods for API actions.
enum ApiMethod {
  get,
  post,
  put,
  delete,
}

/// Represents a single dynamic action (navigate, api_call, or action_group).
class DynamicAction {
  const DynamicAction._({
    required this.type,
    this.route,
    this.arguments,
    this.url,
    this.method = ApiMethod.get,
    this.headers,
    this.body,
    this.bindTo,
    this.executionMode = ActionExecutionMode.sequential,
    this.actions = const [],
  });

  final ActionType type;
  final String? route;
  final Map<String, dynamic>? arguments;
  final String? url;
  final ApiMethod method;
  final Map<String, String>? headers;
  final dynamic body;
  final String? bindTo;
  final ActionExecutionMode executionMode;
  final List<DynamicAction> actions;

  /// Create a navigate action.
  factory DynamicAction.navigate({
    required String route,
    Map<String, dynamic>? arguments,
  }) {
    return DynamicAction._(
      type: ActionType.navigate,
      route: route,
      arguments: arguments,
    );
  }

  /// Create an API call action.
  factory DynamicAction.apiCall({
    required String url,
    ApiMethod method = ApiMethod.get,
    Map<String, String>? headers,
    dynamic body,
    String? bindTo,
  }) {
    return DynamicAction._(
      type: ActionType.apiCall,
      url: url,
      method: method,
      headers: headers,
      body: body,
      bindTo: bindTo,
    );
  }

  /// Create an action group (sequential or parallel).
  factory DynamicAction.actionGroup({
    required ActionExecutionMode executionMode,
    required List<DynamicAction> actions,
  }) {
    return DynamicAction._(
      type: ActionType.actionGroup,
      executionMode: executionMode,
      actions: actions,
    );
  }
}

/// Implemented by the application to handle navigation, API calls, and state updates.
/// The core engine is state-management agnostic; the app provides this handler.
abstract class ActionHandler {
  /// Handle a single dynamic action (navigate, api_call, or action_group).
  /// For [ActionType.actionGroup], the [ActionEngine] will invoke this with
  /// individual actions; the handler only needs to handle single actions.
  Future<void> handle(DynamicAction action);
}
