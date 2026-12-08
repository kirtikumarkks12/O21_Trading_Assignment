import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'feature_registry.dart';

abstract final class AppRoutePaths {
  static const market = '/market';
  static const trade = '/trade';

  static String tradeFor(String symbol) =>
      '$trade/${Uri.encodeComponent(symbol)}';
}

abstract final class O21AppRouter {
  static Route<dynamic> generateRoute(
    RouteSettings settings, {
    required O21FeatureRegistry registry,
  }) {
    final uri = Uri.tryParse(settings.name ?? AppRoutePaths.market);
    if (uri == null) return _unknownRoute(settings.name);

    final location = uri.path == '/' ? Uri(path: AppRoutePaths.market) : uri;
    final match = registry.matchRoute(location);
    if (match == null) return _unknownRoute(settings.name);

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) {
        final page = match.route.builder(context, match.pathParameters);
        final descriptor = match.module.descriptor;
        if (descriptor == null) return page;
        return O21AppShell(
          registry: registry,
          activeFeature: descriptor,
          child: page,
        );
      },
    );
  }

  static Route<dynamic> _unknownRoute(String? path) => MaterialPageRoute<void>(
    builder: (context) => Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No page is registered for ${path ?? 'this path'}.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutePaths.market, (_) => false),
              child: const Text('Go to market'),
            ),
          ],
        ),
      ),
    ),
  );
}
