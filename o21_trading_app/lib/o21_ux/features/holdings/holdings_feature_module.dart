import '../../feature_manifest.dart';
import '../../feature_module.dart';
import '../../manifest_ux/holdings_feature_manifest.dart';
import 'holdings_screen.dart';

class HoldingsFeatureModule implements O21FeatureModule {
  const HoldingsFeatureModule();

  @override
  O21FeatureDescriptor get descriptor => holdingsFeatureDescriptor;

  @override
  List<O21FeatureRoute> get routes => [
    O21FeatureRoute(
      pathPattern: holdingsFeatureDescriptor.routePath,
      builder: (_, _) => const HoldingsScreen(),
    ),
  ];
}
