import '../entities/portfolio.dart';

abstract interface class PortfolioRepository {
  Future<Portfolio> load();
  Future<void> save(Portfolio portfolio);
}
