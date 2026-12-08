import 'package:shared_preferences/shared_preferences.dart';

import '../o21_api/mock/mock_market_feed.dart';
import 'data/market_data_repository_impl.dart';
import 'data/portfolio_repository_impl.dart';
import 'data/watchlist_repository_impl.dart';
import 'application/trading/place_trade_order.dart';
import 'market_data_bloc/market_data_bloc.dart';
import 'trading_bloc/trading_bloc.dart';
import 'watchlist_bloc/watchlist_bloc.dart';
import 'watchlist_bloc/watchlist_event.dart';

/// Builds the app-wide repositories and shared feature BLoCs.
class O21AppDependencies {
  O21AppDependencies(SharedPreferences preferences) {
    final portfolioRepository = PortfolioRepositoryImpl(preferences);
    watchlistBloc = WatchlistBloc(WatchlistRepositoryImpl(preferences))
      ..add(const WatchlistsRequested());
    marketDataBloc = MarketDataBloc(MarketDataRepositoryImpl(MockMarketFeed()))
      ..add(const MarketDataStarted());
    tradingBloc = TradingBloc(
      portfolioRepository,
      PlaceTradeOrder(portfolioRepository),
    )..add(const PortfolioRequested());
  }

  late final MarketDataBloc marketDataBloc;
  late final TradingBloc tradingBloc;
  late final WatchlistBloc watchlistBloc;
}
