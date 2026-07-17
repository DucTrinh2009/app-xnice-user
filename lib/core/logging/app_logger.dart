import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../constants/api_constants.dart';

/// File logger for QA on device. Log file lives in app Documents directory.
class AppLogger {
  AppLogger._();

  static final AppLogger instance = AppLogger._();

  static const fileName = 'onice_user_app.log';

  final _timestamp = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
  IOSink? _sink;
  String? logFilePath;

  Future<void> init() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      logFilePath = file.path;

      await file.writeAsString(
        '\n\n========== SESSION ${DateTime.now().toIso8601String()} ==========\n',
        mode: FileMode.append,
      );
      _sink = file.openWrite(mode: FileMode.append);

      await log('APP', 'Logger ready');
      await log('APP', 'Log file: ${file.path}');
      await log('APP', 'API base: $kApiBaseUrl');
    } catch (error, stack) {
      debugPrint('AppLogger init failed: $error\n$stack');
    }
  }

  Future<void> log(String tag, String message) async {
    final line = '${_timestamp.format(DateTime.now())} [$tag] $message';
    debugPrint(line);
    try {
      _sink?.writeln(line);
      await _sink?.flush();
    } catch (_) {}
  }

  Future<void> logError(String tag, Object error, [StackTrace? stack]) async {
    await log(tag, 'ERROR: $error');
    if (stack != null) {
      for (final frame in stack.toString().split('\n').take(12)) {
        await log(tag, '  $frame');
      }
    }
  }

  String truncate(String? value, {int max = 400}) {
    if (value == null) return '';
    final normalized = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.length <= max) return normalized;
    return '${normalized.substring(0, max)}…';
  }
}
