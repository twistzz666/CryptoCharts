import 'package:dio/dio.dart';
import '../models/coin_price.dart';
import '../models/candle.dart';


class MarketApi {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://api.binance.com',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  Future<List<CoinPrice>> getPrices(List<String> symbols) async {
    final response = await _dio.get('/api/v3/ticker/24hr');
    final data = response.data as List;

    return data
        .where((item) => symbols.contains(item['symbol']))
        .map<CoinPrice>((item) => CoinPrice.fromJson(item))
        .toList();

  }

  Future<List<Candle>> getCandles(String symbol, String interval) async {
    final response = await _dio.get('/api/v3/klines', queryParameters: {
      'symbol': symbol,
      'interval': interval, // 1h, 4h, 1d
      'limit': 50,
    });

    final data = response.data as List;
    return data.map<Candle>((e) => Candle.fromBinance(e)).toList();
  }

  Future<List<double>> get24hChart(String symbol) async {
    final response = await _dio.get('/api/v3/klines', queryParameters: {
      'symbol': symbol,
      'interval': '1h',
      'limit': 24,
    });

    final data = response.data as List;

    return data.map<double>((candle) => double.parse(candle[4])).toList();
  }
}
