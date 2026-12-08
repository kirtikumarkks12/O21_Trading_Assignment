class Stock {
  const Stock({
    required this.symbol,
    required this.name,
    required this.lastPricePaise,
    required this.previousClosePaise,
  });

  final String symbol;
  final String name;
  final int lastPricePaise;
  final int previousClosePaise;

  int get changePaise => lastPricePaise - previousClosePaise;

  double get changePercent =>
      previousClosePaise == 0 ? 0 : changePaise * 100 / previousClosePaise;
}
