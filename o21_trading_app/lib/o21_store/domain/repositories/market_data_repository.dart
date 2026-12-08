import '../entities/stock_quote.dart';

abstract interface class MarketDataRepository {
  Stream<StockQuote> watchQuotes();
}
