import 'package:equatable/equatable.dart';

enum OrderSide { buy, sell }

class Holding extends Equatable {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.averageCostPaise,
  });
  final String symbol;
  final int quantity;
  final int averageCostPaise;

  @override
  List<Object?> get props => [symbol, quantity, averageCostPaise];
}

class TradeOrder extends Equatable {
  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.notionalPaise,
    required this.createdAt,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int executionPricePaise;
  final int notionalPaise;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    symbol,
    side,
    quantity,
    executionPricePaise,
    notionalPaise,
    createdAt,
  ];
}

class Portfolio extends Equatable {
  const Portfolio({
    required this.availableBalancePaise,
    required this.holdings,
    required this.orders,
  });

  static const initialBalancePaise = 100000000; // ₹1,000,000.00

  final int availableBalancePaise;
  final List<Holding> holdings;
  final List<TradeOrder> orders;

  Holding? holdingFor(String symbol) {
    for (final holding in holdings) {
      if (holding.symbol == symbol) return holding;
    }
    return null;
  }

  @override
  List<Object?> get props => [availableBalancePaise, holdings, orders];
}
