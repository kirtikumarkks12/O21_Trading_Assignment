import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'o21_store/app_dependencies.dart';
import 'o21_store/market_data_bloc/market_data_bloc.dart';
import 'o21_store/trading_bloc/trading_bloc.dart';
import 'o21_store/watchlist_bloc/watchlist_bloc.dart';
import 'o21_ux/app_router.dart';
import 'o21_ux/default_feature_modules.dart';
import 'o21_ux/feature_registry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final dependencies = O21AppDependencies(preferences);
  final registry = O21FeatureRegistry(modules: O21DefaultFeatureModules.all);
  runApp(
    RepositoryProvider.value(
      value: dependencies,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<MarketDataBloc>.value(
            value: dependencies.marketDataBloc,
          ),
          BlocProvider<TradingBloc>.value(value: dependencies.tradingBloc),
          BlocProvider<WatchlistBloc>.value(value: dependencies.watchlistBloc),
        ],
        child: O21TradingApp(registry: registry),
      ),
    ),
  );
}

class O21TradingApp extends StatelessWidget {
  const O21TradingApp({super.key, required this.registry});

  final O21FeatureRegistry registry;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'O21 Markets',
    debugShowCheckedModeBanner: false,
    onGenerateRoute: (settings) =>
        O21AppRouter.generateRoute(settings, registry: registry),
    onGenerateInitialRoutes: (initialRoute) => [
      O21AppRouter.generateRoute(
        RouteSettings(name: initialRoute),
        registry: registry,
      ),
    ],
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF174D3A)),
      scaffoldBackgroundColor: const Color(0xFFF7F9FC),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF14231D),
        surfaceTintColor: Colors.transparent,
      ),
      useMaterial3: true,
    ),
  );
}
