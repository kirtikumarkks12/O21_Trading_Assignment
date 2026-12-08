import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/watchlist.dart';
import '../domain/repositories/watchlist_repository.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc(this._repository) : super(const WatchlistState()) {
    on<WatchlistEvent>(_onEvent, transformer: sequential());
  }

  final WatchlistRepository _repository;
  int _idCounter = 0;

  Future<void> _onEvent(
    WatchlistEvent event,
    Emitter<WatchlistState> emit,
  ) async {
    if (event is WatchlistsRequested) {
      await _onLoad(event, emit);
    } else if (event is WatchlistMessageDismissed) {
      emit(state.copyWith(clearMessage: true));
    } else if (event is WatchlistCreated) {
      await _onCreate(event, emit);
    } else if (event is WatchlistRenamed) {
      await _onRename(event, emit);
    } else if (event is WatchlistDeleted) {
      await _onDelete(event, emit);
    } else if (event is StockAdded) {
      await _onAddStock(event, emit);
    } else if (event is StockRemoved) {
      await _onRemoveStock(event, emit);
    } else if (event is StocksReordered) {
      await _onReorder(event, emit);
    } else if (event is WatchlistSelected) {
      emit(state.copyWith(selectedId: event.id));
    }
  }

  Future<void> _onLoad(
    WatchlistsRequested event,
    Emitter<WatchlistState> emit,
  ) async {
    emit(state.copyWith(status: WatchlistStatus.loading));
    try {
      final watchlists = await _repository.loadWatchlists();
      final stocks = await _repository.loadStocks();
      emit(
        state.copyWith(
          status: WatchlistStatus.ready,
          watchlists: watchlists,
          stocks: stocks,
          selectedId: watchlists.isEmpty ? null : watchlists.first.id,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: WatchlistStatus.failure,
          message: 'Could not load your watchlists. Please try again.',
        ),
      );
    }
  }

  Future<void> _onCreate(
    WatchlistCreated event,
    Emitter<WatchlistState> emit,
  ) async {
    final name = event.name.trim();
    if (name.isEmpty) return;
    final list = [
      ...state.watchlists,
      Watchlist(
        id: 'watchlist-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}',
        name: name,
        symbols: const [],
      ),
    ];
    await _save(list, list.last.id, emit);
  }

  Future<void> _onRename(
    WatchlistRenamed event,
    Emitter<WatchlistState> emit,
  ) async {
    final name = event.name.trim();
    if (name.isEmpty) return;
    final lists = state.watchlists
        .map((w) => w.id == event.id ? w.copyWith(name: name) : w)
        .toList();
    await _save(lists, event.id, emit);
  }

  Future<void> _onDelete(
    WatchlistDeleted event,
    Emitter<WatchlistState> emit,
  ) async {
    final lists = state.watchlists.where((w) => w.id != event.id).toList();
    await _save(lists, lists.isEmpty ? null : lists.first.id, emit);
  }

  Future<void> _onAddStock(
    StockAdded event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state.stockFor(event.symbol) == null) return;
    final lists = state.watchlists
        .map(
          (w) => w.id == event.watchlistId && !w.symbols.contains(event.symbol)
              ? w.copyWith(symbols: [...w.symbols, event.symbol])
              : w,
        )
        .toList();
    await _save(lists, event.watchlistId, emit);
  }

  Future<void> _onRemoveStock(
    StockRemoved event,
    Emitter<WatchlistState> emit,
  ) async {
    final lists = state.watchlists
        .map(
          (w) => w.id == event.watchlistId
              ? w.copyWith(
                  symbols: w.symbols.where((s) => s != event.symbol).toList(),
                )
              : w,
        )
        .toList();
    await _save(lists, event.watchlistId, emit);
  }

  Future<void> _onReorder(
    StocksReordered event,
    Emitter<WatchlistState> emit,
  ) async {
    final lists = state.watchlists.map((w) {
      if (w.id != event.watchlistId ||
          event.oldIndex >= w.symbols.length ||
          event.newIndex >= w.symbols.length) {
        return w;
      }
      final symbols = [...w.symbols];
      final symbol = symbols.removeAt(event.oldIndex);
      symbols.insert(event.newIndex, symbol);
      return w.copyWith(symbols: symbols);
    }).toList();
    await _save(lists, event.watchlistId, emit);
  }

  Future<void> _save(
    List<Watchlist> lists,
    String? selectedId,
    Emitter<WatchlistState> emit,
  ) async {
    final previous = state;
    emit(
      state.copyWith(
        watchlists: lists,
        selectedId: selectedId,
        clearMessage: true,
      ),
    );
    try {
      await _repository.saveWatchlists(lists);
    } catch (_) {
      emit(
        state.copyWith(
          watchlists: previous.watchlists,
          selectedId: previous.selectedId,
          message: 'Changes could not be saved. Please try again.',
        ),
      );
    }
  }
}
