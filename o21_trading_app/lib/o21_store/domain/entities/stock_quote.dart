import 'package:equatable/equatable.dart';

enum PriceDirection { up, down, unchanged }

class StockQuote extends Equatable {
  const StockQuote({
    required this.symbol,
    required this.lastPricePaise,
    required this.previousClosePaise,
    required this.previousTickPaise,
    required this.direction,
    required this.sequence,
    required this.updatedAt,
  });

  final String symbol;
  final int lastPricePaise;
  final int previousClosePaise;
  final int previousTickPaise;
  final PriceDirection direction;
  final int sequence;
  final DateTime updatedAt;

  int get changePaise => lastPricePaise - previousClosePaise;
  double get changePercent =>
      previousClosePaise == 0 ? 0 : changePaise * 100 / previousClosePaise;

  @override
  List<Object?> get props => [
    symbol,
    lastPricePaise,
    previousClosePaise,
    previousTickPaise,
    direction,
    sequence,
    updatedAt,
  ];
}
