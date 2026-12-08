import 'package:equatable/equatable.dart';

import '../domain/entities/stock.dart';
import '../domain/entities/watchlist.dart';

enum WatchlistStatus { initial, loading, ready, failure }

class WatchlistState extends Equatable {
  const WatchlistState({
    this.status = WatchlistStatus.initial,
    this.watchlists = const [],
    this.stocks = const [],
    this.selectedId,
    this.message,
  });

  final WatchlistStatus status;
  final List<Watchlist> watchlists;
  final List<Stock> stocks;
  final String? selectedId;
  final String? message;

  Watchlist? get selectedWatchlist {
    for (final item in watchlists) {
      if (item.id == selectedId) return item;
    }
    return watchlists.isEmpty ? null : watchlists.first;
  }

  Stock? stockFor(String symbol) {
    for (final stock in stocks) {
      if (stock.symbol == symbol) return stock;
    }
    return null;
  }

  WatchlistState copyWith({
    WatchlistStatus? status,
    List<Watchlist>? watchlists,
    List<Stock>? stocks,
    String? selectedId,
    String? message,
    bool clearMessage = false,
  }) => WatchlistState(
    status: status ?? this.status,
    watchlists: watchlists ?? this.watchlists,
    stocks: stocks ?? this.stocks,
    selectedId: selectedId ?? this.selectedId,
    message: clearMessage ? null : message ?? this.message,
  );

  @override
  List<Object?> get props => [status, watchlists, stocks, selectedId, message];
}
