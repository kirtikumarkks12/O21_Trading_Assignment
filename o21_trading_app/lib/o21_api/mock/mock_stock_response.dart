import '../models/stock_dto.dart';

/// Local market snapshot used by the Watchlist feature and later feed work.
/// Prices are in paise to keep monetary values exact.
class MockStockResponse {
  const MockStockResponse._();

  static const stocks = <StockDto>[
    StockDto(
      symbol: 'RELIANCE',
      name: 'Reliance Industries',
      lastPricePaise: 125000,
      previousClosePaise: 123800,
    ),
    StockDto(
      symbol: 'TCS',
      name: 'Tata Consultancy Services',
      lastPricePaise: 385000,
      previousClosePaise: 381500,
    ),
    StockDto(
      symbol: 'INFY',
      name: 'Infosys',
      lastPricePaise: 162000,
      previousClosePaise: 163200,
    ),
    StockDto(
      symbol: 'HDFCBANK',
      name: 'HDFC Bank',
      lastPricePaise: 168000,
      previousClosePaise: 166800,
    ),
    StockDto(
      symbol: 'ICICIBANK',
      name: 'ICICI Bank',
      lastPricePaise: 112000,
      previousClosePaise: 111200,
    ),
    StockDto(
      symbol: 'SBIN',
      name: 'State Bank of India',
      lastPricePaise: 78000,
      previousClosePaise: 78600,
    ),
    StockDto(
      symbol: 'ITC',
      name: 'ITC Limited',
      lastPricePaise: 45500,
      previousClosePaise: 45100,
    ),
    StockDto(
      symbol: 'LT',
      name: 'Larsen & Toubro',
      lastPricePaise: 345000,
      previousClosePaise: 341500,
    ),
    StockDto(
      symbol: 'BHARTIARTL',
      name: 'Bharti Airtel',
      lastPricePaise: 158000,
      previousClosePaise: 159100,
    ),
    StockDto(
      symbol: 'AXISBANK',
      name: 'Axis Bank',
      lastPricePaise: 109000,
      previousClosePaise: 108200,
    ),
  ];
}
