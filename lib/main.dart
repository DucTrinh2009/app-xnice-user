import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/i18n/app_localizations.dart';
import 'core/logging/app_logger.dart';
import 'core/providers/locale_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLogger.instance.init();

  FlutterError.onError = (details) {
    AppLogger.instance.logError(
      'FLUTTER',
      details.exception,
      details.stack,
    );
    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.instance.logError('PLATFORM', error, stack);
    return true;
  };

  AppLogger.instance.log('APP', 'main() → runApp');
  runApp(const ProviderScope(child: OnNiceUserApp()));
}

class OnNiceUserApp extends ConsumerStatefulWidget {
  const OnNiceUserApp({super.key});

  @override
  ConsumerState<OnNiceUserApp> createState() => _OnNiceUserAppState();
}

class _OnNiceUserAppState extends ConsumerState<OnNiceUserApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      AppLogger.instance.log('AUTH', 'initialize() start');
      await ref.read(authProvider.notifier).initialize();
      AppLogger.instance.log('AUTH', 'initialize() done');
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(localeProvider, (previous, next) {
      next.when(
        loading: () => AppLogger.instance.log('LOCALE', 'loading…'),
        error: (error, stack) =>
            AppLogger.instance.logError('LOCALE', error, stack),
        data: (locale) =>
            AppLogger.instance.log('LOCALE', 'ready lang=${locale.languageCode}'),
      );
    });

    final localeAsync = ref.watch(localeProvider);

    return localeAsync.when(
      loading: () => MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) {
        AppLogger.instance.logError('APP', error, stack);
        return MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: Center(child: Text('Error: $error'))),
        );
      },
      data: (locale) => MaterialApp.router(
          title: 'OnNice',
          theme: AppTheme.light(),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: AppRouter.router,
      ),
    );
  }
}
