# O21 Trading App

A Flutter trading simulator with live mock prices, persistent watchlists, simulated Buy/Sell orders, and a live holdings view. It uses no real market-data service or trading backend. Prices and orders are for demonstration only.

## Requirements

- Flutter stable channel
- Dart SDK compatible with the Flutter SDK in `pubspec.yaml`

## Run the app

```sh
flutter pub get
flutter run
```

The app uses local mock stock data and `shared_preferences` for persistence. No API keys, account setup, or backend service are required.

## Features

### Market, live prices

- Shows RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, and AXISBANK.
- Displays last traded price, absolute change, and percentage change.
- Uses one shared, symbol-keyed quote stream across the app.
- Flashes updated prices green or red according to tick direction.
- Default mock-feed configuration updates each symbol five times per second, producing 50 individual quote updates per second across ten symbols.
- Tap a stock row to open its Buy/Sell ticket.

### Watchlists

- Create, rename, and delete multiple watchlists.
- Add stocks from the supported ten-symbol catalog, remove them, and reorder them by dragging.
- Prevent duplicate symbols in the same list while allowing the same stock in different lists.
- Persist names and ordered symbol membership between app launches.
- Read current prices from the same quote stream as the Market feature.
- Tap a row to open a ticket prefilled with that stock.

### Buy/Sell ticket

- Select Buy or Sell and enter a positive whole-number quantity.
- Shows a live LTP and recalculates the estimated order value when the price changes.
- Uses the latest quote snapshot available when Submit is tapped.
- Blocks buys that exceed the available wallet balance and sells that exceed the held quantity.
- Stores orders, balance, and holdings locally after a successful simulated order.
- Updates average cost when buying more of an existing position. Sells reduce the position and credit sale proceeds to the wallet.
- Uses integer paise for calculations to avoid floating-point currency drift.

### Holdings

- Shows quantity, average cost, LTP, current value, unrealized P&L, and P&L percentage for each open position.
- Summarizes total invested value, current value, and total P&L.
- Sorts by P&L descending by default, with symbol and current-value sort options.
- Updates positions and totals from the shared live quote state.
- Tap a position to open its prefilled Buy/Sell ticket.

## Architecture

The source keeps the requested top-level boundaries and groups presentation by feature:

```text
lib/
  main.dart
  o21_api/
    models/                 JSON-annotated API models and generated serializers
    mock/                   Stock catalog and mock market feed
  o21_store/
    app_dependencies.dart  Application composition root
    application/
      trading/              Order use cases and ticket view model
      holdings/             Holdings projection, aggregation, and sorting
    data/                   Local repository implementations
    domain/
      entities/             Stock, quote, watchlist, order, and portfolio types
      repositories/         Repository contracts
    market_data_bloc/       Shared quote-feed state
    watchlist_bloc/         Watchlist state and commands
    trading_bloc/           Portfolio and order state
  o21_ux/
    app_router.dart         Path routes and route builders
    app_shell.dart          Shared feature navigation shell
    feature_manifest.dart   Data-only feature descriptors
    feature_module.dart     Route and feature-module contracts
    feature_registry.dart   Generic module and route registry
    default_feature_modules.dart App-level feature composition
    manifest_ux/            Data-only feature metadata
    features/
      market/               Live prices module, route, and screen
      watchlists/           Watchlist module, route, and screen
      trading/              Trading routes and Buy/Sell ticket
      holdings/              Holdings module, route, and screen
    formatters/             Shared currency formatting
```

### Dependency flow

- **Domain** defines app entities and repository contracts without depending on Flutter widgets or storage packages.
- **Application** keeps the trade-order use case and pure ticket/holdings calculations. Market streaming and watchlist persistence call their repositories directly because those flows have no additional application rules.
- **Data** implements the repository contracts using mock data and local preferences.
- **BLoCs** coordinate events and expose state to the UI.
- **Feature screens** render state and dispatch user actions. They do not construct repositories or own portfolio calculations.
- **`O21AppDependencies`** wires repositories, use cases, and BLoCs. The root provides the dependencies and shared BLoCs once, above the router, so every screen reads the same app state with `context.read` or `BlocBuilder`.
- **Feature descriptors** in `manifest_ux` contain only an ID, route path, title, icons, and navigation order. They do not import or build screens.
- **Feature modules** live beside their screens and own route patterns and page builders. The app composition list explicitly registers modules; the generic registry validates unique IDs and route patterns and supplies descriptors to navigation. The router resolves paths through registered module routes.
- **Navigation** uses paths such as `/market`, `/watchlists`, `/holdings`, and `/trade/RELIANCE`. Feature tabs replace the current feature path, while trading opens a symbol-specific route that can be restored from its path.

## Data and persistence

- The mock catalog contains the ten supported symbols with illustrative starting prices.
- Prices and trade calculations are represented in integer paise. Formatting to rupees happens in the UI formatter.
- Watchlists persist in local preferences under a versioned key.
- Wallet balance, holdings, and order history persist together in a local portfolio record.
- The initial wallet balance is ₹10,00,000.00.
- Live tick history is not persisted. The mock feed starts from its configured seed prices on app launch.

## Mock-feed configuration

The default interval and random seed are constructor parameters in `MockMarketFeed` (`lib/o21_api/mock/mock_market_feed.dart`). The default 200 ms interval emits a quote for each of the ten symbols on every timer interval. Adjust `tickInterval` or `seed` when constructing the feed in `lib/o21_store/app_dependencies.dart` to change the update rate or make price movement repeatable.

## JSON model generation

`StockDto` uses `json_annotation`; its serializer is generated with `json_serializable`. After changing annotated models, run:

```sh
dart run build_runner build --delete-conflicting-outputs
```

## Code quality commands

```sh
dart format lib
flutter analyze lib
```

## Current scope

This is a local simulator. It does not provide brokerage connectivity, real quotes, authentication, cloud synchronization, or real-money transactions. Portfolio state is stored on the current device.
