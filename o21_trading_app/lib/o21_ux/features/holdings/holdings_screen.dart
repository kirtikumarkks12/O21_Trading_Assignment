import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../o21_store/domain/entities/stock_quote.dart';
import '../../../o21_store/application/holdings/holdings_view_model.dart';
import '../../../o21_store/market_data_bloc/market_data_bloc.dart';
import '../../../o21_store/trading_bloc/trading_bloc.dart';
import '../../formatters/currency_formatter.dart';
import '../../app_router.dart';

class HoldingsScreen extends StatefulWidget {
  const HoldingsScreen({super.key});

  @override
  State<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends State<HoldingsScreen> {
  HoldingsSortField _sort = HoldingsSortField.pnl;
  SortDirection _direction = SortDirection.descending;

  @override
  Widget build(BuildContext context) => BlocBuilder<TradingBloc, TradingState>(
    buildWhen: (previous, current) =>
        previous.status != current.status ||
        previous.portfolio?.holdings != current.portfolio?.holdings,
    builder: (context, trading) {
      if (trading.status == TradingStatus.loading ||
          trading.portfolio == null) {
        if (trading.status == TradingStatus.failure) {
          return _HoldingsMessage(
            message: trading.message ?? 'Portfolio could not be loaded.',
          );
        }
        return const Center(child: CircularProgressIndicator());
      }
      final holdings = trading.portfolio!.holdings;
      if (holdings.isEmpty) return const _EmptyHoldings();
      return BlocSelector<
        MarketDataBloc,
        MarketDataState,
        Map<String, StockQuote>
      >(
        selector: (state) => state.quotes,
        builder: (context, quotes) {
          final performance = const HoldingsViewModel().project(
            holdings: holdings,
            quotes: quotes,
            sortField: _sort,
            direction: _direction,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                child: _PortfolioSummary(
                  invested: performance.investedPaise,
                  current: performance.currentValuePaise,
                  pnl: performance.pnlPaise,
                  pnlPercent: performance.pnlPercent,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 5, 12, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'YOUR POSITIONS',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF718096),
                        ),
                      ),
                    ),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<HoldingsSortField>(
                        value: _sort,
                        isDense: true,
                        items: const [
                          DropdownMenuItem(
                            value: HoldingsSortField.pnl,
                            child: Text('P&L'),
                          ),
                          DropdownMenuItem(
                            value: HoldingsSortField.symbol,
                            child: Text('Symbol'),
                          ),
                          DropdownMenuItem(
                            value: HoldingsSortField.currentValue,
                            child: Text('Value'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _sort = value;
                              _direction = value == HoldingsSortField.symbol
                                  ? SortDirection.ascending
                                  : SortDirection.descending;
                            });
                          }
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: _direction == SortDirection.descending
                          ? 'Descending order'
                          : 'Ascending order',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(
                        () =>
                            _direction = _direction == SortDirection.descending
                            ? SortDirection.ascending
                            : SortDirection.descending,
                      ),
                      icon: Icon(
                        _direction == SortDirection.descending
                            ? Icons.south
                            : Icons.north,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  itemCount: performance.positions.length,
                  padding: const EdgeInsets.only(bottom: 12),
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, indent: 20, endIndent: 20),
                  itemBuilder: (context, index) {
                    final position = performance.positions[index];
                    return BlocSelector<MarketDataBloc, MarketDataState, int?>(
                      key: ValueKey('holding-${position.holding.symbol}'),
                      selector: (state) =>
                          state.quotes[position.holding.symbol]?.lastPricePaise,
                      builder: (context, _) => _HoldingRow(
                        position: position,
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutePaths.tradeFor(position.holding.symbol),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

class _PortfolioSummary extends StatelessWidget {
  const _PortfolioSummary({
    required this.invested,
    required this.current,
    required this.pnl,
    required this.pnlPercent,
  });
  final int invested;
  final int current;
  final int pnl;
  final double pnlPercent;

  @override
  Widget build(BuildContext context) {
    final positive = pnl >= 0;
    final pnlColor = positive
        ? const Color(0xFF16835D)
        : const Color(0xFFC54747);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PORTFOLIO P&L',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w800,
              color: Color(0xFF718096),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${positive ? '+' : ''}${CurrencyFormatter.rupees(pnl)}',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: pnlColor,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '(${positive ? '+' : ''}${pnlPercent.toStringAsFixed(2)}%)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: pnlColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  label: 'Invested',
                  value: CurrencyFormatter.rupees(invested),
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  label: 'Current value',
                  value: CurrencyFormatter.rupees(current),
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });
  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(color: Color(0xFF718096), fontSize: 11),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ],
  );
}

class _HoldingRow extends StatelessWidget {
  const _HoldingRow({required this.position, required this.onTap});
  final HoldingPerformance position;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final holding = position.holding;
    final pnl = position.pnlPaise;
    final positive = pnl >= 0;
    final color = positive ? const Color(0xFF16835D) : const Color(0xFFC54747);
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      title: Row(
        children: [
          Expanded(
            child: Text(
              holding.symbol,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
          Text(
            CurrencyFormatter.rupees(position.currentValuePaise),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _Cell(
                    label: 'QTY  ${holding.quantity}',
                    value:
                        'AVG ${CurrencyFormatter.rupees(holding.averageCostPaise)}',
                  ),
                ),
                Expanded(
                  child: _Cell(
                    label:
                        'LTP  ${CurrencyFormatter.rupees(position.lastPricePaise)}',
                    value:
                        'VALUE ${CurrencyFormatter.rupees(position.currentValuePaise)}',
                    alignEnd: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'UNREALIZED P&L',
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: .8,
                      color: Color(0xFF718096),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${positive ? '+' : ''}${CurrencyFormatter.rupees(pnl)}  (${positive ? '+' : ''}${position.pnlPercent.toStringAsFixed(2)}%)',
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFF9AA6B2)),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });
  final String label;
  final String value;
  final bool alignEnd;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 10, color: Color(0xFF718096)),
      ),
      const SizedBox(height: 3),
      Text(
        value,
        style: const TextStyle(fontSize: 10, color: Color(0xFF718096)),
      ),
    ],
  );
}

class _EmptyHoldings extends StatelessWidget {
  const _EmptyHoldings();
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.account_balance_wallet_outlined,
            size: 56,
            color: Color(0xFF8593A3),
          ),
          const SizedBox(height: 14),
          const Text(
            'No holdings yet',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your positions and live profit or loss will appear here after a buy order.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF718096)),
          ),
        ],
      ),
    ),
  );
}

class _HoldingsMessage extends StatelessWidget {
  const _HoldingsMessage({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}
