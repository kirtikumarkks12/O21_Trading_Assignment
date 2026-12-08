import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../formatters/currency_formatter.dart';
import '../../../o21_store/domain/entities/stock.dart';
import '../../../o21_store/domain/entities/watchlist.dart';
import '../../../o21_store/domain/entities/stock_quote.dart';
import '../../../o21_store/market_data_bloc/market_data_bloc.dart';
import '../../app_router.dart';
import '../../../o21_store/watchlist_bloc/watchlist_bloc.dart';
import '../../../o21_store/watchlist_bloc/watchlist_event.dart';
import '../../../o21_store/watchlist_bloc/watchlist_state.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<WatchlistBloc, WatchlistState>(
        builder: (context, state) {
          if (state.status == WatchlistStatus.loading ||
              state.status == WatchlistStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == WatchlistStatus.failure) {
            return _ErrorState(
              message: state.message ?? 'Something went wrong.',
            );
          }
          final watchlist = state.selectedWatchlist;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _WatchlistPicker(
                        state: state,
                        onCreate: () => _create(context),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Rename watchlist',
                      onPressed: watchlist == null
                          ? null
                          : () => _rename(context, watchlist),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Delete watchlist',
                      onPressed: watchlist == null
                          ? null
                          : () => _delete(context, watchlist),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
              if (state.message != null)
                MaterialBanner(
                  content: Text(state.message!),
                  actions: [
                    TextButton(
                      onPressed: () => context.read<WatchlistBloc>().add(
                        const WatchlistMessageDismissed(),
                      ),
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'INSTRUMENT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: Color(0xFF718096),
                        ),
                      ),
                    ),
                    const Text(
                      'LTP',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: Color(0xFF718096),
                      ),
                    ),
                    const SizedBox(width: 54),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: watchlist == null
                    ? _NoWatchlists(onCreate: () => _create(context))
                    : watchlist.symbols.isEmpty
                    ? _EmptyWatchlist(
                        onAdd: () => _pickStocks(context, state, watchlist),
                      )
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: watchlist.symbols.length,
                        onReorder: (oldIndex, newIndex) {
                          if (newIndex > oldIndex) newIndex -= 1;
                          context.read<WatchlistBloc>().add(
                            StocksReordered(watchlist.id, oldIndex, newIndex),
                          );
                        },
                        itemBuilder: (context, index) {
                          final symbol = watchlist.symbols[index];
                          final stock = state.stockFor(symbol);
                          if (stock == null) {
                            return const SizedBox.shrink(
                              key: ValueKey('invalid-stock'),
                            );
                          }
                          return BlocSelector<
                            MarketDataBloc,
                            MarketDataState,
                            StockQuote?
                          >(
                            key: ValueKey('stock-$symbol'),
                            selector: (marketState) =>
                                marketState.quotes[symbol],
                            builder: (context, quote) => _StockRow(
                              stock: stock,
                              quote: quote,
                              index: index,
                              onRemove: () => context.read<WatchlistBloc>().add(
                                StockRemoved(watchlist.id, symbol),
                              ),
                              onTap: () => _openTicket(context, stock),
                            ),
                          );
                        },
                      ),
              ),
              if (watchlist != null && watchlist.symbols.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: OutlinedButton.icon(
                    onPressed: () => _pickStocks(context, state, watchlist),
                    icon: const Icon(Icons.add),
                    label: const Text('Add stocks'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
            ],
          );
        },
      );

  Future<void> _create(BuildContext context) async {
    final name = await _nameDialog(
      context,
      title: 'Create watchlist',
      action: 'Create',
    );
    if (name != null && context.mounted) {
      context.read<WatchlistBloc>().add(WatchlistCreated(name));
    }
  }

  Future<void> _rename(BuildContext context, Watchlist watchlist) async {
    final name = await _nameDialog(
      context,
      title: 'Rename watchlist',
      action: 'Save',
      initial: watchlist.name,
    );
    if (name != null && context.mounted) {
      context.read<WatchlistBloc>().add(WatchlistRenamed(watchlist.id, name));
    }
  }

  Future<void> _delete(BuildContext context, Watchlist watchlist) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete watchlist?'),
        content: Text(
          '“${watchlist.name}” and its saved order will be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<WatchlistBloc>().add(WatchlistDeleted(watchlist.id));
    }
  }

  Future<void> _pickStocks(
    BuildContext context,
    WatchlistState state,
    Watchlist watchlist,
  ) async {
    final selected = <String>{};
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .72,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Add stocks',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text('${selected.length} selected'),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: state.stocks.length,
                    itemBuilder: (context, index) {
                      final stock = state.stocks[index];
                      final alreadyAdded = watchlist.symbols.contains(
                        stock.symbol,
                      );
                      return CheckboxListTile(
                        value: alreadyAdded || selected.contains(stock.symbol),
                        onChanged: alreadyAdded
                            ? null
                            : (value) => setSheetState(() {
                                if (value == true) {
                                  selected.add(stock.symbol);
                                } else {
                                  selected.remove(stock.symbol);
                                }
                              }),
                        title: Text(
                          stock.symbol,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          alreadyAdded
                              ? 'Already in this watchlist'
                              : stock.name,
                        ),
                        secondary: Text(
                          CurrencyFormatter.rupees(stock.lastPricePaise),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    onPressed: () {
                      final bloc = context.read<WatchlistBloc>();
                      for (final symbol in selected) {
                        bloc.add(StockAdded(watchlist.id, symbol));
                      }
                      Navigator.pop(sheetContext);
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Add selected stocks'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<String?> _nameDialog(
    BuildContext context, {
    required String title,
    required String action,
    String initial = '',
  }) async {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 32,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'e.g. Long term picks',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) Navigator.pop(dialogContext, name);
            },
            child: Text(action),
          ),
        ],
      ),
    );
  }

  void _openTicket(BuildContext context, Stock stock) {
    Navigator.of(context).pushNamed(AppRoutePaths.tradeFor(stock.symbol));
  }
}

