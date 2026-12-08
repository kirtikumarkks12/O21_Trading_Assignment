import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../o21_api/mock/mock_stock_response.dart';
import '../../../o21_store/domain/entities/portfolio.dart';
import '../../../o21_store/domain/entities/stock_quote.dart';
import '../../../o21_store/application/trading/trade_ticket_view_model.dart';
import '../../../o21_store/market_data_bloc/market_data_bloc.dart';
import '../../../o21_store/trading_bloc/trading_bloc.dart';
import '../../formatters/currency_formatter.dart';

class TradeTicketSheet extends StatefulWidget {
  const TradeTicketSheet({
    super.key,
    required this.symbol,
    this.initialSide = OrderSide.buy,
  });
  final String symbol;
  final OrderSide initialSide;

  @override
  State<TradeTicketSheet> createState() => _TradeTicketSheetState();
}

class _TradeTicketSheetState extends State<TradeTicketSheet> {
  static const _viewModel = TradeTicketViewModel();
  late final TextEditingController _quantityController;
  late OrderSide _side;
  String? _quantityError;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController();
    _side = widget.initialSide;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matchingStocks = MockStockResponse.stocks.where(
      (item) => item.symbol == widget.symbol,
    );
    final stock = matchingStocks.isEmpty ? null : matchingStocks.first;
    if (stock == null) {
      return const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('This stock is not available.'),
        ),
      );
    }
    return BlocListener<TradingBloc, TradingState>(
      listenWhen: (previous, current) =>
          current.lastOrder != null &&
          previous.lastOrder?.id != current.lastOrder?.id,
      listener: (context, state) =>
          _showConfirmation(context, state.lastOrder!),
      child: BlocSelector<MarketDataBloc, MarketDataState, StockQuote?>(
        selector: (state) => state.quotes[widget.symbol],
        builder: (context, quote) => _buildTicket(context, stock.name, quote),
      ),
    );
  }

  Widget _buildTicket(
    BuildContext context,
    String companyName,
    StockQuote? quote,
  ) {
    final trading = context.watch<TradingBloc>().state;
    final portfolio = trading.portfolio;
    final holding = portfolio?.holdingFor(widget.symbol);
    final pricePaise = quote?.lastPricePaise ?? 0;
    final projectedValue = _viewModel.projectedValuePaise(
      quantity: _quantityController.text,
      pricePaise: pricePaise,
    );
    final priceColor = quote?.direction == PriceDirection.down
        ? const Color(0xFFC54747)
        : const Color(0xFF16835D);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.symbol,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          companyName,
                          style: const TextStyle(color: Color(0xFF718096)),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'LIVE LTP',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: .8,
                          color: Color(0xFF718096),
                        ),
                      ),
                      Text(
                        pricePaise == 0
                            ? '—'
                            : CurrencyFormatter.rupees(pricePaise),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: priceColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SegmentedButton<OrderSide>(
                segments: const [
                  ButtonSegment(
                    value: OrderSide.buy,
                    label: Text('Buy'),
                    icon: Icon(Icons.add),
                  ),
                  ButtonSegment(
                    value: OrderSide.sell,
                    label: Text('Sell'),
                    icon: Icon(Icons.remove),
                  ),
                ],
                selected: {_side},
                onSelectionChanged: trading.status == TradingStatus.submitting
                    ? null
                    : (value) => setState(() {
                        _side = value.first;
                        _quantityError = null;
                      }),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _quantityController,
                enabled: trading.status != TradingStatus.submitting,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
                ],
                onChanged: (_) => setState(() => _quantityError = null),
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  hintText: 'Enter whole shares',
                  errorText: _quantityError,
                  border: const OutlineInputBorder(),
                  suffixText: _side == OrderSide.sell
                      ? 'Held: ${holding?.quantity ?? 0}'
                      : 'Shares',
                ),
              ),
              const SizedBox(height: 14),
              _SummaryLine(
                label: 'Available balance',
                value: CurrencyFormatter.rupees(
                  portfolio?.availableBalancePaise ?? 0,
                ),
              ),
              const SizedBox(height: 8),
              _SummaryLine(
                label: 'Estimated order value',
                value: projectedValue == null
                    ? '—'
                    : CurrencyFormatter.rupees(projectedValue),
                emphasized: true,
              ),
              if (trading.message != null) ...[
                const SizedBox(height: 12),
                Text(
                  trading.message!,
                  style: const TextStyle(
                    color: Color(0xFFC54747),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (quote == null) ...[
                const SizedBox(height: 10),
                const Text(
                  'Waiting for a market quote…',
                  style: TextStyle(color: Color(0xFF718096)),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed:
                    trading.status == TradingStatus.submitting ||
                        quote == null ||
                        portfolio == null
                    ? null
                    : () => _submit(context),
                style: FilledButton.styleFrom(
                  backgroundColor: _side == OrderSide.buy
                      ? const Color(0xFF16835D)
                      : const Color(0xFFC54747),
                  minimumSize: const Size.fromHeight(52),
                ),
                child: trading.status == TradingStatus.submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        '${_side == OrderSide.buy ? 'Buy' : 'Sell'} ${widget.symbol}',
                      ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Simulated market order. Execution uses the latest price at submission.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Color(0xFF718096)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    final raw = _quantityController.text;
    final currentQuote = context
        .read<MarketDataBloc>()
        .state
        .quotes[widget.symbol];
    final validation = _viewModel.validateSubmission(
      input: raw,
      pricePaise: currentQuote?.lastPricePaise,
    );
    if (validation != null) {
      setState(() => _quantityError = validation);
      return;
    }
    final parsed = _viewModel.parseQuantity(raw)!;
    context.read<TradingBloc>().add(
      TradeOrderRequested(
        symbol: widget.symbol,
        side: _side,
        quantity: parsed,
        executionPricePaise: currentQuote!.lastPricePaise,
      ),
    );
  }

  Future<void> _showConfirmation(BuildContext context, TradeOrder order) async {
    final navigator = Navigator.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle,
          color: Color(0xFF16835D),
          size: 36,
        ),
        title: const Text('Order placed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${order.side.name.toUpperCase()} ${order.quantity} ${order.symbol}',
            ),
            const SizedBox(height: 8),
            Text(
              'Execution price: ${CurrencyFormatter.rupees(order.executionPricePaise)}',
            ),
            Text(
              'Order value: ${CurrencyFormatter.rupees(order.notionalPaise)}',
            ),
            Text(
              'Time: ${TimeOfDay.fromDateTime(order.createdAt).format(context)}',
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (context.mounted) navigator.pop();
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.label,
    required this.value,
    this.emphasized = false,
  });
  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            color: emphasized ? Colors.black87 : const Color(0xFF718096),
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
      Text(
        value,
        style: TextStyle(
          fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
          fontSize: emphasized ? 16 : 14,
        ),
      ),
    ],
  );
}
