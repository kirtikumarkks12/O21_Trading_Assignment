import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../o21_api/mock/mock_stock_response.dart';
import '../domain/entities/stock.dart';
import '../domain/entities/watchlist.dart';
import '../domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl(this._preferences);

  static const _storageKey = 'o21.watchlists.v1';
  final SharedPreferences _preferences;

  @override
  Future<List<Stock>> loadStocks() async => MockStockResponse.stocks
      .map(
        (dto) => Stock(
          symbol: dto.symbol,
          name: dto.name,
          lastPricePaise: dto.lastPricePaise,
          previousClosePaise: dto.previousClosePaise,
        ),
      )
      .toList(growable: false);

  @override
  Future<List<Watchlist>> loadWatchlists() async {
    final raw = _preferences.getString(_storageKey);
    if (raw == null) {
      final initial = [
        const Watchlist(
          id: 'default',
          name: 'My Watchlist',
          symbols: ['RELIANCE', 'TCS', 'INFY'],
        ),
      ];
      await saveWatchlists(initial);
      return initial;
    }

    try {
      final rows = jsonDecode(raw) as List<dynamic>;
      final validSymbols = MockStockResponse.stocks
          .map((stock) => stock.symbol)
          .toSet();
      return rows.map((row) {
        final json = row as Map<String, dynamic>;
        final symbols = (json['symbols'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .where(validSymbols.contains)
            .toSet()
            .toList();
        return Watchlist(
          id: json['id'] as String,
          name: json['name'] as String,
          symbols: symbols,
        );
      }).toList();
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  @override
  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    final payload = watchlists
        .map(
          (watchlist) => {
            'id': watchlist.id,
            'name': watchlist.name,
            'symbols': watchlist.symbols,
          },
        )
        .toList();
    await _preferences.setString(_storageKey, jsonEncode(payload));
  }
}
