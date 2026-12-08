import 'package:flutter/widgets.dart';

import 'feature_manifest.dart';

typedef O21FeaturePageBuilder =
    Widget Function(BuildContext context, Map<String, String> pathParameters);

/// A path pattern and the feature-owned page builder for that path.
class O21FeatureRoute {
  const O21FeatureRoute({required this.pathPattern, required this.builder});

  final String pathPattern;
  final O21FeaturePageBuilder builder;

  Map<String, String>? parametersFor(Uri uri) {
    final patternSegments = Uri.parse(pathPattern).pathSegments;
    final pathSegments = uri.pathSegments;
    if (patternSegments.length != pathSegments.length) return null;

    final parameters = <String, String>{};
    for (var index = 0; index < patternSegments.length; index++) {
      final patternSegment = patternSegments[index];
      final pathSegment = pathSegments[index];
      if (patternSegment.startsWith(':')) {
        final name = patternSegment.substring(1);
        if (pathSegment.isEmpty) return null;
        parameters[name] = pathSegment;
      } else if (patternSegment != pathSegment) {
        return null;
      }
    }
    return parameters;
  }
}

/// A feature module owns its route builders; its descriptor stays data-only.
abstract interface class O21FeatureModule {
  O21FeatureDescriptor? get descriptor;
  List<O21FeatureRoute> get routes;
}

class O21FeatureRouteMatch {
  const O21FeatureRouteMatch({
    required this.module,
    required this.route,
    required this.pathParameters,
  });

  final O21FeatureModule module;
  final O21FeatureRoute route;
  final Map<String, String> pathParameters;
}
