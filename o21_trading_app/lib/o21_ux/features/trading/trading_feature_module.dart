import 'package:flutter/material.dart';

import '../../feature_manifest.dart';
import '../../feature_module.dart';
import 'trade_ticket_sheet.dart';

class TradingFeatureModule implements O21FeatureModule {
  const TradingFeatureModule();

  static const _tradeRoute = O21FeatureRoute(
    pathPattern: '/trade/:symbol',
    builder: _buildTradePage,
  );

  @override
  O21FeatureDescriptor? get descriptor => null;

  @override
  List<O21FeatureRoute> get routes => const [_tradeRoute];

  static Widget _buildTradePage(
    BuildContext context,
    Map<String, String> pathParameters,
  ) {
    final symbol = pathParameters['symbol']!.toUpperCase();
    return Scaffold(
      appBar: AppBar(title: Text('Trade $symbol')),
      body: TradeTicketSheet(symbol: symbol),
    );
  }
}
