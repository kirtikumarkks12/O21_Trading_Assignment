import 'feature_module.dart';
import 'features/holdings/holdings_feature_module.dart';
import 'features/market/live_prices_feature_module.dart';
import 'features/trading/trading_feature_module.dart';
import 'features/watchlists/watchlist_feature_module.dart';

/// Explicit app-level feature composition. Add or remove modules here.
abstract final class O21DefaultFeatureModules {
  static const List<O21FeatureModule> all = [
    LivePricesFeatureModule(),
    WatchlistFeatureModule(),
    HoldingsFeatureModule(),
    TradingFeatureModule(),
  ];
}
