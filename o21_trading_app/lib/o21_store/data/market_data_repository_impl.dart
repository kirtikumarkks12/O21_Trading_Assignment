import '../../o21_api/mock/mock_market_feed.dart';
import '../domain/entities/stock_quote.dart';
import '../domain/repositories/market_data_repository.dart';

class MarketDataRepositoryImpl implements MarketDataRepository {
  const MarketDataRepositoryImpl(this._feed);
  final MockMarketFeed _feed;

  @override
  Stream<StockQuote> watchQuotes() => _feed.watchQuotes();
}
