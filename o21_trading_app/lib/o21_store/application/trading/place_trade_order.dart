import '../../domain/entities/portfolio.dart';
import '../../domain/repositories/portfolio_repository.dart';

class TradeValidationException implements Exception {
  const TradeValidationException(this.message);
  final String message;
  @override
  String toString() => message;
}

class PlaceTradeOrder {
  const PlaceTradeOrder(this._repository);
  final PortfolioRepository _repository;
  static const _maxInt = 0x7fffffffffffffff;

  Future<(Portfolio, TradeOrder)> call({
    required String symbol,
    required OrderSide side,
    required int quantity,
    required int executionPricePaise,
  }) async {
    if (symbol.trim().isEmpty) {
      throw const TradeValidationException('Select a stock to trade.');
    }
    if (quantity <= 0) {
      throw const TradeValidationException(
        'Quantity must be a positive whole number.',
      );
    }
    if (executionPricePaise <= 0) {
      throw const TradeValidationException(
        'A valid live price is not available.',
      );
    }
    if (quantity > _maxInt ~/ executionPricePaise) {
      throw const TradeValidationException(
        'Order value is too large. Reduce the quantity.',
      );
    }
    final notional = quantity * executionPricePaise;
    final current = await _repository.load();
    final holdings = [...current.holdings];
    var balance = current.availableBalancePaise;
    final existingIndex = holdings.indexWhere(
      (holding) => holding.symbol == symbol,
    );
    final existing = existingIndex < 0 ? null : holdings[existingIndex];

    if (side == OrderSide.buy) {
      if (notional > balance) {
        throw TradeValidationException(
          'Order value ${_format(notional)} exceeds available balance ${_format(balance)}.',
        );
      }
      balance -= notional;
      final oldQuantity = existing?.quantity ?? 0;
      final newQuantity = oldQuantity + quantity;
      final oldCost = oldQuantity * (existing?.averageCostPaise ?? 0);
      final totalCost = oldCost + notional;
      final avgCost = (totalCost + newQuantity ~/ 2) ~/ newQuantity;
      final holding = Holding(
        symbol: symbol,
        quantity: newQuantity,
        averageCostPaise: avgCost,
      );
      if (existingIndex < 0) {
        holdings.add(holding);
      } else {
        holdings[existingIndex] = holding;
      }
    } else {
      if (existing == null || quantity > existing.quantity) {
        final held = existing?.quantity ?? 0;
        throw TradeValidationException(
          'You can sell up to $held shares of $symbol.',
        );
      }
      if (notional > _maxInt - balance) {
        throw const TradeValidationException(
          'Sell proceeds exceed the supported wallet limit.',
        );
      }
      balance += notional;
      if (quantity == existing.quantity) {
        holdings.removeAt(existingIndex);
      } else {
        holdings[existingIndex] = Holding(
          symbol: symbol,
          quantity: existing.quantity - quantity,
          averageCostPaise: existing.averageCostPaise,
        );
      }
    }

    final order = TradeOrder(
      id: '${DateTime.now().microsecondsSinceEpoch}-$symbol-${side.name}',
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPricePaise: executionPricePaise,
      notionalPaise: notional,
      createdAt: DateTime.now(),
    );
    final updated = Portfolio(
      availableBalancePaise: balance,
      holdings: holdings,
      orders: [order, ...current.orders],
    );
    await _repository.save(updated);
    return (updated, order);
  }

  String _format(int paise) =>
      '₹${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';
}
