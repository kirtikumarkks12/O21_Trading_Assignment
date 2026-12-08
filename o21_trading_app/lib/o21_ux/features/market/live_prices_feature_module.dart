import '../../feature_manifest.dart';
import '../../feature_module.dart';
import '../../manifest_ux/live_prices_feature_manifest.dart';
import 'live_prices_screen.dart';

class LivePricesFeatureModule implements O21FeatureModule {
  const LivePricesFeatureModule();

  @override
  O21FeatureDescriptor get descriptor => livePricesFeatureDescriptor;

  @override
  List<O21FeatureRoute> get routes => [
    O21FeatureRoute(
      pathPattern: livePricesFeatureDescriptor.routePath,
      builder: (_, _) => const LivePricesScreen(),
    ),
  ];
}
