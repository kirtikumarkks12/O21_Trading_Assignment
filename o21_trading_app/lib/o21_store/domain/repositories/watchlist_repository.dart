import '../entities/stock.dart';
import '../entities/watchlist.dart';

abstract interface class WatchlistRepository {
  Future<List<Watchlist>> loadWatchlists();
  Future<void> saveWatchlists(List<Watchlist> watchlists);
  Future<List<Stock>> loadStocks();
}
