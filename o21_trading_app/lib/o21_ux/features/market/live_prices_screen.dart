import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../o21_api/mock/mock_stock_response.dart';
import '../../formatters/currency_formatter.dart';
import '../../../o21_store/domain/entities/stock_quote.dart';
import '../../../o21_store/market_data_bloc/market_data_bloc.dart';
import '../../app_router.dart';

class LivePricesScreen extends StatelessWidget {
  const LivePricesScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MarketDataBloc, MarketDataState>(
        buildWhen: (previous, current) =>
            previous.isConnected != current.isConnected,
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Market overview',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Live simulated prices',
                          style: TextStyle(color: Color(0xFF718096)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: state.isConnected
                          ? const Color(0xFFE6F5EE)
                          : const Color(0xFFFFEFEF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: state.isConnected
                                ? const Color(0xFF16835D)
                                : const Color(0xFFC54747),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          state.isConnected ? 'LIVE' : 'CONNECTING',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: .8,
                            fontWeight: FontWeight.w800,
                            color: state.isConnected
                                ? const Color(0xFF16835D)
                                : const Color(0xFFC54747),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'STOCK',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF718096),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 88,
                    child: Text(
                      'LTP',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF718096),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 106,
                    child: Text(
                      'CHANGE',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF718096),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: MockStockResponse.stocks.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, indent: 20, endIndent: 20),
                itemBuilder: (context, index) {
                  final stock = MockStockResponse.stocks[index];
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutePaths.tradeFor(stock.symbol)),
                      child:
                          BlocSelector<
                            MarketDataBloc,
                            MarketDataState,
                            StockQuote?
                          >(
                            selector: (state) => state.quotes[stock.symbol],
                            builder: (context, quote) => _LivePriceRow(
                              key: ValueKey('market-${stock.symbol}'),
                              symbol: stock.symbol,
                              companyName: stock.name,
                              quote: quote,
                            ),
                          ),
                    ),
                  );
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text(
                'Prices are simulated for demonstration purposes.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Color(0xFF7B8794)),
              ),
            ),
          ],
        ),
      );
}

class _LivePriceRow extends StatefulWidget {
  const _LivePriceRow({
    super.key,
    required this.symbol,
    required this.companyName,
    required this.quote,
  });
  final String symbol;
  final String companyName;
  final StockQuote? quote;

  @override
  State<_LivePriceRow> createState() => _LivePriceRowState();
}

class _LivePriceRowState extends State<_LivePriceRow> {
  Timer? _flashTimer;
  bool _flashing = false;
  int? _lastSequence;

  @override
  void didUpdateWidget(covariant _LivePriceRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final quote = widget.quote;
    if (quote != null && quote.sequence != _lastSequence) {
      _lastSequence = quote.sequence;
      _flashTimer?.cancel();
      setState(() => _flashing = quote.direction != PriceDirection.unchanged);
      _flashTimer = Timer(const Duration(milliseconds: 240), () {
        if (mounted) setState(() => _flashing = false);
      });
    }
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.quote;
    final positive = (q?.changePaise ?? 0) >= 0;
    final color = positive ? const Color(0xFF16835D) : const Color(0xFFC54747);
    final flash = q?.direction == PriceDirection.up
        ? const Color(0xFFDDF4E8)
        : q?.direction == PriceDirection.down
        ? const Color(0xFFFFE4E4)
        : Colors.transparent;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      color: _flashing ? flash : Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.symbol,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.companyName,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF718096),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 88,
              child: Text(
                q == null ? '—' : CurrencyFormatter.rupees(q.lastPricePaise),
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            SizedBox(
              width: 106,
              child: q == null
                  ? const Text('—', textAlign: TextAlign.right)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${positive ? '+' : ''}${CurrencyFormatter.rupees(q.changePaise)}',
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${positive ? '+' : ''}${q.changePercent.toStringAsFixed(2)}%',
                          style: TextStyle(color: color, fontSize: 11),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
