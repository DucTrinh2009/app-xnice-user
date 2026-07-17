import 'package:flutter/material.dart';

import '../logging/app_logger.dart';

/// Logs when a screen is first built (QA walkthrough).
class LogScreen extends StatefulWidget {
  const LogScreen({
    super.key,
    required this.name,
    required this.child,
    this.extra,
  });

  final String name;
  final Widget child;
  final String? extra;

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  @override
  void initState() {
    super.initState();
    final suffix = widget.extra != null ? ' (${widget.extra})' : '';
    AppLogger.instance.log('SCREEN', 'Open ${widget.name}$suffix');
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
