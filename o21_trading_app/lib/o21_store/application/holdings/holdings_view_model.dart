import '../../domain/entities/portfolio.dart';
import '../../domain/entities/stock_quote.dart';

enum HoldingsSortField { pnl, symbol, currentValue }

enum SortDirection { ascending, descending }

class HoldingPerformance {
  const HoldingPerformance({
    required this.holding,
    required this.lastPricePaise,
    required this.investedPaise,
    required this.currentValuePaise,
    required this.pnlPaise,
    required this.pnlPercent,
  });

  final Holding holding;
  final int lastPricePaise;
  final int investedPaise;
  final int currentValuePaise;
  final int pnlPaise;
  final double pnlPercent;
}

class PortfolioPerformance {
  const PortfolioPerformance({
    required this.investedPaise,
    required this.currentValuePaise,
    required this.pnlPaise,
    required this.pnlPercent,
    required this.positions,
  });

  final int investedPaise;
  final int currentValuePaise;
  final int pnlPaise;
  final double pnlPercent;
  final List<HoldingPerformance> positions;
}

/// Pure portfolio projection. It has no Flutter, BLoC, or persistence dependency.
class HoldingsViewModel {
  const HoldingsViewModel();

  PortfolioPerformance project({
    required List<Holding> holdings,
    required Map<String, StockQuote> quotes,
    required HoldingsSortField sortField,
    required SortDirection direction,
  }) {
    final positions = holdings.map((holding) {
      final lastPrice =
          quotes[holding.symbol]?.lastPricePaise ?? holding.averageCostPaise;
      final invested = holding.quantity * holding.averageCostPaise;
      final current = holding.quantity * lastPrice;
      final pnl = current - invested;
      return HoldingPerformance(
        holding: holding,
        lastPricePaise: lastPrice,
        investedPaise: invested,
        currentValuePaise: current,
        pnlPaise: pnl,
        pnlPercent: invested == 0 ? 0 : pnl * 100 / invested,
      );
    }).toList();

    positions.sort((left, right) {
      final comparison = switch (sortField) {
        HoldingsSortField.pnl => left.pnlPaise.compareTo(right.pnlPaise),
        HoldingsSortField.symbol => left.holding.symbol.compareTo(
          right.holding.symbol,
        ),
        HoldingsSortField.currentValue => left.currentValuePaise.compareTo(
          right.currentValuePaise,
        ),
      };
      final directed = direction == SortDirection.descending
          ? -comparison
          : comparison;
      return directed == 0
          ? left.holding.symbol.compareTo(right.holding.symbol)
          : directed;
    });

    final invested = positions.fold<int>(
      0,
      (sum, position) => sum + position.investedPaise,
    );
    final current = positions.fold<int>(
      0,
      (sum, position) => sum + position.currentValuePaise,
    );
    final pnl = current - invested;
    return PortfolioPerformance(
      investedPaise: invested,
      currentValuePaise: current,
      pnlPaise: pnl,
      pnlPercent: invested == 0 ? 0 : pnl * 100 / invested,
      positions: List.unmodifiable(positions),
    );
  }
}
