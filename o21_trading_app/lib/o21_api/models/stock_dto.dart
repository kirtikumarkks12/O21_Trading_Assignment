import 'package:json_annotation/json_annotation.dart';

part 'stock_dto.g.dart';

@JsonSerializable()
class StockDto {
  const StockDto({
    required this.symbol,
    required this.name,
    required this.lastPricePaise,
    required this.previousClosePaise,
  });

  final String symbol;
  final String name;
  final int lastPricePaise;
  final int previousClosePaise;

  factory StockDto.fromJson(Map<String, dynamic> json) =>
      _$StockDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StockDtoToJson(this);
}