class _WatchlistPicker extends StatelessWidget {
  const _WatchlistPicker({required this.state, required this.onCreate});
  final WatchlistState state;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final activeId = state.selectedWatchlist?.id;
    return Row(
      children: [
        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: activeId,
              isExpanded: true,
              hint: const Text('Select watchlist'),
              items: state.watchlists
                  .map(
                    (w) => DropdownMenuItem(
                      value: w.id,
                      child: Text(w.name, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (id) {
                if (id != null) {
                  context.read<WatchlistBloc>().add(WatchlistSelected(id));
                }
              },
            ),
          ),
        ),
        IconButton(
          tooltip: 'Create watchlist',
          onPressed: onCreate,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({
    required this.stock,
    required this.quote,
    required this.index,
    required this.onRemove,
    required this.onTap,
  });
  final Stock stock;
  final StockQuote? quote;
  final int index;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lastPricePaise = quote?.lastPricePaise ?? stock.lastPricePaise;
    final changePaise = quote?.changePaise ?? stock.changePaise;
    final changePercent = quote?.changePercent ?? stock.changePercent;
    final positive = changePaise >= 0;
    final color = positive ? const Color(0xFF16835D) : const Color(0xFFC54747);
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.only(left: 8, right: 8),
      leading: ReorderableDragStartListener(
        index: index,
        child: const Icon(Icons.drag_indicator, color: Color(0xFF9AA6B2)),
      ),
      title: Text(
        stock.symbol,
        style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: .2),
      ),
      subtitle: Text(
        '${stock.name}\n${positive ? '+' : ''}${CurrencyFormatter.rupees(changePaise)}  (${changePercent.toStringAsFixed(2)}%)',
        maxLines: 2,
        style: TextStyle(color: color, height: 1.5, fontSize: 12),
      ),
      isThreeLine: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            CurrencyFormatter.rupees(lastPricePaise),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          IconButton(
            tooltip: 'Remove ${stock.symbol}',
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    );
  }
}

class _EmptyWatchlist extends StatelessWidget {
  const _EmptyWatchlist({required this.onAdd});
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.bookmark_add_outlined,
            size: 54,
            color: Color(0xFF8593A3),
          ),
          const SizedBox(height: 14),
          const Text(
            'This watchlist is empty',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Add stocks to keep an eye on their prices.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add stocks'),
          ),
        ],
      ),
    ),
  );
}

class _NoWatchlists extends StatelessWidget {
  const _NoWatchlists({required this.onCreate});
  final VoidCallback onCreate;
  @override
  Widget build(BuildContext context) => Center(
    child: FilledButton.icon(
      onPressed: onCreate,
      icon: const Icon(Icons.add),
      label: const Text('Create a watchlist'),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(child: Text(message));
}
