import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/portfolio.dart';
import '../application/trading/place_trade_order.dart';
import '../domain/repositories/portfolio_repository.dart';

sealed class TradingEvent extends Equatable {
  const TradingEvent();
  @override
  List<Object?> get props => [];
}

final class PortfolioRequested extends TradingEvent {
  const PortfolioRequested();
}

final class TradeOrderRequested extends TradingEvent {
  const TradeOrderRequested({
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
  });
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int executionPricePaise;

  @override
  List<Object?> get props => [symbol, side, quantity, executionPricePaise];
}

enum TradingStatus { loading, ready, submitting, failure }

class TradingState extends Equatable {
  const TradingState({
    this.status = TradingStatus.loading,
    this.portfolio,
    this.lastOrder,
    this.message,
  });
  final TradingStatus status;
  final Portfolio? portfolio;
  final TradeOrder? lastOrder;
  final String? message;

  @override
  List<Object?> get props => [status, portfolio, lastOrder, message];
}

class TradingBloc extends Bloc<TradingEvent, TradingState> {
  TradingBloc(this._repository, this._placeTradeOrder)
    : super(const TradingState()) {
    on<PortfolioRequested>(_onPortfolioRequested, transformer: restartable());
    on<TradeOrderRequested>(_onTradeOrderRequested, transformer: sequential());
  }

  final PortfolioRepository _repository;
  final PlaceTradeOrder _placeTradeOrder;

  Future<void> _onPortfolioRequested(
    PortfolioRequested event,
    Emitter<TradingState> emit,
  ) async {
    try {
      final portfolio = await _repository.load();
      emit(TradingState(status: TradingStatus.ready, portfolio: portfolio));
    } catch (_) {
      emit(
        const TradingState(
          status: TradingStatus.failure,
          message:
              'Portfolio data could not be loaded. Restart the app and try again.',
        ),
      );
    }
  }

  Future<void> _onTradeOrderRequested(
    TradeOrderRequested event,
    Emitter<TradingState> emit,
  ) async {
    final previous = state.portfolio;
    if (previous == null) {
      emit(
        state.copyWithMessage('Portfolio is still loading. Please try again.'),
      );
      return;
    }
    emit(TradingState(status: TradingStatus.submitting, portfolio: previous));
    try {
      final (portfolio, order) = await _placeTradeOrder(
        symbol: event.symbol,
        side: event.side,
        quantity: event.quantity,
        executionPricePaise: event.executionPricePaise,
      );
      emit(
        TradingState(
          status: TradingStatus.ready,
          portfolio: portfolio,
          lastOrder: order,
        ),
      );
    } on TradeValidationException catch (error) {
      emit(
        TradingState(
          status: TradingStatus.ready,
          portfolio: previous,
          message: error.message,
        ),
      );
    } catch (_) {
      emit(
        TradingState(
          status: TradingStatus.ready,
          portfolio: previous,
          message:
              'Order could not be saved. Your balance and holdings were not changed.',
        ),
      );
    }
  }
}

extension on TradingState {
  TradingState copyWithMessage(String value) => TradingState(
    status: status,
    portfolio: portfolio,
    lastOrder: lastOrder,
    message: value,
  );
}
