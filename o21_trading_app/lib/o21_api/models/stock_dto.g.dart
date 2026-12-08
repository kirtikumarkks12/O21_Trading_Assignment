// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockDto _$StockDtoFromJson(Map<String, dynamic> json) => StockDto(
  symbol: json['symbol'] as String,
  name: json['name'] as String,
  lastPricePaise: (json['lastPricePaise'] as num).toInt(),
  previousClosePaise: (json['previousClosePaise'] as num).toInt(),
);

Map<String, dynamic> _$StockDtoToJson(StockDto instance) => <String, dynamic>{
  'symbol': instance.symbol,
  'name': instance.name,
  'lastPricePaise': instance.lastPricePaise,
  'previousClosePaise': instance.previousClosePaise,
};
