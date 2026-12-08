import '../../feature_manifest.dart';
import '../../feature_module.dart';
import '../../manifest_ux/watchlist_feature_manifest.dart';
import 'watchlist_screen.dart';

class WatchlistFeatureModule implements O21FeatureModule {
  const WatchlistFeatureModule();

  @override
  O21FeatureDescriptor get descriptor => watchlistFeatureDescriptor;

  @override
  List<O21FeatureRoute> get routes => [
    O21FeatureRoute(
      pathPattern: watchlistFeatureDescriptor.routePath,
      builder: (_, _) => const WatchlistScreen(),
    ),
  ];
}
