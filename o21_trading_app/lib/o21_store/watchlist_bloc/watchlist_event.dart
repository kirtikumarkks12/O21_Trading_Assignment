import 'package:equatable/equatable.dart';

sealed class WatchlistEvent extends Equatable {
  const WatchlistEvent();
  @override
  List<Object?> get props => [];
}

final class WatchlistsRequested extends WatchlistEvent {
  const WatchlistsRequested();
}

final class WatchlistMessageDismissed extends WatchlistEvent {
  const WatchlistMessageDismissed();
}

final class WatchlistCreated extends WatchlistEvent {
  const WatchlistCreated(this.name);
  final String name;
  @override
  List<Object?> get props => [name];
}

final class WatchlistRenamed extends WatchlistEvent {
  const WatchlistRenamed(this.id, this.name);
  final String id;
  final String name;
  @override
  List<Object?> get props => [id, name];
}

final class WatchlistDeleted extends WatchlistEvent {
  const WatchlistDeleted(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

final class StockAdded extends WatchlistEvent {
  const StockAdded(this.watchlistId, this.symbol);
  final String watchlistId;
  final String symbol;
  @override
  List<Object?> get props => [watchlistId, symbol];
}

final class StockRemoved extends WatchlistEvent {
  const StockRemoved(this.watchlistId, this.symbol);
  final String watchlistId;
  final String symbol;
  @override
  List<Object?> get props => [watchlistId, symbol];
}

final class StocksReordered extends WatchlistEvent {
  const StocksReordered(this.watchlistId, this.oldIndex, this.newIndex);
  final String watchlistId;
  final int oldIndex;
  final int newIndex;
  @override
  List<Object?> get props => [watchlistId, oldIndex, newIndex];
}

final class WatchlistSelected extends WatchlistEvent {
  const WatchlistSelected(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}
