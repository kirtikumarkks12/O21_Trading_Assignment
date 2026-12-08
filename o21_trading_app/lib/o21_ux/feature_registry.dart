import 'feature_manifest.dart';
import 'feature_module.dart';

class O21FeatureRegistry {
  O21FeatureRegistry({required List<O21FeatureModule> modules})
    : modules = List.unmodifiable(modules) {
    final featureIds = descriptors.map((feature) => feature.id).toSet();
    if (featureIds.length != descriptors.length) {
      throw StateError('Feature descriptor ids must be unique.');
    }

    final routePatterns = this.modules
        .expand((module) => module.routes)
        .map((route) => route.pathPattern)
        .toList();
    if (routePatterns.toSet().length != routePatterns.length) {
      throw StateError('Feature route patterns must be unique.');
    }

    for (final descriptor in descriptors) {
      final hasRoute = this.modules
          .where((module) => module.descriptor?.id == descriptor.id)
          .expand((module) => module.routes)
          .any((route) => route.pathPattern == descriptor.routePath);
      if (!hasRoute) {
        throw StateError(
          'Feature ${descriptor.id} has no route for ${descriptor.routePath}.',
        );
      }
    }
  }

  final List<O21FeatureModule> modules;

  late final List<O21FeatureDescriptor> descriptors = List.unmodifiable(
    modules
        .map((module) => module.descriptor)
        .whereType<O21FeatureDescriptor>()
        .toList()
      ..sort((a, b) => a.navigationOrder.compareTo(b.navigationOrder)),
  );

  O21FeatureRouteMatch? matchRoute(Uri uri) {
    for (final module in modules) {
      for (final route in module.routes) {
        final pathParameters = route.parametersFor(uri);
        if (pathParameters != null) {
          return O21FeatureRouteMatch(
            module: module,
            route: route,
            pathParameters: pathParameters,
          );
        }
      }
    }
    return null;
  }
}
