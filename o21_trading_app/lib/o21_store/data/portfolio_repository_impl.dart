import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/portfolio.dart';
import '../domain/repositories/portfolio_repository.dart';

class PortfolioRepositoryImpl implements PortfolioRepository {
  PortfolioRepositoryImpl(this._preferences);
  final SharedPreferences _preferences;
  static const _storageKey = 'o21.portfolio.v1';

  @override
  Future<Portfolio> load() async {
    final raw = _preferences.getString(_storageKey);
    if (raw == null) {
      const initial = Portfolio(
        availableBalancePaise: Portfolio.initialBalancePaise,
        holdings: [],
        orders: [],
      );
      await save(initial);
      return initial;
    }
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return Portfolio(
      availableBalancePaise: (data['balancePaise'] as num).toInt(),
      holdings: (data['holdings'] as List<dynamic>).map((value) {
        final row = value as Map<String, dynamic>;
        return Holding(
          symbol: row['symbol'] as String,
          quantity: (row['quantity'] as num).toInt(),
          averageCostPaise: (row['averageCostPaise'] as num).toInt(),
        );
      }).toList(),
      orders: (data['orders'] as List<dynamic>).map((value) {
        final row = value as Map<String, dynamic>;
        return TradeOrder(
          id: row['id'] as String,
          symbol: row['symbol'] as String,
          side: OrderSide.values.byName(row['side'] as String),
          quantity: (row['quantity'] as num).toInt(),
          executionPricePaise: (row['executionPricePaise'] as num).toInt(),
          notionalPaise: (row['notionalPaise'] as num).toInt(),
          createdAt: DateTime.parse(row['createdAt'] as String),
        );
      }).toList(),
    );
  }

  @override
  Future<void> save(Portfolio portfolio) async {
    final payload = {
      'version': 1,
      'balancePaise': portfolio.availableBalancePaise,
      'holdings': portfolio.holdings
          .map(
            (holding) => {
              'symbol': holding.symbol,
              'quantity': holding.quantity,
              'averageCostPaise': holding.averageCostPaise,
            },
          )
          .toList(),
      'orders': portfolio.orders
          .map(
            (order) => {
              'id': order.id,
              'symbol': order.symbol,
              'side': order.side.name,
              'quantity': order.quantity,
              'executionPricePaise': order.executionPricePaise,
              'notionalPaise': order.notionalPaise,
              'createdAt': order.createdAt.toIso8601String(),
            },
          )
          .toList(),
    };
    final committed = await _preferences.setString(
      _storageKey,
      jsonEncode(payload),
    );
    if (!committed) throw StateError('Portfolio could not be persisted.');
  }
}
