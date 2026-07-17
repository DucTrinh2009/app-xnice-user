import 'package:flutter/material.dart';

import 'app_logger.dart';

/// Logs route push/pop/replace for QA walkthrough.
class AppNavObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _log('PUSH', route, previousRoute);
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _log('POP', route, previousRoute);
    super.didPop(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute != null || oldRoute != null) {
      AppLogger.instance.log(
        'NAV',
        'REPLACE ${oldRoute?.settings.name ?? oldRoute?.settings.toString()}'
        ' → ${newRoute?.settings.name ?? newRoute?.settings.toString()}',
      );
    }
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }

  void _log(String action, Route<dynamic> route, Route<dynamic>? previousRoute) {
    final name = route.settings.name ?? route.settings.toString();
    final from = previousRoute?.settings.name ?? previousRoute?.settings.toString();
    AppLogger.instance.log(
      'NAV',
      '$action → $name${from != null ? ' (from $from)' : ''}',
    );
  }
}
