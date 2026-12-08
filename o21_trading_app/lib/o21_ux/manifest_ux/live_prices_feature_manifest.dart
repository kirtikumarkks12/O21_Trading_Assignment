import 'package:flutter/material.dart';

import '../feature_manifest.dart';

const livePricesFeatureDescriptor = O21FeatureDescriptor(
  id: 'live_prices',
  routePath: '/market',
  title: 'Market',
  icon: Icons.show_chart,
  selectedIcon: Icons.candlestick_chart,
  navigationOrder: 10,
);
