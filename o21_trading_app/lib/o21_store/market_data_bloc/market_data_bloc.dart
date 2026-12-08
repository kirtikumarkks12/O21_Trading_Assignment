import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/stock_quote.dart';
import '../domain/repositories/market_data_repository.dart';

sealed class MarketDataEvent extends Equatable {
  const MarketDataEvent();
  @override
  List<Object?> get props => [];
}

final class MarketDataStarted extends MarketDataEvent {
  const MarketDataStarted();
}

final class _QuoteReceived extends MarketDataEvent {
  const _QuoteReceived(this.quote);
  final StockQuote quote;
  @override
  List<Object?> get props => [quote];
}

final class _MarketFeedFailed extends MarketDataEvent {
  const _MarketFeedFailed();
}

class MarketDataState extends Equatable {
  const MarketDataState({this.quotes = const {}, this.isConnected = false});
  final Map<String, StockQuote> quotes;
  final bool isConnected;

  @override
  List<Object?> get props => [quotes, isConnected];
}

class MarketDataBloc extends Bloc<MarketDataEvent, MarketDataState> {
  MarketDataBloc(this._repository) : super(const MarketDataState()) {
    on<MarketDataStarted>(_onStarted);
    on<_QuoteReceived>(_onQuoteReceived);
    on<_MarketFeedFailed>(
      (event, emit) =>
          emit(MarketDataState(quotes: state.quotes, isConnected: false)),
    );
  }

  final MarketDataRepository _repository;
  StreamSubscription<StockQuote>? _subscription;

  void _onStarted(MarketDataStarted event, Emitter<MarketDataState> emit) {
    if (_subscription != null) return;
    emit(MarketDataState(quotes: state.quotes, isConnected: true));
    _subscription = _repository.watchQuotes().listen(
      (quote) => add(_QuoteReceived(quote)),
      onError: (_) => add(const _MarketFeedFailed()),
    );
  }

  void _onQuoteReceived(_QuoteReceived event, Emitter<MarketDataState> emit) {
    final quotes = Map<String, StockQuote>.of(state.quotes)
      ..[event.quote.symbol] = event.quote;
    emit(MarketDataState(quotes: Map.unmodifiable(quotes), isConnected: true));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
