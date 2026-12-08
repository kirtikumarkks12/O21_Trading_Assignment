import 'dart:async';
import 'dart:math';

import '../../o21_store/domain/entities/stock_quote.dart';
import 'mock_stock_response.dart';

/// Emits ten quote ticks every interval. At 200 ms, each symbol updates 5x/sec
/// and the application receives 50 individual updates per second.
class MockMarketFeed {
  MockMarketFeed({
    this.tickInterval = const Duration(milliseconds: 200),
    int seed = 21,
  }) : _random = Random(seed);

  final Duration tickInterval;
  final Random _random;

  Stream<StockQuote> watchQuotes() {
    late final StreamController<StockQuote> controller;
    Timer? timer;
    final current = <String, int>{
      for (final stock in MockStockResponse.stocks)
        stock.symbol: stock.lastPricePaise,
    };
    var sequence = 0;

    controller = StreamController<StockQuote>(
      onListen: () {
        for (final stock in MockStockResponse.stocks) {
          controller.add(
            StockQuote(
              symbol: stock.symbol,
              lastPricePaise: stock.lastPricePaise,
              previousClosePaise: stock.previousClosePaise,
              previousTickPaise: stock.lastPricePaise,
              direction: PriceDirection.unchanged,
              sequence: sequence++,
              updatedAt: DateTime.now(),
            ),
          );
        }
        timer = Timer.periodic(tickInterval, (_) {
          for (final stock in MockStockResponse.stocks) {
            final before = current[stock.symbol]!;
            final step = max(1, (stock.lastPricePaise * .00015).round());
            final delta = _random.nextInt(step * 2 + 1) - step;
            final after = max(1, before + delta);
            current[stock.symbol] = after;
            controller.add(
              StockQuote(
                symbol: stock.symbol,
                lastPricePaise: after,
                previousClosePaise: stock.previousClosePaise,
                previousTickPaise: before,
                direction: after > before
                    ? PriceDirection.up
                    : after < before
                    ? PriceDirection.down
                    : PriceDirection.unchanged,
                sequence: sequence++,
                updatedAt: DateTime.now(),
              ),
            );
          }
        });
      },
      onCancel: () => timer?.cancel(),
    );
    return controller.stream;
  }
}
